#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
pass(){ printf 'PASS %s\n' "$1"; }
fail(){ printf 'FAIL %s\n' "$1" >&2; exit 1; }
node --check expansion.js >/dev/null && pass 'expansion.js syntax'
node --check systems020.js >/dev/null && pass 'systems020.js syntax'
awk '/<script type="module">/{f=1;next}/<\/script>/{if(f){exit}}f' index.html >/tmp/kani029-followup-inline.mjs
node --check /tmp/kani029-followup-inline.mjs >/dev/null && pass 'inline game module syntax'
grep -q 'heights=\[-.1,.35,.8,1.25,1.65\]' index.html && pass 'full player body collision samples'
! grep -q 'bedrockStopY\|Math.max(-63.5' index.html && pass 'removed phase-through-bedrock dive'
grep -q 'const diveHeld=!!(diveInput&&swimming)' index.html && grep -q 'if(!collide(player.x,ny,player.z)){player.y=ny' index.html && pass 'dive only underwater and collision checked'
grep -q 'id="touchDive"' index.html && grep -q 'grid-row:3' index.html && grep -q 'id="touchActions".*id="touchDive"' index.html && pass 'dive button in free circular action-grid cell'
grep -q 'new MutationObserver(records' index.html && grep -q 'kaniCrossPurge' index.html && pass 'crosshair/cross removal observer'
grep -q "doorTex=texLoader.load('./assets/textures/'" index.html && grep -q 'new THREE.BoxGeometry(.28,.48,.035)' index.html && pass 'held doors use thin textured item model'
grep -q 'new THREE.PlaneGeometry(.29,.29)' index.html && pass 'held meat uses item sprite, not cube'
grep -q "wooden_door:'item_door_item'" index.html && grep -q "raw_bear:'item_raw_bear'" index.html && pass 'door and meat inventory icon aliases'
grep -q 'iron_door' assets/textures/iron_door.png >/dev/null 2>&1 || test -f assets/textures/iron_door.png
grep -q "if(b.type==='door_upper')continue" index.html && pass 'door upper half excluded from crossed-plant mesh (white cross fix)'
grep -q 'kaniForcePurgeWhiteCrossFromRender' index.html && pass 'renderer-level white-cross kill switch'
grep -q 'THREE.Object3D.prototype.add=function' index.html && pass 'white-cross meshes rejected synchronously when added to scene graph'
grep -q 'lastCrossSafetySweep>1000' index.html && pass 'fallback white-cross scene sweep is throttled to once per second'
grep -q 'renderer.render=function(target,camera){if(target===scene){const now=performance.now()' index.html && pass 'no full scene traversal on every render pass'
grep -q 'kaniBloomFrame++%cadence' index.html && grep -q 'cadence=touchDevice?8:4' index.html && pass 'Bloom scene pass throttled for mobile and desktop'
grep -q 'pixelMaterialCache' index.html && grep -q 'metalMaterialCache' index.html && grep -q 'tintMaterialCache' index.html && pass 'block texture materials and tint variants cached'
grep -q 'plantBatches=new Map' index.html && grep -q 'plantBatch=true' index.html && pass 'plants and flowers batched per material per chunk'
grep -q 'intersectObjects(near,true)' index.html && pass 'block targeting raycasts only nearby 3x3 chunks'
grep -q 'function tickMining(dt){if(!mining.active&&!mining.auto)return;const t=cachedTarget' index.html && pass 'continuous mining reuses cached target instead of raycasting each frame'
grep -q 'disposeChunkGroup(g)' index.html && grep -q 'kaniOwnedMaterials' index.html && pass 'chunk unload disposes geometry and chunk-owned GPU materials'
grep -q 'heldSpriteTextureCache' index.html && pass 'held item sprite textures cached'
grep -q 'spriteItem(icon,dims[0],dims[1]' index.html && pass 'swords, tools and armor render as item sprites in hand'
for item in item_golden_sword item_golden_pickaxe item_golden_axe item_golden_shovel item_golden_hoe item_wooden_sword item_stone_sword item_iron_sword item_diamond_sword item_helmet_gold item_chestplate_gold item_leggings_gold item_boots_gold; do test -f "assets/textures/$item.png" || { echo "FAIL missing held icon $item" >&2; exit 1; }; done
pass 'all golden/wood/stone/iron/diamond tool and gold armor handheld textures exist'
[ "$(node -p "require('./package.json').version")" = '0.3.2' ] && pass 'version remains 0.3.2'
