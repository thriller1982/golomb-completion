import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
const seeds = [[0,4,5,17,19,25,28,35],[0,1,5,11,13,20,34,37]];
const decode = s => {
  assert(/^[0-9a-f]{1,16}$/i.test(s));
  const mask=BigInt("0x"+s);
  return Array.from({length:64},(_,i)=>i).filter(i=>(mask>>BigInt(i))&1n);
};
function distinct(a,circular){
  let lo=0, hi=0;
  for(let i=0;i<8;i++)for(let j=0;j<i;j++){
    const d=Math.abs(a[i]-a[j]);
    if(!d)return false;
    const k=circular?Math.min(d,64-d):d,b=1<<(k&31);
    if(k<32){if(lo&b)return false;lo|=b;}
    else{if(hi&b)return false;hi|=b;}
  }
  return true;
}
const allSeeds=new Set();
for(let k=0;k<2;k++){
  const candidates=readFileSync(new URL("circular/exact-0-"+k+".txt",import.meta.url),"utf8").trim().split(/\r?\n/);
  const leftover=[];
  for(const line of candidates){
    const part=line.trim().split(/\s+/).map(decode);
    assert.equal(part.length,8);
    assert.deepEqual(part[0],seeds[k]);
    for(const a of part)assert.equal(a.length,8);
    assert.equal(new Set(part.flat()).size,64);
    for(const a of part.slice(0,7))assert(distinct(a,true));
    leftover.push(part[7]);
  }
  const targets=new Set();
  for(let u=1;u<64;u+=2)for(let t=0;t<64;t++){
    const tr=x=>(x*u+t)&63;
    const key=seeds[k].map(tr).sort((a,b)=>a-b).join(",");
    targets.add(key);
    assert(leftover.some(r=>distinct(r.map(tr),false)),"uncovered placement: "+key);
  }
  assert.equal(targets.size,2048);
  for(const m of targets){assert(!allSeeds.has(m));allSeeds.add(m);}
  console.log("Orbit",k,":",targets.size,"placements using",candidates.length,"templates");
}
assert.equal(allSeeds.size,4096);
console.log("OPTIMAL_CIRCULAR_EXTENSION_AUDIT_OK");

