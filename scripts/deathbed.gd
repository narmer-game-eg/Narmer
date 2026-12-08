extends Node3D
# The king's chamber where his father lies dying: a small mud-brick room off the
# court, one lamp over the bed, the rest black. Built at run time so the player can
# walk in from the court and find it, rather than only existing in a capture rig.

const LIE_Y := 0.605
const LIE_Z := -0.10
const BZ := -0.24

func _ready() -> void:
	_build_room()
	_build_bed()
	_build_figure()
	_build_furniture()
	_build_lamp()

func _box(size: Vector3, col: Color, pos: Vector3, rough: float = 0.95) -> void:
	var m := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	m.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = rough
	# the room is a shell of thin boxes seen from inside: without this the inner
	# faces are culled and the court wall behind shows through the walls
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	m.position = pos
	add_child(m)

func _solid(size: Vector3, pos: Vector3) -> void:
	var b := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	c.shape = s
	b.add_child(c)
	b.position = pos
	add_child(b)


func _build_room() -> void:
	var mud := Color(0.045, 0.034, 0.024)
	var wood := Color(0.055, 0.034, 0.020)
	_box(Vector3(6.0, 0.2, 6.0), mud, Vector3(0, 0.10, 0))
	_box(Vector3(6.0, 3.0, 0.2), mud, Vector3(0, 1.7, -2.9))
	_box(Vector3(0.2, 3.0, 6.0), mud, Vector3(-2.9, 1.7, 0))
	_box(Vector3(6.0, 3.0, 0.2), mud, Vector3(0, 1.7, 2.9))
	# the courtyard side, with a doorway you walk in through, beside the bed
	_box(Vector3(0.2, 3.0, 2.1), mud, Vector3(2.9, 1.7, -1.95))
	_box(Vector3(0.2, 3.0, 2.1), mud, Vector3(2.9, 1.7, 1.95))
	_box(Vector3(0.2, 1.1, 1.8), mud, Vector3(2.9, 2.45, 0))
	_box(Vector3(6.0, 0.2, 6.0), wood, Vector3(0, 3.2, 0))
	# the room is a real room: its shell stops the player
	_solid(Vector3(6.0, 0.2, 6.0), Vector3(0, 0.10, 0))
	_solid(Vector3(6.0, 3.0, 0.2), Vector3(0, 1.7, -2.9))
	_solid(Vector3(0.2, 3.0, 6.0), Vector3(-2.9, 1.7, 0))
	_solid(Vector3(6.0, 3.0, 0.2), Vector3(0, 1.7, 2.9))
	_solid(Vector3(0.2, 3.0, 2.1), Vector3(2.9, 1.7, -1.95))
	_solid(Vector3(0.2, 3.0, 2.1), Vector3(2.9, 1.7, 1.95))
	_solid(Vector3(0.2, 1.1, 1.8), Vector3(2.9, 2.45, 0))
	# a stone threshold at the doorway, sloping from the court floor up into the room
	var th := MeshInstance3D.new()
	var tb := BoxMesh.new()
	tb.size = Vector3(0.95, 0.05, 1.8)
	th.mesh = tb
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.20, 0.19, 0.17)
	tmat.roughness = 0.95
	th.material_override = tmat
	th.position = Vector3(3.25, 0.155, 0)
	th.rotation_degrees = Vector3(0, 0, -5.5)
	add_child(th)
	var thb := StaticBody3D.new()
	var thc := CollisionShape3D.new()
	var ths := BoxShape3D.new()
	ths.size = Vector3(0.95, 0.05, 1.8)
	thc.shape = ths
	thb.add_child(thc)
	thb.position = th.position
	thb.rotation_degrees = Vector3(0, 0, -5.5)
	add_child(thb)

func _build_bed() -> void:
	var wood := Color(0.055, 0.034, 0.020)
	var bz := BZ
	for sx in [-0.55, 0.55]:
		for sz in [bz - 0.98, bz + 0.98]:
			_box(Vector3(0.08, 0.42, 0.08), wood, Vector3(sx, 0.21, sz))
	_box(Vector3(0.07, 0.10, 2.10), wood, Vector3(-0.58, 0.47, bz))
	_box(Vector3(0.07, 0.10, 2.10), wood, Vector3(0.58, 0.47, bz))
	_box(Vector3(1.22, 0.10, 0.07), wood, Vector3(0, 0.47, bz - 1.04))
	_box(Vector3(1.22, 0.10, 0.07), wood, Vector3(0, 0.47, bz + 1.04))
	_box(Vector3(1.24, 0.66, 0.08), wood, Vector3(0, 0.78, bz - 1.10))
	_box(Vector3(1.10, 0.18, 2.00), Color(0.24, 0.23, 0.20), Vector3(0, 0.41, bz))
	var pil := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.height = 0.46
	cyl.top_radius = 0.048
	cyl.bottom_radius = 0.048
	cyl.radial_segments = 20
	pil.mesh = cyl
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.44, 0.42, 0.37)
	pmat.roughness = 0.95
	pil.material_override = pmat
	pil.rotation_degrees = Vector3(0, 0, 90)
	pil.position = Vector3(0, 0.520, -0.94)
	add_child(pil)

func _build_figure() -> void:
	var lie := Transform3D(Basis(Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)), Vector3(0, LIE_Y, LIE_Z))
	var skin := StandardMaterial3D.new()
	skin.vertex_color_use_as_albedo = false
	skin.albedo_color = Color(0.62, 0.45, 0.33)
	skin.roughness = 0.78
	var body := MeshInstance3D.new()
	body.mesh = load("res://assets/father/mh_torso_cut.obj")
	body.material_override = skin
	body.transform = lie
	add_child(body)
	var cl := MeshInstance3D.new()
	cl.mesh = load("res://assets/father/mh_nemes.obj")
	var cm := StandardMaterial3D.new()
	# one plain pale cloth. no bands, no stripes: at game distance the headcloth
	# only has to read as a warm off-white shape that takes the lamp like the sheet.
	cm.albedo_color = Color(0.615, 0.585, 0.525)
	cm.roughness = 0.95
	cm.cull_mode = BaseMaterial3D.CULL_DISABLED
	cl.material_override = cm
	cl.transform = lie
	add_child(cl)
	var bd := MeshInstance3D.new()
	bd.mesh = load("res://assets/father/mh_beard.obj")
	var bm := StandardMaterial3D.new()
	bm.vertex_color_use_as_albedo = false
	bm.albedo_texture = load("res://assets/father/T_BeardStrands.png")
	bm.roughness = 0.95
	bm.cull_mode = BaseMaterial3D.CULL_DISABLED
	bd.material_override = bm
	bd.transform = lie
	add_child(bd)
	var sheet := MeshInstance3D.new()
	sheet.mesh = load("res://assets/father/bed_cloth.obj")
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.46, 0.44, 0.39)
	smat.roughness = 0.97
	smat.cull_mode = BaseMaterial3D.CULL_DISABLED
	sheet.material_override = smat
	add_child(sheet)

func _build_furniture() -> void:
	var wood := Color(0.055, 0.034, 0.020)
	var clay := Color(0.30, 0.17, 0.10)
	# a low chest at the foot of the bed, to give the room a human scale
	_box(Vector3(0.60, 0.34, 0.38), wood, Vector3(0.0, 0.17, 1.42))
	_box(Vector3(0.64, 0.05, 0.42), wood, Vector3(0.0, 0.36, 1.42))
	_box(Vector3(0.62, 0.03, 0.40), Color(0.55, 0.42, 0.18), Vector3(0.0, 0.33, 1.42))
	# the lamp itself: a tall clay stand with a bowl of oil, so the light has a source
	_box(Vector3(0.06, 1.00, 0.06), clay, Vector3(0.86, 0.50, -0.86))
	_box(Vector3(0.22, 0.03, 0.22), clay, Vector3(0.86, 0.02, -0.86))
	var bowl := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.height = 0.09
	cyl.top_radius = 0.085
	cyl.bottom_radius = 0.055
	cyl.radial_segments = 16
	bowl.mesh = cyl
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = clay
	bmat.roughness = 0.9
	bowl.material_override = bmat
	bowl.position = Vector3(0.86, 1.02, -0.86)
	add_child(bowl)
	var flame := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.032
	sph.height = 0.075
	flame.mesh = sph
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(1.0, 0.82, 0.45)
	fmat.emission_enabled = true
	fmat.emission = Color(1.0, 0.66, 0.28)
	fmat.emission_energy_multiplier = 2.2
	flame.material_override = fmat
	flame.position = Vector3(0.86, 1.08, -0.86)
	add_child(flame)


func _build_lamp() -> void:
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.70, 0.42)
	lamp.light_energy = 1.02
	lamp.omni_range = 4.6
	lamp.omni_attenuation = 0.95
	lamp.shadow_enabled = true
	lamp.set("shadow_blur", 2.0)
	lamp.light_specular = 0.15
	add_child(lamp)
	lamp.position = Vector3(0.86, 1.06, -0.86)
	var fill := OmniLight3D.new()
	fill.light_color = Color(0.50, 0.62, 0.85)
	fill.light_energy = 0.14
	fill.omni_range = 3.6
	add_child(fill)
	fill.position = Vector3(2.30, 1.75, 0.00)
