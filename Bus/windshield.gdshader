shader_type spatial;
render_mode blend_mix, depth_draw_never;
uniform float water;
uniform float sweep;
varying vec2 pane;
void vertex(){pane=VERTEX.xy*vec2(2.42,1.41);}
float rand(vec2 p){return fract(sin(dot(p,vec2(17.2,47.51)))*4517.86);}
void fragment(){
 vec2 uv=pane;
 vec2 arm=vec2(uv.x-sign(uv.x)*.538,uv.y+.73);
 float angle=atan(arm.y,arm.x);
 float swept=step(length(arm),.686)*step(angle,sweep+.34)*step(.2,angle);
 vec2 grid=uv*vec2(52.,43.);
 grid.y+=TIME*.62;
 vec2 cell=floor(grid);
 float r=rand(cell);
 vec2 q=fract(grid)-vec2(.24+.54*r,.46);
 float bead=(1.-smoothstep(.085,.18,length(q)))*step(.59,r)*water*(1.-swept);
 float fresnel=pow(1.-abs(dot(NORMAL,VIEW)),3.);
 ALBEDO=mix(vec3(.2,.37,.45),vec3(.75,.85,.96),bead);
 METALLIC=.22;
 ROUGHNESS=.115;
 ALPHA=.148+fresnel*.47+bead*.52;
}
