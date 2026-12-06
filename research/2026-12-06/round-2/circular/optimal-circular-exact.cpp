// Cover all placements of every all-cut 8-ruler, with six further all-cut companions.
#include <array>
#include <algorithm>
#include <bit>
#include <cstdint>
#include <fstream>
#include <iostream>
#include <random>
#include <set>
#include <stdexcept>
#include <vector>
using U=uint64_t;
U bit(int x){return U(1)<<x;}
int first(U m){return std::countr_zero(m);}
using Part=std::array<U,8>;
const std::array<std::array<int,8>,2> reps{{{0,4,5,17,19,25,28,35},{0,1,5,11,13,20,34,37}}};
U transform(U m,int u,int t=0){U z=0;for(;m;m&=m-1)z|=bit((u*first(m)+t)&63);return z;}
U getRep(int k){U m=0;for(int x:reps[k])m|=bit(x);return m;}
bool direct(U m,bool circ){U s=0;for(U p=m;p;p&=p-1)for(U q=p&(p-1);q;q&=q-1){int d=first(q)-first(p);if(circ)d=std::min(d,64-d);U b=bit(d);if(s&b)return false;s|=b;}return true;}
bool antipode(U m){return m&std::rotl(m,32);}
U shortCut[64][64];int klass[64][64];
void init(){for(int x=0;x<64;x++)for(int y=x+1;y<64;y++){
 int d=y-x;klass[x][y]=std::min(d,64-d);
 U wrap=(~U(0)<<(64-y))&~(~U(0)<<(64-x&63));if(x==0)wrap=~U(0)<<(64-y);
 shortCut[x][y]=d<32?~wrap:wrap;
}}
U cuts(U m){U shortSeen[33],seen=0,doubleSeen=0,ok=~U(0);
 for(U p=m;p;p&=p-1){int x=first(p);for(U q=p&(p-1);q;q&=q-1){int y=first(q),d=klass[x][y];U b=bit(d);
  if(doubleSeen&b)return 0;
  if(seen&b){if(d==32)return 0;ok&=shortSeen[d]^shortCut[x][y];if(!ok)return 0;doubleSeen|=b;}
  else{seen|=b;shortSeen[d]=shortCut[x][y];}
 }}return ok;
}
std::vector<U> strict,relaxed;
void initPool(){std::set<U> a,b;for(int u=1;u<64;u+=2)for(int t=0;t<64;t++){
 a.insert(transform(getRep(0),u,t));b.insert(transform(getRep(1),u,t));
}if(a.size()!=2048||b.size()!=2048)throw std::runtime_error("orbit size");strict.assign(a.begin(),a.end());relaxed=strict;relaxed.insert(relaxed.end(),b.begin(),b.end());}
void generate(int k,bool strictOthers,int budget){
 auto const&pool=strictOthers?strict:relaxed;U seed=getRep(k);std::vector<U> p;for(U r:pool)if(!(seed&r))p.push_back(r);
 std::mt19937_64 g(0xc196938+91*k+strictOthers);std::array<U,32> need;need.fill(~U(0));std::set<U> residuals;
 int missing=2048,accepted=0,full=0;
 for(int it=0;it<budget&&missing;it++){
  Part result{};result[0]=seed;U left=~seed;
  int i=1;
  for(;i<=6;i++){
   auto n=p.size(),s=g()%n;U got=0;
   for(size_t j=0;j<n;j++){auto idx=s+j;if(idx>=n)idx-=n;U m=p[idx];if((m&left)==m){got=m;break;}}
   if(!got)break;
   result[i]=got;left^=got;
  }
  if(i<=6)continue;
  ++full;
  if(!residuals.insert(left).second)continue;
  result[7]=left;int add=0;
  for(int j=0;j<32;j++)if(need[j]){U win=need[j]&cuts(transform(left,2*j+1));need[j]^=win;add+=std::popcount(win);}
  if(add){missing-=add;++accepted;for(auto m:result)std::cout<<std::hex<<m<<' ';std::cout<<std::dec<<'\n';}
 }
 std::cerr<<"TEMPLATES "<<accepted<<" residuals "<<residuals.size()<<" full_attempts "<<full<<" missing affine maps "<<missing<<std::endl;
}
int audit(int k,bool strictOthers,const char *file){std::ifstream in(file);if(!in)return 2;U seed=getRep(k);
 std::array<U,32> need;need.fill(~U(0));int n=0;
 while(true){Part a{};if(!(in>>std::hex>>a[0]))break;
  if(a[0]!=seed)throw std::runtime_error("wrong seed");
  for(int j=1;j<8;j++)if(!(in>>std::hex>>a[j]))throw std::runtime_error("partial template");
  U seen=0;for(int j=0;j<8;j++){
   if(std::popcount(a[j])!=8||(seen&a[j]))throw std::runtime_error("invalid disjoint family");
   seen|=a[j];if(j<7&&!direct(a[j],true))throw std::runtime_error("not all-cut");
   if(j>0&&j<7&&strictOthers&&antipode(a[j]))throw std::runtime_error("not strict companion");
  }
  for(int j=0;j<32;j++){U m=transform(a[7],2*j+1);
   for(U q=need[j];q;q&=q-1){int t=first(q);if(direct(std::rotl(m,t),false))need[j]&=~bit(t);}
  }++n;
 }
 if(!in.eof())return 2;
 int left=0;for(auto m:need)left+=std::popcount(m);
 std::cout<<"AUDIT orbit "<<k<<" strict companions "<<strictOthers<<" templates "<<n<<" missing "<<left<<std::endl;return left?1:0;
}
struct Exhaust {
 bool st; int holesUsed=0,miss=2048,accepted=0;uint64_t nodes=0,limit; std::array<U,32> need; Part result{};std::set<U> residuals;
 Exhaust(U seed,bool strict,uint64_t l):st(strict),limit(l){need.fill(~U(0));result[0]=seed;}
 bool found(U left){
  if(!residuals.insert(left).second)return false;
  result[7]=left; int add=0;
  for(int j=0;j<32;j++)if(need[j]){U win=need[j]&cuts(transform(left,2*j+1));need[j]^=win;add+=std::popcount(win);}
  if(add){miss-=add;++accepted;for(auto m:result)std::cout<<std::hex<<m<<' ';std::cout<<std::dec<<std::endl;}
  return miss==0;
 }
 bool visit(U todo,U holes,int k,const std::vector<U>&p){
  if(++nodes>limit)return true;
  if(k==0)return found(todo|holes);
  if(p.size()<size_t(k))return false;
  if(k==1){for(U r:p){result[6]=r;if(found(holes|(todo^r)))return true;}return false;}
  U org=0;for(U r:p)org|=r;
  holes|=todo&~org;todo&=org;
  int hn=std::popcount(holes);if(hn>8)return false;
  int ct[64]{};for(U r:p)for(;r;r&=r-1)++ct[first(r)];
  int x=first(todo);for(U q=todo;q;q&=q-1){int y=first(q);if(ct[y]<ct[x])x=y;}
  U b=bit(x);
  for(U r:p)if(r&b){
   std::vector<U> sub;for(U q:p)if(!(r&q))sub.push_back(q);
   result[7-k]=r;if(visit(todo^r,holes,k-1,sub))return true;
  }
  if(hn<8){std::vector<U> sub;for(U r:p)if(!(r&b))sub.push_back(r);if(visit(todo^b,holes|b,k,sub))return true;}
  return false;
 }
};
void exact(int k,bool str,uint64_t bound){
 U seed=getRep(k);auto const&pool=str?strict:relaxed;std::vector<U> p;for(U r:pool)if(!(seed&r))p.push_back(r);
 std::mt19937_64 g(0x1400eac+k);std::shuffle(p.begin(),p.end(),g);Exhaust x(seed,str,bound);
 x.visit(~seed,0,6,p);
 std::cerr<<"EXACT_TEMPLATES "<<x.accepted<<" residuals "<<x.residuals.size()<<" nodes "<<x.nodes<<" budget "<<bound<<" missing affine maps "<<x.miss<<std::endl;
}
int main(int argc,char**argv){if(argc!=5)return 2;int k=atoi(argv[2]),strict=atoi(argv[3]);if(k<0||k>1||strict<0||strict>1)return 2;
 if(std::string(argv[1])=="exact"){init();initPool();exact(k,strict,std::stoull(argv[4]));return 0;}
 if(std::string(argv[1])=="generate"){init();initPool();generate(k,strict,atoi(argv[4]));return 0;}
 if(std::string(argv[1])=="audit")return audit(k,strict,argv[4]);return 2;
}
