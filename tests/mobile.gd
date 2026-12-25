extends SceneTree
func _initialize():
 run.call_deferred()
func run():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_physics_process(false)
 var p=g.canvas
 g.start(false)
 p.zones={"left":Rect2(0,0,50,50),"right":Rect2(60,0,50,50),"up":Rect2(120,0,50,50)}
 for i in 3:
  var e=InputEventScreenTouch.new()
  e.index=i
  e.position=Vector2(10 if i==0 else 130,10)
  e.pressed=true
  p._input(e)
 assert(g.controls.has("left") and g.controls.has("up"))
 var d=InputEventScreenDrag.new()
 d.index=0
 d.position=Vector2(70,10)
 p._input(d)
 assert(g.controls.has("right") and not g.controls.has("left"))
 p.release_finger(1)
 assert(g.controls.has("up"))
 for i in 120:g._physics_process(1./120.)
 assert(g.model.speed>0)
 g._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
 assert(p.fingers.is_empty() and g.controls.is_empty())
 g.start(true)
 g.timer=.001
 g._physics_process(.01)
 assert(g.garage and g.msg=="TIME UP")
 g.start(true)
 g.record=.01
 for point in g.checkpoints:
  g.model.x=point.x
  g.model.z=point.y
  g._physics_process(.01)
 assert(g.garage and g.msg.begins_with("FINISH"))
 print("PASS touch drive pause timeout finish")
 quit()
