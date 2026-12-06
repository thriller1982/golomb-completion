// Bit-parallel search; all output must be independently audited.
#include <array>
#include <algorithm>
#include <bit>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <vector>
#ifdef __BMI2__
#include <immintrin.h>
#endif
using U=uint64_t;
U bit(int x){return U(1)<<x;}
int first(U m){return std::countr_zero(m);}
int pc(U m){return std::popcount(m);}
int high(U m){return 63-std::countl_zero(m);}
uint64_t rng=0x94d049bb133111ebULL;
U random64(){rng^=rng>>12;rng^=rng<<25;rng^=rng>>27;return rng*2685821657736338717ULL;}
int choose(U m){unsigned j=unsigned(random64())%unsigned(pc(m));
#ifdef __BMI2__
return first(_pdep_u64(bit(j),m));
#else
while(j--)m&=m-1;return first(m);
#endif
}
struct Row{U marks=0,diffs=0,bad=0;int n=0;};
Row push(Row r,int x){
 U p=bit(x);Row s{r.marks|p,r.diffs,r.bad|p,r.n+1};
 if(s.n==8)return s;
 for(U b=r.diffs;b;b&=b-1){int d=first(b);s.bad|=(p<<d)|(p>>d);}
 for(U b=r.marks;b;b&=b-1){int y=first(b),d=std::abs(y-x);
  s.diffs|=bit(d);s.bad|=(s.marks<<d)|(s.marks>>d);
  if((x+y)%2==0)s.bad|=bit((x+y)/2);
 }
 return s;
}
void validatePush(){
 auto actual=[](U marks){U seen=0;for(U b=marks;b;b&=b-1){int i=first(b);for(U q=b&(b-1);q;q&=q-1){U d=bit(first(q)-i);if(seen&d)return false;seen|=d;}}return true;};
 for(int i=0;i<2400;i++){Row row;for(int k=0;k<8;k++){
  if(!~row.bad)break;
  for(int x=0;x<64;x++)if(!(row.marks&bit(x)))if(actual(row.marks|bit(x))==bool(row.bad&bit(x)))throw 42;
  row=push(row,choose(~row.bad));
 }}
}
struct Endgame{
 Row rows[3];U answer[3];int calls,limit;
 bool cover(U left){
  if(!left){for(int i=0;i<3;i++)answer[i]=rows[i].marks;return true;}
  if(++calls>limit)return false;
  U can[3];int need[3],slack[3];
  for(int i=0;i<3;i++){need[i]=8-rows[i].n;can[i]=need[i]?left&~rows[i].bad:0;slack[i]=pc(can[i])-need[i];if(slack[i]<0)return false;}
  U a=can[0],b=can[1],c=can[2];
  if((a|b|c)!=left||pc(a|b)<need[0]+need[1]||pc(a|c)<need[0]+need[2]||pc(b|c)<need[1]+need[2])return false;
  U p=left^((a&b)|(b&c)|(a&c));if(!p)p=left^(a&b&c);if(!p)p=left;
  int x=choose(p);p=bit(x);
  int order[3]={0,1,2};
  if(slack[0]>slack[1])std::swap(order[0],order[1]);
  if(slack[order[1]]>slack[2])std::swap(order[1],order[2]);
  if(slack[order[0]]>slack[order[1]])std::swap(order[0],order[1]);
  bool empty=false;
  for(int i:order)if(can[i]&p){
   Row prev=rows[i];if(!prev.n){if(empty)continue;empty=true;}
   rows[i]=push(prev,x);
   if(cover(left^p))return true;
   rows[i]=prev;
   if(calls>limit)return false;
  }
  return false;
 }
 bool solve(U s,U *output,int trials){
  for(int i=0;i<trials;i++){
   U avail=~s;bool ok=true;
   for(int j=0;j<4;j++){
    Row r;bool got=false;
    for(int q=0;q<32&&!got;q++){
     r={};while(r.n<8){U d=avail&~r.bad;if(!d)break;r=push(r,choose(d));}
     got=r.n==8;
    }
    if(!got){ok=false;break;}
    output[j]=r.marks;avail^=r.marks;
   }
   if(!ok)continue;
   for(int j=0;j<3;j++)rows[j]={};calls=0;limit=i<6?1000:i<25?4500:18000;
   if(cover(avail)){for(int j=0;j<3;j++)output[4+j]=answer[j];return true;}
  }
  return false;
 }
};
bool ruler(U m);
bool repair(U seed,const U*prior,int shift,U*out,Endgame &e){
 U left=~seed;U kept[7];int k=0;
 for(int j=0;j<7;j++){
  U r=std::rotl(prior[j],shift);
  if(!(r&seed)&&(!shift||ruler(r))){kept[k++]=r;left^=r;}
 }
 if(k<4)return false;
 if(k==7){std::copy(kept,kept+7,out);return true;}
 if(k==6&&ruler(left)){std::copy(kept,kept+6,out);out[6]=left;return true;}
 const int minimum=7-k;
 for(int attempt=0;attempt<(minimum<3?2:1);attempt++){
  int use=k;U a=left;
  if(minimum==1||attempt){if(use<=4)break;int j=int(random64()%unsigned(use));std::swap(kept[j],kept[--use]);a|=kept[use];}
  int missing=7-use;
  for(int j=0;j<3;j++){e.rows[j]={};if(j>=missing)e.rows[j].n=8;}
  e.calls=0;e.limit=missing==2?700:1500;
  if(e.cover(a)){std::copy(kept,kept+use,out);for(int j=0;j<missing;j++)out[use+j]=e.answer[j];return true;}
 }
 return false;
}
bool ruler(U m){U seen=0;for(;m;m&=m-1){int x=first(m);for(U b=m&(m-1);b;b&=b-1){U d=bit(first(b)-x);if(d&seen)return false;seen|=d;}}return true;}
U reflect(U m,int d){U r=0;for(;m;m&=m-1)r|=bit(d-first(m));return r;}
std::vector<U> seeds[64];int seq[8]{};
void enumerate(int lim,int k,U dif,U m){
 if(k==8){int d=seq[7];if(m<reflect(m,d))seeds[d].push_back(m);return;}
 for(int x=seq[k-1]+1;x<=lim-(7-k);x++){
  U t=dif;int j=0;for(;j<k;j++){U h=bit(x-seq[j]);if(h&t)break;t|=h;}
  if(j==k){seq[k]=x;enumerate(lim,k+1,t,m|bit(x));}
 }
}
void line(std::ostream& out,U m,int t,int w,const U*answer,int rotate){
 out<<std::hex<<m<<std::dec<<' '<<t<<' '<<w;
 for(int i=0;i<7;i++)out<<' '<<std::hex<<std::rotl(answer[i],rotate);
 out<<std::dec<<'\n';
}
int main(int argc,char**argv){
 if(argc!=8)return 2;
 int low=atoi(argv[1]),hi=atoi(argv[2]),nshard=atoi(argv[3]),shard=atoi(argv[4]),cap=atoi(argv[5]),trials=atoi(argv[6]);
 if(low<37||hi>63||low>hi||nshard<=0||shard<0||shard>=nshard||cap<0||trials<=0)return 2;
 validatePush();rng^=U(hi)*U(shard+1);enumerate(hi,1,0,1);Endgame solver;std::ofstream out(argv[7]);if(!out)return 2;
 unsigned misses=0;std::array<std::array<U,7>,27> cache{};bool ready[27]{};
 for(int d=low;d<=hi;d++){
  unsigned n=0,miss=0,cert=0,runs=0,warm=0,total=seeds[d].size();auto stamp=std::chrono::steady_clock::now();
  for(unsigned i=shard;i<total;i+=nshard){
   if(cap&&n==unsigned(cap))break;
   U m=seeds[d][i];unsigned need=(1u<<(64-d))-1,done=0;int last=-1;U lastAns[7]{};
   while(done!=need){
    int t=std::countr_zero(need&~done);U ans[7];runs++;
    U seed=std::rotl(m,t); bool patched=(last>=0&&repair(seed,lastAns,t-last,ans,solver))||(ready[t]&&repair(seed,cache[t].data(),0,ans,solver));warm+=patched;
    if(!patched&&!solver.solve(seed,ans,trials)){
     ++miss;done|=1u<<t;std::cerr<<"MISS "<<d<<' '<<std::hex<<m<<std::dec<<' '<<t<<'\n';continue;
    }
    unsigned use=1u<<t;
    for(int u=t+1;u<64-d;u++)if(!(done&(1u<<u))){
     bool ok=true;for(U row:ans)if(!ruler(std::rotl(row,u-t))){ok=false;break;}if(ok)use|=1u<<u;
    }
    for(unsigned active=use;active;){int u=std::countr_zero(active),w=1;while((1u<<(u+w))&active)++w;line(out,m,u,w,ans,u-t);++cert;active&=~(((1u<<w)-1)<<u);}
    for(unsigned q=use;q;q&=q-1){int u=std::countr_zero(q);for(int j=0;j<7;j++)cache[u][j]=std::rotl(ans[j],u-t);ready[u]=true;}
    std::copy(ans,ans+7,lastAns);last=t;done|=use;
   }
   n++;
   if(n%4096==0){out.flush();std::cerr<<"PROGRESS "<<d<<' '<<n<<" misses "<<miss<<std::endl;}
  }
  out.flush();misses+=miss;std::cerr<<"SPAN "<<d<<" shard "<<shard<<" seeds "<<n<<" totalcanon "<<total<<" misses "<<miss<<" certificates "<<cert<<" solver_calls "<<runs<<" repaired "<<warm<<" seconds "<<std::chrono::duration<double>(std::chrono::steady_clock::now()-stamp).count()<<std::endl;
 }
 std::cerr<<"SEARCH_END uncovered "<<misses<<std::endl;return misses||!out;
}
