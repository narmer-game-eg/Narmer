extends Node
# The father: elderly, dying, thin, in a pleated white wrap, leaning on a wooden staff.
# Built on the same base body as the king so the two read as the same world.

static func build(skel: Skeleton3D, body: Node = null) -> Dictionary:
	var w := {"regalia": true, "crown": null, "mace": null}
	var R = load("res://scripts/regalia.gd")
	var cloth: StandardMaterial3D = R._linen().duplicate()
	cloth.albedo_color = Color(0.80, 0.78, 0.72)
	cloth.roughness = 0.96
	var white_hair := StandardMaterial3D.new()
	white_hair.albedo_color = Color(0.88, 0.87, 0.82)
	white_hair.roughness = 0.96
	white_hair.cull_mode = BaseMaterial3D.CULL_DISABLED
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.27, 0.18, 0.10)
	wood.roughness = 0.88

	if body != null:
		body.scale = body.scale * Vector3(0.80, 0.96, 0.80)
		body.rotation_degrees.x = 5.0

	var torso: Node3D = R._mount(skel, "mixamorig_Spine1", Transform3D(Basis.IDENTITY, Vector3.ZERO))
	if torso != null:
		var wrap := [
			Vector2(0.108, 1.600), Vector2(0.185, 1.572), Vector2(0.228, 1.530),
			Vector2(0.240, 1.470), Vector2(0.236, 1.400), Vector2(0.230, 1.330),
			Vector2(0.228, 1.260), Vector2(0.232, 1.180), Vector2(0.240, 1.100),
			Vector2(0.250, 1.020), Vector2(0.262, 0.940), Vector2(0.276, 0.860),
			Vector2(0.292, 0.780), Vector2(0.306, 0.700), Vector2(0.314, 0.640),
		]
		R._add_mesh(torso, R._lathe(wrap, 0.0, TAU, 72, cloth, 1.0, 0.105, 22), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.90))
		var cape := [
			Vector2(0.120, 1.592), Vector2(0.210, 1.556), Vector2(0.258, 1.510),
			Vector2(0.250, 1.450), Vector2(0.248, 1.380), Vector2(0.244, 1.310),
			Vector2(0.256, 1.255),
		]
		R._add_mesh(torso, R._lathe(cape, 0.0, TAU, 64, cloth, 1.0, 0.115, 14), cloth, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.90))
	var head: Node3D = R._mount(skel, "mixamorig_Head", Transform3D(Basis.IDENTITY, Vector3.ZERO))
	if head != null:
		var beard := [
			Vector2(0.074, 1.672), Vector2(0.080, 1.650), Vector2(0.079, 1.628),
			Vector2(0.072, 1.606), Vector2(0.062, 1.586), Vector2(0.050, 1.568),
			Vector2(0.036, 1.554), Vector2(0.020, 1.544), Vector2(0.0, 1.538),
		]
		R._add_mesh(head, R._lathe(beard, deg_to_rad(-96.0), deg_to_rad(96.0), 34, white_hair, 1.0, 0.030, 9), white_hair, Vector3(0, 0, 0.030), Vector3.ZERO, Vector3(1.0, 1.0, 0.98))
		var mo := BoxMesh.new()
		mo.size = Vector3(0.070, 0.018, 0.024)
		R._add_mesh(head, mo, white_hair, Vector3(0, 1.700, 0.072), Vector3.ZERO, Vector3.ONE)
		var hair_band := [
			Vector2(0.086, 1.660), Vector2(0.098, 1.700), Vector2(0.100, 1.745),
			Vector2(0.092, 1.778), Vector2(0.070, 1.802),
		]
		R._add_mesh(head, R._lathe(hair_band, deg_to_rad(68.0), deg_to_rad(292.0), 36, white_hair, 1.0, 0.022, 11), white_hair, Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 1.0))

	var hips: Node3D = R._mount(skel, "mixamorig_Hips", Transform3D(Basis.IDENTITY, Vector3.ZERO))
	if hips != null:
		var staff := CylinderMesh.new()
		staff.top_radius = 0.019
		staff.bottom_radius = 0.024
		staff.height = 1.30
		staff.radial_segments = 12
		R._add_mesh(hips, staff, wood, Vector3(-0.255, 0.65, 0.075), Vector3(0, 0, -3.0), Vector3.ONE)
		var knob := SphereMesh.new()
		knob.radius = 0.030
		knob.height = 0.055
		R._add_mesh(hips, knob, wood, Vector3(-0.255, 1.295, 0.075), Vector3.ZERO, Vector3.ONE)
	return w
