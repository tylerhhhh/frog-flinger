extends ItemAction

var particles : PackedScene = preload("res://effects/particles/explosion_gore.tscn")

func activate():
	print("ACTIVATED")
	Effects.spawn_effect(particles, player.global_position, get_tree().get_first_node_in_group("effects_container"))
	await get_tree().create_timer(3).timeout
	queue_free()
