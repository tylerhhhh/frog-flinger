extends Control

@export var level_vp_container : SubViewportContainer
@export var level_vp : SubViewport
@export var map_vp_container : SubViewportContainer
@export var map : Map

func _ready() -> void:
	LevelManager.setup(level_vp)
	LevelManager.level_complete.connect(_on_level_completed)
	
	GameManager.map_requested.connect(_on_map_requested)
	GameManager.level_requested.connect(_on_level_requested)
	
	UiManager.setup($UILayer)

func open_map():
	level_vp_container.hide()
	map_vp_container.show()
	map.show_map()

func close_map():
	level_vp_container.show()
	map_vp_container.hide()
	map.hide_map()

func _on_level_completed() -> void:
	map.unlock_next_levels()
	open_map()

func _on_map_requested():
	open_map()

func _on_level_requested(_level : Level):
	close_map()
