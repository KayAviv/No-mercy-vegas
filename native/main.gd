extends Node3D
var cam=Camera3D.new()
var motor=preload("res://sound.gd").new()
var model=preload("res://drive.gd").new()
var bodies=[]
var traffic=[]
var controls={}
var garage=true
var choice=0
var wet=true
var view=0
var timer=0.
var checkpoints=[Vector2(0,-100),Vector2(200,-100),Vector2(200,100),Vector2(-200,100),Vector2(-200,-200),Vector2(0,-200),Vector2(0,0)]
var cp=0
var gate=Node3D.new()
var layer=CanvasLayer.new()
var canvas=preload("res://panel.gd").new()
var env=Environment.new()
var clock=0.
var record=0.
var msg=""
var sound_on=true
var names=["VOLT GT","RIPTIDE","SUMMIT RS","OUTLAW"]
func batch(rows):
 var root=Node3D.new()
 for light in [false,true]:
  var group=[]
  for a in rows:
   if (a[7]>0)==light:group.append(a)
  if group.is_empty():continue
  var inst=MultiMeshInstance3D.new()
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.use_colors=true
  mm.mesh=BoxMesh.new()
  var mat=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  mat.vertex_color_is_srgb=true
  if light:
   mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   mat.albedo_color=Color(1.4,1.4,1.4)
  mm.mesh.material=mat
  mm.instance_count=group.size()
  for i in group.size():
   var a=group[i]
   mm.set_instance_transform(i,Transform3D(Basis(Vector3.UP,a[8])*Basis.from_scale(Vector3(a[3],a[4],a[5])),Vector3(a[0],a[1],a[2])))
   mm.set_instance_color(i,Color(a[6]))
  inst.multimesh=mm
  root.add_child(inst)
 return root
func _ready():
 var g=preload("res://geometry.gd").read()
 var blocks={}
 for row in g[0]:
  var key=Vector2i(floor(row[0]/100.),floor(row[2]/100.))
  if not blocks.has(key):blocks[key]=[]
  blocks[key].append(row)
 for k in blocks:add_child(batch(blocks[k]))
 add_child(preload("res://ground.gd").new())
 for i in 4:
  var b=batch(g[i+1])
  add_child(b)
  bodies.append(b)
 for a in model.traffic:
  var b=bodies[a.index].duplicate()
  traffic.append(b)
  add_child(b)
 var coupe=preload("res://coupe.gd").new()
 add_child(coupe)
 bodies[0].visible=false
 bodies[0]=coupe
 add_child(cam)
 cam.current=true
 env.background_mode=Environment.BG_COLOR
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("b4b9ff")
 env.ambient_light_energy=.78
 env.fog_enabled=true
 env.fog_density=.009
 cam.environment=env
 var sun=DirectionalLight3D.new()
 sun.rotation_degrees=Vector3(-52,-32,0)
 sun.light_color=Color("ffd2ab")
 sun.light_energy=1.55
 add_child(sun)
 add_child(motor)
 add_child(gate)
 for i in 24:
  var dot=MeshInstance3D.new()
  dot.mesh=BoxMesh.new()
  dot.mesh.size=Vector3(.22,3,.22)
  var m=StandardMaterial3D.new()
  m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  m.albedo_color=Color("67ffcd")
  dot.mesh.material=m
  dot.position=Vector3(10*cos(i*PI/12.),1.5,10*sin(i*PI/12.))
  gate.add_child(dot)
 add_child(layer)
 layer.add_child(canvas)
 canvas.game=self
 if FileAccess.file_exists("user://best.dat"):record=FileAccess.open("user://best.dat",FileAccess.READ).get_float()
 menu()
func menu():
 garage=true
 canvas.reset_input()
 timer=0
 gate.hide()
 model=preload("res://drive.gd").new(choice)
func start(race):
 menu()
 msg=""
 garage=false
 cp=0
 timer=110. if race else 0.
 gate.visible=race
 gate.position=Vector3(checkpoints[0].x,0,checkpoints[0].y)
func _physics_process(dt):
 if garage:return
 var k=controls.duplicate()
 for key in ["up","down","left","right"]:
  if Input.is_action_pressed("ui_"+key):k[key]=true
 if Input.is_key_pressed(KEY_SPACE):k.drift=true
 model.step(dt,k)
 if timer>0:
  timer-=dt
  if Vector2(model.x,model.z).distance_to(checkpoints[cp])<12.:
   cp+=1
   if cp==checkpoints.size():
    var elapsed=110.-timer
    if record<=0 or record>elapsed:
     record=elapsed
     var file=FileAccess.open("user://best.dat",FileAccess.WRITE)
     if file:file.store_float(record)
    msg="FINISH   %.2f s"%elapsed
    menu()
    return
  if timer<=0:
   msg="TIME UP"
   menu()
   return
  gate.position=Vector3(checkpoints[cp].x,0,checkpoints[cp].y)
func _process(dt):
 clock+=dt
 var p=Vector3(model.x,0,model.z)
 var f=Vector3(sin(model.a),0,-cos(model.a))
 var r=Vector3(-f.z,0,f.x)
 for i in 4:bodies[i].visible=i==choice and (garage or view<2)
 var b=bodies[choice]
 b.position=p
 b.rotation.y=-model.a
 if choice==0:b.tick(model.time)
 for i in traffic.size():
  var a=model.traffic[i]
  var n=traffic[i]
  n.position=Vector3(a.x,0,a.z)
  n.rotation.y=-a.a
  n.visible=n.position.distance_to(p)<145
 var rain=(.64+.31*sin(clock*.24)) if wet else 0.
 motor.update_sound(0. if garage else model.speed,model.slip,rain)
 env.background_color=Color("372c51") if wet else Color("ee9966")
 env.fog_light_color=env.background_color
 env.fog_density=.007+rain*.006
 cam.fov=54+min(10.,abs(model.speed)*.29)
 var eye=p-f*7.6+Vector3.UP*3.25
 var aim=p+f*5+Vector3.UP*.6
 if garage:
  eye=p+Vector3(4.5*cos(clock*.24),1.45,5.3*sin(clock*.24))
  aim=p+Vector3.UP*.76
 elif view==1:eye=p-f*10+Vector3.UP*5.4+r*1.6
 elif view>=2:
  eye=p+f*(1.6 if view==2 else .1)+Vector3.UP*(1.12 if view==2 else 1.3)
  aim=eye+f*12-Vector3.UP*.6
 if not garage and view<2:
  for i in range(1,13):
   var q=p.lerp(eye,i/12.)
   if abs(wrapf(q.x,-50.,50.))>12 and abs(wrapf(q.z,-50.,50.))>12:
    eye=p.lerp(eye,(i-1)/12.)+Vector3.UP*.8
    break
 cam.position=eye
 cam.look_at(aim)
 canvas.queue_redraw()
func _notification(what):
 if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT] and not garage:
  canvas.reset_input()

