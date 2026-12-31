shader_type sky;
uniform float dusk=1.;
float hash(vec2 p){return fract(52.982*fract(dot(p,vec2(.06711,.005837))));}
float noise2(vec2 p){
 vec2 f=fract(p);f=f*f*(3.-2.*f);vec2 i=floor(p);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void sky(){
 vec3 d=EYEDIR;
 float h=max(0.,d.y);
 vec2 p=d.xz/(h+.16)*1.7;
 float c=0.;float a=.53;
 for(int i=0;i<6;i++){c+=noise2(p)*a;p=mat2(vec2(1.6,1.3),vec2(-1.3,1.6))*p;a*=.49;}
 float v=exp(-h*8.);
 vec3 base=mix(mix(vec3(.085,.24,.53),vec3(1.,.48,.24),v),mix(vec3(.001,.005,.025),vec3(.04,.116,.283),v),dusk);
 float m=distance(d,normalize(vec3(.29,.245,-1.)));
 base+=vec3(.3,.58,1.)*dusk*(.077/(.15+7.*m)+3.*(1.-smoothstep(.038,.04,m)));
 vec3 cloud=mix(vec3(.96,.65,.5),vec3(.004,.009,.024)+vec3(.14,.27,.52)*exp(-m*4.)*(1.-smoothstep(.35,.65,c)),dusk);
 COLOR=mix(base,cloud*(.6+c),smoothstep(.39,.63,c)*.93);
}
