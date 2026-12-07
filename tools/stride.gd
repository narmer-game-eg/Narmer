extends SceneTree

func _initialize() -> void:
	var ps: PackedScene = load("res://assets/Soldier.glb")
	var root_node: Node = ps.instantiate()
	get_root().add_child(root_node)
	var skel: Skeleton3D = null
	var ap: AnimationPlayer = null
	var stack: Array[Node] = [root_node]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		if n is Skeleton3D and skel == null:
			skel = n
		if n is AnimationPlayer and ap == null:
			ap = n
		for c in n.get_children():
			stack.append(c)
	var foot_idx := -1
	for i in skel.get_bone_count():
		if skel.get_bone_name(i).to_lower().ends_with("leftfoot"):
			foot_idx = i
	for clip in ["Walk", "Run"]:
		var dur: float = ap.get_animation(clip).length
		ap.play(clip, 0.0)
		var steps := 120
		var ys: Array[float] = []
		var zs: Array[float] = []
		for s in steps + 1:
			ap.seek(dur * float(s) / float(steps), true)
			var o: Vector3 = _chain(skel, foot_idx).origin
			ys.append(o.y)
			zs.append(o.z)
		var zmin: float = zs[0]
		for v in zs:
			zmin = minf(zmin, v)
		var contact: Array[int] = []
		for i in zs.size():
			if zs[i] < zmin + 2.0:
				contact.append(i)
		var dt: float = dur / float(steps)
		var acc := 0.0
		var n := 0
		for i in contact:
			if i == 0:
				continue
			acc += (ys[i] - ys[i - 1]) / dt
			n += 1
		var gs: float = acc / float(max(n, 1)) * 0.01
		var stride: float = 0.0
		var mn: float = ys[0]
		var mx: float = ys[0]
		for v in ys:
			mn = minf(mn, v)
			mx = maxf(mx, v)
		stride = (mx - mn) * 0.01
		print(clip, " dur=", snappedf(dur, 0.001), " contact_frac=", snappedf(float(n) / float(steps), 0.01),
			" ground_speed=", snappedf(gs, 0.02), " stride_m=", snappedf(stride, 0.02),
			" dist_per_cycle=", snappedf(absf(gs) * dur, 0.02))
	quit()

func _chain(skel: Skeleton3D, idx: int) -> Transform3D:
	var t: Transform3D = skel.get_bone_pose(idx)
	var p: int = skel.get_bone_parent(idx)
	while p >= 0:
		t = skel.get_bone_pose(p) * t
		p = skel.get_bone_parent(p)
	return t
