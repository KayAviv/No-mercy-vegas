extends Node3D
var police=false
var paint=Color("e75813")
var strobes=[]
var wheels=[]
func mat(c,e=0.,m=.18,r=.32):
 var a=StandardMaterial3D.new()
 a.albedo_color=Color(c)
 a.metallic=m
 a.roughness=r
 a.cull_mode=BaseMaterial3D.CULL_DISABLED
 if e>0:
  a.emission_enabled=true
  a.emission=Color(c)
  a.emission_energy_multiplier=e
 return a
func part(mesh,a,x,y,z,p=null):
 var n=MeshInstance3D.new()
 n.mesh=mesh
 n.material_override=a
 n.position=Vector3(x,y,z)
 if p==null: add_child(n)
 else: p.add_child(n)
 return n
func box(a,x,y,z,w,h,d,p=null):
 var b=BoxMesh.new()
 b.size=Vector3(w,h,d)
 return part(b,a,x,y,z,p)
func wheel(a,x,y,z,r,d,p=null):
 var b=CylinderMesh.new()
 b.radial_segments=28
 b.top_radius=r
 b.bottom_radius=r
 b.height=d
 var n=part(b,a,x,y,z,p)
 n.rotation.z=PI*.5
 return n
func loft(a,rows):
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 var last=[]
 for row in rows:
  var z=row[0]
  var w=row[1]
  var y=row[2]
  var b=row[3]
  var q=row[4]
  var ring=[]
  var h=y-b
  var profile=[[0,1.01],[q*.42,1.005],[q*.72,1.],[q*.92,.987],[q,.959],[q+(1-q)*.51,.925],[q+(1-q)*.85,.875],[.998,.816],[1,.76],[.993,.67],[.975,.46],[.961,.28],[.974,.19],[.97,.119],[.936,.035],[.886,0]]
  for i in range(1-profile.size(),profile.size()):
   var p=profile[abs(i)]
   ring.append(Vector3(sign(i)*w*p[0],b+h*p[1],z))
  if last.size()>0:
   for i in range(ring.size()):
    var j=(i+1)%ring.size()
    for v in [last[i],last[j],ring[i],ring[i],last[j],ring[j]]:
     s.add_vertex(v)
  if last.is_empty() or row==rows.back():
   s.set_smooth_group(1)
   if last.is_empty():ring.reverse()
   for i in range(1,ring.size()-1):
    for v in [ring[0],ring[i],ring[i+1]]: s.add_vertex(v)
   if last.is_empty():ring.reverse()
   s.set_smooth_group(0)
  last=ring
 s.generate_normals()
 part(s.commit(),a,0,0,0)
func _ready():
 var body=mat(Color("192239") if police else paint,.23,.33,.21)
 var dark=mat("090d15",.08,.15,.38)
 var glass=mat("142338",.17,.51,.12)
 var rubber=mat("090a0e",0,0,.82)
 var chrome=mat("9aa5b9",.17,.65,.2)
 var red=mat("ff101b",5.)
 var white=mat("c8eeff",4.)
 var ivory=mat("ecedff",.27)
 loft(body,[[-2.35,.86,.61,.18,.84],[-2.30,.926,.669,.158,.84],[-2.16,.99,.77,.15,.85],[-1.91,1.025,.85,.15,.87],[-1.54,1.04,.89,.16,.83],[-1.22,1.028,.904,.16,.83],[-.83,.99,.89,.16,.88],[-.34,.978,.871,.16,.88],[.36,.985,.89,.16,.88],[.91,1.024,.95,.16,.87],[1.36,1.065,.998,.16,.87],[1.71,1.071,.991,.17,.87],[1.94,1.06,.98,.18,.876],[2.13,1.03,.98,.18,.86],[2.24,1.01,.966,.20,.879],[2.3,.991,.946,.21,.88],[2.32,.96,.92,.23,.91]])
 loft(glass,[[-1.22,.89,.9,.72,.94],[-.72,.865,1.19,.78,.85],[-.42,.836,1.325,.78,.83],[-.18,.83,1.389,.78,.84],[.55,.81,1.387,.78,.85],[.77,.813,1.338,.78,.88],[1.02,.83,1.245,.78,.91],[1.68,.87,.95,.78,.96]])
 loft(body,[[-.44,.718,1.35,1.285,.94],[-.17,.733,1.415,1.28,.94],[.53,.72,1.41,1.28,.94],[.71,.714,1.36,1.26,.94]])
 for side in [-1,1]:
  var x=side
  for z in [-1.48,1.45]:
   var hub=Node3D.new()
   add_child(hub)
   hub.position=Vector3(x*.96,.372,z)
   wheels.append(hub)
   wheel(rubber,0,0,0,.374,.266,hub)
   wheel(chrome,x*.136,0,0,.278,.008,hub)
   wheel(dark,x*.143,0,0,.256,.01,hub)
   for k in range(5):
    box(chrome,x*.151,0,0,.012,.028,.49,hub).rotation.x=k*PI/5.
   wheel(dark,x*.16,0,0,.078,.018,hub)
  box(dark,x*.985,.174,0,.077,.095,2.15)
  box(body,x*.943,1.01,-.72,.24,.082,.14).rotation.y=x*.2
  box(chrome,x*.988,1.015,-.639,.14,.049,.012)
  box(dark,x*.833,1.09,.27,.04,.44,.072).rotation.z=x*.18
  box(body,x*.787,1.153,1.087,.15,.09,1.2).rotation.x=.395
  box(body,x*.799,1.121,-.795,.068,.067,.965).rotation.x=-.504
  box(chrome,x*.99,.776,.49,.023,.037,.174)
  box(dark,x*.645,.546,-2.353,.43,.165,.036)
  box(white,x*.65,.603,-2.376,.407,.036,.02)
  box(white,x*.814,.561,-2.374,.035,.091,.02)
  box(dark,x*.635,.738,2.325,.571,.194,.04)
  for y in [.698,.785]:
   box(red,x*.625,y,2.35,.518,.031,.026)
  box(red,x*.87,.742,2.353,.032,.108,.022)
  box(red,x*.321,.785,2.35,.13,.015,.02)
  box(dark,x*.711,.295,2.31,.449,.17,.096)
  for j in [.622,.787]:
   for rad in [.076,.053]:
    var n=wheel(chrome if rad>.06 else rubber,x*j,.282,2.368 if rad>.06 else 2.38,rad,.037)
    n.rotation=Vector3(PI*.5,0,0)
  box(red,x*.855,.474,2.326,.127,.018,.011)
  if police:
   box(ivory,x*.99,.543,0,.046,.551,1.804)
   var st=mat("006dff" if x>0 else "ff143e",5.)
   strobes.append(st)
   box(st,x*.294,1.515,.015,.55,.098,.24)
   box(st,x*.323,.455,-2.375,.153,.055,.022)
   box(st,x*.236,1.048,1.49,.266,.046,.082)
 box(dark,0,.399,-2.35,.813,.276,.047)
 box(dark,0,.164,-2.278,1.9,.05,.245)
 box(dark,0,.25,2.279,1.695,.18,.202)
 for k in range(-3,4):
  box(dark,k*.134,.205,2.387,.022,.129,.088)
 box(dark,0,.523,2.327,.559,.238,.031)
 var gold=mat("ffcf71",1.2)
 box(chrome,0,.524,2.346,.478,.162,.012)
 box(mat("06070c"),0,.524,2.354,.462,.151,.011)
 var font={"V":["101","101","101","101","010"],"E":["111","100","110","100","111"],"G":["111","100","101","101","111"],"A":["010","101","111","101","101"],"S":["111","100","111","001","111"],"P":["111","101","111","100","100"],"O":["111","101","101","101","111"],"L":["100","100","100","100","111"],"I":["111","010","010","010","111"],"C":["111","100","100","100","111"]}
 var letters="POLICE" if police else "VEGAS"
 for i in letters.length():
  for row in 5:
   for col in 3:
    if font[letters[i]][row][col]=="1":
     box(gold,(i-(letters.length()-1)*.5)*.067+(col-1)*.015,.52+(2-row)*.019,2.363,.0153,.0194,.003)
 for side in [-1,1]:
  box(chrome,side*.205,.584,2.362,.015,.012,.008)
  box(red,side*.45,.853,2.326,.74,.012,.012)
  box(dark,side*.635,.474,2.321,.498,.105,.021)
  for j in 14:
   box(chrome,side*(.416+j*.034),.473,2.334,.007,.077,.004).rotation.z=side*.33
  for j in 9:
   box(mat("ff5a38",1.6),side*(.485+j*.041),.739,2.351,.012,.041,.014).rotation.z=side*.34
  for j in 6:
   box(chrome,side*(.47+j*.066),.526,-2.378,.028,.042,.012)
  for z in [-1.48,1.45]:
   for j in 20:
    var ang=(j-9.5)*.181
    box(dark,side*1.049,.372+.398*cos(ang),z+.398*sin(ang),.058,.036,.076).rotation.x=ang
  for z in [-.919,.84]:
   box(dark,side*.997,.55,z,.011,.518,.012).rotation.x=-.15
  for k in 5:
   box(dark,side*.664,.895,-1.45+k*.046,.193,.017,.019).rotation.y=side*.18
  box(dark,side*.935,.253,-.02,.107,.027,1.98)
  box(dark,side*.816,.991,1.75,.082,.021,.58).rotation.y=side*.14
 for i in range(-8,9):
  box(chrome,i*.044,.397,-2.376,.007,.242,.009)
 for i in 4:
  box(dark,0,.307+i*.055,-2.382,.812,.014,.007)
 box(red,0,1.327,.801,.57,.013,.028)
 box(chrome,0,.765,2.33,.142,.042,.016)
 box(dark,0,.956,2.237,1.832,.045,.158)
 if police:
  box(dark,0,1.444,0,1.19,.062,.265)
  for j in range(-5,6):
   box(dark,j*.1,1.509,.139,.012,.11,.027)
  box(dark,0,1.576,.012,1.184,.022,.259)
  box(dark,0,1.607,.552,.017,.456,.017).rotation.x=.29
 else:
  for i in [-1,1]:
   box(dark,i*.56,1.011,2.176,.043,.137,.114)
  box(dark,0,1.09,2.192,1.924,.046,.217).rotation.x=-.09
func tick(t):
 for i in range(strobes.size()):
  strobes[i].emission_energy_multiplier=9. if int(t*9.)%2==i else .19
 for n in wheels:
  n.rotation.x=-t*56.
