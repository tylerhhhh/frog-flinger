class_name MapLevel
extends Area2D

signal selected(level : Level)

#const ICONS := {
	#Room.Type.NOT_ASSIGNED : [null, Vector2.ONE],
	#Room.Type.FIGHT        : [preload("res://assets/ui/map/map_icon_fight.png")   , Vector2(1,1)],
	#Room.Type.SHOP         : [preload("res://assets/ui/map/map_icon_shop.png")    , Vector2(1,1)],
	#Room.Type.TREASURE     : [preload("res://assets/ui/map/map_icon_treasure.png"), Vector2(1,1)],
	#Room.Type.CAMPFIRE     : [preload("res://assets/ui/map/map_icon_campfire.png"), Vector2(1,1)],
	#Room.Type.BOSS         : [preload("res://assets/ui/map/map_icon_boss.png")    , Vector2(1,1)],
	#Room.Type.START        : [preload("res://assets/ui/map/map_icon_start.png")   , Vector2(1,1)]
#}

@onready var sprite : Sprite2D = $Visuals/Sprite
@onready var complete_marker : Line2D = $Visuals/CompleteMarker
@onready var animation_player : AnimationPlayer = $AnimationPlayer

var available := false : set = set_available
var level : Level : set = set_level

func set_available(new_value : bool) -> void:
	available = new_value
	if available:
		animation_player.play("highlight")
	elif not level.selected:
		animation_player.play("RESET")

func set_level(new_data : Level) -> void:
	level = new_data
	position = level.position
	complete_marker.rotation_degrees = randi_range(0, 360)
	#sprite.texture = ICONS[room.type][0]
	#sprite.scale = ICONS[room.type][1]
	if level.type:
		sprite.texture = level.type.icon
		sprite.scale = level.type.icon_scale

func show_selected() -> void:
	complete_marker.modulate = Color.WHITE

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if not available or not event.is_action_pressed("fling"):
		return
	
	level.selected = true
	animation_player.play("select") #Calls _on_map_room_selected

#Called by animation player when "select" finishes
func _on_map_room_selected() -> void:
	selected.emit(level)
