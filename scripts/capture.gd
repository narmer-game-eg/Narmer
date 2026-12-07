extends Node

var world: Node3D
var mode := ""
var t := 0.0
var idx := 0

func _ready() -> void:
	world = get_parent()
	mode = OS.get_environment("CAPTURE")
	if mode == "":
		set_process(false)
		return
	if mode == "shots":
		set_process(false)
		_do_shots()
	else:
		t = 0.0

func _do_shots() -> void:
	var p = world.player
	p.scripted = true
	await get_tree().process_frame
	await get_tree().process_frame
	var shots := [
		[Vector3(0, 1.4, 15.0), 0.0, -0.02, Vector2(0, 0), false, 2.4],
		[Vector3(0, 1.4, 12.0), 0.0, -0.12, Vector2(0, 1), false, 4.4],
		[Vector3(3.0, 1.4, 3.0), 0.5, -0.16, Vector2(0, 1), true, 4.4],
	]

	for s in shots:
		p.global_position = s[0]
		p.cam_yaw = s[1]
		p.cam_pitch = s[2]
		p.snap_camera()
		p.s_dir = s[3]
		p.s_sprint = s[4]
		if s.size() > 5:
			p.spring.spring_length = s[5]
		for k in 26:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		idx += 1
		img.save_png("/downloads/shots/shot%d.png" % idx)
		print("SHOT ", idx)
	get_tree().quit()

func _process(delta: float) -> void:
	if mode != "movie":
		return
	t += delta
	var p = world.player
	p.scripted = true
	p.s_dir = Vector2.ZERO
	p.s_sprint = false
	p.s_jump = false
	p.cam_yaw = 0.0
	if t > 0.6 and t < 3.2:
		p.s_dir = Vector2(0, 1)
	elif t >= 3.2 and t < 6.6:
		p.s_dir = Vector2(0, 1)
		p.s_sprint = true
	elif t >= 6.6 and t < 6.85:
		p.s_dir = Vector2(0, 1)
		p.s_sprint = true
		p.s_jump = true
	elif t >= 6.85 and t < 9.5:
		p.s_dir = Vector2(0, 1)
		p.s_sprint = true
	elif t >= 9.5 and t < 11.0:
		p.s_dir = Vector2(0, 1)
	elif t >= 11.0 and t < 13.5:
		p.cam_yaw = -0.9
		p.s_dir = Vector2(0.35, 1)
		p.s_sprint = true
	elif t >= 13.5:
		p.cam_yaw = -0.5
	if t > 15.0:
		get_tree().quit()
