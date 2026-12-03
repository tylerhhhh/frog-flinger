class_name RoomData
extends Resource

@export var room_name : String = "Room"
@export var icon : Texture2D
@export var icon_scale : Vector2 = Vector2.ONE
@export var scene : PackedScene

@export_group("Generation Rules")
@export var spawn_weight : float = 1.0
@export var min_floor : int = 0
@export var max_floor : int = 9
@export var can_be_consecutive : bool = true
