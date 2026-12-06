// Node.js 20+. This audit has no imports from the search or from Lean.
import assert from "node:assert/strict";
const marks = m => Array.from({length:64},(_,i)=>i).filter(i=>(m>>BigInt(i))&1n);
const mask = xs => xs.reduce((m,x)=>m|(1n<<BigInt(x)),0n);
const orbit = xs => {
  const values = new Set();
  for(let u=1;u<64;u+=2) for(let t=0;t<64;t++) values.add(mask(xs.map(x=>(u*x+t)%64)));
  return values;
};
const representatives = [[0,4,5,17,19,25,28,35],[0,1,5,11,13,20,34,37]];
const bounds = new Set(), a = [0];
function enumerate(next, seen) {
  if(a.length===8){ bounds.add(mask(a)); return; }
  for(let x=next;x<=64-(8-a.length);x++){
    let dset=seen, ok=true;
    for(const y of a){
      const d=Math.min(x-y,64-x+y), b=1<<(d-1);
      if(dset&b){ok=false;break;} dset|=b;
    }
    if(ok){a.push(x);enumerate(x+1,dset);a.pop();}
  }
}
enumerate(1,0);
const orbits = representatives.map(orbit);
const exact = new Set();
for(const part of orbits){
  assert.equal(part.size,2048);
  for(const m of part){assert(!exact.has(m));exact.add(m);}
}
const all = new Set();
for(const m of bounds){
  const r=marks(m);
  for(let t=0;t<64;t++)all.add(mask(r.map(x=>(x+t)%64)));
}
assert.equal(bounds.size,512);
assert.equal(all.size,4096);
assert.equal(exact.size,all.size);
for(const m of all)assert(exact.has(m));
console.log("512 normalized, 4,096 placed, exactly two affine orbits.");

const board=(1n<<64n)-1n, half=(1n<<32n)-1n;
const pair=m=>[Number(m&half)|0,Number(m>>32n)|0];
const id=(l,h)=>(BigInt(h>>>0)<<32n)|BigInt(l>>>0);
const point=x=>31-Math.clz32(x&-x);
const indexed=[...all].map(m=>{
  const [l,h]=pair(m);return {l,h,points:marks(m)};
});
let nodes=0;
function cover(l,h,n,rows) {
  nodes++;
  if(n===0)return true;
  if(n===1)return all.has(id(l,h));
  const cnt = new Uint16Array(64);
  for(const r of rows)for(const p of r.points)cnt[p]++;
  let p=l?point(l):32+point(h);
  for(let z=l;z;z&=z-1){const q=point(z);if(cnt[q]<cnt[p])p=q;}
  for(let z=h;z;z&=z-1){const q=32+point(z);if(cnt[q]<cnt[p])p=q;}
  if(cnt[p]===0)return false;
  const isLow=p<32,b=1<<(p%32);
  for(const r of rows)if((isLow?r.l:r.h)&b){
    const smaller=rows.filter(s=>!(s.l&r.l)&&!(s.h&r.h));
    if(cover(l^r.l,h^r.h,n-1,smaller))return true;
  }
  return false;
}
for(const rep of representatives){
  const [l,h]=pair(board^mask(rep));
  nodes=0;
  assert.equal(cover(l,h,7,indexed.filter(r=>!(r.l&~l)&&!(r.h&~h))),false);
  console.log("No exact cover with",rep,"; recursive calls:",nodes);
}
const witness = [[0,3,24,33,47,49,59,60],[8,13,14,17,25,27,50,57],[9,11,22,28,29,32,37,61],[5,7,19,43,48,51,52,58],[1,4,12,16,38,44,45,63],[6,15,20,23,35,36,42,46],[2,10,30,34,39,41,53,56]];
let union=0n;
for(const r of witness){const m=mask(r);assert(all.has(m));assert(!(union&m));union|=m;}
assert.equal(witness.length,7);
console.log("CIRCULAR_AUDIT_OK exact packing number = 7");


const strictWitness = [[6,9,16,17,22,40,44,61],[13,18,19,26,29,38,55,59],[3,5,27,42,50,53,62,63],[21,28,31,37,39,51,52,56],[1,7,11,34,46,47,49,54],[20,23,24,35,41,43,48,57],[4,8,14,25,30,32,33,45]];
let strictUnion=0n;
for(const r of strictWitness){const m=mask(r);assert(orbits[0].has(m));assert(!(strictUnion&m));strictUnion|=m;}
assert.equal(strictWitness.length,7);
console.log("STRICT_CIRCULAR_AUDIT_OK exact packing number = 7");

