shader_type spatial;
render_mode cull_disabled;
uniform sampler2D reflection : filter_linear,repeat_disable;
uniform float wet;
varying vec2 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float hash(vec2 p){vec3 a=fract(vec3(p.xyx)*.1031);a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
float noise(vec2 p){vec2 i=floor(p);vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1)),f.x),f.y);}
void fragment(){
 float grit=hash(floor(world*62.));
 float puddle=noise(world*.72);
 float gloss=wet*smoothstep(.08,.83,puddle);
 ALBEDO=vec3(.29,.305,.33)*(.89+.14*grit+.18*noise(world*.14))*(1.-.4*wet);
 ROUGHNESS=.89-.78*gloss;
 if(wet>.015){
  vec2 q=vec2(SCREEN_UV.x,1.-SCREEN_UV.y);
  q.y+=.023*(grit-.5)*(1.-gloss*.8)+.004*sin(world.x*3.+TIME);
  vec3 reflected=texture(reflection,q).rgb;
  EMISSION=reflected*(.22+.78*pow(1.-abs(dot(NORMAL,VIEW)),3.))*(.12*wet+.58*gloss);
 }
}
