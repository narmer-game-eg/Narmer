extends Node3D

# a little life in a static figure: a slow weight shift and a breath

var phase := 0.0
var amp := 0.022
var figure: Node3D

func _ready() -> void:
	phase = randf() * TAU

func _process(delta: float) -> void:
	phase += delta * 1.35
	if figure != null:
		figure.rotation.z = sin(phase) * amp
		figure.position.y = sin(phase * 2.0) * 0.009
