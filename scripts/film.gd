extends Node
# Offline film render of the opening. Run with STORYTEST=film FILM=court|bed|crown, FILM_T0 (seconds
# into the scene to start from) and Godot's --write-movie --fixed-fps. Everything is a function of
# the scene time t, so a scene can be rendered in pieces and joined.

var world: Node3D
var hud
var player
var room: Node3D
var cam: Camera3D
var scene := ""
var t0 := 0.0
var t := 0.0
var fps := float(OS.get_environment("FILM_FPS")) if OS.get_environment("FILM_FPS") != "" else 24.0
var started := false
var bodies: Array = []
var lamps: Array = []
var lamp_base: Array = []
var _past1 := false
const LINE_T := [3.5, 18.6, 23.6, 56.8]
const LINE_W := ["الأب", "نعرمر", "الأب", "نعرمر"]
const LINE_TXT := [
	["نعرمر... اقترب. الجسد يفنى، لكن الحلم لا يموت إلا إذا تخلى عنه صاحبه."],
	["أنت عمود الجنوب يا أبي، لن تنكسر."],
	["الجنوب وحده لا يكفي... انظر إلى النيل، إنه يبدأ من عندنا وينتهي في الشمال، فلماذا ينقسم شعبه؟",
	 "حلمتُ طوال عمري أن أجمع التاج الأبيض والأحمر على رأس واحدة... تحت اسم واحد وراية واحدة. لا تترك أخي في الشمال فريسة للطغاة. أعدني يا بني..."],
	["أقسم لك يا أبي، لن يهدأ لي بال حتى أرى هذه الأرض وطناً واحداً، مهما كلفني الأمر."],
]
const LINE_LEN := [14.48, 4.40, 32.56, 9.40]

const KEYS := [
	[0.0, Vector3(2.4, 1.9, 1.9), Vector3(0.5, 1.0, -0.4)],
	[3.5, Vector3(0.8, 1.95, 2.5), Vector3(0.45, 1.1, -0.6)],
	[18.0, Vector3(0.0, 1.9, 2.3), Vector3(0.25, 1.0, -0.7)],
	[23.6, Vector3(-1.0, 1.65, 1.5), Vector3(0.35, 1.0, -0.5)],
	[40.0, Vector3(-1.15, 1.6, 0.0), Vector3(0.3, 0.95, -0.6)],
	[56.8, Vector3(1.7, 1.55, 1.6), Vector3(0.85, 1.2, -0.5)],
	[70.0, Vector3(1.35, 1.6, 1.25), Vector3(0.85, 1.2, -0.5)],
]

func _ready() -> void:
	world = get_parent()
	scene = OS.get_environment("FILM")
	t0 = float(OS.get_environment("FILM_T0")) if OS.get_environment("FILM_T0") != "" else 0.0
	t = t0
	hud = world.hud
	player = world.player
	room = world.level.get_node_or_null("Deathbed")
	hud.cinematic = true
	hud.objective = ""
	if world.father != null:
		world.father.visible = false
	if scene == "bed":
		_bed_setup()
	elif scene == "crown":
		_crown_setup()
	elif scene == "court":
		_court_setup()
	elif scene == "walk":
		_walk_setup()
	elif scene == "run":
		_run_setup()
	started = true

func _kcam(tt: float) -> Array:
	var i := 0
	while i < KEYS.size() - 2 and tt >= float(KEYS[i + 1][0]):
		i += 1
	var a = KEYS[i]
	var b = KEYS[i + 1]
	var k: float = clampf((tt - float(a[0])) / (float(b[0]) - float(a[0])), 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	return [(a[1] as Vector3).lerp(b[1], k), (a[2] as Vector3).lerp(b[2], k)]

func _bed_setup() -> void:
	cam = Camera3D.new()
	cam.fov = 48.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	for n in room.find_children("*", "MeshInstance3D", true, false):
		var m := n as MeshInstance3D
		if m.mesh != null and (m.mesh.resource_path.contains("torso") or m.mesh.resource_path.contains("bed_sheet") or m.mesh.resource_path.contains("bed_cloth")):
			bodies.append(m)
	lamps = room.find_children("*", "OmniLight3D", true, false)
	for l in lamps:
		lamp_base.append((l as OmniLight3D).light_energy)
	player.scripted = true
	player.s_sprint = false
	player.s_dir = Vector2.ZERO
	# Narmer comes in through the door and walks to the bedside (first 3 s)
	var door: Vector3 = room.to_global(Vector3(4.2, 0.3, 0.0))
	if false:
		player.global_position = door
	else:
		player.global_position = room.to_global(Vector3(0.85, 0.3, -0.55))
		_face_bed()
	player.velocity = Vector3.ZERO

func _face_bed() -> void:
	var toward: Vector3 = room.to_global(Vector3(0.0, 0.0, -0.40)) - player.global_position
	player.model.rotation.y = atan2(toward.x, toward.z)
	player._yaw_prev = player.model.rotation.y

func _process(delta: float) -> void:
	if not started:
		return
	t += 1.0 / fps
	if t >= t0 + float(OS.get_environment("FILM_DUR")) - 0.001:
		print("FILMDBG end pos=", player.global_position)
		get_tree().quit()
		return
	if scene == "bed":
		_bed(t)
	elif scene == "crown":
		_crown(t)
	elif scene == "court":
		_court(t)
	elif scene == "walk":
		_walk(t)
	elif scene == "run":
		_run(t)

const OFF := 8.0
func _bed(raw: float) -> void:
	var tt := raw - OFF
	var ck: Array = _kcam(tt)
	cam.global_position = room.to_global(ck[0])
	cam.look_at(room.to_global(ck[1]), Vector3.UP)
	# walking in: from the door to the bedside, heading set through the camera yaw
	if false:
		var wp1: Vector3 = room.to_global(Vector3(1.9, 0.3, 0.0))
		var wp2: Vector3 = room.to_global(Vector3(0.85, 0.3, -0.55))
		var cur: Vector3 = player.global_position
		var to: Vector3 = wp1
		if Vector2(cur.x - wp1.x, cur.z - wp1.z).length() < 0.35 or _past1:
			_past1 = true
			to = wp2
		var d: Vector3 = to - cur
		d.y = 0.0
		if d.length() > 0.18:
			player.cam_yaw = atan2(-d.x, -d.z)
			player.s_dir = Vector2(0, 0.55)
		else:
			player.s_dir = Vector2.ZERO
			_face_bed()
	else:
		player.s_dir = Vector2.ZERO
		if tt < 3.9:
			_face_bed()
	# the father breathes, slower and shallower until the end
	var alive := tt < 66.4
	var amp := 0.020 if alive else 0.0
	if alive and tt > 40.0:
		amp = 0.013
	for b in bodies:
		(b as Node3D).scale = Vector3(1, 1, 1.0 + amp * sin(tt * 1.5))
	# lamp: a small flicker, sinking at the death
	for i in lamps.size():
		var l := lamps[i] as OmniLight3D
		var base: float = lamp_base[i]
		var flick := 1.0 + 0.05 * sin(tt * 9.0) + 0.03 * sin(tt * 17.3)
		if tt > 66.4:
			base *= lerpf(1.0, 0.06, clampf((tt - 66.4) / 2.6, 0.0, 1.0))
		l.light_energy = base * flick
	# subtitles
	hud.clear_line()
	for i in 4:
		var s: float = LINE_T[i]
		if tt >= s and tt < s + float(LINE_LEN[i]) + 0.4:
			var parts: Array = LINE_TXT[i]
			var idx := 0
			if parts.size() > 1 and tt > s + float(LINE_LEN[i]) * 0.42:
				idx = 1
			hud.show_line(LINE_W[i], parts[idx])
	if tt >= 66.6 and tt < 69.4:
		hud.show_line("", "(يموت الأب)")
	hud.fade = clampf(1.0 - raw / 1.2, 0.0, 1.0) + clampf((tt - 69.0) / 1.0, 0.0, 1.0)
	hud.root.queue_redraw()

func _court_setup() -> void:
	hud.cinematic = false
	player.scripted = true
	player.s_sprint = true
	player.global_position = Vector3(20.5, 1.0, 0.0)
	var d: Vector3 = Vector3(4.0, 0.0, 0.0) - player.global_position
	player.cam_yaw = atan2(-d.x, -d.z)
	player.snap_camera()

var _foot := false
func _court(tt: float) -> void:
	var p: Vector3 = player.global_position
	var tgt := Vector3(4.0, 0.0, 0.0)
	if _foot or Vector2(p.x - tgt.x, p.z - tgt.z).length() < 0.8:
		_foot = true
		tgt = Vector3(4.0, 0.0, 0.0)
	var d: Vector3 = tgt - p
	player.cam_yaw = atan2(-d.x, -d.z)
	player.s_dir = Vector2(0, 1.0) if tt > 0.4 else Vector2.ZERO
	hud.fade = clampf(1.0 - tt / 1.0, 0.0, 1.0) + clampf((tt - 9.2) / 0.8, 0.0, 1.0)
	hud.root.queue_redraw()

var actors := {}
const SPOTS := {"pharaoh": Vector3(0, 0, -16.8), "guard": Vector3(-2.9, 0, -16.0), "official": Vector3(-4.2, 0, -16.3),
	"lady": Vector3(-5.4, 0, -16.6), "servant": Vector3(2.9, 0, -16.0), "citizen": Vector3(4.2, 0, -16.3)}
const STARTS := {"pharaoh": Vector3(0, 0, -7.5), "guard": Vector3(-9.0, 0, -6.0), "official": Vector3(-10.0, 0, -9.0),
	"lady": Vector3(-11.0, 0, -7.0), "servant": Vector3(9.0, 0, -6.5), "citizen": Vector3(10.0, 0, -9.0)}

var crown: Node3D
var flash: OmniLight3D
var _arrived := false
const CROWN_SPOTS := {"guard": Vector3(-3.4, 0, -15.0), "lady": Vector3(-5.4, 0, -16.2), "servant": Vector3(3.4, 0, -15.0), "citizen": Vector3(5.4, 0, -16.2)}
const CROWN_STARTS := {"guard": Vector3(-9.0, 0, -6.0), "lady": Vector3(-11.0, 0, -8.0), "servant": Vector3(9.0, 0, -6.5), "citizen": Vector3(11.0, 0, -9.0)}
const CKEYS := [
	[0.0, Vector3(0.0, 3.4, -0.5), Vector3(0.0, 1.6, -6.0)],
	[5.0, Vector3(1.6, 2.8, -6.0), Vector3(0.0, 1.9, -11.0)],
	[7.5, Vector3(0.8, 2.5, -7.0), Vector3(0.0, 2.2, -11.0)],
	[11.0, Vector3(0.3, 2.5, -7.8), Vector3(0.0, 2.3, -11.0)],
	[14.5, Vector3(0.0, 4.4, -3.5), Vector3(0.0, 1.9, -12.5)],
	[16.0, Vector3(0.0, 4.4, -3.5), Vector3(0.0, 1.9, -12.5)],
]

func _mm(col: Color, glow: float = 0.0, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = metal
	m.roughness = 0.4
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = glow
	return m

func _part(parent: Node3D, mesh: Mesh, mat: Material, pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)

# the double crown: red crown below, white crown above, gold band and a gold serpent at the front
func _make_crown() -> Node3D:
	var c := Node3D.new()
	var red := CylinderMesh.new()
	red.top_radius = 0.17
	red.bottom_radius = 0.19
	red.height = 0.24
	_part(c, red, _mm(Color(0.75, 0.10, 0.08), 0.4), Vector3(0, 0.12, 0))
	var white := CylinderMesh.new()
	white.top_radius = 0.09
	white.bottom_radius = 0.15
	white.height = 0.40
	_part(c, white, _mm(Color(0.97, 0.95, 0.88), 0.5), Vector3(0, 0.44, 0))
	var knob := SphereMesh.new()
	knob.radius = 0.09
	knob.height = 0.18
	_part(c, knob, _mm(Color(0.97, 0.95, 0.88), 0.5), Vector3(0, 0.66, 0))
	var band := CylinderMesh.new()
	band.top_radius = 0.20
	band.bottom_radius = 0.20
	band.height = 0.05
	_part(c, band, _mm(Color(1.0, 0.8, 0.3), 1.0, 0.8), Vector3(0, 0.24, 0))
	var cobra := SphereMesh.new()
	cobra.radius = 0.04
	cobra.height = 0.10
	_part(c, cobra, _mm(Color(1.0, 0.8, 0.3), 1.2, 0.8), Vector3(0, 0.30, 0.19))
	return c

func _crown_setup() -> void:
	hud.cinematic = true
	cam = Camera3D.new()
	cam.fov = 46.0
	world.add_child(cam)
	cam.current = true
	for tag in ["pharaoh", "guard", "official", "lady", "servant", "citizen"]:
		var a = world.level.get_node_or_null("Cast_" + tag)
		actors[tag] = a
		a.path = []
		a.speed = 0.0
		a.wander = 0.0
	actors["pharaoh"].position = Vector3(60, 0, 60)
	crown = _make_crown()
	world.add_child(crown)
	flash = OmniLight3D.new()
	flash.light_color = Color(1.0, 0.85, 0.5)
	flash.light_energy = 0.0
	flash.omni_range = 9.0
	world.add_child(flash)
	player.scripted = true
	player.s_sprint = false
	player.global_position = Vector3(0.0, 1.0, -5.0)
	player.cam_yaw = 0.0
	player.snap_camera()

func _ck(tt: float) -> Array:
	var i := 0
	while i < CKEYS.size() - 2 and tt >= float(CKEYS[i + 1][0]):
		i += 1
	var a = CKEYS[i]
	var b = CKEYS[i + 1]
	var k: float = clampf((tt - float(a[0])) / (float(b[0]) - float(a[0])), 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	return [(a[1] as Vector3).lerp(b[1], k), (a[2] as Vector3).lerp(b[2], k)]

func _crown(raw: float) -> void:
	var tt := raw * 1.25
	var H := Vector3(0.0, 0.06, -11.0)
	# Narmer walks up to the dais under his own physics, then turns to face the room
	var hp: Vector3 = player.global_position
	if not _arrived and Vector2(hp.x - H.x, hp.z - H.z).length() < 0.5:
		_arrived = true
	if _arrived:
		player.s_dir = Vector2.ZERO
		var toward := cam.global_position - hp
		player.model.rotation.y = lerp_angle(player.model.rotation.y, atan2(toward.x, toward.z), 0.15)
		player._yaw_prev = player.model.rotation.y
	else:
		var d := H - hp
		player.cam_yaw = atan2(-d.x, -d.z)
		player.s_dir = Vector2(0, 1.0) if tt > 0.6 else Vector2.ZERO
	# the court walks in and takes its places; legs step with the distance covered
	for tag in CROWN_SPOTS:
		var a = actors[tag]
		var s: Vector3 = CROWN_STARTS[tag]
		var e: Vector3 = CROWN_SPOTS[tag]
		var k := clampf(tt / 6.0, 0.0, 1.0)
		var pp: Vector3 = s.lerp(e, k)
		a.position = Vector3(pp.x, world._ground_y(pp.x, pp.z), pp.z)
		a.yaw = atan2(e.x - s.x, e.z - s.z) if k < 1.0 else 0.0
		a.cheer = tt > 9.9
	# the official brings the crown to Narmer
	var o = actors["official"]
	var os := Vector3(-4.8, 0, -8.5)
	var oe := Vector3(-1.2, 0, -10.8)
	var ok := clampf((tt - 3.5) / 3.2, 0.0, 1.0)
	var op: Vector3 = os.lerp(oe, ok)
	if tt > 10.4:
		op = oe.lerp(Vector3(-3.0, 0, -11.2), clampf((tt - 10.4) / 2.0, 0.0, 1.0))
	o.position = Vector3(op.x, world._ground_y(op.x, op.z), op.z)
	o.yaw = atan2(oe.x - os.x, oe.z - os.z) if (ok < 1.0 or tt > 10.4) else 0.3
	if tt > 10.4:
		o.yaw = atan2(-1.5, -0.2)
	o.cheer = tt > 12.6
	var hero_head := Vector3(hp.x, hp.y + 1.72, hp.z)
	var hand: Vector3 = o.position + Vector3(0.28, 1.2, 0.0)
	if tt < 7.4:
		crown.global_position = hand
	elif tt < 8.8:
		var k2 := (tt - 7.4) / 1.4
		k2 = k2 * k2 * (3.0 - 2.0 * k2)
		var above := hero_head + Vector3(0, 0.75, 0)
		crown.global_position = hand.lerp(above, k2) + Vector3(0, sin(k2 * PI) * 0.35, 0)
	elif tt < 9.9:
		var k3 := (tt - 8.8) / 1.1
		k3 = k3 * k3 * (3.0 - 2.0 * k3)
		crown.global_position = (hero_head + Vector3(0, 0.75, 0)).lerp(hero_head, k3)
	else:
		crown.global_position = hero_head
	# a flash of gold as it settles
	var fl := 0.0
	if tt > 9.8:
		fl = 3.0 * exp(-(tt - 9.8) * 1.6)
	flash.light_energy = fl
	flash.global_position = hero_head + Vector3(0, 0.6, 1.2)
	var ck: Array = _ck(tt)
	cam.global_position = ck[0]
	cam.look_at(ck[1], Vector3.UP)
	hud.caption = ""
	hud.fade = clampf(1.0 - tt / 1.0, 0.0, 1.0) + clampf((tt - 14.2) / 0.8, 0.0, 1.0)
	hud.root.queue_redraw()


# a close, side-on shot of figures walking past a fixed camera, so the legs can be seen
func _walk_setup() -> void:
	player.visible = false
	player.global_position = Vector3(40, 1.5, 40)
	cam = Camera3D.new()
	cam.fov = 38.0
	world.add_child(cam)
	cam.current = true
	for tag in ["guard", "official", "lady", "servant", "citizen", "pharaoh"]:
		var a = world.level.get_node_or_null("Cast_" + tag)
		a.path = []
		a.speed = 0.0
		a.wander = 0.0
		actors[tag] = a

func _walk(tt: float) -> void:
	var z := -1.0
	cam.global_position = Vector3(0.0, 1.0, z + 3.3)
	cam.look_at(Vector3(0.0, 0.95, z), Vector3.UP)
	var plan := {"citizen": [-4.0, 1.0, 0.0], "servant": [3.5, -0.95, 1.0], "pharaoh": [-4.0, 1.05, 4.2]}
	for tag in actors:
		var a = actors[tag]
		if not plan.has(tag):
			a.position = Vector3(60, 0, 60)
			continue
		var pl: Array = plan[tag]
		var x: float = pl[0] + (tt - float(pl[2])) * float(pl[1])
		a.position = Vector3(x, world._ground_y(x, z), z)
		a.yaw = atan2(float(pl[1]), 0.0)
	hud.fade = clampf(1.0 - tt / 0.6, 0.0, 1.0)
	hud.root.queue_redraw()


# the hero runs until the stamina bar is empty, drops to a walk, and the bar refills
func _run_setup() -> void:
	hud.cinematic = false
	player.scripted = true
	player.s_sprint = true
	player.global_position = Vector3(-14.0, 1.0, 14.5)
	player.snap_camera()

func _run(tt: float) -> void:
	var p: Vector3 = player.global_position
	var tgt := Vector3(16.0, 0.0, 14.5)
	var d: Vector3 = tgt - p
	player.cam_yaw = atan2(-d.x, -d.z)
	player.s_dir = Vector2(0, 1.0) if tt > 0.4 else Vector2.ZERO
	hud.fade = clampf(1.0 - tt / 0.8, 0.0, 1.0)
	hud.root.queue_redraw()
