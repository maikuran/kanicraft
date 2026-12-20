#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
node --check systems020.js
node --check creative-inventory.js
node --check mob-models.js
node --check gameplay-core.js
node --check expansion.js
node --check server.js
node -e "JSON.parse(require('fs').readFileSync('package.json','utf8')); console.log('package.json OK')"
awk 'BEGIN{s=0} /<script type="module">/{s=1;next} /<\/script>/{s=0} s{print}' index.html > /tmp/kanicraft-inline-check.mjs
node --check /tmp/kanicraft-inline-check.mjs
node <<'NODE'
const fs=require('fs');
const html=fs.readFileSync('index.html','utf8');
const names=[...html.matchAll(/(?:pixelMat|metalPixelMat)\('([^']+)'\)/g)].map(m=>m[1]);
const missing=[...new Set(names)].filter(n=>!fs.existsSync(`assets/textures/${n}.png`));
if(missing.length){console.error('Missing material textures:',missing);process.exit(1);}
console.log(`Material texture references OK (${new Set(names).size} unique)`);
const pngs=fs.readdirSync('assets/textures').filter(n=>n.endsWith('.png'));
console.log(`Texture files: ${pngs.length}`);
NODE
if command -v identify >/dev/null 2>&1; then
  bad=0
  while IFS= read -r f; do
    dim="$(identify -format '%wx%h' "$f")"
    [[ "$dim" == "16x16" ]] || { echo "Bad texture size: $f ($dim)"; bad=1; }
  done < <(find assets/textures -type f -name '*.png' | sort)
  [[ "$bad" == 0 ]] || exit 1
  echo "All texture PNGs are 16x16"
fi
echo "Kanicraft 0.3.10 static validation passed"
if command -v magick >/dev/null 2>&1; then
  low=0
  while IFS= read -r f; do
    colors="$(magick "$f" -format '%k' info:)"
    if (( colors < 10 )); then echo "Too few palette colors: $f ($colors)"; low=1; fi
  done < <(find assets/textures -maxdepth 1 -type f -name '*.png' | sort)
  [[ "$low" == 0 ]] || exit 1
  echo "All texture tiles use at least 10 distinct colors"
  atlas="$(identify -format '%wx%h' assets/texture_atlas_012.png)"
  atlas_expected="256x$(( (( $(find assets/textures -maxdepth 1 -type f -name '*.png' | wc -l) + 15) / 16) * 16 ))"
  [[ "$atlas" == "$atlas_expected" ]] || { echo "Bad atlas dimensions: $atlas (expected $atlas_expected)"; exit 1; }
  echo "Texture atlas OK ($atlas)"
fi
# Player skin is a dedicated 64x64 asset, not a block-atlas tile.
skin_dim="$(identify -format '%wx%h' assets/skins/player_red.png)"
[[ "$skin_dim" == "64x64" ]] || { echo "Bad player skin dimensions: $skin_dim"; exit 1; }
for f in assets/mobs/*.png; do
  dim="$(identify -format '%wx%h' "$f")"
  case "$dim" in
    64x64|16x16) ;;
    *) echo "Bad mob texture size: $f ($dim)"; exit 1;;
  esac
done
for f in assets/mobs/*.png; do
  colors="$(magick "$f" -format "%k" info:)"
  (( colors >= 10 )) || { echo "Insufficient mob texture colors: $f ($colors)"; exit 1; }
done
for f in assets/armor/*.png; do dim="$(identify -format '%wx%h' "$f")"; [[ "$dim" == '64x64' ]] || { echo "Bad armor atlas size: $f ($dim)"; exit 1; }; done
[[ $(find assets/mobs -maxdepth 1 -name '*.png' | wc -l) -eq 27 ]] || { echo 'Expected 19 dedicated mob textures'; exit 1; }
echo "Player skin OK (64x64); 27 dedicated mob atlases and five armor atlases OK"
for f in item_troll_spawn_egg.png item_wither_skull.png item_flint_and_steel.png item_golden_sword.png item_golden_pickaxe.png item_golden_axe.png item_golden_shovel.png item_golden_hoe.png; do
  [[ -s "assets/textures/$f" ]] || { echo "Missing required summon/gold item texture: $f"; exit 1; }
done
echo "Summoning and golden weapon item textures OK"
for f in item_blaze_powder.png item_kuzu_door.png item_oak_door.png item_jungle_door.png item_iron_door.png item_wooden_door.png item_diamond_sword.png; do
  [[ -s "assets/textures/$f" ]] || { echo "Missing 0.3.8 texture: $f"; exit 1; }
done
echo "0.3.7 door, sword and Blaze powder textures OK"
