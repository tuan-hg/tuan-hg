// Desk setup at night, fixed camera. Metres; desk top is y=0, window at +z. Light channels: cool, warm, green, violet.
#version 330
const float ASPECT=3.963855; // 329 x 83 dots
uniform vec2 res; uniform float u; out vec4 o; const float TAU=6.2831853;
float h1(float n){return fract(sin(n*127.1)*43758.5453);}
float h2(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float box(vec3 p,vec3 b,float r){vec3 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-r;}
float cap(vec3 p,vec3 a,vec3 b,float r){vec3 pa=p-a,ba=b-a;return length(pa-ba*clamp(dot(pa,ba)/dot(ba,ba),0.,1.))-r;}
float smin(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
uniform float fov; uniform vec3 ro_; uniform float pitch;
const float WZ=1.35;
const vec3 ML=vec3(-.3656,.34573,.16), MR=vec3(.2841,.34573,.16); const vec2 MH=vec2(.30573,.17675);
const vec3 PC=vec3(1.070,.255,.06), PH=vec3(.235,.240,.115);
const vec3 RK=vec3(-1.165,.150,.10), RH=vec3(.135,.145,.11);
const vec3 LV=vec3(1.402,.0,-.02), SG=vec3(-.0432,.09037,-.02); const vec2 SGH=vec2(.2308,.03995);
float n1(float x){float i=floor(x),f=x-i;f=f*f*(3.-2.*f);return mix(h1(i),h1(i+1.),f);}
float sign_(float x){return x<0.?-1.:1.;}
vec4 rgb(float h){float k=.5+.5*sin(TAU*h);return vec4(1.-.80*k,0.,.10*(1.-k),1.05*k);}
mat2 R2(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
// ---- City
vec4 stars(float a,float e){vec2 g=vec2(a,e)*85.,i=floor(g),f=fract(g)-.5;float h=h2(i);if(h<.94)return vec4(0.);float b=pow(h2(i+11.),3.);return vec4((.10+.9*b)*(.6+.4*sin(TAU*(u*(2.+floor(h2(i+5.)*4.))+h2(i+9.))))*exp(-dot(f,f)*20.),0.,0.,0.);}
vec4 tower(vec4 c,float a,float e,float ca,float w,float h,float s,float tone){ // one building with setbacks and a window grid
  float x=(a-ca)/w;float top=h*(abs(x)<.30?1.:abs(x)<.42?.90+.04*h1(s):.74+.12*h1(s+1.));
  if(abs(x)<.5&&e<top){float edge=.55+.75*smoothstep(-.5,.5,x);c=vec4(tone*edge,tone*.10,0.,0.);
    vec2 cell=vec2(.0118,.0135);vec2 q=vec2(a-ca+w*.5,e)/cell,i=floor(q),g=fract(q);float on=h2(i+s*17.);float ff=fract(u+on*13.);float flick=h2(i+s*5.)>.76?.06+.94*smoothstep(0.,.03,ff)*smoothstep(.62,.58,ff):1.;
    if(on>.46&&g.x>.20&&g.x<.80&&g.y>.22&&g.y<.78&&e<top-.006)c+=(h1(on*91.)>.25?vec4(.06,.62,0.,0.):vec4(.52,.06,0.,0.))*(.18+.62*h1(on*37.))*flick;}
  if(h>.150&&abs(a-ca)<.0022&&e>=h&&e<h+.030)c=vec4(.16,.02,0.,0.);
  if(h>.150&&length(vec2(a-ca,e-h-.032))<.0055)c+=vec4(.2,1.2,0.,0.)*pow(.5+.5*sin(TAU*(u*6.+h1(s))),4.);
  return c;}
float bridgeY(float x){return .030+.082*pow(abs(x)/.29,2.);}
vec4 city(float a,float e){
  float gl=.35+.65*exp(-pow((a-.12)*1.3,2.));vec4 c=vec4(.012+.045*exp(-e*12.)+.155*gl*exp(-e*9.5),.09*gl*gl*exp(-e*11.),0.,.050*gl*exp(-e*8.));c+=stars(a,e);
  float md=length(vec2(a+.462,e-.1235));c.x+=1.35*smoothstep(.0395,.0355,md)*(.84+.16*sin(a*110.)*sin(e*90.))+.13*exp(-max(md-.036,0.)*24.);
  float cl=smoothstep(.45,.9,n1(a*7.+.9*sin(TAU*u)+3.)*.6+n1(a*17.+1.2*cos(TAU*u)+e*40.)*.4)*exp(-pow((e-.128)*34.,2.));c.x=mix(c.x,.10+.10*exp(-md*14.),.80*cl);
  float px=-.95+1.9*u;vec2 pl=vec2(a-px,e-.1695);c+=vec4(.7,.1,0.,0.)*exp(-dot(pl,pl)*70000.)+vec4(.1,1.4,0.,0.)*exp(-dot(pl+vec2(.008,0.),pl+vec2(.008,0.))*70000.)*step(.6,fract(u*16.));
  for(int L=0;L<3;L++){float l=float(L),w=.072-.010*l,sh=l*.37;float k=floor(a/w+sh),hh=h1(k+l*41.);float ca=(k+.5-sh)*w;float dense=exp(-pow((ca-.10)*1.25,2.));
    float h=(.040+.050*hh)+(.150-.025*l)*dense*pow(h1(k*1.7+l*13.),.85);if(ca<-.20)h*=.50;c=tower(c,a,e,ca,w*(.70+.28*h1(k+7.)),h*(1.-.20*l),k+l*57.,.030-.010*l);}
  c=tower(c,a,e,.150,.060,.156,301.,.020);c=tower(c,a,e,-.150,.044,.139,304.,.018);c=tower(c,a,e,.030,.040,.146,305.,.016);c=tower(c,a,e,-.205,.036,.124,306.,.015);c=tower(c,a,e,-.066,.050,.152,302.,.018);c=tower(c,a,e,.318,.052,.146,303.,.018);
  float fd=smoothstep(-.16,-.24,a);if(fd>0.){float x=mod(a+1.150,.58)-.29,cb=bridgeY(x);
    if(abs(e-.030)<.0042)c=mix(c,vec4(.13,.03,0.,0.),fd);if(abs(e-cb)<.0030)c+=vec4(.30,.10,0.,0.)*fd;if(e>.03&&e<cb&&abs(fract(a*52.)-.5)<.11)c+=vec4(.06,.01,0.,0.)*fd;
    if(abs(abs(x)-.29)<.0065&&e<.122)c=mix(c,vec4(.24,.06,0.,0.),fd);if(abs(abs(x)-.29)<.009&&abs(e-.122)<.005)c+=vec4(.1,1.1,0.,0.)*(.55+.45*sin(TAU*u*6.));
    float f1=fract(a*17.-u*7.),f2=fract(a*13.+u*6.+.3);if(abs(e-.0395)<.0026)c+=vec4(.95,.40,0.,0.)*exp(-pow((f1-.5)*8.,2.))*fd;if(abs(e-.0345)<.0026)c+=vec4(0.,.85,0.,0.)*exp(-pow((f2-.5)*8.,2.))*fd;}
  float rw=smoothstep(-.262,-.250,a)*smoothstep(.350,.338,a);if(rw>0.){if(abs(e-.1300)<.0024)c=mix(c,vec4(.085,.03,0.,0.),rw);if(e<.128&&abs(fract(a*18.)-.5)<.05)c=mix(c,vec4(.10,.03,0.,0.),rw);
    float i1=floor(a*30.-u*9.),i2=floor(a*26.+u*7.),g1=fract(a*30.-u*9.)-.5,g2=fract(a*26.+u*7.)-.5;if(abs(e-.1345)<.0024){c+=rw*(vec4(1.05,.35,0.,0.)*exp(-g1*g1*90.)*step(.45,h1(mod(i1,9.)))+vec4(0.,.95,0.,0.)*exp(-g2*g2*90.)*step(.50,h1(mod(i2,7.)+20.)));}}
  vec2 lf=vec2(a-.2255,e-.060-.090*(.5-.5*cos(TAU*u*2.)));c+=vec4(.55,.75,0.,0.)*step(abs(lf.x),.0026)*step(abs(lf.y),.0036);
  vec2 nb=abs(vec2(a-.264,e-.090));if(nb.x<.0125&&nb.y<.0062)c=mix(vec4(.75,0.,0.,.10),vec4(.12,0.,0.,.95),.5+.5*sin(TAU*u*2.+a*90.))*(.55+.45*sin(TAU*u*4.));
  float su=(u-.17)/.045;if(su>0.&&su<1.){vec2 sd=normalize(vec2(1.,-.24)),sp=vec2(a+.335-.17*su,e-.1715+.0408*su);float al=dot(sp,sd),pe=dot(sp,vec2(-sd.y,sd.x));if(al<0.)c.x+=1.4*exp(al*34.)*exp(-pe*pe*160000.)*sin(3.1416*su);}
  return c;}
vec4 view(vec3 rd){float a=rd.x/rd.z,e=rd.y/rd.z+.052;if(e>=0.)return city(a,e);
  float d=-e,z=.06/(d+.006);float w=sin(z*7.+a*26.+TAU*u*4.)*.5+sin(z*13.-a*41.-TAU*u*5.)*.3+sin(z*3.3+a*9.+TAU*u*3.)*.4;vec4 s=vec4(0.);
  for(int i=0;i<8;i++){float k=(float(i)-3.5)*.25;s+=city(a+w*(.003+.018*d)+k*.012*d,max(d*(1.05+.35*w)+k*(.016+.45*d),.001));}
  s*=.125*(.62-.6*d);s.x+=.010+.030*max(w,0.)*exp(-d*4.);s*=.86+.24*w;
  float fx=a+.95-.62*u*1.9-.0;fx=a-(-.80+1.6*fract(u+.35));vec2 b=vec2(fx,e+.030);if(abs(b.x)<.050&&b.y>-.006&&b.y<.004)s=vec4(.05,.01,0.,0.);if(abs(b.x+.004)<.034&&b.y>=.004&&b.y<.016)s=fract(b.x*95.)>.4?vec4(.1,.9,0.,0.):vec4(.05,.02,0.,0.);if(length(b-vec2(-.012,.022))<.004)s=vec4(.6,.2,0.,0.);
  return s;}
// ---- Geometry
vec2 U(vec2 a,float d,float m){return d<a.x?vec2(d,m):a;}
vec3 mon(vec3 p,vec3 c,float a){p-=c;p.xz=R2(a)*p.xz;return p;}
const float CS=1.22;
vec3 catHead(vec3 p){p=(p-vec3(RK.x+.010,.293,.085))/CS;vec3 h=p-vec3(0.,.203,-.026);float tn=.30*(smoothstep(.10,.15,u)-smoothstep(.34,.40,u))-.22*(smoothstep(.72,.77,u)-smoothstep(.90,.95,u));h.xz=R2(tn)*h.xz;return h;}
const vec3 PL=vec3(-.600,0.,.02),PR=vec3(.548,0.,.02);
float potd(vec3 q){return max(min(max(length(q.xz)-(.027+.20*q.y),abs(q.y-.026)-.026),max(length(q.xz)-.0415,abs(q.y-.052)-.0055)),-max(length(q.xz)-.033,.050-q.y))*.9;}
float blade(vec3 q,vec3 a,vec3 b,float r0,float r1){vec3 pa=q-a,ba=b-a;float k=clamp(dot(pa,ba)/dot(ba,ba),0.,1.);return length((pa-ba*k)*vec3(1.,1.,1.5))-mix(r0,r1,k);}
float leafyd(vec3 q){float d=9.;for(int i=0;i<7;i++){float f=float(i)-3.,th=f*.47+.035*sin(TAU*u*2.+f*.9),s_=sin(th),c_=cos(th),L=1.-.10*mod(float(i),2.);vec3 z=vec3(0.,0.,-.010*mod(float(i),2.)); // arching leaves
    vec3 a=vec3(s_*.008,.050,0.),m=vec3(s_*.050,.055+c_*.058,0.)*vec3(L,1.,1.)+z,t=m+vec3(s_*.034,c_*.046-.040*s_*s_,-.004)*L;d=min(d,min(blade(q,a,m,.0035,.0100),blade(q,m,t,.0100,.0015)));}return d*.75;}
float snaked(vec3 q){float d=9.;for(int i=0;i<5;i++){float f=float(i)-2.,h=.162-.017*abs(f)-.016*mod(float(i),2.);vec3 a=vec3(f*.0100,.046,0.),b=vec3(f*.0235+.0030*sin(TAU*u*2.+f*.7),h,-.006*mod(float(i),2.)),m=mix(a,b,.45);d=min(d,min(blade(q,a,m,.0060,.0088),blade(q,m,b,.0088,.0012)));}return d*.75;} // upright blades
float catd(vec3 p0){vec3 h=catHead(p0),p=(p0-vec3(RK.x+.010,.293,.085))/CS;float br=1.+.020*sin(TAU*u*4.);
  float d=(length((p-vec3(0.,.050,.012))/vec3(.074*br,.056,.066))-1.)*.056;d=smin(d,(length((p-vec3(0.,.108,-.004))/vec3(.046*br,.078,.046))-1.)*.046,.035);
  vec3 q=vec3(abs(p.x),p.yz);d=smin(d,cap(q,vec3(.020,.105,-.030),vec3(.021,.010,-.050),.0135),.014);d=smin(d,(length((q-vec3(.021,.008,-.056))/vec3(.016,.010,.018))-1.)*.010,.008);
  float hd=(length(h/vec3(.050,.040,.040))-1.)*.040;hd=smin(hd,(length((h-vec3(0.,-.012,-.026))/vec3(.026,.018,.020))-1.)*.018,.015);
  float tw=.012*(exp(-pow((u-.52)*70.,2.))+exp(-pow((u-.56)*70.,2.)));vec3 e=vec3(abs(h.x)-.031-step(0.,h.x)*tw,h.y-.030,h.z);float ear=max(max(abs(e.x)*.86+e.y*.50-.0165,abs(e.z)-.010),-e.y-.012);hd=smin(hd,ear*.9,.006);d=smin(d,hd,.018);
  float w=.030*sin(TAU*u*2.),w2=.040*sin(TAU*u*2.-.9);vec3 a0=vec3(.060,.020,-.020),a1=vec3(.092,.000,-.092),a2=vec3(.094+w*.5,-.070,-.100),a3=vec3(.080+w,-.118,-.100),a4=vec3(.052+w2,-.128,-.100);
  d=smin(d,cap(p,a0,a1,.0125),.02);d=smin(d,cap(p,a1,a2,.0115),.010);d=smin(d,cap(p,a2,a3,.0110),.010);d=smin(d,cap(p,a3,a4,.0105),.010);return d*CS*.85;}
const float KBW=.240;const vec3 KB=vec3(-.045,.0215,-.255),MS=vec3(.300,.006,-.245),MAT=vec3(.045,.0015,-.140),MATH=vec3(.455,.0015,.270);
vec3 keyboard(vec3 p){p-=KB;p.yz=R2(-.260)*p.yz;return p;}
float kbTaper(float z){return 1.-.085*smoothstep(-.088,.088,z);}
vec2 map(vec3 p){
  vec2 r=vec2(box(p-vec3(0.,-.022,.0),vec3(1.95,.022,.47),.006),1.);float d;vec3 q;
  // monitors on arms
  q=mon(p,ML,0.);r=U(r,box(q,vec3(MH+.0085,.012),.004),2.);q=mon(p,MR,0.);r=U(r,box(q,vec3(MH+.0085,.012),.004),3.);
  d=min(cap(p,vec3(-.04,.0,.33),vec3(-.04,.36,.33),.016),min(cap(p,vec3(-.04,.35,.33),vec3(-.36,.35,.20),.014),cap(p,vec3(-.04,.35,.33),vec3(.28,.35,.20),.014)));d=min(d,box(p-vec3(-.04,.008,.33),vec3(.08,.008,.06),.004));r=U(r,d,4.);
  // speakers
  q=vec3(abs(p.x+.055)-.757,p.y-.150,p.z-.06);d=box(q,vec3(.076,.132,.085),.028);
  d=max(d,-(length((q-vec3(0.,-.036,-.090))/vec3(1.,1.,.50))-.057));d=max(d,-(length((q-vec3(0.,.074,-.088))/vec3(1.,1.,.45))-.031));
  d=min(d,(length((q-vec3(0.,-.036,-.064))/vec3(1.,1.,.6))-.020)*.8);d=min(d,(length((q-vec3(0.,.074,-.074))/vec3(1.,1.,.8))-.011)*.8);r=U(r,d,5.);
  r=U(r,box(q-vec3(0.,-.143,.0),vec3(.062,.006,.066),.004),6.);
  // PC case: open box holding a real parts layout; front of the case is -x (glass is drawn separately)
  q=p-PC;d=box(q,PH,.008);if(d<r.x+.02){d=max(d,-box(q-vec3(0.,.005,-.017),PH-vec3(.014,.020,.000),.004));r=U(r,d,20.);
    r=U(r,box(q-vec3(0.,-.192,.0),vec3(.215,.034,.085),.004),25.);                                    // power supply cover
    r=U(r,box(q-vec3(.030,.030,.092),vec3(.150,.150,.006),.002),19.);                                 // motherboard
    d=box(q-vec3(.143,.095,.066),vec3(.022,.060,.024),.004);d=min(d,box(q-vec3(.062,.156,.070),vec3(.052,.012,.018),.003));r=U(r,d,28.); // board heatsinks
    r=U(r,box(q-vec3(.045,.000,.078),vec3(.080,.0095,.010),.003),28.);                                // drive heatsink
    r=U(r,max(length(q.xy-vec2(.068,.082))-.038,abs(q.z-.045)-.032),22.);                             // pump on the processor
    vec3 m=q-vec3(-.050,.080,.055);float si=clamp(floor(m.x/.0188+2.),0.,3.);m.x-=(si-1.5)*.0188;r=U(r,box(m,vec3(.0046,.060,.024),.002),23.); // memory
    r=U(r,box(q-vec3(0.,.207,-.005),vec3(.198,.011,.068),.002),26.);                                  // radiator
    d=q.x+.132;d=abs(d-clamp(floor(d/.132+.5),0.,2.)*.132);r=U(r,box(vec3(d,q.y-.184,q.z+.005),vec3(.0635,.0105,.062),.003),27.); // its fans
    d=abs(q.y-clamp(floor(q.y/.128+.5),-1.,1.)*.128-.012);r=U(r,box(vec3(q.x+.200,d,q.z+.005),vec3(.0115,.0615,.062),.003),27.);  // front fans, side on
    r=U(r,box(q-vec3(.004,-.082,-.030),vec3(.186,.058,.022),.008),21.);                               // graphics card, upright
    d=min(cap(q,vec3(.082,.108,.005),vec3(.098,.140,-.018),.0078),cap(q,vec3(.098,.140,-.018),vec3(.150,.176,-.020),.0078));
    d=min(d,min(cap(q,vec3(.056,.112,.005),vec3(.060,.146,-.018),.0078),cap(q,vec3(.060,.146,-.018),vec3(.100,.178,-.020),.0078)));r=U(r,d,24.); // coolant tubes
    float cy=clamp((q.y-.002)/.080,0.,1.);vec3 cb=q-vec3(-.128+.016*sin(3.14*cy),q.y,.070-.030*sin(3.14*cy));r=U(r,max(box(cb,vec3(.0165,.2,.006),.002),abs(q.y-.042)-.044)*.8,29.); // board power cable
    cy=clamp((q.x-.120)/.055,0.,1.);cb=q-vec3(q.x,-.018-.050*cy*cy,-.020);r=U(r,max(box(cb,vec3(.2,.0125,.007),.002),abs(q.x-.146)-.028)*.7,29.);}  // card power cable
  d=box(vec3(abs(q.x)-.18,q.y+.247,q.z),vec3(.030,.008,.09),.003);r=U(r,d,4.);
  // rack, cat
  r=U(r,box(p-RK,RH,.006),30.);d=length(p-RK-vec3(.03,.20,-.04))-.30;r=d>.08?U(r,d,31.):U(r,catd(p),31.);
  // sign, keyboard, mouse, mug
  r=U(r,box(p-SG,vec3(SGH+.008,.014),.004),40.);q=keyboard(p);r=U(r,box(vec3(q.x/kbTaper(q.z),q.yz),vec3(KBW,.0085,.088),.004)*.88,41.);q=p-MS;d=(length(q/vec3(.040-.006*smoothstep(-.02,.05,q.z),.034,.066))-1.)*.030;d=max(d,-q.y-.004);r=U(r,d,42.);
  r=U(r,box(p-MAT,MATH,.001),46.);                               // desk mat
  r=U(r,box(vec3(abs(p.x-SG.x)-.17,p.y-.026,p.z+.02),vec3(.006,.026,.008),.002),4.);                    // sign legs
  q=p-vec3(.405,.0,-.09);d=max(length(q.xz)-.040,abs(q.y-.048)-.048);d=max(d,-max(length(q.xz)-.034,.012-q.y));d=min(d,length(vec2(length(q.xy-vec2(.047,.048))-.025,q.z))-.007);r=U(r,d,43.);
  // lava lamp
  q=p-LV;d=max(length(q.xz)-(.050-.10*max(q.y,0.)*.0-.022*smoothstep(.0,.09,q.y)),abs(q.y-.045)-.045);d=min(d,max(length(q.xz)-.026+.05*(q.y-.32),abs(q.y-.335)-.022));r=U(r,d,44.);
  r=U(r,max(length(q.xz)-(.052-.10*abs(q.y-.165)*1.25+.0),abs(q.y-.205)-.112)*.9,45.);
  q=p-PL;d=length(q-vec3(0.,.085,0.))-.125;if(d<r.x){if(d>.03)r=U(r,d,33.);else{r=U(r,potd(q),32.);r=U(r,leafyd(q),33.);}}
  q=p-PR;d=length(q-vec3(0.,.085,0.))-.125;if(d<r.x){if(d>.03)r=U(r,d,33.);else{r=U(r,potd(q),32.);r=U(r,snaked(q),33.);}}
  // window
  q=p-vec3(0.,0.,WZ);d=min(box(q-vec3(0.,-.50,0.),vec3(5.,.36,.05),.01),box(vec3(mod(q.x+.86,1.9)-.95,q.y-1.,q.z),vec3(.018,1.2,.030),.006));r=U(r,d,12.);
  r=U(r,p.y+.76,17.);return r;}
vec3 nrm(vec3 p){vec2 e=vec2(.0008,0.);return normalize(vec3(map(p+e.xyy).x-map(p-e.xyy).x,map(p+e.yxy).x-map(p-e.yxy).x,map(p+e.yyx).x-map(p-e.yyx).x));}
// ---- Screens and lit surfaces
// Both screens use units of half the screen height.
vec4 backdrop(vec2 s,float side){ // soft light that flows across both monitors as one picture
  float X=s.x*.29+side;float w=.16*sin(X*3.1+TAU*u)+.09*sin(X*6.3-TAU*u+1.)-.62;float w2=.14*sin(X*2.3-TAU*u+2.)+.08*sin(X*5.1+TAU*u*2.)-.74;
  vec4 c=vec4(.020,0.,0.,.004);c+=vec4(.060,0.,0.,.062)*smoothstep(.34,-.02,abs(s.y-w+.12));c+=vec4(.105,0.,.015,.0)*smoothstep(.26,-.02,abs(s.y-w2+.10));
  vec2 k=floor(s*18.5),h=vec2(h2(k),h2(k+31.));if(h.x>.982)c+=vec4(.26,0.,0.,.06)*(.5+.5*sin(TAU*(u*(1.+floor(h.y*3.))+h.y)));return c;}
// Workshop: three times a loop, a block of code assembles a cell (left) that lands in a memory map (right).
float wt(){return fract(u+.187);}
float inout_(float x){x=clamp(x,0.,1.);return x*x*(3.-2.*x);}
vec4 codeTok(int r,int x){ // abstract code: indented coloured blocks, nothing to read
  int inds[6]=int[6](0,1,1,0,1,2);int ind=inds[r%6];int X=5+ind*4;float h0=float(r)*7.+5.;for(int i=0;i<5;i++){int w=2+int(h1(h0+float(i)*1.7)*6.5);if(X+w>36)break;if(x>=X&&x<X+w){float t=h1(h0+float(i)*2.9+1.);
    if(i==0&&ind==0)return vec4(.20,0.,0.,.62);return t>.80?vec4(.08,0.,.55,0.):t>.60?vec4(.08,.62,0.,0.):t>.42?vec4(.22,0.,0.,.03):vec4(.55,0.,0.,.01);}X+=w+1;}return vec4(0.);}
float shard(vec3 q,float f){ // eight corner pieces closing around a core
  vec3 g3=vec3(sign_(q.x),sign_(q.y),sign_(q.z));float h=h1(dot(g3,vec3(1.,2.,4.))+9.);float ex=.40*(1.-inout_((f-.05-.26*h)/.30));float z=inout_((f-.05*h)/.16);if(z<.03)return 9.;return box(abs(q)-(.178+ex),vec3(.146*z),.022*z);}
vec4 screenL(vec2 p){
  vec2 s=vec2(p.x*MH.x/MH.y,p.y);ivec2 k=ivec2(floor((p.x*.5+.5)*64.),floor((.5-p.y*.5)*37.));vec4 c=backdrop(s,-.5)*.55;float v=wt()*3.,f=fract(v);int B_=int(floor(v));
  float sc=inout_((f-.74)/.24);int row=k.y-4+9*B_+int(floor(9.*sc+.001)),L=row/3,m=row%3,r=L%9,j=L-(3*B_+7);float wr=clamp((f-.04)/.58,0.,1.)*3.;
  if(k.x<39&&k.y>=4&&k.y<34){bool live=j>=0&&j<3;if(live&&k.x>=1)c+=vec4(.040,0.,0.,.012);
    if(m<2){vec4 t=codeTok(r,k.x);if(j<0)c+=t*(k.y<7?.35:.72);else if(live){int pr=5+int(floor(clamp(wr-float(j),0.,1.)*31.));if(k.x<pr)c+=t*1.25;else if(k.x==pr&&j==int(floor(wr))&&wr<3.)c=vec4(1.1,.15,0.,0.);}
      if(k.x==2)c+=live&&float(j)<wr?vec4(.03,.55,0.,0.):vec4(.10,0.,0.,0.);}}
  if(k.x>=41&&k.x<=62&&k.y>=6&&k.y<=30){int ex=min(k.x-41,62-k.x),ey=min(k.y-6,30-k.y);if((ex==0&&ey<4)||(ey==0&&ex<4))c+=vec4(.30,0.,0.,.03);} // corner marks
  float go=inout_((f-.68)/.20);vec3 o3=vec3((s-vec2(.98+go*2.1,.0))*.98,-1.8),d3=vec3(0.,0.,1.);float ya=.62+TAU*u*2.;o3.yz=R2(-.50)*o3.yz;d3.yz=R2(-.50)*d3.yz;o3.xz=R2(ya)*o3.xz;d3.xz=R2(ya)*d3.xz;
  float t=.4,mc=9.;bool hit=false;for(int i=0;i<60;i++){vec3 q=o3+d3*t;mc=min(mc,length(q));float D=shard(q,f);if(k.x<40&&go<.01)break;if(D<.004){vec2 e=vec2(.006,0.);vec3 n=normalize(vec3(shard(q+e.xyy,f)-shard(q-e.xyy,f),shard(q+e.yxy,f)-shard(q-e.yxy,f),shard(q+e.yyx,f)-shard(q-e.yyx,f)));
      vec3 V=-d3;float up=max(n.y,0.),nz=max(dot(n,V),0.);c=vec4(.055,0.,0.,.03)+vec4(.42,0.,.02,.05)*up+vec4(.16,0.,0.,.26)*nz*(1.-up)+vec4(.55,0.,0.,.10)*pow(1.-nz,3.);c+=vec4(.02,.60,0.,0.)*exp(-length(q)*4.2);hit=true;break;}t+=max(D*.55,.006);if(t>3.4)break;}
  float ap=inout_(f/.08);c+=vec4(.10,1.0,0.,0.)*exp(-mc*mc*60.)*(hit?.0:1.)*ap;c+=vec4(.03,.20,0.,0.)*exp(-mc*4.)*ap*(1.-.6*go);return c;}
// ---- Memory map: a 3D cloud of coloured memories; an arriving cell links to its nearest ones
const int NP_=30,NE_=40;const vec3 MP[30]=vec3[30](vec3(-0.661,0.531,0.233),vec3(-0.538,0.294,0.044),vec3(-0.925,0.399,-0.050),vec3(-0.799,0.053,0.056),vec3(-0.432,0.604,-0.079),vec3(-0.538,0.086,0.385),vec3(-0.565,-0.376,0.066),vec3(-0.208,-0.400,-0.376),vec3(-0.872,-0.596,-0.158),vec3(-0.602,-0.575,-0.343),vec3(-0.283,-0.586,0.220),vec3(-0.801,-0.352,-0.463),vec3(0.073,0.323,0.168),vec3(0.429,0.537,-0.195),vec3(-0.191,0.626,0.118),vec3(0.082,0.037,0.057),vec3(0.164,0.647,-0.001),vec3(-0.207,0.401,-0.206),vec3(0.076,-0.731,0.080),vec3(0.330,-0.432,-0.029),vec3(0.012,-0.246,0.265),vec3(0.315,-0.196,0.420),vec3(0.320,-0.670,0.273),vec3(0.587,-0.272,0.117),vec3(0.467,0.082,-0.206),vec3(0.904,0.298,-0.176),vec3(0.902,-0.069,0.117),vec3(0.800,-0.349,-0.294),vec3(0.690,0.312,-0.480),vec3(0.679,0.042,0.318));const int MK[30]=int[30](0,0,0,0,0,0,2,2,2,2,2,2,1,1,1,1,1,1,3,3,3,3,3,3,2,2,2,2,2,2);const int ME[80]=int[80](0,1,0,2,0,4,1,3,1,4,1,5,2,3,3,5,4,14,4,17,6,7,6,8,6,10,7,9,8,9,8,11,9,11,10,18,12,15,12,16,13,16,13,24,13,28,14,16,14,17,15,20,18,19,18,22,19,22,19,23,20,21,21,23,23,26,23,27,23,29,24,28,25,26,25,28,26,27,26,29);
const vec3 MQ[3]=vec3[3](vec3(-0.460,0.020,-0.300),vec3(0.180,0.020,-0.360),vec3(0.520,-0.240,-0.260));const int MN[15]=int[15](1,17,3,7,11,24,15,17,7,19,27,24,19,23,26); // three landing spots and their five nearest memories
vec4 mtag(int i){return i==0?vec4(.03,.80,0.,0.):i==1?vec4(.80,0.,0.,0.):i==2?vec4(.16,0.,0.,.78):vec4(.06,0.,.72,0.);}
vec3 mproj(vec3 p,mat2 Ry,mat2 Rx){p.xz=p.xz*Ry;p.yz=p.yz*Rx;float w=2.7/(2.7+p.z);return vec3(p.xy*w*.98+vec2(-.62,.02),w);}          // screen x, y and nearness
vec2 seg(vec2 s,vec2 a,vec2 b){vec2 d=b-a;float h=clamp(dot(s-a,d)/max(dot(d,d),1e-5),0.,1.);return vec2(length(s-a-d*h),h);}
float mage(int m){return fract(wt()-(float(m)+.985)/3.)*3.;}                                                             // steps since landing, 0..3
vec4 card(vec2 q,vec2 z){ // a glass card: faint fill, lit corners
  if(q.x<0.||q.y<0.||q.x>z.x||q.y>z.y)return vec4(0.);vec2 e=min(q,z-q);vec4 c=vec4(.026,0.,0.,.012);if(min(e.x,e.y)<1.&&e.x<3.&&e.y<3.)c+=vec4(.26,0.,0.,.04);return c;}
vec4 panel(vec2 k,float f,int last,int next){ // floating telemetry, driven by the graph and the assembly
  float dx=floor(.5+.9*sin(TAU*u));vec4 c=vec4(0.); // cards hover in whole dots, so thin details stay crisp
  vec2 q=k-vec2(43.+dx,3.+floor(.5+.8*sin(TAU*u))),z=vec2(19.,10.);c+=card(q,z);if(q.x>1.5&&q.x<z.x-1.5&&q.y>1.&&q.y<z.y-1.){float y=z.y-1.5-q.y;float sp=exp(-pow((q.x-(18.-f*34.))*.55,2.));                                  // signal, with a spike per landing
    float h=2.3+1.0*sin(q.x*.62+TAU*u*5.)+.55*sin(q.x*1.15+TAU*u*8.+1.)+4.6*sp;h=clamp(h,.6,7.4);if(y<h)c+=mix(vec4(.10,0.,0.,.03),vec4(.05,.20,0.,0.),sp)*(.4+.6*y/h);c+=mix(vec4(.72,0.,0.,.05),vec4(.12,.90,0.,0.),sp)*smoothstep(.95,.35,abs(y-h));}
  q=k-vec2(43.+dx,15.+floor(.5+.8*sin(TAU*u+1.6)));z=vec2(19.,10.);c+=card(q,z);float gr=inout_((f-.10)/.22);                                                                                                   // match bars, re-scored per landing
  if(q.x>1.5&&q.x<z.x-1.&&q.y>1.&&q.y<9.){float r=floor((q.y-1.)/3.),m=mod(q.y-1.,3.);if(m<2.&&r<3.){float a=12.6-r*3.4+1.4*h1(r+float(last)*4.+3.),b=12.6-r*3.4+1.4*h1(r+float((last+2)%3)*4.+3.);float w=mix(b,a,gr)*(1.-.35*sin(3.1416*clamp(f/.34,0.,1.)));float x=q.x-4.;
      if(q.x<3.&&q.x>1.)c+=mtag(int(mod(r*3.+float(last)+1.,4.)))*.80;else if(x>0.&&x<w)c+=r<.5?vec4(.05,.72,0.,0.):vec4(.42,0.,0.,.05)*(1.-r*.20);else if(x>0.&&x<13.)c+=vec4(.045,0.,0.,.008);}}
  q=k-vec2(43.+dx,27.+floor(.5+.8*sin(TAU*u-1.0)));z=vec2(19.,9.);c+=card(q,z);vec2 g2=q-vec2(4.9,4.5);float R=length(g2),an=fract(atan(g2.x,-g2.y)/TAU+1.);float pr=clamp(f/.66,0.,1.)*(1.-inout_((f-.88)/.10));                             // ring fills as the next cell is assembled
  if(R<4.6){c+=vec4(.075,0.,0.,.02)*smoothstep(.95,.35,abs(R-2.9));if(an<pr)c+=vec4(.05,.78,0.,0.)*smoothstep(1.05,.40,abs(R-2.9));}
  vec2 a2=q-vec2(9.7,1.6);if(a2.x>0.&&a2.x<8.&&a2.y>0.&&a2.y<6.){vec2 ce=floor(a2/2.),ff=mod(a2,2.);if(ff.x<1.15&&ff.y<1.15){float hh=h2(ce+3.),on=pow(.5+.5*sin(TAU*(u*(2.+floor(hh*4.))+hh*7.+ce.x*.13)),2.);c+=mix(vec4(.09,0.,0.,.02),mtag(int(hh*3.99))*.75,on);}}
  return c;}
vec4 screenR(vec2 p){
  vec2 s=vec2(p.x*MH.x/MH.y,p.y);vec4 c=backdrop(s,.5)*.40;float v=wt()*3.,f=fract(v);int B_=int(floor(v));mat2 Ry=R2(.60*sin(TAU*u)),Rx=R2(.20*cos(TAU*u)-.06);
  float act[NP_];for(int i=0;i<NP_;i++)act[i]=0.;float A[3],born[3];
  for(int m=0;m<3;m++){float a=mage(m);born[m]=inout_(a/.10)*(1.-inout_((a-2.55)/.30));A[m]=inout_(a/.10)*(1.-inout_((a-.92)/.50));for(int n=0;n<5;n++){float lag=.10+.045*float(n);int q=MN[m*5+n];act[q]=max(act[q],inout_((a-lag)/.14)*(1.-inout_((a-1.)/.55)));}}
  vec3 S_[NP_];for(int i=0;i<NP_;i++)S_[i]=mproj(MP[i],Ry,Rx);
  int last=(B_+2)%3;float fr=(f+.02)*2.6;
  for(int i=0;i<NE_;i++){int a=ME[i*2],b=ME[i*2+1];vec2 h=seg(s,S_[a].xy,S_[b].xy);if(h.x>.10)continue;float w=mix(S_[a].z,S_[b].z,h.y),z=clamp((w-.78)/.50,0.,1.);
    float d=length(mix(MP[a],MP[b],h.y)-MQ[last]),wave=exp(-pow((d-fr)*4.5,2.))*(1.-smoothstep(.45,.85,f)),on=max(act[a],act[b])*.5;vec4 col=mix(mtag(MK[a]),mtag(MK[b]),h.y);
    c+=smoothstep(.026,.012,h.x)*(col*(.045+.085*z*z+.16*on)+vec4(.38,0.,0.,.06)*wave);}                                    // web, brighter when near; a ripple spreads from the landing
  for(int m=0;m<3;m++){if(born[m]<.01)continue;vec3 Q=mproj(MQ[m],Ry,Rx);float a=mage(m);
    for(int n=0;n<5;n++){float gr=inout_((a-.03-.045*float(n))/.16)*A[m];if(gr<.01)continue;vec2 T=S_[MN[m*5+n]].xy,h=seg(s,Q.xy,mix(Q.xy,T,min(gr*1.5,1.)));float run=fract(a*2.-float(n)*.13);
      c+=smoothstep(.036,.012,h.x)*vec4(.04,.36,0.,.02)*gr;c+=exp(-pow(length(s-mix(Q.xy,T,run))*24.,2.))*vec4(.85,.25,0.,0.)*gr*sin(3.1416*run);}}
  for(int i=0;i<NP_;i++){float d=length(s-S_[i].xy);if(d>.30)continue;float z=clamp((S_[i].z-.78)/.50,0.,1.),r=.034+.044*z+.016*act[i];vec4 col=mtag(MK[i]);float tw=.88+.12*sin(TAU*(u*3.+h1(float(i))));
    c=mix(c,col*(.26+.62*z)*tw+col*.55*act[i]+vec4(.10,0.,0.,.01)*act[i],smoothstep(r+.014,r-.014,d));c+=col*(.03*z+.13*act[i])*exp(-d*15.);}
  for(int m=0;m<3;m++){vec3 Q=mproj(MQ[m],Ry,Rx);float d=length(s-Q.xy),a=mage(m),r=(.040+.045*exp(-a*3.))*born[m];if(born[m]>.01){c=mix(c,mix(vec4(.10,.62,0.,0.),vec4(.35,1.1,0.,0.),exp(-a*2.5)),smoothstep(r+.014,r-.014,d));c+=vec4(.03,.55,0.,0.)*exp(-d*11.)*A[m]*.40;float rg=a/.45;if(rg<1.)c+=vec4(.05,.30,0.,0.)*(1.-rg)*smoothstep(.040,.0,abs(d-.06-rg*.42));}}
  float go=clamp((f-.76)/.225,0.,1.);if(go>0.&&f<.99){vec3 T=mproj(MQ[B_],Ry,Rx);float g1=inout_(go);vec2 a=vec2(-1.95,.02);for(int i=0;i<7;i++){float gg=max(g1-float(i)*.035,0.);vec2 q=mix(a,T.xy,gg)+vec2(0.,.22*sin(3.1416*gg));float d=length(s-q);c+=vec4(.10,.95,0.,0.)*exp(-d*d*(i==0?260.:420.))*(i==0?1.3:.42-.055*float(i));}} // the cell flying in
  vec2 k=vec2((p.x*.5+.5)*64.,(.5-p.y*.5)*37.);vec4 pn=panel(k,f,last,B_);float in_=smoothstep(40.8,42.0,k.x);c=mix(c,vec4(.012,0.,0.,.002)+c*.10,in_)+pn;
  if(k.x<42.6){vec3 Q=mproj(MQ[last],Ry,Rx);vec2 E1=vec2((42./64.*2.-1.)*MH.x/MH.y,(.5-(17.+floor(.5+.8*sin(TAU*u+1.6)))/37.)*2.),M=vec2(E1.x-.22,E1.y);float gl=inout_((f-.12)/.16)*(1.-inout_((f-.86)/.10));vec2 h=seg(s,Q.xy,mix(Q.xy,M,min(gl*1.6,1.)));c+=vec4(.03,.26,0.,0.)*smoothstep(.030,.012,h.x)*gl;if(gl>.62)c+=vec4(.03,.26,0.,0.)*smoothstep(.030,.012,seg(s,M,mix(M,E1,(gl-.62)/.38)).x);} // newest memory points at its card
  return min(c,vec4(1.3));}
vec4 fishy(ivec2 d,vec4 col,float flap){ // 8 x 5, nose at x=7
  if(d.x<0||d.x>7||d.y<0||d.y>4)return vec4(0.);int rows[5]=int[5](0x18,0xBE,0xFF,0xBE,0x18);if(((rows[d.y]>>(7-d.x))&1)==0)return vec4(0.);if(d.x==0&&(flap>.5?d.y==1:d.y==3))return vec4(0.);if(d.x==6&&d.y==2)return vec4(.05,.0,0.,.0);return col*(d.y==0||d.x<2?.55:d.y==4?.8:1.);}
vec4 sign(vec2 p){ // a tiny LED aquarium, one cell per dot
  ivec2 i=ivec2(floor((p*.5+.5)*vec2(52.,9.)));vec4 c=vec4(.050,0.,0.,.010)*(.55+.07*float(i.y));if(i.y==8)c=vec4(.20,0.,0.,.02)*(.55+.45*sin(float(i.x)*.75+TAU*u*4.));if(i.y==0)c=vec4(.02,.13,0.,0.)*(.7+.5*h1(float(i.x)));
  int wx[5]=int[5](5,8,31,46,48),wh[5]=int[5](5,3,4,6,3);for(int w=0;w<5;w++){int sw=int(floor(.5+.95*sin(TAU*u*3.+float(w)*1.3+float(i.y)*.9)*smoothstep(1.,5.,float(i.y))));if(i.y<=wh[w]&&i.x==wx[w]+sw)c=vec4(.03,0.,.34,0.)*(.5+.12*float(i.y));}
  for(int b=0;b<4;b++){float f=float(b);int by=int(floor(fract(u*3.+f*.27)*11.));if(i.y==by&&by<8&&i.x==(b<2?20:39)+int(floor(.5+.8*sin(TAU*(u*3.+f*.27)*2.))))c=vec4(.42,0.,0.,.04);}
  int m1=int(floor(mod(u+.74,1.)*66.))-9,m2=52-int(floor(mod(u+.66,1.)*66.));float fl=step(.5,fract(u*22.));vec4 a=fishy(i-ivec2(m1,3),vec4(.02,.60,0.,0.),fl);if(a!=vec4(0.))c=a;ivec2 d2=i-ivec2(m2,1);d2.x=7-d2.x;a=fishy(d2,vec4(.07,0.,0.,.42),fl);if(a!=vec4(0.))c=a;
  for(int s=0;s<4;s++){int sx=int(floor(mod(u*2.+.12,1.)*70.))-10-(s*4),sy=4+(s*2)%3+int(floor(.5+.6*sin(TAU*u*4.+float(s))));if(i.y==sy&&(i.x==sx||i.x==sx+1))c=i.x==sx+1?vec4(.85,0.,0.,0.):vec4(.36,0.,0.,0.);}return c;}
vec4 fan(vec2 q,float dir,float hue){float r=length(q),a=atan(q.y,q.x);if(r>1.04)return vec4(0.);vec4 c=rgb(hue+a/TAU+u*3.)*.80*smoothstep(.13,.05,abs(r-.91));float b=.5+.5*sin(5.*(a+r*1.1*dir)-dir*TAU*36.*u);if(r<.78&&r>.24)c+=(.010+.50*b*b*b)*rgb(hue+.12+u*3.);if(r<.22)c+=vec4(.10,0.,0.,.02);return c;}
vec4 rackf(vec2 p){ // p in -1..1 on the rack face
  float y=(p.y*.5+.5)*5.,r=floor(y),f=fract(y);if(f<.12||abs(p.x)>.93)return vec4(.012,.001,0.,0.);vec4 c=vec4(.050,.006,0.,0.);float x=p.x*.5+.5;
  if(r==4.){float i=floor(x*12.),g=fract(x*12.);if(i>0.&&i<11.&&g<.6&&f>.35&&f<.80){float on=step(.42,fract(u*(5.+floor(h1(i)*9.))+h1(i+3.)));c+=mix(vec4(.02,.10,0.,0.),vec4(.05,0.,1.1,0.),on);}}
  else if(r==2.){float i=floor((x-.08)*14.),g=fract((x-.08)*14.);if(i>=0.&&i<12.&&g<.62){float h=.25+.60*(.5+.5*sin(TAU*(u*(3.+floor(h1(i+20.)*5.))+h1(i+2.))));if(f>.18&&f<.18+.72*h)c+=vec4(.55,0.,0.,.12);}}
  else{if(x<.60&&abs(fract(x*16.)-.5)<.22&&f>.3&&f<.8)c=vec4(.014,0.,0.,0.);for(int k=0;k<3;k++){float fk=float(k),on=step(.4,fract(u*(4.+floor(h1(r*3.+fk)*10.))+h1(r+fk*5.)));if(length(vec2((x-.70-.095*fk)*2.4,(f-.55)*.62))<.10)c+=(k==0?vec4(0.,0.,1.2,0.):k==1?vec4(1.,0.,0.,0.):vec4(0.,1.1,0.,0.))*(.12+.88*on);}}
  return c;}
vec4 lava(vec3 p,vec3 rd){vec3 q=p-LV;float d=0.;for(int i=0;i<6;i++){float f=float(i),ph=TAU*(u*(1.+mod(f,2.))+h1(f+2.));float y=.205+.090*sin(ph)*(.7+.3*h1(f));vec2 b=vec2(q.x-.012*sin(ph*1.+f*2.)*cos(f),q.y-y);float s=.0075+.0085*h1(f+6.);d+=s*s/(dot(b,b)+.00004);}d+=.00030/(pow(q.y-.100,2.)+.0002);
  float m=smoothstep(.85,1.35,d);float glow=.32+.35*smoothstep(.30,.10,q.y);return mix(vec4(0.,.12,0.,.10)*glow*1.6,vec4(.08,1.05,0.,.05),m);}
ivec2 screenDot(vec3 p){vec2 s=(p.xy-ro_.xy)/(p.z-ro_.z);return ivec2(floor(s.x/.0037204+164.5),floor((s.y+.030)/.0037204+41.5));} // which dot a point lands on
int keyAt(int x,int r){ // key number in a staggered four-row layout, or -1 in a gap
  if(x<0||x>55)return -1;if(r==3){int a[8]=int[8](0,5,10,15,40,45,50,56);for(int i=0;i<7;i++)if(x>=a[i]&&x<a[i+1])return x==a[i+1]-1&&i<6?-1:i;return -1;}
  int w=r==0?3:r==1?5:6;if(x<w)return 0;if(x==w)return -1;int y=x-w-1,c=y/4,last=r==0?12:r==1?11:10;if(c>=last)return last+1;return y%4==3?-1:c+1;}
vec4 keys(float x,int y,float px){ // x: 0..56 across this row of the board; y: dot rows from the back edge
  const int R[9]=int[9](0,-1,1,-1,2,2,-1,3,3);int r=R[y],k=r<0?-1:keyAt(int(floor(x)),r);bool lit_=y==0||y==2||y==4||y==7;vec4 glow=rgb(px*1.2-u);if(k<0)return r<0?glow*.080:vec4(.006,.004,0.,.001);
  float near=.72+.28*float(y)/8.;vec4 c=(lit_?vec4(.105,.086,0.,.011):vec4(.044,.035,0.,.005))*near;if((r==0&&k==0)||(r==2&&k==11))c=vec4(.02,lit_?.34:.17,0.,0.);
  float T=u*96.,f=fract(wt()*3.),on=smoothstep(.03,.07,f)*smoothstep(.66,.62,f);                                                    // keys answer while the code is being written
  for(int j=0;j<4;j++){float n_=mod(floor(T)-float(j),96.),a=fract(T)+float(j);int kr=int(h1(n_+3.)*3.),kk=1+int(h1(n_+51.)*10.);if(h1(n_+90.)>.88){kr=3;kk=3;}if(kr==r&&kk==k)c+=(vec4(.42,0.,0.,.05)+glow*.45)*exp(-a*.85)*smoothstep(0.,.25,a)*on*(lit_?1.:.6);}
  return c;}
float sh(vec3 p,vec3 l,float mx){float t=.01,s=1.;for(int i=0;i<22;i++){float d=map(p+l*t).x;s=min(s,12.*d/t);if(s<.02)break;t+=clamp(d,.008,.12);if(t>mx)break;}return clamp(s,0.,1.);}
vec4 pt(vec3 p,vec3 n,vec3 l,vec4 col,float k){vec3 L=l-p;float d2=dot(L,L);return col*k*max(dot(n,L/sqrt(d2)),0.)/(k*.5+d2);}
vec4 lit(vec3 p,vec3 rd,float id){
  vec3 q;if(id==2.){q=mon(p,ML,0.);if(q.z<-.008&&abs(q.x)<MH.x&&abs(q.y)<MH.y)return screenL(q.xy/MH);}if(id==3.){q=mon(p,MR,0.);if(q.z<-.008&&abs(q.x)<MH.x&&abs(q.y)<MH.y)return screenR(q.xy/MH);}
  if(id==40.){q=p-SG;if(q.z<-.010&&abs(q.x)<SGH.x&&abs(q.y)<SGH.y)return sign(q.xy/SGH);}if(id==45.)return lava(p,rd);
  vec3 n=nrm(p);float fr=pow(1.-max(dot(n,-rd),0.),3.);vec4 e=vec4(0.);float al=.20;
  if(id==30.){q=p-RK;if(q.z<-RH.z+.006)return rackf(q.xy/RH.xy)+vec4(.05*fr,0.,0.,0.);al=.10;}
  if(id==5.){q=vec3(abs(p.x+.055)-.757,p.y-.150,p.z-.06);al=.055;float r=length(q.xy-vec2(0.,-.036)),r2=length(q.xy-vec2(0.,.074));
    if(n.z<-.3||q.z<-.055){vec4 halo=rgb(.18+atan(q.y+.036,q.x)/TAU-u)*.40;                                       // one slow turn of light per loop
      if(r<.058){al=.07;e+=vec4(.026,.018,0.,.002)*(.25+.75*smoothstep(.020,.056,r));e+=vec4(.30,.02,0.,.02)*pow(max(dot(n,normalize(vec3(-.45,.62,-.6))),0.),10.);if(r<.020)e+=vec4(.060,.010,0.,0.);}
      else if(r2<.031){al=.07;e+=vec4(.040,0.,0.,.004);if(r2<.011)e+=vec4(.20,.17,0.,.02);}
      else{al=.05;float gl=q.x*.75+q.y*.55;e+=vec4(.0095,.0075,0.,.001)*(.70+1.0*smoothstep(-.14,.14,q.y));                       // obsidian: near black, glossy sweep, bright edges
        e+=vec4(.060,.050,0.,.007)*smoothstep(.034,.0,abs(gl-.060))+vec4(.022,.018,0.,.003)*smoothstep(.012,.0,abs(gl+.004));
        vec2 ed=vec2(.076,.132)-abs(q.xy);float em=min(ed.x,ed.y);e+=vec4(.070,.055,0.,.008)*smoothstep(.010,.002,em)*(.45+.55*smoothstep(-.13,.13,q.y));}
      e+=halo*smoothstep(.0062,.0026,abs(r-.0625));e+=vec4(.135,.115,0.,.012)*smoothstep(.0052,.0022,abs(r2-.0345));}}
  if(id==6.)e+=rgb(.18-u)*.30;
  bool pc=id>=19.&&id<30.;if(pc){q=p-PC;al=.14;float tm=u*2.;
    vec4 top=rgb(.10+q.x*1.1-tm)*.0022/(.0040+pow(q.y-.172,2.)),mem=rgb(.42-tm)*.0010/(.0060+dot(q.xy-vec2(-.050,.080),q.xy-vec2(-.050,.080)));e+=(top*(.25+.75*max(n.y,0.))*.30+mem*.35)*(.35+.65*max(-n.z,0.));
    if(id==20.){if(q.x<-PH.x+.012&&n.x<-.5){al=.10;for(int i=0;i<3;i++)e+=fan(vec2(q.z,q.y-.012-(float(i)-1.)*.140)/.066,1.,float(i)*.12);}
      else if(q.x>PH.x-.03&&n.x<-.5&&q.z<.08){e*=.7;e+=.55*fan(vec2(q.z+.005,q.y-.100)/.058,-1.,.4);if(q.y<.022&&q.y>-.145){float sl=fract(q.y*46.);e+=vec4(.10,0.,0.,.02)*smoothstep(.30,.45,sl)*smoothstep(.95,.80,sl);}} // rear fan, slot covers
      if(q.z<-PH.z+.010&&n.z<-.5)e=vec4(.09,.0,0.,.01);if(n.y>.5&&q.z<-.03&&abs(q.x+.19)<.012)e+=vec4(1.4,.1,0.,0.)*step(.45,fract(u*11.+.3*sin(TAU*u*5.)));}
    if(id==19.){al=.05;vec2 b=q.xy-vec2(.030,.030);float ed=max(abs(b.x)-.150,abs(b.y)-.150);e+=vec4(.10,0.,.012,0.)*step(-.009,ed);        // board edge, traces, parts, status lights
      float tr=abs(fract((b.x+b.y)*34.)-.5);if(b.x<-.02&&b.y<.0)e+=vec4(.060,0.,.014,0.)*step(.36,tr);vec2 ch=floor(b*64.);if(h2(ch+5.)>.90)e+=vec4(.050,.012,0.,0.);
      if(abs(b.x+.112)<.0055&&abs(b.y-.128)<.0055)e+=vec4(0.,0.,1.0,0.)*step(.30,fract(u*3.));if(abs(b.x+.094)<.0055&&abs(b.y-.128)<.0055)e+=vec4(0.,.9,0.,0.)*step(.55,fract(u*7.+.4));}
    if(id==28.){al=.30;float fin=q.y>.140&&q.x<.118?fract(q.x*54.):q.x>.118?fract(q.y*54.):.5;e+=vec4(.15,0.,0.,.015)*step(.5,fin)*(.4+.6*max(-n.z,0.));if(q.y<.02&&abs(q.x-.045)<.050)e+=vec4(.17,0.,0.,.015);}
    if(id==21.){al=.10;if(n.z<-.5){vec2 k=vec2(q.x-.004,q.y+.082);e+=vec4(.030,0.,0.,.004);
        for(int i=0;i<3;i++){vec2 f=(k-vec2((float(i)-1.)*.121,0.))/.0535;float fr2=length(f);if(fr2<1.05){e=vec4(.010,0.,0.,0.);float a=atan(f.y,f.x),dr=i==1?-1.:1.;float bl=.5+.5*sin(7.*(a+fr2*1.0*dr)-dr*TAU*40.*u);
            if(fr2<.86&&fr2>.30)e+=vec4(.46,0.,0.,.08)*pow(bl,3.)*(.45+.55*max(dot(normalize(f),vec2(-.35,.93)),0.));e+=(vec4(.16,0.,0.,.02)+rgb(.2+a/TAU-tm)*.38)*smoothstep(.12,.04,abs(fr2-.95));if(fr2<.24)e+=vec4(.16,0.,0.,.03);}}
        float ga=abs(abs(k.x)-.0605);if(ga<.006&&abs(k.y)>.026)e+=vec4(.16,0.,0.,.03);if(abs(k.y)>.0535&&abs(k.x)<.170)e+=vec4(.050,0.,0.,.0);
        if(k.x>.176)e=vec4(.15,.01,0.,0.);}
      if(q.y>-.032)e+=(rgb(.15+q.x*1.5-tm)*.55+vec4(.35,0.,0.,.10)*exp(-pow((fract(q.x*1.4-u*3.)-.5)*6.,2.)))*(abs(q.x+.050)<.085?1.:.10);}
    if(id==22.){al=.08;if(n.z<-.5){vec2 f=(q.xy-vec2(.068,.082))/.038;float r1=length(f),a=atan(f.y,f.x);e=vec4(.012,0.,0.,0.)+rgb(a/TAU+.1-tm)*1.0*smoothstep(.17,.06,abs(r1-.86));float ld=.62+.22*sin(TAU*u*3.);if(abs(r1-.50)<.13&&a>-2.2)e+=(a<-2.2+4.6*ld?vec4(.50,.02,0.,0.):vec4(.07,0.,0.,0.));}}
    if(id==23.){float seg=smoothstep(.10,.25,fract((q.y+.02)*42.));e+=n.z<-.5?rgb(.42+q.y*2.2-tm)*(.42+.55*pow(.5+.5*sin(TAU*(q.y*5.-u*5.)),3.))*(.55+.45*seg):vec4(0.);}
    if(id==24.){al=.10;e+=vec4(.045,0.,0.,.01)+vec4(.30,0.,0.,.03)*pow(max(dot(n,normalize(vec3(-.55,.65,-.55))),0.),5.);float w=fract(q.y*8.-u*6.);e+=vec4(.22,0.,0.,.08)*exp(-pow((w-.5)*6.,2.));}
    if(id==25.){al=.12;if(n.z<-.5){vec2 k=q.xy-vec2(0.,-.192);if(k.x<-.02&&abs(k.y)<.020)e+=vec4(.040,0.,0.,.004)*step(.5,fract(k.x*54.))*step(.35,fract(k.y*54.));if(abs(k.x-.110)<.040&&abs(k.y)<.013){e+=vec4(.030,0.,0.,0.);float i=floor((k.x-.070)*110.);if(abs(k.y)<.0045)e+=mix(vec4(.45,0.,0.,.05),vec4(.05,.55,0.,0.),step(6.,i))*step(i,3.+3.*sin(TAU*u*2.)+1.5*sin(TAU*u*5.));}}else e+=rgb(.3+q.x-tm)*.05;}
    if(id==26.){al=.10;e*=.25;e+=vec4(.085,0.,0.,.012)*step(.45,fract(q.x*54.));}
    if(id==27.){al=.08;e*=.3;if(q.x<-.180){float k=abs(q.y-.012-floor((q.y-.012)/.128+.5)*.128);e+=rgb(.05+q.y*1.2-tm)*.62*step(k,.050)*smoothstep(.0085,.004,abs(q.x+.200));}
      else if(n.z<-.5||n.y<-.5){float k=abs(q.x-floor(q.x/.132+.5)*.132);e+=rgb(.10+q.x*1.1-tm)*.70*step(k,.054)*(n.y<-.5?.35:smoothstep(.0085,.004,abs(q.y-.184)));}}
    if(id==29.){al=.25;float st=q.x<0.?fract((q.x+.128-.016*sin(3.14*clamp((q.y-.002)/.080,0.,1.)))*108.):fract((q.y+.018+.050*pow(clamp((q.x-.120)/.055,0.,1.),2.))*108.);e+=vec4(.20,.015,0.,.02)*smoothstep(.25,.6,st)*smoothstep(1.,.75,st);if(q.x<0.&&abs(q.y-.060)<.004)e*=.3;}}
  if(id==41.){al=.04;ivec2 sd=screenDot(p);q=keyboard(p);int ky=10-sd.y;if(n.y>.3&&ky>=0&&ky<=8)e+=keys((q.x/(KBW*kbTaper(q.z))*.5+.5)*57.,ky,p.x);else e+=n.y>.3?vec4(.05,.04,0.,.006):vec4(.040,.032,0.,.004)+rgb(p.x*1.2-u)*.045;}
  if(id==42.){al=.045;q=p-MS;ivec2 sd=screenDot(p);int mx=sd.x-screenDot(MS+vec3(0.,.024,-.028)).x;float up=smoothstep(.0,.034,q.y);
    e+=vec4(.036,.029,0.,.004)*(.45+1.3*up)+vec4(.085,.070,0.,.010)*exp(-pow((q.x+.016)*75.,2.)-pow((q.y-.024)*90.,2.));e+=vec4(.105,.085,0.,.012)*pow(1.-max(dot(n,-rd),0.),2.); // polished shell
    if(q.y>.012&&mx==0){e=vec4(.004,.003,0.,0.);if(q.y>.020&&q.y<.031)e=rgb(.15-u)*.60;}if(q.y<.005)e+=rgb(.45-u)*.30;}
  if(id==46.){al=.012;q=p-MAT;vec2 ed=MATH.xz-abs(q.xz);float em=min(ed.x*.55,ed.y*.45);e+=vec4(.0085,.0065,0.,.001);
    vec3 b=keyboard(p);float kd=length(max(vec2(abs(b.x)-KBW*kbTaper(b.z),abs(b.z)-.088),0.)),md=length((p.xz-MS.xz)*vec2(1.,.7));e*=smoothstep(.0,.030,kd)*smoothstep(.030,.062,md);      // contact shadows, then light spill
    e+=rgb(p.x*1.2-u)*.060*exp(-kd*34.)*smoothstep(.004,.018,kd)+rgb(.45-u)*.075*exp(-md*26.);e+=rgb(p.x*.9+.2-u)*.24*smoothstep(.0085,.003,em);}
  if(id==1.){float g=n1(p.x*5.+n1(p.z*60.)*2.+p.z*38.);al=.20+.14*g;}if(id==43.)al=.55;if(id==32.){al=.06;float y=p.y;float s=max(dot(n,normalize(vec3(-.2,.35,-.9))),0.);e+=vec4(.004,.105,0.,.0)*(.25+.9*s*s)*(y>.046?1.5:.95);}
  if(id==33.){al=.03;bool left=p.x<0.;vec3 q3=p-(left?PL:PR);float s=max(dot(n,normalize(vec3(.05,.75,-.65))),0.);float ix=left?floor(atan(q3.x,q3.y-.040)/.47+.5):floor(q3.x/(.010+.0135*clamp((q3.y-.046)/.115,0.,1.))+.5);float v=mod(abs(ix),2.)<.5?1.25:.55;if(!left)v*=.80+.35*step(.5,fract(q3.y*56.));e+=vec4(.014,.008,.215,0.)*(.16+1.05*s)*v+vec4(.030,0.,.055,0.)*pow(1.-max(dot(n,-rd),0.),2.);}
  if(id==31.){al=.045;vec3 h=catHead(p);float bl=1.-.94*(exp(-pow((u-.22)*95.,2.))+exp(-pow((u-.66)*95.,2.))+exp(-pow((u-.69)*95.,2.)));if(h.z<-.020&&length(vec2((abs(h.x)-.0195)/.0088,(h.y-.004)/(.0080*max(bl,.05))))<1.)e+=vec4(.05,1.25,.12,0.);vec3 cq=(p-vec3(RK.x+.010,.293,.085))/CS;float cl=abs(cq.y-.163+.10*cq.z);if(cl<.0048&&h.y<-.028)e+=vec4(.10,0.,0.,.55);if(cq.z<-.03&&length(vec2(cq.x,cq.y-.152))<.0055)e+=vec4(.10,1.0,0.,0.);if(cq.y<.085&&cq.z<-.035)e+=vec4(.040,0.,0.,.006)*smoothstep(.012,.0,abs(abs(cq.x)-.021));}if(id==44.)al=.35;if(id==4.)al=.16;if(id==12.)al=.10;if(id==17.)al=.08;if(id==2.||id==3.){al=.10;e+=vec4(.060,.006,0.,0.);if(n.y>.5||(p.y>.524&&n.z<-.5))e+=vec4(.06,.55,0.,0.);}if(id==40.)al=.1;
  float ao=clamp(map(p+n*.04).x/.04,0.,1.)*.65+.35;vec4 c=vec4(.007,.001,0.,.001);
  if(p.z<.16){c+=pt(p,n,ML+vec3(.02,-.02,-.10),vec4(.95,.06,.02,.05),.030)*.55;c+=pt(p,n,MR+vec3(-.02,-.02,-.10),vec4(.75,.14,.03,.18),.030)*.55;}
  vec3 lb=vec3(clamp(p.x,-.60,.52),.53,.05);vec3 L=lb-p;float ld=length(L);if(p.z<.10)c+=vec4(.05,1.,0.,0.)*.060/(.05+ld*ld)*max(dot(n,L/ld),0.)*(id==1.?sh(p+n*.003,L/ld,ld-.08):1.);  // warm light bar over the keyboard
  c+=pt(p,n,LV+vec3(0.,.20,-.02),vec4(.02,1.,0.,.12),.012)*1.1;vec4 pr=rgb(.2+u*3.)*(.80+.30*sin(TAU*u*3.));c+=pt(p,n,PC+vec3(-.05,-.05,-.20),pr*vec4(1.,1.,1.,1.),.016)*(pc?.0:.8);c+=pt(p,n,PC+vec3(-.30,0.,-.05),pr,.010)*(pc?.0:.8);
  c+=pt(p,n,RK+vec3(0.,.0,-.22),vec4(.35,.05,.45,.05),.010)*(id==30.?0.:.45);
  vec4 W=vec4(.070,.030,0.,.012);c+=W*(max(dot(n,normalize(vec3(-p.x*.2,.6,WZ-p.z+.1))),0.)*1.5+.10);
  if(id==1.)c*=vec4(.55,1.15,1.,1.);c=c*al*ao*(id==1.?1.8:2.6)+e;float R=reflect(rd,n).z;if(R>.02&&id!=17.&&id!=1.&&id!=46.&&id!=41.&&id!=42.&&id!=33.)c+=W*fr*3.2*ao;if(id==31.)c+=vec4(.62,.05,0.,.07)*pow(1.-max(dot(n,-rd),0.),2.2)*(.35+.65*max(n.y*.7+.3,0.));return c;}
float march(vec3 ro,vec3 rd,int N,out float id){float t=.01;id=0.;for(int i=0;i<N;i++){vec2 m=map(ro+rd*t);if(m.x<.0004*t+.0002){id=m.y;return t;}t+=m.x*.85;if((ro+rd*t).z>WZ+.1||t>7.)break;}return t;}
vec4 over(vec3 ro,vec3 rd,float t){ // steam, glass, glow
  vec4 c=vec4(0.);float z=(-.09-ro.z)/rd.z;if(z>0.&&z<t){vec3 s=ro+rd*z-vec3(.405,.10,-.09);if(s.y>0.&&s.y<.24){for(int k=0;k<2;k++){float f=float(k);float wx=s.x-.010+.020*f-.022*sin(s.y*26.-TAU*u*(6.+f)+f*2.)*(.3+s.y*5.);c.x+=.17*(.35+.65*pow(.5+.5*sin(s.y*46.-TAU*u*7.+f*2.6),2.))*exp(-wx*wx/(.00005+.00045*s.y))*smoothstep(.24,.04,s.y)*smoothstep(0.,.02,s.y);}}}
  z=(PC.z-PH.z-.002-ro.z)/rd.z;if(z>0.&&z<t+.01){vec3 g=ro+rd*z-PC;if(abs(g.x)<PH.x-.006&&abs(g.y)<PH.y-.006){float s=g.x*.8+g.y;c.x+=.030*smoothstep(.030,.0,abs(s-.10))+.020*smoothstep(.012,.0,abs(s-.165))+.006;}}
  vec3 l=LV+vec3(0.,.20,0.)-ro;float k=dot(l,rd);if(k<t+.08){float d=length(l-rd*k);c+=vec4(.02,.40,0.,.10)*.20*exp(-d*13.);}
  l=PC+vec3(-.02,0.,-.10)-ro;k=dot(l,rd);if(k<t+.30){float d=length(l-rd*k);c+=rgb(.2+u*3.)*.028*exp(-d*6.);}return c;}
void main(){
  vec2 uv=gl_FragCoord.xy/res*2.-1.;vec3 rd=normalize(vec3(uv.x*fov,uv.y*fov/ASPECT+pitch,1.));float id;float t=march(ro_,rd,200,id);vec3 p=ro_+rd*t;
  vec4 c=id>0.?lit(p,rd,id):view(rd);
  if(id==1.&&p.y>-.004){float ph=h2(gl_FragCoord.xy)-.5,p2=h2(gl_FragCoord.yx+7.)-.5;vec3 n=normalize(vec3(ph*.030,1.,p2*.050)),r=reflect(rd,n);float i2;float t2=march(p+vec3(0.,.002,0.),r,110,i2);vec4 s=i2>0.?lit(p+r*t2,r,i2):view(vec3(r.x,abs(r.y)*.9,max(r.z,.01)));c+=min(s,vec4(1.4))*(.10+.55*pow(1.-max(-rd.y,0.),5.));}
  o=c+over(ro_,rd,t);}
