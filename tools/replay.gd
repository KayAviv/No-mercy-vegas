extends SceneTree
func _initialize():
 call_deferred("play")
func play():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await process_frame
 g.start(false)
 for i in 300:
  match i:
   22:g.interact()
   30:g.controls={"up":true}
   45:
    g.controls={}
    g.interact()
   49:g.controls={"punch":true}
   61:g.controls={"block":true}
   65:g.controls={"kick":true}
   110:g.controls={"right":true}
   129:g.controls={"up":true}
   144:
    g.controls={}
    g.interact()
   150:g.controls={"up":true}
   174:g.controls={}
   181:g.interact()
   182:g.controls={"left":true}
   261:
    g.controls={}
    g.interact()
   265:g.controls={"up":true}
   289:g.controls={}
  await RenderingServer.frame_post_draw
  root.get_texture().get_image().save_jpg("/tmp/frames/%03d.jpg"%i,.93)
  await process_frame
 quit()
