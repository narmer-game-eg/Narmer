extends Node
# Chapter 4 of the PDF: "الفصل الرابع: قطع الإمدادات (اغتيال قائد المرتزقة)".
#
# From the PDF, word for word, the three lines spoken in this chapter (the last words of
# (سيخم) and نعرمر's one answer), and the situation its Events line gives:
# "يتسلل نعرمر ليلاً إلى ميناء النهر، يحرق سفن الإمداد، ويستجوب أحد قادة المرتزقة ليعرف
# مكان اختباء (سيخم) في حصن المستنقعات. يخطط نعرمر لاغتياله بصمت ليفقد ملك الشمال خط
# دفاعه الأول."
#
# INVENTED, because the PDF gives no scene for it: the harbour layout, the quay, the three
# ships and how they burn, the braziers, the captain's presence and the two narration
# captions that stand in for his interrogation (the PDF gives him no words), the marsh
# fortress, the reeds, the torch, how (سيخم) is found slumped against the wall, the blood,
# every objective and every camera angle.
#
# NO VOICE: this chapter has no recordings, so these lines are subtitle only.

var world: Node3D
var hud
var player
var cam: Camera3D
var sfx: AudioStreamPlayer
var captain: Node3D
var sekhem: Node3D
var marker: Node3D
var ships: Array = []
var fires: Array = []
var burnt := 0
var busy := false
var started := false
var finished := false
var step := 0
var fort_done := false
var t := 0.0

# the harbour runs east of the town; the fort is further along the marsh
const ARRIVE := Vector3(0.0, 0.0, 63.5)
const CAPTAIN := Vector3(-9.4, 0.0, 58.4)
const FORT := Vector3(-30.0, 0.0, 64.0)
const FORT_Y := 0.06
const QUAY_Y := 0.55
const SHIP_Z := 71.0

const LINES := [
	["سيخم (مصدوماً)", ["من أنت؟ لم ترسلني الملك إلى هنا ليموت رجالي في الظلام!"], 0.0],
	["نعرمر", ["أنا نهاية المرتزقة في هذه الأرض، أخبرني، لمن كان يُرسل هذا الذهب؟"], 0.0],
	["سيخم (يسعل دماً)", ["إلى... كبير الكهنة (خوفو-نخت)... إنه يشتري ولاء القبائل به... لن تصل إلى الملك... ما دام الكاهن حياً..."], 0.55],
]

func _ready() -> void:
	world = get_parent()
	_build()
	if OS.get_environment("CH4TEST") != "":
		call_deferred("_test_start")

func _test_start() -> void:
	hud = world.hud
	player = world.player
	await get_tree().create_timer(0.4).timeout
	begin()

func begin() -> void:
	if started:
		return
	started = true
	busy = true
	hud = world.hud
	player = world.player
	sfx = AudioStreamPlayer.new()
	add_child(sfx)
	hud.title.text = "نعرمر — الفصل الرابع"
	_night()
	await _fade(1.0, 0.6)
	player.set_disguised(true)
	player.global_position = Vector3(ARRIVE.x, QUAY_Y + 0.06, ARRIVE.z)
	player.velocity = Vector3.ZERO
	player.cam_yaw = PI
	player.model.rotation.y = 0.0
	if player.cam != null:
		player.cam.current = true
	if player.has_method("snap_camera"):
		player.snap_camera()
	hud.objective = "أحرق سفن الإمداد (0/3)"
	hud.caption = "(ميناء النهر، ليلاً)"
	hud.root.queue_redraw()
	await _fade(0.0, 0.8)
	await _wait(2.6)
	hud.caption = ""
	hud.root.queue_redraw()
	await _shot("01_quay")
	busy = false
	if OS.get_environment("CH4SHOT") != "":
		await _shot_driver()

func _shot_driver() -> void:
	await _wait(0.6)
	# one ship alight, then the captain, then the fort
	cam = Camera3D.new()
	cam.near = 0.05
	world.add_child(cam)
	_cam(Vector3(-16.0, 4.2, 68.0), Vector3(4.0, 1.6, 72.5), 54.0)
	await _shot("01b_harbour")
	cam.queue_free()
	cam = null
	_burn(ships[1])
	await _wait(1.2)
	cam = Camera3D.new()
	cam.near = 0.05
	world.add_child(cam)
	_cam(Vector3(6.0, 3.2, 63.5), Vector3(-8.5, 3.4, 71.0), 48.0)
	await _shot("02_burning")
	cam.queue_free()
	cam = null
	burnt = 3
	_go_captain()
	await _wait(0.4)
	var c := Vector3(CAPTAIN.x + 1.9, 0.0, CAPTAIN.z + 1.2)
	player.global_position = Vector3(c.x, QUAY_Y + 0.06, c.z)
	await _wait(1.6)
	await _to_fort()
	await _wait(0.8)
	# diagnostic views of the fort, to place the deathbed cameras by eye
	cam = Camera3D.new()
	cam.near = 0.05
	world.add_child(cam)
	var gy0 := FORT_Y
	_cam(Vector3(FORT.x, gy0 + 16.0, FORT.z + 0.2), Vector3(FORT.x, gy0, FORT.z + 0.2), 60.0)
	await _shot("dbg_top")
	_cam(Vector3(FORT.x + 9.0, gy0 + 2.6, FORT.z - 5.0), Vector3(FORT.x - 1.4, gy0 + 1.0, FORT.z + 1.8), 40.0)
	await _shot("dbg_side")
	print("POS player=", player.global_position, " sekhem=", sekhem.global_position)
	cam.queue_free()
	cam = null
	await _last_words()
	await _wait(1.5)

func _night() -> void:
	# a full night environment of its own, assigned to the viewport: the town's daylight
	# environment stays as it is for every other chapter
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.015, 0.03, 0.09)
	sky_mat.sky_horizon_color = Color(0.07, 0.10, 0.19)
	sky_mat.ground_bottom_color = Color(0.01, 0.01, 0.02)
	sky_mat.ground_horizon_color = Color(0.05, 0.06, 0.11)
	sky_mat.sky_energy_multiplier = 0.35
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.25
	env.tonemap_white = 1.10
	env.glow_enabled = false
	env.fog_enabled = true
	env.fog_light_color = Color(0.06, 0.09, 0.17)
	env.fog_density = 0.020
	env.fog_aerial_perspective = 0.4
	var we: WorldEnvironment = null
	var found := world.find_children("*", "WorldEnvironment", true, false)
	for c in found:
		if c is WorldEnvironment:
			we = c
			break
	print("NIGHT env nodes found=", found.size())
	if we != null:
		we.environment = env
	else:
		var nw := WorldEnvironment.new()
		nw.environment = env
		world.add_child(nw)
	if world.get_viewport() != null and world.get_viewport().world_3d != null:
		world.get_viewport().world_3d.environment = env
	if world.sun != null:
		world.sun.light_energy = 0.85
		world.sun.light_color = Color(0.55, 0.66, 1.0)

func _build() -> void:
	# --- the quay: a raised stone deck the player walks on, water beyond it
	world._box(Vector3(0, QUAY_Y * 0.5, 64.0), Vector3(34, QUAY_Y, 12.0), world.m_pave)
	world._box(Vector3(0, 0.62, 67.05), Vector3(34, 0.5, 0.5), world.m_granite)
	# the river
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.07, 0.13, 0.21)
	wmat.roughness = 0.12
	wmat.metallic = 0.35
	world._box(Vector3(0, 0.10, 86.0), Vector3(90, 0.20, 38.0), wmat, false)
	# --- three supply ships, moored along the quay
	for i in 3:
		var sx := -8.5 + float(i) * 8.5
		_ship(sx, SHIP_Z, i)
	# --- brazier, crates, barrels on the quay
	for bx in [-14.5, 14.5, CAPTAIN.x + 2.6]:
		_brazier(Vector3(bx, QUAY_Y, 65.0 if bx != CAPTAIN.x + 2.6 else CAPTAIN.z + 2.2))
	world._box(Vector3(5.6, QUAY_Y + 0.35, 60.4), Vector3(1.0, 0.7, 1.0), world.m_dark)
	world._box(Vector3(6.7, QUAY_Y + 0.25, 61.2), Vector3(0.7, 0.5, 0.7), world.m_dark)
	# --- the mercenary captain on the quay
	captain = _actor("guard_red", "guard_red", "guard_red_back", CAPTAIN, 1.744, "Cast_captain")
	captain.yaw = PI * 0.85
	# --- the marsh fortress, further along the bank
	_fort()
	# --- the way marker
	marker = Node3D.new()
	var mm := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.8
	cm.bottom_radius = 0.8
	cm.height = 0.10
	mm.mesh = cm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(1.0, 0.84, 0.40, 0.35)
	gm.emission_enabled = true
	gm.emission = Color(1.0, 0.78, 0.34)
	gm.emission_energy_multiplier = 1.2
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.material_override = gm
	mm.position.y = 0.08
	marker.add_child(mm)
	marker.visible = false
	world.level.add_child(marker)

func _ship(sx: float, sz: float, i: int) -> void:
	var g := Node3D.new()
	g.name = "Ship%d" % i
	world.level.add_child(g)
	var hull := StandardMaterial3D.new()
	hull.albedo_color = Color(0.30, 0.22, 0.15)
	hull.roughness = 0.85
	world._box(Vector3(sx, 0.75, sz), Vector3(3.4, 1.5, 11.0), hull, true, g)
	# prow and stern lifted
	world._box(Vector3(sx, 1.35, sz - 5.9), Vector3(1.6, 0.7, 1.4), hull, false, g)
	world._box(Vector3(sx, 1.35, sz + 5.9), Vector3(1.6, 0.7, 1.4), hull, false, g)
	# deck and cargo of weapons
	world._box(Vector3(sx, 1.55, sz), Vector3(2.9, 0.12, 9.6), world.m_dark, false, g)
	world._box(Vector3(sx - 0.6, 1.85, sz + 1.2), Vector3(1.0, 0.5, 3.4), world.m_dark, false, g)
	world._box(Vector3(sx + 0.7, 1.85, sz - 2.0), Vector3(0.9, 0.5, 2.6), world.m_dark, false, g)
	# mast and sail
	world._cyl(Vector3(sx, 6.4, sz - 0.6), 0.16, 9.6, world.m_dark, false, g)
	var sail := StandardMaterial3D.new()
	sail.albedo_color = Color(0.40, 0.36, 0.30)
	sail.roughness = 0.95
	sail.cull_mode = BaseMaterial3D.CULL_DISABLED
	world._box(Vector3(sx, 6.6, sz - 0.6), Vector3(3.2, 2.8, 0.10), sail, false, g)
	world._box(Vector3(sx, 8.1, sz - 0.6), Vector3(3.6, 0.10, 0.10), world.m_dark, false, g)
	# oars
	for k in 4:
		world._box(Vector3(sx - 2.0, 0.9, sz - 3.0 + float(k) * 2.0), Vector3(2.2, 0.12, 0.12), world.m_dark, false, g)
		world._box(Vector3(sx + 2.0, 0.9, sz - 3.0 + float(k) * 2.0), Vector3(2.2, 0.12, 0.12), world.m_dark, false, g)
	ships.append({"node": g, "x": sx, "z": sz, "burnt": false, "hull": hull})

func _brazier(p: Vector3) -> void:
	world._cyl(Vector3(p.x, p.y + 0.45, p.z), 0.30, 0.9, world.m_dark, true)
	var flame := _flame(Vector3(p.x, p.y + 1.05, p.z), 0.9)
	fires.append(flame)

func _flame(p: Vector3, sc: float) -> Node3D:
	var n := Node3D.new()
	world.level.add_child(n)
	n.position = p
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.albedo_color = Color(1.0, 0.55, 0.16)
	fm.emission_enabled = true
	fm.emission = Color(1.0, 0.50, 0.12)
	fm.emission_energy_multiplier = 1.6
	for k in 3:
		var q := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = (0.22 - float(k) * 0.05) * sc
		sm.height = sm.radius * 2.2
		q.mesh = sm
		q.material_override = fm
		q.position = Vector3(0, float(k) * 0.20 * sc, 0)
		n.add_child(q)
	var li := OmniLight3D.new()
	li.light_color = Color(1.0, 0.62, 0.26)
	li.light_energy = 3.2 * sc
	li.omni_range = 13.0 * sc
	li.shadow_enabled = false
	n.add_child(li)
	return n

func _fort() -> void:
	var gy := FORT_Y
	# the bank the fort stands on: the town's ground does not reach out here
	world._box(Vector3(FORT.x, FORT_Y - 0.5, FORT.z + 1.0), Vector3(44.0, 1.0, 30.0), world.m_sand)
	# mudbrick wall and tower of the marsh fortress
	world._box(Vector3(FORT.x, gy + 1.7, FORT.z + 2.6), Vector3(14.0, 3.4, 0.9), world.m_wall)
	world._box(Vector3(FORT.x - 6.2, gy + 2.4, FORT.z + 2.6), Vector3(2.4, 4.8, 2.4), world.m_wall)
	world._box(Vector3(FORT.x + 6.2, gy + 2.4, FORT.z + 2.6), Vector3(2.4, 4.8, 2.4), world.m_wall)
	# the reeds of the marsh, the sheet's world with no new art
	var reed := StandardMaterial3D.new()
	reed.albedo_color = Color(0.16, 0.20, 0.12)
	reed.roughness = 0.9
	for k in 60:
		var rx: float = FORT.x + randf_range(-17.0, 17.0)
		var rz: float = FORT.z + randf_range(-8.0, 2.2)
		world._box(Vector3(rx, gy + 0.5, rz), Vector3(0.035, 1.0, 0.035), reed, false, null, randf_range(-0.25, 0.25))
	# torch by the gate
	var torch := _flame(Vector3(FORT.x + 3.4, gy + 1.9, FORT.z + 2.1), 0.55)
	torch.get_child(torch.get_child_count() - 1).light_energy = 3.0
	var torch2 := _flame(Vector3(FORT.x - 3.4, gy + 1.3, FORT.z + 0.9), 0.6)
	torch2.get_child(torch2.get_child_count() - 1).light_energy = 3.4
	# (سيخم), the mercenary commander, slumped against the wall where the blade left him
	sekhem = Node3D.new()
	sekhem.name = "Cast_sekhem"
	world.level.add_child(sekhem)
	var body := Sprite3D.new()
	var btex: Texture2D = load("res://assets/sprites/guard_red.png")
	body.texture = btex
	body.pixel_size = 1.74 / float(btex.get_height()) * 1.15
	body.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	body.shaded = false
	body.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	body.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.rotation_degrees = Vector3(-74, 0, 12)
	sekhem.add_child(body)
	sekhem.position = Vector3(FORT.x - 2.3, gy + 0.55, FORT.z + 1.9)
	# what the night left under him
	var pool := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.55
	cm.bottom_radius = 0.55
	cm.height = 0.02
	pool.mesh = cm
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.11, 0.015, 0.015)
	pm.roughness = 0.95
	pm.metallic = 0.0
	pool.material_override = pm
	pool.position = Vector3(FORT.x - 1.2, gy + 0.03, FORT.z + 1.5)
	world.level.add_child(pool)

func _actor(tag: String, front: String, back: String, pos: Vector3, height: float, nm: String) -> Node3D:
	var actor := Node3D.new()
	actor.set_script(load("res://scripts/sprite_actor.gd"))
	actor.name = nm
	world.level.add_child(actor)
	var v := {"front": load("res://assets/sprites/%s.png" % front),
		"back": load("res://assets/sprites/%s.png" % back)}
	var hh := {"front": height, "back": height}
	actor.position = Vector3(pos.x, world._ground_y(pos.x, pos.z), pos.z)
	actor.setup(v, hh, false, tag)
	world._blob(actor, 0.42)
	return actor

func _process(d: float) -> void:
	t += d
	for f in fires:
		if f != null and is_instance_valid(f):
			var s: float = 0.86 + 0.18 * sin(t * 9.0 + float(f.get_index()))
			f.scale = Vector3(s, 0.9 + 0.22 * sin(t * 6.5 + float(f.get_index()) * 1.7), s)
	if busy or finished or not started or hud == null:
		return
	if step == 1:
		var c: Vector3 = player.global_position
		if Vector2(c.x - CAPTAIN.x, c.z - CAPTAIN.z).length() < 2.6:
			_talk_captain()
		return
	if step == 4:
		var q: Vector3 = player.global_position
		if Vector2(q.x - (FORT.x - 1.4), q.z - (FORT.z + 0.9)).length() < 2.4:
			_last_words()
		return
	if step == 0:
		var p: Vector3 = player.global_position
		for s in ships:
			if s["burnt"]:
				continue
			if absf(p.x - float(s["x"])) < 3.6 and p.z > 62.0 and p.z < 69.5:
				_burn(s)
				return

func _burn(s: Dictionary) -> void:
	if s["burnt"]:
		return
	s["burnt"] = true
	burnt += 1
	var sx: float = s["x"]
	var sz: float = s["z"]
	var hull: StandardMaterial3D = s["hull"]
	hull.albedo_color = Color(0.09, 0.07, 0.06)
	_play("res://assets/audio/permit.wav", -4.0)
	# fire climbs the deck and the sail
	fires.append(_flame(Vector3(sx, 2.1, sz + 2.0), 1.5))
	fires.append(_flame(Vector3(sx - 0.7, 2.4, sz - 1.5), 1.2))
	fires.append(_flame(Vector3(sx + 0.8, 2.2, sz + 4.0), 1.0))
	fires.append(_flame(Vector3(sx, 5.4, sz - 0.6), 1.9))
	if burnt < 3:
		hud.objective = "أحرق سفن الإمداد (%d/3)" % burnt
		hud.root.queue_redraw()
		return
	hud.objective = "استجوب قائد المرتزقة"
	hud.root.queue_redraw()
	_go_captain()

func _go_captain() -> void:
	step = 1
	marker.visible = true
	marker.position = Vector3(CAPTAIN.x, QUAY_Y + 0.12, CAPTAIN.z + 1.0)
	if OS.get_environment("CH4SHOT") == "":
		return
	pass

func _talk_captain() -> void:
	step = 2
	busy = true
	marker.visible = false
	hud.objective = ""
	player.scripted = true
	player.s_dir = Vector2.ZERO
	var c := Vector3(CAPTAIN.x + 1.9, 0.0, CAPTAIN.z + 1.2)
	player.global_position = Vector3(c.x, QUAY_Y + 0.06, c.z)
	player.velocity = Vector3.ZERO
	player.model.rotation.y = atan2(CAPTAIN.x - c.x, CAPTAIN.z - c.z)
	player._yaw_prev = player.model.rotation.y
	captain.yaw = atan2(c.x - CAPTAIN.x, c.z - CAPTAIN.z)
	cam = Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.05
	world.add_child(cam)
	hud.cinematic = true
	await _fade(1.0, 0.5)
	_cam(Vector3(CAPTAIN.x + 2.9, QUAY_Y + 1.85, CAPTAIN.z + 3.1), Vector3(CAPTAIN.x + 0.5, QUAY_Y + 1.55, CAPTAIN.z + 0.3), 36.0)
	await _fade(0.0, 0.7)
	await _wait(1.0)
	await _shot("03_captain")
	# his words are not in the PDF, so the interrogation is narration only
	hud.show_line("", "أمسكتَ بقائد المرتزقة عند الماء")
	await _wait(2.4)
	if fort_done:
		return
	hud.show_line("", "اعترف: (سيخم) مختبئ في حصن المستنقعات، على الحافة الجنوبية")
	await _wait(3.0)
	if fort_done:
		return
	hud.clear_line()
	await _to_fort()

func _to_fort() -> void:
	if fort_done:
		return
	fort_done = true
	step = 3
	busy = true
	hud.clear_line()
	await _fade(1.0, 0.9)
	var gy := FORT_Y
	player.global_position = Vector3(FORT.x, gy + 0.06, FORT.z - 1.4)
	player.velocity = Vector3.ZERO
	player.model.rotation.y = PI
	player.cam_yaw = 0.0
	if player.cam != null:
		player.cam.current = true
	if player.has_method("snap_camera"):
		player.snap_camera()
	if cam != null:
		cam.queue_free()
		cam = null
	hud.cinematic = false
	hud.caption = "(حصن المستنقعات)"
	hud.objective = "اقترب من (سيخم)"
	hud.root.queue_redraw()
	marker.visible = true
	marker.position = Vector3(FORT.x - 1.4, gy + 0.12, FORT.z + 0.9)
	await _fade(0.0, 0.9)
	await _wait(2.6)
	hud.caption = ""
	hud.root.queue_redraw()
	await _shot("04_fort")
	busy = false
	step = 4

func _last_words() -> void:
	step = 5
	busy = true
	marker.visible = false
	hud.objective = ""
	player.scripted = true
	player.s_dir = Vector2.ZERO
	var gy := FORT_Y
	var p := Vector3(FORT.x - 1.2, 0.0, FORT.z + 0.2)
	player.global_position = Vector3(p.x, gy + 0.06, p.z)
	player.velocity = Vector3.ZERO
	player.model.rotation.y = atan2(FORT.x - 1.6 - p.x, FORT.z + 2.0 - p.z)
	player._yaw_prev = player.model.rotation.y
	cam = Camera3D.new()
	cam.fov = 38.0
	cam.near = 0.05
	world.add_child(cam)
	hud.cinematic = true
	await _fade(1.0, 0.5)
	_cam(Vector3(FORT.x + 3.2, gy + 2.05, FORT.z - 1.6), Vector3(FORT.x - 1.4, gy + 0.85, FORT.z + 2.0), 40.0)
	await _fade(0.0, 0.7)
	await _wait(1.2)
	await _shot("05_dying")
	for L in LINES:
		if L[0] == "نعرمر":
			var pp: Vector3 = player.position
			_cam(pp + Vector3(1.7, 1.75, -2.2), Vector3(FORT.x - 1.5, gy + 0.95, FORT.z + 2.0), 36.0)
		else:
			_cam(Vector3(FORT.x + 2.0, gy + 1.55, FORT.z - 0.2), Vector3(FORT.x - 1.6, gy + 0.90, FORT.z + 2.0), 34.0)
		await _say(L[0], L[1], L[2])
	hud.clear_line()
	await _end()

func _end() -> void:
	finished = true
	hud.caption = "(نهاية الفصل الرابع)"
	hud.root.queue_redraw()
	await _wait(3.0)
	hud.caption = ""
	hud.cinematic = false
	player.scripted = false
	if player.cam != null:
		player.cam.current = true
	if cam != null:
		cam.queue_free()
		cam = null
	hud.objective = "الفصل الخامس: سيد المستنقعات — قيد الإعداد"
	hud.root.queue_redraw()
	busy = false
	if OS.get_environment("CH4SHOT") != "":
		await _wait(0.6)
		get_tree().quit()

func _play(path: String, db: float) -> void:
	if OS.get_environment("CH4SHOT") != "":
		return
	var s := load(path)
	if s == null:
		return
	sfx.stream = s
	sfx.volume_db = db
	sfx.play()

func _say(who: String, parts: Array, split: float) -> void:
	if parts.size() == 1:
		hud.show_line(who, parts[0])
		await _wait(_dur(parts[0]))
	else:
		hud.show_line(who, parts[0])
		await _wait(_dur(parts[0]) * split)
		hud.show_line(who, parts[1])
		await _wait(_dur(parts[1]))

func _dur(text: String) -> float:
	return clampf(2.0 + float(text.length()) * 0.060, 3.0, 9.0)

func _cam(pos: Vector3, look: Vector3, fov: float) -> void:
	if cam == null:
		return
	cam.global_position = pos
	cam.look_at(look, Vector3.UP)
	cam.fov = fov
	cam.current = true

func _fade(to: float, secs: float) -> void:
	var from: float = hud.fade
	var tt := 0.0
	while tt < secs:
		tt += get_process_delta_time()
		hud.fade = lerpf(from, to, clampf(tt / secs, 0.0, 1.0))
		hud.root.queue_redraw()
		await get_tree().process_frame
	hud.fade = to
	hud.root.queue_redraw()

func _wait(sec: float) -> void:
	if OS.get_environment("CH4SHOT") != "":
		sec = minf(sec, 0.6)
	await get_tree().create_timer(sec).timeout

func _shot(n: String) -> void:
	if OS.get_environment("CH4SHOT") == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/ch4_%s.png" % n)
	print("SHOT ", n)
