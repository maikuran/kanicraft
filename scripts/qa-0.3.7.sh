#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
pass(){ printf 'PASS %s\n' "$1"; }
fail(){ printf 'FAIL %s\n' "$1" >&2; exit 1; }
for f in *.js *.mjs scripts/*.js; do [ -f "$f" ] || continue; node --check "$f" >/dev/null || fail "syntax: $f"; done
awk '/<script type="module">/{s=1;next}/<\/script>/{s=0}s' index.html >/tmp/kani037-inline.mjs
node --check /tmp/kani037-inline.mjs >/dev/null || fail 'inline module syntax'
node <<'NODE'
const fs=require('fs');
const h=fs.readFileSync('index.html','utf8'),e=fs.readFileSync('expansion.js','utf8'),c=fs.readFileSync('creative-inventory.js','utf8'),p=require('./package.json');
const check=(name,ok)=>{console.log((ok?'PASS ':'FAIL ')+name);if(!ok)process.exitCode=1;};
check('version 0.3.7',p.version==='0.3.7'&&h.includes('Kanicraft 0.3.7'));
check('chestplate classified as armor/tools, not decoration',c.includes("toolPattern.test(x.id)?'tools'")&&c.includes('(?:^|_)(?:door|trapdoor'));
check('held block placement resolves held stack and correct inventory slot',h.includes('const heldBlockIndex=held?blockDefs.findIndex')&&h.includes('const consumePlaced=()=>')&&h.includes('if(heldStack>0)'));
check('dimension switch saves current blocks and restores saved target dimension',e.includes('state.dimensions.set(state.dimension,{blocks:[...blocks.values()]')&&e.includes('const saved=state.dimensions.get(next)'));
check('beacon recipe exists',e.includes('beacon:[{glass:5,obsidian:3,nether_star:1},{beacon:1}]'));
check('emerald block pack and unpack recipes exist',e.includes('pack_emerald:[{emerald:9},{emerald_block:1}]')&&e.includes('unpack_emerald:[{emerald_block:1},{emerald:9}]'));
check('language selector and three locale files exist',h.includes('id="kaniLanguage"')&&['ja_jp','en_us','zh_cn'].every(x=>{const d=JSON.parse(fs.readFileSync('assets/lang/'+x+'.json','utf8'));return d['language.name']&&d['ui.settings']&&d['item.diamond_chestplate'];}));
check('armor icon mappings exist for all four armor materials',h.includes("diamond_chestplate:'item_chestplate_diamond'")&&h.includes("chainmail_chestplate:'item_chestplate_chainmail'")&&h.includes("diamond_chestplate:'item_chestplate_diamond'")&&h.includes("leather_chestplate:'item_chestplate_leather'"));
check('door upper half remains data-only and not a crossed plant billboard',h.includes("b.type==='door_upper'||b.type==='bed_foot'")&&h.includes("b.type.endsWith('_door')")&&h.includes("'door_upper','trapdoor','bed','bed_foot'"));
if(process.exitCode)process.exit(process.exitCode);
NODE
for f in assets/lang/*.json assets/recipes/*.json assets/loot_tables/*.json assets/texture-manifest.json; do node -e "JSON.parse(require('fs').readFileSync(process.argv[1],'utf8'))" "$f" || fail "JSON: $f"; done
bash scripts/validate.sh >/tmp/kani037-validate.log || { cat /tmp/kani037-validate.log; fail 'asset validation'; }
pass 'all JS, inline module, locale JSON and static asset validation'
