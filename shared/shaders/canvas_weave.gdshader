shader_type spatial;
uniform vec4 dye:source_color;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec3 p=local*1650.;
 float fade=1.-smoothstep(1.,6.,length(fwidth(p)));
 float weave=sin(p.y+sin(p.x+p.z))*cos(p.x+p.z);
 ALBEDO=dye.rgb*(.96+.21*weave*fade);
 ROUGHNESS=.8;
 RIM=.26;
 RIM_TINT=.65;
 NORMAL_MAP=vec3(.5+.09*fade*weave,.5+.07*fade*sin(p.y),1.);
}
