extends Node3D
# A cast model that walks a short beat on its own skeleton: each frame the legs and arms
# are aimed from a phase, so it strides like a rigged character instead of a sliding drawing.

var sk: Skeleton3D
var base := {}
var hand_rest := {}
var phase := 0.0
var speed := 0.9
var stride := 6.2
var pts: Array = []
var seg := 0
var pause := 0.0
var skin_tint := Color(1, 1, 1)
var kilt_tint := Color(1, 1, 1)
var head_scale := 1.0
var tick := 0
var tick_rate := 2
var hem_lift := 0.0

var bound := false

func _ready() -> void:
	pass

func _bind() -> void:
	# the skin binds its skeleton on the first frame, so the rest pose is read after that
	for c in find_children("*", "Skeleton3D", true, false):
		sk = c
		break
	if get_child_count() > 0:
		var model: Node3D = get_child(0)
		load("res://scripts/cast_fix.gd").fix(model, hem_lift, skin_tint)
		_tint(model)
	if sk != null:
		for i in sk.get_bone_count():
			base[i] = sk.get_bone_pose_rotation(i)
		for n in ["Hand.L", "Hand.R"]:
			var hi: int = sk.find_bone(n)
			if hi >= 0:
				hand_rest[hi] = sk.get_bone_global_pose(hi).basis.orthonormalized()
	bound = true

func _tint(model: Node3D) -> void:
	# skin tone and cloth colour are the cheapest way to stop a crowd reading as clones:
	# each model gets its own copy of the two materials with its own albedo
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var mm: MeshInstance3D = mi
		if mm.mesh == null:
			continue
		for si in mm.mesh.get_surface_count():
			var mat: Material = mm.mesh.surface_get_material(si)
			if mat == null:
				continue
			var nm: String = mat.resource_name
			var tint := Color(1, 1, 1)
			if nm.contains("skin"):
				tint = skin_tint
			elif nm.begins_with("linen"):
				tint = kilt_tint
			else:
				continue
			var dup: StandardMaterial3D = (mat as StandardMaterial3D).duplicate()
			dup.albedo_color = Color(dup.albedo_color.r * tint.r, dup.albedo_color.g * tint.g, dup.albedo_color.b * tint.b, 1.0)
			mm.mesh.surface_set_material(si, dup)


func _aim(bone: String, dir: Vector3) -> void:
	if sk == null:
		return
	var idx: int = sk.find_bone(bone)
	if idx < 0:
		return
	var child := -1
	for i in sk.get_bone_count():
		if sk.get_bone_parent(i) == idx:
			child = i
			break
	if child < 0:
		return
	var gp: Transform3D = sk.get_bone_global_pose(idx)
	var cur: Vector3 = (sk.get_bone_global_pose(child).origin - gp.origin).normalized()
	var want: Vector3 = dir.normalized()
	if cur.length() < 0.001 or cur.dot(want) > 0.9995:
		return
	var q := Quaternion(cur, want)
	sk.set_bone_global_pose(idx, Transform3D(Basis(q) * gp.basis, gp.origin))
	sk.force_update_all_bone_transforms()

func _reset() -> void:
	if sk == null:
		return
	for i in sk.get_bone_count():
		if base.has(i):
			sk.set_bone_pose_rotation(i, base[i])
	# head size varies a little, which changes the silhouette more than a uniform scale
	var hi: int = sk.find_bone("Head")
	if hi >= 0:
		sk.set_bone_pose_scale(hi, Vector3.ONE * head_scale)
	sk.force_update_all_bone_transforms()

func _pose(ph: float, moving: float) -> void:
	_reset()
	var a: float = 0.30 * sin(ph) * moving
	var sw: float = sin(ph) * moving
	_aim("UpperLeg.L", Vector3(0.04, -cos(a), sin(a)))
	_aim("UpperLeg.R", Vector3(-0.04, -cos(a), -sin(a)))
	var bl: float = max(0.0, -sw) * 0.85 + 0.04
	var br: float = max(0.0, sw) * 0.85 + 0.04
	_aim("LowerLeg.L", Vector3(0.0, -cos(bl), -sin(bl)))
	_aim("LowerLeg.R", Vector3(0.0, -cos(br), -sin(br)))
	# the spear hand stays steady: the prop is skinned to it, so swinging it throws the
	# spear across the body. only the free arm swings with the stride.
	_aim("UpperArm.L", Vector3(0.17, -0.97, -0.10 * sw))
	_aim("UpperArm.R", Vector3(-0.17, -0.98, 0.0))
	_aim("LowerArm.L", Vector3(0.10, -0.97, -0.08 * sw))
	_aim("LowerArm.R", Vector3(-0.10, -0.99, 0.0))
	# the carried prop is skinned to the hand, so the hand keeps the orientation it has at
	# rest: the shaft stays upright while the arm and the body move under it
	for hi in hand_rest.keys():
		var cur: Transform3D = sk.get_bone_global_pose(hi)
		sk.set_bone_global_pose(hi, Transform3D(hand_rest[hi], cur.origin))
	sk.force_update_all_bone_transforms()

func _idle(ph: float) -> void:
	# standing: arms down at the sides, weight shifting slowly, so a cast member never
	# shows the raw bind pose with its arms out
	_reset()
	_aim("UpperArm.L", Vector3(0.19, -0.98, 0.02))
	_aim("UpperArm.R", Vector3(-0.19, -0.98, 0.02))
	_aim("LowerArm.L", Vector3(0.12, -0.98, 0.06))
	_aim("LowerArm.R", Vector3(-0.12, -0.98, 0.06))
	_aim("UpperLeg.L", Vector3(0.05, -0.99, 0.0))
	_aim("UpperLeg.R", Vector3(-0.05, -0.99, 0.0))
	_aim("LowerLeg.L", Vector3(0.0, -0.99, 0.02))
	_aim("LowerLeg.R", Vector3(0.0, -0.99, 0.02))
	var br: float = 0.012 * sin(ph)
	_aim("Spine", Vector3(br, 1.0, 0.01))
	_aim("Chest", Vector3(-br * 0.6, 1.0, 0.0))
	for hi in hand_rest.keys():
		var cur: Transform3D = sk.get_bone_global_pose(hi)
		sk.set_bone_global_pose(hi, Transform3D(hand_rest[hi], cur.origin))
	sk.force_update_all_bone_transforms()

func _process(delta: float) -> void:
	if not bound:
		_bind()
		if sk == null:
			return
	tick += 1
	if tick % tick_rate != 0:
		return
	if pts.size() < 2:
		phase += delta * 1.1 * float(tick_rate)
		_idle(phase)
		return
	if pause > 0.0:
		pause -= delta
		_pose(phase, 0.0)
		return
	var a: Vector3 = pts[seg]
	var b: Vector3 = pts[(seg + 1) % pts.size()]
	var flat := Vector3(b.x - a.x, 0.0, b.z - a.z)
	if flat.length() < 0.05:
		seg = (seg + 1) % pts.size()
		return
	var dir := flat.normalized()
	var step: float = speed * delta * float(tick_rate)
	global_position += dir * step
	rotation.y = atan2(dir.x, dir.z)
	phase += step * stride
	var d2 := Vector2(global_position.x - b.x, global_position.z - b.z).length()
	if d2 < 0.15:
		seg = (seg + 1) % pts.size()
		pause = 0.6
	_pose(phase, 1.0)
