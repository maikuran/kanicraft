#!/usr/bin/env node
// Original material Foley synthesis: transient impacts, granular debris, resonant body modes and air noise.
import fs from 'node:fs';const SR=24000,OUT='assets/sounds';let seed=0x51a7e;function rnd(){seed=(seed*1664525+1013904223)>>>0;return seed/4294967296;}
function save(name,a){const b=Buffer.alloc(44+a.length*2);b.write('RIFF');b.writeUInt32LE(36+a.length*2,4);b.write('WAVEfmt ',8);b.writeUInt32LE(16,16);b.writeUInt16LE(1,20);b.writeUInt16LE(1,22);b.writeUInt32LE(SR,24);b.writeUInt32LE(SR*2,28);b.writeUInt16LE(2,32);b.writeUInt16LE(16,34);b.write('data',36);b.writeUInt32LE(a.length*2,40);for(let i=0;i<a.length;i++)b.writeInt16LE(Math.max(-32768,Math.min(32767,Math.round(a[i]*26000))),44+i*2);fs.writeFileSync(`${OUT}/${name}.wav`,b);}
function foley(name,dur,fn){seed=0x51a7e+name.length*777;const n=Math.floor(SR*dur),a=new Float32Array(n);let lp=0,prev=0;for(let i=0;i<n;i++){const t=i/SR,u=t/dur,noise=rnd()*2-1;lp=lp*.82+noise*.18;const hp=noise-lp;a[i]=fn(t,u,noise,lp,hp,i);}let peak=0;for(const v of a)peak=Math.max(peak,Math.abs(v));for(let i=0;i<n;i++)a[i]=Math.tanh(a[i]/Math.max(.001,peak)*.86);save(name,a);}
const exp=(t,tau)=>Math.exp(-t/tau);
foley('stone_hit',.34,(t,u,n,lp,hp)=>hp*.44*exp(t,.035)+Math.sin(2*Math.PI*185*t)*.24*exp(t,.075)+Math.sin(2*Math.PI*312*t)*.1*exp(t,.045));
foley('wood_hit',.29,(t,u,n,lp,hp)=>lp*.52*exp(t,.055)+hp*.2*exp(t,.018)+Math.sin(2*Math.PI*92*t)*.25*exp(t,.085)+Math.sin(2*Math.PI*167*t)*.12*exp(t,.06));
foley('metal_clang',.82,(t,u,n,lp,hp)=>{const d=exp(t,.34);return hp*.16*exp(t,.012)+d*(.22*Math.sin(2*Math.PI*742*t+.2*Math.sin(t*18))+.16*Math.sin(2*Math.PI*1183*t)+.11*Math.sin(2*Math.PI*1649*t+.3)+.07*Math.sin(2*Math.PI*2310*t));});
foley('metal_place',.48,(t,u,n,lp,hp)=>hp*.24*exp(t,.02)+exp(t,.12)*(.2*Math.sin(2*Math.PI*510*t)+.12*Math.sin(2*Math.PI*815*t)+.08*Math.sin(2*Math.PI*1190*t)));
foley('glass_hit',.43,(t,u,n,lp,hp)=>{const burst=Math.max(0,Math.sin(t*1900)+Math.sin(t*2731))*.5;return hp*.38*exp(t,.055)+burst*.24*exp(t,.13)+Math.sin(2*Math.PI*2160*t)*.08*exp(t,.09);});
foley('dirt_hit',.25,(t,u,n,lp,hp)=>lp*.38*exp(t,.045)+hp*.17*exp(t,.016)+Math.sin(2*Math.PI*105*t)*.08*exp(t,.04));
foley('sand_hit',.34,(t,u,n,lp,hp)=>hp*.28*exp(t,.07)*(0.5+Math.max(0,Math.sin(t*93))*.5)+lp*.16*exp(t,.12));
foley('gravel_hit',.38,(t,u,n,lp,hp)=>{const grains=(Math.sin(t*117)*Math.sin(t*43)>.48?1:0);return hp*.2*exp(t,.1)+grains*hp*.28*exp(t,.08);});
foley('leaves_rustle',.62,(t,u,n,lp,hp)=>hp*.19*(.4+.6*Math.sin(t*13)**2)*(.5+.5*Math.sin(t*61)**2));
foley('footstep_grass',.24,(t,u,n,lp,hp)=>lp*.35*exp(t,.065)+hp*.2*exp(t,.028)+Math.sin(2*Math.PI*73*t)*.1*exp(t,.07));
foley('footstep_stone',.2,(t,u,n,lp,hp)=>hp*.28*exp(t,.022)+Math.sin(2*Math.PI*145*t)*.19*exp(t,.05)+Math.sin(2*Math.PI*240*t)*.08*exp(t,.035));
foley('door_creak',.68,(t,u,n,lp,hp)=>{const f=150+95*Math.sin(t*4);return hp*.08*Math.sin(t*27)**2+Math.sin(2*Math.PI*f*t)*.13*(.2+.8*Math.sin(t*5)**2);});
foley('chest_open',.42,(t,u,n,lp,hp)=>lp*.28*exp(t,.12)+hp*.2*exp(t,.025)+Math.sin(2*Math.PI*210*t)*.14*exp(t,.11));
foley('block_place',.2,(t,u,n,lp,hp)=>hp*.32*exp(t,.018)+lp*.18*exp(t,.04));
console.log('Generated 14 material-specific block and movement Foley assets.');
