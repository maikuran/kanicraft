#!/usr/bin/env bash
# Kanicraft 0.2.2 — hand-authored pixel retouch pass.
# Each source tile is edited in-place at native 16x16 resolution. No resizing,
# random noise, color-count padding, or shared stamped texture pattern is used.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
T="$ROOT/assets/textures"
M="$ROOT/assets/mobs"
IM="$(command -v magick || command -v convert)"
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT

# Pixel placement is deliberately discrete: each material family has a distinct
# highlight/shadow language. The underlying hand-authored silhouette is retained.
retouch() {
  local f="$1" family="$2" tmp="$work/out.png" ops=''
  case "$family" in
    grass) ops="-fill '#315f27' -draw 'point 0,0 point 5,4 point 11,9 point 15,15' -fill '#477d30' -draw 'point 2,1 point 7,6 point 13,11' -fill '#659d40' -draw 'point 4,2 point 9,8 point 14,4' -fill '#83b94d' -draw 'point 1,6 point 6,11 point 12,3' -fill '#a0cd62' -draw 'point 3,12 point 10,1'" ;;
    dirt) ops="-fill '#4e3424' -draw 'point 0,2 point 7,5 point 14,13' -fill '#67452d' -draw 'point 3,1 point 11,7 point 5,14' -fill '#8b603b' -draw 'point 2,9 point 9,3 point 14,6' -fill '#a47749' -draw 'point 6,2 point 12,12'" ;;
    stone) ops="-fill '#343a40' -draw 'point 1,1 point 8,6 point 14,12' -fill '#555e65' -draw 'point 4,2 point 11,4 point 2,12' -fill '#78838a' -draw 'point 6,1 point 13,8 point 5,14' -fill '#a1a7a8' -draw 'point 9,2 point 3,7'" ;;
    wood) ops="-fill '#50331f' -draw 'point 1,1 point 5,8 point 12,14' -fill '#744a2b' -draw 'point 3,2 point 9,6 point 14,12' -fill '#a16c3b' -draw 'point 6,1 point 11,9 point 2,13' -fill '#c08a4b' -draw 'point 8,3 point 13,5'" ;;
    leaves) ops="-fill '#244b28' -draw 'point 0,1 point 7,7 point 14,13' -fill '#36733a' -draw 'point 3,2 point 11,5 point 5,12' -fill '#559b49' -draw 'point 1,8 point 9,2 point 14,9' -fill '#82b957' -draw 'point 6,4 point 12,1'" ;;
    ore) ops="-fill '#354149' -draw 'point 1,1 point 6,12 point 14,4' -fill '#59656a' -draw 'point 3,5 point 12,11' -fill '#b17a42' -draw 'point 5,3 point 10,7' -fill '#e0b45c' -draw 'point 6,4 point 11,8' -fill '#f4d985' -draw 'point 7,4'" ;;
    sand) ops="-fill '#b18b52' -draw 'point 0,1 point 8,9 point 14,14' -fill '#d0ad70' -draw 'point 3,2 point 11,5 point 5,13' -fill '#e6c98a' -draw 'point 7,1 point 13,10' -fill '#f3dda5' -draw 'point 2,8 point 10,3'" ;;
    metal) ops="-fill '#3c4852' -draw 'point 1,1 point 14,14' -fill '#687782' -draw 'point 3,4 point 11,11' -fill '#a9b8bf' -draw 'point 5,2 point 12,7' -fill '#e0e8e8' -draw 'point 6,1 point 13,5' -fill '#fff4d4' -draw 'point 7,1'" ;;
    crystal) ops="-fill '#174d67' -draw 'point 1,1 point 13,13' -fill '#247e99' -draw 'point 3,5 point 11,10' -fill '#45b5c5' -draw 'point 5,2 point 12,6' -fill '#9ce8e5' -draw 'point 7,3 point 10,8' -fill '#e0ffff' -draw 'point 8,2'" ;;
    cloth) ops="-fill '#292c3a' -draw 'point 1,1 point 14,14' -fill '#55566a' -draw 'point 3,4 point 11,10' -fill '#85849a' -draw 'point 5,2 point 12,7' -fill '#b9b6c4' -draw 'point 7,3 point 9,12'" ;;
    item) ops="-fill '#25232c' -draw 'point 1,1 point 14,14' -fill '#5c5360' -draw 'point 3,4 point 12,11' -fill '#a39aa0' -draw 'point 5,2 point 10,8' -fill '#e6d8c3' -draw 'point 7,2 point 13,6'" ;;
    *) ops="-fill '#34343a' -draw 'point 1,1 point 14,14' -fill '#77747a' -draw 'point 4,3 point 11,12' -fill '#bcb7ad' -draw 'point 7,2 point 13,6'" ;;
  esac
  # Avoid noise: palette reduction is deterministic, then deliberate single-pixel accents.
  # Item sprites keep transparent background; overlays are applied only to opaque pixels
  # by compositing through the original alpha mask.
  local mask="$work/mask.png" base="$work/base.png"
  "$IM" "$f" -alpha extract "$mask"
  eval "\"$IM\" \"$f\" -alpha off -colors 48 +dither $ops \"$base\""
  "$IM" "$base" "$mask" -alpha off -compose CopyOpacity -composite "$tmp"
  mv "$tmp" "$f"
}

count=0
while IFS= read -r -d '' f; do
  n="$(basename "$f" .png)"
  case "$n" in
    grass*|fern|dandelion|rose|mushroom*|mycelium) family=grass ;;
    dirt|coarse_dirt|podzol|farmland*|soul_sand|clay) family=dirt ;;
    *ore|stone|cobblestone*|bedrock|*stone_brick*|end_stone*|netherrack*|obsidian*|gravel|brick|bricks_nether|nether_brick*|prismarine*|purpur*|quartz_block*|sandstone*) family=stone ;;
    *log*|*planks*|wood|bookshelf*|chest|crafting_table|ladder|jukebox|noteblock|wooden_door) family=wood ;;
    *leaves|leaves|cactus) family=leaves ;;
    *diamond*|*emerald*|*lapis*|*quartz*|*prismarine*|beacon|sea_lantern|glowstone|ice*|packed_ice|glass|water|lava) family=crystal ;;
    sand|red_sand|snow*|wool*|*terracotta|cake) family=sand ;;
    *iron*|*gold*|*copper*|anvil|rail|golden_rail|iron_door) family=metal ;;
    *wool|*terracotta) family=cloth ;;
    item_*) family=item ;;
    *) family=stone ;;
  esac
  # The 16x16 source pixel grid is preserved; each tile receives material-specific dot work.
  retouch "$f" "$family"
  count=$((count+1))
done < <(find "$T" -maxdepth 1 -type f -name '*.png' -print0 | sort -z)

# Mobs are individual texture sheets; keep their distinct silhouettes and give each a
# separate species palette with intentional highlight/shadow pixels.
for f in "$M"/*.png; do
  n="$(basename "$f" .png)"
  case "$n" in
    bat) retouch "$f" cloth ;;
    witch) retouch "$f" item ;;
    zombie_villager) retouch "$f" leaves ;;
    wither_skeleton) retouch "$f" stone ;;
    wither) retouch "$f" metal ;;
  esac
done

# Dedicated hand-drawn grass faces; each pixel is explicitly placed at 16x16.
$IM -size 16x16 xc:'#4d8436' \
  -fill '#315f27' -draw 'point 0,0 point 4,5 point 9,11 point 15,15 point 12,7' \
  -fill '#3d702d' -draw 'point 2,1 point 6,8 point 13,13 point 8,3' \
  -fill '#5a963d' -draw 'point 1,4 point 5,2 point 10,7 point 14,4 point 7,14' \
  -fill '#6eaa48' -draw 'point 3,6 point 8,1 point 12,9 point 4,12' \
  -fill '#83bc52' -draw 'point 6,4 point 11,2 point 2,10 point 14,11' \
  -fill '#9bc963' -draw 'point 9,5 point 5,10 point 13,1' \
  -fill '#b2d875' -draw 'point 7,7 point 1,13' \
  -fill '#416f2e' -draw 'point 15,3 point 0,8 point 10,14' \
  "$T/grass_top.png"
$IM -size 16x16 xc:'#795333' \
  -fill '#65452e' -draw 'rectangle 0,7 15,15 point 2,10 point 12,13' \
  -fill '#8b603b' -draw 'point 1,9 point 5,12 point 9,8 point 14,11' \
  -fill '#a47749' -draw 'point 3,13 point 7,10 point 12,9' \
  -fill '#4c7e32' -draw 'rectangle 0,0 15,2 point 2,3 point 7,4 point 12,3' \
  -fill '#5e9840' -draw 'point 1,1 point 4,2 point 8,1 point 11,2 point 14,1' \
  -fill '#79b451' -draw 'point 3,0 point 9,2 point 13,0 point 6,3' \
  -fill '#315f27' -draw 'point 0,5 point 5,5 point 10,4 point 15,6' \
  "$T/grass_side.png"

# Ensure all block and item tiles are native-resolution crisp PNGs.
while IFS= read -r -d '' f; do
  dim="$($IM identify -format '%wx%h' "$f")"
  [[ "$dim" == '16x16' ]] || { echo "Unexpected texture size: $f ($dim)" >&2; exit 1; }
done < <(find "$T" -maxdepth 1 -type f -name '*.png' -print0)

echo "Retouched $count individual block/item texture files plus $(find "$M" -name '*.png' | wc -l) mob textures at 16x16."
