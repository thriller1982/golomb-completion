// Independent modular audit: direct signed-residue folding, explicit orbit checks,
// and complete exact cover without an iteration limit or randomized branching.
#include <array>
#include <bit>
#include <cstdint>
#include <iostream>
#include <random>
#include <set>
#include <stdexcept>
#include <vector>
using U=uint64_t;
U bit(int x){return U(1)<<x;}
int first(U x){return std::countr_zero(x);}
U packed(std::initializer_list<int> values){U b=0;for(int x:values)b|=bit(x);return b;}
std::set<U> pool;
std::array<int,8> sel{};
void cyclic(int next,int k,U used,U mask){
 if(k==8){for(int t=0;t<64;t++)pool.insert(std::rotl(mask,t));return;}
 for(int x=next;x<=64-(8-k);x++){
  U v=used;int j=0;
  for(;j<k;j++){int d=x-sel[j];if(d>32)d=64-d;U b=bit(d);if(v&b)break;v|=b;}
  if(j==k){sel[k]=x;cyclic(x+1,k+1,v,mask|bit(x));}
 }
}
std::set<U> orbit(U b){std::set<U> o;for(int odd=1;odd<64;odd+=2)for(int t=0;t<64;t++){
 U m=0;for(U x=b;x;x&=x-1)m|=bit((odd*first(x)+t)%64);o.insert(m);
}return o;}
uint64_t nodes;
bool cover(U missing,const std::vector<U>& rows){
 ++nodes;
 if(!missing)return true;
 if(std::popcount(missing)==8)return pool.contains(missing);
 std::array<int,64> count{};
 for(U row:rows)for(;row;row&=row-1)++count[first(row)];
 int i=first(missing);for(U b=missing;b;b&=b-1){int j=first(b);if(count[j]<count[i])i=j;}
 if(count[i]==0)return false;
 for(U r:rows)if(r&bit(i)){
  std::vector<U> sub;for(U u:rows)if(!(u&r))sub.push_back(u);
  if(cover(missing^r,sub))return true;
 }
 return false;
}
int main(){
 cyclic(1,1,0,1);
 U a=packed({0,4,5,17,19,25,28,35}),b=packed({0,1,5,11,13,20,34,37});
 auto A=orbit(a),B=orbit(b);if(A.size()!=2048||B.size()!=2048)throw std::runtime_error("unexpected orbit sizes");
 for(U m:B)if(!A.insert(m).second)throw std::runtime_error("overlapping orbits");
 if(A!=pool)throw std::runtime_error("orbit coverage mismatch");
 std::cout<<"EXACT_CIRCULAR_POOL "<<pool.size()<<std::endl;
 for(U seed:{a,b}){
  std::vector<U> cand;for(U r:pool)if(!(r&seed))cand.push_back(r);
  nodes=0;if(cover(~seed,cand))throw std::runtime_error("full cover exists");
  std::cout<<"NO_CIRCULAR_COMPLETION "<<std::hex<<seed<<std::dec<<" nodes "<<nodes<<std::endl;
 }
 std::cout<<"NO_EIGHT_CIRCULAR_RULERS"<<std::endl;
 std::vector<U> rows(pool.begin(),pool.end());std::mt19937_64 g(0x71b9c50d);
 for(int z=0;z<100000;z++){
  U left=~U(0);std::array<U,7>w{};
  int k=0;
  for(;k<7;k++){
   auto n=rows.size(),i0=g()%n;U found=0;
   for(size_t j=0;j<n;j++){auto idx=(i0+j)&4095;U r=rows[idx];if((r&left)==r){found=r;break;}}
   if(!found)break;
   w[k]=found;left^=found;
  }
  if(k==7){std::cout<<"SEVEN_CERT";for(U r:w)std::cout<<' '<<std::hex<<r;std::cout<<" leftover "<<left<<std::dec<<std::endl;return 0;}
 }
 std::cout<<"SEVEN_NOT_FOUND"<<std::endl;
}
