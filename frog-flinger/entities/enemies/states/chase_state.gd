class_name EnemyChaseState
extends State

func physics_process(delta: float) -> void:
	var enemy := entity as Enemy
	var player := enemy.get_player()
	if not player:
		return
	
	var to_player := enemy.global_position.direction_to(player.global_position)
	enemy.velocity = to_player * enemy.speed
	enemy.move_and_slide()
	enemy.flip_sprite()
