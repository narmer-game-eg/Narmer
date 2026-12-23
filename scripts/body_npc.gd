extends Node3D
# An NPC on the same body and rig as the player instead of a tripo LOD mesh.
# The LOD cast meshes have flat card arms and mitt hands, and no amount of hand geometry
# bolted on top fixes a mesh whose arm is a plane. This body already has shaped hands,
# elbows and a shoulder, so a cast member built from it reads as a person up close.

var body: Node3D
var skel: Skeleton3D
var anim: AnimationPlayer
var _ap: AnimationPlayer
var play_clip := "Idle"
# the cast table sets these on every holder; kept here so a body cast member accepts them
var skin_tint := Color(1, 1, 1)
var kilt_tint := Color(1, 1, 1)
var head_scale := 1.0
var hem_lift := 0.0
var hem := 0.80
var kilt_len := 1.0
var hair_tint := Color(0.86, 0.80, 0.68)

func _ready() -> void:
	body = load("res://assets/hero/Superhero_Male_FullBody.gltf").instantiate()
	body.rotation.y = PI
	add_child(body)
	skel = _find_skel(body)
	if skel == null:
		return
	var w: Dictionary = load("res://scripts/regalia.gd").build(skel, body)
	# the trader's tunic and the kilt: a commoner's dress, no crown, no mace
	load("res://scripts/regalia.gd").set_disguised(w, true)
	# the trader's tunic is cut for the player's shoulders; on a narrower body it hangs as a
	# barrel, so it is pulled in at the waist and shortened to the hip here
	if w.has("tunic") and w["tunic"] != null:
		var tu: Node3D = w["tunic"]
		tu.scale = Vector3(0.86, hem, 0.86)
		tu.position.y -= 0.06
	if w.has("kilt") and w["kilt"] != null and kilt_len != 1.0:
		var kl: Node3D = w["kilt"]
		kl.scale = Vector3(1.0, kilt_len, 1.0)
		# scaling on the hip pivot lifts the top of the kilt; drop it back under the belt
		kl.position.y -= (kilt_len - 1.0) * 0.22
	_tint_cloth(w)
	_add_hair()
	_attach_ual()
	anim = _ap if _ap != null else _find_anim(body)
	if anim != null:
		for n in anim.get_animation_list():
			if n == "TPose" or n == "A_TPose":
				continue
			anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
		# the player is created and added on the same frame, so the play has to wait for the
		# node to be inside the tree or it silently does nothing and the body stands in a T-pose
		anim.play.call_deferred(play_clip, 0.0)
		_check.call_deferred()

func _check() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	print("BODYNPC play=", play_clip, " current=", (anim.current_animation if anim != null else "none"),
		" has=", (anim.has_animation(play_clip) if anim != null else false))

func _tint_cloth(w: Dictionary) -> void:
	# four figures in the same white wrap read as a uniform. each one takes its garment colour
	# from the cast table, so the row is four people in different linen
	if kilt_tint == Color(1, 1, 1):
		return
	var cloth: Array = []
	for key in ["kilt", "tunic"]:
		if w.has(key) and w[key] != null:
			cloth.append(w[key])
	if w.has("sleeves"):
		for sl in w["sleeves"]:
			if sl != null:
				cloth.append(sl)
	for node in cloth:
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			var m2: MeshInstance3D = mi
			var base2: StandardMaterial3D = null
			if m2.material_override is StandardMaterial3D:
				base2 = m2.material_override as StandardMaterial3D
			elif m2.mesh != null and m2.mesh.get_surface_count() > 0:
				# the wardrobe builds its meshes with the material on the surface, not as an
				# override, which is why the first tint pass changed nothing
				var sm3: Material = m2.mesh.surface_get_material(0)
				if sm3 is StandardMaterial3D:
					base2 = sm3 as StandardMaterial3D
			if base2 == null:
				continue
			var d2: StandardMaterial3D = base2.duplicate()
			# the garment colour is set outright, not multiplied: the linen starts near white
			# and under the noon key a multiply only washed it paler
			d2.albedo_color = Color(kilt_tint.r, kilt_tint.g, kilt_tint.b, d2.albedo_color.a)
			m2.material_override = d2
			print("TINT ", name, " ", m2.get_parent().name, "/", m2.name, " col=", d2.albedo_color)

func _add_hair() -> void:
	# Not hair: a headcloth. A linen cap sitting close on the skull with a clean edge. Modelling
	# strands at this size gave a dark mass that drifted over the eyes, and a cloth cap is both
	# what the period wears and one shape that cannot go wrong. Warm off-white for most, dark
	# brown for the ones who should read darker.
	var hi: int = skel.find_bone("mixamorig_Head")
	if hi < 0:
		hi = skel.find_bone("Head")
	if hi < 0:
		return
	var ni: int = skel.find_bone("mixamorig_Neck")
	if ni < 0:
		ni = skel.find_bone("Neck")
	var head: Vector3 = skel.get_bone_global_rest(hi).origin
	var unit := 0.16
	var up := Vector3(0, 1, 0)
	if ni >= 0:
		var neck: Vector3 = skel.get_bone_global_rest(ni).origin
		var d: Vector3 = head - neck
		if d.length() > 0.0001:
			unit = d.length()
			up = d.normalized()
	var ba := BoneAttachment3D.new()
	ba.bone_name = skel.get_bone_name(hi)
	skel.add_child(ba)
	var holder := Node3D.new()
	ba.add_child(holder)
	var rest: Transform3D = skel.get_bone_global_rest(hi)
	var centre: Vector3 = head + up * unit * 1.02
	holder.transform = rest.affine_inverse() * Transform3D(Basis.IDENTITY, centre)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = hair_tint
	mat.roughness = 0.92
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	# a cap, not a ball: a squashed sphere cut off above the brow, so the face is clear
	var cap := SphereMesh.new()
	cap.radius = unit * 0.56
	cap.height = unit * 0.62
	var mi := MeshInstance3D.new()
	mi.mesh = cap
	mi.material_override = mat
	holder.add_child(mi)
	# the fold that hangs at the back of the neck
	var back := MeshInstance3D.new()
	var bm := SphereMesh.new()
	bm.radius = unit * 0.34
	bm.height = unit * 0.86
	back.mesh = bm
	back.material_override = mat
	back.position = Vector3(0, -unit * 0.42, -unit * 0.40)
	holder.add_child(back)

func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for c in n.get_children():
		var r := _find_skel(c)
		if r != null:
			return r
	return null

func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c in n.get_children():
		var r := _find_anim(c)
		if r != null:
			return r
	return null

func _attach_ual() -> void:
	var ual: Node3D = load("res://assets/hero/UAL1_Standard.glb").instantiate()
	var src := _find_anim(ual)
	if src == null:
		ual.free()
		return
	var ap := AnimationPlayer.new()
	ap.name = "NpcAnim"
	add_child(ap)
	# the clips address "Skeleton3D:bone" relative to the model root, so the player has to be
	# the body node, not this holder. pointed at the holder nothing bound and every body cast
	# member stood in a T-pose
	ap.root_node = ap.get_path_to(body)
	var lib := AnimationLibrary.new()
	for n in src.get_animation_list():
		if n == "A_TPose":
			continue
		var a: Animation = src.get_animation(n).duplicate(true)
		for i in range(a.get_track_count() - 1, -1, -1):
			var tp := str(a.track_get_path(i))
			if tp.ends_with(":Head") or tp.ends_with(":neck_01"):
				a.remove_track(i)
		lib.add_animation(n, a)
	var alias := {"Run": "Jog_Fwd"}
	for want in alias:
		var src_name: String = alias[want]
		if lib.has_animation(src_name) and not lib.has_animation(want):
			lib.add_animation(want, lib.get_animation(src_name).duplicate(true))
	ap.add_animation_library("", lib)
	_ap = ap
	ual.free()
