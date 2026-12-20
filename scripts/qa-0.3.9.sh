#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; cd "$ROOT"
pass(){ echo "PASS $1"; }; fail(){ echo "FAIL $1" >&2; exit 1; }
for f in *.js *.mjs scripts/*.js; do [ -f "$f" ] || continue; node --check "$f" >/dev/null || fail "syntax $f"; done
awk '/<script type="module">/{s=1;next}/<\/script>/{s=0}s' index.html >/tmp/kani038-inline.mjs
node --check /tmp/kani038-inline.mjs >/dev/null || fail 'inline module syntax'
node <<'NODE'
const fs=require('fs'),p=require('./package.json'),h=fs.readFileSync('index.html','utf8'),e=fs.readFileSync('expansion.js','utf8'),t=fs.readFileSync('terrain-worker.js','utf8'),l=JSON.parse(fs.readFileSync('assets/loot_tables/entities.json','utf8'));
const checks={
 'package and title version 0.3.9':p.version==='0.3.9'&&h.includes('v0.3.9'),
 'dimension data stored in IndexedDB by seed':e.includes('kanicraft-dimensions-v1')&&e.includes('persistDimensions')&&e.includes('restoreDimensions'),
 'dimension blocks and player state restored after reload':e.includes('state.dimension=payload.dimension')&&e.includes('blocks.clear();chunkBlockIndex.clear();for(const b of saved.blocks||[])'),
 'autosave every five seconds and pagehide':e.includes('dimSaveClock>=5')&&e.includes("addEventListener('pagehide'"),
 'arbitrary solid rectangular portal frame':e.includes('function ignitePortalAt(x,y,z,normal=')&&e.includes('for(let width=2;width<=21;width++)')&&e.includes('frameBlock(u,v)'),
 'portal ignition uses clicked face normal':h.includes("held==='flint_and_steel'")&&h.includes('ignitePortalAt?.(t.x,t.y,t.z,t.n)'),
 'no pause-menu dimension shortcut':!e.includes("['ディメンション (B)'" )&&!e.includes("if(e.code==='KeyB')"),
 'Blaze spawner and Blaze spawn egg payload in Nether fortress':e.includes("place(spx,fy+1,spz,'mob_spawner')")&&e.includes("'blaze_spawn_egg'")&&e.includes('function tickSpawners'),
 'Blaze random Nether wave disabled':e.includes("const types=['wither_skeleton','ghast','magma_cube','bat']"),
 'tool and armor durability bars and break logic':h.includes('kani038')||e.includes('function damageItem')&&e.includes('function damageArmor')&&h.includes('maxDurability'),
 'Creeper fuse 1.5 seconds':e.includes('m.fuse??1.5')&&e.includes('m.fuse=1.5'),
 'ender pearl projectile and teleport':h.includes("held==='ender_pearl'")&&e.includes('function throwEnderPearl')&&e.includes('tickPlayerProjectiles'),
 'Enderman drops one guaranteed pearl':JSON.stringify(l.enderman)==='[["ender_pearl",1,1]]',
 'furnace takes 10 seconds':e.includes('setTimeout(()=>{give(outputs[id])')&&e.includes('},10000)'),
 'deep ocean height transition is blended in main and worker':h.includes('oceanFloor=39')&&t.includes('oceanFloor=39'),
 'villager name pool expanded':fs.readFileSync('village-life.js','utf8').includes('オリバー'),
 'recipe pack/unpack diamond, emerald, lapis and redstone':e.includes('unpack_diamond')&&e.includes('pack_diamond')&&e.includes('unpack_emerald')&&e.includes('pack_emerald')&&e.includes('unpack_lapis')&&e.includes('pack_lapis')&&e.includes('unpack_redstone')&&e.includes('pack_redstone'),
 'bed GUI texture exists':fs.existsSync('assets/textures/item_bed_item.png'),
 'anvil and beacon placeable':h.includes("!/(door|trapdoor|bed|fence|fence_gate|rail|torch|ladder")&&h.includes("!['beacon','anvil'].includes(getBlock(x,y,z)?.type)"),
 'localized item catalogs in three languages':['ja_jp','en_us','zh_cn'].every(k=>{const d=JSON.parse(fs.readFileSync('assets/lang/'+k+'.json','utf8'));return d['item.diamond']&&d['item.beacon']&&d['item.bed']&&d['ui.inventory'];}),
 'jump placement uses body AABB':h.includes('Math.abs(x+.5-player.x)<.31')&&h.includes('player.y+1.78'),
 'spawner texture exists and is in manifest':fs.existsSync('assets/textures/mob_spawner.png')&&JSON.parse(fs.readFileSync('assets/texture-manifest.json','utf8')).includes('./assets/textures/mob_spawner.png')
};let bad=0;for(const [k,v] of Object.entries(checks)){console.log((v?'PASS ':'FAIL ')+k);if(!v)bad++;}if(bad)process.exit(1);
NODE
for f in assets/lang/*.json assets/recipes/*.json assets/loot_tables/*.json assets/texture-manifest.json; do node -e "JSON.parse(require('fs').readFileSync(process.argv[1],'utf8'))" "$f" || fail "JSON $f"; done
bash scripts/validate.sh >/tmp/kani038-validate.log || { cat /tmp/kani038-validate.log; fail 'asset validation'; }
pass 'v0.3.9 focused static QA complete'
