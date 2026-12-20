#!/usr/bin/env bash
set -euo pipefail
D="$(cd "$(dirname "$0")/textures" && pwd)"
for f in "$D"/item_*.png; do
 id=$(basename "$f")
 case "$id" in *diamond*|*emerald*|*prismarine*) cols=("#0e6570" "#197f89" "#2b9f9d" "#51d9cc" "#83f2e2" "#c5fff3" "#164e68" "#398caa");;
 *gold*|*apple*|*bread*|*carrot*|*cooked*) cols=("#75421d" "#9a5a25" "#bd792d" "#d99a3c" "#f0bd58" "#ffe18b" "#fff0b3" "#a96832");;
 *iron*|*bucket*|*minecart*|*rail*|*anvil*) cols=("#46535f" "#657583" "#8293a0" "#a7b6c0" "#d0d9de" "#f5ffff" "#91a0aa" "#75838f");;
 *coal*|*gunpowder*|*redstone*) cols=("#29232b" "#42333a" "#654047" "#8a3c3a" "#b64b43" "#e16b54" "#ffad77" "#9b252d");;
 *) cols=("#59402f" "#79533a" "#9c7049" "#bd9160" "#d9b27a" "#f0d49b" "#fff0c2" "#896a52");;
 esac
 magick "$f" -filter point \
  -fill "${cols[0]}" -draw 'point 6,6' -fill "${cols[1]}" -draw 'point 7,6' \
  -fill "${cols[2]}" -draw 'point 8,6' -fill "${cols[3]}" -draw 'point 9,6' \
  -fill "${cols[4]}" -draw 'point 6,7' -fill "${cols[5]}" -draw 'point 7,7' \
  -fill "${cols[6]}" -draw 'point 8,7' -fill "${cols[7]}" -draw 'point 9,7' \
  "$f"
done
printf 'Applied 8-tone material shading to %s item icons.\n' "$(find "$D" -maxdepth 1 -name 'item_*.png' | wc -l)"
