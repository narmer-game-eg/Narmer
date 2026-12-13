extends RefCounted
# The cast LODs ship with the kilt weighted to the hips alone, so a striding leg walks
# straight through the cloth. This rewrites the kilt's skin weights so the lower it hangs
# the more it follows the leg on that side, and flares the hem a little so the cloth keeps
# its volume instead of reading as a flat apron.

const KILT_TOP := 1.05
const KILT_BOT := 0.52
const LEG_MAX := 0.55
const FLARE := 0.13


static func fix(model: Node3D, lift: float = 0.0, skin_tint: Color = Color(1, 1, 1)) -> void:
	var sk: Skeleton3D = null
	for c in model.find_children("*", "Skeleton3D", true, false):
		sk = c
		break
	if sk == null:
		return
	var ih: int = sk.find_bone("Hips")
	var ihl: int = sk.find_bone("UpperLeg.L")
	var ihr: int = sk.find_bone("UpperLeg.R")
	if ih < 0 or ihl < 0 or ihr < 0:
		return
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var mm: MeshInstance3D = mi
		if mm.mesh == null or mm.skin == null:
			continue
		var src: Mesh = mm.mesh
		var out := ArrayMesh.new()
		var changed := false
		for si in src.get_surface_count():
			var arr: Array = src.surface_get_arrays(si)
			var mat: Material = src.surface_get_material(si)
			var mname: String = mat.resource_name if mat != null else ""
			# only the garment itself: these files also carry little sash and cord strips
			# under a linen name, and compressing those leaves a flap hanging off the dress
			var small_sash: bool = mname.begins_with("linen") and arr[Mesh.ARRAY_VERTEX] != null and arr[Mesh.ARRAY_VERTEX].size() < 80
			if small_sash and lift > 0.0:
				# the priest's hanging sash reads as a flap once the robe is cut to the knee,
				# so on a lifted garment it goes rather than hangs there
				changed = true
				continue
			if mname.begins_with("linen") and arr[Mesh.ARRAY_BONES] != null and arr[Mesh.ARRAY_VERTEX].size() >= 80:
				var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
				var wts: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
				# the hem is wherever this model's cloth actually ends, not a fixed height,
				# because the dresses sit at different lengths in their own files
				var ymin: float = 1e9
				for vv in verts:
					if vv.y < ymin:
						ymin = vv.y
				var ymaxc: float = -1e9
				for vv in verts:
					if vv.y > ymaxc:
						ymaxc = vv.y
				var band: float = minf(0.09, 0.35 * (ymaxc - ymin))
				var yscale: float = 1.0
				var hem_y: float = lift
				if lift > 0.0 and ymin < KILT_TOP - 0.02:
					yscale = clamp((KILT_TOP - lift) / (KILT_TOP - ymin), 0.0, 1.0)
				for vi in verts.size():
					var v: Vector3 = verts[vi]
					if v.y > KILT_TOP:
						continue
					var t: float = clamp((KILT_TOP - v.y) / (KILT_TOP - KILT_BOT), 0.0, 1.0)
					var side: float = clamp(v.x / 0.12, -1.0, 1.0)
					var wleg: float = LEG_MAX * t * t
					var wl: float = wleg * (0.5 + 0.5 * side)
					var wr: float = wleg - wl
					bones[vi * 4 + 0] = ih
					wts[vi * 4 + 0] = 1.0 - wleg
					bones[vi * 4 + 1] = ihl
					wts[vi * 4 + 1] = wl
					bones[vi * 4 + 2] = ihr
					wts[vi * 4 + 2] = wr
					bones[vi * 4 + 3] = 0
					wts[vi * 4 + 3] = 0.0
					# widen the hem across the body only: scaling depth too made the back
					# of the kilt stand out like a bustle
					var f: float = 1.0 + FLARE * t * t
					# an ankle-length dress on this rig reads as a tube with arms coming out
					# of it, so those models get their hem raised toward the knee
					var y: float = v.y
					if lift > 0.0:
						y = KILT_TOP - (KILT_TOP - v.y) * yscale
						# the hem of a long dress is not a level edge in these files, so
						# squeezing it up leaves a ragged wavy bottom. snap the last band
						# flat, which is what a cut tunic hem looks like
						if v.y < ymin + band:
							y = hem_y
						f = 1.0 + (FLARE * 1.45) * t * t
					verts[vi] = Vector3(v.x * f, y, v.z)
				arr[Mesh.ARRAY_VERTEX] = verts
				arr[Mesh.ARRAY_BONES] = bones
				arr[Mesh.ARRAY_WEIGHTS] = wts
				changed = true
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, src.surface_get_format(si))
			if mat != null:
				out.surface_set_material(si, mat)
		if changed:
			mm.mesh = out
	load("res://scripts/face.gd").paint(model, skin_tint)
