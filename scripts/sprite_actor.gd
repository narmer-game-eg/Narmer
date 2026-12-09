extends Node3D
# a painted figure from the parent's sheet, animated in 2D: it shows his own front, back
# or side drawing depending on where it faces relative to the camera, bobs when it walks,
# and turns by swapping drawings. Flat art: it cannot turn through a true 3D angle.

var views := {}          # "front","back","side" -> Texture2D
var heights := {}        # view -> height in metres of the drawn figure
var side_faces_left := true
var sprite: Sprite3D
var yaw := 0.0           # facing direction in radians (0 = +Z)
var speed := 0.0         # m/s, 0 = standing
var path: Array = []     # world-space waypoints (x, z); loop
var _wp := 0
var _t := 0.0
var _base_y := 0.0

func setup(v: Dictionary, h: Dictionary, left: bool) -> void:
	views = v
	heights = h
	side_faces_left = left
	sprite = Sprite3D.new()
	sprite.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sprite.shaded = false
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.alpha_scissor_threshold = 0.5
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sprite)
	_show("front", false)

func _show(view: String, flip: bool) -> void:
	var tex: Texture2D = views[view]
	sprite.texture = tex
	sprite.pixel_size = float(heights[view]) / float(tex.get_height())
	sprite.position.y = float(heights[view]) * 0.5 + _bob()
	sprite.flip_h = flip

func _bob() -> float:
	return absf(sin(_t * 6.0)) * 0.035 if speed > 0.01 else sin(_t * 1.6) * 0.004

func _process(d: float) -> void:
	if sprite == null:
		return
	_t += d
	if speed > 0.01 and path.size() > 1:
		var tgt: Vector2 = path[_wp]
		var p := Vector2(global_position.x, global_position.z)
		var dir := tgt - p
		if dir.length() < 0.15:
			_wp = (_wp + 1) % path.size()
		else:
			dir = dir.normalized()
			yaw = atan2(dir.x, dir.y)
			global_position += Vector3(dir.x, 0, dir.y) * speed * d
			# stay on the ground
			var space := get_world_3d().direct_space_state
			var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 3, 0), global_position + Vector3(0, -3, 0))
			var hit := space.intersect_ray(q)
			if not hit.is_empty():
				global_position.y = hit.position.y
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var to_cam := cam.global_position - global_position
	to_cam.y = 0
	if to_cam.length() < 0.01:
		return
	to_cam = to_cam.normalized()
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	var facing := fwd.dot(to_cam)          # +1: faces the camera
	var right := Vector3(0, 1, 0).cross(to_cam)   # camera-right in the ground plane
	var side := fwd.dot(right)
	var view := "front"
	var flip := false
	if facing > 0.45:
		view = "front"
	elif facing < -0.45:
		view = "back"
	elif views.has("side"):
		view = "side"
		# the drawing faces screen-left; mirror it when the figure heads screen-right
		flip = (side > 0.0) == side_faces_left
	else:
		view = "front" if facing > 0.0 else "back"
	if not views.has(view):
		view = "front" if views.has("front") else "back"
	_show(view, flip)
	sprite.rotation.z = sin(_t * 6.0) * 0.025 if speed > 0.01 else 0.0
