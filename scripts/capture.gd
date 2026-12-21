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
	if mode == "perf":
		set_process(false)
		_do_perf()
		return
	if mode == "menu":
		set_process(false)
		_do_menu()
		return
	if mode == "shots":
		set_process(false)
		_do_shots()
	elif mode == "head":
		set_process(false)
		_do_head()
	elif mode == "face":
		set_process(false)
		_do_face()
	elif mode == "body":
		set_process(false)
		_do_body()
	elif mode == "facing":
		set_process(false)
		_do_facing()
	elif mode == "throne":
		set_process(false)
		_do_throne()
	elif mode == "column":
		set_process(false)
		_do_column()
	elif mode == "intro":
		set_process(false)
		_do_intro()
	elif mode == "street":
		set_process(false)
		_do_street()
	elif mode == "hands":
		set_process(false)
		_do_hands()
	elif mode == "probe":
		set_process(false)
		_do_probe()
	elif mode == "views":
		set_process(false)
		_do_views()
	elif mode == "bare":
		set_process(false)
		_do_bare()
	elif mode == "nemes":
		set_process(false)
		_do_nemes()
	elif mode == "bed":
		set_process(false)
		_do_bed()
	elif mode == "bedroom":
		set_process(false)
		_do_bedroom()
	elif mode == "roomdump":
		set_process(false)
		_do_roomdump()
	elif mode == "bones":
		set_process(false)
		_do_bones()
	elif mode == "route":
		set_process(false)
		_do_route()
	elif mode == "vendor":
		set_process(false)
		_do_vendor()
	elif mode == "gateview":
		set_process(false)
		_do_gateview()
	elif mode == "rowtint":
		set_process(false)
		_do_rowtint()
	elif mode == "cast":
		set_process(false)
		_do_cast()
	elif mode == "figs":
		set_process(false)
		_do_figs()
	elif mode == "tripo":
		set_process(false)
		_do_tripo()
	elif mode == "triposkin":
		set_process(false)
		_do_triposkin()
	elif mode == "castwalk":
		set_process(false)
		_do_castwalk()
	elif mode == "newhead":
		set_process(false)
		_do_newhead()
	elif mode == "kiltinfo":
		set_process(false)
		_do_kiltinfo()
	elif mode == "walkclip":
		set_process(false)
		_do_walkclip()
	elif mode == "ch1clip":
		set_process(false)
		_do_ch1clip()
	elif mode == "ch1play":
		set_process(false)
		_do_ch1play()
	elif mode == "ch1walk":
		set_process(false)
		_do_ch1walk()
	elif mode == "census":
		set_process(false)
		_do_census()
	elif mode == "split":
		set_process(false)
		_do_split()
	elif mode == "attrib":
		set_process(false)
		_do_attrib()
	elif mode == "buckets":
		set_process(false)
		_do_buckets()
	elif mode == "shipinfo":
		set_process(false)
		_do_shipinfo()
	elif mode == "farwhat":
		set_process(false)
		_do_farwhat()
	elif mode == "ships":
		set_process(false)
		_do_ships()
	elif mode == "walkcheck":
		set_process(false)
		_do_walkcheck()
	elif mode == "market":
		set_process(false)
		_do_market()
	elif mode == "alleyfilm":
		# runs in _process: the level is not built yet when this node is ready
		pass
	elif mode == "awningcheck":
		set_process(false)
		_do_awningcheck()
	elif mode == "playfilm":
		# runs in _process: the level is not built yet when this node is ready
		pass
	elif mode == "probe_near":
		set_process(false)
		_do_probe_near()
	elif mode == "probe_map":
		set_process(false)
		_do_probe_map()
	elif mode == "ch2film":
		# runs in _process like playfilm: the camp is built by chapter2's _ready
		pass
	elif mode == "ch4captain":
		set_process(false)
		_do_ch4captain()
	elif mode == "ch4stills":
		set_process(false)
		_do_ch4stills()
	elif mode == "moverwalk":
		set_process(false)
		_do_moverwalk()
	elif mode == "movercheck":
		set_process(false)
		_do_movercheck()
	elif mode == "streetstill":
		set_process(false)
		_do_streetstill()
	elif mode == "streetwho":
		set_process(false)
		_do_streetwho()
	elif mode == "perftemple":
		set_process(false)
		_do_perftemple()
	elif mode == "ch3alert":
		set_process(false)
		_do_ch3alert()
	elif mode == "ch3sneak":
		set_process(false)
		_do_ch3sneak()
	elif mode == "ch3catch":
		set_process(false)
		_do_ch3catch()
	elif mode == "ch3temple":
		set_process(false)
		_do_ch3temple()
	elif mode == "ch3e2e":
		set_process(false)
		_do_ch3e2e()
	elif mode == "tunicshot":
		set_process(false)
		_do_tunicshot()
	elif mode == "ch2e2e":
		set_process(false)
		_do_ch2e2e()
	elif mode == "ch3open":
		set_process(false)
		_do_ch3open()
	elif mode == "ch2pick":
		set_process(false)
		_do_ch2pick()
	elif mode == "ch2catch":
		set_process(false)
		_do_ch2catch()
	elif mode == "ch2beats":
		# the three beats after the review: permit pickup, walk back, handover to chapter 3
		set_process(false)
		_do_ch2beats()
	elif mode == "ch2tent":
		set_process(false)
		_do_ch2tent()
	elif mode == "tentpair":
		set_process(false)
		_do_tentpair()
	elif mode == "heroshots":
		set_process(false)
		_do_heroshots()
	elif mode == "castfull":
		set_process(false)
		_do_castfull()
	elif mode == "npctest":
		set_process(false)
		_do_npctest2()
	elif mode == "lamp":
		set_process(false)
		_do_lamp()
	elif mode == "crown":
		set_process(false)
		_do_crown()
	elif mode == "father":
		set_process(false)
		_do_father()
	elif mode == "beards":
		set_process(false)
		_do_beards()
	elif mode == "hs":
		set_process(false)
		_do_hs()
	elif mode == "poses":
		set_process(false)
		_do_poses()
	elif mode == "teaser":
		_teaser_setup()
	else:
		t = 0.0

func _count_tris() -> int:
	var total := 0
	for n in world.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		for s in mi.mesh.get_surface_count():
			var arr = mi.mesh.surface_get_arrays(s)
			if arr.size() > 0 and arr[Mesh.ARRAY_VERTEX] != null:
				var idx = arr[Mesh.ARRAY_INDEX]
				total += (idx.size() if idx != null else arr[Mesh.ARRAY_VERTEX].size()) / 3
	return total

func _do_perf() -> void:
	var q = load("res://scripts/quality.gd")
	print("PERF tris=", _count_tris())
	var meshes := world.find_children("*", "MeshInstance3D", true, false).size()
	print("PERF mesh_nodes=", meshes)
	for lvl in [0, 1, 2]:
		q.apply(world, lvl)
		for k in 12:
			await get_tree().process_frame
		var t0 := Time.get_ticks_usec()
		var n := 20
		for k in n:
			await get_tree().process_frame
		var dt := float(Time.get_ticks_usec() - t0) / float(n) / 1000.0
		var dc := RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		print("PERF level=", lvl, " ms=", "%.2f" % dt, " draw_calls=", dc)
	get_tree().quit()

func _do_menu() -> void:
	var m := CanvasLayer.new()
	m.set_script(load("res://scripts/menu.gd"))
	m.name = "Menu"
	world.add_child(m)
	for k in 40:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/menu.png")
	print("MENU shot1")
	m._on_settings()
	for k in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/menu_settings.png")
	print("MENU shot2")
	get_tree().quit()

func _do_shots() -> void:
	var p = world.player
	p.scripted = true
	await get_tree().process_frame
	await get_tree().process_frame
	var shots := [
		[Vector3(0, 1.4, 15.0), 0.0, -0.02, Vector2(0, 0), false, 2.4],
		[Vector3(0, 1.4, 12.0), 0.0, -0.12, Vector2(0, 1), false, 4.4],
		[Vector3(0.0, 1.4, 10.2), 0.0, -0.10, Vector2(0, 1), true, 5.0],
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

func _do_head() -> void:
	var p = world.player
	p.scripted = true
	for k in 40:
		await get_tree().process_frame
	var sk: Skeleton3D = p._find_skel(p.model)
	var hi: int = sk.find_bone("mixamorig_Head")
	var ni: int = sk.find_bone("mixamorig_Neck")
	var gt: Transform3D = sk.global_transform * sk.get_bone_global_pose(hi)
	print("HEAD origin=", gt.origin, " up=", gt.basis.y.normalized(), " fwd=", (-gt.basis.z).normalized())
	var gn: Transform3D = sk.global_transform * sk.get_bone_global_pose(ni)
	print("NECK up=", gn.basis.y.normalized(), " fwd=", (-gn.basis.z).normalized())
	print("MODEL yaw=", p.model.rotation.y)
	var hb: Transform3D = sk.global_transform * sk.get_bone_global_pose(hi)
	var base: Quaternion = sk.get_bone_pose_rotation(hi)
	for ax in [Vector3.RIGHT, Vector3.UP, Vector3.BACK]:
		for sign in [-1.0, 1.0]:
			sk.set_bone_pose_rotation(hi, base * Quaternion(ax, 0.26 * sign))
			var g2: Transform3D = sk.global_transform * sk.get_bone_global_pose(hi)
			print("TRY axis=", ax, " sign=", sign, " up=", g2.basis.y.normalized())
			sk.set_bone_pose_rotation(hi, base)
	get_tree().quit()

func _do_face() -> void:
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(0, 0, 9)
	p.cam_yaw = 0.0
	p.cam_pitch = -0.05
	p.snap_camera()
	p.s_dir = Vector2.ZERO
	p.s_sprint = false
	for k in 50:
		await get_tree().process_frame
	var cam := Camera3D.new()
	cam.fov = 32.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var head: Vector3 = p.global_position + Vector3(0, 1.585, 0)
	var spots := [
		Vector3(0.16, 1.62, -0.95),
		Vector3(0.62, 1.60, -0.55),
		Vector3(-0.45, 1.64, -0.85),
		Vector3(0.16, 1.62, 0.95),
	]
	var i := 0
	for sp in spots:
		cam.global_position = p.global_position + sp
		cam.look_at(head, Vector3.UP)
		for k in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		i += 1
		img.save_png("/downloads/shots/face%d.png" % i)
		print("FACE ", i)
	get_tree().quit()

func _do_facing() -> void:
	# walks the player both ways with a camera parked behind him on +Z: the printed
	# position says which way he went, the frame says which way he faces
	var p = world.player
	p.scripted = true
	p.cam_yaw = 0.0
	p.cam_pitch = -0.08
	var cam := Camera3D.new()
	cam.fov = 45.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var i := 0
	for ax in [Vector2(0, 1), Vector2(1, 1)]:
		p.global_position = Vector3(0, 0, 6)
		p.s_dir = Vector2.ZERO
		p.s_sprint = true
		for k in 12:
			await get_tree().process_frame
		p.snap_camera()
		p.s_dir = ax
		for k in 30:
			await get_tree().process_frame
		cam.global_position = p.global_position + Vector3(0.0, 1.7, 4.2)
		cam.look_at(p.global_position + Vector3(0, 1.05, 0), Vector3.UP)
		for k in 3:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		i += 1
		get_viewport().get_texture().get_image().save_png("/downloads/shots/facing%d.png" % i)
		print("FACING ", i, " axis ", ax, " pos ", p.global_position)
	get_tree().quit()

func _do_body() -> void:
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(0, 0, 12)
	p.cam_yaw = 0.0
	p.cam_pitch = 0.0
	p.snap_camera()
	p.s_dir = Vector2.ZERO
	p.s_sprint = false
	for k in 50:
		await get_tree().process_frame
	var cam := Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var aim: Vector3 = p.global_position + Vector3(0, 0.95, 0)
	var spots := [
		Vector3(0.0, 1.15, -2.6),
		Vector3(1.9, 1.25, -1.8),
		Vector3(2.6, 1.15, 0.0),
		Vector3(0.0, 1.15, 2.6),
	]
	var i := 0
	for sp in spots:
		cam.global_position = p.global_position + sp
		cam.look_at(aim, Vector3.UP)
		for k in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		i += 1
		img.save_png("/downloads/shots/body%d.png" % i)
		print("BODY ", i)
	get_tree().quit()

func _do_intro() -> void:
	await get_tree().create_timer(1.4).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/intro1.png")
	print("INTRO 1")
	# the scene runs about 11.5 s of lines; this frame is after control should be back
	await get_tree().create_timer(13.5).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/intro2.png")
	print("INTRO 2")
	get_tree().quit()

func _do_street() -> void:
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(0, 0.2, -28.0)
	p.s_dir = Vector2.ZERO
	p.s_sprint = false
	for k in 40:
		await get_tree().process_frame
	var cam := Camera3D.new()
	cam.fov = 58.0
	cam.near = 0.1
	cam.far = 400.0
	world.add_child(cam)
	cam.current = true
	var spots := [
		[Vector3(1.6, 0.9, -25.6), Vector3(0.0, 0.55, -28.0)],
		[Vector3(3.4, 1.7, -31.0), Vector3(-1.0, 1.3, -45.0)],
		[Vector3(-2.6, 2.6, -40.0), Vector3(2.0, 1.2, -56.0)],
	]
	var i := 0
	for sp in spots:
		cam.global_position = sp[0]
		cam.look_at(sp[1], Vector3.UP)
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		i += 1
		img.save_png("/downloads/shots/street%d.png" % i)
		print("STREET ", i)
	get_tree().quit()

func _do_hands() -> void:
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(0, 0, 13)
	p.s_dir = Vector2.ZERO
	p.s_sprint = false
	for k in 20:
		await get_tree().process_frame
	var sk: Skeleton3D = p._find_skel(p.model)
	var hands := {}
	for b in ["mixamorig_LeftHand", "mixamorig_RightHand"]:
		var bi := sk.find_bone(b)
		if bi < 0:
			bi = sk.find_bone("hand_l" if b.ends_with("LeftHand") else "hand_r")
		var gt: Transform3D = sk.global_transform * sk.get_bone_global_pose(bi)
		hands[b] = gt
		print("HAND ", b, " x=", gt.basis.x.normalized(), " y=", gt.basis.y.normalized(), " z=", gt.basis.z.normalized(), " o=", gt.origin)
	var cam := Camera3D.new()
	cam.fov = 32.0
	cam.near = 0.02
	world.add_child(cam)
	cam.current = true
	var i := 0
	for b in ["mixamorig_RightHand", "mixamorig_LeftHand"]:
		var gt: Transform3D = hands[b]
		var aim: Vector3 = gt.origin + gt.basis.y.normalized() * 0.085
		for v in [Vector3(0.0, 0.04, -0.78), Vector3(0.74, 0.12, -0.30)]:
			cam.global_position = aim + v
			cam.look_at(aim, Vector3.UP)
			for k in 8:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var img := get_viewport().get_texture().get_image()
			i += 1
			img.save_png("/downloads/shots/hand%d.png" % i)
			print("HAND shot ", i)
	get_tree().quit()

func _do_column() -> void:
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(0, 0, 12)
	p.s_dir = Vector2.ZERO
	p.s_sprint = false
	for k in 30:
		await get_tree().process_frame
	var cam := Camera3D.new()
	cam.fov = 44.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var aim := Vector3(0.2, 0.72, 6.5)
	var spots := [
		Vector3(3.6, 1.55, 10.4),
		Vector3(-4.2, 1.20, 3.0),
		Vector3(0.0, 2.60, 12.8),
	]
	var i := 0
	for sp in spots:
		cam.global_position = sp
		cam.look_at(aim, Vector3.UP)
		for k in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		i += 1
		img.save_png("/downloads/shots/column%d.png" % i)
		print("COLUMN ", i)
	get_tree().quit()

func _do_throne() -> void:
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(0, 0, 2)
	p.s_dir = Vector2.ZERO
	p.s_sprint = false
	for k in 30:
		await get_tree().process_frame
	var cam := Camera3D.new()
	cam.fov = 38.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var aim := Vector3(0, 3.0, -19.5)
	var spots := [
		Vector3(0.0, 2.6, -13.0),
		Vector3(4.6, 2.8, -13.6),
		Vector3(-1.6, 4.6, -14.6),
	]
	var i := 0
	for sp in spots:
		cam.global_position = sp
		cam.look_at(aim, Vector3.UP)
		for k in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		i += 1
		img.save_png("/downloads/shots/throne%d.png" % i)
		print("THRONE ", i)
	get_tree().quit()


# --- teaser: one continuous 24 s take for the WhatsApp clip ---
var _cam2: Camera3D
var _cam3: Camera3D
var _cam4: Camera3D
var _cut := -1

var _t0 := 0.0
var _tend := 17.5

func _teaser_setup() -> void:
	t = float(OS.get_environment("TEASER_T0"))
	if OS.get_environment("TEASER_END") != "":
		_tend = float(OS.get_environment("TEASER_END"))
	var p = world.player
	p.scripted = true
	p.s_dir = Vector2.ZERO
	p.s_sprint = false
	p.global_position = Vector3(0.0, 1.4, 15.0)
	p.cam_yaw = 0.0
	p.snap_camera()
	if world.hud != null:
		# the card belongs to the opening beat only; later segments start mid-scene
		world.hud.title_card = 1.0 if t < 0.01 else 0.0

func _teaser(delta: float) -> void:
	t += delta
	if t > _tend:
		get_tree().quit()
		return
	var p = world.player
	var hud = world.hud
	p.scripted = true
	p.s_dir = Vector2.ZERO
	p.s_sprint = false
	p.s_jump = false

	if t < 2.0:
		# title card over black
		if hud != null:
			hud.title_card = 1.0 if t < 1.3 else clampf((2.0 - t) / 0.7, 0.0, 1.0)
		if _cut < 0:
			_cut = 0
	elif t < 5.6:
		# the father before the throne, the way the opening scene frames him
		if _cut < 1:
			_cut = 1
			if hud != null:
				hud.title_card = 0.0
			p.global_position = Vector3(1.05, 0.0, -9.35)
			p.cam_yaw = 0.0
			if _cam2 == null:
				_cam2 = Camera3D.new()
				_cam2.fov = 40.0
				_cam2.near = 0.08
				_cam2.far = 300.0
				world.add_child(_cam2)
			_cam2.global_position = Vector3(5.05, 1.62, -10.50)
			_cam2.look_at(Vector3(0.55, 1.26, -10.50), Vector3.UP)
			_cam2.current = true
			if hud != null:
				hud.show_line("الأب", "يا نعرم، القطران صارا أرضاً واحدة، لكنهما ما زالا شطرين: تاج في الشمال، وتاج في الجنوب.")
		if _cam2 != null:
			var k: float = clampf((t - 2.0) / 3.6, 0.0, 1.0)
			_cam2.global_position = Vector3(5.05, 1.62, -10.50).lerp(Vector3(4.30, 1.52, -10.36), k)
			_cam2.look_at(Vector3(0.55, 1.26, -10.50), Vector3.UP)
	elif t < 10.4:
		# out of the gate of the palace front, across the courtyard, past the fallen column
		if _cut < 2:
			_cut = 2
			if hud != null:
				hud.clear_line()
			p.cam.current = true
			p.global_position = Vector3(0.0, 1.4, 14.0)
			p.cam_yaw = 0.0
			p.cam_pitch = -0.10
			p.snap_camera()
		p.s_dir = Vector2(0, 1)
		p.s_sprint = t > 6.6
	elif t < 14.0:
		# the street district, from the fixed camera that reads the houses, palms and stalls
		if _cut < 3:
			_cut = 3
			p.global_position = Vector3(0.0, 1.4, -30.0)
			p.cam_yaw = 0.0
			p.snap_camera()
			if _cam3 == null:
				_cam3 = Camera3D.new()
				_cam3.fov = 58.0
				_cam3.near = 0.1
				_cam3.far = 400.0
				world.add_child(_cam3)
			_cam3.current = true
		p.s_dir = Vector2(0, 1)
		p.s_sprint = false
		if _cam3 != null:
			var d: float = clampf((t - 10.4) / 3.6, 0.0, 1.0)
			_cam3.global_position = Vector3(0.0, 2.2, -22.5).lerp(Vector3(0.0, 2.05, -25.5), d)
			_cam3.look_at(Vector3(0.0, 1.4, -40.0).lerp(Vector3(0.0, 1.3, -44.0), d), Vector3.UP)
	elif t < 17.5:
		# end on the throne, the thing the chapter is about
		if _cut < 4:
			_cut = 4
			p.global_position = Vector3(0.0, 1.4, 6.0)
			p.cam_yaw = 0.0
			p.snap_camera()
			if _cam4 == null:
				_cam4 = Camera3D.new()
				_cam4.fov = 52.0
				_cam4.near = 0.1
				_cam4.far = 400.0
				world.add_child(_cam4)
			_cam4.current = true
		if _cam4 != null:
			var e: float = clampf((t - 14.0) / 3.5, 0.0, 1.0)
			_cam4.global_position = Vector3(0.0, 3.1, 4.5).lerp(Vector3(0.0, 2.75, -1.5), e)
			_cam4.look_at(Vector3(0.0, 2.6, -20.0), Vector3.UP)
	else:
		if t > _tend:
			get_tree().quit()

func _process(delta: float) -> void:
	if mode == "teaser":
		_teaser(delta)
		return
	if mode == "alleyfilm":
		_alleyfilm(delta)
		return
	if mode == "ch2film":
		_ch2film(delta)
		return
	if mode == "playfilm":
		_playfilm(delta)
		return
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

func _do_probe() -> void:
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(0, 0.2, -28.0)
	for k in 40:
		await get_tree().process_frame
	print("PROBE street y after 40 frames=", p.global_position, " on_floor=", p.is_on_floor())
	p.global_position = Vector3(float(OS.get_environment("PX")), 0.0, -14.0)
	for k in 10:
		await get_tree().process_frame
	p.s_dir = Vector2(0, 1)
	p.s_sprint = true
	var ymin := 9.0
	var ymax := -9.0
	for k in 160:
		await get_tree().process_frame
		if int(p.global_position.z) % 3 == 0 and k % 12 == 0:
			print("PROBE walk z=", snappedf(p.global_position.z, 0.1), " y=", snappedf(p.global_position.y, 0.001), " floor=", p.is_on_floor())
		if p.global_position.y > 0.3 and k % 2 == 0:
			print("PROBE up z=", snappedf(p.global_position.z, 0.1), " x=", snappedf(p.global_position.x, 0.1), " y=", snappedf(p.global_position.y, 0.01))
		if p.global_position.z < -17.0 and p.global_position.z > -30.0:
			ymin = minf(ymin, p.global_position.y)
			ymax = maxf(ymax, p.global_position.y)
	print("PROBE gate span y min/max=", ymin, ymax, " end=", p.global_position)
	print("PROBE player_y=", p.global_position.y, " model_pos=", p.model.position, " model_yaw=", p.model.rotation.y)
	print("PROBE player_fwd=", -p.global_transform.basis.z)
	var skel: Skeleton3D = p._skel
	if skel != null:
		for b in ["mixamorig_Hips","mixamorig_Spine","mixamorig_Spine1","mixamorig_Spine2","mixamorig_Neck","mixamorig_LeftShoulder","mixamorig_LeftArm","mixamorig_RightArm","mixamorig_LeftUpLeg","mixamorig_RightUpLeg","mixamorig_LeftLeg","mixamorig_RightLeg","mixamorig_LeftFoot","mixamorig_RightFoot","mixamorig_LeftToeBase","mixamorig_RightToeBase","mixamorig_Head"]:
			var i: int = skel.find_bone(b)
			if i >= 0:
				var g: Transform3D = skel.get_bone_global_rest(i)
				print("PROBE bone ", b, " origin=", g.origin, " fwd(-z)=", -g.basis.z, " up=", g.basis.y)
		print("PROBE skel_origin=", skel.global_transform.origin, " skel_basis_z=", skel.global_transform.basis.z)
	for m in []:
		print("PROBE mesh ", m.name, " aabb_pos=", m.get_aabb().position, " aabb_size=", m.get_aabb().size, " gpos=", m.global_position)
	get_tree().quit()

func _do_poses() -> void:
	# runs him at the fallen column and the terrace from behind and shoots a frame every few
	# physics frames, so the jump, vault and climb poses all get checked for the head
	var p = world.player
	p.scripted = true
	p.cam_yaw = 0.0
	p.cam_pitch = -0.1
	var cam := Camera3D.new()
	cam.fov = 50.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var n := 0
	for start in [Vector3(0, 0, 11.0), Vector3(0, 0, 0.5)]:
		p.global_position = start
		p.s_dir = Vector2.ZERO
		p.s_sprint = false
		for k in 10:
			await get_tree().process_frame
		p.snap_camera()
		p.s_dir = Vector2(0, 1)
		p.s_sprint = true
		for f in 44:
			await get_tree().process_frame
			if f == 8 and start.z > 5.0:
				p.s_jump = true
			if f == 10:
				p.s_jump = false
			if f % 5 == 0 and f >= 5:
				cam.global_position = p.global_position + Vector3(0.6, 1.9, 3.6)
				cam.look_at(p.global_position + Vector3(0, 1.1, 0), Vector3.UP)
				await RenderingServer.frame_post_draw
				n += 1
				get_viewport().get_texture().get_image().save_png("/downloads/shots/pose%02d.png" % n)
				print("POSE ", n, " pos ", p.global_position, " vel_y ", p.velocity.y)
	get_tree().quit()

func _do_views() -> void:
	# four angles of the hero: front, back, side, and walking away from the camera
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(0, 0, 13)
	p.cam_yaw = 0.0
	p.cam_pitch = 0.0
	p.snap_camera()
	p.s_dir = Vector2.ZERO
	for k in 30:
		await get_tree().process_frame
	for lt in get_tree().current_scene.find_children("*", "Light3D", true, false):
		var lq := lt as Light3D
		if lq != null:
			print("LIGHT ", lq.name, " ", lq.get_class(), " energy=", lq.light_energy, " vis=", lq.visible)
	for m in world.find_children("*", "MeshInstance3D", true, false):
		var mm := m as MeshInstance3D
		if mm.mesh == null:
			continue
		var bb: AABB = mm.mesh.get_aabb()
		var wp: Vector3 = mm.global_transform * bb.get_center()
		if wp.distance_to(Vector3(0, 0.78, -0.88)) < 0.45:
			print("NEAR ", mm.mesh.resource_path, " centre=", wp, " size=", bb.size)
	for tag in ["guard", "official", "lady", "servant", "citizen", "pharaoh"]:
		var a0 = world.level.get_node_or_null("Cast_" + tag)
		if a0 != null:
			a0.speed = 0.0
	var cam := Camera3D.new()
	cam.fov = 34.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var base: Vector3 = p.global_position
	print("DBG player=", p.global_position, " model=", p.model, " vis=", p.model.visible if p.model else "null")
	print("DBG world children=", world.get_child_count(), " cam_current=", get_viewport().get_camera_3d())
	var mi := 0
	for m in p.find_children("*", "MeshInstance3D", true, false):
		if (m as MeshInstance3D).is_visible_in_tree(): mi += 1
	print("DBG visible meshes under player=", mi)
	for m in p.find_children("*", "MeshInstance3D", true, false):
		var mm := m as MeshInstance3D
		var aa: AABB = mm.global_transform * mm.get_aabb()
		if aa.size.length() > 3.0:
			print("DBG BIG ", mm.name, " ", str(mm.get_path()), " size=", aa.size, " pos=", aa.position)
	var eye: Vector3 = base + Vector3(0, 1.62, 0)
	var shots := [
		["views_front", Vector3(0.0, 1.75, -3.4), eye + Vector3(0, -0.06, 0)],
		["views_back", Vector3(0.0, 1.75, 3.4), eye + Vector3(0, -0.06, 0)],
		["views_side", Vector3(3.4, 1.7, 0.0), eye + Vector3(0, -0.10, 0)],
		["views_legs", Vector3(0.35, 0.85, -2.3), base + Vector3(0, 0.55, 0)],
	]
	for sh in shots:
		cam.global_position = base + (sh[1] as Vector3)
		cam.look_at(sh[2], Vector3.UP)
		for k in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % sh[0])
		print("VIEW ", sh[0])
	# walking away, full body
	cam.fov = 44.0
	p.s_dir = Vector2(0, 1)
	p.s_sprint = true
	for f in 26:
		await get_tree().process_frame
	cam.global_position = (p.global_position as Vector3) + Vector3(0.7, 1.85, 4.2)
	cam.look_at((p.global_position as Vector3) + Vector3(0, 1.0, 0), Vector3.UP)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/views_away.png")
	print("VIEW views_away")
	get_tree().quit()


func _do_hs() -> void:
	var p = world.player
	for k in 40:
		await get_tree().process_frame
	var sk: Skeleton3D = p._find_skel(p.model)
	print("HS head_idx=", p._head_idx, " bones=", sk.get_bone_count())
	for bn in ["Head", "neck_01", "spine_03", "pelvis", "hand_r", "foot_l"]:
		var i: int = sk.find_bone(bn)
		var g: Transform3D = sk.get_bone_global_pose(i)
		print("HS ", bn, " scale=", g.basis.get_scale(), " origin=", g.origin, " q=", g.basis.get_rotation_quaternion())
	for m in p.model.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var a: AABB = mi.global_transform * mi.get_aabb()
		print("HS MESH ", mi.name, " posed_aabb=", a.position, " size=", a.size)
	get_tree().quit()



func _nemes_ring(st: SurfaceTool, rows: Array, full: bool) -> void:
	var N: int = (rows[0] as Array).size()
	for ri in rows.size() - 1:
		var r0: Array = rows[ri]
		var r1: Array = rows[ri + 1]
		for i in N - 1:
			var u0 := float(i) / float(N - 1)
			var u1 := float(i + 1) / float(N - 1)
			var v0 := 1.0 - float(ri) / float(rows.size() - 1)
			var v1 := 1.0 - float(ri + 1) / float(rows.size() - 1)
			st.set_uv(Vector2(u0, v0)); st.add_vertex(r0[i])
			st.set_uv(Vector2(u1, v0)); st.add_vertex(r0[i + 1])
			st.set_uv(Vector2(u1, v1)); st.add_vertex(r1[i + 1])
			st.set_uv(Vector2(u0, v0)); st.add_vertex(r0[i])
			st.set_uv(Vector2(u1, v1)); st.add_vertex(r1[i + 1])
			st.set_uv(Vector2(u0, v1)); st.add_vertex(r1[i])


func _nemes_rows(rings: Array, partial: bool, N: int) -> Array:
	var rows: Array = []
	for ri in rings.size():
		var y: float = rings[ri][0]
		var rad: float = rings[ri][1]
		var row: Array = []
		for i in N:
			var a: float
			if partial:
				a = deg_to_rad(50.0) + (deg_to_rad(260.0) * float(i) / float(N - 1))
			else:
				a = TAU * float(i) / float(N - 1)
			row.append(Vector3(rad * sin(a), y, 0.045 + rad * cos(a)))
		rows.append(row)
	return rows


func _nemes_mesh() -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var st := SurfaceTool.new()
	# the cloth over the skull, brow band included
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dome := _nemes_rows([
		[0.926, 0.026], [0.916, 0.062], [0.900, 0.094], [0.878, 0.114], [0.850, 0.124], [0.812, 0.128],
	], false, 25)
	var brow: Array = dome[dome.size() - 1]
	for i in 25:
		var a0: float = TAU * float(i) / 24.0
		var pv: Vector3 = brow[i]
		pv.y = 0.792 - 0.020 * cos(a0) + 0.033 * cos(2.0 * a0)
		brow[i] = pv
	dome[dome.size() - 1] = brow
	_nemes_ring(st, dome, true)
	st.generate_normals()
	st.commit(mesh)
	# the panels hanging at the sides and the back, the face left open
	st.clear()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pan := _nemes_rows([
		[0.812, 0.140], [0.775, 0.144], [0.730, 0.150], [0.685, 0.160], [0.640, 0.172],
	], true, 25)
	var top: Array = pan[0]
	for i in 25:
		var a1: float = deg_to_rad(50.0) + deg_to_rad(260.0) * float(i) / 24.0
		var pv2: Vector3 = top[i]
		pv2.y = 0.792 - 0.020 * cos(a1) + 0.033 * cos(2.0 * a1)
		top[i] = pv2
	pan[0] = top
	_nemes_ring(st, pan, false)
	st.generate_normals()
	st.commit(mesh)
	return mesh


func _do_bare() -> void:
	for k in 20:
		await get_tree().process_frame
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	if world.player != null:
		world.player.visible = false
	if world.level != null:
		world.level.visible = false
	if world.sun != null:
		world.sun.light_energy = 0.0
	# every lamp the level ships with must go dark, or the chamber floods warm
	for lt in get_tree().current_scene.find_children("*", "Light3D", true, false):
		var l3 := lt as Light3D
		if l3 != null:
			l3.light_energy = 0.0
			l3.visible = false
	var env: Environment = get_viewport().world_3d.environment
	if env != null:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.02, 0.018, 0.016)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.16, 0.13, 0.11)
		env.ambient_light_energy = 0.35
	var mi := MeshInstance3D.new()
	mi.mesh = load("res://assets/father/mh_head_vc.obj")
	var skin := StandardMaterial3D.new()
	skin.vertex_color_use_as_albedo = false
	skin.albedo_color = Color(0.62, 0.45, 0.33)
	skin.albedo_color = Color(1, 1, 1)
	skin.roughness = 0.78
	mi.material_override = skin
	world.add_child(mi)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.78, 0.58)
	lamp.light_energy = 1.05
	lamp.omni_range = 1.6
	world.add_child(lamp)
	lamp.global_position = Vector3(0.42, 0.95, 0.72)
	var fill := OmniLight3D.new()
	fill.light_color = Color(1.0, 0.80, 0.64)
	fill.light_energy = 0.35
	fill.omni_range = 3.2
	world.add_child(fill)
	fill.global_position = Vector3(-0.40, 0.72, 0.66)
	var cam := Camera3D.new()
	cam.fov = 26.0
	cam.near = 0.02
	world.add_child(cam)
	cam.current = true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	cam.global_position = Vector3(0.0, 0.786, 1.02)
	cam.look_at(Vector3(0, 0.786, 0.04), Vector3.UP)
	for k in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/bare_head.png")
	print("BARE head")
	get_tree().quit()


func _do_nemes() -> void:
	for k in 20:
		await get_tree().process_frame
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	if world.player != null:
		world.player.visible = false
	if world.level != null:
		world.level.visible = false
	if world.sun != null:
		world.sun.light_energy = 0.06
	var mi := MeshInstance3D.new()
	mi.mesh = load("res://assets/father/mh_head.obj")
	var skin := StandardMaterial3D.new()
	skin.vertex_color_use_as_albedo = false
	skin.albedo_color = Color(0.62, 0.45, 0.33)
	skin.albedo_color = Color(1, 1, 1)
	skin.roughness = 0.62
	mi.material_override = skin
	mi.position = Vector3(0, 0, 13)
	world.add_child(mi)
	var cl := MeshInstance3D.new()
	cl.mesh = load("res://assets/father/mh_nemes.obj")
	var cm := StandardMaterial3D.new()
	cm.albedo_texture = null if OS.get_environment("FLATMAT") != "" else load("res://assets/father/T_Nemes.png")
	cm.albedo_color = Color(0.85, 0.15, 0.15) if OS.get_environment("FLATMAT") != "" else Color(1, 1, 1)
	cm.uv1_triplanar = OS.get_environment("FLATMAT") == ""
	cm.uv1_scale = Vector3(16.0, 16.0, 16.0)
	cm.roughness = 0.88
	cm.cull_mode = BaseMaterial3D.CULL_DISABLED
	cl.material_override = cm
	cl.position = Vector3(0, 0, 13)
	world.add_child(cl)
	var bd := MeshInstance3D.new()
	bd.mesh = load("res://assets/father/mh_beard.obj")
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(0.72, 0.70, 0.64)
	bm.roughness = 0.95
	bm.roughness = 0.96
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	bd.material_override = bm
	bd.position = Vector3(0, 0, 13)
	world.add_child(bd)
	var env2: Environment = get_viewport().world_3d.environment
	if env2 != null:
		env2.background_mode = Environment.BG_COLOR
		env2.background_color = Color(0.010, 0.009, 0.008)
		env2.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env2.ambient_light_color = Color(0.10, 0.09, 0.08)
		env2.ambient_light_energy = 0.25
	var mud2 := Color(0.17, 0.13, 0.09)
	_boxmesh(Vector3(6.0, 0.2, 6.0), mud2, Vector3(0, 0.10, 13))
	_boxmesh(Vector3(6.0, 3.0, 0.2), mud2, Vector3(0, 1.7, 15.4))
	_boxmesh(Vector3(0.2, 3.0, 6.0), mud2, Vector3(-2.6, 1.7, 13))
	_boxmesh(Vector3(0.2, 3.0, 6.0), mud2, Vector3(2.6, 1.7, 13))
	var hp := Vector3(0, 0.78, 13.02)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.80, 0.58)
	lamp.light_energy = 1.1
	lamp.omni_range = 1.9
	lamp.shadow_enabled = true
	lamp.set("shadow_blur", 2.0)
	lamp.light_specular = 0.15
	world.add_child(lamp)
	lamp.global_position = hp + Vector3(-0.46, -0.22, 0.30)
	var cam := Camera3D.new()
	cam.fov = 26.0
	cam.near = 0.02
	world.add_child(cam)
	cam.current = true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var shots := [
		["nemes_34", Vector3(0.60, 0.07, 1.00)],
		["nemes_front", Vector3(0.03, 0.01, 1.15)],
	]
	for sh in shots:
		cam.global_position = hp + (sh[1] as Vector3)
		cam.look_at(hp + Vector3(0, 0.01, 0), Vector3.UP)
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % sh[0])
		print("NEMES ", sh[0])
	get_tree().quit()


func _boxmesh(size: Vector3, col: Color, pos: Vector3, rough: float = 0.95) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	m.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = rough
	m.material_override = mat
	m.position = pos
	world.add_child(m)
	return m


# the dying father on his bed in the dark king's chamber: the MakeHuman head,
# a thin body under a linen sheet, one warm lamp
func _do_bed() -> void:
	for k in 20:
		await get_tree().process_frame
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	if world.player != null:
		world.player.visible = false
	if world.level != null:
		world.level.visible = false
	if world.sun != null:
		world.sun.light_energy = 0.0
	var env: Environment = get_viewport().world_3d.environment
	if env != null:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.010, 0.009, 0.008)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.16, 0.15, 0.15)
		env.ambient_light_energy = 0.0
	var mud := Color(0.045, 0.034, 0.024)
	var wood := Color(0.055, 0.034, 0.020)
	var linen := Color(0.46, 0.44, 0.39)
	# chamber
	_boxmesh(Vector3(6.0, 0.2, 6.0), mud, Vector3(0, 0.10, 0))
	_boxmesh(Vector3(6.0, 3.0, 0.2), mud, Vector3(0, 1.7, -2.9))
	_boxmesh(Vector3(6.0, 3.0, 0.2), mud, Vector3(0, 1.7, 2.9))
	_boxmesh(Vector3(0.2, 3.0, 6.0), mud, Vector3(-2.9, 1.7, 0))
	_boxmesh(Vector3(0.2, 3.0, 6.0), mud, Vector3(2.9, 1.7, 0))
	# the bed: legs, rails, a headboard, the mattress and a pillow
	# the bed is long enough for him: mattress inside a rail frame on legs, so the
	# mattress top is the lowest thing the sheet touches and he lies in it
	var bz := -0.24
	for sx in [-0.55, 0.55]:
		for sz in [bz - 0.98, bz + 0.98]:
			_boxmesh(Vector3(0.08, 0.42, 0.08), wood, Vector3(sx, 0.21, sz))
	_boxmesh(Vector3(0.07, 0.10, 2.10), wood, Vector3(-0.58, 0.47, bz))
	_boxmesh(Vector3(0.07, 0.10, 2.10), wood, Vector3(0.58, 0.47, bz))
	_boxmesh(Vector3(1.22, 0.10, 0.07), wood, Vector3(0, 0.47, bz - 1.04))
	_boxmesh(Vector3(1.22, 0.10, 0.07), wood, Vector3(0, 0.47, bz + 1.04))
	_boxmesh(Vector3(1.24, 0.66, 0.08), wood, Vector3(0, 0.78, bz - 1.10))
	_boxmesh(Vector3(1.10, 0.18, 2.00), Color(0.24, 0.23, 0.20), Vector3(0, 0.41, bz))
	# a rolled bolster under his head rather than a box sitting proud of the mattress
	var pil := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.height = 0.46
	cyl.top_radius = 0.048
	cyl.bottom_radius = 0.048
	cyl.radial_segments = 20
	pil.mesh = cyl
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.22, 0.21, 0.19)
	pmat.roughness = 0.95
	pil.material_override = pmat
	pil.rotation_degrees = Vector3(0, 0, 90)
	pil.position = Vector3(0, 0.520, -0.94)
	world.add_child(pil)
	# the body, the headcloth and the beard share one lying transform
	var lie := Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), Vector3(0, 0.605, -0.10))
	var skin := StandardMaterial3D.new()
	skin.vertex_color_use_as_albedo = false
	skin.albedo_color = Color(0.62, 0.45, 0.33)
	skin.roughness = 0.78
	skin.albedo_color = Color(1, 1, 1)
	skin.roughness = 0.62
	var body := MeshInstance3D.new()
	body.mesh = load("res://assets/father/mh_torso_cut.obj")
	body.material_override = skin
	body.transform = lie
	body.visible = OS.get_environment("NOBODY") == ""
	world.add_child(body)
	var cl := MeshInstance3D.new()
	cl.mesh = load("res://assets/father/mh_nemes.obj")
	var cm := StandardMaterial3D.new()
	cm.albedo_texture = null if OS.get_environment("FLATMAT") != "" else load("res://assets/father/T_NemesBands.png")
	cm.albedo_color = Color(0.85, 0.15, 0.15) if OS.get_environment("FLATMAT") != "" else Color(1, 1, 1)
	cm.uv1_triplanar = false
	cm.uv1_scale = Vector3(1.0, 1.0, 1.0)
	cm.roughness = 0.88
	cm.cull_mode = BaseMaterial3D.CULL_DISABLED
	cl.material_override = cm
	cl.transform = lie
	world.add_child(cl)
	var bd := MeshInstance3D.new()
	bd.mesh = load("res://assets/father/mh_beard.obj")
	var bm := StandardMaterial3D.new()
	bm.vertex_color_use_as_albedo = false
	bm.albedo_texture = load("res://assets/father/T_BeardStrands.png")
	bm.albedo_color = Color(1, 1, 1)
	bm.roughness = 0.95
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	bd.material_override = bm
	bd.transform = lie
	world.add_child(bd)
	# the cover: its own lofted cloth surface, draped to the mattress edge
	var sheet := MeshInstance3D.new()
	sheet.mesh = load("res://assets/father/bed_cloth.obj")
	var smat := StandardMaterial3D.new()
	smat.albedo_color = linen
	smat.roughness = 0.97
	smat.cull_mode = BaseMaterial3D.CULL_DISABLED
	sheet.material_override = smat
	sheet.visible = OS.get_environment("SHEETOFF") == ""
	world.add_child(sheet)
	# the room lamp and a warm fill on the face side
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.70, 0.42)
	lamp.light_energy = 1.05
	lamp.omni_range = 4.6
	lamp.omni_attenuation = 0.95
	lamp.shadow_enabled = true
	lamp.set("shadow_blur", 2.0)
	lamp.light_specular = 0.15
	world.add_child(lamp)
	lamp.global_position = Vector3(0.55, 1.18, -0.55)
	var fill := OmniLight3D.new()
	fill.light_color = Color(0.50, 0.62, 0.85)
	fill.light_energy = 0.17
	fill.omni_range = 3.2
	world.add_child(fill)
	fill.global_position = Vector3(-0.34, 0.92, -0.86)
	for lt in get_tree().current_scene.find_children("*", "Light3D", true, false):
		var lq := lt as Light3D
		if lq != null:
			print("LIGHT ", lq.name, " ", lq.get_class(), " energy=", lq.light_energy, " vis=", lq.visible)
	for m in world.find_children("*", "MeshInstance3D", true, false):
		var mm := m as MeshInstance3D
		if mm.mesh == null:
			continue
		var bb: AABB = mm.mesh.get_aabb()
		var wp: Vector3 = mm.global_transform * bb.get_center()
		if wp.distance_to(Vector3(0, 0.78, -0.88)) < 0.45:
			print("NEAR ", mm.mesh.resource_path, " centre=", wp, " size=", bb.size)
	# diagnostic: render the face camera with one object hidden at a time
	if OS.get_environment("DIAG") != "":
		var camd := Camera3D.new()
		camd.fov = 32.0
		world.add_child(camd)
		camd.current = true
		camd.global_position = Vector3(0.34, 1.10, -1.30)
		camd.look_at(Vector3(0, 0.800, -0.88), Vector3.UP)
		for cfg in [["all", ""], ["noBody", "body"], ["noNemes", "nemes"], ["noBeard", "beard"]]:
			body.visible = cfg[1] != "body"
			cl.visible = cfg[1] != "nemes"
			bd.visible = cfg[1] != "beard"
			for k in 8:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("/downloads/shots/diag_%s.png" % cfg[0])
			print("DIAG ", cfg[0], " body=", body.visible, " nemes=", cl.visible, " beard=", bd.visible)
		body.visible = true
		cl.visible = true
		bd.visible = true
	var cam := Camera3D.new()
	cam.fov = 34.0
	cam.near = 0.02
	world.add_child(cam)
	cam.current = true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var shots := [
		["bed_wide", Vector3(1.16, 1.02, -0.10), Vector3(0, 0.70, -0.72), 40.0, Vector3.UP],
		["bed_close", Vector3(0.40, 1.18, -0.52), Vector3(0.0, 0.790, -0.880), 36.0, Vector3(0, 1, 0)],
		["bed_tight", Vector3(0.06, 1.50, -0.66), Vector3(0.0, 0.790, -0.900), 34.0, Vector3(0, 0, -1)],
		["bed_game", Vector3(1.95, 1.60, -0.78), Vector3(-0.05, 0.72, -0.42), 60.0, Vector3.UP],
	]
	for mi3 in get_tree().current_scene.find_children("*", "MeshInstance3D", true, false):
		var m3 := mi3 as MeshInstance3D
		if m3 != null and m3.is_visible_in_tree() and m3.mesh != null:
			var b3: AABB = m3.mesh.get_aabb()
			print("VIS ", m3.name, " path=", m3.mesh.resource_path.get_file(), " c=", (m3.global_transform * b3.get_center()).snapped(Vector3(0.01,0.01,0.01)), " s=", b3.size.snapped(Vector3(0.01,0.01,0.01)))
	print("BEARDMESH verts=", bd.mesh.surface_get_array_len(0), " aabb=", bd.mesh.get_aabb())
	for shot in shots:
		for lt2 in get_tree().current_scene.find_children("*", "Light3D", true, false):
			var l4 := lt2 as Light3D
			if l4 != null and l4 != lamp and l4 != fill:
				l4.light_energy = 0.0
				l4.visible = false
		cam.fov = shot[3]
		cam.global_position = shot[1]
		cam.look_at(shot[2], shot[4])
		for k in 10:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % shot[0])
		print("BED ", shot[0])
	get_tree().quit()
func _do_bedroom() -> void:
	# the chamber as the player meets it: walk in from the court, one lamp, night
	for k in 30:
		await get_tree().process_frame
	if world.sun != null:
		world.sun.light_energy = 0.0
	var env: Environment = get_viewport().world_3d.environment
	if env != null:
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.010, 0.009, 0.008)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.16, 0.15, 0.15)
		env.ambient_light_energy = 0.02
	if world.player != null:
		world.player.visible = false
	var cam := Camera3D.new()
	cam.fov = 62.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var room: Node3D = world.level.get_node_or_null("Deathbed")
	if room != null:
		print("DBG room at ", room.global_position)
		for n3 in room.find_children("*", "MeshInstance3D", true, false):
			var m3 := n3 as MeshInstance3D
			if m3.mesh == null:
				continue
			var a3: AABB = m3.global_transform * m3.get_aabb()
			if a3.size.x > 2.5 or a3.size.z > 2.5:
				print("DBG wall ", a3.position, " size ", a3.size)
	if OS.get_environment("ROOMONLY") == "1":
		# isolate the chamber: hide the courtyard so anything still in frame belongs to the room
		for n in world.level.get_children():
			if String(n.name) != "Deathbed":
				n.visible = false
	var shots := [
		["room_door", Vector3(4.55, 1.62, 0.18), Vector3(0.05, 0.92, -0.42)],
		["room_step", Vector3(3.30, 1.58, 0.10), Vector3(0.15, 0.80, -0.50)],
	]
	for shot in shots:
		var cp: Vector3 = shot[1]
		var tp: Vector3 = shot[2]
		if room != null:
			cp = room.to_global(cp)
			tp = room.to_global(tp)
		cam.global_position = cp
		cam.look_at(tp, Vector3.UP)
		for k in 12:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % shot[0])
		print("ROOM ", shot[0])
	get_tree().quit()


func _do_roomdump() -> void:
	for k in 10:
		await get_tree().process_frame
	var room: Node3D = world.level.get_node_or_null("Deathbed")
	for c in room.find_children("*", "MeshInstance3D", true, false):
		var m := c as MeshInstance3D
		if m.mesh == null:
			continue
		var a: AABB = m.global_transform * m.get_aabb()
		var col := "none"
		if m.material_override is StandardMaterial3D:
			col = str((m.material_override as StandardMaterial3D).albedo_color)
		print("RD ", m.get_path(), " meshcls ", m.mesh.get_class(), " pos ", a.position, " size ", a.size, " col ", col)
	# what else in the whole world sits near that spot?
	var probe := AABB(Vector3(-13.2, 0.35, -20.0), Vector3(2.2, 1.4, 3.0))
	for c in world.level.find_children("*", "MeshInstance3D", true, false):
		var m2 := c as MeshInstance3D
		if m2.mesh == null:
			continue
		var a2: AABB = m2.global_transform * m2.get_aabb()
		if a2.intersects(probe) and not String(m2.get_path()).begins_with("/root/World/Level/Deathbed"):
			print("NEAR ", m2.get_path(), " pos ", a2.position, " size ", a2.size)
	get_tree().quit()


func _do_bones() -> void:
	for k in 10:
		await get_tree().process_frame
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file("res://assets/cast/guard_lod-72404fcc.glb", st)
	var node: Node3D = doc.generate_scene(st)
	world.add_child(node)
	for c in node.find_children("*", "Skeleton3D", true, false):
		var sk := c as Skeleton3D
		print("BONES count ", sk.get_bone_count())
		for i in sk.get_bone_count():
			print("BONE ", i, " ", sk.get_bone_name(i), " parent ", sk.get_bone_parent(i))
	for c in node.find_children("*", "MeshInstance3D", true, false):
		var m := c as MeshInstance3D
		print("MESH ", m.name, " skin ", m.skin != null, " skel ", m.skeleton, " surf0 bones ", (m.mesh.get_surface_count() > 0 and m.mesh.surface_get_arrays(0)[Mesh.ARRAY_BONES] != null))
	get_tree().quit()


func _do_route() -> void:
	# walk-in check: sample the ground along the path from the court into the chamber
	# and shoot a ray through the doorway, so the step and the opening are measured
	for k in 20:
		await get_tree().process_frame
	var space := world.get_world_3d().direct_space_state
	var prev := -99.0
	var z := -12.0
	while z > -19.5:
		var q := PhysicsRayQueryParameters3D.create(Vector3(-14.0, 4.0, z), Vector3(-14.0, -2.0, z))
		var hit := space.intersect_ray(q)
		var gy: float = hit.position.y if not hit.is_empty() else -99.0
		if absf(gy - prev) > 0.002:
			print("ROUTE z ", snappedf(z, 0.01), " ground ", snappedf(gy, 0.001))
			prev = gy
		z -= 0.05
	var q2 := PhysicsRayQueryParameters3D.create(Vector3(-14.0, 1.2, -13.0), Vector3(-14.0, 1.2, -20.5))
	var h2 := space.intersect_ray(q2)
	if h2.is_empty():
		print("ROUTE door clear at chest height")
	else:
		print("ROUTE door blocked at ", h2.position)
	get_tree().quit()


func _do_vendor() -> void:
	# close enough to see the shoulder where the folded arms bend hardest
	for k in 30:
		await get_tree().process_frame
	if world.player != null:
		world.player.visible = false
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	var vendor: Node3D = world.level.get_node_or_null("Cast_vendor")
	if vendor == null:
		print("VENDOR missing")
		get_tree().quit()
		return
	var fwd: Vector3 = vendor.global_transform.basis.z.normalized()
	var cam := Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	cam.global_position = vendor.global_position + fwd * 1.9 + vendor.global_transform.basis.x * 0.55 + Vector3(0, 1.55, 0)
	cam.look_at(vendor.global_position + Vector3(0, 1.32, 0), Vector3.UP)
	for k in 14:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/vendor_shoulder.png")
	print("VENDOR shot")
	get_tree().quit()


func _do_cast() -> void:
	# the six painted figures the parent sent, standing in the court. Two frames: the
	# judgement view square on to the arc, then the same group as a player meets them.
	for k in 30:
		await get_tree().process_frame
	if world.player != null:
		world.player.visible = false
	# the game's own procedural crowd steps out so the six can be judged on their own
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	# ground probe: which rows of the court are clear of the fallen column and its drums
	for pz in [2.0, 3.0, 4.0, 5.0, 8.5, 9.0, 9.5, 10.0, 10.5, 11.0, 12.0]:
		var line := "PROBE z=%.1f" % pz
		for px in [-5.0, -4.0, -3.0, -2.0, -1.0, 0.0, 1.0, 2.0, 3.0, 4.0, 5.0]:
			line += " %4.2f" % world._ground_y(px, pz)
		print(line)
	if world.hud != null:
		world.hud.visible = false
	var cam := Camera3D.new()
	cam.fov = 34.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	cam.global_position = Vector3(0.0, 1.62, 18.4)
	cam.look_at(Vector3(0.0, 1.02, 9.6), Vector3.UP)
	for k in 14:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/cast_lineup.png")
	print("CAST cam ground ", world._ground_y(0.0, 18.4))
	# second frame: the group as the player sees it coming across the court
	cam.fov = 50.0
	cam.global_position = Vector3(2.2, 1.60, 15.0)
	cam.look_at(Vector3(-0.4, 1.00, 9.6), Vector3.UP)
	for k in 10:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/cast_court.png")
	print("CAST shot")
	# turn the six: back to the camera, then side on
	cam.fov = 34.0
	cam.global_position = Vector3(0.0, 1.62, 18.4)
	cam.look_at(Vector3(0.0, 1.02, 9.6), Vector3.UP)
	for tag in ["guard", "official", "lady", "servant", "citizen", "pharaoh"]:
		var a = world.level.get_node_or_null("Cast_" + tag)
		if a != null:
			a.speed = 0.0
	for pair in [["back", 3.14159], ["side", 1.5708], ["side2", -1.5708]]:
		for tag in ["guard", "official", "lady", "servant", "citizen", "pharaoh"]:
			var a2 = world.level.get_node_or_null("Cast_" + tag)
			if a2 != null:
				a2.yaw = float(pair[1])
		for k in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/cast_turn_%s.png" % pair[0])
	get_tree().quit()


func _do_newhead() -> void:
	for k in 20:
		await get_tree().process_frame
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	if world.player != null:
		world.player.visible = false
	if world.sun != null:
		world.sun.light_energy = 0.06
	var mi := MeshInstance3D.new()
	mi.mesh = load("res://assets/father/mh_head.obj")
	var skin := StandardMaterial3D.new()
	skin.vertex_color_use_as_albedo = false
	skin.albedo_color = Color(0.62, 0.45, 0.33)
	skin.roughness = 0.78
	skin.albedo_color = Color(1, 1, 1)
	skin.roughness = 0.62
	mi.material_override = skin
	mi.position = Vector3(0, 0, 13)
	world.add_child(mi)
	if world.level != null:
		world.level.visible = false
	var mpos := Vector3(0, 0.78, 13)
	for n2 in world.find_children("*", "MeshInstance3D", true, false):
		var m2 := n2 as MeshInstance3D
		if m2 == mi or m2.mesh == null:
			continue
		var c2: Vector3 = m2.global_transform.origin
		if c2.distance_to(mpos) < 4.0:
			print("NEARBY ", m2.name, " at ", c2, " vis=", m2.visible)
			if m2.is_visible_in_tree():
				m2.visible = false
	if mi.mesh == null:
		print("NEWHEAD mesh failed to load")
		get_tree().quit()
		return
	var ab: AABB = mi.mesh.get_aabb()
	var top: float = ab.end.y
	var hp := Vector3(0, top - 0.13, 13.02)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.72, 0.42)
	lamp.light_energy = 1.15
	lamp.omni_range = 2.4
	lamp.shadow_enabled = true
	lamp.set("shadow_blur", 2.0)
	lamp.light_specular = 0.15
	world.add_child(lamp)
	lamp.global_position = hp + Vector3(-0.95, 0.16, -0.75)
	var cam := Camera3D.new()
	cam.fov = 26.0
	cam.near = 0.02
	world.add_child(cam)
	cam.current = true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var shots := [
		["mh_head_34", Vector3(0.60, 0.07, 1.00)],
		["mh_head_front", Vector3(0.03, 0.01, 1.15)],
	]
	for sh in shots:
		cam.global_position = hp + (sh[1] as Vector3)
		cam.look_at(hp + Vector3(0, 0.01, 0), Vector3.UP)
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % sh[0])
		print("NEWHEAD ", sh[0], " top=", top)
	get_tree().quit()


func _do_lamp() -> void:
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(0, 0, 13)
	p.s_dir = Vector2.ZERO
	for k in 30:
		await get_tree().process_frame
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	var sk = p._skel
	if world.sun != null:
		world.sun.light_energy = 0.06
	var hi: int = sk.find_bone("Head")
	var hp: Vector3 = (sk.global_transform * sk.get_bone_global_pose(hi)).origin
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.72, 0.42)
	lamp.light_energy = 3.4
	lamp.omni_range = 2.6
	lamp.shadow_enabled = true
	lamp.set("shadow_blur", 2.0)
	lamp.light_specular = 0.15
	world.add_child(lamp)
	lamp.global_position = hp + Vector3(-0.52, 0.14, -0.40)
	var cam := Camera3D.new()
	cam.fov = 26.0
	cam.near = 0.02
	world.add_child(cam)
	cam.current = true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var shots := [
		["lamp_head", Vector3(0.30, 0.04, -0.56)],
		["lamp_head_front", Vector3(0.02, 0.02, -0.60)],
	]
	for sh in shots:
		cam.global_position = hp + (sh[1] as Vector3)
		cam.look_at(hp + Vector3(0, 0.02, 0), Vector3.UP)
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % sh[0])
		print("LAMP ", sh[0])
	get_tree().quit()


func _do_father() -> void:
	var p = world.player
	var sk = p._skel
	if sk != null:
		print("SKEL scale ", sk.global_transform.basis.get_scale())
		for b in ["Head", "Neck", "Hips", "Spine1", "RightHand", "RightFoot"]:
			var bi: int = sk.find_bone("mixamorig_" + b)
			if bi >= 0:
				print("BONE ", b, " rest ", sk.get_bone_global_rest(bi).origin)
		print("MODEL scale ", p.model.scale)
	p.scripted = true
	p.global_position = Vector3(0, 0, 13)
	p.s_dir = Vector2.ZERO
	for k in 40:
		await get_tree().process_frame
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	var cam := Camera3D.new()
	cam.fov = 32.0
	cam.near = 0.02
	world.add_child(cam)
	cam.current = true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var base: Vector3 = p.global_position
	var shots := [
		["father_front", Vector3(0.0, 1.05, -3.30)],
		["father_34", Vector3(1.95, 1.15, -2.70)],
		["father_head_front", Vector3(0.0, 0.02, -0.62)],
		["father_head_34", Vector3(0.40, 0.05, -0.48)],
	]
	for sh in shots:
		var nm := str(sh[0])
		var aim := base + Vector3(0, 0.95, 0)
		var off: Vector3 = sh[1]
		var fov := 32.0
		if nm.find("head") >= 0 or nm.find("hand") >= 0:
			var bi: int = sk.find_bone("Head" if nm.find("head") >= 0 else "hand_r")
			var bp: Vector3 = base
			if bi >= 0:
				bp = (sk.global_transform * sk.get_bone_global_pose(bi)).origin
			if nm.find("hand") >= 0:
				aim = bp
				off = Vector3(-0.16, 0.02, -0.34)
			else:
				aim = bp + Vector3(0, 0.055, 0)
			fov = 22.0
		cam.global_position = aim + off
		cam.fov = fov
		cam.look_at(aim, Vector3.UP)
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % sh[0])
		print("FATHER ", sh[0])
	get_tree().quit()

func _do_beards() -> void:
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(0, 0, 13)
	p.s_dir = Vector2.ZERO
	for k in 20:
		await get_tree().process_frame
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	var cam := Camera3D.new()
	cam.fov = 32.0
	cam.near = 0.02
	world.add_child(cam)
	cam.current = true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var base: Vector3 = p.global_position
	var wb = p.wardrobe
	var shots := [
		["beard_a_front", "beard_a", Vector3(0.0, 1.75, -1.30)],
		["beard_a_34", "beard_a", Vector3(0.82, 1.77, -1.00)],
		["beard_b_front", "beard_b", Vector3(0.0, 1.75, -1.30)],
		["beard_b_34", "beard_b", Vector3(0.82, 1.77, -1.00)],
	]
	for sh in shots:
		if wb != null:
			for key in ["beard_a", "beard_b"]:
				var nd = wb.get(key)
				if nd != null:
					nd.visible = (key == sh[1])
		cam.global_position = base + (sh[2] as Vector3)
		cam.look_at(base + Vector3(0, 1.72, 0), Vector3.UP)
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % sh[0])
		print("BEARD ", sh[0])
	get_tree().quit()

func _do_crown() -> void:
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(0, 0, 13)
	p.s_dir = Vector2.ZERO
	for k in 20:
		await get_tree().process_frame
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	var cam := Camera3D.new()
	cam.fov = 26.0
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.near = 0.02
	world.add_child(cam)
	cam.current = true
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var base: Vector3 = p.global_position
	var eye: Vector3 = base + Vector3(0, 1.98, 0)
	var shots := [
		["crown_front", Vector3(0.0, 1.98, -3.00), eye],
		["crown_34", Vector3(2.15, 2.04, -2.15), eye],
	]
	for sh in shots:
		cam.global_position = base + (sh[1] as Vector3)
		cam.look_at(sh[2], Vector3.UP)
		print("CROWN dist=", cam.global_position.distance_to(sh[2]))
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % sh[0])
		print("CROWN ", sh[0])
	get_tree().quit()


func _do_figs() -> void:
	for k in 20:
		await get_tree().process_frame
	if world.player != null:
		world.player.visible = false
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	var kinds: Array = OS.get_environment("FIGS").split(",")
	var cam := Camera3D.new()
	cam.fov = 28.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var base := Vector3(0.0, 0.06, 12.0)
	var figs := []
	var i := 0
	for kd in kinds:
		var f := Node3D.new()
		f.set_script(load("res://scripts/figure.gd"))
		world.level.add_child(f)
		f.position = base + Vector3(float(i) * 1.3 - float(kinds.size() - 1) * 0.65, 0, 0)
		f.build(kd)
		figs.append(f)
		i += 1
	for view in ["front", "back", "side"]:
		var yaw := 0.0
		if view == "back":
			yaw = 180.0
		if view == "side":
			yaw = 90.0
		for f in figs:
			f.rotation_degrees.y = yaw
		cam.global_position = base + Vector3(0, 1.05, 7.5)
		cam.look_at(base + Vector3(0, 1.0, 0), Vector3.UP)
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/figs_%s.png" % view)
	print("FIGS done")
	get_tree().quit()


const TRIPO_H := {"guard": 1.908, "pharaoh": 1.952, "lady": 1.718, "servant": 1.68, "citizen": 1.744, "official": 1.75}

func _tripo_node(tag: String, pos: Vector3, yaw_deg: float) -> Node3D:
	var packed: PackedScene = load("res://assets/tripo/%s.glb" % tag)
	var n: Node3D = packed.instantiate()
	world.level.add_child(n)
	var vm := StandardMaterial3D.new()
	vm.vertex_color_use_as_albedo = true
	vm.vertex_color_is_srgb = true
	vm.roughness = 0.85
	for c in n.find_children("*", "MeshInstance3D", true, false):
		(c as MeshInstance3D).material_override = vm
	n.rotation_degrees = Vector3(0, yaw_deg, 0)
	var box: AABB = world._cast_aabb(n)
	print("TRIPO ", tag, " aabb ", box.position, " size ", box.size)
	var k: float = float(TRIPO_H[tag]) / box.size.y
	n.scale = Vector3(k, k, k)
	var box2: AABB = world._cast_aabb(n)
	var ctr: Vector3 = box2.position + box2.size * 0.5
	n.position += Vector3(pos.x - ctr.x, world._ground_y(pos.x, pos.z) - box2.position.y, pos.z - ctr.z)
	return n

func _do_tripo() -> void:
	for k in 20:
		await get_tree().process_frame
	if world.player != null:
		world.player.visible = false
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	var tags: Array = OS.get_environment("TRIPO").split(",")
	var yaw := float(OS.get_environment("TRIPOYAW") if OS.get_environment("TRIPOYAW") != "" else "0")
	# put each billboard of that figure beside the mesh
	var cam := Camera3D.new()
	cam.fov = 30.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var i := 0
	for t in tags:
		var a = world.level.get_node_or_null("Cast_" + t)
		var x := float(i) * 2.6 - float(tags.size() - 1) * 1.3
		if a != null:
			a.speed = 0.0
			a.global_position = Vector3(x - 0.6, world._ground_y(x - 0.6, 12.0), 12.0)
		_tripo_node(t, Vector3(x + 0.6, 0, 12.0), yaw)
		i += 1
	cam.global_position = Vector3(0, 1.3, 20.0)
	cam.look_at(Vector3(0, 1.0, 12.0), Vector3.UP)
	for k in 10:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/tripo_%s.png" % OS.get_environment("TRIPOOUT"))
	get_tree().quit()


# bind the guard mesh to the 23-joint skeleton by nearest-bone-segment weights, walk it
func _do_triposkin() -> void:
	for k in 20:
		await get_tree().process_frame
	if world.player != null:
		world.player.visible = false
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	var tag := OS.get_environment("TRIPO")
	var fig := Node3D.new()
	fig.set_script(load("res://scripts/figure.gd"))
	world.level.add_child(fig)
	fig.position = Vector3(0, world._ground_y(0, 12.0), 12.0)
	fig.build_skeleton_only()
	var sk: Skeleton3D = fig.sk
	# the source mesh, fitted to the skeleton: body height (without the spear) ~1.75 m
	var src: Node3D = (load("res://assets/tripo/%s.glb" % tag) as PackedScene).instantiate()
	var mi0: MeshInstance3D = src.find_children("*", "MeshInstance3D", true, false)[0]
	var arr: Array = mi0.mesh.surface_get_arrays(0)
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var cols = arr[Mesh.ARRAY_COLOR]
	var idx = arr[Mesh.ARRAY_INDEX]
	var mn := Vector3(1e9, 1e9, 1e9)
	var mx := Vector3(-1e9, -1e9, -1e9)
	for v in vs:
		mn = mn.min(v)
		mx = mx.max(v)
	var k: float = float(TRIPO_H[tag]) / (mx.y - mn.y)
	var cx := (mn.x + mx.x) * 0.5
	var cz := (mn.z + mx.z) * 0.5
	# segments: bone, a, b, radius bias
	var segs := []
	var R: Dictionary = fig.rest
	segs.append(["Head", R["Neck"], R["Head"] + Vector3(0, 0.12, 0)])
	segs.append(["Neck", R["Chest"] + Vector3(0, 0.1, 0), R["Neck"]])
	segs.append(["Chest", R["Spine"], R["Chest"] + Vector3(0, 0.16, 0)])
	segs.append(["Spine", R["Hips"], R["Spine"]])
	segs.append(["Hips", Vector3(0, 0.88, 0), R["Hips"]])
	for n in [".L", ".R"]:
		segs.append(["UpperArm" + n, R["UpperArm" + n], R["LowerArm" + n]])
		segs.append(["LowerArm" + n, R["LowerArm" + n], R["Hand" + n]])
		segs.append(["Hand" + n, R["Hand" + n], R["Hand" + n] + Vector3(0, -0.10, 0)])
		segs.append(["UpperLeg" + n, R["UpperLeg" + n], R["LowerLeg" + n]])
		segs.append(["LowerLeg" + n, R["LowerLeg" + n], R["Foot" + n]])
		segs.append(["Foot" + n, R["Foot" + n], R["Toes" + n]])
	var pos := PackedVector3Array()
	var bones := PackedInt32Array()
	var wts := PackedFloat32Array()
	var ycut := float(TRIPO_H[tag])
	for v in vs:
		var p := Vector3(-(v.x - cx) * k, (v.y - mn.y) * k, -(v.z - cz) * k)   # turned to face +Z
		pos.append(p)
		var cand := []
		for s in segs:
			var a: Vector3 = s[1]
			var b: Vector3 = s[2]
			var ab := b - a
			var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 1e-6), 0.0, 1.0)
			var d := (p - (a + ab * t)).length()
			cand.append([d, String(s[0])])
		cand.sort_custom(func(x, y): return x[0] < y[0])
		var used := {}
		var picks := []
		for c2 in cand:
			if not used.has(c2[1]):
				used[c2[1]] = true
				picks.append(c2)
			if picks.size() == 4:
				break
		var tot := 0.0
		var ws := []
		for pk in picks:
			var w := 1.0 / pow(float(pk[0]) + 0.02, 4.0)
			ws.append(w)
			tot += w
		for q in 4:
			bones.append(sk.find_bone(picks[q][1]))
			wts.append(float(ws[q]) / tot)
	var na: Array = []
	na.resize(Mesh.ARRAY_MAX)
	na[Mesh.ARRAY_VERTEX] = pos
	na[Mesh.ARRAY_COLOR] = cols
	na[Mesh.ARRAY_BONES] = bones
	na[Mesh.ARRAY_WEIGHTS] = wts
	# flip winding because x and z were mirrored
	var ni := PackedInt32Array()
	for i in range(0, idx.size(), 3):
		ni.append(idx[i])
		ni.append(idx[i + 2])
		ni.append(idx[i + 1])
	na[Mesh.ARRAY_INDEX] = ni
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, na)
	var mi := MeshInstance3D.new()
	mi.mesh = am
	var vm := StandardMaterial3D.new()
	vm.vertex_color_use_as_albedo = true
	vm.vertex_color_is_srgb = true
	vm.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = vm
	sk.add_child(mi)
	var skin := Skin.new()
	for i in sk.get_bone_count():
		skin.add_bind(i, sk.get_bone_global_rest(i).affine_inverse())
	mi.skin = skin
	mi.skeleton = mi.get_path_to(sk)
	var cam := Camera3D.new()
	cam.fov = 30.0
	world.add_child(cam)
	cam.current = true
	cam.global_position = Vector3(0, 1.3, 20.0)
	cam.look_at(Vector3(0, 1.0, 12.0), Vector3.UP)
	var shots := {"rest": [0.0, 0.0], "stride": [0.5, 0.5], "stride2": [-0.5, 0.5]}
	for name in shots:
		var s: float = shots[name][0]
		for nm in ["UpperLeg.L", "UpperLeg.R", "UpperArm.L", "UpperArm.R"]:
			var sign: float = 1.0 if nm.ends_with(".L") else -1.0
			var leg: bool = nm.begins_with("UpperLeg")
			var ang: float = s * sign * (1.0 if leg else -0.8)
			sk.set_bone_pose_rotation(sk.find_bone(nm), Quaternion(Vector3.RIGHT, ang))
		var kn: float = maxf(0.0, -s) * 0.0
		for k2 in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/triposkin_%s.png" % name)
	get_tree().quit()


func _do_castwalk() -> void:
	for k in 20:
		await get_tree().process_frame
	if world.player != null:
		world.player.visible = false
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	var cam := Camera3D.new()
	cam.fov = 40.0
	world.add_child(cam)
	cam.current = true
	cam.global_position = Vector3(0, 1.6, 18.0)
	cam.look_at(Vector3(0, 1.0, 10.5), Vector3.UP)
	var t := 0.0
	var n := 0
	while t < 9.0:
		await get_tree().process_frame
		t += get_process_delta_time()
		if t > float(n + 1) * 2.2:
			n += 1
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("/downloads/shots/walk_%d.png" % n)
	get_tree().quit()


func _do_npctest() -> void:
	# A real rig: his painted guard mesh, skinned onto a humanoid skeleton, so it
	# bends and walks instead of swapping drawings.
	var rig: Node3D = load("res://assets/hero/UAL1_Standard.glb").instantiate()
	world.add_child(rig)
	var skel: Skeleton3D = null
	for c in rig.find_children("*", "Skeleton3D", true, false):
		skel = c
		break
	var ap: AnimationPlayer = null
	for c in rig.find_children("*", "AnimationPlayer", true, false):
		ap = c
		break
	print("RIG skel=", skel, " bones=", skel.get_bone_count() if skel else -1, " ap=", ap)
	var src: Node3D = load("res://assets/tripo/guard.glb").instantiate()
	var smi: MeshInstance3D = null
	for c in src.find_children("*", "MeshInstance3D", true, false):
		smi = c
		break
	var arrays := smi.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var bb: AABB = smi.mesh.get_aabb()
	var sy := 1.75 / bb.size.y
	# bone segments in skeleton space
	var nb := skel.get_bone_count()
	var a: Array[Vector3] = []
	var b: Array[Vector3] = []
	for i in nb:
		var o: Vector3 = skel.get_bone_global_rest(i).origin
		var p: int = skel.get_bone_parent(i)
		var po: Vector3 = skel.get_bone_global_rest(p).origin if p >= 0 else o
		a.append(po)
		b.append(o)
	# the lowest bone is the root, keep it out of the weighting
	var bones := PackedInt32Array()
	var wts := PackedFloat32Array()
	var root_i := skel.get_bone_parent(0)
	for vi in verts.size():
		var v := verts[vi]
		v = Vector3(v.x * sy, (v.y - bb.position.y) * sy, v.z * sy)
		var best := [1e9, 1e9]
		var bi := [0, 0]
		for i in nb:
			if i == 0:
				continue
			var d := _seg_dist(v, a[i], b[i])
			if d < best[0]:
				best[1] = best[0]
				bi[1] = bi[0]
				best[0] = d
				bi[0] = i
			elif d < best[1]:
				best[1] = d
				bi[1] = i
		var w0 := 1.0 / pow(best[0] + 0.01, 2.0)
		var w1 := 1.0 / pow(best[1] + 0.01, 2.0)
		var t := w0 / (w0 + w1)
		for k in 4:
			if k == 0:
				bones.append(bi[0])
				wts.append(t)
			elif k == 1:
				bones.append(bi[1])
				wts.append(1.0 - t)
			else:
				bones.append(0)
				wts.append(0.0)
	arrays[Mesh.ARRAY_BONES] = bones
	arrays[Mesh.ARRAY_WEIGHTS] = wts
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var skin := Skin.new()
	for i in nb:
		skin.add_bind(i, skel.get_bone_global_rest(i).affine_inverse())
	var body := MeshInstance3D.new()
	body.mesh = am
	body.skin = skin
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.92
	mat.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	body.material_override = mat
	skel.add_child(body)
	body.skeleton = NodePath("..")
	rig.position = world.player.global_position + Vector3(2.4, 0, -1.6)
	rig.rotation_degrees.y = 200.0
	var cam := Camera3D.new()
	cam.fov = 32.0
	world.add_child(cam)
	cam.current = true
	var tgt: Vector3 = rig.position + Vector3(0, 0.95, 0)
	for k in 40:
		await get_tree().process_frame
	if ap != null:
		print("ANIMS ", ap.get_animation_list())
	# front and side, standing
	cam.position = tgt + Vector3(0, 0.25, 3.1)
	cam.look_at(tgt)
	for k in 8:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/downloads/shots/npc_front.png")
	cam.position = tgt + Vector3(3.1, 0.25, 0.2)
	cam.look_at(tgt)
	for k in 8:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/downloads/shots/npc_side.png")
	# walking, two moments of the same cycle
	if ap != null:
		var name := ""
		for n in ap.get_animation_list():
			if String(n).to_lower().contains("walk"):
				name = n
				break
		if name != "":
			ap.play(name)
			ap.seek(0.15, true)
			for k in 6:
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png("/downloads/shots/npc_walk1.png")
			ap.seek(0.55, true)
			for k in 6:
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png("/downloads/shots/npc_walk2.png")
	print("NPCTEST done")
	get_tree().quit()

func _seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.000001:
		return p.distance_to(a)
	var t: float = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)


const NPC_MAP := {
	"pelvis": "Hips", "spine_01": "Spine", "spine_02": "Spine", "spine_03": "Chest",
	"neck_01": "Neck", "Head": "Head",
	"clavicle_l": "Shoulder.L", "upperarm_l": "UpperArm.L", "lowerarm_l": "LowerArm.L", "hand_l": "Hand.L",
	"clavicle_r": "Shoulder.R", "upperarm_r": "UpperArm.R", "lowerarm_r": "LowerArm.R", "hand_r": "Hand.R",
	"thigh_l": "UpperLeg.L", "calf_l": "LowerLeg.L", "foot_l": "Foot.L", "ball_l": "Toes.L",
	"thigh_r": "UpperLeg.R", "calf_r": "LowerLeg.R", "foot_r": "Foot.R", "ball_r": "Toes.R",
}

func _pose_aim(gsk: Skeleton3D, bone: String, dir: Vector3) -> void:
	world._aim_bone(gsk, bone, dir)
	gsk.force_update_all_bone_transforms()


func _pose_stand2(gsk: Skeleton3D) -> void:
	_reset_rig(gsk)
	_pose_aim(gsk, "UpperArm.L", Vector3(0.17, -0.98, 0.04))
	_pose_aim(gsk, "UpperArm.R", Vector3(-0.17, -0.98, 0.04))
	_pose_aim(gsk, "LowerArm.L", Vector3(0.10, -0.97, 0.10))
	_pose_aim(gsk, "LowerArm.R", Vector3(-0.10, -0.97, 0.10))
	_pose_aim(gsk, "UpperLeg.L", Vector3(0.04, -0.99, 0.0))
	_pose_aim(gsk, "UpperLeg.R", Vector3(-0.04, -0.99, 0.0))
	_pose_aim(gsk, "LowerLeg.L", Vector3(0.0, -0.99, 0.02))
	_pose_aim(gsk, "LowerLeg.R", Vector3(0.0, -0.99, 0.02))
	_keep_hands_steady(gsk)


func _keep_hands_steady(gsk: Skeleton3D) -> void:
	for n in ["Hand.L", "Hand.R"]:
		var hi: int = gsk.find_bone(n)
		if hi < 0 or not _hand_rest.has(hi):
			continue
		var cur: Transform3D = gsk.get_bone_global_pose(hi)
		gsk.set_bone_global_pose(hi, Transform3D(_hand_rest[hi], cur.origin))
	gsk.force_update_all_bone_transforms()


func _pose_walk2(gsk: Skeleton3D, ph: float) -> void:
	_reset_rig(gsk)
	var sw: float = sin(ph)
	var cw: float = cos(ph)
	var a: float = 0.42 * sw
	_pose_aim(gsk, "UpperLeg.L", Vector3(0.04, -cos(a), sin(a)))
	_pose_aim(gsk, "UpperLeg.R", Vector3(-0.04, -cos(a), -sin(a)))
	var bl: float = max(0.0, -sw) * 0.9 + 0.05
	var br: float = max(0.0, sw) * 0.9 + 0.05
	_pose_aim(gsk, "LowerLeg.L", Vector3(0.0, -cos(bl), -sin(bl)))
	_pose_aim(gsk, "LowerLeg.R", Vector3(0.0, -cos(br), -sin(br)))
	_pose_aim(gsk, "UpperArm.L", Vector3(0.17, -0.95, -0.28 * sw))
	_pose_aim(gsk, "UpperArm.R", Vector3(-0.17, -0.95, 0.28 * sw))
	_pose_aim(gsk, "LowerArm.L", Vector3(0.10, -0.95, -0.20 * sw))
	_pose_aim(gsk, "LowerArm.R", Vector3(-0.10, -0.95, 0.20 * sw))
	_pose_aim(gsk, "Spine", Vector3(0.0, 1.0, 0.06))
	_pose_aim(gsk, "Chest", Vector3(0.0, 1.0, 0.04))
	_keep_hands_steady(gsk)


func _do_kiltinfo() -> void:
	var packed: PackedScene = load("res://assets/cast/guard_lod-72404fcc.glb")
	var m: Node3D = packed.instantiate()
	world.add_child(m)
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var mm: MeshInstance3D = mi
		print("KILT mesh ", mm.name, " surfaces ", mm.mesh.get_surface_count())
		var sk: Skeleton3D = null
		for c in m.find_children("*", "Skeleton3D", true, false):
			sk = c
			break
		for si in mm.mesh.get_surface_count():
			var mat := mm.mesh.surface_get_material(si)
			var mn: String = mat.resource_name if mat != null else "?"
			var arr: Array = mm.mesh.surface_get_arrays(si)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bones = arr[Mesh.ARRAY_BONES]
			var wts = arr[Mesh.ARRAY_WEIGHTS]
			print("KILT surf ", si, " mat ", mn, " verts ", verts.size(), " has_bones ", bones != null, " fmt ", mm.mesh.surface_get_format(si))
			if bones == null:
				continue
			if si == 1:
				var band := {}
				for vi in verts.size():
					var v := verts[vi]
					if v.y > 1.05:
						continue
					var key := int(floor(v.y * 10.0))
					if not band.has(key):
						band[key] = [1e9, -1e9, 1e9, -1e9, 0]
					var b: Array = band[key]
					b[0] = min(b[0], v.x); b[1] = max(b[1], v.x)
					b[2] = min(b[2], v.z); b[3] = max(b[3], v.z)
					b[4] += 1
				var keys := band.keys()
				keys.sort()
				for k in keys:
					print("KILTBAND y~%.2f x[%.3f,%.3f] z[%.3f,%.3f] n=%d" % [float(k) / 10.0, band[k][0], band[k][1], band[k][2], band[k][3], band[k][4]])
				var near := 0
				for vi in verts.size():
					var v2 := verts[vi]
					if v2.y < 1.05 and abs(v2.x) < 0.08 and v2.z > 0.0:
						near += 1
				print("KILTGAP front-centre verts ", near)
			for vi in [0, verts.size() / 2, verts.size() - 1]:
				var bi := int(vi)
				var line := "KILT v%d y=%.3f x=%.3f bones=[" % [bi, verts[bi].y, verts[bi].x]
				for k in 4:
					var idx: int = int(bones[bi * 4 + k])
					var nm: String = sk.get_bone_name(idx) if sk != null and idx < sk.get_bone_count() else str(idx)
					line += "%s:%.2f " % [nm, wts[bi * 4 + k]]
				print(line, "]")
	get_tree().quit()


func _do_walkclip() -> void:
	# three seconds of the walking guard crossing the court, close, to judge foot contact
	var cam := Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	cam.global_position = Vector3(0.0, 1.5, 1.2)
	cam.look_at(Vector3(0.0, 0.95, 6.0), Vector3.UP)
	if world.hud != null:
		world.hud.visible = false
	for i in 90:
		cam.current = true
		await get_tree().process_frame
	print("WALKCLIP done")
	get_tree().quit()


func _do_ch1clip() -> void:
	# six seconds of the player walking up to the gate under his own input, his own follow
	# camera, recorded: the legs are driven by his walk animation, not by sliding him
	var p = world.player
	p.scripted = true
	p.cam_yaw = 0.0
	p.cam_pitch = -0.03
	p.global_position = Vector3(0.4, world._ground_y(0.4, 13.0), 13.0)
	p.s_dir = Vector2.ZERO
	for k in 20:
		await get_tree().process_frame
	p.s_dir = Vector2(0, 1)
	for i in 180:
		p.snap_camera()
		await get_tree().process_frame
	p.s_dir = Vector2.ZERO
	print("CH1CLIP done pos ", p.global_position)
	get_tree().quit()


func _do_ch1play() -> void:
	# his own follow camera, walking up to the gate: no override, just place him and shoot
	var p = world.player
	p.scripted = true
	p.cam_yaw = PI
	p.cam_pitch = -0.03
	var ql: int = int(OS.get_environment("QUALITY")) if OS.get_environment("QUALITY") != "" else 2
	load("res://scripts/quality.gd").apply(world, ql)
	print("CH1PLAY quality=", ql)
	for k in 10:
		await get_tree().process_frame
	var n := 0
	for yaw in [0.0, PI * 0.5, PI, PI * 1.5]:
		p.global_position = Vector3(0.4, world._ground_y(0.4, 10.4), 10.4)
		p.cam_yaw = yaw
		p.snap_camera()
		for k in 14:
			await get_tree().process_frame
		p.snap_camera()
		await RenderingServer.frame_post_draw
		n += 1
		get_viewport().get_texture().get_image().save_png("/downloads/shots/ch1_play%d.png" % n)
		print("CH1PLAY draw_calls=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	print("CH1PLAY done")
	get_tree().quit()


func _do_ch1walk() -> void:
	# the live scene with the HUD on and the hero standing in it, shot from a scripted
	# camera over the gate plaza where the two rigged walkers cross
	var p = world.player
	p.scripted = true
	p.global_position = Vector3(2.2, world._ground_y(2.2, 11.6), 11.6)
	p.cam_yaw = PI * 0.85
	p.cam_pitch = -0.05
	for k in 20:
		await get_tree().process_frame
	p.snap_camera()
	var cam := Camera3D.new()
	cam.fov = 44.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	cam.global_position = Vector3(0.0, 1.68, 14.6)
	cam.look_at(Vector3(0.0, 1.05, 9.2), Vector3.UP)
	for n in 3:
		for k in 45:
			await get_tree().process_frame
		cam.current = true
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/ch1_walk%d.png" % (n + 1))
	print("CH1WALK done")
	get_tree().quit()


func _do_npctest2() -> void:
	# A real rigged NPC: his own guard model driven by its own 22-bone skeleton, posed
	# and walked by aiming joints, so it moves with a rig instead of swapping drawings.
	for k in 20:
		await get_tree().process_frame
	if world.player != null:
		world.player.visible = false
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	for n in world.find_children("*", "Node3D", true, false):
		var f: String = n.name
		if f.begins_with("Cast_") or f.begins_with("cast_"):
			n.visible = false
	var guard: Node3D = load("res://assets/cast/guard_lod-72404fcc.glb").instantiate()
	world.add_child(guard)
	load("res://scripts/cast_fix.gd").fix(guard)
	var gsk: Skeleton3D = null
	for c in guard.find_children("*", "Skeleton3D", true, false):
		gsk = c
		break
	print("NPC guard bones=", gsk.get_bone_count())
	_base_rot.clear()
	for i in gsk.get_bone_count():
		_base_rot[i] = gsk.get_bone_pose_rotation(i)
	_hand_rest.clear()
	for n in ["Hand.L", "Hand.R"]:
		var hi: int = gsk.find_bone(n)
		if hi >= 0:
			_hand_rest[hi] = gsk.get_bone_global_pose(hi).basis.orthonormalized()
	var spot := Vector3(0.0, world._ground_y(0.0, 10.5), 10.5)
	guard.global_position = spot
	guard.rotation_degrees.y = 0.0
	var cam := Camera3D.new()
	cam.fov = 34.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var tgt: Vector3 = spot + Vector3(0, 1.0, 0)
	for k in 6:
		await get_tree().process_frame
	# untouched rig, as it comes out of the file
	cam.global_position = spot + Vector3(0.0, 1.15, 4.6)
	cam.look_at(tgt, Vector3.UP)
	cam.current = true
	for k in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/npc_rest.png")
	_reset_rig(gsk)
	for k in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/npc_reset.png")
	_pose_stand2(gsk)
	for k in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/npc_front.png")
	cam.global_position = spot + Vector3(4.6, 1.15, 0.0)
	cam.look_at(tgt, Vector3.UP)
	cam.current = true
	for k in 8:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/npc_side.png")
	cam.global_position = spot + Vector3(3.4, 1.15, 3.4)
	cam.look_at(tgt, Vector3.UP)
	cam.current = true
	for k in 8:
		await get_tree().process_frame
	for step in 3:
		_pose_walk2(gsk, TAU * (0.12 + 0.33 * float(step)))
		for k in 4:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/npc_walk%d.png" % (step + 1))
	print("NPCTEST2 done")
	get_tree().quit()


func _apply_retarget(gsk: Skeleton3D, usk: Skeleton3D, pairs: Array) -> void:
	for p in pairs:
		var ub: int = p[0]
		var gi: int = p[1]
		var u_rest: Quaternion = p[2]
		var g_rest: Quaternion = p[3]
		var u_now: Quaternion = usk.get_bone_pose_rotation(ub)
		var delta: Quaternion = u_rest.inverse() * u_now
		gsk.set_bone_pose_rotation(gi, g_rest * delta)


func _rot(gsk: Skeleton3D, bone: String, x: float, y: float, z: float) -> void:
	var i: int = gsk.find_bone(bone)
	if i < 0:
		return
	gsk.set_bone_pose_rotation(i, Quaternion.from_euler(Vector3(x, y, z)))

var _base_rot := {}
var _hand_rest := {}

func _reset_rig(gsk: Skeleton3D) -> void:
	# back to the pose the file ships with: that is this rig's rest, identity is not
	for i in gsk.get_bone_count():
		if _base_rot.has(i):
			gsk.set_bone_pose_rotation(i, _base_rot[i])
	gsk.force_update_all_bone_transforms()

func _pose_stand(gsk: Skeleton3D) -> void:
	_reset_rig(gsk)
	_rot(gsk, "UpperArm.L", 0.0, 0.0, 0.0)
	_rot(gsk, "UpperArm.R", 0.0, 0.0, 0.0)
	_rot(gsk, "LowerArm.L", 0.0, 0.0, 0.0)
	_rot(gsk, "LowerArm.R", 0.0, 0.0, 0.0)
	_rot(gsk, "UpperLeg.L", 0.0, 0.0, 0.0)
	_rot(gsk, "UpperLeg.R", 0.0, 0.0, 0.0)
	_rot(gsk, "LowerLeg.L", 0.0, 0.0, 0.0)
	_rot(gsk, "LowerLeg.R", 0.0, 0.0, 0.0)
	_rot(gsk, "Hips", 0.0, 0.0, 0.0)
	_rot(gsk, "Chest", 0.0, 0.0, 0.0)
	_rot(gsk, "Spine", 0.0, 0.0, 0.0)

func _pose_walk(gsk: Skeleton3D, ph: float) -> void:
	# a walk cycle written straight onto his guard's own skeleton
	_reset_rig(gsk)
	var sw := sin(ph)
	_rot(gsk, "Hips", 0.02, 0.10 * sw, 0.0)
	_rot(gsk, "Spine", 0.02, -0.05 * sw, 0.0)
	_rot(gsk, "Chest", 0.0, -0.09 * sw, 0.0)
	_rot(gsk, "UpperLeg.L", 0.55 * sw, 0.0, 0.0)
	_rot(gsk, "UpperLeg.R", -0.55 * sw, 0.0, 0.0)
	_rot(gsk, "LowerLeg.L", -maxf(0.0, 0.85 * sin(ph + 1.4)), 0.0, 0.0)
	_rot(gsk, "LowerLeg.R", -maxf(0.0, 0.85 * sin(ph + 1.4 + PI)), 0.0, 0.0)
	_rot(gsk, "Foot.L", 0.20 * sw, 0.0, 0.0)
	_rot(gsk, "Foot.R", -0.20 * sw, 0.0, 0.0)
	_rot(gsk, "UpperArm.L", -0.40 * sw, 0.0, 0.0)
	_rot(gsk, "UpperArm.R", 0.40 * sw, 0.0, 0.0)
	_rot(gsk, "LowerArm.L", -0.25 - 0.15 * maxf(0.0, -sw), 0.0, 0.0)
	_rot(gsk, "LowerArm.R", -0.25 - 0.15 * maxf(0.0, sw), 0.0, 0.0)



func _do_castfull() -> void:
	# one long-cloth cast model head to feet, so the hem can actually be judged: the vendor
	# and the priest side by side, front and profile, on the plaza ground
	for k in 20:
		await get_tree().process_frame
	if world.player != null:
		world.player.visible = false
	if world.hud != null:
		world.hud.visible = false
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	for n in world.find_children("*", "Node3D", true, false):
		var f: String = n.name
		if f.begins_with("Cast_") or f.begins_with("RigCast_") or f.begins_with("RigNpc_"):
			n.visible = false
	var spot := Vector3(0.0, world._ground_y(0.0, 10.0), 10.0)
	var specs := [
		["res://assets/cast/vendor_lod-c3feeb4b.glb", -0.9, Color(1.06, 0.99, 0.94), Color(1.0, 0.86, 0.70)],
		["res://assets/cast/priest_lod-9da5eb83.glb", 0.9, Color(1.18, 1.10, 1.02), Color(1.0, 0.92, 0.72)],
	]
	for sp in specs:
		var holder := Node3D.new()
		holder.set_script(load("res://scripts/rig_walk.gd"))
		world.add_child(holder)
		var model: Node3D = load(String(sp[0])).instantiate()
		holder.add_child(model)
		holder.position = spot + Vector3(float(sp[1]), 0.0, 0.0)
		holder.hem_lift = 0.62
		holder.skin_tint = sp[2]
		holder.kilt_tint = sp[3]
		var box: AABB = world._cast_aabb(model)
		model.position = Vector3(0, -box.position.y, 0)
	var cam := Camera3D.new()
	cam.fov = 30.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	for k in 50:
		await get_tree().process_frame
	var aim: Vector3 = spot + Vector3(0.0, 0.86, 0.0)
	cam.global_position = spot + Vector3(0.0, 1.0, 5.6)
	cam.look_at(aim, Vector3.UP)
	for k in 10:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/cast_full_front.png")
	cam.global_position = spot + Vector3(5.6, 1.0, 0.0)
	cam.look_at(aim, Vector3.UP)
	for k in 10:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/cast_full_side.png")
	print("CASTFULL done")
	get_tree().quit()


func _do_census() -> void:
	# what the visible draw calls are actually made of, so a cut is aimed at the real cost
	for k in 12:
		await get_tree().process_frame
	var lvl: Node3D = world.level
	var counts := {}
	var per_mat := {}
	var by_owner := {}
	var total := 0
	var groups := {}
	for n in lvl.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		total += 1
		var reason := "single"
		var c: Node = mi
		var skip := false
		while c != null and c != lvl:
			if c.get_script() != null:
				skip = true
			c = c.get_parent()
		var mat: Material = mi.material_override
		if mat == null and mi.mesh.get_surface_count() > 0:
			mat = mi.mesh.surface_get_material(0)
		if skip:
			reason = "scripted"
		elif mi.mesh.get_surface_count() > 1:
			reason = "multisurface"
		elif mat == null:
			reason = "nomaterial"
		elif not (mat is StandardMaterial3D):
			reason = "nonstandard"
		else:
			var key: int = mat.get_instance_id()
			groups[key] = int(groups.get(key, 0)) + 1
			var nm: String = String(mat.resource_name)
			per_mat[nm] = int(per_mat.get(nm, 0)) + 1
			reason = "grouped"
		counts[reason] = int(counts.get(reason, 0)) + 1
		if reason == "scripted":
			var top: Node = mi
			var onm := ""
			while top != null and top != lvl:
				if top.get_script() != null:
					onm = String(top.name) + ":" + String(top.get_script().resource_path).get_file()
				top = top.get_parent()
			by_owner[onm] = int(by_owner.get(onm, 0)) + 1
	print("CENSUS total=", total, " ", counts)
	var uniq := 0
	var multi := 0
	for key in groups:
		if int(groups[key]) < 2:
			uniq += 1
		else:
			multi += 1
	print("CENSUS material_groups=", groups.size(), " singletons=", uniq, " mergeable=", multi)
	var names := []
	for nm in per_mat:
		names.append([int(per_mat[nm]), nm])
	names.sort_custom(func(a, b): return a[0] > b[0])
	for i in mini(12, names.size()):
		print("CENSUS mat ", names[i][1], " nodes=", names[i][0])
	for k in by_owner:
		print("CENSUS owner ", k, " nodes=", by_owner[k])
	get_tree().quit()


func _vis_in_frustum(cam: Camera3D, mi: MeshInstance3D) -> bool:
	# a mesh counts as drawn if any corner of its world AABB lands inside the camera frustum
	var box: AABB = mi.global_transform * mi.get_aabb()
	if cam.is_position_in_frustum(box.get_center()):
		return true
	for i in 8:
		if cam.is_position_in_frustum(box.get_endpoint(i)):
			return true
	return false


func _owner_name(mi: Node) -> String:
	# the nearest named ancestor that is not a plain container, so a batch is reported
	# under the thing it was built from
	var n: Node = mi.get_parent()
	var fallback := String(mi.name)
	while n != null and n != world and n != world.level:
		if String(n.name).begins_with("Batch") or String(n.name).begins_with("Merged"):
			return String(n.name)
		if n.get_script() != null:
			return String(n.name) + ":" + String(n.get_script().resource_path).get_file()
		fallback = String(n.name)
		n = n.get_parent()
	return fallback


func _do_split() -> void:
	# the west view is the worst one, so measure what actually costs draw calls there:
	# colour pass against shadow pass, and the geometry the frustum really holds
	var p = world.player
	p.scripted = true
	var ql: int = int(OS.get_environment("QUALITY")) if OS.get_environment("QUALITY") != "" else 0
	load("res://scripts/quality.gd").apply(world, ql)
	print("SPLIT quality=", ql)
	for k in 12:
		await get_tree().process_frame
	var sun: DirectionalLight3D = world.get("sun")
	var i := 0
	for yaw in [0.0, PI * 0.5, PI, PI * 1.5]:
		i += 1
		p.global_position = Vector3(0.4, world._ground_y(0.4, 10.4), 10.4)
		p.cam_yaw = yaw
		p.snap_camera()
		for k in 14:
			await get_tree().process_frame
		p.snap_camera()
		await RenderingServer.frame_post_draw
		var base: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		var shadow_was: bool = sun.shadow_enabled
		var dist_was: float = sun.directional_shadow_max_distance
		sun.shadow_enabled = true
		sun.directional_shadow_max_distance = 24.0
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var with_shadow: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		sun.shadow_enabled = shadow_was
		sun.directional_shadow_max_distance = dist_was
		for k in 6:
			await get_tree().process_frame
		var cam: Camera3D = world.get_viewport().get_camera_3d()
		var meshes := 0
		var surfs := 0
		var casters := 0
		var caster_surfs := 0
		var by_owner := {}
		var by_mat := {}
		for n in world.find_children("*", "MeshInstance3D", true, false):
			var mi: MeshInstance3D = n
			if mi.mesh == null or not mi.is_visible_in_tree():
				continue
			if not _vis_in_frustum(cam, mi):
				continue
			meshes += 1
			var sc: int = mi.mesh.get_surface_count()
			surfs += sc
			if mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				casters += 1
				caster_surfs += sc
			var onm := _owner_name(mi)
			by_owner[onm] = int(by_owner.get(onm, 0)) + sc
			var mn := ""
			if mi.material_override != null:
				mn = String(mi.material_override.resource_name)
			elif sc > 0 and mi.mesh.surface_get_material(0) != null:
				mn = String(mi.mesh.surface_get_material(0).resource_name)
			by_mat[mn] = int(by_mat.get(mn, 0)) + sc
		print("SPLIT view=", i, " colour=", base, " with_shadow=", with_shadow, " shadow_cost=", with_shadow - base, " meshes=", meshes, " surfaces=", surfs, " casters=", casters, " caster_surfaces=", caster_surfs)
		if i == 4:
			var arr := []
			for k2 in by_owner:
				arr.append([int(by_owner[k2]), String(k2)])
			arr.sort_custom(func(a, b): return a[0] > b[0])
			for j in mini(18, arr.size()):
				print("SPLIT owner ", arr[j][1], " surfaces=", arr[j][0])
			var am := []
			for k2 in by_mat:
				am.append([int(by_mat[k2]), String(k2)])
			am.sort_custom(func(a, b): return a[0] > b[0])
			for j in mini(18, am.size()):
				print("SPLIT mat ", am[j][1], " surfaces=", am[j][0])
	print("SPLIT done")
	get_tree().quit()


func _do_attrib() -> void:
	# per-container cost of the west view: hide one group at a time and read the delta,
	# so the number that comes back is measured, not inferred from surfaces
	var p = world.player
	p.scripted = true
	var ql: int = int(OS.get_environment("QUALITY")) if OS.get_environment("QUALITY") != "" else 0
	load("res://scripts/quality.gd").apply(world, ql)
	print("ATTRIB quality=", ql)
	for k in 12:
		await get_tree().process_frame
	p.global_position = Vector3(0.4, world._ground_y(0.4, 10.4), 10.4)
	p.cam_yaw = PI * 1.5
	p.snap_camera()
	for k in 14:
		await get_tree().process_frame
	p.snap_camera()
	# what kinds of things draw at all, beyond the plain meshes counted before
	var kinds := {}
	for n in world.find_children("*", "", true, false):
		var cn := n.get_class()
		if cn in ["MeshInstance3D", "MultiMeshInstance3D", "Sprite3D", "GPUParticles3D", "CPUParticles3D", "Label3D", "CSGShape3D"]:
			if n.is_visible_in_tree():
				kinds[cn] = int(kinds.get(cn, 0)) + 1
	print("ATTRIB visible_nodes ", kinds)
	await RenderingServer.frame_post_draw
	var base: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	print("ATTRIB baseline=", base)
	var groups := []
	for n in world.level.get_children():
		var mcount := 0
		for m in n.find_children("*", "MeshInstance3D", true, false):
			if m.mesh != null and m.is_visible_in_tree():
				mcount += 1
		var scount := 0
		for m in n.find_children("*", "Sprite3D", true, false):
			scount += 1
		groups.append([mcount + scount, n, mcount, scount])
	groups.sort_custom(func(a, b): return a[0] > b[0])
	var shown := 0
	for g in groups:
		if shown >= 16:
			break
		if g[0] == 0:
			continue
		var node: Node = g[1]
		var was: bool = node.visible
		node.visible = false
		for k in 6:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var now: int = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
		node.visible = was
		for k in 3:
			await get_tree().process_frame
		print("ATTRIB group ", node.name, " class=", node.get_class(), " meshes=", g[2], " sprites=", g[3], " cost=", base - now)
		shown += 1
	print("ATTRIB done")
	get_tree().quit()


func _measure(secs_frames: int = 6) -> int:
	for k in secs_frames:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	return RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)


func _do_buckets() -> void:
	# coarse buckets of the west view, each measured by hiding the whole bucket at once
	var p = world.player
	p.scripted = true
	var ql: int = int(OS.get_environment("QUALITY")) if OS.get_environment("QUALITY") != "" else 0
	load("res://scripts/quality.gd").apply(world, ql)
	print("BUCKETS quality=", ql)
	for k in 12:
		await get_tree().process_frame
	p.global_position = Vector3(0.4, world._ground_y(0.4, 10.4), 10.4)
	p.cam_yaw = PI * 1.5
	p.snap_camera()
	for k in 14:
		await get_tree().process_frame
	p.snap_camera()
	var base: int = await _measure()
	print("BUCKETS baseline=", base)
	for n in world.level.get_children():
		var m := 0
		for mm in n.find_children("*", "MeshInstance3D", true, false):
			if mm.mesh != null:
				m += 1
		print("BUCKETS child ", n.name, " meshes=", m, " script=", String(n.get_script().resource_path).get_file() if n.get_script() != null else "-")
	# bucket definitions
	var buckets := {}
	buckets["ships"] = []
	buckets["crowd_sprites"] = []
	buckets["batches"] = []
	for n in world.find_children("*", "Sprite3D", true, false):
		buckets["crowd_sprites"].append(n)
	for n in world.find_children("Ship*", "Node3D", true, false):
		buckets["ships"].append(n)
	for n in world.find_children("Batch*", "MeshInstance3D", true, false):
		buckets["batches"].append(n)
	for nm in ["ships", "crowd_sprites", "batches"]:
		var list: Array = buckets[nm]
		var was := []
		for n in list:
			was.append([n, n.visible])
			n.visible = false
		var now: int = await _measure()
		for pair in was:
			pair[0].visible = pair[1]
		await _measure(3)
		print("BUCKETS ", nm, " nodes=", list.size(), " cost=", base - now)
	# far distance: how much of the west view is beyond 40 m
	var cam: Camera3D = world.get_viewport().get_camera_3d()
	var far := []
	for n in world.find_children("*", "MeshInstance3D", true, false):
		if n.mesh == null or not n.is_visible_in_tree():
			continue
		if cam.global_position.distance_to(n.global_position) > 45.0:
			far.append(n)
	for n in far:
		n.visible = false
	var now2: int = await _measure()
	for n in far:
		n.visible = true
	print("BUCKETS beyond45 meshes=", far.size(), " cost=", base - now2)
	print("BUCKETS done")
	get_tree().quit()


func _do_shipinfo() -> void:
	# why a three-ship group still costs 27 draw calls a ship, and what the far field is made of
	for k in 12:
		await get_tree().process_frame
	for nm in ["Ship0", "Ship1", "Ship2"]:
		var sh: Node3D = world.level.get_node_or_null(nm)
		if sh == null:
			print("SHIPINFO missing ", nm)
			continue
		var ms: Array = sh.find_children("*", "MeshInstance3D", true, false)
		print("SHIPINFO ", nm, " meshes=", ms.size())
		for m in ms:
			var mi: MeshInstance3D = m
			if mi.mesh == null:
				continue
			var line := "SHIPINFO   " + String(mi.name) + " surfaces=" + str(mi.mesh.get_surface_count())
			for si in mi.mesh.get_surface_count():
				var mat: Material = mi.get_active_material(si)
				if mat == null:
					mat = mi.mesh.surface_get_material(si)
				if mat == null:
					line += " | null"
				elif mat is StandardMaterial3D:
					var sm := mat as StandardMaterial3D
					line += " | std name='" + String(sm.resource_name) + "' col=" + str(sm.albedo_color) + " tex=" + (sm.albedo_texture.resource_path.get_file() if sm.albedo_texture != null else "-") + " transp=" + str(sm.transparency) + " vcol=" + str(sm.vertex_color_use_as_albedo)
				else:
					line += " | " + mat.get_class()
			print(line)
	# what the far field beyond 45 m is
	var cam: Camera3D = world.get_viewport().get_camera_3d()
	var by_parent := {}
	var by_mat := {}
	for n in world.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		if cam.global_position.distance_to(mi.global_position) <= 45.0:
			continue
		var pn := String(mi.get_parent().name)
		by_parent[pn] = int(by_parent.get(pn, 0)) + 1
		var mat: Material = mi.get_active_material(0)
		var mn := "null"
		if mat != null:
			mn = String(mat.resource_name) if String(mat.resource_name) != "" else mat.get_class()
		by_mat[mn] = int(by_mat.get(mn, 0)) + 1
	var arr := []
	for k2 in by_parent:
		arr.append([int(by_parent[k2]), String(k2)])
	arr.sort_custom(func(a, b): return a[0] > b[0])
	for j in mini(20, arr.size()):
		print("FARINFO parent ", arr[j][1], " meshes=", arr[j][0])
	var am := []
	for k2 in by_mat:
		am.append([int(by_mat[k2]), String(k2)])
	am.sort_custom(func(a, b): return a[0] > b[0])
	for j in mini(20, am.size()):
		print("FARINFO mat ", am[j][1], " meshes=", am[j][0])
	print("SHIPINFO done")
	get_tree().quit()


func _do_farwhat() -> void:
	# the far field still costs one draw per mesh; this says what those meshes are and why
	# the batch pass left them alone
	for k in 12:
		await get_tree().process_frame
	var cam: Camera3D = world.get_viewport().get_camera_3d()
	var shown := 0
	var groups := {}
	for n in world.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		if cam.global_position.distance_to(mi.global_position) <= 45.0:
			continue
		var key := String(mi.material_override.get_class()) if mi.material_override != null else "override-null"
		if mi.material_override is StandardMaterial3D:
			var sm := mi.material_override as StandardMaterial3D
			key = "col=" + str(sm.albedo_color) + " tex=" + (sm.albedo_texture.resource_path.get_file() if sm.albedo_texture != null else "-") + " surf=" + str(mi.mesh.get_surface_count()) + " transp=" + str(sm.transparency)
		groups[key] = int(groups.get(key, 0)) + 1
		if shown < 8:
			shown += 1
			print("FARWHAT ", mi.name, " parent=", mi.get_parent().name, " parentscript=", (String(mi.get_parent().get_script().resource_path).get_file() if mi.get_parent().get_script() != null else "-"), " surfaces=", mi.mesh.get_surface_count(), " ", key)
	var arr := []
	for k2 in groups:
		arr.append([int(groups[k2]), String(k2)])
	arr.sort_custom(func(a, b): return a[0] > b[0])
	for j in mini(15, arr.size()):
		print("FARWHAT group n=", arr[j][0], " ", arr[j][1])
	print("FARWHAT done")
	get_tree().quit()


func _do_ships() -> void:
	# the three supply ships after their per-material merge, shot from the quay
	var p = world.player
	p.scripted = true
	load("res://scripts/quality.gd").apply(world, 0)
	for k in 20:
		await get_tree().process_frame
	var cam := Camera3D.new()
	cam.fov = 52.0
	cam.near = 0.05
	cam.far = 400.0
	world.add_child(cam)
	cam.current = true
	cam.global_position = Vector3(178.0, 5.2, 22.0)
	cam.look_at(Vector3(200.0, 1.6, 11.5), Vector3.UP)
	for k in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/ships_after.png")
	print("SHIPS draw_calls=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	# second angle: the fort and the reeds, the rest of what chapter 4 builds
	cam.global_position = Vector3(180.0, 6.0, 6.0)
	cam.look_at(Vector3(170.0, 2.0, -20.0), Vector3.UP)
	for k in 10:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/ch4_fort.png")
	print("SHIPS fort_draw_calls=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	print("SHIPS done")
	get_tree().quit()


func _do_walkcheck() -> void:
	# four frames of the walk cycle, close, to see whether the legs and arms are actually moving
	var p = world.player
	p.scripted = true
	load("res://scripts/quality.gd").apply(world, 0)
	p.cam_yaw = PI * 0.5
	p.cam_pitch = -0.05
	p.global_position = Vector3(0.4, world._ground_y(0.4, 8.0), 8.0)
	for k in 20:
		await get_tree().process_frame
	p.s_dir = Vector2(0, 1)
	for i in 4:
		for k in 7:
			await get_tree().process_frame
		p.snap_camera()
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/wk%d.png" % (i + 1))
		print("WK ", i + 1, " pos=", p.global_position, " anim=", p._cur_anim, " speed_scale=", p.anim.speed_scale if p.anim != null else -1)
	# one close frame of the head while he walks, to see the look on it
	var cam := Camera3D.new()
	cam.fov = 34.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	for k in 6:
		await get_tree().process_frame
	# he walks toward -X here, so put the camera in front of him and look back at his face
	cam.global_position = p.global_position + Vector3(-1.5, 1.52, 0.25)
	cam.look_at(p.global_position + Vector3(0, 1.52, 0), Vector3.UP)
	for k in 4:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/wk_head.png")
	print("WK head euler=", p._skel.get_bone_pose_rotation(p._head_idx).get_euler() if p._head_idx >= 0 else "none")
	p.s_dir = Vector2.ZERO
	print("WK done")
	get_tree().quit()


func _do_market() -> void:
	# the town side of the plaza, from the way and from inside the market row
	var p = world.player
	p.scripted = true
	load("res://scripts/quality.gd").apply(world, 0)
	for k in 16:
		await get_tree().process_frame
	var cam := Camera3D.new()
	cam.fov = 58.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var shots := [
		["market_way", Vector3(4.0, 7.5, 7.0), Vector3(-13.0, 1.2, -1.0)],
		["market_in", Vector3(-11.0, 1.75, 14.0), Vector3(-12.0, 1.1, -8.0)],
		["alley", Vector3(-15.6, 1.68, 9.0), Vector3(-15.6, 1.35, -12.0)],
		["plaza_wide", Vector3(13.0, 8.5, 15.0), Vector3(-17.0, 2.2, -1.0)],
		["alley_out", Vector3(-13.2, 1.68, 1.2), Vector3(-4.0, 1.4, 1.0)],
	]
	for sh in shots:
		cam.global_position = sh[1]
		cam.look_at(sh[2], Vector3.UP)
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % sh[0])
		print("MARKET shot ", sh[0], " draw_calls=", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	print("MARKET done")
	get_tree().quit()


# the district clip: one camera at eye height, walking out of the alley, through the mouth of
# the market and across to the way, ending with the gate ahead. the path is the shot, so it is
# chosen on clear ground: down the middle of the house lane, through the crossing at z = 2.2
# where the two stall rows part, and out onto the paving south of the fallen column.
const ALLEY_PTS := [
	Vector3(-15.55, 1.70, 9.2),
	Vector3(-15.55, 1.70, 3.2),
	Vector3(-14.80, 1.70, 2.2),
	Vector3(-11.00, 1.70, 2.2),
	Vector3(-7.20, 1.70, 2.0),
	Vector3(-5.10, 1.70, 0.6),
	Vector3(-4.70, 1.70, -3.4),
	Vector3(-3.20, 1.70, -4.6),
]

var _alley_curve: Curve3D
var _alley_len := 0.0
var _alley_secs := 12.0
var _alley_cam: Camera3D

func _alleyfilm(delta: float) -> void:
	if _alley_curve == null:
		_alley_curve = Curve3D.new()
		for pt in ALLEY_PTS:
			_alley_curve.add_point(pt)
		# catmull-rom handles: a walked shot cannot have a hard corner where the waypoints meet
		for i in ALLEY_PTS.size():
			var prev: Vector3 = ALLEY_PTS[maxi(i - 1, 0)]
			var nxt: Vector3 = ALLEY_PTS[mini(i + 1, ALLEY_PTS.size() - 1)]
			var h: Vector3 = (nxt - prev) / 6.0
			_alley_curve.set_point_in(i, -h)
			_alley_curve.set_point_out(i, h)
		_alley_len = _alley_curve.get_baked_length()
		if OS.get_environment("FILM_SECS") != "":
			_alley_secs = float(OS.get_environment("FILM_SECS"))
		if OS.get_environment("PATHCHECK") != "":
			var minc := 99.0
			var minw := 99.0
			for k in 240:
				var q: Vector3 = _alley_curve.sample_baked(_alley_len * float(k) / 239.0)
				var dx: float = maxf(absf(q.x) - 3.35, 0.0)
				var dz: float = maxf(absf(q.z) - 3.15, 0.0)
				minc = minf(minc, sqrt(dx * dx + dz * dz))
				minw = minf(minw, q.x + 15.9)
			print("PATHCHECK tower_clear=", snappedf(minc, 0.01), " house_wall_clear=", snappedf(minw, 0.01), " len=", snappedf(_alley_len, 0.01), " secs=", _alley_secs, " speed=", snappedf(_alley_len / _alley_secs, 0.01))
			get_tree().quit()
			return
		var p = world.player
		p.scripted = true
		p.s_dir = Vector2.ZERO
		p.s_sprint = false
		p.s_jump = false
		p.visible = false
		if world.hud != null:
			world.hud.cinematic = true
			world.hud.fade = 1.0
		_alley_cam = Camera3D.new()
		_alley_cam.fov = 62.0
		_alley_cam.near = 0.06
		_alley_cam.far = 400.0
		world.add_child(_alley_cam)
		_alley_cam.current = true
	t += delta
	var p2 = world.player
	p2.scripted = true
	p2.s_dir = Vector2.ZERO
	var d: float = clampf(t / _alley_secs, 0.0, 1.0)
	var dist: float = d * _alley_len
	var pos: Vector3 = _alley_curve.sample_baked(dist)
	# a walk has weight: the head drops a little on each step
	pos.y += sin(dist * 5.0) * 0.016
	var ahead: float = minf(dist + 4.0, _alley_len)
	var tgt: Vector3 = _alley_curve.sample_baked(ahead)
	# the last stretch lifts the gaze to the gate instead of staring at the paving
	var k: float = clampf((dist - (_alley_len - 6.0)) / 6.0, 0.0, 1.0)
	tgt = tgt.lerp(Vector3(0.0, 3.6, -22.0), k * 0.8)
	_alley_cam.global_position = pos
	_alley_cam.look_at(tgt, Vector3.UP)
	_alley_cam.current = true
	if world.hud != null:
		world.hud.fade = 1.0 - clampf(minf(t / 0.7, (_alley_secs - t) / 0.5), 0.0, 1.0)
	if t >= _alley_secs:
		get_tree().quit()


func _do_awningcheck() -> void:
	# straight up at the underside of a market awning, and from an angle, to see whether the
	# cloth still reads as a dark board from below
	var p = world.player
	p.scripted = true
	load("res://scripts/quality.gd").apply(world, 0)
	for k in 16:
		await get_tree().process_frame
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var shots := [
		["aw_up", Vector3(-7.6, 1.25, 4.8), Vector3(-7.6, 2.40, 4.85)],
		["aw_side", Vector3(-9.2, 1.30, 2.2), Vector3(-7.2, 2.24, 4.4)],
		["aw_row", Vector3(-11.2, 1.55, 1.2), Vector3(-7.0, 2.10, 4.0)],
	]
	for sh in shots:
		cam.global_position = sh[1]
		cam.look_at(sh[2], Vector3.UP)
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % sh[0])
	get_tree().quit()


# the hero clip: the real player, the real follow camera, HUD on. open plaza ground east of the
# tower and the fallen column, so there is room to walk, stop and turn without clipping a wall
var _play_secs := 10.8

func _playfilm(delta: float) -> void:
	if _cut < 0:
		_cut = 0
		var p = world.player
		p.scripted = true
		p.global_position = Vector3(5.4, 0.30, 16.6)
		p.cam_yaw = 0.0
		p.cam_pitch = -0.12
		p.snap_camera()
		if world.hud != null:
			world.hud.fade = 1.0
	t += delta
	var p2 = world.player
	p2.scripted = true
	p2.s_sprint = false
	p2.s_jump = false
	if t < 0.5:
		p2.s_dir = Vector2.ZERO
	elif t < 4.4:
		p2.s_dir = Vector2(0, 1)
	elif t < 6.7:
		# stop, then the camera comes round the way a player swings it: he stands while it turns
		p2.s_dir = Vector2.ZERO
		p2.cam_yaw = lerpf(0.0, -PI * 0.5, clampf((t - 5.5) / 1.2, 0.0, 1.0))
	elif t < 9.7:
		p2.s_dir = Vector2(0, 1)
	else:
		p2.s_dir = Vector2.ZERO
	if world.hud != null:
		world.hud.fade = 1.0 - clampf(minf(t / 0.6, (_play_secs - t) / 0.5), 0.0, 1.0)
	if t >= _play_secs:
		get_tree().quit()


func _do_probe_near() -> void:
	# what actually stands in the patch of plaza the hero clip uses
	for k in 12:
		await get_tree().process_frame
	var hits: Array = []
	_collect_near(world.level, Rect2(2.0, 10.0, 16.0, 12.0), hits)
	hits.sort_custom(func(a, b): return float(a[1]) > float(b[1]))
	for h in hits.slice(0, 26):
		print("NEAR ", h[0], " size=", h[1], " at=", h[2])
	get_tree().quit()

func _collect_near(n: Node, r: Rect2, out: Array) -> void:
	for c in n.get_children():
		if c is MeshInstance3D and (c as MeshInstance3D).mesh != null and c.visible:
			var mi := c as MeshInstance3D
			var ab: AABB = mi.global_transform * mi.get_aabb()
			var cx: float = ab.position.x + ab.size.x * 0.5
			var cz: float = ab.position.z + ab.size.z * 0.5
			if r.has_point(Vector2(cx, cz)):
				out.append([mi.name, snappedf(ab.size.length(), 0.01), str(ab.position.snapped(Vector3(0.1, 0.1, 0.1))) + " s=" + str(ab.size.snapped(Vector3(0.1, 0.1, 0.1)))])
		if c is Node3D:
			_collect_near(c, r, out)


func _do_probe_map() -> void:
	for k in 12:
		await get_tree().process_frame
	var boxes: Array = []
	_collect_boxes(world.level, boxes)
	print("BOXES ", boxes.size())
	var lines: Array = []
	var z := 20.0
	while z >= -12.0:
		var line := ""
		var x := -18.0
		while x <= 18.0:
			var blocked := false
			for b in boxes:
				var ab: AABB = b
				if x >= ab.position.x - 0.35 and x <= ab.position.x + ab.size.x + 0.35 and z >= ab.position.z - 0.35 and z <= ab.position.z + ab.size.z + 0.35:
					blocked = true
					break
			line += "#" if blocked else "."
			x += 1.0
		lines.append("%6.0f %s" % [z, line])
		z -= 1.0
	for l in lines:
		print("MAP ", l)
	print("MAP     " + "".join(range(37).map(func(i): return str(int((i - 18) % 10)))))
	get_tree().quit()

func _collect_boxes(n: Node, out: Array) -> void:
	for c in n.get_children():
		if c is MeshInstance3D and (c as MeshInstance3D).mesh != null and c.visible:
			var mi := c as MeshInstance3D
			var ab: AABB = mi.global_transform * mi.get_aabb()
			if ab.size.y > 0.25 and ab.position.y < 2.6 and ab.size.x < 30.0 and ab.size.z < 30.0:
				out.append(ab)
		if c is Node3D:
			_collect_boxes(c, out)


func _do_heroshots() -> void:
	# candidate framings for the hero clip: same follow camera, player standing still
	for k in 16:
		await get_tree().process_frame
	if world.player != null and world.player.cam != null:
		world.player.cam.current = true
	var spots := [
		["A", Vector3(5.4, 0.30, 16.6), 0.0],
		["B", Vector3(12.5, 0.30, 5.5), 0.0],
		["C", Vector3(12.5, 0.30, 5.5), -PI * 0.5],
		["D", Vector3(5.4, 0.30, 9.6), -PI * 0.5],
		["E", Vector3(12.5, 0.30, 5.5), PI * 0.5],
		["F", Vector3(12.5, 0.30, 0.0), -PI * 0.5],
	]
	for sp in spots:
		var p = world.player
		p.scripted = true
		p.global_position = sp[1]
		p.cam_yaw = sp[2]
		p.cam_pitch = -0.12
		p.snap_camera()
		if world.hud != null:
			world.hud.fade = 0.0
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		img.save_png("/downloads/shots/hs_%s.png" % sp[0])
		print("SHOT ", sp[0], " at ", sp[1], " yaw=", sp[2], " cam=", world.player.cam.global_position, " cur=", world.player.cam.current)
	get_tree().quit()


# the playable part of chapter 2: the stealth approach to the supply tent. The catch is off for
# the recording (chapter2's own vision test never runs when the chapter has not started), so a
# fail screen cannot swallow the shot; the patrols walk and their cones are on.
var _c2_secs := 7.4
var _c2_cut := -1

func _ch2film(delta: float) -> void:
	var ch2 = world.get_node_or_null("Chapter2")
	if _c2_cut < 0:
		if ch2 == null:
			return
		_c2_cut = 0
		ch2._set_guard_live(true)
		var p = world.player
		p.scripted = true
		p.global_position = Vector3(7.5, world._ground_y(7.5, 8.5), 8.5)
		p.cam_yaw = -PI * 0.5
		p.cam_pitch = -0.10
		p.snap_camera()
		if world.hud != null:
			world.hud.cinematic = false
			world.hud.objective = "تدريب التخفي: اقترب من خيمة التموين وخُذ تصريح العبور دون أن يراك حارس"
			world.hud.root.queue_redraw()
	t += delta
	var p2 = world.player
	p2.scripted = true
	p2.s_sprint = false
	p2.s_jump = false
	if t < 0.5:
		p2.s_dir = Vector2.ZERO
	elif t < 3.4:
		p2.s_dir = Vector2(0, 1)
	else:
		# he stops well short of the tents and the camera swings onto the supply tent at a
		# three-quarter angle, so the ridge and the slope stay in frame
		p2.s_dir = Vector2.ZERO
		p2.cam_yaw = lerpf(-PI * 0.5, -1.02, clampf((t - 3.8) / 1.6, 0.0, 1.0))
	if world.hud != null:
		world.hud.fade = 1.0 - clampf(minf(t / 0.5, (_c2_secs - t) / 0.5), 0.0, 1.0)
		world.hud.root.queue_redraw()
	if t >= _c2_secs:
		get_tree().quit()


func _do_ch2tent() -> void:
	# do the camp tents read as cloth
	for k in 16:
		await get_tree().process_frame
	var cam := Camera3D.new()
	cam.fov = 52.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var shots := [
		["tent_a", Vector3(10.0, 1.60, 21.5), Vector3(10.0, 1.20, 15.5)],
		["tent_e", Vector3(12.8, 1.70, 20.0), Vector3(10.0, 1.20, 15.5)],
		["tent_b", Vector3(18.0, 1.60, 18.5), Vector3(18.0, 1.20, 13.0)],
		["tent_c", Vector3(15.8, 1.60, 10.0), Vector3(15.8, 1.20, 5.2)],
		["tent_d", Vector3(6.0, 5.0, 20.0), Vector3(14.0, 1.00, 11.0)],
	]
	for sh in shots:
		cam.global_position = sh[1]
		cam.look_at(sh[2], Vector3.UP)
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % sh[0])
		print("TENT ", sh[0])
	get_tree().quit()


func _do_tentpair() -> void:
	# the two exact player-camera positions used to judge the tent read, tagged before or after
	var tag := OS.get_environment("PAIRTAG")
	if tag == "":
		tag = "x"
	for k in 16:
		await get_tree().process_frame
	var p = world.player
	p.scripted = true
	if world.hud != null:
		world.hud.cinematic = false
		world.hud.objective = "تدريب التخفي: اقترب من خيمة التموين وخُذ تصريح العبور دون أن يراك حارس"
		world.hud.fade = 0.0
		world.hud.root.queue_redraw()
	var shots := [
		["a", Vector3(10.05, 0.0, 8.5), -PI * 0.5],
		["b", Vector3(12.40, 0.0, 8.5), -1.02],
	]
	for sh in shots:
		p.global_position = Vector3(sh[1].x, world._ground_y(sh[1].x, sh[1].z), sh[1].z)
		p.velocity = Vector3.ZERO
		p.cam_yaw = sh[2]
		p.cam_pitch = -0.10
		p.snap_camera()
		for k in 10:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/pair_%s_%s.png" % [tag, sh[0]])
		print("PAIR ", tag, " ", sh[0], " cam=", p.cam.global_position)
	get_tree().quit()


# --- chapter 2, the beats after the review: permit, walk back, handover -------------------
# Frames are counted, not timed: --write-movie --fixed-fps 24 makes one rendered frame 1/24 s.

var BEAT_FPS := 18.0
var _bframes := 0

func _frame() -> void:
	_bframes += 1
	if OS.get_environment("BEATCAP") != "" and _bframes >= int(OS.get_environment("BEATCAP")):
		print("BEATS cap reached at frame ", _bframes)
		get_tree().quit()
	await get_tree().process_frame

func _secs(sec: float) -> void:
	var p = world.player
	p.s_dir = Vector2.ZERO
	for i in int(round(sec * BEAT_FPS)):
		await _frame()

func _steer_to(target: Vector3, stop: float, max_sec: float) -> bool:
	var p = world.player
	for i in int(round(max_sec * BEAT_FPS)):
		var pp: Vector3 = p.global_position
		var dx := target.x - pp.x
		var dz := target.z - pp.z
		if Vector2(dx, dz).length() < stop:
			p.s_dir = Vector2.ZERO
			return true
		p.cam_yaw = atan2(-dx, -dz)
		p.s_dir = Vector2(0, 1)
		await _frame()
	p.s_dir = Vector2.ZERO
	return false

func _look(target: Vector3, pitch: float) -> void:
	var p = world.player
	var pp: Vector3 = p.global_position
	p.cam_yaw = atan2(-(target.x - pp.x), -(target.z - pp.z))
	p.cam_pitch = pitch
	await _frame()

func _do_ch2beats() -> void:
	if OS.get_environment("BEATFPS") != "":
		BEAT_FPS = float(OS.get_environment("BEATFPS"))
	var part := OS.get_environment("BEATPART")
	if part == "":
		part = "1"
	var ch2 = world.get_node_or_null("Chapter2")
	var ch3 = world.get_node_or_null("Chapter3")
	if ch2 == null:
		get_tree().quit()
		return
	for k in 24:
		await get_tree().process_frame
	var p = world.player
	var h = world.hud
	ch2.hud = h
	ch2.player = p
	ch2.started = true
	ch2.busy = false
	ch2.caught = 0
	ch2.voice = AudioStreamPlayer.new()
	ch2.add_child(ch2.voice)
	ch2.sfx = AudioStreamPlayer.new()
	ch2.add_child(ch2.sfx)
	ch2._set_guard_live(true)
	if OS.get_environment("BEATFREEZE") != "":
		# hold the patrols still for the take: a guard walking through the camera ruins the frame
		for g in ch2.guards:
			(g["actor"] as Node3D).speed = 0.0
	load("res://scripts/quality.gd").apply(world, int(OS.get_environment("QUALITY")) if OS.get_environment("QUALITY") != "" else 2)
	if OS.get_environment("NOMSAA") != "":
		world.get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	h.cinematic = false
	h.root.queue_redraw()
	p.scripted = true
	p.velocity = Vector3.ZERO
	p.cam_pitch = -0.08
	if part == "2":
		# the state the pickup leaves behind: permit in hand, lid open, scroll gone, exit marked
		ch2.permit = true
		ch2.finished = false
		if ch2.chest_lid != null:
			ch2.chest_lid.rotation.x = deg_to_rad(-96.0)
		if ch2.scroll != null:
			ch2.scroll.visible = false
		ch2.marker.visible = true
		h.objective = "عد إلى مدخل المعسكر — التصريح معك"
		h.root.queue_redraw()
		p.global_position = Vector3(15.3, world._ground_y(15.3, 9.3), 9.3)
		p.cam_yaw = atan2(-(12.6 - 15.3), -(10.8 - 9.3))
		if p.has_method("snap_camera"):
			p.snap_camera()
		for i in 12:
			h.fade = 1.0 - clampf(float(i) / 12.0, 0.0, 1.0)
			h.root.queue_redraw()
			await _frame()
		h.fade = 0.0
		h.root.queue_redraw()
		await _secs(0.4)
		# the walk back out, past the tents, to the marked gate
		await _steer_to(Vector3(12.6, 0, 10.8), 0.5, 8.0)
		await _steer_to(Vector3(9.4, 0, 10.0), 0.5, 8.0)
		await _steer_to(Vector3(7.4, 0, 8.6), 0.3, 8.0)
		# the end card, the fade, and chapter 3 opening in Buto
		await _secs(7.0)
		print("BEATS part=2 permit=", ch2.permit, " finished=", ch2.finished, " caught=", ch2.caught,
			" ch3_started=", ch3.started if ch3 != null else "none")
		get_tree().quit()
		return
	# part 1: the approach and the permit pickup
	ch2.permit = false
	ch2.finished = false
	h.objective = "تدريب التخفي: اقترب من خيمة التموين وخُذ تصريح العبور دون أن يراك حارس"
	h.root.queue_redraw()
	p.global_position = Vector3(7.5, world._ground_y(7.5, 8.5), 8.5)
	p.cam_yaw = -PI * 0.5
	if p.has_method("snap_camera"):
		p.snap_camera()
	for i in 12:
		h.fade = 1.0 - clampf(float(i) / 12.0, 0.0, 1.0)
		h.root.queue_redraw()
		await _frame()
	h.fade = 0.0
	h.root.queue_redraw()
	await _secs(0.5)
	# in from the south of the camp: the supply tent stands behind the chest, not in front
	await _steer_to(Vector3(10.2, 0, 10.2), 0.4, 8.0)
	await _steer_to(Vector3(13.0, 0, 10.4), 0.4, 8.0)
	await _steer_to(Vector3(15.3, 0, 9.3), 0.25, 8.0)
	# the pickup: face the chest, the lid opens, the scroll comes out into his hand
	await _look(Vector3(15.8, 1.15, 8.0), -0.22)
	await _secs(3.4)
	print("BEATS part=1 permit=", ch2.permit, " caught=", ch2.caught)
	get_tree().quit()


func _do_ch2catch() -> void:
	# with the permit in hand, a catch must put him back inside the camp, keep the permit,
	# and must not stand him on the exit where the chapter would end for free
	var ch2 = world.get_node_or_null("Chapter2")
	if ch2 == null:
		get_tree().quit()
		return
	await get_tree().create_timer(0.5).timeout
	var p = world.player
	var h = world.hud
	ch2.hud = h
	ch2.player = p
	ch2.started = true
	ch2.busy = false
	ch2.caught = 0
	ch2.voice = AudioStreamPlayer.new()
	ch2.add_child(ch2.voice)
	ch2.sfx = AudioStreamPlayer.new()
	ch2.add_child(ch2.sfx)
	ch2.permit = true
	ch2.finished = false
	if ch2.chest_lid != null:
		ch2.chest_lid.rotation.x = deg_to_rad(-96.0)
	if ch2.scroll != null:
		ch2.scroll.visible = false
	ch2.marker.visible = true
	ch2._set_guard_live(true)
	p.scripted = true
	p.global_position = Vector3(12.0, world._ground_y(12.0, 8.0), 8.0)
	p.velocity = Vector3.ZERO
	print("CATCHTEST start pos=", p.global_position)
	await get_tree().create_timer(12.0).timeout
	var pp: Vector3 = p.global_position
	var at_gate := Vector2(pp.x - 7.5, pp.z - 8.5).length() < 2.2
	var ch3 = world.get_node_or_null("Chapter3")
	print("CATCHTEST caught=", ch2.caught, " permit=", ch2.permit, " finished=", ch2.finished,
		" at_gate=", at_gate, " pos=", pp, " ch3_started=", ch3.started if ch3 != null else "none")
	get_tree().quit()


func _do_ch2pick() -> void:
	# the permit pickup on a fixed camera at full quality: the follow arm is what collapsed
	# into his back on the approach, so this beat is shot from outside the player
	var ch2 = world.get_node_or_null("Chapter2")
	if ch2 == null:
		get_tree().quit()
		return
	if world.hud != null:
		world.hud.fade = 1.0
	for k in 10:
		await get_tree().process_frame
	var p = world.player
	var h = world.hud
	ch2.hud = h
	ch2.player = p
	ch2.started = false
	ch2.busy = false
	ch2.permit = false
	ch2.finished = false
	ch2.voice = AudioStreamPlayer.new()
	ch2.add_child(ch2.voice)
	ch2.sfx = AudioStreamPlayer.new()
	ch2.add_child(ch2.sfx)
	ch2._set_guard_live(true)
	for g in ch2.guards:
		(g["actor"] as Node3D).speed = 0.0
	load("res://scripts/quality.gd").apply(world, 2)
	var ch: Vector3 = ch2.CHEST
	var cpos := Vector3(ch.x + 0.15, 0.0, ch.z - 0.95)
	p.scripted = true
	p.global_position = Vector3(cpos.x, world._ground_y(cpos.x, cpos.z), cpos.z)
	p.velocity = Vector3.ZERO
	p.model.rotation.y = atan2(ch.x - cpos.x, ch.z - cpos.z)
	p._yaw_prev = p.model.rotation.y
	var cam := Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.05
	world.add_child(cam)
	cam.global_position = Vector3(ch.x - 3.70, 1.95, ch.z + 1.10)
	cam.look_at(Vector3(ch.x - 0.10, 0.80, ch.z), Vector3.UP)
	cam.current = true
	h.cinematic = true
	h.objective = "تدريب التخفي: اقترب من خيمة التموين وخُذ تصريح العبور دون أن يراك حارس"
	h.root.queue_redraw()
	h.fade = 0.0
	h.root.queue_redraw()
	await _secs(0.25)
	ch2._take_permit()
	await _secs(2.9)
	print("PICK permit=", ch2.permit, " frames=", _bframes)
	get_tree().quit()


func _do_ch3open() -> void:
	# the chapter 3 opening played as the player sees it: arrival in Buto, the disguise, the
	# first objective. chapter 3's own begin() does the work; this only holds the camera still
	# and counts frames so the take fits a render run.
	var ch3 = world.get_node_or_null("Chapter3")
	if ch3 == null:
		get_tree().quit()
		return
	if OS.get_environment("BEATFPS") != "":
		BEAT_FPS = float(OS.get_environment("BEATFPS"))
	if world.hud != null:
		world.hud.fade = 1.0
	for k in 10:
		await get_tree().process_frame
	var p = world.player
	var h = world.hud
	ch3.hud = h
	ch3.player = p
	ch3.sfx = AudioStreamPlayer.new()
	ch3.add_child(ch3.sfx)
	load("res://scripts/quality.gd").apply(world, int(OS.get_environment("QUALITY")) if OS.get_environment("QUALITY") != "" else 2)
	ch3.begin()
	await _secs(3.4)
	# he is free to move once the objective changes: walk him into the market so the clip shows
	# a playable opening and not a man standing still
	p.scripted = true
	await _steer_to(Vector3(0.0, 0, -33.0), 0.6, 4.0)
	await _secs(0.6)
	print("CH3OPEN started=", ch3.started, " busy=", ch3.busy, " objective=", h.objective,
		" caption=", h.caption, " pos=", p.global_position, " frames=", _bframes)
	get_tree().quit()


func _do_ch2e2e() -> void:
	# the whole of chapter 2 in one run: the review cutscene, the camp, the permit, the walk
	# back and the handover. Teleports instead of walking, so it tests the chain and its
	# timers, not the pathing.
	var ch2 = world.get_node_or_null("Chapter2")
	var ch3 = world.get_node_or_null("Chapter3")
	if ch2 == null:
		get_tree().quit()
		return
	await get_tree().create_timer(0.6).timeout
	var p = world.player
	var h = world.hud
	ch2.begin()
	var waited := 0.0
	while ch2.busy and waited < 120.0:
		await get_tree().create_timer(0.5).timeout
		waited += 0.5
	print("E2E review done after ", waited, "s objective=", h.objective, " busy=", ch2.busy)
	p.global_position = Vector3(ch2.CHEST.x - 0.5, world._ground_y(ch2.CHEST.x - 0.5, ch2.CHEST.z + 0.8), ch2.CHEST.z + 0.8)
	await get_tree().create_timer(3.5).timeout
	print("E2E permit=", ch2.permit, " objective=", h.objective, " caught=", ch2.caught)
	p.global_position = Vector3(ch2.ENTRY.x, world._ground_y(ch2.ENTRY.x, ch2.ENTRY.z), ch2.ENTRY.z)
	await get_tree().create_timer(1.5).timeout
	var fin := 0.0
	while not ch2.finished and fin < 20.0:
		await get_tree().create_timer(0.5).timeout
		fin += 0.5
	await get_tree().create_timer(6.0).timeout
	print("E2E finished=", ch2.finished, " ch3_started=", ch3.started if ch3 != null else "none",
		" ch3_busy=", ch3.busy if ch3 != null else "none", " objective=", h.objective,
		" pos=", p.global_position)
	get_tree().quit()


func _do_tunicshot() -> void:
	# the disguise seen from the front, at full quality: does the tunic read as a trader's
	# clothes or as a sack
	for k in 30:
		await get_tree().process_frame
	var p = world.player
	var h = world.hud
	load("res://scripts/quality.gd").apply(world, 2)
	h.fade = 0.0
	h.cinematic = true
	h.objective = ""
	h.caption = ""
	h.root.queue_redraw()
	p.set_disguised(true)
	p.scripted = true
	p.global_position = Vector3(0.0, world._ground_y(0.0, -30.0), -30.0)
	p.velocity = Vector3.ZERO
	p.model.rotation.y = 0.0
	p._yaw_prev = 0.0
	var cam := Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.05
	world.add_child(cam)
	cam.global_position = Vector3(0.0, 1.35, -27.0)
	cam.look_at(Vector3(0.0, 1.05, -30.0), Vector3.UP)
	cam.current = true
	for k in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/tunic_front.png")
	# and from three-quarter, where a garment either hangs or looks like a tube
	cam.global_position = Vector3(2.1, 1.45, -27.6)
	cam.look_at(Vector3(0.0, 1.02, -30.0), Vector3.UP)
	for k in 6:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/tunic_34.png")
	print("TUNIC shots saved")
	get_tree().quit()


func _tunic_state(p) -> String:
	var on := "none"
	if p.wardrobe.has("tunic") and p.wardrobe["tunic"] != null:
		on = "visible" if (p.wardrobe["tunic"] as Node3D).visible else "hidden"
	return "disguised=%s tunic=%s" % [str(p.disguised), on]

func _do_ch3e2e() -> void:
	# chapter 3 in one run: arrival, the gold, the talk with Teti, the handover to chapter 4,
	# and the disguise has to stay on his back the whole way
	var ch3 = world.get_node_or_null("Chapter3")
	var ch4 = world.get_node_or_null("Chapter4")
	if ch3 == null:
		get_tree().quit()
		return
	await get_tree().create_timer(0.6).timeout
	var p = world.player
	var h = world.hud
	ch3.begin()
	var w := 0.0
	while ch3.busy and w < 30.0:
		await get_tree().create_timer(0.5).timeout
		w += 0.5
	print("CH3E2E arrive ", _tunic_state(p), " objective=", h.objective)
	# into the temple to overhear the two guards
	p.global_position = Vector3(ch3.SCOUT.x, 0.4, ch3.SCOUT.z)
	await get_tree().create_timer(4.0).timeout
	print("CH3E2E scout step=", ch3.step, " overheard=", ch3.overheard, " caught=", ch3.temple_caught)
	w = 0.0
	while ch3.step == 0 and w < 45.0:
		await get_tree().create_timer(0.5).timeout
		w += 0.5
	while ch3.busy and w < 60.0:
		await get_tree().create_timer(0.5).timeout
		w += 0.5
	print("CH3E2E overheard after ", w, "s step=", ch3.step, " objective=", h.objective)
	p.global_position = Vector3(ch3.pouch.global_position.x - 0.6, world._ground_y(ch3.pouch.global_position.x - 0.6, ch3.pouch.global_position.z + 0.6), ch3.pouch.global_position.z + 0.6)
	await get_tree().create_timer(3.0).timeout
	print("CH3E2E gold step=", ch3.step, " has_gold=", ch3.has_gold, " ", _tunic_state(p), " objective=", h.objective)
	p.global_position = Vector3(ch3.TETI.x + 1.9, world._ground_y(ch3.TETI.x + 1.9, ch3.TETI.z + 0.7), ch3.TETI.z + 0.7)
	await get_tree().create_timer(8.0).timeout
	print("CH3E2E talk step=", ch3.step, " ", _tunic_state(p), " cinematic=", h.cinematic)
	w = 0.0
	while not ch3.finished and w < 60.0:
		await get_tree().create_timer(0.5).timeout
		w += 0.5
	print("CH3E2E talked ", w, "s finished=", ch3.finished, " ", _tunic_state(p))
	await get_tree().create_timer(5.0).timeout
	print("CH3E2E ch4_started=", ch4.started if ch4 != null else "none", " ", _tunic_state(p),
		" objective=", h.objective, " pos=", p.global_position)
	get_tree().quit()


func _do_ch3temple() -> void:
	# the temple half of chapter 3, at full quality: the gate from the street, the court, and
	# the two guards whose words he is there to overhear
	var ch3 = world.get_node_or_null("Chapter3")
	if ch3 == null:
		get_tree().quit()
		return
	for k in 20:
		await get_tree().process_frame
	var p = world.player
	var h = world.hud
	ch3.hud = h
	ch3.player = p
	ch3.sfx = AudioStreamPlayer.new()
	ch3.add_child(ch3.sfx)
	load("res://scripts/quality.gd").apply(world, 2)
	h.fade = 0.0
	h.cinematic = true
	h.objective = "تسلل إلى معبد (بوتو) واستطلع ما يدور فيه"
	h.caption = ""
	h.root.queue_redraw()
	p.set_disguised(true)
	p.scripted = true
	p.global_position = Vector3(0.0, 0.4, -70.0)
	p.velocity = Vector3.ZERO
	ch3._set_temple_live(true)
	var cam := Camera3D.new()
	cam.fov = 52.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	var shots := [
		["temple_gate", Vector3(0.0, 1.75, -64.0), Vector3(0.0, 1.55, -76.0)],
		["temple_court", Vector3(0.0, 1.70, -73.0), Vector3(0.0, 1.35, -86.0)],
		["temple_guards", Vector3(-4.9, 1.62, -81.4), Vector3(-0.8, 1.45, -82.4)],
		["temple_altar", Vector3(3.6, 2.30, -79.5), Vector3(0.0, 1.20, -87.0)],
	]
	for sh in shots:
		cam.global_position = sh[1]
		cam.look_at(sh[2], Vector3.UP)
		for k in 8:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % sh[0])
		print("TSHOT ", sh[0])
	get_tree().quit()


func _do_ch3catch() -> void:
	# stand him in a temple guard's path and check the catch puts him back at the gate
	var ch3 = world.get_node_or_null("Chapter3")
	if ch3 == null:
		get_tree().quit()
		return
	await get_tree().create_timer(0.6).timeout
	var p = world.player
	var h = world.hud
	ch3.hud = h
	ch3.player = p
	ch3.started = true
	ch3.busy = false
	ch3.sfx = AudioStreamPlayer.new()
	ch3.add_child(ch3.sfx)
	ch3.step = 0
	ch3._set_temple_live(true)
	p.scripted = true
	p.global_position = Vector3(-2.2, 0.4, -81.5)
	p.velocity = Vector3.ZERO
	await get_tree().create_timer(12.0).timeout
	print("CH3CATCH caught=", ch3.temple_caught, " step=", ch3.step, " pos=", p.global_position)
	get_tree().quit()


func _do_ch3sneak() -> void:
	# the temple sneak from the player camera: in through the gate, down behind the west
	# colonnade, and the guards overheard from cover
	var ch3 = world.get_node_or_null("Chapter3")
	if ch3 == null:
		get_tree().quit()
		return
	if OS.get_environment("BEATFPS") != "":
		BEAT_FPS = float(OS.get_environment("BEATFPS"))
	if world.hud != null:
		world.hud.fade = 1.0
	for k in 10:
		await get_tree().process_frame
	var p = world.player
	var h = world.hud
	ch3.hud = h
	ch3.player = p
	ch3.started = true
	ch3.busy = false
	ch3.step = 0
	ch3.sfx = AudioStreamPlayer.new()
	ch3.add_child(ch3.sfx)
	load("res://scripts/quality.gd").apply(world, int(OS.get_environment("QUALITY")) if OS.get_environment("QUALITY") != "" else 2)
	ch3._set_temple_live(true)
	p.set_disguised(true)
	p.scripted = true
	p.global_position = Vector3(0.0, 0.35, -75.4)
	p.velocity = Vector3.ZERO
	p.cam_yaw = 0.0
	p.cam_pitch = -0.18
	if p.has_method("snap_camera"):
		p.snap_camera()
	h.cinematic = false
	h.objective = "تسلل إلى معبد (بوتو) واستطلع ما يدور فيه"
	h.root.queue_redraw()
	for i in 10:
		h.fade = 1.0 - float(i) / 10.0
		h.root.queue_redraw()
		await _frame()
	h.fade = 0.0
	h.root.queue_redraw()
	await _secs(0.4)
	# behind the west colonnade, clear of the 5 m cones: the first route cut too close to the
	# aisle and the guard caught him on the way down
	await _steer_to(Vector3(-2.9, 0, -74.6), 0.5, 5.0)
	await _steer_to(Vector3(-3.9, 0, -77.6), 0.5, 5.0)
	await _steer_to(Vector3(-3.9, 0, -80.4), 0.5, 5.0)
	await _steer_to(Vector3(-4.3, 0, -81.7), 0.4, 5.0)
	await _secs(3.4)
	print("CH3SNEAK step=", ch3.step, " overheard=", ch3.overheard, " caught=", ch3.temple_caught, " frames=", _bframes)
	get_tree().quit()








func _do_ch4captain() -> void:
	# the interrogation as the game frames it, not as a camera I place by hand: the question is
	# whether the chapter's own cinematic camera sits behind a pillar
	var p = world.player
	var h = world.hud
	load("res://scripts/quality.gd").apply(world, 0)
	for k in 16:
		await get_tree().process_frame
	var ch4 = world.get_node_or_null("Chapter4")
	if ch4 == null:
		print("CH4CAP no chapter4")
		get_tree().quit()
		return
	ch4.hud = h
	ch4.player = p
	ch4.begin()
	for k2 in 60:
		await get_tree().process_frame
	ch4.burnt = 3
	ch4._go_captain()
	ch4._talk_captain()
	for k3 in 46:
		await get_tree().process_frame
	await _ch4_shot("ch4_captain_cam")
	print("CH4CAP shot, cinematic=", h.cinematic)
	for k4 in 26:
		await get_tree().process_frame
	await _ch4_shot("ch4_captain_cam2")
	print("CH4CAP done")
	get_tree().quit()

func _do_ch4stills() -> void:
	# chapter 4 as he plays it: the harbour at night, the ships, the captain, the fort
	var p = world.player
	var h = world.hud
	load("res://scripts/quality.gd").apply(world, 0)
	for k in 16:
		await get_tree().process_frame
	var ch4 = world.get_node_or_null("Chapter4")
	if ch4 == null:
		print("CH4STILLS no chapter4")
		get_tree().quit()
		return
	ch4.hud = h
	ch4.player = p
	ch4.begin()
	for k2 in 150:
		await get_tree().process_frame
	await _ch4_shot("ch4_1_harbour")
	print("CH4STILLS 1 objective=", h.objective)
	# up to the ships, one of them alight
	# on the quay looking out at the middle ship, which is the one that burns
	p.global_position = Vector3(200.0, ch4.QUAY_Y + 0.06, 3.6)
	p.cam_yaw = PI
	if p.has_method("snap_camera"):
		p.snap_camera()
	for k3 in 20:
		await get_tree().process_frame
	await _ch4_shot("ch4_2_ships")
	# what is the bright orange band at the bottom of this frame: name the nearest meshes and
	# their albedo, so it can be fixed rather than guessed at
	var cam3: Camera3D = get_viewport().get_camera_3d()
	var near3: Array = []
	for n4 in world.find_children("*", "MeshInstance3D", true, false):
		var mi4: MeshInstance3D = n4
		if mi4.mesh == null or not mi4.is_visible_in_tree():
			continue
		var mo: Material = mi4.material_override
		var col := "none"
		if mo is StandardMaterial3D:
			col = (mo as StandardMaterial3D).albedo_color.to_html(false)
		elif mi4.mesh.get_surface_count() > 0:
			# a batched mesh carries its material on the surface, not as an override
			var sm4: Material = mi4.mesh.surface_get_material(0)
			if sm4 is StandardMaterial3D:
				col = (sm4 as StandardMaterial3D).albedo_color.to_html(false) + "(surf)"
		var aabb: AABB = mi4.global_transform * mi4.mesh.get_aabb()
		near3.append([cam3.global_position.distance_to(aabb.get_center()), mi4.name, col, "%.1f" % maxf(aabb.size.x, aabb.size.z)])
	near3.sort_custom(func(a, b): return a[0] < b[0])
	# the band itself: fire a ray through a pixel inside it and say what is there
	for probe in [Vector2(640, 640), Vector2(400, 600), Vector2(900, 610)]:
		var from: Vector3 = cam3.project_ray_origin(probe)
		var dir: Vector3 = cam3.project_ray_normal(probe)
		var q2 := PhysicsRayQueryParameters3D.create(from, from + dir * 60.0)
		var hit2: Dictionary = world.get_world_3d().direct_space_state.intersect_ray(q2)
		if hit2.size() > 0:
			var col2 = hit2["collider"]
			var nm4: String = String(col2.name) if col2 != null else "?"
			var chain2 := ""
			var c4: Node = col2
			for d4 in 3:
				if c4 == null:
					break
				chain2 += String(c4.name) + "<"
				c4 = c4.get_parent()
			print("CH4RAY ", probe, " hit=", nm4, " chain=", chain2, " pos=", hit2["position"])
		else:
			print("CH4RAY ", probe, " no hit")
	for j3 in mini(8, near3.size()):
		print("CH4NEAR ", "%.1f" % near3[j3][0], " ", near3[j3][1], " col=", near3[j3][2], " span=", near3[j3][3])
	ch4._burn(ch4.ships[1])
	for k4 in 30:
		await get_tree().process_frame
	await _ch4_shot("ch4_3_burning")
	print("CH4STILLS 3 objective=", h.objective)
	# the captain, and then the fort with the traitor
	ch4.burnt = 3
	ch4._go_captain()
	p.global_position = Vector3(ch4.CAPTAIN.x + 2.2, ch4.QUAY_Y + 0.06, ch4.CAPTAIN.z + 1.4)
	p.cam_yaw = atan2(ch4.CAPTAIN.x - p.global_position.x, ch4.CAPTAIN.z - p.global_position.z) + PI
	if p.has_method("snap_camera"):
		p.snap_camera()
	for k5 in 24:
		await get_tree().process_frame
	await _ch4_shot("ch4_4_captain")
	print("CH4STILLS 4 objective=", h.objective)
	ch4._to_fort()
	for k6 in 120:
		await get_tree().process_frame
	await _ch4_shot("ch4_5_fort")
	print("CH4STILLS 5 objective=", h.objective)
	print("CH4STILLS done")
	get_tree().quit()

func _ch4_shot(name: String) -> void:
	if world.hud != null:
		world.hud.fade = 0.0
		world.hud.root.queue_redraw()
	for k in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % name)
	print("CH4SHOT ", name)

func _do_moverwalk() -> void:
	# each mover checked inside its own running scene rather than in a still: chapter 4 for the
	# ships and the flames, the street for the cast shadows
	var p = world.player
	var h = world.hud
	load("res://scripts/quality.gd").apply(world, 0)
	for k in 20:
		await get_tree().process_frame
	var ch4 = world.get_node_or_null("Chapter4")
	if ch4 == null:
		print("MOVERWALK no chapter4")
		get_tree().quit()
		return
	ch4.hud = h
	ch4.player = p
	ch4._test_start()
	for k in 120:
		await get_tree().process_frame
	# ships and flames live in chapter 4's own lists
	var samples := {}
	var watch := []
	for s2 in ch4.ships:
		watch.append(["ship", s2["node"] if s2.has("node") else null])
	for f in ch4.fires:
		if f != null and is_instance_valid(f):
			watch.append(["flame", f])
	for e in watch:
		var n: Node3D = e[1]
		if n == null or not is_instance_valid(n):
			continue
		samples[n.get_instance_id()] = n.global_transform
	for k2 in 60:
		await get_tree().process_frame
	var moved := {}
	var total := {}
	for e2 in watch:
		var n2: Node3D = e2[1]
		if n2 == null or not is_instance_valid(n2):
			continue
		var kind: String = e2[0]
		total[kind] = int(total.get(kind, 0)) + 1
		var t0: Transform3D = samples.get(n2.get_instance_id(), n2.global_transform)
		if t0.origin.distance_to(n2.global_transform.origin) > 0.0005 or t0.basis != n2.global_transform.basis:
			moved[kind] = int(moved.get(kind, 0)) + 1
	for kind2 in total:
		print("MOVERWALK ", kind2, " total=", total[kind2], " moved=", moved.get(kind2, 0))
	# the street cast shadows follow whoever they are bound to: sample them moving too
	var blobs := []
	for n3 in world.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n3
		var sc = mi.get_script()
		if sc != null and String(sc.resource_path).ends_with("blob.gd") and mi.visible:
			blobs.append(mi)
	var b0 := {}
	for b in blobs:
		b0[b.get_instance_id()] = b.global_transform.origin
		var tg0 = b.target if "target" in b else null
		if tg0 != null and is_instance_valid(tg0):
			b0[str(b.get_instance_id()) + "t"] = tg0.global_position
	for k3 in 40:
		await get_tree().process_frame
	var bm := 0
	var tm := 0
	var no_target := 0
	for b2 in blobs:
		if b0.get(b2.get_instance_id(), b2.global_transform.origin).distance_to(b2.global_transform.origin) > 0.0005:
			bm += 1
		# did the figure it is bound to move? a shadow that does not move under a figure that
		# does is a broken shadow; a shadow under a standing figure is correct
		var tg = b2.target if "target" in b2 else null
		if tg != null and is_instance_valid(tg):
			var t0: Vector3 = b0.get(str(b2.get_instance_id()) + "t", tg.global_position)
			if b0.has(str(b2.get_instance_id()) + "t") and t0.distance_to(tg.global_position) > 0.0005:
				tm += 1
		else:
			no_target += 1
	print("MOVERWALK blob_visible=", blobs.size(), " blob_moved=", bm, " target_moved=", tm, " no_target=", no_target)
	# the follow itself: walk the player three metres and see whether his shadow comes with him
	for b3 in blobs:
		var tg2 = b3.target if "target" in b3 else null
		if tg2 == p:
			var before: Vector3 = b3.global_transform.origin
			p.global_position += Vector3(3.0, 0.0, 0.0)
			for k4 in 14:
				await get_tree().process_frame
			var after: Vector3 = b3.global_transform.origin
			print("MOVERWALK player_blob follow=", "%.2f" % before.distance_to(after))
			break
	print("MOVERWALK done")
	get_tree().quit()

func _do_movercheck() -> void:
	# every class of object the merge kept out, checked for actual motion: a prop that was
	# supposed to keep moving and does not would show here as moved=0
	var p = world.player
	load("res://scripts/quality.gd").apply(world, 0)
	for k in 14:
		await get_tree().process_frame
	var classes := {"blob": [], "deathbed": [], "ship": [], "flame": []}
	for n in world.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		if mi.mesh == null:
			continue
		var nm := String(mi.name)
		var c: Node = mi
		var chain := ""
		while c != null:
			chain += String(c.name) + "/"
			c = c.get_parent()
		if chain.find("Deathbed") >= 0:
			classes["deathbed"].append(mi)
		elif nm.begins_with("Ship") or chain.find("Ship") >= 0:
			classes["ship"].append(mi)
		elif chain.find("Flame") >= 0 or nm.begins_with("Flame"):
			classes["flame"].append(mi)
		var sc = mi.get_script()
		if sc != null and String(sc.resource_path).ends_with("blob.gd"):
			classes["blob"].append(mi)
	var before := {}
	for k2 in classes:
		for mi2 in classes[k2]:
			before[mi2.get_instance_id()] = mi2.global_transform
	for k3 in 30:
		await get_tree().process_frame
	for k4 in classes:
		var arr: Array = classes[k4]
		var moved := 0
		for mi3 in arr:
			var t0: Transform3D = before.get(mi3.get_instance_id(), mi3.global_transform)
			if t0.origin.distance_to(mi3.global_transform.origin) > 0.0005 or t0.basis != mi3.global_transform.basis:
				moved += 1
		print("MOVER ", k4, " total=", arr.size(), " moved=", moved)
	print("MOVER done")
	get_tree().quit()

func _do_streetstill() -> void:
	# the street from the viewpoint he starts with, after the second merge pass
	var p = world.player
	p.scripted = true
	load("res://scripts/quality.gd").apply(world, 0)
	for k in 12:
		await get_tree().process_frame
	p.global_position = Vector3(0.4, world._ground_y(0.4, 10.4), 10.4)
	p.cam_yaw = PI * 1.5
	p.snap_camera()
	for k in 16:
		await get_tree().process_frame
	p.snap_camera()
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/street_merged.png")
	# which builder drew the cast, and is the body cast actually animating
	for hh in world.find_children("RigCast_*", "Node3D", true, false):
		var sc5 = hh.get_script()
		var nm5 := String(sc5.resource_path).get_file() if sc5 != null else "-"
		var ap5: AnimationPlayer = null
		var sk5: Skeleton3D = null
		for c5 in hh.find_children("*", "AnimationPlayer", true, false):
			ap5 = c5
		for c6 in hh.find_children("*", "Skeleton3D", true, false):
			sk5 = c6
		var bones5 := []
		if sk5 != null:
			for i5 in mini(5, sk5.get_bone_count()):
				bones5.append(sk5.get_bone_name(i5))
		print("CASTDBG ", hh.name, " script=", nm5,
			" anim=", (ap5.current_animation if ap5 != null else "none"),
			" anims=", (ap5.get_animation_list().size() if ap5 != null else -1),
			" root=", (String(ap5.root_node) if ap5 != null else "-"),
			" bones=", bones5)
	print("STREETSTILL draw_calls=", int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		" primitives=", int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	# which builder draws the figures nearest the camera, and does each carry the hand parts
	var cam2: Camera3D = get_viewport().get_camera_3d()
	var near: Array = []
	for n in world.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var chain := ""
		var c: Node = mi
		for d in 4:
			if c == null:
				break
			chain += String(c.name) + "<"
			c = c.get_parent()
		near.append([cam2.global_position.distance_to(mi.global_position), chain])
	near.sort_custom(func(a, b): return a[0] < b[0])
	for j in mini(10, near.size()):
		print("NEAR ", "%.1f" % near[j][0], " ", near[j][1])
	get_tree().quit()

func _do_streetwho() -> void:
	# what is left unbatched in the street: which nodes still cost a draw call each, and why
	var p = world.player
	p.scripted = true
	load("res://scripts/quality.gd").apply(world, 0)
	for k in 12:
		await get_tree().process_frame
	p.global_position = Vector3(0.4, world._ground_y(0.4, 10.4), 10.4)
	p.cam_yaw = PI * 1.5
	p.snap_camera()
	for k in 14:
		await get_tree().process_frame
	var cam: Camera3D = world.get_viewport().get_camera_3d()
	var skinned := 0
	var multi := 0
	var under_skip := 0
	var scripted_parent := 0
	var plain := 0
	var bymat := {}
	var byparent := {}
	var seen := 0
	for n in world.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		if cam != null and cam.global_position.distance_to(mi.global_position) > 45.0:
			continue
		seen += 1
		if mi.skin != null:
			skinned += 1
			continue
		var in_batch := String(mi.name).begins_with("Batch") or String(mi.name).begins_with("Merged")
		if in_batch:
			plain += 1
			continue
		if mi.mesh.get_surface_count() > 1:
			multi += 1
		var pn: String = mi.get_parent().name
		byparent[pn] = int(byparent.get(pn, 0)) + 1
		if mi.get_parent().get_script() != null:
			scripted_parent += 1
		var mo := mi.material_override
		var key := "none"
		if mo is StandardMaterial3D:
			var sm := mo as StandardMaterial3D
			key = "col" + str(sm.albedo_color.to_html(false)) + " tex=" + (sm.albedo_texture.resource_path.get_file() if sm.albedo_texture != null else "-")
		elif mi.mesh.get_surface_count() > 0:
			var sm2 := mi.mesh.surface_get_material(0)
			if sm2 is StandardMaterial3D:
				var s3 := sm2 as StandardMaterial3D
				key = "col" + str(s3.albedo_color.to_html(false)) + " tex=" + (s3.albedo_texture.resource_path.get_file() if s3.albedo_texture != null else "-")
		bymat[key] = int(bymat.get(key, 0)) + 1
	print("STREETWHO seen=", seen, " batched=", plain, " skinned=", skinned, " multi_surface=", multi, " scripted_parent=", scripted_parent, " mat_keys=", bymat.size())
	var arr := []
	for k2 in bymat:
		arr.append([int(bymat[k2]), String(k2)])
	arr.sort_custom(func(a, b): return a[0] > b[0])
	for j in mini(12, arr.size()):
		print("STREETWHO mat n=", arr[j][0], " ", arr[j][1])
	var parr := []
	for k3 in byparent:
		parr.append([int(byparent[k3]), String(k3)])
	parr.sort_custom(func(a, b): return a[0] > b[0])
	for j2 in mini(12, parr.size()):
		print("STREETWHO parent n=", parr[j2][0], " ", parr[j2][1])
	print("STREETWHO done")
	get_tree().quit()

func _do_perftemple() -> void:
	# what the phone build actually asks the GPU for, at the quality level the Android build
	# picks for itself: draw calls, triangles and memory, in the street and in the temple
	print("PERF begin")
	for k in 20:
		await get_tree().process_frame
	if world == null or world.player == null:
		print("PERF no world")
		get_tree().quit()
		return
	var p = world.player
	var h = world.hud
	load("res://scripts/quality.gd").apply(world, 0)
	for k in 30:
		await get_tree().process_frame
	await _perf_report("chapter1_street")
	var ch3 = world.get_node_or_null("Chapter3")
	if ch3 != null:
		ch3.hud = h
		ch3.player = p
		ch3.started = true
		ch3.busy = false
		ch3.step = 0
		ch3.sfx = AudioStreamPlayer.new()
		ch3.add_child(ch3.sfx)
		ch3._set_temple_live(true)
		p.set_disguised(true)
		p.scripted = true
		p.global_position = Vector3(0.0, 0.35, -78.0)
		p.velocity = Vector3.ZERO
		if p.has_method("snap_camera"):
			p.snap_camera()
		for k in 40:
			await get_tree().process_frame
		await _perf_report("chapter3_temple")
	get_tree().quit()

func _perf_report(tag: String) -> void:
	var t0 := Time.get_ticks_usec()
	for k in 20:
		await get_tree().process_frame
	var ms: float = float(Time.get_ticks_usec() - t0) / 20000.0
	print("PERF ", tag,
		" ms=", "%.1f" % ms,
		" fps=", "%.1f" % (1000.0 / maxf(ms, 0.001)),
		" draw_calls=", int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		" primitives=", int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		" objects=", int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		" video_mem_mb=", "%.0f" % (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0),
		" static_mem_mb=", "%.0f" % (Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0))

func _do_ch3alert() -> void:
	# one frame with a guard noticing him, so the suspicion meter can be judged
	var ch3 = world.get_node_or_null("Chapter3")
	if ch3 == null:
		get_tree().quit()
		return
	for k in 20:
		await get_tree().process_frame
	var p = world.player
	var h = world.hud
	ch3.hud = h
	ch3.player = p
	ch3.started = true
	ch3.busy = false
	ch3.step = 0
	ch3.sfx = AudioStreamPlayer.new()
	ch3.add_child(ch3.sfx)
	load("res://scripts/quality.gd").apply(world, 2)
	ch3._set_temple_live(true)
	p.set_disguised(true)
	p.scripted = true
	p.global_position = Vector3(-2.6, 0.4, -81.0)
	p.velocity = Vector3.ZERO
	p.cam_yaw = 0.35
	p.cam_pitch = -0.12
	if p.has_method("snap_camera"):
		p.snap_camera()
	h.fade = 0.0
	h.cinematic = false
	h.objective = "تسلل إلى معبد (بوتو) واستطلع ما يدور فيه"
	h.root.queue_redraw()
	# posed: the meter is set to what it shows when a guard is most of the way to catching him,
	# so the readout can be judged. it is not a real detection moment.
	p.suspicion = 0.78
	for k in 3:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/ch3_alert.png")
	print("CH3ALERT suspicion=", p.suspicion, " hud=", h.disguise, " caught=", ch3.temple_caught)
	get_tree().quit()


func _do_rowtint() -> void:
	# the whole plaza row in one frame: the four figures built on the player's body stand at
	# x -3.75..3.75 on z 9.6, so the camera has to be both far enough back and wide enough
	# to hold them all, which the judgement framing is not
	for k in 30:
		await get_tree().process_frame
	if world.player != null:
		world.player.visible = false
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	var cam := Camera3D.new()
	cam.fov = 52.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	cam.global_position = Vector3(0.0, 1.55, 19.2)
	cam.look_at(Vector3(0.0, 1.00, 9.6), Vector3.UP)
	for k in 16:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/downloads/shots/row_tint_row.png")
	print("ROWTINT shot")


func _do_gateview() -> void:
	# the gatehouse seen from the street, which is where a doorway cut into a slab shows
	for k in 30:
		await get_tree().process_frame
	if world.player != null:
		world.player.visible = false
	for e in world.npcs:
		var nn = e.get("node")
		if nn != null and is_instance_valid(nn):
			nn.visible = false
	if world.hud != null:
		world.hud.visible = false
	var cam := Camera3D.new()
	cam.fov = 55.0
	cam.near = 0.05
	world.add_child(cam)
	cam.current = true
	cam.global_position = Vector3(1.6, 1.70, -56.5)
	cam.look_at(Vector3(0.0, 3.20, -71.0), Vector3.UP)
	for k in 16:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var nm := "gate_street_old" if OS.get_environment("GATE_OLD") != "" else "gate_street_new"
	get_viewport().get_texture().get_image().save_png("/downloads/shots/%s.png" % nm)
	print("GATEVIEW ", nm)
