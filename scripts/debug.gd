extends SceneTree

func _initialize() -> void:
	var ps = load("res://assets/Soldier.glb").instantiate()
	root.add_child(ps)
	await process_frame
	await process_frame
	_print(ps, 0)
	quit()

func _print(n: Node, d: int) -> void:
	var pad := "  ".repeat(d)
	var extra := ""
	if n is Node3D:
		extra = " pos=%s rot=%s scale=%s" % [n.position, n.rotation_degrees, n.scale]
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			extra += " aabb=%s surf=%d" % [mi.get_aabb(), mi.mesh.get_surface_count()]
	print(pad, n.name, " <", n.get_class(), ">", extra)
	for c in n.get_children():
		_print(c, d + 1)
