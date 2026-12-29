# Results

The files here feed the tables in the README.

| File | What it is | How it was produced |
|---|---|---|
| `wide-check-2026-12-28.md` | The comparison of the GSQ-RCO-IQ3_XXS recipe against the UD-IQ4_XS arm, the Universal DFlash2 drafter and Basalt 0.12.0 | Same prompts and hardware, single armed runs |
| `wprobe-gsq-rco-iq3-xxs.json` | Sampled decode, this recipe (engine 0.1.94, GSQ-RCO-IQ3_XXS pack) | `wprobe.py gsqT` on the 2026-12-28 config |
| `wprobe-gsq-rco-iq3-xxs-confirm.json` | Confirmation run of the same config after the served id was restored to the stock build name | `wprobe.py adopted` |
| `wprobe-gsq-launch-preset.json` | The stock `strata launch` GSQ preset (Q8_0 PLE, prefill 4096, default cache, no env block) | `wprobe.py gsq` |
| `wprobe-ud-iq4-xs.json` | The UD-IQ4_XS arm baseline | `wprobe.py base` |
| `wprobe-ud-iq4-xs-universal-drafter.json` | Universal Qwen4 DFlash2 stage 1 (BF16 pack, draft-conf 0.45, spec 8) on the UD-IQ4_XS arm | `wprobe.py D1b` |
| `wprobe-basalt-nvfp4-262k.json` | Basalt 0.12.0 with the SC117 abliterated NVFP4 pack, 262,144 context | `wprobe.py b262` |
| `wprobe-basalt-nvfp4-1m.json` | Basalt 0.12.0, 1,048,576 context, `--kv int8 --kv-resident 65536` | `wprobe.py b1m` |
| `needles-2026-12-28.txt` | Needle results on this recipe at 300,068 and 875,738 tokens | `scripts/needle.py` |
| `verify-v1.0.0.md` | Contract + 60K needle run on this recipe | `scripts/verify.sh` |

The probe JSON files are the `wprobe.py` records with the generated answer snippets (the `head` field) removed. Each request keeps its prompt length, prompt/reuse counts, generated tokens, timings, draft acceptance (Strata arms), sha256 prefix of the reply text, and finish reason. `wprobe.py` sends the same prompts, seeds and sampling as `scripts/sampled-probe.py` (the bench, code, Ari-style and deep groups) plus the temperature 0 essay; the deep group reads a 177,726-token document with the same question used in the UD-IQ4_XS record.

The quality and panel numbers in `wide-check-2026-12-28.md` come from a private 61-case harness and the fixed low-effort panel (MMLU 50, GPQA 30, HumanEval 20, AIME 10, BFCL 30); their raw logs are not included here.
