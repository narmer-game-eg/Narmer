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


static func _darken_hair(n: Node) -> void:
	# the base body's eyebrows use the grey-white hair material; the king's are black
	if n == null:
		return
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var mesh := mi.mesh
		if mesh != null:
			for s in mesh.get_surface_count():
				var m = mesh.surface_get_material(s)
				if m == null:
					continue
				var is_hair := String(m.resource_name).find("Hair") >= 0
				if not is_hair and m is StandardMaterial3D:
					var t = (m as StandardMaterial3D).albedo_texture
					if t != null and String(t.resource_path).find("Hair") >= 0:
						is_hair = true
				if is_hair:
					var nm := StandardMaterial3D.new()
					if m is StandardMaterial3D and (m as StandardMaterial3D).albedo_texture != null:
						nm.albedo_texture = (m as StandardMaterial3D).albedo_texture
					nm.albedo_color = Color(0.055, 0.045, 0.040)
					nm.roughness = 0.88
					mi.set_surface_override_material(s, nm)
	for c in n.get_children():
		_darken_hair(c)

static func build(skel: Skeleton3D, body: Node = null) -> Dictionary:
	var w := {"regalia": true, "crown": null, "mace": null, "beard_a": null, "beard_b": null}
	_darken_hair(body)
	var linen := _linen()
	var linen2 := _linen()
	linen2.albedo_color = Color(0.84, 0.82, 0.74)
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
			Vector2(0.086, 1.782), Vector2(0.090, 1.802), Vector2(0.093, 1.822),
			Vector2(0.093, 1.842),
		]
		_add_mesh(crown, _lathe(band_low, open, TAU - open, 80, cloth, 1.0, 0.013, 20), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.96))
		# Hedjet proportions against the head (head 1.585-1.810, 0.225 tall):
		# 0.19 across at the band, pinched to 0.17 just above it, swelled to 0.26 at
		# two thirds up, top 0.28 above the band, blunt dome
		# narrowed: the widest point was 26 cm across, a pouf wider than the head; now 21 cm,
		# and the first ring starts inside the gold band instead of on top of it, which is
		# what produced the sawtooth of white teeth along the join
		var dome := [
			Vector2(0.086, 1.844), Vector2(0.080, 1.862), Vector2(0.079, 1.878),
			Vector2(0.082, 1.898), Vector2(0.089, 1.922), Vector2(0.099, 1.950),
			Vector2(0.107, 1.982), Vector2(0.112, 2.014),
			Vector2(0.115, 2.044),
			Vector2(0.113, 2.070), Vector2(0.106, 2.092), Vector2(0.095, 2.108),
			Vector2(0.078, 2.118), Vector2(0.055, 2.122), Vector2(0.028, 2.124),
			Vector2(0.0, 2.125),
		]
		_add_mesh(crown, _lathe(dome, 0.0, TAU, 80, cloth, 1.0, 0.016, 20, 1.852, 0.080), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.94))
		# back of the skull down to the nape, so the head reads closed from behind
		var nape := [Vector2(0.088, 1.610), Vector2(0.096, 1.690), Vector2(0.098, 1.786)]
		_add_mesh(crown, _lathe(nape, deg_to_rad(104.0), deg_to_rad(256.0), 40, cloth, 1.0, 0.012, 18), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.97))
		# nemes lappets: cloth from the band down past the ears, framing the face, so the
		# crown reads as cloth on a head rather than an open shell on a skull
		# one closed cross-section, down the outside and back up the inside, so the cloth has
		# real thickness and an edge instead of reading as a flat board
		var lap := [
			Vector2(0.092, 1.845), Vector2(0.103, 1.800), Vector2(0.112, 1.762),
			Vector2(0.118, 1.728), Vector2(0.121, 1.702), Vector2(0.122, 1.684),
			Vector2(0.110, 1.688), Vector2(0.109, 1.708), Vector2(0.106, 1.734),
			Vector2(0.100, 1.766), Vector2(0.091, 1.802), Vector2(0.080, 1.845),
		]
		for side in [1, -1]:
			var a0: float = deg_to_rad(76.0) * side
			var a1: float = deg_to_rad(132.0) * side
			_add_mesh(crown, _lathe(lap, a0, a1, 14, cloth, 1.0, 0.006, 7), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.98))
		# gold brow band following the head, plus a small uraeus at the centre of the brow
		var band := [Vector2(0.090, 1.784), Vector2(0.098, 1.800), Vector2(0.101, 1.818), Vector2(0.100, 1.838), Vector2(0.099, 1.846)]
		_add_mesh(crown, _lathe(band, 0.0, TAU, 80, gold, 1.0, 0.006, 18), gold, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.96))

		# ---- beard options, both hung on the head so they follow it
		var hair := StandardMaterial3D.new()
		hair.albedo_color = Color(0.055, 0.045, 0.040)
		hair.roughness = 0.92
		var beard_gold := gold
		# A: the royal false beard, long, narrow and braided, with a gold band at the chin
		var fa := [
			Vector2(0.020, 1.604), Vector2(0.023, 1.594), Vector2(0.019, 1.582),
			Vector2(0.022, 1.570), Vector2(0.018, 1.558), Vector2(0.021, 1.546),
			Vector2(0.017, 1.534), Vector2(0.019, 1.522), Vector2(0.015, 1.510),
			Vector2(0.016, 1.498), Vector2(0.011, 1.486), Vector2(0.0, 1.478),
		]
		var beard_a := Node3D.new()
		beard_a.name = "BeardA"
		crown.add_child(beard_a)
		_add_mesh(beard_a, _lathe(fa, 0.0, TAU, 24, hair, 1.0, 0.010, 6), hair, Vector3(0, 0, 0.062), Vector3(-8.0, 0, 0), Vector3.ONE)
		var fb := CylinderMesh.new()
		fb.top_radius = 0.025
		fb.bottom_radius = 0.022
		fb.height = 0.016
		fb.radial_segments = 20
		_add_mesh(beard_a, fb, beard_gold, Vector3(0, 1.602, 0.062), Vector3(-8.0, 0, 0), Vector3.ONE)
		beard_a.visible = false
		w["beard_a"] = beard_a
		# B: a short trimmed beard on the jaw, chin and cheeks, mouth left clear
		var beard_b := Node3D.new()
		beard_b.name = "BeardB"
		crown.add_child(beard_b)
		# a trimmed beard: a chain of small dark blocks following the jaw from ear to ear,
		# sitting just proud of the skin so it reads as hair on the jaw, mouth left clear
		var segs := 13
		for i in segs:
			var a: float = deg_to_rad(-88.0 + 176.0 * float(i) / float(segs - 1))
			var px: float = 0.058 * sin(a)
			var pz: float = 0.054 * cos(a) + 0.014
			var py: float = 1.610 + 0.028 * absf(sin(a)) + 0.008 * cos(a)
			var bm := BoxMesh.new()
			bm.size = Vector3(0.019, 0.032, 0.013)
			_add_mesh(beard_b, bm, hair, Vector3(px, py, pz), Vector3(0, rad_to_deg(a), 0), Vector3.ONE)
		# a little more under the chin so it is a beard, not a strap
		var chin_box := BoxMesh.new()
		chin_box.size = Vector3(0.052, 0.032, 0.028)
		_add_mesh(beard_b, chin_box, hair, Vector3(0, 1.598, 0.034), Vector3.ZERO, Vector3.ONE)
		beard_b.visible = false
		w["beard_b"] = beard_b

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
		# the kilt pivots at the belt and swings its hem, so the linen moves with the stride
		# instead of travelling as a rigid cone
		kilt.set_script(load("res://scripts/cloth_sway.gd"))
		# front apron panel
		var apron := BoxMesh.new()
		apron.size = Vector3(0.17, 0.40, 0.02)
		_add_mesh(kilt, apron, gold, Vector3(0, -0.02, 0.175), Vector3(-4.0, 0, 0), Vector3(1.0, 1.0, 1.0))
		var inner := BoxMesh.new()
		inner.size = Vector3(0.13, 0.36, 0.022)
		_add_mesh(kilt, inner, pleat, Vector3(0, -0.02, 0.183), Vector3(-4.0, 0, 0))
		# handed out so a cast member can wear the kilt in its own colour and length; the
		# player's own kilt is untouched by that
		w["kilt"] = kilt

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

	# ---- the merchant's tunic: only shown in disguise. Teti tells him "your clothes are a
	# trader's clothes", so the disguise has to be clothes, not just a missing crown.
	# hung off the hips, on the same bone as the kilt: mounted on the spine it swung against a
	# kilt that swings on the pelvis, and the two hems crossed in the stride, which read as two
	# pieces of cloth instead of one garment
	var tunic := _mount(skel, "mixamorig_Hips", Transform3D(Basis.IDENTITY, Vector3(0, 1.10, 0.0)))
	if tunic != null:
		_add_mesh(tunic, _cyl(0.215, 0.262, 0.66, 24), linen, Vector3(0, 0.0, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.86))
		# a hem band and a shoulder seam so it is a garment and not a tube
		_add_mesh(tunic, _cyl(0.265, 0.269, 0.05, 24), linen2, Vector3(0, -0.33, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.86))
		_add_mesh(tunic, _cyl(0.218, 0.222, 0.045, 24), linen2, Vector3(0, 0.31, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.86))
		# the hem swings with the stride like the kilt, but less: it is a heavier cloth
		tunic.set_script(load("res://scripts/cloth_sway.gd"))
		tunic.set("swing", 0.030)
		tunic.set("roll", 0.018)
		tunic.visible = false
		w["tunic"] = tunic
	# short sleeves over the upper arms
	var sleeves: Array = []
	for side in [["mixamorig_LeftArm", 1.0], ["mixamorig_RightArm", -1.0]]:
		var s3: float = side[1]
		var sl := _mount(skel, side[0], Transform3D(Basis.IDENTITY, Vector3(s3 * 0.30, 1.4555, -0.066)))
		if sl != null:
			_add_mesh(sl, _cyl(0.075, 0.082, 0.17, 18), linen, Vector3.ZERO, Vector3(0, 0, 90), Vector3(1.0, 1.0, 1.0))
			sl.visible = false
			sleeves.append(sl)
	w["sleeves"] = sleeves

	# ---- sandals removed: the flat gold slats read as plates under the foot, so the king
	# stays barefoot as approved. A shaped sole with real straps over the foot is a later
	# modelling pass, for him and for any character that needs feet.
	return w

static func set_disguised(w: Dictionary, on: bool) -> void:
	# a commoner keeps the kilt; the crown and the mace come off and a trader's tunic goes on
	if w.has("tunic") and w["tunic"] != null and is_instance_valid(w["tunic"]):
		w["tunic"].visible = on
	if w.has("sleeves"):
		for sl in w["sleeves"]:
			if sl != null and is_instance_valid(sl):
				sl.visible = on
	if w.has("crown") and w["crown"] != null and is_instance_valid(w["crown"]):
		w["crown"].visible = not on
	if w.has("mace") and w["mace"] != null and is_instance_valid(w["mace"]):
		var mi: MeshInstance3D = w["mace"]
		var holder := mi.get_parent()
		if holder != null:
			holder.visible = not on
