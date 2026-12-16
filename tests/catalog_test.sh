#!/usr/bin/env bash
set -Eeuo pipefail

TEST_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
readonly TEST_DIR
# shellcheck source=lib/common.sh
source "$TEST_DIR/../lib/common.sh"
# shellcheck source=lib/profiles.sh
source "$TEST_DIR/../lib/profiles.sh"

validate_gguf_path test-profile "quant/model-00001-of-00002.gguf"
if (validate_gguf_path test-profile "../escape.gguf" >/dev/null 2>&1); then
  printf 'FAIL: unsafe parent GGUF path was accepted\n' >&2
  exit 1
fi
if (validate_gguf_path test-profile "/absolute/model.gguf" >/dev/null 2>&1); then
  printf 'FAIL: unsafe absolute GGUF path was accepted\n' >&2
  exit 1
fi

profiles_checked=0
while IFS= read -r profile_name; do
  load_profile "$profile_name"
  grep -Fq "| \`$profile_name\` |" "$TEST_DIR/../README.md" || {
    printf 'FAIL: missing README entry for %s\n' "$profile_name" >&2
    exit 1
  }
  profiles_checked=$((profiles_checked + 1))
done < <(list_profiles)

[[ "$profiles_checked" -eq 42 ]] || {
  printf 'FAIL: expected 42 profiles, found %d\n' "$profiles_checked" >&2
  exit 1
}

load_profile qwen38-fp8
[[ "$PROFILE_DEFAULT_RUNTIME" == "sglang" ]]
[[ "$PROFILE_MIN_COMPUTE_CAPABILITY" == "8.9" ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *" --enable-auto-tool-choice "* ]]

load_profile qwen38-unsloth-gguf-q4
[[ "$PROFILE_DEFAULT_RUNTIME" == "llamacpp" ]]
[[ "$PROFILE_GGUF_FILENAME" == "Qwen3.8-27B-UD-Q4_K_XL.gguf" ]]
[[ "${#PROFILE_GGUF_FILES[@]}" -eq 1 ]]
[[ " ${PROFILE_LLAMACPP_ARGS[*]} " == *" --jinja "* ]]

load_profile qwen38-flash-next-fp8
[[ "$PROFILE_MODEL_ID" == "Qwen/Qwen3.8-Flash-Next-FP8" ]]
[[ "$PROFILE_DEFAULT_RUNTIME" == "vllm" ]]
[[ "$PROFILE_ALLOWED_RUNTIMES" == "vllm" ]]
[[ "$PROFILE_GPU_COUNT" -eq 8 ]]
[[ "$PROFILE_MIN_GPU_MEMORY_MIB" -eq 140000 ]]
[[ "$PROFILE_MIN_TOTAL_GPU_MEMORY_MIB" -eq 900000 ]]
[[ "$PROFILE_VLLM_IMAGE_TAG" == "vllm/vllm-openai:qwen38-flash-next" ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *" --enable-expert-parallel "* ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *" --tool-call-parser qwen3_xml "* ]]

load_profile qwen38-flash-next-unsloth-gguf-q4
[[ "$PROFILE_DEFAULT_RUNTIME" == "llamacpp" ]]
[[ "${#PROFILE_GGUF_FILES[@]}" -eq 4 ]]
[[ "${PROFILE_GGUF_FILES[0]}" == "UD-Q4_K_XL/Qwen3.8-Flash-Next-UD-Q4_K_XL-00001-of-00004.gguf" ]]
[[ "${PROFILE_GGUF_FILES[3]}" == "UD-Q4_K_XL/Qwen3.8-Flash-Next-UD-Q4_K_XL-00004-of-00004.gguf" ]]

load_profile qwen38-flash-next-unsloth-gguf-iq4
[[ "${#PROFILE_GGUF_FILES[@]}" -eq 3 ]]
[[ "${PROFILE_GGUF_FILES[0]}" == "UD-IQ4_XS/Qwen3.8-Flash-Next-UD-IQ4_XS-00001-of-00003.gguf" ]]
[[ "$PROFILE_MIN_SYSTEM_MEMORY_MIB" -eq 98304 ]]

load_profile qwen38-flash-next-unsloth-gguf-q3
[[ "${#PROFILE_GGUF_FILES[@]}" -eq 3 ]]
[[ "${PROFILE_GGUF_FILES[2]}" == "UD-Q3_K_XL/Qwen3.8-Flash-Next-UD-Q3_K_XL-00003-of-00003.gguf" ]]
[[ " ${PROFILE_LLAMACPP_ARGS[*]} " == *" --reasoning-format deepseek "* ]]

load_profile deepseek-v4-flash-0731
[[ "$PROFILE_DEFAULT_RUNTIME" == "sglang" ]]
[[ "$PROFILE_GPU_COUNT" -eq 4 ]]
[[ "$PROFILE_MIN_GPU_MEMORY_MIB" -eq 130000 ]]
[[ "$PROFILE_TRUST_REMOTE_CODE" == "true" ]]
[[ " ${PROFILE_SGLANG_ARGS[*]} " == *" --tool-call-parser deepseekv4 "* ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *" --tokenizer-mode deepseek_v4 "* ]]

load_profile deepseek-v4-flash-0731-unsloth-gguf-q4
[[ "$PROFILE_DEFAULT_RUNTIME" == "llamacpp" ]]
[[ "${#PROFILE_GGUF_FILES[@]}" -eq 5 ]]
[[ "${PROFILE_GGUF_FILES[0]}" == "UD-Q4_K_XL/DeepSeek-V4-Flash-0731-UD-Q4_K_XL-00001-of-00005.gguf" ]]
[[ "${PROFILE_GGUF_FILES[4]}" == "UD-Q4_K_XL/DeepSeek-V4-Flash-0731-UD-Q4_K_XL-00005-of-00005.gguf" ]]

load_profile glm-5.2-w4afp8
[[ "$PROFILE_GPU_COUNT" -eq 8 ]]
[[ "$PROFILE_MODEL_FAMILY" == "glm-5.2-w4afp8" ]]

load_profile glm-5.3-flash-fp8
[[ "$PROFILE_MODEL_ID" == "zai-org/GLM-5.3-Flash" ]]
[[ "$PROFILE_DEFAULT_RUNTIME" == "vllm" ]]
[[ "$PROFILE_ALLOWED_RUNTIMES" == "vllm" ]]
[[ "$PROFILE_MIN_TOTAL_GPU_MEMORY_MIB" -eq 386000 ]]
[[ "$PROFILE_VLLM_IMAGE_TAG" == "vllm/vllm-openai:glm53-flash" ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *" --reasoning-parser glm45 "* ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *" --tool-call-parser glm47 "* ]]

for quant in fp8 bf16; do
  load_profile "qwen4-35b-a3b-$quant"
  [[ "$PROFILE_TRUST_REMOTE_CODE" == true ]]
  [[ "$PROFILE_VLLM_IMAGE_TAG" == vllm/vllm-openai:qwen4 ]]
  [[ "$PROFILE_SGLANG_IMAGE_TAG" == lmsysorg/sglang:qwen4 ]]
  [[ " ${PROFILE_VLLM_ARGS[*]} " == *" --kv-cache-dtype nvfp4 "* ]]
  [[ " ${PROFILE_VLLM_ARGS[*]} " == *" --tool-call-parser qwen4 "* ]]
  [[ " ${PROFILE_SGLANG_ARGS[*]} " == *" --reasoning-parser qwen4 --tool-call-parser qwen4 "* ]]
done

load_profile qwen4-35b-a3b-nvfp4
[[ "$PROFILE_MIN_COMPUTE_CAPABILITY" == 10.0 ]]
[[ "$PROFILE_MIN_SYSTEM_MEMORY_MIB" -eq 49152 ]]
[[ "$PROFILE_TRUST_REMOTE_CODE" == true ]]
[[ " ${PROFILE_SGLANG_ARGS[*]} " == *" --ple-offload-embedding "* ]]

for bits in 4 6 8; do
  load_profile "qwen4-35b-a3b-unsloth-gguf-q$bits"
  quant="UD-Q${bits}_K_XL"
  prefix="$quant/Qwen4-35B-A3B-$quant"
  [[ "${#PROFILE_GGUF_FILES[@]}" -eq 2 ]]
  [[ "${PROFILE_GGUF_FILES[0]}" == "$prefix-00001-of-00002.gguf" ]]
  [[ "${PROFILE_GGUF_FILES[1]}" == "$prefix-00002-of-00002.gguf" ]]
  [[ "$PROFILE_TRUST_REMOTE_CODE" == false ]]
  [[ " ${PROFILE_LLAMACPP_ARGS[*]} " == *" --jinja --reasoning auto --reasoning-format deepseek "* ]]
  [[ " ${PROFILE_LLAMACPP_ARGS[*]} " == *" --override-tensor per_layer_token_embd=CPU "* ]]
done

load_profile deepseek-v4.1-flash-1214
[[ "$PROFILE_MIN_SYSTEM_MEMORY_MIB" -eq 524288 ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *' --engram-config {"cpu_offload":true} '* ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *" --tokenizer-mode deepseek_v41 "* ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *" --tool-call-parser deepseek_v41 "* ]]

load_profile amazon-ergo-mxfp4
[[ "$PROFILE_VLLM_IMAGE_TAG" == vllm/vllm-openai:amazon-fmr-ergo ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *" --enable-expert-parallel "* ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *" --tool-call-parser ergo "* ]]

load_profile ling-3.2-flash
[[ "$PROFILE_TRUST_REMOTE_CODE" == true ]]
[[ "$PROFILE_SGLANG_IMAGE_TAG" == lmsysorg/sglang:ling-3.2-flash ]]
[[ " ${PROFILE_SGLANG_ARGS[*]} " == *" --tool-call-parser ling3 "* ]]
[[ " ${PROFILE_VLLM_ARGS[*]} " == *" --tool-call-parser ling3 "* ]]

for profile in inkling-2-small inkling-2-small-mxfp8; do
  load_profile "$profile"
  [[ "$PROFILE_SGLANG_IMAGE_TAG" == lmsysorg/sglang:dev-inkling-2-small ]]
  [[ " ${PROFILE_SGLANG_ARGS[*]} " == *" --ep-size $PROFILE_GPU_COUNT "* ]]
  [[ " ${PROFILE_SGLANG_ARGS[*]} " == *" --tool-call-parser inkling2 "* ]]
  [[ " ${PROFILE_VLLM_ARGS[*]} " == *" --tool-call-parser inkling "* ]]
done

load_profile inkling-2-mini
[[ "$PROFILE_SGLANG_IMAGE_TAG" == lmsysorg/sglang:inkling-2-mini ]]
[[ " ${PROFILE_SGLANG_ARGS[*]} " == *" --tool-call-parser inkling2 "* ]]

printf 'PASS: %d catalog profiles validated\n' "$profiles_checked"
