// Windowed constructive search for the 64-point Golomb completion problem.
#define main shift_search_main
#include "shift-search.cpp"
#undef main

struct RandomWindow {
 uint8_t dd[64][64]{}; int64_t pat[64][64]{}, st[33]{};
 int seq[64]{}, mark[8]{}, limit, visits; U found;
 bool pairMode;
 std::mt19937_64 rng{0x3e4b75cf};
 explicit RandomWindow(int T){
  for(int x=0;x<64;x++)for(int y=0;y<64;y++)if(x!=y){
   int l=std::min(x,y), h=std::max(x,y),d=h-l;
   dd[x][y]=std::min(d,64-d);
   pat[x][y]=((bit(std::min(T+1,64-l))-bit(std::min(T+1,64-h)))<<1)|(d>32);
  }
 }
 bool check(U mask) const {
  int64_t p[33];std::fill(p,p+33,-1);
  for(U b=mask;b;b&=b-1){int x=first(b);for(U q=b&(b-1);q;q&=q-1){int y=first(q),d=dd[x][y];auto old=p[d],now=pat[x][y];
   if(old!=-1&&(old==-2||(old^now)!=1))return false;
   p[d]=old==-1?now:-2;
  }} return true;
 }
 bool visit(int k,int j,int n,U m,U avail){
  if(k==8){if(!pairMode||check(avail^m)){found=m;return true;}return false;}
  for(int i=j;i<=n-(8-k);i++){
   if(++visits>limit)return false;
   int x=seq[i], s=0;int64_t old[8];
   for(;s<k;s++){
    int y=mark[s],d=dd[x][y];auto before=st[d],after=pat[x][y];
    if(before!=-1&&(before==-2||(before^after)!=1))break;
    old[s]=before;st[d]=before==-1?after:-2;
   }
   bool ok=false;if(s==k){mark[k]=x;ok=visit(k+1,i+1,n,m|bit(x),avail);}
   for(;s;){--s;st[dd[x][mark[s]]]=old[s];}
   if(ok)return true;
   if(visits>limit)return false;
  }return false;
 }
 bool one(U avail,bool pair){
  int n=0;for(U b=avail;b;b&=b-1)seq[n++]=first(b);
  std::shuffle(seq,seq+n,rng);std::fill(st,st+33,-1);visits=0;pairMode=pair;
  if(pair){limit=30000;mark[0]=seq[0];return visit(1,1,n,bit(seq[0]),avail);}
  limit=3000;return visit(0,0,n,0,avail);
 }
 int64_t gs[3][33];int gsizes[3],glist[3][8];U gm[3];int remaining[24],grnodes;
 bool partition3(int i){
  if(i==24)return true;
  if(++grnodes>18000)return false;
  int x=remaining[i],order[3]={0,1,2};
  if(gsizes[order[0]]>gsizes[order[1]])std::swap(order[0],order[1]);
  if(gsizes[order[1]]>gsizes[order[2]])std::swap(order[1],order[2]);
  if(gsizes[order[0]]>gsizes[order[1]])std::swap(order[0],order[1]);
  bool empty=false;
  for(int row:order){
   int k=gsizes[row];if(k==8)continue;if(!k){if(empty)continue;empty=true;}
   int j=0;int64_t old[8];
   for(;j<k;j++){
    int y=glist[row][j],d=dd[x][y];auto before=gs[row][d],after=pat[x][y];
    if(before!=-1&&(before==-2||(before^after)!=1))break;
    old[j]=before;gs[row][d]=before==-1?after:-2;
   }
   if(j==k){
    glist[row][k]=x;++gsizes[row];gm[row]|=bit(x);
    if(partition3(i+1))return true;
    --gsizes[row];gm[row]^=bit(x);
   }
   for(;j;){--j;gs[row][dd[x][glist[row][j]]]=old[j];}
   if(grnodes>18000)return false;
  }
  return false;
 }
 bool finish3(U avail){
  int n=0;for(U b=avail;b;b&=b-1)remaining[n++]=first(b);
  if(n!=24)throw std::runtime_error("bad residual size");
  std::shuffle(remaining,remaining+n,rng);
  for(int r=0;r<3;r++){gsizes[r]=0;gm[r]=0;std::fill(gs[r],gs[r]+33,-1);}
  grnodes=0;return partition3(0);
 }
 bool solve(U seed,U *answer,int trials){
  for(int z=0;z<trials;z++){
   U avail=~seed;bool ok=true;
   for(int i=0;i<4;i++){
    if(!one(avail,false)){ok=false;break;}
    answer[i]=found;avail^=found;
   }
   if(ok&&finish3(avail)){for(int i=0;i<3;i++)answer[4+i]=gm[i];return true;}
  }return false;
 }
};
int main(int argc,char **argv){
 if(argc!=7)return 2;
 int lower=atoi(argv[1]),upper=atoi(argv[2]),W=atoi(argv[3]),trials=atoi(argv[4]),sample=atoi(argv[5]);
 if(lower<34||upper<lower||upper>63||W<1||W>16||trials<1||sample<0)return 2;
 std::vector<RandomWindow> solvers;for(int T=0;T<W;T++)solvers.emplace_back(T);
 listSeeds(upper,1,0,1);std::ofstream out(argv[6]);if(!out)return 2;
 int fail=0;
 for(int d=lower;d<=upper;d++){
  int passed=0,total=0,windows=0;
  for(U mask:seeds[d]){
   if(sample&&total>=sample)break;
   ++total;bool complete=true;
   for(int start=0;start<64-d;start+=W){
    int size=std::min(W,64-d-start);U translated=std::rotl(mask,start),res[7];
    if(solvers[size-1].solve(translated,res,trials)){
     ++windows;out<<std::hex<<mask<<std::dec<<' '<<start<<' '<<size;
     for(U b:res)out<<' '<<std::hex<<b;
     out<<std::dec<<'\n';
    }else{
     // Failed heuristic windows are retried as singletons, never reported as impossibility.
     for(int t=start;t<start+size;t++){
      if(solvers[0].solve(std::rotl(mask,t),res,trials*2)){
       ++windows;out<<std::hex<<mask<<std::dec<<' '<<t<<" 1";
       for(U b:res)out<<' '<<std::hex<<b;
       out<<std::dec<<'\n';
      }else{complete=false;++fail;std::cerr<<"MISS "<<d<<' '<<std::hex<<mask<<std::dec<<' '<<t<<'\n';}
     }
    }
   }
   passed+=complete;
  }
  out.flush();std::cerr<<"SPAN "<<d<<" "<<passed<<'/'<<total<<" windows "<<windows<<std::endl;
 }
 std::cerr<<"SEARCH_END uncovered "<<fail<<std::endl;
 return fail||!out;
}
