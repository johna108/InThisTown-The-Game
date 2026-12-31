shader_type spatial;
render_mode cull_back;
varying vec3 world;
varying vec3 face;
float hash(vec2 p){
 vec3 q=fract(p.xyx*.1031);q+=dot(q,q.yzx+33.33);return fract((q.x+q.y)*q.z);
}
float noise_at(vec2 p){
 vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f);
 return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec2 p=vec2(dot(world.xz,vec2(face.z,-face.x)),world.y);
 float ground=smoothstep(.55,.86,abs(face.y));
 p=mix(p,world.xz,ground);
 float grain=noise_at(p*vec2(5.,75.))*.35+noise_at(p*29.)*.35+noise_at(p*1.55)*.3;
 float ao=mix(.55,1.,smoothstep(0.,.58,world.y));
 float bevel=smoothstep(.0,.05,min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y)));
 ALBEDO=pow(COLOR.rgb,vec3(1.65))*(.62+.65*grain)*mix(.64,1.,bevel)*mix(ao,.88,ground);
 ROUGHNESS=.54+grain*.32;
 NORMAL_MAP=vec3(.5,.5+.12*(grain-.5),1.);
}
