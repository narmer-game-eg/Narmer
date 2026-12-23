extends Node
# Chapter 2 of the PDF: "الفصل الثاني: لعبة الظلال (التخطيط الاستراتيجي)".
#
# From the PDF, word for word: the four dialogue lines between نعرم and حور-م-حب, and the
# situation the Events line gives (the army is reviewed, the adviser stops the march north,
# a first training mission on stealth inside a friendly camp to win a merchant passage permit).
#
# INVENTED, because the PDF gives no scene for it: the camp itself, its tents, crates, fire,
# the two patrols and their sight cones, the chest and the permit inside it, the entry point,
# every objective line, and the order in which the beats are played. The PDF's own words for
# the training are only "مهمة تدريبية على التخفي داخل معسكر ودودي للحصول على تصريح عبور للتجار".

var world: Node3D
var hud
var player
var cam: Camera3D
var voice: AudioStreamPlayer
var sfx: AudioStreamPlayer
var adviser: Node3D
var chest_lid: Node3D
var scroll: Node3D
var marker: Node3D
var guards: Array = []          # each: {actor, cone, mat, alert, range, half}
var busy := false
var started := false
var finished := false
var permit := false
var caught := 0
var _wood: StandardMaterial3D
var _woodband: StandardMaterial3D
var _weave: ImageTexture

# staging, west half of the court: Narmer facing his army, the adviser at his side
const NARMER := Vector3(-13.0, 0.0, 4.6)
const ADVISER := Vector3(-9.8, 0.0, 4.4)
const ENTRY := Vector3(7.5, 0.0, 8.5)
const CHEST := Vector3(16.2, 0.0, 10.4)

const LINES := [
	["نعرم", ["الجنود يطالبون بالزحف نحو الدلتا اليوم يا حور-م-حب."], 0.0],
	["حور-م-حب", ["والزحف اليوم يعني الانتحار يا مولاي. حصون الشمال مبنية على المياه والمستنقعات، وجيشهم محمي بالمرتزقة.",
		"والدك حاول بالسيف وفشل. إذا أردت عرش الشمال، فعليك أن تهدمه من الداخل أولاً."], 0.57],
	["نعرم", ["وكيف يهدم الملك عرشاً دون جيشه؟"], 0.0],
	["حور-م-حب", ["بأن يخلع تاجه، ويرتدي ثياب العامة. اذهب إلى مدينة (بوتو) الحدودية.",
		"هناك رجل يُدعى (تيتي) يبيع الأسرار للتجار. اعرف منه من يحكم الشمال حقاً، ومن يكره الملك في الخفاء."], 0.4],
]

func _ready() -> void:
	world = get_parent()
	if OS.get_environment("CH2") == "0":
		set_process(false)
		return
	_build_camp()
	if OS.get_environment("CH2TEST") != "":
		call_deferred("_test_start")

func _test_start() -> void:
	hud = world.hud
	player = world.player
	await get_tree().create_timer(0.4).timeout
	if OS.get_environment("CH2SHOTS") != "":
		begin()
		for step in [["a", 0.7], ["b", 1.4], ["c", 2.2], ["d", 3.2], ["e", 4.6]]:
			await get_tree().create_timer(step[1]).timeout
			await _shot("ch2_beat_" + step[0])
			print("SHOT at +", step[1], " cam=", cam.global_position if cam != null else Vector3.ZERO, " cur=", cam.current if cam != null else false)
		print("CH2 beats shot, objective=", hud.objective, " busy=", busy, " t=", snappedf(Time.get_ticks_msec() / 1000.0, 0.01))
		get_tree().quit()
		return
	begin()

# --- the chapter itself -------------------------------------------------------

func begin() -> void:
	if started:
		return
	started = true
	await _review()

func _review() -> void:
	busy = true
	hud = world.hud
	player = world.player
	hud.title.text = "نعرم — الفصل الثاني"
	hud.objective = "استعراض الجيش"
	hud.root.queue_redraw()
	voice = AudioStreamPlayer.new()
	voice.volume_db = 1.0
	add_child(voice)
	sfx = AudioStreamPlayer.new()
	sfx.volume_db = 0.0
	add_child(sfx)

	# Narmer stands before his army, facing it
	player.scripted = true
	player.s_dir = Vector2.ZERO
	player.s_sprint = false
	player.global_position = Vector3(NARMER.x, world._ground_y(NARMER.x, NARMER.z), NARMER.z)
	player.velocity = Vector3.ZERO
	player.model.rotation.y = PI * 0.5
	player._yaw_prev = PI * 0.5
	_army()
	adviser.visible = true
	adviser.yaw = -PI * 0.5

	cam = Camera3D.new()
	cam.fov = 46.0
	cam.near = 0.05
	world.add_child(cam)
	hud.cinematic = true
	await _fade(1.0, 0.5)
	# the opening shot used to sit inside a market stall at head height, so the first two
	# seconds were a wall. It now looks down the lane from above the stall roofs.
	_cam(Vector3(-13.0, 4.40, 10.6), Vector3(-12.9, 1.45, 3.6), 46.0)
	await _fade(0.0, 0.7)
	await _wait(1.6)
	await _shot("01_army")
	hud.root.queue_redraw()

	# the four lines, cut between the two men as they speak
	var i := 0
	for L in LINES:
		if L[0] == "نعرم":
			# also was inside a stall; now north of him in the open gap, looking south
			_cam(Vector3(-13.0, 1.95, 2.15), Vector3(-13.0, 1.52, 4.55), 46.0)
		else:
			# this used to sit inside a stall at (-11.9, 0.3); it now stands in the lane south of him
			_cam(Vector3(-10.15, 1.95, 0.85), Vector3(-9.8, 1.50, 4.5), 42.0)
		if i == 1:
			await _shot("02_line2")
		if i == 3:
			await _shot("03_line4")
		await _say(L[0], L[1], L[2], "res://assets/audio/ch2_line%d.wav" % (i + 1))
		i += 1
	hud.clear_line()
	await _shot("04_after_lines")

	# the training mission: the camp the PDF names but does not describe
	hud.caption = "(مهمة تدريبية)"
	hud.root.queue_redraw()
	await _wait(2.0)
	hud.caption = ""
	await _fade(1.0, 0.7)
	hud.cinematic = false
	player.scripted = false
	player.global_position = Vector3(ENTRY.x, world._ground_y(ENTRY.x, ENTRY.z), ENTRY.z)
	player.velocity = Vector3.ZERO
	player.cam_yaw = -PI * 0.5
	player.model.rotation.y = PI * 0.5
	if player.cam != null:
		player.cam.current = true
	if player.has_method("snap_camera"):
		player.snap_camera()
	cam.queue_free()
	cam = null
	hud.objective = "تدريب التخفي: اقترب من خيمة التموين وخُذ تصريح العبور دون أن يراك حارس"
	hud.root.queue_redraw()
	await _fade(0.0, 0.7)
	busy = false
	_set_guard_live(true)
	await _shot("05_camp")
	if OS.get_environment("CH2SHOT") != "":
		await _shot_driver()

# frames only: walk the player through the beats so the camera sees each of them
func _shot_driver() -> void:
	await _wait(0.8)
	var top := Camera3D.new()
	top.fov = 60.0
	world.add_child(top)
	top.global_position = Vector3(13.0, 17.0, 11.0)
	top.look_at(Vector3(13.0, 0.0, 10.9), Vector3.UP)
	top.current = true
	await _wait(0.5)
	await _shot("00_camp_top")
	top.queue_free()
	if player.cam != null:
		player.cam.current = true
	var c := Vector3(CHEST.x - 1.3, 0.0, CHEST.z + 0.3)
	player.global_position = Vector3(c.x, world._ground_y(c.x, c.z), c.z)
	player.cam_yaw = -PI * 0.5
	await _wait(1.8)
	await _shot("06_permit")
	player.global_position = Vector3(ENTRY.x, world._ground_y(ENTRY.x, ENTRY.z), ENTRY.z)
	player.cam_yaw = PI * 0.5
	await _wait(2.6)
	await _shot("07_end")
	_shot_quit()

# --- the army in front of Narmer ---------------------------------------------

func _army() -> void:
	var x := -18.0
	while x <= -8.0:
		for z in [-1.4, -3.2]:
			var a := _actor("guard", "guard", "guard_back", Vector3(x, 0.0, z), 1.908, "Army_%d_%d" % [int(x), int(z * 10.0)])
			a.yaw = 0.0
			a.speed = 0.0
		x += 2.5

# --- the camp (invented) ------------------------------------------------------

func _build_camp() -> void:
	var lv: Node3D = world.level
	var linen := StandardMaterial3D.new()
	linen.albedo_color = Color(0.90, 0.86, 0.74)
	linen.roughness = 1.0
	linen.cull_mode = BaseMaterial3D.CULL_DISABLED
	adviser = _actor("official", "hor_m_hb", "hor_m_hb_back", ADVISER, 1.75, "Cast_hor_m_hb")
	adviser.speed = 0.0
	adviser.visible = false

	# tents: the supply tent, a sleeping tent, a store tent
	_tent(Vector3(15.6, 0.0, 5.0), 2.4, 3.4, 2.55, linen, world.m_red, 1.05)
	_tent(Vector3(18.0, 0.0, 13.0), 2.2, 3.0, 2.30, linen, world.m_blue, -0.38)
	_tent(Vector3(10.0, 0.0, 15.5), 2.5, 3.2, 2.45, linen, world.m_gold, 0.52)
	# a low wall of crates and a fire: cover to walk behind
	_crate(Vector3(10.5, 0.55, 7.5), Vector3(1.1, 1.1, 1.1), 0.2)
	_crate(Vector3(11.3, 0.4, 6.6), Vector3(0.8, 0.8, 0.8), -0.35)
	_crate(Vector3(14.0, 0.5, 12.5), Vector3(1.0, 1.0, 1.0), 0.5)
	_crate(Vector3(18.6, 0.6, 9.6), Vector3(1.2, 1.2, 1.2), -0.12)
	world._cyl(Vector3(9.4, 0.18, 13.4), 0.55, 0.36, world.m_dark)
	for i in 5:
		var a := TAU * float(i) / 5.0
		world._cyl(Vector3(9.4 + cos(a) * 0.5, 0.12, 13.4 + sin(a) * 0.5), 0.11, 0.24, world.m_dark, false)
	world._cyl(Vector3(9.4, 0.34, 13.4), 0.3, 0.3, world.m_fire, false)
	var li := OmniLight3D.new()
	li.position = Vector3(9.4, 1.0, 13.4)
	li.light_color = Color(1.0, 0.62, 0.28)
	li.light_energy = 1.6
	li.omni_range = 7.0
	li.shadow_enabled = false
	lv.add_child(li)

	# the chest with the merchant passage permit
	_build_chest()

	# the patrols, each with the ground cone it can see down
	_patrol(Vector3(12.0, 0.0, 5.0), [Vector2(12.0, 5.0), Vector2(12.0, 12.2)], 0.62, "Guard_A")
	_patrol(Vector3(9.0, 0.0, 10.4), [Vector2(9.0, 10.4), Vector2(18.2, 10.4)], 0.62, "Guard_B")
	_patrol(Vector3(11.2, 0.0, 16.4), [Vector2(11.2, 16.4), Vector2(16.0, 16.4)], 0.55, "Guard_C")

	# the way back out of the camp
	marker = Node3D.new()
	marker.position = Vector3(ENTRY.x, world._ground_y(ENTRY.x, ENTRY.z), ENTRY.z)
	var m := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.75
	cm.bottom_radius = 0.75
	cm.height = 0.12
	m.mesh = cm
	var mm := StandardMaterial3D.new()
	mm.albedo_color = Color(1.0, 0.84, 0.40, 0.35)
	mm.emission_enabled = true
	mm.emission = Color(1.0, 0.78, 0.34)
	mm.emission_energy_multiplier = 1.2
	mm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = mm
	m.position.y = 0.10
	marker.add_child(m)
	marker.visible = false
	lv.add_child(marker)
	_set_guard_live(false)

func _tent(c: Vector3, w: float, d: float, h: float, cloth: Material, stripe: Material, rot: float = 0.0) -> void:
	# a gabled cloth tent: two sloped panels meeting at a ridge, triangular ends, poles standing
	# proud of the ridge, guy ropes to pegs, and a few fold ribs so the cloth is not a flat plane.
	var gy: float = world._ground_y(c.x, c.z)
	var root := Node3D.new()
	root.position = Vector3(c.x, gy, c.z)
	root.rotation.y = rot
	world.level.add_child(root)

	if _weave == null:
		_weave = _make_weave()
	var warm := cloth.duplicate() as StandardMaterial3D
	warm.albedo_color = (cloth as StandardMaterial3D).albedo_color.lerp(Color(0.88, 0.80, 0.66), 0.55)
	warm.roughness = 1.0
	warm.cull_mode = BaseMaterial3D.CULL_DISABLED
	warm.albedo_texture = _weave
	warm.uv1_scale = Vector3(4.0, 4.0, 4.0)
	var shade := warm.duplicate() as StandardMaterial3D
	shade.albedo_color = warm.albedo_color.darkened(0.14)

	var hw := w * 0.5
	# each side is real cloth, not a board: a grid that sags between the ridge and the eave and
	# again between the two end poles, with a rolled hem along the bottom and a darker inside
	var ridge := Vector3(0, h, 0)
	for sx in [-1.0, 1.0]:
		_cloth_panel(root, ridge, Vector3(sx * (hw + 0.05), 0.03, 0), d, warm, shade, sx)
		# the hem: a rolled edge with real thickness, so the sheet has an edge and not a cut
		_seg(root, Vector3(sx * (hw + 0.05), 0.05, -d * 0.5),
			Vector3(sx * (hw + 0.05), 0.05, d * 0.5), 0.07, shade)
	# the gable ends, built as real triangles so the tent is closed
	var ends := ArrayMesh.new()
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	for sz in [-1.0, 1.0]:
		var z: float = sz * d * 0.5
		verts.append(Vector3(-hw * 0.99, 0.0, z))
		verts.append(Vector3(hw * 0.99, 0.0, z))
		verts.append(Vector3(0.0, h * 0.99, z))
		for k in 3:
			norms.append(Vector3(0.0, 0.0, sz))
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	ends.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var endm := MeshInstance3D.new()
	endm.mesh = ends
	endm.material_override = shade
	root.add_child(endm)
	# a coloured band along the ridge
	var band := MeshInstance3D.new()
	var bmm := BoxMesh.new()
	bmm.size = Vector3(0.12, 0.10, d + 0.14)
	band.mesh = bmm
	band.material_override = stripe
	band.position = Vector3(0, h - 0.02, 0)
	root.add_child(band)
	# poles standing above the ridge, and guy ropes down to pegs
	for sz in [-1.0, 1.0]:
		world._cyl(Vector3(0, (h + 0.42) * 0.5, sz * (d * 0.5 + 0.06)), 0.045, h + 0.42, world.m_dark, false, root)
		for sx in [-1.0, 1.0]:
			_rod(root, Vector3(sx * 0.05, h + 0.36, sz * (d * 0.5 + 0.06)),
				Vector3(sx * (hw + 0.75), 0.02, sz * (d * 0.5 + 0.55)), 0.018, world.m_dark)
	# the doorway: a dark opening with a cloth flap folded back beside it
	world._box(Vector3(0, 0.60, d * 0.5 + 0.02), Vector3(0.72, 1.16, 0.03), world.m_dark, false, root)
	world._box(Vector3(0.55, 0.62, d * 0.5 + 0.06), Vector3(0.42, 1.20, 0.05), shade, false, root)

func _cloth_panel(parent: Node3D, ridge: Vector3, eave: Vector3, d: float, out_mat: Material,
		in_mat: Material, sx: float) -> void:
	# a cloth sheet over the frame: it sags under its own weight down the slope and between the
	# poles, and it is built twice, an outer skin and a darker skin 5 cm under it, so the tent
	# has an inside you can see from below.
	var ns := 6
	var nd := 10
	for layer in 2:
		var off: float = 0.0 if layer == 0 else -0.05
		var verts := PackedVector3Array()
		var idx := PackedInt32Array()
		var grid := []
		for i in ns + 1:
			var t := float(i) / float(ns)
			var row := []
			for j in nd + 1:
				var u := float(j) / float(nd)
				var p := ridge.lerp(eave, t)
				p.z = (u - 0.5) * d
				var sag: float = 0.11 * sin(PI * t) + 0.17 * sin(PI * u) * (0.30 + 0.70 * t)
				p.y -= sag
				p.x += sx * 0.025 * sin(PI * u) * t
				p.y += off
				row.append(verts.size())
				verts.append(p)
			grid.append(row)
		for i in ns:
			for j in nd:
				var a: int = grid[i][j]
				var b: int = grid[i][j + 1]
				var c: int = grid[i + 1][j + 1]
				var e: int = grid[i + 1][j]
				if layer == 0:
					idx.append_array([a, b, c, a, c, e])
				else:
					idx.append_array([a, c, b, a, e, c])
		var mesh := ArrayMesh.new()
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = verts
		arr[Mesh.ARRAY_INDEX] = idx
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = out_mat if layer == 0 else in_mat
		parent.add_child(mi)

func _make_weave() -> ImageTexture:
	# a coarse woven cloth, drawn once: warp and weft threads with a little unevenness
	var n := 64
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	for y in n:
		for x in n:
			var warp: float = 0.90 if x % 4 == 0 else 1.0
			var weft: float = 0.94 if y % 4 == 0 else 1.0
			var jitter: float = 0.03 * float((x * 7 + y * 13) % 5) / 4.0
			var v: float = warp * weft - jitter
			img.set_pixel(x, y, Color(v, v, v))
	var t := ImageTexture.create_from_image(img)
	return t

func _seg(parent: Node3D, a: Vector3, b: Vector3, d: float, mat: Material, inset: float = 0.0) -> void:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.055 + inset, a.distance_to(b) + 0.02, d)
	m.mesh = bm
	m.material_override = mat
	m.position = (a + b) * 0.5
	var dir := (b - a).normalized()
	var up := Vector3.UP
	if absf(dir.dot(up)) > 0.999:
		up = Vector3.RIGHT
	var z := dir.cross(up).normalized()
	var x := up.cross(z).normalized()
	m.basis = Basis(x, dir, z)
	parent.add_child(m)

func _rod(parent: Node3D, a: Vector3, b: Vector3, r: float, mat: Material) -> void:
	var m := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = a.distance_to(b)
	m.mesh = cm
	m.material_override = mat
	m.position = (a + b) * 0.5
	var dir := (b - a).normalized()
	var up := Vector3.UP
	if absf(dir.dot(up)) > 0.999:
		up = Vector3.RIGHT
	var z := dir.cross(up).normalized()
	var x := up.cross(z).normalized()
	m.basis = Basis(x, dir, z)
	parent.add_child(m)

func _crate(c: Vector3, sz: Vector3, rot: float) -> void:
	# a supply crate: wooden body, a lid rim and two banded straps, so it is not a black cube
	var gy: float = world._ground_y(c.x, c.z)
	var root := Node3D.new()
	root.position = Vector3(c.x, gy, c.z)
	root.rotation.y = rot
	world.level.add_child(root)
	if _wood == null:
		_wood = StandardMaterial3D.new()
		_wood.albedo_color = Color(0.46, 0.33, 0.21)
		_wood.roughness = 1.0
		_woodband = StandardMaterial3D.new()
		_woodband.albedo_color = Color(0.30, 0.21, 0.13)
		_woodband.roughness = 1.0
	world._box(Vector3(0, sz.y * 0.5, 0), sz, _wood, false, root)
	world._box(Vector3(0, sz.y - 0.03, 0), Vector3(sz.x * 1.04, 0.07, sz.z * 1.04), _woodband, false, root)
	for k in [-1.0, 1.0]:
		world._box(Vector3(0, sz.y * 0.5, k * sz.z * 0.33), Vector3(sz.x * 1.02, sz.y * 0.16, 0.05), _woodband, false, root)
		world._box(Vector3(k * sz.x * 0.33, sz.y * 0.5, 0), Vector3(0.05, sz.y * 0.16, sz.z * 1.02), _woodband, false, root)

func _build_chest() -> void:
	var gy: float = world._ground_y(CHEST.x, CHEST.z)
	var body := Node3D.new()
	body.position = Vector3(CHEST.x, gy, CHEST.z)
	body.rotation.y = deg_to_rad(-24.0)
	world.level.add_child(body)
	world._box(Vector3(0, 0.30, 0), Vector3(1.15, 0.60, 0.74), world.m_dark, true, body)
	for sx in [-0.5, 0.5]:
		world._box(Vector3(sx, 0.30, 0), Vector3(0.07, 0.64, 0.78), world.m_gold, false, body)
	chest_lid = Node3D.new()
	chest_lid.position = Vector3(0, 0.60, -0.37)
	body.add_child(chest_lid)
	world._box(Vector3(0, 0.06, 0.37), Vector3(1.18, 0.13, 0.76), world.m_gold, false, chest_lid)
	world._box(Vector3(0, 0.17, 0.37), Vector3(1.10, 0.10, 0.70), world.m_dark, false, chest_lid)
	# a scroll standing in the open chest: the permit
	scroll = world._cyl(Vector3(0, 0.55, 0), 0.085, 0.40, world.m_gold, false, body)
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.94, 0.80, 0.44)
	sm.emission_enabled = true
	sm.emission = Color(0.55, 0.42, 0.16)
	sm.emission_energy_multiplier = 0.6
	sm.roughness = 0.7
	scroll.material_override = sm

func _patrol(from: Vector3, pts: Array, sp: float, nm: String) -> void:
	var a := _actor("guard", "guard", "guard_back", from, 1.908, nm)
	a.speed = sp
	a.wander = 1.0
	a.path = pts
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.86, 0.42, 0.20)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.disable_receive_shadows = true
	var cone := MeshInstance3D.new()
	cone.mesh = _cone_mesh(6.0, 0.52)
	cone.material_override = mat
	cone.position.y = 0.13
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a.add_child(cone)
	guards.append({"actor": a, "cone": cone, "mat": mat, "alert": 0.0, "range": 6.0, "half": 0.52,
		"path": pts, "sp": sp})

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

# --- the stealth beat ---------------------------------------------------------

func _set_guard_live(on: bool) -> void:
	for g in guards:
		var a: Node3D = g["actor"]
		if on:
			a.speed = float(g["sp"])
			a.path = g["path"]
		else:
			a.speed = 0.0
			a.path = []
			g["alert"] = 0.0
		g["cone"].visible = on

func _process(d: float) -> void:
	if busy or finished or not started or hud == null:
		return
	for g in guards:
		var a: Node3D = g["actor"]
		var cone: MeshInstance3D = g["cone"]
		if not cone.visible:
			continue
		cone.rotation.y = a.yaw
		if OS.get_environment("CH2SHOT") != "":
			continue
		var to: Vector3 = player.global_position - a.global_position
		to.y = 0.0
		var dist := to.length()
		var seen := false
		if dist < float(g["range"]) and dist > 0.05:
			var fwd := Vector3(sin(a.yaw), 0.0, cos(a.yaw))
			var ang: float = absf(angle_difference(atan2(fwd.x, fwd.z), atan2(to.x, to.z)))
			if ang < float(g["half"]):
				seen = _clear(a, player)
		var alert: float = float(g["alert"])
		if seen:
			alert = minf(alert + d * 1.15, 1.4)
		else:
			alert = maxf(alert - d * 1.6, 0.0)
		g["alert"] = alert
		var mat: StandardMaterial3D = g["mat"]
		if alert > 0.02:
			mat.albedo_color = Color(1.0, 0.30, 0.16, 0.20 + 0.16 * minf(alert, 1.0))
		else:
			mat.albedo_color = Color(1.0, 0.86, 0.42, 0.20)
		if alert >= 1.0:
			if OS.get_environment("CH2NOCATCH") != "":
				alert = 0.90
				g["alert"] = alert
			else:
				_caught()
				return
	# the permit, then the way out
	var p: Vector3 = player.global_position
	if not permit and Vector2(p.x - CHEST.x, p.z - CHEST.z).length() < 1.6:
		_take_permit()
	elif permit and Vector2(p.x - ENTRY.x, p.z - ENTRY.z).length() < 2.2:
		_finish()

func _clear(a: Node3D, pl: Node3D) -> bool:
	var space := a.get_world_3d().direct_space_state
	var from: Vector3 = a.global_position + Vector3(0, 1.35, 0)
	var to: Vector3 = pl.global_position + Vector3(0, 0.95, 0)
	var q := PhysicsRayQueryParameters3D.create(from, to)
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return true
	return hit.get("collider") == pl

func _caught() -> void:
	busy = true
	caught += 1
	for g in guards:
		g["alert"] = 0.0
	_play("res://assets/audio/caught.wav", 0.0)
	hud.caption = "رآك الحارس — التصريح معك، اخرج من المعسكر" if permit else "رآك الحارس — أعد المحاولة"
	hud.root.queue_redraw()
	await _wait(1.8)
	hud.caption = ""
	await _fade(1.0, 0.45)
	# with the permit taken he is put back under cover inside the camp, not at the gate: a
	# respawn at the gate would stand him on the exit and end the chapter for free
	if permit:
		player.global_position = Vector3(11.0, world._ground_y(11.0, 7.0), 7.0)
	else:
		player.global_position = Vector3(ENTRY.x, world._ground_y(ENTRY.x, ENTRY.z), ENTRY.z)
	player.velocity = Vector3.ZERO
	await _fade(0.0, 0.45)
	busy = false

func _take_permit() -> void:
	permit = true
	_play("res://assets/audio/permit.wav", -2.0)
	var tw := create_tween()
	tw.tween_property(chest_lid, "rotation:x", deg_to_rad(-128.0), 0.7)
	# the scroll lifts out of the chest and into his hand, so the pickup is something you see
	if scroll != null:
		var base: Vector3 = scroll.global_position
		var lift := create_tween()
		# rise toward the camera side of the chest, not straight up behind the raised lid
		lift.tween_property(scroll, "global_position", base + Vector3(-0.55, 1.05, 0.40), 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		lift.tween_interval(0.45)
		lift.tween_property(scroll, "global_position", player.global_position + Vector3(0, 1.15, 0), 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		lift.tween_callback(func(): scroll.visible = false)
	hud.show_line("", "أخذتَ تصريح العبور للتجار")
	hud.root.queue_redraw()
	marker.visible = true
	hud.objective = "عد إلى مدخل المعسكر — التصريح معك"
	await _shot("06_permit")
	await _wait(2.4)
	hud.clear_line()

func _finish() -> void:
	finished = true
	busy = true
	marker.visible = false
	hud.cinematic = true
	hud.objective = ""
	hud.caption = "(نهاية الفصل الثاني)"
	hud.root.queue_redraw()
	await _shot("07_end")
	await _wait(3.0)
	hud.caption = ""
	hud.objective = "الفصل الثالث: عيون في الأسواق — مدينة بوتو"
	hud.root.queue_redraw()
	await _wait(1.4)
	await _fade(1.0, 0.6)
	hud.cinematic = false
	hud.objective = ""
	hud.root.queue_redraw()
	busy = false
	# chapter 3 takes over here
	var ch3 := get_parent().get_node_or_null("Chapter3")
	if ch3 != null:
		ch3.begin()
	if OS.get_environment("CH2SHOT") != "":
		await _wait(0.6)
		_shot_quit()

# --- helpers ------------------------------------------------------------------

func _play(path: String, db: float) -> void:
	if OS.get_environment("CH2SHOT") != "":
		return
	var s := load(path)
	if s == null:
		return
	sfx.stream = s
	sfx.volume_db = db
	sfx.play()

func _say(who: String, parts: Array, split: float, path: String = "") -> void:
	# the line is voiced: the subtitle is held to the recording, not to a reading guess
	var dur := 0.0
	if path != "":
		var st = load(path)
		if st != null:
			voice.stream = st
			voice.play()
			dur = st.get_length() + 0.45
	if dur <= 0.0:
		dur = _dur(parts[0]) if parts.size() == 1 else _dur(parts[0]) + _dur(parts[1])
	if parts.size() == 1:
		hud.show_line(who, parts[0])
		await _wait(dur)
	else:
		hud.show_line(who, parts[0])
		await _wait(dur * split)
		hud.show_line(who, parts[1])
		await _wait(dur * (1.0 - split))
	hud.clear_line()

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
	if OS.get_environment("CH2SHOT") != "":
		sec = minf(sec, 0.6)
	await get_tree().create_timer(sec).timeout

func _shot(n: String) -> void:
	if OS.get_environment("CH2SHOT") == "":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/ch2_%s.png" % n)
	print("SHOT ", n)

func _shot_quit() -> void:
	get_tree().quit()
