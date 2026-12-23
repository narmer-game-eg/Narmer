extends Node
# Chapter 1 of the PDF, in the PDF's order:
#   1. the palace training yard: movement tutorial (move, jump, run)
#   2. summoned to the father's room
#   3. the deathbed scene, four lines word for word from the PDF
#   4. the father dies, Narmer is crowned king of the south
# Dialogue is the PDF's, unchanged. The tutorial prompts and the summons objective are
# interface text, not story.

var world: Node3D
var hud
var player
var cam: Camera3D
var room: Node3D
var step := 0
var start_pos := Vector3.ZERO
var moved_ok := false
var jump_seen := false
var run_t := 0.0
var beacon: Node3D
var busy := false
var voice: AudioStreamPlayer
var narr: AudioStreamPlayer

# the narrator's lines (new, not from the PDF): plays one after any other, never over a character
func _narrate(i: int) -> void:
	if OS.get_environment("STORYTEST") != "":
		return
	while narr.playing:
		await get_tree().create_timer(0.2).timeout
	narr.stream = load("res://assets/audio/narr%d.wav" % i)
	narr.play()
	await narr.finished
const DOOR := Vector3(3.6, 4.8, 0.0)

const LINES := [
	["الأب", ["نعرم... اقترب. الجسد يفنى، لكن الحلم لا يموت إلا إذا تخلى عنه صاحبه."], 0.0],
	["نعرم", ["أنت عمود الجنوب يا أبي، لن تنكسر."], 0.0],
	["الأب", ["الجنوب وحده لا يكفي... انظر إلى النيل، إنه يبدأ من عندنا وينتهي في الشمال، فلماذا ينقسم شعبه؟",
		"حلمتُ طوال عمري أن أجمع التاج الأبيض والأحمر على رأس واحدة... تحت اسم واحد وراية واحدة. لا تترك أخي في الشمال فريسة للطغاة. أعدني يا بني..."], 0.42],
	["نعرم", ["أقسم لك يا أبي، لن يهدأ لي بال حتى أرى هذه الأرض وطناً واحداً، مهما كلفني الأمر."], 0.0],
]

func _ready() -> void:
	world = get_parent()
	if OS.get_environment("CAPTURE") != "" or OS.get_environment("STORY") == "0" or OS.get_environment("STORYTEST") == "film" or OS.get_environment("CH2SHOT") != "" or OS.get_environment("CH3SHOT") != "" or OS.get_environment("CH3TEST") != "" or OS.get_environment("CH4SHOT") != "" or OS.get_environment("CH4TEST") != "" or OS.get_environment("CH5SHOT") != "" or OS.get_environment("CH5TEST") != "":
		set_process(false)
		return
	var menu = world.get_node_or_null("Menu")
	if menu != null and not menu.started_flag:
		await menu.started
	hud = world.hud
	player = world.player
	room = world.level.get_node_or_null("Deathbed")
	if world.father != null:
		world.father.visible = false
	start_pos = player.global_position
	_set_obj(0)
	_make_beacon()
	narr = AudioStreamPlayer.new()
	narr.volume_db = 0.0
	add_child(narr)
	_narrate(1)
	if OS.get_environment("STORYTEST") != "":
		_test_driver()

func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/story_%s.png" % n)

func _test_driver() -> void:
	if OS.get_environment("STORYTEST") == "tut":
		await get_tree().create_timer(1.5).timeout
		await _shot("tutorial_new")
		get_tree().quit()
		return
	if OS.get_environment("STORYTEST") == "death":
		# straight into the deathbed, to check the scene runs through to the handover
		busy = true
		Engine.time_scale = float(OS.get_environment("TS")) if OS.get_environment("TS") != "" else 6.0
		await get_tree().create_timer(0.5).timeout
		await _deathbed()
		print("LOOP step=", step, " t=", snappedf(Time.get_ticks_msec() / 1000.0, 0.01))
		get_tree().quit()
		return
	if OS.get_environment("STORYTEST") == "corona":
		busy = true
		cam = Camera3D.new()
		world.add_child(cam)
		cam.current = true
		hud.objective = ""
		hud.cinematic = true
		await get_tree().create_timer(1.0).timeout
		await _coronation()
		await get_tree().create_timer(1.5).timeout
		await _shot("after")
		# the handover: chapter 2 takes control at the end of the coronation
		await get_tree().create_timer(9.0).timeout
		await _shot("handover")
		get_tree().quit()
		return
	await get_tree().create_timer(1.5).timeout
	await _shot("00_tutorial")
	player.global_position = Vector3(-12.0, 1.5, -6.0)
	_set_obj(3)
	await get_tree().create_timer(1.0).timeout
	await _shot("01_summons")
	player.global_position = DOOR + Vector3(0, 0.6, 1.5)
	Engine.time_scale = float(OS.get_environment("TS")) if OS.get_environment("TS") != "" else 2.0
	var k := 0
	while k < 200:
		await get_tree().create_timer(6.0).timeout
		k += 1
		if step == 9:
			break
	get_tree().quit()

func _txt_move() -> String:
	return "حرّك نعرم: اسحب العصا الأيسر" if hud.touch_ui else "حرّك نعرم: مفاتيح W A S D"

func _set_obj(i: int) -> void:
	step = i
	if OS.get_environment("STORYTEST") != "":
		print("STEP ", i, " t=", snappedf(Time.get_ticks_msec() / 1000.0, 0.01))
	match i:
		0: hud.objective = _txt_move()
		1: hud.objective = "اقفز: زر القفز" if hud.touch_ui else "اقفز: مفتاح المسافة"
		2: hud.objective = "اركض: زر الركض" if hud.touch_ui else "اركض: اضغط Shift أثناء الحركة"
		3:
			hud.objective = "استُدعيت إلى غرفة والدك"
			beacon.visible = true
		_: hud.objective = "اتجه إلى بوابة القصر"
	hud.root.queue_redraw()

func _make_beacon() -> void:
	beacon = Node3D.new()
	beacon.position = Vector3(DOOR.x + 1.4, 5.0, DOOR.z)
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.28
	c.bottom_radius = 0.28
	c.height = 9.0
	m.mesh = c
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.82, 0.38, 0.22)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.75, 0.30)
	mat.emission_energy_multiplier = 1.6
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = mat
	m.position.y = 4.5
	beacon.add_child(m)
	beacon.visible = false
	world.level.add_child(beacon)

func _process(delta: float) -> void:
	if hud == null or busy:
		return
	var p: Vector3 = player.global_position
	var v: Vector3 = player.velocity
	match step:
		0:
			if Vector2(p.x - start_pos.x, p.z - start_pos.z).length() > 6.0:
				_set_obj(1)
		1:
			if v.y > 2.0:
				_set_obj(2)
		2:
			if Vector2(v.x, v.z).length() > 4.6 and player._sprint():
				run_t += delta
			if run_t > 1.2:
				_set_obj(3)
		3:
			if Vector2(p.x - DOOR.x, p.z - DOOR.z).length() < 2.6 and p.y > 3.8:
				busy = true
				beacon.visible = false
				_deathbed()

var _lineno := 0
func _evshot(n: String, delay: float) -> void:
	if OS.get_environment("STORYTEST") == "" or OS.get_environment("TS") != "":
		return
	await get_tree().create_timer(delay).timeout
	await _shot("ev_" + n)

func _say(who: String, parts: Array, split: float, stream: AudioStream) -> void:
	var dur: float = stream.get_length() + 0.6 if stream != null else 4.0
	if stream != null:
		voice.stream = stream
		voice.play()
	_lineno += 1
	_evshot("line%d" % _lineno, 2.0)
	if parts.size() == 1:
		hud.show_line(who, parts[0])
		await get_tree().create_timer(dur).timeout
	else:
		hud.show_line(who, parts[0])
		await get_tree().create_timer(dur * split).timeout
		hud.show_line(who, parts[1])
		await get_tree().create_timer(dur * (1.0 - split)).timeout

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

func _mark(m: String) -> void:
	if OS.get_environment("STORYTEST") != "":
		print("MARK ", m, " t=", snappedf(Time.get_ticks_msec() / 1000.0, 0.01))

func _deathbed() -> void:
	Boot.mark("story: deathbed start")
	world.set_room_visible(true)
	voice = AudioStreamPlayer.new()
	voice.volume_db = 2.0
	add_child(voice)
	player.scripted = true
	player.s_dir = Vector2.ZERO
	player.s_sprint = false
	await _fade(1.0, 0.8)
	_mark("DB1 faded in")
	hud.cinematic = true
	hud.objective = ""
	# Narmer at the bedside, on the door side of the bed
	player.global_position = room.to_global(Vector3(0.85, 0.3, -0.55))
	player.velocity = Vector3.ZERO
	var toward: Vector3 = room.to_global(Vector3(0.0, 0.0, -0.40)) - player.global_position
	player.model.rotation.y = atan2(toward.x, toward.z)
	player._yaw_prev = player.model.rotation.y
	cam = Camera3D.new()
	cam.fov = 48.0
	cam.near = 0.05
	world.add_child(cam)
	var ca := room.to_global(Vector3(0.05, 2.0, 2.55))
	var cb := room.to_global(Vector3(0.25, 1.80, 1.65))
	var look := room.to_global(Vector3(0.45, 1.15, -0.75))
	cam.global_position = ca
	cam.look_at(look, Vector3.UP)
	cam.current = true
	await _fade(0.0, 0.8)
	_mark("DB2 camera up")
	var total := 0.0
	await _narrate(2)
	await _narrate(3)
	for L in LINES:
		var st = load("res://assets/audio/line%d.wav" % (LINES.find(L) + 1))
		_say_cam(cam, ca, cb, look)
		await _say(L[0], L[1], L[2], st)
		_mark("DB line %d done" % (LINES.find(L) + 1))
	_mark("DB lines done")
	Boot.mark("story: lines done")
	hud.clear_line()
	# the father dies: the lamp sinks
	hud.caption = ""
	hud.show_line("", "(يموت الأب)")
	_evshot("death", 2.5)
	_narrate(4)
	var lamps := room.find_children("*", "OmniLight3D", true, false)
	var tw := create_tween()
	for l in lamps:
		tw.parallel().tween_property(l, "light_energy", 0.05, 2.6)
	await get_tree().create_timer(3.4).timeout
	_mark("DB father dead")
	hud.clear_line()
	await _fade(1.0, 1.2)
	_mark("DB faded out")
	await _coronation()
	_mark("DB coronation returned")

var _drift: Array = []
func _say_cam(c: Camera3D, a: Vector3, b: Vector3, look: Vector3) -> void:
	# a slow push toward the bed over the whole scene
	var n := LINES.size()
	_drift = [c, a, b, look]
	var tw := create_tween()
	var cur := c.global_position
	var idx := float(_drift_i)
	_drift_i += 1
	var from := a.lerp(b, idx / n)
	var to := a.lerp(b, (idx + 1.0) / n)
	tw.tween_method(func(k: float) -> void:
		c.global_position = from.lerp(to, k)
		c.look_at(look, Vector3.UP), 0.0, 1.0, 14.0 if _drift_i == 3 else 7.0)
var _drift_i := 0

func _coronation() -> void:
	Boot.mark("story: coronation start")
	_narrate(5)
	if world.father != null:
		world.father.visible = false
	var spots := {"pharaoh": Vector3(0, 0, -16.8), "guard": Vector3(-2.9, 0, -16.0), "official": Vector3(-4.2, 0, -16.3),
		"lady": Vector3(-5.4, 0, -16.6), "servant": Vector3(2.9, 0, -16.0), "citizen": Vector3(4.2, 0, -16.3)}
	for tag in spots:
		var a = world.level.get_node_or_null("Cast_" + tag)
		if a == null:
			continue
		var sp: Vector3 = spots[tag]
		a.path = []
		a.speed = 0.0
		a.wander = 0.0
		a.position = Vector3(sp.x, world._ground_y(sp.x, sp.z), sp.z)
		a.yaw = 0.0
	var cam2 := cam
	cam2.global_position = Vector3(0, 3.3, -9.2)
	cam2.look_at(Vector3(0, 2.6, -17.0), Vector3.UP)
	cam2.fov = 44.0
	await _fade(0.0, 1.0)
	hud.caption = "(يتوج نعرم ملكاً للجنوب)"
	_evshot("crown_a", 0.5)
	_evshot("crown_b", 5.0)
	hud.root.queue_redraw()
	var tw := create_tween()
	tw.tween_property(cam2, "global_position", Vector3(0, 3.0, -11.4), 6.0)
	await get_tree().create_timer(6.5).timeout
	hud.caption = ""
	await _fade(1.0, 1.0)
	# back to play, in the court below the dais
	player.global_position = Vector3(0, 1.5, -8.0)
	player.velocity = Vector3.ZERO
	player.cam_yaw = 0.0
	player.scripted = false
	if player.cam != null:
		player.cam.current = true
	if player.has_method("snap_camera"):
		player.snap_camera()
	cam.queue_free()
	hud.cinematic = false
	_set_obj(4)
	await _fade(0.0, 1.0)
	Boot.mark("story: finished, control returned")
	busy = false
	step = 9
	# chapter 2 takes over from here: the army review and the training mission
	var ch2 := get_parent().get_node_or_null("Chapter2")
	if ch2 != null:
		ch2.begin()
