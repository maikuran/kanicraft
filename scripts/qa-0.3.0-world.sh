#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
node <<'NODE'
const fs=require('fs');
const v=fs.readFileSync('village-life.js','utf8'),h=fs.readFileSync('index.html','utf8'),e=fs.readFileSync('expansion.js','utf8');
const checks={
 'village placement is no longer fixed around spawn':!v.includes('const candidates=[[6,6],[5,5]'),
 'village candidates are distributed in 32-chunk regions':v.includes('rx*32')&&v.includes('rz*32'),
 'village spawn exclusion is 256 blocks':v.includes('Math.hypot(candidate.x,candidate.z)<256'),
 'village spawn waits for its chunk':v.includes('api.isChunkReady?.(cx,cz)'),
 'village biome filter is suitable':v.includes("['plains','meadow','forest','savanna']"),
 'village site checks local flatness':v.includes('max-min>2'),
 'village layout remains inside one chunk':v.includes('const gardenX=cx-6,gardenZ=cz+5')&&v.includes('const layouts=[[-5,-5],[0,-5],[-5,0],[0,0]]'),
 'village reset clears generated region cache':v.includes('state.villageRegions.clear()'),
 'chunk rebuild retains old mesh until replacement exists':h.includes('await generateChunk(nx,nz);const fresh=chunkMeshes.get(id);if(fresh&&fresh!==old){scene.remove(old)'),
 'chunk rebuild requests are deduplicated':h.includes('chunkRebuildPromises.has(id)')&&h.includes('chunkRebuildAgain.add(id)'),
 'biome guide uses only the 14 verified entries':!e.includes("['村あり'")&&e.includes("['海岸',23]")
};
for(const [name,ok] of Object.entries(checks)){console.log((ok?'PASS ':'FAIL ')+name);if(!ok)process.exitCode=1;}
NODE
node scripts/verify-biome-guide.js
bash scripts/verify-textures-0.3.0.sh
node --check village-life.js
node --check expansion.js
node --check systems020.js
node --check gameplay-core.js
node --check mob-models.js
node --check creative-inventory.js
awk 'BEGIN{s=0} /<script type="module">/{s=1;next} /<\/script>/{s=0} s{print}' index.html > /tmp/kani030-inline.mjs
node --check /tmp/kani030-inline.mjs
node --check terrain-worker.js
node -e "const p=require('./package.json');if(p.version!=='0.3.2')process.exit(1);console.log('PASS package version',p.version)"
echo 'PASS Kanicraft 0.3.2 world QA'
