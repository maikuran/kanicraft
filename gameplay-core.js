// Shared gameplay primitives for Kanicraft 0.2.2.
// Deterministic, bounded client simulation; network authority remains a separate server task.
export function createGameplayCore(api){
 const {THREE,scene,blocks,player,getBlock,setBlock,rebuildChunkAt,sendNet,toast,playSfx,getMode,getHealth,setHealth,getArmorPoints}=api;
 const particles=[];
 const solidTypes=new Set(['bedrock','stone','stone_bricks','cobblestone','dirt','grass','sand','gravel','wood','oak_log','jungle_log','kuzu_log','planks','oak_planks','jungle_planks','kuzu_planks','brick','coal','iron','gold','copper_ore','diamond_ore','lapis_ore','redstone_ore','obsidian','netherrack','nether_brick','iron_block','gold_block','copper_block','iron_bars','beacon','anvil','soul_sand','furnace','crafting_table','chest','fence','oak_fence','jungle_fence','kuzu_fence','mob_spawner']);
 function damage(amount,source='unknown'){
  if(getMode()==='creative')return 0;
  const armor=Math.max(0,Math.min(20,Number(getArmorPoints?.()||0)));
  // Full 20-point armor set blocks 80% of incoming damage; partial sets scale linearly.
  const reduction=armor<=0?0:Math.min(.80,.80*Math.pow(armor/20,.72));
  const actual=Math.max(.5,amount*(1-reduction));
  setHealth(Math.max(0,getHealth()-actual));
  playSfx?.('player_hurt');
  window.KanicraftExpansion?.damageArmor?.(Math.max(1,Math.ceil(actual/4)));
  sendNet?.({type:'health',health:getHealth(),source});
  return actual;
 }
 function burst(x,y,z,color=0xffb34d,count=44){
  const geo=new THREE.BufferGeometry();const pos=new Float32Array(count*3);const vel=[];
  for(let i=0;i<count;i++){
   pos[i*3]=x;pos[i*3+1]=y;pos[i*3+2]=z;
   const a=Math.random()*Math.PI*2,u=Math.random()*2-1,s=.8+Math.random()*4;
   vel.push([Math.cos(a)*Math.sqrt(1-u*u)*s,u*s,Math.sin(a)*Math.sqrt(1-u*u)*s]);
  }
  geo.setAttribute('position',new THREE.BufferAttribute(pos,3));
  const mat=new THREE.PointsMaterial({color,size:.16,transparent:true,opacity:1,depthWrite:false,sizeAttenuation:true});
  const cloud=new THREE.Points(geo,mat);scene.add(cloud);particles.push({cloud,vel,life:.72,max:.72});
 }
 function explode(x,y,z,radius=3,power=4,opts={}){
  const minX=Math.floor(x-radius),maxX=Math.ceil(x+radius),minY=Math.max(1,Math.floor(y-radius)),maxY=Math.ceil(y+radius),minZ=Math.floor(z-radius),maxZ=Math.ceil(z+radius);
  const hit=[];
  for(let bx=minX;bx<=maxX;bx++)for(let by=minY;by<=maxY;by++)for(let bz=minZ;bz<=maxZ;bz++){
   const dx=bx+.5-x,dy=by+.5-y,dz=bz+.5-z,d=Math.hypot(dx,dy,dz);if(d>radius)continue;
   const b=getBlock(bx,by,bz);if(!b||b.type==='bedrock'||by===0)continue;
   const chance=opts.destroyBlocks===false?0:Math.max(0,1-d/radius);
   if(Math.random()<chance*.92){hit.push(b);setBlock(bx,by,bz,null);}
  }
  const dirtyChunks=new Set();for(const b of hit){dirtyChunks.add(Math.floor(b.x/16)+','+Math.floor(b.z/16));sendNet?.({type:'block',x:b.x,y:b.y,z:b.z,block:null});}for(const id of dirtyChunks){const [cx,cz]=id.split(',').map(Number);rebuildChunkAt(cx*16+8,cz*16+8);}
  const dist=Math.hypot(player.x+.0-x,player.y+1-y,player.z+.0-z);
  if(dist<radius+1){const falloff=1-Math.min(1,dist/(radius+1));damage(power*falloff,'explosion');}
  burst(x,y,z,opts.color??0xffa04a,Math.max(24,Math.floor(radius*22)));
  playSfx?.('explosion');
  sendNet?.({type:'explosion',x,y,z,radius,power,destroyBlocks:opts.destroyBlocks!==false});
  return hit.length;
 }
 function tick(dt){
  for(let i=particles.length-1;i>=0;i--){const p=particles[i];p.life-=dt;const a=p.cloud.geometry.attributes.position;for(let n=0;n<p.vel.length;n++){const v=p.vel[n];a.setXYZ(n,a.getX(n)+v[0]*dt,a.getY(n)+v[1]*dt,a.getZ(n)+v[2]*dt);v[1]-=7*dt;v[0]*=.985;v[2]*=.985;}a.needsUpdate=true;p.cloud.material.opacity=Math.max(0,p.life/p.max);if(p.life<=0){scene.remove(p.cloud);p.cloud.geometry.dispose();p.cloud.material.dispose();particles.splice(i,1);}}
 }
 function isTransparentType(type){return ['water','lava','glass','ice','iron_bars','leaves','oak_leaves','jungle_leaves','kuzu_leaves','nether_portal','wither_skull'].includes(type);}
 function shouldRenderFace(type,neighbor){if(!neighbor)return true;if(type===neighbor)return false;if(isTransparentType(neighbor.type))return true;return false;}
 return {damage,explode,burst,tick,solidTypes,isTransparentType,shouldRenderFace,armorReduction:(armor)=>{const a=Math.max(0,Math.min(20,Number(armor)||0));return a<=0?0:Math.min(.80,.80*Math.pow(a/20,.72));}};
}
