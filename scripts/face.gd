extends RefCounted
# The cast models ship with sculpted but uncoloured heads: at plaza distance there is no
# eye, no brow and no mouth to catch the light, so every figure reads as a mannequin. This
# paints a small face in the same flat style as the rest of the model: a pale eye with a
# dark pupil, brows, a nose that stands out of the silhouette, a mouth line and a shade
# under the jaw.
#
# The features are one merged mesh tied to the Head bone, coloured from a tiny per-model
# palette texture (one texel per feature colour) so a whole face is still a single draw
# call and moves with the head. Vertex colours were the obvious route but this renderer
# ignores them on generated meshes, hence the palette.

const HEAD_SPAN := 0.20
const CELLS := 8

static func _palette_mat(cols: Array) -> StandardMaterial3D:
	var img := Image.create(CELLS, 1, false, Image.FORMAT_RGBA8)
	for i in CELLS:
		var c: Color = cols[mini(i, cols.size() - 1)]
		img.set_pixel(i, 0, c)
	var tex := ImageTexture.create_from_image(img)
	var m := StandardMaterial3D.new()
	m.resource_name = "face_paint"
	m.albedo_texture = tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	m.roughness = 1.0
	m.metallic = 0.0
	# the nose was catching the sun as a hard highlight and reading as plastic, so the face
	# paint is fully matte: no specular, no metallic sheen, shade only
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.metallic_specular = 0.0
	m.metallic = 0.0
	m.roughness = 1.0
	return m


static func _uv(k: int) -> Vector2:
	return Vector2((float(k) + 0.5) / float(CELLS), 0.5)


static func _add(acc: Array, prim: Mesh, xf: Transform3D, cell: int) -> void:
	var a: Array = (prim as PrimitiveMesh).get_mesh_arrays()
	if a.size() == 0 or a[Mesh.ARRAY_VERTEX] == null:
		return
	var pv: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var pn: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var pi: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var vs: PackedVector3Array = acc[0]
	var ns: PackedVector3Array = acc[1]
	var uvs: PackedVector2Array = acc[2]
	var idx: PackedInt32Array = acc[3]
	var base: int = vs.size()
	var nb: Basis = xf.basis.inverse().transposed()
	var uv: Vector2 = _uv(cell)
	for i in pv.size():
		vs.append(xf * pv[i])
		var n: Vector3 = nb * pn[i]
		ns.append(n.normalized() if n.length() > 0.0001 else Vector3(0, 0, 1))
		uvs.append(uv)
	if pi.size() > 0:
		for i in pi.size():
			idx.append(base + pi[i])
	else:
		for i in pv.size():
			idx.append(base + i)
	acc[0] = vs
	acc[1] = ns
	acc[2] = uvs
	acc[3] = idx


static func _front_z(head: PackedVector3Array, x: float, y: float, rad: float) -> float:
	var best := -1e9
	for v in head:
		if absf(v.x - x) <= rad and absf(v.y - y) <= rad and v.z > best:
			best = v.z
	return best


static func paint(model: Node3D, skin_tint: Color = Color(1, 1, 1)) -> void:
	var sk: Skeleton3D = null
	for c in model.find_children("*", "Skeleton3D", true, false):
		sk = c
		break
	if sk == null:
		return
	var hbi: int = sk.find_bone("Head")
	if hbi < 0:
		return
	var mi: MeshInstance3D = null
	var verts := PackedVector3Array()
	var vcols := PackedColorArray()
	var base_col := Color(0.70, 0.53, 0.40)
	for c in model.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = c
		if m.mesh == null:
			continue
		for si in m.mesh.get_surface_count():
			var mat: Material = m.mesh.surface_get_material(si)
			if mat == null or not String(mat.resource_name).contains("skin"):
				continue
			var arr: Array = m.mesh.surface_get_arrays(si)
			if arr[Mesh.ARRAY_VERTEX] == null:
				continue
			mi = m
			verts = arr[Mesh.ARRAY_VERTEX]
			if arr[Mesh.ARRAY_COLOR] != null:
				vcols = arr[Mesh.ARRAY_COLOR]
			var sm := mat as StandardMaterial3D
			if sm != null:
				base_col = sm.albedo_color
				# these skin materials carry a painted texture, so the flat albedo is white
				# and useless as a tone; average the map instead so the nose and the shading
				# match the body they sit on
				if sm.albedo_texture != null:
					var img: Image = sm.albedo_texture.get_image()
					if img != null:
						var w: int = img.get_width()
						var h: int = img.get_height()
						if w > 0 and h > 0:
							var sum := Color(0, 0, 0)
							var cnt := 0
							for gx in 6:
								for gy in 6:
									sum = sum + img.get_pixel(int(float(w) * (float(gx) + 0.5) / 6.0), int(float(h) * (float(gy) + 0.5) / 6.0))
									cnt += 1
							if cnt > 0:
								base_col = Color(sum.r / float(cnt), sum.g / float(cnt), sum.b / float(cnt)) * sm.albedo_color
			break
		if mi != null:
			break
	if mi == null or verts.size() < 60:
		return
	var ymax := -1e9
	for v in verts:
		ymax = maxf(ymax, v.y)
	var head := PackedVector3Array()
	for v in verts:
		if v.y > ymax - HEAD_SPAN:
			head.append(v)
	if head.size() < 30:
		return
	var hw := 0.02
	for v in head:
		hw = maxf(hw, absf(v.x))
	var top := ymax
	var zf := -1e9
	for v in head:
		zf = maxf(zf, v.z)

	# heights as fractions of the head, measured off these files: eyes a little under half
	# way down, nose one eye-height below that, mouth clear of the nose
	# the chin is the lowest front-facing point of the head, so every feature is a
	# fraction of the head's own height instead of a fixed number that drifts per model
	var chin := 1e9
	for v in head:
		if v.z > zf - 0.12:
			chin = minf(chin, v.y)
	var hh: float = maxf(0.16, top - chin)
	var eye_y: float = top - 0.58 * hh
	var eye_x: float = hw * 0.40
	var er: float = hw * 0.105
	var nose_y: float = top - 0.72 * hh
	var mouth_y: float = top - 0.88 * hh
	var jaw_y: float = top - 0.93 * hh
	# the model's own skin tone is its albedo times whatever the mesh carries, so the nose
	# and the shading sit in the same family as the body instead of on top of it
	var tone := Color(1, 1, 1)
	if vcols.size() == verts.size():
		var acc := Color(0, 0, 0)
		var nn := 0
		for i in verts.size():
			if verts[i].y > top - HEAD_SPAN:
				acc = acc + vcols[i]
				nn += 1
		if nn > 0:
			tone = Color(acc.r / float(nn), acc.g / float(nn), acc.b / float(nn))
	var skin: Color = Color(base_col.r * tone.r * skin_tint.r, base_col.g * tone.g * skin_tint.g, base_col.b * tone.b * skin_tint.b, 1.0)
	# 0 pale eye, 1 dark, 2 mouth, 3 nose shade, 4 jaw shade
	var cols := [
		Color(0.90, 0.87, 0.80),
		Color(0.06, 0.04, 0.03),
		Color(skin.r * 0.52, skin.g * 0.48, skin.b * 0.46, 1.0),
		Color(skin.r * 0.74, skin.g * 0.70, skin.b * 0.68, 1.0),
		Color(skin.r * 0.66, skin.g * 0.62, skin.b * 0.60, 1.0),
		Color(0.30, 0.17, 0.08),
	]

	var acc := [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedInt32Array()]

	for side in [-1.0, 1.0]:
		var ex: float = eye_x * side
		var ez: float = _front_z(head, ex, eye_y, 0.035)
		if ez < zf - 0.09:
			ez = _front_z(head, 0.0, eye_y, 0.07)
		# the eye: a pale almond sunk into the socket, with the pupil standing in it
		var eye := SphereMesh.new()
		eye.radius = er
		eye.height = er * 2.0
		eye.radial_segments = 10
		eye.rings = 5
		_add(acc, eye, Transform3D(Basis.from_scale(Vector3(1.0, 0.44, 0.22)), Vector3(ex, eye_y, ez - er * 0.16)), 0)
		var iris := SphereMesh.new()
		iris.radius = er * 0.66
		iris.height = er * 1.32
		iris.radial_segments = 8
		iris.rings = 4
		_add(acc, iris, Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.30)), Vector3(ex, eye_y, ez - er * 0.04)), 5)
		var pup := SphereMesh.new()
		pup.radius = er * 0.34
		pup.height = er * 0.68
		pup.radial_segments = 6
		pup.rings = 3
		_add(acc, pup, Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.24)), Vector3(ex, eye_y, ez + er * 0.04)), 1)
		# lid line across the top of the eye: the thing that stops a pale disc reading as a
		# sticker is a dark edge where the lid meets it
		var lid := BoxMesh.new()
		lid.size = Vector3(er * 1.7, er * 0.15, er * 0.24)
		_add(acc, lid, Transform3D(Basis(Vector3(0, 0, 1), -0.10 * side), Vector3(ex, eye_y + er * 0.40, ez + er * 0.04)), 1)
		# brow: a short bar over the socket, tilted so the row is not a printed mask
		var brow := BoxMesh.new()
		brow.size = Vector3(er * 2.0, er * 0.40, er * 0.45)
		var bz: float = _front_z(head, ex, eye_y + er * 1.35, 0.035)
		if bz < zf - 0.09:
			bz = ez
		var brot := Basis(Vector3(0, 0, 1), -0.16 * side) * Basis(Vector3(1, 0, 0), -0.28)
		_add(acc, brow, Transform3D(brot, Vector3(ex, eye_y + er * 1.35, bz + er * 0.10)), 1)

	# a wash of shade across the cheekbones: the head is one flat plane of skin, and this is
	# what stops it reading as a decal on a helmet
	for side in [-1.0, 1.0]:
		var ck := SphereMesh.new()
		ck.radius = 1.0
		ck.height = 2.0
		ck.radial_segments = 10
		ck.rings = 4
		var cx: float = hw * 0.50 * side
		var cy: float = eye_y - er * 2.3
		var cz: float = _front_z(head, cx, cy, 0.04)
		if cz < zf - 0.09:
			cz = _front_z(head, 0.0, cy, 0.07)
		_add(acc, ck, Transform3D(Basis.from_scale(Vector3(er * 1.15, er * 0.85, er * 0.30)), Vector3(cx, cy, cz - er * 0.12)), 4)

	# nose: small, but it has to stand proud of the face to read in profile
	var nz: float = _front_z(head, 0.0, nose_y, 0.03)
	if nz < zf - 0.09:
		nz = _front_z(head, 0.0, nose_y, 0.07)
	var nose := SphereMesh.new()
	nose.radius = 1.0
	nose.height = 2.0
	nose.radial_segments = 8
	nose.rings = 4
	_add(acc, nose, Transform3D(Basis.from_scale(Vector3(er * 0.40, er * 1.45, er * 0.90)), Vector3(0.0, nose_y, nz + er * 0.26)), 3)
	var nost := SphereMesh.new()
	nost.radius = 1.0
	nost.height = 2.0
	nost.radial_segments = 8
	nost.rings = 3
	_add(acc, nost, Transform3D(Basis.from_scale(Vector3(er * 0.85, er * 0.26, er * 0.55)), Vector3(0.0, nose_y - er * 0.95, nz + er * 0.10)), 4)

	# mouth: a line, not a hole
	var mz: float = _front_z(head, 0.0, mouth_y, 0.035)
	if mz < zf - 0.09:
		mz = nz
	var mouth := BoxMesh.new()
	mouth.size = Vector3(er * 2.0, er * 0.20, er * 0.26)
	_add(acc, mouth, Transform3D(Basis(), Vector3(0.0, mouth_y, mz + er * 0.05)), 2)

	# a touch of shade under the jaw so the head sits on the neck instead of floating
	var jz: float = _front_z(head, 0.0, jaw_y, 0.05)
	if jz < zf - 0.09:
		jz = mz
	var jaw := SphereMesh.new()
	jaw.radius = 1.0
	jaw.height = 2.0
	jaw.radial_segments = 10
	jaw.rings = 4
	_add(acc, jaw, Transform3D(Basis.from_scale(Vector3(er * 2.3, er * 0.62, er * 0.9)), Vector3(0.0, jaw_y, jz - er * 0.25)), 4)

	var idx: PackedInt32Array = acc[3]
	if idx.size() == 0:
		return
	var out := ArrayMesh.new()
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = acc[0]
	arr[Mesh.ARRAY_NORMAL] = acc[1]
	arr[Mesh.ARRAY_TEX_UV] = acc[2]
	arr[Mesh.ARRAY_INDEX] = idx
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	out.surface_set_material(0, _palette_mat(cols))

	var node := MeshInstance3D.new()
	node.name = "FacePaint"
	node.mesh = out
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# the features are built in the model's own space, then moved into the head bone's
	# space so they ride the head; the bone attachment puts them back on the face
	var bg: Transform3D = sk.get_bone_global_pose(hbi)
	var to_sk: Transform3D = sk.global_transform.affine_inverse() * mi.global_transform
	var m2b: Transform3D = bg.affine_inverse() * to_sk
	var attach := BoneAttachment3D.new()
	attach.name = "FaceAttach"
	attach.bone_name = "Head"
	sk.add_child(attach)
	node.transform = m2b
	attach.add_child(node)
