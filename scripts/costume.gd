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

static func _face_mat() -> StandardMaterial3D:
	var img := Image.create(256, 256, false, Image.FORMAT_RGB8)
	img.fill(Color(0.47, 0.31, 0.21))
	# cheeks and nose shading
	_disc(img, 128, 150, 40, 46, Color(0.50, 0.34, 0.23))
	_disc(img, 128, 132, 11, 26, Color(0.53, 0.36, 0.25))
	# brows
	for bx in [96, 160]:
		_disc(img, bx, 100, 26, 7, Color(0.13, 0.09, 0.06))
		_disc(img, bx, 97, 24, 5, Color(0.13, 0.09, 0.06))
	# eye whites, iris, pupil
	for bx in [96, 160]:
		_disc(img, bx, 118, 20, 11, Color(0.90, 0.87, 0.81))
		_disc(img, bx, 118, 10, 10, Color(0.30, 0.20, 0.13))
		_disc(img, bx, 118, 5, 5, Color(0.05, 0.04, 0.03))
	# mouth and lower lip
	_disc(img, 128, 186, 26, 5, Color(0.30, 0.16, 0.13))
	_disc(img, 128, 192, 22, 6, Color(0.55, 0.33, 0.26))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.72
	return m

static func _stripe_mat(c1: Color, c2: Color, bands: int) -> StandardMaterial3D:
	var img := Image.create(8, 64, false, Image.FORMAT_RGB8)
	var rows: int = max(2, bands)
	for y in 64:
		var t: int = int(float(y) / 64.0 * float(rows))
		var col: Color = c1 if t % 2 == 0 else c2
		for x in 8:
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(img)
	m.roughness = 0.72
	return m

static func _attach(skel: Skeleton3D, bone: String, n: Node3D) -> bool:
	var idx := skel.find_bone(bone)
	if idx < 0:
		return false
	var ba := BoneAttachment3D.new()
	ba.bone_name = bone
	skel.add_child(ba)
	ba.add_child(n)
	return true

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

static func _skin_all(n: Node, m: Material) -> void:
	if n is MeshInstance3D:
		(n as MeshInstance3D).material_override = m
	for c in n.get_children():
		_skin_all(c, m)

static func build(skel: Skeleton3D, body: Node = null) -> void:
	var linen := _mat(Color(0.90, 0.87, 0.78), 0.92, 0.0)
	var linen_dark := _mat(Color(0.80, 0.76, 0.66), 0.92, 0.0)
	var gold := _mat(Color(0.80, 0.62, 0.26), 0.34, 0.75)
	var blue := _mat(Color(0.10, 0.21, 0.38), 0.62, 0.0)
	var red := _mat(Color(0.45, 0.11, 0.09), 0.75, 0.0)

	# the placeholder mesh carries a soldier texture; a flat warm skin reads far better under Egyptian dress
	if body != null:
		_skin_all(body, _mat(Color(0.47, 0.31, 0.21), 0.66, 0.0))

	var hips := Node3D.new()
	if _attach(skel, "mixamorig_Hips", hips):
		_cyl(hips, Vector3(0, -20, 0), 20.0, 27.0, 46.0, linen, 20)
		_cyl(hips, Vector3(0, 2.0, 0), 21.0, 21.0, 8.0, gold, 20)
		_box(hips, Vector3(0, -2.0, 15.0), Vector3(12.0, 14.0, 4.0), gold)
		_cyl(hips, Vector3(0, -44, 0), 28.0, 27.0, 4.0, linen_dark, 20)

	var chest := Node3D.new()
	if _attach(skel, "mixamorig_Spine2", chest):
		var collar := MeshInstance3D.new()
		var cm2 := CylinderMesh.new()
		cm2.top_radius = 8.5
		cm2.bottom_radius = 21.0
		cm2.height = 9.0
		cm2.radial_segments = 24
		collar.mesh = cm2
		collar.material_override = gold
		collar.position = Vector3(0, 6.5, 1.5)
		collar.scale = Vector3(1.0, 1.0, 0.9)
		chest.add_child(collar)
		var band := MeshInstance3D.new()
		var cm3 := CylinderMesh.new()
		cm3.top_radius = 13.5
		cm3.bottom_radius = 19.0
		cm3.height = 5.0
		cm3.radial_segments = 24
		band.mesh = cm3
		band.material_override = blue
		band.position = Vector3(0, 4.0, 1.0)
		band.scale = Vector3(1.0, 1.0, 0.9)
		chest.add_child(band)

	var head := Node3D.new()
	if _attach(skel, "mixamorig_Head", head):
		var skull := MeshInstance3D.new()
		var hs := SphereMesh.new()
		hs.radius = 11.2
		hs.height = 23.4
		hs.radial_segments = 28
		hs.rings = 16
		skull.mesh = hs
		skull.material_override = _mat(Color(0.47, 0.31, 0.21), 0.66, 0.0)
		skull.position = Vector3(0, 8.4, -0.6)
		skull.scale = Vector3(0.98, 1.04, 1.0)
		var face := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(16.0, 20.0)
		face.mesh = qm
		face.material_override = _face_mat()
		face.position = Vector3(0, 7.4, -11.6)
		face.rotation.y = PI
		head.add_child(face)
		head.add_child(skull)
		var stripes := _stripe_mat(Color(0.09, 0.19, 0.40), Color(0.84, 0.68, 0.32), 24)
		var hood := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 13.2
		sm.height = 26.4
		sm.radial_segments = 24
		sm.rings = 12
		hood.mesh = sm
		hood.material_override = stripes
		hood.position = Vector3(0, 12.5, 6.0)
		hood.scale = Vector3(1.14, 1.02, 1.0)
		head.add_child(hood)
		_box(head, Vector3(0, -1.0, 8.0), Vector3(24.0, 20.0, 7.0), stripes)
		_box(head, Vector3(0, 10.8, -4.4), Vector3(21.0, 2.4, 5.0), gold)
		_box(head, Vector3(0, 12.5, -2.6), Vector3(3.0, 4.6, 4.0), gold)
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

	var skin := _mat(Color(0.50, 0.34, 0.24), 0.78, 0.0)
	for side in [["mixamorig_LeftForeArm"], ["mixamorig_RightForeArm"]]:
		var fa2 := Node3D.new()
		if _attach(skel, side[0], fa2):
			_cyl(fa2, Vector3(0, 13.0, 0), 5.4, 4.6, 27.0, skin, 12)
	for side in [["mixamorig_LeftLeg"], ["mixamorig_RightLeg"]]:
		var sh := Node3D.new()
		if _attach(skel, side[0], sh):
			_cyl(sh, Vector3(0, 19.0, 0), 7.0, 5.6, 39.0, skin, 12)
	for side in [["mixamorig_LeftFoot"], ["mixamorig_RightFoot"]]:
		var ft := Node3D.new()
		if _attach(skel, side[0], ft):
			_box(ft, Vector3(0, 2.0, 5.0), Vector3(11.0, 4.0, 24.0), _mat(Color(0.35, 0.24, 0.15), 0.85, 0.0))

	var hand := Node3D.new()
	if _attach(skel, "mixamorig_RightHand", hand):
		_cyl(hand, Vector3(0, 30.0, 0), 1.6, 1.6, 200.0, _mat(Color(0.42, 0.30, 0.18), 0.85, 0.0), 10)
		_cyl(hand, Vector3(0, 128.0, 0), 0.2, 3.4, 26.0, gold, 10)

	for side in [["mixamorig_LeftForeArm", -1.0], ["mixamorig_RightForeArm", 1.0]]:
		var fa := Node3D.new()
		if _attach(skel, side[0], fa):
			_cyl(fa, Vector3(0, 16.0, 0), 4.2, 4.6, 5.0, red, 12)
