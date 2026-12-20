extends SceneTree
func _init() -> void:
	for f in ["res://assets/tripo/lady.glb","res://assets/cast/noblewoman_lod-694316df.glb"]:
		var ps = load(f)
		if ps == null:
			print("MISS ", f)
			continue
		var n: Node = ps.instantiate()
		var sk := 0
		var meshes := 0
		var verts := 0
		var st := [n]
		while st.size() > 0:
			var c = st.pop_back()
			if c is Skeleton3D: sk = c.get_bone_count()
			if c is MeshInstance3D:
				meshes += 1
				var mm: MeshInstance3D = c
				if mm.mesh != null:
					for si in mm.mesh.get_surface_count():
						var arr = mm.mesh.surface_get_arrays(si)
						if arr.size() > 0 and arr[Mesh.ARRAY_VERTEX] != null:
							verts += arr[Mesh.ARRAY_VERTEX].size()
			for ch in c.get_children(): st.append(ch)
		print("CHECK ", f.get_file(), " bones=", sk, " meshes=", meshes, " verts=", verts)
		n.free()
	quit()
