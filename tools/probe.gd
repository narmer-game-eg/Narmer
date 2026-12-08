extends SceneTree

var found := []

func _walk(n: Node) -> void:
	found.append(n)
	for c in n.get_children():
		_walk(c)

func _initialize() -> void:
	var scn = load("res://assets/hero/Superhero_Male_FullBody.gltf")
	var m = scn.instantiate()
	get_root().add_child(m)
	_walk(m)
	var sk: Skeleton3D = null
	for n in found:
		if n is Skeleton3D:
			sk = n
			break
	if sk == null:
		print("NO SKEL"); quit(); return
	for b in ["Head", "neck_01", "spine_03", "spine_02", "pelvis", "hand_r", "hand_l", "foot_r", "foot_l"]:
		var i := sk.find_bone(b)
		if i >= 0:
			var t: Transform3D = sk.get_bone_global_rest(i)
			print("REST ", b, " o=", t.origin, " y=", t.basis.y.normalized(), " z=", t.basis.z.normalized())
		else:
			print("REST ", b, " MISSING")
	var fingers := []
	for i in sk.get_bone_count():
		var nm := sk.get_bone_name(i)
		if nm.find("index") >= 0 or nm.find("thumb") >= 0 or nm.find("middle") >= 0:
			fingers.append(nm)
	print("FINGERS ", ", ".join(fingers))
	for n in found:
		if n is MeshInstance3D:
			var mi: MeshInstance3D = n
			var ab: AABB = mi.mesh.get_aabb()
			print("AABB ", mi.name, " pos=", ab.position, " size=", ab.size, " gpos=", mi.global_position)
	quit()
	return
