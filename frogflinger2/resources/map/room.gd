class_name Room
extends Resource

#enum Type {NOT_ASSIGNED, FIGHT, TREASURE, SHOP, CAMPFIRE, BOSS, START}

#@export var type : Type
@export var type : RoomData
@export var row : int
@export var column : int
@export var position : Vector2
@export var next_rooms : Array[Room]
@export var selected : bool = false

func _to_string() -> String:
	if type and not type.room_name.is_empty():
		var label := type.room_name[0] 
		return "%s (%s)" % [column, label]
	return "N/A"
