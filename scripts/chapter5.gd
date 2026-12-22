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

func _process(_d: float) -> void:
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
	var earth := _mat(Color(1.00, 0.96, 0.88), world.m_sand.albedo_texture if world.m_sand != null else null, 0.08)
	var plaster := _plaster_tex()
	var mud_light := _mat(Color(1.00, 0.99, 0.96), plaster, 1.15)
	var mud_dark := _mat(Color(0.86, 0.85, 0.82), plaster, 1.15)
	# a thatch texture made here rather than loaded: straw streaks, so the roofs are not
	# flat brown plates under the sun
	var tt := _thatch_tex()
	var thatch := _mat(Color(0.62, 0.55, 0.41), tt, 1.7, 0.95, false)
	var thatch_pale := _mat(Color(0.74, 0.68, 0.52), tt, 2.2, 0.95, false)
	var thatch_lit := _mat(Color(0.86, 0.84, 0.78), tt, 1.7, 0.95, false)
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
	wmat.albedo_color = Color(0.16, 0.20, 0.15)

	# --- one island of wet earth, with the marsh water and its reed beds around it, so
	# nothing in the village stands in water
	world._box(Vector3(VIL.x, -0.4, VIL.z), Vector3(56.0, 0.8, 56.0), earth)
	# the marsh runs out to the horizon instead of stopping in a hard-edged band at 85 m.
	# a flat dark plane that ends in a straight line across the frame reads as a stripe, and the
	# fog cannot dissolve an edge that is only 85 m away.
	for dz in [-1.0, 1.0]:
		world._box(Vector3(VIL.x, 0.10, VIL.z + float(dz) * 422.5), Vector3(1600.0, 0.20, 795.0), wmat, false)
	for dx in [-1.0, 1.0]:
		world._box(Vector3(VIL.x + float(dx) * 422.5, 0.10, VIL.z), Vector3(795.0, 0.20, 80.0), wmat, false)
	# the shore lip, dark and wet, where the earth meets the water
	var lip := _mat(Color(0.24, 0.21, 0.13))
	for dz in [-1.0, 1.0]:
		world._box(Vector3(VIL.x, 0.22, VIL.z + float(dz) * 27.4), Vector3(56.0, 0.30, 1.2), lip)
	for dx in [-1.0, 1.0]:
		world._box(Vector3(VIL.x + float(dx) * 27.4, 0.22, VIL.z), Vector3(1.2, 0.30, 56.0), lip)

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
	world._box(Vector3(0.0, 0.85, d * 0.5 - 0.34), Vector3(door, 1.7, 0.06), thatch_dark, false, h)
	# the reveal: two returns set back into the wall, so the opening has depth
	for sj2 in [-1.0, 1.0]:
		world._box(Vector3(float(sj2) * door * 0.5, 0.85, d * 0.5 - 0.17), Vector3(0.06, 1.7, 0.36), thatch_dark, false, h)
	world._box(Vector3(0.0, 1.66, d * 0.5 - 0.17), Vector3(door, 0.10, 0.36), thatch_dark, false, h)
	# and a frame around it: two jambs and a lintel in timber, or the opening reads as a hole
	for sj in [-1.0, 1.0]:
		world._box(Vector3(float(sj) * (door * 0.5 + 0.07), 0.88, d * 0.5 + 0.02), Vector3(0.14, 1.78, 0.18), wood, true, h)
	world._box(Vector3(0.0, 1.80, d * 0.5 + 0.02), Vector3(door + 0.42, 0.16, 0.20), wood, true, h)
	# two slopes over a ridge, with the gable ends filled by a panel so no sky shows
	# through the triangle
	var rise := 1.55
	var pitch := deg_to_rad(44.0)
	# the eave line: where the underside of each slope meets the outside air
	var eave_y := wall_h + rise * 0.5 - sin(pitch) * (d * 0.80 * 0.5)
	for s2 in [-1.0, 1.0]:
		var slab: MeshInstance3D = world._box(Vector3(0.0, wall_h + rise * 0.5, float(s2) * (d * 0.5 + 0.42) * 0.5),
			Vector3(w + 0.9, 0.26, d * 0.80), thatch_dark, false, h)
		slab.rotation_degrees = Vector3(float(s2) * 44.0, 0.0, 0.0)
		# the courses, as real boards laid down the slope: each one overhangs the one below, so
		# the sun casts a shadow under every lip and the roof steps instead of being a flat plane.
		# One MultiMesh per slope keeps it at a single draw call.
		var L: float = d * 0.80
		var K := 10
		# Each band is a real offset, not a line on a plane: the band further up the slope lies
		# proud of the band below it and covers that band's top edge, so the sun catches each lip
		# and the step behind it falls into shadow. i counts from the ridge end of the slope, so
		# the proud amount grows as i falls toward the eave.
		var bm2 := BoxMesh.new()
		bm2.size = Vector3(w + 0.94, 0.050, L / float(K) * 1.30)
		var mm3 := MultiMesh.new()
		mm3.transform_format = MultiMesh.TRANSFORM_3D
		mm3.mesh = bm2
		mm3.instance_count = K
		var bm5 := BoxMesh.new()
		bm5.size = Vector3(w + 0.93, 0.055, L / float(K) * 0.20)
		var mm5 := MultiMesh.new()
		mm5.transform_format = MultiMesh.TRANSFORM_3D
		mm5.mesh = bm5
		mm5.instance_count = K
		for i in K:
			var zz := -L * 0.5 + (float(i) + 0.5) * (L / float(K))
			# 3 cm of real offset per band, plus the dark step under the lip. The courses are
			# 30 to 50 cm, so at 40 px per metre they are the strongest horizontal read on the
			# roof; CH5EXAG=1 multiplies the offset so it can be confirmed it exists at all.
			var proud := 0.012 + 0.026 * float(K - 1 - i)
			if OS.get_environment("CH5EXAG") == "1":
				proud *= 4.0
			var bs2 := Basis().rotated(Vector3(1, 0, 0), randf_range(-0.03, 0.03))
			bs2 = bs2.scaled(Vector3(randf_range(0.99, 1.01), 1.0, randf_range(0.97, 1.03)))
			mm3.set_instance_transform(i, Transform3D(bs2, Vector3(randf_range(-0.04, 0.04), proud, zz)))
			# the shadowed step under this band's lower edge
			mm5.set_instance_transform(i, Transform3D(Basis(), Vector3(0.0, proud + 0.026, zz + L / float(K) * 0.58)))
		var mmi3 := MultiMeshInstance3D.new()
		mmi3.multimesh = mm3
		mmi3.material_override = thatch_lit
		slab.add_child(mmi3)
		var mmi5 := MultiMeshInstance3D.new()
		mmi5.multimesh = mm5
		mmi5.material_override = thatch_dark
		slab.add_child(mmi5)
		# The eave is ragged over 10 to 20 cm, not over 2 cm: at 40 pixels per metre a 2.6 cm
		# strand is one pixel and merges into a solid band, which is why the fringe read as a
		# comb. So the eave is built from bunches 5 to 15 cm wide with ragged tips, and gaps of
		# a similar size between the bunches.
		var ez: float = float(s2) * ((d * 0.5 + 0.42) * 0.5 + cos(pitch) * (d * 0.80 * 0.5))
		var bm := BoxMesh.new()
		bm.size = Vector3(1.0, 1.0, 1.0)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = bm
		var slots: Array = []
		var bx := -(w + 0.9) * 0.5
		while bx < (w + 0.9) * 0.5:
			var bw := randf_range(0.045, 0.13)
			slots.append([bx + bw * 0.5, bw])
			bx += bw + randf_range(0.02, 0.13)
		mm.instance_count = slots.size() * 4
		var si := 0
		for sl in slots:
			var cx2: float = float(sl[0])
			var bw2: float = float(sl[1])
			var drop := randf_range(0.06, 0.20)
			for k in 4:
				# four overlapping wedges per bunch, each a slightly different length, so the
				# tip of the bunch is ragged and the bunch still reads as one mass
				var ww := bw2 * randf_range(0.55, 1.0)
				var ln := drop * randf_range(0.55, 1.0)
				var bs := Basis().scaled(Vector3(ww, ln, randf_range(0.9, 1.3)))
				bs = bs.rotated(Vector3(0, 0, 1), randf_range(-0.12, 0.12))
				var ox := cx2 + randf_range(-bw2 * 0.35, bw2 * 0.35)
				mm.set_instance_transform(si, Transform3D(bs, Vector3(ox, eave_y + 0.10 - ln * 0.5, ez + randf_range(-0.05, 0.05))))
				si += 1
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.material_override = thatch
		h.add_child(mmi)
		# the roof edge has thickness, so a middle-distance roof is not a paper slab ending in a
		# clean line: this sits above the fringe and in the same straw tone
		world._box(Vector3(0.0, eave_y + 0.14, ez), Vector3(w + 0.94, 0.12, 0.16), thatch, false, h)
	# the ridge is a bundle pressed into the peak: it sits down on the roof plane with no gap
	# under it, stops at the gable instead of running past it, and is made of the roof's own
	# straw, so it cannot be brighter than the roof it caps
	var rlen: float = w + 0.02
	var mound: MeshInstance3D = world._cyl(Vector3(0.0, wall_h + rise - 0.02, 0.0), 0.26, rlen, thatch, true, h)
	mound.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	for bd in [[0.23, -0.02, -0.06], [0.22, -0.03, 0.06], [0.20, 0.00, 0.00], [0.18, -0.02, -0.09]]:
		var roll: MeshInstance3D = world._cyl(Vector3(0.0, wall_h + rise - 0.02 + float(bd[1]), float(bd[2])),
			float(bd[0]), rlen + randf_range(-0.06, 0.02), thatch, true, h)
		roll.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	for e4 in [-1.0, 1.0]:
		world._box(Vector3(float(e4) * (w * 0.5 - 0.06), wall_h + rise - 0.14, 0.0),
			Vector3(0.22, 0.30, d * 0.30), thatch_lit, false, h)
	for s3 in [-1.0, 1.0]:
		var panel: MeshInstance3D = world._box(Vector3(float(s3) * (w * 0.5 - 0.06), wall_h + rise * 0.34, 0.0),
			Vector3(0.12, rise * 0.66, d * 0.58), wall_mat, false, h)
		panel.rotation_degrees = Vector3(0.0, 0.0, 0.0)
	# a bench and a jar by the door, so the hut has a life
	world._box(Vector3(-w * 0.30, 0.22, d * 0.5 + 0.7), Vector3(1.1, 0.42, 0.5), wood, true, h)
	world._cyl(Vector3(w * 0.32, 0.28, d * 0.5 + 0.6), 0.26, 0.56, thatch_dark, true, h)


# dry mudbrick plaster: a desaturated tan with soft uneven patching, generated here rather than
# tinted from the orange dirt map, which no tint could turn into plaster
func _plaster_tex() -> ImageTexture:
	# The same rule as the straw: a mudbrick wall at this distance is a field of weathered
	# patches 20 to 60 cm across with soft edges, not a fine speckle. A fine speckle averages to
	# flat grey, which is what the wall has been reading as.
	var S := 512
	var img := Image.create(S, S, false, Image.FORMAT_RGB8)
	for y in S:
		for x in S:
			var m := 0.020 * sin(float(x) * 0.010 + float(y) * 0.014) + 0.012 * sin(float(x) * 0.023 - float(y) * 0.009)
			var v := 0.72 + m + randf_range(-0.010, 0.010)
			img.set_pixel(x, y, Color(v, v * 0.950, v * 0.865))
	for i in 150:
		var cx := randf() * float(S)
		var cy := randf() * float(S)
		var rr := randf_range(12.0, 46.0)
		var tone := randf_range(-0.055, 0.045)
		var x0 := int(cx - rr - 2.0)
		var x1 := int(cx + rr + 2.0)
		var y0 := int(cy - rr - 2.0)
		var y1 := int(cy + rr + 2.0)
		for yy in range(y0, y1):
			for xx in range(x0, x1):
				var dx := float(xx) - cx
				var dy := float(yy) - cy
				var d := sqrt(dx * dx + dy * dy)
				if d > rr:
					continue
				var f := 1.0 - d / rr
				var px3 := posmod(xx, S)
				var py3 := posmod(yy, S)
				var c := img.get_pixel(px3, py3)
				var v2: float = clamp(c.r + tone * f * f, 0.0, 1.0)
				img.set_pixel(px3, py3, Color(v2, v2 * 0.950, v2 * 0.865))
	# a few dark pits and a few pale scuffs, so the patches are not the only structure
	for i in 900:
		var gx := randi() % S
		var gy := randi() % S
		var c2 := img.get_pixel(gx, gy)
		var v3: float = clamp(c2.r + randf_range(-0.030, 0.024), 0.0, 1.0)
		img.set_pixel(gx, gy, Color(v3, v3 * 0.950, v3 * 0.865))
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
		var rx := randf_range(5.0, 13.0)
		var ry := randf_range(4.0, 10.0)
		var tone := randf_range(-0.075, 0.070)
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
					add -= 0.10 * (1.0 - d2)
				var v2: float = clamp(c.r + add, 0.0, 1.0)
				img.set_pixel(px2, py2, Color(v2, v2 * 0.985, v2 * 0.93))
	# a little fine grain on top, only enough to keep the clumps from looking painted
	for i in 9000:
		var gx := randi() % S
		var gy := randi() % S
		var c2 := img.get_pixel(gx, gy)
		var v3: float = clamp(c2.r + randf_range(-0.022, 0.022), 0.0, 1.0)
		img.set_pixel(gx, gy, Color(v3, v3 * 0.985, v3 * 0.93))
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
