extends Node3D

var style=0
var hips
var chest
var head
var arms=[]
var elbows=[]
var legs=[]
var knees=[]
static var library={}
static var surface:StandardMaterial3D
var pen:SurfaceTool
var target:MeshInstance3D
var key:String

func bone(parent,x,y,z):
 var n=Node3D.new()
 n.position=Vector3(x,y,z)
 parent.add_child(n)
 return n

func begin(parent,slot):
 target=MeshInstance3D.new()
 parent.add_child(target)
 key=str(style)+slot
 if library.has(key):
  target.mesh=library[key]
  pen=null
 else:
  pen=SurfaceTool.new()
  pen.begin(Mesh.PRIMITIVE_TRIANGLES)
  pen.set_material(surface)

func finish():
 if pen!=null:
  pen.generate_normals()
  target.mesh=pen.commit()
  library[key]=target.mesh

func shape(c,x,y,z,w,h,d,base=.56,top=.54,angle=0.):
 if pen==null:return
 var last=[]
 var center=Vector3(x,y,z)
 var basis=Basis(Vector3.BACK,angle)
 var count=12 if style<2 else 8
 pen.set_color(Color(c))
 for row in [[-.5,.0],[-.475,base],[-.23,.94],[.156,1.],[.427,.84],[.498,top],[.5,.0]]:
  var ring=[]
  for i in count:
   var a=i*TAU/count
   ring.append(center+basis*Vector3(w*.5*cos(a)*row[1],h*row[0],d*.5*sin(a)*row[1]))
  if last.size()>0:
   for i in count:
    var j=(i+1)%count
    for v in [last[i],last[j],ring[i],ring[i],last[j],ring[j]]:pen.add_vertex(v)
  last=ring

func _ready():
 if surface==null:
  surface=StandardMaterial3D.new()
  surface.vertex_color_use_as_albedo=true
  surface.cull_mode=BaseMaterial3D.CULL_DISABLED
  surface.roughness=.79
 style=clampi(style,0,8)
 var skin=["b9734c","955333","f1b895","9d5d42","df9362","6d3827","bc7958","eeaa87","ba7454"][style]
 var coat=["ed5c15","762134","3481a6","d3b69c","222437","9849a1","4b7f68","f6eae1","eac135"][style]
 var pants=["202333","2c1925","18223b","2f3652","a37752","231c30","232a30","284571","27293c"][style]
 var hair=["211715","201618","7b442c","281510","432412","191219","a39785","bb7239","302426"][style]
 var dark="15151f"
 var cream="f8e6c6"
 var accent=cream if style<2 else dark
 hips=bone(self,0,.94,0)
 chest=bone(hips,0,.032,0)
 head=bone(chest,0,.685,-.026)
 begin(hips,"hips")
 shape(pants,0,.012,0,.381,.218,.272)
 shape(dark,0,.092,0,.374,.064,.272,.91,.9)
 finish()
 begin(chest,"coat")
 shape(coat,0,.302,0,.435 if style!=1 else .514,.541,.299,.79,.58)
 shape(dark,0,.08,0,.377,.083,.28,.92,.92)
 shape(skin,0,.581,0,.152,.194,.153)
 shape(dark,0,.53,.024,.317,.112,.282)
 shape(coat,0,.502,.101,.342,.168,.19)
 shape(dark,0,.294,-.144,.019,.448,.018)
 shape(cream,0,.468,-.151,.018,.054,.015)
 for s in [-1,1]:
  shape(dark,s*.117,.2,-.116,.022,.116,.024,.9,.9,s*.46)
  shape(accent,s*.098,.478,-.114,.031,.171,.032,.6,.75,-s*.82)
 if style==0:
  for s in [-1,1]:
   shape(dark,s*.05,.316,.147,.046,.195,.021,.2,.86,-s*.54)
   shape(cream,s*.047,.321,.157,.024,.182,.018,.2,.84,-s*.54)
   shape(cream,s*.023,.372,.159,.021,.116,.018,.33,.87,-s*.38)
  shape(cream,0,.184,.139,.139,.015,.016)
 finish()
 begin(head,"head")
 shape(skin,0,.009,0,.224,.29,.239,.39,.48)
 shape(skin,0,-.056,-.038,.191,.169,.18,.62,.85)
 shape(hair,0,.107,.009,.243,.145,.255,.88,.4)
 shape(hair,0,.027,.075,.221,.191,.128)
 shape(hair,0,.148,-.039,.219,.089,.174,.83,.36,.12)
 if style in [2,5,7]:
  shape(hair,0,-.066,.113,.232,.358,.151)
 if style<2:
  shape(hair,0,-.118,-.073,.151,.064,.123,.53,.82)
 for s in [-1,1]:
  shape(skin,s*.109,-.018,0,.048,.079,.044)
  shape(hair,s*.103,.041,.011,.029,.123,.131)
  shape(hair,s*.046,.026,-.113,.071,.016,.015,.7,.9,s*.16)
  shape("ece1d5",s*.046,.002,-.115,.047,.015,.013)
  shape(dark,s*.042,.002,-.122,.018,.018,.009)
  if style==0:shape("ffcc64",s*.121,-.045,-.009,.014,.019,.013)
 shape(skin,0,-.022,-.126,.046,.077,.046)
 shape("692e29",0,-.076,-.125,.072,.013,.009)
 finish()
 for s in [-1,1]:
  var leg=bone(hips,.105*s,0,0)
  var knee=bone(leg,0,-.424,0)
  legs.append(leg)
  knees.append(knee)
  begin(leg,"thigh")
  shape(pants,0,-.2,0,.19,.527,.228,.65,.82)
  shape(pants,0,-.409,-.028,.162,.155,.165)
  finish()
  begin(knee,"shin")
  shape(pants,0,-.183,.015,.158,.486,.182,.72,.76)
  shape(dark,0,-.355,0,.141,.078,.16,.89,.86)
  shape(cream,0,-.484,-.059,.161,.065,.314,.88,.88)
  shape(dark,0,-.429,-.058,.163,.113,.297,.92,.58)
  shape(coat,0,-.424,.056,.15,.071,.067)
  for j in 3:shape(cream,0,-.381-j*.009,-.056-.026*j,.092,.011,.019)
  finish()
  var arm=bone(chest,s*(.25 if style==1 else .216),.455,0)
  var elbow=bone(arm,0,-.304,0)
  arms.append(arm)
  elbows.append(elbow)
  begin(arm,"sleeve")
  shape(coat,0,-.113,0,.171,.415,.19,.59,.41)
  shape(accent,0,-.15,0,.168,.036,.187,.92,.9)
  finish()
  begin(elbow,"cuff")
  shape(coat,0,-.112,0,.138,.337,.157,.58,.7)
  shape(dark,0,-.239,0,.119,.071,.134,.85,.86)
  var glove="c71a23" if style==1 else skin
  shape(glove,0,-.329,-.014,.141 if style==1 else .099,.165,.137)
  shape(glove,0,-.322,-.07,.067,.085,.056)
  finish()
 pose(0.,false,0.,false,false)

func pose(t:float,walking:bool,punch:float,block:bool,dance:bool):
 if arms.size()!=2:return
 var stride=sin(t*9.)
 var w=1. if walking else 0.
 var d=1. if dance else 0.
 var guard=1. if block else 0.
 hips.position.y=.94-.044*w*abs(stride)-.056*d*abs(sin(t*6.))-.07*guard
 hips.rotation.y=stride*w*.11
 chest.rotation=Vector3(-.106*w-.19*punch,-stride*.26*w+.59*punch+.39*d*sin(t*4.),.13*d*sin(t*6.))
 head.rotation=Vector3(.09*w+.03*sin(t*3.),-.59*chest.rotation.y,.02*cos(t*2.))
 for i in 2:
  var s=i*2-1
  var swing=stride*s
  var hit=punch if i==1 else 0.
  legs[i].rotation=Vector3(w*(swing*.51+.14)+guard*.33+d*.35,0.,s*(.035+.124*guard+.12*d))
  knees[i].rotation.x=-.065-w*maxf(0.,s*cos(t*9.))*.79-.61*guard-.53*d
  arms[i].rotation=Vector3(lerpf(-.18-.46*swing*w+.85*guard+d*(1.64+s*.61*cos(t*6.)),1.53,hit),-s*.18*guard,s*(.108+.21*d+.06*guard))
  elbows[i].rotation.x=lerpf(.36+.21*w+1.56*guard+.79*d, .16,hit)
func kick(amount:float):
 if legs.size()<2:return
 legs[1].rotation.x=lerpf(legs[1].rotation.x,1.68,amount)
 knees[1].rotation.x=lerpf(knees[1].rotation.x,-.095,amount)
 chest.rotation.x+=amount*.32
