extends SceneTree
func _init() -> void:
	for f in ["res://assets/hero/UAL1_Standard.glb","res://assets/hero/Superhero_Male_FullBody.gltf"]:
		var ps = load(f)
		if ps == null:
			print("MISS ", f); continue
		var n: Node = ps.instantiate()
		var st := [n]
		var bones := 0
		var meshes := []
		while st.size() > 0:
			var c = st.pop_back()
			if c is Skeleton3D:
				bones = c.get_bone_count()
				var sample := []
				for i in mini(6, bones): sample.append(c.get_bone_name(i))
				print("  bones sample ", sample)
			if c is MeshInstance3D:
				meshes.append(String(c.name))
			for ch in c.get_children(): st.append(ch)
		print("INSPECT ", f.get_file(), " bones=", bones, " meshes=", meshes.size(), " ", meshes.slice(0, 5))
		n.free()
	quit()
