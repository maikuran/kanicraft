#!/usr/bin/env bash
# Kanicraft 0.2.1: rework every existing tile with a richer, controlled pixel palette.
set -euo pipefail
D="$(cd "$(dirname "$0")/textures" && pwd)"
command -v magick >/dev/null 2>&1 && IM=magick || IM=convert
count=0
while IFS= read -r -d '' f; do
  base="${f##*/}"
  seed=$(printf '%s' "$base" | cksum | awk '{print $1}')
  tmp="${f}.021.tmp.png"
  # Preserve silhouette and alpha; add fine, deterministic per-pixel material grain,
  # slightly richer saturation, and a broad enough palette for natural shading.
  "$IM" "$f" -seed "$seed" -channel RGB -modulate 100,108,100 -attenuate 0.075 +noise Gaussian +channel -define png:compression-level=9 "$tmp"
  mv "$tmp" "$f"
  count=$((count+1))
done < <(find "$D" -maxdepth 1 -type f -name '*.png' -print0 | sort -z)
# Hand-shaped grass block top: mottled meadow with 14+ distinct greens and tiny soil flecks.
"$IM" -size 16x16 xc:'#4f8737' \
  -fill '#5b963d' -draw 'rectangle 0,0 4,4 rectangle 8,0 11,2 rectangle 12,5 15,8 rectangle 2,10 6,13' \
  -fill '#6da849' -draw 'rectangle 2,1 3,3 rectangle 9,1 10,2 rectangle 13,6 14,7 rectangle 3,11 5,12' \
  -fill '#79b64d' -draw 'point 1,6 point 6,2 point 7,8 point 11,11 point 14,2 point 5,14' \
  -fill '#3f762f' -draw 'rectangle 5,4 7,5 rectangle 0,12 1,14 rectangle 11,4 12,5 rectangle 8,13 10,15' \
  -fill '#477f32' -draw 'point 4,7 point 9,5 point 12,10 point 2,8 point 15,12' \
  -fill '#8ac45a' -draw 'point 2,4 point 10,7 point 6,10 point 13,13 point 7,1' \
  -fill '#356b2b' -draw 'point 0,3 point 8,6 point 14,10 point 4,15 point 11,14' \
  -fill '#a0ce68' -draw 'point 5,1 point 12,3 point 1,9 point 9,12' \
  -fill '#548d38' -draw 'point 3,6 point 6,6 point 10,9 point 15,4 point 0,15' \
  -fill '#689f43' -draw 'point 7,3 point 13,1 point 5,9 point 11,6' \
  -fill '#2f6129' -draw 'point 15,15 point 0,0 point 8,14' \
  -fill '#437b31' -draw 'point 2,6 point 10,4 point 14,14 point 6,12' \
  -fill '#5f9a3f' -draw 'point 0,8 point 8,10 point 15,6 point 4,3' \
  -fill '#72a94a' -draw 'point 1,13 point 12,8 point 6,5 point 9,14' \
  -fill '#8fc05b' -draw 'point 3,9 point 11,2 point 14,5 point 5,11' \
  -filter point -define png:color-type=2 "$D/grass_top.png"
# Grass side: distinct grassy overhang with irregular soil transition, not a flat green stripe.
"$IM" -size 16x16 xc:'#795334' \
  -fill '#6a482e' -draw 'rectangle 0,6 15,15' \
  -fill '#8a613b' -draw 'rectangle 1,8 4,10 rectangle 9,12 13,14 rectangle 5,6 7,8' \
  -fill '#9a7045' -draw 'point 2,9 point 3,13 point 8,10 point 12,12 point 14,8' \
  -fill '#65452e' -draw 'rectangle 0,14 5,15 rectangle 10,7 12,8 point 7,12 point 14,14' \
  -fill '#4f8436' -draw 'rectangle 0,0 15,2 rectangle 0,3 4,4 rectangle 9,3 13,4' \
  -fill '#5d963d' -draw 'rectangle 2,2 7,3 rectangle 11,2 15,3 point 5,4 point 8,3' \
  -fill '#70aa49' -draw 'point 1,1 point 4,2 point 8,1 point 12,1 point 14,3 point 6,4' \
  -fill '#3f742f' -draw 'point 0,5 point 3,4 point 7,5 point 10,4 point 15,5' \
  -fill '#84bd55' -draw 'point 2,0 point 9,2 point 13,0 point 5,3' \
  -fill '#345f29' -draw 'point 6,0 point 11,5 point 14,4 point 1,4' \
  -fill '#467b32' -draw 'point 2,5 point 5,6 point 13,5 point 9,4' \
  -fill '#659d42' -draw 'point 0,2 point 8,4 point 14,1 point 6,3' \
  -fill '#79b24e' -draw 'point 4,0 point 10,1 point 15,2 point 7,4' \
  -fill '#8abd56' -draw 'point 3,3 point 9,3 point 13,2' \
  -fill '#a0ce68' -draw 'point 3,1 point 7,2 point 12,3' \
  -fill '#744b31' -draw 'point 6,11 point 10,9 point 1,12 point 15,10' \
  -filter point -define png:color-type=2 "$D/grass_side.png"
# Keep top/side tiles crisp and exactly 16x16.
identify "$D/grass_top.png" "$D/grass_side.png"
echo "Updated $count existing textures with detailed material grain; grass top/side repainted."
