#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
for f in *.js *.mjs scripts/*.js; do [ -f "$f" ] || continue; node --check "$f" >/dev/null; done
awk '/<script type="module">/{s=1;next}/<\/script>/{s=0}s' index.html >/tmp/kani-0310-inline.mjs
node --check /tmp/kani-0310-inline.mjs >/dev/null
node <<'NODE'
const fs=require('fs'),p=require('./package.json'),h=fs.readFileSync('index.html','utf8'),e=fs.readFileSync('expansion.js','utf8');
const c={
 'v0.3.10 Sound update metadata':p.version==='0.3.10'&&h.includes('v0.3.10 · SOUND UPDATE'),
 'portal frame is obsidian-only':e.includes("return blocks.get(key(bx,by,bz))?.type==='obsidian'")&&e.includes('for(let width=3;width<=22;width++)')&&e.includes('for(let height=4;height<=22;height++)'),
 'beacon interaction and per-world saved effects':e.includes('function openBeacon()')&&e.includes('kani-beacon-')&&h.includes("b?.type==='beacon'"),
 'door panel spans exactly two blocks':h.includes('new THREE.BoxGeometry(.875,2,.055)')&&h.includes('panel.position.set(.4375,1,0)'),
 'console screenshot API with selectable filename':h.includes('window.kaniDevScreenshot=async function')&&h.includes('v0.3.10-${n}.png'),
 'button-operated 360 panorama studio':h.includes('id="openPanoStudio"')&&h.includes('id="capturePano360"')&&h.includes('id="downloadAllPano"')&&h.includes('data-op="left"')&&h.includes('data-op="flipx"'),
 'six named PNG face exports':h.includes("a.download='v0.3.10-'")&&h.includes('1024,1024')&&h.includes('readRenderTargetPixels'),
 'six-face 360 panorama loader':h.includes("['0.png','1.png','2.png','3.png','4.png','5.png']")&&h.includes('CubeTextureLoader')&&h.includes('menuCamera.rotation.y+=dt*.035'),
 'material-aware block sound routing':h.includes("playSfx('glass_hit')")&&h.includes("playSfx('sand_hit')")&&h.includes("playSfx('leaves_rustle')"),
 'no oscillator beep synthesis':!h.includes('createOscillator')&&!h.includes('new OscillatorNode'),
 'no global slow-pitch mob playback':!h.includes('c.playbackRate=.72')&&h.includes('c.playbackRate=1')&&h.includes('c.preservesPitch=true'),
 'developer instructions present':fs.existsSync('DEV_SCREENSHOTS.md')&&fs.existsSync('assets/panorama/README.md'),
 'sound files present':fs.existsSync('assets/sounds/zombie_ambient.wav')&&fs.existsSync('assets/sounds/zombie_attack.wav')&&fs.existsSync('assets/sounds/villager_ambient.wav')&&fs.existsSync('assets/sounds/fox_ambient.wav')&&fs.existsSync('assets/sounds/stone_hit.wav')&&fs.existsSync('assets/sounds/footstep_stone.wav'),
 'sound generation tools and design docs':fs.existsSync('scripts/generate-creature-voices.mjs')&&fs.existsSync('scripts/generate-block-foley.mjs')&&fs.readFileSync('SOUND_UPDATE_0.3.10.md','utf8').includes('formant'),
 'panorama capture restores camera FOV':h.includes('fov:cam.fov')&&h.includes('cam.fov=saved.fov')
};let bad=0;for(const [k,v] of Object.entries(c)){console.log((v?'PASS ':'FAIL ')+k);if(!v)bad++;}if(bad)process.exit(1);
NODE
for f in assets/lang/*.json assets/recipes/*.json assets/loot_tables/*.json assets/texture-manifest.json package.json; do node -e "JSON.parse(require('fs').readFileSync(process.argv[1],'utf8'))" "$f"; done
bash scripts/validate.sh >/dev/null
echo 'Kanicraft v0.3.10 focused static QA passed.'
