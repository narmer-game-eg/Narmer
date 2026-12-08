extends RefCounted

# Narmer's royal dress, fitted to the Quaternius Universal Base Character.
# Everything is authored in metres in the character's rest space (Y up, +Z forward,
# feet on y = 0) and then mounted on a bone, so the maths never has to deal with
# each bone's own axis convention.

const BONE_MAP := {
	"mixamorig_Head": "Head",
	"mixamorig_Neck": "neck_01",
	"mixamorig_Spine2": "spine_03",
	"mixamorig_Spine1": "spine_02",
	"mixamorig_Spine": "spine_01",
	"mixamorig_Hips": "pelvis",
	"mixamorig_LeftArm": "upperarm_l",
	"mixamorig_RightArm": "upperarm_r",
	"mixamorig_LeftForeArm": "lowerarm_l",
	"mixamorig_RightForeArm": "lowerarm_r",
	"mixamorig_LeftHand": "hand_l",
	"mixamorig_RightHand": "hand_r",
	"mixamorig_LeftFoot": "foot_l",
	"mixamorig_RightFoot": "foot_r",
}

static func _bone(skel: Skeleton3D, name: String) -> int:
	var i := skel.find_bone(name)
	if i >= 0:
		return i
	if BONE_MAP.has(name):
		return skel.find_bone(BONE_MAP[name])
	return -1

# mount a holder at world (rest space) transform w on the given bone
static func _mount(skel: Skeleton3D, bone: String, w: Transform3D) -> Node3D:
	var idx := _bone(skel, bone)
	if idx < 0:
		return null
	var ba := BoneAttachment3D.new()
	ba.bone_name = skel.get_bone_name(idx)
	skel.add_child(ba)
	var holder := Node3D.new()
	ba.add_child(holder)
	var rest: Transform3D = skel.get_bone_global_rest(idx)
	holder.transform = rest.affine_inverse() * w
	return holder

static func _linen() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.94, 0.93, 0.88)
	m.roughness = 0.92
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func _gold() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.86, 0.66, 0.24)
	m.metallic = 0.85
	m.roughness = 0.28
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func _stone() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.42, 0.41, 0.39)
	m.roughness = 0.95
	return m

static func _beads() -> StandardMaterial3D:
	# gold / lapis / turquoise rows, the colours of a broad collar
	var cols := [Color(0.85, 0.65, 0.22), Color(0.10, 0.16, 0.36), Color(0.10, 0.29, 0.22), Color(0.52, 0.28, 0.15)]
	var per := 3
	var rows: int = cols.size() * per
	var img := Image.create(24, rows, false, Image.FORMAT_RGB8)
	for y in rows:
		var c: Color = cols[int(float(y) / float(per)) % cols.size()]
		for x in 24:
			var d: float = 0.7 if x % 3 == 0 else 1.0
			img.set_pixel(x, y, Color(c.r * d, c.g * d, c.b * d))
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.metallic = 0.4
	m.roughness = 0.45
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func _crown_mat() -> StandardMaterial3D:
	# fine vertical folds in the white cloth so the crown is not a smooth cone
	var w := 192
	var img := Image.create(w, 8, false, Image.FORMAT_RGB8)
	for x in w:
		var ph := float(x % 24) / 24.0
		var shade := 0.78 + 0.085 * sin(ph * TAU)
		for y in 8:
			img.set_pixel(x, y, Color(shade * 0.94, shade * 0.925, shade * 0.87))
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.88
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func _red_mat() -> StandardMaterial3D:
	# the red half of the double crown: dull oxblood linen with the same fine folds
	var w := 160
	var img := Image.create(w, 8, false, Image.FORMAT_RGB8)
	for x in w:
		var ph := float(x % 20) / 20.0
		var shade := 0.82 + 0.16 * sin(ph * TAU)
		for y in 8:
			img.set_pixel(x, y, Color(0.34 * shade, 0.075 * shade, 0.062 * shade))
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func _pleats() -> StandardMaterial3D:
	var w := 128
	var img := Image.create(w, 8, false, Image.FORMAT_RGB8)
	for x in w:
		var ph: int = x % 8
		var c := Color(0.95, 0.94, 0.89)
		if ph < 2:
			c = Color(0.99, 0.98, 0.94)
		elif ph > 5:
			c = Color(0.80, 0.79, 0.74)
		for y in 8:
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func _tri(st: SurfaceTool, a: Vector3, ua: Vector2, b: Vector3, ub: Vector2, c: Vector3, uc: Vector2) -> void:
	st.set_uv(ua); st.add_vertex(a)
	st.set_uv(ub); st.add_vertex(b)
	st.set_uv(uc); st.add_vertex(c)

# surface of revolution around Y over an angle arc; t = 0 points at +Z (the face)
static func _lathe(profile: Array, a0: float, a1: float, segs: int, mat: Material, back_squash: float = 1.0, pleat_amp: float = 0.0, pleat_freq: int = 12, lean_pivot: float = 0.0, lean_slope: float = 0.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := profile.size()
	for i in n - 1:
		var p0: Vector2 = profile[i]
		var p1: Vector2 = profile[i + 1]
		for s in segs:
			var t0: float = a0 + (a1 - a0) * float(s) / float(segs)
			var t1: float = a0 + (a1 - a0) * float(s + 1) / float(segs)
			var r0: float = p0.x * (1.0 + pleat_amp * cos(pleat_freq * t0)) if pleat_amp > 0.0 else p0.x
			var r1: float = p0.x * (1.0 + pleat_amp * cos(pleat_freq * t1)) if pleat_amp > 0.0 else p0.x
			var r2: float = p1.x * (1.0 + pleat_amp * cos(pleat_freq * t0)) if pleat_amp > 0.0 else p1.x
			var r3: float = p1.x * (1.0 + pleat_amp * cos(pleat_freq * t1)) if pleat_amp > 0.0 else p1.x
			var v00 := Vector3(r0 * sin(t0), p0.y, r0 * cos(t0))
			var v01 := Vector3(r1 * sin(t1), p0.y, r1 * cos(t1))
			var v10 := Vector3(r2 * sin(t0), p1.y, r2 * cos(t0))
			var v11 := Vector3(r3 * sin(t1), p1.y, r3 * cos(t1))
			if back_squash != 1.0:
				# the body is much shallower at the back than at the chest, so pull the rear
				# half of the shell in against the shoulder blades instead of standing off
				if v00.z < 0.0: v00.z *= back_squash
				if v01.z < 0.0: v01.z *= back_squash
				if v10.z < 0.0: v10.z *= back_squash
				if v11.z < 0.0: v11.z *= back_squash
			if lean_slope != 0.0:
				# the White Crown tips back off the brow; shift each ring back in proportion to its height
				v00.z -= (v00.y - lean_pivot) * lean_slope
				v01.z -= (v01.y - lean_pivot) * lean_slope
				v10.z -= (v10.y - lean_pivot) * lean_slope
				v11.z -= (v11.y - lean_pivot) * lean_slope
			var u0 := float(s) / float(segs)
			var u1 := float(s + 1) / float(segs)
			var w0 := float(i) / float(n - 1)
			var w1 := float(i + 1) / float(n - 1)
			_tri(st, v00, Vector2(u0, w0), v10, Vector2(u0, w1), v01, Vector2(u1, w0))
			_tri(st, v01, Vector2(u1, w0), v10, Vector2(u0, w1), v11, Vector2(u1, w1))
	st.generate_normals()
	return st.commit()

static func _add_mesh(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	parent.add_child(mi)
	return mi

static func _cyl(r_top: float, r_bot: float, h: float, segs: int = 20) -> CylinderMesh:
	var m := CylinderMesh.new()
	m.top_radius = r_top
	m.bottom_radius = r_bot
	m.height = h
	m.radial_segments = segs
	m.rings = 1
	return m

static func build(skel: Skeleton3D, body: Node = null) -> Dictionary:
	var w := {"regalia": true, "crown": null, "mace": null}
	var linen := _linen()
	var gold := _gold()
	var beads := _beads()
	var pleat := _pleats()

	# ---- Hedjet: fitted to the skull, narrow at the brow, bulging above it, rounded tip
	var crown_w := Transform3D(Basis.IDENTITY, Vector3.ZERO)
	var crown := _mount(skel, "mixamorig_Head", crown_w)
	if crown != null:
		w["crown"] = crown
		var cloth := _crown_mat()
		var open := deg_to_rad(54.0)
		# sits on top of the skull, above the brow, hugging it rather than hooding the face
		var band_low := [
			Vector2(0.092, 1.784), Vector2(0.097, 1.804), Vector2(0.102, 1.824),
			Vector2(0.106, 1.844),
		]
		_add_mesh(crown, _lathe(band_low, open, TAU - open, 80, cloth, 1.0, 0.013, 20), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.96))
		# closed shell above the brow: bulge, then a rounded tip
		var dome := [
			Vector2(0.104, 1.832), Vector2(0.105, 1.866), Vector2(0.109, 1.900),
			Vector2(0.114, 1.932), Vector2(0.119, 1.964),
			Vector2(0.118, 1.996), Vector2(0.112, 2.030), Vector2(0.103, 2.060),
			Vector2(0.090, 2.090), Vector2(0.078, 2.112), Vector2(0.062, 2.130),
			Vector2(0.044, 2.144), Vector2(0.026, 2.153), Vector2(0.011, 2.158),
			Vector2(0.0, 2.160),
		]
		_add_mesh(crown, _lathe(dome, 0.0, TAU, 80, cloth, 1.0, 0.016, 20, 1.846, 0.0875), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.94))
		# back of the skull down to the nape, so the head reads closed from behind
		var nape := [Vector2(0.088, 1.610), Vector2(0.096, 1.690), Vector2(0.098, 1.786)]
		_add_mesh(crown, _lathe(nape, deg_to_rad(104.0), deg_to_rad(256.0), 40, cloth, 1.0, 0.012, 18), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.97))
		# nemes lappets: cloth from the band down past the ears, framing the face, so the
		# crown reads as cloth on a head rather than an open shell on a skull
		var lap := [
			Vector2(0.104, 1.850), Vector2(0.109, 1.798), Vector2(0.113, 1.746),
			Vector2(0.118, 1.696), Vector2(0.125, 1.648), Vector2(0.133, 1.600),
			Vector2(0.140, 1.558),
		]
		var red := _red_mat()
		for side in [1, -1]:
			var a0: float = deg_to_rad(34.0) * side
			var a1: float = deg_to_rad(104.0) * side
			_add_mesh(crown, _lathe(lap, a0, a1, 18, red, 1.0, 0.008, 9), red, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.98))
		# the red half of the double crown: a band of red cloth between the gold brow band
		# and the white crown above it
		var redband := [Vector2(0.106, 1.845), Vector2(0.109, 1.864), Vector2(0.110, 1.884), Vector2(0.109, 1.897)]
		_add_mesh(crown, _lathe(redband, 0.0, TAU, 72, red, 1.0, 0.009, 18), red, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.96))
		# gold brow band following the head, plus a small uraeus at the centre of the brow
		var band := [Vector2(0.096, 1.784), Vector2(0.104, 1.800), Vector2(0.109, 1.818), Vector2(0.109, 1.840), Vector2(0.104, 1.846)]
		_add_mesh(crown, _lathe(band, 0.0, TAU, 72, gold, 1.0, 0.006, 18), gold, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.96))
		var cobra_body := CylinderMesh.new()
		cobra_body.top_radius = 0.008
		cobra_body.bottom_radius = 0.016
		cobra_body.height = 0.062
		cobra_body.radial_segments = 10
		_add_mesh(crown, cobra_body, gold, Vector3(0, 1.820, 0.094), Vector3(-14.0, 0, 0))
		var cobra_head := SphereMesh.new()
		cobra_head.radius = 0.021
		cobra_head.height = 0.030
		cobra_head.radial_segments = 12
		cobra_head.rings = 7
		_add_mesh(crown, cobra_head, gold, Vector3(0, 1.852, 0.088), Vector3.ZERO, Vector3(1.0, 1.0, 0.8))

	# ---- the broad collar is out: it could not be made to sit on the back without either
	# floating off the shoulder blades or sinking into them. It comes back only as a real
	# garment mesh that follows the torso surface, never as a body of revolution.
	var collar = null

	# ---- kilt: white pleated linen from the belt to just above the knee
	var kilt := _mount(skel, "mixamorig_Hips", Transform3D(Basis.IDENTITY, Vector3(0, 0.81, 0.005)))
	if kilt != null:
		_add_mesh(kilt, _cyl(0.188, 0.300, 0.44, 28), pleat, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.82))
		# front apron panel
		var apron := BoxMesh.new()
		apron.size = Vector3(0.17, 0.40, 0.02)
		_add_mesh(kilt, apron, gold, Vector3(0, -0.02, 0.175), Vector3(-4.0, 0, 0), Vector3(1.0, 1.0, 1.0))
		var inner := BoxMesh.new()
		inner.size = Vector3(0.13, 0.36, 0.022)
		_add_mesh(kilt, inner, pleat, Vector3(0, -0.02, 0.183), Vector3(-4.0, 0, 0))

	# ---- belt
	var belt := _mount(skel, "mixamorig_Hips", Transform3D(Basis.IDENTITY, Vector3(0, 1.015, 0.005)))
	if belt != null:
		_add_mesh(belt, _cyl(0.202, 0.202, 0.085, 28), gold, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.82))
		var buckle := BoxMesh.new()
		buckle.size = Vector3(0.10, 0.10, 0.03)
		_add_mesh(belt, buckle, gold, Vector3(0, 0, 0.168))

	# ---- armlets and wrist bands
	for side in [["mixamorig_LeftArm", 1.0], ["mixamorig_RightArm", -1.0]]:
		var s: float = side[1]
		var arm := _mount(skel, side[0], Transform3D(Basis.IDENTITY, Vector3(s * 0.30, 1.4555, -0.066)))
		if arm != null:
			_add_mesh(arm, _cyl(0.064, 0.064, 0.062, 18), gold, Vector3.ZERO, Vector3(0, 0, 90))
	for side in [["mixamorig_LeftForeArm", 1.0], ["mixamorig_RightForeArm", -1.0]]:
		var s2: float = side[1]
		var wr := _mount(skel, side[0], Transform3D(Basis.IDENTITY, Vector3(s2 * 0.645, 1.4555, -0.070)))
		if wr != null:
			_add_mesh(wr, _cyl(0.050, 0.050, 0.048, 16), gold, Vector3.ZERO, Vector3(0, 0, 90))

	# ---- sandals
	for side in [["mixamorig_LeftFoot", 0.114305], ["mixamorig_RightFoot", -0.114305]]:
		var fx: float = side[1]
		var ft := _mount(skel, side[0], Transform3D(Basis.IDENTITY, Vector3.ZERO))
		if ft != null:
			var sole := BoxMesh.new()
			sole.size = Vector3(0.105, 0.022, 0.26)
			_add_mesh(ft, sole, _stone(), Vector3(fx, 0.010, 0.012))
			for zz in [0.055, 0.115]:
				var strap := BoxMesh.new()
				strap.size = Vector3(0.115, 0.020, 0.030)
				_add_mesh(ft, strap, gold, Vector3(fx, 0.062, zz))
			var heel := BoxMesh.new()
			heel.size = Vector3(0.110, 0.022, 0.030)
			_add_mesh(ft, heel, gold, Vector3(fx, 0.070, -0.085))

	return w

static func set_disguised(w: Dictionary, on: bool) -> void:
	# a commoner keeps the kilt; the crown and the mace come off
	if w.has("crown") and w["crown"] != null and is_instance_valid(w["crown"]):
		w["crown"].visible = not on
	if w.has("mace") and w["mace"] != null and is_instance_valid(w["mace"]):
		var mi: MeshInstance3D = w["mace"]
		var holder := mi.get_parent()
		if holder != null:
			holder.visible = not on
