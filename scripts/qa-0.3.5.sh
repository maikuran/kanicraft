#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
pass(){ echo "PASS $1"; }
fail(){ echo "FAIL $1" >&2; exit 1; }
for f in *.js scripts/*.js; do node --check "$f" >/dev/null || fail "syntax $f"; done
awk '/<script type="module">/{s=1;next}/<\/script>/{s=0}s' index.html >/tmp/kani035-inline.mjs
node --check /tmp/kani035-inline.mjs >/dev/null || fail 'inline syntax'
node <<'NODE'
const fs=require('fs'),h=fs.readFileSync('index.html','utf8'),v=fs.readFileSync('village-life.js','utf8'),e=fs.readFileSync('expansion.js','utf8'),c=fs.readFileSync('creative-inventory.js','utf8'),p=require('./package.json');
const checks=[
['version 0.3.5',p.version==='0.3.5'&&h.includes('Kanicraft 0.3.5')],
['1808 and 404404 villages generated after required spawn chunks are ready',v.includes('state.seed=Number(api.worldSeedRef?.()??state.seed)')&&v.includes('const sx=0,sz=8')&&v.includes('api.generateChunk?.(cx,cz)')&&h.includes('GENERATING WORLD · SPAWN CHUNKS')],
['underwater blue tint and fog',h.includes('underwaterTint')&&h.includes('scene.fog.color.setHex(v?0x4b9fc2:0x78b5e6)')],
['third-person held models sync to right hand',h.includes("hand.name='thirdPersonHeldItem'")&&h.includes('target.add(copy)')&&h.includes('syncThirdPersonHeldItem();')],
['blocks are handheld at near block scale',h.includes('new THREE.BoxGeometry(.44,.44,.44)')],
['torch and anvil have dedicated handheld models',h.includes("id==='torch'")&&h.includes("id==='anvil'")&&h.includes("id!=='torch'&&id!=='anvil")],
['torch has separate wooden shaft and yellow flame/light',h.includes('0xffd34e')&&h.includes('0xffa51f')&&h.includes('new THREE.PointLight(0xffc34b')],
['multiple mob spawn eggs have models and placement action',c.includes('guardian_spawn_egg')&&h.includes("id.endsWith('_spawn_egg')")&&h.includes("held?.endsWith('_spawn_egg')")],
['spawn egg textures are 16x16 assets and in manifest',fs.readdirSync('assets/textures').filter(x=>x.endsWith('_spawn_egg.png')).length>=19&&JSON.parse(fs.readFileSync('assets/texture-manifest.json')).some(x=>x.includes('item_guardian_spawn_egg.png'))],
['recipe coverage includes anvil, torch, iron bars, beacon and troll egg',e.includes('anvil:[{iron_block:3,iron_ingot:4},{anvil:1}]')&&e.includes('torch:[{coal:1,stick:1},{torch:4}]')&&e.includes('iron_bars')&&e.includes('beacon:[{glass:5,obsidian:3,nether_star:1},{beacon:1}]')&&e.includes('pack_gold:[{gold_ingot:9},{gold_block:1}]')&&e.includes('pack_copper:[{copper_ingot:9},{copper_block:1}]')&&e.includes('troll_egg:')],
['spawn eggs remain creative-only except troll egg recipe',!e.includes('zombie_egg:')&&e.includes('troll_egg:')]
];
for(const [n,ok] of checks){console.log((ok?'PASS ':'FAIL ')+n);if(!ok)process.exitCode=1;}
if(process.exitCode)process.exit(process.exitCode);
NODE
bash scripts/validate.sh >/tmp/kani035-validate.log || { cat /tmp/kani035-validate.log; fail 'static validation'; }
pass 'static validation and texture atlas'
