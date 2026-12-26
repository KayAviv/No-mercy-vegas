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
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=32
 add_child(sun)
 populate()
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
 reset_street()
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
 if foot:
  walk(dt,k)
  return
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
 if foot:
  trauma=maxf(0,trauma-dt*2.4)
  aim=hero.position+Vector3.UP*1.16
  eye=aim+Vector3(.48,1.27,4.2)
  if in_fight:
   aim=(hero.position+rival.position)*.5+Vector3.UP*1.05
   eye=aim+Vector3(0,.71,3.55+hero.position.distance_to(rival.position)*.42)
  eye+=Vector3(sin(clock*130),cos(clock*94),0)*trauma*trauma*.19
  cam.fov=51.
 cam.position=eye
 cam.look_at(aim)
 canvas.queue_redraw()
func _notification(what):
 if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT] and not garage:
  canvas.reset_input()


const Human=preload("res://human.gd")
const RING=Vector3(7,0,40)
var hero=Human.new()
var rival=Human.new()
var crowd=preload("res://crowd.gd").new()
var dancers=[]
var foot=false
var room=0
var notice=""
var wins=0
var hp=100
var enemy_hp=100
var in_fight=false
var cooldown=0.
var strike=0.
var heavy=false
var next_hit=1.
var trauma=0.
var freeze=0.
var rest=0.
var door=Vector3.ZERO
func populate():
 add_child(preload("res://venues.gd").new())
 add_child(preload("res://arches.gd").new())
 add_child(crowd)
 rival.style=1
 add_child(hero)
 add_child(rival)
 for i in 12:
  var n=Human.new()
  n.style=2+i%7
  add_child(n)
  n.position=Vector3((1 if i%2 else -1)*(1.6+i%3),200,4-floor(i/2.)*1.75)
  n.rotation.y=i*2.4
  dancers.append(n)
 for i in 4:
  var light=OmniLight3D.new()
  light.position=[Vector3(10,3,37),Vector3(-10,3,37),Vector3(0,204,0),Vector3(50,204,0)][i]
  light.light_color=Color(["ff327a","ffb052","956bff","ffb66b"][i])
  light.omni_range=10.
  light.light_energy=4.
  add_child(light)
func reset_street():
 foot=false
 hero.hide()
 room=0
 notice=""
 in_fight=false
 rival.position=RING
 rival.rotation=Vector3(0,PI,0)
 rival.show()
 hp=100
 enemy_hp=100
 rest=0.
 cooldown=0.
 strike=0.
 freeze=0.
 trauma=0.
 view=0
func car_pos():
 return Vector3(model.x,0,model.z)
func action_text():
 if garage or timer>0:return ""
 if not foot:return "EXIT CAR" if Vector2(model.vx,model.vz).length()<1. else ""
 if room:return "BACK TO STREET"
 if in_fight:return "LEAVE FIGHT"
 var p=hero.position
 if p.distance_to(Vector3(12,0,36))<2.6:return "ENTER CLUB"
 if p.distance_to(Vector3(-12,0,36))<2.6:return "ENTER CASINO"
 if p.distance_to(RING)<3.4 and rest<=0:return "STREET FIGHT"
 if p.distance_to(car_pos())<3.3:return "DRIVE"
 return ""
func interact():
 match action_text():
  "EXIT CAR":
   model.speed=0.
   model.vx=0.
   model.vz=0.
   model.yaw=0.
   foot=true
   view=0
   hero.show()
   hero.position=car_pos()+Vector3(cos(model.a),0,sin(model.a))*2.
   hero.rotation.y=-model.a
  "DRIVE":
   hero.hide()
   foot=false
  "ENTER CLUB","ENTER CASINO":
   door=hero.position
   room=1 if door.x>0 else 2
   hero.position=Vector3(50*(room-1),200,6)
   hero.rotation.y=0
  "BACK TO STREET":
   room=0
   hero.position=door
  "STREET FIGHT":
   in_fight=true
   hp=100
   enemy_hp=100
   next_hit=1.15
   hero.position=RING-Vector3.RIGHT*.72
   rival.position=RING+Vector3.RIGHT*.72
   rival.rotation.y=PI/2
   hero.rotation.y=-PI/2
  "LEAVE FIGHT":
   in_fight=false
   rival.position=RING
   hero.position=RING-Vector3.RIGHT*2
 notice=""
func walk(dt,k):
 if room==0:
  for t in model.traffic:
   var lane="x" if t.axis else "z"
   var speed=t.dir*t.v*(1 if t.axis else -1)
   var point=Vector3(t.x,0,t.z)
   var ahead=Vector3(sign(speed),0,0) if t.axis else Vector3(0,0,sign(speed))
   var probe=point+ahead*3.
   if probe.distance_to(hero.position)<2.5 or probe.distance_to(car_pos())<4.:continue
   t[lane]=wrapf(t[lane]+speed*dt,-310.,310.)
 if freeze>0:
  freeze-=dt
  return
 rest=maxf(0,rest-dt)
 if rest<=0 and not in_fight:
  rival.rotation.z=0
  rival.position=RING
  notice=""
 var v=Vector3(int(k.has("right"))-int(k.has("left")),0,int(k.has("down"))-int(k.has("up"))).normalized()
 var guard=k.has("block")
 var p=hero.position+v*dt*(1.8 if guard else 4.5)
 if room:
  p.x=clampf(p.x,50*(room-1)-7,50*(room-1)+7)
  p.z=clampf(p.z,-6,7)
 elif in_fight:
  p=RING+(p-RING).limit_length(3.)
  if p.distance_to(rival.position)<.85:p=hero.position
 elif abs(p.x)>311 or abs(p.z)>311 or min(abs(wrapf(p.x,-50.,50.)),abs(wrapf(p.z,-50.,50.)))>13.3:p=hero.position
 elif p.distance_to(car_pos())<1.45:p=hero.position
 hero.position=p
 if v.length()>0:hero.rotation.y=lerp_angle(hero.rotation.y,atan2(-v.x,-v.z),minf(1.,dt*15))
 cooldown-=dt
 strike=maxf(0.,strike-dt)
 if cooldown<=0 and not guard and (k.has("kick") or k.has("punch")):
  heavy=k.has("kick")
  cooldown=.78 if heavy else .41
  strike=.38 if heavy else .24
 var amount=sin(PI*strike/(.38 if heavy else .24))
 hero.pose(clock,v.length()>0,0. if heavy else amount,guard,room==1 and v==Vector3.ZERO and strike==0)
 if heavy:hero.kick(amount)
 if room==1:
  for i in dancers.size():dancers[i].pose(clock+i,false,0,false,true)
 if not in_fight:return
 var dist=p.distance_to(rival.position)
 hero.look_at(rival.position)
 rival.look_at(p)
 if dist>1.22:rival.position=rival.position.move_toward(p,dt*1.8)
 next_hit-=dt
 rival.pose(clock,dist>1.22,clampf(1.-absf(next_hit)*6.,0,1),next_hit<.48,false)
 notice="BLOCK!" if next_hit<.4 else ""
 var peak=.19 if heavy else .12
 if strike<=peak and strike+dt>peak and dist<(1.95 if heavy else 1.55):
  enemy_hp-=26 if heavy else 13
  trauma=.48 if heavy else .24
  freeze=.058 if heavy else .027
  rival.position+=(rival.position-p).normalized()*(.45 if heavy else .18)
 if next_hit<=0 and enemy_hp>0:
  if dist<1.62:
   hp-=2 if guard else 21
   trauma=.1 if guard else .62
  next_hit=maxf(.78,1.32-wins*.06)
 if hp<=0 or enemy_hp<=0:
  in_fight=false
  rest=3.
  if enemy_hp<=0:
   wins+=1
   notice="KNOCKOUT   +1 WIN"
   rival.rotation.z=PI*.49
  else:
   notice="DEFEAT   /   TRY AGAIN"
   hp=100
   hero.position=RING-Vector3.RIGHT*2
