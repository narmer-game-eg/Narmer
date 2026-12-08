extends SceneTree
func _init():
	var w = load("res://main.tscn").instantiate()
	get_root().add_child(w)
	var p = w.player
	print("PLAYER pos ", p.global_position)
	for m in w.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var a: AABB = mi.global_transform * mi.get_aabb()
		if a.size.length() > 3.0:
			print("BIG ", mi.name, " path=", str(mi.get_path()), " size=", a.size, " pos=", a.position)
	var sk = p._find_skel(p.model)
	if sk:
		print("SKEL ", sk.name, " bones=", sk.get_bone_count())
		for n in ["mixamorig_Hips","mixamorig_Spine","mixamorig_Spine1","mixamorig_Spine2","mixamorig_Neck","mixamorig_Head","mixamorig_LeftShoulder","mixamorig_LeftArm","mixamorig_LeftForeArm","mixamorig_LeftHand","mixamorig_LeftUpLeg","mixamorig_LeftLeg","mixamorig_LeftFoot","mixamorig_RightUpLeg","mixamorig_RightLeg","mixamorig_RightFoot"]:
			print("BONE ", n, " -> ", p._bone(sk, n))
	quit()
