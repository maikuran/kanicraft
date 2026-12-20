#!/usr/bin/env bash
set -euo pipefail
D="$(cd "$(dirname "$0")/textures" && pwd)"
for f in "$D"/item_*.png; do
 id=$(basename "$f" .png); id=${id#item_}
 case "$id" in *pickaxe|*sword|*axe|*shovel|*hoe)
  case "$id" in *diamond*) m='#39d5c9'; h='#c5fff4'; d='#126b76';;
   *iron*) m='#c7d0d8'; h='#ffffff'; d='#5b6b78';;
   *gold*) m='#efc33c'; h='#fff2a0'; d='#9b641d';;
   *stone*) m='#a4a9a6'; h='#e7e9df'; d='#4d565b';;
   *) m='#b9804b'; h='#edc58b'; d='#67412d';; esac
  case "$id" in
   *sword) magick -size 16x16 xc:none -fill '#68452f' -draw 'point 3,13 point 4,12 point 5,11 point 6,10 point 7,9' -fill "$d" -draw 'point 7,8 point 8,7 point 9,6 point 10,5 point 11,4 point 12,3' -fill "$m" -draw 'point 8,7 point 9,6 point 10,5 point 11,4 point 12,3 point 13,2' -fill "$h" -draw 'point 10,5 point 11,4 point 12,3' -fill '#d7b37b' -draw 'point 5,9 point 6,8 point 7,9' "$f";;
   *pickaxe) magick -size 16x16 xc:none -fill '#68452f' -draw 'point 4,13 point 5,12 point 6,11 point 7,10 point 8,9 point 9,8 point 10,7' -fill "$d" -draw 'point 3,4 point 4,3 point 5,3 point 6,4 point 7,4 point 8,3 point 9,3 point 10,4 point 11,4 point 12,3' -fill "$m" -draw 'point 4,4 point 5,4 point 6,5 point 7,5 point 8,4 point 9,4 point 10,5 point 11,5' -fill "$h" -draw 'point 5,3 point 6,4 point 9,3 point 10,4' "$f";;
   *axe) magick -size 16x16 xc:none -fill '#68452f' -draw 'point 4,13 point 5,12 point 6,11 point 7,10 point 8,9 point 9,8' -fill "$d" -draw 'polygon 7,2 12,2 14,4 13,8 10,9 8,7 7,5' -fill "$m" -draw 'polygon 8,3 12,3 13,4 12,7 10,7 8,5' -fill "$h" -draw 'point 9,3 point 10,3 point 12,4' "$f";;
   *shovel) magick -size 16x16 xc:none -fill '#68452f' -draw 'point 4,13 point 5,12 point 6,11 point 7,10 point 8,9 point 9,8' -fill "$d" -draw 'point 9,3 point 10,2 point 11,2 point 12,3 point 12,4 point 11,5 point 10,6 point 9,5 point 8,4' -fill "$m" -draw 'point 10,3 point 11,3 point 11,4 point 10,5 point 9,4' -fill "$h" -draw 'point 10,3 point 11,3' "$f";;
   *hoe) magick -size 16x16 xc:none -fill '#68452f' -draw 'point 4,13 point 5,12 point 6,11 point 7,10 point 8,9 point 9,8' -fill "$d" -draw 'point 9,3 point 10,2 point 11,2 point 12,3 point 13,3 point 12,4 point 11,4' -fill "$m" -draw 'point 10,3 point 11,3 point 12,3' -fill "$h" -draw 'point 11,2 point 12,3' "$f";;
  esac
  ;;
 esac
done
printf 'Redrew distinct silhouettes for tool icons.\n'
