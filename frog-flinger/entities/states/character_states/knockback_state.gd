class_name KnockbackState
extends State

func enter() -> void:
	var character := entity as Character
	character.velocity = character.pending_knockback
	
	# Nudge to seperate any overlaps
	character.global_position += character.pending_knockback.normalized() * 6
	
	await character.get_tree().create_timer(0.05).timeout
	state_machine.change_state(character.hurt_state)
