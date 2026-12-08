extends MeshInstance3D
# a soft contact shadow that sits on the ground under a moving figure.
# the compatibility renderer has no SSAO, so figures read as pasted on the paving
# without this: a dark soft disc under each one gives the feet weight.
# the ground height is found by a downward ray every few frames, so the disc follows
# the paving, the dais steps and the street instead of assuming y = 0.

var target: Node3D
var radius := 0.5
var y_offset := 0.0
var _ground_y := -999.0
var _tick := 0

func _ready() -> void:
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _process(_d: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	_tick += 1
	if _tick % 4 == 1 or _ground_y < -900.0:
		var from: Vector3 = target.global_position + Vector3(0, 1.0, 0)
		var q := PhysicsRayQueryParameters3D.create(from, from + Vector3(0, -7.0, 0))
		q.collide_with_areas = false
		if target is CollisionObject3D:
			q.exclude = [target.get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(q)
		if hit.size() > 0:
			_ground_y = hit["position"].y
	var p: Vector3 = target.global_position
	# street figures stand where no collider was laid down; fall back to their own height
	var gy: float = _ground_y if _ground_y > -900.0 else p.y
	var h: float = maxf(0.0, p.y - y_offset - gy)
	var k: float = clampf(1.0 - h * 0.18, 0.55, 1.0)
	global_position = Vector3(p.x, gy + 0.02, p.z)
	scale = Vector3(radius * 2.0 * k, 1.0, radius * 2.0 * k)

