extends Node2D
var game
var zones={}
var fingers={}
var mint=Color("6fffe1")
var ink=Color("090e19de")
func label(x,y,s,size=22,c=Color.WHITE):
 draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)
func button(x,y,w,h,key,title,hot=false):
 var box=Rect2(x,y,w,h)
 zones[key]=box
 var on=hot or game.controls.get(key,false)
 draw_rect(box,mint if on else ink)
 draw_rect(box,mint if on else Color("89adbd99"),false,2)
 if title in ["▲","▶","▼","◀"]:
  var f=Vector2.UP.rotated(["▲","▶","▼","◀"].find(title)*PI*.5)
  var c=box.get_center()
  draw_colored_polygon(PackedVector2Array([c+f*14,c-f*10+f.orthogonal()*15,c-f*10-f.orthogonal()*15]),Color.BLACK if on else Color.WHITE)
  return
 var fs=23
 while fs>13 and ThemeDB.fallback_font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>w-16:fs-=1
 draw_string(ThemeDB.fallback_font,Vector2(x,y+h*.5+fs*.33),title,HORIZONTAL_ALIGNMENT_CENTER,w,fs,Color.BLACK if on else Color.WHITE)
const PEDALS=["up","down","left","right","drift","punch","kick","block"]
func reset_input():
 fingers.clear()
 game.controls.clear()
func release_finger(id):
 if fingers.has(id):
  var key=fingers[id]
  fingers.erase(id)
  if not fingers.values().has(key):game.controls.erase(key)
func slide(id,pos):
 release_finger(id)
 fingers[id]=""
 for key in PEDALS:
  if zones.has(key) and zones[key].has_point(pos):
   fingers[id]=key
   game.controls[key]=true
   return
func _input(e):
 if game==null:return
 if e is InputEventScreenDrag:
  if fingers.has(e.index):slide(e.index,e.position)
  return
 if e is InputEventScreenTouch or (e is InputEventMouseButton and e.device!=-1):
  var id=e.index if e is InputEventScreenTouch else -2
  release_finger(id)
  if not e.pressed or (e is InputEventScreenTouch and e.canceled):return
  for key in zones:
   if zones[key].has_point(e.position):
    match key:
     "race":game.start(true)
     "free":game.start(false)
     "menu":game.menu()
     "interact":
      reset_input()
      game.interact()
     "camera":game.view=(game.view+1)%4
     "weather":game.wet=not game.wet
     "audio":
      game.sound_on=not game.sound_on
      AudioServer.set_bus_mute(0,not game.sound_on)
     "prev","next":game.choice=posmod(game.choice+(1 if key=="next" else -1),4)
     _:
      game.controls[key]=true
      fingers[id]=key
    break
func _draw():
 if game==null:return
 zones.clear()
 var g=game
 var m=g.model
 var size=get_viewport_rect().size
 var w=size.x
 var h=size.y
 if g.wet and (g.garage or g.room==0):
  for i in int(140+90*sin(g.clock*.24)):
   var p=Vector2(fposmod(i*137.2-g.clock*120,w),fposmod(i*213.1+g.clock*800,h))
   draw_line(p,p+Vector2(-2,13),Color("bfefff45"),1.3)
 if g.garage:
  draw_rect(Rect2(0,0,w,124),ink)
  label(52,63,"NO MERCY",44)
  label(304,63,"VEGAS",44,mint)
  label(54,100,g.msg if g.msg!="" else "MIDNIGHT   /   STREET SERIES",20)
  button(w-372,31,154,62,"weather","RAIN" if g.wet else "SUNSET")
  button(w-206,31,155,62,"audio","SOUND" if g.sound_on else "MUTED")
  draw_rect(Rect2(0,h-154,w,154),ink)
  button(46,h-114,70,74,"prev","‹")
  label(143,h-78,g.names[g.choice],30)
  label(144,h-48,"CAR  0%d / 04"%(g.choice+1),17,mint)
  button(389,h-114,70,74,"next","›")
  button(w-555,h-114,226,74,"free","EXPLORE")
  button(w-312,h-114,260,74,"race","RACE  /  110 s",true)
  if g.record>0:label(w-304,h-166,"BEST   %.2f s"%g.record)
  return
 if g.room==0:radar(g,m)
 button(w-183,32,136,62,"menu","GARAGE")
 if g.timer<=0:
  var action=g.action_text()
  if action!="":button(w-329,h-344,286,76,"interact",action,true)
 if g.notice!="":
  var font=22
  while font>13 and ThemeDB.fallback_font.get_string_size(g.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,font).x>w-540:font-=1
  var span=minf(w-480,ThemeDB.fallback_font.get_string_size(g.notice,HORIZONTAL_ALIGNMENT_LEFT,-1,font).x+32)
  draw_rect(Rect2((w-span)*.5,175,span,50),ink)
  draw_string(ThemeDB.fallback_font,Vector2((w-span)*.5,207),g.notice,HORIZONTAL_ALIGNMENT_CENTER,span,font,mint)
 if g.foot:
  var start=240 if g.room==0 else 44
  draw_rect(Rect2(start,29,263,87),ink)
  label(start+14,60,["THE STRIP","NIGHTCLUB","CASINO"][g.room],21)
  label(start+165,59,"%d WINS"%g.wins,16,mint)
  meter(start+14,78,g.hp,mint)
  if g.in_fight:
   draw_rect(Rect2(start+275,29,263,87),ink)
   label(start+289,60,"OPPONENT",21)
   meter(start+289,78,g.enemy_hp,Color("ff627d"))
  elif g.room==0:
   for i in 4:
    var color=[Color("ff627d"),Color("bd91ff"),Color("ffcf64"),Color("7bc3ff")][i]
    var tx=start+65*i
    draw_rect(Rect2(tx,121,65,34),ink)
    label(tx+5,144,["Fight","Club","Slots","Car"][i],16,color)
  button(132,h-272,89,80,"up","▲")
  button(38,h-188,89,80,"left","◀")
  button(226,h-188,89,80,"right","▶")
  button(132,h-104,89,80,"down","▼")
  button(w-320,h-145,130,102,"block","BLOCK")
  button(w-177,h-145,135,102,"punch","PUNCH")
  button(w-215,h-253,130,94,"kick","KICK")
  return
 if g.view==3:
  draw_rect(Rect2(0,h*.78,w,h*.22),ink)
  draw_arc(Vector2(w*.5,h),160,PI,TAU,48,Color("202635"),26,true)
  draw_line(Vector2(w*.5,h),Vector2(w*.5,h)+Vector2.UP.rotated(m.steer)*155,mint,9)
 if g.view==2:draw_rect(Rect2(w*.27,h-83,w*.46,83),Color("222c3f"))
 draw_rect(Rect2(235,28,298,64),ink)
 if g.timer>0:
  label(250,69,"GATE  %d / 7     %ds"%[g.cp+1,ceil(g.timer)],26,Color.GOLD)
 else:label(249,69,("WEST HEIGHTS" if m.x< -100 else ("EAST QUAY" if m.x>100 else "THE STRIP")),24)
 button(w-338,32,140,62,"camera","CAM %d"%(g.view+1))
 draw_rect(Rect2(w/2-114,h-114,228,95),ink)
 label(w/2-89,h-66,"%03d  KM/H"%int(abs(m.speed)*3.6),32)
 label(w/2-86,h-35,"DRIFT   %d"%int(m.score),19,mint)
 button(45,h-154,126,115,"left","◀")
 button(184,h-154,126,115,"right","▶")
 button(w-186,h-181,140,142,"up","GAS",true)
 button(w-339,h-154,140,115,"down","BRAKE")
 button(w-336,h-250,135,81,"drift","DRIFT")


func meter(x,y,value,color):
 draw_rect(Rect2(x,y,235,12),Color("394259"))
 draw_rect(Rect2(x,y,235*clampf(value/100.0,0.0,1.0),12),color)

func radar(g,m):
 var c=Vector2(130,117)
 var p=Vector2(g.hero.position.x,g.hero.position.z) if g.foot else Vector2(m.x,m.z)
 var zoom=4.6 if g.foot else .47
 draw_circle(c,93,ink)
 for axis in [Vector2.RIGHT,Vector2.DOWN]:
  for j in range(-3,4):
   var offset=(j*100-p.dot(axis))*zoom
   if abs(offset)>=88:continue
   var q=c+axis*offset
   var radius=sqrt(88*88-offset*offset)
   var arm=axis.orthogonal()*radius
   draw_line(q-arm,q+arm,Color("53627a"),7.0 if g.foot else 4.0,true)
 draw_circle(c,93,Color("86a0b8"),false,2,true)
 label(123,41,"N",14)
 if g.timer>0:
  draw_circle(c+((g.checkpoints[g.cp]-p)*zoom).limit_length(82),9,Color.GOLD,false,4,true)
 else:
  var places=[Vector2(7,40),Vector2(12,36),Vector2(-12,36),Vector2(m.x,m.z)]
  for i in range(4 if g.foot else 3):
   var color=[Color("ff627d"),Color("bd91ff"),Color("ffcf64"),Color("7bc3ff")][i]
   var pt=c+((places[i]-p)*zoom).limit_length(84)
   draw_circle(pt,7,Color.BLACK)
   draw_circle(pt,5.5,color)
 var ang=-g.hero.rotation.y if g.foot else m.a
 var f=Vector2(sin(ang),-cos(ang))
 draw_colored_polygon(PackedVector2Array([c+f*11,c-f*7+f.orthogonal()*7,c-f*4,c-f*7-f.orthogonal()*7]),mint)
