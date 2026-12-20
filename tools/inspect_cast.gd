extends SceneTree
func _init() -> void:
	for f in ["res://assets/cast/noblewoman_lod-694316df.glb","res://assets/cast/labourer_lod-f49d9e20.glb","res://assets/cast/guard_lod-72404fcc.glb","res://assets/cast/narmer-king-fc54eecb.glb"]:
		var ps = load(f)
		if ps == null:
			print("MISS ", f)
			continue
		var n: Node = ps.instantiate()
		var skels := []
		var anims := []
		var meshes := 0
		var st := [n]
		while st.size() > 0:
			var c = st.pop_back()
			if c is Skeleton3D: skels.append(c.name + ":" + str(c.get_bone_count()))
			if c is AnimationPlayer: anims.append(c.name + ":" + str(c.get_animation_list().size()))
			if c is MeshInstance3D: meshes += 1
			for ch in c.get_children(): st.append(ch)
		print("CAST ", f.get_file(), " meshes=", meshes, " skels=", skels, " anims=", anims)
		n.free()
	quit()
