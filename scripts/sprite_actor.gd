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
var _view := "front"
var _flip := false
var _turn := -1.0       # seconds into a turn, -1 when not turning
var _want_view := "front"
var _want_flip := false
var _face_yaw := 0.0    # smoothed facing
var pause := 0.0        # seconds left standing at a waypoint
var _stride := 0.0
var wander := 0.0       # >0: strolls a short loop at this speed with pauses
const TURN_TIME := 0.22

# split heights (fraction of the drawing, from the top) below which the figure is cut into two
# separate leg pieces that swing from the hip: kilted figures at the kilt hem, robed ones low
const SPLIT := {"citizen": 0.62, "guard": 0.64, "pharaoh": 0.60, "servant": 0.74, "official": 0.80, "lady": 0.80}
var tag := ""
var cheer := false
var _last_pos := Vector3.ZERO
var _still := 0.0
var _walking := false
var rig: Node3D
var legs: Array = []      # [pivot, sprite] x2
var split_frac := 0.62

func setup(v: Dictionary, h: Dictionary, left: bool, t: String = "") -> void:
	views = v
	heights = h
	side_faces_left = left
	tag = t
	split_frac = float(SPLIT.get(t, 0.62))
	rig = Node3D.new()
	add_child(rig)
	sprite = _mk_sprite()
	rig.add_child(sprite)
	for i in 2:
		var pv := Node3D.new()
		rig.add_child(pv)
		var ls := _mk_sprite()
		pv.add_child(ls)
		legs.append([pv, ls])
	_apply("front", false, 1.0)

func _mk_sprite() -> Sprite3D:
	var sp := Sprite3D.new()
	sp.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	sp.shaded = false
	sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sp.alpha_scissor_threshold = 0.5
	sp.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sp.region_enabled = true
	return sp

func _apply(view: String, flip: bool, xs: float) -> void:
	var tex: Texture2D = views[view]
	var h: float = float(heights[view])
	var W := float(tex.get_width())
	var H := float(tex.get_height())
	var ps := h / H
	var sp_px := roundf(H * split_frac)
	var moving := _walking
	var bob := 0.0
	var squash := 1.0
	var roll := 0.0
	var ph := float(get_instance_id() % 11)
	var swing := 0.0
	var lift := [0.0, 0.0]
	var xoff := 0.0
	if moving:
		var side := view == "side"
		bob = absf(sin(_stride)) * (0.03 if side else 0.02)
		roll = sin(_stride) * 0.012
		swing = 0.5 if side else 0.10
		var l := sin(_stride)
		lift = [maxf(0.0, l) * (0.05 if side else 0.085), maxf(0.0, -l) * (0.05 if side else 0.085)]
		xoff = 0.0
	else:
		squash = 1.0 + sin(_t * 2.1 + ph) * 0.010
		roll = sin(_t * 0.9 + ph) * 0.02
		bob = maxf(0.0, sin(_t * 0.55 + ph * 1.7)) * maxf(0.0, sin(_t * 3.1 + ph)) * 0.03
		xoff = sin(_t * 0.9 + ph) * 0.06
		if cheer:
			# glad: bouncing on the spot, arms of the drawing swaying
			bob = absf(sin(_t * 6.0 + ph)) * 0.14
			roll = sin(_t * 6.0 + ph) * 0.05
			lift = [absf(sin(_t * 6.0 + ph)) * 0.05, absf(sin(_t * 6.0 + ph)) * 0.05]
	rig.scale = Vector3(xs, 1.0, 1.0)
	rig.position = Vector3(xoff, bob, 0.0)
	# the upper body: the drawing above the split
	sprite.texture = tex
	sprite.pixel_size = ps
	sprite.region_rect = Rect2(0, 0, W, sp_px + 2.0)
	sprite.flip_h = flip
	sprite.offset = Vector2.ZERO
	sprite.position = Vector3(0, (H - (sp_px + 2.0) * 0.5) * ps * squash, 0)
	sprite.rotation.z = roll
	# the legs: two halves of the drawing below the split, each hinged at its hip
	var lh := H - sp_px
	for i in 2:
		var pv: Node3D = legs[i][0]
		var ls: Sprite3D = legs[i][1]
		var x0 := 0.0 if i == 0 else W * 0.5
		ls.texture = tex
		ls.pixel_size = ps
		ls.region_rect = Rect2(x0, sp_px, W * 0.5, lh)
		ls.flip_h = flip
		ls.offset = Vector2(0, -lh * 0.5)
		var cx := ((x0 + W * 0.25) - W * 0.5) * ps * (-1.0 if flip else 1.0)
		pv.position = Vector3(cx, lh * ps + float(lift[i]), 0.001)
		var dir := 1.0 if i == 0 else -1.0
		pv.rotation.z = swing * sin(_stride) * dir * (-1.0 if view != "side" else 1.0)
		if not moving:
			pv.rotation.z = 0.0

func _process(d: float) -> void:
	if sprite == null:
		return
	_t += d
	var moving := false
	if speed > 0.01 and path.size() > 1:
		if pause > 0.0:
			pause -= d
		else:
			var tgt: Vector2 = path[_wp]
			var p := Vector2(global_position.x, global_position.z)
			var dir := tgt - p
			if dir.length() < 0.12:
				_wp = (_wp + 1) % path.size()
				if wander > 0.0:
					pause = 1.6 + float(_wp) * 0.5
			else:
				dir = dir.normalized()
				yaw = lerp_angle(yaw, atan2(dir.x, dir.y), clampf(d * 6.0, 0.0, 1.0))
				var sp := speed * clampf(1.0 - absf(angle_difference(yaw, atan2(dir.x, dir.y))) * 0.6, 0.2, 1.0)
				global_position += Vector3(dir.x, 0, dir.y) * sp * d
				moving = true
				var space := get_world_3d().direct_space_state
				var q := PhysicsRayQueryParameters3D.create(global_position + Vector3(0, 3, 0), global_position + Vector3(0, -3, 0))
				var hit := space.intersect_ray(q)
				if not hit.is_empty():
					global_position.y = hit.position.y
	# feet follow the ground: one step (half a cycle) per 0.62 m actually covered, so nobody slides
	var moved := (global_position - _last_pos).length()
	_last_pos = global_position
	if d > 0.0 and moved / d > 0.08 and moved / d < 6.0:
		_stride += moved * PI / 0.62
		_still = 0.0
		_walking = true
	else:
		_still += d
		if _still > 0.12:
			_walking = false
	if not _walking:
		# settle the step so a stopped figure stands on both feet
		_stride = roundf(_stride / PI) * PI
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var to_cam := cam.global_position - global_position
	to_cam.y = 0
	if to_cam.length() < 0.01:
		return
	to_cam = to_cam.normalized()
	rig.rotation.y = atan2(to_cam.x, to_cam.z)
	var fwd := Vector3(sin(yaw), 0, cos(yaw))
	var facing := fwd.dot(to_cam)
	var right := Vector3(0, 1, 0).cross(to_cam)
	var side := fwd.dot(right)
	var want := "front"
	var wflip := false
	# hysteresis so a figure at a view boundary does not flicker between drawings
	var hi := 0.45 if _view != "front" else 0.30
	var lo := -0.45 if _view != "back" else -0.30
	if facing > hi:
		want = "front"
	elif facing < lo:
		want = "back"
	elif views.has("side"):
		want = "side"
		wflip = (side > 0.0) == side_faces_left
	else:
		want = "front" if facing > 0.0 else "back"
	if not views.has(want):
		want = "front" if views.has("front") else "back"
	if want != _view or (want == "side" and wflip != _flip):
		if _turn < 0.0:
			_turn = 0.0
			_want_view = want
			_want_flip = wflip
	var xs := 1.0
	if _turn >= 0.0:
		_turn += d
		var k := _turn / TURN_TIME
		if k >= 1.0:
			_turn = -1.0
		else:
			# the figure narrows to an edge-on sliver, swaps drawings, and widens
			xs = 0.14 + 0.86 * absf(k * 2.0 - 1.0)
			if k >= 0.5 and (_view != _want_view or _flip != _want_flip):
				_view = _want_view
				_flip = _want_flip
	_apply(_view, _flip, xs)
