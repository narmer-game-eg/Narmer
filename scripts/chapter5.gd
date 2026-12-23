extends Node
# Chapter 5 of the PDF: "الفصل الخامس: سيدة المستنقعات (الأدوات والخرائط)".
#
# From the PDF, word for word, the Events line:
# "بعد مقتل (سيخم)، يشدد ملك الشمال الحراسة. يبحث نعرم عن "بيت-حت" في أعماق الدلتا بناءً
# على نصيحة (تيتي). يثبت نعرم حسن نيته بإنقاذ قريتها من جنود الملك الذين يفرضون إتاوات
# باهظة، فتكافئه بأدوات تخفي متطورة (سهام ممنوعة، قنابل دخانية) وخريطة للأنفاق."
#
# From the PDF, word for word, the three exchanges:
# بيت-حت: "أنت لست مجرد رحالة يبحث عن المغامرة. قتلت قائد المرتزقة، والآن تبحث عن خرائط
# العاصمة. من أنت؟"
# نعرم: "رجل يريد إنهاء هذا الظلم، وتوحيد هذه الأرض تحت قانون عادل."
# بيت-حت (تناولته خريطة جلدية قديمة وأنبوب سهام): "الكاهن (خوفو-نخت) يقيم احتفالاً كبيراً
# غداً في معبد الدلتا لجمع التبرعات للحرب ضد الجنوب. خذ هذه الأدوات، وتسلك إلى معبده. إذا
# سقط الكاهن، سيجفّ نبع الذهب الذي يغذي جيش الملك."
#
# INVENTED, because the PDF gives no scene for any of it: the village layout and its huts,
# the channels and the reeds, how the levy is collected and how نعرم breaks it, the boat, the
# granary, every camera angle, every objective line, and how the arrows and the smoke bombs
# behave as items. Every word spoken in the levy beat (the collector and نعرم) is invented
# too: the PDF gives that situation and no dialogue for it.
#
# NO VOICE: this chapter has no recordings yet, so its lines are subtitle only.
#
# The village sits in the deep Delta, on its own ground well east of the harbour.

const TITLE := "الفصل الخامس: سيدة المستنقعات (الأدوات والخرائط)"

const LINES := [
	["بيت-حت", ["أنت لست مجرد رحالة يبحث عن المغامرة. قتلت قائد المرتزقة، والآن تبحث عن خرائط العاصمة. من أنت؟"]],
	["نعرم", ["رجل يريد إنهاء هذا الظلم، وتوحيد هذه الأرض تحت قانون عادل."]],
	["بيت-حت", [
		"الكاهن (خوفو-نخت) يقيم احتفالاً كبيراً غداً في معبد الدلتا لجمع التبرعات للحرب ضد الجنوب.",
		"خذ هذه الأدوات، وتسلك إلى معبده. إذا سقط الكاهن، سيجفّ نبع الذهب الذي يغذي جيش الملك.",
	]],
]

# the village centre, and the levy cart where the chapter's first half happens
const VIL := Vector3(340.0, 0.0, 60.0)
const CART := Vector3(347.0, 0.0, 66.0)
const ARRIVE := Vector3(340.0, 0.0, -8.0)

var world: Node3D
var hud
var player
var cam: Camera3D
var sfx: AudioStreamPlayer
var busy := false
var started := false
var finished := false
var cart_node: Node3D
var figures: Array = []
var soldiers: Array = []
var villagers: Array = []
var marker: Node3D
var step := 0
var testing := false

func _ready() -> void:
	world = get_parent()
	_build()
	if OS.get_environment("CH5SHOT") != "":
		call_deferred("_shot_driver")
	if OS.get_environment("CH5TEST") != "":
		call_deferred("_test_start")

func _test_start() -> void:
	testing = true
	hud = world.hud
	player = world.player
	await get_tree().create_timer(0.4).timeout
	begin()
	await get_tree().create_timer(1.2).timeout
	player.global_position = Vector3(CART.x, 0.06, CART.z + 6.0)
	await get_tree().create_timer(0.6).timeout
	await _levy_beat()
	await get_tree().create_timer(0.6).timeout
	cam = Camera3D.new()
	cam.near = 0.20
	world.add_child(cam)
	_cam(CART + Vector3(4.0, 2.0, 6.5), CART + Vector3(0.0, 1.0, 0.5), 46.0)
	await _wait(1.2)
	await _shot("beat")
	get_tree().quit()

# --- the chapter itself ----------------------------------------------------
func begin() -> void:
	if started:
		return
	started = true
	hud = world.hud
	player = world.player
	# Chapter 4's burning temple keeps smoking after the handover, and its soft brown puffs drift
	# across the sky here and read as a smudge. Nothing of another chapter should still be
	# emitting while this one plays, and on a 2 GB phone it is wasted work besides.
	for sib in get_parent().get_children():
		if sib == self:
			continue
		for p in sib.find_children("*", "CPUParticles3D", true, false):
			(p as CPUParticles3D).emitting = false
		for p in sib.find_children("*", "GPUParticles3D", true, false):
			(p as GPUParticles3D).emitting = false
	sfx = AudioStreamPlayer.new()
	add_child(sfx)
	hud.title.text = "نعرم — الفصل الخامس"
	player.set_disguised(true)
	player.global_position = Vector3(ARRIVE.x, 0.06, ARRIVE.z)
	player.velocity = Vector3.ZERO
	player.cam_yaw = PI
	player.model.rotation.y = 0.0
	if player.cam != null:
		player.cam.current = true
	if player.has_method("snap_camera"):
		player.snap_camera()
	hud.objective = "اتجه إلى القرية"
	hud.caption = "(أعماق الدلتا، قرية (بيت-حت))"
	hud.root.queue_redraw()
	marker.visible = true
	await _wait(2.6)
	hud.caption = ""
	hud.root.queue_redraw()

var wmat_water: StandardMaterial3D = null

func _process(_d: float) -> void:
	# the marsh drifts, even while a still is being captured: a sheet of water with no motion in
	# it reads as painted board
	if wmat_water != null:
		var off: Vector3 = wmat_water.uv1_offset
		off.y += _d * 0.010
		off.x += _d * 0.003
		wmat_water.uv1_offset = off
	if testing:
		return
	if not started or busy or finished or step != 0 or hud == null:
		return
	var p: Vector3 = player.global_position
	if Vector2(p.x - CART.x, p.z - CART.z).length() < 7.0:
		_levy_beat()

# The levy. The PDF gives the situation and no words for it, so every line spoken here is
# INVENTED and is marked as such in the header of this file.
func _levy_beat() -> void:
	if step != 0:
		return
	step = 1
	busy = true
	player.scripted = true
	player.s_dir = Vector2.ZERO
	marker.visible = false
	hud.objective = ""
	hud.cinematic = true
	cam = Camera3D.new()
	cam.near = 0.05
	world.add_child(cam)
	# stand نعرم in front of the cart, facing the two collectors
	var stand := Vector3(CART.x - 0.4, 0.06, CART.z + 4.2)
	player.global_position = stand
	player.model.rotation.y = PI
	player.cam_yaw = 0.0
	if player.has_method("snap_camera"):
		player.snap_camera()
	_cam(CART + Vector3(6.6, 2.0, 3.4), CART + Vector3(-1.0, 1.1, 1.6), 44.0)
	hud.caption = "(جباة الملك يفرضون الإتاوة على القرية)"
	hud.root.queue_redraw()
	await _wait(2.4)
	hud.caption = ""
	hud.show_line("جابي الملك", "هذه إتاوة الشهر. ادفعوها، أو نأخذ ما بقي من الحب.")
	hud.root.queue_redraw()
	await _wait(3.4)
	hud.show_line("نعرم", "لن تأخذوا من هذه القرية حبة أخرى.")
	hud.root.queue_redraw()
	await _wait(2.8)
	# the collectors give way and leave the cart where it stands
	for i in soldiers.size():
		var sd: Node3D = soldiers[i]
		var off := Vector3(-6.0 - float(i) * 1.4, 0.0, -9.0)
		var tw := create_tween()
		tw.tween_property(sd, "position", sd.position + off, 4.0)
	hud.caption = "(تراجع الجابيان عن القرية، وتركا الحب)"
	hud.root.queue_redraw()
	await _wait(4.2)
	hud.caption = ""
	hud.clear_line()
	# the village comes out to him
	for i in villagers.size():
		var v: Node3D = villagers[i]
		var tw2 := create_tween()
		tw2.tween_property(v, "position", v.position + Vector3(0.6, 0.0, -2.2), 3.0)
	hud.caption = "(أهل القرية يفتحون بابهم للملك الشاب)"
	hud.root.queue_redraw()
	await _wait(3.0)
	hud.caption = ""
	await _shot("beat_b")
	# back to the player's own camera
	if cam != null:
		cam.queue_free()
		cam = null
	hud.cinematic = false
	player.scripted = false
	if player.cam != null:
		player.cam.current = true
	hud.objective = "ابحث عن (بيت-حت)"
	hud.root.queue_redraw()
	busy = false

# --- materials -------------------------------------------------------------
func _mat(col: Color, tex: Texture2D = null, uv: float = 0.2, rough: float = 0.95, tri: bool = true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = 0.0
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if tex != null:
		m.albedo_texture = tex
		# triplanar is right for walls and ground, but on a 44 degree roof slab it blends the
		# X and Y projections and smears long diagonal bands across the straw, so the roof asks
		# for plain box UVs
		m.uv1_triplanar = tri
		m.uv1_scale = Vector3(uv, uv, uv)
	return m

# --- the village -----------------------------------------------------------
func _build() -> void:
	var mud: Texture2D = world.m_wall.albedo_texture if world.m_wall != null else null
	# the village floor is the largest surface in the frame; at 0.30 it was the darkest thing in it
	# the floor was albedo only: no normal map, one tile every twelve metres, so in the near
	# third of a wide frame the sand had colour variation and no relief at all, which is what
	# read as thin. It takes the same sand material as the world ground, at 0.16 (a tile every
	# six metres) with the normals softened, and the tint pulled off red toward the 205,190,160
	# target from the 212,184,148 it was measuring.
	var earth: StandardMaterial3D = world.m_sand.duplicate() as StandardMaterial3D
	earth.albedo_color = Color(0.967, 0.981, 0.930)
	earth.uv1_scale = Vector3(0.16, 0.16, 0.16)
	earth.normal_scale = 0.45
	var plaster := _plaster_tex()
	# the wall is left exactly as it was when it was signed off: darkening the albedo toward the
	# 190,175,150 palette target took the shaded front face from 166 to 144 as well as the lit
	# face, and the hut went dark against the sand in the frame that already held
	var mud_light := _mat(Color(1.00, 0.99, 0.96), plaster, 1.15)
	var mud_dark := _mat(Color(0.86, 0.85, 0.82), plaster, 1.15)
	# a thatch texture made here rather than loaded: straw streaks, so the roofs are not
	# flat brown plates under the sun
	var tt := _thatch_tex()
	var thatch := _mat(Color(0.62, 0.55, 0.41), tt, 1.7, 0.95, false)
	var thatch_pale := _mat(Color(0.74, 0.68, 0.52), tt, 2.2, 0.95, false)
	var thatch_lit := _mat(Color(0.74, 0.66, 0.47), tt, 1.7, 0.95, false)
	var thatch_top := _mat(Color(0.90, 0.87, 0.80), tt, 1.7, 0.95, false)
	# the ridge roll is a bundle, so its straw runs across it: a finer, coarser-woven copy
	# the ridge is the same straw as the roof it caps, not a paler material of its own
	var thatch_ridge: StandardMaterial3D = thatch_lit

	var tn := _thatch_normal()
	for tm in [thatch, thatch_lit, thatch_top]:
		tm.normal_enabled = true
		tm.normal_texture = tn
		tm.normal_scale = 1.6
		tm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var thatch_dark := _mat(Color(0.56, 0.49, 0.36), tt, 2.2, 0.95, false)
	var reed := _mat(Color(0.22, 0.24, 0.11), null, 0.2)
	var reed_light := _mat(Color(0.48, 0.40, 0.21), null, 0.2)
	var wood := _mat(Color(0.23, 0.165, 0.105), null, 0.2)
	var grain := _mat(Color(0.60, 0.46, 0.18), null, 0.2)
	var wmat := _mat(Color(0.17, 0.21, 0.16), null, 0.2, 0.9)
	wmat.normal_enabled = true
	wmat.normal_texture = _ripple_tex()
	wmat.normal_scale = 0.55
	wmat.uv1_scale = Vector3(700.0, 700.0, 700.0)
	wmat_water = wmat
	wmat.albedo_color = Color(0.16, 0.20, 0.15)

	# --- one island of wet earth, with the marsh water and its reed beds around it, so
	# nothing in the village stands in water
	world._box(Vector3(VIL.x, -0.4, VIL.z), Vector3(56.0, 0.8, 56.0), earth)
	# the marsh runs out to the horizon instead of stopping in a hard-edged band at 85 m.
	# a flat dark plane that ends in a straight line across the frame reads as a stripe, and the
	# fog cannot dissolve an edge that is only 85 m away.
	# the marsh as a ring around the island, running out past the fog so its far edge is never a
	# line across the frame. It sits just above the sand plane and just below the island's top,
	# so the water is visible beyond the bank and the village floor stays dry.
	var wlvl := 0.03
	world._box(Vector3(VIL.x, wlvl - 0.10, VIL.z + 1500.0), Vector3(6200.0, 0.20, 2940.0), wmat, false)
	world._box(Vector3(VIL.x, wlvl - 0.10, VIL.z - 1500.0), Vector3(6200.0, 0.20, 2940.0), wmat, false)
	world._box(Vector3(VIL.x + 1500.0, wlvl - 0.10, VIL.z), Vector3(2940.0, 0.20, 60.0), wmat, false)
	world._box(Vector3(VIL.x - 1500.0, wlvl - 0.10, VIL.z), Vector3(2940.0, 0.20, 60.0), wmat, false)
	# the shore lip, dark and wet, where the earth meets the water
	var lip := _mat(Color(0.24, 0.21, 0.13))
	for dz in [-1.0, 1.0]:
		world._box(Vector3(VIL.x, 0.22, VIL.z + float(dz) * 27.4), Vector3(56.0, 0.30, 1.2), lip)
	for dx in [-1.0, 1.0]:
		world._box(Vector3(VIL.x + float(dx) * 27.4, 0.22, VIL.z), Vector3(1.2, 0.30, 56.0), lip)

	# --- foreground by the street: a trough, a stub of fallen wall and a boat pulled up, so the
	# near third of a wide frame is not an empty field of sand
	# the trough belongs against a hut wall, not half in the corner of the frame
	var fg := VIL + Vector3(-15.2, 0.0, -12.6)
	world._box(fg + Vector3(0.0, 0.22, 0.0), Vector3(1.45, 0.44, 0.55), mud_dark, true)
	world._box(fg + Vector3(0.0, 0.37, 0.0), Vector3(1.20, 0.18, 0.34), lip, false)
	for fw in [-0.8, 0.8]:
		world._box(fg + Vector3(fw, 0.18, 0.0), Vector3(0.12, 0.34, 0.50), wood, true)
	var wallstub := VIL + Vector3(-6.2, 0.0, -4.2)
	for wi in 4:
		world._box(wallstub + Vector3(0.0, 0.22 + 0.05 * float(wi % 2), float(wi) * 0.62),
			Vector3(0.34, 0.44 + 0.08 * float(wi % 2), 0.58), mud_light, true, null, randf_range(-3.0, 3.0))
	_boat(VIL + Vector3(-17.2, 0.0, 0.6), 34.0, wood)

	# --- huts on the four banks, each with its own size and facing
	var spots := [
		[Vector3(-18.0, 0.0, -14.0), 4.6, 3.4, 12.0, mud_light],
		[Vector3(-7.0, 0.0, -21.0), 3.6, 2.9, -8.0, mud_dark],
		[Vector3(13.0, 0.0, -17.0), 4.2, 3.2, 6.0, mud_light],
		[Vector3(21.0, 0.0, -5.0), 3.4, 2.8, -14.0, mud_dark],
		[Vector3(-20.0, 0.0, 11.0), 4.0, 3.1, 20.0, mud_light],
		[Vector3(-6.0, 0.0, 19.0), 3.5, 2.8, 4.0, mud_dark],
		[Vector3(16.0, 0.0, 18.0), 4.4, 3.3, -6.0, mud_light],
	]
	for s in spots:
		var p: Vector3 = VIL + Vector3(s[0].x, 0.0, s[0].z)
		_hut(p, float(s[1]), float(s[2]), float(s[3]), s[4], thatch, thatch_dark, thatch_pale, thatch_lit, thatch_top, thatch_ridge, wood)

	# --- reeds: clumps along the shore and out in the water, thick enough to read as
	# a reed bed rather than as sticks
	for k in 26:
		var ang := TAU * float(k) / 26.0 + randf_range(-0.06, 0.06)
		var rad := randf_range(28.6, 34.0)
		var clump := Vector3(VIL.x + cos(ang) * rad, 0.12, VIL.z + sin(ang) * rad)
		_reeds(clump, reed, reed_light, 0.55)
	for k in 16:
		var ang2 := TAU * float(k) / 16.0
		_reeds(Vector3(VIL.x + cos(ang2) * 42.0, 0.12, VIL.z + sin(ang2) * 44.0), reed, reed_light, 0.7)

	# --- drying racks: two posts, a bar, bundles hanging off it
	_rack(VIL + Vector3(-17.0, 0.0, -9.0), 0.0, wood, reed_light, thatch_pale)
	_rack(VIL + Vector3(15.0, 0.0, -3.0), PI * 0.5, wood, reed_light, thatch_pale)

	# --- the granary, on the far bank: a raised round bin with a thatch cap
	_granary(VIL + Vector3(-14.0, 0.0, 21.0), wood, mud_light, thatch, thatch_dark)

	# --- a fire pit in the middle of the village, with pots and a woodpile beside it
	var fire_pit := VIL + Vector3(3.0, 0.0, 12.0)
	for k in 7:
		var fa := TAU * float(k) / 7.0
		world._box(fire_pit + Vector3(cos(fa) * 0.62, 0.10, sin(fa) * 0.62), Vector3(0.3, 0.22, 0.3), lip, false)
	world._box(fire_pit + Vector3(0.0, 0.05, 0.0), Vector3(0.8, 0.10, 0.8), thatch_dark, false)
	world._cyl(fire_pit + Vector3(1.5, 0.28, 0.4), 0.28, 0.56, mud_dark, true)
	world._cyl(fire_pit + Vector3(1.9, 0.20, -0.5), 0.22, 0.40, mud_dark, true)
	for k in 5:
		world._box(VIL + Vector3(-9.0 + float(k) * 0.22, 0.12 + float(k % 2) * 0.20, 14.0),
			Vector3(0.5, 0.16, 0.16), wood, false, null, 0.1)
	# a low reed fence along one side of the village green
	for k in 9:
		world._box(VIL + Vector3(-8.0 + float(k) * 1.3, 0.58, 6.5), Vector3(0.16, 1.16, 0.16), wood, false)
	world._box(VIL + Vector3(-2.8, 1.02, 6.5), Vector3(11.0, 0.13, 0.13), wood, false)

	# --- a boat pulled half out of the channel
	_boat(VIL + Vector3(6.0, 0.0, -6.0), PI * 0.18, wood)

	# --- the levy: the cart, the sacks taken off the granary, and the soldiers
	_levy(CART, wood, grain)

	# --- the way in: a causeway from the south bank, so the village can be walked to
	world._box(Vector3(VIL.x, -0.4, VIL.z - 50.0), Vector3(7.0, 0.8, 46.0), earth)
	world._box(Vector3(VIL.x, 0.22, VIL.z - 27.4), Vector3(7.0, 0.30, 1.2), lip)
	# --- the way marker, a low ring on the causeway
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
	mm.position.y = 0.12
	marker.add_child(mm)
	marker.position = Vector3(VIL.x, 0.06, VIL.z - 22.0)
	marker.visible = false
	world.level.add_child(marker)

	# --- the people: two soldiers at the cart, four villagers standing back from it
	soldiers.append(_figure(CART + Vector3(-1.6, 0.0, 2.2), Color(0.34, 0.28, 0.18), 0.78, 0.94, 168.0, "Levy_Soldier_A"))
	soldiers.append(_figure(CART + Vector3(1.9, 0.0, 1.9), Color(0.52, 0.33, 0.18), 0.76, 0.92, 205.0, "Levy_Soldier_B"))
	_spear(CART + Vector3(-1.6, 0.0, 2.2), 168.0, wood)
	_spear(CART + Vector3(1.9, 0.0, 1.9), 205.0, wood)
	villagers.append(_figure(VIL + Vector3(-3.4, 0.0, 9.6), Color(0.94, 0.90, 0.80), 0.82, 1.02, 8.0, "Villager_A"))
	villagers.append(_figure(VIL + Vector3(-1.2, 0.0, 10.4), Color(0.72, 0.52, 0.34), 0.86, 1.06, -12.0, "Villager_B"))
	villagers.append(_figure(VIL + Vector3(2.0, 0.0, 9.2), Color(0.52, 0.44, 0.60), 0.78, 0.96, 22.0, "Villager_C"))
	villagers.append(_figure(VIL + Vector3(4.2, 0.0, 11.0), Color(0.88, 0.84, 0.74), 0.80, 1.00, -4.0, "Villager_D"))

	# the village is far enough from the court and the harbour that it is never in their
	# frames, so its boxes are left unmerged for now; measure before batching it.

func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, dd: Vector3, col: Color,
		uv_a: Vector2, uv_b: Vector2, uv_c: Vector2, uv_d: Vector2, nrm: Vector3) -> void:
	st.set_color(col); st.set_normal(nrm); st.set_uv(uv_a); st.add_vertex(a)
	st.set_color(col); st.set_normal(nrm); st.set_uv(uv_b); st.add_vertex(b)
	st.set_color(col); st.set_normal(nrm); st.set_uv(uv_c); st.add_vertex(c)
	st.set_color(col); st.set_normal(nrm); st.set_uv(uv_a); st.add_vertex(a)
	st.set_color(col); st.set_normal(nrm); st.set_uv(uv_c); st.add_vertex(c)
	st.set_color(col); st.set_normal(nrm); st.set_uv(uv_d); st.add_vertex(dd)

func _roof(parent: Node3D, w: float, d: float, wall_h: float, rise: float, straw: Material, dark: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half: float = w * 0.5 + 0.40
	var ridge_y: float = wall_h + rise
	var eave_y: float = wall_h + 0.06
	var eave_z: float = d * 0.5 + 0.60
	var N := 5                     # courses down each slope: four or five is a hut, nine reads as slats
	# real thatch has courses of noticeably different depths, the bottom one thickest, so the
	# breakpoints are cumulative random widths rather than even ninths
	var cuts: Array = [0.0]
	var acc: float = 0.0
	var ws: Array = []
	for i in N:
		ws.append(randf_range(0.75, 1.45) * (1.0 + 0.55 * float(i) / float(N)))
	for wv in ws:
		acc += float(wv)
	var run: float = 0.0
	for i in N:
		run += float(ws[i]) / acc
		cuts.append(minf(run, 1.0))
	var lip_h := 0.042             # how far each course's butt end stands proud
	var ridge_bulge := 0.19        # the apex bundle: the surface thickens into the ridge
	var lip_w := 0.030             # how wide that proud band is, as a fraction of the slope
	var M := 18                    # columns across the roof
	var cols: Array = []
	for j in M + 1:
		var fx: float = -half + float(j) * (half * 2.0) / float(M)
		if j > 0 and j < M:
			fx += randf_range(-0.025, 0.025)
		cols.append(fx)
	# the eave's raggedness, per column: how far the last course hangs past the eave line and how
	# deep its edge falls. It lives in the mesh, so the silhouette is ragged instead of a fringe
	# hung under a straight edge.
	var ov: Array = []
	var drop: Array = []
	for j in M + 1:
		ov.append(randf_range(0.06, 0.20))
		drop.append(randf_range(0.06, 0.13))
	for s2 in [-1.0, 1.0]:
		var ridge := Vector3(0.0, ridge_y, 0.0)
		var eave := Vector3(0.0, eave_y, float(s2) * eave_z)
		var dvec := eave - ridge
		var dn := dvec.normalized()
		var nrm := dn.cross(Vector3.RIGHT) if s2 > 0.0 else Vector3.RIGHT.cross(dn)
		nrm = nrm.normalized()
		var at := func(t: float, proud: float, x: float) -> Vector3:
			var bulge: float = ridge_bulge * clampf(1.0 - t / 0.16, 0.0, 1.0)
			return ridge + dvec * t + nrm * (proud + bulge) + Vector3(x, 0.0, 0.0)
		var uvof := func(x: float, t: float) -> Vector2:
			return Vector2(x * 1.70 + 0.5, t * 2.30)
		# the ridge bulge: the surface thickens toward the apex and thins down the slope, so the
		# ridge is the top of this surface rather than a roll laid on it
		for i in N:
			var t_a: float = float(cuts[i])
			var t_b: float = float(cuts[i + 1])
			var last: bool = i == N - 1
			# the breakpoints of this course, down the slope: flat, then the proud butt end, then
			# the drop back to the next course's surface
			var bp: Array = []
			bp.append([t_a, 0.0])
			var lw: float = lip_w * randf_range(0.75, 1.30)
			bp.append([t_b - lw - 0.014, 0.0])
			bp.append([t_b - lw, lip_h])
			bp.append([t_b, lip_h])
			for j in M:
				var x0: float = float(cols[j])
				var x1: float = float(cols[j + 1])
				for k in bp.size() - 1:
					var t0: float = float(bp[k][0])
					var p0: float = float(bp[k][1])
					var t1: float = float(bp[k + 1][0])
					var p1: float = float(bp[k + 1][1])
					# the strip of straw itself is the only bright surface on the roof. Anything
					# vertical under a lip faces down into the roof's own shadow, so it is the
					# darkest thing up there, not the lightest.
					var tint: float = 1.0 + 0.05 * sin(float(i) * 2.1)
					var col := Color(tint, tint, tint)
					var qn: Vector3 = nrm
					if p0 > p1 + 0.001 or (absf(t0 - t1) < 0.0001 and p1 > p0):
						col = Color(0.98, 0.96, 0.93)
						qn = (-nrm * 0.16 + Vector3.UP * 0.84).normalized()
					_quad(st, at.call(t0, p0, x0), at.call(t0, p0, x1), at.call(t1, p1, x1), at.call(t1, p1, x0),
						col, uvof.call(x0, t0), uvof.call(x1, t0), uvof.call(x1, t1), uvof.call(x0, t1), qn)
				# the drop face at this course's lower edge, and at the eave the ragged edge
				var t_e: float = t_b
				var p_e: float = lip_h + 0.085 * clampf(1.0 - t_e / 0.10, 0.0, 1.0)
				if last:
					var t_o: float = 1.0 + float(ov[j]) / eave_z
					var p_o: float = p_e + 0.02
					_quad(st, at.call(t_e, p_e, x0), at.call(t_e, p_e, x1), at.call(t_o, p_o, x1), at.call(t_o, p_o, x0),
						Color(0.74, 0.71, 0.65), uvof.call(x0, t_e), uvof.call(x1, t_e), uvof.call(x1, t_o), uvof.call(x0, t_o), nrm)
					# the ragged underside of the eave: how deep it falls varies column to column
					var dd: float = float(drop[j])
					var pb: Vector3 = at.call(t_o, p_o, x0) - nrm * dd
					var pb1: Vector3 = at.call(t_o, p_o, x1) - nrm * dd
					_quad(st, at.call(t_o, p_o, x0), at.call(t_o, p_o, x1), pb1, pb,
						Color(0.74, 0.71, 0.65), uvof.call(x0, t_o), uvof.call(x1, t_o), uvof.call(x1, t_o + 0.05), uvof.call(x0, t_o + 0.05), -nrm)
				else:
					var p_b: float = 0.0
					_quad(st, at.call(t_e, p_e, x0), at.call(t_e, p_e, x1), at.call(t_e, p_b, x1), at.call(t_e, p_b, x0),
						Color(0.72, 0.70, 0.66), uvof.call(x0, t_e), uvof.call(x1, t_e), uvof.call(x1, t_e), uvof.call(x0, t_e), -nrm)
		# the gable end: the roof's own end face closes over the triangle so nothing shows through
		for ex in [0, M]:
			var xg: float = float(cols[ex])
			var tprev: float = 0.0
			for kk in 8:
				var tnext: float = float(kk + 1) / 8.0
				var top0: Vector3 = at.call(tprev, 0.09, xg)
				var top1: Vector3 = at.call(tnext, 0.09, xg)
				var bot0 := Vector3(xg, wall_h + 0.02, top0.z)
				var bot1 := Vector3(xg, wall_h + 0.02, top1.z)
				_quad(st, top0, top1, bot1, bot0, Color(0.66, 0.63, 0.57),
					Vector2(tprev, 0.0), Vector2(tnext, 0.0), Vector2(tnext, 1.0), Vector2(tprev, 1.0),
					Vector3(float(ex) * 2.0 / float(M) - 1.0, 0.0, 0.0).normalized())
				tprev = tnext
	# the ridge bundle: a shallow cap across the apex, part of the same surface
	var capz := [-0.28, -0.20, -0.11, -0.04, 0.04, 0.11, 0.20, 0.28]
	var caph := [-0.05, 0.02, 0.075, 0.10, 0.10, 0.075, 0.02, -0.05]
	for j in M:
		var x0: float = float(cols[j])
		var x1: float = float(cols[j + 1])
		for k in capz.size() - 1:
			var y0: float = ridge_y + float(caph[k])
			var y1: float = ridge_y + float(caph[k + 1])
			var z0: float = float(capz[k])
			var z1: float = float(capz[k + 1])
			var col := Color(1.0, 0.98, 0.94) if absf(z0 + z1) < 0.13 else Color(0.86, 0.82, 0.74)
			var cn := Vector3(0.0, 1.0, -float(z0) * 2.2).normalized()
			_quad(st, Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z1), Vector3(x0, y1, z1),
				col, Vector2(x0 * 0.85 + 0.5, float(k) * 0.18), Vector2(x1 * 0.85 + 0.5, float(k) * 0.18),
				Vector2(x1 * 0.85 + 0.5, float(k + 1) * 0.18), Vector2(x0 * 0.85 + 0.5, float(k + 1) * 0.18), cn)
	st.index()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var m := straw.duplicate() as StandardMaterial3D
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.uv1_scale = Vector3(1.0, 1.0, 1.0)
	m.uv1_triplanar = false
	mi.material_override = m
	parent.add_child(mi)
	# the underside of the roof, seen from below at the eave: a dark plane a little under the mesh
	world._box(Vector3(0.0, wall_h + rise * 0.5 - 0.16, 0.0), Vector3(w + 0.80, 0.10, d * 0.86), dark, false, parent)

func _hut(p: Vector3, w: float, d: float, yaw: float, wall_mat: Material,
		thatch: Material, thatch_dark: Material, thatch_pale: Material, thatch_lit: Material, thatch_top: Material, thatch_ridge: Material, wood: Material) -> void:
	var h := Node3D.new()
	h.position = Vector3(p.x, world._ground_y(p.x, p.z), p.z)
	h.rotation_degrees = Vector3(0, yaw, 0)
	world.level.add_child(h)
	# the compass draws the world's map_rects, so the hut goes on the map too or the village
	# ring comes up empty
	if world.map_rects != null:
		world.map_rects.append(Rect2(p.x - w * 0.5, p.z - d * 0.5, w, d))
	var wall_h := 1.9
	var t := 0.28
	# three solid walls, and the fourth split either side of a doorway
	world._box(Vector3(0.0, wall_h * 0.5, -d * 0.5), Vector3(w, wall_h, t), wall_mat, true, h)
	world._box(Vector3(-w * 0.5, wall_h * 0.5, 0.0), Vector3(t, wall_h, d), wall_mat, true, h)
	world._box(Vector3(w * 0.5, wall_h * 0.5, 0.0), Vector3(t, wall_h, d), wall_mat, true, h)
	var door := 1.0
	var seg := (w - door) * 0.5
	world._box(Vector3(-(door * 0.5 + seg * 0.5), wall_h * 0.5, d * 0.5), Vector3(seg, wall_h, t), wall_mat, true, h)
	world._box(Vector3(door * 0.5 + seg * 0.5, wall_h * 0.5, d * 0.5), Vector3(seg, wall_h, t), wall_mat, true, h)
	world._box(Vector3(0.0, wall_h - 0.28, d * 0.5), Vector3(door, 0.56, t), wall_mat, true, h)
	# the doorway itself: a dark interior so it reads as a way in, not a painted square
	var planks := _mat(Color(0.86, 0.84, 0.80), _plank_tex(), 1.0, 0.95, false)
	world._box(Vector3(0.0, 0.85, d * 0.5 - 0.34), Vector3(door, 1.7, 0.06), planks, false, h)
	# the reveal: two returns set back into the wall, so the opening has depth
	for sj2 in [-1.0, 1.0]:
		world._box(Vector3(float(sj2) * door * 0.5, 0.85, d * 0.5 - 0.17), Vector3(0.06, 1.7, 0.36), thatch_dark, false, h)
	world._box(Vector3(0.0, 1.66, d * 0.5 - 0.17), Vector3(door, 0.10, 0.36), thatch_dark, false, h)
	# and a frame around it: two jambs and a lintel in timber, or the opening reads as a hole
	for sj in [-1.0, 1.0]:
		world._box(Vector3(float(sj) * (door * 0.5 + 0.07), 0.88, d * 0.5 + 0.02), Vector3(0.14, 1.78, 0.18), wood, true, h)
	world._box(Vector3(0.0, 1.80, d * 0.5 + 0.02), Vector3(door + 0.42, 0.16, 0.20), wood, true, h)
	# The roof is ONE surface, not a slab with boards and a ridge roll laid on it. At this
	# camera the roof is about 40 pixels per metre, so anything built as a separate object reads
	# as a separate object: the courses never stepped, the ridge read as a pipe and the fringe
	# read as a row of blocks. So the courses are steps in the surface itself, the ridge is that
	# surface's own top, and the eave is the lowest course's edge, ragged because the mesh's own
	# bottom edge varies along its length.
	var rise := 1.55
	_roof(h, w, d, wall_h, rise, thatch_lit, thatch_dark)
	# the damp at the foot of the wall: the last thirty centimetres are darker and greener where
	# the ground holds water, and it is what stops a wall reading as a flat panel
	var damp: StandardMaterial3D = (wall_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
	damp.albedo_color = Color(0.72, 0.70, 0.64)
	for dj in [Vector3(0.0, 0.15, -d * 0.5), Vector3(-w * 0.5, 0.15, 0.0), Vector3(w * 0.5, 0.15, 0.0)]:
		var sz := Vector3(w + 0.02, 0.30, 0.02) if dj.z != 0.0 else Vector3(0.02, 0.30, d + 0.02)
		world._box(dj, sz, damp, false, h)
	# a bench and a jar by the door, so the hut has a life
	world._box(Vector3(-w * 0.30, 0.22, d * 0.5 + 0.7), Vector3(1.1, 0.42, 0.5), wood, true, h)
	world._cyl(Vector3(w * 0.32, 0.28, d * 0.5 + 0.6), 0.26, 0.56, thatch_dark, true, h)


# dry mudbrick plaster: a desaturated tan with soft uneven patching, generated here rather than
# tinted from the orange dirt map, which no tint could turn into plaster
func _plaster_tex() -> ImageTexture:
	# A plastered mudbrick wall at this distance is mostly one tone. What variation it has is
	# repairs and uneven rendering: a few large, slightly warmer patches with a soft but definite
	# edge, ten to fifteen points off the base, and a couple of them overlapping. Even, cooler,
	# higher-contrast blotching reads as damp and mould, which is what this looked like.
	var S := 512
	var img := Image.create(S, S, false, Image.FORMAT_RGB8)
	for y in S:
		for x in S:
			# periodic in both axes, so the tile has no seam where it repeats across the wall
			var m := 0.010 * sin(TAU * float(x) / float(S) * 2.0 + TAU * float(y) / float(S))
			m += 0.008 * sin(TAU * float(x) / float(S) * 3.0 - TAU * float(y) / float(S) * 2.0)
			var v := 0.72 + m + randf_range(-0.006, 0.006)
			img.set_pixel(x, y, Color(v, v * 0.930, v * 0.815))
	# The patches are irregular and clustered, not round and evenly spread: a radial falloff on
	# evenly spaced centres is exactly what a field of soft circular blobs looks like. Each patch
	# is three overlapping lobes, patches cluster around a few centres, and the sizes vary.
	var centres: Array = []
	for c in 5:
		centres.append([randf() * float(S), randf() * float(S)])
	for i in 13:
		var ce: Array = centres[i % centres.size()]
		var cx: float = float(ce[0]) + randf_range(-110.0, 110.0)
		var cy: float = float(ce[1]) + randf_range(-110.0, 110.0)
		var rr := randf_range(38.0, 120.0)
		var tone := randf_range(-0.017, 0.013)
		var lobes: Array = []
		for l in 3:
			lobes.append([cx + randf_range(-0.55, 0.55) * rr, cy + randf_range(-0.55, 0.55) * rr,
				rr * randf_range(0.55, 1.0)])
		for lo in lobes:
			var lx: float = float(lo[0])
			var ly: float = float(lo[1])
			var lr: float = float(lo[2])
			var x0 := int(lx - lr - 1.0)
			var x1 := int(lx + lr + 1.0)
			var y0 := int(ly - lr - 1.0)
			var y1 := int(ly + lr + 1.0)
			for yy in range(y0, y1):
				for xx in range(x0, x1):
					var dx := float(xx) - lx
					var dy := float(yy) - ly
					var d := sqrt(dx * dx + dy * dy)
					if d > lr:
						continue
					var f: float = clampf((1.0 - d / lr) * 3.4, 0.0, 1.0)
					var px3 := posmod(xx, S)
					var py3 := posmod(yy, S)
					var c := img.get_pixel(px3, py3)
					var v2: float = clamp(c.r + tone * f, 0.0, 1.0)
					img.set_pixel(px3, py3, Color(v2, v2 * 0.930, v2 * 0.815))
	return ImageTexture.create_from_image(img)

func _ripple_tex() -> ImageTexture:
	# a low, wide ripple: two crossing wave sets, shallow enough that it reads as wind on water
	# rather than as waves
	var S := 256
	var hgt := PackedFloat32Array()
	hgt.resize(S * S)
	for y in S:
		for x in S:
			var fx := TAU * float(x) / float(S)
			var fy := TAU * float(y) / float(S)
			var h := 0.55 * sin(fx * 3.0 + fy * 1.0) + 0.30 * sin(fx * 5.0 - fy * 2.0) + 0.15 * sin(fx * 9.0 + fy * 7.0)
			hgt[y * S + x] = h
	var img := Image.create(S, S, false, Image.FORMAT_RGB8)
	for y in S:
		for x in S:
			var hx := hgt[y * S + posmod(x + 1, S)] - hgt[y * S + posmod(x - 1, S)]
			var hy := hgt[posmod(y + 1, S) * S + x] - hgt[posmod(y - 1, S) * S + x]
			var n := Vector3(-hx * 1.6, -hy * 1.6, 1.0).normalized()
			img.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5))
	return ImageTexture.create_from_image(img)

func _plank_tex() -> ImageTexture:
	# plain vertical planks for the door: mid-tone, a seam between planks, no speckle
	var S := 256
	var img := Image.create(S, S, false, Image.FORMAT_RGB8)
	var planks := 6
	for y in S:
		for x in S:
			var pi := int(float(x) / float(S) * float(planks))
			var tone := 0.42 + 0.035 * float(pi % 3)
			var fx := float(x) - float(pi) * float(S) / float(planks)
			if fx < 4.0:
				tone -= 0.13
			tone += randf_range(-0.010, 0.010)
			img.set_pixel(x, y, Color(tone, tone * 0.84, tone * 0.68))
	return ImageTexture.create_from_image(img)

func _thatch_tex() -> ImageTexture:
	# At this camera the roof is about 40 pixels per metre, so one centimetre of straw is four
	# tenths of a pixel and a single straw cannot exist in the image at all. What does read at
	# that scale is the aggregate: bunches of straw 5 to 15 cm across, the shadow between them,
	# and the tonal variation from one bunch to the next. So the tile is a field of overlapping
	# clumps, not a field of strands.
	var S := 512
	var img := Image.create(S, S, false, Image.FORMAT_RGB8)
	for y in S:
		for x in S:
			var m := 0.035 * sin(float(x) * 0.012 + float(y) * 0.008) + 0.020 * sin(float(x) * 0.027 - float(y) * 0.019)
			var v := 0.80 + m + randf_range(-0.018, 0.018)
			img.set_pixel(x, y, Color(v, v * 0.985, v * 0.93))
	# the clumps: overlapping rounded bunches, each a shade lighter or darker than its neighbours,
	# with a soft dark line where one bunch lies over the one below it
	for i in 620:
		var cx := randf() * float(S)
		var cy := randf() * float(S)
		# elongated down the slope (the tile's y axis): a clump spans from one course's lip down
		# past the next, which is what makes the lips read as straw catching on the course below
		var rx := randf_range(4.0, 9.0)
		var ry := randf_range(9.0, 22.0)
		var tone := randf_range(-0.135, 0.115)
		var x0 := int(cx - rx - 2.0)
		var x1 := int(cx + rx + 2.0)
		var y0 := int(cy - ry - 2.0)
		var y1 := int(cy + ry + 2.0)
		for yy in range(y0, y1):
			for xx in range(x0, x1):
				var dx := (float(xx) - cx) / rx
				var dy := (float(yy) - cy) / ry
				var d2 := dx * dx + dy * dy
				if d2 > 1.0:
					continue
				var px2 := posmod(xx, S)
				var py2 := posmod(yy, S)
				var c := img.get_pixel(px2, py2)
				var add := tone
				# the shadow under the bunch's own lower edge
				if dy > 0.35:
					add -= 0.16 * (1.0 - d2)
				var v2: float = clamp(c.r + add, 0.0, 1.0)
				img.set_pixel(px2, py2, Color(v2, v2 * 0.985, v2 * 0.93))
	# fibrous, not speckled: short soft lines running down the slope, not scattered dots. Dots
	# read as grit on sandpaper, which is what the strips looked like.
	for i in 7000:
		var sx := randf() * float(S)
		var sy := randf() * float(S)
		var ln := randf_range(5.0, 16.0)
		var br := randf_range(-0.030, 0.030)
		var xc := posmod(int(sx), S)
		for k in int(ln):
			var yy := posmod(int(sy + float(k)), S)
			var c2 := img.get_pixel(xc, yy)
			var v3: float = clamp(c2.r + br * (1.0 - float(k) / ln), 0.0, 1.0)
			img.set_pixel(xc, yy, Color(v3, v3 * 0.985, v3 * 0.93))
	return ImageTexture.create_from_image(img)

func _thatch_normal() -> ImageTexture:
	# each course of straw drops away at its lower edge, so the light catches a lip there. Without
	# a normal map the roof is a flat plane with painted lines on it and never reads as layers.
	var S := 256
	var hgt := PackedFloat32Array()
	hgt.resize(S * S)
	for y in S:
		var cy := float(y % 73) / 73.0
		var drop := 1.0 - cy
		for x in S:
			# a smooth wobble, not per-pixel noise: random height reads as leopard spots under
			# the sun, while a low-frequency wave reads as straw laid slightly unevenly
			var wob := 0.10 * sin(float(x) * 0.11 + float(y) * 0.05) + 0.06 * sin(float(x) * 0.31 - float(y) * 0.02)
			hgt[y * S + x] = drop * 0.85 + wob * 0.15
	var img := Image.create(S, S, false, Image.FORMAT_RGB8)
	for y in S:
		for x in S:
			var hx := hgt[y * S + ((x + 1) % S)] - hgt[y * S + ((x - 1 + S) % S)]
			var hy := hgt[((y + 1) % S) * S + x] - hgt[((y - 1 + S) % S) * S + x]
			var n := Vector3(-hx * 2.4, -hy * 2.4, 1.0).normalized()
			img.set_pixel(x, y, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5))
	return ImageTexture.create_from_image(img)

func _reeds(base: Vector3, a: Material, b: Material, sc: float) -> void:
	for i in 18:
		var off := Vector3(randf_range(-1.4, 1.4), 0.0, randf_range(-1.4, 1.4)) * sc
		var h := randf_range(1.0, 1.9) * sc + 0.5
		var m: Material = a if randf() > 0.4 else b
		world._box(base + off + Vector3(0.0, h * 0.5, 0.0), Vector3(0.05, h, 0.05), m, false, null,
			randf_range(-0.22, 0.22))

func _rack(p: Vector3, yaw: float, wood: Material, reed_m: Material, straw_m: Material) -> void:
	var g := Node3D.new()
	g.position = Vector3(p.x, world._ground_y(p.x, p.z), p.z)
	g.rotation_degrees = Vector3(0, rad_to_deg(yaw), 0)
	world.level.add_child(g)
	for s in [-1.0, 1.0]:
		world._box(Vector3(float(s) * 1.4, 0.85, 0.0), Vector3(0.17, 1.7, 0.17), wood, true, g)
	world._box(Vector3(0.0, 1.66, 0.0), Vector3(3.1, 0.14, 0.14), wood, true, g)
	# bundles of reed hung over the bar to dry: each one is a sheaf, not a single stick, so it
	# gets a wide body with a second thinner sheaf tucked behind it
	var sx := -1.30
	for i in 7:
		var bw := randf_range(0.20, 0.34)
		var bh := randf_range(0.72, 0.98)
		var lean := randf_range(-0.16, 0.16)
		var body: MeshInstance3D = world._cyl(Vector3(sx, 1.66 - bh * 0.5, randf_range(-0.03, 0.03)),
			bw * 0.5, bh, straw_m, false, g)
		body.scale = Vector3(1.0, 1.0, randf_range(0.30, 0.45))
		body.rotation_degrees = Vector3(0.0, 0.0, rad_to_deg(lean))
		# the thinner sheaf tucked behind, half hidden, so each bundle has depth
		var back: MeshInstance3D = world._box(Vector3(sx + randf_range(-0.04, 0.06), 1.60 - bh * 0.42, randf_range(0.05, 0.10)),
			Vector3(bw * randf_range(0.35, 0.55), bh * randf_range(0.80, 0.92), 0.05), reed_m, false, g)
		back.rotation_degrees = Vector3(0.0, 0.0, rad_to_deg(lean + randf_range(-0.10, 0.10)))
		sx += bw + randf_range(0.04, 0.14)

func _granary(p: Vector3, wood: Material, mud: Material, thatch: Material, thatch_dark: Material) -> void:
	var g := Node3D.new()
	g.position = Vector3(p.x, world._ground_y(p.x, p.z), p.z)
	world.level.add_child(g)
	# a platform on four posts, then the round bin, then the cap
	world._box(Vector3(0.0, 0.62, 0.0), Vector3(3.0, 0.16, 3.0), wood, true, g)
	for dx in [-1.25, 1.25]:
		for dz in [-1.25, 1.25]:
			world._box(Vector3(dx, 0.31, dz), Vector3(0.18, 0.62, 0.18), wood, true, g)
	world._cyl(Vector3(0.0, 1.42, 0.0), 1.25, 1.45, mud, true, g)
	# banding: two darker rings and a shadow line under the platform, so the drum is not one
	# pale cylinder pulling the eye off the village
	for by in [0.95, 1.62]:
		world._cyl(Vector3(0.0, by, 0.0), 1.27, 0.10, thatch_dark, true, g)
	_cone(Vector3(0.0, 2.55, 0.0), 1.55, 0.85, thatch, g)
	_cone(Vector3(0.0, 2.98, 0.0), 0.45, 0.30, thatch_dark, g)

func _cone(pos: Vector3, r: float, h: float, mat: Material, parent: Node3D) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.06
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 16
	m.mesh = cm
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
	return m

func _boat(p: Vector3, yaw: float, wood: Material) -> void:
	var g := Node3D.new()
	g.position = Vector3(p.x, world._ground_y(p.x, p.z), p.z)
	g.rotation_degrees = Vector3(0, rad_to_deg(yaw), 0)
	world.level.add_child(g)
	world._box(Vector3(0.0, 0.22, 0.0), Vector3(5.2, 0.16, 1.5), wood, true, g)
	for s in [-1.0, 1.0]:
		var side: MeshInstance3D = world._box(Vector3(0.0, 0.42, float(s) * 0.72), Vector3(5.2, 0.5, 0.10), wood, true, g)
		side.rotation_degrees = Vector3(0.0, 0.0, 0.0)
	# raised prow and stern
	world._box(Vector3(2.5, 0.55, 0.0), Vector3(0.6, 0.5, 0.9), wood, true, g)
	world._box(Vector3(-2.5, 0.52, 0.0), Vector3(0.5, 0.44, 0.8), wood, true, g)
	# a paddle across the hull
	world._box(Vector3(0.6, 0.40, 0.0), Vector3(2.4, 0.08, 0.14), wood, false, g, 0.4)

func _levy(p: Vector3, wood: Material, grain: Material) -> void:
	if world.map_rects != null:
		world.map_rects.append(Rect2(p.x - 1.6, p.z - 1.2, 3.2, 2.4))
	cart_node = Node3D.new()
	cart_node.position = Vector3(p.x, world._ground_y(p.x, p.z), p.z)
	cart_node.rotation_degrees = Vector3(0, 12.0, 0)
	world.level.add_child(cart_node)
	var g := cart_node
	world._box(Vector3(0.0, 0.62, 0.0), Vector3(2.6, 0.22, 1.5), wood, true, g)
	for s in [-1.0, 1.0]:
		world._box(Vector3(0.0, 0.95, float(s) * 0.72), Vector3(2.6, 0.5, 0.10), wood, true, g)
	world._box(Vector3(-1.30, 0.95, 0.0), Vector3(0.10, 0.5, 1.5), wood, true, g)
	# wheels: two cylinders lying on their side
	for s in [-1.0, 1.0]:
		var wheel: MeshInstance3D = world._cyl(Vector3(0.0, 0.44, float(s) * 0.86), 0.44, 0.12, wood, true, g)
		wheel.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	# the shafts, resting on the ground in front
	for s in [-0.42, 0.42]:
		var shaft: MeshInstance3D = world._box(Vector3(1.85, 0.40, float(s)), Vector3(1.5, 0.10, 0.10), wood, false, g)
		shaft.rotation_degrees = Vector3(0.0, 0.0, -12.0)
	# grain in the bed, and sacks beside it
	world._box(Vector3(0.0, 1.02, 0.0), Vector3(2.3, 0.30, 1.25), grain, false, g)
	for i in 3:
		var sx := -0.6 + float(i) * 0.66
		# sacks, not cubes: a squat cylinder with a tied neck reads as a full sack
		var sack: MeshInstance3D = world._cyl(Vector3(sx, 0.26, 1.30), 0.26, 0.50, grain, true, g)
		sack.scale = Vector3(1.0, 1.0, 0.85)
		world._cyl(Vector3(sx, 0.55, 1.30), 0.09, 0.16, grain, false, g)
	world._box(Vector3(-1.4, 0.16, -1.7), Vector3(0.9, 0.32, 0.9), grain, false, g)

# --- people ----------------------------------------------------------------
func _figure(pos: Vector3, col: Color, hem: float, klen: float, yaw: float, nm: String) -> Node3D:
	var f := Node3D.new()
	f.name = nm
	f.set_script(load("res://scripts/body_npc.gd"))
	f.kilt_tint = col
	f.hem = hem
	f.kilt_len = klen
	f.rotation_degrees = Vector3(0, yaw, 0)
	world.level.add_child(f)
	f.position = Vector3(pos.x, world._ground_y(pos.x, pos.z), pos.z)
	figures.append(f)
	return f

func _spear(at: Vector3, yaw: float, wood: Material) -> void:
	var s := MeshInstance3D.new()
	var m := CylinderMesh.new()
	m.top_radius = 0.035
	m.bottom_radius = 0.035
	m.height = 2.1
	s.mesh = m
	s.material_override = wood
	s.position = Vector3(at.x + 0.34, world._ground_y(at.x, at.z) + 1.05, at.z)
	s.rotation_degrees = Vector3(0, 0, 8)
	world.level.add_child(s)

# --- capture ---------------------------------------------------------------
func _shot_driver() -> void:
	hud = world.hud
	player = world.player
	if hud != null:
		hud.cinematic = true
		hud.fade = 0.0
		hud.objective = ""
		hud.clear_line()
		hud.root.queue_redraw()
	player.visible = false
	var hud_name := ""
	if hud != null:
		hud_name = hud.name
	for c in get_tree().root.get_children():
		if c is CanvasLayer and c.name != hud_name and c.name != "HUD":
			c.visible = false
	cam = Camera3D.new()
	cam.near = 0.05
	cam.far = 4000.0
	world.add_child(cam)
	cam.current = true
	_cam(VIL + Vector3(-4.0, 1.75, 27.0), VIL + Vector3(-13.0, 1.30, 1.0), 55.0)
	await _wait(2.5)
	await _shot("village")
	_cam(CART + Vector3(5.6, 2.3, 6.2), CART + Vector3(0.0, 0.9, 0.0), 48.0)
	await _wait(1.6)
	await _shot("levy")
	_cam(VIL + Vector3(-15.0, 2.2, 3.0), VIL + Vector3(-20.0, 1.5, 12.0), 50.0)
	await _wait(1.6)
	await _shot("huts")
	# close range, standing height: how the village reads when the player walks into it
	_cam(VIL + Vector3(-10.0, 1.62, -3.0), VIL + Vector3(-18.0, 1.35, -14.0), 58.0)
	await _wait(1.4)
	await _shot("close_a")
	_cam(VIL + Vector3(-8.0, 1.60, 13.0), VIL + Vector3(-14.0, 1.5, 21.0), 58.0)
	await _wait(1.4)
	await _shot("close_b")
	# the sky, to judge the sun disc against the same frame with it switched off (SUN=0)
	_cam(VIL + Vector3(-2.0, 1.65, 16.0), VIL + Vector3(9.0, 11.0, -14.0), 62.0)
	await _wait(1.4)
	await _shot("sun")
	get_tree().quit()

func _cam(pos: Vector3, look: Vector3, fov: float) -> void:
	cam.fov = fov
	cam.position = pos
	cam.look_at(look, Vector3.UP)

func _wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout

func _shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/ch5_%s.png" % n)
	print("CH5SHOT ", n)
