#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
node --check expansion.js
node --check systems020.js
node --check gameplay-core.js
node --check creative-inventory.js
node --check server.js
awk 'BEGIN{s=0} /<script type="module">/{s=1;next} /<\/script>/{s=0} s{print}' index.html >/tmp/kanicraft-032-inline.mjs
node --check /tmp/kanicraft-032-inline.mjs
node <<'NODE'
const fs=require('fs');
const h=fs.readFileSync('index.html','utf8'),e=fs.readFileSync('expansion.js','utf8'),s=fs.readFileSync('systems020.js','utf8'),g=fs.readFileSync('gameplay-core.js','utf8'),c=fs.readFileSync('creative-inventory.js','utf8');
const checks={
 'version 0.3.2':JSON.parse(fs.readFileSync('package.json')).version==='0.3.2',
 'all KX modals have a close button':e.includes('class="kx-modal-close"')&&e.includes("e.querySelector('.kx-modal-close').addEventListener('click',close)"),
 'KX modals close by backdrop':e.includes("if(ev.target===e)close()"),
 'KX modals close by Escape':e.includes("ev.code!=='Escape'")&&e.includes("open[open.length-1].style.display='none'"),
 'furnace has direct and universal close controls':e.includes("$('#kxFurnaceClose').onclick")&&e.includes("furnace.querySelector('.kx-modal-close')"),
 'main inventory closes by Escape':s.includes('function closeInv()')&&s.includes('window.Kanicraft020={tick,openInv,closeInv'),
 'settings and weather panels close by Escape':h.includes("document.querySelector('#settingsPanel').style.display='none'")&&h.includes("document.querySelector('#kaniWeatherPanel').style.display='none'"),
 'all KX modals stop player movement':h.includes("[...document.querySelectorAll('.kx-modal')].some(m=>m.style.display==='grid')"),
 'fence variants are registered':['oak_fence','jungle_fence','kuzu_fence'].every(x=>h.includes("'"+x+"'")),
 'fence variants have crafting recipes':['oak_fence','jungle_fence','kuzu_fence'].every(x=>e.includes(x+':[')),
 'fence has four-way neighbor connections':h.includes('const dirsFence=[{dx:0,dz:-1')&&h.includes('connect=n&&(/^(fence|oak_fence|jungle_fence|kuzu_fence|fence_gate)$/'),
 'fence model is 1.5 blocks tall':h.includes('new THREE.BoxGeometry(.16,1.5,.16)'),
 'fence collision extends to 1.5 blocks':h.includes('y<by+.5')&&h.includes("/^(fence|oak_fence|jungle_fence|kuzu_fence)$/"),
 'powered and detector rails use model geometry':h.includes("['rail','powered_rail','detector_rail'].includes(b.type)"),
 'opaque torch and anvil preserve depth writes':h.includes('materials.torch.transparent=false')&&h.includes('materials.torch.depthWrite=true')&&h.includes('materials.anvil.depthWrite=true'),
 'special block neighbors do not cull full cube faces':h.includes("'fence','oak_fence','jungle_fence','kuzu_fence','fence_gate','bed','bed_foot','trapdoor'"),
 'bed uses separate blanket, pillow and frame textures':h.includes("pixelMat('red_wool')")&&h.includes("pixelMat('white_wool')")&&h.includes("pixelMat('planks')"),
 'mobile UI cards use border-box and responsive actions':e.includes('.kx-modal *{box-sizing:border-box}')&&e.includes('flex:1 1 140px'),
 'active inventory has fence recipes':s.includes("{id:'oak_fence'")&&s.includes("{id:'jungle_fence'")&&s.includes("{id:'kuzu_fence'"),
 'creative catalog closes by Escape and has bounded responsive width':c.includes("e.code==='Escape'&&modal.style.display==='grid'")&&c.includes('calc(100vw - 24px)'),
 'all added textures listed in manifest':['oak_fence','jungle_fence','kuzu_fence','fence_gate'].every(x=>JSON.parse(fs.readFileSync('assets/texture-manifest.json')).includes('./assets/textures/'+x+'.png'))
};
let failed=0;for(const [k,v] of Object.entries(checks)){console.log((v?'PASS ':'FAIL ')+k);if(!v)failed++;}
if(failed)process.exit(1);
NODE
for f in assets/textures/oak_fence.png assets/textures/jungle_fence.png assets/textures/kuzu_fence.png assets/textures/fence_gate.png; do [[ -s "$f" ]]; identify -format '%f %wx%h %[colors] colors\n' "$f"; done
node -e "const fs=require('fs');const m=JSON.parse(fs.readFileSync('assets/texture-manifest.json'));const miss=m.filter(x=>!fs.existsSync(x.replace(/^\.\\//,'')));console.log('Texture manifest:',m.length,'missing:',miss.length);if(miss.length){console.error(miss);process.exit(1)}"
echo 'Kanicraft 0.3.2 UI/model static QA passed.'
