extends SceneTree
func _init() -> void:
	for f in ["res://assets/cast/noblewoman_lod-694316df.glb","res://assets/cast/guard_lod-72404fcc.glb"]:
		var n: Node = load(f).instantiate()
		var st := [n]
		while st.size() > 0:
			var c = st.pop_back()
			if c is Skeleton3D:
				var names := []
				for i in c.get_bone_count():
					names.append(c.get_bone_name(i))
				print("BONES ", f.get_file(), " ", names)
			for ch in c.get_children(): st.append(ch)
		n.free()
	quit()
