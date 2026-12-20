#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
HTML="$ROOT/index.html"
TMP="$(mktemp --suffix=.mjs)"
trap 'rm -f "$TMP"' EXIT
node - "$HTML" "$TMP" <<'NODE'
const fs=require('fs');
const [html,out]=process.argv.slice(2);
const source=fs.readFileSync(html,'utf8');
const scripts=[...source.matchAll(/<script\b([^>]*)>([\s\S]*?)<\/script>/gi)].filter(m=>/type=["']module["']/.test(m[1]));
if(scripts.length!==1)throw Error('expected one inline module');
fs.writeFileSync(out,scripts.map(m=>m[2]).join('\n'));
const checks={
 'chunk terrain generation yields between x-columns':source.includes('await yieldChunkBuild();'),
 'visible-face scan yields periodically':source.includes('scannedBlockCount%1400===0'),
 'mesh geometry assembly yields periodically':source.includes('builtFaceCount%2200===0'),
 'chunk build promises deduplicate concurrent requests':source.includes('chunkBuildPromises=new Map()')&&source.includes('chunkBuildPromises.has(id)'),
 'chunk build lock always releases':source.includes('finally{chunkGenerating.delete(id);}'),
 'only one chunk generation runs from the queue at once':source.includes('chunkGenerating.size<1'),
 'same-type block writes are skipped':source.includes('if(old?.type===type)return;'),
 'water top uses four vertices per surface block':source.includes('wp.push(b.x,b.y+.505,b.z,b.x+1,b.y+.505,b.z,b.x+1,b.y+.505,b.z+1,b.x,b.y+.505,b.z+1)'),
 'water top uses two triangles per surface block':source.includes('wi.push(base,base+2,base+1,base,base+3,base+2)'),
 'terrain cache is evicted with unloaded chunks':source.includes('terrainColumnCache.delete(id)'),
 'chunk marked loaded only after mesh exists':source.includes('if(chunkMeshes.has(id))loaded.add(id);')
};
for(const [name,ok] of Object.entries(checks)){console.log((ok?'PASS ':'FAIL ')+name);if(!ok)process.exitCode=1;}
NODE
node --check "$TMP"
node --check "$ROOT/terrain-worker.js"
echo 'PASS inline module and terrain worker syntax'
