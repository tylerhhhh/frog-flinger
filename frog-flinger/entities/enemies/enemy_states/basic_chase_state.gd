class_name BasicChaseState
extends State

func enter() -> void:
	var enemy := entity as EnemyBase
	enemy.sprite.play("moving")

func physics_process(delta: float) -> void:
	var enemy := entity as EnemyBase
	var player := enemy.get_player()
	if not player:
		return
	
	var seperate := Vector2.ZERO
	for other in enemy.neighbors:
		if other == enemy:
			continue
		var dist := enemy.global_position.distance_to(other.global_position)
		var threshold: float = enemy.neighbor_radius + other.neighbor_radius
		if dist < threshold:
			var push_dir := enemy.global_position.direction_to(other.global_position)
			seperate -= push_dir * (threshold - dist) / threshold
	
	enemy.velocity = (enemy.direction_to_entity(player) + seperate * 2).normalized() * enemy.speed
