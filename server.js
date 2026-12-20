// Kanicraft 0.2.2 authoritative LAN relay/state host.
// JSON WebSocket protocol; world regions remain human-readable .kar on disk.
const WebSocket=require('ws');
const PORT=Number(process.env.PORT||3000);
const wss=new WebSocket.Server({host:'0.0.0.0',port:PORT,maxPayload:32*1024*1024,perMessageDeflate:false});
const peers=new Map();const players=new Map();const blocks=new Map();const entities=new Map();const vehicles=new Map();const limits=new WeakMap();
const validCoord=v=>Number.isInteger(v)&&Math.abs(v)<=30000000;
const validBlock=v=>typeof v==='string'&&/^[a-z0-9_]{1,48}$/.test(v);
function cleanStacks(items){if(!Array.isArray(items))return [];const out=[];for(const pair of items.slice(0,512)){if(!Array.isArray(pair)||typeof pair[0]!=='string'||!validBlock(pair[0]))continue;const n=Math.max(0,Math.min(64,Math.floor(safeNum(pair[1],0))));if(n)out.push([pair[0],n]);}return out;}
function cleanHotbar(items){if(!Array.isArray(items))return [];return items.slice(0,9).map(v=>Math.max(0,Math.min(64,Math.floor(safeNum(v,0)))));}
let world={seed:1808,dimension:'overworld',clock:300,weather:'clear',revision:0,initialized:false};let nextId=1;
const send=(ws,obj)=>{if(ws.readyState===WebSocket.OPEN)ws.send(JSON.stringify(obj));};
function broadcast(obj,except=null){const raw=JSON.stringify(obj);for(const ws of wss.clients)if(ws!==except&&ws.readyState===WebSocket.OPEN)ws.send(raw);}
function snapshot(){return {type:'snapshot',world,blocks:[...blocks.values()],players:[...players.values()],entities:[...entities.values()],vehicles:[...vehicles.values()]};}
function safeNum(v,d=0){return Number.isFinite(Number(v))?Number(v):d;}
wss.on('connection',ws=>{
 const id=String(nextId++);peers.set(ws,id);limits.set(ws,{start:Date.now(),count:0});
 ws.on('message',raw=>{const lim=limits.get(ws);const now=Date.now();if(now-lim.start>=1000){lim.start=now;lim.count=0;}if(++lim.count>50)return;let m;try{m=JSON.parse(raw.toString());}catch{return;}if(!m||typeof m.type!=='string')return;
  if(m.type==='hello'){
   if(!world.initialized){world.seed=safeNum(m.seed,1808);world.initialized=true;for(const b of Array.isArray(m.blocks)?m.blocks:[])if(b&&[b.x,b.y,b.z].every(validCoord)&&Number.isInteger(b.y)&&b.y>=-64&&b.y<=320&&validBlock(b.type))blocks.set(`${b.x},${b.y},${b.z}`,{x:b.x,y:b.y,z:b.z,type:b.type});}
   const p={id,x:safeNum(m.player?.x),y:safeNum(m.player?.y),z:safeNum(m.player?.z),health:safeNum(m.player?.health,20),hunger:safeNum(m.player?.hunger,20),inventory:Array.isArray(m.player?.inventory)?m.player.inventory.slice(0,64):[],items:Array.isArray(m.player?.items)?m.player.items.slice(0,512):[]};p.health=Math.max(0,Math.min(20,p.health));p.hunger=Math.max(0,Math.min(20,p.hunger));p.inventory=cleanHotbar(p.inventory);p.items=cleanStacks(p.items);players.set(id,p);send(ws,{type:'welcome',id});send(ws,snapshot());broadcast({type:'player',...p},ws);return;
  }
  if(m.type==='block'&&[m.x,m.y,m.z].every(validCoord)&&Number.isInteger(m.y)&&m.y>=-64&&m.y<=320){
   const owner=players.get(id);if(owner&&Math.hypot(m.x+.5-owner.x,m.y+.5-owner.y,m.z+.5-owner.z)>8)return;
   const k=`${m.x},${m.y},${m.z}`;if(m.block&&validBlock(m.block))blocks.set(k,{x:m.x,y:m.y,z:m.z,type:m.block});else if(m.block==null)blocks.delete(k);else return;world.revision++;broadcast({type:'block',x:m.x,y:m.y,z:m.z,block:m.block||null,revision:world.revision},ws);return;
  }
  if(m.type==='player'){
   const old=players.get(id)||{id};const nx=safeNum(m.x),ny=safeNum(m.y),nz=safeNum(m.z);if(![nx,ny,nz].every(Number.isFinite)||Math.abs(nx)>30000000||Math.abs(nz)>30000000||ny< -64||ny>320)return;const elapsed=Math.max(.05,(Date.now()-(old.moveAt||Date.now()))/1000);if(old.moveAt&&Math.hypot(nx-old.x,ny-old.y,nz-old.z)>Math.max(1.8,elapsed*12+0.8))return;const p={...old,x:nx,y:ny,z:nz,moveAt:Date.now(),health:Math.min(old.health??20,Math.max(0,Math.min(20,safeNum(m.health,old.health??20)))),hunger:Math.max(0,Math.min(20,safeNum(m.hunger,old.hunger??20))),inventory:cleanHotbar(m.inventory||old.inventory)};players.set(id,p);broadcast({type:'player',...p},ws);return;
  }
  if(m.type==='inventory'){
   const p=players.get(id);if(p){p.items=cleanStacks(m.items??p.items);p.inventory=cleanHotbar(m.hotbar??p.inventory);broadcast({type:'inventory',id,items:p.items,hotbar:p.inventory},ws);}return;
  }
  if(m.type==='health'){
   const p=players.get(id);if(p){p.health=Math.max(0,Math.min(p.health,safeNum(m.health,p.health)));broadcast({type:'health',id,health:p.health},ws);}return;
  }
  if(m.type==='dimension'&&id==='1'&&['overworld','nether'].includes(m.dimension)){
   world.dimension=m.dimension;world.revision++;broadcast({type:'dimension',id,dimension:m.dimension,revision:world.revision},ws);return;
  }
  if(m.type==='state'&&m.state&&typeof m.state==='object'){
   const st=m.state;if(id==='1'){world.clock=safeNum(st.clock,world.clock);if(['clear','cloudy','rain','thunder','snow'].includes(st.weather))world.weather=st.weather;if(['overworld','nether'].includes(st.dimension))world.dimension=st.dimension;}
   const p=players.get(id);if(p){p.health=Math.max(0,Math.min(p.health,safeNum(st.health,p.health)));p.hunger=Math.max(0,Math.min(20,safeNum(st.hunger,p.hunger)));p.inventory=cleanHotbar(st.inventory??p.inventory);p.items=cleanStacks(st.items??p.items);}
   broadcast({type:'state',id,state:{clock:world.clock,weather:world.weather,dimension:world.dimension,health:p?.health,hunger:p?.hunger,inventory:p?.inventory,items:p?.items}},ws);return;
  }
  if(m.type==='weather'&&['clear','cloudy','rain','thunder','snow'].includes(m.weather)){if(id==='1'){world.weather=m.weather;world.clock=safeNum(m.clock,world.clock);}broadcast({type:'weather',id,weather:world.weather,clock:world.clock},ws);return;}
  if(m.type==='mob_remove'&&id==='1'&&typeof m.id==='string'){entities.delete(m.id);broadcast({type:'mob_remove',id:m.id,drop:m.drop},ws);return;}
  if(m.type==='mob'&&id==='1'&&m.mob&&typeof m.mob.id==='string'&&validBlock(m.mob.type)){
   const mob={...m.mob,x:safeNum(m.mob.x),y:safeNum(m.mob.y),z:safeNum(m.mob.z),hp:safeNum(m.mob.hp,20)};entities.set(mob.id,mob);broadcast({type:'mob',mob},ws);return;
  }
  if(m.type==='vehicle'&&['boat','minecart'].includes(m.vehicle)&&[m.x,m.y,m.z].every(Number.isFinite)){
   const owner=players.get(id);if(owner&&Math.hypot(m.x-owner.x,m.y-owner.y,m.z-owner.z)>8)return;
   const v={id:`${id}-${Date.now()}`,owner:id,vehicle:m.vehicle,x:safeNum(m.x),y:safeNum(m.y),z:safeNum(m.z)};vehicles.set(v.id,v);broadcast({type:'vehicle',...v},ws);return;
  }
  if(m.type==='chat'&&typeof m.text==='string')broadcast({type:'chat',id,text:m.text.slice(0,300)});
 });
 ws.on('close',()=>{peers.delete(ws);players.delete(id);broadcast({type:'leave',id});});
});
console.log(`Kanicraft 0.2.2 LAN host: ws://0.0.0.0:${PORT}`);
