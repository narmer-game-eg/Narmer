extends SceneTree
func _init():
	var ual: Node3D = load("res://assets/hero/UAL1_Standard.glb").instantiate()
	get_root().add_child(ual)
	var ap: AnimationPlayer = null
	for n in ual.find_children("*", "AnimationPlayer", true, false):
		ap = n
		break
	for clip in ["Idle", "Walk", "Jog_Fwd"]:
		var a: Animation = ap.get_animation(clip)
		for i in a.get_track_count():
			var p := str(a.track_get_path(i))
			if p.find("Head") >= 0 or p.find("neck_01") >= 0:
				var v = a.track_get_key_value(i, 0)
				print(clip, " ", p, " type=", a.track_get_type(i), " v=", v, " deg=", (v as Quaternion).get_euler() * 57.2958 if v is Quaternion else "n/a")
	quit()
