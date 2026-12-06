#include <algorithm>
#include <array>
#include <bit>
#include <cstdint>
#include <cstdlib>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <random>
#include <stdexcept>
#include <unordered_set>
#include <vector>
using U=uint64_t;
using R=std::array<int,8>;
const U full=~U(0);
U bit(int x){return U(1)<<x;}
int first(U x){return std::countr_zero(x);}
int span(U m){return 63-std::countl_zero(m)-first(m);}
U reflect(U m,int D){U r=0;for(;m;m&=m-1)r|=bit(D-first(m));return r;}
struct PoolSearch{
 int nshift; int a[8]{};
 uint8_t dd[64][64]{};
 int64_t pattern[64][64]{}, state[33];
 std::vector<U> out;
 explicit PoolSearch(int T):nshift(T){
  std::fill(state,state+33,-1);
  for(int x=1;x<64;x++)for(int y=0;y<x;y++){
   int d=x-y;dd[x][y]=std::min(d,64-d);
   int l=std::min(T+1,64-x),h=std::min(T+1,64-y);
   pattern[x][y]=((bit(h)-bit(l))<<1)|(d>32);
  }
  dfs(0,0,0);
 }
 void dfs(int k,int next,U marks){
  if(k==8){out.push_back(marks);return;}
  for(int x=next;x<=56+k;++x){
   int64_t old[8];int j=0;
   for(;j<k;j++){
    int d=dd[x][a[j]];auto p=state[d],v=pattern[x][a[j]];
    if(p!=-1&&(p==-2||(p^v)!=1))break;
    old[j]=p;state[d]=p==-1?v:-2;
   }
   if(j==k){a[k]=x;dfs(k+1,x+1,marks|bit(x));}
   for(;j>0;){--j;state[dd[x][a[j]]]=old[j];}
  }
 }
};
struct Solver{
 std::vector<U> all, v[8]; std::unordered_set<U> present;
 U answer[7]{}; int calls=0,budget;
 explicit Solver(int T,int B):all(std::move(PoolSearch(T).out)),budget(B){
  std::mt19937_64 gen(0x4ab120fa);std::shuffle(all.begin(),all.end(),gen);
  present.reserve(all.size());present.insert(all.begin(),all.end());
 }
 bool solve(U seed){calls=0;auto &w=v[7];w.clear();for(U s:all)if(!(s&seed))w.push_back(s);return go(full^seed,7);}
 bool go(U avail,int k){
  if(++calls>budget)return false;
  if(k==1){answer[0]=avail;return present.contains(avail);}
  const auto &w=v[k];
  if(k==2){const U pivot=avail&-avail;for(U s:w)if((s&pivot)&&present.contains(avail^s)){answer[1]=s;answer[0]=avail^s;return true;}return false;}
  if(w.size()<size_t(k))return false;
  uint32_t cnt[64]{};for(U s:w)for(;s;s&=s-1)++cnt[first(s)];
  int p=first(avail);for(U b=avail;b;b&=b-1){int q=first(b);if(cnt[q]<cnt[p])p=q;}
  if(!cnt[p])return false;
  U pivot=bit(p);auto &z=v[k-1];
  for(U s:w)if(s&pivot){
   z.clear();for(U b:w)if(!(s&b))z.push_back(b);
   if(go(avail^s,k-1)){answer[k-1]=s;return true;}
   if(calls>budget)return false;
  }
  return false;
 }
};
std::vector<U> seeds[64];int a[8];
void listSeeds(int max,int k,U dif,U m){
 if(k==8){if(m<reflect(m,a[7]))seeds[a[7]].push_back(m);else if(m==reflect(m,a[7]))throw std::runtime_error("unexpected reflection-fixed ruler");return;}
 for(int x=a[k-1]+1;x<=max-(7-k);x++){
  U d=dif;int j=0;for(;j<k;j++){U h=bit(x-a[j]);if(d&h)break;d|=h;}
  if(j==k){a[k]=x;listSeeds(max,k+1,d,m|bit(x));}
 }
}
int main(int argc,char** argv){
 if(argc!=6)return 2;
 int max=atoi(argv[1]), T=atoi(argv[2]), B=atoi(argv[3]), sample=atoi(argv[4]);
 if(max<37||max>63||T<26||T>30||B<1||sample<0)return 2;
 listSeeds(max,1,0,1);Solver s(T,B);std::cerr<<"pool "<<T<<" rows "<<s.all.size()<<std::endl;
 std::ofstream out(argv[5]);if(!out)return 2;
 for(int d=37;d<=max;d++){
  int n=0,f=0,peak=0;uint64_t sum=0;
  for(U m:seeds[d]){
   if(sample&&n>=sample)break;++n;
   bool ok=s.solve(m);sum+=s.calls;peak=std::max(peak,s.calls);
   if(ok){out<<std::hex<<m;for(U b:s.answer)out<<' '<<b;out<<'\n';}
   else{++f;std::cerr<<"miss "<<d<<' '<<std::hex<<m<<std::dec<<" budget/nodes "<<s.calls<<'\n';}
  }
  out.flush();std::cerr<<"SPAN "<<d<<" verified searches "<<n-f<<" / "<<n<<" peak "<<peak<<" total nodes "<<sum<<std::endl;
 }
 return !out;
}
