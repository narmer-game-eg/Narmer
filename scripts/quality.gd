extends RefCounted

# One place that decides what "low / medium / high" actually means, so the menu, the
# performance probe and any future in-game toggle all change the same things.

static func _blobs(world: Node3D, level: int) -> void:
	# the soft contact shadows under props are their own meshes, one draw call each. on the
	# phone level the sun casts no shadow at all, so they buy nothing and go.
	# the contact blobs stay on at every level: with no sun shadow on the phone they are the
	# only thing that plants a character on the ground, and a floating figure costs more than
	# 33 draw calls
	var on := true
	for n in world.find_children("*", "MeshInstance3D", true, false):
		var sc = n.get_script()
		if sc != null and String(sc.resource_path).ends_with("blob.gd"):
			(n as MeshInstance3D).visible = on


static func _crowd(world: Node3D, level: int) -> void:
	# the crowd is the biggest lever on a 2 GB phone: cap the skinned characters and let
	# the rest stand in as painted quads
	if world.has_method("apply_crowd_budget"):
		world.apply_crowd_budget(level)


static func _env(world: Node3D) -> Environment:
	for c in world.get_children():
		if c is WorldEnvironment:
			return (c as WorldEnvironment).environment
	return null

static func _lights(world: Node3D, on: bool) -> void:
	for n in world.find_children("*", "OmniLight3D", true, false):
		(n as OmniLight3D).visible = on
	for n in world.find_children("*", "SpotLight3D", true, false):
		(n as SpotLight3D).visible = on

static func apply(world: Node3D, level: int) -> void:
	_crowd(world, level)
	_blobs(world, level)
	var vp := world.get_viewport()
	var env := _env(world)
	var sun: DirectionalLight3D = world.get("sun")
	match level:
		0:
			# low: built for a 2 GB phone. Render fewer pixels, no dynamic shadows at all,
			# no fire lights, no glow, no fog. Fog is the expensive one because it runs per pixel.
			vp.msaa_3d = Viewport.MSAA_DISABLED
			# half resolution: a quarter of the pixels the phone would otherwise fill. on a
			# weak GPU that is worth more than a hundred draw calls, and a soft image that
			# runs beats a sharp one that stutters
			vp.scaling_3d_scale = 0.5
			vp.use_taa = false
			RenderingServer.directional_shadow_atlas_set_size(1024, true)
			if sun != null:
				sun.shadow_enabled = false
				sun.directional_shadow_max_distance = 24.0
			_lights(world, false)
			if env != null:
				env.glow_enabled = false
				env.ssao_enabled = false
				env.fog_enabled = false
		1:
			# medium: shadows back, but short range and a small atlas; half-resolution scale
			vp.msaa_3d = Viewport.MSAA_2X
			vp.scaling_3d_scale = 0.85
			RenderingServer.directional_shadow_atlas_set_size(2048, true)
			if sun != null:
				sun.shadow_enabled = true
				sun.directional_shadow_max_distance = 36.0
			_lights(world, true)
			if env != null:
				env.glow_enabled = false
				env.ssao_enabled = false
				env.fog_enabled = true
				env.fog_density = 0.0042
		_:
			# high: what the desktop build has always looked like
			vp.msaa_3d = Viewport.MSAA_4X
			vp.scaling_3d_scale = 1.0
			RenderingServer.directional_shadow_atlas_set_size(4096, true)
			if sun != null:
				sun.shadow_enabled = true
				sun.directional_shadow_max_distance = 80.0
			_lights(world, true)
			if env != null:
				env.glow_enabled = true
				env.ssao_enabled = true
				env.fog_enabled = true
				env.fog_density = 0.0042
