extends Node
# One fight, as an object: who is in it, how many are still standing, what happens when the
# player wins, and what happens when the player loses.
#
# Losing restarts the fight with everyone back on their feet rather than freezing the game,
# because a fight you cannot lose is not a fight, and a fight that ends in a dead screen with no
# way back is worse than one you cannot lose.

var world: Node3D
var spots: Array = []
var enemies: Array = []
var alive := 0
var won := false

func setup(w: Node3D, list: Array) -> void:
	world = w
	spots = list
	spawn_all()

func spawn_all() -> void:
	for e in enemies:
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear()
	for p in spots:
		var e := CharacterBody3D.new()
		e.set_script(load("res://scripts/enemy.gd"))
		world.add_child(e)
		e.setup(world, p, 0.0)
		enemies.append(e)
	alive = enemies.size()
	won = false
	print("ENCOUNTER spawn=", alive)

func on_enemy_died(e) -> void:
	alive = maxi(alive - 1, 0)
	print("ENCOUNTER alive=", alive)
	if alive == 0 and not won:
		won = true
		print("ENCOUNTER WON")

func on_player_died(p) -> void:
	if won:
		return
	print("ENCOUNTER LOST, restarting")
	await get_tree().create_timer(2.6).timeout
	spawn_all()
