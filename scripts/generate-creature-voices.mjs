#!/usr/bin/env node
// Deterministic, original procedural creature Foley. No pure sine/beep tones: each voice combines
// irregular glottal pulses, moving vocal-tract formants, breath turbulence and species-specific transients.
import fs from 'node:fs';
const OUT='assets/sounds',SR=24000;fs.mkdirSync(OUT,{recursive:true});
const profiles={
 zombie:{f:78,form:[420,1050,2450],rough:.75,air:.48,shape:'human',range:1},zombie_villager:{f:92,form:[510,1320,2550],rough:.62,air:.42,shape:'human',range:1},villager:{f:142,form:[560,1480,2650],rough:.18,air:.16,shape:'human',range:1},drowned:{f:66,form:[330,900,2100],rough:.7,air:.75,shape:'wet',range:1},skeleton:{f:155,form:[850,1850,3100],rough:.3,air:.12,shape:'bone',range:1},wither_skeleton:{f:105,form:[570,1450,2700],rough:.55,air:.18,shape:'bone',range:1},creeper:{f:0,form:[0,0,0],rough:.05,air:.95,shape:'hiss',range:1},spider:{f:0,form:[0,0,0],rough:.3,air:.9,shape:'chitter',range:1},enderman:{f:92,form:[400,1250,2900],rough:.5,air:.6,shape:'alien',range:1},witch:{f:190,form:[720,1550,2850],rough:.42,air:.22,shape:'human',range:1},bat:{f:0,form:[0,0,0],rough:.1,air:.8,shape:'squeak',range:1},pig:{f:115,form:[520,1050,2300],rough:.3,air:.25,shape:'snort',range:1},cow:{f:74,form:[360,850,2050],rough:.18,air:.2,shape:'bellow',range:1},sheep:{f:235,form:[850,1450,2750],rough:.2,air:.2,shape:'bleat',range:1},ghast:{f:310,form:[550,1100,2500],rough:.2,air:.65,shape:'wail',range:1},blaze:{f:0,form:[0,0,0],rough:.35,air:.75,shape:'fire',range:1},magma_cube:{f:95,form:[450,1000,1900],rough:.55,air:.35,shape:'wet',range:1},guardian:{f:130,form:[500,1500,3000],rough:.3,air:.65,shape:'aquatic',range:1},wither:{f:58,form:[260,700,1600],rough:.82,air:.5,shape:'monster',range:1},troll:{f:62,form:[300,780,1800],rough:.8,air:.35,shape:'monster',range:1},fox:{f:620,form:[950,2200,3400],rough:.2,air:.25,shape:'yip',range:1},wolf:{f:190,form:[420,1150,2550],rough:.3,air:.35,shape:'canine',range:1},bear:{f:68,form:[330,800,1900],rough:.65,air:.35,shape:'monster',range:1},rabbit:{f:0,form:[0,0,0],rough:.1,air:.6,shape:'squeak',range:1},chicken:{f:420,form:[1000,1900,3100],rough:.2,air:.3,shape:'cluck',range:1},deer:{f:150,form:[480,1250,2500],rough:.25,air:.3,shape:'bleat',range:1}};
let seed=0x310cafe;function rnd(){seed=(seed*1664525+1013904223)>>>0;return seed/4294967296;}function gauss(x,c,w){return Math.exp(-.5*((x-c)/w)**2);}
function writeWav(name,samples){const b=Buffer.alloc(44+samples.length*2);b.write('RIFF',0);b.writeUInt32LE(36+samples.length*2,4);b.write('WAVEfmt ',8);b.writeUInt32LE(16,16);b.writeUInt16LE(1,20);b.writeUInt16LE(1,22);b.writeUInt32LE(SR,24);b.writeUInt32LE(SR*2,28);b.writeUInt16LE(2,32);b.writeUInt16LE(16,34);b.write('data',36);b.writeUInt32LE(samples.length*2,40);for(let i=0;i<samples.length;i++)b.writeInt16LE(Math.max(-32768,Math.min(32767,Math.round(samples[i]*28000))),44+i*2);fs.writeFileSync(`${OUT}/${name}.wav`,b);}
function makeVoice(id,event,p){seed=(0x31000000+id.split('').reduce((a,c)=>a+c.charCodeAt(0),0)*131+event.length*977)>>>0;const duration=event==='ambient'?1.15:event==='death'?1.05:event==='attack'?.72:.62,N=Math.floor(duration*SR),out=new Float32Array(N);let phase=0,lp=0,hp=0,sub=0;const pitchBase=p.f||100;
 for(let i=0;i<N;i++){const t=i/SR,u=t/duration;let env=Math.min(1,t/.055)*Math.min(1,(duration-t)/.13);env=Math.max(0,env);let gesture=1;
  if(event==='ambient')gesture=.72+.25*Math.sin(u*Math.PI*2.3)+.12*Math.sin(u*19);
  if(event==='hurt')gesture=1-.38*u;
  if(event==='attack')gesture=.68+.48*Math.sin(u*Math.PI);
  if(event==='death')gesture=Math.max(.05,1-u*.92);
  if(p.shape==='human'||p.shape==='monster'||p.shape==='wet')gesture*=.28+.72*Math.pow(Math.max(0,Math.sin((u*1.55+.08)*Math.PI)),.42);
  const pitchJerk=1+.08*Math.sin(t*8.3+id.length)+.035*Math.sin(t*29+seed%11)+(event==='hurt'?-.14*u:0);const f0=pitchBase*pitchJerk;
  phase+=2*Math.PI*f0/SR;const jitter=.035*Math.sin(phase*0.31+seed%7);let voiced=0;
  if(f0>0){for(let h=1;h<=24;h++){const f=f0*h;if(f>SR*.46)break;let amp=1/Math.pow(h,1.28);for(let k=0;k<3;k++)amp*=.28+.95*gauss(f,p.form[k]*(1+.17*Math.sin(u*5.1+k*1.7)+.05*Math.sin(u*13+k)),Math.max(95,p.form[k]*.18));voiced+=Math.sin(phase*h+jitter*h)*amp;}voiced=Math.tanh(voiced*2.1);}
  const n=(rnd()*2-1);lp=lp*.84+n*.16;hp=n-lp;sub=sub*.93+hp*.07;
  let breath=hp*(p.air||0)*.7+sub*(p.air||0)*.3;let trans=0;
  if(p.shape==='bone'){trans=(Math.sin(t*71)*Math.exp(-Math.max(0,t-.035)*22)+Math.sin(t*119)*Math.exp(-Math.max(0,t-.11)*28))*.19;breath*=.3;}
  if(p.shape==='hiss'||p.shape==='fire'||p.shape==='chitter'||p.shape==='squeak'){breath=hp*(p.shape==='fire'?.95:.82);if(p.shape==='chitter')breath*=Math.max(0,Math.sin(t*42))**4;if(p.shape==='squeak')voiced=Math.sin(phase*2)*.22*Math.sin(u*Math.PI);}
  if(p.shape==='snort')breath+=Math.max(0,Math.sin(t*17))*hp*.45;
  if(p.shape==='wet'||p.shape==='aquatic')breath+=Math.sin(t*9)*sub*.22;
  if(p.shape==='cluck')trans+=Math.sin(phase*1.7)*Math.max(0,Math.sin(t*24))*.13;
  if(p.shape==='wail')voiced*=.8+.4*Math.sin(u*Math.PI*2);
  if(p.shape==='monster'||p.shape==='human')voiced=Math.tanh(voiced*(1+p.rough*2));
  // Breath-first onset, glottal/gravel layer, then a short release rather than a single held vowel.
  const onset=(u<.16?(1-u/.16):1),release=u>.78?(1-u)/.22:1;
  const onsetBreath=breath*(.25+.75*Math.max(0,1-u*3));
  let sample=(voiced*gesture*(.62+p.rough*.22)+onsetBreath*.48+trans)*env;
  if(event==='attack'&&u<.22)sample+=hp*.24*env;
  if(event==='death'&&u>.55)sample*=.65+.35*Math.sin((u-.55)*Math.PI*8);
  sample*=Math.max(0,Math.min(1,onset*release+0.08));out[i]=sample;
 }
 let peak=0;for(const v of out)peak=Math.max(peak,Math.abs(v));const gain=peak>.001?.84/peak:1;for(let i=0;i<N;i++)out[i]*=gain;writeWav(`${id}_${event}`,out);
}
for(const [id,p] of Object.entries(profiles))for(const event of ['ambient','hurt','attack','death'])makeVoice(id,event,p);
console.log(`Generated ${Object.keys(profiles).length*4} distinct creature vocalisation assets at ${SR} Hz.`);
