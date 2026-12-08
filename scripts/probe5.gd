extends SceneTree
func _init():
	var c: Node3D = load("res://assets/hero/Superhero_Male_FullBody.gltf").instantiate()
	get_root().add_child(c)
	for m in c.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var a: AABB = mi.global_transform * mi.get_aabb()
		print("M ", mi.name, " vis=", mi.visible, " top=", snappedf(a.position.y + a.size.y, 0.001), " bot=", snappedf(a.position.y, 0.001), " size=", a.size)
	quit()
