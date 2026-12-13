extends RefCounted
# Static batching: the buildings are hundreds of separate MeshInstance3D nodes, and each
# one is a draw call. This merges every static, plain-material mesh into one mesh per
# material, so the architecture costs a handful of calls instead of a thousand.

const SKIP_PREFIX := ["Walker_", "RigNpc_", "RigCast_", "Cast_", "Rig_", "Player", "HUD", "Camera"]


static func _skipped(n: Node, level: Node3D) -> bool:
	# skinned meshes move on a skeleton and cannot be baked into a static batch
	var mi := n as MeshInstance3D
	if mi != null and mi.skin != null:
		return true
	# a script on a parent used to rule a node out. that was too broad: hundreds of ordinary
	# static props hang under scripted containers, so only the known movers are skipped now
	var c: Node = n
	while c != null and c != level:
		var nm: String = c.name
		for p in SKIP_PREFIX:
			if nm.begins_with(p):
				return true
		c = c.get_parent()
	return false


static func batch(level: Node3D) -> Dictionary:
	var groups := {}
	var nodes := level.find_children("*", "MeshInstance3D", true, false)
	for n in nodes:
		var mi: MeshInstance3D = n
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		if _skipped(mi, level):
			continue
		var mat: Material = mi.material_override
		if mat == null and mi.mesh.get_surface_count() > 0:
			mat = mi.mesh.surface_get_material(0)
		if mat == null or not (mat is StandardMaterial3D):
			continue
		# only single-surface meshes: a merged multi-surface mesh would need one material
		# per surface, which is the thing we are trying to remove
		if mi.mesh.get_surface_count() != 1:
			continue
		var key: int = mat.get_instance_id()
		if not groups.has(key):
			groups[key] = {"mat": mat, "items": []}
		groups[key]["items"].append(mi)
	var merged := 0
	var hidden := 0
	var inv: Transform3D = level.global_transform.affine_inverse()
	for key in groups:
		var items: Array = groups[key]["items"]
		if items.size() < 2:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for mi in items:
			st.append_from((mi as MeshInstance3D).mesh, 0, inv * (mi as MeshInstance3D).global_transform)
		st.set_material(groups[key]["mat"])
		var mesh: ArrayMesh = st.commit()
		if mesh == null:
			continue
		var out := MeshInstance3D.new()
		out.name = "Batch_%d" % merged
		out.mesh = mesh
		level.add_child(out)
		merged += 1
		for mi in items:
			(mi as MeshInstance3D).visible = false
			hidden += 1
	return {"batches": merged, "hidden": hidden, "groups": groups.size()}
