extends RefCounted

# Builds Egyptian dress on top of the imported humanoid rig, attached to bones.

static func _mat(col: Color, rough: float, metal: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m

static func _disc(img: Image, cx: int, cy: int, rx: int, ry: int, col: Color) -> void:
	for y in range(max(0, cy - ry), min(img.get_height(), cy + ry + 1)):
		for x in range(max(0, cx - rx), min(img.get_width(), cx + rx + 1)):
			var dx: float = float(x - cx) / float(max(rx, 1))
			var dy: float = float(y - cy) / float(max(ry, 1))
			if dx * dx + dy * dy <= 1.0:
				img.set_pixel(x, y, col)

static func _head_sphere(radius: float, segs: int, rings: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rings:
		var v0: float = float(i) / float(rings)
		var v1: float = float(i + 1) / float(rings)
		var t0: float = v0 * PI
		var t1: float = v1 * PI
		for j in segs:
			var u0: float = float(j) / float(segs)
			var u1: float = float(j + 1) / float(segs)
			var p00 := _sp(t0, u0, radius)
			var p01 := _sp(t0, u1, radius)
			var p10 := _sp(t1, u0, radius)
			var p11 := _sp(t1, u1, radius)
			var uv00 := Vector2(u0, v0)
			var uv01 := Vector2(u1, v0)
			var uv10 := Vector2(u0, v1)
			var uv11 := Vector2(u1, v1)
			_tri(st, p00, uv00, p10, uv10, p01, uv01)
			_tri(st, p01, uv01, p10, uv10, p11, uv11)
	st.generate_normals()
	return st.commit()

static func _head_cap(radius: float, segs: int, rings: int, tmax: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rings:
		var t0: float = tmax * (float(i) / float(rings))
		var t1: float = tmax * (float(i + 1) / float(rings))
		for j in segs:
			var u0: float = float(j) / float(segs)
			var u1: float = float(j + 1) / float(segs)
			var p00 := _sp(t0, u0, radius)
			var p01 := _sp(t0, u1, radius)
			var p10 := _sp(t1, u0, radius)
			var p11 := _sp(t1, u1, radius)
			_tri(st, p00, Vector2(u0, 0), p10, Vector2(u0, 1), p01, Vector2(u1, 0))
			_tri(st, p01, Vector2(u1, 0), p10, Vector2(u0, 1), p11, Vector2(u1, 1))
	st.generate_normals()
	return st.commit()

static func _sp(theta: float, u: float, r: float) -> Vector3:
	var phi: float = (u - 0.5) * TAU
	return Vector3(sin(theta) * sin(phi) * r, cos(theta) * r, -sin(theta) * cos(phi) * r)

static func _tri(st: SurfaceTool, a: Vector3, ua: Vector2, b: Vector3, ub: Vector2, c: Vector3, uc: Vector2) -> void:
	st.set_uv(ua)
	st.add_vertex(a)
	st.set_uv(ub)
	st.add_vertex(b)
	st.set_uv(uc)
	st.add_vertex(c)

static func _face_mat() -> StandardMaterial3D:
	var img := Image.create(512, 256, false, Image.FORMAT_RGB8)
	img.fill(Color(0.47, 0.31, 0.21))
	# u = 0.5 is the front of the head, v = 0 the crown
	var cx := 256
	_disc(img, cx, 122, 66, 60, Color(0.52, 0.35, 0.24))
	_disc(img, cx, 112, 14, 26, Color(0.55, 0.37, 0.26))
	for off in [-32, 32]:
		# kohl line sweeping out to the temple
		var sx: int = 1 if off > 0 else -1
		for k in 26:
			var px: int = cx + off + sx * (10 + k)
			var py: int = 112 - int(float(k) * 0.35)
			if px >= 0 and px < 512:
				img.set_pixel(px, py, Color(0.10, 0.07, 0.05))
				if py + 1 < 256:
					img.set_pixel(px, py + 1, Color(0.10, 0.07, 0.05))
		_disc(img, cx + off, 96, 23, 7, Color(0.13, 0.09, 0.06))
		_disc(img, cx + off, 112, 19, 10, Color(0.90, 0.87, 0.81))
		_disc(img, cx + off, 112, 9, 9, Color(0.30, 0.20, 0.13))
		_disc(img, cx + off, 112, 4, 4, Color(0.05, 0.04, 0.03))
	_disc(img, cx, 140, 27, 5, Color(0.26, 0.13, 0.11))
	_disc(img, cx, 146, 20, 6, Color(0.58, 0.35, 0.28))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.72
	return m

static func _stripe_mat(c1: Color, c2: Color, bands: int) -> StandardMaterial3D:
	var img := Image.create(8, 256, false, Image.FORMAT_RGB8)
	var rows: int = max(2, bands)
	for y in 256:
		var t: int = int(float(y) / 256.0 * float(rows))
		var col: Color = c1 if t % 2 == 0 else c2
		for x in 8:
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.78
	return m

const BONE_MAP := {
	"mixamorig_Hips": "pelvis",
	"mixamorig_Spine": "spine_01",
	"mixamorig_Spine1": "spine_02",
	"mixamorig_Spine2": "spine_03",
	"mixamorig_Neck": "neck_01",
	"mixamorig_Head": "Head",
	"mixamorig_LeftShoulder": "clavicle_l",
	"mixamorig_RightShoulder": "clavicle_r",
	"mixamorig_LeftArm": "upperarm_l",
	"mixamorig_LeftForeArm": "lowerarm_l",
	"mixamorig_LeftHand": "hand_l",
	"mixamorig_RightArm": "upperarm_r",
	"mixamorig_RightForeArm": "lowerarm_r",
	"mixamorig_RightHand": "hand_r",
	"mixamorig_LeftUpLeg": "thigh_l",
	"mixamorig_LeftLeg": "calf_l",
	"mixamorig_LeftFoot": "foot_l",
	"mixamorig_RightUpLeg": "thigh_r",
	"mixamorig_RightLeg": "calf_r",
	"mixamorig_RightFoot": "foot_r",
}

static func _bone(skel: Skeleton3D, name: String) -> int:
	var i := skel.find_bone(name)
	if i >= 0:
		return i
	if BONE_MAP.has(name):
		return skel.find_bone(BONE_MAP[name])
	return -1

static func _attach(skel: Skeleton3D, bone: String, n: Node3D) -> bool:
	var idx := _bone(skel, bone)
	if idx < 0:
		return false
	var ba := BoneAttachment3D.new()
	ba.bone_name = skel.get_bone_name(idx)
	skel.add_child(ba)
	ba.add_child(n)
	return true

static func _bands_mat(cols: Array, per: int) -> StandardMaterial3D:
	# horizontal bead rows: each colour gets `per` pixel rows, repeating down the cylinder
	var rows: int = cols.size() * per
	var img := Image.create(16, rows, false, Image.FORMAT_RGB8)
	for y in rows:
		var c: Color = cols[int(float(y) / float(per)) % cols.size()]
		for x in 16:
			# bead gaps: darken every fourth column so the rows read as beads
			var d: float = 0.72 if x % 4 == 0 else 1.0
			img.set_pixel(x, y, Color(c.r * d, c.g * d, c.b * d))
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.45
	m.metallic = 0.35
	m.texture_repeat = true
	return m

static func _pleat_mat(a: Color, b: Color, pleats: int) -> StandardMaterial3D:
	# fine vertical pleats around the kilt, light and shadow side by side
	var w: int = pleats * 4
	var img := Image.create(w, 8, false, Image.FORMAT_RGB8)
	for x in w:
		var ph: int = x % 4
		var c: Color = a if ph < 2 else b
		if ph == 0:
			c = c.lerp(b, 0.4)
		for y in 8:
			img.set_pixel(x, y, c)
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.9
	return m

static func _limb(parent: Node3D, a: Vector3, b: Vector3, r_a: float, r_b: float, mat: Material) -> void:
	# a segment that runs from joint a to joint b in a world-aligned frame, so the two ends
	# land exactly on the joints and the limb cannot come apart at the knee or ankle
	var d: Vector3 = b - a
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.height = d.length()
	cm.top_radius = r_b
	cm.bottom_radius = r_a
	cm.radial_segments = 16
	mi.mesh = cm
	mi.material_override = mat
	mi.transform = Transform3D(Basis(Quaternion(Vector3.UP, d.normalized())), (a + b) * 0.5)
	parent.add_child(mi)

static func _joint(parent: Node3D, at: Vector3, r: float, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 1.7
	sm.radial_segments = 14
	sm.rings = 8
	mi.mesh = sm
	mi.material_override = mat
	mi.position = at
	parent.add_child(mi)

static func _hood_mesh(radius: float, segs: int, rings: int, cut_z: float) -> ArrayMesh:
	# a sphere with an oval opening cut out of the front, so the headdress covers the crown,
	# the sides and the whole back while the face shows through
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rings:
		var t0: float = PI * (float(i) / float(rings))
		var t1: float = PI * (float(i + 1) / float(rings))
		for j in segs:
			var u0: float = float(j) / float(segs)
			var u1: float = float(j + 1) / float(segs)
			var p00 := _sp(t0, u0, radius)
			var p01 := _sp(t0, u1, radius)
			var p10 := _sp(t1, u0, radius)
			var p11 := _sp(t1, u1, radius)
			var d: Vector3 = ((p00 + p01 + p10 + p11) * 0.25).normalized()
			if d.z < cut_z and d.y < 0.74 and d.y > -0.86:
				continue
			_tri(st, p00, Vector2(u0, 0), p10, Vector2(u0, 1), p01, Vector2(u1, 0))
			_tri(st, p01, Vector2(u1, 0), p10, Vector2(u0, 1), p11, Vector2(u1, 1))
	st.generate_normals()
	return st.commit()

static func _box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

static func _cyl(parent: Node3D, pos: Vector3, r_top: float, r_bot: float, h: float, mat: Material, segs: int = 16) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = segs
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

static func _skirt(parent: Node3D, pos: Vector3, r_top: float, r_bot: float, h: float,
		mat: Material, in_mat: Material, segs: int = 36, folds: int = 18, amp: float = 1.8) -> Node3D:
	# a kilt that hangs like cloth: the radius ripples into folds that deepen toward the hem, the
	# hem itself dips between the folds instead of cutting a clean circle, and a second skin sits
	# just inside so the cloth has a thickness and an inside.
	var root := Node3D.new()
	root.position = pos
	parent.add_child(root)
	var rings := 6
	for layer in 2:
		# the inner skin sits 2.2 cm in, not 1.1: at 1.1 the fold valleys were deep enough to
		# let it show through the outer cloth as a dark tear low on the right
		var inset: float = 0.0 if layer == 0 else -2.2
		var verts := PackedVector3Array()
		var idx := PackedInt32Array()
		for i in rings + 1:
			var t := float(i) / float(rings)
			for j in segs:
				var th := TAU * float(j) / float(segs)
				var r: float = lerpf(r_top, r_bot, t) + amp * sin(folds * th) * pow(t, 1.25) + inset
				var droop: float = amp * 0.85 * maxf(0.0, sin(folds * th + 0.7)) * t * t
				var y: float = h * 0.5 - h * t - droop + (0.0 if layer == 0 else 0.35)
				verts.append(Vector3(r * cos(th), y, r * sin(th)))
		for i in rings:
			for j in segs:
				var a := i * segs + j
				var b := i * segs + (j + 1) % segs
				var c := (i + 1) * segs + (j + 1) % segs
				var e := (i + 1) * segs + j
				if layer == 0:
					idx.append_array([a, b, c, a, c, e])
				else:
					idx.append_array([a, c, b, a, e, c])
		var mesh := ArrayMesh.new()
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = verts
		arr[Mesh.ARRAY_INDEX] = idx
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat if layer == 0 else in_mat
		root.add_child(mi)
	return root

static func _hide_meshes(n: Node) -> void:
	if n is MeshInstance3D:
		(n as MeshInstance3D).visible = false
		return
	for c in n.get_children():
		_hide_meshes(c)

static func _skin_all(n: Node, m: Material) -> void:
	if n is MeshInstance3D:
		(n as MeshInstance3D).material_override = m
	for c in n.get_children():
		_skin_all(c, m)

static func build(skel: Skeleton3D, body: Node = null) -> Dictionary:
	var wardrobe := {"royal": [], "common": []}
	var coarse := _mat(Color(0.74, 0.67, 0.50), 0.96, 0.0)
	var coarse_dark := _mat(Color(0.48, 0.41, 0.29), 0.96, 0.0)
	var linen := _mat(Color(0.90, 0.87, 0.78), 0.92, 0.0)
	var linen_dark := _mat(Color(0.80, 0.76, 0.66), 0.92, 0.0)
	var pleat := _pleat_mat(Color(0.96, 0.93, 0.84), Color(0.80, 0.76, 0.64), 36)
	var pleat_apron := _pleat_mat(Color(0.97, 0.94, 0.86), Color(0.82, 0.78, 0.66), 10)
	var bead_cols := [Color(0.80, 0.62, 0.26), Color(0.10, 0.30, 0.50), Color(0.62, 0.14, 0.10), Color(0.16, 0.55, 0.50)]
	var beads := _bands_mat(bead_cols, 3)
	var lapis := _mat(Color(0.10, 0.22, 0.52), 0.35, 0.2)
	var gold := _mat(Color(0.80, 0.62, 0.26), 0.34, 0.75)
	var blue := _mat(Color(0.10, 0.21, 0.38), 0.62, 0.0)
	var red := _mat(Color(0.45, 0.11, 0.09), 0.75, 0.0)

	# the placeholder mesh is a lumpy soldier body; hide it and build the figure from primitives
	if body != null:
		_skin_all(body, _mat(Color(0.47, 0.31, 0.21), 0.66, 0.0))
		_hide_meshes(body)
	var body_skin := _mat(Color(0.47, 0.31, 0.21), 0.70, 0.0)
	var torso := Node3D.new()
	if _attach(skel, "mixamorig_Spine", torso):
		# chest wide at the shoulders, narrowing to the waist, then the belly
		_cyl(torso, Vector3(0, 19.0, 0), 12.6, 15.2, 24.0, body_skin, 14)
		# clavicle yoke so the shoulders stay connected to the chest when the collar is off
		var yoke := _cyl(torso, Vector3(0, 26.0, 0), 7.2, 7.2, 37.0, body_skin, 12)
		yoke.rotation_degrees = Vector3(0, 0, 90)
		_cyl(torso, Vector3(0, 1.0, 0), 15.0, 15.2, 16.0, body_skin, 14)
		_cyl(torso, Vector3(0, -9.0, 0), 15.2, 16.2, 8.0, body_skin, 14)
	for side in [["mixamorig_LeftArm"], ["mixamorig_RightArm"]]:
		var ua := Node3D.new()
		if _attach(skel, side[0], ua):
			var sp := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 6.8
			sm.height = 13.6
			sm.radial_segments = 12
			sm.rings = 7
			sp.mesh = sm
			sp.material_override = body_skin
			sp.position = Vector3(0, 2.4, 0)
			ua.add_child(sp)
			_cyl(ua, Vector3(0, 12.0, 0), 6.2, 5.6, 26.0, body_skin, 10)
	# hands: palm, four fingers and a thumb, so they read as hands rather than stubs
	for side in [["mixamorig_LeftHand"], ["mixamorig_RightHand"]]:
		var hd := Node3D.new()
		if _attach(skel, side[0], hd):
			# thumb side: whichever local X points back toward the body
			var bi := skel.find_bone(side[0])
			var gr: Transform3D = skel.get_bone_global_rest(bi)
			var to_body := Vector3(-gr.origin.x, 0.0, -gr.origin.z).normalized()
			var sgn: float = 1.0 if gr.basis.x.normalized().dot(to_body) >= 0.0 else -1.0
			_box(hd, Vector3(0, 4.4, 0), Vector3(8.4, 9.4, 4.6), body_skin)
			var fx := [-3.05, -1.02, 1.02, 3.05]
			var fl := [6.2, 7.4, 7.2, 5.8]
			for k in 4:
				_box(hd, Vector3(fx[k], 9.1 + fl[k] * 0.5, 0.15), Vector3(1.85, fl[k], 3.9), body_skin)
			var th := _box(hd, Vector3(sgn * 4.4, 3.6, 1.0), Vector3(2.3, 6.2, 3.2), body_skin)
			th.rotation_degrees = Vector3(0, 0, sgn * 34.0)
	# joint spheres at every pivot so the limbs stay continuous when they bend
	for jb in [["mixamorig_LeftForeArm", 6.1], ["mixamorig_RightForeArm", 6.1],
			["mixamorig_LeftLeg", 6.3], ["mixamorig_RightLeg", 6.3],
			["mixamorig_LeftUpLeg", 7.6], ["mixamorig_RightUpLeg", 7.6],
			["mixamorig_LeftHand", 4.9], ["mixamorig_RightHand", 4.9],
			["mixamorig_LeftFoot", 5.3], ["mixamorig_RightFoot", 5.3]]:
		var jn := Node3D.new()
		if _attach(skel, jb[0], jn):
			var jm := SphereMesh.new()
			jm.radius = jb[1]
			jm.height = float(jb[1]) * 2.0
			jm.radial_segments = 12
			jm.rings = 7
			var js := MeshInstance3D.new()
			js.mesh = jm
			js.material_override = body_skin
			jn.add_child(js)
			# a short band across the elbow or knee hides the seam between the two segments
			if jb[0].ends_with("ForeArm") or (jb[0].ends_with("Leg") and not jb[0].ends_with("UpLeg")):
				var jc := CylinderMesh.new()
				jc.top_radius = float(jb[1]) * 1.02
				jc.bottom_radius = float(jb[1]) * 1.02
				jc.height = float(jb[1]) * 1.5
				jc.radial_segments = 12
				var jb2 := MeshInstance3D.new()
				jb2.mesh = jc
				jb2.material_override = body_skin
				jn.add_child(jb2)
	# waist: the hips node carries a cylinder up to the ribs so no gap shows above the belt
	var waist := Node3D.new()
	if _attach(skel, "mixamorig_Hips", waist):
		_cyl(waist, Vector3(0, 11.0, 1.0), 13.6, 15.4, 26.0, body_skin, 16)
	# shoulder yoke and chest: one horizontal bar across both shoulder joints and a wide
	# ellipsoid on the ribs, so the arms hang from the body instead of floating beside it
	var yoke := Node3D.new()
	if _attach(skel, "mixamorig_Spine2", yoke):
		var bar := _cyl(yoke, Vector3(0, 8.6, 3.0), 5.6, 5.6, 43.0, body_skin, 14)
		bar.rotation.z = PI * 0.5
		var rib := MeshInstance3D.new()
		var rs := SphereMesh.new()
		rs.radius = 1.0
		rs.height = 2.0
		rs.radial_segments = 20
		rs.rings = 10
		rib.mesh = rs
		rib.material_override = body_skin
		rib.position = Vector3(0, 3.0, 3.0)
		rib.scale = Vector3(18.5, 15.0, 11.5)
		yoke.add_child(rib)
	var neck := Node3D.new()
	if _attach(skel, "mixamorig_Neck", neck):
		_cyl(neck, Vector3(0, 3.5, 0), 5.6, 7.6, 21.0, body_skin, 12)

	var hips := Node3D.new()
	if _attach(skel, "mixamorig_Hips", hips):
		# the kilt is a rigid cone on the hips, so it has to be wide enough that a
		# swinging thigh never breaks through the cloth
		_skirt(hips, Vector3(0, -14.5, 0), 17.8, 28.0, 35.0, pleat, linen_dark, 36, 18, 1.9)
		_cyl(hips, Vector3(0, 2.0, 0.0), 19.6, 19.6, 9.0, gold, 24)
		_box(hips, Vector3(0, -2.0, -17.5), Vector3(12.0, 14.0, 4.0), gold)
		# pleated apron panel down the front of the kilt
		var apron := _box(hips, Vector3(0, -16.0, -22.0), Vector3(15.0, 32.0, 4.0), pleat_apron)
		apron.rotation.x = 0.16
		for ex in [-7.6, 7.6]:
			var edge := _box(hips, Vector3(ex, -16.0, -22.0), Vector3(1.4, 32.5, 4.6), gold)
			edge.rotation.x = 0.16
		# belt: wide gold band with a lapis buckle plate and two rows of studs
		_box(hips, Vector3(0, -2.0, -19.4), Vector3(13.0, 11.0, 2.4), lapis)
		_box(hips, Vector3(0, -2.0, -20.7), Vector3(8.0, 7.0, 0.8), gold)
		for sx2 in [-1.0, 1.0]:
			for sy2 in [-2.0, 6.0]:
				_box(hips, Vector3(sx2 * 4.8, sy2 - 2.0, -20.7), Vector3(1.8, 1.8, 0.8), gold)
		# thin gold hem on the apron
		_box(hips, Vector3(0, -30.0, -24.0), Vector3(14.0, 2.0, 2.0), gold)
		# red sash hanging at the left hip
		var sash := _box(hips, Vector3(-12.5, -15.0, -17.0), Vector3(5.0, 26.0, 2.2), red)
		sash.rotation.x = 0.08
	wardrobe["royal"].append(hips)
	# commoner kilt: plain undyed linen, shorter, no gold
	var ck := Node3D.new()
	if _attach(skel, "mixamorig_Hips", ck):
		_skirt(ck, Vector3(0, -21.0, 0), 21.5, 29.0, 42.0, coarse, coarse_dark, 28, 14, 1.7)
		_cyl(ck, Vector3(0, -1.5, 0), 22.8, 22.8, 5.0, coarse_dark, 20)
		wardrobe["common"].append(ck)

	var chest := Node3D.new()
	if _attach(skel, "mixamorig_Spine2", chest):
		# wide usekh collar: a beaded cone in gold, lapis, carnelian and turquoise rows
		var ucone := _cyl(chest, Vector3(0, 3.6, 2.0), 9.5, 21.0, 21.0, beads, 36)
		ucone.scale = Vector3(1.0, 1.0, 0.96)
		var urim := _cyl(chest, Vector3(0, -6.9, 2.0), 21.2, 21.6, 2.0, gold, 36)
		urim.scale = Vector3(1.0, 1.0, 0.96)
		# falcon-head terminals where the collar meets the shoulders
		for fx in [-1.0, 1.0]:
			_box(chest, Vector3(fx * 15.0, 6.0, -4.0), Vector3(4.0, 5.0, 2.4), gold)
	wardrobe["royal"].append(chest)

	var head := Node3D.new()
	# shrink the placeholder mesh head to nothing and build the head from the painted sphere
	var hidx: int = _bone(skel, "mixamorig_Head")
	if hidx >= 0:
		skel.set_bone_pose_scale(hidx, Vector3(0.04, 0.04, 0.04))
	if _attach(skel, "mixamorig_Head", head):
		# the head bone's local -Z points out the back of the skull, so the face was ending up
		# on the wrong side. yaw the assembly half a turn about the bone's up axis to match the body.
		head.scale = Vector3(27.5, 27.5, 27.5)
		var skull := MeshInstance3D.new()
		skull.mesh = _head_sphere(11.4, 28, 18)
		skull.material_override = _face_mat()
		skull.position = Vector3(0, 7.4, -4.2)
		skull.scale = Vector3(0.94, 1.0, 1.0)
		head.add_child(skull)
		var stripes := _stripe_mat(Color(0.09, 0.19, 0.40), Color(0.84, 0.68, 0.32), 24)
		var stripes_cap := _stripe_mat(Color(0.09, 0.19, 0.40), Color(0.84, 0.68, 0.32), 11)
		var crown := Node3D.new()
		head.add_child(crown)
		wardrobe["royal"].append(crown)
		# the nemes is a closed hood over the crown, the sides and the whole back of the head;
		# the only opening is an oval at the front where the face shows
		var hood := MeshInstance3D.new()
		hood.mesh = _hood_mesh(12.4, 36, 22, -0.30)
		hood.material_override = stripes_cap
		hood.position = Vector3(0, 7.4, -1.4)
		hood.scale = Vector3(1.16, 1.06, 1.08)
		crown.add_child(hood)
		# the headdress closes into one mass down the back of the head and the nape
		var back_mass := MeshInstance3D.new()
		var bsm := SphereMesh.new()
		bsm.radius = 1.0
		bsm.height = 2.0
		bsm.radial_segments = 24
		bsm.rings = 14
		back_mass.mesh = bsm
		back_mass.material_override = stripes
		back_mass.position = Vector3(0, 2.6, 5.0)
		back_mass.scale = Vector3(12.6, 10.6, 8.2)
		crown.add_child(back_mass)
		var queue := _box(crown, Vector3(0, -6.6, 6.4), Vector3(13.0, 12.0, 6.2), stripes)
		queue.rotation.x = 0.10
		# lappets hanging beside the face, joined to the hood
		for sx in [-1.0, 1.0]:
			var lap := _box(crown, Vector3(sx * 11.2, 1.2, -5.2), Vector3(4.8, 18.0, 10.4), stripes)
			lap.rotation.z = sx * 0.05
			lap.rotation.x = 0.05
		# gold brow band along the front edge of the headdress
		_box(crown, Vector3(0, 15.6, -10.0), Vector3(12.6, 2.0, 3.0), gold)
		for sx in [-1.0, 1.0]:
			var wing := _box(crown, Vector3(sx * 7.8, 15.2, -8.2), Vector3(6.6, 2.0, 2.6), gold)
			wing.rotation.y = -sx * 0.62
		_box(crown, Vector3(0, 15.8, -12.0), Vector3(2.6, 3.6, 2.2), gold)
		_box(crown, Vector3(0, 17.4, -10.2), Vector3(1.6, 1.2, 1.6), gold)
		# commoner head cloth: a plain cap pulled over the skull
		var cap := Node3D.new()
		head.add_child(cap)
		var capm := MeshInstance3D.new()
		capm.mesh = _head_cap(12.5, 24, 8, 1.32)
		capm.material_override = coarse
		capm.position = Vector3(0, 7.8, -2.2)
		cap.add_child(capm)
		_cyl(cap, Vector3(0, 11.2, -2.2), 12.8, 12.8, 2.2, coarse_dark, 22)
		wardrobe["common"].append(cap)
	for side in [["mixamorig_LeftArm", -1.0], ["mixamorig_RightArm", 1.0]]:
		var arm := Node3D.new()
		if _attach(skel, side[0], arm):
			var t := MeshInstance3D.new()
			var tm3 := TorusMesh.new()
			tm3.inner_radius = 5.6
			tm3.outer_radius = 8.0
			tm3.rings = 16
			tm3.ring_segments = 8
			t.mesh = tm3
			t.material_override = gold
			t.position = Vector3(0, 9.0, 0)
			arm.add_child(t)
			wardrobe["royal"].append(arm)

	var skin := _mat(Color(0.50, 0.34, 0.24), 0.78, 0.0)
	# upper arms: the placeholder mesh under the costume is thin, so the arms read as
	# sticks with a gold ring on them. a skin cylinder inside the armlet, plus a round
	# deltoid at the shoulder, gives the arm its mass back.
	for side in [["mixamorig_LeftArm"], ["mixamorig_RightArm"]]:
		var ua := Node3D.new()
		if _attach(skel, side[0], ua):
			_cyl(ua, Vector3(0, 14.0, 0), 5.4, 4.8, 26.0, skin, 14)
			var dcap := MeshInstance3D.new()
			var dsm := SphereMesh.new()
			dsm.radius = 6.6
			dsm.height = 8.6
			dsm.radial_segments = 14
			dsm.rings = 8
			dcap.mesh = dsm
			dcap.material_override = skin
			dcap.position = Vector3(0, 25.0, 0)
			ua.add_child(dcap)
	for side in [["mixamorig_LeftForeArm"], ["mixamorig_RightForeArm"]]:
		var fa2 := Node3D.new()
		if _attach(skel, side[0], fa2):
			_cyl(fa2, Vector3(0, 11.0, 0), 5.9, 4.6, 24.0, skin, 12)
			# elbow: without a joint ball the upper arm and forearm read as two sticks
			var el := MeshInstance3D.new()
			var esm := SphereMesh.new()
			esm.radius = 5.6
			esm.height = 7.4
			esm.radial_segments = 12
			esm.rings = 7
			el.mesh = esm
			el.material_override = skin
			el.position = Vector3(0, 0.4, 0)
			fa2.add_child(el)
	# legs: one continuous chain, each segment built in a world-aligned frame on its own bone
	# and sized from the rest positions of the joints, so hip, knee and ankle always meet.
	var leg_rest := {}
	for b in ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]:
		var bi: int = _bone(skel, "mixamorig_" + b)
		if bi >= 0:
			leg_rest[b] = skel.get_bone_global_rest(bi)
	var sole_mat := _mat(Color(0.34, 0.23, 0.14), 0.9, 0.0)
	for side in ["Left", "Right"]:
		if not (leg_rest.has(side + "UpLeg") and leg_rest.has(side + "Leg") and leg_rest.has(side + "Foot")):
			continue
		var hip: Transform3D = leg_rest[side + "UpLeg"]
		var knee: Transform3D = leg_rest[side + "Leg"]
		var ankle: Transform3D = leg_rest[side + "Foot"]
		# thigh: from the hip joint to the knee joint
		var th3 := Node3D.new()
		if _attach(skel, "mixamorig_" + side + "UpLeg", th3):
			var fr := Node3D.new()
			fr.transform = Transform3D(hip.basis.inverse(), Vector3.ZERO)
			th3.add_child(fr)
			var k: Vector3 = knee.origin - hip.origin
			_joint(fr, Vector3.ZERO, 9.4, skin)
			_limb(fr, Vector3.ZERO, k, 9.2, 7.4, skin)
			_joint(fr, k, 7.6, skin)
		# shin: from the knee joint to the ankle joint, on the shin bone so it bends at the knee
		var sh3 := Node3D.new()
		if _attach(skel, "mixamorig_" + side + "Leg", sh3):
			var fr2 := Node3D.new()
			fr2.transform = Transform3D(knee.basis.inverse(), Vector3.ZERO)
			sh3.add_child(fr2)
			var a: Vector3 = ankle.origin - knee.origin
			_limb(fr2, Vector3.ZERO, a, 7.4, 5.2, skin)
			_joint(fr2, a, 5.4, skin)
		# foot: ankle down to the sole and forward to the toes, flat on the ground
		var ft2 := Node3D.new()
		if _attach(skel, "mixamorig_" + side + "Foot", ft2):
			var fr3 := Node3D.new()
			fr3.transform = Transform3D(ankle.basis.inverse(), Vector3.ZERO)
			ft2.add_child(fr3)
			var ah: float = ankle.origin.z
			var bot: float = -ah + 0.4
			var fh: float = 3.0 - bot
			var fc: float = (3.0 + bot) * 0.5
			_box(fr3, Vector3(0, 5.0, fc), Vector3(10.0, 26.0, fh), skin)
			_box(fr3, Vector3(0, 5.6, bot + 0.7), Vector3(10.0, 26.0, 1.4), sole_mat)
			for sy in [1.0, 10.0]:
				_box(fr3, Vector3(0, sy, bot + fh * 0.55), Vector3(9.6, 2.2, 1.2), gold)
	set_disguised(wardrobe, false)
	return wardrobe

	var hand := Node3D.new()
	if _attach(skel, "mixamorig_RightHand", hand):
		_cyl(hand, Vector3(0, 30.0, 0), 1.6, 1.6, 200.0, _mat(Color(0.42, 0.30, 0.18), 0.85, 0.0), 10)
		_cyl(hand, Vector3(0, 128.0, 0), 0.2, 3.4, 26.0, gold, 10)

	for side in [["mixamorig_LeftForeArm", -1.0], ["mixamorig_RightForeArm", 1.0]]:
		var fa := Node3D.new()
		if _attach(skel, side[0], fa):
			_cyl(fa, Vector3(0, 16.0, 0), 4.2, 4.6, 5.0, red, 12)


static func set_disguised(wardrobe: Dictionary, on: bool) -> void:
	for n in wardrobe.get("royal", []):
		(n as Node3D).visible = not on
	for n in wardrobe.get("common", []):
		(n as Node3D).visible = on
