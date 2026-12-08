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
		var shade := 0.90 + 0.08 * sin(ph * TAU)
		for y in 8:
			img.set_pixel(x, y, Color(shade, shade * 0.995, shade * 0.965))
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.88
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
static func _lathe(profile: Array, a0: float, a1: float, segs: int, mat: Material, back_squash: float = 1.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := profile.size()
	for i in n - 1:
		var p0: Vector2 = profile[i]
		var p1: Vector2 = profile[i + 1]
		for s in segs:
			var t0: float = a0 + (a1 - a0) * float(s) / float(segs)
			var t1: float = a0 + (a1 - a0) * float(s + 1) / float(segs)
			var v00 := Vector3(p0.x * sin(t0), p0.y, p0.x * cos(t0))
			var v01 := Vector3(p0.x * sin(t1), p0.y, p0.x * cos(t1))
			var v10 := Vector3(p1.x * sin(t0), p1.y, p1.x * cos(t0))
			var v11 := Vector3(p1.x * sin(t1), p1.y, p1.x * cos(t1))
			if back_squash != 1.0:
				# the body is much shallower at the back than at the chest, so pull the rear
				# half of the shell in against the shoulder blades instead of standing off
				if v00.z < 0.0: v00.z *= back_squash
				if v01.z < 0.0: v01.z *= back_squash
				if v10.z < 0.0: v10.z *= back_squash
				if v11.z < 0.0: v11.z *= back_squash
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
			Vector2(0.098, 1.772), Vector2(0.104, 1.796), Vector2(0.110, 1.822),
			Vector2(0.114, 1.846),
		]
		_add_mesh(crown, _lathe(band_low, open, TAU - open, 40, cloth), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.96))
		# closed shell above the brow: bulge, then a rounded tip
		var dome := [
			Vector2(0.114, 1.838), Vector2(0.121, 1.874), Vector2(0.123, 1.908),
			Vector2(0.118, 1.944), Vector2(0.102, 1.978), Vector2(0.076, 2.008),
			Vector2(0.040, 2.028), Vector2(0.0, 2.038),
		]
		_add_mesh(crown, _lathe(dome, 0.0, TAU, 40, cloth), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.96))
		# back of the skull down to the nape, so the head reads closed from behind
		var nape := [Vector2(0.090, 1.600), Vector2(0.100, 1.680), Vector2(0.104, 1.775)]
		_add_mesh(crown, _lathe(nape, deg_to_rad(104.0), deg_to_rad(256.0), 22, cloth), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.97))
		# gold brow band following the head, plus a small uraeus at the centre of the brow
		var band := [Vector2(0.100, 1.776), Vector2(0.106, 1.800), Vector2(0.110, 1.820)]
		_add_mesh(crown, _lathe(band, open, TAU - open, 40, gold), gold, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.96))
		var cobra_body := CylinderMesh.new()
		cobra_body.top_radius = 0.008
		cobra_body.bottom_radius = 0.016
		cobra_body.height = 0.062
		cobra_body.radial_segments = 10
		_add_mesh(crown, cobra_body, gold, Vector3(0, 1.812, 0.098), Vector3(-14.0, 0, 0))
		var cobra_head := SphereMesh.new()
		cobra_head.radius = 0.021
		cobra_head.height = 0.030
		cobra_head.radial_segments = 12
		cobra_head.rings = 7
		_add_mesh(crown, cobra_head, gold, Vector3(0, 1.846, 0.092), Vector3.ZERO, Vector3(1.0, 1.0, 0.8))

	# ---- broad collar (wesekh): a wide flat sheet of beadwork lying on the chest and
	# shoulders, flaring out and down from the neck, with a gold rim at its edge.
	var collar := _mount(skel, "mixamorig_Spine2", Transform3D.IDENTITY)
	if collar != null:
		# a shallow dome that follows the chest: it grows out and down from the neck and
		# stops short of the shoulder joint, so it never cuts into the deltoid
		var disc := []
		var rx := 0.240
		var ry := 0.365
		var cy := 1.572
		for k in 8:
			var a: float = deg_to_rad(18.0 + (70.0 - 18.0) * float(k) / 7.0)
			disc.append(Vector2(rx * sin(a), cy - ry * (1.0 - cos(a))))
		var cm := _add_mesh(collar, _lathe(disc, 0.0, TAU, 44, beads, 0.78), beads, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.86))
		cm.name = "Collar"
		var last: Vector2 = disc[disc.size() - 1]
		var rim := [Vector2(last.x, last.y), Vector2(last.x + 0.016, last.y - 0.014), Vector2(last.x + 0.004, last.y - 0.028)]
		_add_mesh(collar, _lathe(rim, 0.0, TAU, 44, gold, 0.78), gold, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.86))
		# a narrow gold band where the collar meets the neck
		var neck_band := [Vector2(0.084, 1.560), Vector2(0.092, 1.540)]
		_add_mesh(collar, _lathe(neck_band, 0.0, TAU, 36, gold), gold, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.88))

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
