class_name Level
extends Resource

#enum Type {NOT_ASSIGNED, FIGHT, TREASURE, SHOP, CAMPFIRE, BOSS, START}

#@export var type : Type
@export var type : LevelData
@export var row : int
@export var column : int
@export var position : Vector2
@export var next_levels : Array[Level]
@export var selected : bool = false

func _to_string() -> String:
	if type and not type.level_name.is_empty():
		var label := type.level_name[0] 
		return "%s (%s)" % [column, label]
	return "N/A"
