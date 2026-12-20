#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
D="$ROOT/assets/textures"
OUT="$ROOT/assets/texture_atlas_012.png"
command -v magick >/dev/null 2>&1 || { echo 'ImageMagick magick is required' >&2; exit 1; }
mapfile -t files < <(find "$D" -maxdepth 1 -type f -name '*.png' -printf '%f\n' | LC_ALL=C sort)
count=${#files[@]}
cols=16
rows=$(((count + cols - 1) / cols))
args=()
for f in "${files[@]}"; do args+=("$D/$f"); done
magick montage "${args[@]}" -tile "${cols}x${rows}" -geometry 16x16+0+0 -background none -define png:compression-level=9 "$OUT"
node - "$ROOT" "${files[@]}" <<'NODE'
const fs=require('fs'),path=require('path');const root=process.argv[2],files=process.argv.slice(3),cols=16;
const tiles={};files.forEach((f,i)=>tiles[path.basename(f,'.png')]={file:f,x:(i%cols)*16,y:Math.floor(i/cols)*16,width:16,height:16});
const data={format:'KanicraftTextureAtlas',version:2,tileSize:16,columns:cols,rows:Math.ceil(files.length/cols),count:files.length,image:'texture_atlas_012.png',tiles};
fs.writeFileSync(path.join(root,'assets/texture_atlas_012.json'),JSON.stringify(data,null,2)+'\n');
console.log(`Atlas rebuilt: ${files.length} tiles, ${cols} columns, ${data.rows} rows`);
NODE
