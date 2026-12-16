#!/usr/bin/env bash
# Opt-in only. Run on a disposable deployment, outside scripts/validate.sh.
set -Eeuo pipefail

if [[ $# -ne 1 || $1 == --help ]]; then
  printf 'Usage: sudo ./tests/live_profile_test.sh PROFILE (sends three local inference requests)\n'
  exit 2
fi

# shellcheck source=/dev/null
source /etc/opsrabbit-llm/install.conf
[[ "$PROFILE" == "$1" && "$PORT" =~ ^[0-9]+$ ]] || {
  printf 'Check the installed profile and port before testing.\n' >&2
  exit 1
}

chat_completion() {
  curl -q --noproxy '*' --silent --show-error --fail --max-time 600 \
    --config /etc/opsrabbit-llm/curl.conf --header 'Content-Type: application/json' \
    --data-binary @- "http://127.0.0.1:$PORT/v1/chat/completions"
}

# Check the complete SSE response, including termination and separated reasoning.
jq -n --arg model "$SERVED_MODEL_NAME" '{
  model: $model, stream: true, temperature: 0, max_tokens: 4096,
  messages: [{role:"user", content:"Calculate 17 times 23 minus 12. Return only the integer."}]
}' | chat_completion | jq -Rse '
  [split("\n")[] | select(startswith("data:")) | sub("^data: *"; "") | sub("\r$"; "")] as $events |
  [$events[:-1][] | fromjson | .choices[0].delta // {}] as $chunks |
  $events[-1] == "[DONE]" and
  ([$chunks[] | .reasoning_content // .reasoning // ""] | join("") | test("\\S")) and
  ([$chunks[].content // ""] | join("") | test("^\\s*379\\s*$"))
' >/dev/null
printf 'PASS: streamed answer and separate reasoning\n'

# Simulate a single tool locally. Never execute a model-supplied command.
request=$(jq -n --arg model "$SERVED_MODEL_NAME" '{
  model: $model, temperature: 0, max_tokens: 4096,
  messages: [{role:"user", content:"Call lookup once for rack A7. Reply with only the integer it returns."}],
  tools: [{type:"function", function:{name:"lookup", description:"Get a rack number",
    parameters:{type:"object", properties:{rack:{type:"string"}}, required:["rack"]}}}]
}')
assistant=$(chat_completion <<<"$request" | jq -ce '
  .choices[0].message | select(.role == "assistant" and (.tool_calls | length) == 1) |
  .tool_calls[0] as $call | select(
    ($call.id | strings | length) > 0 and $call.type == "function" and
    $call.function.name == "lookup" and ($call.function.arguments | fromjson) == {rack:"A7"})
')
printf '%s\n' "$request" "$assistant" | jq -sc '
  .[1] as $assistant | .[0] | .messages += [$assistant, {role:"tool", tool_call_id:$assistant.tool_calls[0].id, content:"6147"}]
' | chat_completion | jq -e '
  .choices[0].message | (.tool_calls | length) == 0 and (.content | test("^\\s*6147\\s*$"))
' >/dev/null
printf 'PASS: tool arguments and follow-up answer for %s (%s)\n' "$PROFILE" "$RUNTIME"
