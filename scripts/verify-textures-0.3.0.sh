#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
node <<'NODE'
const fs=require('fs'),path=require('path');
const sourceFiles=['index.html','expansion.js','systems020.js','gameplay-core.js','village-life.js','mob-models.js','creative-inventory.js'];
const source=sourceFiles.map(f=>fs.readFileSync(f,'utf8')).join('\n');
const refs=new Set();
for(const m of source.matchAll(/["']\.\/assets\/([^"']+)["']/g)){if(!m[1].includes('${')&&!m[1].endsWith('_')&&!m[1].endsWith('/'))refs.add(m[1]);}
for(const m of source.matchAll(/(?:pixelMat|metalPixelMat|tintMat)\(['"]([^'"]+)['"]/g))refs.add('textures/'+m[1]+'.png');
for(const name of ['deer','fox','wolf','bear','rabbit'])refs.add('mobs/fauna_'+name+'.png');
for(const name of ['worker','nitwit','child'])refs.add('mobs/villager_'+name+'.png');
for(const name of ['carrot_bush','potato_bush'])refs.add('textures/'+name+'.png');
for(const rel of refs){const full=path.join('assets',rel);if(!fs.existsSync(full)||!fs.statSync(full).size){console.error('MISSING/EMPTY',full);process.exitCode=1;}}
if(process.exitCode)process.exit(process.exitCode);
console.log('PASS static texture references:',refs.size);
const all=[];function walk(dir){for(const ent of fs.readdirSync(dir,{withFileTypes:true})){const p=path.join(dir,ent.name);if(ent.isDirectory())walk(p);else if(/\.(png|webp|jpe?g)$/i.test(ent.name))all.push(p);}}
walk('assets');console.log('Image assets to decode:',all.length);
NODE
while IFS= read -r -d '' f; do
  identify "$f" >/dev/null
 done < <(find assets -type f \( -iname '*.png' -o -iname '*.webp' -o -iname '*.jpg' -o -iname '*.jpeg' \) -print0)
echo "PASS all image assets decode successfully"
