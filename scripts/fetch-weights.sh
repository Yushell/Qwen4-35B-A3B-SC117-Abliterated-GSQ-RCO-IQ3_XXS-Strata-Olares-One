#!/bin/sh
# Fetch the weight files this recipe names into a Strata data folder.
# Usage: STRATA_DATA=/var/lib/strata-data ./scripts/fetch-weights.sh
#
# The three big files are checked against their published SHA-256 values.
# The MTP GGUF, the mmproj and the expert profile are checked or made by the
# Strata launcher during `scripts/prepare-model.sh`; see the README.
set -eu

DATA="${STRATA_DATA:-/var/lib/strata-data}"
DEST="$DATA/models/qwen4-35b-a3b"
mkdir -p "$DEST"

fetch() {
    url="$1"; name="$2"; sha="$3"
    if [ -f "$DEST/$name" ] && printf '%s  %s\n' "$sha" "$DEST/$name" | sha256sum -c - >/dev/null 2>&1; then
        echo "ok $name"
        return 0
    fi
    echo "fetch $name"
    curl -L --fail --retry 3 -C - -o "$DEST/$name" "$url" ||
        aria2c -x8 -s8 -k1M -c -d "$DEST" -o "$name" "$url"
    printf '%s  %s\n' "$sha" "$DEST/$name" | sha256sum -c -
}

# 1. The abliterated trunk: SC117 GSQ-RCO IQ3_XXS shard 1 (15.54 GB).
fetch "https://huggingface.co/SC117/Qwen4-35B-A3B-abliterated-GSQ-RCO-GGUF/resolve/a2172b7ef252d1e0a0b533fe8dfb5d57c03cbc6f/Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-abliterated-00001-of-00002.gguf" \
    "Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-abliterated-00001-of-00002.gguf" \
    "8c10000e08a4c97def0fdddf0aeda3bb9c801c832eb256d56aee03c0b5e4b4f3"

# 2. The stock Q8_0 PLE table (21.76 GB): the second file the stock Strata
#    Qwen4 GSQ-RCO build pins. The launcher checks for it during setup.
fetch "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-Q6_K_XL/Qwen4-35B-A3B-UD-Q6_K_XL-00002-of-00002.gguf" \
    "Qwen4-35B-A3B-UD-Q6_K_XL-00002-of-00002.gguf" \
    "537fac733dd303202d4d13e517fd27eb0726b4e6452a45ae6540fa5db067ba0e"

# 3. The IQ4_NL PLE table (11.52 GB): the smaller table the measured config
#    in this repo names with --ple-gguf.
fetch "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf" \
    "Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf" \
    "419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4"

# 4. The BF16 vision projector (0.90 GB).
fetch "https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/mmproj-BF16.gguf" \
    "mmproj-BF16.gguf" \
    "db3ccef727493272bd338ca87a3e186caaf5fe442118de1c561f7e07ac15a70e"

echo "done: files are in $DEST"
