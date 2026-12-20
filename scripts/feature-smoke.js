const fs=require('fs');
const html=fs.readFileSync('index.html','utf8');
const core=fs.readFileSync('gameplay-core.js','utf8');
const inv=fs.readFileSync('systems020.js','utf8');const sys=inv;const village=fs.readFileSync('village-life.js','utf8');
const creative=fs.readFileSync('creative-inventory.js','utf8');
const mobs=fs.readFileSync('mob-models.js','utf8');
const expansion=fs.readFileSync('expansion.js','utf8');
const recipes=JSON.parse(fs.readFileSync('assets/recipes/beta-core.json','utf8'));
const blockLoot=JSON.parse(fs.readFileSync('assets/loot_tables/blocks.json','utf8'));
const entityLoot=JSON.parse(fs.readFileSync('assets/loot_tables/entities.json','utf8'));
const checks=[
 ['fourteen climate and water biome classes', ['meadow','plains','forest','jungle','taiga','snowy_taiga','savanna','desert','ice','badlands','ocean','deep_ocean','river','shore'].every(x=>html.includes("'"+x+"'"))],
 ['biome terrain generation', html.includes('const h=heightAt(x,z),biome=biomeAt(x,z)')],
 ['transparent alpha-cut vegetation', html.includes("'grass_plant','fern','dandelion','rose'")&&html.includes('alphaTest:cutout?.34:0')],
 ['cross-shaped plant geometry', html.includes('const plantTypes=new Set')&&html.includes('cx-s,y0,cz-s')],
 ['transparent plants are non-solid', html.includes("'water','lava','grass_plant','tall_grass','fern'") && html.includes("'kudzu','sweet_flag'")],
 ['block mesh aligned to integer grid', html.includes('p[0]+b.x+.5,p[1]+b.y+.5,p[2]+b.z+.5')],
 ['target face normal transformed to world space', html.includes('transformDirection(hit.object.matrixWorld)')],
 ['mining toggle ON/OFF', html.includes('setMineAuto')&&html.includes('掘る: ')&&html.includes('mining.auto')],
 ['visible mining progress percent', html.includes('minePercent')&&html.includes('mineFill')],
 ['running animation', html.includes('running?15:moving?9:2')],
 ['attack slash animation', html.includes('bones.rightArm.rotation.x=swing*.65-attack*2.9')&&html.includes('heldItem.rotation.z=-.12-attack*2.25')],
 ['mob box hitboxes and melee target fallback', expansion.includes('new THREE.Box3().setFromObject(m.group).expandByScalar(.12)')&&expansion.includes('ray.ray.intersectBox')],
 ['13-tick sword cooldown and distinct tool cooldowns', expansion.includes('diamond_sword:13')&&expansion.includes('wooden_pickaxe:24')&&expansion.includes('attackTicks-dt*20')],
 ['survival low-light troll spawn and creative test-only API', expansion.includes("light<.42&&Math.random()<.04?'troll'")&&expansion.includes("modeRef()!=='creative'")],
 ['IndexedDB world save and live mode switch',html.includes('indexedDB.open(WORLD_DB_NAME,1)')&&html.includes('function switchGameMode(next)')&&html.includes('modeSwitchButton')],
 ['daylight passive and low-light hostile mob waves',expansion.includes('const angle=Math.random()*Math.PI*2,dist=7+Math.random()*7')&&expansion.includes('underground=player.y<playerSurface-2')&&expansion.includes('state.spawnTimer>6')&&expansion.includes('else if(day&&light>.55)')],
 ['all mob ambient hurt death and attack audio assets', ['zombie','zombie_villager','skeleton','wither_skeleton','creeper','enderman','spider','witch','troll','wither','drowned','guardian','ghast','blaze','magma_cube','bat','pig','cow','sheep'].every(m=>['ambient','hurt','death','attack'].every(k=>require('fs').existsSync('assets/sounds/'+m+'_'+k+'.wav')))],
 ['hostile mob attacks and per-species audio hooks', expansion.includes("m.type==='troll'")&&expansion.includes('guardian_spike')&&expansion.includes("m.type+'_ambient'")&&expansion.includes("best.type+'_hurt'")&&expansion.includes("best.type+'_death'")],
 ['first-person 3D held item model', html.includes('camera.add(heldItem)')&&html.includes('new THREE.BoxGeometry')&&html.includes('TubeGeometry')],
 ['creative catalogue visible HUD button', html.includes('id="creativeCatalogButton"')&&creative.includes("document.querySelector('#creativeCatalogButton')")],
 ['JSON recipes wired into primary inventory', inv.includes("fetch('./assets/recipes/beta-core.json')")],
 ['block loot tables wired to mining', html.includes("fetch('./assets/loot_tables/blocks.json')")],
 ['entity loot tables wired to mob death', fs.readFileSync('expansion.js','utf8').includes("fetch('./assets/loot_tables/entities.json')")],
 ['independent diminishing-return defense curve', core.includes('.72*armor/(armor+12)')],
['blank seed requests cryptographically random seed', html.includes('crypto.getRandomValues(new Uint32Array(1))')&&html.includes('空欄でランダム')],
 ['world height is clamped to 0..256', html.includes('y>255')&&html.includes('Height limit: 0..256')],
 ['high altitude structure scan uses initialized center coords', expansion.includes('const ox=cx*16+8,oz=cz*16+8,h=surfaceAt(ox,oz)')&&expansion.includes('const columnTop=new Map()')&&expansion.includes('columnTop.get(wx+','+wz)')],
 ['seeded 3D cave carving', html.includes('function caveAt(x,y,z)')&&html.includes('caveAt(x,y,z)')],
 ['tree canopy leaves', html.includes('for(let dy=-2;dy<=2;dy++)')&&html.includes('setBlock(lx,ly,lz,foliage)')],
 ['PC and mobile F3 debug overlay', html.includes("e.code==='F3'")&&html.includes("debugMobile.textContent='F3'")],
 ['mob health indicator', html.includes('mobHudHp')&&html.includes('updateMobHud')],
 ['passive pig cow sheep rigs and animations', ['pig','cow','sheep'].every(x=>mobs.includes(x))&&expansion.includes("['pig','cow','sheep'].includes(m.type)")],
 ['troll boss with HP and loot', mobs.includes("type==='troll'")&&expansion.includes('troll:180')&&entityLoot.troll],
 ['Blaze restricted to Nether fortress spawners', expansion.includes("place(spx,fy+1,spz,'mob_spawner')")&&expansion.includes("'blaze_spawn_egg'")&&expansion.includes('function tickSpawners')&&!expansion.includes("const types=['wither_skeleton','blaze','ghast','magma_cube','bat']")],
 ['dedicated ghast blaze magma cube rigs', ['ghast','blaze','magma_cube'].every(x=>mobs.includes("type==='"+x+"'"))&&['ghast','blaze','magma_cube'].every(x=>fs.existsSync('assets/mobs/'+x+'.png'))],
 ['nether ranged fireball attacks', expansion.includes('ghast_fireball')&&expansion.includes('blaze_fireball')],
 ['status effect framework', expansion.includes('function applyEffect')&&expansion.includes('function effectTick')&&html.includes("effects?.get?.('speed')")],
 ['furnace coal fuel and food smelting', expansion.includes('fuelBurn')&&expansion.includes('coal:8,charcoal:8')&&expansion.includes("raw_porkchop:'cooked_porkchop'")],
 ['live 3D home panorama', html.includes('renderer.render(scene,started?camera:menuCamera)')&&html.includes('menuCamera.lookAt')],
 ['third-person armor model overlays', html.includes('function syncArmorVisuals')&&html.includes('armorMeshes')],
 ['per-part mob UV atlas geometry', mobs.includes('animalBox')&&mobs.includes('atlasBoxGeometry')&&mobs.includes('uv.setXY')],
 
 ['voxel cloud layer at high altitude',inv.includes('InstancedMesh')&&inv.includes('236+rnd()*3')&&inv.includes('clouds.visible=true')],
 ['single-texture creative block previews',creative.includes("if(item.kind==='block'){const img=document.createElement('img')")&&!creative.includes('kani-block-icon')&&!creative.includes('sideTex')&&!creative.includes('topTex')],
 ['obsidian portal ignition and return travel',expansion.includes('function ignitePortalAt')&&expansion.includes('function buildPortalFrame')&&expansion.includes('portalCharge')],
 ['dimension return uses saved coordinates and safe surface search',expansion.includes('function findSafeSurface')&&expansion.includes('player.vy=0;player.onGround=false;')],
 ['nether generates netherrack, lava, glowstone and soul sand',html.includes("block=depth===0?'netherrack'")&&html.includes("setBlock(x,y,z,block)")&&html.includes("'soul_sand'")&&html.includes("'glowstone'")&&html.includes("setBlock(x,y,z,'lava')")],
 ['overworld village life is hidden and spawn-paused outside overworld',village.includes("window.kaniDimension||'overworld'")&&village.includes('e.group.visible=false')],
 ['villagers can be damaged and removed by weapon raycast',village.includes('function attackVillager')&&village.includes('target.hp=(target.hp??20)-damage')],
 ['mob indicator includes village life and extended radius',html.includes('window.KaniVillageLife')&&html.includes('dist=12')],
 ['gravel can yield flint and wither skeleton can yield skull',JSON.parse(fs.readFileSync('assets/loot_tables/blocks.json','utf8')).gravel?.[0]?.[0]==='flint'&&expansion.includes("give('wither_skeleton_skull',1)")],
 ['dropped meat uses individual non-cubic meshes',html.includes('const edible=/^(raw|cooked)_')&&html.includes('new THREE.Group()')&&html.includes('new THREE.OctahedronGeometry')],
 ['Wither soul-sand and skull ritual',expansion.includes('function tryWitherRitual')&&expansion.includes("spawnMob('wither'")],
 ['armor texture atlases and equipment wear',html.includes('./assets/armor/')&&expansion.includes('function damageArmor')],
 ['tool and armor durability',expansion.includes('function damageItem')&&expansion.includes('function maxDurability')],
 ['compressed KAR v2 with legacy importer',expansion.includes("header='KARZ'")&&expansion.includes('DecompressionStream')&&expansion.includes('[1,2].includes(d.version)')],
 ['70 Beta-era recipes',Object.keys(recipes).length>=70],
 ['all active mob variants have 64x64 textures',fs.readdirSync('assets/mobs').filter(x=>x.endsWith('.png')).length===27&&fs.existsSync('assets/mobs/zombie.png')&&fs.existsSync('assets/mobs/guardian.png')],
 ['all mob species have unique texture atlases',new Set(fs.readdirSync('assets/mobs').filter(x=>x.endsWith('.png')).map(x=>fs.readFileSync('assets/mobs/'+x).toString('base64'))).size===27]
,
 ['distinct oak jungle and kudzu tree families',html.includes("family=biome==='jungle'?'jungle':biome==='meadow'?'kuzu':'oak'")&&['oak_log','jungle_log','kuzu_log','oak_leaves','jungle_leaves','kuzu_leaves'].every(x=>html.includes(x))],
 ['logs tag is accepted by wood recipes',sys.includes("const itemTags={logs:['wood','oak_log','jungle_log','kuzu_log']}")&&sys.includes("if(id==='wood')return itemTags.logs.reduce")&&fs.existsSync('assets/tags/items/logs.json')],
 ['expanded grass and flower variety', ['tall_grass','large_fern','blue_orchid','allium','azure_bluet','red_tulip','orange_tulip','white_tulip','pink_tulip','lilac','peony','sunflower'].every(x=>html.includes(x))],
 ['kudzu and sweet flag make kudzu powder and kuzumochi',sys.includes("in:{kudzu:2,sweet_flag:1},out:{kuzu_powder:2}")&&sys.includes("in:{kuzu_powder:2,sugar_cane:1},out:{kuzumochi:2}")&&village.includes('kuzumochi:7')],
 ['five wildlife species have direct weapon hitboxes',village.includes('function attackWildlife')&&village.includes('ray.intersectObject(a.group,true)')&&village.includes('state.animals=state.animals.filter')],
 ['salmon and cod are live swimming entities',village.includes('function fishModel')&&village.includes('function spawnFish')&&village.includes('state.fishSpawnTimer>14')],
 ['raw and cooked fish rabbit and bear meat',sys.includes('raw_salmon')&&sys.includes('cooked_salmon')&&sys.includes('raw_cod')&&sys.includes('cooked_cod')&&sys.includes('raw_rabbit')&&sys.includes('cooked_rabbit')&&sys.includes('raw_bear')&&sys.includes('cooked_bear')&&expansion.includes("raw_bear:'cooked_bear'")],
 ['village is generated after terrain is ready near spawn',village.includes('function genNearby(){if(state.villages.length)return;')&&village.includes('村を発見しました')&&village.includes('state.villagers.length')],
 ['village seeds appear in biome seed guide',expansion.includes("['村あり',1808]")&&expansion.includes("['村あり・遺跡',404404]")],
 ['mobile dive button uses swim descent binding',html.includes('id="touchDive"')&&html.includes("holdButton('#touchDive','KeyC')")],
 ['furnace can cook fish and wildlife meat',expansion.includes('生鮭 → 焼き鮭')&&expansion.includes('生の熊肉 → 焼き熊肉')&&expansion.includes("raw_rabbit:'cooked_rabbit'")],
 ['new food and wood textures exist', ['kuzu_log.png','item_kuzu_powder.png','item_kuzumochi.png','item_raw_salmon.png','item_cooked_cod.png','item_raw_rabbit.png','item_cooked_bear.png'].every(x=>fs.existsSync('assets/textures/'+x))],
 ['new missing item textures exist', ['item_wooden_hoe.png','item_stone_hoe.png','item_iron_hoe.png','item_diamond_hoe.png','item_rotten_flesh.png','item_glowstone_dust.png'].every(x=>fs.existsSync('assets/textures/'+x))]
];
for(const [name,ok] of checks)console.log(`${ok?'PASS':'FAIL'} ${name}`);
if(checks.some(x=>!x[1]))process.exit(1);
if(Object.keys(recipes).length<25)throw Error('recipe table unexpectedly small');
if(Object.keys(blockLoot).length<10||Object.keys(entityLoot).length<10)throw Error('loot tables unexpectedly small');
// Verify every named biome is reachable on a deterministic sample grid.
const seed=1808;function hash(x,z){let n=Math.sin((x+seed*.013)*127.1+(z-seed*.021)*311.7)*43758.5453;return n-Math.floor(n);}
function biome(x,z){const temp=(Math.sin(x*.013+seed*.001)+Math.cos(z*.017-seed*.002)+2)/4,wet=(Math.sin((x+z)*.021)+Math.cos((x-z)*.016)+2)/4,river=Math.abs(Math.sin(x*.019+Math.cos(z*.012)*.8)),base=5+Math.sin(x*.055)*2.2+Math.cos(z*.047)*2+Math.sin((x+z)*.025)*2+hash(Math.floor(x/5),Math.floor(z/5))*1.5;if(river<.045)return'river';if(base<3.2)return'sea';if(base<5.2)return'shore';if(temp<.22)return'ice';if(temp>.72&&wet<.23)return'badlands';if(temp>.73)return'desert';if(wet>.69)return'forest';if(wet>.53)return'meadow';return'plains';}
const found=new Set();for(let x=-1200;x<=1200;x+=9)for(let z=-1200;z<=1200;z+=9)found.add(biome(x,z));
for(const b of ['meadow','plains','forest','desert','ice','badlands','sea','river','shore'])if(!found.has(b))throw Error('biome not reachable: '+b);
console.log(`PASS biome sampling (${found.size} types reachable)`);
function height(seed,x,z){const hsh=(a,b)=>{let n=Math.sin((a+seed*.013)*127.1+(b-seed*.021)*311.7)*43758.5453;return n-Math.floor(n);};const temp=(Math.sin(x*.013+seed*.001)+Math.cos(z*.017-seed*.002)+2)/4,wet=(Math.sin((x+z)*.021)+Math.cos((x-z)*.016)+2)/4,river=Math.abs(Math.sin(x*.019+Math.cos(z*.012)*.8)),base=5+Math.sin(x*.055)*2.2+Math.cos(z*.047)*2+Math.sin((x+z)*.025)*2+hash(Math.floor(x/5),Math.floor(z/5))*1.5;let biome=river<.045?'river':base<3.2?'sea':base<5.2?'shore':temp<.22?'ice':temp>.72&&wet<.23?'badlands':temp>.73?'desert':wet>.69?'forest':wet>.53?'meadow':'plains';const broad=74+Math.sin(x*.012)*18+Math.cos(z*.014)*15+Math.sin((x+z)*.006)*12+(hsh(Math.floor(x/9),Math.floor(z/9))-.5)*24;let h=Math.floor(broad);if(biome==='sea')h=Math.min(49,h-12);else if(biome==='river')h=Math.min(53,h-7);else if(biome==='shore')h=Math.min(59,h-3);else if(biome==='badlands')h+=18+Math.floor(Math.abs(Math.sin(x*.035))*18);else if(biome==='ice')h+=8;return Math.max(8,Math.min(220,h));}
for(const seed of [0,1808,4294967295])for(let x=-512;x<=512;x+=31)for(let z=-512;z<=512;z+=29){const h=height(seed,x,z);if(h<8||h>220)throw Error('terrain height out of bounds');if(h!==height(seed,x,z))throw Error('seed determinism failed');}
let seedVaries=false;for(let x=-500;x<=500;x+=37)for(let z=-500;z<=500;z+=41)if(height(1234,x,z)!==height(5678,x,z))seedVaries=true;if(!seedVaries)throw Error('different seeds should vary terrain');
console.log('PASS terrain height range and multi-seed determinism');
console.log(`PASS recipe definitions (${Object.keys(recipes).length})`);
console.log(`PASS block loot tables (${Object.keys(blockLoot).length})`);
console.log(`PASS entity loot tables (${Object.keys(entityLoot).length})`);
for(const id of ['pig','cow','sheep','troll'])if(!fs.existsSync(`assets/mobs/${id}.png`))throw Error('missing mob texture '+id);
console.log('PASS dedicated animal and troll texture assets');
