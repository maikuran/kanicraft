const fs=require('fs'),vm=require('vm');
const html=fs.readFileSync('index.html','utf8'),exp=fs.readFileSync('expansion.js','utf8');
const a=html.indexOf('function hash(x,z)'),b=html.indexOf('function caveAt',a);
if(a<0||b<0)throw new Error('Biome functions not found');
const ctx={worldSeed:0,Math,window:{}};vm.createContext(ctx);vm.runInContext(html.slice(a,b),ctx);
const entries=[['平原',78,'plains'],['草原',80,'meadow'],['森林',70,'forest'],['ジャングル',63,'jungle'],['タイガ',104,'taiga'],['雪のタイガ',8,'snowy_taiga'],['サバンナ',72,'savanna'],['砂漠',84,'desert'],['荒野',4,'badlands'],['氷原',71,'ice'],['海',6,'ocean'],['深海',2,'deep_ocean'],['川',1,'river'],['海岸',23,'shore']];
for(const [label,seed,expected] of entries){ctx.worldSeed=seed;const actual=ctx.biomeAt(0,8);if(actual!==expected)throw new Error(`${label} seed ${seed}: expected ${expected}, got ${actual}`);if(!exp.includes(`['${label}',${seed}]`))throw new Error(`Biome guide UI missing or mismatched: ${label} ${seed}`);console.log(`PASS biome seed ${label} (${seed}) = ${actual}`);}
if((exp.match(/\['(?:平原|草原|森林|ジャングル|タイガ|雪のタイガ|サバンナ|砂漠|荒野|氷原|海|深海|川|海岸)',\d+\]/g)||[]).length!==14)throw new Error('Biome guide must contain exactly 14 verified biome entries');
if(exp.includes("['村あり'")||exp.includes('近隣に村を置ける陸地'))throw new Error('Old spawn-village seed claims remain in the guide');
if(!html.includes('worldSeed===404404'))throw new Error('404404 ruin hook missing');
if(!fs.readFileSync('village-life.js','utf8').includes('Math.hypot(candidate.x,candidate.z)<256'))throw new Error('Spawn exclusion for village generation missing');
console.log('PASS 14 biome guide entries match spawn biome calculations');
console.log('PASS village guide no longer promises a spawn-area village; spawn exclusion is active');
