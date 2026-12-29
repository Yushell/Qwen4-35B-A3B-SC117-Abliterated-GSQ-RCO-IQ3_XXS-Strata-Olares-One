#!/bin/sh
# Prepare the model data for the engine with Strata's own Qwen4 build catalog.
#
# Run after scripts/fetch-weights.sh placed the big files. The launcher checks
# or downloads the remaining files (the MTP GGUF and any missing shard), builds
# trunk40-GSQ-RCO-IQ3_XXS-abliterated.gguf (qwen4_split_gguf.py) and the pack
# (iq_pack.py) under the data folder, then starts a temporary launch preset.
# Stop the preset, then install the config and the unit from this repo.
set -eu
STRATA="${STRATA_BIN:-strata}"

"$STRATA" models explain GSQ-RCO-IQ3_XXS-abliterated --family qwen4-35b-a3b
"$STRATA" launch --family qwen4-35b-a3b --model GSQ-RCO-IQ3_XXS-abliterated \
    --context 1m --kv int8 --vision on --parallel 1 --drafting dflash2 \
    --effort high --tune skip --access local --port 8001 --no-tui --yes \
    --save-preset qwen4-gsq-prep

echo ""
echo "Model data prepared. Stop the temporary launcher:"
echo "  $STRATA launch --stop --preset qwen4-gsq-prep"
echo "Then install config/strata-qwen4-gsq-abliterated-1m.json and the unit (README)."
