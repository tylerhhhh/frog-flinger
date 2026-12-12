extends State

@export var aggro_range := 400.0
@export var chase_state : State 

func physics_update(delta:float) -> void:
	character.velocity = Vector2.ZERO
	var player := character.get_tree().get_first_node_in_group("player") as CharacterBase
	
	if player and character.global_position.distance_to(player.global_position) <= aggro_range:
		machine.request_transition(chase_state)
