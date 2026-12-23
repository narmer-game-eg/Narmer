extends RefCounted
# Static batching: the buildings are hundreds of separate MeshInstance3D nodes, and each
# one is a draw call. This merges every static, plain-material mesh into one mesh per
# material, so the architecture costs a handful of calls instead of a thousand.

const SKIP_PREFIX := ["Walker_", "RigNpc_", "RigCast_", "Cast_", "Rig_", "Player", "HUD", "Camera",
	# the deathbed chamber is built above the palace gate and hidden until chapter 1 calls for
	# it. Baking it into the static batch made it permanent: a 5.8 m dark brown wall stood over
	# the gate in every courtyard frame, and no amount of hiding the node could remove it
	"Deathbed"]
# a late pass runs once the chapter props exist. anything that has to keep moving stays out of
# it: a door that opens, a flame, a swinging cloth, a cart wheel, a marker that is placed later
const MOVER_PREFIX := ["Door", "Gate", "Flame", "Fire", "Torch", "Brazier", "Sway", "Cloth",
	"Wheel", "Cart", "Boat", "Ship", "Marker", "Pouch", "Sack", "Bird", "Flag", "Rope"]
static var movers_kept: Array = []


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


static func _mat_key(m: StandardMaterial3D) -> String:
	# two materials that would draw the same thing share a key, so a prop that made its own
	# copy of the stone material still merges with the wall it stands against
	var parts := PackedStringArray()
	parts.append(str(m.albedo_color))
	parts.append(str(m.albedo_texture.get_instance_id()) if m.albedo_texture != null else "0")
	parts.append(str(m.normal_texture.get_instance_id()) if m.normal_texture != null else "0")
	parts.append(str(m.roughness_texture.get_instance_id()) if m.roughness_texture != null else "0")
	parts.append(str(m.uv1_scale))
	parts.append(str(m.uv1_triplanar))
	parts.append(str(m.normal_enabled))
	parts.append(str(m.specular_mode))
	parts.append(str(m.shading_mode))
	parts.append(str(m.cull_mode))
	parts.append(str(m.vertex_color_use_as_albedo))
	return "|".join(parts)


static func batch(level: Node3D, late: bool = false) -> Dictionary:
	# one merged mesh per material, taken surface by surface: a prop built from several
	# materials is split and each of its surfaces joins the batch for its own material.
	# Transparent materials are left alone because merging them breaks their draw order.
	var groups := {}
	var nodes := level.find_children("*", "MeshInstance3D", true, false)
	var surfaces_seen := 0
	for n in nodes:
		var mi: MeshInstance3D = n
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		if _skipped(mi, level):
			continue
		if late:
			# a script anywhere up the chain means something drives this prop, and a prop that
			# is driven must not be baked: keep it, and say why it was kept
			var mover := ""
			var c: Node = mi
			while c != null and c != level:
				var nm2: String = c.name
				for mp in MOVER_PREFIX:
					if nm2.begins_with(mp):
						mover = "name:" + mp
						break
				if mover == "" and c.get_script() != null:
					mover = "script:" + String(c.get_script().resource_path).get_file()
				if mover != "":
					break
				c = c.get_parent()
			if mover != "":
				movers_kept.append([mi.name, mover])
				continue
		for si in mi.mesh.get_surface_count():
			surfaces_seen += 1
			var mat: Material = mi.get_active_material(si)
			if mat == null:
				mat = mi.mesh.surface_get_material(si)
			if mat == null or not (mat is StandardMaterial3D):
				continue
			var sm := mat as StandardMaterial3D
			if sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			var key := _mat_key(sm)
			if not groups.has(key):
				groups[key] = {"mat": sm, "items": []}
			groups[key]["items"].append([mi, si])
	var merged := 0
	var hidden := 0
	var inv: Transform3D = level.global_transform.affine_inverse()
	for key in groups:
		var items: Array = groups[key]["items"]
		if items.size() < 2:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for pair in items:
			var mi: MeshInstance3D = pair[0]
			st.append_from(mi.mesh, int(pair[1]), inv * mi.global_transform)
		st.set_material(groups[key]["mat"])
		var mesh: ArrayMesh = st.commit()
		if mesh == null:
			continue
		var out := MeshInstance3D.new()
		out.name = "Batch_%d" % merged
		out.mesh = mesh
		level.add_child(out)
		merged += 1
		for pair in items:
			(pair[0] as MeshInstance3D).visible = false
			hidden += 1
	return {"batches": merged, "hidden": hidden, "groups": groups.size(), "surfaces": surfaces_seen}
