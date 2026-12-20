#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
pass(){ echo "PASS $1"; }
fail(){ echo "FAIL $1" >&2; exit 1; }
for f in *.js scripts/*.js; do node --check "$f" >/dev/null || fail "syntax $f"; done
awk '/<script type="module">/{s=1;next}/<\/script>/{s=0}s' index.html >/tmp/kani036-inline.mjs
node --check /tmp/kani036-inline.mjs >/dev/null || fail 'inline syntax'
node <<'NODE'
const fs=require('fs');
const h=fs.readFileSync('index.html','utf8'),e=fs.readFileSync('expansion.js','utf8'),v=fs.readFileSync('village-life.js','utf8'),c=fs.readFileSync('creative-inventory.js','utf8'),g=fs.readFileSync('gameplay-core.js','utf8'),sys=fs.readFileSync('systems020.js','utf8'),p=require('./package.json');
const loot=JSON.parse(fs.readFileSync('assets/loot_tables/entities.json','utf8'));
const recipes=JSON.parse(fs.readFileSync('assets/recipes/beta-core.json','utf8'));
const manifest=JSON.parse(fs.readFileSync('assets/texture-manifest.json','utf8'));
const checks=[
 ['version 0.3.6 and Ancient Trails Update',p.version==='0.3.6'&&h.includes('Kanicraft 0.3.6')&&h.includes('ANCIENT TRAILS UPDATE')],
 ['chunk mesh is retained until rebuilt replacement succeeds',h.includes('async function buildChunk(cx,cz,force=false)')&&h.includes('await buildChunk(nx,nz,true)')&&h.includes('if(previousGroup){scene.remove(previousGroup);disposeChunkGroup(previousGroup);}')],
 ['grass cross cutout threshold raised',h.includes('alphaTest:cutout?.52:0')],
 ['legacy village huts removed and save migration cleanup installed',!e.includes("place(ox+hx+x,h+1,oz+hz+z,'planks')")&&e.includes("if(r<.006){const legacyH=blocks.get(key(ox,h-1,oz))")&&e.includes('removeBlockAt(px,legacyH+1,pz)')],
 ['old deep shafts repaired and destructive carving removed',e.includes("if(r>.965&&r<.972){for(let t=-8;t<=8;t++)")&&!e.includes('for(let yy=2;yy<Math.min(12,top-1);yy++)')],
 ['stone ruin with seeded chest loot',e.includes("if(r>.985)")&&e.includes("seedChest(ox,h,oz")&&e.includes("'diamond',1")],
 ['Nether fortress, chest loot and chunk rebuild',e.includes("if(state.dimension==='nether')")&&e.includes("seedChest(cx0,fy+1,cz0")&&e.includes('api.rebuildChunkAt(cx*16+8,cz*16+8)')],
 ['red Nether sky and fog',e.includes('0xb52b25')&&e.includes('0x8e1d1b')&&sys.includes('if(inNether)skyColor.set(0xb52b25)')],
 ['Blaze rod and powder drops',loot.blaze.some(x=>x[0]==='blaze_rod')&&loot.blaze.some(x=>x[0]==='blaze_powder')],
 ['Blaze powder recipe',JSON.stringify(recipes.blaze_powder).includes('blaze_rod')],
 ['slender sword held ratio and sword art',h.includes("?.17:.36")&&['wooden','stone','iron','golden','diamond'].every(x=>fs.existsSync(`assets/textures/item_${x}_sword.png`))],
 ['door and bed handheld inventory art', ['wooden','oak','jungle','kuzu','iron'].every(x=>fs.existsSync(`assets/textures/item_${x}_door.png`))&&fs.existsSync('assets/textures/item_bed_item.png')&&h.includes("id==='bed'")],
 ['six icon-based creative inventory tabs', ['blocks','decorations','tools','materials','food','other'].every(x=>c.includes(x))&&c.includes("'ブロック'")&&c.includes("'装飾'")&&c.includes("'食べ物'")],
 ['player bed sleep and night skip',h.includes('window.kaniSleeping=true')&&h.includes('setTime?.(300,nextDay)')&&h.includes('camera.rotation.z=Math.PI/2')],
 ['villagers lie down at night',v.includes('v.group.rotation.z=night?Math.PI/2:0')],
 ['block-specific placement sounds and varied mob voices',h.includes('function playBlockPlace')&&h.includes('playbackRate=.82+Math.random()*.34')&&v.includes("playSfx(a.type+'_ambient')")],
 ['metal pack/unpack recipes retained',e.includes('pack_iron:')&&e.includes('unpack_iron:')&&e.includes('pack_gold:')&&e.includes('unpack_gold:')&&e.includes('pack_diamond:')&&e.includes('unpack_diamond:')&&e.includes('pack_emerald:')&&e.includes('unpack_emerald:')],
 ['stone bricks have solid collision',g.includes("'stone_bricks'")],
 ['village audio callback is safely defined',v.includes("const playSfx=typeof api.playSfx==='function'?api.playSfx:()=>{};")],
 ['blaze spawn egg is categorized as other',c.includes("/\\_spawn_egg$/")&&c.includes("?'other'")],
 ['coal, diamond, emerald and lapis items have correct textures', ['item_coal_item','item_diamond','item_emerald','item_lapis','item_iron_ingot','item_gold_ingot'].every(x=>fs.existsSync(`assets/textures/${x}.png`))&&c.includes("coal:'item_coal_item'")&&c.includes("lapis_lazuli:'item_lapis'")],
 ['resource items are stored separately from same-named blocks',c.includes("if(item.kind==='block')")],
 ['metal items and blocks use lit reflective materials and water clearcoat',h.includes('metalness:/ingot/.test(id)?.68:.28')&&h.includes('clearcoat:.92')&&h.includes('metalness:.62')],
 ['no free state reference in creative click handler',c.includes('if(state?.items)state.items.set')&&c.includes('if(state)state.heldItem=item.id')],
 ['door and bed renderers are not crossed plant billboards',h.includes("'door_upper','trapdoor','bed','bed_foot','fence_gate'")&&h.includes('new THREE.PlaneGeometry(.88,.96)')&&h.includes("if(b.type==='door_upper'){}")],
 ['white crossed renderer purge validates perpendicular quads',h.includes('Math.abs(n0.dot(n1))<.12')&&h.includes('kaniForcePurgeWhiteCrossFromRender')],
 ['new independent item sprites exist', ['item_sugar_cane','item_diamond','item_emerald','item_iron_ingot','item_gold_ingot','item_copper_ingot','item_blaze_rod','item_blaze_powder','item_coal_item'].every(x=>fs.existsSync('assets/textures/'+x+'.png'))],
 ['species-specific log top textures are assigned', ['oak_log_top','jungle_log_top','kuzu_log_top'].every(x=>fs.existsSync('assets/textures/'+x+'.png'))&&h.includes("pixelMat('kuzu_log_top')")&&h.includes("materialIndex:type==='grass'?(f===2?2:f===3?3:0):f")],
 ['held item is moved forward and enlarged for hand visibility',h.includes('heldItem.position.set(.48,-.31,-.88)')&&h.includes('target.position.set(.015,-.035,.105)')],
 ['pause overlay opens, pauses simulation, and resumes on touch/keyboard',h.includes('#pause{display:none;')&&h.includes('function openPause()')&&h.includes('function closePause()')&&h.includes("document.querySelector('#pause').style.display='grid'")&&h.includes("if(paused)closePause();else openPause();")&&h.includes("if(e.code==='Escape'&&started&&!paused){openPause();")],
 ['survival cannot alter time speed or world time',sys.includes('syncTimePermissions')&&sys.includes("$('#kwTime').disabled=!creative")&&sys.includes("$('#kwSpeed').disabled=!creative")],
 ['wither skeleton skull drop uses vanilla base chance',e.includes("Math.random()<.025){give('wither_skeleton_skull'")],
 ['Wither ritual requires four soul sand and three skulls',e.includes("const soul=[[-1,0],[0,0],[1,0],[0,1]],skulls=[[-1,2],[0,2],[1,2]]")],
 ['door, fence, bed and trapdoor crafting recipes exist',e.includes('wooden_door:[{planks:6}')&&e.includes('oak_door:[{oak_planks:6}')&&e.includes('jungle_door:[{jungle_planks:6}')&&e.includes('kuzu_door:[{kuzu_planks:6}')&&e.includes('fence:[{')&&e.includes('fence_gate:[{')&&e.includes('bed:[{')&&e.includes('trapdoor:[{')]
];
for(const [name,ok] of checks){console.log((ok?'PASS ':'FAIL ')+name);if(!ok)process.exitCode=1;}
const missing=manifest.filter(x=>!fs.existsSync(x.replace(/^\.\//,'')));
if(missing.length){console.error('Missing manifest assets:',missing);process.exitCode=1;}else console.log('PASS texture manifest assets exist');
if(process.exitCode)process.exit(process.exitCode);
NODE
bash scripts/validate.sh >/tmp/kani036-validate.log || { cat /tmp/kani036-validate.log; fail 'static validation'; }
pass 'syntax, features, textures and atlas validation'
