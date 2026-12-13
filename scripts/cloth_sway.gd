extends Node3D
# a hem with a little life: the linen swings a few degrees on the stride and rolls slightly
# side to side, so a walking body does not carry a rigid cone around with it

var t := 0.0
var base := Basis.IDENTITY
var swing := 0.055
var roll := 0.035

func _ready() -> void:
	base = transform.basis
	t = randf() * TAU

func _process(delta: float) -> void:
	t += delta * 6.2
	var e := base.get_euler()
	rotation = Vector3(e.x + sin(t) * swing, e.y, e.z + sin(t * 0.5 + 1.1) * roll)
