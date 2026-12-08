extends SceneTree
func _init():
	var c: Node3D = load("res://assets/hero/Superhero_Male_FullBody.gltf").instantiate()
	get_root().add_child(c)
	var sk: Skeleton3D = null
	for n in c.find_children("*", "Skeleton3D", true, false):
		sk = n
		break
	var w = load("res://scripts/regalia.gd").build(sk, c)
	var crown = w.get("crown")
	print("CROWN node=", crown, " children=", crown.get_child_count() if crown else -1)
	if crown:
		print("CROWN global=", crown.global_position, " kids:")
		for ch in crown.get_children():
			var mi := ch as MeshInstance3D
			var a: AABB = mi.global_transform * mi.get_aabb()
			print("  ", mi.name, " aabb pos=", a.position, " size=", a.size)
	# where is the head bone at rest
	var hi := sk.find_bone("Head")
	print("HEAD rest=", sk.get_bone_global_rest(hi).origin)
	quit()
