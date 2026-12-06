// Decide translational tilings of a 64,72,80,... point circle by one 8-mark all-cut shape.
#include <array>
#include <bit>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <unordered_set>
#include <vector>
using U=uint64_t;
U bit(int x){return U(1)<<x;}
int N,K, a[8], forb[96][96];
std::vector<int> shifts;
std::unordered_set<U> checked;
uint64_t shapes=0,clique_nodes=0;
bool clique(uint64_t remain,int need,const std::array<uint64_t,40>& adj,const std::vector<int>& cand){
 ++clique_nodes;
 if(need==0)return true;
 while(std::popcount(remain)>=need){
  int i=std::countr_zero(remain);remain&=remain-1;
  if(clique(remain&adj[i],need-1,adj,cand)){shifts.push_back(cand[i]);return true;}
 }
 return false;
}
bool tile(U used){
 if(!checked.insert(used).second)return false;
 std::vector<int> cand;
 for(int x=1;x<N;x++)if(!(used&bit(forb[0][x])))cand.push_back(x);
 std::array<uint64_t,40> adj{};
 if(cand.size()>adj.size())throw std::runtime_error("too many candidates");
 for(size_t i=0;i<cand.size();i++)for(size_t j=i+1;j<cand.size();j++)if(!(used&bit(forb[cand[i]][cand[j]])))adj[i]|=bit(j);
 return clique(bit(cand.size())-1,K-1,adj,cand);
}
bool dfs(int k,int lo,U used){
 if(k==8){++shapes;return tile(used);}
 for(int x=lo;x<=N-(8-k);x++){
  U cur=used;int j=0;
  for(;j<k;j++){U mask=bit(forb[x][a[j]]);if((cur&mask)||mask==bit(N/2))break;cur|=mask;}
  if(j==k){a[k]=x;if(dfs(k+1,x+1,cur))return true;}
 }
 return false;
}
int main(){
 for(K=11;K<=12;K++){
  N=8*K;checked.clear();shapes=clique_nodes=0;shifts.clear();a[0]=0;
  for(int x=0;x<N;x++)for(int y=0;y<N;y++){int d=x>y?x-y:y-x;forb[x][y]=d<N-d?d:N-d;}
  // 11 uses a small explicit witness instead of a second exhaustive enumeration.
  bool yes=false;
  if(K==12){int base[8]={0,1,3,10,15,28,54,77};for(int i=0;i<8;i++)a[i]=base[i];U seen=0;
   for(int i=0;i<8;i++)for(int j=0;j<i;j++){U b=bit(forb[a[i]][a[j]]);if((seen&b)||b==bit(N/2))throw std::runtime_error("upper-bound witness not circular");seen|=b;}
   for(int j=1;j<K;j++)shifts.push_back(8*j);yes=true;
  }else yes=dfs(1,1,0);
  std::cout<<"TILING "<<N<<" "<<(yes?"YES":"NO")<<" origin rulers enumerated "<<shapes<<" difference masks "<<checked.size()<<" clique nodes "<<clique_nodes<<std::endl;
  if(yes){
   shifts.push_back(0);if(shifts.size()!=size_t(K))throw std::runtime_error("bad shift count");
   std::array<int,96> hits{};for(int u:shifts)for(int x:a)if(++hits[(u+x)%N]!=1)throw std::runtime_error("not a tiling");
   std::cout<<"TILE";for(int x:a)std::cout<<' '<<x;std::cout<<" OFFSETS";for(int u:shifts)std::cout<<' '<<u;std::cout<<std::endl;
   return 0;
  }
 }
 return 1;
}
