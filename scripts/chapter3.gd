extends Node
# Chapter 3 of the PDF: "الفصل الثالث: عيون في الأسواق (التحقيق الأول)".
#
# From the PDF, word for word: the five dialogue lines between تيتي and نعرم, and the
# situation the Events line gives (Narmer reaches بوتو in disguise, works through the
# crowded town, steals a gold pouch from a corrupt tax collector to pay تيتي for what
# he knows).
#
# INVENTED, because the PDF gives no scene for it: the market layout, the stalls, the tax
# collector himself, the pouch, the approach, the objectives, the camera angles and the
# order the beats play in. The PDF's own words are only: "يصل نعرم متنكراً إلى مدينة
# (بوتو) المزدحمة. يقوم اللاعب يتسلل المعابد لاستطلاع المنطقة، ويتصنت على الحراس، ويسرق
# كيس ذهب من جاني ضرائب فاسد ليدفع ثمن المعلومات للمخبر (تيتي)."

var world: Node3D
var hud
var player
var cam: Camera3D
var sfx: AudioStreamPlayer
var teti: Node3D
var collector: Node3D
var pouch: Node3D
var marker: Node3D
var busy := false
var started := false
var finished := false
var has_gold := false
var step := 0

# the market of Buto is the street district the palace gate opens onto
const ARRIVE := Vector3(0.0, 0.0, -25.0)
const COLLECTOR := Vector3(4.9, 0.0, -44.0)
const TETI := Vector3(-6.2, 0.0, -52.4)

const LINES := [
	["تيتي", ["ثيابك ثياب تاجر، لكن وقفتك وقفة محارب لم ينحنِ لأحد من قبل. ماذا تريد من (تيتي)؟"], 0.0],
	["نعرم", ["أريد معرفة نقاط ضعف ملك الشمال."], 0.0],
	["تيتي", ["الملك (واضجيت-رع) جبان، لكنه يختبئ خلف ثلاثة دروع: الأول هو (سيخم) قائد المرتزقة الذي يحمي الحدود،",
		"والثاني هو كبير كهنة (خوفو-نخت) الذي يجمع له الذهب، والثالث هو قائد جيشه (با-سر)."], 0.45],
	["نعرم", ["وأي هذه الدروع به شرح؟"], 0.0],
	["تيتي", ["(سيخم) يحب الذهب أكثر من الملك، لكنه لا يثق بأحد. اذهب إلى ميناء النهر الليلة.",
		"ستجد شحنة أسلحة سرية قادمة له. اعترضها، وستعرف كيف تكسر أول درع للملك."], 0.5],
]

func _ready() -> void:
	world = get_parent()
	if OS.get_environment("CH3") == "0":
		set_process(false)
		return
	_build()
	if OS.get_environment("CH3TEST") != "":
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
	hud.title.text = "نعرم — الفصل الثالث"
	await _fade(1.0, 0.6)
	# he reaches Buto in disguise: a trader's clothes, not the king's
	player.set_disguised(true)
	player.global_position = Vector3(ARRIVE.x, world._ground_y(ARRIVE.x, ARRIVE.z), ARRIVE.z)
	player.velocity = Vector3.ZERO
	player.cam_yaw = 0.0
	player.model.rotation.y = PI
	if player.cam != null:
		player.cam.current = true
	if player.has_method("snap_camera"):
		player.snap_camera()
	hud.objective = "ابحث عن (تيتي) في سوق (بوتو)"
	hud.caption = "(بوتو: مدينة حدودية في الشمال)"
	hud.root.queue_redraw()
	await _fade(0.0, 0.8)
	await _wait(3.0)
	hud.caption = ""
	hud.objective = "اسرق كيس الذهب من جابي الضرائب الفاسد"
	hud.root.queue_redraw()
	marker.visible = true
	marker.position = Vector3(COLLECTOR.x, world._ground_y(COLLECTOR.x, COLLECTOR.z) + 0.1, COLLECTOR.z)
	await _shot("01_arrive")
	busy = false
	if OS.get_environment("CH3SHOT") != "":
		await _shot_driver()

func _shot_driver() -> void:
	await _wait(0.6)
	var g := Vector3(pouch.global_position.x - 1.0, 0.0, pouch.global_position.z)
	player.global_position = Vector3(g.x, world._ground_y(g.x, g.z), g.z)
	await _wait(1.6)
	var t := Vector3(TETI.x + 2.0, 0.0, TETI.z + 1.0)
	player.global_position = Vector3(t.x, world._ground_y(t.x, t.z), t.z)
	await _wait(6.0)

func _build() -> void:
	# the informer and the tax collector are the official drawing recoloured: no new art
	teti = _actor("official", "teti", "teti_back", TETI, 1.75, "Cast_teti")
	teti.yaw = 0.0
	teti.visible = false
	collector = _actor("official", "official", "official_back", COLLECTOR, 1.75, "Cast_collector")
	collector.yaw = PI * 0.4
	# the pouch of tax gold, on the collector's table
	pouch = Node3D.new()
	var gy: float = world._ground_y(COLLECTOR.x, COLLECTOR.z)
	pouch.position = Vector3(COLLECTOR.x - 0.9, gy, COLLECTOR.z + 0.6)
	var m := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.30
	m.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.86, 0.68, 0.22)
	mat.metallic = 0.7
	mat.roughness = 0.35
	m.material_override = mat
	pouch.add_child(m)
	world.level.add_child(pouch)
	# the table he takes the tax at
	world._box(Vector3(COLLECTOR.x - 0.6, gy + 0.45, COLLECTOR.z + 0.9), Vector3(1.6, 0.9, 0.9), world.m_wall)
	world._box(Vector3(COLLECTOR.x - 0.6, gy + 0.93, COLLECTOR.z + 0.9), Vector3(1.7, 0.07, 1.0), world.m_gold, false)
	# the market crowd: the sheet's drawings again, standing and walking the street
	var crowd := [
		[Vector3(-2.2, 0, -28.5), "citizen"], [Vector3(2.6, 0, -31.0), "servant"],
		[Vector3(-3.4, 0, -35.0), "lady"], [Vector3(3.2, 0, -39.5), "citizen"],
		[Vector3(-2.8, 0, -46.5), "servant"], [Vector3(3.4, 0, -49.5), "citizen"],
		[Vector3(-3.6, 0, -56.0), "lady"], [Vector3(2.8, 0, -59.0), "servant"],
	]
	for c in crowd:
		var pos: Vector3 = c[0]
		var tag: String = c[1]
		var front := tag
		var back := tag + "_back"
		var hh := {"citizen": 1.744, "servant": 1.68, "lady": 1.718}
		var a := _actor(tag, front, back, pos, float(hh[tag]), "Crowd_%d" % int(-pos.z))
		a.yaw = randf_range(-PI, PI)
	# the way marker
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

func _process(_d: float) -> void:
	if busy or finished or not started or hud == null:
		return
	var p: Vector3 = player.global_position
	if step == 0 and Vector2(p.x - pouch.global_position.x, p.z - pouch.global_position.z).length() < 1.5:
		_take_gold()
	elif step == 1 and Vector2(p.x - TETI.x, p.z - TETI.z).length() < 2.6:
		_talk()

func _take_gold() -> void:
	step = 1
	has_gold = true
	busy = true
	pouch.visible = false
	_play("res://assets/audio/permit.wav", -3.0)
	hud.show_line("", "أخذتَ كيس الذهب من جابي الضرائب")
	hud.root.queue_redraw()
	await _shot("02_gold")
	await _wait(2.2)
	hud.clear_line()
	marker.visible = false
	marker.position = Vector3(TETI.x + 1.2, world._ground_y(TETI.x, TETI.z) + 0.1, TETI.z + 1.2)
	marker.visible = true
	hud.objective = "اذهب إلى (تيتي) وادفع ثمن المعلومات"
	hud.root.queue_redraw()
	busy = false

func _talk() -> void:
	step = 2
	busy = true
	marker.visible = false
	hud.objective = ""
	player.scripted = true
	player.s_dir = Vector2.ZERO
	teti.visible = true
	# stand him in front of the informer, facing him
	var t := Vector3(TETI.x + 1.9, 0.0, TETI.z + 0.7)
	player.global_position = Vector3(t.x, world._ground_y(t.x, t.z), t.z)
	player.velocity = Vector3.ZERO
	player.model.rotation.y = atan2(TETI.x - t.x, TETI.z - t.z)
	player._yaw_prev = player.model.rotation.y
	teti.yaw = atan2(t.x - TETI.x, t.z - TETI.z)
	cam = Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.05
	world.add_child(cam)
	hud.cinematic = true
	await _fade(1.0, 0.5)
	_cam(Vector3(TETI.x + 4.6, 2.0, TETI.z + 4.2), Vector3(TETI.x + 0.9, 1.55, TETI.z + 0.3), 42.0)
	await _fade(0.0, 0.7)
	await _wait(1.2)
	await _shot("03_teti")
	var i := 0
	for L in LINES:
		if L[0] == "تيتي":
			_cam(Vector3(TETI.x + 3.4, 1.92, TETI.z + 2.6), Vector3(TETI.x + 1.0, 1.55, TETI.z + 0.4), 34.0)
		else:
			# over his shoulder, but off to the side: from straight behind him his back fills
			# the middle of the frame and the informer is a face in a corner
			var pp: Vector3 = player.position
			_cam(pp + Vector3(2.95, 2.05, -1.75), TETI + Vector3(0.35, 1.52, 0.0), 34.0)
		if i == 4:
			await _shot("04_last_line")
		await _say(L[0], L[1], L[2])
		i += 1
	hud.clear_line()
	await _shot("05_after")
	await _end()

func _end() -> void:
	finished = true
	hud.caption = "(نهاية الفصل الثالث)"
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
	hud.objective = ""
	hud.root.queue_redraw()
	busy = false
	if OS.get_environment("CH3SHOT") != "":
		await _wait(0.6)
		get_tree().quit()
		return
	# hand over to chapter 4: the river port at night
	var n4 = get_parent().get_node_or_null("Chapter4")
	if n4 != null:
		n4.begin()

func _play(path: String, db: float) -> void:
	if OS.get_environment("CH3SHOT") != "":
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

func _dur(t: String) -> float:
	return clampf(2.0 + float(t.length()) * 0.060, 3.0, 9.0)

func _cam(pos: Vector3, look: Vector3, fov: float) -> void:
	if cam == null:
		return
	cam.global_position = pos
	cam.look_at(look, Vector3.UP)
	cam.fov = fov
	cam.current = true

func _fade(to: float, secs: float) -> void:
	var from: float = hud.fade
	var t := 0.0
	while t < secs:
		t += get_process_delta_time()
		hud.fade = lerpf(from, to, clampf(t / secs, 0.0, 1.0))
		hud.root.queue_redraw()
		await get_tree().process_frame
	hud.fade = to
	hud.root.queue_redraw()

func _wait(sec: float) -> void:
	if OS.get_environment("CH3SHOT") != "":
		sec = minf(sec, 0.6)
	await get_tree().create_timer(sec).timeout

func _shot(n: String) -> void:
	if OS.get_environment("CH3SHOT") == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/ch3_%s.png" % n)
	print("SHOT ", n)
