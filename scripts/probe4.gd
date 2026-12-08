extends SceneTree
func _init():
	var c: Node3D = load("res://assets/hero/Superhero_Male_FullBody.gltf").instantiate()
	get_root().add_child(c)
	var sk: Skeleton3D = null
	for n in c.find_children("*", "Skeleton3D", true, false):
		sk = n
		break
	print("SKEL ", sk.name, " bones=", sk.get_bone_count(), " gscale=", sk.global_transform.basis.get_scale())
	for i in sk.get_bone_count():
		var bn := sk.get_bone_name(i)
		var r: Transform3D = sk.get_bone_global_rest(i)
		print("B ", i, " ", bn, " rest=", r.origin, " y=", r.basis.y.normalized())
	quit()
