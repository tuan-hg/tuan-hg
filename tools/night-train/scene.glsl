// Night train scene: ray-marched 3D geometry; writes cool and warm light separately.
#version 330
uniform vec2 res; uniform float u; // u: loop phase, 0..1
uniform float period;
out vec4 o;
const float TAU=6.2831853;
const vec2 C=vec2(72.,152.); const float R=104.;
const float DECK=7.2;
const float CAR=21., NC=6.;
const vec3 MOON=normalize(vec3(-.47,.158,1.));

float h1(float n){return fract(sin(n*127.1)*43758.5453);}
float h2(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float box(vec3 p,vec3 b,float r){vec3 q=abs(p)-b+r;return length(max(q,0.))+min(max(q.x,max(q.y,q.z)),0.)-r;}
// Track space: x runs along the rails toward the viewer, z points outward from the curve.
vec3 tc(vec3 p){vec2 d=p.xz-C;float r=length(d);return vec3(R*atan(d.x,-d.y),p.y,r-R);}
vec3 fromTrack(float s,float y,float l){float a=s/R;return vec3(C.x+(R+l)*sin(a),y,C.y-(R+l)*cos(a));}
float head(){return mod(u*period+HEAD0+175.,period)-175.;} // wraps while the train is out of sight

float arrive(){return smoothstep(-175.,-141.,head());} // lights fade in from the mist after the wrap

float viaduct(vec3 q){
  float P=12.; float x=mod(q.x+P*.5,P)-P*.5;            // pier centred on x=0
  float a=P*.5-abs(x);                                   // distance from arch centre
  float body=box(vec3(0.,q.y-(DECK-1.)*.5+.6,q.z),vec3(9.,(DECK-1.)*.5+.6,1.75),.05);
  float open=q.y>1.5?length(vec2(a,q.y-1.5))-4.55:a-4.55;
  float d=max(body,-open);
  d=min(d,box(vec3(x,q.y-.0,q.z),vec3(1.75,1.0,2.35),.2)); // pier footing
  d=min(d,box(vec3(0.,q.y-DECK+.55,q.z),vec3(9.,.42,2.35),.08));
  d=min(d,box(vec3(0.,q.y-DECK-.12,abs(q.z)-2.2),vec3(9.,.38,.14),.04));
  return d;
}
float nose(float t){return clamp(1.-t/6.6,0.,1.);}        // t: metres behind the tip
float train(vec3 q){
  float t=head()-q.x; float len=CAR*NC;
  if(t<-6.||t>len+6.) return max(max(-t,t-len),1.);
  float n=nose(max(t,0.)); float top=3.75-2.35*n*n; float w=1.5-.55*n*n;
  float k=clamp(floor(t/CAR),0.,NC-1.); float x=t-(k+.5)*CAR;
  float d=box(vec3(x,q.y-DECK-.55-top*.5,q.z),vec3(CAR*.5-.28,top*.5,w),.42);
  d=min(d,box(vec3(t-len*.5,q.y-DECK-1.9,q.z),vec3(len*.5-1.,1.2,1.05),.1)); // gangways
  if(k>0.) d=min(d,box(vec3(abs(x)-5.,q.y-DECK-4.4,q.z),vec3(2.1,.24,.8),.1)); // roof units
  return d*.9;
}
vec2 map(vec3 p){vec3 q=tc(p);float a=viaduct(q),b=train(q);return a<b?vec2(a,1.):vec2(b,2.);}
vec3 nrm(vec3 p){vec2 e=vec2(.02,0.);return normalize(vec3(map(p+e.xyy).x-map(p-e.xyy).x,map(p+e.yxy).x-map(p-e.yxy).x,map(p+e.yyx).x-map(p-e.yyx).x));}
float ridge(float a,float k){return .5+.5*sin(a*k)*.6+.25*sin(a*k*2.3+1.7)+.12*sin(a*k*5.1+.6)+.06*sin(a*k*11.7);}

// x = cool light, y = warm light
vec2 sky(vec3 d){
  float a=atan(d.x,d.z), e=d.y/length(d.xz);
  vec2 c=vec2(.012+.05*exp(-max(e,0.)*13.),0.);
  float m=max(dot(d,MOON),0.);
  c.x+=.05*pow(m,300.)+.022*pow(m,60.);
  float r1=.022+.052*ridge(a+.4,5.), r2=.008+.026*ridge(a-1.1,9.);
  float snow=smoothstep(.55,1.,e/r1);
  if(e<r1) c=vec2(.016+.085*snow+.028*exp(-max(e,0.)*60.),0.);
  if(e<r2) c=vec2(.010+.018*exp(-max(e,0.)*90.),0.);
  return c;
}
float village(vec3 d){
  float a=atan(d.x,d.z), e=d.y/length(d.xz); float c=0.;
  float k=floor(a*150.); float f=fract(a*150.)-.5;
  if(h1(k)>.72) c=smoothstep(.0045,.001,abs(e-.0045-.004*h1(k+9.)))*smoothstep(.45,.1,abs(f))*(.4+.6*h1(k+3.));
  return c;
}
vec2 shade(vec3 p,vec3 rd,float id){
  vec3 q=tc(p), n=nrm(p); vec2 c;
  float ang=q.x/R; vec3 tan_=vec3(cos(ang),0.,sin(ang)), out_=vec3(sin(ang),0.,-cos(ang));
  float ndl=max(dot(n,normalize(vec3(-.75,.62,-.25))),0.);
  float rim=pow(1.-max(dot(n,-rd),0.),3.);
  float t=head()-q.x, len=CAR*NC;
  if(id<1.5){
    vec2 st=vec2(q.x/1.5,q.y/.62); st.x+=.5*mod(floor(st.y),2.);
    float brick=.55+.8*h2(floor(st));
    c=vec2((.008+.13*ndl+.04*max(n.y,0.)+.035*max(dot(n,out_),0.))*brick,0.);
    c.x*=mix(.4,1.,smoothstep(-.5,5.,q.y))*(abs(dot(n,tan_))>.6||n.y<-.3?.35:1.);
    float near=smoothstep(-3.,4.,t)*smoothstep(len+3.,len-4.,t);
    if(q.y>DECK-1.) c.y+=near*.07*(.4+max(n.y,0.))*(.6+.4*sin(q.x*2.));
    float ahead=-t; if(ahead>0.&&q.y>DECK-.8) c+=arrive()*vec2(.12,.30)*exp(-ahead/16.)*(.35+max(n.y,0.));
  } else {
    float k=floor(t/CAR), x=t-(k+.5)*CAR, y=q.y-DECK-.55;
    c=vec2(.05+.20*ndl+.24*rim+.14*max(n.y,0.),0.);
    if(y<.95) c.x*=.5;
    if(abs(y-1.25)<.13) c.x+=.20;                         // livery stripe
    float side=abs(dot(n,out_));
    if(side>.55&&t>7.0){
      float wx=(x+CAR*.5-1.7)/2.2, f=abs(fract(wx)-.5), wi=floor(wx);
      bool door=abs(abs(x)-8.6)<.75;
      if(!door&&abs(x)<7.7&&f<.36&&abs(y-2.35)<.56){
        float hh=h1(wi+k*17.); float lit=hh>.16?.75+.5*h1(wi+k*31.+4.):.10;
        c=vec2(.10,1.05)*lit; if(y<2.12&&h1(wi*3.+k)>.45&&f<.17) c*=.35; // passengers
      }
      if(door&&abs(y-2.3)<.65&&abs(abs(x)-8.6)<.4) c=vec2(.08,.7);
    }
    if(t>3.6&&t<6.3&&y>1.75&&y<3.1&&side>.3) c=vec2(.012+.10*rim,.02);  // cab side glass
    if(t<7.2&&t>2.9&&n.y>.12&&y>1.6) c=vec2(.05+.55*pow(max(dot(reflect(rd,n),MOON*vec3(1.,1.,-1.)),0.),6.)+.22*rim,.10); // windscreen
    if(t<1.9&&abs(y-.85)<.34&&abs(abs(q.z)-.55)<.33) c=vec2(1.6,2.2)*arrive();  // headlamps
  }
  return c;
}
float march(vec3 ro,vec3 rd,float mx,int N,out float id){
  float t=.1; id=0.;
  for(int i=0;i<N;i++){vec3 p=ro+rd*t;if(p.y>15.&&rd.y>0.)break;vec2 m=map(p);if(m.x<.0012*t+.004){id=m.y;return t;}t+=m.x*.86;if(t>mx)break;}
  return mx;
}
vec2 fog(vec2 c,float t){float f=1.-exp(-pow(t/175.,1.7));return mix(c,vec2(.052,c.y*.35),f);}
// Headlamp beam scattered by mist, sampled along the view ray.
vec2 beam(vec3 ro,vec3 rd,float mx,float jit){
  float h=head(); if(h>95.) return vec2(0.);
  vec3 L=fromTrack(h+.2,DECK+1.4,0.); float a=h/R; vec3 dir=normalize(vec3(cos(a),-.035,sin(a)));
  float g=0.; const int N=26; float c0=dot(L-ro,rd);
  for(int i=0;i<N;i++){float t=c0-24.+48.*(float(i)+jit)/float(N);if(t<0.||t>mx)continue;vec3 v=ro+rd*t-L;float x=dot(v,dir);if(x<0.)continue;float w=.35+x*.10;float r2=dot(v,v)-x*x;g+=exp(-r2/(w*w))*exp(-x/13.)/(w*1.2);}
  float d2=dot(cross(L-ro,rd),cross(L-ro,rd)); float vis=c0<mx+2.?1.:0.;
  float face=max(dot(dir,-rd),0.);
  vec2 r=vec2(.35,.65)*g*(48./float(N))*.16;
  r+=vec2(.5,.75)*vis*face*(.8*exp(-d2/1.3)+.30*exp(-sqrt(d2)/2.2));
  return r*arrive();
}
vec2 scene(vec3 ro,vec3 rd,int N,float jit){
  float id; float t=march(ro,rd,230.,N,id); vec2 c;
  if(id>0.) c=fog(shade(ro+rd*t,rd,id),t); else {c=sky(rd);c.y+=village(rd)*.55;}
  return c+beam(ro,rd,id>0.?t:230.,jit);
}
void main(){
  vec2 uv=(gl_FragCoord.xy-.5*res)/res.x*2.;
  vec3 ro=vec3(0.,2.9,0.); float yaw=YAW,pitch=PITCH;
  vec3 f=vec3(sin(yaw),0.,cos(yaw)),r=vec3(f.z,0.,-f.x);
  vec3 rd=normalize(f+r*uv.x*FOV+vec3(0.,1.,0.)*(uv.y*FOV+pitch));
  float jit=h2(gl_FragCoord.xy);
  float id; float t=march(ro,rd,230.,150,id); float tw=rd.y<0.?-ro.y/rd.y:1e5; vec2 c;
  if(tw<t||(id<.5&&rd.y<0.)){
    vec3 p=ro+rd*tw; float amp=1./(1.+tw*.018); vec2 g=vec2(0.);
    for(int i=0;i<7;i++){                                  // whole cycles per loop keep the water seamless
      float fi=float(i); float an=1.57+(h1(fi+2.)-.5)*1.5; vec2 k=vec2(cos(an),sin(an))*(.32*pow(1.48,fi));
      g+=k*cos(dot(k,p.xz)+fi*2.1-TAU*u*(3.+fi*2.))*.050/pow(1.33,fi);
    }
    vec3 n=normalize(vec3(-g.x*amp*.55,1.,-g.y*amp));
    vec3 rr=reflect(rd,n); rr.y=abs(rr.y)+.004; rr=normalize(rr);
    float fr=.12+.88*pow(1.-max(dot(-rd,n),0.),4.);
    c=scene(p+vec3(0.,.02,0.),rr,80,jit)*fr*.92;
    float ms=max(dot(rr,MOON),0.); c.x+=(1.5*pow(ms,1500.)+.15*pow(ms,160.))*fr;
    c.x+=.010+.05*smoothstep(.05,.16,g.y*amp);
    c=mix(c,vec2(.052,c.y*.5),1.-exp(-pow(tw/230.,2.)));
    c+=beam(ro,rd,tw,jit);
  } else { if(id>0.) c=fog(shade(ro+rd*t,rd,id),t); else {c=sky(rd);c.y+=village(rd)*.55;} c+=beam(ro,rd,id>0.?t:230.,jit); }
  o=vec4(c,rd.y,id);
}
