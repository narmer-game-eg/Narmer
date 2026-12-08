extends Node3D

var speed := 1.0
var dir := 1.0
var figure: Node3D
var phase := 0.0
var z_min := -67.0
var z_max := -24.0

func _process(delta: float) -> void:
	phase += delta * 2.6
	position.z += dir * speed * delta
	if position.z > z_max:
		position.z = z_max
		dir = -1.0
	elif position.z < z_min:
		position.z = z_min
		dir = 1.0
	rotation.y = 0.0 if dir < 0.0 else PI
	if figure != null:
		figure.position.y = absf(sin(phase)) * 0.05
		figure.rotation.z = sin(phase) * 0.035
