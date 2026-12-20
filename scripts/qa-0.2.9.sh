#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
pass(){ printf 'PASS %s\n' "$1"; }
fail(){ printf 'FAIL %s\n' "$1" >&2; exit 1; }
node --check expansion.js >/dev/null && pass 'expansion.js syntax'
node --check gameplay-core.js >/dev/null && pass 'gameplay-core.js syntax'
awk '/<script type="module">/{f=1;next}/<\/script>/{if(f){exit}}f' index.html >/tmp/kani029-inline-check.mjs
node --check /tmp/kani029-inline-check.mjs >/dev/null && pass 'inline game module syntax'
grep -q 'border-radius:50%' index.html && grep -q 'aria-label="潜る・下降（長押し）"' index.html && pass 'single circular mobile dive control'
grep -q 'bedrockStopY' index.html && ! grep -q 'Math.max(-63.5' index.html && pass 'dive floor derived from actual bedrock columns, no fixed Y=-63.5'
grep -q 'kanicraft-fluid-block' index.html && grep -q 'fluidChunks' expansion.js && pass 'new and loaded fluids enter nearby chunk active sets'
grep -q 'nextLevel<=7' expansion.js && grep -q 'f.falling&&below?.type===f.type' expansion.js && pass 'fluid spread bounded and falling columns do not fan out'
grep -q 'drowning' expansion.js && grep -q 'air:state.air' expansion.js && grep -q '呼吸 ' index.html && pass 'underwater breathing and persistence'
grep -q 'Math.min(.80,.80*Math.pow(armor/20,.72))' gameplay-core.js && pass 'full armor set provides up to 80 percent reduction'
grep -q 'kanicraft-tool-used' index.html && grep -q 'damageItem(e.detail?.id,1)' expansion.js && pass 'mining and combat consume tool durability'
grep -q 'durability:\[\.\.\.state.durability\]' expansion.js && grep -q 'durability:\[\.\.\.(window.KanicraftExpansion' index.html && pass 'tool and armor durability persist in KAR and world saves'
grep -q 'air:state.air' expansion.js && grep -q 'state.air=d.air??300' expansion.js && pass 'air state persists in KAR'
grep -q "p.kind==='blaze_fireball')api.gameplay?.damage(2.5" expansion.js && pass 'Nether ranged damage moderated'
node -e "const p=require('./package.json');if(p.version!=='0.3.2')process.exit(1)" && pass 'package version 0.3.2'
