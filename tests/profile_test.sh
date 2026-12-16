#!/usr/bin/env bash
set -Eeuo pipefail

REPO_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
readonly REPO_DIR
cd "$REPO_DIR"

tests_run=0

expect_failure_contains() {
  local description=$1
  local expected=$2
  shift 2

  local output
  if output=$("$@" 2>&1); then
    printf 'FAIL: expected failure: %s\n' "$description" >&2
    exit 1
  fi
  grep -Fq -- "$expected" <<<"$output" || {
    printf 'FAIL: %s did not report: %s\n' "$description" "$expected" >&2
    printf '%s\n' "$output" >&2
    exit 1
  }
  tests_run=$((tests_run + 1))
}

expect_failure_contains \
  "unknown profile" \
  "Unknown profile other" \
  ./install.sh --data-dir / --profile other --check-only

expect_failure_contains \
  "profile selection is required" \
  "--profile is required" \
  ./install.sh --data-dir / --check-only

expect_failure_contains \
  "legacy hardware profile name is removed" \
  "Unknown profile h100" \
  ./install.sh --data-dir / --profile h100 --check-only

expect_failure_contains \
  "second legacy hardware profile name is removed" \
  "Unknown profile a100" \
  ./install.sh --data-dir / --profile a100 --check-only

expect_failure_contains \
  "GLM-5.2 W4AFP8 profile selects SGLang and pinned defaults" \
  "Selected profile glm-5.2-w4afp8: sglang, PhalaCloud/GLM-5.2-W4AFP8@e42e1aee344f812b6fb73f503bfbe6a227727396, 8x H100, 131072-token context." \
  ./install.sh --data-dir / --profile glm-5.2-w4afp8 --check-only

expect_failure_contains \
  "GLM-5.2 W4A16 profile selects vLLM and pinned defaults" \
  "Selected profile glm-5.2-w4a16: vllm, lowbitcoffee/GLM-5.2-W4A16@55c92ae85b7ec564c94634964b6f5efe5c09a844, 8x A100, 32768-token context." \
  ./install.sh --data-dir / --profile glm-5.2-w4a16 --check-only

expect_failure_contains \
  "built-in A100 checkpoint rejects SGLang" \
  "Profile glm-5.2-w4a16 supports runtime(s) vllm" \
  ./install.sh --data-dir / --profile glm-5.2-w4a16 --runtime sglang --check-only

expect_failure_contains \
  "official GLM-5.3 Flash FP8 profile selects vLLM and pinned defaults" \
  "Selected profile glm-5.3-flash-fp8: vllm, zai-org/GLM-5.3-Flash@3f1971b7b5f7a528c9c4ef6212c8785298a8c24a, 8x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile glm-5.3-flash-fp8 --check-only

expect_failure_contains \
  "official GLM-5.3 Flash FP8 rejects unvalidated SGLang" \
  "Profile glm-5.3-flash-fp8 supports runtime(s) vllm" \
  ./install.sh --data-dir / --profile glm-5.3-flash-fp8 --runtime sglang --check-only

expect_failure_contains \
  "official GLM-5.3 Flash FP8 leaves MTP disabled" \
  "--enable-mtp is not supported by profile glm-5.3-flash-fp8" \
  ./install.sh --data-dir / --profile glm-5.3-flash-fp8 --enable-mtp --check-only

expect_failure_contains \
  "custom model based on GLM-5.2 W4A16 keeps explicit runtime" \
  "Selected profile glm-5.2-w4a16: sglang, example/model@0123456789abcdef0123456789abcdef01234567, 8x A100, 32768-token context." \
  ./install.sh --data-dir / --profile glm-5.2-w4a16 --runtime sglang \
  --model example/model --model-revision 0123456789abcdef0123456789abcdef01234567 --check-only

expect_failure_contains \
  "official Qwen BF16 profile" \
  "Selected profile qwen38-bf16: sglang, Qwen/Qwen3.8-27B@1d4bf0f2ff6012fd82039f2fa52739d0dd7c60c0, 1x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile qwen38-bf16 --check-only

expect_failure_contains \
  "official Qwen FP8 profile" \
  "Selected profile qwen38-fp8: sglang, Qwen/Qwen3.8-27B-FP8@017b9c7af6b5689d5dd426a76e0bc077eb5ca20a, 1x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile qwen38-fp8 --check-only

expect_failure_contains \
  "Unsloth Qwen NVFP4 profile" \
  "Selected profile qwen38-unsloth-nvfp4: sglang, unsloth/Qwen3.8-27B-NVFP4@7d6f8d4d72f56b92b3cdbf22f156b90e1bab0108, 1x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile qwen38-unsloth-nvfp4 --check-only

expect_failure_contains \
  "Unsloth Qwen Q4 GGUF profile" \
  "Selected profile qwen38-unsloth-gguf-q4: llamacpp, unsloth/Qwen3.8-27B-GGUF@4ca720788d1e01f1bff70c033e0d0028fd02e502, 1x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile qwen38-unsloth-gguf-q4 --check-only

expect_failure_contains \
  "official Qwen3.8 Flash Next FP8 profile" \
  "Selected profile qwen38-flash-next-fp8: vllm, Qwen/Qwen3.8-Flash-Next-FP8@970c569adaca6b35532111fd6b27351b2baefe50, 8x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile qwen38-flash-next-fp8 --check-only

expect_failure_contains \
  "official Qwen3.8 Flash Next FP8 rejects unvalidated SGLang" \
  "Profile qwen38-flash-next-fp8 supports runtime(s) vllm" \
  ./install.sh --data-dir / --profile qwen38-flash-next-fp8 --runtime sglang --check-only

expect_failure_contains \
  "official Qwen3.8 Flash Next FP8 leaves MTP disabled" \
  "--enable-mtp is not supported by profile qwen38-flash-next-fp8" \
  ./install.sh --data-dir / --profile qwen38-flash-next-fp8 --enable-mtp --check-only

expect_failure_contains \
  "Unsloth Qwen3.8 Flash Next Q4 GGUF profile" \
  "Selected profile qwen38-flash-next-unsloth-gguf-q4: llamacpp, unsloth/Qwen3.8-Flash-Next-GGUF@824f539b2710e5a9e47af4952cf6578cf5ee8932, 1x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile qwen38-flash-next-unsloth-gguf-q4 --check-only

expect_failure_contains \
  "Unsloth Qwen3.8 Flash Next IQ4 GGUF profile" \
  "Selected profile qwen38-flash-next-unsloth-gguf-iq4: llamacpp, unsloth/Qwen3.8-Flash-Next-GGUF@824f539b2710e5a9e47af4952cf6578cf5ee8932, 1x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile qwen38-flash-next-unsloth-gguf-iq4 --check-only

expect_failure_contains \
  "Unsloth Qwen3.8 Flash Next Q3 GGUF profile" \
  "Selected profile qwen38-flash-next-unsloth-gguf-q3: llamacpp, unsloth/Qwen3.8-Flash-Next-GGUF@824f539b2710e5a9e47af4952cf6578cf5ee8932, 1x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile qwen38-flash-next-unsloth-gguf-q3 --check-only

expect_failure_contains \
  "Unsloth Qwen3.8 Flash Next GGUF rejects vLLM" \
  "Profile qwen38-flash-next-unsloth-gguf-q4 supports runtime(s) llamacpp" \
  ./install.sh --data-dir / --profile qwen38-flash-next-unsloth-gguf-q4 --runtime vllm --check-only

expect_failure_contains \
  "DeepSeek V4 Flash 0731 native profile" \
  "Selected profile deepseek-v4-flash-0731: sglang, deepseek-ai/DeepSeek-V4-Flash-0731@7872f01b1d1fe23eabc4c98b48bffcef5a386062, 4x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile deepseek-v4-flash-0731 --check-only

expect_failure_contains \
  "DeepSeek V4 Flash 0731 supports vLLM" \
  "Selected profile deepseek-v4-flash-0731: vllm, deepseek-ai/DeepSeek-V4-Flash-0731@7872f01b1d1fe23eabc4c98b48bffcef5a386062, 4x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile deepseek-v4-flash-0731 --runtime vllm --check-only

expect_failure_contains \
  "DeepSeek V4 Flash 0423 H100 profile" \
  "Selected profile deepseek-v4-flash-0423: sglang, deepseek-ai/DeepSeek-V4-Flash@60d8d70770c6776ff598c94bb586a859a38244f1, 8x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile deepseek-v4-flash-0423 --check-only

expect_failure_contains \
  "DeepSeek V4 Flash 0731 Unsloth Q4 GGUF profile" \
  "Selected profile deepseek-v4-flash-0731-unsloth-gguf-q4: llamacpp, unsloth/DeepSeek-V4-Flash-0731-GGUF@fbbb5b93fb787c21338159b0af3318bb3f4d9768, 1x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile deepseek-v4-flash-0731-unsloth-gguf-q4 --check-only

expect_failure_contains \
  "DeepSeek GGUF rejects an incompatible runtime" \
  "Profile deepseek-v4-flash-0731-unsloth-gguf-q4 supports runtime(s) llamacpp" \
  ./install.sh --data-dir / --profile deepseek-v4-flash-0731-unsloth-gguf-q4 --runtime vllm --check-only

expect_failure_contains \
  "GGUF profile rejects an incompatible runtime" \
  "Profile qwen38-unsloth-gguf-q4 supports runtime(s) llamacpp" \
  ./install.sh --data-dir / --profile qwen38-unsloth-gguf-q4 --runtime vllm --check-only

expect_failure_contains \
  "INT4 requires an explicitly pinned checkpoint" \
  "Profile qwen38-int4 requires --model and --model-revision" \
  ./install.sh --data-dir / --profile qwen38-int4 --check-only

expect_failure_contains \
  "INT4 accepts an explicitly pinned checkpoint" \
  "Selected profile qwen38-int4: vllm, example/Qwen3.8-27B-AWQ@0123456789abcdef0123456789abcdef01234567, 1x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile qwen38-int4 \
  --model example/Qwen3.8-27B-AWQ \
  --model-revision 0123456789abcdef0123456789abcdef01234567 --check-only

expect_failure_contains \
  "Unsloth FP8 uses the Qwen FP8 behavior profile" \
  "Selected profile qwen38-fp8: vllm, unsloth/Qwen3.8-27B-FP8@d51e38f6f2b5877bb91e06ba231e41ffc63bde6f, 1x NVIDIA GPU, 32768-token context." \
  ./install.sh --data-dir / --profile qwen38-fp8 --runtime vllm \
  --model unsloth/Qwen3.8-27B-FP8 \
  --model-revision d51e38f6f2b5877bb91e06ba231e41ffc63bde6f --check-only

while IFS='|' read -r profile runtime checkpoint; do
  expect_failure_contains \
    "${profile} selects the published checkpoint during preflight" \
    "Selected profile ${profile}: ${runtime}, ${checkpoint}@" \
    ./install.sh --data-dir / --profile "$profile" --check-only
done <<'EOF'
kimi-k3.1-pro|vllm|moonshotai/Kimi-K3.1-Pro
glm-5.3-fp8|sglang|zai-org/GLM-5.3
deepseek-v4.1-flash-1017|vllm|deepseek-ai/DeepSeek-V4.1-Flash-1017
minimax-m3.1-flash|vllm|MiniMaxAI/MiniMax-M3.1-Flash
ling-3.1-flash-1019|sglang|inclusionAI/Ling-3.1-flash-1019
mimo-v2.6-pro-mopd|vllm|XiaomiMiMo/MiMo-V2.6-Pro-MOPD
step-5-preview|vllm|stepfun-ai/Step-5-Preview
muse-spark-open-nvfp4|sglang|meta-models/Muse-Spark-Open-816B-A42B-NVFP4
EOF

expect_failure_contains \
  "gated installation requires an explicit token file before host setup" \
  "Profile muse-spark-open-nvfp4 requires --hf-token-file" \
  ./install.sh --data-dir / --profile muse-spark-open-nvfp4

expect_failure_contains \
  "an explicit token file must be a readable regular file" \
  "Cannot read the Hugging Face token file" \
  ./install.sh --data-dir / --profile muse-spark-open-nvfp4 --hf-token-file / --check-only

expect_failure_contains \
  "GGUF download rejects a Hugging Face token file" \
  "--hf-token-file is supported only for SGLang and vLLM model downloads" \
  ./install.sh --data-dir / --profile qwen38-unsloth-gguf-q4 --hf-token-file / --check-only

while IFS='|' read -r profile runtime checkpoint gpus; do
  expect_failure_contains \
    "$profile selects the pinned checkpoint and GPU count" \
    "Selected profile $profile: $runtime, $checkpoint, ${gpus}x NVIDIA GPU, 32768-token context." \
    ./install.sh --data-dir / --profile "$profile" --check-only
done <<'PINS'
qwen4-35b-a3b-fp8|vllm|Qwen/Qwen4-35B-A3B-FP8@96ea0a8503cae69ab63ba4710bce595e50d2998e|1
qwen4-35b-a3b-bf16|vllm|Qwen/Qwen4-35B-A3B@c93e56b88723044caa5fb44d752795e41f7a0cc8|1
qwen4-35b-a3b-nvfp4|sglang|RadixArk/Qwen4-35B-A3B-NVFP4@b5e5f103d0413640b83981af5b9cb932fd0e6d53|1
qwen4-35b-a3b-unsloth-gguf-q4|llamacpp|unsloth/Qwen4-35B-A3B-GGUF@3260a77d6f04ad2a5b227b1915b6a1d148140fad|1
qwen4-35b-a3b-unsloth-gguf-q6|llamacpp|unsloth/Qwen4-35B-A3B-GGUF@3260a77d6f04ad2a5b227b1915b6a1d148140fad|1
qwen4-35b-a3b-unsloth-gguf-q8|llamacpp|unsloth/Qwen4-35B-A3B-GGUF@3260a77d6f04ad2a5b227b1915b6a1d148140fad|1
deepseek-v4.1-flash-1214|vllm|deepseek-ai/DeepSeek-V4.1-Flash-1214@1589ebaad349c28fa53ee02584ff0b48c1728522|8
amazon-ergo-mxfp4|vllm|Amazon-FMR/Ergo@6c3135eb42c8ef2ae46eb693e1a503f57432ff26|8
ling-3.2-flash|sglang|inclusionAI/Ling-3.2-flash@e3042e5f03c61d012b1574a0956bb03b16f464fc|8
inkling-2-small|vllm|thinkingmachines/Inkling-2-Small@885d78bfca61a7e9a498e33cfa7ad35850533b8c|4
inkling-2-small-mxfp8|vllm|thinkingmachines/Inkling-2-Small-MXFP8@14f2cb29a5d0f4c1fda8f645fa339e936c2147a2|8
inkling-2-mini|sglang|thinkingmachines/Inkling-2-Mini@5703cc202c340ac1bfcaa761345d5fd4cfc1d21c|1
PINS

for profile in qwen4-35b-a3b-fp8 qwen4-35b-a3b-bf16 inkling-2-small inkling-2-small-mxfp8; do
  expect_failure_contains \
    "$profile accepts SGLang" "Selected profile $profile: sglang," \
    ./install.sh --data-dir / --profile "$profile" --runtime sglang --check-only
done

expect_failure_contains \
  "Ling 3.2 accepts vLLM" "Selected profile ling-3.2-flash: vllm," \
  ./install.sh --data-dir / --profile ling-3.2-flash --runtime vllm --check-only

while IFS='|' read -r profile allowed rejected; do
  expect_failure_contains \
    "$profile rejects $rejected" "Profile $profile supports runtime(s) $allowed; received $rejected." \
    ./install.sh --data-dir / --profile "$profile" --runtime "$rejected" --check-only
done <<'RUNTIMES'
qwen4-35b-a3b-nvfp4|sglang|vllm
qwen4-35b-a3b-unsloth-gguf-q4|llamacpp|sglang
qwen4-35b-a3b-unsloth-gguf-q6|llamacpp|vllm
qwen4-35b-a3b-unsloth-gguf-q8|llamacpp|sglang
inkling-2-mini|sglang|vllm
amazon-ergo-mxfp4|vllm|sglang
deepseek-v4.1-flash-1214|vllm|sglang
RUNTIMES

printf 'PASS: %d profile checks\n' "$tests_run"
