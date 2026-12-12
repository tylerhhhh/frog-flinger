class_name StatComponent
extends Node

signal stat_changed(stat_name : StringName, value : float)

var base_stats : Dictionary = {}
var modifiers : Dictionary = {}

func register_stat(stat_name : StringName, base_value : float):
	base_stats[stat_name] = base_value
	modifiers[stat_name] = []
	stat_changed.emit(stat_name, get_stat(stat_name))

func get_stat(stat_name : StringName) -> float:
	if not base_stats.has(stat_name):
		return 0
	
	var result : float = base_stats[stat_name]
	
	for effect in modifiers[stat_name]:
		match effect.operation:
			ItemEffect.Operation.ADD:
				result += effect.value
			ItemEffect.Operation.MUL:
				result *= effect.value
	
	return result


func add_modifier(effect : ItemEffect):
	if modifiers.has(effect.target_property):
		modifiers[effect.target_property].append(effect)
		
		stat_changed.emit(effect.target_property, get_stat(effect.target_property))

func remove_modifier(effect : ItemEffect):
	if modifiers.has(effect.target_property):
		modifiers[effect.target_property].erase(effect)
		
		stat_changed.emit(effect.target_property, get_stat(effect.target_property))
