shader_type spatial;
render_mode cull_disabled;
uniform float dusk;
float rand(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
 vec3 stone=COLOR.rgb;
 float kind=round(UV2.x);
 float seed=floor(UV2.y*2.+.001);
 vec3 trim=mix(stone,vec3(1.,.98,.91),.69);
 vec2 p=abs(fract(UV)-.5);
 bool shop=UV.y<1.;
 bool arcade=kind==1.;
 bool tall=kind==2.;
 float width=arcade?.412:(shop||tall?.353:.222);
 float height=arcade?.44:(shop?.386:.317);
 float edge=max(p.x-width,p.y-height);
 if(arcade&&fract(UV.y)>.57)edge=max(edge,length(vec2(p.x,(fract(UV.y)-.57)*1.24))-.412);
 float ridge=smoothstep(.462,.47,p.y);
 vec3 c=mix(stone,trim,ridge);
 if(shop)c*=.90+.065*step(.06,fract(UV.y*9.));
 if(edge<.055)c=trim;
 if(edge<.025)c=vec3(.185,.17,.15);
 if(edge<0.){
  float r=rand(floor(UV)+seed);
  c=mix(vec3(.105,.157,.206),vec3(.39,.5,.56),r*.69+fract(UV.y)*.28);
  if(arcade)c*=.55;
  bool lit=r<.36 || (shop&&r<.84);
  if(lit) EMISSION=vec3(1.,.64,.286)*dusk*(.23+r*.42);
  if(!arcade && (p.x<.012 || abs(fract(UV.y)-.608)<.014 || (shop&&p.x>.217&&p.x<.233))){
    c=trim*.53;EMISSION=vec3(0.);
  }
  ROUGHNESS=.23;
 }else{
  if(fract(UV.y)<.2&&p.x<width+.075)c*=.78;
  ROUGHNESS=.83;
 }
 ALBEDO=c*mix(.7,1.,smoothstep(0.,.26,UV.y));
 if(!FRONT_FACING)NORMAL=-NORMAL;
}
