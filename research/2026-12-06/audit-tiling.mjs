// Independent portable audit of identical eight-mark translational tiles.
import assert from "node:assert/strict";
const expected = new Map([[72,[47520,2952]],[80,[743296,46128]],[88,[2570240,160620]]]);
for(const [N,want] of expected){
  const strict=N===88, n=N/8, a=new Uint8Array(8), checked=new Set();
  const dist=Array.from({length:N},(_,x)=>Uint8Array.from({length:N},(_,y)=>{
    const d=Math.abs(x-y);return Math.min(d,N-d);
  }));
  function test(d,lo,hi){return d<=32 ? (lo>>>(d-1))&1 : (hi>>>(d-33))&1;}
  function cover(candidates,need,lo,hi){
    if(need===0)return true;
    for(let i=0;i+need<=candidates.length;i++){
      const p=candidates[i], next=[];
      for(let j=i+1;j<candidates.length;j++){
        const q=candidates[j];if(!test(dist[p][q],lo,hi))next.push(q);
      }
      if(cover(next,need-1,lo,hi))return true;
    }
    return false;
  }
  let shapes=0;
  function dfs(k,lo,hi){
    if(k===8){
      shapes++;
      const sig=lo+":"+hi;
      if(checked.has(sig))return;
      checked.add(sig);
      const offsets=[];
      for(let b=1;b<N;b++)if(!test(dist[0][b],lo,hi))offsets.push(b);
      assert(!cover(offsets,n-1,lo,hi),"unexpected tiling");
      return;
    }
    for(let x=a[k-1]+1;x<=N-(8-k);x++){
      let l=lo,h=hi,j=0;
      for(;j<k;j++){
        const d=dist[x][a[j]];if(strict&&2*d===N)break;
        if(d<=32){const bit=1<<(d-1);if(l&bit)break;l|=bit;}
        else{const bit=1<<(d-33);if(h&bit)break;h|=bit;}
      }
      if(j===k){a[k]=x;dfs(k+1,l,h);}
    }
  }
  dfs(1,0,0);
  assert.deepEqual([shapes,checked.size],want);
  console.log(strict?"NO STRICT TILE":"NO TILE",N,"rooted rulers",shapes,"difference signatures",checked.size);
}
for(const [N,W,strict] of [[88,[0,1,10,15,21,28,51,54],false],[96,[0,1,3,10,15,28,54,77],true]]){
  for(let t=0;t<N;t++){
    const row=W.map(x=>(x+t)%N).sort((a,b)=>a-b), ds=new Set();
    row.forEach((v,i)=>{for(let j=0;j<i;j++)ds.add(v-row[j]);});
    assert.equal(ds.size,28);
    if(strict)assert(!ds.has(N/2));
  }
  const union=new Set();
  for(let k=0;k<N/8;k++)for(const a of W){const x=(a+8*k)%N;assert(!union.has(x));union.add(x);}
  assert.equal(union.size,N);
  console.log(strict?"STRICT_TILING_AUDIT_OK":"TILING_AUDIT_OK",N);
}

