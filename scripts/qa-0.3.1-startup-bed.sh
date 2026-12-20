#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
node --check systems020.js
node --check expansion.js
node --check creative-inventory.js
awk 'BEGIN{s=0} /<script type="module">/{s=1;next} /<\/script>/{s=0} s{print}' index.html >/tmp/kanicraft-031-inline.mjs
node --check /tmp/kanicraft-031-inline.mjs
node <<'NODE'
const fs=require('fs');
const h=fs.readFileSync('index.html','utf8'),e=fs.readFileSync('expansion.js','utf8'),c=fs.readFileSync('creative-inventory.js','utf8'),w=fs.readFileSync('systems020.js','utf8');
const checks={
 'bed craft recipe exists':e.includes("bed:[{'tag:planks':3,wool:3},{bed:1}]"),
 'bed places two blocks':h.includes("setBlock(x,y,z,'bed');setBlock(x+1,y,z,'bed_foot')"),
 'bed foot is not crossed plant geometry':h.includes("b.type==='door_upper'||b.type==='bed_foot'"),
 'bed can only sleep at night':h.includes('if(time<960&&time>=240)'),
 'bed wakes to morning using authoritative clock':h.includes('Kanicraft020?.setTime?.(300,nextDay)')&&w.includes('setTime:(time=300,day=state.day+1)'),
 'hostiles prevent sleep':h.includes('nearbyHostile'),
 'creative pause actions are mode-gated':e.includes("b.dataset.creativeOnly='true'")&&c.includes("pauseBtn.dataset.creativeOnly='true'"),
 'pink Kani studios loading screen exists':h.includes('Kani studios')&&h.includes('#kaniLoadingScreen'),
 'home waits for initial chunks':h.includes('await Promise.all(initial)'),
 'all packaged images are preflighted':h.includes('preflightAllTextures')&&h.includes('texture-manifest.json'),
 'startup audio uses supplied asset':h.includes('./assets/sounds/kani_boot_sting.mp3'),
 'version is 0.3.2':JSON.parse(fs.readFileSync('package.json')).version==='0.3.2'
};
for(const [name,ok] of Object.entries(checks)){console.log((ok?'PASS ':'FAIL ')+name);if(!ok)process.exitCode=1;}
const manifest=JSON.parse(fs.readFileSync('assets/texture-manifest.json'));
const missing=manifest.filter(p=>!fs.existsSync(p.replace(/^\.\//,'')));
console.log(`PASS texture manifest contains ${manifest.length} images; missing ${missing.length}`);
if(missing.length)process.exitCode=1;
if(!fs.existsSync('assets/sounds/kani_boot_sting.mp3'))process.exitCode=1;
NODE
