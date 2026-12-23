extends Node3D

const COURT := 22.0
const WALL_H := 7.0

var level: Node3D
var player: CharacterBody3D
var hud: CanvasLayer
var sun: DirectionalLight3D

var m_wall: StandardMaterial3D
var m_floor: StandardMaterial3D
var m_sand: StandardMaterial3D
var m_ground: Material
var m_granite: StandardMaterial3D
var m_dark: StandardMaterial3D
var m_gold: StandardMaterial3D
var m_fire: StandardMaterial3D
var npcs: Array = []
var map_rects: Array = []
var map_cols: Array = []
var m_blue: StandardMaterial3D
var m_red: StandardMaterial3D
var m_pave: StandardMaterial3D
var m_shadow: StandardMaterial3D
var m_mortar: StandardMaterial3D
var father: Node3D
var father_mouth: Node3D

func _ready() -> void:
	Boot.mark("world _ready")
	_setup_env()
	Boot.mark("_setup_env done")
	level = Node3D.new()
	level.name = "Level"
	add_child(level)
	_make_materials()
	_build_ground()
	Boot.mark("_build_ground done")
	if not Boot.prev_failed:
		_build_far_land()
	_build_processional_way()
	_build_walls()
	Boot.mark("_build_walls done")
	_build_colonnade()
	_build_frieze()
	_build_palace_front()
	Boot.mark("_build_palace_front done")
	_build_detail()
	_build_dais()
	Boot.mark("_build_dais done")
	_build_parkour()
	_build_props()
	_build_market()
	_build_district()
	if not Boot.prev_failed:
		_build_street()
		_build_street_paving()
	Boot.mark("_build_street_paving done")
	if not Boot.prev_failed:
		_build_npcs()
	Boot.mark("_build_npcs done")
	_build_sprite_cast()
	Boot.mark("_build_sprite_cast done")
	_build_cast_walkers()
	Boot.mark("_build_cast_walkers done")
	_build_intro()
	_build_map_data()
	_build_deathbed()
	Boot.mark("_build_deathbed done")
	var b: Dictionary = load("res://scripts/batch.gd").batch(level)
	print("BATCH batches=", b["batches"], " hidden=", b["hidden"], " groups=", b["groups"])
	# the chapter props and the market come up after the first pass, so they miss it. a second
	# pass runs once they exist, with the movers kept out and listed
	_batch_late.call_deferred()
	_spawn_player()
	set_room_visible(false)
	Boot.mark("_spawn_player done")
	if OS.get_environment("COMBATTEST") != "":
		call_deferred("_combat_test")
	if OS.get_environment("DEFENCETEST") != "":
		call_deferred("_defence_test")
	if OS.get_environment("FACETEST") != "":
		call_deferred("_face_test")
	if OS.get_environment("BLADETEST") != "":
		call_deferred("_blade_test")
	if OS.get_environment("YARDSTILL") != "":
		call_deferred("_yard_still")
	if OS.get_environment("YARDFIGHT") != "" or OS.get_environment("FIGHTTEST") != "":
		call_deferred("_yard_fight_later")
	_setup_hud()
	Boot.mark("_setup_hud done")
	if OS.get_environment("CAPTURE") == "" and OS.get_environment("STORYTEST") == "" and OS.get_environment("CH2SHOT") == "" and OS.get_environment("CH3SHOT") == "" and OS.get_environment("CH3TEST") == "" and OS.get_environment("CH4SHOT") == "" and OS.get_environment("CH4TEST") == "" and OS.get_environment("CH5SHOT") == "" and OS.get_environment("CH5TEST") == "":
		var menu := CanvasLayer.new()
		menu.set_script(load("res://scripts/menu.gd"))
		menu.name = "Menu"
		add_child(menu)
	if OS.get_environment("STORYTEST") == "film":
		var film := Node.new()
		film.set_script(load("res://scripts/film.gd"))
		film.name = "Film"
		add_child(film)
	var ch3 := Node.new()
	ch3.set_script(load("res://scripts/chapter3.gd"))
	ch3.name = "Chapter3"
	add_child(ch3)
	var ch4 := Node.new()
	ch4.set_script(load("res://scripts/chapter4.gd"))
	ch4.name = "Chapter4"
	add_child(ch4)
	var ch5 := Node.new()
	ch5.set_script(load("res://scripts/chapter5.gd"))
	ch5.name = "Chapter5"
	add_child(ch5)
	var ch2 := Node.new()
	ch2.set_script(load("res://scripts/chapter2.gd"))
	ch2.name = "Chapter2"
	add_child(ch2)
	var story := Node.new()
	story.set_script(load("res://scripts/story.gd"))
	story.name = "Story"
	add_child(story)
	var cap := Node.new()
	cap.set_script(load("res://scripts/capture.gd"))
	cap.name = "Capture"
	add_child(cap)

func _tex(n: String) -> Texture2D:
	return load("res://assets/textures/%s.jpg" % n)

func _std_mat(diff: Texture2D, nor: Texture2D, rough: Texture2D, scale: float, tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = diff
	m.albedo_color = tint
	m.normal_enabled = true
	m.normal_texture = nor
	m.roughness_texture = rough
	m.uv1_triplanar = true
	m.uv1_scale = Vector3(scale, scale, scale)
	# at plaza distance the fine grain of these maps turned into static, and the paving's
	# sheen put a hard white glint on the ground, so the grain is coarser, the normals are
	# soft and the stone carries no specular at all
	m.normal_scale = 0.55
	m.roughness = 1.0
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return m

# The ground is the largest surface in every frame, and one sand texture tiled every ten metres
# read as a grid. Two copies of the same map at unrelated scales, plus a very slow variation,
# hide the tile: the eye cannot line up a 10 m patch with a 27 m one.
func _sand_shader(scale_a: float, scale_b: float, tint: Color, normal_depth: float) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode diffuse_burley, specular_disabled;
uniform sampler2D sand_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D sand_nor : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float scale_a = 0.10;
uniform float scale_b = 0.037;
uniform vec3 tint : source_color = vec3(1.0, 0.95, 0.86);
uniform float ndepth = 0.55;
varying vec3 wpos;
void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 ua = wpos.xz * scale_a;
	vec2 ub = wpos.xz * scale_b;
	vec3 a = texture(sand_tex, ua).rgb;
	vec3 b = texture(sand_tex, ub).rgb;
	float slow = texture(sand_tex, wpos.xz * 0.0061).r;
	float slow2 = texture(sand_tex, wpos.xz * 0.0023 + vec2(0.37, 0.61)).r;
	vec3 col = mix(a, b, 0.34);
	// a gentle variation only: at 0.88 to 1.14 the low-frequency term read as damp soil
	col *= 0.96 + 0.05 * slow + 0.03 * slow2;
	ALBEDO = col * tint;
	NORMAL_MAP = texture(sand_nor, ua).rgb;
	NORMAL_MAP_DEPTH = ndepth;
	ROUGHNESS = 1.0;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("sand_tex", _tex("coast_sand_01_diff"))
	m.set_shader_parameter("sand_nor", _tex("coast_sand_01_nor_gl"))
	m.set_shader_parameter("scale_a", scale_a)
	m.set_shader_parameter("scale_b", scale_b)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("ndepth", normal_depth)
	return m

func _make_materials() -> void:
	m_wall = _std_mat(_tex("clay_block_wall_diff"), _tex("clay_block_wall_nor_gl"), _tex("clay_block_wall_rough"), 0.16, Color(1.0, 0.93, 0.84))
	m_floor = _std_mat(_tex("stone_tiles_diff"), _tex("stone_tiles_nor_gl"), _tex("stone_tiles_rough"), 0.26, Color(1.0, 0.91, 0.76))
	m_granite = _std_mat(_tex("granite_tile_diff"), _tex("granite_tile_nor_gl"), _tex("granite_tile_rough"), 0.28, Color(0.76, 0.74, 0.70))
	m_sand = _std_mat(_tex("coast_sand_01_diff"), _tex("coast_sand_01_nor_gl"), _tex("coast_sand_01_rough"), 0.10, Color(1.0, 0.95, 0.86))
	# a custom ShaderMaterial is not fogged by the environment the way a built-in material is,
	# so the ground stopped dissolving into the haze and its far edge drew a hard line at the
	# horizon. The ground goes back to a standard material; the tile break has to come from a
	# detail layer instead.
	# the sand tiles every ten metres, which is right at village distance and far too coarse
	# when the near third of a wide frame is all ground: the grain smeared into soft bands.
	# 0.20 puts a tile every five metres, so the near sand carries grain at the size the eye
	# expects, and the fog hides the finer repeat before it can read as static.
	# tint: the sand was reading 212,184,148 where it should read 205,190,160, so the multiplier
	# is pulled back on red and lifted on green and blue rather than lightened overall.
	m_ground = _std_mat(_tex("coast_sand_01_diff"), _tex("coast_sand_01_nor_gl"), _tex("coast_sand_01_rough"), 0.20, Color(0.812, 0.857, 0.876))
	m_dark = StandardMaterial3D.new()
	m_dark.albedo_color = Color(0.16, 0.13, 0.11)
	m_dark.roughness = 0.75
	m_gold = StandardMaterial3D.new()
	m_gold.albedo_color = Color(0.78, 0.62, 0.28)
	# the gold trim runs the length of the processional way, and at 0.85 metallic / 0.32
	# roughness its top face mirrored the sun into a hard white streak on the ground
	m_gold.metallic = 0.55
	m_gold.roughness = 0.58
	m_blue = StandardMaterial3D.new()
	m_blue.albedo_color = Color(0.09, 0.20, 0.36)
	m_blue.roughness = 0.65
	m_red = StandardMaterial3D.new()
	# a pillar-box red read as painted metal next to ochre mudbrick and gold; the reds are
	# pulled toward terracotta so they sit in the same family as everything around them
	m_red.albedo_color = Color(0.48, 0.27, 0.16)
	m_red.roughness = 0.85
	m_pave = _std_mat(_tex("stone_tiles_diff"), _tex("stone_tiles_nor_gl"), _tex("stone_tiles_rough"), 0.30, Color(1.0, 0.90, 0.73))
	m_mortar = StandardMaterial3D.new()
	m_mortar.albedo_color = Color(0.44, 0.38, 0.30)
	m_mortar.roughness = 0.95
	m_pave.vertex_color_use_as_albedo = true
	m_fire = StandardMaterial3D.new()
	m_fire.albedo_color = Color(1.0, 0.55, 0.15)
	m_fire.emission_enabled = true
	m_fire.emission = Color(1.0, 0.45, 0.10)
	m_fire.emission_energy_multiplier = 3.0

func _is_lite() -> bool:
	return OS.has_feature("mobile") or OS.get_environment("LITE") == "1" \
		or bool(ProjectSettings.get_setting("narmer/force_lite", false))

func _setup_env() -> void:
	var lite := _is_lite()
	if lite:
		# weak phones: no bloom, no AO, no sun shadows, a smaller 3D render, capped frame rate
		get_viewport().scaling_3d_scale = 0.5
		get_viewport().scaling_3d_scale = 0.5
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
		Engine.max_fps = 30
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.20, 0.35, 0.62)
	sky_mat.sky_horizon_color = Color(0.74, 0.68, 0.57)
	# the sky below the horizon is the haze colour, not a brown bowl: whatever the camera's far
	# plane clips out of the ground has to read as haze, or the clip shows as a hard band
	sky_mat.ground_bottom_color = Color(0.72, 0.66, 0.55)
	sky_mat.ground_horizon_color = Color(0.74, 0.68, 0.57)
	sky_mat.sun_angle_max = 0.0
	sky_mat.sun_curve = 0.18
	sky_mat.sky_energy_multiplier = 1.05
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	if OS.get_environment("SKYTEST") == "1":
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(1.0, 0.0, 1.0)
	else:
		env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	# a little more sky light: the shaded side of a thatch roof was going to dark brown, and
	# straw in shade is a pale grey-brown, not mud
	env.ambient_light_energy = 0.74
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.88
	env.tonemap_white = 1.15
	env.glow_enabled = not lite
	env.glow_intensity = 0.18
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 1.05
	env.ssao_enabled = not lite
	env.ssao_radius = 1.1
	env.ssao_intensity = 1.3
	env.fog_enabled = true
	# the fog colour is the sky's own horizon colour, so the far ground dissolves into the sky
	# with no line where one ends. A different colour here is what made the horizon read as bands
	env.fog_light_color = Color(0.74, 0.68, 0.57)
	env.fog_density = 0.0018
	env.fog_sun_scatter = 0.35
	env.fog_aerial_perspective = 1.0
	# the fog was also being painted over the sky itself, which is what made the horizon a
	# near-white band above the haze. The sky keeps most of its own colour now.
	env.fog_sky_affect = 0.35
	env.fog_height = 2.2
	env.fog_height_density = 0.02
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-47.0, 122.0, 0.0)
	sun.light_color = Color(1.0, 0.87, 0.68)
	sun.light_energy = 1.10
	sun.shadow_enabled = not lite
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 80.0
	sun.shadow_bias = 0.06
	sun.shadow_blur = 1.2
	add_child(sun)
	# --- the sun in the sky: a small bright disc with a soft halo, sitting exactly where the
	# directional light comes from. The procedural sky's own disc is off (sun_angle_max = 0):
	# at 22 degrees it rendered as a wide brown smudge across the sky.
	if OS.get_environment("SUN") != "0":
		_sun_disc()
	var fill := DirectionalLight3D.new()
	fill.name = "Fill"
	fill.rotation_degrees = Vector3(-18.0, -58.0, 0.0)
	fill.light_color = Color(0.86, 0.74, 0.60)
	fill.light_energy = 0.42
	fill.shadow_enabled = false
	add_child(fill)
	# bounce off the sand: without it the shaded side of every figure goes dead grey
	var bounce := DirectionalLight3D.new()
	bounce.name = "SandBounce"
	bounce.rotation_degrees = Vector3(28.0, 8.0, 0.0)
	bounce.light_color = Color(0.92, 0.74, 0.52)
	bounce.light_energy = 0.26
	bounce.shadow_enabled = false
	if not lite:
		add_child(bounce)
	else:
		bounce.free()

func _box(pos: Vector3, size: Vector3, mat: Material, solid: bool = true, parent: Node3D = null, rot_y: float = 0.0) -> MeshInstance3D:
	var host: Node3D = parent if parent != null else level
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = rot_y
	host.add_child(mi)
	if solid:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		body.add_child(cs)
		body.position = pos
		body.rotation.y = rot_y
		host.add_child(body)
	return mi

func _cyl(pos: Vector3, r: float, h: float, mat: Material, solid: bool = true, parent: Node3D = null) -> MeshInstance3D:
	var host: Node3D = parent if parent != null else level
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r * 1.06
	cm.height = h
	cm.radial_segments = 20
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	host.add_child(mi)
	if solid:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = r
		shape.height = h
		cs.shape = shape
		body.add_child(cs)
		body.position = pos
		host.add_child(body)
	return mi

func _build_ground() -> void:
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	# 4000, not 400: the old plane ended 200 m out, and its far edge showed as a straight band
	# of sky-under-horizon colour between the fence line and the sky. The ground now runs past
	# the fog's reach, so distance reads as distance instead of a wall.
	pm.size = Vector2(12000, 12000)
	ground.mesh = pm
	ground.material_override = m_ground
	ground.position = Vector3(0, -0.05, 0)
	level.add_child(ground)
	_box(Vector3(0, 0.0, 0), Vector3(COURT * 2.0, 0.12, COURT * 2.0), m_floor, true)

# a darker granite band running from the gate to the dais, so the courtyard has a spine
func _build_far_land() -> void:
	if OS.get_environment("NODUNES") == "1":
		return
	# the courtyard walls stop at a flat horizon, which reads as an empty set.
	# a ring of dunes far out, softened by the existing fog, gives the palace a place.
	# a flat colour on a 40 m sphere reads as a blank white dome on the horizon, so the far
	# dunes get the sand texture and a darker tint that keeps the sun from blowing them out
	var mat := _sand_shader(0.24, 0.086, Color(0.86, 0.78, 0.66), 0.7)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 20261208
	for i in 30:
		var ang: float = TAU * float(i) / 30.0 + rnd.randf_range(-0.05, 0.05)
		var rad: float = rnd.randf_range(30.0, 55.0)
		# the near edge stays well outside the courtyard walls (22 m) so no dune swallows the palace
		var dist: float = rad + rnd.randf_range(48.0, 115.0)
		var top: float = rnd.randf_range(12.0, 30.0)
		var sy: float = top / rad
		var sm := SphereMesh.new()
		sm.radius = rad
		sm.height = rad * 2.0
		sm.radial_segments = 18
		sm.rings = 7
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.material_override = mat
		mi.position = Vector3(cos(ang) * dist, 0.12 * top, sin(ang) * dist)
		mi.scale = Vector3(1.0, sy, 1.0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		level.add_child(mi)
		# a dune is not a dome: it has a crest line and a leeward face that falls away in shadow.
		# A narrow crest ridge on top and a darker leeward shoulder give it both, without a new
		# mesh generator.
		var crest := SphereMesh.new()
		crest.radius = rad * 0.62
		crest.height = rad * 1.24
		crest.radial_segments = 14
		crest.rings = 6
		var cmi := MeshInstance3D.new()
		cmi.mesh = crest
		cmi.material_override = mat
		cmi.position = Vector3(cos(ang) * dist - cos(ang) * rad * 0.22,
			0.12 * top + top * 0.30, sin(ang) * dist - sin(ang) * rad * 0.22)
		cmi.scale = Vector3(0.55, sy * 0.80, 0.55)
		cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		level.add_child(cmi)
		var lee := SphereMesh.new()
		lee.radius = rad * 0.80
		lee.height = rad * 1.60
		lee.radial_segments = 12
		lee.rings = 5
		var lmi := MeshInstance3D.new()
		lmi.mesh = lee
		lmi.material_override = _sand_shader(0.30, 0.10, Color(0.62, 0.54, 0.44), 0.7)
		lmi.position = Vector3(cos(ang) * (dist + rad * 0.34), 0.12 * top - top * 0.10,
			sin(ang) * (dist + rad * 0.34))
		lmi.scale = Vector3(0.9, sy * 0.92, 0.9)
		lmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		level.add_child(lmi)

func _build_processional_way() -> void:
	# In the palace's shadow the granite measured 113,109,115 next to 141,136,112 of warm
	# courtyard stone, and a neutral grey beside warm stone turns blue: the slab read as a navy
	# mat dropped on the paving. Three changes, all of them about the seam rather than the slab:
	# the granite gets a warmer tint, the edges are dusted with sand-coloured stone so the
	# boundary is not a cut line, and the gold edging drops from 0.16 m to 0.06 m so it reads as
	# inlay and not as a frame.
	var warm: StandardMaterial3D = m_granite.duplicate() as StandardMaterial3D
	warm.albedo_color = Color(0.86, 0.78, 0.63)
	_box(Vector3(0, 0.062, -3.4), Vector3(3.8, 0.02, 37.2), warm, false)
	# dusted edges: a sand strip just proud of the join, and loose stones scattered along it
	var dust: StandardMaterial3D = m_sand.duplicate() as StandardMaterial3D
	dust.albedo_color = Color(0.80, 0.76, 0.66)
	for s2 in [-1.0, 1.0]:
		_box(Vector3(s2 * 1.94, 0.058, -3.4), Vector3(0.30, 0.012, 37.2), dust, false)
		var zz := -21.0
		var n := 0
		while zz <= 14.0:
			var w := 0.22 + 0.16 * fmod(float(n) * 0.37, 1.0)
			var off := 1.90 + 0.10 * fmod(float(n) * 0.61, 1.0)
			_box(Vector3(s2 * off, 0.060, zz), Vector3(w, 0.010, w * 0.7), dust, false)
			zz += 1.35
			n += 1
	for s2 in [-1.0, 1.0]:
		_box(Vector3(s2 * 1.92, 0.070, -3.4), Vector3(0.06, 0.045, 37.2), m_gold, false)
	var z := -21.0
	while z <= 14.0:
		_box(Vector3(0, 0.075, z), Vector3(3.8, 0.012, 0.05), m_gold, false)
		z += 4.4

func _build_walls() -> void:
	var t := 1.3
	_box(Vector3(0, WALL_H * 0.5, COURT), Vector3(COURT * 2.0 + t, WALL_H, t), m_wall)
	_box(Vector3(-COURT, WALL_H * 0.5, 0), Vector3(t, WALL_H, COURT * 2.0 + t), m_wall)
	_box(Vector3(COURT, WALL_H * 0.5, 0), Vector3(t, WALL_H, COURT * 2.0 + t), m_wall)
	_box(Vector3(-16.5, WALL_H * 0.5, -COURT), Vector3(11.0, WALL_H, t), m_wall)
	_box(Vector3(16.5, WALL_H * 0.5, -COURT), Vector3(11.0, WALL_H, t), m_wall)
	# gate pylons
	_box(Vector3(-7.6, 5.0, -COURT - 0.6), Vector3(7.0, 10.0, 3.4), m_wall)
	_box(Vector3(7.6, 5.0, -COURT - 0.6), Vector3(7.0, 10.0, 3.4), m_wall)
	_box(Vector3(0, 7.2, -COURT - 0.6), Vector3(8.2, 0.2, 3.4), m_wall)  # PROBE thin
	# gate gold band
	_box(Vector3(0, 8.5, -COURT - 0.6), Vector3(8.4, 0.18, 3.5), m_gold, false)
	# crenellations
	var x := -COURT
	while x <= COURT:
		_box(Vector3(x, WALL_H + 0.45, COURT), Vector3(1.0, 0.9, t + 0.15), m_wall, false)
		_box(Vector3(x, WALL_H + 0.45, -COURT), Vector3(1.0, 0.9, t + 0.15), m_wall, false)
		x += 2.6
	var z := -COURT + 3.0
	while z <= COURT - 3.0:
		_box(Vector3(-COURT, WALL_H + 0.45, z), Vector3(t + 0.15, 0.9, 1.0), m_wall, false)
		_box(Vector3(COURT, WALL_H + 0.45, z), Vector3(t + 0.15, 0.9, 1.0), m_wall, false)
		z += 2.6

func _build_frieze() -> void:
	var y := WALL_H - 1.15
	_box(Vector3(0, y, COURT - 0.72), Vector3(COURT * 2.0, 0.95, 0.16), m_blue, false)
	_box(Vector3(-COURT + 0.72, y, 0), Vector3(0.16, 0.95, COURT * 2.0), m_blue, false)
	_box(Vector3(COURT - 0.72, y, 0), Vector3(0.16, 0.95, COURT * 2.0), m_blue, false)
	_box(Vector3(0, y + 0.55, COURT - 0.74), Vector3(COURT * 2.0, 0.14, 0.2), m_gold, false)
	_box(Vector3(0, y - 0.55, COURT - 0.74), Vector3(COURT * 2.0, 0.14, 0.2), m_gold, false)
	for side in [-1.0, 1.0]:
		var px: float = side * 7.6
		_box(Vector3(px, 5.4, -COURT - 2.32), Vector3(6.2, 1.5, 0.16), m_blue, false)
		_box(Vector3(px, 6.25, -COURT - 2.34), Vector3(6.4, 0.16, 0.2), m_gold, false)
		_box(Vector3(px, 4.55, -COURT - 2.34), Vector3(6.4, 0.16, 0.2), m_gold, false)
	# banners hanging from the colonnade architrave
	for side in [-1.0, 1.0]:
		var cx: float = side * 16.9
		var z := -11.0
		while z <= 11.0:
			_box(Vector3(cx, 4.3, z), Vector3(0.12, 2.4, 1.3), m_red if z < 0.0 else m_blue, false)
			_box(Vector3(cx, 5.55, z), Vector3(0.16, 0.14, 1.4), m_gold, false)
			z += 7.4

func _build_palace_front() -> void:
	# dressing the gate front so the far end of the courtyard reads as a palace and
	# not a plain wall: flagpoles with pennants, a cavetto cornice, and wall niches
	var zf := -COURT + 1.7
	for px in [-10.2, -8.0, 8.0, 11.0]:  # the west flagpole moved clear of the chamber wall
		_box(Vector3(px, 0.3, zf), Vector3(0.95, 0.6, 0.95), m_granite)
		_cyl(Vector3(px, 7.0, zf), 0.13, 12.8, m_dark)
		_cyl(Vector3(px, 13.55, zf), 0.19, 0.5, m_gold, false)
		var pd: float = 1.0 if px < 0.0 else -1.0
		_box(Vector3(px + pd * 1.3, 12.4, zf), Vector3(2.6, 1.5, 0.07), m_red if px < 0.0 else m_blue, false)
		_box(Vector3(px + pd * 1.3, 13.2, zf), Vector3(2.6, 0.12, 0.12), m_gold, false)
	# cavetto cornice over the gate, between the pylons
	_box(Vector3(0, 8.8, -COURT - 0.6), Vector3(9.2, 0.45, 3.6), m_wall, false)
	_box(Vector3(0, 9.1, -COURT - 0.6), Vector3(10.2, 0.22, 4.0), m_wall, false)
	_box(Vector3(0, 9.28, -COURT - 0.6), Vector3(10.6, 0.14, 4.3), m_gold, false)
	# recessed niches on the pylon faces, each with a gold lintel
	for side in [-1.0, 1.0]:
		for nx in [5.9, 9.3]:
			_box(Vector3(side * nx, 4.6, -COURT + 1.05), Vector3(1.4, 3.2, 0.3), m_dark, false)
			_box(Vector3(side * nx, 6.4, -COURT + 1.15), Vector3(1.8, 0.22, 0.42), m_gold, false)
			_box(Vector3(side * nx, 2.85, -COURT + 1.15), Vector3(1.8, 0.2, 0.42), m_gold, false)

func _build_detail() -> void:
	var x := -COURT + 4.0
	while x <= COURT - 4.0:
		_box(Vector3(x, WALL_H * 0.5, COURT - 0.75), Vector3(1.1, WALL_H - 0.6, 0.35), m_wall, false)
		_box(Vector3(x, WALL_H * 0.5, -COURT + 0.75), Vector3(1.1, WALL_H - 0.6, 0.35), m_wall, false)
		x += 5.2
	var z := -COURT + 4.0
	while z <= COURT - 4.0:
		_box(Vector3(-COURT + 0.75, WALL_H * 0.5, z), Vector3(0.35, WALL_H - 0.6, 1.1), m_wall, false)
		_box(Vector3(COURT - 0.75, WALL_H * 0.5, z), Vector3(0.35, WALL_H - 0.6, 1.1), m_wall, false)
		z += 5.2
	_box(Vector3(0, WALL_H - 0.2, COURT - 0.9), Vector3(COURT * 2.0, 0.4, 0.55), m_wall, false)
	_box(Vector3(0, WALL_H - 0.2, -COURT + 0.9), Vector3(COURT * 2.0, 0.4, 0.55), m_wall, false)
	_box(Vector3(-COURT + 0.9, WALL_H - 0.2, 0), Vector3(0.55, 0.4, COURT * 2.0), m_wall, false)
	_box(Vector3(COURT - 0.9, WALL_H - 0.2, 0), Vector3(0.55, 0.4, COURT * 2.0), m_wall, false)
	for side in [-1.0, 1.0]:
		var dx: float = side * (COURT - 0.9)
		_box(Vector3(dx, 1.7, 6.0), Vector3(0.3, 3.4, 2.6), m_dark, false)
		_box(Vector3(dx - side * 0.25, 3.55, 6.0), Vector3(0.5, 0.4, 3.2), m_granite, false)
		_box(Vector3(dx - side * 0.25, 1.7, 7.45), Vector3(0.5, 3.4, 0.4), m_granite, false)
		_box(Vector3(dx - side * 0.25, 1.7, 4.55), Vector3(0.5, 3.4, 0.4), m_granite, false)

func _build_colonnade() -> void:
	for side in [-1.0, 1.0]:
		var cx: float = side * 17.0
		var z := -14.0
		while z <= 14.0:
			_box(Vector3(cx, 0.22, z), Vector3(1.4, 0.44, 1.4), m_granite)
			_cyl(Vector3(cx, 2.75, z), 0.46, 4.7, m_granite)
			_box(Vector3(cx, 5.3, z), Vector3(1.2, 0.55, 1.2), m_granite)
			z += 5.6
		_box(Vector3(cx, 5.95, 0), Vector3(1.1, 0.8, 31.0), m_granite)

func _build_dais() -> void:
	_box(Vector3(0, 0.7, -18.0), Vector3(19.0, 1.4, 8.0), m_floor)
	# steps
	var i := 0
	while i < 3:
		var h: float = 1.4 - float(i) * 0.42
		_box(Vector3(0, h * 0.5, -13.6 + float(i) * 0.55), Vector3(9.0, h, 0.55), m_granite)
		i += 1
	# throne: stepped platform, seat, back, arms
	_box(Vector3(0, 1.9, -20.0), Vector3(5.2, 1.0, 3.6), m_granite)
	_box(Vector3(0, 2.55, -20.0), Vector3(3.0, 0.35, 2.0), m_gold)
	_box(Vector3(0, 3.6, -20.75), Vector3(2.8, 1.9, 0.32), m_gold)
	_box(Vector3(0, 3.5, -20.55), Vector3(2.1, 1.3, 0.1), m_blue)
	for side in [-1.0, 1.0]:
		_box(Vector3(side * 1.35, 3.1, -20.0), Vector3(0.26, 0.75, 2.0), m_gold)
		_box(Vector3(side * 1.35, 3.55, -20.75), Vector3(0.34, 0.2, 0.34), m_gold, false)
	_box(Vector3(0, 4.75, -20.75), Vector3(3.1, 0.22, 0.5), m_blue, false)
	# carved relief bands across the back panel, a cornice and a footstool
	for k in 3:
		_box(Vector3(0, 3.05 + float(k) * 0.45, -20.47), Vector3(2.1, 0.055, 0.06), m_gold, false)
	_box(Vector3(0, 5.05, -20.75), Vector3(3.5, 0.34, 0.86), m_gold, false)
	_box(Vector3(0, 1.62, -18.75), Vector3(1.5, 0.24, 0.62), m_gold)
	# two stone guardian statues flanking the throne, built like the figures but in stone
	var cs = load("res://scripts/costume.gd")
	var statue_head: Mesh = cs._head_sphere(1.0, 18, 12)
	var stone := _npc_mat(Color(0.80, 0.76, 0.66), 0.88)
	var stone_dark := _npc_mat(Color(0.69, 0.65, 0.56), 0.92)
	for side in [-1.0, 1.0]:
		var sx: float = side * 5.4
		_box(Vector3(sx, 1.75, -19.5), Vector3(2.2, 0.7, 2.2), m_granite)
		_box(Vector3(sx, 2.15, -19.5), Vector3(2.6, 0.14, 2.6), m_granite, false)
		var plinth := Node3D.new()
		plinth.position = Vector3(sx, 2.22, -19.5)
		plinth.rotation.y = PI
		plinth.scale = Vector3(1.32, 1.32, 1.32)
		level.add_child(plinth)
		var srnd := RandomNumberGenerator.new()
		srnd.seed = 4241 if side < 0.0 else 9001
		_humanoid(plinth, stone, stone_dark, stone, statue_head, srnd, true, true)
		_box(Vector3(sx, 5.25, -19.62), Vector3(1.04, 0.14, 1.04), m_gold, false)
		_box(Vector3(sx, 2.95, -18.95), Vector3(0.5, 0.9, 0.3), m_granite, false)

func _build_parkour() -> void:
	# fallen column: a fluted sandstone shaft lying across the courtyard, vault obstacle
	# real stone, not flat colour: the shaft used to read as a plastic pipe
	var sandstone := _std_mat(_tex("clay_block_wall_diff"), _tex("clay_block_wall_nor_gl"), _tex("clay_block_wall_rough"), 0.45, Color(1.08, 1.00, 0.86))
	var sandstone_dark := _std_mat(_tex("clay_block_wall_diff"), _tex("clay_block_wall_nor_gl"), _tex("clay_block_wall_rough"), 0.45, Color(0.82, 0.76, 0.64))
	var shaft := Node3D.new()
	shaft.position = Vector3(0, 0.66, 6.5)
	shaft.rotation.y = deg_to_rad(13.0)
	level.add_child(shaft)
	var core := _cyl(Vector3.ZERO, 0.56, 6.1, sandstone_dark, false, shaft)
	core.rotation.z = PI * 0.5
	# fluting cut as dark grooves flush with the surface. raised ridges read as
	# corrugation, which is what made the shaft look like a log instead of stone.
	for i in 22:
		var a: float = TAU * float(i) / 22.0
		var fl := _cyl(Vector3(0, cos(a) * 0.515, sin(a) * 0.515), 0.05, 6.02, sandstone_dark, false, shaft)
		fl.rotation.z = PI * 0.5
	for sx in [-1.0, 1.0]:
		var cap := _cyl(Vector3(3.05 * sx, 0, 0), 0.60, 0.18, sandstone, false, shaft)
		cap.rotation.z = PI * 0.5
		# broken face: the shaft did not snap off clean, so the end is a jagged block
		var endb := _box(Vector3(3.14 * sx, 0.02, 0.0), Vector3(0.30, 0.78, 0.86), sandstone, false, shaft)
		endb.rotation.z = 0.14 * sx
		endb.rotation.x = 0.10 * sx
	var chunk := _box(Vector3(3.42, -0.20, 0.10), Vector3(0.55, 0.72, 0.95), sandstone, false, shaft)
	chunk.rotation.z = 0.26
	# two drums that broke off and rolled away
	for dr in [[Vector3(4.55, 0.56, 2.4), 0.5], [Vector3(-4.30, 0.52, -1.9), -0.9]]:
		var d := _cyl(dr[0], 0.56, 0.92, sandstone, false)
		d.rotation.z = PI * 0.5
		d.rotation.y = dr[1]
	# sand drifted against the shaft
	var drift := MeshInstance3D.new()
	var dm := SphereMesh.new()
	dm.radius = 1.0
	dm.height = 2.0
	dm.radial_segments = 16
	dm.rings = 8
	drift.mesh = dm
	drift.material_override = _npc_mat(Color(0.80, 0.72, 0.55), 0.98)
	drift.position = Vector3(0.4, -0.035, 7.30)
	drift.scale = Vector3(3.2, 0.035, 1.0)
	level.add_child(drift)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(6.4, 1.44, 1.44)
	cs.shape = shape
	body.add_child(cs)
	body.position = Vector3(0, 0.72, 6.5)
	body.rotation.y = deg_to_rad(13.0)
	level.add_child(body)
	# terrace to mantle onto
	_box(Vector3(0, 0.95, -3.0), Vector3(5.4, 1.9, 3.2), m_wall)
	_box(Vector3(0, 1.94, -3.0), Vector3(5.6, 0.14, 3.4), m_granite, false)
	_box(Vector3(-3.2, 0.32, -3.0), Vector3(1.1, 0.64, 3.2), m_granite)
	# crates and blocks
	_box(Vector3(9.0, 0.6, 2.0), Vector3(1.2, 1.2, 1.2), m_dark)
	_box(Vector3(10.2, 0.45, 2.6), Vector3(0.9, 0.9, 0.9), m_dark)
	_box(Vector3(-15.6, 0.5, 12.6), Vector3(1.0, 1.0, 1.0), m_dark)

func _npc_mat(col: Color, rough: float = 0.85) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	return m

func _npc_part(parent: Node3D, pos: Vector3, r_top: float, r_bot: float, h: float, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = 10
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	parent.add_child(mi)
	return mi

func _npc_sphere(parent: Node3D, pos: Vector3, r: float, mat: Material, squash: float = 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 12
	sm.rings = 7
	mi.mesh = sm
	mi.material_override = mat
	mi.position = pos
	mi.scale = Vector3(1.0, squash, 1.0)
	parent.add_child(mi)
	return mi

func _npc_box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

# one low-poly Egyptian figure: skin, linen kilt, arms, head with painted face
func _humanoid(root: Node3D, skin: Material, cloth: Material, face: Material, head_mesh: Mesh, rnd: RandomNumberGenerator, guard: bool, stone: bool = false, mouth: bool = false) -> void:
	var leather := _npc_mat(Color(0.30, 0.21, 0.14), 0.9)
	var hair := _npc_mat(Color(0.09, 0.07, 0.06), 0.95)
	var tall: float = rnd.randf_range(0.95, 1.05)
	for s in [-1.0, 1.0]:
		_npc_part(root, Vector3(0.115 * s, 0.45, 0), 0.072, 0.098, 0.90, skin)
		_npc_box(root, Vector3(0.115 * s, 0.045, -0.05), Vector3(0.13, 0.09, 0.26), leather)
	_npc_part(root, Vector3(0, 0.88, 0), 0.19, 0.30, 0.46, cloth)
	_npc_part(root, Vector3(0, 1.17, 0), 0.175, 0.205, 0.42, skin)
	if guard:
		_npc_box(root, Vector3(0, 1.24, -0.16), Vector3(0.09, 0.44, 0.06), leather)
	for s in [-1.0, 1.0]:
		_npc_sphere(root, Vector3(0.20 * s, 1.34, 0), 0.088, skin, 0.9)
		var out: float = 0.10 + rnd.randf_range(0.0, 0.16)
		var swing: float = rnd.randf_range(-0.30, 0.45)
		_npc_part(root, Vector3(0.232 * s, 1.18, 0), 0.055, 0.062, 0.34, skin, Vector3(0, 0, out * s))
		_npc_sphere(root, Vector3(0.255 * s, 1.02, -0.03), 0.062, skin, 1.0)
		_npc_part(root, Vector3(0.255 * s, 0.88, -0.03), 0.046, 0.054, 0.30, skin, Vector3(swing, 0, 0.02 * s))
		_npc_box(root, Vector3(0.262 * s, 0.71, -0.04), Vector3(0.075, 0.11, 0.07), skin)
		var nthumb := _npc_box(root, Vector3(0.234 * s, 0.734, -0.088), Vector3(0.040, 0.052, 0.036), skin)
		nthumb.rotation.z = 0.30 * s
	_npc_part(root, Vector3(0, 1.40, 0), 0.052, 0.058, 0.10, skin)
	var head := MeshInstance3D.new()
	head.mesh = head_mesh
	head.material_override = face
	head.scale = Vector3(0.115, 0.125, 0.115)
	head.position = Vector3(0, 1.55, 0)
	head.rotation.y = rnd.randf_range(-0.25, 0.25)
	root.add_child(head)
	if mouth:
		# a small dark mouth piece the opening scene opens and closes while he speaks
		var mbox := MeshInstance3D.new()
		var mbm := BoxMesh.new()
		mbm.size = Vector3(0.052, 0.014, 0.02)
		mbox.mesh = mbm
		mbox.material_override = _npc_mat(Color(0.22, 0.11, 0.09), 0.9)
		mbox.position = Vector3(0, -0.028, -0.108)
		head.add_child(mbox)
		root.set_meta("mouth", mbox)
	if guard:
		var hood := MeshInstance3D.new()
		var hm := SphereMesh.new()
		hm.radius = 0.124
		hm.height = 0.248
		hm.radial_segments = 12
		hm.rings = 7
		hood.mesh = hm
		hood.material_override = _npc_mat(Color(0.74, 0.70, 0.60), 0.9) if stone else _npc_mat(Color(0.16, 0.20, 0.38), 0.8)
		hood.position = Vector3(0, 1.57, 0.045)
		hood.scale = Vector3(1.05, 1.02, 1.0)
		root.add_child(hood)
		if not stone:
			_npc_box(root, Vector3(0, 1.62, -0.085), Vector3(0.15, 0.022, 0.045), m_gold)
		if not stone:
			_npc_box(root, Vector3(0, 1.44, 0.13), Vector3(0.20, 0.22, 0.07), _npc_mat(Color(0.16, 0.20, 0.38), 0.8))
	else:
		if rnd.randf() > 0.22:
			_npc_sphere(root, Vector3(0, 1.575, 0.035), 0.122, hair, 0.95)
	root.scale = Vector3(tall, tall, tall)

func _make_shadow_mat() -> void:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var u: float = (float(x) + 0.5) / 64.0 * 2.0 - 1.0
			var v: float = (float(y) + 0.5) / 64.0 * 2.0 - 1.0
			var a: float = clampf(1.0 - sqrt(u * u + v * v), 0.0, 1.0)
			# a tight core with a short falloff: a broad soft disc reads as a smudge on dark
			# paving instead of contact under the feet
			a = pow(a, 2.2)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	m_shadow = StandardMaterial3D.new()
	m_shadow.albedo_texture = ImageTexture.create_from_image(img)
	m_shadow.albedo_color = Color(0.035, 0.03, 0.026, 1.0)
	m_shadow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m_shadow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_shadow.cull_mode = BaseMaterial3D.CULL_DISABLED
	m_shadow.disable_receive_shadows = true

func _blob(target: Node3D, radius: float, y_offset: float = 0.0) -> void:
	if m_shadow == null:
		_make_shadow_mat()
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(1, 1)
	mi.mesh = pm
	mi.material_override = m_shadow
	mi.set_script(load("res://scripts/blob.gd"))
	mi.target = target
	mi.radius = radius
	mi.y_offset = y_offset
	level.add_child(mi)

var rig_crowd: Array = []

const RIG_NPC_SPRITE := {
	"citizen": "citizen", "foe": "guard", "servant": "servant",
	"lady": "lady", "official": "official", "walker": "citizen",
}

const RIG_NPC_MODEL := {
	"citizen": "res://assets/cast/vendor_lod-c3feeb4b.glb",
	"foe": "res://assets/cast/guard_lod-72404fcc.glb",
	"servant": "res://assets/cast/labourer_lod-f49d9e20.glb",
	"lady": "res://assets/cast/noblewoman_lod-694316df.glb",
	"official": "res://assets/cast/priest_lod-9da5eb83.glb",
	"walker": "res://assets/cast/labourer_lod-f49d9e20.glb",
}

const RIG_NPC_SPOTS := [
	[Vector3(-7.5, 0, 9.5), "citizen"],
	[Vector3(8.0, 0, 10.5), "foe"],
	[Vector3(-11.0, 0, 1.0), "servant"],
	[Vector3(11.5, 0, -7.0), "citizen"],
	[Vector3(-3.0, 0, 13.5), "lady"],
	[Vector3(6.0, 0, -9.0), "foe"],
	[Vector3(-4.6, 0, -30.0), "servant"],
	[Vector3(4.6, 0, -37.0), "lady"],
	[Vector3(-4.6, 0, -44.0), "citizen"],
	[Vector3(4.6, 0, -51.0), "official"],
	[Vector3(-2.0, 0, -26.0), "walker"],
	[Vector3(2.4, 0, -34.0), "walker"],
	[Vector3(-1.6, 0, -47.0), "walker"],
	[Vector3(1.8, 0, -56.0), "walker"],
]


func _rig_look(i: int) -> Dictionary:
	# a deterministic spread of height, build, tone, cloth and head size, so the street
	# crowd is not one body repeated fourteen times
	var h := 0.92 + 0.16 * fmod(float(i) * 0.37, 1.0)
	var b := 0.88 + 0.22 * fmod(float(i) * 0.61, 1.0)
	var tone := 0.74 + 0.42 * fmod(float(i) * 0.29, 1.0)
	var cloths: Array[Color] = [
		Color(1.0, 0.98, 0.94), Color(1.0, 0.92, 0.74), Color(0.92, 0.95, 1.06),
		Color(1.0, 0.88, 0.74), Color(0.96, 0.92, 0.86),
	]
	var cloth: Color = cloths[i % 5]
	return {"h": h, "b": b, "skin": Color(tone, tone * 0.95, tone * 0.90), "kilt": cloth, "head": 0.94 + 0.16 * fmod(float(i) * 0.53, 1.0)}


func apply_crowd_budget(level: int) -> void:
	# a hard ceiling on how many skinned characters are drawn at once. the rest of the
	# crowd keeps its place as a painted stand-in, so the street still reads as busy.
	var budget := 21
	match level:
		0:
			budget = 6
		1:
			budget = 12
		_:
			budget = 21
	var p: Vector3 = player.global_position if player != null else Vector3.ZERO
	var ranked := []
	for e in rig_crowd:
		var n: Node3D = e["node"]
		if n == null or not is_instance_valid(n):
			continue
		ranked.append([n.global_position.distance_to(p), e])
	ranked.sort_custom(func(a, b): return a[0] < b[0])
	var on := 0
	for r in ranked:
		var e: Dictionary = r[1]
		var rigged: bool = on < budget
		(e["node"] as Node3D).visible = rigged
		(e["node"] as Node3D).process_mode = Node.PROCESS_MODE_INHERIT if rigged else Node.PROCESS_MODE_DISABLED
		var st = e["stand_in"]
		if st != null and is_instance_valid(st):
			(st as Node3D).visible = not rigged
		if rigged:
			on += 1
	print("CROWD level=", level, " rigged=", on, " of ", ranked.size())


func _build_rig_npcs() -> void:
	var i := 0
	for sp in RIG_NPC_SPOTS:
		var pos: Vector3 = sp[0]
		var kind := String(sp[1])
		var packed: PackedScene = load(String(RIG_NPC_MODEL[kind]))
		i += 1
		if packed == null:
			continue
		var holder := Node3D.new()
		holder.name = "RigNpc_%d_%s" % [i, kind]
		holder.set_script(load("res://scripts/rig_walk.gd"))
		level.add_child(holder)
		var model: Node3D = packed.instantiate()
		holder.add_child(model)
		var gy := _ground_y(pos.x, pos.z)
		holder.position = Vector3(pos.x, gy, pos.z)
		holder.rotation_degrees = Vector3(0, atan2(pos.x, pos.z) * 180.0 / PI, 0)
		var look := _rig_look(i)
		holder.scale = Vector3(float(look["b"]), float(look["h"]), float(look["b"]))
		holder.skin_tint = look["skin"]
		holder.kilt_tint = look["kilt"]
		holder.head_scale = float(look["head"])
		if kind == "lady" or kind == "citizen" or kind == "official":
			holder.hem_lift = 0.62
		var box := _cast_aabb(model)
		model.position = Vector3(0, -box.position.y, 0)
		if kind == "walker":
			holder.pts = [
				Vector3(pos.x, gy, pos.z - 5.0),
				Vector3(pos.x, gy, pos.z + 5.0),
			]
			holder.speed = 0.8
		npcs.append({"node": holder, "kind": "foe" if kind == "foe" else "civ"})
		# a painted stand-in at the same spot: on the phone budget most of the crowd is
		# shown as these, one quad each, and only the nearest few stay rigged
		var sp_tag: String = RIG_NPC_SPRITE.get(kind, "citizen")
		var back: String = sp_tag + "_back"
		var stand: Node3D = _painted(sp_tag, pos, sp_tag, back)
		stand.visible = false
		rig_crowd.append({"node": holder, "stand_in": stand})


func _build_npcs() -> void:
	if true:
		_build_rig_npcs()
		return
	# bystanders are the parent's painted cast, not the low-poly mannequins they used to be:
	# the sheet's drawings stood on the leg rig, with a red-dyed kilt for the two soldiers.
	# the six drawings carry fourteen people, which is what the sheet gives us.
	var spots := [
		[Vector3(-7.5, 0, 9.5), "citizen"],
		[Vector3(8.0, 0, 10.5), "foe"],
		[Vector3(-11.0, 0, 1.0), "servant"],
		[Vector3(11.5, 0, -7.0), "citizen"],
		[Vector3(-3.0, 0, 13.5), "lady"],
		[Vector3(6.0, 0, -9.0), "foe"],
		[Vector3(-4.6, 0, -30.0), "servant"],
		[Vector3(4.6, 0, -37.0), "lady"],
		[Vector3(-4.6, 0, -44.0), "citizen"],
		[Vector3(4.6, 0, -51.0), "official"],
		[Vector3(-2.0, 0, -26.0), "walker"],
		[Vector3(2.4, 0, -34.0), "walker"],
		[Vector3(-1.6, 0, -47.0), "walker"],
		[Vector3(1.8, 0, -56.0), "walker"],
	]
	for sp in spots:
		var pos: Vector3 = sp[0]
		var kind: String = sp[1]
		var tag := "citizen"
		var front := "citizen"
		var back := "citizen_back"
		match kind:
			"lady":
				tag = "lady"; front = "lady"; back = "lady_back"
			"servant":
				tag = "servant"; front = "servant"; back = "servant_back"
			"official":
				tag = "official"; front = "official"; back = "official_back"
			"foe":
				tag = "guard"; front = "guard_red"; back = "guard_red_back"
		var a := _painted(tag, pos, front, back)
		a.yaw = atan2(pos.x, pos.z)
		if kind == "walker":
			a.speed = 0.8
			a.wander = 1.0
			a.path = [Vector2(pos.x, pos.z - 5.0), Vector2(pos.x, pos.z + 5.0)]
		npcs.append({"node": a, "kind": "foe" if kind == "foe" else "civ"})

const CAST_PLACEMENT := [
	# these models face +Z at yaw 0 (checked in frame), so yaw 180 faces the gate
	["res://assets/cast/narmer-king-standing-b7024a04.glb", Vector3(-0.6, 0, -11.0), 130.0, "king"],
	["res://assets/cast/guard_lod-72404fcc.glb", Vector3(1.2, 0, -11.8), 160.0, "guard"],
	["res://assets/cast/priest_lod-9da5eb83.glb", Vector3(-4.6, 0, -9.0), 73.0, "priest"],
	["res://assets/cast/noblewoman_lod-694316df.glb", Vector3(-3.2, 0, -8.2), -107.0, "noblewoman"],
	["res://assets/cast/vendor_lod-c3feeb4b.glb", Vector3(1.6, 0, -8.2), 20.0, "vendor"],
	["res://assets/cast/labourer_lod-f49d9e20.glb", Vector3(-0.2, 0, -9.6), -35.0, "labourer"],
]







# bone targets in skeleton space: +Z is the way the model faces, +Y up, +X the model's left.
# each entry aims UpperArm and LowerArm so the arms hang with a bend instead of the A-pose.
const CAST_POSE := {
	"guard": {
		"UpperArm.L": Vector3(0.17, -0.98, 0.04), "LowerArm.L": Vector3(0.10, -0.97, 0.16),
		"UpperArm.R": Vector3(-0.09, -0.99, 0.10), "LowerArm.R": Vector3(-0.20, -0.97, 0.05),
	},
	"priest": {
		"UpperArm.L": Vector3(0.15, -0.98, 0.10), "LowerArm.L": Vector3(-0.50, -0.42, 0.75),
		"UpperArm.R": Vector3(-0.15, -0.98, 0.10), "LowerArm.R": Vector3(0.50, -0.42, 0.75),
	},
	"vendor": {
		"UpperArm.L": Vector3(0.22, -0.94, 0.26), "LowerArm.L": Vector3(-0.78, 0.18, 0.60),
		"UpperArm.R": Vector3(-0.22, -0.94, 0.26), "LowerArm.R": Vector3(0.78, 0.18, 0.60),
	},
	"noblewoman": {
		"UpperArm.L": Vector3(0.16, -0.98, 0.04), "LowerArm.L": Vector3(0.10, -0.97, 0.18),
		"UpperArm.R": Vector3(-0.20, -0.95, 0.16), "LowerArm.R": Vector3(0.62, 0.30, 0.44),
	},
	"labourer": {
		"UpperArm.L": Vector3(0.20, -0.97, 0.06), "LowerArm.L": Vector3(0.14, -0.96, 0.20),
		"UpperArm.R": Vector3(-0.16, -0.98, 0.02), "LowerArm.R": Vector3(-0.12, -0.97, 0.16),
	},
}


func _aim_bone(sk: Skeleton3D, bone: String, dir: Vector3) -> void:
	var idx := sk.find_bone(bone)
	if idx < 0:
		return
	# the limb direction is where the child bone sits, whatever the bone's own axes are
	var child := -1
	for i in sk.get_bone_count():
		if sk.get_bone_parent(i) == idx:
			child = i
			break
	if child < 0:
		return
	var gp := sk.get_bone_global_pose(idx)
	var cur := (sk.get_bone_global_pose(child).origin - gp.origin).normalized()
	var want := dir.normalized()
	if cur.length() < 0.001 or cur.dot(want) > 0.9995:
		return
	var q := Quaternion(cur, want)
	sk.set_bone_global_pose(idx, Transform3D(Basis(q) * gp.basis, gp.origin))
	sk.force_update_all_bone_transforms()


func _pose_cast(node: Node3D, tag: String) -> void:
	if not CAST_POSE.has(tag):
		return
	var pose: Dictionary = CAST_POSE[tag]
	for c in node.find_children("*", "Skeleton3D", true, false):
		var sk := c as Skeleton3D
		# bind every skinned mesh to this skeleton explicitly: the imported path does not
		# always resolve, and an unbound skin keeps the rest pose whatever the bones do
		for mc in node.find_children("*", "MeshInstance3D", true, false):
			var mi := mc as MeshInstance3D
			if mi.skin != null:
				mi.skeleton = mi.get_path_to(sk)
		for bone in ["UpperArm.L", "UpperArm.R", "LowerArm.L", "LowerArm.R"]:
			if pose.has(bone):
				_aim_bone(sk, bone, pose[bone])


func _cast_aabb(n: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var m := c as MeshInstance3D
		if m.mesh == null:
			continue
		var a: AABB = m.global_transform * m.get_aabb()
		if first:
			out = a
			first = false
		else:
			out = out.merge(a)
	return out


func _ground_y(x: float, z: float) -> float:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, 8.0, z), Vector3(x, -3.0, z))
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return 0.06
	return hit.position.y


# --- the painted cast --------------------------------------------------------
# the parent's character sheet, cut to sprites and stood in the court. The six GLB
# mannequins are retired: they are not built any more, the sprites stand where they
# stood. Stage two rebuilds the guard and the pharaoh as real 3D from the same sheet.
#
# metres per sheet pixel: the palace official's 277 px body is 1.75 m, the height of
# the player capsule, and the sheet draws all six at one scale, so one number covers
# them. The pngs are twice the sheet's pixels, hence the halved pixel_size.
const SPRITE_K := 0.006318
# the six stand in a row on the approach across the court, in the order the sheet lists
# them, south of the fallen column so the palace gate stands behind them. The old
# cluster sat behind the low terrace, which blocked a square view of all six.
const SPRITE_CAST := [
	["guard", Vector3(-3.75, 0, 9.6)],
	["official", Vector3(-2.25, 0, 9.6)],
	["lady", Vector3(-0.75, 0, 9.6)],
	["servant", Vector3(0.75, 0, 9.6)],
	["citizen", Vector3(2.25, 0, 9.6)],
	["pharaoh", Vector3(3.75, 0, 9.6)],
]


# each character: the large render (front), the top-row views, and the metres height of
# each drawn view, from the sheet's one scale (official: 277 px = 1.75 m).
const SPRITE_VIEWS := {
	"guard": {"front": "guard", "back": "guard_back", "h": [1.908, 1.908, 0.0], "walk": 0.5, "wander": 1},
	"official": {"front": "official", "back": "official_back", "h": [1.75, 1.75, 0.0], "walk": 0.45, "wander": 1},
	"lady": {"front": "lady", "back": "lady_back", "h": [1.718, 1.718, 0.0], "walk": 0.4, "wander": 1},
	"servant": {"front": "servant", "back": "servant_back", "side": "servant_front", "h": [1.68, 1.68, 1.68], "walk": 0.9},
	"citizen": {"front": "citizen", "back": "citizen_back", "side": "citizen_front", "h": [1.744, 1.744, 1.744], "walk": 0.8},
	"pharaoh": {"front": "pharaoh", "back": "pharaoh_back", "side": "pharaoh_side", "h": [1.952, 1.952, 1.952], "walk": 0.0},
}


const RIG_CAST := {
	"guard": "res://assets/cast/guard_lod-72404fcc.glb",
	"official": "res://assets/cast/priest_lod-9da5eb83.glb",
	"lady": "res://assets/cast/noblewoman_lod-694316df.glb",
	"servant": "res://assets/cast/labourer_lod-f49d9e20.glb",
	"citizen": "res://assets/cast/vendor_lod-c3feeb4b.glb",
}


const RIG_CAST_LOOK := {
	# height, build, skin tone, kilt colour, head size: the differences that stop seven
	# people reading as seven copies of one body
	"guard": {"h": 1.08, "b": 1.06, "skin": Color(0.80, 0.72, 0.66), "kilt": Color(0.98, 0.96, 0.92), "head": 0.96},
	"official": {"h": 0.97, "b": 0.93, "skin": Color(1.18, 1.10, 1.02), "kilt": Color(1.0, 0.92, 0.72), "head": 1.06, "lift": 0.62},
	"lady": {"h": 0.90, "b": 0.92, "skin": Color(1.10, 1.02, 0.98), "kilt": Color(0.90, 0.94, 1.08), "head": 0.94, "lift": 0.62},
	"servant": {"h": 0.94, "b": 0.86, "skin": Color(0.72, 0.64, 0.58), "kilt": Color(0.94, 0.90, 0.84), "head": 0.98},
	"citizen": {"h": 1.03, "b": 1.12, "skin": Color(1.06, 0.99, 0.94), "kilt": Color(1.0, 0.86, 0.70), "head": 1.10, "lift": 0.62},
}


const RIG_CAST_YAW := {
	"guard": 6.0,
	"official": -34.0,
	"lady": 22.0,
	"servant": -58.0,
	"citizen": 41.0,
}


const BODY_CAST := ["guard", "official", "servant", "citizen"]
# beige, copper, dark green, one muted blue: the palette he likes, and no two the same
const BODY_COLOUR := {
	"guard": Color(0.92, 0.60, 0.40),
	"official": Color(0.42, 0.60, 0.44),
	"servant": Color(0.90, 0.78, 0.58),
	"citizen": Color(0.64, 0.74, 0.96),
}
# tunic length and kilt length differ per figure, so the row is not four copies
const BODY_HEM := {"guard": 0.86, "official": 0.94, "servant": 0.74, "citizen": 0.80}
const BODY_KILT := {"guard": 1.06, "official": 0.94, "servant": 1.02, "citizen": 0.90}

func _build_rig_cast() -> void:
	# the plaza row is the first cast a player sees, so the five with a real model stand
	# there on their own skeletons with an idle, facing the way the player comes in
	for entry in SPRITE_CAST:
		var tag := String(entry[0])
		if not RIG_CAST.has(tag):
			continue
		var packed: PackedScene = load(String(RIG_CAST[tag]))
		if packed == null:
			print("RIGCAST fail ", tag)
			continue
		var holder := Node3D.new()
		holder.name = "RigCast_" + tag
		# the two figures he meets first are built on the player's own body, because the tripo
		# LOD meshes have card arms and mitt hands and those are what read as boxy
		if BODY_CAST.has(tag):
			holder.set_script(load("res://scripts/body_npc.gd"))
		else:
			holder.set_script(load("res://scripts/rig_walk.gd"))
		# the colour has to be on the node before it enters the tree: _ready() runs inside
		# add_child, and the tint pass there reads kilt_tint. set after, it is silently white.
		if BODY_CAST.has(tag):
			holder.kilt_tint = BODY_COLOUR.get(tag, Color(1, 1, 1))
			holder.hem = float(BODY_HEM.get(tag, 0.80))
			holder.kilt_len = float(BODY_KILT.get(tag, 1.0))
		level.add_child(holder)
		var model: Node3D = null
		if not BODY_CAST.has(tag):
			model = packed.instantiate()
			holder.add_child(model)
		var p: Vector3 = entry[1]
		var gy := _ground_y(p.x, p.z)
		holder.position = Vector3(p.x, gy, p.z)
		# facing the plaza the player walks in from, each turned a little differently so the
		# row reads as people standing about rather than a line of mannequins
		holder.rotation_degrees = Vector3(0, float(RIG_CAST_YAW.get(tag, 0.0)), 0)
		var look: Dictionary = RIG_CAST_LOOK.get(tag, {})
		# the look table stretches and tints the tripo meshes. a body cast member is already
		# the right size, and stretching it stretches the garment off the body
		# a body cast member takes the colour of its garment from the same table, but not the
		# stretch: the body is already the right size
		if not look.is_empty() and not BODY_CAST.has(tag):
			holder.scale = Vector3(float(look["b"]), float(look["h"]), float(look["b"]))
			holder.skin_tint = look["skin"]
			holder.kilt_tint = look["kilt"]
			holder.head_scale = float(look["head"])
			holder.hem_lift = float(look.get("lift", 0.0))
		if model != null:
			var box := _cast_aabb(model)
			model.position = Vector3(0, -box.position.y, 0)
		print("RIGCAST ", tag, " at ", p)


func _build_sprite_cast() -> void:
	if true:
		_build_rig_cast()
		return
	for entry in SPRITE_CAST:
		var tag := String(entry[0])
		var p: Vector3 = entry[1]
		var spec: Dictionary = SPRITE_VIEWS[tag]
		var v := {}
		var hh := {}
		var hs: Array = spec["h"]
		v["front"] = load("res://assets/sprites/%s.png" % spec["front"])
		hh["front"] = hs[0]
		v["back"] = load("res://assets/sprites/%s.png" % spec["back"])
		hh["back"] = hs[1] * _top_ratio(tag, "back")
		if spec.has("side"):
			v["side"] = load("res://assets/sprites/%s.png" % spec["side"])
			hh["side"] = hs[2] * _top_ratio(tag, "side")
		var actor := Node3D.new()
		actor.set_script(load("res://scripts/sprite_actor.gd"))
		actor.name = "Cast_" + tag
		level.add_child(actor)
		var gy := _ground_y(p.x, p.z)
		actor.position = Vector3(p.x, gy, p.z)
		actor.setup(v, hh, false, tag)
		actor.yaw = 0.0
		if float(spec["walk"]) > 0.0:
			actor.speed = float(spec["walk"])
			if spec.has("wander"):
				actor.wander = 1.0
				actor.path = [Vector2(p.x, p.z), Vector2(p.x + 0.8, p.z + 1.4), Vector2(p.x - 0.4, p.z + 2.2), Vector2(p.x - 0.8, p.z + 0.9)]
			else:
				actor.path = [Vector2(p.x - 1.0, p.z + 1.6), Vector2(p.x + 1.0, p.z + 1.6), Vector2(p.x + 1.0, p.z - 0.6), Vector2(p.x - 1.0, p.z - 0.6)]
		_blob(actor, 0.42)
		print("SPRITE ", tag, " views ", v.keys())


# one figure from the parent's painted sheet, stood at a spot with its leg rig
func _painted(tag: String, pos: Vector3, front: String, back: String) -> Node3D:
	var h: float = float(SPRITE_VIEWS[tag]["h"][0])
	var v := {"front": load("res://assets/sprites/%s.png" % front),
		"back": load("res://assets/sprites/%s.png" % back)}
	var hh := {"front": h, "back": h}
	var a := Node3D.new()
	a.set_script(load("res://scripts/sprite_actor.gd"))
	level.add_child(a)
	a.position = Vector3(pos.x, _ground_y(pos.x, pos.z), pos.z)
	a.setup(v, hh, false, tag)
	_blob(a, 0.42)
	return a

# the top-row drawings are at a different pixel scale from the large render: heights
# below are drawn-figure heights as a fraction of the front drawing's height
func _top_ratio(tag: String, view: String) -> float:
	var r := {"guard": {"back": 0.926}, "official": {"back": 1.0}, "lady": {"back": 1.0},
		"servant": {"back": 1.0, "side": 1.0}, "citizen": {"back": 0.985, "side": 1.0},
		"pharaoh": {"back": 1.0, "side": 1.0}}
	return float(r[tag].get(view, 1.0))


# retired: the GLB mannequins the parent rejected (kept for reference, not built).
func _build_cast() -> void:
	var posed: Array = []
	for entry in CAST_PLACEMENT:
		# load the imported scene, not the raw .glb: the exporter packs the imported
		# resource and leaves the source file out, so append_from_file fails in a build
		var packed: PackedScene = load(String(entry[0]))
		if packed == null:
			print("CAST fail ", entry[3])
			continue
		var node: Node3D = packed.instantiate()
		node.name = "Cast_" + String(entry[3])
		var p: Vector3 = entry[1]
		node.position = Vector3.ZERO
		level.add_child(node)
		node.rotation_degrees = Vector3(0, float(entry[2]), 0)
		posed.append([node, String(entry[3])])
		var box := _cast_aabb(node)
		var gy := _ground_y(p.x, p.z)
		node.position = Vector3(p.x, gy - box.position.y, p.z)
		print("CAST ", entry[3], " box_min_y ", box.position.y, " size ", box.size, " ground ", gy)
	# the skin binds its skeleton on the first frame, so pose once that has happened
	await get_tree().process_frame
	for p in posed:
		_pose_cast(p[0], p[1])
		var b2 := _cast_aabb(p[0])
		print("POSED ", p[1], " aabb ", b2.position, " size ", b2.size)
	_build_cast_walkers()


func _build_cast_walkers() -> void:
	# two of the cast LODs walk a beat in the court, so the rigged models are not frozen
	# statues. each walks a loop on its own 22-bone skeleton, driven in scripts/rig_walk.gd.
	var walkers := [
		["res://assets/cast/guard_lod-72404fcc.glb", [Vector3(4.6, 0, 6.0), Vector3(-4.6, 0, 6.0), Vector3(-4.6, 0, 11.4), Vector3(4.6, 0, 11.4)], 0.95],
		["res://assets/cast/labourer_lod-f49d9e20.glb", [Vector3(-7.0, 0, 8.6), Vector3(7.0, 0, 8.6)], 0.8],
	]
	for w in walkers:
		var packed: PackedScene = load(String(w[0]))
		if packed == null:
			print("WALKER fail ", w[0])
			continue
		var holder := Node3D.new()
		holder.name = "Walker_" + String(w[0]).get_file().get_basename()
		holder.set_script(load("res://scripts/rig_walk.gd"))
		level.add_child(holder)
		var model: Node3D = packed.instantiate()
		holder.add_child(model)
		var box := _cast_aabb(model)
		model.position = Vector3(0, -box.position.y, 0)
		var pts: Array = []
		for q in w[1]:
			pts.append(Vector3(q.x, _ground_y(q.x, q.z), q.z))
		holder.pts = pts
		holder.speed = float(w[2])
		holder.global_position = pts[0]
		print("WALKER ", holder.name, " points ", pts.size())


func _build_deathbed() -> void:
	var room := Node3D.new()
	room.name = "Deathbed"
	room.set_script(load("res://scripts/deathbed.gd"))
	# hung off the inside of the north wall, west of the gate, so the doorway opens
	# straight into the court and the room no longer stands in the middle of the street
	# the king's chamber is the top of a palace tower: a stair climbs the north wall from the
	# court, 4.8 m up, to a landing at its door, so the way up reads from anywhere in the court
	room.position = Vector3(0.0, 4.8, 0.0)
	room.rotation_degrees = Vector3(0, 0, 0)
	level.add_child(room)
	_build_tower()


# the king's chamber stands at the very centre of the court on a tower, 4.8 m up. A stone stair
# climbs from the east side to a landing at its door, so the climb up into the palace reads from
# anywhere in the court. The tower is dressed like a royal place: gold, lapis, banners, braziers.
func _build_tower() -> void:
	var lapis := StandardMaterial3D.new()
	lapis.albedo_color = Color(0.10, 0.20, 0.55)
	lapis.roughness = 0.5
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.50, 0.29, 0.17)
	red.roughness = 0.95
	red.cull_mode = BaseMaterial3D.CULL_DISABLED
	_box(Vector3(0, 2.4, 0), Vector3(6.3, 4.8, 6.3), m_wall)
	# plinth, gold band, lapis frieze and a gold cornice
	_box(Vector3(0, 0.25, 0), Vector3(6.9, 0.5, 6.9), m_granite, false)
	_box(Vector3(0, 3.9, 0), Vector3(6.4, 0.16, 6.4), m_gold, false)
	_box(Vector3(0, 4.25, 0), Vector3(6.4, 0.5, 6.4), lapis, false)
	_box(Vector3(0, 4.55, 0), Vector3(6.4, 0.10, 6.4), m_gold, false)
	_box(Vector3(0, 4.7, 0), Vector3(6.9, 0.30, 6.9), m_granite, false)
	_box(Vector3(0, 4.88, 0), Vector3(7.0, 0.10, 7.0), m_gold, false)
	# corner pillars with gold capitals
	for cx in [-3.35, 3.35]:
		for cz in [-3.35, 3.35]:
			_cyl(Vector3(cx, 2.4, cz), 0.30, 4.8, m_granite, false)
			_box(Vector3(cx, 4.85, cz), Vector3(0.8, 0.22, 0.8), m_gold, false)
			_box(Vector3(cx, 0.2, cz), Vector3(0.8, 0.3, 0.8), m_gold, false)
	# the red panels were flat colour on the wall and read as paint. each one is now a door:
	# the panel sits 0.14 back inside a gold frame that stands 0.20 proud of the wall, so the
	# frame casts an edge and the red reads as a recessed leaf
	for sz in [-1.0, 1.0]:
		for k in [-1.4, 1.4]:
			_box(Vector3(k, 2.2, sz * 3.18), Vector3(0.94, 2.30, 0.06), red, false)
			_box(Vector3(k - 0.53, 2.2, sz * 3.25), Vector3(0.14, 2.50, 0.20), m_gold, false)
			_box(Vector3(k + 0.53, 2.2, sz * 3.25), Vector3(0.14, 2.50, 0.20), m_gold, false)
			_box(Vector3(k, 3.43, sz * 3.25), Vector3(1.20, 0.14, 0.20), m_gold, false)
			_box(Vector3(k, 0.97, sz * 3.25), Vector3(1.20, 0.14, 0.20), m_gold, false)
	for k in [-1.4, 1.4]:
		_box(Vector3(-3.18, 2.2, k), Vector3(0.06, 2.30, 0.94), red, false)
		_box(Vector3(-3.25, 2.2, k - 0.53), Vector3(0.20, 2.50, 0.14), m_gold, false)
		_box(Vector3(-3.25, 2.2, k + 0.53), Vector3(0.20, 2.50, 0.14), m_gold, false)
		_box(Vector3(-3.25, 3.43, k), Vector3(0.20, 0.14, 1.20), m_gold, false)
		_box(Vector3(-3.25, 0.97, k), Vector3(0.20, 0.14, 1.20), m_gold, false)
	# landing and the stair on the east side: a sloped collider under visible steps
	_box(Vector3(3.8, 2.4, 0), Vector3(1.3, 4.8, 2.6), m_wall)
	_box(Vector3(3.8, 4.9, 0), Vector3(1.3, 0.2, 2.6), m_granite, false)
	var slope := _box(Vector3(9.85, 2.45, 0), Vector3(11.82, 0.3, 2.4), m_wall, true, null, 0.0)
	slope.rotation_degrees.z = -24.0
	level.get_child(level.get_child_count() - 1).rotation_degrees.z = -24.0
	slope.visible = false
	for k in 24:
		var top := 0.2 * float(k + 1) + 0.2
		_box(Vector3(15.25 - 0.45 * (float(k) + 0.5), top * 0.5, 0), Vector3(0.45, top, 2.4), m_granite if k % 2 == 0 else m_wall, false)
	# gold-capped side walls, with a brazier at the foot of each
	for sz in [-1.35, 1.35]:
		var rail := _box(Vector3(9.85, 3.0, sz), Vector3(11.82, 1.5, 0.3), m_wall, true, null, 0.0)
		rail.rotation_degrees.z = -24.0
		level.get_child(level.get_child_count() - 1).rotation_degrees.z = -24.0
		_box(Vector3(3.8, 5.45, sz), Vector3(1.3, 1.3, 0.3), m_wall)
		_box(Vector3(3.8, 6.12, sz), Vector3(1.3, 0.1, 0.4), m_gold, false)
		_box(Vector3(15.2, 0.5, sz), Vector3(0.4, 1.0, 0.4), m_gold, false)
		_cyl(Vector3(15.9, 0.55, sz), 0.12, 1.1, m_gold, false)
		var fl := OmniLight3D.new()
		fl.light_color = Color(1.0, 0.72, 0.4)
		fl.light_energy = 1.2
		fl.omni_range = 7.0
		level.add_child(fl)
		fl.position = Vector3(15.9, 1.6, sz)
		var bowl := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.2
		sph.height = 0.5
		bowl.mesh = sph
		var em := StandardMaterial3D.new()
		em.albedo_color = Color(1.0, 0.75, 0.3)
		em.emission_enabled = true
		em.emission = Color(1.0, 0.7, 0.25)
		em.emission_energy_multiplier = 3.0
		bowl.material_override = em
		level.add_child(bowl)
		bowl.position = Vector3(15.9, 1.35, sz)
	# the doorway seen from outside: a gold frame with a lintel
	var dy := 4.8
	_box(Vector3(3.2, 1.15 + dy, -1.06), Vector3(0.30, 2.3, 0.28), m_gold, false)
	_box(Vector3(3.2, 1.15 + dy, 1.06), Vector3(0.30, 2.3, 0.28), m_gold, false)
	_box(Vector3(3.2, 2.42 + dy, 0), Vector3(0.34, 0.34, 2.5), m_gold, false)
	_box(Vector3(3.2, 2.7 + dy, 0), Vector3(0.40, 0.2, 2.8), m_granite, false)


func _build_props() -> void:
	for pos in [Vector3(-8.0, 0.0, -11.0), Vector3(8.0, 0.0, -11.0), Vector3(-14.0, 0.0, 12.0), Vector3(14.0, 0.0, 12.0)]:
		_cyl(pos + Vector3(0, 0.55, 0), 0.42, 1.1, m_dark)
		_box(pos + Vector3(0, 1.55, 0), Vector3(0.75, 0.9, 0.75), m_gold, false)
	# braziers
	for pos in [Vector3(-6.5, 1.4, -14.6), Vector3(6.5, 1.4, -14.6)]:
		_cyl(pos + Vector3(0, 0.35, 0), 0.30, 0.7, m_dark)
		var f := _cyl(pos + Vector3(0, 0.95, 0), 0.26, 0.55, m_fire, false)
		var l := OmniLight3D.new()
		l.position = pos + Vector3(0, 1.1, 0)
		l.light_color = Color(1.0, 0.62, 0.28)
		l.light_energy = 2.2
		l.omni_range = 9.0
		l.shadow_enabled = false
		level.add_child(l)
	# palms outside the walls
	for pos in [Vector3(-30.0, 0.0, 6.0), Vector3(30.0, 0.0, -4.0), Vector3(-27.0, 0.0, -20.0), Vector3(26.0, 0.0, 18.0), Vector3(4.0, 0.0, -34.0)]:
		_palm(pos)

var _under_cache := {}

func _under_mat(cloth: Material) -> Material:
	# an unshaded tone for the underside of an awning, derived from the cloth so a red awning
	# does not get a beige lining. cached, so the batch pass still sees one material per colour
	var key: String = str(cloth)
	if _under_cache.has(key):
		return _under_cache[key]
	var c := Color(0.82, 0.76, 0.66)
	if cloth is StandardMaterial3D:
		c = (cloth as StandardMaterial3D).albedo_color
	var under := StandardMaterial3D.new()
	under.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	under.albedo_color = c.lerp(Color(0.88, 0.82, 0.70), 0.62)
	under.cull_mode = BaseMaterial3D.CULL_DISABLED
	_under_cache[key] = under
	return under

func _stall(p: Vector3, cloth: Material, v: int, wood: Material, bronze: Material) -> void:
	# timber posts with a real section, an awning that sags a little over the ridge, and a
	# valance whose two halves hang unevenly, so nothing here reads as a flat board on wire
	for px in [-1.0, 1.0]:
		for pz in [-1.0, 1.0]:
			_box(p + Vector3(px * 1.3, 1.05, pz * 1.3), Vector3(0.20, 2.1, 0.20), wood, false)
	_box(p + Vector3(0, 2.28, 0.0), Vector3(3.25, 0.05, 0.10), wood, false)
	_box(p + Vector3(0, 2.24, -0.72), Vector3(3.1, 0.05, 1.1), cloth, false)
	_box(p + Vector3(0, 2.24, 0.72), Vector3(3.1, 0.05, 1.1), cloth, false)
	_box(p + Vector3(0, 2.16, -1.32), Vector3(3.1, 0.05, 0.22), cloth, false)
	_box(p + Vector3(0, 2.16, 1.32), Vector3(3.1, 0.05, 0.22), cloth, false)
	# the underside of cloth in shade is not a dark board: a lighter unshaded linen sits just
	# under each panel, so looking up at an awning still reads as cloth
	var under := _under_mat(cloth)
	_box(p + Vector3(0, 2.20, -0.72), Vector3(3.08, 0.02, 1.08), under, false)
	_box(p + Vector3(0, 2.20, 0.72), Vector3(3.08, 0.02, 1.08), under, false)
	_box(p + Vector3(0, 2.12, -1.32), Vector3(3.08, 0.02, 0.20), under, false)
	_box(p + Vector3(0, 2.12, 1.32), Vector3(3.08, 0.02, 0.20), under, false)
	_box(p + Vector3(0, 0.52, 0.2), Vector3(2.5, 0.9, 1.1), m_wall)
	_box(p + Vector3(0, 0.99, 0.2), Vector3(2.6, 0.09, 1.2), m_pave, false)
	_box(p + Vector3(-0.7, 1.86, 1.30), Vector3(1.4, 0.36, 0.04), cloth, false)
	_box(p + Vector3(0.7, 1.80, 1.30), Vector3(1.4, 0.48, 0.04), cloth, false)
	# goods on the counter: clay jars with one dull bronze measure among them
	for b in 3:
		_cyl(p + Vector3(-0.8 + float(b) * 0.8, 1.12, 0.15), 0.19, 0.3, m_wall if b != 1 else bronze, false)
	if v % 2 == 0:
		_cyl(p + Vector3(1.35, 0.42, -0.4), 0.3, 0.84, m_wall, false)
		_cyl(p + Vector3(-1.4, 0.3, -0.35), 0.22, 0.6, m_wall, false)

func _stall_figure(path: String, pos: Vector3, yaw: float, tint: Color, kilt: Color, tag: String) -> void:
	# a cast model standing at a counter. one point in its walk list means it idles in place
	var packed: PackedScene = load(path)
	if packed == null:
		return
	var holder := Node3D.new()
	holder.name = "RigCast_" + tag
	holder.set_script(load("res://scripts/rig_walk.gd"))
	level.add_child(holder)
	var model: Node3D = packed.instantiate()
	holder.add_child(model)
	var box := _cast_aabb(model)
	model.position = Vector3(0, -box.position.y, 0)
	holder.pts = [pos]
	holder.global_position = pos
	holder.rotation.y = yaw
	holder.skin_tint = tint
	holder.kilt_tint = kilt

func _house_block(p: Vector3, w: float, d: float, h: float, brick: Material, v: int) -> void:
	# one mudbrick house: battered walls, a flat roof with a parapet, a doorway facing the
	# lane, a window or two high up, beam ends under the roof and, on some, a stair
	_box(p + Vector3(0, h * 0.5, 0), Vector3(d, h, w), brick)
	_box(p + Vector3(0, h + 0.06, 0), Vector3(d + 0.12, 0.12, w + 0.12), m_pave, false)
	var t := 0.22
	_box(p + Vector3(0, h + 0.42, -w * 0.5), Vector3(d + 0.12, 0.62, t), brick, false)
	_box(p + Vector3(0, h + 0.42, w * 0.5), Vector3(d + 0.12, 0.62, t), brick, false)
	_box(p + Vector3(-d * 0.5, h + 0.42, 0), Vector3(t, 0.62, w + 0.12), brick, false)
	_box(p + Vector3(d * 0.5, h + 0.42, 0), Vector3(t, 0.62, w + 0.12), brick, false)
	# doorway and windows on the lane side (east face, +x)
	_box(p + Vector3(d * 0.5 + 0.02, 1.05, w * 0.18), Vector3(0.12, 2.1, 0.95), m_dark, false)
	_box(p + Vector3(d * 0.5 + 0.02, h - 1.0, -w * 0.22), Vector3(0.1, 0.7, 0.6), m_dark, false)
	if v % 2 == 0:
		_box(p + Vector3(d * 0.5 + 0.02, h - 1.0, w * 0.30), Vector3(0.1, 0.55, 0.5), m_dark, false)
	# beam ends under the roof line
	for k in 3:
		_box(p + Vector3(d * 0.5 + 0.1, h - 0.16, -w * 0.3 + float(k) * w * 0.3), Vector3(0.5, 0.14, 0.14), m_dark, false)
	# a stair up the side of every third house
	if v % 3 == 0:
		for st in 4:
			_box(p + Vector3(d * 0.5 + 0.55 + float(st) * 0.42, 0.25 + float(st) * 0.5, -w * 0.5 + 0.9), Vector3(0.42, 0.5 + float(st) * 1.0, 1.1), brick, false)

func _build_district() -> void:
	# houses on the town side only. the gate, the processional way and the open square stay
	# clear: the district grows along the west edge and the lane between it and the market
	# is the alley. a small set of shapes, heights and brick colours is reused, and it all
	# goes in before the batch pass so the whole district costs a few draw calls
	var brick_a := _std_mat(_tex("clay_block_wall_diff"), _tex("clay_block_wall_nor_gl"), _tex("clay_block_wall_rough"), 0.13, Color(0.92, 0.84, 0.72))
	var brick_b := _std_mat(_tex("clay_block_wall_diff"), _tex("clay_block_wall_nor_gl"), _tex("clay_block_wall_rough"), 0.13, Color(1.02, 0.90, 0.76))
	var brick_c := _std_mat(_tex("clay_block_wall_diff"), _tex("clay_block_wall_nor_gl"), _tex("clay_block_wall_rough"), 0.13, Color(0.84, 0.76, 0.66))
	var bricks := [brick_a, brick_b, brick_c]
	# the district edge runs north to south along the west of the plaza, in blocks with
	# alleys between them. gaps of about 2.4 m are the passages
	var z := -16.0
	var i := 0
	while z < 17.0:
		var w: float = 4.4 + float(i % 3) * 0.9
		var d: float = 4.6 + float(i % 2) * 0.8
		var h: float = 3.6 + float(i % 3) * 0.9
		_house_block(Vector3(-18.2 - (d - 4.6) * 0.5, 0, z + w * 0.5), w, d, h, bricks[i % bricks.size()], i)
		z += w + 2.4
		i += 1
	# the ends of the lane close with a house across it at each end, so the alley is a
	# passage between buildings rather than a gap that opens onto nothing
	_house_block(Vector3(-15.4, 0, -18.4), 5.6, 4.8, 4.1, bricks[1], 3)
	_house_block(Vector3(-15.4, 0, 19.0), 5.6, 4.8, 3.7, bricks[2], 4)
	# the lane floor between the market and the houses
	_box(Vector3(-15.6, 0.035, 0.0), Vector3(2.6, 0.07, 34.0), m_pave, false)

func _build_market() -> void:
	# the town side of the plaza was open paving. this puts a working market on it: two rows
	# of stalls split by an alley, goods stacked between them, pots along the wall foot,
	# cloth on a line, and people standing at the counters. it all goes in before the batch
	# pass, so the whole market costs a handful of draw calls
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.34, 0.23, 0.14)
	wood.roughness = 0.95
	wood.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var bronze := StandardMaterial3D.new()
	bronze.albedo_color = Color(0.45, 0.36, 0.22)
	bronze.metallic = 0.15
	bronze.roughness = 0.85
	bronze.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var linen := StandardMaterial3D.new()
	linen.albedo_color = Color(0.84, 0.80, 0.70)
	linen.roughness = 1.0
	linen.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var linen_red := StandardMaterial3D.new()
	linen_red.albedo_color = Color(0.46, 0.17, 0.14)
	linen_red.roughness = 1.0
	linen_red.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var linen_blue := StandardMaterial3D.new()
	linen_blue.albedo_color = Color(0.17, 0.24, 0.36)
	linen_blue.roughness = 1.0
	linen_blue.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	var canopies := [linen_red, linen_blue, linen, m_wall]
	# row A runs along the way, row B against the wall, and the gap between the third and
	# fourth stall of row A is the mouth of an alley that runs west between the two rows
	var row_a := [-8.2, -3.6, 4.8, 9.4]
	var row_b := []
	var idx := 0
	for z in row_a:
		_stall(Vector3(-7.6, 0.0, float(z)), canopies[idx % canopies.size()], idx, wood, bronze)
		idx += 1
	# the second row of stalls moved out to make room for the houses of the district
	# a middle row splits the wide lane into two narrow alleys either side of a crossing at
	# z = 1.2. without it the gap between the rows was eight metres wide and read as a street
	for z in [-6.6, -2.2, 6.4, 10.6]:
		_stall(Vector3(-12.0, 0.0, float(z)), canopies[idx % canopies.size()], idx, wood, bronze)
		idx += 1
	# the alley: a packed-earth strip between the rows, framed by stacked crates at its mouth
	_box(Vector3(-11.2, 0.03, 1.2), Vector3(8.4, 0.06, 3.0), m_pave, false)
	for side in [-1.0, 1.0]:
		_box(Vector3(-11.2, 0.55, 1.2 + side * 1.9), Vector3(0.5, 1.1, 0.5), m_wall, false)
		_box(Vector3(-11.2, 1.05, 1.2 + side * 1.9), Vector3(0.42, 0.9, 0.42), m_wall, false)
	# two timber poles frame the mouth of the alley. a cloth was slung between them and its
	# underside read as a black ceiling over the passage, so the poles stand alone
	_box(Vector3(-9.6, 1.5, 1.2), Vector3(0.16, 3.0, 0.16), wood, false)
	_box(Vector3(-12.8, 1.5, 1.2), Vector3(0.16, 3.0, 0.16), wood, false)
	# crates and sacks stacked between the rows
	for p in [Vector3(-10.9, 0, -6.4), Vector3(-11.4, 0, 5.6), Vector3(-17.7, 0, 0.7), Vector3(-17.3, 0, 8.6), Vector3(-4.6, 0, -10.4)]:
		_box(p + Vector3(0, 0.32, 0), Vector3(0.82, 0.64, 0.82), m_wall, false)
		_box(p + Vector3(0.92, 0.28, 0.32), Vector3(0.7, 0.56, 0.7), m_wall, false)
		_box(p + Vector3(0.18, 0.92, -0.12), Vector3(0.62, 0.5, 0.62), m_wall, false)
	# pots along the foot of the wall and in the gaps
	for z in [-9.5, -3.2, 3.4, 9.8]:
		_cyl(Vector3(-20.2, 0.42, z), 0.34, 0.84, m_wall, false)
		_cyl(Vector3(-19.4, 0.3, z + 0.7), 0.24, 0.6, m_wall, false)
	# a rope line with cloth hung on it, along the market's back edge
	for z in [-9.0, -1.0, 7.0]:
		_box(Vector3(-19.0, 1.5, z), Vector3(0.12, 3.0, 0.12), wood, false)
	var hang := [linen_red, linen_blue, linen, linen_red]
	var hi := 0
	for z in [-6.6, -3.4, 2.4, 5.6]:
		_box(Vector3(-19.0, 2.05, z), Vector3(0.04, 0.62, 1.15), hang[hi % hang.size()], false)
		hi += 1
	# people at the counters: three customers facing the stalls and two vendors behind them
	var labourer := "res://assets/cast/labourer_lod-f49d9e20.glb"
	var vendor := "res://assets/cast/vendor_lod-c3feeb4b.glb"
	var noble := "res://assets/cast/noblewoman_lod-694316df.glb"
	_stall_figure(labourer, Vector3(-7.2, 0, -2.2), PI, Color(0.92, 0.78, 0.66), Color(0.95, 0.92, 0.84), "shop1")
	_stall_figure(noble, Vector3(-7.0, 0, 5.4), PI * 0.9, Color(1.04, 0.94, 0.86), Color(0.86, 0.84, 0.80), "shop2")
	_stall_figure(labourer, Vector3(-14.4, 0, 0.0), PI, Color(0.86, 0.70, 0.58), Color(0.90, 0.86, 0.78), "shop3")
	_stall_figure(vendor, Vector3(-7.9, 0, -4.2), 0.0, Color(0.98, 0.86, 0.74), Color(0.92, 0.88, 0.80), "vend1")
	_stall_figure(vendor, Vector3(-14.5, 0, 5.0), 0.0, Color(0.90, 0.76, 0.64), Color(0.88, 0.84, 0.76), "vend2")

# the opening scene: the father standing before the throne, facing his son
func _build_intro() -> void:
	# the father is the painted pharaoh drawing from the sheet, standing before the throne.
	# the low-poly king that stood here is retired with the other mannequins, so no figure
	# in the court is a placeholder. The deathbed room keeps its own real 3D king model.
	father = _painted("pharaoh", Vector3(0, 0, -11.40), "pharaoh", "pharaoh_back")
	father.name = "Father"
	father.yaw = PI
	father_mouth = null

# the street outside the gate: mudbrick houses, stalls and palms along a packed-earth road
func _build_street() -> void:
	var earth := _std_mat(_tex("coast_sand_01_diff"), _tex("coast_sand_01_nor_gl"), _tex("coast_sand_01_rough"), 0.18, Color(0.84, 0.75, 0.62))
	_box(Vector3(0, -0.02, -47.0), Vector3(15.0, 0.1, 50.0), earth, false)
	for s in [-1.0, 1.0]:
		_box(Vector3(s * 7.9, 0.08, -47.0), Vector3(0.9, 0.2, 50.0), m_floor, false)
	var slots := [-26.0, -33.0, -40.0, -47.0, -54.0, -61.0]
	for s in [-1.0, 1.0]:
		for i in slots.size():
			var z: float = slots[i]
			var w: float = 6.4 + float((i * 7) % 3) * 0.7
			var d: float = 6.6
			var h: float = 3.5 + float((i * 5) % 3) * 0.55
			var x: float = s * (9.3 + d * 0.5)
			_house(x, z, d, w, h, s, i + (0 if s < 0.0 else 1))
	# market stalls down the road
	var stalls := [[-1.0, -30.0, 0], [1.0, -37.0, 1], [-1.0, -44.0, 2], [1.0, -51.0, 1], [-1.0, -58.0, 0]]
	for st in stalls:
		var sx: float = float(st[0]) * 6.1
		var sz: float = float(st[1])
		for px in [-1.0, 1.0]:
			for pz in [-1.0, 1.0]:
				_box(Vector3(sx + px * 1.15, 1.05, sz + pz * 1.15), Vector3(0.13, 2.1, 0.13), m_dark, false)
		var canopy: Material = [m_red, m_blue, m_gold][int(st[2])]
		_box(Vector3(sx, 2.2, sz), Vector3(2.9, 0.09, 2.9), canopy, false)
		_box(Vector3(sx, 0.5, sz), Vector3(2.4, 0.9, 1.0), m_wall)
		map_rects.append(Rect2(sx - 1.45, sz - 1.45, 2.9, 2.9))
		for b in 3:
			_cyl(Vector3(sx - 0.75 + float(b) * 0.75, 1.05, sz), 0.21, 0.32, m_gold, false)
	# jars and fire baskets along the kerbs
	for z in [-28.0, -35.5, -42.0, -49.5, -56.0, -63.0]:
		for s in [-1.0, 1.0]:
			_cyl(Vector3(s * 8.6, 0.36, z), 0.3, 0.72, m_wall)
			_cyl(Vector3(s * 8.6 + 0.55, 0.24, z + 0.5), 0.24, 0.48, m_wall)
	# a gatehouse closes the far end of the street so the vista ends in architecture, with a
	# real opening through it: the temple of Buto stands beyond and chapter 3 walks into it
	_box(Vector3(-5.2, 3.4, -71.0), Vector3(5.2, 6.8, 2.2), m_wall)
	_box(Vector3(5.2, 3.4, -71.0), Vector3(5.2, 6.8, 2.2), m_wall)
	_box(Vector3(0, 5.6, -71.0), Vector3(5.2, 2.4, 2.2), m_wall, false)
	_box(Vector3(0, 7.0, -71.0), Vector3(16.2, 0.55, 2.6), m_wall, false)
	for sx in [-1.0, 1.0]:
		_box(Vector3(sx * 6.5, 4.4, -70.3), Vector3(3.4, 8.8, 3.2), m_wall)
		_box(Vector3(sx * 6.5, 8.95, -70.3), Vector3(3.8, 0.45, 3.6), m_wall, false)
		_box(Vector3(sx * 6.5, 8.2, -69.1), Vector3(1.1, 1.2, 0.3), m_gold, false)
	# a doorway cut into one flat slab is what makes a gate read as unfinished: the opening
	# gets its own architecture, a stone jamb standing proud each side, a lintel course over
	# the head, a sill at the threshold, and a darker reveal inside so the wall's thickness
	# is visible from the street instead of a rectangle of shadow
	# dressed sandstone, not the temple's green stone: a gatehouse jamb in a colour from another
	# building reads as a mistake, and the wall it sits in is mudbrick
	var jamb := _std_mat(_tex("coast_sand_01_diff"), _tex("coast_sand_01_nor_gl"), _tex("coast_sand_01_rough"), 0.55, Color(0.74, 0.63, 0.48))
	# GATE_OLD=1 renders the gatehouse without this pass, so the before and after come from
	# the same camera on the same build instead of two builds apart
	if OS.get_environment("GATE_OLD") != "":
		map_rects.append(Rect2(-8.2, -72.2, 16.4, 2.4))
		return
	for sx in [-1.0, 1.0]:
		_box(Vector3(sx * 2.86, 2.20, -70.9), Vector3(0.62, 4.40, 2.50), jamb)
		_box(Vector3(sx * 2.86, 4.58, -70.9), Vector3(0.74, 0.32, 2.62), jamb, false)
		# the passage walls get a dressed face too, so walking through the gate is not walking
		# between two flat brown planes
		_box(Vector3(sx * 2.60, 2.20, -71.0), Vector3(0.06, 4.40, 2.00), jamb, false)
	_box(Vector3(0, 4.62, -70.9), Vector3(6.40, 0.44, 2.62), jamb, false)
	_box(Vector3(0, 0.11, -70.9), Vector3(5.30, 0.22, 2.62), jamb, false)
	# and the wall faces get courses, so the gatehouse is built masonry and not an extruded box
	# a course is a recess in the same masonry, not a black slot
	var course := _std_mat(_tex("coast_sand_01_diff"), _tex("coast_sand_01_nor_gl"), _tex("coast_sand_01_rough"), 0.55, Color(0.56, 0.47, 0.36))
	for sx in [-5.2, 5.2]:
		for i in 4:
			_box(Vector3(sx, 1.20 + float(i) * 1.55, -69.88), Vector3(5.10, 0.07, 0.06), course, false)
	for sx in [-6.5, 6.5]:
		for i in 5:
			_box(Vector3(sx, 1.10 + float(i) * 1.55, -68.68), Vector3(3.30, 0.07, 0.06), course, false)
	map_rects.append(Rect2(-8.2, -72.2, 16.4, 2.4))
	_palm(Vector3(-8.4, 0, -24.5))
	_palm(Vector3(8.4, 0, -33.5))
	_palm(Vector3(-8.4, 0, -46.5))
	_palm(Vector3(8.4, 0, -59.5))

# a mudbrick house: battered walls, a roof parapet, palm-beam ends under the eaves, a roof
# stair and a little roof clutter, so the street reads as built rather than extruded
func _house(x: float, z: float, d: float, w: float, h: float, s: float, variant: int) -> void:
	var inset := 0.17
	var hb: float = h * 0.42
	var hu: float = h - hb
	_box(Vector3(x, hb * 0.5, z), Vector3(d, hb, w), m_wall)
	_box(Vector3(x, hb + hu * 0.5, z), Vector3(d - inset * 2.0, hu, w - inset * 2.0), m_wall)
	map_rects.append(Rect2(x - d * 0.5, z - w * 0.5, d, w))
	var rd: float = d - inset * 2.0
	var rw: float = w - inset * 2.0
	# parapet ring: the strongest read of an Egyptian roof line
	var pw := 0.24
	var ph := 0.58
	for pz in [-1.0, 1.0]:
		_box(Vector3(x, h + ph * 0.5, z + pz * (rw * 0.5 - pw * 0.5)), Vector3(rd, ph, pw), m_wall, false)
	for px in [-1.0, 1.0]:
		_box(Vector3(x + px * (rd * 0.5 - pw * 0.5), h + ph * 0.5, z), Vector3(pw, ph, rw - pw * 2.0), m_wall, false)
	# door and one high window on the street face
	var fx: float = x - s * (d * 0.5)
	_box(Vector3(fx - s * 0.06, 1.05, z), Vector3(0.18, 2.1, 1.25), m_dark, false)
	_box(Vector3(fx - s * 0.06, 2.55, z + w * 0.27), Vector3(0.16, 0.75, 0.85), m_dark, false)
	# palm-beam ends poking out under the eaves
	var beams := int(w / 0.62)
	for b in beams:
		var bz: float = z - w * 0.5 + 0.5 + float(b) * 0.62
		_box(Vector3(fx - s * 0.19, h - 0.30, bz), Vector3(0.52, 0.17, 0.17), m_dark, false)
	# roof stair up one end
	var sz: float = z + (1.0 if variant % 2 == 0 else -1.0) * (w * 0.5 - 1.35)
	_box(Vector3(x, h + 0.55, sz), Vector3(2.3, 1.1, 1.5), m_wall)
	for st in 3:
		_box(Vector3(x + s * 0.5, h + 0.16 + float(st) * 0.32, sz + (0.95 - float(st) * 0.32)), Vector3(1.5, 0.32, 0.3), m_wall, false)
	if variant % 3 == 1:
		# upper room with its own parapet
		_box(Vector3(x, h + 1.55, z - w * 0.10), Vector3(d * 0.70, 3.0, w * 0.60), m_wall)
		_box(Vector3(x, h + 3.18, z - w * 0.10), Vector3(d * 0.76, 0.30, w * 0.66), m_wall, false)
		_box(Vector3(fx - s * 0.05, h + 1.9, z - w * 0.10), Vector3(0.16, 1.0, 0.8), m_dark, false)
	if variant % 3 == 2:
		# roof jars and a mat awning on poles
		_cyl(Vector3(x + 0.95, h + 0.5, z - w * 0.18), 0.26, 0.62, m_wall, false)
		_cyl(Vector3(x + 0.35, h + 0.4, z - w * 0.18 - 0.75), 0.22, 0.44, m_wall, false)
		_box(Vector3(x - 1.15, h + 1.55, z + w * 0.22), Vector3(1.9, 0.08, 2.1), m_red, false)
		for px in [-1.0, 1.0]:
			_box(Vector3(x - 1.15 + px * 0.85, h + 0.85, z + w * 0.22), Vector3(0.1, 1.35, 0.1), m_dark, false)

# a worn stone pavement down the street, laid in a running bond of irregular flags,
# so the road reads as built rather than as open desert
func _build_street_paving() -> void:
	# the street had no floor collider at all: anyone who walked out of the gate fell through
	# the world. one invisible slab, top flush with the top of the paving flags (0.10).
	var floor_body := StaticBody3D.new()
	var floor_cs := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(17.0, 0.4, 53.0)
	floor_cs.shape = floor_shape
	floor_body.add_child(floor_cs)
	floor_body.position = Vector3(0, -0.10, -47.0)
	level.add_child(floor_body)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	var bm := BoxMesh.new()
	bm.size = Vector3(0.95, 0.09, 0.58)
	mm.mesh = bm
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261208
	var xforms: Array = []
	var cols: Array = []
	var z := -23.2
	var row := 0
	while z > -69.4:
		var shift: float = 0.54 if row % 2 == 1 else 0.0
		var x := -6.30 + shift
		while x < 6.45:
			var sc: float = 0.90 + rng.randf() * 0.16
			var t := Transform3D()
			t = t.rotated(Vector3.UP, rng.randf_range(-0.035, 0.035))
			t = t.scaled(Vector3(sc, 1.0, 0.90 + rng.randf() * 0.18))
			t.origin = Vector3(x + rng.randf_range(-0.03, 0.03), 0.055, z + rng.randf_range(-0.02, 0.02))
			xforms.append(t)
			var v: float = 0.80 + rng.randf() * 0.20
			if rng.randf() < 0.12:
				v *= 0.82
			cols.append(Color(v * 0.97, v * 0.90, v * 0.79))
			x += 1.04
		z -= 0.62
		row += 1
	_box(Vector3(0, 0.02, -46.2), Vector3(13.2, 0.07, 47.6), m_mortar, false)
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
		mm.set_instance_color(i, cols[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "StreetPaving"
	mmi.multimesh = mm
	mmi.material_override = m_pave
	level.add_child(mmi)

func _palm(base: Vector3) -> void:
	var bark := _npc_mat(Color(0.36, 0.29, 0.21), 0.95)
	var leaf := _npc_mat(Color(0.24, 0.30, 0.17), 0.9)
	var date := _npc_mat(Color(0.52, 0.34, 0.14), 0.85)
	var h := 7.4
	var segs := 8
	for i in segs:
		var t: float = float(i) / float(segs)
		var r: float = 0.30 - 0.15 * t
		var pos: Vector3 = base + Vector3(0.05 * float(i) * float(i) * 0.14, h * (t + 0.5 / float(segs)), 0.0)
		var seg := _cyl(pos, r, h / float(segs) + 0.06, bark, i == 0)
		seg.rotation.z = -0.045
		if i % 2 == 1:
			var ring := _cyl(pos, r * 1.14, 0.13, bark, false)
			ring.rotation.z = -0.045
	var top: Vector3 = base + Vector3(0.05 * float(segs) * float(segs) * 0.14, h, 0.0)
	var crown := MeshInstance3D.new()
	var cm := SphereMesh.new()
	cm.radius = 0.30
	cm.height = 0.44
	cm.radial_segments = 10
	cm.rings = 6
	crown.mesh = cm
	crown.material_override = bark
	crown.position = top
	level.add_child(crown)
	for d in 6:
		var a2: float = TAU * float(d) / 6.0
		var berry := MeshInstance3D.new()
		var bms := SphereMesh.new()
		bms.radius = 0.10
		bms.height = 0.20
		bms.radial_segments = 8
		bms.rings = 5
		berry.mesh = bms
		berry.material_override = date
		berry.position = top + Vector3(cos(a2) * 0.28, -0.24, sin(a2) * 0.28)
		level.add_child(berry)
	# fronds: three tapered segments each, arcing up out of the crown and drooping at the tip
	var n := 9
	for f in n:
		var a3: float = TAU * float(f) / float(n) + 0.25
		var dir := Vector3(cos(a3), 0.0, sin(a3))
		var p: Vector3 = top + Vector3(0, 0.16, 0)
		var pitch: float = 0.62 if f % 2 == 0 else 0.48
		for k in 3:
			var l: float = [1.30, 1.20, 1.00][k]
			var seg2 := MeshInstance3D.new()
			var bm2 := BoxMesh.new()
			bm2.size = Vector3(0.36 - 0.07 * float(k), 0.055, l)
			seg2.mesh = bm2
			seg2.material_override = leaf
			seg2.position = p + dir * (l * 0.5 * cos(pitch)) + Vector3(0, l * 0.5 * sin(pitch), 0)
			seg2.rotation.y = -a3 + PI * 0.5
			seg2.rotation.x = -pitch
			level.add_child(seg2)
			p = p + dir * (l * cos(pitch)) + Vector3(0, l * sin(pitch), 0)
			pitch -= 0.42

func _build_map_data() -> void:
	# keep whatever the street already registered, then add the palace compound
	for r in [
		Rect2(-23.3, -23.3, 46.6, 46.6),
		Rect2(-11.1, -24.0, 7.0, 3.4),
		Rect2(4.1, -24.0, 7.0, 3.4),
		Rect2(-9.5, -22.0, 19.0, 8.0),
		Rect2(-2.1, -20.8, 4.2, 3.0),
		Rect2(-2.7, -4.6, 5.4, 3.2),
		Rect2(-3.2, 5.8, 6.4, 1.4),
		Rect2(8.4, 1.4, 1.2, 1.2),
		Rect2(9.75, 2.15, 0.9, 0.9),
		Rect2(-10.0, 7.5, 1.0, 1.0),
	]:
		map_rects.append(r)
	map_cols = []
	for side in [-1.0, 1.0]:
		var z := -14.0
		while z <= 14.0:
			map_cols.append(Vector3(side * 17.0, 0.0, z))
			z += 5.6

# the deathbed chamber is built at the courtyard centre, four metres up, and it used to be
# visible from the moment the world loaded: a dark 5.8 m wall hanging over the gate in every
# courtyard frame, and an invisible collider standing in the middle of the yard. It is hidden
# until chapter 1's deathbed scene asks for it.
func set_room_visible(on: bool) -> void:
	var room: Node = level.get_node_or_null("Deathbed")
	if room == null:
		return
	(room as Node3D).visible = on
	for b in room.find_children("*", "StaticBody3D", true, false):
		(b as StaticBody3D).collision_layer = 1 if on else 0

func _spawn_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.set_script(load("res://scripts/player.gd"))
	player.position = Vector3(0, 1.4, 17.0)
	add_child(player)
	_blob(player, 0.46, 1.4)
	player.setup(self)

func _setup_hud() -> void:
	hud = CanvasLayer.new()
	hud.name = "HUD"
	hud.set_script(load("res://scripts/hud.gd"))
	add_child(hud)
	player.hud = hud
	hud.world = self


func _batch_late() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	load("res://scripts/batch.gd").movers_kept.clear()
	var b2: Dictionary = load("res://scripts/batch.gd").batch(level, true)
	print("BATCH2 batches=", b2["batches"], " hidden=", b2["hidden"], " groups=", b2["groups"])
	var kept: Array = load("res://scripts/batch.gd").movers_kept
	print("BATCH2 kept=", kept.size())
	var seen := {}
	for k in kept:
		var why: String = String(k[1])
		seen[why] = int(seen.get(why, 0)) + 1
	for why in seen:
		print("BATCH2 kept_reason ", why, " n=", seen[why])

func _sun_disc() -> void:
	# 512 px and a falloff that reaches zero gradually: the first version's alpha edge
	# stair-stepped at 3x, which read as a dithered ring around the disc.
	var N := 512
	var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var c := float(N) * 0.5
	for y in N:
		for x in N:
			var d := Vector2(float(x) + 0.5 - c, float(y) + 0.5 - c).length() / c
			# one continuous field: the disc's rim and the halo's peak meet, so there is no
			# ring where one ends and the other begins (that dip read as a dark circle)
			var core_a := smoothstep(0.205, 0.085, d)
			var halo_a := pow(maxf(0.0, 1.0 - d), 2.2) * 0.66
			var a := clampf(core_a + halo_a * (1.0 - core_a * 0.55), 0.0, 1.0)
			var col := Color(1.0, 0.86, 0.56).lerp(Color(1.0, 0.96, 0.86), core_a)
			col.a = a
			img.set_pixel(x, y, col)
	img.generate_mipmaps()
	var tex := ImageTexture.create_from_image(img)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_texture = tex
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# mix, not add: an additive halo over a saturated blue sky always reads cool, because the
	# sky's blue is added to the sun's warmth. Mixing lets the warm halo actually paint the sky.
	m.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.no_depth_test = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_receive_shadows = true
	var q := QuadMesh.new()
	q.size = Vector2(78.0, 78.0)
	var disc := MeshInstance3D.new()
	disc.name = "SunDisc"
	disc.mesh = q
	disc.material_override = m
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# straight down the light's own axis, so the disc and the shadows agree
	var sdir := sun.global_transform.basis.z.normalized()
	disc.position = sdir * 620.0
	add_child(disc)


# --- combat harness ---------------------------------------------------------
# COMBATTEST=1 STORY=0 ATKLOG=1: one full encounter, both directions, printed as numbers.
#   A: the enemy attacks a player who does nothing, and takes his health down
#   B: the player kills him
#   C: a second enemy kills the player at low health, and the encounter restarts
# A frame is saved the moment the player is struck, so the enemy's swing is in the shot.
func _spawn_enemy(ahead: float) -> Node:
	var fwd: Vector3 = -player.pitch_node.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var at: Vector3 = player.global_position + fwd * ahead
	at.y = player.global_position.y
	var e := CharacterBody3D.new()
	e.set_script(load("res://scripts/enemy.gd"))
	add_child(e)
	e.setup(self, at, 0.0)
	return e

func _combat_test() -> void:
	await get_tree().create_timer(1.4).timeout
	player.scripted = true
	var e: Node = _spawn_enemy(2.0)
	await get_tree().create_timer(1.0).timeout
	# a side camera on the pair: from behind the player the two bodies overlap and the frame
	# proves nothing about who is swinging at whom
	var cam := Camera3D.new()
	cam.fov = 42.0
	cam.near = 0.05
	cam.far = 2000.0
	add_child(cam)
	var mid: Vector3 = (player.global_position + e.global_position) * 0.5
	var side: Vector3 = mid + player.global_transform.basis.x * -4.6
	side.y = player.global_position.y + 1.75
	cam.position = side
	cam.look_at(mid + Vector3(0, 1.0, 0), Vector3.UP)
	cam.current = true
	await get_tree().create_timer(0.4).timeout
	print("COMBAT start enemy=", e.hp, " player=", player.hp)
	# A: the enemy attacks, the player stands still
	var shot := false
	var t := 0.0
	while t < 6.0:
		await get_tree().create_timer(0.1).timeout
		t += 0.1
		if not shot and player.hurt_t > 0.12:
			shot = true
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("/downloads/shots/combat_hit.png")
			print("COMBAT shot at player hp=", player.hp)
	print("COMBAT after A player=", player.hp, " enemy=", e.hp)
	# B: the player kills him
	for i in range(3):
		player.s_attack = true
		await get_tree().create_timer(0.15).timeout
		player.s_attack = false
		await get_tree().create_timer(0.85).timeout
		print("COMBAT after swing ", i + 1, " enemy=", e.hp, " dead=", e.dead)
	# C: a second enemy, the player nearly dead
	var e2: Node = _spawn_enemy(1.8)
	e2.engaged = true
	player.hp = 10.0
	if player.hud != null:
		player.hud.health = 10.0
	await get_tree().create_timer(4.0).timeout
	print("COMBAT after C player=", player.hp, " dead=", player.dead)
	await get_tree().create_timer(3.0).timeout
	print("COMBAT end player=", player.hp, " dead=", player.dead, " pos=", player.global_position)
	get_tree().quit()

# FACETEST=1 STORY=0: three close frames of the player's head and hands, from the front, three
# quarters and at the sword hand, because the poses that matter are the ones seen from the front.
func _face_test() -> void:
	await get_tree().create_timer(1.6).timeout
	player.scripted = true
	var cam := Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.02
	cam.far = 2000.0
	add_child(cam)
	cam.current = true
	var head: Vector3 = player.global_position + Vector3(0, 1.62, 0)
	var fwd: Vector3 = -player.global_transform.basis.z
	for spec in [["front", fwd, 1.35], ["three_quarter", (fwd + player.global_transform.basis.x * 0.85).normalized(), 1.35], ["hand", fwd, 2.4]]:
		var dir: Vector3 = spec[1]
		var dist: float = spec[2]
		var look: Vector3 = head if spec[0] != "hand" else player.global_position + Vector3(0, 1.05, 0)
		cam.position = look + dir * dist + Vector3(0, 0.06, 0)
		cam.look_at(look, Vector3.UP)
		await get_tree().create_timer(0.45).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/face_%s.png" % spec[0])
		print("FACE shot ", spec[0])
	# and the same head while guarding, so the blade is judged against the face it crosses
	player.s_block = true
	await get_tree().create_timer(0.7).timeout
	cam.position = head + fwd * 1.5 + Vector3(0, 0.06, 0)
	cam.look_at(head, Vector3.UP)
	await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/face_guard.png")
	print("FACE shot guard")
	get_tree().quit()

# DEFENCETEST=1 STORY=0 ATKLOG=1: the same enemy, three answers, printed as numbers.
#   A: no defence, the blow lands and takes health
#   B: the guard held, the same blow is absorbed and costs stamina instead
#   C: a dodge timed inside the enemy's swing, the blow passes through and the player is out of reach
func _defence_test() -> void:
	await get_tree().create_timer(1.4).timeout
	player.scripted = true
	var e: Node = _spawn_enemy(2.2)
	e.engaged = true
	await get_tree().create_timer(1.0).timeout
	var cam := Camera3D.new()
	cam.fov = 42.0
	cam.near = 0.05
	cam.far = 2000.0
	add_child(cam)
	var mid: Vector3 = (player.global_position + e.global_position) * 0.5
	var side: Vector3 = mid + player.global_transform.basis.x * -4.4
	side.y = player.global_position.y + 1.7
	cam.position = side
	cam.look_at(mid + Vector3(0, 1.0, 0), Vector3.UP)
	cam.current = true
	await get_tree().create_timer(0.4).timeout
	print("DEF start player=", player.hp, " enemy=", e.hp, " range=", player.global_position.distance_to(e.global_position))
	# A: nothing
	var hp0: float = player.hp
	var t := 0.0
	while t < 3.4:
		await get_tree().create_timer(0.1).timeout
		t += 0.1
	print("DEF A unguarded hp ", hp0, " -> ", player.hp, " lost=", hp0 - player.hp)
	# B: the guard held, and a frame of it
	player.hp = 100.0
	player.stamina = 1.0
	if player.hud != null:
		player.hud.health = 100.0
	player.s_block = true
	var b0: float = player.hp
	var shot := false
	t = 0.0
	while t < 4.0:
		await get_tree().create_timer(0.1).timeout
		t += 0.1
		if not shot and player.blocking and float(e.get("atk_t")) > 0.20:
			shot = true
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("/downloads/shots/def_block.png")
			print("DEF B frame at player hp=", player.hp)
	print("DEF B guard held hp ", b0, " -> ", player.hp, " blocks=", player.blocks_made, " stamina=", player.stamina, " guard_breaks=", player.guard_breaks)
	player.s_block = false
	# C1: a dodge inside a swing that is already in flight
	player.hp = 100.0
	player.stamina = 1.0
	if player.hud != null:
		player.hud.health = 100.0
	await get_tree().create_timer(1.4).timeout
	var p0: Vector3 = player.global_position
	var fired := false
	var hp_at_fire := 0.0
	var shot2 := false
	t = 0.0
	while t < 3.0 and not fired:
		await get_tree().create_timer(0.04).timeout
		t += 0.04
		var at: float = float(e.get("atk_t"))
		if at > 0.36:
			fired = true
			hp_at_fire = player.hp
			player.s_dodge = true
			print("DEF C dodge fired at enemy atk_t=", at, " range=", player.global_position.distance_to(e.global_position))
	await get_tree().create_timer(0.14).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/def_dodge.png")
	shot2 = true
	await get_tree().create_timer(0.40).timeout
	var hp_after: float = player.hp
	e.set("engaged", false)
	print("DEF C the swing in flight: hp ", hp_at_fire, " -> ", hp_after, " moved=", p0.distance_to(player.global_position), " range now=", player.global_position.distance_to(e.global_position), " dodges=", player.dodges_made)
	# C2: a blow that lands while the window is open, with nothing else in play
	player.hp = 100.0
	player._iframe = 0.30
	player.hurt(12.0, player.global_position + Vector3(0, 0, 1))
	print("DEF C2 window open: hp after a 12 blow = ", player.hp, " avoided=", player.dodges_avoided)
	player._iframe = 0.0
	player.hurt(12.0, player.global_position + Vector3(0, 0, 1))
	print("DEF C2 window closed: hp after a 12 blow = ", player.hp)
	await get_tree().create_timer(0.5).timeout
	print("DEF end player=", player.hp, " dead=", player.dead)
	get_tree().quit()

# BLADETEST=1 STORY=0: four frames of the sword from the side, idle and at the moment the blow
# lands, at two rolls about its own long axis. Same build, same pose, one variable.
func _blade_test() -> void:
	await get_tree().create_timer(1.6).timeout
	player.scripted = true
	var cam := Camera3D.new()
	cam.fov = 45.0
	cam.near = 0.05
	cam.far = 2000.0
	add_child(cam)
	var side: Vector3 = player.global_position + player.global_transform.basis.x * -4.4
	side.y = player.global_position.y + 1.7
	cam.position = side
	cam.look_at(player.global_position + Vector3(0, 1.05, 0), Vector3.UP)
	cam.current = true
	await get_tree().create_timer(0.6).timeout
	for roll in [0.0, PI * 0.5]:
		player._sword.rotation.y = roll
		await get_tree().create_timer(0.25).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/blade_idle_%d.png" % int(rad_to_deg(roll)))
		print("BLADE idle roll=", int(rad_to_deg(roll)))
	for roll in [0.0, PI * 0.5]:
		player._sword.rotation.y = roll
		await get_tree().create_timer(0.3).timeout
		player.s_attack = true
		await get_tree().create_timer(0.26).timeout
		player.s_attack = false
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/blade_swing_%d.png" % int(rad_to_deg(roll)))
		print("BLADE swing roll=", int(rad_to_deg(roll)))
		await get_tree().create_timer(1.0).timeout
	get_tree().quit()


# --- the chapter-1 yard fight ------------------------------------------------
var encounter: Node

func _yard_fight_later() -> void:
	await get_tree().create_timer(1.6).timeout
	start_yard_fight()
	if OS.get_environment("FIGHTTEST") != "":
		_fight_test()

func start_yard_fight() -> void:
	if encounter != null:
		return
	encounter = Node.new()
	encounter.name = "Encounter"
	encounter.set_script(load("res://scripts/encounter.gd"))
	add_child(encounter)
	var fwd: Vector3 = -player.pitch_node.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var right: Vector3 = player.global_transform.basis.x
	right.y = 0.0
	right = right.normalized()
	var spots := [
		player.global_position + fwd * 3.2,
		player.global_position + fwd * 3.6 + right * 2.6,
	]
	encounter.setup(self, spots)

func on_enemy_died(e) -> void:
	if encounter != null:
		encounter.on_enemy_died(e)

func on_player_died(p) -> void:
	if encounter != null:
		encounter.on_player_died(p)

# FIGHTTEST=1 STORY=0 SHOW_TOUCH=1 NOBOOTLOG=1: prove the encounter both ways, fast.
#   A: the player is nearly dead and stands still -> ENCOUNTER LOST and a fresh spawn
#   B: both enemies are put down -> ENCOUNTER WON
func _fight_test() -> void:
	await get_tree().create_timer(0.8).timeout
	player.scripted = true
	print("FIGHT start enemies=", encounter.enemies.size(), " player=", player.hp)
	# B first: both enemies put down, straight through the enemy's own damage entry point
	for e in encounter.enemies:
		if is_instance_valid(e):
			e.hit(34.0, player.global_position)
			await get_tree().create_timer(0.3).timeout
			e.hit(34.0, player.global_position)
			await get_tree().create_timer(0.3).timeout
			e.hit(34.0, player.global_position)
			await get_tree().create_timer(0.4).timeout
	print("FIGHT B alive=", encounter.alive, " won=", encounter.won)
	# reset the fight, then lose it: the player stands still on low health
	encounter.won = false
	encounter.spawn_all()
	player.hp = 12.0
	if player.hud != null:
		player.hud.health = 12.0
	var t := 0.0
	while t < 5.0 and not player.dead:
		await get_tree().create_timer(0.2).timeout
		t += 0.2
	print("FIGHT A player dead=", player.dead, " hp=", player.hp)
	await get_tree().create_timer(3.2).timeout
	print("FIGHT A after restart: enemies=", encounter.enemies.size(), " alive=", encounter.alive, " player=", player.hp, " dead=", player.dead)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/fight_test.png")
	print("FIGHT shot saved")
	get_tree().quit()


# YARDSTILL=1 STORY=0 NOBOOTLOG=1: one clean frame of what chapter 1 looks like standing in the
# courtyard, from the player's own follow camera at walking height, with no HUD.
func _yard_still() -> void:
	await get_tree().create_timer(1.8).timeout
	player.scripted = true
	if hud != null:
		hud.visible = false
	player.cam_yaw = 0.0
	player.cam_pitch = -0.05
	await get_tree().create_timer(1.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/yard_still.png")
	print("YARDSTILL saved")
	get_tree().quit()
