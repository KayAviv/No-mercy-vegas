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
 draw_string(ThemeDB.fallback_font,Vector2(x,y+h*.5+8),title,HORIZONTAL_ALIGNMENT_CENTER,w,23,Color.BLACK if on else Color.WHITE)
const PEDALS=["up","down","left","right","drift"]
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
 if g.wet:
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
  button(w-555,h-114,226,74,"free","FREE DRIVE")
  button(w-312,h-114,260,74,"race","RACE  /  110 s",true)
  if g.record>0:label(w-304,h-166,"BEST   %.2f s"%g.record)
  return
 if g.view==3:
  draw_rect(Rect2(0,h*.78,w,h*.22),ink)
  draw_arc(Vector2(w*.5,h),160,PI,TAU,48,Color("202635"),26,true)
  draw_line(Vector2(w*.5,h),Vector2(w*.5,h)+Vector2.UP.rotated(m.steer)*155,mint,9)
 if g.view==2:draw_rect(Rect2(w*.27,h-83,w*.46,83),Color("222c3f"))
 draw_rect(Rect2(38,25,191,191),ink)
 var center=Vector2(134,120)
 for i in range(-3,4):
  for v in [Vector2.RIGHT,Vector2.DOWN]:
   var a=center+v*i*26
   draw_line(a-v.orthogonal()*78,a+v.orthogonal()*78,Color("567080"),4)
 var me=center+Vector2(m.x,m.z)*.26
 draw_circle(me,7,mint)
 draw_line(me,me+Vector2(sin(m.a),-cos(m.a))*16,mint,4)
 if g.timer>0:
  draw_circle(center+g.checkpoints[g.cp]*.26,9,Color.GOLD,false,4)
  label(250,69,"GATE  %d / 7     %ds"%[g.cp+1,ceil(g.timer)],28,Color.GOLD)
 else:label(249,65,("WEST HEIGHTS" if m.x< -100 else ("EAST QUAY" if m.x>100 else "THE STRIP")),24)
 button(w-338,32,140,62,"camera","CAM %d"%(g.view+1))
 button(w-183,32,136,62,"menu","GARAGE")
 draw_rect(Rect2(w/2-114,h-114,228,95),ink)
 label(w/2-89,h-66,"%03d  KM/H"%int(abs(m.speed)*3.6),32)
 label(w/2-86,h-35,"DRIFT   %d"%int(m.score),19,mint)
 button(45,h-154,126,115,"left","◀")
 button(184,h-154,126,115,"right","▶")
 button(w-186,h-181,140,142,"up","GAS",true)
 button(w-339,h-154,140,115,"down","BRAKE")
 button(w-336,h-250,135,81,"drift","DRIFT")

