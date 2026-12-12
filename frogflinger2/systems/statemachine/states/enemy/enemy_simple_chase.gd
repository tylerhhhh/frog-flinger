extends State

@export var speed := 150.0
@export var attack_range := 60.0
@export var aggro_range := 400.0

@export var idle_state : State
@export var attack_state : State

func enter() -> void:
	character.play_animation("moving")

func physics_update(delta:float) -> void:
	var player := character.get_tree().get_first_node_in_group("player") as CharacterBase
	if player == null:
		character.velocity = Vector2.ZERO
		return
	
	var dist := character.global_position.distance_to(player.global_position)
	
	if dist > aggro_range * 1.5:
		machine.request_transition(idle_state)
		return
	
	if not player.is_launched() and dist <= attack_range:
		machine.request_transition(attack_state)
		return
	
	character.velocity = (player.global_position - character.global_position).normalized() * speed
