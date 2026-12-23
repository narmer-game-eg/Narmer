extends CharacterBody3D
# A fighter that can be hit.
#
# The point of this file is the reaction, not the intelligence. An enemy that plays its idle
# through a sword hit makes the attack feel like nothing happened, so every hit here has to be
# visible in three ways: the body takes the Hit_Chest clip, it is pushed back, and the health
# goes down. When the health runs out it plays Death01 and stays down, and that is what ends an
# encounter.
#
# Not built here yet: it does not chase, block, or hit back.

const GRAVITY := 22.0
const WALK_SPEED := 1.45
# his own swing: a wind-up the player can see, then the blow, then a cooldown long enough that
# losing is a matter of standing in the wrong place twice, not of being ground down
const ATK_RANGE := 2.0
const ATK_HIT_AT := 0.52
const ATK_LEN := 0.95
const ATK_COOLDOWN := 1.5
const ATK_DAMAGE := 12.0

var world: Node3D
var model: Node3D
var anim: AnimationPlayer
var hp := 100.0
var max_hp := 100.0
var dead := false
var engaged := false
var flinch := 0.0
var atk_t := -1.0
var atk_cd := 0.0
var atk_hit := false

func setup(w: Node3D, at: Vector3, yaw: float) -> void:
	world = w
	position = at
	rotation.y = yaw
	collision_layer = 4
	collision_mask = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36
	cap.height = 1.75
	cs.shape = cap
	cs.position = Vector3(0, 0.875, 0)
	add_child(cs)
	# the enemy is built on the same body as the villagers rather than as a flat linen lump:
	# body_npc dresses this rig the way the crowd in the yard is dressed (tunic, kilt, hair) and
	# brings the same animation library, so he reads as a man from this world instead of a
	# mannequin lunging at the king.
	var bn := Node3D.new()
	bn.set_script(load("res://scripts/body_npc.gd"))
	bn.play_clip = "Idle"
	# a linen kilt in a different tone from the king's, so in a fight the two men are not two
	# white kilts at a glance
	bn.kilt_tint = Color(0.86, 0.74, 0.52)
	add_child(bn)
	model = bn.body
	if model == null:
		model = load("res://assets/hero/Superhero_Male_FullBody.gltf").instantiate()
		model.rotation.y = PI
		add_child(model)
		_build_anim()
		_wrap_skin()
	anim = bn.anim if bn.anim != null else _find_anim(model)
	_play("Sword_Idle", 0.0)
	_attach_spear()
	add_to_group("enemy")

# An unarmed man lunging at the king reads as reaching for him, not striking. He carries a spear,
# and it hangs off his body rather than his hand: the hand bone turned it at the ground in the
# strike pose, and a weapon whose direction is set by the man's facing cannot point at the floor.
# It thrusts forward as he swings.
var _spear_root: Node3D

func _attach_spear() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.36, 0.25, 0.15)
	wood.roughness = 0.92
	wood.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color(0.55, 0.37, 0.16)
	bronze.metallic = 0.75
	bronze.roughness = 0.34
	var root := Node3D.new()
	# the shaft runs along local +Y, and the whole thing is turned to lie along his forward.
	# it is scaled to 0.8 and its butt is put at his hand: unscaled and centred on his body it
	# was 1.9 m of pole with 0.6 m of it behind him, which on screen read as a beam lying
	# across the yard with nobody holding it. Now it runs 1.8 m forward from the hand.
	# the butt sits at his hand and the point is aimed every frame at the man he is fighting,
	# instead of being turned by a baked-in rotation guessed from the rig's axes. Two attempts
	# at that guess sent 1.8 m of pole out sideways across the yard.
	root.position = Vector3(0.30, 1.06, 0.06)
	root.scale = Vector3(0.80, 0.80, 0.80)
	add_child(root)
	_spear_root = root
	var shaft := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.016
	cm.bottom_radius = 0.019
	cm.height = 1.90
	cm.radial_segments = 8
	shaft.mesh = cm
	shaft.material_override = wood
	shaft.position = Vector3(0, 0.85, 0)
	root.add_child(shaft)
	# a bronze leaf blade on a short socket, wide in the middle and pointed
	var blade := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.070, 0.30, 0.010)
	blade.mesh = bm
	blade.material_override = bronze
	blade.position = Vector3(0, 1.58, 0)
	root.add_child(blade)
	var tip := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.0
	tm.bottom_radius = 0.035
	tm.height = 0.15
	tm.radial_segments = 8
	tip.mesh = tm
	tip.material_override = bronze
	tip.position = Vector3(0, 1.79, 0)
	root.add_child(tip)
	var bind := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 0.024
	rm.bottom_radius = 0.024
	rm.height = 0.08
	rm.radial_segments = 8
	bind.mesh = rm
	bind.material_override = bronze
	bind.position = Vector3(0, 1.40, 0)
	root.add_child(bind)

func _build_anim() -> void:
	var ual: Node3D = load("res://assets/hero/UAL1_Standard.glb").instantiate()
	var src := _find_anim(ual)
	if src == null:
		ual.free()
		return
	var ap := AnimationPlayer.new()
	ap.name = "EnemyAnim"
	model.add_child(ap)
	ap.root_node = ap.get_path_to(model)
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
	ap.add_animation_library("", lib)
	anim = ap
	ual.free()

func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c in n.get_children():
		var r := _find_anim(c)
		if r != null:
			return r
	return null

# only for the fallback body: a plain linen wrap so it is not a bare mesh
func _wrap_skin() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.66, 0.58, 0.44)
	m.roughness = 1.0
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	for n in model.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.material_override = m

func _play(n: String, blend: float) -> void:
	if anim != null and anim.has_animation(n):
		anim.play(n, blend)

func _play_once(n: String) -> void:
	if anim == null or not anim.has_animation(n):
		return
	var a: Animation = anim.get_animation(n)
	a.loop_mode = Animation.LOOP_NONE
	anim.play(n, 0.05)

# returns true when the hit landed, so the caller can count them
func hit(dmg: float, from: Vector3) -> bool:
	if dead:
		return false
	hp = maxf(hp - dmg, 0.0)
	engaged = true
	flinch = 0.22
	var d := global_position - from
	d.y = 0.0
	if d.length() > 0.01:
		velocity += d.normalized() * 0.9
		_face(from)
	if hp <= 0.0:
		_die()
	else:
		_play_once("Hit_Chest")
		await get_tree().create_timer(0.5).timeout
		if not dead:
			_play("Sword_Idle", 0.2)
	return true

func _tick_attack(delta: float) -> void:
	if dead or world == null or world.player == null:
		return
	var pl = world.player
	var d: float = global_position.distance_to(pl.global_position)
	if atk_t < 0.0:
		atk_cd = maxf(atk_cd - delta, 0.0)
		if engaged and atk_cd <= 0.0 and d <= ATK_RANGE and not pl.get("dead"):
			atk_t = 0.0
			atk_hit = false
			_play_once("Sword_Attack")
			if OS.get_environment("ATKLOG") != "":
				print("ENEMY swing at ", snappedf(d, 0.01))
		return
	atk_t += delta
	if _spear_root != null:
		# the thrust: the point comes forward as the arm swings and draws back after
		var th: float = sin(PI * clampf(atk_t / ATK_LEN, 0.0, 1.0))
		_spear_root.position.z = 0.06 + 0.30 * th
		if pl != null and is_instance_valid(pl):
			var aim: Vector3 = (pl.global_position + Vector3.UP * 1.10 - _spear_root.global_position)
			if aim.length() > 0.1:
				aim = aim.normalized()
				var upv := Vector3.UP if absf(aim.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
				var bx := aim.cross(upv).normalized()
				var bz := bx.cross(aim).normalized()
				_spear_root.global_transform.basis = Basis(bx, aim, bz).scaled(Vector3(0.80, 0.80, 0.80))
	if not atk_hit and atk_t >= ATK_HIT_AT:
		atk_hit = true
		if d <= ATK_RANGE + 0.5 and not pl.get("dead"):
			pl.hurt(ATK_DAMAGE, global_position)
			if OS.get_environment("ATKLOG") != "":
				print("ENEMY hit player hp=", pl.hp)
	if atk_t >= ATK_LEN:
		atk_t = -1.0
		if _spear_root != null:
			_spear_root.position.z = 0.06
		atk_cd = ATK_COOLDOWN
		_play("Sword_Idle", 0.2)

func _face(at: Vector3) -> void:
	var d := at - global_position
	d.y = 0.0
	if d.length() > 0.05:
		rotation.y = atan2(d.x, d.z)

func _die() -> void:
	dead = true
	velocity = Vector3.ZERO
	collision_layer = 0
	_play_once("Death01")
	print("ENEMY DEAD hp=", hp)
	if world != null and world.has_method("on_enemy_died"):
		world.on_enemy_died(self)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0
	# once he has been hit he closes in. Without this a swing pushes him out of reach and the
	# fight stalls at arm's length with both of them standing still
	var want := Vector3.ZERO
	# he engages when the player comes close, not only when he is hit: otherwise a player who
	# walks up to an enemy and does nothing is standing next to a statue
	if not dead and not engaged and world != null and world.player != null:
		if global_position.distance_to(world.player.global_position) < 4.0:
			engaged = true
	if not dead and engaged and world != null and world.player != null:
		var d: Vector3 = world.player.global_position - global_position
		d.y = 0.0
		_face(world.player.global_position)
		if d.length() > 1.75:
			want = d.normalized() * WALK_SPEED
	velocity.x = move_toward(velocity.x, want.x, 9.0 * delta)
	velocity.z = move_toward(velocity.z, want.z, 9.0 * delta)
	move_and_slide()
	_tick_attack(delta)
	# the flinch is a physical tilt, so the reaction reads even between two animation clips
	if model != null:
		flinch = maxf(flinch - delta, 0.0)
		var t := flinch / 0.22
		model.rotation.x = -0.16 * t
