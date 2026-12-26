extends Node3D

const Human = preload("res://human.gd")
const SIDEWALK_LAYER = 1 << 6
var region := NavigationRegion3D.new()
var walkers := []
var active := true
var clock := 0.0
var nav_map: RID

func set_active(on: bool):
	active = on
	visible = on
	set_physics_process(on)

func _ready():
	# Both sidewalks belong to a single region with two disconnected islands.
	var source := NavigationMeshSourceGeometryData3D.new()
	var slab := PlaneMesh.new()
	slab.size = Vector2(3.0, 156.0)
	for side in [-1, 1]:
		source.add_mesh_array(slab.get_mesh_arrays(), Transform3D(Basis.IDENTITY, Vector3(side * 12.5, 0, 0)))
	var mesh := NavigationMesh.new()
	mesh.agent_radius = 0.25
	mesh.agent_height = 2.0
	mesh.agent_max_climb = 0.25
	mesh.cell_size = 0.25
	mesh.cell_height = 0.25
	NavigationServer3D.bake_from_source_geometry_data(mesh, source)
	if mesh.get_polygon_count() == 0:
		push_error("Recast sidewalk bake returned no polygons.")
		return
	region.navigation_layers = SIDEWALK_LAYER
	region.navigation_mesh = mesh
	add_child(region)
	nav_map = region.get_navigation_map()
	for i in range(12):
		var side := -1 if i < 6 else 1
		var direction := -1 if i % 2 == 0 else 1
		var body = Human.new()
		body.style = 2 + ((i * 3) % 7)
		body.position = Vector3(side * 12.5 + direction * 0.46, 0.0, -66.0 + (i % 6) * 26.0 + side * 3.0)
		body.rotation.y = PI if direction > 0 else 0.0
		add_child(body)
		walkers.append({"body": body, "side":side, "dir":direction, "speed":1.16 + (i % 5) * 0.07, "phase":i * 1.77, "path":PackedVector3Array(), "idx":0, "wait":0.0})
	set_active(active)

func _route(w):
	var dest := Vector3(w.side * 12.5 + w.dir * 0.46, 0.0, w.dir * 75.0)
	var path := NavigationServer3D.map_get_path(nav_map, w.body.global_position, to_global(dest), true, SIDEWALK_LAYER)
	if path.size() < 2:
		w.wait = 0.033
		return
	w.path = path
	w.idx = 1

func _physics_process(dt):
	if not active or not nav_map.is_valid() or NavigationServer3D.map_get_iteration_id(nav_map) == 0:
		return
	clock += dt
	for w in walkers:
		var body = w.body
		if w.wait > 0.0:
			w.wait -= dt
			body.pose(clock + w.phase, false, 0.0, false, false)
			continue
		if w.path.is_empty():
			_route(w)
			if w.path.is_empty():
				continue
		var target := to_local(w.path[w.idx])
		target.y = 0.0
		var diff: Vector3 = target - body.position
		body.rotation.y = lerp_angle(body.rotation.y, atan2(-diff.x, -diff.z), minf(1.0, dt * 8.0))
		body.position = body.position.move_toward(target, w.speed * dt)
		body.pose(clock * w.speed / 1.3 + w.phase, true, 0.0, false, false)
		if body.position.distance_squared_to(target) < 0.0025:
			w.idx += 1
			if w.idx >= w.path.size():
				w.dir *= -1
				w.path = PackedVector3Array()
				w.wait = 0.7 + fmod(w.phase, 1.6)
