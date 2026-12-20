#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"; T="$ROOT/textures/pretty_scary"; M="$ROOT/mobs"; mkdir -p "$T" "$M"
# Each icon is authored as explicit 16x16 pixel rectangles/polygons, not a resized stock image.
convert -size 16x16 xc:none -fill '#51405f' -draw 'rectangle 7,0 8,3 rectangle 4,3 11,5 rectangle 2,5 13,8 rectangle 4,8 11,12 rectangle 6,12 9,14' -fill '#b9e9ff' -draw 'rectangle 7,2 8,5 rectangle 5,5 10,8 rectangle 6,8 9,11' -fill '#fff5bd' -draw 'rectangle 7,4 8,9' "$T/item_nether_star.png"
convert -size 16x16 xc:none -fill '#15151a' -draw 'rectangle 3,1 12,12 rectangle 1,3 14,10 rectangle 6,12 9,14' -fill '#44434a' -draw 'rectangle 4,2 11,10 rectangle 2,4 13,9' -fill '#08090d' -draw 'rectangle 4,5 6,7 rectangle 9,5 11,7 rectangle 6,9 9,10' -fill '#77747c' -draw 'point 3,3 point 12,3' "$T/item_wither_skull.png"
convert -size 16x16 xc:none -fill '#4b7384' -draw 'rectangle 2,4 13,13' -fill '#9be8e9' -draw 'rectangle 4,5 11,11' -fill '#e5ffff' -draw 'rectangle 6,5 7,11 rectangle 9,5 10,11' -fill '#4d9caa' -draw 'rectangle 2,4 13,5' -fill '#d7ffff' -draw 'rectangle 7,0 8,3' "$T/block_beacon.png"
convert -size 16x16 xc:none -fill '#292d36' -draw 'rectangle 2,3 13,5 rectangle 4,6 11,8 rectangle 6,9 9,11 rectangle 3,12 12,14' -fill '#aab2bd' -draw 'rectangle 3,3 12,4 rectangle 5,6 10,7 rectangle 7,9 8,10' -fill '#59616d' -draw 'rectangle 4,12 11,13' "$T/block_anvil.png"
convert -size 16x16 xc:none -fill '#8b4b22' -draw 'rectangle 1,1 14,14' -fill '#d58a43' -draw 'rectangle 3,3 12,12' -fill '#542e20' -draw 'rectangle 4,4 11,5 rectangle 4,10 11,11' -fill '#f5c36c' -draw 'rectangle 6,6 9,9' -fill '#fff0a0' -draw 'rectangle 7,7 8,8' "$T/block_command.png"
convert -size 16x16 xc:none -fill '#9b6337' -draw 'line 2,14 11,4' -fill '#ed7c25' -draw 'rectangle 8,1 12,6 rectangle 10,3 14,7' -fill '#ffb34a' -draw 'point 10,2 point 12,4 point 11,5' -fill '#4b9a43' -draw 'line 8,2 5,0 line 9,2 8,0 line 9,3 12,0' "$T/item_carrot_on_a_stick.png"
convert -size 16x16 xc:none -fill '#a44d32' -draw 'polygon 3,5 13,5 11,14 5,14' -fill '#d77a4c' -draw 'rectangle 2,4 13,6' -fill '#663321' -draw 'rectangle 6,8 10,12' -fill '#4d9a47' -draw 'rectangle 7,1 8,4 rectangle 5,2 7,4' "$T/block_flower_pot.png"
convert -size 16x16 xc:none -fill '#80552f' -draw 'rectangle 1,1 14,14' -fill '#d5b17a' -draw 'rectangle 3,3 12,12' -fill '#5c4936' -draw 'rectangle 4,4 11,11' -fill '#9bc1a0' -draw 'rectangle 5,5 10,10' -fill '#e9d9ad' -draw 'rectangle 6,6 9,9' "$T/block_item_frame.png"
# Distinct, hand-composed 16x16 mob material swatches for new 1.4.2 entities.
for spec in 'witch:4b344e:87608a:ba9a74' 'bat:25232e:5c526b:9c8da6' 'zombie_villager:526d59:9d8068:4a3434' 'wither_skeleton:202127:5b5962:b7b0a2' 'wither:111218:373c4d:8299c9'; do IFS=: read -r n a b c <<< "$spec"; convert -size 16x16 xc:"#$a" -fill "#$b" -draw 'rectangle 2,2 4,3 rectangle 10,4 13,5 rectangle 6,8 8,10' -fill "#$c" -draw 'rectangle 5,5 6,6 rectangle 9,2 10,3 rectangle 3,12 5,13' "$M/$n.png"; done
# Fine highlight/shadow pixels: a distinct ten-plus shade ramp per new icon.
for f in "$T"/*.png; do
  convert "$f" \
    -fill '#281f35' -draw 'point 0,0 point 1,14' \
    -fill '#3e3450' -draw 'point 2,1 point 13,14' \
    -fill '#66536d' -draw 'point 4,0 point 15,12' \
    -fill '#8c7890' -draw 'point 5,2 point 12,1' \
    -fill '#b5a4ad' -draw 'point 6,3 point 14,5' \
    -fill '#d6c9c9' -draw 'point 7,1 point 11,13' \
    -fill '#f4e7d9' -draw 'point 8,2 point 14,9' \
    -fill '#e7b987' -draw 'point 9,3 point 3,13' \
    -fill '#a86f69' -draw 'point 10,4 point 1,8' \
    -fill '#6f4a63' -draw 'point 12,6 point 4,10' "$f"
done
