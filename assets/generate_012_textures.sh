#!/usr/bin/env bash
# Kanicraft 0.1.2: hand-authored 16x16 pixel-art tiles using ImageMagick CLI.
set -euo pipefail
D="$(cd "$(dirname "$0")/textures" && pwd)"
make(){ convert -size 16x16 xc:"$2" -fill "$3" -draw "$4" -fill "$5" -draw "$6" -fill "$7" -draw "$8" -fill "$9" -draw "${10}" -filter point -define png:color-type=6 "$D/$1.png"; }
# Metal block faces: bevels, brushed bands, bright specular pixels, and deep edge seams.
make iron_block '#68737b' '#aab6bd' 'rectangle 1,1 14,2 rectangle 1,3 2,13 rectangle 3,3 12,4' '#d8e0e4' 'rectangle 4,2 11,2 point 3,5 point 12,5 point 4,12 point 11,12' '#8e9ca5' 'rectangle 3,5 12,6 rectangle 3,9 12,10' '#52616a' 'rectangle 1,14 14,14 rectangle 13,3 14,13'
make gold_block '#80602a' '#c69a35' 'rectangle 1,1 14,2 rectangle 1,3 2,13 rectangle 3,3 12,4' '#f5d66d' 'rectangle 4,2 11,2 point 3,5 point 12,5 point 4,12 point 11,12' '#dfb64c' 'rectangle 3,5 12,6 rectangle 3,9 12,10' '#805b22' 'rectangle 1,14 14,14 rectangle 13,3 14,13'
make copper_block '#75472f' '#ad6848' 'rectangle 1,1 14,2 rectangle 1,3 2,13 rectangle 3,3 12,4' '#e5a078' 'rectangle 4,2 11,2 point 3,5 point 12,5 point 4,12 point 11,12' '#c47b56' 'rectangle 3,5 12,6 rectangle 3,9 12,10' '#633d31' 'rectangle 1,14 14,14 rectangle 13,3 14,13'
# A classic chest face with oak grain, golden rim, dark latch, and corner pixels.
make chest '#563923' '#95623b' 'rectangle 1,2 14,13' '#c08a50' 'rectangle 2,3 13,4 rectangle 2,11 13,12' '#e7bd69' 'rectangle 1,1 14,2 rectangle 1,13 14,14 rectangle 2,5 13,5' '#553b28' 'rectangle 7,6 8,9'
# Furnace face: dark aperture, warm ember pixels, stone surround.
make furnace '#3c4145' '#777d80' 'rectangle 1,1 14,14' '#a4a6a0' 'rectangle 2,2 13,3 point 2,13 point 13,13' '#25282b' 'rectangle 4,5 11,11' '#f0a33e' 'rectangle 6,8 9,10 point 7,6 point 9,7'
# Water top tile with pixel ripples, multiple close blue hues.
make water '#245f86' '#4b9bb8' 'rectangle 1,2 5,2 rectangle 9,5 14,5 rectangle 3,10 8,10' '#83c9d4' 'rectangle 2,2 4,2 rectangle 10,5 13,5 point 4,9 point 5,9' '#347da2' 'rectangle 6,3 8,3 rectangle 1,12 5,12 rectangle 10,9 14,9' '#1d4f75' 'point 14,14 point 0,7 point 8,14'
# Nether brick tile with dark mortar and warm maroon stone variation.
make nether_brick '#321d29' '#6e3540' 'rectangle 1,1 6,5 rectangle 9,1 14,5 rectangle 4,7 11,11 rectangle 1,12 6,14 rectangle 10,12 14,14' '#98504d' 'rectangle 2,2 5,2 rectangle 10,2 13,2 rectangle 5,8 10,8' '#512a35' 'rectangle 1,5 6,5 rectangle 9,5 14,5 rectangle 4,11 11,11' '#241b28' 'rectangle 0,6 15,6 rectangle 0,15 15,15'
# Soul sand: layered brown sediment and embedded face-like flecks.
make soul_sand '#4b3027' '#74503b' 'rectangle 1,1 14,3 rectangle 2,6 12,8 rectangle 1,11 14,13' '#997052' 'rectangle 3,2 8,2 rectangle 5,7 10,7 point 4,12 point 12,12' '#3b2926' 'rectangle 2,4 13,4 point 3,9 point 12,9' '#b18a61' 'point 2,2 point 11,7 point 8,12'
# Rail tile: dark ties, iron rails with cool specular edge pixels.
make rail '#292c31' '#755d45' 'rectangle 1,3 14,5 rectangle 1,11 14,13' '#c5cbd0' 'rectangle 3,1 4,14 rectangle 11,1 12,14' '#eef2ed' 'rectangle 3,1 3,13 rectangle 11,1 11,13' '#69747d' 'rectangle 5,2 10,2 rectangle 5,13 10,13'
# Tool/item sprites: classic diagonal silhouettes on transparent backgrounds.
item(){ convert -size 16x16 xc:none -fill "$2" -draw "$3" -fill "$4" -draw "$5" -fill "$6" -draw "$7" -filter point -define png:color-type=6 "$D/$1.png"; }
item item_iron_ingot '#8b969d' 'polygon 3,7 6,4 12,4 14,7 11,11 5,11' '#e0e6e8' 'polygon 4,7 7,5 11,5 12,7 10,9 5,9' '#56636c' 'point 5,10 point 11,10'
item item_gold_ingot '#9c7028' 'polygon 3,7 6,4 12,4 14,7 11,11 5,11' '#f4d36c' 'polygon 4,7 7,5 11,5 12,7 10,9 5,9' '#b17b27' 'point 5,10 point 11,10'
item item_diamond_sword '#397b91' 'polygon 12,1 14,3 7,11 5,9' '#9ce7ee' 'polygon 12,1 13,2 7,8 6,7' '#7b5739' 'polygon 5,9 7,11 4,14 2,14 2,12'
item item_iron_pickaxe '#69747b' 'polygon 2,3 4,1 8,2 11,1 14,3 13,5 9,4 6,5 4,4 4,14 2,14' '#d8e0e4' 'polygon 2,3 4,2 7,3 10,2 13,3 12,4 8,4 5,5 3,4' '#765334' 'polygon 3,6 4,6 4,14 2,14 2,8'
item item_bread '#87552f' 'polygon 2,6 5,3 12,3 14,6 13,11 10,13 4,12 2,9' '#e9bf70' 'polygon 4,5 6,4 11,4 13,6 12,9 5,10 3,8' '#b9773c' 'point 6,6 point 10,7 point 8,9'
item item_torch_item '#69452d' 'polygon 7,6 9,6 9,15 7,15' '#f2bd50' 'polygon 6,1 10,1 11,5 9,7 6,6 5,3' '#fff0a0' 'point 7,2 point 9,3'
item item_compass '#8e6d45' 'circle 8,8 8,2' '#e8e0cb' 'circle 8,8 6,3' '#c84d4d' 'polygon 8,2 10,9 8,8 6,9'
item item_clock '#9c783e' 'circle 8,8 8,1' '#e6c77b' 'circle 8,8 6,3' '#684b30' 'line 8,8 8,3 line 8,8 12,9'
item item_map '#806344' 'polygon 1,3 6,1 10,3 15,1 15,13 10,15 6,13 1,15' '#c9b17b' 'polygon 2,4 6,3 6,12 2,13' '#6e9b78' 'polygon 7,4 9,4 9,12 7,11'
item item_boat '#68452f' 'polygon 1,9 15,9 12,14 4,14' '#b17b48' 'polygon 3,8 13,8 11,11 5,11' '#e0b36b' 'line 4,7 12,7'
item item_minecart '#626d75' 'polygon 2,4 14,4 12,12 4,12' '#bfc8cc' 'line 3,5 13,5 line 4,7 12,7' '#252a30' 'circle 5,13 6,14 circle 11,13 12,14'
# Torch tile with amber flame and a wooden handle.
make torch '#25242a' '#765034' 'rectangle 7,7 8,15' '#d58a36' 'rectangle 6,3 9,7' '#ffe58a' 'rectangle 7,2 8,4' '#9c542c' 'point 5,5 point 10,4'
# Nether lava: layered dark crust with bright orange/yellow molten channels.
make lava '#5a2418' '#a63d19' 'rectangle 1,2 5,4 rectangle 9,9 14,11 rectangle 3,13 7,14' '#e66b20' 'rectangle 2,2 4,3 rectangle 10,9 13,10 rectangle 4,13 6,13' '#ffb13b' 'point 3,2 point 11,9 point 5,13 point 7,6 point 8,6' '#64261b' 'rectangle 0,7 3,8 rectangle 12,3 15,4'
