#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
pass(){ printf 'PASS %s\n' "$1"; }
fail(){ printf 'FAIL %s\n' "$1" >&2; exit 1; }
for f in *.js scripts/*.js; do node --check "$f" >/dev/null || fail "JavaScript syntax: $f"; done
awk 'BEGIN{s=0} /<script type="module">/{s=1;next} /<\/script>/{s=0} s{print}' index.html >/tmp/kanicraft-034-inline.mjs
node --check /tmp/kanicraft-034-inline.mjs >/dev/null || fail 'inline JavaScript syntax'
pass 'JavaScript syntax (modules and inline game script)'
node - <<'NODE'
const fs=require('fs');
const html=fs.readFileSync('index.html','utf8'),e=fs.readFileSync('expansion.js','utf8'),v=fs.readFileSync('village-life.js','utf8'),p=JSON.parse(fs.readFileSync('package.json','utf8'));
const checks=[
 ['release version is 0.3.4',p.version==='0.3.4'&&html.includes('v0.3.4')],
 ['third-person item is parented to right hand and synchronized',html.includes("rig.userData.bones?.rightItem||rig.userData.bones?.rightArm")&&html.includes("hand.name='thirdPersonHeldItem'")&&html.includes('syncThirdPersonHeldItem()')&&html.includes('target.visible=!!heldItemId')],
 ['Holy Sword is diagonal in the same sprite family as swords',html.includes("holy_sword:'item_holy_sword'")&&fs.existsSync('assets/textures/item_holy_sword.png')],
 ['all swords use 1.6 attack speed / 12.5 ticks',e.includes('holy_sword:12.5,wooden_sword:12.5,golden_sword:12.5,stone_sword:12.5,iron_sword:12.5,diamond_sword:12.5')],
 ['selected tool controls mining rather than hidden inventory',html.includes('function selectedMiningTool()')&&html.includes('stats=toolStats[id]')],
 ['pickaxe, axe and shovel have separate speed tables',html.includes('wooden_pickaxe:{tier:0,speed:2}')&&html.includes('golden_pickaxe:{tier:0,speed:12}')&&html.includes('wooden_axe:{tier:0,speed:2}')&&html.includes('wooden_shovel:{tier:0,speed:2}')],
 ['correct pickaxe tier controls ore drops while hand mining remains possible',html.includes('function canHarvest(type,pick)')&&html.includes('return req===undefined||pick.tier>=req')&&html.includes('bedrock')&&html.includes('適正ツルハシが必要')],
 ['iron bars connect to neighboring bars and solid blocks',html.includes("const connects=(dx,dz)=>")&&html.includes('if(n)zArm(-1);if(s)zArm(1);if(w)xArm(-1);if(e)xArm(1);')],
 ['iron door is append-only in block list and has recipe/open/collision',html.includes("['鉄のドア','iron_door','🚪']")&&e.includes('iron_door:[{iron_ingot:6},{iron_door:3}]')&&html.includes("b.type==='iron_door'")&&html.includes("/^(wooden|oak|jungle|kuzu|iron)_door$/")],
 ['Godray screen-space shafts are implemented and user-toggleable',html.includes('function initKaniGodrays()')&&html.includes('kaniGodrayMaterial')&&html.includes('Godray + Bloom')],
 ['bloom uses current frame and reduced bright-pass to avoid white trails',html.includes('renderer.setRenderTarget(kaniBloomTarget);renderer.clear();renderer.render(scene,activeCamera)')&&html.includes('vec3(.84)')&&html.includes('uStrength:{value:.16}')],
 ['water has stronger multi-direction vertex waves',html.includes('transformed.y += sin(kaniA)*0.115+sin(kaniB)*0.065')],
 ['Nether uses red sky, fog and warm ambient lighting',e.includes('netherSky?0x9b342d:0x78b5e6')&&e.includes('0x70251f')&&e.includes('0xff6840')],
 ['torch uses warm yellow light and emissive color',html.includes('0xffc65f,1.05,9,2')&&html.includes('0xffb94f')],
 ['desert, ice and snowy taiga have separate vegetation tables',html.includes("biome==='desert'||biome==='badlands'")&&html.includes("biome==='ice'")&&html.includes("biome==='snowy_taiga'")],
 ['gatherable bushes are biome-gated and exclude desert/ice',v.includes('bushRegions')&&v.includes("snowy_taiga:['berry','herb']")&&!v.includes("desert:['carrot'")&&!v.includes("ice:['carrot'")],
 ['village seed guide explicitly lists guaranteed near-spawn seeds',e.includes("['村あり',1808]")&&e.includes("['村あり・別配置',404404]")&&e.includes('必ず生成')],
];
for(const [name,ok] of checks){console.log(`${ok?'PASS':'FAIL'} ${name}`);if(!ok)process.exitCode=1;}
if(process.exitCode)process.exit(process.exitCode);
console.log('PASS v0.3.4 feature checks');
NODE
