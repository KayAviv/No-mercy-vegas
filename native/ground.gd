extends MeshInstance3D

func _ready():
	var plane := PlaneMesh.new()
	plane.size = Vector2(720,720)
	mesh = plane
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
varying vec2 pos;
void vertex(){
 pos=(MODEL_MATRIX*vec4(VERTEX,1.0)).xz;
}
float hash2(vec2 p) {
 vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float noise2(vec2 p) {
 vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);
 return mix(mix(hash2(i),hash2(i+vec2(1.,0.)),f.x),mix(hash2(i+vec2(0.,1.)),hash2(i+vec2(1.)),f.x),f.y);
}
float stroke(float d,float radius,float aa){
 return 1.0-smoothstep(radius-aa,radius+aa,abs(d));
}
void fragment(){
 vec2 q=mod(pos+50.,100.)-50.;
 bool vertical=abs(q.x)<abs(q.y);
 float across=vertical?q.x:-q.y;
 float x=abs(across);
 float along=vertical?q.y:q.x;
 float z=abs(along);
 float lineaa=clamp(fwidth(x)*.56,.015,.25);
 float aa=clamp(fwidth(z)*.55,.02,.4);
 float far_fade=1.-smoothstep(.19,1.5,aa);
 float grit=(hash2(floor(pos*68.))-.5)*far_fade;
 vec3 result;
 if(x>11.0){
  vec2 a=abs(mod(pos+1.,2.)-1.);
  float seam=stroke(max(a.x,a.y)-1.,.025,lineaa);
  float lip=smoothstep(11.,11.08,x)*(1.-smoothstep(11.25,11.29,x));
  vec3 tile=vec3(.235,.21,.27)*(.81+.22*hash2(floor(pos*.5))+.29*grit);
  tile*=1.-.43*seam;
  result=mix(tile,mix(vec3(.81,.17,.19),vec3(.76,.72,.66),step(2.,mod(along,4.))),lip);
  result+=vec3(.12,.071,.032)*smoothstep(11.,14.7,x);
 }else{
  float rip=noise2(vec2(across*2.9,along*21.))-.5;
  float puddle=noise2(vec2(across*.72,along*.46));
  float wetness=clamp(.18+puddle*.71+rip*.39+grit*.19,.06,1.);
  float a=x+rip*.55+grit*.13+puddle*.24;
  float side=sign(across);
  float wave=sin(along*.183+side*1.5);
  vec3 cool=pos.x< -100.?vec3(.02,.82,.99):vec3(.95,.05,.35);
  vec3 hot=pos.x>100.?vec3(1.,.58,.12):vec3(.12,.36,1.);
  vec3 neon=mix(cool,hot,smoothstep(-.75,.40,wave));
  neon=mix(neon,vec3(1.,.54,.23),smoothstep(.33,.98,sin(along*.31-side)));
  float stripe=max(0.,cos(a*2.4+wave*1.4));stripe*=stripe;stripe*=stripe;
  float spec=wetness*(stripe*.73+.25)*smoothstep(.0,8.2,a);
  float light=max(0.,cos((along+4.+rip)*.31416));
  light=light*light*light*exp(-abs(a-8.95)*1.22);
  float outer=smoothstep(10.,20.,z);
  vec3 reflected=neon*spec+vec3(1.,.74,.45)*light*(.1+wetness*1.18);
  vec3 base=vec3(.099,.103,.146)*(1.+grit*.35+rip*.19);
  base+=vec3(.09,.13,.185)*exp(-abs(a-2.7)*1.55)*wetness;
  float divider=stroke(x-.161,.071,lineaa);
  float lane=stroke(x-5.37,.09,lineaa)*smoothstep(5.3-aa,5.3+aa,mod(along,9.));
  float edge=stroke(x-10.58,.099,lineaa);
  float lines=smoothstep(15.1,15.32,z);
  float zebra=stroke(z-12.92,1.24,aa)*stroke(mod(x+.64,1.28)-.64,.337,lineaa)*step(x,10.4);
  float stopbar=stroke(z-15.,.175,aa)*step(.4,x)*step(x,10.51)*step(.1,across*along);
  float d=along*side-21.;
  float dx=abs(x-2.75);
  float arrow=max(stroke(d-.8,1.55,aa)*stroke(dx,.148,lineaa),stroke(d+1.15,.94,aa)*stroke(dx,(d+2.1)*.45,lineaa));
  vec3 paint=vec3(.71,.73,.76)*max(max(lane*lines,edge*lines),max(zebra,max(stopbar,arrow)))+vec3(1.,.66,.16)*divider*lines;
  result=base+paint*(.67+grit*.18)*far_fade+reflected*(.24+.76*outer);
 }
 result=clamp(result,vec3(0.),vec3(1.));
 ALBEDO=OUTPUT_IS_SRGB?result:result*result;
}
"""
	mat.shader = sh
	material_override = mat
