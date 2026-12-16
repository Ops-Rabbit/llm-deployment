# OpenAI-compatible LLM deployment

Portable, inspectable installer for serving models through SGLang, vLLM, or
llama.cpp. The operator explicitly selects a model profile, and the installer
validates that machine against the profile's hardware and runtime requirements.
It exposes an authenticated OpenAI-compatible API suitable for OpsRabbit and
other compatible clients.

This repository configures the machine only. It does **not** provision cloud
resources, create firewall rules, format or mount disks, or install NVIDIA
drivers.

## Supported profiles

There is no implicit profile. Every installation must select one of the model
profiles below. Profiles check GPU count, memory, compute capability where
required, system memory, disk, and runtime compatibility. A profile requires a
particular GPU product name only when its checkpoint is tied to that hardware.

| Profile | Checkpoint and format | Default runtime | Default hardware floor | Data space | Context | Position |
| --- | --- | --- | --- | ---: | ---: | --- |
| `qwen4-35b-a3b-fp8` | Qwen4 FP8, 56.1 GiB | vLLM or SGLang | 1× 79,000 MiB, compute 9.0+, 64 GiB host RAM | 100 GiB | 32,768 | Single H100-class GPU |
| `qwen4-35b-a3b-bf16` | Qwen4 BF16, 105.9 GiB | vLLM or SGLang | 1× 130,000 MiB, compute 9.0+, 128 GiB host RAM | 160 GiB | 32,768 | Original precision |
| `qwen4-35b-a3b-nvfp4` | RadixArk NVFP4, 43.7 GiB | SGLang | 1× 31,000 MiB, compute 10.0+, 48 GiB host RAM | 80 GiB | 32,768 | Blackwell with host embedding offload |
| `qwen4-35b-a3b-unsloth-gguf-q4` | Unsloth `UD-Q4_K_XL`, 33.8 GiB | llama.cpp | 1× 23,000 MiB, 32 GiB host RAM | 60 GiB | 32,768 | Smallest Qwen4 GGUF here |
| `qwen4-35b-a3b-unsloth-gguf-q6` | Unsloth `UD-Q6_K_XL`, 48.6 GiB | llama.cpp | 1× 31,000 MiB, 48 GiB host RAM | 80 GiB | 32,768 | Higher precision on a 32 GB GPU |
| `qwen4-35b-a3b-unsloth-gguf-q8` | Unsloth `UD-Q8_K_XL`, 58.0 GiB | llama.cpp | 1× 45,000 MiB, 64 GiB host RAM | 90 GiB | 32,768 | Highest precision Qwen4 GGUF here |
| `deepseek-v4.1-flash-1214` | DeepSeek 1214, 475.3 GiB | vLLM | 8× 79,000 MiB, compute 9.0+, 512 GiB host RAM | 600 GiB | 32,768 | Engram tables in host RAM |
| `amazon-ergo-mxfp4` | Amazon Ergo MXFP4, 583.1 GiB | vLLM | 8× 130,000 MiB, compute 9.0+, 256 GiB host RAM | 750 GiB | 32,768 | H200 tensor and expert parallelism |
| `ling-3.2-flash` | InclusionAI FP8, 535.2 GiB | SGLang or vLLM | 8× 130,000 MiB, compute 9.0+, 256 GiB host RAM | 700 GiB | 32,768 | Native context settings |
| `inkling-2-small` | Mixed NVFP4/MXFP8, 366.5 GiB | vLLM or SGLang | 4× 170,000 MiB, compute 10.0+, 256 GiB host RAM | 500 GiB | 32,768 | Four Blackwell GPUs |
| `inkling-2-small-mxfp8` | MXFP8 experts, 580.1 GiB | vLLM or SGLang | 8× 170,000 MiB, compute 10.0+, 256 GiB host RAM | 750 GiB | 32,768 | Higher precision, larger footprint |
| `inkling-2-mini` | Mixed NVFP4/MXFP8, 18.8 GiB | SGLang | 1× 31,000 MiB, compute 10.0+, 32 GiB host RAM | 45 GiB | 32,768 | Single Blackwell GPU |
| `glm-5.2-w4afp8` | `PhalaCloud/GLM-5.2-W4AFP8` | SGLang | 8× H100 79,000 MiB | 600 GiB | 131,072 | Community GLM W4AFP8 baseline |
| `glm-5.2-w4a16` | `lowbitcoffee/GLM-5.2-W4A16` | vLLM | 8× A100 79,000 MiB | 600 GiB | 32,768 | Community GLM W4A16 baseline |
| `glm-5.3-flash-fp8` | Official native FP8, about 306 GiB | vLLM | 8× 79,000 MiB, 386,000 MiB total, compute 9.0+ | 450 GiB | 32,768 | Official GLM-5.3-Flash baseline |
| `glm-5.3-fp8` | Official full GLM-5.3 FP8 | SGLang | 8× 130,000 MiB, compute 9.0+, 512 GiB host RAM | 900 GiB | 32,768 | Full GLM-5.3 checkpoint |
| `kimi-k3.1-pro` | Official MXFP4 expert weights, about 1.56 TB | vLLM | 8× 260,000 MiB, compute 10.0+, 512 GiB host RAM | 1,800 GiB | 32,768 | Single-node B300 baseline |
| `minimax-m3.1-flash` | Official mixed precision checkpoint | vLLM | 8× 79,000 MiB, compute 9.0+, 256 GiB host RAM | 325 GiB | 32,768 | Hopper recipe with Marlin |
| `ling-3.1-flash-1019` | Official 1019 FP8 checkpoint | SGLang | 8× 130,000 MiB, compute 9.0+, 256 GiB host RAM | 700 GiB | 32,768 | Updated Ling Flash checkpoint |
| `mimo-v2.6-pro-mopd` | Official MOPD checkpoint, MXFP4 stored weights | vLLM | 8× 130,000 MiB, compute 9.0+, 256 GiB host RAM | 700 GiB | 32,768 | MOPD update for agent tool use |
| `step-5-preview` | Official FP8 checkpoint | vLLM | 4× 260,000 MiB, compute 10.0+, 256 GiB host RAM | 800 GiB | 32,768 | Single-node B300 baseline |
| `muse-spark-open-nvfp4` | Official gated NVFP4 checkpoint | SGLang | 4× 260,000 MiB, compute 10.0+, 256 GiB host RAM | 650 GiB | 32,768 | Xhigh reasoning by default |
| `qwen38-flash-next-fp8` | Official Qwen3.8-Flash-Next FP8, about 173 GiB | vLLM | 8× 140,000 MiB, 900,000 MiB total, compute 9.0+ | 250 GiB | 32,768 | Official high-throughput Flash-Next baseline |
| `qwen38-flash-next-unsloth-gguf-q4` | Unsloth `UD-Q4_K_XL`, about 103.7 GiB | llama.cpp | 1× 23,000 MiB plus 128 GiB host RAM | 150 GiB | 32,768 | Highest-quality requested Flash-Next GGUF |
| `qwen38-flash-next-unsloth-gguf-iq4` | Unsloth `UD-IQ4_XS`, about 87.2 GiB | llama.cpp | 1× 23,000 MiB plus 96 GiB host RAM | 130 GiB | 32,768 | Balanced smaller-memory Flash-Next GGUF |
| `qwen38-flash-next-unsloth-gguf-q3` | Unsloth `UD-Q3_K_XL`, about 83.8 GiB | llama.cpp | 1× 23,000 MiB plus 96 GiB host RAM | 125 GiB | 32,768 | Lowest-memory requested Flash-Next GGUF |
| `qwen38-bf16` | Official Qwen3.8-27B BF16, 55.6 GB | SGLang; vLLM optional | 1× 79,000 MiB, compute 8.0+ | 100 GiB | 32,768 | Highest-fidelity Qwen baseline |
| `qwen38-fp8` | Official Qwen3.8-27B FP8, 30.9 GB | SGLang; vLLM optional | 1× 45,000 MiB, compute 8.9+ | 75 GiB | 32,768 | Recommended Qwen cloud profile |
| `qwen38-unsloth-nvfp4` | Unsloth NVFP4, about 23.4 GB with MTP | SGLang; vLLM optional | 1× 30,000 MiB, Blackwell compute 10.0+ | 60 GiB | 32,768 | Fast Blackwell profile |
| `qwen38-unsloth-gguf-q2` | Unsloth Dynamic GGUF Q2 | llama.cpp | 1× 15,000 MiB plus host RAM | 40 GiB | 32,768 | Lowest-memory, reduced-quality testing |
| `qwen38-unsloth-gguf-q3` | Unsloth Dynamic GGUF Q3 | llama.cpp | 1× 15,000 MiB plus host RAM | 40 GiB | 32,768 | Low-memory testing |
| `qwen38-unsloth-gguf-q4` | Unsloth `UD-Q4_K_XL`, 17–19 GB | llama.cpp | 1× 23,000 MiB | 50 GiB | 32,768 | Recommended 24 GB GPU profile |
| `qwen38-unsloth-gguf-q6` | Unsloth Dynamic GGUF Q6, about 24 GB | llama.cpp | 1× 30,000 MiB | 60 GiB | 32,768 | Higher-quality GGUF |
| `qwen38-unsloth-gguf-q8` | Unsloth Dynamic GGUF Q8, about 31 GB | llama.cpp | 1× 45,000 MiB | 75 GiB | 32,768 | Highest-quality practical GGUF |
| `qwen38-int4` | Operator-supplied pinned Qwen3.8 AWQ/GPTQ W4A16 | vLLM; SGLang optional | 1× 23,000 MiB, compute 7.5+ | 60 GiB | 32,768 | Format support pending a trusted built-in checkpoint |
| `deepseek-v4-flash-0731` | Official 0731 mixed FP4/FP8 checkpoint with DSpark weights, about 167 GB | SGLang; vLLM optional | 4× 130,000 MiB, compute 9.0+ | 250 GiB | 32,768 | Preferred V4 profile |
| `deepseek-v4-flash-0423` | Official preview mixed FP4/FP8 checkpoint, about 160 GB | SGLang; vLLM optional | 8× 79,000 MiB, compute 9.0+ | 240 GiB | 32,768 | Verified H100-class compatibility path |
| `deepseek-v4.1-flash-1017` | Official 1017 mixed MXFP4/MXFP8 checkpoint | vLLM | 8× 79,000 MiB, compute 9.0+, 512 GiB host RAM | 600 GiB | 32,768 | V4.1 with Engram tables offloaded to host RAM |
| `deepseek-v4-flash-0731-unsloth-gguf-q2` | Unsloth sharded GGUF Q2, about 96.8 GB | llama.cpp | 1× 15,000 MiB plus 128 GiB host RAM | 140 GiB | 32,768 | Lowest-memory DeepSeek test profile |
| `deepseek-v4-flash-0731-unsloth-gguf-q3` | Unsloth sharded GGUF Q3, about 128 GB | llama.cpp | 1× 15,000 MiB plus 160 GiB host RAM | 175 GiB | 32,768 | Reduced-memory DeepSeek profile |
| `deepseek-v4-flash-0731-unsloth-gguf-q4` | Unsloth sharded GGUF Q4, about 155 GB | llama.cpp | 1× 15,000 MiB plus 192 GiB host RAM | 210 GiB | 32,768 | Balanced compatibility profile |
| `deepseek-v4-flash-0731-unsloth-gguf-q8` | Unsloth sharded GGUF Q8, about 162 GB | llama.cpp | 1× 15,000 MiB plus 192 GiB host RAM | 220 GiB | 32,768 | Highest-fidelity GGUF profile |

List the profiles present in the checked-out release:

```bash
./install.sh --list-profiles
```

### Choosing a December 2026 profile

The first runtime in each row is the default. Select an alternate listed runtime
with `--runtime`. The hardware floors are conservative preflight settings.
The twelve new profiles start at 32,768 tokens with speculative decoding off.
They still need validation on matching hardware before production use.

- **Qwen4** — Start with [FP8](https://huggingface.co/Qwen/Qwen4-35B-A3B-FP8)
  or use [BF16](https://huggingface.co/Qwen/Qwen4-35B-A3B) for original weights.
  Both use the dedicated Qwen4 parsers and images from the
  [vLLM recipe](https://recipes.vllm.ai/Qwen/Qwen4-35B-A3B) and
  [SGLang cookbook](https://docs.sglang.io/cookbook/autoregressive/Qwen/Qwen4-35B-A3B).
  The [RadixArk NVFP4](https://huggingface.co/RadixArk/Qwen4-35B-A3B-NVFP4)
  profile moves the embedding table to host RAM and caps the SGLang token pool at 32,768.
  These three profiles enable `--trust-remote-code` for the pinned Qwen4 tokenizer.
- **Qwen4 GGUF** — Each [Unsloth quantization](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF)
  downloads two shards. The second holds the embedding table. llama.cpp opens
  the first shard, memory-maps the weights and keeps the table on CPU.
  Use fast local storage to reduce delays when reading uncached pages. The profiles serve text and tools
  without a vision projector. See [Unsloth's launch and quality results](https://unsloth.ai/docs/models/qwen4).
- **Inkling 2** — [Mini](https://docs.sglang.io/cookbook/autoregressive/ThinkingMachines/Inkling-2-Mini)
  targets one GPU. [Small](https://recipes.vllm.ai/thinkingmachines/Inkling-2-Small)
  uses four and [Small MXFP8](https://recipes.vllm.ai/thinkingmachines/Inkling-2-Small-MXFP8)
  uses eight. On both Small profiles, keep SGLang's expert parallel size equal
  to the GPU count. The [SGLang recipes](https://docs.sglang.io/cookbook/autoregressive/ThinkingMachines/Inkling-2-Small)
  use the `inkling2` tool parser. vLLM uses `inkling`.
- **DeepSeek** — The [1214 checkpoint](https://huggingface.co/deepseek-ai/DeepSeek-V4.1-Flash-1214)
  uses the [vLLM H100 configuration](https://recipes.vllm.ai/deepseek-ai/DeepSeek-V4.1-Flash?hardware=h100&variant=fp8_1214)
  with CPU offload. Use `deepseek-v4.1-flash-1017` to reproduce the older deployment.
- **Amazon Ergo** — The [MXFP4 checkpoint](https://huggingface.co/Amazon-FMR/Ergo)
  uses the [dedicated vLLM image](https://recipes.vllm.ai/Amazon-FMR/Ergo?hardware=h200&strategy=single_node_tep)
  for eight H200-class GPUs. Review the Amazon Ergo Open-Weights License before use.
- **Ling 3.2 Flash** — Both runtimes enable `--trust-remote-code` for the pinned
  config and processor. The [model card](https://huggingface.co/inclusionAI/Ling-3.2-flash)
  describes longer contexts. The profile keeps the native rotary embeddings
  and leaves context extension disabled. Ling 3.1 remains available separately.

For example, check a single GPU host before installing Qwen4. Substitute the
same profile name in both commands to select a different checkpoint.

```bash
./install.sh --profile qwen4-35b-a3b-fp8 --data-dir /mnt/llm-data --check-only
sudo ./install.sh --profile qwen4-35b-a3b-fp8 --data-dir /mnt/llm-data
```

### Earlier profiles and runtime defaults

The profiles for full GLM-5.3, Kimi K3.1 Pro, MiniMax M3.1 Flash,
Ling 3.1 Flash 1019, MiMo V2.6 Pro MOPD, Step 5 Preview, Muse Spark Open, and
DeepSeek V4.1 Flash 1017 use single-node configurations adapted from the
[GLM SGLang cookbook](https://docs.sglang.io/cookbook/autoregressive/GLM/GLM-5.3),
[Kimi vLLM recipe](https://recipes.vllm.ai/moonshotai/Kimi-K3.1-Pro),
[MiniMax vLLM recipe](https://recipes.vllm.ai/MiniMaxAI/MiniMax-M3.1-Flash),
[Ling model card](https://huggingface.co/inclusionAI/Ling-3.1-flash-1019),
[MiMo vLLM recipe](https://recipes.vllm.ai/XiaomiMiMo/MiMo-V2.6-Pro-RL),
[Step vLLM recipe](https://recipes.vllm.ai/stepfun-ai/Step-5-Preview),
[Muse deployment guide](https://dev.meta.ai/docs/muse-spark-open/deploy), and
[DeepSeek vLLM recipe](https://recipes.vllm.ai/deepseek-ai/DeepSeek-V4.1-Flash).
These profiles start with 32,768 tokens and leave speculative decoding off.
Repository validation checks the profile configuration without loading models.
Qualify each profile on matching hardware with streaming and a multi-turn
tool call before relying on it. For Kimi, preserve both `reasoning_content`
and `tool_calls` from the assistant message when sending back the tool result.
Muse Xhigh is a request setting on the same NVFP4 checkpoint. Use
`reasoning_effort: "xhigh"` for clients that set the field explicitly.

Model revisions are pinned, while official SGLang, vLLM, and llama.cpp runtime
tags deliberately follow their newest compatible published images. Profiles
can select an official model-specific compatibility tag when support has not
yet reached the shared latest image. Each install resolves the selected runtime
tag to an immutable digest before starting the service.

The W4AFP8 checkpoint is a community quantization of GLM-5.2. It is not the
full-precision or official FP8 checkpoint. The model card reports roughly 440
GB of files and about 410 GB of GPU memory for weights. The first installation
can therefore take a long time while the exact revision is downloaded, and the
first service start must then load those weights onto the GPUs.

The `glm-5.2-w4a16` checkpoint is also a community quantization. Its model card
reports a 388 GB compressed-tensors checkpoint designed for vLLM, with INT4
weights and BF16 activations, and says it fits on one 8×A100 80 GB node. Its
profile uses a smaller initial context window to preserve KV-cache headroom,
disables Hopper-only vLLM kernel paths, and enables GLM reasoning and tool-call
parsing. The repository checks validate the generated configuration; full
throughput and quality validation still requires matching hardware.

The `glm-5.3-flash-fp8` profile uses Z.ai's official native FP8 checkpoint and
the dedicated official vLLM compatibility image required while integration is
new. The checkpoint contains about 306 GiB of weights, and the vLLM recipe
specifies at least 386 GB of aggregate GPU memory before runtime and KV-cache
headroom. The profile therefore starts with eight 80 GB Hopper-or-newer GPUs,
checks both per-GPU and aggregate memory, and uses a conservative 32,768-token
context rather than advertising the model's one-million-token architectural
maximum as an immediately safe operating point. Reasoning and automatic tool
calling are enabled; optional MTP speculative decoding remains disabled for the
first correctness baseline.

Current checkpoint and deployment details are available from the
[official model](https://huggingface.co/zai-org/GLM-5.3-Flash) and
[official vLLM recipe](https://recipes.vllm.ai/zai-org/GLM-5.3-Flash).

The `qwen38-flash-next-fp8` profile uses Qwen's official FP8 checkpoint and
the dedicated vLLM compatibility image. The checkpoint is about 172.8 GiB,
while the documented Hopper configuration uses expert parallelism across an
eight-GPU H200-class node. The profile keeps the native 262,144-token context
at a conservative 32,768 tokens initially so weights, runtime state, and KV
cache have clear headroom. Reasoning and automatic tool calling are enabled;
MTP speculative decoding and embedding-table CPU offload remain disabled for
the first correctness baseline.

The three Flash-Next Unsloth profiles use exact ordered shard lists from one
pinned GGUF revision. llama.cpp can divide work between GPU and host memory,
so these profiles make the model available on smaller GPUs backed by 96–128
GiB of system memory. `UD-Q4_K_XL` prioritizes quality, `UD-IQ4_XS` reduces the
footprint to about 87.2 GiB, and `UD-Q3_K_XL` reduces it to about 83.8 GiB.
They use llama.cpp's embedded Jinja template, reasoning extraction, and
authenticated OpenAI-compatible API. Vision projection and MTP are not part of
this initial text-and-tools baseline.

Flash-Next is released under the Qwen Community License 1.0 rather than Apache
2.0. Its terms require a separate Qwen license for specified commercial Model
as a Service and AI Work Assistant uses. Operators must review and accept the
checkpoint license, and obtain any required commercial rights, before serving
either the official or Unsloth-derived profiles.

Current details are available from the
[official FP8 model](https://huggingface.co/Qwen/Qwen3.8-Flash-Next-FP8),
[official vLLM recipe](https://recipes.vllm.ai/Qwen/Qwen3.8-Flash-Next),
[Unsloth GGUF repository](https://huggingface.co/unsloth/Qwen3.8-Flash-Next-GGUF),
and [Qwen Community License](https://huggingface.co/Qwen/Qwen3.8-Flash-Next-FP8/blob/main/LICENSE).

These are conservative defaults, not a GPU product allowlist. GPU count,
optional name matching, per-GPU and aggregate memory floors, host-memory floor,
storage, context length, and compatible runtime can be overridden. Multiple
GPUs should be mutually compatible and have similar memory. The operator
remains responsible for validating performance and quality after changing
profile floors.

The Qwen profiles configure Qwen reasoning and tool-call parsing for SGLang and
vLLM. The GGUF profiles run llama.cpp with its embedded Jinja template,
reasoning extraction, GPU offload, a protected Unix socket, and the same
authenticated OpenAI-compatible API. GGUF vision projection is not installed
in this initial text-and-tools deployment path.

Checkpoint details and published sizes are available from the
[official BF16 model](https://huggingface.co/Qwen/Qwen3.8-27B),
[official FP8 model](https://huggingface.co/Qwen/Qwen3.8-27B-FP8), and
[Unsloth Qwen3.8 guide](https://unsloth.ai/models/qwen3.8-27b).

The DeepSeek V4 native profiles configure the dedicated DeepSeek-V4 reasoning,
tool-call, and tokenizer modes required by the model's non-Jinja message
encoding. The 0731 checkpoint is preferred for its stronger agent behavior;
the unversioned official checkpoint is commonly called 0423 and remains the
conservative 8×H100 path. Both expose the same authenticated OpenAI-compatible
API. The GGUF profiles use exact Unsloth shard lists and llama.cpp, allowing
GPU plus host-memory offload on systems that cannot run the native checkpoint.
They are compatibility paths rather than promises of production throughput on
a single small GPU.

The 0731 repository includes DSpark speculative weights, but the built-in
profile leaves speculative decoding disabled for its first correctness and
quality baseline. It can be exposed as a separate reviewed profile after
matching-hardware validation instead of being silently enabled here.

Checkpoint details and published deployment guidance are available from the
[official 0731 model](https://huggingface.co/deepseek-ai/DeepSeek-V4-Flash-0731),
[official preview model](https://huggingface.co/deepseek-ai/DeepSeek-V4-Flash),
[SGLang DeepSeek-V4 cookbook](https://docs.sglang.io/cookbook/autoregressive/DeepSeek/DeepSeek-V4),
and [Unsloth 0731 GGUF repository](https://huggingface.co/unsloth/DeepSeek-V4-Flash-0731-GGUF).

## Before installation

The host must already have:

- Ubuntu 24.04 LTS on x86_64.
- A working NVIDIA driver. The installer checks for at least 580.82.07
  with SGLang, 580.95.05 with vLLM, or 570.26.00 with llama.cpp. It also checks
  CUDA visibility inside the freshly pulled image.
- An existing mounted data directory meeting the selected profile. The installer
  creates cache subdirectories but never formats, partitions, or mounts a disk.
  The directory and every ancestor must be canonical paths owned by root and
  not writable by group or other users; this prevents a local user from
  redirecting privileged writes through links or replaceable parent paths.
- At least 80 GiB free in Docker's data root, normally `/var/lib/docker`, for
  runtime image layers. Old runtime images are not removed automatically.
- Outbound HTTPS access to Ubuntu, NVIDIA, Docker Hub, and Hugging Face.
- Access to the selected Hugging Face model repository. For gated SGLang or
  vLLM checkpoints, obtain access and provide a read token with
  `--hf-token-file`. GGUF downloads require a public checkpoint.
- A firewall appropriate for the chosen listen address.

Clone and inspect a tagged release before running it. Start with the read-only
preflight:

```bash
sudo chown root:root /mnt/llm-data
sudo chmod 0755 /mnt/llm-data
./install.sh --profile glm-5.2-w4afp8 \
  --data-dir /mnt/llm-data --check-only
```

For the GLM-5.2 W4A16 checkpoint, select its model profile during preflight:

```bash
./install.sh --profile glm-5.2-w4a16 \
  --data-dir /mnt/llm-data --check-only
```

For a 48 GB Ada/Hopper GPU, preflight the recommended official Qwen FP8
profile:

```bash
./install.sh --profile qwen38-fp8 --data-dir /mnt/llm-data --check-only
```

For a 24 GB GPU, use the recommended Unsloth Q4 GGUF profile:

```bash
./install.sh --profile qwen38-unsloth-gguf-q4 \
  --data-dir /mnt/llm-data --check-only
```

For Flash-Next, select either the official multi-H200 FP8 baseline or one of
the host-offloaded Unsloth profiles:

```bash
./install.sh --profile qwen38-flash-next-fp8 \
  --data-dir /mnt/llm-data --check-only
./install.sh --profile qwen38-flash-next-unsloth-gguf-q4 \
  --data-dir /mnt/llm-data --check-only
```

## Install

To install Muse Spark Open, request access from the
[official checkpoint page](https://huggingface.co/meta-models/Muse-Spark-Open-816B-A42B-NVFP4)
and put a read token authorized for that repository in a protected file
containing one line. Pass the file path on every installation or rerun:

```bash
sudo ./install.sh --profile muse-spark-open-nvfp4 \
  --data-dir /mnt/llm-data --hf-token-file /secure/path/hf-token
```

The token is read only for the model download and is separate from the
service API key. Hardware preflight with `--check-only` can run before
Hugging Face grants access.

The selected model listens only on the machine itself unless a different
listen address is explicitly supplied:

```bash
sudo ./install.sh --profile glm-5.2-w4afp8 --data-dir /mnt/llm-data
```

To install the W4A16 checkpoint, select its model profile. It automatically
chooses the pinned checkpoint, vLLM, matching hardware checks, and a
32,768-token context:

```bash
sudo ./install.sh --profile glm-5.2-w4a16 --data-dir /mnt/llm-data
```

Install Qwen3.8 FP8 or Unsloth Q4 GGUF in the same way:

```bash
sudo ./install.sh --profile qwen38-fp8 --data-dir /mnt/llm-data
sudo ./install.sh --profile qwen38-unsloth-gguf-q4 --data-dir /mnt/llm-data
```

Install the official Flash-Next FP8 checkpoint or a smaller Unsloth GGUF:

```bash
sudo ./install.sh --profile qwen38-flash-next-fp8 --data-dir /mnt/llm-data
sudo ./install.sh --profile qwen38-flash-next-unsloth-gguf-iq4 \
  --data-dir /mnt/llm-data
```

Install the preferred native DeepSeek V4 release or its broadly compatible Q4
GGUF profile:

```bash
sudo ./install.sh --profile deepseek-v4-flash-0731 --data-dir /mnt/llm-data
sudo ./install.sh --profile deepseek-v4-flash-0731-unsloth-gguf-q4 \
  --data-dir /mnt/llm-data
```

The native 0423 profile defaults to eight 80 GB Hopper GPUs. GGUF profiles
default to one GPU with host-memory offload; use `--gpu-count` and the matching
memory overrides to make all GPUs on a larger host available to llama.cpp.

To make the API available on a trusted local network, bind all IPv4 interfaces
and restrict the API port in the host or network firewall:

```bash
sudo ./install.sh \
  --profile qwen38-fp8 \
  --data-dir /mnt/llm-data \
  --listen-address 0.0.0.0 \
  --port 8000
```

The installer is idempotent: re-running the same model ID and exact commit
refreshes software and configuration while preserving and crediting only that
revision's dedicated cache and the existing API key. Interrupted downloads can
resume from that cache. Switching models or revisions does not credit old
snapshots toward the new storage requirement. To supply your own
key, put one URL-safe value of 32–256 characters in a protected file:

```bash
sudo ./install.sh \
  --profile qwen38-fp8 \
  --data-dir /mnt/llm-data \
  --api-key-file /secure/path/api-key
```

Multi-token prediction (MTP) speculative decoding is deliberately disabled for
the initial baseline. It can be enabled explicitly with `--enable-mtp` for the
`glm-5.2-w4afp8` profile after the baseline deployment has been measured and
verified. It is not enabled for `glm-5.2-w4a16`.

The installer intentionally does not force FP8 KV cache on H100. An
[upstream report](https://huggingface.co/PhalaCloud/GLM-5.2-W4AFP8/discussions/3)
for this exact GPU family and SGLang version shows corrupted output when FP8 KV
is forced without scaling factors, while SGLang's automatic BF16 path produces
correct output.

## Other models and runtimes

Select a custom model with a pinned Hugging Face revision. The served name is
derived from the model name unless it is set explicitly:

```bash
sudo ./install.sh \
  --profile <compatible-profile> \
  --data-dir /mnt/llm-data \
  --model <organization/model> \
  --model-revision <full-commit-sha> \
  --served-model-name <api-model-name>
```

The selected profile supplies the runtime and model-specific behavior. To use
the latest official vLLM image with a compatible profile:

```bash
sudo ./install.sh \
  --profile qwen38-fp8 \
  --data-dir /mnt/llm-data \
  --runtime vllm \
  --model <vllm-compatible-model> \
  --model-revision <full-commit-sha> \
  --served-model-name <api-model-name>
```

The Qwen BF16, FP8, and NVFP4 profiles accept either SGLang or vLLM. For
example:

```bash
sudo ./install.sh --profile qwen38-fp8 --runtime vllm \
  --data-dir /mnt/llm-data
```

Unsloth's BF16 and FP8 mirrors can reuse the corresponding Qwen behavior
profile with an explicit pinned revision. They do not need duplicate installer
logic. The INT4 profile deliberately requires `--model` and
`--model-revision`; newly uploaded community quantizations are not silently
promoted to built-in profiles.

Custom model revisions must be full 40-character lowercase commit hashes so a
rerun cannot silently download different code or weights. Mutable values such
as `main` and release tags are rejected. Custom repository code is disabled
unless `--trust-remote-code` is explicitly provided.

Additional runtime-specific options can be supplied in a root-controlled text
file with one complete argument per line, for example:

```text
# /secure/path/runtime.args
--dtype
bfloat16
```

Pass it with `--runtime-args-file /secure/path/runtime.args`. The installer
rejects arguments that would override its model identity, binding,
authentication, parallelism, or context controls.

The `PhalaCloud/GLM-5.2-W4AFP8` checkpoint cannot currently be selected
with vLLM. Its model card says the W4AFP8 layout is SGLang-specific and untried
on vLLM. The official GLM-5.2 FP8 checkpoint supports vLLM 0.23.0+, but it does
not fit on an 8×H100 80 GB node. The installer therefore fails early for the
unsafe checkpoint/runtime combination instead of launching an unverified
deployment.

The built-in `glm-5.2-w4a16` checkpoint is vLLM-only. Its profile adds BF16
compute, `glm45` reasoning parsing, `glm47` tool-call parsing, and automatic
tool choice for OpenAI-compatible clients. An explicit `--runtime sglang` with
that checkpoint is rejected. A custom model can still combine
`--profile glm-5.2-w4a16` with its own pinned revision and runtime when the
operator has verified that combination.

A runtime image may require a newer driver than the installer's preflight
minimum. The installer checks GPU access inside the selected image before it
creates the service. Check the image requirements when changing profiles or
refreshing a runtime tag.

If Docker Engine is already installed, the installer preserves it instead of
installing Ubuntu's `docker.io` package over it. Existing Docker must use the
normal `docker.service` systemd unit. Enabling the NVIDIA runtime may require
one Docker restart; the installer refuses that restart while unrelated
containers are running.

## Connect an OpenAI-compatible client

Read the generated API key on the server:

```bash
sudo cat /etc/opsrabbit-llm/api-key
```

List models from the server itself:

```bash
sudo curl --fail \
  --config /etc/opsrabbit-llm/curl.conf \
  http://127.0.0.1:8000/v1/models
```

Use these client values:

- Base URL: `http://<private-host>:8000/v1`
- Model: the exact served name shown at the end of installation or returned
  by `/v1/models`. The default for each profile is its `PROFILE_SERVED_MODEL_NAME`.
- API key: the value in `/etc/opsrabbit-llm/api-key`

An illustrative OpsRabbit provider record is available at
[`examples/opsrabbit-provider.json`](examples/opsrabbit-provider.json). Match
the exact field names to the OpsRabbit version you are running.

## Operate and verify

```bash
sudo opsrabbit-llm-healthcheck
sudo opsrabbit-llm-healthcheck --chat
sudo systemctl status opsrabbit-llm.service
sudo docker logs -f opsrabbit-llm-server
sudo journalctl -u opsrabbit-llm.service -f
```

The normal health check verifies `/health` and `/v1/models`. The optional chat
check sends a small completion request.

For a disposable deployment, run the opt-in test from this checkout with
the installed profile name. It sends three inference requests to the local
service and can consume GPU capacity. It checks a streamed calculation,
separate reasoning, a structured tool call and the answer after a simulated
tool result. It never executes the requested tool.

```bash
sudo ./tests/live_profile_test.sh qwen4-35b-a3b-unsloth-gguf-q4
```

Repeat for each runtime and quantization under evaluation. Before promoting
a community quantization, also compare representative task results with the
original checkpoint. Record the model revision, runtime digest, hardware and
results. The smoke test alone does not measure model quality or throughput.

To remove the service and proxy while preserving downloaded model data:

```bash
sudo ./uninstall.sh
```

## Security boundaries

- The default endpoint is `127.0.0.1:8000`.
- Bearer authentication is enforced by both nginx and the model server. The
  SGLang backend is published only on host loopback. vLLM uses a protected Unix
  socket because its non-OpenAI maintenance routes are not covered by its API
  key. nginx owns the configurable client-facing address and exposes only the
  permitted routes. Generated credential files and nginx configuration are
  readable only by root.
- nginx exposes only `/health` and `/v1/*`. SGLang administrative endpoints
  remain blocked at the proxy and require a separate root-only backend
  credential even from localhost. vLLM and llama.cpp use protected Unix
  sockets behind nginx.
- SGLang informational argument logging is disabled because current releases
  include authentication fields in their startup argument dump. Warnings and
  errors remain available through the service journal.
- TLS is not configured. Use localhost, a trusted private network, or place a
  TLS-terminating proxy in front of the endpoint.
- Binding `0.0.0.0` does not create a firewall rule. Restrict port 8000 to the
  exact private network or clients that need it.
- Profiles that enable `--trust-remote-code` are explicitly marked in their
  catalog files. Review those pinned repositories before deployment and update
  pins deliberately. Custom models require an explicit
  `--trust-remote-code` choice.
- Do not commit API keys, cloud credentials, SSH keys, or Hugging Face tokens.
- The Hugging Face token goes to the temporary downloader through standard
  input. It is not saved in the install configuration or passed to the
  serving container. Restrict the token to read access to the selected model.
- Keep the model data directory root-owned and do not make its top-level cache
  directories writable by unprivileged users.

See [SECURITY.md](SECURITY.md) for reporting vulnerabilities.

## Reproducibility and updates

The built-in model commits and hardware requirements are stored in small files
under [`profiles/`](profiles/README.md); shared runtime settings and the minimum
NVIDIA Container Toolkit package version are in [`lib/common.sh`](lib/common.sh).
Runtime tags intentionally track `lmsysorg/sglang:latest`,
`vllm/vllm-openai:latest`, and the official llama.cpp `server-cuda` tag. During
installation,
the selected tag is pulled and resolved to the exact immutable digest stored in
`/etc/opsrabbit-llm/install.conf`. The running service stays on that digest
until the installer is rerun, when it deliberately refreshes to the newest
runtime.

Pins are intentional. Test model or runtime upgrades on a disposable host and
submit them through a pull request with updated evidence and validation.

## Add a future model

Adding a model does not require changing the installer or launcher when its
runtime is already supported. Copy the closest file under `profiles/`, set the
pinned model revision and capability requirements, add runtime arguments to
the profile arrays, and run validation. The complete profile contract and
review checklist are in [`profiles/README.md`](profiles/README.md).

## Local repository validation

No GPU or model download is required for repository checks:

```bash
./scripts/validate.sh
```

This runs ShellCheck, Bash syntax checks, unit tests for preflight validation,
and command-line help smoke tests. GitHub Actions runs the same validation for
future pull requests.

## License

The scripts and documentation in this repository are licensed under the
[Apache License 2.0](LICENSE). Model checkpoints and
third-party packages have their own licenses and release-specific terms;
review and accept those separately before deployment. In particular,
Qwen3.8-Flash-Next and its Unsloth derivatives use the Qwen Community License
1.0 and are not covered by this repository's Apache 2.0 license.
