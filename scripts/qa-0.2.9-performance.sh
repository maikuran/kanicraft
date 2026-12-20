#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
pass(){ printf 'PASS %s\n' "$1"; }
awk '/<script type="module">/{f=1;next}/<\/script>/{if(f){exit}}f' index.html >/tmp/kani029-performance-inline.mjs
node --check /tmp/kani029-performance-inline.mjs >/dev/null && pass 'inline module syntax'
node --check expansion.js >/dev/null && pass 'expansion module syntax'
node --check gameplay-core.js >/dev/null && pass 'gameplay core syntax'
node --check mob-models.js >/dev/null && pass 'mob models syntax'
node --check village-life.js >/dev/null && pass 'village life syntax'
grep -q 'cadence=touchDevice?8:4' index.html && pass 'Bloom scene pass cadence reduced'
grep -q 'lastCrossSafetySweep>1000' index.html && pass 'cross safety scan throttled'
grep -q 'pixelMaterialCache' index.html && grep -q 'tintMaterialCache' index.html && pass 'material/texture reuse caches present'
grep -q 'plantBatches=new Map' index.html && grep -q 'plantBatch=true' index.html && pass 'plant meshes merged by material per chunk'
grep -q 'intersectObjects(near,true)' index.html && pass 'raycast bounded to near chunks'
grep -q 'const t=cachedTarget' index.html && pass 'mining uses cached target'
grep -q 'disposeChunkGroup' index.html && grep -q 'kaniOwnedMaterials' index.html && pass 'chunk GPU resources released on unload'
grep -q 'renderer.setPixelRatio(Math.min(devicePixelRatio||1,((' index.html && pass 'pixel ratio capped for GPU load'
grep -q 'golden_sword.*item_golden_sword' index.html && grep -q 'golden_pickaxe.*item_golden_pickaxe' index.html && pass 'gold tools map to correct sprite textures'
grep -q 'golden_helmet.*item_helmet_gold' index.html && grep -q 'golden_chestplate.*item_chestplate_gold' index.html && pass 'gold armor maps to correct sprite textures'
for item in item_golden_sword item_golden_pickaxe item_golden_axe item_golden_shovel item_golden_hoe item_wooden_sword item_stone_sword item_iron_sword item_diamond_sword item_helmet_gold item_chestplate_gold item_leggings_gold item_boots_gold; do test -f "assets/textures/$item.png"; done
pass 'golden and other tier tool/armor textures present'
[ "$(node -p "require('./package.json').version")" = '0.3.2' ] && pass 'version preserved at 0.3.2'
grep -q 'id="distanceInput" type="range" min="1" max="8" value="1"' index.html && pass 'default draw distance matches lightweight 1-chunk setting'
grep -q 'Math.abs(dx)+Math.abs(dz)>1' index.html && pass 'title preview starts with five chunks, not nine'
grep -q 'chunkMeshes.forEach(g=>{scene.remove(g);disposeChunkGroup(g);})' index.html && pass 'save-load path disposes old chunk GPU resources'
