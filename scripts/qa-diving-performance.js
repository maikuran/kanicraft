const fs = require('fs');
const assert = require('assert');
const s = fs.readFileSync('index.html', 'utf8');
const checks = [
  ['single mobile phase-dive control', /id="touchDive"[^>]*>↓潜る\/下降/.test(s)],
  ['discard button is no longer confused with descent', /id="touchDrop">捨<\/button>/.test(s)],
  ['mobile press activates shared dive state', /kaniMobileDiveHeld=true/.test(s)],
  ['mobile release clears shared dive state', /releaseMobileDive=\(\)=>\{window\.kaniMobileDiveHeld=false;\}/.test(s)],
  ['desktop C binding and mobile input share phase-dive', /held\('flyDown'\)\|\|keys\.ControlLeft\|\|keys\.KeyC\|\|mobileDive/.test(s)],
  ['phase dive bypasses horizontal collision', /if\(diveHeld\)\{player\.x\+=dx;player\.z\+=dz;\}/.test(s)],
  ['phase dive descends through blocks to deep world bound', /Math\.max\(-63\.5,player\.y-14\.0\*dt\)/.test(s)],
  ['release inside terrain remains noclip until jump escape', /phaseEscape=!diveInput&&!!window\.kaniPhaseDiveActive&&\(player\.y<1\|\|collide\(player\.x,player\.y,player\.z\)\)/.test(s)],
  ['below-zero floor collision is bypassed while phase diving', /function solidAt\(x,y,z\)\{if\(y<0\)return !window\.kaniPhaseDiveHeld;/.test(s)],
  ['chunk queue sorts only when dirty', /if\(chunkQueueDirty\)\{chunkQueue\.sort/.test(s)],
  ['water mesh subdivision reduced to 2x2', /const base=wp\.length\/3,steps=2;/.test(s)],
  ['chunk raycast is batched', /raycaster\.intersectObjects\(\[\.\.\.chunkMeshes\.values\(\)\],true\)/.test(s)],
  ['mobile target refresh throttled', /now-lastTargetAt>\(isTouch\?180:75\)/.test(s)],
  ['bloom scene refresh throttled on mobile', /const cadence=touchDevice\?4:2/.test(s)],
  ['mobile bloom uses lower resolution', /navigator\.maxTouchPoints>0\)\?\.12:\.20/.test(s)],
];
let failed = 0;
for (const [name, ok] of checks) { console.log(`${ok ? 'PASS' : 'FAIL'} ${name}`); if (!ok) failed++; }
console.log(`${checks.length - failed}/${checks.length} targeted checks passed`);
if (failed) process.exit(1);
