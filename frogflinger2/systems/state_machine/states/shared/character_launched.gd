class_name CharacterLaunched
extends State

func enter() -> void:
	character.play_animation("launched")

func physics_update(delta:float) -> void:
	character.launched_physics(delta)
	
	if character.velocity.length() < character.stop_speed:
		character.velocity = Vector2.ZERO
		machine.request_transition(character.get_launch_return_state())
