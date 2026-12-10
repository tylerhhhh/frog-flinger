class_name EnemyBase

extends CharacterBase

signal died

@export var death_effect : PackedScene

func die() -> void:
	if is_queued_for_deletion():
		return
	
	var effects_container = get_tree().get_first_node_in_group("effects_container")
	if effects_container:
		Effects.spawn_effect(death_effect, global_position, effects_container)
	
	queue_free() #Add gore later
	
	died.emit()
