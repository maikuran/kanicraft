// Kanicraft 0.2.2 entity geometry. Bedrock-style geometry is converted to Three.js at runtime.
const V=1/16;
function makeUvBox(THREE,origin,size,uv,textureSize=64,inflate=0){
 const [ox,oy,oz]=origin,[w0,h0,d0]=size,[u,v]=uv;
 const w=w0+inflate*2,h=h0+inflate*2,d=d0+inflate*2;
 const x=ox-inflate,y=oy-inflate,z=oz-inflate;
 const x0=-w/2,x1=w/2,y0=-h/2,y1=h/2,z0=-d/2,z1=d/2;
 const positions=[],uvs=[],indices=[];
 const faces=[
  // front (+Z), back (-Z), right (+X), left (-X), top (+Y), bottom (-Y)
  {p:[[x0,y0,z1],[x1,y0,z1],[x1,y1,z1],[x0,y1,z1]],r:[u+d0,v+d0,w0,h0]},
  {p:[[x1,y0,z0],[x0,y0,z0],[x0,y1,z0],[x1,y1,z0]],r:[u+d0+w0,v+d0,w0,h0]},
  {p:[[x1,y0,z1],[x1,y0,z0],[x1,y1,z0],[x1,y1,z1]],r:[u,v+d0,d0,h0]},
  {p:[[x0,y0,z0],[x0,y0,z1],[x0,y1,z1],[x0,y1,z0]],r:[u+w0,v+d0,d0,h0]},
  {p:[[x0,y1,z1],[x1,y1,z1],[x1,y1,z0],[x0,y1,z0]],r:[u+w0,v,w0,d0]},
  {p:[[x0,y0,z0],[x1,y0,z0],[x1,y0,z1],[x0,y0,z1]],r:[u+w0+d0,v,w0,d0]}
 ];
 for(const f of faces){const [a,b,c,dd]=f.p,[fu,fv,fw,fh]=f.r;const corners=[[fu,fv+fh],[fu+fw,fv+fh],[fu+fw,fv],[fu,fv]];const base=positions.length/3;for(let i=0;i<4;i++){positions.push(...f.p[i].map(n=>n*V));uvs.push(corners[i][0]/textureSize,1-corners[i][1]/textureSize);}indices.push(base,base+1,base+2,base,base+2,base+3);}
 const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(positions,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(uvs,2));g.setIndex(indices);g.computeVertexNormals();return g;
}
function atlasBoxGeometry(THREE,w,h,d,tile,faceTiles=null){
 const geo=new THREE.BoxGeometry(w,h,d),uv=geo.attributes.uv;
 for(let i=0;i<uv.count;i++){const face=Math.floor(i/4),t=faceTiles?.[face]??((tile+face)%16),col=t%4,row=Math.floor(t/4),u=uv.getX(i),v=uv.getY(i);uv.setXY(i,(col*16+u*16)/64,1-(row*16+(1-v)*16)/64);}
 uv.needsUpdate=true;return geo;
}
const C=(THREE,w,h,d,mat,x,y,z,parent,tile=0)=>{const m=new THREE.Mesh(atlasBoxGeometry(THREE,w,h,d,tile),mat);m.position.set(x,y,z);m.castShadow=false;m.receiveShadow=false;(parent||null)?.add(m);return m;};
export function createMobRig(THREE,type,texture){
 const root=new THREE.Group(),g=new THREE.Group();root.add(g);
 const palette={zombie:0x477f50,zombie_villager:0x66805b,skeleton:0xd8d1bd,wither_skeleton:0x29272d,creeper:0x4c9b43,enderman:0x211d2a,guardian:0x668f9e,drowned:0x477c79,witch:0x514052,bat:0x29232e,wither:0x171820,spider:0x292329,pig:0xe99a9d,cow:0xe8e5dc,sheep:0xe8e5dc,troll:0x71875b,ghast:0xeee9df,blaze:0xd9a52d,magma_cube:0xd66b32};
 const skin=new THREE.MeshStandardMaterial({color:palette[type]||0x888888,map:texture||null,roughness:.95,transparent:false,alphaTest:0,depthWrite:true,side:THREE.DoubleSide,toneMapped:true}),dark=new THREE.MeshStandardMaterial({color:type==='wither'?0xffffff:0x28242c,map:['wither','bat','spider','enderman'].includes(type)?(texture||null):null,roughness:1,side:THREE.DoubleSide}),bone=new THREE.MeshStandardMaterial({color:0xffffff,map:['skeleton','wither_skeleton'].includes(type)?(texture||null):null,roughness:1,side:THREE.DoubleSide}),eye=new THREE.MeshStandardMaterial({color:type==='wither'?0x9bbaff:type==='witch'?0x84244c:0x26110e,emissive:type==='wither'?0x294bff:0x120000});
 const parts={legs:[],arms:[],wings:[],head:null,body:null,tail:null,antennae:[]};let atlasPart=0;
 const box=(w,h,d,m,x,y,z,parent=g)=>C(THREE,w,h,d,m,x,y,z,parent,atlasPart++%16);
 const faceTileFor={sheep:10,pig:1,cow:1,zombie:1,zombie_villager:1,drowned:1,skeleton:1,wither_skeleton:1,witch:1,creeper:1,enderman:1,bat:1,troll:1};
 const headBox=(w,h,d,m,x,y,z)=>{const tile=atlasPart++%16,faceTile=faceTileFor[type]??1,geo=atlasBoxGeometry(THREE,w,h,d,tile,[tile,tile,tile,tile,faceTile,tile]),mesh=new THREE.Mesh(geo,m);mesh.position.set(x,y,z);mesh.castShadow=false;mesh.receiveShadow=false;g.add(mesh);return mesh;};
 const sphere=(r,m,x,y,z,seg=8)=>{const o=new THREE.Mesh(new THREE.SphereGeometry(r,seg,6),m);o.position.set(x,y,z);o.castShadow=false;g.add(o);return o;};
 const limb=(w,h,d,m,x,y,z)=>{const o=box(w,h,d,m,x,y,z);return o;};
 const animalBox=(w,h,d,m,x,y,z,u,v)=>{const o=new THREE.Mesh(atlasBoxGeometry(THREE,w,h,d,atlasPart++%16),m);o.position.set(x,y,z);o.castShadow=true;o.receiveShadow=true;g.add(o);return o;};
 if(type==='wither'){
  parts.body=box(1.5,.42,.52,dark,0,1.5,0);for(const x of [-.82,0,.82]){const skull=box(.48,.48,.48,dark,x,1.56,0);box(.23,.12,.08,eye,x,1.62,.26);box(.13,.1,.08,eye,x-.1,1.43,.26);}
  for(const x of [-.55,.55]){const arm=box(.22,.82,.24,dark,x,.93,0);parts.arms.push(arm);}for(const x of [-.78,.78])box(.18,.34,.2,dark,x,1.08,0);
 }else if(type==='bat'){
  parts.body=box(.28,.32,.42,dark,0,1.25,0);parts.head=headBox(.25,.22,.25,dark,0,1.48,.04);for(const x of [-.09,.09])sphere(.035,eye,x,1.5,.17,6);
  for(const s of [-1,1]){const wing=new THREE.Group();wing.position.set(s*.12,1.32,0);g.add(wing);box(.58,.045,.28,dark,s*.29,0,0,wing);box(.28,.04,.34,dark,s*.48,0,-.08,wing);parts.wings.push(wing);const ear=box(.08,.18,.08,dark,s*.09,1.68,.02);parts.antennae.push(ear);}
 }else if(type==='creeper'){
  parts.body=box(.62,1.05,.42,skin,0,.83,0);parts.head=box(.58,.58,.58,skin,0,1.62,0);box(.12,.16,.04,dark,-.14,1.68,.3);box(.12,.16,.04,dark,.14,1.68,.3);box(.32,.12,.04,dark,0,1.42,.3);
  for(const x of [-.2,.2])for(const z of [-.13,.13])parts.legs.push(box(.2,.42,.22,skin,x,.21,z));
 }else if(type==='enderman'){
  parts.body=box(.42,.95,.3,dark,0,1.35,0);parts.head=box(.48,.48,.42,dark,0,2.08,0);for(const x of [-.16,.16])box(.13,.055,.04,eye,x,2.1,.23);
  for(const x of [-.43,.43])parts.arms.push(box(.16,1.25,.18,dark,x,1.35,0));for(const x of [-.15,.15])parts.legs.push(box(.18,1.05,.2,dark,x,.52,0));
 }else if(type==='witch'){
  parts.body=box(.55,.9,.38,skin,0,.92,0);parts.head=box(.5,.58,.5,skin,0,1.68,0);box(.12,.14,.04,eye,-.13,1.72,.27);box(.12,.14,.04,eye,.13,1.72,.27);box(.12,.26,.13,skin,0,1.56,.31);box(.055,.06,.035,dark,0,1.45,.36);box(.22,.035,.04,dark,0,1.42,.31);
  const hat=box(.7,.12,.7,dark,0,2.02,0);const brim=box(.9,.055,.82,dark,0,2.08,0);const hatBand=box(.48,.07,.48,new THREE.MeshStandardMaterial({color:0x9b6a35}),0,2.18,0);const cone=new THREE.Mesh(new THREE.ConeGeometry(.25,.55,5),dark);cone.position.set(0,2.52,0);g.add(cone);cone.rotation.y=.2;
  for(const x of [-.4,.4])parts.arms.push(box(.18,.72,.2,skin,x,1.08,0));for(const x of [-.17,.17])parts.legs.push(box(.2,.45,.22,dark,x,.23,0));
 }else if(type==='wither_skeleton'||type==='skeleton'){
  parts.body=box(.4,.72,.26,bone,0,1.18,0);parts.head=box(.38,.42,.38,bone,0,1.78,0);for(const x of [-.12,.12]){box(.08,.08,.035,dark,x,1.83,.21);box(.045,.035,.02,eye,x,1.83,.235);}box(.2,.07,.035,dark,0,1.66,.21);for(let rib=0;rib<3;rib++)box(.32,.035,.035,dark,0,1.35-rib*.13,.15);
  for(const x of [-.3,.3])parts.arms.push(box(.12,.75,.14,bone,x,1.15,0));for(const x of [-.12,.12])parts.legs.push(box(.14,.72,.16,bone,x,.36,0));
  if(type==='wither_skeleton'){box(.16,.08,.12,dark,0,1.58,.22);box(.12,.25,.12,dark,0,1.32,.2);}
 }else if(type==='zombie'||type==='zombie_villager'||type==='drowned'){
  parts.body=box(.58,.85,.32,skin,0,.95,0);parts.head=box(.58,.58,.58,skin,0,1.68,0);box(.12,.12,.04,dark,-.14,1.73,.3);box(.12,.12,.04,dark,.14,1.73,.3);box(.1,.2,.06,skin,0,1.57,.32);box(.24,.045,.035,dark,0,1.43,.3);
  for(const x of [-.42,.42])parts.arms.push(box(.2,.76,.22,skin,x,1.03,.02));for(const x of [-.17,.17])parts.legs.push(box(.22,.72,.25,skin,x,.36,0));
  if(type==='zombie_villager'){box(.66,.18,.58,dark,0,1.98,0);box(.18,.22,.2,skin,0,1.58,.34);}
  if(type==='drowned'){box(.62,.08,.64,new THREE.MeshStandardMaterial({color:0x397e7c}),0,1.98,0);}
 }else if(type==='guardian'){
  const body=new THREE.Mesh(new THREE.SphereGeometry(.62,8,6),skin);body.scale.set(1,.82,1);body.position.y=1.05;g.add(body);parts.body=body; sphere(.24,eye,0,1.12,.53);for(let i=0;i<8;i++){const a=i*Math.PI/4;const spike=box(.12,.12,.5,dark,Math.cos(a)*.53,1.2,Math.sin(a)*.53);spike.rotation.y=-a;parts.antennae.push(spike);}for(const s of [-1,1])box(.12,.55,.12,dark,s*.48,.65,0);
 }else if(type==='spider'){
  parts.body=box(.7,.45,.85,dark,0,.68,0);sphere(.34,dark,0,.78,.5);for(const x of [-.15,.15]){sphere(.07,eye,x,.84,.78,6);}for(const s of [-1,1])for(let i=0;i<4;i++){const leg=new THREE.Group();leg.position.set(s*.25,.7,(i-1.5)*.2);g.add(leg);const upper=box(.58,.1,.12,dark,s*.29,.02,0,leg);upper.rotation.z=s*.25;const lower=box(.52,.09,.1,dark,s*.63,-.18,0,leg);lower.rotation.z=-s*.45;parts.legs.push(leg);}
 }else if(type==='pig'||type==='cow'||type==='sheep'){
  const animalTex=skin;
  parts.body=animalBox(type==='cow'?1.05:.92,type==='sheep'?.9:.72,type==='cow'?.62:.58,animalTex,0,.82,0,28,8);
  if(type==='sheep'){const wool=new THREE.MeshStandardMaterial({color:0xf0eee5,roughness:1});for(let x=-1;x<=1;x++)for(let z=-1;z<=1;z++)box(.34,.3,.34,wool,x*.29,1.02,z*.18);for(const s of [-1,1]){const ear=box(.16,.1,.22,animalTex,s*.28,1.22,.48);ear.rotation.z=s*.28;}box(.22,.16,.12,new THREE.MeshStandardMaterial({color:0x9b7775}),0,.99,.76);}
  parts.head=headBox(.48,.48,.48,animalTex,0,1.12,.48);
  if(type==='pig'){box(.28,.2,.18,new THREE.MeshStandardMaterial({color:0xc8757b}),0,1.02,.77);for(const x of [-.13,.13]){box(.055,.07,.025,eye,x,1.22,.73);box(.045,.055,.025,dark,x,1.02,.87);}for(const x of [-1,1]){const ear=box(.12,.2,.08,animalTex,x*.17,1.38,.43);ear.rotation.z=x*.32;}}
  if(type==='cow'){for(const x of [-.23,.23]){const horn=box(.09,.24,.09,bone,x,1.45,.45);horn.rotation.z=x<0?-.25:.25;const ear=box(.18,.07,.13,animalTex,x*.0+x*1.35,1.32,.42);ear.rotation.z=x*.2;}for(const x of [-.13,.13])box(.06,.06,.025,eye,x,1.22,.72);box(.3,.18,.12,new THREE.MeshStandardMaterial({color:0x9b7770}),0,.98,.73);for(const x of [-.13,.13])box(.04,.04,.025,dark,x,.99,.80);}
  if(type==='sheep'){for(const x of [-.13,.13]){box(.065,.065,.03,eye,x,1.22,.72);sphere(.025,new THREE.MeshStandardMaterial({color:0x171416}),x,1.225,.75,6);}box(.12,.035,.025,dark,0,1.06,.74);}
  for(const x of [-.3,.3])for(const z of [-.18,.18]){const leg=animalBox(.17,.48,.17,animalTex,x,.25,z,0,16);parts.legs.push(leg);}
  parts.tail=animalBox(.08,.34,.08,animalTex,0,.82,-.36,16,16);parts.tail.rotation.x=-.45;
 }else if(type==='ghast'){
  parts.body=box(1.35,1.35,1.35,skin,0,1.55,0);for(const x of [-.35,.35])box(.16,.2,.06,eye,x,1.75,.7);box(.42,.12,.06,dark,0,1.38,.7);for(let i=0;i<9;i++){const t=box(.13,.65+((i%3)*.12),.13,skin,(i%3-1)*.4,.55,((Math.floor(i/3))-1)*.4);parts.legs.push(t);}
 }else if(type==='blaze'){
  parts.body=box(.48,.62,.48,skin,0,1.55,0);parts.head=box(.52,.52,.52,skin,0,2.08,0);for(const x of [-.15,.15])box(.1,.1,.04,eye,x,2.13,.28);for(let i=0;i<12;i++){const rod=new THREE.Group();rod.position.set(0,1.55,0);g.add(rod);const a=i*Math.PI/6,r=i < 4 ? 0.52 : i < 8 ? 0.72 : 0.9;const stick=box(.12,.52,.12,dark,Math.cos(a)*r,0,Math.sin(a)*r,rod);stick.rotation.z=Math.cos(a)*.18;parts.wings.push(rod);}
 }else if(type==='magma_cube'){
  parts.body=box(1.0,.85,1.0,skin,0,.82,0);box(.78,.12,.78,dark,0,1.28,0);box(.65,.18,.65,skin,0,1.38,0);for(const x of [-.2,.2])box(.12,.12,.05,eye,x,1.02,.52);box(.34,.1,.05,dark,0,.78,.53);for(const x of [-.3,.3])parts.legs.push(box(.24,.18,.24,dark,x,.1,0));
 }else if(type==='troll'){
  const stone=new THREE.MeshStandardMaterial({color:0xffffff,map:texture||null,roughness:1}),shadow=new THREE.MeshStandardMaterial({color:0x46583d,roughness:1});parts.body=box(1.25,1.45,.72,stone,0,1.35,0);parts.head=box(.82,.72,.72,stone,0,2.48,.04);box(.18,.15,.08,eye,-.2,2.54,.42);box(.18,.15,.08,eye,.2,2.54,.42);box(.42,.16,.12,shadow,0,2.28,.4);for(const x of [-.9,.9])parts.arms.push(box(.48,1.25,.48,stone,x,1.42,0));for(const x of [-.34,.34])parts.legs.push(box(.38,.8,.4,shadow,x,.4,0));
 }else{
  parts.body=box(.58,.85,.32,skin,0,.95,0);parts.head=box(.55,.55,.55,skin,0,1.65,0);for(const s of [-1,1]){parts.arms.push(box(.18,.72,.2,skin,s*.4,1,0));parts.legs.push(box(.2,.7,.22,skin,s*.16,.35,0));}
 }
 root.traverse(o=>{if(o.isMesh){o.frustumCulled=false;o.visible=true;o.renderOrder=2;if(o.material){o.material.side=THREE.DoubleSide;o.material.transparent=false;o.material.depthWrite=true;o.material.needsUpdate=true;}if(o.geometry&&!o.geometry.attributes.normal)o.geometry.computeVertexNormals();}});root.userData.parts=parts;root.userData.kind=type;root.userData.tick=(age,moving,attack=0)=>{
  const swing=Math.sin(age*7)*(moving ? 0.58 : 0.06);parts.legs.forEach((p,i)=>{p.rotation.x=swing*(i%2?1:-1);});parts.arms.forEach((p,i)=>{p.rotation.x=-swing*(i%2?1:-1);});parts.wings.forEach((p,i)=>{p.rotation.z=Math.sin(age*15)*(i?-.85:.85);});if(type==='spider')parts.legs.forEach((p,i)=>{p.rotation.z=Math.sin(age*8+i)*.14;});if(['pig','cow','sheep','troll'].includes(type)&&parts.tail)parts.tail.rotation.y=Math.sin(age*3)*.3;if(type==='troll')parts.arms.forEach((p,i)=>{p.rotation.x=Math.sin(age*2+i)*.12-attack*(i===0?1.45:1.15);p.rotation.z=(i===0?-.12:.12)+attack*(i===0?-.28:.28);});if(attack>0&&type!=='troll')parts.arms.forEach((p,i)=>{p.rotation.x-=attack*(i===0?1.0:.8);});if(type==='blaze')parts.wings.forEach((p,i)=>{p.rotation.y=age*(i<4?1.8:i<8?-1.25:.8);p.position.y=1.55+Math.sin(age*3+i)*.08;});if(type==='ghast')parts.legs.forEach((p,i)=>{p.rotation.x=Math.sin(age*2+i*.7)*.08;});if(type==='magma_cube'){const squash=1+Math.sin(age*3)*.08;g.scale.set(1,Math.max(.82,squash),1);}if(type==='guardian')parts.antennae.forEach((p,i)=>{p.rotation.x=Math.sin(age*4+i)*.08;});
 };
 return root;
}
export function createHumanoidFromGeometry(THREE,geometryData,texture){
 const def=geometryData['minecraft:geometry'][0],bones=def.bones,root=new THREE.Group(),map=new Map(),pivots=new Map(),defs=new Map(bones.map(b=>[b.name,b]));
 const material=new THREE.MeshStandardMaterial({map:texture,color:0xffffff,roughness:1,transparent:true,alphaTest:.01,depthWrite:true,side:THREE.DoubleSide});
 function build(name){if(map.has(name))return map.get(name);const b=defs.get(name);if(!b)return root;const p=b.pivot||[0,0,0];pivots.set(name,p);const parent=b.parent?build(b.parent):root,pp=b.parent?(pivots.get(b.parent)||[0,0,0]):[0,0,0];const g=new THREE.Group();g.name=name;g.position.set((p[0]-pp[0])*V,(p[1]-pp[1])*V,(p[2]-pp[2])*V);parent.add(g);map.set(name,g);
  for(const c of b.cubes||[]){const [x,y,z]=c.origin,[w,h,d]=c.size,inf=c.inflate||0,geo=makeUvBox(THREE,c.origin,c.size,c.uv,64,inf),mesh=new THREE.Mesh(geo,material);mesh.position.set((x+w/2-p[0])*V,(y+h/2-p[1])*V,(z+d/2-p[2])*V);mesh.castShadow=false;mesh.receiveShadow=false;g.add(mesh);}
  return g;
 }
 for(const b of bones)build(b.name);
 root.userData.bones=Object.fromEntries([...map.entries()]);root.userData.texture=texture;return root;
}
