extends SceneTree
func _init():
	var ual: Node3D = load("res://assets/hero/UAL1_Standard.glb").instantiate()
	get_root().add_child(ual)
	var ap: AnimationPlayer = null
	for n in ual.find_children("*", "AnimationPlayer", true, false):
		ap = n
		break
	if ap == null:
		print("NO AP"); quit(); return
	print("AP root=", ap.root_node, " anims=", ap.get_animation_list().size())
	var a: Animation = ap.get_animation("Idle")
	print("Idle tracks=", a.get_track_count())
	var head := 0
	for i in a.get_track_count():
		var p := a.track_get_path(i)
		if str(p).find("Head") >= 0 or str(p).find("head") >= 0:
			head += 1
			print("HEADTRACK ", i, " ", p, " type=", a.track_get_type(i))
	print("head tracks=", head)
	for i in min(6, a.get_track_count()):
		print("T ", i, " ", a.track_get_path(i))
	quit()
