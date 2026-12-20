#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/mobs"
command -v magick >/dev/null 2>&1 || { echo 'ImageMagick 7 (magick) is required' >&2; exit 1; }
# 64x64, 4x4 atlas: each 16x16 cell is a separately shaded face/limb region.
skin(){ local n="$1" base="$2" shadow="$3" mid="$4" hi="$5" accent="$6" dark="$7";
  magick -size 64x64 xc:"$base" \
    -fill "$shadow" -draw 'rectangle 0,0 15,15 rectangle 32,0 47,15 rectangle 0,32 15,47 rectangle 32,32 47,47' \
    -fill "$mid" -draw 'rectangle 16,0 31,15 rectangle 48,0 63,15 rectangle 16,32 31,47 rectangle 48,32 63,47' \
    -fill "$hi" -draw 'rectangle 2,2 6,4 rectangle 19,2 24,4 rectangle 34,2 39,4 rectangle 51,2 57,4 rectangle 2,34 7,36 rectangle 19,34 24,36 rectangle 34,34 39,36 rectangle 51,34 57,36' \
    -fill "$accent" -draw 'rectangle 5,7 10,10 rectangle 21,7 26,10 rectangle 37,7 42,10 rectangle 53,7 58,10 rectangle 5,39 10,42 rectangle 21,39 26,42 rectangle 37,39 42,42 rectangle 53,39 58,42' \
    -fill "$dark" -draw 'rectangle 11,11 14,14 rectangle 27,11 30,14 rectangle 43,11 46,14 rectangle 59,11 62,14 rectangle 11,43 14,46 rectangle 27,43 30,46 rectangle 43,43 46,46 rectangle 59,43 62,46' \
    -fill "$shadow" -draw 'rectangle 0,16 63,17 rectangle 0,48 63,49' \
    -attenuate 0.025 +noise Gaussian -posterize 28 -depth 8 "${n}.png"
}
skin bat '#39313b' '#211d27' '#514451' '#78677a' '#a98eaa' '#c94d68' '#100f16'
skin blaze '#e6a52c' '#8b431b' '#c97822' '#f6d36a' '#fff0a2' '#ff6a26' '#542313'
skin cow '#e7e2d8' '#a69e92' '#d6d0c5' '#f6f0e6' '#fffaf0' '#49352f' '#2b201e'
skin creeper '#65a94b' '#326d37' '#4c9141' '#83c85b' '#b2df77' '#273f2b' '#14271d'
skin drowned '#548d86' '#285b59' '#397572' '#78aaa0' '#a4c8b8' '#9a704f' '#193e40'
skin enderman '#28232e' '#100e18' '#1d1927' '#41364c' '#66506e' '#c79bdc' '#090810'
skin ghast '#eee9df' '#bdb8ae' '#d9d3c8' '#f8f4e9' '#ffffff' '#d9473d' '#3d2828'
skin guardian '#83a7a5' '#416d78' '#638c96' '#a6c4b8' '#d3d7a2' '#ed8c45' '#25414e'
skin magma_cube '#df6e32' '#782a22' '#ae4427' '#f39a45' '#ffc56a' '#ffdc78' '#3c171b'
skin pig '#e99a9d' '#b95f70' '#d77c88' '#f4b7b4' '#ffdbd2' '#c66f79' '#713c4b'
skin sheep '#e9e6dc' '#aaa69b' '#d1cdc1' '#f5f2e9' '#ffffff' '#77766e' '#494842'
skin skeleton '#ded8c8' '#999184' '#c0b8a8' '#eee9dc' '#fffdf2' '#655f58' '#393633'
skin spider '#44333a' '#211a23' '#33262f' '#60454c' '#88616a' '#d14c4c' '#130f16'
skin troll '#82965d' '#3e583b' '#637d4a' '#a9bd79' '#d0dc9b' '#70523d' '#293a2a'
skin witch '#65516d' '#30263c' '#4c3a57' '#88708d' '#b29ab0' '#7e294f' '#211a2a'
skin wither '#292b38' '#10121d' '#1c1e2b' '#45495c' '#747b91' '#9dbaff' '#070911'
skin wither_skeleton '#49434a' '#24232b' '#37333b' '#68616a' '#928992' '#d1c5b4' '#15151b'
skin zombie '#668e58' '#365d3d' '#4d7848' '#83aa69' '#adc88a' '#5e6c9a' '#203b2b'
skin zombie_villager '#78915d' '#40563d' '#5d7548' '#9cae70' '#c4cb8b' '#66503d' '#283527'
# Species-specific atlas details. The model assigns successive 16x16 UV cells to
# body, head, face details and limbs; these markings therefore land on the intended parts.
face(){ local f="$1"; shift; magick "$f" "$@" -depth 8 "$f"; }
face sheep.png -fill '#ffffff' -draw 'point 3,3 point 7,6 point 11,3 point 4,11 point 12,12' -fill '#b9aaa0' -draw 'rectangle 32,32 47,47' -fill '#e4c7bd' -draw 'rectangle 34,34 45,45' -fill '#201a1a' -draw 'rectangle 36,36 38,38 rectangle 42,36 44,38' -fill '#704e4c' -draw 'rectangle 39,41 41,43' -fill '#f4efe4' -draw 'rectangle 35,33 37,34 rectangle 43,33 45,34'
face cow.png -fill '#f4efe4' -draw 'rectangle 0,0 15,15 rectangle 16,0 31,15' -fill '#49352f' -draw 'rectangle 2,2 7,7 rectangle 10,9 14,14 rectangle 18,1 22,5 rectangle 27,9 30,14' -fill '#d9b9a9' -draw 'rectangle 24,5 29,13' -fill '#201a18' -draw 'point 20,5 point 27,5 point 25,10'
face pig.png -fill '#f3b3b1' -draw 'rectangle 16,0 31,15' -fill '#9b4f5c' -draw 'rectangle 21,9 23,12 rectangle 27,9 29,12' -fill '#21191b' -draw 'point 20,5 point 28,5'
face zombie.png -fill '#294d37' -draw 'rectangle 0,0 15,15' -fill '#547f49' -draw 'rectangle 16,0 31,15' -fill '#b7d08a' -draw 'rectangle 19,4 22,6 rectangle 26,4 29,6' -fill '#17231c' -draw 'rectangle 20,9 28,10' -fill '#6f252b' -draw 'rectangle 22,11 25,12' -fill '#6f2727' -draw 'rectangle 4,4 7,8'
face zombie_villager.png -fill '#354936' -draw 'rectangle 0,0 15,15' -fill '#8d9d65' -draw 'rectangle 16,0 31,15' -fill '#27201d' -draw 'rectangle 18,3 30,6' -fill '#d0c38e' -draw 'rectangle 20,7 22,9 rectangle 26,7 28,9' -fill '#3b2924' -draw 'rectangle 22,11 26,12'
face skeleton.png -fill '#e8e1d1' -draw 'rectangle 0,0 15,15' -fill '#d9d1c0' -draw 'rectangle 16,0 31,15' -fill '#26252a' -draw 'rectangle 19,5 22,8 rectangle 26,5 29,8 rectangle 22,11 26,13' -fill '#fff9e8' -draw 'rectangle 1,5 14,6 rectangle 1,10 14,11'
face wither_skeleton.png -fill '#353139' -draw 'rectangle 0,0 15,15' -fill '#514a52' -draw 'rectangle 16,0 31,15' -fill '#0b0b10' -draw 'rectangle 19,5 22,9 rectangle 26,5 29,9 rectangle 22,11 26,13' -fill '#b5a89c' -draw 'rectangle 1,5 14,6 rectangle 1,10 14,11'
face witch.png -fill '#34283e' -draw 'rectangle 0,0 15,15' -fill '#7b637d' -draw 'rectangle 16,0 31,15' -fill '#211522' -draw 'rectangle 19,5 22,7 rectangle 26,5 29,7' -fill '#9d6b5e' -draw 'rectangle 23,7 25,12' -fill '#3a2334' -draw 'rectangle 20,13 28,14' -fill '#b28a3c' -draw 'rectangle 2,2 13,4'
face creeper.png -fill '#326d37' -draw 'rectangle 0,0 15,15' -fill '#65a94b' -draw 'rectangle 16,0 31,15' -fill '#14271d' -draw 'rectangle 19,3 22,7 rectangle 26,3 29,7 rectangle 22,7 26,10 rectangle 19,11 22,14 rectangle 26,11 29,14' -fill '#8cc75b' -draw 'point 2,2 point 8,7 point 13,12'
face spider.png -fill '#211a23' -draw 'rectangle 0,0 15,15' -fill '#44333a' -draw 'rectangle 16,0 31,15' -fill '#e15a50' -draw 'rectangle 19,5 22,8 rectangle 26,5 29,8' -fill '#120e16' -draw 'rectangle 22,10 26,12' -fill '#8a5964' -draw 'point 2,2 point 5,8 point 12,12'
