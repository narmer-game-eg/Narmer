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
var temple_guards: Array = []   # {actor, cone, mat, alert, range, half, path, sp}
var temple_caught := 0
var overheard := false

# INVENTED: the PDF says only that he sneaks through the temples, scouts and listens to the
# guards. These three lines are mine, written to hand him the tax collector as a target.
const TEMPLE_LINES := [
	["حارس أول", ["الجابي يجلس على الطريق الشرقي كل يوم بعد العصر، والصندوق أمامه."], 0.0],
	["حارس ثانٍ", ["والصندوق يثقل حتى على اثنين، ومع ذلك لا يستعين بأحد."], 0.0],
	["حارس أول", ["لأنه لا يثق بأحد. لو أردت أن تصل إليه فاذهب قبل أن يغلق بابه."], 0.0],
]

# the market of Buto is the street district the palace gate opens onto
const ARRIVE := Vector3(0.0, 0.0, -25.0)
const TEMPLE_GATE := Vector3(0.0, 0.0, -73.6)
const TEMPLE_ALTAR := Vector3(0.0, 0.0, -87.0)
const SCOUT := Vector3(-4.4, 0.0, -81.6)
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
	hud.objective = "تسلل إلى معبد (بوتو) واستطلع ما يدور فيه"
	hud.caption = "(بوتو: مدينة حدودية في الشمال)"
	hud.root.queue_redraw()
	await _fade(0.0, 0.8)
	await _wait(3.0)
	hud.caption = ""
	hud.root.queue_redraw()
	marker.visible = true
	marker.position = Vector3(TEMPLE_GATE.x, world._ground_y(TEMPLE_GATE.x, TEMPLE_GATE.z) + 0.1, TEMPLE_GATE.z)
	_set_temple_live(true)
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
	_build_temple()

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
	if step == 0:
		_temple_sight(_d)
		if busy:
			return
		# he has to be at the cover behind the west colonnade, not merely near the guards:
		# a wider radius reached into the aisle and started the scene in plain sight
		if Vector2(p.x - SCOUT.x, p.z - SCOUT.z).length() < 2.0 and p.z < -76.0:
			_eavesdrop()
	elif step == 1 and Vector2(p.x - pouch.global_position.x, p.z - pouch.global_position.z).length() < 1.5:
		_take_gold()
	elif step == 2 and Vector2(p.x - TETI.x, p.z - TETI.z).length() < 2.6:
		_talk()

func _take_gold() -> void:
	step = 2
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
	step = 3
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

# --- the temple of Buto (invented) ---------------------------------------------
# The PDF says only: "يقوم اللاعب يتسلل المعابد لاستطلاع المنطقة، ويتصنت على الحراس". The court,
# the colonnade, the altar, the braziers, the two guards and their words are all invented here.

func _build_temple() -> void:
	var gy := 0.10
	# the court is walled on three sides and sits in shadow most of the day, so the shade is
	# lit by the blue sky and the paving reads as cold grey patches instead of sandstone. a
	# warm fill high over the court gives that shade some bounce. energy is set by measurement:
	# 2.4 did nothing, and a test light at 20 proved the floor does take light
	var court_fill := OmniLight3D.new()
	court_fill.position = Vector3(0, 4.6, -81.0)
	court_fill.light_color = Color(1.0, 0.86, 0.70)
	court_fill.light_energy = 7.0
	court_fill.omni_range = 30.0
	court_fill.shadow_enabled = false
	world.level.add_child(court_fill)
	# the temple's own gold: m_gold is deliberately dull so the processional way does not mirror
	# the sun, but a raised slab at arm's length needs to read as metal
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.88, 0.68, 0.26)
	gold.metallic = 0.90
	gold.roughness = 0.30
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color(0.40, 0.30, 0.17)
	bronze.metallic = 0.75
	bronze.roughness = 0.45
	var sand: StandardMaterial3D = world._std_mat(world._tex("coast_sand_01_diff"), world._tex("coast_sand_01_nor_gl"), world._tex("coast_sand_01_rough"), 0.22, Color(0.88, 0.79, 0.66))
	# the temple's dressed stone. world.m_floor is a green serpentine: it belongs in the palace,
	# and against mudbrick it read as a mistake on the door jambs, the plinths and the altar
	var stone: StandardMaterial3D = world._std_mat(world._tex("coast_sand_01_diff"), world._tex("coast_sand_01_nor_gl"), world._tex("coast_sand_01_rough"), 0.50, Color(0.82, 0.72, 0.57))
	# the court's own paving: the street's stone takes a blue sheen off the sky probe and reads
	# as wet slate under a noon sun in a sand court, so the court floor is matte and warmer
	var court_pave: StandardMaterial3D = world._std_mat(world._tex("stone_tiles_diff"), world._tex("stone_tiles_nor_gl"), world._tex("stone_tiles_rough"), 0.34, Color(1.0, 0.86, 0.70))
	court_pave.roughness = 0.94
	# the cracked-stone tiling repeats visibly at this size, so drifts of sand break it up.
	# as flat boxes they read as misplaced tiles; as low irregular discs they read as drift
	for i in 7:
		var dx: float = -7.6 + float(i) * 2.5
		var dz: float = -74.5 - float((i * 5) % 9) * 1.8
		var d: MeshInstance3D = world._cyl(Vector3(dx, gy + 0.045, dz), 1.15 + float(i % 3) * 0.35, 0.05, sand, false)
		d.scale = Vector3(1.0, 1.0, 0.68 + float(i % 2) * 0.25)
		d.rotation.y = float(i) * 0.9
	for i in 4:
		var d2: MeshInstance3D = world._cyl(Vector3(-2.0 + float(i) * 1.4, gy + 0.048, -85.0 - float(i) * 1.3), 0.95 + float(i % 2) * 0.3, 0.05, sand, false)
		d2.rotation.y = float(i) * 1.3
	world._box(Vector3(0, gy + 0.02, -82.0), Vector3(22.0, 0.12, 20.0), court_pave, false)
	var fb := StaticBody3D.new()
	var fc := CollisionShape3D.new()
	var fs := BoxShape3D.new()
	fs.size = Vector3(22.0, 0.4, 20.0)
	fc.shape = fs
	fb.add_child(fc)
	fb.position = Vector3(0, gy - 0.10, -82.0)
	world.level.add_child(fb)
	# enclosing walls
	world._box(Vector3(0, gy + 2.6, -92.4), Vector3(22.6, 5.2, 0.9), world.m_wall)
	world._box(Vector3(-11.0, gy + 2.6, -82.0), Vector3(0.9, 5.2, 21.0), world.m_wall)
	world._box(Vector3(11.0, gy + 2.6, -82.0), Vector3(0.9, 5.2, 21.0), world.m_wall)
	# the shrine door in the north wall
	# a door, not a hole: jambs and a lintel standing proud, the leaf set back inside the wall,
	# plank grooves across it and a ring handle
	world._box(Vector3(-1.95, gy + 2.05, -91.6), Vector3(0.45, 4.3, 0.55), stone)
	world._box(Vector3(1.95, gy + 2.05, -91.6), Vector3(0.45, 4.3, 0.55), stone)
	world._box(Vector3(0, gy + 4.20, -91.6), Vector3(4.35, 0.45, 0.55), stone, false)
	world._box(Vector3(0, gy + 4.44, -91.55), Vector3(4.5, 0.12, 0.62), world.m_gold, false)
	var leaf := StandardMaterial3D.new()
	leaf.albedo_color = Color(0.30, 0.19, 0.11)
	leaf.roughness = 0.85
	world._box(Vector3(0, gy + 2.05, -91.9), Vector3(3.45, 4.1, 0.16), leaf, false)
	for i in 5:
		world._box(Vector3(-1.35 + float(i) * 0.675, gy + 2.05, -91.80), Vector3(0.05, 3.95, 0.04), world.m_dark, false)
	world._box(Vector3(0, gy + 2.05, -91.79), Vector3(0.09, 4.05, 0.05), world.m_dark, false)
	world._cyl(Vector3(0.28, gy + 1.95, -91.72), 0.14, 0.05, world.m_gold, false)
	# colonnade: two rows, so there is cover to sneak behind
	for sx in [-6.2, 6.2]:
		for i in 4:
			var z: float = -76.0 - float(i) * 4.0
			world._cyl(Vector3(sx, gy + 2.6, z), 0.52, 5.2, world.m_wall)
			world._cyl(Vector3(sx, gy + 5.1, z), 0.78, 0.45, world.m_gold, false)
			world._box(Vector3(sx, gy + 0.18, z), Vector3(1.5, 0.36, 1.5), stone, false)
	# altar: two steps and a slab
	world._box(Vector3(0, gy + 0.20, -87.0), Vector3(4.4, 0.40, 3.2), stone, true)
	world._box(Vector3(0, gy + 0.55, -87.0), Vector3(3.2, 0.30, 2.3), stone, true)
	# the altar itself: a stone block with a projecting cornice, four horns at the corners, a
	# gold band under the cornice and offerings left on the top. It used to be one gold slab,
	# which at the distance the player sees it read as a crate
	world._box(Vector3(0, gy + 0.95, -87.0), Vector3(2.10, 0.52, 1.45), stone, false)
	world._box(Vector3(0, gy + 1.24, -87.0), Vector3(2.46, 0.10, 1.76), stone, false)
	world._box(Vector3(0, gy + 1.17, -87.0), Vector3(2.20, 0.05, 1.55), gold, false)
	# horns: the four raised corners an offering altar has, so the silhouette is not a box
	for hx in [-1.06, 1.06]:
		for hz in [-86.24, -87.76]:
			var horn: MeshInstance3D = world._cyl(Vector3(hx, gy + 1.44, hz), 0.055, 0.30, gold, false)
			horn.scale = Vector3(1.0, 1.0, 1.0)
	# offerings: two jars, a shallow bowl and flat loaves, left on the stone
	world._cyl(Vector3(-0.55, gy + 1.50, -87.18), 0.16, 0.40, world.m_wall, false)
	world._cyl(Vector3(-0.20, gy + 1.44, -87.34), 0.12, 0.28, world.m_wall, false)
	world._cyl(Vector3(0.62, gy + 1.34, -87.02), 0.24, 0.09, gold, false)
	for i in 3:
		world._cyl(Vector3(0.34, gy + 1.33, -86.78 + float(i) * 0.12), 0.14, 0.05, stone, false)
	# a recessed panel on the face and grooves down the step faces, so the altar has edges
	world._box(Vector3(0, gy + 0.95, -86.26), Vector3(1.40, 0.30, 0.04), world.m_dark, false)
	for gx in [-0.56, 0.0, 0.56]:
		world._box(Vector3(gx, gy + 0.95, -86.24), Vector3(0.05, 0.34, 0.03), stone, false)
	for i in 5:
		world._box(Vector3(-1.6 + float(i) * 0.8, gy + 0.40, -85.38), Vector3(0.05, 0.34, 0.03), world.m_dark, false)
	# the processional strip down the middle, so the court has an axis and not just floor
	world._box(Vector3(0, gy + 0.03, -82.0), Vector3(3.2, 0.14, 20.0), world.m_floor, false)
	# offering stands: a plinth, a lipped top and a recessed panel, so nothing is a bare box
	for sx in [-8.7, 8.7]:
		for z in [-78.0, -86.0]:
			world._box(Vector3(sx, gy + 0.09, z), Vector3(1.5, 0.18, 1.2), stone)
			world._box(Vector3(sx, gy + 0.52, z), Vector3(1.24, 0.72, 0.94), world.m_wall)
			world._box(Vector3(sx, gy + 0.90, z), Vector3(1.38, 0.10, 1.08), stone, false)
			world._box(Vector3(sx, gy + 0.955, z), Vector3(1.30, 0.05, 1.00), gold, false)
			world._box(Vector3(sx, gy + 0.52, z + 0.48), Vector3(0.92, 0.42, 0.03), world.m_dark, false)
	# storage jars against the walls
	for sx in [-9.9, 9.9]:
		for z in [-74.5, -80.5, -88.5]:
			world._cyl(Vector3(sx, gy + 0.42, z), 0.32, 0.84, world.m_wall)
	# braziers: a dark bowl with a lit fire in it, not a white drum
	var flame_core := StandardMaterial3D.new()
	flame_core.albedo_color = Color(1.0, 0.86, 0.55)
	flame_core.emission_enabled = true
	flame_core.emission = Color(1.0, 0.80, 0.45)
	flame_core.emission_energy_multiplier = 3.4
	flame_core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_core.cull_mode = BaseMaterial3D.CULL_DISABLED
	var flame := StandardMaterial3D.new()
	flame.albedo_color = Color(1.0, 0.52, 0.14)
	flame.emission_enabled = true
	flame.emission = Color(1.0, 0.48, 0.10)
	flame.emission_energy_multiplier = 2.6
	flame.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame.cull_mode = BaseMaterial3D.CULL_DISABLED
	for sx in [-3.4, 3.4]:
		# three legs, a bronze bowl, a rim, and the fire in it
		for k in 3:
			var a2: float = TAU * float(k) / 3.0
			world._cyl(Vector3(sx + cos(a2) * 0.20, gy + 0.42, -84.4 + sin(a2) * 0.20), 0.035, 0.84, bronze, false)
		world._cyl(Vector3(sx, gy + 0.92, -84.4), 0.26, 0.30, bronze, false)
		world._cyl(Vector3(sx, gy + 1.09, -84.4), 0.32, 0.07, bronze, false)
		var fl: MeshInstance3D = world._cyl(Vector3(sx, gy + 1.22, -84.4), 0.015, 0.34, flame, false)
		fl.scale = Vector3(1.0, 1.25, 1.0)
		fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var core: MeshInstance3D = world._cyl(Vector3(sx, gy + 1.16, -84.4), 0.008, 0.20, flame_core, false)
		core.scale = Vector3(1.0, 1.2, 1.0)
		core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var li := OmniLight3D.new()
		li.position = Vector3(sx, gy + 1.5, -84.4)
		li.light_color = Color(1.0, 0.62, 0.28)
		li.light_energy = 1.5
		li.omni_range = 6.5
		li.shadow_enabled = false
		world.level.add_child(li)
	# metal with nothing to reflect reads as flat paint, so the court gets a probe of its own
	var probe := ReflectionProbe.new()
	probe.position = Vector3(0, 3.0, -82.0)
	probe.size = Vector3(23.0, 9.0, 21.0)
	probe.box_projection = true
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.intensity = 1.1
	world.level.add_child(probe)
	gold.emission_enabled = true
	gold.emission = Color(0.30, 0.21, 0.07)
	gold.emission_energy_multiplier = 0.35

	# the court is not only guards: a priest at the altar and two people of the town, so the
	# middle of the court has someone in it. Built on the player's own body, like the plaza
	# row, because the sprite figures read as cards at this distance
	_court_figure(Vector3(-3.6, 0.0, -86.2), Color(0.96, 0.93, 0.86), 0.96, 1.02, 18.0, "Temple_Priest")
	_court_figure(Vector3(4.9, 0.0, -82.6), Color(0.50, 0.62, 0.95), 0.82, 0.95, -62.0, "Temple_Worshipper")
	_court_figure(Vector3(-5.3, 0.0, -79.2), Color(0.92, 0.68, 0.50), 0.80, 0.92, 118.0, "Temple_Townsman")
	# the two guards, walking the aisle in front of the altar
	_temple_guard(Vector3(-2.2, 0.0, -84.0), [Vector2(-2.2, -84.0), Vector2(-2.2, -79.0)], 0.55, "Temple_Guard_A")
	_temple_guard(Vector3(2.2, 0.0, -80.0), [Vector2(2.2, -80.0), Vector2(2.2, -85.0)], 0.55, "Temple_Guard_B")
	_set_temple_live(false)


func _temple_guard(from: Vector3, pts: Array, sp: float, nm: String) -> void:
	var a := _actor("guard", "guard", "guard_back", from, 1.908, nm)
	a.speed = sp
	a.wander = 1.0
	a.path = pts
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.88, 0.45, 0.14)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.disable_receive_shadows = true
	var cone := MeshInstance3D.new()
	cone.mesh = _cone_mesh(5.0, 0.38)
	cone.material_override = mat
	cone.position.y = 0.26
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.add_child(cone)
	# a bright rim fan a little larger than the cone: the ground fan alone washed out against
	# the stone, and a catch the player did not see coming is unfair
	var rim := MeshInstance3D.new()
	rim.mesh = _cone_band(4.82, 5.12, 0.38)
	var rmat := StandardMaterial3D.new()
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.albedo_color = Color(1.0, 0.94, 0.55, 0.35)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.cull_mode = BaseMaterial3D.CULL_DISABLED
	rmat.disable_receive_shadows = true
	rim.material_override = rmat
	rim.position.y = 0.245
	rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.add_child(rim)
	temple_guards.append({"actor": a, "cone": cone, "mat": mat, "rim": rim, "rmat": rmat,
		"alert": 0.0, "range": 5.0, "half": 0.38, "path": pts, "sp": sp})


func _cone_band(r0: float, r1: float, half: float) -> ArrayMesh:
	# the edge of a sight cone, not the whole fan: a filled copy read as a hole in the floor
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 16
	for i in seg:
		var a0: float = -half + 2.0 * half * float(i) / float(seg)
		var a1: float = -half + 2.0 * half * float(i + 1) / float(seg)
		st.add_vertex(Vector3(sin(a0) * r0, 0.0, cos(a0) * r0))
		st.add_vertex(Vector3(sin(a0) * r1, 0.0, cos(a0) * r1))
		st.add_vertex(Vector3(sin(a1) * r1, 0.0, cos(a1) * r1))
		st.add_vertex(Vector3(sin(a0) * r0, 0.0, cos(a0) * r0))
		st.add_vertex(Vector3(sin(a1) * r1, 0.0, cos(a1) * r1))
		st.add_vertex(Vector3(sin(a1) * r0, 0.0, cos(a1) * r0))
	return st.commit()


func _cone_mesh(r: float, half: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 14
	for i in seg:
		var a0: float = -half + 2.0 * half * float(i) / float(seg)
		var a1: float = -half + 2.0 * half * float(i + 1) / float(seg)
		st.add_vertex(Vector3.ZERO)
		st.add_vertex(Vector3(sin(a0) * r, 0.0, cos(a0) * r))
		st.add_vertex(Vector3(sin(a1) * r, 0.0, cos(a1) * r))
	return st.commit()


func _set_temple_live(on: bool) -> void:
	for g in temple_guards:
		var a: Node3D = g["actor"]
		if on:
			a.speed = float(g["sp"])
			a.path = g["path"]
		else:
			a.speed = 0.0
			a.path = []
			g["alert"] = 0.0
		g["cone"].visible = on
		if g.has("rim"):
			(g["rim"] as Node3D).visible = on


func _temple_sight(d: float) -> void:
	var hottest := 0.0
	for g in temple_guards:
		var a: Node3D = g["actor"]
		var cone: MeshInstance3D = g["cone"]
		if not cone.visible:
			continue
		cone.rotation.y = a.yaw
		if OS.get_environment("CH3SHOT") != "" or OS.get_environment("CH3NOCATCH") != "":
			continue
		var to: Vector3 = player.global_position - a.global_position
		to.y = 0.0
		var dist := to.length()
		var seen := false
		if dist < float(g["range"]) and dist > 0.05:
			var fwd := Vector3(sin(a.yaw), 0.0, cos(a.yaw))
			var ang: float = absf(angle_difference(atan2(fwd.x, fwd.z), atan2(to.x, to.z)))
			if ang < float(g["half"]):
				seen = true
		var alert: float = float(g["alert"])
		if seen:
			alert = minf(alert + d * 1.0, 1.3)
		else:
			alert = maxf(alert - d * 1.4, 0.0)
		g["alert"] = alert
		hottest = maxf(hottest, alert)
		var mat: StandardMaterial3D = g["mat"]
		if alert > 0.02:
			mat.albedo_color = Color(1.0, 0.24, 0.12, 0.14 + 0.34 * minf(alert, 1.0))
			var rm: StandardMaterial3D = g["rmat"]
			rm.albedo_color = Color(1.0, 0.30, 0.16, 0.35 + 0.55 * minf(alert, 1.0))
		else:
			mat.albedo_color = Color(1.0, 0.88, 0.45, 0.14)
			var rm2: StandardMaterial3D = g["rmat"]
			rm2.albedo_color = Color(1.0, 0.94, 0.55, 0.35)
		if alert >= 1.0:
			_temple_caught()
			return
	# the suspicion meter on the HUD is the same one the disguise uses: a guard noticing him
	# has to show on screen, not only in the cone under his feet
	if player != null and hottest > 0.0:
		player.suspicion = maxf(player.suspicion, hottest)


func _temple_caught() -> void:
	busy = true
	temple_caught += 1
	for g in temple_guards:
		g["alert"] = 0.0
	_play("res://assets/audio/caught.wav", 0.0)
	hud.caption = "رآك حارس المعبد — أعد المحاولة"
	hud.root.queue_redraw()
	await _wait(1.8)
	hud.caption = ""
	await _fade(1.0, 0.45)
	player.global_position = Vector3(TEMPLE_GATE.x, world._ground_y(TEMPLE_GATE.x, TEMPLE_GATE.z + 1.6), TEMPLE_GATE.z + 1.6)
	player.velocity = Vector3.ZERO
	await _fade(0.0, 0.45)
	busy = false


func _eavesdrop() -> void:
	step = 1
	overheard = true
	busy = true
	hud.objective = ""
	hud.root.queue_redraw()
	_set_temple_live(false)
	for L in TEMPLE_LINES:
		await _say(L[0], L[1], L[2])
	hud.clear_line()
	hud.show_line("", "عرفتَ أين يجلس جابي الضرائب")
	await _wait(2.2)
	hud.clear_line()
	marker.position = Vector3(COLLECTOR.x, world._ground_y(COLLECTOR.x, COLLECTOR.z) + 0.1, COLLECTOR.z)
	marker.visible = true
	hud.objective = "اسرق كيس الذهب من جابي الضرائب الفاسد"
	hud.root.queue_redraw()
	busy = false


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


func _court_figure(pos: Vector3, col: Color, hem: float, klen: float, yaw: float, nm: String) -> void:
	var f := Node3D.new()
	f.name = nm
	f.set_script(load("res://scripts/body_npc.gd"))
	# set before the node enters the tree: _ready() runs inside add_child and builds the body
	f.kilt_tint = col
	f.hem = hem
	f.kilt_len = klen
	f.rotation_degrees = Vector3(0, yaw, 0)
	world.level.add_child(f)
	f.position = Vector3(pos.x, world._ground_y(pos.x, pos.z), pos.z)
