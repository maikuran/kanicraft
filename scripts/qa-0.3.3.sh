#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
pass(){ printf 'PASS %s\n' "$1"; }
fail(){ printf 'FAIL %s\n' "$1" >&2; exit 1; }
for f in *.js scripts/*.js; do node --check "$f" >/dev/null || fail "JavaScript syntax: $f"; done
awk 'BEGIN{s=0} /<script type="module">/{s=1;next} /<\/script>/{s=0} s{print}' index.html >/tmp/kanicraft-033-inline.mjs
node --check /tmp/kanicraft-033-inline.mjs >/dev/null || fail 'inline JavaScript syntax'
pass 'JavaScript syntax (modules and inline game script)'
node - <<'NODE'
const fs=require('fs');
const html=fs.readFileSync('index.html','utf8'),v=fs.readFileSync('village-life.js','utf8'),e=fs.readFileSync('expansion.js','utf8'),s=fs.readFileSync('systems020.js','utf8');
const checks=[
 ['separate house, church, well and open farm builders', ['function buildHouse','function buildChurch','function buildWell','function buildOpenFarm'].every(x=>v.includes(x))],
 ['dedicated Villagerism cleric and Holy Sword trade',v.includes("professions[5]")&&v.includes("'聖職者'")&&v.includes("'holy_sword'")],
 ['morning and evening prayer schedules with arm animation',v.includes("prayer=(v.role==='priest'&&!night)||(day>=315&&day<365)||(day>=900&&day<945)")&&v.includes('prayerArms')],
 ['profession-specific villager offers',v.includes('const professions=')&&v.includes('function openTrade')],
 ['bed, furnace, spawn-anchor and beacon recipes in primary inventory', ['id:\'bed\'','id:\'furnace\'','id:\'spawn_anchor\'','id:\'beacon\''].every(x=>s.includes(x))],
 ['Wither Nether Star drop and beacon recipe',fs.readFileSync('assets/loot_tables/entities.json','utf8').includes('"nether_star"')&&e.includes('beacon:[{glass:5,obsidian:3,nether_star:1}')],
 ['beacon effects are death-cleared and KAR-persisted',e.includes('function applyBeaconBuff')&&e.includes('kanicraft-player-death')&&e.includes('beaconBuffs:[...state.beaconBuffs]')],
 ['all beacon effect types have actual player effects',html.includes('jumpBoost')&&e.includes("state.effects.get('strength')")&&e.includes("state.effects.has('fire_resistance')")&&html.includes("get?.('speed')")],
 ['tool durability values match requested tiers',e.includes('wooden:40,stone:150,iron:360,gold:220,diamond:900')],
 ['armor durability and Holy Sword durability',e.includes('holy_sword:520')&&e.includes('iron_chestplate:360')&&e.includes('golden_chestplate:220')&&e.includes('diamond_chestplate:900')],
 ['waterlogged placement, physics and KAR serialization',html.includes('inWaterCell=b.type===\'water\'&&waterloggable')&&html.includes('old?.type===\'water\'&&waterloggable')&&e.includes('b.waterlogged?1:0')&&e.includes('waterlogged?{waterlogged:true}:{}')],
 ['Yomogi is the UI font',html.includes('font-family:"Yomogi",system-ui,sans-serif')&&html.includes('family=Yomogi')],
 ['seeded village spawn shortcuts',e.includes("['村あり',1808]")&&v.includes("[1808,404404]")],
 ['waterlogged block overlay and custom beacon geometry',html.includes('wb?.waterlogged')&&html.includes("else if(b.type==='beacon')")],
 ['iron bars are a real placeable block with a dedicated grille model',html.includes("['鉄格子','iron_bars','▥']")&&html.includes("else if(b.type==='iron_bars')")&&html.includes("iron_bars:pixelMat('iron_bars')")],
 ['iron bars do not occlude adjacent full-block faces',html.includes("'kuzu_leaves','iron_bars','torch'")&&fs.readFileSync('gameplay-core.js','utf8').includes("'ice','iron_bars','leaves'")],
];
for(const [name,ok] of checks){console.log(`${ok?'PASS':'FAIL'} ${name}`);if(!ok)process.exitCode=1;}
if(process.exitCode)process.exit(process.exitCode);
for(const file of ['item_holy_sword.png','item_raw_beef.png','item_cooked_beef.png','item_raw_porkchop.png','item_cooked_porkchop.png','item_raw_chicken.png','item_cooked_chicken.png','item_raw_mutton.png','item_cooked_mutton.png','oak_fence.png','jungle_fence.png','kuzu_fence.png','iron_bars.png'])if(!fs.existsSync('assets/textures/'+file))throw Error('Missing texture '+file);
console.log('PASS updated pixel textures');
NODE
