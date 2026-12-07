extends SceneTree

func _initialize() -> void:
	var ps = load("res://assets/Soldier.glb").instantiate()
	root.add_child(ps)
	await process_frame
	var sk: Skeleton3D = ps.find_children("*", "Skeleton3D", true, false)[0]
	var names := []
	for i in sk.get_bone_count():
		names.append(sk.get_bone_name(i))
	print("BONES(", names.size(), "): ", ", ".join(names))
	for m in ps.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		print("MESH ", mi.name, " mat=", mi.get_active_material(0))
		var mat := mi.get_active_material(0) as StandardMaterial3D
		if mat != null:
			print("   albedo_tex=", mat.albedo_texture, " albedo=", mat.albedo_color, " metal=", mat.metallic, " rough=", mat.roughness)
	quit()
