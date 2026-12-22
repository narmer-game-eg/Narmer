extends Node
# Chapter 4 of the PDF: "الفصل الرابع: قطع الإمدادات (اغتيال قائد المرتزقة)".
#
# From the PDF, word for word, the three lines spoken in this chapter (the last words of
# (سيخم) and نعرم's one answer), and the situation its Events line gives:
# "يتسلل نعرم ليلاً إلى ميناء النهر، يحرق سفن الإمداد، ويستجوب أحد قادة المرتزقة ليعرف
# مكان اختباء (سيخم) في حصن المستنقعات. يخطط نعرم لاغتياله بصمت ليفقد ملك الشمال خط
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
var water_mat: StandardMaterial3D
var fires: Array = []
var burnt := 0
var busy := false
var started := false
var finished := false
var step := 0
var fort_done := false
var cap_done := false
var words_done := false
var t := 0.0

# the harbour runs east of the town; the fort is further along the marsh
const HB := Vector3(200.0, 0.0, 0.0)
const ARRIVE := Vector3(200.0, 0.0, 0.0)
const CAPTAIN := Vector3(186.0, 0.0, 2.5)
const FORT := Vector3(170.0, 0.0, -20.0)
const FORT_Y := 0.06
const QUAY_Y := 0.55
const SHIP_Z := 11.5

const LINES := [
	["سيخم (مصدوماً)", ["من أنت؟ لم ترسلني الملك إلى هنا ليموت رجالي في الظلام!"], 0.0],
	["نعرم", ["أنا نهاية المرتزقة في هذه الأرض، أخبرني، لمن كان يُرسل هذا الذهب؟"], 0.0],
	["سيخم (يسعل دماً)", ["إلى... كبير الكهنة (خوفو-نخت)... إنه يشتري ولاء القبائل به... لن تصل إلى الملك... ما دام الكاهن حياً..."], 0.55],
]

func _ready() -> void:
	world = get_parent()
	_build()
	if OS.get_environment("LOOKTEST") != "":
		call_deferred("_look_test")
		return
	if OS.get_environment("CH4TEST") != "":
		call_deferred("_test_start")

func _look_test() -> void:
	hud = world.hud
	player = world.player
	var lk := OS.get_environment("LOOKTEST")
	_apply_look(lk)
	_burn(ships[1])
	hud.cinematic = true
	hud.fade = 0.0
	hud.objective = ""
	hud.root.queue_redraw()
	cam = Camera3D.new()
	cam.near = 0.05
	world.add_child(cam)
	_cam(Vector3(HB.x + 13.0, 2.9, HB.z + 16.5), Vector3(HB.x - 7.0, 2.3, HB.z + 10.5), 50.0)
	var hud_name := ""
	if hud != null:
		hud_name = hud.name
	for c in get_tree().root.get_children():
		if c is CanvasLayer and c.name != hud_name and c.name != "HUD":
			c.visible = false
	await _wait(5.0)
	await _shot("look_%s_burn" % lk)
	player.global_position = Vector3(FORT.x + 6.0, FORT_Y + 0.06, FORT.z - 6.0)
	player.visible = false
	if sekhem != null:
		sekhem.visible = false
	var pool_n = world.level.get_node_or_null("BloodPool")
	if pool_n != null:
		pool_n.visible = false
	_cam(Vector3(FORT.x + 10.0, FORT_Y + 3.2, FORT.z - 8.0), Vector3(FORT.x - 1.0, FORT_Y + 1.0, FORT.z + 2.4), 46.0)
	await _wait(2.0)
	await _shot("look_%s_die" % lk)
	get_tree().quit()

func _apply_look(lk: String) -> void:
	_night()
	if lk == "A" or lk == "":
		return
	var flat := lk == "B"
	var pal_b := [Color(0.05, 0.05, 0.06), Color(0.11, 0.20, 0.15), Color(0.34, 0.27, 0.18), Color(0.62, 0.51, 0.35)]
	var light_c := Color(0.74, 0.68, 0.55)
	var mid_c := Color(0.42, 0.38, 0.30)
	var dark_c := Color(0.07, 0.07, 0.08)
	for m in world.level.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.name == "RiverWater" or mi.name == "FlameMesh":
			continue
		var src: StandardMaterial3D = null
		if mi.material_override is StandardMaterial3D:
			src = mi.material_override
		var base := Color(0.55, 0.48, 0.38)
		if src != null:
			base = src.albedo_color
		var lum := base.get_luminance()
		var col: Color
		if flat:
			var idx := 0
			if src != null and world.m_sand != null and src == world.m_sand:
				# the ground is the low value the figures and walls cut out of
				idx = 2
			elif lum > 0.42:
				idx = 3
			elif lum > 0.24:
				idx = 1
			col = pal_b[idx]
		elif src != null and world.m_sand != null and src == world.m_sand:
			# the ground sits back, so the walls and figures cut out of it
			col = mid_c
		else:
			col = light_c if lum > 0.30 else dark_c
		if flat:
			var nm := StandardMaterial3D.new()
			nm.albedo_color = col
			nm.roughness = 0.95
			nm.metallic = 0.0
			nm.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
			mi.material_override = nm
		else:
			var rm := ShaderMaterial.new()
			rm.shader = load("res://shaders/relief.gdshader")
			rm.set_shader_parameter("base_col", col)
			rm.set_shader_parameter("hatch_scale", 9.0)
			mi.material_override = rm
	# the drawings keep their shape but lose their noise
	for sp in world.level.find_children("*", "Sprite3D", true, false):
		var s3 := sp as Sprite3D
		var l2 := 0.6
		if s3.texture != null:
			l2 = 0.55
		if flat:
			s3.modulate = Color(0.92, 0.84, 0.70) if l2 > 0.4 else Color(0.35, 0.30, 0.26)
		else:
			s3.modulate = Color(0.95, 0.90, 0.80) if l2 > 0.4 else Color(0.18, 0.17, 0.16)
	# the lights: one strong direction, a rim, and no fill
	var dirs := world.find_children("*", "DirectionalLight3D", true, false)
	for c in dirs:
		var dl := c as DirectionalLight3D
		if dl.name == "Sun":
			if flat:
				dl.light_energy = 0.22
				dl.light_color = Color(1.0, 0.84, 0.62)
				dl.rotation_degrees = Vector3(-34.0, 128.0, 0.0)
			else:
				dl.light_energy = 0.85
				dl.light_color = Color(1.0, 0.92, 0.78)
				dl.rotation_degrees = Vector3(-26.0, 140.0, 0.0)
		elif dl.name == "Fill":
			dl.light_energy = 0.0
		else:
			# a cold rim from behind, to cut the silhouettes out of the dark
			if flat:
				dl.light_energy = 0.18
				dl.rotation_degrees = Vector3(-4.0, -70.0, 0.0)
			else:
				dl.light_energy = 0.90
				dl.rotation_degrees = Vector3(-8.0, -70.0, 0.0)
			dl.light_color = Color(0.55, 0.72, 0.95)
	# the point lights come down, so the stylised pass is not blown out by the torches
	for o in world.level.find_children("*", "OmniLight3D", true, false):
		var ol := o as OmniLight3D
		ol.light_energy *= 0.35
	if water_mat != null:
		if flat:
			water_mat.albedo_color = Color(0.30, 0.40, 0.38)
		else:
			water_mat.albedo_color = Color(0.28, 0.27, 0.25)
		water_mat.roughness = 0.9
		water_mat.metallic = 0.0
	# the environment: poster colour, no haze
	var we: WorldEnvironment = null
	var found := world.find_children("*", "WorldEnvironment", true, false)
	for c in found:
		if c is WorldEnvironment:
			we = c
			break
	if we != null and we.environment != null:
		var env: Environment = we.environment
		env.fog_enabled = false
		if flat:
			# poster colour is flat fill, not shaded light: a plain ambient wash
			env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
			env.ambient_light_color = Color(0.60, 0.66, 0.62)
			env.ambient_light_energy = 0.85
			env.tonemap_exposure = 0.85
		else:
			env.ambient_light_energy = 0.05
			env.tonemap_exposure = 0.82
		if env.sky != null and env.sky.sky_material is ProceduralSkyMaterial:
			var sm: ProceduralSkyMaterial = env.sky.sky_material
			if flat:
				sm.sky_top_color = Color(0.03, 0.07, 0.06)
				sm.sky_horizon_color = Color(0.10, 0.17, 0.14)
			else:
				sm.sky_top_color = Color(0.12, 0.12, 0.13)
				sm.sky_horizon_color = Color(0.30, 0.28, 0.25)
			sm.ground_bottom_color = Color(0.03, 0.04, 0.04)
			sm.ground_horizon_color = Color(0.10, 0.12, 0.11)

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
	hud.title.text = "نعرم — الفصل الرابع"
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
	_cam(Vector3(HB.x + 25.0, 7.0, HB.z + 24.0), Vector3(HB.x - 2.0, 1.6, HB.z + 10.0), 58.0)
	await _shot("01b_harbour")
	cam.queue_free()
	cam = null
	_burn(ships[1])
	await _wait(1.2)
	cam = Camera3D.new()
	cam.near = 0.05
	world.add_child(cam)
	_cam(Vector3(HB.x + 13.0, 2.9, HB.z + 16.5), Vector3(HB.x - 7.0, 2.3, HB.z + 10.5), 50.0)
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
	sky_mat.sky_energy_multiplier = 0.55
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.ambient_light_color = Color(0.30, 0.38, 0.55)
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.30
	env.tonemap_white = 1.10
	env.glow_enabled = false
	env.fog_enabled = true
	env.fog_light_color = Color(0.06, 0.09, 0.17)
	env.fog_density = 0.009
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
	var dls := world.find_children("*", "DirectionalLight3D", true, false)
	print("NIGHT lights=", dls.size())
	for c in dls:
		var dl := c as DirectionalLight3D
		if dl.name == "Sun":
			dl.light_energy = 2.30
			dl.light_color = Color(0.52, 0.62, 1.0)
		else:
			dl.light_energy = 0.10
			dl.light_color = Color(0.45, 0.55, 0.95)
	for c in dls:
		print("NIGHT light ", c.name, " e=", (c as DirectionalLight3D).light_energy)
	var vp_env: Environment = world.get_viewport().world_3d.environment
	print("NIGHT live env is mine=", vp_env == env, " fog=", vp_env.fog_light_color if vp_env != null else "none")
	# the world's ground plane is daytime sand and it covered the bottom of every frame as a
	# flat orange card. at night it is turned down to a dark bank
	if world.m_sand != null:
		world.m_sand.albedo_color = Color(0.16, 0.13, 0.10)
	# the ground plane is drawn with the two-scale sand shader now, so the night tint has to
	# reach its own parameter or the burn leaves a bright daytime bank across the bottom
	if world.m_ground is ShaderMaterial:
		(world.m_ground as ShaderMaterial).set_shader_parameter("tint", Color(0.16, 0.13, 0.10))

func _build() -> void:
	# every chapter builds its scenery after the world's static batch pass has run, so
	# whatever is added here arrives as one draw call per mesh. the children present now
	# are the town's; anything added below is this chapter's and gets merged at the end
	var pre: Array = world.level.get_children()
	# --- the bank, the quay and the river: open water in front, the far reeds behind it
	# the bank and the quay are lit by nothing at night, so they get their own darker copies of
	# the sand and the paving. the daytime sand under a night light was a flat orange card
	# across the bottom half of every frame
	var n_sand := StandardMaterial3D.new()
	n_sand.albedo_color = Color(0.17, 0.14, 0.10)
	n_sand.roughness = 0.95
	n_sand.albedo_texture = world.m_sand.albedo_texture if world.m_sand != null else null
	n_sand.uv1_scale = world.m_sand.uv1_scale if world.m_sand != null else Vector3.ONE
	var n_pave := StandardMaterial3D.new()
	n_pave.albedo_color = Color(0.14, 0.13, 0.12)
	n_pave.roughness = 0.92
	n_pave.albedo_texture = world.m_pave.albedo_texture if world.m_pave != null else null
	n_pave.uv1_scale = world.m_pave.uv1_scale if world.m_pave != null else Vector3.ONE
	var n_gran := StandardMaterial3D.new()
	n_gran.albedo_color = Color(0.16, 0.15, 0.14)
	n_gran.roughness = 0.9
	n_gran.albedo_texture = world.m_granite.albedo_texture if world.m_granite != null else null
	n_gran.uv1_scale = world.m_granite.uv1_scale if world.m_granite != null else Vector3.ONE
	world._box(Vector3(HB.x, -0.5, HB.z + 20.0), Vector3(110.0, 1.0, 120.0), n_sand)
	world._box(Vector3(HB.x, QUAY_Y * 0.5, HB.z), Vector3(46.0, QUAY_Y, 12.0), n_pave)
	world._box(Vector3(HB.x, 0.62, HB.z + 6.05), Vector3(46.0, 0.5, 0.5), n_gran)
	var wmat := StandardMaterial3D.new()
	# at grazing angle the river mirrored the sun into a hard white band, the same blowout
	# the gold trim had. the water is matte now, and lighter than it was so that without a
	# reflection it still reads as water rather than as a hole in the ground
	wmat.albedo_color = Color(0.13, 0.19, 0.25)
	wmat.roughness = 0.88
	wmat.metallic = 0.0
	wmat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	water_mat = wmat
	var wmesh = world._box(Vector3(HB.x, 0.10, HB.z + 36.0), Vector3(110.0, 0.20, 58.0), wmat, false)
	wmesh.name = "RiverWater"
	# the far bank: a dark reed line, so the river has another side
	var bank := StandardMaterial3D.new()
	bank.albedo_color = Color(0.09, 0.11, 0.08)
	bank.roughness = 0.95
	world._box(Vector3(HB.x, 0.35, HB.z + 66.0), Vector3(110.0, 0.7, 4.0), bank)
	for k in 90:
		var rx: float = HB.x + randf_range(-52.0, 52.0)
		var rz: float = HB.z + 64.0 + randf_range(-1.5, 2.0)
		world._box(Vector3(rx, 1.0, rz), Vector3(0.05, 1.6, 0.05), bank, false, null, randf_range(-0.3, 0.3))
	# --- three supply ships, moored along the quay
	for i in 3:
		var sx := HB.x - 11.0 + float(i) * 11.0
		_ship(sx, SHIP_Z, i)
	# the boats are static scenery, so their 27 boxes a piece are merged per material here.
	# built this late they miss the world's batch pass, and each one was costing 27 draw calls
	# on every view that can see the river, including the plaza
	for i in 3:
		var sg: Node = world.level.get_node_or_null("Ship%d" % i)
		if sg != null:
			load("res://scripts/batch.gd").batch(sg)
	# --- brazier, crates, barrels on the quay
	for bx in [HB.x - 19.0, HB.x + 19.0, CAPTAIN.x + 3.4]:
		_brazier(Vector3(bx, QUAY_Y, HB.z + 1.0 if bx != CAPTAIN.x + 3.4 else CAPTAIN.z + 2.0))
	world._box(Vector3(HB.x + 5.6, QUAY_Y + 0.35, HB.z - 2.4), Vector3(1.0, 0.7, 1.0), world.m_dark)
	world._box(Vector3(HB.x + 6.7, QUAY_Y + 0.25, HB.z - 1.6), Vector3(0.7, 0.5, 0.7), world.m_dark)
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
	# the static scenery this chapter added goes into one container and is merged once.
	# only plain meshes move: the ship groups, braziers and the way marker are groups that
	# carry their own transforms and flames, so they keep their own nodes and animations
	var ch4 := Node3D.new()
	ch4.name = "Ch4Static"
	world.level.add_child(ch4)
	var allc: Array = world.level.get_children()
	var moved := 0
	for c in allc:
		if c == ch4 or pre.has(c):
			continue
		if c is MeshInstance3D:
			c.reparent(ch4)
			moved += 1
	print("CH4BATCH pre=", pre.size(), " level_children=", allc.size(), " moved=", moved, " container=", ch4.get_child_count())
	var cb: Dictionary = load("res://scripts/batch.gd").batch(ch4)
	print("CH4BATCH batches=", cb["batches"], " hidden=", cb["hidden"], " groups=", cb["groups"], " surfaces=", cb["surfaces"])

func _ship(sx: float, sz: float, i: int) -> void:
	var g := Node3D.new()
	g.name = "Ship%d" % i
	world.level.add_child(g)
	var hull := StandardMaterial3D.new()
	hull.albedo_color = Color(0.06, 0.045, 0.032)
	hull.roughness = 0.82
	var deck := StandardMaterial3D.new()
	deck.albedo_color = Color(0.085, 0.065, 0.045)
	deck.roughness = 0.9
	# the hull: nine slices along the length, narrow at bow and stern, ends lifted like a
	# river boat, so the silhouette curves instead of sitting as one slab
	var n := 9
	for k in n:
		var f := float(k) / float(n - 1)
		var zz := sz - 5.6 + f * 11.2
		var w := 1.5 + 2.0 * sin(PI * f)
		var lift := pow(absf(f - 0.5) * 2.0, 2.2) * 1.05
		var hgt := 1.25 - lift * 0.45
		world._box(Vector3(sx, 0.62 + lift * 0.55, zz), Vector3(w, hgt, 1.55), hull, true, g)
		# the deck edge, a lighter strip along the top of the hull
		world._box(Vector3(sx, 0.62 + lift * 0.55 + hgt * 0.5, zz), Vector3(w + 0.06, 0.10, 1.55), deck, false, g)
	# bow and stern posts
	world._box(Vector3(sx, 1.95, sz - 6.2), Vector3(0.28, 1.9, 0.28), deck, false, g)
	world._box(Vector3(sx, 1.95, sz + 6.2), Vector3(0.28, 1.9, 0.28), deck, false, g)
	# the cargo of weapons, lashed under a hide cover
	world._box(Vector3(sx - 0.5, 1.42, sz + 1.6), Vector3(1.1, 0.5, 3.2), world.m_dark, false, g)
	world._box(Vector3(sx + 0.6, 1.40, sz - 1.6), Vector3(0.9, 0.45, 2.4), world.m_dark, false, g)
	# the mast, stepped amidships, with its yard and square sail
	world._cyl(Vector3(sx, 5.2, sz - 0.2), 0.13, 7.6, world.m_dark, false, g)
	world._box(Vector3(sx, 8.6, sz - 0.2), Vector3(5.4, 0.13, 0.13), world.m_dark, false, g)
	var sail := StandardMaterial3D.new()
	sail.albedo_color = Color(0.20, 0.18, 0.15)
	sail.roughness = 0.95
	sail.cull_mode = BaseMaterial3D.CULL_DISABLED
	var sail_mesh := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(4.8, 3.6)
	pm.subdivide_width = 6
	pm.subdivide_depth = 4
	sail_mesh.mesh = pm
	sail_mesh.material_override = sail
	sail_mesh.position = Vector3(sx, 6.8, sz - 0.2)
	# a belly in the cloth, so the sail is not a flat board
	var arr: Array = pm.surface_get_arrays(0)
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	for vi in verts.size():
		var v := verts[vi]
		v.z += sin((v.x / 4.8 + 0.5) * PI) * 0.55
		verts[vi] = v
	arr[Mesh.ARRAY_VERTEX] = verts
	var nm := ArrayMesh.new()
	nm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	sail_mesh.mesh = nm
	g.add_child(sail_mesh)
	# two steering oars over the stern
	for k in 2:
		world._box(Vector3(sx + (0.7 if k == 0 else -0.7), 1.1, sz + 5.4), Vector3(0.12, 1.9, 0.12), world.m_dark, false, g, 0.35 if k == 0 else -0.35)
	ships.append({"node": g, "x": sx, "z": sz, "burnt": false, "hull": hull})

func _brazier(p: Vector3) -> void:
	world._cyl(Vector3(p.x, p.y + 0.45, p.z), 0.30, 0.9, world.m_dark, true)
	var flame := _flame(Vector3(p.x, p.y + 1.05, p.z), 0.9)
	fires.append(flame)

func _flame(p: Vector3, sc: float, lit: bool = true, dim: float = 1.0) -> Node3D:
	# the same shaped fire the temple braziers use: a thin tapered flame with a brighter core
	# inside it. three stacked spheres read as a yellow blob, which is what these were
	var n := Node3D.new()
	world.level.add_child(n)
	n.position = p
	var outer := StandardMaterial3D.new()
	outer.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outer.albedo_color = Color(1.0, 0.52, 0.14)
	outer.emission_enabled = true
	outer.emission = Color(1.0, 0.48, 0.10)
	outer.emission_energy_multiplier = 2.6
	outer.cull_mode = BaseMaterial3D.CULL_DISABLED
	var core := StandardMaterial3D.new()
	core.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core.albedo_color = Color(1.0, 0.86, 0.55)
	core.emission_enabled = true
	core.emission = Color(1.0, 0.80, 0.45)
	core.emission_energy_multiplier = 3.4
	core.cull_mode = BaseMaterial3D.CULL_DISABLED
	var om := CylinderMesh.new()
	om.top_radius = 0.0
	om.bottom_radius = 0.085 * sc
	om.height = 0.46 * sc
	om.radial_segments = 12
	var mi := MeshInstance3D.new()
	mi.mesh = om
	mi.material_override = outer
	mi.position = Vector3(0, 0.23 * sc, 0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0
	cm.bottom_radius = 0.040 * sc
	cm.height = 0.28 * sc
	cm.radial_segments = 10
	var ci := MeshInstance3D.new()
	ci.mesh = cm
	ci.material_override = core
	ci.position = Vector3(0, 0.14 * sc, 0)
	ci.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(ci)
	if not lit:
		return n
	var li := OmniLight3D.new()
	li.light_color = Color(1.0, 0.62, 0.26)
	# a big flame with an uncapped light blows the sail and the deck out to orange: nine flames
	# each lighting forty metres turned the ship into a lamp
	li.light_energy = minf(2.2 * sc, 2.6) * dim
	li.omni_range = minf(13.0 * sc, 11.0) * lerpf(1.0, 0.62, 1.0 - dim)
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
	torch.get_child(torch.get_child_count() - 1).light_energy = 1.5
	var torch2 := _flame(Vector3(FORT.x - 3.4, gy + 1.3, FORT.z + 0.9), 0.6)
	torch2.get_child(torch2.get_child_count() - 1).light_energy = 1.6
	# (سيخم), the mercenary commander, slumped against the wall where the blade left him
	sekhem = Node3D.new()
	sekhem.name = "Cast_sekhem"
	world.level.add_child(sekhem)
	var body := Sprite3D.new()
	var btex: Texture2D = load("res://assets/sprites/guard_red.png")
	body.texture = btex
	body.pixel_size = 1.74 / float(btex.get_height()) * 1.25
	body.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	body.shaded = false
	body.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	body.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.rotation_degrees = Vector3(-84, 90, 0)
	sekhem.add_child(body)
	sekhem.position = Vector3(FORT.x - 2.0, gy + 0.62, FORT.z + 1.85)
	# what the night left under him
	var pool := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.75
	cm.bottom_radius = 0.75
	cm.height = 0.02
	pool.mesh = cm
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(0.33, 0.03, 0.03)
	pm.roughness = 0.95
	pm.metallic = 0.0
	pool.material_override = pm
	pool.name = "BloodPool"
	pool.position = Vector3(FORT.x - 1.9, gy + 0.035, FORT.z + 1.5)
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
			if absf(p.x - float(s["x"])) < 4.2 and p.z > 6.4 and p.z < 14.5:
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
	hull.albedo_color = Color(0.07, 0.055, 0.045)
	# the burnt hull glows from inside: without it a burning ship is a black shape with four
	# small flames on it, which is what it was
	hull.emission_enabled = true
	hull.emission = Color(0.42, 0.11, 0.03)
	hull.emission_energy_multiplier = 0.95
	_play("res://assets/audio/permit.wav", -4.0)
	# fire takes the deck end to end and climbs the mast: nine flames at real size rather than
	# four small ones, so a ship reads as alight from the quay
	# the fire has to sit on the hull, not around it: spread wider than the beam and the
	# flames stand in the water and read as candles floating past the ship
	# a fire bed, not four points: eleven flames in two rows down the deck, and only the
	# middle three carry a light, because nine lights turned the sail into a lamp
	for i in 11:
		var row: int = i % 2
		var fx: float = sx + (-1.25 if row == 0 else 1.25) + randf_range(-0.45, 0.45)
		var fz: float = sz + (-3.1 + 0.62 * float(i / 2)) + randf_range(-0.3, 0.3)
		fires.append(_flame(Vector3(fx, 1.45 + randf_range(0.0, 0.55), fz), 1.15 + randf_range(0.0, 0.85), i % 4 == 0, 0.5))
	# the rigging catches: two small flames at the mast, not a bonfire at the sail
	fires.append(_flame(Vector3(sx, 4.4, sz - 0.4), 1.5, true, 0.5))
	fires.append(_flame(Vector3(sx + 0.4, 5.6, sz - 0.2), 1.1, false))
	# smoke over the fire: unshaded soft puffs, because a shaded particle picks up the sun and
	# reads as glass bubbles instead of smoke
	_smoke(Vector3(sx, 3.4, sz), 2.6)
	_smoke(Vector3(sx + 0.6, 5.4, sz - 0.3), 2.0)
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
	if cap_done:
		return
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
	_cam(Vector3(CAPTAIN.x + 3.0, QUAY_Y + 1.9, CAPTAIN.z + 3.2), Vector3(CAPTAIN.x + 0.4, QUAY_Y + 1.55, CAPTAIN.z + 0.2), 36.0)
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
	cap_done = true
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
	player.model.rotation.y = 0.0
	player.cam_yaw = PI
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
	if words_done:
		return
	words_done = true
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
	hud.fade = 1.0
	hud.root.queue_redraw()
	await get_tree().create_timer(1.0).timeout
	var sp: Vector3 = sekhem.position
	print("SHOTPOS sekhem=", sp, " player=", player.global_position)
	_cam(Vector3(FORT.x + 7.5, gy + 2.6, FORT.z - 4.5), Vector3(FORT.x - 1.6, gy + 0.75, FORT.z + 2.6), 44.0)
	await _fade(0.0, 0.7)
	await _wait(1.2)
	for L in LINES:
		if L[0] == "نعرم":
			var pp: Vector3 = player.position
			_cam(pp + Vector3(1.7, 1.75, -2.2), Vector3(FORT.x - 1.5, gy + 0.95, FORT.z + 2.0), 36.0)
		else:
			_cam(Vector3(FORT.x + 2.0, gy + 1.55, FORT.z - 0.2), Vector3(FORT.x - 1.6, gy + 0.90, FORT.z + 2.0), 34.0)
		await _say(L[0], L[1], L[2])
		if OS.get_environment("CH4SHOT") != "" and L == LINES[0]:
			await _shot("05_dying")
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
	# hand over to chapter 5: the marsh village, where the levy is the first thing he meets
	var n5: Node = get_parent().get_node_or_null("Chapter5")
	if n5 != null:
		n5.begin()
	else:
		hud.objective = "الفصل الخامس: سيدة المستنقعات — قيد الإعداد"
	hud.root.queue_redraw()
	busy = false
	if OS.get_environment("CH4SHOT") != "":
		await _wait(0.6)
		get_tree().quit()

func _play(path: String, db: float) -> void:
	if OS.get_environment("CH4SHOT") != "":
		return
	if sfx == null:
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
	if OS.get_environment("CH4SHOT") == "" and OS.get_environment("LOOKTEST") == "":
		return
	# the capture runs faster than the fades: clear the fade so the frame is the scene
	if hud != null:
		hud.fade = 0.0
		hud.root.queue_redraw()
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/ch4_%s.png" % n)
	print("SHOT ", n)


func _puff_tex() -> Texture2D:
	# a soft round blob, so overlapping puffs build a column rather than a stack of discs
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.85))
	g.set_color(1, Color(1, 1, 1, 0.0))
	g.add_point(0.30, Color(1, 1, 1, 0.62))
	g.add_point(0.58, Color(1, 1, 1, 0.30))
	g.add_point(0.80, Color(1, 1, 1, 0.09))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 64
	t.height = 64
	return t


func _smoke(pos: Vector3, size: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 42
	p.lifetime = 7.5
	p.preprocess = 2.5
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = size * 0.55
	p.direction = Vector3(0, 1, 0)
	p.spread = 20.0
	p.gravity = Vector3(0.18, 0.85, 0.06)
	p.initial_velocity_min = 0.45
	p.initial_velocity_max = 1.05
	p.damping_min = 0.08
	p.damping_max = 0.22
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.scale_amount_min = size * 2.0
	p.scale_amount_max = size * 3.8
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _puff_tex()
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_receive_shadows = true
	q.material = m
	p.mesh = q
	var ramp := Gradient.new()
	# the night sky is nearly black, so dark smoke is invisible smoke: the column is lit by the
	# fire below it, warm grey near the flames and fading as it rises
	ramp.set_color(0, Color(0.60, 0.48, 0.38, 0.0))
	ramp.set_color(1, Color(0.40, 0.39, 0.40, 0.0))
	ramp.add_point(0.10, Color(0.66, 0.52, 0.42, 0.46))
	ramp.add_point(0.45, Color(0.56, 0.54, 0.54, 0.28))
	p.color_ramp = ramp
	# each puff grows as it rises, so neighbours swallow each other instead of staying discs
	var grow := Curve.new()
	grow.add_point(Vector2(0.0, 0.72))
	grow.add_point(Vector2(0.5, 0.85))
	grow.add_point(Vector2(1.0, 1.0))
	p.scale_amount_curve = grow
	p.position = pos
	add_child(p)
	return p
