extends SceneTree

func _init():
	var c = load("res://assets/hero/Superhero_Male_FullBody.gltf").instantiate()
	print("=== CHARACTER")
	_dump(c, "")
	var sk = _find(c, "Skeleton3D")
	if sk:
		print("bones: ", sk.get_bone_count())
		for i in sk.get_bone_count():
			print("  bone ", i, " ", sk.get_bone_name(i))
	var u = load("res://assets/hero/UAL1_Standard.glb").instantiate()
	print("=== UAL")
	_dump(u, "")
	var ap = _find(u, "AnimationPlayer")
	if ap:
		print("anims: ", ap.get_animation_list())
		var a: Animation = ap.get_animation("Walk_Loop")
		if a:
			print("walk tracks: ", a.get_track_count(), " len ", a.length)
			for t in min(6, a.get_track_count()):
				print("  track ", t, " ", a.track_get_path(t))
	quit()

func _find(n, t):
	if n.is_class(t):
		return n
	for ch in n.get_children():
		var r = _find(ch, t)
		if r:
			return r
	return null

func _dump(n, path):
	print(path, n.name, " [", n.get_class(), "]")
	for ch in n.get_children():
		_dump(ch, path + n.name + "/")
