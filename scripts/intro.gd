extends Node

# the opening scene: Narmer and his father before the throne, three spoken lines

var world: Node3D
var cam: Camera3D
var t := 0.0
var idx := 0
var done := false

const LINE_TIME := 3.8
const CAM_A := Vector3(5.05, 1.62, -10.50)
const CAM_B := Vector3(4.30, 1.52, -10.36)
const LOOK := Vector3(0.55, 1.26, -10.50)
var total := 0.0
const LINES := [
	["الأب", "يا نعرمر، القطران صارا أرضاً واحدة، لكنهما ما زالا شطرين: تاج في الشمال، وتاج في الجنوب."],
	["نعرمر", "أبي، إن كان لا بد من جمعهما، فليكن بالعدل قبل الحرب."],
	["الأب", "من يوحّد القطرين يحمل تاجين وقلباً واحداً. فإن لم يكفِ القلب، ضاع القطران."],
]

func _ready() -> void:
	world = get_parent()
	var cap_mode := OS.get_environment("CAPTURE")
	if OS.get_environment("INTRO") == "0" or (cap_mode != "" and cap_mode != "intro"):
		done = true
		set_process(false)
		return
	# nothing plays until the title screen hands over
	var menu = world.get_node_or_null("Menu")
	if menu != null and not menu.started_flag:
		await menu.started
	var p = world.player
	p.scripted = true
	p.s_dir = Vector2.ZERO
	p.s_sprint = false
	p.global_position = Vector3(1.05, 0.0, -9.35)
	p.cam_yaw = 0.0
	cam = Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.08
	cam.far = 300.0
	world.add_child(cam)
	# over the king's shoulder toward his son, with the courtyard behind: the son's face
	# carries the scene, and the throne stays in the shot as the thing being inherited
	cam.global_position = CAM_A
	cam.look_at(LOOK, Vector3.UP)
	cam.current = true
	_show()

var voice: AudioStreamPlayer
var line_len := LINE_TIME

func _show() -> void:
	if idx >= LINES.size():
		_end()
		return
	# each line lasts as long as its spoken clip (plus a short breath)
	line_len = LINE_TIME
	if voice == null:
		voice = AudioStreamPlayer.new()
		voice.volume_db = 2.0
		add_child(voice)
	var st = load("res://assets/audio/line%d.wav" % (idx + 1))
	if st != null and OS.get_environment("CAPTURE") == "":
		voice.stream = st
		voice.play()
	if st != null:
		line_len = st.get_length() + 0.5
	if world.hud != null:
		world.hud.show_line(LINES[idx][0], LINES[idx][1])
	t = 0.0

func _process(delta: float) -> void:
	if done:
		return
	t += delta
	total += delta
	var k: float = clampf(total / 32.0, 0.0, 1.0)
	cam.global_position = CAM_A.lerp(CAM_B, k)
	cam.look_at(LOOK, Vector3.UP)
	var fm = world.father_mouth
	if fm != null:
		if idx % 2 == 0 and idx < LINES.size():
			var o: float = 0.5 + 0.5 * sin(t * 19.0)
			fm.scale = Vector3(1.0, 0.7 + 1.7 * o, 1.0)
		else:
			fm.scale = Vector3(1.0, 1.0, 1.0)
	if t >= line_len:
		idx += 1
		_show()

func _end() -> void:
	done = true
	print("INTRO END control back to player")
	if world.hud != null:
		world.hud.clear_line()
	var p = world.player
	p.scripted = false
	if p.cam != null:
		p.cam.current = true
	set_process(false)
