extends Node
# The father: elderly, dying, thin, in a pleated white wrap, leaning on a wooden staff.
# Built on the same base body as the king so the two read as the same world.
# Face landmarks measured off the base mesh: brows y 1.695-1.725 z 0.057-0.094,
# eyes y 1.684-1.714 z 0.051-0.081, head top 1.810, head bone rest origin (0, 1.5998, -0.0174).

static func build(skel: Skeleton3D, body: Node = null) -> Dictionary:
	var w := {"regalia": true, "crown": null, "mace": null}
	var R = load("res://scripts/regalia.gd")
	var cloth: StandardMaterial3D = R._linen()
	var hair := StandardMaterial3D.new()
	hair.albedo_color = Color(0.90, 0.87, 0.78)
	hair.roughness = 1.0
	hair.cull_mode = BaseMaterial3D.CULL_DISABLED
	var crease := StandardMaterial3D.new()
	crease.albedo_color = Color(0.63, 0.47, 0.40)
	crease.roughness = 0.97
	var hollow := StandardMaterial3D.new()
	hollow.albedo_color = Color(0.70, 0.55, 0.47)
	hollow.roughness = 0.97
	var bag := StandardMaterial3D.new()
	bag.albedo_color = Color(0.80, 0.62, 0.55)
	bag.roughness = 0.97
	var bone_hi := StandardMaterial3D.new()
	bone_hi.albedo_color = Color(0.94, 0.82, 0.74)
	bone_hi.roughness = 0.95
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.27, 0.18, 0.10)
	wood.roughness = 0.88
	var leather := StandardMaterial3D.new()
	leather.albedo_color = Color(0.36, 0.26, 0.17)
	leather.roughness = 0.92

	if body != null:
		body.scale = body.scale * Vector3(0.90, 0.96, 0.90)
		body.rotation_degrees.x = 5.0
		_age_skin(body)
		_grey_brows(body)

	# --- the wrap: pleated linen from the collar to below the knee -----------------
	var torso: Node3D = R._mount(skel, "mixamorig_Spine1", Transform3D(Basis.IDENTITY, Vector3.ZERO))
	if torso != null:
		var wrap := [
			Vector2(0.146, 1.548), Vector2(0.200, 1.526), Vector2(0.234, 1.498),
			Vector2(0.242, 1.460), Vector2(0.238, 1.390), Vector2(0.232, 1.320),
			Vector2(0.230, 1.250), Vector2(0.234, 1.170), Vector2(0.242, 1.090),
			Vector2(0.252, 1.010), Vector2(0.264, 0.930), Vector2(0.278, 0.850),
			Vector2(0.294, 0.770), Vector2(0.308, 0.700), Vector2(0.316, 0.640),
		]
		R._add_mesh(torso, R._lathe(wrap, 0.0, TAU, 192, cloth, 1.0, 0.100, 24), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.90))
		_sash(torso, R, cloth)
		for sgn in [-1.0, 1.0]:
			var sleeve := [
				Vector2(0.108, 1.500), Vector2(0.128, 1.460), Vector2(0.138, 1.410),
				Vector2(0.146, 1.360), Vector2(0.152, 1.318),
			]
			R._add_mesh(torso, R._lathe(sleeve, 0.0, TAU, 60, cloth, 1.0, 0.050, 10), cloth, Vector3(0.238 * sgn, 0.0, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.96))
			var dome := SphereMesh.new()
			dome.radius = 0.112
			dome.height = 0.080
			R._add_mesh(torso, dome, cloth, Vector3(0.238 * sgn, 1.504, 0.0), Vector3.ZERO, Vector3.ONE)

	# --- the head: aged face, white hair, white beard ------------------------------
	var head: Node3D = R._mount(skel, "mixamorig_Head", Transform3D(Basis.IDENTITY, Vector3.ZERO))
	if head != null:
		var beard := [
			Vector2(0.070, 1.646), Vector2(0.080, 1.632), Vector2(0.082, 1.614),
			Vector2(0.078, 1.594), Vector2(0.070, 1.574), Vector2(0.059, 1.556),
			Vector2(0.045, 1.540), Vector2(0.029, 1.526), Vector2(0.012, 1.516),
			Vector2(0.004, 1.512), Vector2(0.020, 1.518), Vector2(0.038, 1.532),
			Vector2(0.052, 1.550), Vector2(0.062, 1.570), Vector2(0.072, 1.594),
			Vector2(0.079, 1.618), Vector2(0.081, 1.636), Vector2(0.068, 1.646),
		]
		R._add_mesh(head, R._lathe(beard, deg_to_rad(-66.0), deg_to_rad(66.0), 96, hair, 1.0, 0.045, 12, 1.660, -0.55), hair, Vector3(0, 0, 0.030), Vector3.ZERO, Vector3(1.0, 1.0, 1.0))
		for sgn in [-1.0, 1.0]:
			var mo := BoxMesh.new()
			mo.size = Vector3(0.040, 0.014, 0.020)
			R._add_mesh(head, mo, hair, Vector3(0.020 * sgn, 1.663, 0.098), Vector3(0, 0, -14.0 * sgn), Vector3.ONE)
		var hair_band := [
			Vector2(0.094, 1.756), Vector2(0.095, 1.724), Vector2(0.094, 1.694),
			Vector2(0.090, 1.662), Vector2(0.085, 1.662), Vector2(0.088, 1.694),
			Vector2(0.089, 1.724), Vector2(0.087, 1.756),
		]
		R._add_mesh(head, R._lathe(hair_band, deg_to_rad(76.0), deg_to_rad(284.0), 96, hair, 1.0, 0.035, 12), hair, Vector3.ZERO, Vector3.ZERO, Vector3.ONE)

	# --- staff: planted on the ground, in the right fist --------------------------
	var hips: Node3D = R._mount(skel, "mixamorig_Hips", Transform3D(Basis.IDENTITY, Vector3.ZERO))
	if hips != null:
		var staff := CylinderMesh.new()
		staff.top_radius = 0.020
		staff.bottom_radius = 0.025
		staff.height = 1.15
		staff.radial_segments = 14
		R._add_mesh(hips, staff, wood, Vector3(-0.330, 0.575, 0.020), Vector3(0, 0, -5.0), Vector3.ONE)
		var knob := SphereMesh.new()
		knob.radius = 0.034
		knob.height = 0.062
		R._add_mesh(hips, knob, wood, Vector3(-0.281, 1.148, 0.020), Vector3.ZERO, Vector3.ONE)

	# --- sandals, on the foot bones so they follow the feet -----------------------
	for pair in [[-1.0, "mixamorig_RightFoot", -0.1143], [1.0, "mixamorig_LeftFoot", 0.1143]]:
		var foot: Node3D = R._mount(skel, pair[1], Transform3D(Basis.IDENTITY, Vector3(pair[2], 0.0, 0.0)))
		if foot != null:
			var sole := BoxMesh.new()
			sole.size = Vector3(0.126, 0.026, 0.272)
			R._add_mesh(foot, sole, leather, Vector3(0.0, 0.013, 0.022), Vector3.ZERO, Vector3.ONE)
			for zz in [0.010, 0.080]:
				var strap := BoxMesh.new()
				strap.size = Vector3(0.132, 0.020, 0.030)
				R._add_mesh(foot, strap, leather, Vector3(0.0, 0.062, zz), Vector3.ZERO, Vector3.ONE)
	return w


static func _face(head: Node3D, R, crease: Material, hollow: Material, bag: Material, bone_hi: Material) -> void:
	# forehead creases
	for y in [1.742, 1.757, 1.772]:
		var fb := BoxMesh.new()
		fb.size = Vector3(0.072, 0.005, 0.010)
		R._add_mesh(head, fb, crease, Vector3(0.0, y, 0.078), Vector3.ZERO, Vector3.ONE)
	# glabella frown line
	var gl := BoxMesh.new()
	gl.size = Vector3(0.008, 0.026, 0.010)
	R._add_mesh(head, gl, crease, Vector3(0.0, 1.733, 0.086), Vector3.ZERO, Vector3.ONE)
	for sgn in [-1.0, 1.0]:
		# brow ridge shading just under the grey brows
		var br := BoxMesh.new()
		br.size = Vector3(0.052, 0.008, 0.010)
		R._add_mesh(head, br, crease, Vector3(0.030 * sgn, 1.731, 0.080), Vector3(0, 0, 6.0 * sgn), Vector3.ONE)
		# eye bags
		var eb := SphereMesh.new()
		eb.radius = 0.021
		eb.height = 0.020
		R._add_mesh(head, eb, bag, Vector3(0.030 * sgn, 1.679, 0.070), Vector3.ZERO, Vector3(1.15, 0.55, 0.60))
		# cheekbone above the hollow
		var cb := SphereMesh.new()
		cb.radius = 0.024
		cb.height = 0.020
		R._add_mesh(head, cb, bone_hi, Vector3(0.049 * sgn, 1.697, 0.074), Vector3.ZERO, Vector3(0.95, 0.55, 0.55))
		# sunken cheek
		var ch := SphereMesh.new()
		ch.radius = 0.030
		ch.height = 0.026
		R._add_mesh(head, ch, hollow, Vector3(0.052 * sgn, 1.669, 0.060), Vector3.ZERO, Vector3(0.70, 1.10, 0.55))
		# hollow temple
		var tp := SphereMesh.new()
		tp.radius = 0.026
		tp.height = 0.022
		R._add_mesh(head, tp, hollow, Vector3(0.063 * sgn, 1.744, 0.044), Vector3.ZERO, Vector3(0.70, 1.0, 0.55))
		# nasolabial fold
		var nl := BoxMesh.new()
		nl.size = Vector3(0.008, 0.034, 0.008)
		R._add_mesh(head, nl, crease, Vector3(0.026 * sgn, 1.678, 0.086), Vector3(0, 0, -18.0 * sgn), Vector3.ONE)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	st.add_vertex(a); st.add_vertex(b); st.add_vertex(c)
	st.add_vertex(a); st.add_vertex(c); st.add_vertex(d)


static func _sash(torso: Node3D, R, cloth: Material) -> void:
	var pts := []
	var segs := 28
	for i in segs:
		var t: float = float(i) / float(segs - 1)
		var y: float = 1.552 - 0.520 * t
		var ang: float = deg_to_rad(60.0 - 104.0 * t)
		var r: float = 0.250 + 0.058 * t
		pts.append(Vector3(r * sin(ang), y, r * cos(ang) * 0.90))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := 0.056
	for i in pts.size() - 1:
		var p0: Vector3 = pts[i]
		var p1: Vector3 = pts[i + 1]
		var t0: Vector3 = (p1 - p0).normalized()
		var n0: Vector3 = Vector3(p0.x, 0.0, p0.z).normalized()
		var n1: Vector3 = Vector3(p1.x, 0.0, p1.z).normalized()
		var b0: Vector3 = n0.cross(t0).normalized()
		var b1: Vector3 = n1.cross(t0).normalized()
		var o0: Vector3 = p0 + n0 * 0.016
		var o1: Vector3 = p1 + n1 * 0.016
		var i0: Vector3 = p0 - n0 * 0.008
		var i1: Vector3 = p1 - n1 * 0.008
		_quad(st, o0 - b0 * half, o0 + b0 * half, o1 + b1 * half, o1 - b1 * half)
		_quad(st, o0 + b0 * half, i0 + b0 * half, i1 + b1 * half, o1 + b1 * half)
		_quad(st, o0 - b0 * half, i0 - b0 * half, i1 - b1 * half, o1 - b1 * half)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = cloth
	torso.add_child(mi)


static func _walk(n: Node, out: Array) -> void:
	out.append(n)
	for c in n.get_children():
		_walk(c, out)


static func _age_skin(body: Node) -> void:
	var all := []
	_walk(body, all)
	for n in all:
		if n is MeshInstance3D and str(n.name) == "SuperHero_Male":
			var mi: MeshInstance3D = n
			var mat = mi.mesh.surface_get_material(0)
			if mat is StandardMaterial3D:
				var m: StandardMaterial3D = mat.duplicate()
				var aged: Texture2D = load("res://assets/hero/T_Father_Skin.png")
				if aged != null:
					m.albedo_texture = aged
				m.albedo_color = Color(0.97, 0.95, 0.93)
				m.roughness = 0.96
				mi.material_override = m


static func _grey_brows(body: Node) -> void:
	var all := []
	_walk(body, all)
	for n in all:
		if n is MeshInstance3D and str(n.name) == "Eyebrows":
			var mi: MeshInstance3D = n
			var m := StandardMaterial3D.new()
			m.albedo_color = Color(0.40, 0.38, 0.35)
			m.roughness = 1.0
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			mi.material_override = m
