extends SceneTree
func _init():
	var c: Node3D = load("res://assets/hero/Superhero_Male_FullBody.gltf").instantiate()
	get_root().add_child(c)
	var sk = _find(c, "Skeleton3D")
	var mi = _find(c, "MeshInstance3D")
	var box := AABB()
	var first := true
	for m in c.find_children("*", "MeshInstance3D", true, false):
		var a: AABB = (m as MeshInstance3D).get_aabb()
		var w: AABB = (m as MeshInstance3D).global_transform * a
		if first:
			box = w; first = false
		else:
			box = box.merge(w)
	print("aabb ", box, " size ", box.size, " pos ", box.position)
	print("skel scale ", (sk as Skeleton3D).global_transform if sk else "none")
	print("model scale ", c.scale, " transform ", c.transform)
	quit()
func _find(n, t):
	if n.is_class(t): return n
	for ch in n.get_children():
		var r = _find(ch, t)
		if r: return r
	return null
