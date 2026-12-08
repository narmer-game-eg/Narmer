extends SceneTree

var found := []

func _walk(n: Node) -> void:
	found.append(n)
	for c in n.get_children():
		_walk(c)

func _initialize() -> void:
	var scn = load("res://assets/hero/Superhero_Male_FullBody.gltf")
	var m = scn.instantiate()
	get_root().add_child(m)
	_walk(m)
	for n in found:
		if n is MeshInstance3D and str(n.name) == "SuperHero_Male":
			var mi: MeshInstance3D = n
			var arr = mi.mesh.surface_get_arrays(0)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
			print("VERTS ", verts.size(), " UVS ", uvs.size())
			var lo := Vector2(99, 99); var hi := Vector2(-99, -99)
			var n_head := 0
			for i in verts.size():
				if verts[i].y > 1.58:
					n_head += 1
					var u: Vector2 = uvs[i]
					lo.x = min(lo.x, u.x); lo.y = min(lo.y, u.y)
					hi.x = max(hi.x, u.x); hi.y = max(hi.y, u.y)
			print("HEAD verts=", n_head, " uv_lo=", lo, " uv_hi=", hi)
			var marks := {
				"eye_r": Vector3(-0.032, 1.699, 0.075), "eye_l": Vector3(0.032, 1.699, 0.075),
				"brow": Vector3(0.0, 1.716, 0.088), "mouth": Vector3(0.0, 1.660, 0.090),
				"chin": Vector3(0.0, 1.630, 0.075), "cheek": Vector3(0.050, 1.672, 0.070),
				"forehead": Vector3(0.0, 1.755, 0.080), "temple": Vector3(0.066, 1.742, 0.045),
				"nose": Vector3(0.0, 1.680, 0.100), "jaw": Vector3(0.055, 1.640, 0.060),
			}
			for k in marks:
				var target: Vector3 = marks[k]
				var best := -1; var bd := 999.0
				for i in verts.size():
					var d: float = verts[i].distance_to(target)
					if d < bd: bd = d; best = i
				print("MARK ", k, " v=", verts[best], " uv=", uvs[best], " d=", bd)
			# coarse map of head uvs
			var g := []
			for r in 32:
				var line := ""
				for c in 32: line += "."
				g[r] = line
			for i in verts.size():
				if verts[i].y > 1.58:
					var u: Vector2 = uvs[i]
					var cx: int = clampi(int(u.x * 32.0), 0, 31)
					var cy: int = clampi(int((1.0 - u.y) * 32.0), 0, 31)
					g[cy][cx] = "#"
			for r in 32: print("MAP ", g[r])
	quit()
	return
