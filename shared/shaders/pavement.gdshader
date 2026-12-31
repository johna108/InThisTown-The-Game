shader_type spatial;
varying vec3 pos;
uniform bool sea=false;
uniform float dusk=1.;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 if(sea){VERTEX.y+=sin(pos.x*.44+pos.z+TIME*1.9)*.18+cos(pos.z*1.8+TIME)*.14;}
}
float hash(vec2 p){vec3 q=fract(p.xyx*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);}
float n(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void fragment(){
 vec2 p=pos.xz;
 float grit=mix(n(p*86.),.5,smoothstep(.02,.17,length(fwidth(p))));
 float patches=n(p*vec2(.9,1.7))*.55+n(p*4.)*.25+n(p*18.)*.2;
 float wet=smoothstep(.37,.62,patches+.12*grit);
 float x=abs(p.x);
 float line=1.-smoothstep(.053,.065,abs(x-.118));
 line*=smoothstep(.16,.35,grit*.6+n(p*14.)*.4);
 ALBEDO=mix(vec3(.037,.043,.058)*(.5+grit+patches*.4),vec3(.78,.38,.047),line)*(1.-.54*wet);
 ROUGHNESS=mix(.58,.095,wet);
 EMISSION=vec3(.008,.021,.059)*wet*dusk*patches;
 SPECULAR=.72;
 NORMAL_MAP=vec3(.5+(vec2(grit,n(p*63.))-.5)*(.155-.14*wet),1.);
 if(!sea){
  vec2 ray=normalize(p-CAMERA_POSITION_WORLD.xz);
  float spec=0.;
  for(int i=0;i<4;i++){
   vec2 lamp=vec2(ray.x<0.?-4.:4.,float(i)*16.-25.)-CAMERA_POSITION_WORLD.xz;
   float dist=length(p-CAMERA_POSITION_WORLD.xz);
   float behind=length(lamp)-dist;
   float side=abs(ray.x*lamp.y-ray.y*lamp.x+(patches-.5)*1.9+(grit-.5)*1.2);
   spec+=exp(-side*2.6)*smoothstep(0.,3.,behind)*exp(-abs(dist-length(lamp)*.43)*.13)*smoothstep(0.,.4,dot(ray,normalize(lamp)));
  }
  EMISSION+=vec3(1.,.38,.095)*spec*wet*wet*dusk*1.06;
 }
 if(sea){
 vec2 scroll=p*vec2(.5,2.3)+vec2(TIME*.35,TIME*.66);
 float wave=n(scroll)+.42*n(scroll*3.4)+.18*n(scroll*9.);
 ALBEDO=vec3(.012,.088,.16)*wave;
 NORMAL_MAP=vec3(.5+.24*(wave-.7),.5+.46*(n(scroll*2.)-.5),1.);
 EMISSION=vec3(.105,.245,.53)*(.35*wave+1.2*smoothstep(1.02,1.19,wave));
 ROUGHNESS=.22;
 }
}
