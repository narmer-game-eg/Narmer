extends SceneTree
func _init():
	var c: Node3D = load("res://assets/hero/Superhero_Male_FullBody.gltf").instantiate()
	get_root().add_child(c)
	for m in c.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var line := "MESH " + str(mi.name) + " vis=" + str(mi.visible) + " vr_end=" + str(mi.visibility_range_end) + " layers=" + str(mi.layers) + " skinned=" + str(mi.skin != null)
		print(line)
	quit()
