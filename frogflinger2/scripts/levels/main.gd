extends Control

@export var level_vp_container : SubViewportContainer
@export var level_vp : SubViewport
@export var map_vp_container : SubViewportContainer
@export var map : Map

var current_level : Node
var player : Player

func _ready() -> void:
	GameManager.map_requested.connect(open_map)
	GameManager.room_requested.connect(enter_room)
	GameManager.run_started.connect(_on_run_started)
	
	UiManager.setup($UILayer)

func _on_run_started():
	if current_level:
		current_level.queue_free()


func open_map():
	level_vp_container.hide()
	map_vp_container.show()
	map.show_map()

func close_map():
	level_vp_container.show()
	map_vp_container.hide()
	map.hide_map()

func enter_room(room : Room) -> void:
	close_map()
	var level = room.type.level_scene.instantiate() as LevelBase
	level.setup(room)
	level.room_cleared.connect(_on_room_cleared)
	level_vp.add_child(level)
	current_level = level
	
	# Apply player data from GameManager
	player = level.player
	
	if player:
		player.health = GameManager.player_health

func _on_room_cleared() -> void:
	# Save player data to GameManager
	if player:
		GameManager.player_health = player.health
	
	current_level.queue_free()
	current_level = null
	map.unlock_next_rooms()
	open_map()
