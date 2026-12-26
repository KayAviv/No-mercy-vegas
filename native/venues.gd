extends Node3D
const GOLD="efb665"
const INK="171328"
const ROSE="ff227e"
const ICE="38ddff"
const VEL="901c44"
const IVORY="ffefbc"
var data={}
var room:Node3D
var lamps=[]
var phase=0.0
func b(x,y,z,w,h,d,c,mode=0,angle=0.0):
 if not data.has(mode):data[mode]=[]
 data[mode].append([Transform3D(Basis(Vector3.UP,angle)*Basis.from_scale(Vector3(w,h,d)),Vector3(x,y,z)),Color(c)])
func label(s,x,y,z,sz,col):
 var l=Label3D.new()
 l.text=s
 l.position=Vector3(x,y,z)
 l.font_size=72
 l.pixel_size=sz/72.
 l.outline_size=3
 l.modulate=Color(col)
 room.add_child(l)
func assemble():
 for mode in data:
  var arr=data[mode]
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.use_colors=true
  if mode==2:
   var c=CylinderMesh.new()
   c.radial_segments=20
   c.rings=0
   c.height=1.
   c.top_radius=.5
   c.bottom_radius=.5
   mm.mesh=c
  else:mm.mesh=BoxMesh.new()
  var mat=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  mat.vertex_color_is_srgb=true
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  if mode==0:mat.albedo_color=Color(.71,.69,.8)
  if mode==1:mat.albedo_color=Color(1.5,1.5,1.5)
  if mode>=3:lamps.append(mat)
  mm.mesh.material=mat
  mm.instance_count=arr.size()
  for j in arr.size():
   mm.set_instance_transform(j,arr[j][0])
   mm.set_instance_color(j,arr[j][1])
  var m=MultiMeshInstance3D.new()
  m.multimesh=mm
  m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  room.add_child(m)
 data.clear()
func table(x,z):
 b(x,.42,z,2.7,.84,1.19,"512029",2)
 b(x,.18,z,2.88,.07,1.31,GOLD,2)
 b(x,.9,z,3.96,.18,2.36,"802e30",2)
 b(x,.99,z,3.79,.045,2.26,GOLD,2)
 b(x,1.015,z,3.66,.056,2.13,"096b59",2)
 for j in range(-3,4):
  b(x+.358*j,1.05,z+.41-.029*j*j,.23,.012,.32,IVORY,0,j*.16)
  b(x+.358*j,1.065,z+.41-.029*j*j,.065,.015,.08,INK if j%2 else VEL)
 for j in 8:
  b(x-.67+j*.18,1.097,z-.42,.145,.11,.145,[GOLD,ICE,ROSE,IVORY][j%4],2)
func stool(x,z):
 b(x,.05,z,.57,.1,.57,GOLD,2)
 b(x,.37,z,.12,.66,.12,"665158",2)
 b(x,.65,z,.57,.07,.57,GOLD,2)
 b(x,.76,z,.62,.17,.62,VEL,2)
func club():
 for x in range(-6,6):
  for z in range(-6,6):
   var k=int(floor(sqrt((x+.5)*(x+.5)+(z+.5)*(z+.5))))%5
   b((x+.5)*.79,.012,z*.79,.753,.018,.753,["8835fb","1879ff","dd2289","7f39ed","20a4cf"][k],3+k)
 b(0,.23,-7.64,10,.46,3.75,"322045")
 b(0,.47,-5.78,10,.06,.07,ROSE,1)
 b(0,1.14,-6.95,6.2,1.35,1.22,INK)
 b(0,1.84,-6.95,6.56,.09,1.34,ICE,1)
 for j in range(-13,14):
  var h=.2+.7*abs(sin(j*37.1))
  b(j*.21,.65+h*.5,-6.3,.168,h,.08,ICE if j%3 else ROSE,3+abs(j)%5)
 for s in [-1,1]:
  b(s*4,1.76,-6.84,1.42,2.58,1.3,INK)
  for j in 2:
   for i in 18:
    var a=i*TAU/18.
    b(s*4+.47*cos(a),1.14+j*1.16+.47*sin(a),-6.17,.106,.113,.06,ROSE if j else ICE,3+j)
  for j in 4:
   var z=-4.6+j*3.62
   b(s*8,.34,z,2.02,.68,3.2,"82114b")
   b(s*8.86,.97,z,.4,1.08,3.2,"ad2757")
   b(s*7,.24,z,.06,.082,3.16,ROSE,1)
   b(s*6,.41,z,.18,.82,.18,GOLD,2)
   b(s*6,.83,z,1.37,.09,1.37,"633a73",2)
   b(s*6,.97,z,.17,.26,.17,IVORY,2)
  for j in 8:
   b(s*9.7,3.08,-8+j*2.22,.16,5.8,.16,ROSE if j%2 else ICE,3+j%5)
 for j in range(-12,13):
  b(j*.69,4,-9.76,.08,6.45,.13,ROSE if j%2 else ICE,3+abs(j)%5)
 b(0,4.7,-9.5,10.7,2.89,.22,INK)
 label("E C L I P S E",0,4.88,-9.31,1.23,ICE)
 label("D A N C E    /    V E G A S",0,3.89,-9.32,.31,ROSE)
func casino():
 label("♦   A U R E A   ♦",0,4.52,-9.68,1.16,GOLD)
 label("C A S I N O    •    V E G A S",0,3.48,-9.66,.34,IVORY)
 table(0,-5)
 for s in [-1,1]:
  table(s*6,3.58)
  for k in range(-1,2):stool(s*6+k*1.12,5.06)
  for j in 3:
   var x=s*(4.6+1.68*j)
   for z in [-8.25,-2.33]:
    b(x,1.44,z,1.47,2.88,1.12,"471c34")
    b(x,1.96,z+.567,1.33,1.39,.07,GOLD,1)
    b(x,1.96,z+.62,1.25,1.28,.06,INK)
    b(x,1.17,z+.73,1.51,.19,.65,GOLD)
    for k in [-1,0,1]:
     b(x+k*.39,1.95,z+.67,.34,.65,.048,IVORY,1)
     b(x+k*.39,1.29,z+.88,.17,.05,.15,[ROSE,ICE,GOLD][k+1],1)
    label("7  7  7",x,1.96,z+.71,.36,VEL)
    for k in 8:b(x-.58+k*.164,2.78,z+.59,.081,.085,.067,IVORY,1)
    stool(x,z+1.67)
  for i in 3:
   var z=6-i*6
   b(s*9,3.53,z,.94,7,.94,"7e513d",2)
   for y in [.24,.55,5.94,6.23]:b(s*9,y,z,1.17,.16,1.17,GOLD,2)
  for i in 16:
   var a=i*TAU/16.
   b(5.9*s+1.3*sin(a),5.8,-5+1.3*cos(a),.1,1.4,.1,IVORY,1)
   b(5.9*s+.89*sin(a),5.4,-5+.89*cos(a),.12,1.9,.12,GOLD,1)
 for s in [-1,1]:
  for i in 3:b(s*(2.22+i*.16),.012,2.04,.048,.024,14.4,GOLD,1)
  for i in 9:
   b(s*3,.011,8-i*1.73,.49,.019,.49,GOLD,0,.785)
func _ready():
 for i in 2:
  room=Node3D.new()
  add_child(room)
  room.position=Vector3(i*50,200,0)
  var color=GOLD if i else ROSE
  b(0,-.13,0,20,.26,20,"57162c" if i else "150d27")
  b(0,3.7,-10,20,7.4,.32,"371125" if i else INK)
  for s in [-1,1]:
   b(s*10,3.7,0,.28,7.4,20,"371125" if i else INK)
   for y in [.18,2.96,6.52,6.82]:
    b(s*9.81,y,0,.14,.085,20,color,1)
    if s==1:b(0,y,-9.78,20,.085,.14,color,1)
  if i:casino()
  else:club()
  assemble()
func _process(delta):
 phase+=delta*4.5
 for i in lamps.size():
  var intensity=.56+.44*sin(phase-i*1.36)
  lamps[i].albedo_color=Color(intensity,intensity,intensity)
