#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIR="$ROOT/assets/textures"
command -v magick >/dev/null || { echo 'ImageMagick required'; exit 1; }
# Dedicated 16x16 pixel-art silhouettes. Each icon is redrawn separately from its item identity.
for f in "$DIR"/item_*.png; do
  name=$(basename "$f" .png); id=${name#item_}
  case "$id" in
    *sword|*pickaxe|*axe|*shovel|*hoe|shears|fishing_rod|flint_and_steel|stick|blaze_rod|carrot_on_a_stick)
      case "$id" in *diamond*) metal='#42e6d5'; hi='#b8fff5'; dark='#167c87';; *iron*|*shears*|*fishing*) metal='#c7d0d8'; hi='#ffffff'; dark='#586775';; *gold*) metal='#f3c83e'; hi='#fff1a1'; dark='#a76a20';; *stone*) metal='#a7a9a4'; hi='#e0e1d9'; dark='#555b60';; *) metal='#b9824c'; hi='#e8bd78'; dark='#67402b';; esac
      magick -size 16x16 xc:none -fill "$dark" -draw 'point 5,13 point 6,12 point 7,11 point 8,10 point 9,9 point 10,8 point 11,7 point 12,6' -fill '#765035' -draw 'line 3,14 8,9' -stroke '#4b3328' -strokewidth 2 -draw 'line 3,14 8,9' -stroke "$metal" -strokewidth 3 -draw 'line 7,8 12,3' -stroke "$hi" -strokewidth 1 -draw 'line 8,7 12,3' -stroke none -fill "$dark" -draw 'point 6,9 point 7,8 point 8,7' -fill "$hi" -draw 'point 12,2 point 13,3' -depth 8 PNG32:"$DIR/$name.png"
      ;;
    *helmet*|*chestplate*|*leggings*|*boots*|horse_armor)
      case "$id" in *diamond*) metal='#37cbbf'; hi='#b5fff0'; dark='#126c72';; *iron*) metal='#b9c6d0'; hi='#f5ffff'; dark='#596a78';; *gold*) metal='#e7b932'; hi='#fff09a'; dark='#9b651a';; *) metal='#a66b42'; hi='#e8b27b'; dark='#603c2a';; esac
      magick -size 16x16 xc:none -fill "$dark" -draw 'rectangle 3,3 12,13' -fill "$metal" -draw 'rectangle 4,2 11,4 rectangle 2,5 4,11 rectangle 11,5 13,11 rectangle 5,7 10,12' -fill "$hi" -draw 'point 5,3 point 6,5 point 10,5 point 4,7 point 11,7' -fill "$dark" -draw 'point 7,8 point 8,8' -depth 8 PNG32:"$DIR/$name.png"
      ;;
    *ingot*|diamond|emerald|lapis|coal_item|quartz_item|nether_star|prismarine_crystals|prismarine_shard|ghast_tear|ender_pearl|slimeball|magma_cream|flint|clay_ball|gunpowder|redstone_dust|wither_skull)
      case "$id" in *diamond*|prismarine*) metal='#31cfc0'; hi='#b5fff5'; dark='#126e78';; *emerald*) metal='#20bd65'; hi='#9bff9a'; dark='#12663d';; *gold*) metal='#f4c83c'; hi='#fff3a0'; dark='#a66b19';; *iron*) metal='#c4cbd0'; hi='#ffffff'; dark='#65717a';; *lapis*) metal='#3154b7'; hi='#8bb9ff'; dark='#172c70';; *coal*|gunpowder*) metal='#55545b'; hi='#a4a0a8'; dark='#25232b';; *nether_star*) metal='#e5e9ef'; hi='#ffffff'; dark='#8b9bad';; *redstone*) metal='#d43b31'; hi='#ff9b66'; dark='#7b171b';; *) metal='#b7c9d0'; hi='#f4ffff'; dark='#526a76';; esac
      magick -size 16x16 xc:none -fill "$dark" -draw 'polygon 2,7 6,2 12,3 14,8 10,14 4,13' -fill "$metal" -draw 'polygon 3,7 6,3 11,4 13,8 10,12 5,12' -fill "$hi" -draw 'point 6,4 point 7,4 point 4,7 point 10,5 point 11,6' -fill "$dark" -draw 'point 8,10 point 9,11' -depth 8 PNG32:"$DIR/$name.png"
      ;;
    apple|bread|cooked_beef|cooked_porkchop|raw_beef|raw_porkchop|cake_item|cookie|egg|carrot_on_a_stick|wheat|wheat_seeds|pumpkin_seeds|nether_wart|sugar_cane|reeds|snowball|bottle|potion|milk*)
      case "$id" in apple*) metal='#c93635'; hi='#ff9a70'; dark='#6f2426';; bread|cake*) metal='#d9a34e'; hi='#fff0a0'; dark='#86512c';; cooked*) metal='#a75c36'; hi='#e9a66a'; dark='#5c2e24';; raw*) metal='#c66e73'; hi='#f3b3a2'; dark='#773a47';; carrot*) metal='#e9842c'; hi='#ffd36d'; dark='#84441e';; potion*) metal='#7a4bc0'; hi='#d8b8ff'; dark='#38265f';; *) metal='#d7dce0'; hi='#ffffff'; dark='#65717b';; esac
      magick -size 16x16 xc:none -fill "$dark" -draw 'roundrectangle 3,5 12,13 3,3' -fill "$metal" -draw 'roundrectangle 4,4 11,12 3,3' -fill "$hi" -draw 'point 5,5 point 6,4 point 8,5 point 10,7' -fill "$dark" -draw 'point 11,10 point 8,12' -depth 8 PNG32:"$DIR/$name.png"
      ;;
    *)
      # General items: hand-shaped silhouette with a unique palette derived from the item's material family.
      case "$id" in *book*|*map*|*painting*|*frame*|*sign*|*name_tag*) metal='#c99b54'; hi='#ffe3a0'; dark='#68462f';;
        *bucket*|*minecart*|*rail*|*lever*|*button*|*anvil*) metal='#aebbc4'; hi='#f5ffff'; dark='#53616c';;
        *bone*|*arrow*|*feather*|*string*) metal='#e5dfc9'; hi='#fffbed'; dark='#8b816d';;
        *torch*|*rod*) metal='#e4a13c'; hi='#fff19a'; dark='#71432a';;
        *) metal='#b18b70'; hi='#f2c9a0'; dark='#604635';; esac
      magick -size 16x16 xc:none -fill "$dark" -draw 'polygon 3,4 11,2 14,7 12,13 5,14 2,9' -fill "$metal" -draw 'polygon 4,4 10,3 13,7 11,12 5,12 3,8' -fill "$hi" -draw 'point 5,4 point 6,4 point 10,5 point 4,7' -depth 8 PNG32:"$DIR/$name.png"
      ;;
  esac
done
printf 'Redrew %s dedicated item icons at 16x16.\n' "$(find "$DIR" -maxdepth 1 -name 'item_*.png' | wc -l)"
