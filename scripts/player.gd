extends CharacterBody3D

# 1.7 m/s: close to the 1.60 the walk clip was authored at, so the clip plays at its own
# pace and the body carries weight instead of being hurried along
const WALK_SPEED := 1.7
const RUN_SPEED := 4.9
# ground speed baked into the Mixamo clips, measured from the rig (tools/stride.gd)
const CLIP_WALK_SPEED := 1.60
const CLIP_RUN_SPEED := 4.05
const ACCEL := 18.0
const AIR_ACCEL := 7.5
const DECEL := 26.0
const JUMP_V := 8.2
const GRAVITY := 22.0
const COYOTE := 0.12
const JUMP_BUFFER := 0.14
const MODEL_YAW := 3.14159265

enum St { FREE, MANTLE, VAULT }

var state: int = St.FREE
var world: Node3D
var hud: CanvasLayer
var model: Node3D
var anim: AnimationPlayer

var cam_yaw := 0.0
var cam_pitch := -0.14
var pivot: Node3D
var pitch_node: Node3D
var spring: SpringArm3D
var cam: Camera3D

var scripted := false
var s_attack := false
var s_dir := Vector2.ZERO
var s_jump := false
var s_sprint := false

var _skel: Skeleton3D
var _guard_ready := false
var _guard_on := false
var _guard_base := {}
var wardrobe := {}
var disguised := false
var suspicion := 0.0
var _susp_env := false
var _head_idx := -1
var _neck_idx := -1
var _head_rest := Quaternion.IDENTITY
var _neck_rest := Quaternion.IDENTITY
var _head_t := 0.0
var _head_yaw := 0.0
var _cur_anim := ""
var _was_floor := true
var _prev_vy := 0.0
var _land_t := 0.0
var _land_power := 0.0
var _yaw_prev := 0.0
var _turn_rate := 0.0
var _coyote := 0.0
var _buffer := 0.0
var _st_t := 0.0
var _st_dur := 0.5
var _st_from := Vector3.ZERO
var _st_to := Vector3.ZERO
var _jump_latch := false

# --- melee ------------------------------------------------------------------
# one swing at a time, with the hit resolved partway through the clip rather than on the
# button press: the blade has to reach the enemy before anything happens
const ATK_LEN := 0.72
const ATK_HIT_AT := 0.26
const ATK_RANGE := 2.4
const ATK_DAMAGE := 34.0
const ATK_ARC := 0.10
# defence: a guard you hold, and a dodge with a short window where a blow passes through you.
# both cost stamina, so a fight is not a free exchange of hits.
const DODGE_LEN := 0.40
const DODGE_SPEED := 9.0
const DODGE_IFRAME := 0.30
const DODGE_COST := 0.28
const BLOCK_COST := 0.16
const BLOCK_ARC := 0.30
var blocking := false
var _iframe := 0.0
var _dodge_t := -1.0
var _dodge_dir := Vector3.ZERO
var s_block := false
var s_dodge := false
var blocks_made := 0
var dodges_made := 0
var dodges_avoided := 0
var guard_breaks := 0
var hp := 100.0
var max_hp := 100.0
var dead := false
var hurt_t := 0.0
var spawn_pos := Vector3.ZERO
var attacking := false
var _atk_t := 0.0
var _atk_hit := false
var _sword: Node3D

func setup(w: Node3D) -> void:
	world = w
	spawn_pos = global_position
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(52.0)
	var cs := CollisionShape3D.new()
	var caps := CapsuleShape3D.new()
	caps.radius = 0.36
	caps.height = 1.75
	cs.shape = caps
	cs.position = Vector3(0, 0.875, 0)
	add_child(cs)
	var mpath := OS.get_environment("MODEL")
	if mpath == "":
		mpath = "res://assets/hero/Superhero_Male_FullBody.gltf"
	model = load(mpath).instantiate()
	model.rotation.y = MODEL_YAW
	add_child(model)
	_fit_model()
	var skel: Skeleton3D = _find_skel(model)
	_skel = skel
	if skel != null:
		_head_idx = skel.find_bone("mixamorig_Head")
		if _head_idx < 0:
			_head_idx = skel.find_bone("Head")
		_neck_idx = skel.find_bone("mixamorig_Neck")
		if _neck_idx < 0:
			_neck_idx = skel.find_bone("Neck")
		# the head and neck animation tracks are stripped when the library clips are copied,
		# so these two bones stay in their rest pose and the head never moves. keep the rest
		# rotations and drive a small look on top of them every frame
		if _head_idx >= 0:
			_head_rest = skel.get_bone_pose_rotation(_head_idx)
		if _neck_idx >= 0:
			_neck_rest = skel.get_bone_pose_rotation(_neck_idx)
		# the Quaternius base body is a finished model: it gets the royal regalia only.
		# the older procedural body still needs the full hand-built costume.
		if OS.get_environment("FATHER") == "1":
			wardrobe = load("res://scripts/father.gd").build(skel, model)
		elif mpath.find("Superhero") >= 0 or mpath.find("quat") >= 0 or OS.get_environment("REGALIA") == "1":
			wardrobe = load("res://scripts/regalia.gd").build(skel, model)
		else:
			wardrobe = load("res://scripts/costume.gd").build(skel, model)
		process_priority = 100
	_attach_ual(model)
	_attach_sword(skel)
	anim = _find_anim(model)
	if anim != null:
		# the clip and the guard pose both write the arm bones; running the clip in physics
		# means the pose written after it in the same physics frame is the one that survives
		anim.playback_process_mode = AnimationPlayer.ANIMATION_PROCESS_PHYSICS
	if anim:
		for n in anim.get_animation_list():
			if n == "TPose":
				continue
			anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
		anim.play("Idle", 0.0)
		_cur_anim = "Idle"
	pivot = Node3D.new()
	pivot.position = Vector3(0, 1.62, 0)
	add_child(pivot)
	pitch_node = Node3D.new()
	pivot.add_child(pitch_node)
	spring = SpringArm3D.new()
	spring.spring_length = 3.9
	spring.margin = 0.25
	spring.collision_mask = 1
	pitch_node.add_child(spring)
	cam = Camera3D.new()
	cam.position = Vector3(0.34, 0, 3.9)
	cam.fov = 62.0
	cam.near = 0.1
	cam.far = 2000.0
	spring.add_child(cam)
	cam.current = true
	if DisplayServer.is_touchscreen_available():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# capture harness: DISGUISE=1 dresses him as a commoner, SUSPICION=0..1 pins the meter
	if OS.get_environment("DISGUISE") == "1":
		set_disguised(true)
	var sv := OS.get_environment("SUSPICION")
	if sv != "":
		suspicion = clampf(float(sv), 0.0, 1.0)
		_susp_env = true

# the weapon has to be in his hand while he swings, or the clip reads as a mime. It is built
# here rather than imported because it only has to sit in this rig's hand and read as bronze
# at a metre and a half: a straight blade, a short crossguard and a wrapped grip.
func _attach_sword(skel: Skeleton3D) -> void:
	if skel == null:
		return
	var bone := -1
	for n in ["mixamorig_RightHand", "hand_r", "RightHand"]:
		bone = skel.find_bone(n)
		if bone >= 0:
			break
	if bone < 0:
		return
	var ba := BoneAttachment3D.new()
	ba.bone_name = skel.get_bone_name(bone)
	skel.add_child(ba)
	var bronze := StandardMaterial3D.new()
	# a metal this scene has no environment to reflect goes black on any face the sun misses,
	# which is why the blade kept dying from one angle or another: less metal, more diffuse
	bronze.albedo_color = Color(0.70, 0.48, 0.21)
	bronze.metallic = 0.30
	bronze.roughness = 0.55
	var edge_mat := StandardMaterial3D.new()
	edge_mat.albedo_color = Color(0.14, 0.10, 0.07)
	edge_mat.roughness = 0.85
	edge_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var spine_mat := StandardMaterial3D.new()
	spine_mat.albedo_color = Color(0.62, 0.43, 0.18)
	spine_mat.metallic = 0.60
	spine_mat.roughness = 0.50
	var grip_mat := StandardMaterial3D.new()
	grip_mat.albedo_color = Color(0.24, 0.17, 0.12)
	grip_mat.roughness = 0.95
	grip_mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var root := Node3D.new()
	# the blade was modelled in the XY plane of the hand bone, which left it edge-on to the
	# camera: what showed was the thickness of the blade, not its face, which is why a correctly
	# built silhouette still read as a ribbon. Turned a quarter about its long axis so the flat
	# of the blade faces out from the body.
	root.rotation.y = 0.0
	ba.add_child(root)
	# A khopesh is the most recognisable object he owns, and a 3 cm rod at this camera is one
	# pixel wide, so it has to be modelled as a silhouette rather than a line: a wide blade,
	# straight for two thirds, then widening and hooking forward to a point, with a raised spine
	# down the middle so the two faces catch the sun differently.
	# A khopesh, built as one smooth outline mesh rather than stacked boxes. Three numbers matter:
	# the blade is 90 cm long and at most 9.5 cm wide (about one to nine and a half, which is what
	# makes it read as a blade and not a plank), it is straight for the first two thirds and hooks
	# only in the last quarter, and it comes to an actual point. The cross-section is a lens: two
	# flat faces meeting at a raised spine, so a metallic material puts a highlight down the middle
	# and the edges read as edges.
	var blade := _khopesh_blade(1.0, 0.0, bronze)
	root.add_child(blade)
	# no dark backing copy any more: on a 4.6 cm slab it enclosed the bronze on one face and
	# that is exactly what kept reading as a black sliver. The slab's own rim separates it.
	var guard := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(0.150, 0.026, 0.030)
	guard.mesh = gm
	guard.position = Vector3(0, 0.004, 0)
	guard.material_override = bronze
	root.add_child(guard)
	var grip := MeshInstance3D.new()
	var rm := BoxMesh.new()
	rm.size = Vector3(0.038, 0.135, 0.034)
	grip.mesh = rm
	grip.position = Vector3(0, -0.082, 0)
	grip.material_override = grip_mat
	root.add_child(grip)
	_sword = root

func _khopesh_blade(scale_w: float = 1.0, zoff: float = 0.0, mat: Material = null) -> MeshInstance3D:
	# A khopesh built as a solid slab, not a lens. A real blade is 4 mm thick, which is a fraction
	# of a pixel at this camera, so from any angle but square on it collapsed to a dark sliver.
	# Here the blade is 4.6 cm through and has a flat rim, so it reads as bronze from every angle
	# without touching the pose.
	var n := 26
	var L := 0.90
	var th := 0.023
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts_l: Array = []
	var pts_r: Array = []
	for i in range(n + 1):
		var t := float(i) / float(n)
		var y := L * t
		# a khopesh is a straight bar out of the grip, then a sickle that swells into a belly
		# and comes to a point. the old curve started at two thirds and only bent 8 cm, and the
		# width barely changed, so from behind - where he sees it every second - it was a bent
		# rod. the hook now starts at a third of the length, bends 17 cm, and the width nearly
		# triples before the point
		var cx := 0.0
		if t > 0.33:
			cx = 0.170 * pow((t - 0.33) / 0.67, 1.9)
		var hw := 0.020
		if t < 0.14:
			hw = 0.020 - 0.003 * (t / 0.14)
		elif t < 0.70:
			hw = 0.017 + 0.040 * pow((t - 0.14) / 0.56, 0.85)
		else:
			hw = 0.057 * (1.0 - pow((t - 0.70) / 0.30, 1.35)) + 0.0008
		hw *= scale_w
		cx *= scale_w
		pts_l.append(Vector3(cx - hw, y, zoff))
		pts_r.append(Vector3(cx + hw, y, zoff))
	for i in range(n):
		var l0: Vector3 = pts_l[i]
		var l1: Vector3 = pts_l[i + 1]
		var r0: Vector3 = pts_r[i]
		var r1: Vector3 = pts_r[i + 1]
		var lf0 := l0 + Vector3(0, 0, th)
		var lf1 := l1 + Vector3(0, 0, th)
		var rf0 := r0 + Vector3(0, 0, th)
		var rf1 := r1 + Vector3(0, 0, th)
		var lb0 := l0 - Vector3(0, 0, th)
		var lb1 := l1 - Vector3(0, 0, th)
		var rb0 := r0 - Vector3(0, 0, th)
		var rb1 := r1 - Vector3(0, 0, th)
		# the two flat faces
		_tri(st, lf0, rf0, rf1); _tri(st, lf0, rf1, lf1)
		_tri(st, lb0, rb1, rb0); _tri(st, lb0, lb1, rb1)
		# the rim down each edge, so the blade has a side you can see
		_tri(st, lf0, lb0, lb1); _tri(st, lf0, lb1, lf1)
		_tri(st, rf0, rf1, rb1); _tri(st, rf0, rb1, rb0)
	# tip and base caps
	var lfn: Vector3 = pts_l[n] + Vector3(0, 0, th)
	var rfn: Vector3 = pts_r[n] + Vector3(0, 0, th)
	var lbn: Vector3 = pts_l[n] - Vector3(0, 0, th)
	var rbn: Vector3 = pts_r[n] - Vector3(0, 0, th)
	_tri(st, lfn, lbn, rbn); _tri(st, lfn, rbn, rfn)
	var lfz: Vector3 = pts_l[0] + Vector3(0, 0, th)
	var rfz: Vector3 = pts_r[0] + Vector3(0, 0, th)
	var lbz: Vector3 = pts_l[0] - Vector3(0, 0, th)
	var rbz: Vector3 = pts_r[0] - Vector3(0, 0, th)
	_tri(st, lfz, rfz, rbz); _tri(st, lfz, rbz, lbz)
	st.index()
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	if mat != null:
		mi.material_override = mat
	return mi

func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

func _attach_ual(host: Node3D) -> void:
	# the Universal Animation Library carries the same rig, so its clips drive this body
	# directly. they are copied onto an AnimationPlayer rooted at the character.
	var ual: Node3D = load("res://assets/hero/UAL1_Standard.glb").instantiate()
	var src := _find_anim(ual)
	if src == null:
		ual.free()
		return
	var ap := AnimationPlayer.new()
	ap.name = "HeroAnim"
	host.add_child(ap)
	ap.root_node = ap.get_path_to(host)
	var lib := AnimationLibrary.new()
	for n in src.get_animation_list():
		if n == "A_TPose":
			continue
		var a: Animation = src.get_animation(n).duplicate(true)
		# the library's head/neck keys are authored against its own rest pose and fold this
		# body's head down into the chest, so those two bones keep the body's own rest pose
		for i in range(a.get_track_count() - 1, -1, -1):
			var tp := str(a.track_get_path(i))
			if tp.ends_with(":Head") or tp.ends_with(":neck_01"):
				a.remove_track(i)
		lib.add_animation(n, a)
	# the controller asks for Idle / Walk / Run / Sprint. the importer drops the library's
	# _Loop suffix, so Idle, Walk and Sprint already match, but the jog clip arrives as
	# Jog_Fwd and nothing was ever mapped onto Run. that missing name is what threw
	# "Animation not found: Run" every time he moved faster than a walk
	var alias := {"Run": "Jog_Fwd"}
	for want in alias:
		var src_name: String = alias[want]
		if lib.has_animation(src_name) and not lib.has_animation(want):
			lib.add_animation(want, lib.get_animation(src_name).duplicate(true))
	print("ANIMLIST has_Walk=", lib.has_animation("Walk"), " has_Run=", lib.has_animation("Run"), " has_Sprint=", lib.has_animation("Sprint"))
	ap.add_animation_library("", lib)
	ual.free()


func _fit_model() -> void:
	# The imported scene already carries the cm-to-m scale and the Z-up to Y-up rotation.
	model.position = Vector3(0, 0, 0)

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

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		cam_yaw -= event.relative.x * 0.0033
		cam_pitch = clamp(cam_pitch - event.relative.y * 0.0033, -1.1, 0.5)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_G:
		set_disguised(not disguised)
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _tick_look() -> void:
	if hud != null and hud.has_method("consume_look"):
		var d: Vector2 = hud.consume_look()
		cam_yaw -= d.x * 0.006
		cam_pitch = clamp(cam_pitch - d.y * 0.006, -1.1, 0.5)

func _input_dir() -> Vector2:
	if scripted:
		return s_dir
	var v := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		v.y += 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if hud != null and hud.has_method("get_joy"):
		var j: Vector2 = hud.get_joy()
		if j.length() > 0.12:
			v = j
	if v.length() > 1.0:
		v = v.normalized()
	return v

var stamina := 1.0
var exhausted := false

func _sprint_wanted() -> bool:
	if scripted:
		return s_sprint
	if Input.is_physical_key_pressed(KEY_SHIFT):
		return true
	if hud != null and hud.has_method("is_sprinting"):
		return hud.is_sprinting()
	return false

# running needs stamina: it drains while running, refills when walking or standing, and when it
# hits zero the player is walking until it has recovered to a quarter
func _sprint() -> bool:
	return _sprint_wanted() and not exhausted and stamina > 0.0

func _stamina_tick(delta: float) -> void:
	var moving := Vector2(velocity.x, velocity.z).length() > 0.6
	if _sprint_wanted() and moving and not exhausted:
		stamina = maxf(0.0, stamina - delta / 4.0)
		if stamina <= 0.0:
			exhausted = true
	else:
		stamina = minf(1.0, stamina + delta * (0.16 if moving else 0.30))
		if exhausted and stamina >= 0.25:
			exhausted = false
	if hud != null:
		hud.stamina = stamina
		hud.exhausted = exhausted

func _jump_now() -> bool:
	if scripted:
		var j := s_jump and not _jump_latch
		_jump_latch = s_jump
		return j
	if Input.is_physical_key_pressed(KEY_SPACE):
		return true
	if hud != null and hud.has_method("consume_jump"):
		return hud.consume_jump()
	return false

func _dir_from_input(v: Vector2) -> Vector3:
	if v.length() < 0.05:
		return Vector3.ZERO
	var f := -pitch_node.global_transform.basis.z
	f.y = 0.0
	f = f.normalized()
	var r := pitch_node.global_transform.basis.x
	r.y = 0.0
	r = r.normalized()
	return (f * v.y + r * v.x).normalized()

func set_disguised(on: bool) -> void:
	disguised = on
	if wardrobe.size() > 0:
		if wardrobe.has("regalia"):
			load("res://scripts/regalia.gd").set_disguised(wardrobe, on)
		else:
			load("res://scripts/costume.gd").set_disguised(wardrobe, on)
	if hud != null and hud.has_method("set_disguise_hint"):
		hud.set_disguise_hint(on)

# Royal dress draws attention from the guards; commoner clothes let it cool off.
func _tick_disguise(delta: float) -> void:
	if scripted:
		# no suspicion while the opening scene has the camera
		if hud != null:
			hud.disguise = suspicion
		return
	if hud != null and hud.has_method("consume_disguise") and hud.consume_disguise():
		set_disguised(not disguised)
	var near := 0.0
	if world != null:
		for e in world.npcs:
			if e["kind"] == "civ":
				continue
			var n: Node3D = e["node"]
			var d: float = n.global_position.distance_to(global_position)
			if d < 16.0:
				near = maxf(near, 1.0 - d / 16.0)
	if not _susp_env:
		if disguised:
			suspicion = maxf(0.0, suspicion - (0.10 + 0.16 * near) * delta)
		else:
			var rate: float = 0.26 if _sprint() else 0.15
			suspicion = minf(1.0, suspicion + near * rate * delta)
	if hud != null:
		hud.disguise = suspicion

func _physics_process(delta: float) -> void:
	if dead:
		velocity.x = 0.0
		velocity.z = 0.0
		if not is_on_floor():
			velocity.y -= GRAVITY * delta
		move_and_slide()
		_update_camera(delta)
		return
	_stamina_tick(delta)
	_tick_look()
	_tick_defence(delta)
	_tick_attack(delta)
	_tick_disguise(delta)
	if state != St.FREE:
		_tick_action(delta)
		_update_camera(delta)
		_update_anim(delta, 0.0)
		return
	var input_dir := _input_dir()
	var dir := _dir_from_input(input_dir)
	var sprint := _sprint()
	var target_speed := RUN_SPEED if sprint else WALK_SPEED
	if blocking:
		target_speed = WALK_SPEED * 0.45
	var horiz := Vector3(velocity.x, 0.0, velocity.z)
	if _dodge_t >= 0.0:
		var f: float = 1.0 - clampf(_dodge_t / DODGE_LEN, 0.0, 1.0)
		horiz = _dodge_dir * DODGE_SPEED * (0.25 + 0.75 * f)
	elif dir.length() < 0.05:
		horiz = horiz.move_toward(Vector3.ZERO, DECEL * delta)
	else:
		horiz = horiz.move_toward(dir * target_speed, (ACCEL if is_on_floor() else AIR_ACCEL) * delta)
	velocity.x = horiz.x
	velocity.z = horiz.z
	if is_on_floor():
		_coyote = COYOTE
	else:
		_coyote -= delta
		velocity.y -= GRAVITY * delta
	if _jump_now():
		_buffer = JUMP_BUFFER
	else:
		_buffer -= delta
	if _buffer > 0.0 and _coyote > 0.0:
		velocity.y = JUMP_V
		_buffer = 0.0
		_coyote = 0.0
	if is_on_floor() and horiz.length() > 3.4 and dir.length() > 0.5:
		if _try_vault(dir):
			return
	if not is_on_floor() and dir.length() > 0.2 and velocity.y < 5.0:
		if _try_mantle(dir):
			return
	_prev_vy = velocity.y
	move_and_slide()
	if is_on_floor() and not _was_floor and _prev_vy < -3.0:
		_land_t = 0.26
		_land_power = clamp((-_prev_vy - 3.0) / 7.0, 0.0, 1.0)
	_was_floor = is_on_floor()
	if blocking:
		var bf := -pitch_node.global_transform.basis.z
		model.rotation.y = lerp_angle(model.rotation.y, atan2(bf.x, bf.z), clamp(10.0 * delta, 0.0, 1.0))
	if dir.length() > 0.05:
		# the model's own forward is +Z, so the yaw is the heading itself; adding
		# MODEL_YAW here turned him round to face the camera while walking away
		var target_yaw := atan2(dir.x, dir.z)
		model.rotation.y = lerp_angle(model.rotation.y, target_yaw, clamp(14.0 * delta, 0.0, 1.0))
	_update_camera(delta)
	_update_anim(delta, horiz.length())
	_apply_guard_pose()

var _slip_foot := -1
var _slip_prev := Vector3.ZERO
var _slip_min_y := 1e9
var _slip_frames := 0
var _slip_acc := 0.0
var _slip_n := 0

func _slip(delta: float) -> void:
	if _slip_foot < 0:
		var sk := _find_skel(model)
		if sk == null:
			return
		for i in sk.get_bone_count():
			if sk.get_bone_name(i).to_lower().ends_with("leftfoot"):
				_slip_foot = i
				break
		return
	var sk2 := _find_skel(model)
	var t: Transform3D = sk2.get_bone_global_pose(_slip_foot)
	var wp: Vector3 = sk2.global_transform * t.origin
	_slip_min_y = minf(_slip_min_y, wp.y)
	_slip_frames += 1
	if _slip_frames > 90:
		_slip_min_y += 0.5
		_slip_frames = 0
	var contact: bool = wp.y < _slip_min_y + 0.04 and is_on_floor() and velocity.length() > 1.0
	if contact:
		_slip_acc += Vector2(wp.x - _slip_prev.x, wp.z - _slip_prev.z).length() / maxf(delta, 0.0001)
		_slip_n += 1
	elif _slip_n > 4:
		print("SLIP contact_foot_speed=", snappedf(_slip_acc / float(_slip_n), 0.01), " player_speed=", snappedf(velocity.length(), 0.01), " clip=", _cur_anim, " scale=", snappedf(anim.speed_scale, 0.01))
		_slip_acc = 0.0
		_slip_n = 0
	_slip_prev = wp

func _apply_grip() -> void:
	# close the right fist around the mace shaft so the hand reads as holding it
	var curls := {
		"index_01_r": 1.10, "index_02_r": 1.25, "index_03_r": 0.95,
		"middle_01_r": 1.15, "middle_02_r": 1.30, "middle_03_r": 1.00,
		"ring_01_r": 1.15, "ring_02_r": 1.30, "ring_03_r": 1.00,
		"pinky_01_r": 1.10, "pinky_02_r": 1.25, "pinky_03_r": 0.95,
		"thumb_01_r": 0.45, "thumb_02_r": 0.55,
	}
	for b in curls.keys():
		var i: int = _skel.find_bone(b)
		if i < 0:
			continue
		var rest: Transform3D = _skel.get_bone_global_rest(i)
		var axis: Vector3 = (rest.basis.inverse() * Vector3(0, 0, 1)).normalized()
		if b.begins_with("thumb"):
			axis = (rest.basis.inverse() * Vector3(0, 1, 0)).normalized()
		_skel.set_bone_pose_rotation(i, Quaternion(axis, curls[b]))

func _process(delta: float) -> void:
	if _skel == null or _head_idx < 0 or anim == null:
		return
	# the old procedural costume drew its own painted head and shrank the imported one to
	# hide it; the Quaternius body keeps its real head.
	if wardrobe.has("regalia"):
		_skel.set_bone_pose_scale(_head_idx, Vector3.ONE)
	else:
		_skel.set_bone_pose_scale(_head_idx, Vector3(0.04, 0.04, 0.04))
	# a head that never moves reads as a mannequin, so this drives a small look on top of the
	# stripped tracks: he scans slowly when idle, looks a little into the direction he is
	# turning, and his head steadies itself against the stride instead of bobbing with it
	hurt_t = maxf(hurt_t - delta, 0.0)
	_head_t += delta
	var moving := velocity.length() > 0.4
	var scan := sin(_head_t * 0.55) * 0.16 + sin(_head_t * 0.21 + 1.7) * 0.07
	var lead := clampf(_head_yaw * 0.9, -0.30, 0.30)
	var nod := sin(_head_t * 1.7) * 0.03
	if moving:
		nod += sin(_head_t * 9.0) * -0.022
	var want := scan * (0.45 if moving else 1.0) + lead
	# the body's rest head pose sits about seventeen degrees down; lift it so he looks level
	# and then let the small nod ride on top
	var off := Quaternion(Vector3.UP, want) * Quaternion(Vector3.RIGHT, nod + 0.17)
	_skel.set_bone_pose_rotation(_head_idx, _head_rest * off)
	if _neck_idx >= 0:
		_skel.set_bone_pose_rotation(_neck_idx, _neck_rest * Quaternion(Vector3.UP, want * 0.45))

func _update_land(delta: float) -> void:
	var yr: float = model.rotation.y - _yaw_prev
	if yr > PI:
		yr -= TAU
	elif yr < -PI:
		yr += TAU
	_yaw_prev = model.rotation.y
	_turn_rate = lerpf(_turn_rate, absf(yr) / maxf(delta, 0.0001), 0.25)
	_head_yaw = lerpf(_head_yaw, clampf(yr / maxf(delta, 0.0001), -2.0, 2.0), 0.2)
	_land_t = maxf(_land_t - delta, 0.0)
	var dip := 0.0
	if _land_t > 0.0:
		dip = -0.20 * _land_power * sin(PI * (1.0 - _land_t / 0.26))
	model.position.y = dip
	pivot.position.y = 1.62 + dip * 0.45

func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	q.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q)

func _ledge_top(p: Vector3) -> float:
	var down := _ray(p + Vector3.UP * 3.2, p + Vector3.DOWN * 0.25)
	if down.is_empty():
		return -999.0
	return (down.position as Vector3).y

func _try_vault(dir: Vector3) -> bool:
	var feet := global_position
	var from := feet + Vector3.UP * 0.85
	var hit := _ray(from, from + dir * 1.15)
	if hit.is_empty():
		return false
	var p: Vector3 = hit.position
	var top := _ledge_top(p)
	var dh := top - feet.y
	if dh < 0.35 or dh > 1.55:
		return false
	if not _ray(p + Vector3.UP * 0.05 + dir * 0.1, p + Vector3.UP * 1.9).is_empty():
		return false
	state = St.VAULT
	_st_t = 0.0
	_st_dur = 0.45
	_st_from = feet
	_st_to = Vector3(p.x, top + 0.06, p.z) + dir * 1.15
	velocity = Vector3.ZERO
	return true

func _try_mantle(dir: Vector3) -> bool:
	var feet := global_position
	var from := feet + Vector3.UP * 1.15
	var hit := _ray(from, from + dir * 0.85)
	if hit.is_empty():
		return false
	var p: Vector3 = hit.position
	var top := _ledge_top(p)
	var dh := top - feet.y
	if dh < 1.35 or dh > 2.95:
		return false
	if not _ray(p + Vector3.UP * 0.05 + dir * 0.15, p + Vector3.UP * 2.0).is_empty():
		return false
	state = St.MANTLE
	_st_t = 0.0
	_st_dur = 0.85
	_st_from = feet
	_st_to = Vector3(p.x, top + 0.06, p.z) + dir * 0.55
	velocity = Vector3.ZERO
	return true

func _tick_action(delta: float) -> void:
	_st_t += delta
	var t: float = clamp(_st_t / _st_dur, 0.0, 1.0)
	var pos := _st_from
	if state == St.VAULT:
		pos = _st_from.lerp(_st_to, t)
		pos.y += sin(t * PI) * 0.30
	else:
		var rise: float = clamp(t / 0.62, 0.0, 1.0)
		pos.y = lerp(_st_from.y, _st_to.y, rise)
		var fwd: float = clamp((t - 0.55) / 0.45, 0.0, 1.0)
		pos.x = lerp(_st_from.x, _st_to.x, fwd)
		pos.z = lerp(_st_from.z, _st_to.z, fwd)
	global_position = pos
	velocity = Vector3.ZERO
	if t >= 1.0:
		state = St.FREE
		velocity = Vector3.ZERO

func _update_camera(delta: float) -> void:
	pivot.position = pivot.position.lerp(Vector3(0, 1.62, 0), clamp(10.0 * delta, 0.0, 1.0))
	pivot.rotation.y = cam_yaw
	pitch_node.rotation.x = cam_pitch

func snap_camera() -> void:
	pivot.position = Vector3(0, 1.62, 0)
	pivot.rotation.y = cam_yaw
	pitch_node.rotation.x = cam_pitch

# taking a hit: health down, a flinch clip, a shove back, and a death that restarts the
# encounter instead of freezing the game. hud.health drives the ring on the HUD.
func hurt(dmg: float, from: Vector3) -> void:
	if dead:
		return
	if OS.get_environment("ATKLOG") != "":
		print("HURT dmg=", dmg, " iframe=", _iframe, " blocking=", blocking, " dodge_t=", _dodge_t)
	if _iframe > 0.0:
		dodges_avoided += 1
		if OS.get_environment("ATKLOG") != "":
			print("DODGE the blow passed through, hp=", hp)
		return
	if blocking:
		var to_att := from - global_position
		to_att.y = 0.0
		var fwd := -pitch_node.global_transform.basis.z
		fwd.y = 0.0
		if to_att.length() > 0.01 and fwd.normalized().dot(to_att.normalized()) > BLOCK_ARC:
			if stamina > 0.10:
				stamina = maxf(stamina - BLOCK_COST, 0.0)
				blocks_made += 1
				velocity -= to_att.normalized() * 0.9
				if hud != null:
					hud.block_flash = 0.22
				if OS.get_environment("ATKLOG") != "":
					print("BLOCK absorbed ", dmg, " hp=", hp, " stamina=", stamina)
				return
			guard_breaks += 1
			dmg *= 0.5
			if OS.get_environment("ATKLOG") != "":
				print("GUARD BROKEN, half damage ", dmg)
	hp = maxf(hp - dmg, 0.0)
	hurt_t = 0.30
	var d := global_position - from
	d.y = 0.0
	if d.length() > 0.01:
		velocity += d.normalized() * 2.2
	if hud != null:
		hud.health = hp
	if hp <= 0.0:
		_die()
	else:
		_play_once("Hit_Chest")

func _play_once(n: String) -> void:
	if anim == null or not anim.has_animation(n):
		return
	var a: Animation = anim.get_animation(n)
	a.loop_mode = Animation.LOOP_NONE
	anim.play(n, 0.05)
	_cur_anim = n

func _die() -> void:
	if dead:
		return
	dead = true
	attacking = false
	velocity = Vector3.ZERO
	_play_once("Death01")
	print("PLAYER DEAD")
	if world != null and world.has_method("on_player_died"):
		world.on_player_died(self)
	await get_tree().create_timer(2.2).timeout
	_respawn()

func _respawn() -> void:
	hp = max_hp
	dead = false
	hurt_t = 0.0
	if hud != null:
		hud.health = hp
	global_position = spawn_pos + Vector3(0, 0.3, 0)
	velocity = Vector3.ZERO
	if anim != null and anim.has_animation("Idle"):
		anim.play("Idle", 0.2)
		_cur_anim = "Idle"
	print("PLAYER RESPAWN hp=", hp)

func _apply_guard_pose() -> void:
	if _skel == null or not blocking:
		return
	if OS.get_environment("GUARDLOG") != "" and not _guard_ready:
		_guard_ready = true
		var names := []
		for i in _skel.get_bone_count():
			names.append(_skel.get_bone_name(i))
		print("GUARD bones=", names.slice(0, 24))
		print("GUARD arm idx R=", _skel.find_bone("mixamorig_RightArm"), " L=", _skel.find_bone("mixamorig_LeftArm"))
	# a guard has to read as a guard: the sword arm comes up across the body and the off arm
	# closes in front of the chest, applied on top of whatever clip is playing
	if _guard_base.is_empty():
		for nm in ["upperarm_r", "lowerarm_r", "upperarm_l", "lowerarm_l"]:
			var bi := _skel.find_bone(nm)
			if bi >= 0:
				_guard_base[bi] = _skel.get_bone_pose_rotation(bi)
	# the rig is UE-named (upperarm_r, lowerarm_r), with the mixamo names as a fallback
	var offs := [
		[["upperarm_r", "mixamorig_RightArm"], Vector3(0.0, 0.30, -0.75)],
		[["lowerarm_r", "mixamorig_RightForeArm"], Vector3(0.0, 0.0, -1.85)],
		[["upperarm_l", "mixamorig_LeftArm"], Vector3(0.0, -0.30, 0.70)],
		[["lowerarm_l", "mixamorig_LeftForeArm"], Vector3(0.0, 0.0, 1.75)],
	]
	for pair in offs:
		var idx := -1
		for nm in pair[0]:
			idx = _skel.find_bone(nm)
			if idx >= 0:
				break
		if idx < 0:
			continue
		var base: Quaternion = _guard_base.get(idx, _skel.get_bone_pose_rotation(idx))
		_skel.set_bone_pose_rotation(idx, base * Quaternion.from_euler(pair[1]))

func _block_wanted() -> bool:
	if scripted:
		return s_block
	if Input.is_physical_key_pressed(KEY_K) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		return true
	if hud != null and hud.has_method("is_blocking"):
		return hud.is_blocking()
	return false

func _dodge_wanted() -> bool:
	if scripted:
		var w := s_dodge
		s_dodge = false
		return w
	if Input.is_physical_key_pressed(KEY_L):
		return true
	if hud != null and hud.has_method("consume_dodge"):
		return hud.consume_dodge()
	return false

func _tick_defence(delta: float) -> void:
	if _iframe > 0.0:
		_iframe = maxf(_iframe - delta, 0.0)
	if _dodge_t >= 0.0:
		_dodge_t += delta
		if _dodge_t >= DODGE_LEN:
			_dodge_t = -1.0
	blocking = false
	if _guard_on and (dead or state != St.FREE or attacking or _dodge_t >= 0.0 or not _block_wanted()):
		_guard_on = false
		if anim != null:
			anim.play(_cur_anim, 0.15)
		if _sword != null:
			_sword.rotation.y = 0.0
			_sword.rotation.x = 0.0
	if dead or state != St.FREE or attacking or _dodge_t >= 0.0:
		return
	if _block_wanted() and stamina > 0.02:
		blocking = true
		if not _guard_on:
			_guard_on = true
			_guard_base.clear()
			if _skel != null:
				for nm in ["upperarm_r", "lowerarm_r", "upperarm_l", "lowerarm_l"]:
					var bi := _skel.find_bone(nm)
					if bi >= 0:
						_guard_base[bi] = _skel.get_bone_pose_rotation(bi)
			if anim != null:
				anim.pause()
			# the same roll the swing is keyed through: without it the blade shows its edge,
			# which is why the guard read as a black shape above his head
			if _sword != null:
				_sword.rotation.y = PI * 0.5
				# and pitched forward so the point sits clear of the eye line: a guard that
				# hides the face is a guard nobody can read
				_sword.rotation.x = 0.0
		return
	if _dodge_wanted() and stamina >= DODGE_COST:
		_start_dodge()

func _start_dodge() -> void:
	var dir := _dir_from_input(_input_dir())
	if dir.length() < 0.1:
		dir = global_transform.basis.z
	dir.y = 0.0
	_dodge_dir = dir.normalized()
	_dodge_t = 0.0
	_iframe = DODGE_IFRAME
	stamina = maxf(stamina - DODGE_COST, 0.0)
	dodges_made += 1
	velocity = _dodge_dir * DODGE_SPEED
	if OS.get_environment("ATKLOG") != "":
		print("DODGE start dir=", _dodge_dir, " stamina=", stamina)

func _attack_wanted() -> bool:
	if scripted:
		return s_attack
	if Input.is_physical_key_pressed(KEY_J) or Input.is_physical_key_pressed(KEY_F):
		return true
	if hud != null and hud.has_method("consume_attack"):
		return hud.consume_attack()
	return false

func _tick_attack(delta: float) -> void:
	if attacking:
		_atk_t += delta
		# the wrist rolls the blade through the swing: no single fixed roll shows the flat both
		# standing still and at the moment the blow lands, so it is keyed between the two. Judge
		# it in those two poses, not in between.
		if _sword != null:
			_sword.rotation.y = PI * 0.5 * clampf(_atk_t / ATK_HIT_AT, 0.0, 1.0)
		if not _atk_hit and _atk_t >= ATK_HIT_AT:
			_atk_hit = true
			_swing_hits()
		if _atk_t >= ATK_LEN:
			attacking = false
			_cur_anim = ""
			if _sword != null:
				_sword.rotation.y = 0.0
		return
	if state != St.FREE:
		return
	if _attack_wanted():
		attacking = true
		_atk_t = 0.0
		_atk_hit = false
		_cur_anim = "Sword_Attack"
		if anim != null and anim.has_animation("Sword_Attack"):
			anim.speed_scale = 1.30
			anim.play("Sword_Attack", 0.06)
		if OS.get_environment("ATKLOG") != "":
			print("ATK swing")

# the swing goes where the camera looks, which is what a third-person melee expects: the body
# turns toward movement, so the body's own forward is the wrong frame to test against
func _swing_hits() -> void:
	var f := -pitch_node.global_transform.basis.z
	f.y = 0.0
	f = f.normalized()
	var landed := 0
	var list := get_tree().get_nodes_in_group("enemy")
	for e in list:
		if e == null or not is_instance_valid(e):
			continue
		if e.get("dead") == true:
			continue
		var d: Vector3 = e.global_position - global_position
		d.y = 0.0
		if d.length() > ATK_RANGE:
			continue
		if d.length() > 0.05 and f.dot(d.normalized()) < ATK_ARC:
			continue
		landed += 1
		e.hit(ATK_DAMAGE, global_position)
	if OS.get_environment("ATKLOG") != "":
		print("ATK landed=", landed, " of ", list.size())

func _update_anim(delta: float, speed: float) -> void:
	if anim == null:
		return
	if _guard_on or blocking:
		return
	if attacking:
		return
	var target := "Idle"
	if state != St.FREE:
		target = "Run"
	elif not is_on_floor():
		target = "Run"
	elif speed > RUN_SPEED * 0.93 and anim.has_animation("Sprint"):
		target = "Sprint"
	elif speed > RUN_SPEED * 0.55:
		target = "Run"
	elif speed > 0.3:
		target = "Walk"
	if target != _cur_anim:
		anim.play(target, 0.22)
		_cur_anim = target
	# exact ratio of ground speed to the clip's own ground speed: no foot sliding
	if target == "Walk":
		anim.speed_scale = clamp(speed / CLIP_WALK_SPEED, 0.55, 1.7)
	elif target == "Run" or target == "Sprint":
		anim.speed_scale = clamp(speed / CLIP_RUN_SPEED, 0.55, 1.7) if is_on_floor() else 0.7
	else:
		# a pivot step when turning in place, otherwise settle to idle
		anim.speed_scale = clamp(1.0 + absf(_turn_rate) * 0.10, 1.0, 1.8)
	_update_land(delta)
	if OS.get_environment("SLIP") == "1":
		_slip(delta)
