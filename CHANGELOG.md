# Changelog

## v1.2.0 · 2026-12-30

- Updated to **Strata 0.2.47** (Control 0.1.99, Qwen4 engine 0.1.99): `strata update --yes` (Control then engines; feed sequence 173); config `cwd` -> `control/0.1.99`, `vision.exe` -> q4_lite engine 0.1.99. Unit supervisor `CONTROL_DIR` and its comment moved to `control/0.1.99` as well (the supervisor pins the control folder; the config `cwd` alone does not cover it). No tuning change: 1M context, DFlash2, kv-resident 32768, IQ4_NL PLE, prefill 8192, conversation cache and the env block stay.
- Measured on the pair (same `sampled-probe.py`, same seeds, same hour): explain **269.0** vs 262.0 t/s (+2.7 %), code **329.1** vs 316.8 (+3.9 %), greedy essay **456.0** vs 506.5 t/s (-10.0 %; the essay text changed, accepted drafts per window 4.24 -> 3.72 while ms/win 8.37 -> 8.17); 60K needle prefill 8,897 vs 8,982 t/s, decode 238.1 vs 244.8 (-2.7 %); contract `prefill_decode` 8,270.4 t/s / 277.5 t/s. Replies are not byte-identical to 0.1.97 (new kernels; all probe text hashes changed).
- Fixed panel (low effort, T=0): MMLU 50 0.86 (=), GPQA 30 0.867 (was 0.933; 12-23 baseline 0.833), HumanEval 20 0.94 (was 0.95), AIME 10 0.90 (was 0.80), BFCL 30 0.933 (=): total 4.50 vs 4.476, within noise. Vision OCR exact `BLUE-FALCON-42` (0.2.47 includes the Qwen4 bicubic/no-padding image resizer fix).
- Verify: `scripts/verify.sh` contract ALL_PASS and 60K needle PASS (FALCON-NEBULA-7391, 6.8 s).
- Details and rollback: `results/2026-12-30-strata-0.2.47-window.md`.


## v1.1.0 · 2026-12-30

- Control moved to **0.1.98** and vision to engine **0.1.97**; lane engine is 0.1.97 (Strata 0.2.46). No tuning change; 1M context, DFlash2, kv-resident 32768, IQ4_NL PLE and the env block stay.
- Improvement window: tested kv-resident 131072, 512K context, Q8_0 PLE, env defaults and `STRATA_KQP_PARALLEL=0`; none beat the current config on sampled or deep decode, so all reverted. `--spec 8` is not accepted via EXTRA_ARGS. Details: `results/2026-12-30-strata-0.2.46-window.md`.
- Final verify: contract ALL_PASS and 60K needle PASS on engine 0.1.97.

## v1.0.0 · 2026-12-28

- Initial release: serving recipe for Qwen4-35B-A3B on an Olares One served by Strata 0.1.94 q4_lite (Control 0.1.94) from the **SC117 abliterated GSQ-RCO-IQ3_XXS** pack at the full 1,048,576 context, with DFlash2 drafting, CPU vision and an OpenAI-compatible API on `:8001`.
- The pack: SC117 `Qwen4-35B-A3B-abliterated-GSQ-RCO-GGUF` shard 1 (15.54 GB, 3.25 bpw trunk) prepared into the 40-block trunk view (15.05 GB) and the q4_lite pack (dense.bin 1,868,714,496 bytes, 901 tensors) by Strata's own Qwen4 GSQ-RCO install (`qwen4_split_gguf.py`, `iq_pack.py --compat-bf16`). The measured config names the 11.52 GB Unsloth IQ4_NL PLE shard with `--ple-gguf`; the stock launcher pins the 21.76 GB Q8_0 PLE shard, which the install checks.
- Measured against the same lane on the SC117 UD-IQ4_XS pack (2026-12-28, same prompts, seeds and config): bench 248.9 to **269.3 t/s**, code 306.1 to **328.6**, Ari-style 250.0 to **265.6**, 177K deep session 269.2 to **344.6**, greedy temperature 0 475.6 to **487.7**; VRAM free at load 1,286 to **6,608 MiB**. Quality held or improved: core 35/36 (33/36), deep 20/22 (21/22 with one harness wording miss on each side), agentic 3/3 (2/3), fixed panel GPQA 0.933 (0.833) with MMLU, HumanEval, AIME and BFCL equal.
- Config: the flags and env block tuned on the UD-IQ4_XS arm (prefill 8192, `--kv-resident 32768`, 16-slot conversation cache with rewind-keep 4096 and spill persist, the sampled-speed `env` block, DFlash2 q4_0-selq4 with block-input) carried over; `model_name` stays `qwen4-35b-a3b-ud-iq4_xs` so the served id and `--vision` are retained. Vision needs `min_tokens: 1024` and `max_tokens: 1024`.
- Tested and not adopted: the Universal Qwen4 DFlash2 Strata packs (BF16, 416 MB; bench 242.2 vs 248.9, code 294.9 vs 306.1, greedy 435.5 vs 475.6, same acceptance and same text hashes, so the larger drafter costs more per window); the stock `strata launch` GSQ preset defaults (bench 242.9, code 282.0; prefill 4096, Q8_0 PLE, 4-slot default cache, no `env` block, vision 300 tokens without `min_tokens` read `BLUE-36-GOON-29`); Basalt 0.12.0 with the SC117 NVFP4 abliterated pack (faster: bench 302.9, code 358.8, deep 321.0, greedy 650.9, prefill 13,414 to 19,112 t/s, 1M needles to 990,068 tokens, but quality dropped: HumanEval 17/20 vs 19/20, GPQA 0.80 vs 0.833, MMLU 0.84 vs 0.86, deep 17/22 vs 21/22).
- New `scripts/fetch-weights.sh` and `scripts/prepare-model.sh`; the existing contract, needle, sampled-probe, target-needle and bench probes carried over from the UD-IQ4_XS recipe.
- Records: `results/wide-check-2026-12-28.md` plus the raw `wprobe-*.json` files, needle transcript and a verify transcript.
