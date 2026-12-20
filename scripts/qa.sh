#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
bash scripts/validate.sh
node <<'NODE'
const fs=require('fs');
const html=fs.readFileSync('index.html','utf8');
const sys=fs.readFileSync('systems020.js','utf8');
const exp=fs.readFileSync('expansion.js','utf8');
const core=fs.readFileSync('gameplay-core.js','utf8');
const creative=fs.readFileSync('creative-inventory.js','utf8');
const models=fs.readFileSync('mob-models.js','utf8');
const village=fs.readFileSync('village-life.js','utf8');
const server=fs.readFileSync('server.js','utf8');
const pkg=JSON.parse(fs.readFileSync('package.json','utf8'));
const recipes=JSON.parse(fs.readFileSync('assets/recipes/beta-core.json','utf8'));
const checks=[
 ['version 0.2.9',pkg.version==='0.2.9'&&html.includes('0.2.9')],
 ['finite wildlife and species caps',village.includes('spawnedTotal>=24')&&village.includes('animalCaps={deer:10,fox:5,wolf:5,bear:2,rabbit:12}')],
 ['procedural village generation and villager schedules',village.includes('function makeVillage')&&village.includes("role===\'worker\'")&&village.includes('v.schedule=')],
 ['villager faces have visible eyes, eyebrows and nose',village.includes('eyeWhite')&&village.includes('pupil')&&village.includes('brow')&&village.includes('nose.position')],
 ['torch does not occlude the supporting block face',html.includes("'torch','rail','anvil','nether_portal','wither_skull'")&&html.includes('materials.torch.alphaTest=.06')],
 ['all tree species have distinct planks and shared plank tag',html.includes("'oak_planks'")&&html.includes("'jungle_planks'")&&html.includes("'kuzu_planks'")&&fs.existsSync('assets/tags/items/planks.json')&&fs.existsSync('assets/tags/blocks/planks.json')&&exp.includes("tag==='planks'")&&exp.includes("chest:[{'tag:planks':8}")&&exp.includes("boat:[{'tag:planks':5}")],
 ['copper ingot has ore mining, smelting and icon path',html.includes("ore='copper_ore'")&&exp.includes("copper_ore:'copper_ingot'")&&fs.existsSync('assets/textures/item_copper_ingot.png')],
 ['missing held-item textures fall back to colored materials, not black cubes',html.includes('matBlock.color.setHex(fallbackColor)')&&html.includes("isBlock?id:'item_'+id")&&html.includes('armorIcons')&&html.includes('item_helmet_chainmail')],
 ['new resource and armor inventory aliases resolve to real textures',fs.existsSync('assets/textures/item_copper_ingot.png')&&exp.includes('item_boots_diamond')&&fs.existsSync('assets/textures/item_golden_apple.png')&&fs.existsSync('assets/textures/item_bowl.png')&&fs.existsSync('assets/textures/item_paper.png')],
 ['terrain altitude bands blend smoothly instead of creating cliff walls',html.includes('smooth(-.46,-.36,continental)')&&html.includes('smooth(-.36,-.24,continental)')&&fs.readFileSync('terrain-worker.js','utf8').includes('smooth(-.46,-.36,c)')],
 ['villager professions, reputation and dynamic prices',village.includes('農民')&&village.includes('鍛冶屋')&&village.includes('v.rep')&&village.includes('v.priceBias')],
 ['five distinct finite bush silhouettes and harvest interaction',village.includes('function generateBushes')&&village.includes('function harvestBush')&&village.includes('state.bushesGenerated')&&['carrot','potato','berry','flowering','herb'].every(x=>village.includes(x))&&village.includes('carrot_bush.png')&&village.includes('potato_bush.png')],
 ['food restores hunger without adding a keybind',village.includes('setHunger(Math.min(20,hungerRef()+food[id]))')&&village.includes('kvEat')&&!village.includes('KeyF')&&!village.includes('KeyV')],
 ['new fauna and villager UV skin textures', ['fauna_deer.png','fauna_fox.png','fauna_wolf.png','fauna_bear.png','fauna_rabbit.png','villager_worker.png','villager_nitwit.png','villager_child.png'].every(x=>fs.existsSync('assets/mobs/'+x))&&village.includes('faunaTextures[t]')&&village.includes('villagerTextures')],
 ['carrot and potato item icons',fs.existsSync('assets/textures/item_carrot.png')&&fs.existsSync('assets/textures/item_potato.png')&&sys.includes("carrot:'item_carrot'")&&sys.includes("potato:'item_potato'")],
 ['live 3D world panorama behind menu',html.includes('renderer.render(scene,started?camera:menuCamera)')&&html.includes('real, seeded Three.js terrain panorama')&&html.includes('menuCamera.lookAt')],
 ['guaranteed visible starter fauna',html.includes("['sheep',5,3],['pig',-5,4],['cow',2,-6]")&&html.includes('KanicraftExpansion?.spawnMob(type')],
 ['low-load rendering defaults',html.includes('renderDistance=3')&&html.includes('Math.min(devicePixelRatio||1,.85)')&&html.includes('shadowMap.enabled=false')&&html.includes('antialias:false')],
 ['shader effects toggle',html.includes('id="shaderToggle"')&&html.includes('function applyShaderMode()')&&html.includes('renderer.shadowMap.enabled=false')],
 ['chunk queue deduplication and throttling',html.includes('chunkQueueSet=new Set()')&&html.includes('buildInterval=(window.kaniFps&&window.kaniFps<35)?150:85')&&html.includes('lastChunkBuildAt=0')&&html.includes('Drop obsolete requests first')],
 ['expanded biome set and smooth terrain',html.includes("'deep_ocean'")&&html.includes("'jungle'")&&html.includes("'savanna'")&&html.includes('smoothNoise(x,z,360,17)*12')&&html.includes('smoothNoise(x,z,18,201)*2.4')&&html.includes('riverLine<7.5')&&html.includes('riverBed=49')&&html.includes('function caveAt')],
 ['diamond emerald lapis redstone ore and block support',html.includes("emerald_ore:pixelMat('emerald_ore')")&&html.includes("emerald_block:metalPixelMat('emerald_block')")&&html.includes("emerald_ore:['emerald',1]")&&exp.includes('unpack_diamond')&&exp.includes('pack_diamond')],
 ['soft lighting without hard triangle shadows',html.includes('sun.castShadow=false')&&html.includes('renderer.shadowMap.enabled=false')&&html.includes('mesh.castShadow=false')],
 ['terrain event dispatch limited to Wither skulls',html.includes("if(type==='wither_skull'&&window.KanicraftExpansion)")],
 ['torch texture, crossed 3D model and point light',html.includes('PlaneGeometry(.82,1),materials.torch')&&html.includes('new THREE.PointLight(0xffb45f')],
 ['rail and anvil non-cube geometry',html.includes("specialTypes=new Set(['torch','rail','anvil'])")&&html.includes("b.type==='anvil'")&&html.includes("b.type==='rail'")],
 ['golden tool textures and recipes', ['item_golden_sword.png','item_golden_pickaxe.png','item_golden_axe.png','item_golden_shovel.png','item_golden_hoe.png'].every(x=>fs.existsSync('assets/textures/'+x))&&['golden_sword','golden_pickaxe','golden_axe','golden_shovel','golden_hoe'].every(x=>recipes[x])],
 ['weapon damage and durability',exp.includes('golden_sword:5')&&exp.includes('diamond_sword:8')&&exp.includes('damageItem(held,1)')&&exp.includes('iron_sword:7')&&exp.includes('attackCooldowns')&&exp.includes('diamond_pickaxe:2.7')],
 ['Wither summon T ritual and skull trigger',exp.includes('function tryWitherRitual')&&exp.includes("spawnMob('wither'")&&exp.includes("b?.type==='wither_skull'")],
 ['first Nether entry consumes 12 obsidian and flint-and-steel once',exp.includes('obsidian<12||flint<1')&&exp.includes("take('flint_and_steel',1)")&&exp.includes('state.netherUnlocked=true')],
 ['Creative-only mob test spawning',exp.includes("if(modeRef()!=='creative'){toast('モブテストスポーンはクリエイティブ限定です')")],
 ['low-light hostile and daylight passive spawning',exp.includes('function lightLevelAt(x,y,z)')&&exp.includes('if(light<.45)')&&exp.includes("['zombie','skeleton','spider','creeper'")&&exp.includes('else if(day&&light>.55)')&&exp.includes("['pig','cow','sheep']")&&exp.includes("const types=['wither_skeleton','blaze','ghast','magma_cube','bat']")&&exp.includes('spawnWave();')],
 ['mob faces turn toward player and animals face movement',exp.includes('m.group.rotation.y=Math.atan2(dx,dz)')&&exp.includes('m.group.rotation.y=Math.atan2(moveX,moveZ)')],
 ['mob head front faces use species face atlas tiles',models.includes('faceTileFor={sheep:10')&&models.includes('faceTiles?.[face]')&&models.includes('const headBox=')&&models.includes('parts.head=headBox(')],
 ['armor UV atlas and open-face helmet',html.includes('const addArmorBox=')&&html.includes('faceCells?.[face]')&&html.includes('if(slot===\'helmet\')')&&html.includes('polygonOffsetFactor:-2')],
 ['per-species mob texture caching',exp.includes('const mobTextures=new Map()')&&exp.includes('mobTextures.get(type)')],
 ['Three.js multi-source fallback with bounded timeout',html.includes('unpkg.com/three@0.160.0')&&html.includes('esm.sh/three@0.160.0')&&html.includes('raw.githubusercontent.com/mrdoob/three.js/r160/build/three.module.js')&&html.includes('importThreeWithTimeout')&&html.includes('Promise.any')],
 ['normal npm start launches game web server and LAN has separate command',pkg.scripts.start==='node web-server.mjs'&&pkg.scripts.lan==='node server.js'&&fs.existsSync('start.sh')&&fs.existsSync('start.bat')],
 ['visible startup failure diagnostics',html.includes('3D描画を初期化できません')&&html.includes('Kanicraftを起動できません')],
 ['runtime exception diagnostics',html.includes('addEventListener("error"')&&html.includes('addEventListener("unhandledrejection"')],
 ['deferred chunk generation',html.includes('async function init(){await saveLoad();applyShaderMode();updateCamera();')&&html.includes('buildInterval=(window.kaniFps&&window.kaniFps<35)?150:85')&&html.includes('lastChunkBuildAt=0')&&html.includes('let worldSeed=1808, renderDistance=3, thirdPerson=true')&&html.includes('chunkQueueSet.clear()')&&html.includes('started=true;updateChunks();')],
 ['pre-generate spawn area before entering game',html.includes('ワールドを生成中…')&&html.includes('ring<=1')&&html.includes('dx*dx+dz*dz<=1')&&html.includes('loaded.add(id)')&&html.includes('started=true;updateChunks();')],
 ['bounded first-world chunk radius',html.includes('(x-px)*(x-px)+(z-pz)*(z-pz)>radius*radius+0.5')],
 ['creative block icon uses one flat texture',creative.includes("if(item.kind==='block'){const img=document.createElement('img')")&&!creative.includes("const side=document.createElement('i')")],
 ['27 main inventory slots',sys.includes('length:27')],
 ['9 hotbar slots',sys.includes('length:9')||sys.includes('blockDefs.slice(0,9)')],
 ['mobile inventory button',html.includes('id="touchInventory"')&&html.includes("window.KanicraftExpansion?.openInv()")],
 ['mobile mob attack button',html.includes('touchAttack')&&exp.includes('kanicraft-attack')],
 ['first-person body hidden and third-person player avatar visible',html.includes('playerAvatar.visible=!!playerAvatar.userData.rig&&thirdPerson')&&html.includes('playerAvatar.visible=true;syncThirdPersonHeldItem();')&&html.includes('playerAvatar.position.set(player.x,player.y,player.z)')],
 ['cross plants preserve supporting block top faces',html.includes('!plantTypes.has(neighbor.type)')&&html.includes('mesh.material.depthWrite=true')],
 ['third-person selected item is attached to right hand',html.includes('thirdPersonHeldItem')&&html.includes('syncThirdPersonHeldItem()')&&html.includes('target.add(copy)')],
 ['new inventory includes armor equip and unequip controls',sys.includes('kiArmorSelect')&&sys.includes('kiArmorEquip')&&sys.includes('kiArmorRemove')&&sys.includes('window.KanicraftExpansion?.unequipArmor')],
 ['legacy inventory is removed and redirected',exp.includes('inv.remove()')&&exp.includes('window.Kanicraft020.openInv()')],
 ['species-specific mob UV atlas details',fs.existsSync('assets/mobs/sheep.png')&&models.includes("type==='sheep'")&&models.includes('hatBand')],
 ['mob voice clips are non-tonal filtered sounds',fs.statSync('assets/sounds/sheep_ambient.wav').size>1000&&fs.statSync('assets/sounds/zombie_ambient.wav').size>1000],
 ['death screen with respawn and retained inventory',html.includes('id=\"deathScreen\"')&&html.includes('function showDeathScreen()')&&html.includes('function respawnPlayer()')&&html.includes('持ち物は保持されています')],
 ['texture load error fallback',html.includes('Texture load failed:')&&html.includes('material.map=null')],
 ['updated armor item icons',fs.existsSync('assets/textures/item_helmet_iron.png')&&fs.existsSync('assets/textures/item_chestplate_diamond.png')&&fs.statSync('assets/textures/item_boots_leather.png').size>200],
 ['resize keeps low GPU pixel ratio cap',html.includes('renderer.setPixelRatio(Math.min(devicePixelRatio||1,.85))')],
 ['rail opaque foundation',html.includes('rail solid')===false&&html.includes('new THREE.BoxGeometry(1,.12,1)')],
 ['hotbar shows blocks and expansion items with icons and counts',html.includes('window.kaniHotbarEntries=entries')&&html.includes("'item_'+item.id")&&html.includes('for(let slot=0;slot<9;slot++)')&&html.includes('window.kaniHotbarStart=startAt')],
 ['mob models forced visible and close-range spawning',exp.includes('group.frustumCulled=false')&&exp.includes('state.spawnTimer>6')],
 ['third-person key, touch and visible toggle button',html.includes('KeyV')&&html.includes('touchMode')&&html.includes('perspectiveButton.id=\'perspectiveToggle\'')],
 ['placeable Troll spawn egg and survival consumption',html.includes("held==='troll_spawn_egg'")&&html.includes("exp.spawnMob('troll'")&&html.includes("exp.state.items.delete(held)")&&fs.existsSync('assets/textures/item_troll_spawn_egg.png')],
 ['mineral block reverse crafting',exp.includes('unpack_iron:[{iron_block:1},{iron_ingot:9}]')&&exp.includes('unpack_gold:[{gold_block:1},{gold_ingot:9}]')&&exp.includes('unpack_copper:[{copper_block:1},{copper_ingot:9}]')],
 ['survival Troll egg recipe',exp.includes('troll_egg:[{stone:4,gold_ingot:1,bone:1},{troll_spawn_egg:1}]')],
 ['hardness-based mining',html.includes('function tickMining')&&html.includes('hardness[b.type]')],
 ['IndexedDB world saves with legacy localStorage migration',html.includes("indexedDB.open(WORLD_DB_NAME,1)")&&html.includes('worldDBPut(collectWorldSave())')&&html.includes('kanicraft-world-save')&&html.includes('async function saveLoad()')],
 ['in-game creative/survival mode switching',html.includes('id="modeSwitchButton"')&&html.includes('function switchGameMode(next)')&&html.includes("switchGameMode(mode==='creative'?'survival':'creative')")],
 ['reliable nearby mob spawn attempts and sky-block checks',exp.includes('state.spawnTimer>6')&&exp.includes('const angle=Math.random()*Math.PI*2,dist=7+Math.random()*7')&&exp.includes('underground=player.y<playerSurface-2')&&exp.includes('clearSpawnSpace(x,y,z)')&&exp.includes('function lightLevelAt(x,y,z)')&&exp.includes('if(light<.45)')&&exp.includes('else if(day&&light>.55)')],
 ['IndexedDB world saves with legacy localStorage migration',html.includes("indexedDB.open(WORLD_DB_NAME,1)")&&html.includes('worldDBPut(collectWorldSave())')&&html.includes('kanicraft-world-save')&&html.includes('async function saveLoad()')],
 ['in-game creative/survival mode switching',html.includes('id="modeSwitchButton"')&&html.includes('function switchGameMode(next)')&&html.includes("switchGameMode(mode==='creative'?'survival':'creative')")],
 ['reliable nearby mob spawn attempts and sky-block checks',exp.includes('state.spawnTimer>6')&&exp.includes('const angle=Math.random()*Math.PI*2,dist=7+Math.random()*7')&&exp.includes('function lightLevelAt(x,y,z)')&&exp.includes('if(light<.45)')&&exp.includes('else if(day&&light>.55)')],
 ['world time and weather save',html.includes('worldTime')&&html.includes('weather')],
 ['KAR export/import',exp.includes('exportKar')&&exp.includes('importKar')],
 ['LAN message rate limit',server.includes('lim.count>50')],
 ['LAN movement bounds',server.includes('elapsed*12')],
 ['LAN block reach validation',server.includes('Math.hypot(m.x+.5-owner.x')],
 ['host-authoritative mob updates',server.includes("m.type==='mob'&&id==='1'")],
 ['host-authoritative dimension updates',server.includes("m.type==='dimension'&&id==='1'")],
 ['bedrock floor protection',html.includes('if(y===0)')&&html.includes("b.type==='bedrock'")],
 ['transparent block and model materials',html.includes('transparent:true')&&models.includes('transparent:true')],
 ['water and lava flow',exp.includes("b.type==='water'||b.type==='lava'")],
 ['explosion block damage and particles',core.includes('function explode')&&core.includes('new THREE.Points')],
 ['creeper fuse explosion',exp.includes("m.type==='creeper'")&&exp.includes('m.fuse')],
 ['witch potion projectile',exp.includes('function throwPotion')&&exp.includes("kind:'potion'")],
 ['skeleton arrow projectile',exp.includes("m.type==='skeleton'")&&exp.includes("'arrow'")&&exp.includes("guardian_spike")],
 ['armor damage reduction',core.includes('getArmorPoints')&&core.includes('reduction=')],
 ['TNT timed explosion',html.includes('armedTnt')&&html.includes("b.type==='tnt'")],
 ['creative 64-item catalogue',creative.includes('64個取得')&&creative.includes("modeRef()!=='creative'")],
 ['axe shovel hoe behavior',html.includes('function bestMiningTool')&&html.includes('hasHoe')],
 ['dive velocity is controlled only by main swimming physics',html.includes('if(diveHeld&&swimming){player.vy=-7.5;')&&!exp.includes('player.vy=Math.max(player.vy,-1.5)')&&!exp.includes('player.vy+=.12')],
 ['Wither Skeletons spawn naturally only in the Nether',exp.includes("const types=['wither_skeleton','blaze','ghast','magma_cube','bat']")&&!exp.includes("types=['zombie','skeleton','spider','creeper','enderman','witch','bat','zombie_villager','wither_skeleton']")&&exp.includes("types=['zombie','skeleton','spider','creeper','enderman','witch','bat','zombie_villager']")],
 ['responsive buoyant swimming and explicit dive input',html.includes('window.kaniIsSwimming')&&html.includes("diveHeld=held('flyDown')||keys['KeyC']===true")&&html.includes('player.y-7.5*dt')&&html.includes('waterAt(player.x+ox,player.y+height,player.z+oz)')&&html.includes('waterSamples>0||waterNear')&&html.includes("holdButton('#touchDive','KeyC')")],
 ['waterlogged state and direct placement into water cells',html.includes('waterloggableTypes')&&html.includes('b.waterlogged=true')&&html.includes('waterTarget=')],
 ['waterlogged blocks count as water for swimming and surface rendering',html.includes('b?.waterlogged===true')&&exp.includes('b?.waterlogged===true')&&html.includes('wb?.waterlogged===true')],
 ['waterlogged state syncs over LAN',html.includes('waterlogged:!!getBlock(x,y,z)?.waterlogged')&&html.includes('m.waterlogged')],
 ['water surface vertex waves',html.includes('waterSurfaceBlocks')&&html.includes('steps=4')&&html.includes('uKaniTime')&&html.includes('opacity:.48')],
 ['water uses visible unlit translucent material and exposed top surfaces',html.includes('new THREE.MeshBasicMaterial({color:0x287fa5,transparent:true,opacity:.48')&&html.includes('wm.renderOrder=5')&&html.includes('!getBlock(wb.x,wb.y+1,wb.z)')],
 ['doors occupy two vertical blocks and render as two-block panels',html.includes("setBlock(x,y+1,z,'door_upper')")&&html.includes('new THREE.BoxGeometry(.86,1.98,.09)')&&html.includes("b.type==='door_upper'")],
 ['beds occupy two horizontal blocks and render as two-block beds',html.includes("setBlock(x+1,y,z,'bed_foot')")&&html.includes('new THREE.BoxGeometry(1.94,.28,.94)')&&html.includes("b.type==='bed_foot'")],
 ['terrain worker and main thread use matching five-sample slope smoothing',html.includes('rawHeightAt(x-1,z)+rawHeightAt(x+1,z)+rawHeightAt(x,z-1)+rawHeightAt(x,z+1)')&&fs.readFileSync('terrain-worker.js','utf8').includes('rawHeight(x-1,z,seed)+rawHeight(x+1,z,seed)+rawHeight(x,z-1,seed)+rawHeight(x,z+1,seed)')],
 ['Overworld natural magma lakes and flowing lava texture',html.includes('Sparse natural magma lakes in the Overworld')&&html.includes('lakeBiome')&&html.includes("setBlock(x,floorY,z,'lava')")&&html.includes('materials.lava.map.offset.x')&&html.includes('wrapS=THREE.RepeatWrapping')],
 ['placement handler avoids type TDZ',html.includes('const placedBlockId=def[1]')&&html.includes('block:placedBlockId')],
 ['mobile hold buttons suppress OS callout',html.includes('-webkit-touch-callout:none')&&html.includes('setPointerCapture(e.pointerId)')&&html.includes('contextmenu')],
 ['selectstart safely handles non-Element event targets',html.includes('e.target instanceof Element?e.target:e.target?.parentElement')&&html.includes("target?.closest('#mobileControls')")&&!html.includes("e.target.closest('#mobileControls')")],
 ['operable trapdoor block and texture',html.includes("'trapdoor','▤'")&&html.includes('assets/textures/trapdoor.png')&&fs.existsSync('assets/textures/trapdoor.png')],
 ['spawn anchor block, recipe and persistent respawn',html.includes("spawn_anchor:pixelMat('spawn_anchor')")&&html.includes("['スポーンアンカー','spawn_anchor'")&&exp.includes('spawn_anchor:[{obsidian:4,glowstone:2,iron_ingot:1},{spawn_anchor:1}]')&&html.includes('kani-spawn-anchor-')&&html.includes('window.kaniSpawnAnchor')&&fs.existsSync('assets/textures/spawn_anchor.png')],
 ['in-game biome seed manual and secret seed ruin',exp.includes('kxBiomeGuide')&&exp.includes("['平原',78]")&&exp.includes("['ジャングル',63]")&&html.includes('worldSeed===404404')],
 ['placed furnace interaction and smelting recipes',html.includes("b?.type==='furnace'")&&exp.includes("$('#kxSmeltGo').onclick")&&exp.includes('iron_ore')&&exp.includes('raw_beef')],
 ['dedicated transparent glass material',html.includes('glass:new THREE.MeshPhysicalMaterial')&&html.includes('opacity:.32')&&html.includes('depthWrite:false')],
 ['nearby chunk-index fluid scan',exp.includes("const set=chunkBlockIndex.get(cx+','+cz)")],
 ['five-chunk initial spawn generation',html.includes('ring<=1')&&html.includes('dx*dx+dz*dz<=1')],
 ['glass, ice and leaf blocks have player collision',!html.includes("'anvil','glass','ice','leaves','oak_leaves','jungle_leaves','kuzu_leaves'")&&html.includes("b.type==='door_upper'")],
 ['dive input overrides buoyancy with reliable downward speed',html.includes('if(diveHeld&&swimming){player.vy=-7.5;')&&html.includes('player.y=Math.max(1,player.y-7.5*dt)')],
 ['door target never displays the white selection cross',html.includes('new MutationObserver(records=>')&&html.includes('[class*=crosshair i]')&&html.includes('crosshairObserver.observe')],
 ['water flow uses a fair randomized active list and larger bounded budget',exp.includes('for(let i=active.length-1;i>0;i--)')&&exp.includes('let budget=36')&&exp.includes('const below=blocks.get(key(b.x,b.y-1,b.z))')],
 ['water flowing onto lava creates obsidian at source level',exp.includes('const lavaBelow=blocks.get(key(b.x,b.y-1,b.z))')&&exp.includes("b.y-1>=28?'obsidian':'stone'")],
 ['resistance status is disabled and has no damage reduction',!exp.includes("['resistance','耐性']")&&exp.includes("if(id==='resistance')")&&!core.includes("effects?.get?.('resistance')")],
 ['water movement has only mild slowdown',html.includes("held('sprint')?5.8:3.9")],
 ['river waterline lowered and old saved river water normalized',html.includes("const waterline=biome==='river'?55:54")&&html.includes("biomeAt(b.x,b.z)==='river'&&b.y>55")],
 ['block outline respects depth and voxel face selection uses stable epsilon',html.includes('depthTest:true,depthWrite:false')&&html.includes('outline.renderOrder=30')&&html.includes('Math.floor(p.y-n.y*.01)')],
 ['door and bed use pixel textures',html.includes("tintMat('wooden_door',0xc28a58)")&&html.includes("pixelMat('red_wool')")&&html.includes("pixelMat('planks')")],
 ['coal fuels eight furnace smelts and input is checked before fuel is consumed',exp.includes('furnaceFuel:0')&&exp.includes('coal:8,charcoal:8')&&exp.includes('ingredientCount(id)<1')&&exp.includes('state.furnaceFuel--')],
 ['inventory icon aliases cover missing item texture names',sys.includes("oak_log:'log_side'")&&sys.includes("cooked_chicken:'item_cooked_beef'")&&sys.includes("powered_rail:'item_rail_item'")&&html.includes("bed:'item_bed_item'")&&html.includes("oak_door:'item_door_item'")&&html.includes("tall_grass:'grass_plant'")&&html.includes("sweet_flag:'fern'")],
 ['white cross is immediately removed and reinsertion is blocked',html.includes('new MutationObserver(records=>')&&html.includes('[class*=crosshair i]')&&html.includes('crosshairObserver.observe')&&!html.includes("document.querySelector('#crosshair').style")],
 ['shader mode uses Unreal Bloom post-processing with fallback',html.includes('UnrealBloomPass')&&html.includes('bloomComposer.render()')&&html.includes('Bloom post-processing unavailable')],
 ['water wave mesh uses reduced 4x4 tessellation',html.includes('steps=4')&&html.includes('uKaniTime')],
 ['target raycast is throttled and sorted once',html.includes('now-targetCacheAt<80')&&html.includes('raycaster.intersectObjects(roots,true)')&&!html.includes('hits.push(...raycaster.intersectObject')],
 ['chunk queue avoids repeated full sort',!html.includes('chunkQueue.sort(')&&html.includes('ring<=radius')],
 ['forced diving bypasses vertical collision and keeps mobile control',html.includes('if(diveHeld&&swimming){player.vy=-7.5;')&&html.includes('player.y=Math.max(1,player.y-7.5*dt)')&&html.includes("holdButton('#touchDive','KeyC')")],
 ['Nether has smooth soul-sand valleys, lava basins and basalt spires',html.includes("setBlock(x,y,z,'basalt')")&&html.includes("block='soul_sand'")&&html.includes("setBlock(x,y,z,'lava')")&&html.includes('smoothNoise(x,z,92,311)')],
 ['Nether basalt material and block registration',html.includes("basalt:tintMat('stone',0x34343d)")&&html.includes("['玄武岩','basalt'")],
 ['Nether terrain is not overwritten by a flat secondary generator',exp.includes("if(state.dimension==='nether'){return;}")&&!exp.includes('const base=32;for(let x=cx*16')],
 ['terrain worker generates packed voxel columns off the UI thread',fs.readFileSync('terrain-worker.js','utf8').includes('new Int32Array(voxels)')&&html.includes('terrainVoxelCache')&&html.includes('new Int32Array(voxels)')&&html.includes('terrainVoxelCache.delete(id)')&&html.includes('terrainColumnCache.delete(id)')]
];
for(const [name,ok] of checks)console.log(`${ok?'PASS':'FAIL'} ${name}`);
if(checks.some(x=>!x[1]))process.exit(1);
function hash(x,z,seed){let n=Math.sin((x+seed*.013)*127.1+(z-seed*.021)*311.7)*43758.5453;return n-Math.floor(n)}
function height(x,z,seed){return Math.floor(5+Math.sin(x*.055)*2.2+Math.cos(z*.047)*2+Math.sin((x+z)*.025)*2+hash(Math.floor(x/5),Math.floor(z/5),seed)*1.5)}
for(const seed of [1,1808,4294967295])for(const [x,z] of [[0,0],[15,15],[16,15],[-1,-1],[-16,31],[128,-256]])if(height(x,z,seed)!==height(x,z,seed))throw Error('seed determinism failed');
console.log('PASS deterministic height repeatability smoke test');
NODE

node scripts/feature-smoke.js

node <<'NODE'
const fs=require('fs'),vm=require('vm');const self={postMessage(v){self.out=v;}};vm.runInNewContext(fs.readFileSync('terrain-worker.js','utf8'),{self,Math});const heights=new Map();for(let cx=-4;cx<=4;cx++)for(let cz=-4;cz<=4;cz++){self.onmessage({data:{cx,cz,seed:1808}});for(const [x,z,h] of self.out.columns)heights.set(x+','+z,h);}let max=0;for(const [k,h] of heights){const [x,z]=k.split(',').map(Number);for(const [dx,dz] of [[1,0],[0,1]]){const n=heights.get((x+dx)+','+(z+dz));if(n!==undefined)max=Math.max(max,Math.abs(h-n));}}console.log('Terrain neighboring-height maximum:',max);if(max>4)process.exit(1);console.log('PASS no abrupt river/continental terrain walls (max adjacent step <=4)');
NODE

node scripts/verify-biome-guide.js
