extends Node3D
func _ready():
 var path="res://arches.json"
 if not FileAccess.file_exists(path):return
 var source=JSON.parse_string(FileAccess.get_file_as_string(path))
 if typeof(source)!=TYPE_DICTIONARY:return
 for light in [0,1]:
  var rows=[]
  for a in source.get("shapes",[]):
   if a.size()==14 and int(a[0])==light:rows.append(a)
  if rows.is_empty():continue
  var mesh=MultiMesh.new()
  mesh.transform_format=MultiMesh.TRANSFORM_3D
  mesh.use_colors=true
  mesh.mesh=BoxMesh.new()
  var mat=StandardMaterial3D.new()
  mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  mat.vertex_color_use_as_albedo=true
  mat.vertex_color_is_srgb=true
  if light:mat.albedo_color=Color(1.52,1.52,1.52)
  mesh.mesh.material=mat
  mesh.instance_count=rows.size()
  for i in rows.size():
   var a=rows[i]
   var basis3=Basis(Vector3(a[2],a[3],a[4]),Vector3(a[5],a[6],a[7]),Vector3(a[8],a[9],a[10]))
   mesh.set_instance_transform(i,Transform3D(basis3,Vector3(a[11],a[12],a[13])))
   mesh.set_instance_color(i,Color(a[1]))
  var inst=MultiMeshInstance3D.new()
  inst.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  inst.multimesh=mesh
  add_child(inst)
 for r in source.get("labels",[]):
  var l=Label3D.new()
  l.position=Vector3(r[0],r[1],r[2])
  l.rotation.y=r[3]
  l.text=r[4]
  l.font_size=90
  l.pixel_size=r[5]/90.
  l.modulate=Color(r[6])
  l.outline_size=3
  l.double_sided=false
  add_child(l)
