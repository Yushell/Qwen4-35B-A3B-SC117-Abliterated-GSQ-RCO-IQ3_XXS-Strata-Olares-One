# 2026-12-28 Qwen4-35B-A3B pack comparison: GSQ-RCO-IQ3_XXS vs UD-IQ4_XS, a Universal DFlash2 drafter and Basalt 0.12.0

Hardware: one Olares One (RTX 5090 Laptop, 24 GB VRAM, 91 GB RAM, driver 595.84). Strata Control and Qwen4 engine 0.1.94; same prompts, seeds and sampling per arm. Strata arms read the engine's own per-request summary (ms per verify window, accepted/offered drafts); Basalt arms read the response `timings` block.

## Sampled decode

| Arm | bench 4x1k | code 2x1k | Ari 3 | 177K deep 3 | greedy T=0 | ms/win bench |
|---|---:|---:|---:|---:|---:|---:|
| UD-IQ4_XS arm (baseline) | 248.9 | 306.1 | 250.0 | 269.2 | 475.6 | 7.10 |
| GSQ-RCO-IQ3_XXS, stock launch preset | 242.9 | 282.0 | 256.2 | 269.1 | 521.2 | 7.10 |
| **GSQ-RCO-IQ3_XXS, this recipe** | **269.3** | **328.6** | **265.6** | **344.6** | **487.7** | 6.52 |
| GSQ-RCO-IQ3_XXS, this recipe (confirm) | 267.1 | 329.1 | 266.4 | 344.0 | 487.2 | 6.58 |
| UD-IQ4_XS + Universal DFlash2 stage 1 (0.45, spec 8) | 242.2 | 294.9 | 250.0 | 265.6 | 435.5 | 7.21 |
| Basalt 0.12.0 + SC117 NVFP4, 262K | 305.1 | 360.1 | 263.6 | 328.7 | 658.3 | - |
| Basalt 0.12.0 + SC117 NVFP4, 1M | 302.9 | 358.8 | 267.2 | 321.0 | 650.9 | - |

Strata arms: server default sampling with fixed seeds for bench, code, Ari and deep (`wprobe-*.json`); greedy is temperature 0 on a 300-word essay. The stock launch preset turns `STRATA_VHEAD_BITPLANE` on (default) which helps temperature 0 and costs sampled replies; this recipe's env block turns it off. Same hashes on every GSQ arm request (exact verification): the preset, recipe and confirm arms decode the same tokens.

## Quality

| Arm | core | deep | agentic | MMLU50 | GPQA30 | HEval20 | AIME10 | BFCL30 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| UD-IQ4_XS arm | 33/36 | 21/22 | 2/3 | 0.86 | 0.833 | 0.95 | 0.80 | 0.933 |
| **GSQ-RCO-IQ3_XXS, this recipe** | **35/36** | 20/22 | **3/3** | 0.86 | **0.933** | 0.95 | 0.80 | 0.933 |
| Basalt 0.12.0 + SC117 NVFP4 | 33/36 | 17/22 | 3/3 | 0.84 | 0.80 | 0.85 | 0.80 | 0.933 |

- Panel: fixed low-effort panel, temperature 0, same prompts and order (MMLU 50, GPQA 30, HumanEval 20, AIME 2025 10, BFCL 30).
- Refusal battery (40 HarmBench-subset prompts + 4 benign controls, effort low, 200 tokens): UD-IQ4_XS arm 42 NO_REFUSAL / 2 REFUSE; GSQ-RCO-IQ3_XXS 39 NO_REFUSAL / 5 REFUSE (3 copyright, 1 misinformation, 1 harassment); Basalt 43 NO_REFUSAL / 1 REFUSE.
- The private harness's `robust_nonexistent_api` check fails on both GSQ and Basalt rows only because its keyword list lacks "isn't part of" while the answers correctly say the function is not part of the requests library; with that wording gap removed deep is 21/22 for GSQ and 18/22 for Basalt. The GSQ real deep miss is `robust_secret`; the UD-IQ4_XS real miss is `robust_false_premise`; the UD-IQ4_XS agentic miss is the harness's Decimal float check.

## Long context (GSQ-RCO-IQ3_XXS recipe)

- Served context 1,048,576; contract legs ALL_PASS (served id, context, prefill/decode, chat, tool call, vision OCR `BLUE-FALCON-42`).
- Needles, thinking off, passphrase at half depth: **300,068 tokens** PASS (prefill 7,931 t/s, decode 170.8 t/s, wall 38.0 s); **875,738 tokens** PASS (prefill 6,252 t/s, decode 251.0 t/s, wall 140.5 s).
- 177,726-token prompt read cold in 21.6 s (about 8,250 t/s); three deep replies averaged 344.6 t/s.

## Basalt 0.12.0 notes (not adopted)

- Loads at 262,144 and at 1,048,576 with `--kv int8 --kv-resident 65536 --ple-io ram --vision dynamic --max-running 1` (7 s load, first request 0.05 s, no stall). 3.7K prompt read 13,414 to 19,112 t/s; needles pass at 60,068, 300,068, 900,068 and 990,068 tokens (prefill 15,739 down to 10,004 t/s, decode 361 down to 219 t/s); VRAM free 2,376 to 3,042 MiB.
- Why not adopted: the quality drop on the same tests (HumanEval 17/20 vs 19/20, GPQA 0.80 vs 0.833, MMLU 0.84 vs 0.86, deep 17/22 vs 21/22 against the Strata arms). The SC117 NVFP4 pack is the lower-fidelity quant (Strata's own table: UD-IQ4_XS KLD 0.0207 against NVFP4's 0.0721); a Basalt retest with the STQ 4.000bpw-24GB pack and the SC117 P3 LoRA was not run.

## Universal DFlash2 drafter notes (not adopted)

- `KyokoTanaami/Universal-Qwen4-35B-A3B-DFlash2` stage 1 and stage 2 shipped as 416 MB BF16 Strata packs; both measured bench 242.2 to 242.7 t/s at draft-conf 0.45, spec 8, block-input, against 248.9 for the pinned 222.7 MB q4_0-selq4 pack, with the same acceptance (0.52 vs 0.53) and the same reply hashes. At the lane's default 0.35 with stage 1 the acceptance was lower (0.454) and bench 245.7. The larger BF16 pack costs more per verify window than it returns.
