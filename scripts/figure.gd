extends Node3D
# a painted-sheet character built on the project's 23-joint skeleton.
# Rigid parts ride on the bones (no soft skin), so the figure can walk and turn, and the
# garments, collars, jewellery and props are modelled from the sheet's front and back views.
# Rest pose: arms hanging, +Z forward, +X the figure's left, origin at the feet.

const JOINTS := [
	["Root", "", Vector3(0, 0, 0)],
	["Hips", "Root", Vector3(0, 0.95, 0)],
	["Spine", "Hips", Vector3(0, 1.06, 0)],
	["Chest", "Spine", Vector3(0, 1.22, 0)],
	["Neck", "Chest", Vector3(0, 1.50, 0.01)],
	["Head", "Neck", Vector3(0, 1.58, 0.01)],
	["Shoulder.L", "Chest", Vector3(0.07, 1.44, 0)],
	["UpperArm.L", "Shoulder.L", Vector3(0.20, 1.43, 0)],
	["LowerArm.L", "UpperArm.L", Vector3(0.23, 1.15, 0)],
	["Hand.L", "LowerArm.L", Vector3(0.24, 0.90, 0.02)],
	["Shoulder.R", "Chest", Vector3(-0.07, 1.44, 0)],
	["UpperArm.R", "Shoulder.R", Vector3(-0.20, 1.43, 0)],
	["LowerArm.R", "UpperArm.R", Vector3(-0.23, 1.15, 0)],
	["Hand.R", "LowerArm.R", Vector3(-0.24, 0.90, 0.02)],
	["UpperLeg.L", "Hips", Vector3(0.095, 0.93, 0)],
	["LowerLeg.L", "UpperLeg.L", Vector3(0.095, 0.50, 0.01)],
	["Foot.L", "LowerLeg.L", Vector3(0.095, 0.08, 0)],
	["Toes.L", "Foot.L", Vector3(0.095, 0.04, 0.13)],
	["UpperLeg.R", "Hips", Vector3(-0.095, 0.93, 0)],
	["LowerLeg.R", "UpperLeg.R", Vector3(-0.095, 0.50, 0.01)],
	["Foot.R", "LowerLeg.R", Vector3(-0.095, 0.08, 0)],
	["Toes.R", "Foot.R", Vector3(-0.095, 0.04, 0.13)],
]

var sk: Skeleton3D
var rest := {}          # bone name -> rest global origin
var atts := {}          # bone name -> BoneAttachment3D
var mats := {}
var walk_phase := 0.0
var walking := false
var hold_pose := {}     # bone name -> Vector3 euler (radians) applied on top of rest

func build_skeleton_only() -> void:
	_make_skeleton()


func build(kind: String) -> void:
	_make_skeleton()
	call("_make_" + kind)
	for b in hold_pose:
		sk.set_bone_pose_rotation(sk.find_bone(b), Quaternion.from_euler(hold_pose[b]))


func _make_skeleton() -> void:
	sk = Skeleton3D.new()
	sk.name = "Skeleton"
	add_child(sk)
	for j in JOINTS:
		var i := sk.get_bone_count()
		sk.add_bone(j[0])
		rest[j[0]] = j[2]
		var parent := -1
		var pg := Vector3.ZERO
		if String(j[1]) != "":
			parent = sk.find_bone(j[1])
			pg = rest[j[1]]
		if parent >= 0:
			sk.set_bone_parent(i, parent)
		sk.set_bone_rest(i, Transform3D(Basis(), j[2] - pg))
	sk.reset_bone_poses()


func mat(c: Color, rough: float = 0.85, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


func gold() -> StandardMaterial3D:
	if not mats.has("gold"):
		mats["gold"] = mat(Color(0.86, 0.66, 0.22), 0.42, 0.55)
	return mats["gold"]


func _att(bone: String) -> BoneAttachment3D:
	if not atts.has(bone):
		var a := BoneAttachment3D.new()
		a.bone_name = bone
		sk.add_child(a)
		atts[bone] = a
	return atts[bone]


# a primitive riding on a bone. centre is in rest-pose model space.
func part(bone: String, mesh: Mesh, centre: Vector3, m: Material, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = centre - rest[bone]
	mi.rotation_degrees = rot_deg
	mi.scale = scl
	_att(bone).add_child(mi)
	return mi


func box(bone: String, centre: Vector3, size: Vector3, m: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	return part(bone, bm, centre, m, rot_deg)


func cyl(bone: String, centre: Vector3, r_top: float, r_bot: float, h: float, m: Material, rot_deg: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE, seg: int = 18) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = seg
	cm.rings = 1
	return part(bone, cm, centre, m, rot_deg, scl)


func ball(bone: String, centre: Vector3, r: float, m: Material, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 20
	sm.rings = 10
	return part(bone, sm, centre, m, Vector3.ZERO, scl)


# a limb segment between two rest points, tapering, on the given bone
func limb(bone: String, a: Vector3, b: Vector3, r_a: float, r_b: float, m: Material) -> MeshInstance3D:
	var mid := (a + b) * 0.5
	var d := b - a
	var cm := CylinderMesh.new()
	cm.top_radius = r_a
	cm.bottom_radius = r_b
	cm.height = d.length()
	cm.radial_segments = 14
	cm.rings = 1
	var mi := part(bone, cm, mid, m)
	# cylinder axis is +Y; tilt it from +Y towards the segment direction (a above b)
	var up := -d.normalized()
	var axis := Vector3.UP.cross(up)
	if axis.length() > 0.0001:
		mi.basis = Basis(axis.normalized(), Vector3.UP.angle_to(up))
	return mi


# ---- shared body: skin limbs, torso, head ------------------------------------
func _body(skin: Material, hair: Material, bare_chest: bool, robust: float = 1.0) -> void:
	var s: float = robust
	# legs
	for sd in [1.0, -1.0]:
		var n: String = ".L" if sd > 0 else ".R"
		limb("UpperLeg" + n, Vector3(0.095 * sd, 0.93, 0), Vector3(0.095 * sd, 0.50, 0.01), 0.085 * s, 0.062 * s, skin)
		limb("LowerLeg" + n, Vector3(0.095 * sd, 0.50, 0.01), Vector3(0.095 * sd, 0.09, 0), 0.060 * s, 0.042, skin)
		ball("LowerLeg" + n, Vector3(0.095 * sd, 0.50, 0.01), 0.062 * s, skin)
		box("Foot" + n, Vector3(0.095 * sd, 0.035, 0.07), Vector3(0.095, 0.05, 0.25), skin)
		limb("UpperArm" + n, Vector3(0.20 * sd, 1.43, 0), Vector3(0.23 * sd, 1.15, 0), 0.050 * s, 0.042 * s, skin)
		ball("UpperArm" + n, Vector3(0.20 * sd, 1.43, 0), 0.055 * s, skin)
		limb("LowerArm" + n, Vector3(0.23 * sd, 1.15, 0), Vector3(0.24 * sd, 0.92, 0.02), 0.042 * s, 0.032, skin)
		ball("Hand" + n, Vector3(0.24 * sd, 0.86, 0.02), 0.042, skin, Vector3(0.8, 1.35, 0.8))
	# torso: ribcage, waist
	cyl("Chest", Vector3(0, 1.31, 0), 0.165 * s, 0.135, 0.34, skin, Vector3.ZERO, Vector3(1.0, 1.0, 0.62))
	cyl("Spine", Vector3(0, 1.12, 0), 0.135, 0.125 * s, 0.20, skin, Vector3.ZERO, Vector3(1.0, 1.0, 0.66))
	cyl("Hips", Vector3(0, 0.98, 0), 0.14, 0.15, 0.16, skin, Vector3.ZERO, Vector3(1.0, 1.0, 0.70))
	# shoulders cap
	for sd in [1.0, -1.0]:
		ball("Chest", Vector3(0.15 * sd, 1.43, 0), 0.07 * s, skin, Vector3(1.0, 0.9, 0.85))
	# neck, head
	cyl("Neck", Vector3(0, 1.545, 0.01), 0.052, 0.058, 0.10, skin)
	ball("Head", Vector3(0, 1.66, 0.015), 0.100, skin, Vector3(0.88, 1.12, 0.98))
	# nose and brow so the head turns and reads as a head, nothing more
	box("Head", Vector3(0, 1.655, 0.108), Vector3(0.026, 0.05, 0.03), skin)
	ball("Head", Vector3(0, 1.71, -0.01), 0.104, hair, Vector3(0.9, 0.72, 1.0)).position.y += 0.0


# ================= ROYAL GUARD =================================================
func _make_guard() -> void:
	var skin := mat(Color(0.60, 0.37, 0.24), 0.8)
	var white := mat(Color(0.92, 0.90, 0.84), 0.9)
	var leather := mat(Color(0.36, 0.22, 0.13), 0.75)
	var leather_dk := mat(Color(0.26, 0.16, 0.10), 0.8)
	var g := gold()
	_body(skin, mat(Color(0.10, 0.07, 0.05), 0.9), true, 1.10)
	# white headband
	cyl("Head", Vector3(0, 1.725, 0.0), 0.106, 0.106, 0.035, white, Vector3.ZERO, Vector3(0.92, 1.0, 1.0))
	# brown leather chest piece, front and back, with a gold scarab
	cyl("Chest", Vector3(0, 1.30, 0.0), 0.172, 0.150, 0.30, leather, Vector3.ZERO, Vector3(1.0, 1.0, 0.64))
	box("Chest", Vector3(0, 1.31, 0.116), Vector3(0.10, 0.12, 0.012), g)
	ball("Chest", Vector3(0, 1.31, 0.122), 0.035, g, Vector3(1.0, 1.3, 0.3))
	# X straps across the back
	for sd in [1.0, -1.0]:
		box("Chest", Vector3(0.0, 1.32, -0.113), Vector3(0.035, 0.34, 0.01), leather_dk, Vector3(0, 0, 38.0 * sd))
	# broad gold collar, fitted at the neck and shoulder line, bare chest below it
	var collar := cyl("Chest", Vector3(0, 1.455, 0.012), 0.185, 0.115, 0.10, g, Vector3.ZERO, Vector3(1.0, 1.0, 0.78))
	# belt: wide brown band with gold edge, and the gold apron panel down the kilt front
	cyl("Hips", Vector3(0, 1.00, 0), 0.152, 0.158, 0.10, leather, Vector3.ZERO, Vector3(1.0, 1.0, 0.72))
	cyl("Hips", Vector3(0, 1.055, 0), 0.150, 0.150, 0.014, g, Vector3.ZERO, Vector3(1.0, 1.0, 0.72))
	box("Hips", Vector3(0, 0.99, 0.118), Vector3(0.07, 0.07, 0.02), g)
	box("Hips", Vector3(0, 0.80, 0.135), Vector3(0.085, 0.34, 0.016), g)
	# white kilt to the knee, wider at the hem, split so it swings with the legs
	for sd in [1.0, -1.0]:
		cyl("UpperLeg" + (".L" if sd > 0 else ".R"), Vector3(0.0 + 0.045 * sd, 0.77, 0.0), 0.150, 0.178, 0.36, white, Vector3.ZERO, Vector3(0.82, 1.0, 0.82))
	# armbands, wrist guards, shin wraps, sandals
	for sd in [1.0, -1.0]:
		var n: String = ".L" if sd > 0 else ".R"
		cyl("UpperArm" + n, Vector3(0.205 * sd, 1.36, 0), 0.058, 0.058, 0.04, g)
		cyl("LowerArm" + n, Vector3(0.235 * sd, 0.99, 0.01), 0.047, 0.045, 0.14, leather)
		cyl("LowerLeg" + n, Vector3(0.095 * sd, 0.24, 0.01), 0.050, 0.046, 0.26, leather_dk)
		box("Foot" + n, Vector3(0.095 * sd, 0.012, 0.07), Vector3(0.10, 0.02, 0.27), leather)
	# spear in the figure's left hand (viewer's left): shaft, gold leaf-shaped head, butt cap
	var wood := mat(Color(0.34, 0.22, 0.12), 0.7)
	cyl("Hand.L", Vector3(0.245, 0.98, 0.04), 0.014, 0.014, 1.95, wood)
	cyl("Hand.L", Vector3(0.245, 2.06, 0.04), 0.0, 0.032, 0.22, g, Vector3.ZERO, Vector3(1.0, 1.0, 0.45))
	cyl("Hand.L", Vector3(0.245, 0.0, 0.04), 0.018, 0.012, 0.05, g)
