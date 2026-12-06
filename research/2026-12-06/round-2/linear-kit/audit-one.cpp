// Independent verifier: all subsets, direct pair differences, no search code included.
#include <array>
#include <bit>
#include <cstdint>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <sstream>
#include <stdexcept>
#include <string>
#include <unordered_map>
using U=uint64_t;
U mark(int x){return U(1)<<x;}
int height(U m){return 63-std::countl_zero(m);}
using Row=std::array<int,8>;
Row decode(U m){Row r{};int n=0;if(std::popcount(m)!=8)throw std::runtime_error("not eight marks");for(int i=0;i<64;i++)if(m&mark(i))r[n++]=i;return r;}
bool ruler(const Row& r){U used=0;for(int i=1;i<8;i++)for(int j=0;j<i;j++){
 int d=r[i]-r[j];U b=mark(d);if(used&b)return false;used|=b;
}return true;}
U mirror(const Row&r){U b=0;for(int x:r)b|=mark(r[7]-x);return b;}
std::unordered_map<U,U> proof;
int min_d=37;
U chooseCount=0, validCount[64]{}, covered[64]{}, placements[64]{}, missing[64]{};
Row r{};
void all(int k,int first,int max,U mask){
 if(k==8){
  ++chooseCount;if(!ruler(r))return;
  int d=r[7];++validCount[d];placements[d]+=64-d;
  U reflection=mirror(r), key=mask<reflection?mask:reflection;
  U need=mark(64-d)-1,got=0;
  auto it=proof.find(key);if(it!=proof.end())got=it->second;
  if(got==need){++covered[d];}else{missing[d]+=std::popcount(need&~got);}
  return;
 }
 for(int x=(k==7&&first<min_d?min_d:first);x<=max-(7-k);x++){r[k]=x;all(k+1,x+1,max,mask|mark(x));}
}
int main(int argc,char**argv){try{
 if(argc<4)return 2;
 min_d=atoi(argv[1]);int top=atoi(argv[2]);if(min_d<37||top<min_d||top>63)return 2;
 uint64_t lines=0,witnesses=0;
 for(int file=3;file<argc;file++){
  std::ifstream in(argv[file]);if(!in)throw std::runtime_error("cannot open certificates");
  std::string line;
  while(std::getline(in,line)){
   if(in.eof())throw std::runtime_error("unterminated certificate line; copy completed output first");
   ++lines;std::istringstream s(line);U key;int start,len;std::array<U,8>b{};
   if(!(s>>std::hex>>key>>std::dec>>start>>len)||!(key&1))throw std::runtime_error("invalid certificate heading");
   Row seed=decode(key);int d=seed[7];
   if(d<min_d||d>top||!ruler(seed)||key>mirror(seed)||start<0||len<1||start>=64-d||len>64-d-start)throw std::runtime_error("invalid seed/window");
   b[0]=key<<start;
   for(int i=1;i<8;i++)if(!(s>>std::hex>>b[i]))throw std::runtime_error("missing witness row");
   std::string extra;if(s>>extra)throw std::runtime_error("extra certificate content");
   U seen=0;for(U row:b){if(std::popcount(row)!=8||(seen&row))throw std::runtime_error("not a partition");seen|=row;}
   if(seen!=~U(0))throw std::runtime_error("missing board points");
   for(U row:b)for(int t=0;t<len;t++)if(!ruler(decode(std::rotl(row,t))))throw std::runtime_error("repeated distance in rotated partition");
   proof[key]|=(mark(len)-1)<<start;witnesses+=len;
  }
  if(!in.eof())throw std::runtime_error("certificate I/O error");
 }
 all(1,1,top,1);
 uint64_t shapes=0,placed=0,holes=0;int complete=min_d-1;
 for(int d=min_d;d<=top;d++){
  shapes+=validCount[d];placed+=placements[d];holes+=missing[d];
  if(d==complete+1&&!missing[d])complete=d;
  std::cout<<d<<" shapes "<<validCount[d]<<" placements "<<placements[d]<<" uncovered "<<missing[d]<<" complete-shapes "<<covered[d]<<'\n';
 }
 std::cout<<"unpruned "<<chooseCount<<" input shapes "<<shapes<<" placements "<<placed<<" certificate lines "<<lines<<" window placements "<<witnesses<<" missing "<<holes<<" contiguous_through "<<complete<<'\n';
 if(!holes)std::cout<<"FULL_WINDOW_AUDIT_OK\n";
 return holes?1:0;
}catch(const std::exception&e){std::cerr<<e.what()<<'\n';return 2;}}
