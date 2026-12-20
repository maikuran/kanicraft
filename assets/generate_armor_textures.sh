#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/armor"
command -v magick >/dev/null 2>&1 || { echo 'ImageMagick 7 required' >&2; exit 1; }
armor(){ local n="$1" base="$2" shade="$3" hi="$4" accent="$5";
 magick -size 64x64 xc:"$base" -fill "$shade" -draw 'rectangle 0,0 63,3 rectangle 0,60 63,63 rectangle 0,0 3,63 rectangle 60,0 63,63' \
 -fill "$hi" -draw 'rectangle 7,7 25,9 rectangle 39,7 56,9 rectangle 7,54 25,56 rectangle 39,54 56,56' \
 -fill "$accent" -draw 'rectangle 12,16 18,22 rectangle 44,16 50,22 rectangle 28,28 35,35 rectangle 12,42 18,48 rectangle 44,42 50,48' \
 -fill "$shade" -draw 'rectangle 29,10 34,22 rectangle 29,42 34,54' -attenuate .02 +noise Gaussian -posterize 24 -depth 8 "$n.png"
}
armor leather '#9b6746' '#573b2d' '#c18a5b' '#e0ad73'
armor chainmail '#899397' '#4c575e' '#c0c9c8' '#65727b'
armor iron '#aeb9c2' '#596570' '#e4ebee' '#7d8c99'
armor gold '#e6b943' '#91651d' '#ffe58a' '#c98d28'
armor diamond '#48c9c5' '#176c79' '#9af7e9' '#2b9da8'
