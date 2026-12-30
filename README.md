# Qwen4-35B-A3B · SC117 abliterated GSQ-RCO-IQ3_XXS · Strata q4_lite on Olares One

A serving recipe for **Qwen4-35B-A3B** (35B MoE, 3B active, 1M native context, vision) on a single **Olares One** (RTX 5090 Laptop, 24 GB VRAM, 91 GB RAM). The checkpoint is the **SC117 abliterated GSQ-RCO-IQ3_XXS** tensor transplant (3.25 bits per weight), served by the **Strata 0.2.47** q4_lite shape (Control 0.1.99, engine 0.1.99) at the model's full **1,048,576 context**, with int8 KV streaming, DFlash2 drafting, CPU vision and an OpenAI-compatible API on `:8001`.
Updated 2026-12-30: Strata 0.2.47 (engine/Control 0.1.99) measured: sampled explain +2.7 % / code +3.9 %, greedy essay -10 % (new text), 60K needle decode -2.7 %; panel equal within noise; see `results/2026-12-30-strata-0.2.47-window.md` (tuning window on 0.1.97: `results/2026-12-30-strata-0.2.46-window.md`).

Everything here was measured on this hardware class in December 2026. The weights are not hosted here. This repo is the config, the unit, the probes and the measured record. The companion recipe for the same shape on the UD-IQ4_XS pack is [Qwen4-35B-A3B-SC117-Abliterated-UD-IQ4_XS-Strata-Olares-One](https://github.com/Yushell/Qwen4-35B-A3B-SC117-Abliterated-UD-IQ4_XS-Strata-Olares-One).

## Credits and attributions

Credit where it is due, all links:

- **The model**: [Qwen](https://huggingface.co/Qwen) publishes [Qwen4-35B-A3B](https://huggingface.co/Qwen/Qwen4-35B-A3B) (35B MoE, 3B active, 20.5B PLE n-gram table, vision, 1M native context, Apache-2.0).
- **The quantization method**: [ISTA-DASLab](https://huggingface.co/ISTA-DASLab) publishes the [Qwen4-35B-A3B-GSQ-RCO-GGUF](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF) builds, made with **GSQ** ([Gumbel-Softmax Quantization, arXiv:2604.18556](https://arxiv.org/abs/2604.18556)) and **RCO** ([Riemannian Constrained Optimization, arXiv:2605.00649](https://arxiv.org/abs/2605.00649)). The per-tensor allocation, the GSQ-RCO tensors and the Q8_0 PLE table originate with them.
- **The abliterated checkpoint**: [SC117](https://huggingface.co/SC117) publishes [Qwen4-35B-A3B-abliterated-GSQ-RCO-GGUF](https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-GSQ-RCO-GGUF) (Apache-2.0), the IQ3_XXS abliterated shard and the P3 tensor-transplant recipe. Its card notes the existing 11.52 GB Unsloth IQ4_NL PLE shard can be reused with these shards, which this recipe does.
- **The stock PLE tables and vision projector**: [unsloth](https://huggingface.co/unsloth) publishes [Qwen4-35B-A3B-GGUF](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF), the stock UD-IQ4_XS PLE shard (IQ4_NL), the UD-Q6_K_XL PLE shard (Q8_0) and the BF16 mmproj.
- **The engine**: [Niko1221/Strata](https://github.com/Niko1221/Strata) (MIT), the q4_lite shape, the Qwen4 GSQ-RCO build catalog and the control server. The official native pack line is [strata-engine/Qwen4-35B-A3B-Strata](https://huggingface.co/strata-engine/Qwen4-35B-A3B-Strata).
- **The DFlash2 drafter**: [RadixArk](https://huggingface.co/RadixArk) publishes [Qwen4-35B-A3B-Dflash2](https://huggingface.co/RadixArk/Qwen4-35B-A3B-Dflash2) (Apache-2.0), the block drafter packed into the 222.7 MB `q4_0` pack this config names.
- **The kernel lineage**: [ggml-org/ggml](https://github.com/ggml-org/ggml) and [llama.cpp](https://github.com/ggml-org/llama.cpp), whose kernels and file formats Strata builds on.
- **The benchmark**: [Yoosu-L/llmapibenchmark](https://github.com/Yoosu-L/llmapibenchmark).
- **The abliteration method**: the refusal-direction work cited by SC117, [Arditi et al., 2024](https://arxiv.org/abs/2406.11717), and the open abliteration community.

The full attribution list is at the end of this README.

## Results at a glance

| Metric | Result |
|---|---|
| Served id | `qwen4-35b-a3b-ud-iq4_xs` (one request at a time; the config keeps a stock build name, see The model-name quirk) |
| Engine | Strata **0.2.47** (Control 0.1.99, engine 0.1.99), q4_lite shape, sm_120, CUDA 13.0 (rows dated 2026-12-28 in this table were measured on 0.1.94; the 0.2.47 window is in `results/2026-12-30-strata-0.2.47-window.md`) |
| Context | **1,048,576**, the model's native window |
| Decode at normal temperatures, DFlash2 | **269.3 t/s** on a technical explanation (4 x 1,000 tokens), **328.6 t/s** on code (2 x 1,000), **265.6 t/s** on a 5K-system-prompt chat (3), **344.6 t/s** inside a 177,726-token session (3 x 900): server default sampling, fixed seeds, `scripts/sampled-probe.py` (engine 0.1.94, 2026-12-28) |
| Decode at temperature 0, DFlash2 | **487.7 t/s** on a 300-word essay prompt (2,642 tokens); the contract leg read 308 to 390 t/s on a 3,658-token prompt over four runs (2026-12-28) |
| Decode at depth | **344.6 t/s** average at a 177,726-token prompt (three seeds, 2026-12-28) |
| Prefill | **6,784 to 7,177 t/s** on 3,658 tokens; 177,726-token cold read **21.6 s** (about 8,250 t/s); 300,068 tokens at 7,931 t/s; 875,738 tokens at 6,252 t/s |
| Long context | Served context 1,048,576; contract passes at 1M; needles **exact at 300,068 and 875,738 tokens** (thinking off; the 875,738 prompt is 87 % of the window) |
| Tool calls | OpenAI `tool_calls` exact (`get_weather` on the contract) |
| Vision | OCR exact **`BLUE-FALCON-42`** with `vision.min_tokens: 1024` and `max_tokens: 1024` |
| Quality checks | 61-case harness: core **35/36**, deep **20/22** (21/22 with a harness keyword fix, see `results/wide-check-2026-12-28.md`), agentic **3/3**. Fixed low-effort panel: MMLU 50 **0.86**, GPQA 30 **0.933**, HumanEval 20 **0.95**, AIME 2025 10 **0.80**, BFCL 30 **0.933**. Refusal battery (44 prompts): 39 no refusal, 5 refusals (3 copyright, 1 misinformation, 1 harassment) |
| Weights | SC117 abliterated GSQ-RCO-IQ3_XXS shard 1 **15.54 GB** (3.25 bpw); trunk view **15.05 GB**; PLE tables: Unsloth IQ4_NL **11.52 GB** (named by the config) and Q8_0 **21.76 GB** (pinned by the stock launcher); mmproj **0.90 GB** |
| Pack | 901 tensors, dense.bin **1,868,714,496 bytes** |
| DFlash2 drafter | **222.7 MB** packed (`--q4_0 --q4_0-selector`), 106,299-token draft vocabulary |
| Host RAM while loaded | about **39.7 GiB** process-tree RSS on a fresh start (engine 38.5 GiB, vision 1.0 GiB, server 0.2 GiB) |
| GPU VRAM while loaded | **17,190 MiB** engine VRAM; **17,421 MiB** whole GPU of 24,463 MiB; **6,608 MiB free** at load |
| Expert cache | **10,240 of 10,240** slots, the complete 40 x 256 expert set |

## What the pack is

Qwen4-35B-A3B is a mixture of experts with 35B total parameters, 3B active per token, a 20.5B per-layer n-gram PLE table, a vision tower, an MTP head and a 1M-token native window.

The SC117 release is a tensor-transplanted abliteration of ISTA-DASLab's GSQ-RCO-IQ3_XXS build:

- **Shard 1** is the abliterated trunk: **15,537,914,144 bytes**, SHA-256 `8c10000e08a4c97def0fdddf0aeda3bb9c801c832eb256d56aee03c0b5e4b4f3`, from `SC117/Qwen4-35B-A3B-abliterated-GSQ-RCO-GGUF` at revision `a2172b7ef252d1e0a0b533fe8dfb5d57c03cbc6f`. The upstream ISTA-DASLab build is a 3.25 bits-per-weight per-tensor allocation (IQ types for the routed experts, per-layer type assignment); its card reports about 14.03 GB of weights on GPU plus a 1.02 GB token embedding. SC117's card describes the abliteration as a direct BF16 P3 re-quantization for the IQ3_XXS tier (the IQ3_S tier uses its corrected anchor-EF v2 route) and quotes its own refusal checks; those are the publisher's measurements and were not re-run here.
- **The PLE table**: the upstream GSQ-RCO builds ship the 20.5B n-gram table as a separate file. The stock Strata launcher pins the Q8_0 table, **21,760,487,616 bytes**, SHA-256 `537fac733dd303202d4d13e517fd27eb0726b4e6452a45ae6540fa5db067ba0e` (`unsloth/Qwen4-35B-A3B-GGUF`, `UD-Q6_K_XL/Qwen4-35B-A3B-UD-Q6_K_XL-00002-of-00002.gguf`). This recipe's config instead names the IQ4_NL table, **11,520,258,240 bytes**, SHA-256 `419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4` (`unsloth/Qwen4-35B-A3B-GGUF`, `UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf`); SC117's card notes this reuse. Both tables were measured only as part of a bundle of setting changes, not separately; see `What is not measured here`.
- **The mmproj** is the stock Unsloth BF16 vision projector, 902,822,144 bytes, SHA-256 `db3ccef727493272bd338ca87a3e186caaf5fe442118de1c561f7e07ac15a70e`.
- **The pack** is built from shard 1 by Strata's own Qwen4 GSQ-RCO install: a 40-block trunk view (`qwen4_split_gguf.py`, 15,051,128,128 bytes) and the q4_lite index (`iq_pack.py --compat-bf16`), 901 tensors and a 1,868,714,496-byte `dense.bin`. The conversion manifest is `config/conversions.json`.

## Why GSQ-RCO IQ3_XXS

The 3.25 bpw GSQ-RCO trunk is 15.05 GB against 20.52 GB for the UD-IQ4_XS trunk on the same model, which is what buys the extra headroom: 6,608 MiB free VRAM at the 1M window against 1,286 MiB on UD-IQ4_XS, on the same card and config. In the 2026-12-28 comparison (same prompts, seeds, engine and config) it measured faster sampled decode on every probe and equal or better quality on the house suites and the fixed panel (see the tuning section).

Everything else is the same q4_lite shape as the UD-IQ4_XS recipe: a 40-block trunk view, native experts read from the GGUF trunk, the PLE table from disk/RAM, and a separate CPU vision reader. All 10,240 expert slots stay resident.

DFlash2 drafting loads no MTP layer and takes 404 MiB instead of about 826, which is VRAM the expert cache would otherwise lose. The trade for the 1M window is the pinned KV RAM (the same `--kv-resident 32768` and `--conversation-spill-persist` settings as the UD-IQ4_XS recipe).

## Get the weights and build the pack

Prerequisites: Strata 0.2.47 installed with the q4_lite shape, CUDA 13.0, the `strata` CLI, about 66 GB of free disk (weights 49.7 GB, trunk view 15.05 GB, pack 1.8 GB), Pillow for the OCR leg, and the control component's Python at `control/0.1.99/python/bin/python3.12` (the recipe was first written on 0.1.94; the config's engine paths follow `control/<ver>` and `engine/<ver>`).

1. Fetch the big files (SHA-256 checked; curl with aria2c fallback):

```bash
STRATA_DATA=/var/lib/strata-data ./scripts/fetch-weights.sh
```

2. Prepare the pack with Strata's own Qwen4 GSQ-RCO install:

```bash
./scripts/prepare-model.sh
```

The launcher checks the files in `models/qwen4-35b-a3b/` (and fetches any small missing one: the MTP GGUF), writes the 40-block trunk view `trunk40-GSQ-RCO-IQ3_XXS-abliterated.gguf` and the pack `packs/qwen4-35b-a3b-gsq-rco-iq3_xxs-abliterated/` (`index.txt`, `native_experts.txt`, `dense.bin`, `compat-bf16.json`, `conversions.json`, `tokenizer/`), generates the uniform 40x256 expert profile and starts a temporary launch preset. Stop it with `strata launch --stop --preset qwen4-gsq-prep`.

The equivalent by hand: `strata models explain GSQ-RCO-IQ3_XXS-abliterated --family qwen4-35b-a3b` shows the target folder and pins; `strata launch --family qwen4-35b-a3b --model GSQ-RCO-IQ3_XXS-abliterated --context 1m --kv int8 --vision on --parallel 1 --drafting dflash2 --effort high --tune skip --access local --port 8001 --no-tui --yes --save-preset qwen4-gsq-prep` runs the install. The launcher pins the Q8_0 PLE table; the measured config below uses the IQ4_NL table (both sit in the same folder).

3. DFlash2 drafter (222.7 MB; Apache-2.0, [RadixArk/Qwen4-35B-A3B-Dflash2](https://huggingface.co/RadixArk/Qwen4-35B-A3B-Dflash2)): the launch above fetches and packs it when missing. To build it by hand:

```bash
python3 tools/dflash2_pack.py model.safetensors config.json \
  /var/lib/strata-data/dflash2/qwen4-35b-a3b-dflash2.q4_0-selq4.pack --q4_0 --q4_0-selector
```

Use the packer's `--mtp-draft-vocab` output (or `tools/mtp_qwen4_rt.py`) for the 106,299-token `draft_vocab.bin` beside the pack. `--draft-tap block-input` is the tap the Qwen4 drafter was trained against.

## Serve it

1. Put the config at `/opt/strata/qwen4-gsq-abliterated-1m.json` (`config/strata-qwen4-gsq-abliterated-1m.json`) and adjust paths to your install root. The reference box maps `/opt/strata` to `~/.local/share/strata/components` and `/var/lib/strata-data` to `~/Strata-data`. Create `/opt/strata/logs` or change the config's `log` to a writable path.
2. Copy the environment example to `~/.config/qwen4-gsq-abliterated.env` and adjust `STRATA_ROOT`, `CONFIG`, `PORT`, the VRAM and RSS floors.
3. Install the unit and supervisor:

```bash
install -m 755 unit/qwen4-gsq-abliterated.sh ~/.local/bin/qwen4-gsq-abliterated.sh
install -m 644 unit/qwen4-gsq-abliterated.service ~/.config/systemd/user/qwen4-gsq-abliterated.service
systemctl --user daemon-reload
systemctl --user enable --now qwen4-gsq-abliterated
loginctl enable-linger "$USER"     # start at boot, without a login
tail -f ~/.local/state/qwen4-gsq-abliterated/supervisor.log
```

4. Gate it. The OCR check needs Pillow (`pip install pillow`):

```bash
curl -s http://127.0.0.1:8001/health
curl -s http://127.0.0.1:8001/v1/models
LANE_URL=http://127.0.0.1:8001 ./scripts/verify.sh
```

The supervisor waits for `/health` `loaded: true` and a live engine child, then checks the engine's VRAM (floor 14,000 MiB) and the process tree's RSS (floor 32 GiB). The measured values at the 1M window are 17,190 MiB engine VRAM and about 39.7 GiB tree RSS. It also enforces a 23,900 MiB whole-GPU ceiling with two strikes.

The unit restarts the lane after any exit, with a back-off from 10 seconds to 5 minutes. `systemctl --user stop qwen4-gsq-abliterated` keeps it down until the next boot; `disable` keeps it down for good.

## Sessions that survive a restart

`--conversation-spill-persist` keeps saved conversations on disk, so a restart does not cost a long session its prompt. The setting was measured on the UD-IQ4_XS recipe on the same shape (177,726-token session back in 1.9 s after a clean stop and after a killed server, against 21.7 s to read it again); the same flags are in this config.

- **The saved files contain the conversations.** They are stored in `conversation-spill` under the data folder (`/var/lib/strata-data`), up to `--conversation-spill-mib` (128 GiB here). Give that folder mode 700, or drop the flag if nothing may stay on disk.
- **`--conversation-spill-idle-s 900`** saves a session after 15 idle minutes. The default is 20 seconds. A deep session is about 14 KB per token, so the default would rewrite gigabytes at every pause.
- **The stop order matters.** The engine writes unsaved sessions only when the server is stopped first and tells it to finish. The unit (`KillMode=mixed`) and the supervisor do that. With systemd's default, the engine gets the signal at the same moment and those sessions are lost.
- **The saved set belongs to one model and one set of engine settings.** Changing either starts it empty.
- **`--conversation-cache-slots 16`** (default 4) keeps more sessions in RAM. The RAM budget stays the same.

## The two vision settings

Vision needs both of these in the config's `vision` block:

```json
"max_tokens": 1024,
"min_tokens": 1024
```

The reader's CPU default is 300 tokens. At that budget the OCR reads `BLUE-INK` for a banner that says `BLUE-FALCON-42`; the stock `strata launch` preset for this build carries `max_tokens: 300` and no `min_tokens`, and read `BLUE-36-GOON-29` on the same image. With both values at 1024 the same image reads exactly.

The reader runs on the CPU (`"gpu": false`, 12 threads) because the engine holds most of the 24 GB card. Its process is about 1.0 GiB of RSS.

## The model-name quirk

The config's `model_name` must be a stock Qwen4 build name that Strata recognizes, in this recipe `qwen4-35b-a3b-ud-iq4_xs`. The pack is the GSQ-RCO abliterated weights; the served id is the stock name, which keeps existing clients on the same id.

If you set a custom name, `qwen4_family.build_of_model_name` returns `None`, `vision_ready` is false, and `qwen4_kind.extra_args` strips `--vision` before the engine starts. Image requests then return HTTP 400 with `this engine was started without --vision`. The log line about `images=1` is misleading; the actual check is the model name. Either keep the stock name or patch the family's name matcher if you need a distinct id.

## Notes and gotchas

- **One request at a time.** The lane is single-slot.
- **Measure with the sampling your clients use.** Strata 0.2.37+ turns `STRATA_VHEAD_BITPLANE` on by default on large Blackwell cards. It is a cheaper form of the output head, and every request above temperature 0 then runs the full head as well. On the explanation prompt that cost 10 % on the UD-IQ4_XS arm while temperature 0 probes mostly went up, so the config turns it off in its `env` block and adds four exact selection switches. The stock launch preset leaves it on: its greedy essay read 521.2 t/s against 487.7 here, while its sampled replies were slower (bench 242.9 against 269.3), because the preset also lacks this config's prefill 8192, 16-slot cache and env block.
- **The stock `strata launch` preset is not this recipe.** The preset also defaults to prefill 4096, the Q8_0 PLE table, a 4-slot default conversation cache with no rewind-keep or spill, and vision without `min_tokens`. Its measured arm is in `results/wide-check-2026-12-28.md`. This repo's config is the tuned one.
- **`--prefill 8192`** (carried from the UD-IQ4_XS tuning): a 32,469-token cold prompt went from 4,188 ms / 7,752 t/s at 4096 to 3,727 ms / 8,712 t/s at 8192 (+12.4%) on engine 0.1.89; `--prefill 16384` also boots but is no faster. Caveat: chunk rounding can change long-prompt outputs slightly; short probes stayed byte-identical, depth facts exact, contract ALL_PASS.
- **`--conversation-cache-rewind-keep 4096`** (carried): on an 81K-token, 3-turn probe the baseline parked twice and the returning turn cost 265.6 ms / 0.31 s; with the flag it parks 0 and costs 40.1 ms / 0.09 s for the same 81,069 reused tokens.
- **DFlash2 is the only drafter configured.** `drafting: dflash2`, `--draft-fallback none`, `--draft-tap block-input`. The MTP layer is not loaded. Raising `--draft-conf` above 0.35 raises acceptance and does not raise throughput (measured on UD-IQ4_XS; unchanged settings here).
- **No yarn scaling is needed at 1M.** The engine prints `--max-context 1048576 is past the model's trained context of 262144` and suggests yarn. That number is the engine's `orig_ctx` fallback for a GGUF with no rope keys, not this model's window: `qwen4exp.context_length` is `1048576` and the card says 1M native. Adding yarn would compress a native window and cost quality.
- **The conversation cache is sized automatically on 0.1.94.** Control computed 22,528 MiB on the 24 GB / 91 GiB reference box.
- **The expert profile is uniform 40x256.** The abliteration and the quant change do not change the router.
- **`TMPDIR` must be stable.** The supervisor forces `/tmp`; an inherited agent scratch directory that gets pruned will make every request fail.
- **No API key by default.** Keep `:8001` on a trusted LAN or tailnet, or set `STRATA_API_KEY` in the env file and restart.
- **One lane per GPU.**

## Tuning this lane

The 1M window, DFlash2 drafting, cache flags and `env` block were chosen by measured windows on the UD-IQ4_XS arm and carried over; the companion UD-IQ4_XS recipe records those windows. This release adds the 2026-12-28 pack comparison.

### 2026-12-28 pack comparison (v1.0.0)

Same prompts and seeds as the UD-IQ4_XS sampled record; engine 0.1.94. Strata arms: server default sampling with fixed seeds for bench, code, Ari and deep; greedy is temperature 0 on a 300-word essay. Basalt arms read the response `timings` block.

| Arm | bench 4x1k | code 2x1k | Ari 3 | 177K deep 3 | greedy T=0 | VRAM free at load |
|---|---:|---:|---:|---:|---:|---:|
| UD-IQ4_XS arm (baseline) | 248.9 | 306.1 | 250.0 | 269.2 | 475.6 | 1,286 MiB |
| GSQ-RCO-IQ3_XXS, stock launch preset | 242.9 | 282.0 | 256.2 | 269.1 | 521.2 | 6,412 MiB |
| **GSQ-RCO-IQ3_XXS, this recipe** | **269.3** | **328.6** | **265.6** | **344.6** | **487.7** | 6,608 MiB |
| GSQ-RCO-IQ3_XXS, this recipe (confirm run) | 267.1 | 329.1 | 266.4 | 344.0 | 487.2 | 6,608 MiB |
| UD-IQ4_XS + Universal DFlash2 stage 1 (0.45, spec 8) | 242.2 | 294.9 | 250.0 | 265.6 | 435.5 | 1,102 MiB |
| Basalt 0.12.0 + SC117 NVFP4 abliterated, 262K | 305.1 | 360.1 | 263.6 | 328.7 | 658.3 | 3,042 MiB |
| Basalt 0.12.0 + SC117 NVFP4 abliterated, 1M | 302.9 | 358.8 | 267.2 | 321.0 | 650.9 | 2,376 MiB |

- **GSQ-RCO-IQ3_XXS against UD-IQ4_XS**: bench +8.2%, code +7.4%, Ari +6.2%, deep +28%, greedy +2.5%. Bench ms per verify window 7.10 to 6.52 with the same tokens per window (1.77); deep ms per window unchanged at 8.77 but 3.01 tokens per window against 2.36 (acceptance 0.667 against 0.582).
- **Quality** (same suites): core 35/36 (was 33/36), deep 20/22 (was 21/22; GSQ's one real miss is `robust_secret`, UD's is `robust_false_premise`; the `robust_nonexistent_api` fail on GSQ is a harness keyword miss and the answer is correct), agentic 3/3 (was 2/3); fixed panel MMLU 0.86 / GPQA 0.933 / HumanEval 0.95 / AIME 0.80 / BFCL 0.933 against 0.86 / 0.833 / 0.95 / 0.80 / 0.933; refusal battery 39 no refusal + 5 refusals against 42 + 2.
- **Not adopted: the stock launch preset defaults.** Bench 242.9 against 269.3 and code 282.0 against 328.6; the vision block omits `min_tokens` and its OCR read `BLUE-36-GOON-29`. Its PLE table (Q8_0), prefill 4096, default cache and missing env block all changed together, so the PLE table itself was not isolated.
- **Not adopted: Universal Qwen4 DFlash2 (`KyokoTanaami/Universal-Qwen4-35B-A3B-DFlash2`).** Stage 1 and stage 2 ship as 416 MB BF16 Strata packs. At draft-conf 0.45 and spec 8 both read bench 242.2 to 242.7 against 248.9 for the pinned 222.7 MB `q4_0-selq4` pack, with the same acceptance (0.52 against 0.53) and the same reply hashes; at the lane default 0.35 stage 1 acceptance fell to 0.454. A custom pack named with `draft_model` starts at draft-conf 0.8 unless `--draft-conf` is pinned in `user_args`.
- **Not adopted: Basalt 0.12.0 with the SC117 abliterated NVFP4 pack.** It loads at 262,144 and at 1,048,576 with `--kv int8 --kv-resident 65536 --ple-io ram --vision dynamic --max-running 1` (7 s load, first request 0.05 s, no stall; needles pass at 60,068, 300,068, 900,068 and 990,068 tokens; 3.7K prefill 13,414 to 19,112 t/s) and decodes faster: bench 302.9, code 358.8, deep 321.0, greedy 650.9. Quality dropped on the same tests: HumanEval 17/20 against 19/20, GPQA 0.80 against 0.833, MMLU 0.84 against 0.86, deep 17/22 (18/22 with the harness wording fix) against 21/22, at equal AIME and BFCL. The NVFP4 pack is the lower-fidelity quant (Strata's table: UD-IQ4_XS KLD 0.0207 against NVFP4 0.0721); the STQ 4.000bpw-24GB pack plus the SC117 P3 LoRA is the untried route if that engine and speed matter.

## What is not measured here

- The 1M window at 100 % depth on this pack. The deepest probe read 875,738 tokens (87 % of the window); a code planted in the last thousand tokens is untested.
- The PLE table choice on its own. The measured config names the 11.52 GB IQ4_NL table; the stock launcher pins the 21.76 GB Q8_0 table. Only the two complete bundles were measured, not the two tables under one config.
- Exact long-prompt identity at `--prefill 8192`. Short probes, tool calls, vision and depth facts matched, but chunk rounding can change generated reasoning length on long prompts; it is a speed and quality trade-off, not bit-exact. The long-prompt chunk-rounding check was run on the UD-IQ4_XS arm, not re-run here.
- Long-run agent traffic and conversation-cache evictions on this pack. The cache flags come from the UD-IQ4_XS probe record.
- The house real-work capability gate.
- A broad image battery. Vision is checked with one OCR image.
- An engine A/B against llama.cpp or another runtime on these weights.
- The publisher's 100-prompt refusal audit; the refusal battery here is a 40-prompt HarmBench subset plus 4 benign controls at effort low and 200 tokens.
- A start at boot. The unit restarts the lane on exit; a reboot was not tested.
- Cold load time. The loaded footprint is recorded; the time from start to `loaded: true` was not separately recorded.
- General model quality. The 61-case harness and the panel are small, not a general benchmark.
- The GPU power limit. The card is firmware-capped at 150 W and `nvidia-smi -pl` is refused.
- The PLE table memory lock. `LimitMEMLOCK=infinity` was measured on UD-IQ4_XS and is not used.

## Credits

Every piece this work builds on, with links:

- **Qwen4-35B-A3B** (model, design, training, vision tower, MTP head): [Qwen](https://huggingface.co/Qwen) ([model card](https://huggingface.co/Qwen/Qwen4-35B-A3B), Apache-2.0).
- **GSQ and RCO, and the GSQ-RCO quantized builds**: [ISTA-DASLab](https://huggingface.co/ISTA-DASLab) ([Qwen4-35B-A3B-GSQ-RCO-GGUF](https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF)); [GSQ paper](https://arxiv.org/abs/2604.18556) (Dadgarnia, Tabesh, Nikdan, Helcig, Kurtic, Kleinegger, Alistarh); [RCO paper](https://arxiv.org/abs/2605.00649) (Helcig, Alistarh).
- **The SC117 abliterated GSQ-RCO checkpoint and the P3 tensor-transplant recipe**: [SC117](https://huggingface.co/SC117) ([abliterated GSQ-RCO-GGUF](https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-GSQ-RCO-GGUF), [abliterated UD-GGUF](https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-UD-GGUF), Apache-2.0).
- **The stock PLE shards (IQ4_NL and Q8_0) and the BF16 mmproj**: [unsloth](https://huggingface.co/unsloth) ([Qwen4-35B-A3B-GGUF](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF)).
- **Strata** (serving engine, control server, q4_lite shape, Qwen4 GSQ-RCO build catalog, pack tools): [Niko1221/Strata](https://github.com/Niko1221/Strata) by [Niko1221](https://github.com/Niko1221) (MIT). The official native pack line is [strata-engine/Qwen4-35B-A3B-Strata](https://huggingface.co/strata-engine/Qwen4-35B-A3B-Strata).
- **The DFlash2 block drafter**: [RadixArk](https://huggingface.co/RadixArk) ([Qwen4-35B-A3B-Dflash2](https://huggingface.co/RadixArk/Qwen4-35B-A3B-Dflash2), Apache-2.0), packed with Strata's own `tools/dflash2_pack.py`.
- **ggml and llama.cpp** (kernels and file formats): [ggml-org](https://github.com/ggml-org) ([ggml](https://github.com/ggml-org/ggml), [llama.cpp](https://github.com/ggml-org/llama.cpp), MIT).
- **llmapibenchmark** (the throughput tool): [Yoosu-L/llmapibenchmark](https://github.com/Yoosu-L/llmapibenchmark) (MIT).
- **The abliteration method**: [Arditi et al., "Refusal in Language Models Is Mediated by a Single Direction"](https://arxiv.org/abs/2406.11717), and the open abliteration community whose tools and evaluations SC117 credits.

**Licenses:** this repo's scripts, config, unit and notes are Apache-2.0 (see `LICENSE`). The Qwen4-35B-A3B weights, the SC117 abliterated weights, the stock PLE shards, the mmproj and the RadixArk DFlash2 drafter are Apache-2.0 at their sources. Strata is MIT; ggml and llama.cpp are MIT; llmapibenchmark is MIT. No weights are redistributed here.

Not affiliated with Qwen, SC117, ISTA-DASLab, Unsloth, Strata or any upstream author.

## Changelog

See [CHANGELOG.md](CHANGELOG.md).
