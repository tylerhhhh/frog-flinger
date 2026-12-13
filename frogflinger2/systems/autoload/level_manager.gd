extends Node

signal level_complete

var level_viewport : SubViewport
var current_level : LevelBase
var player : Player

func _ready() -> void:
	#GameManager.level_requested.connect(load_level)
	GameManager.run_started.connect(unload_level)
	pass

func setup(viewport : SubViewport):
	level_viewport = viewport

func load_level(level : Level):
	var to_load = level.type.level_scene.instantiate() as LevelBase
	to_load.setup(level)
	
	to_load.level_complete.connect(_on_level_complete)
	current_level = to_load
	level_viewport.add_child(current_level)
	
	player = current_level.player as Player
	
	if player:
		player.health_component.set_health(GameManager.player_health)

func unload_level():
	if not current_level:
		return
	
	if player:
		GameManager.player_health = player.health_component.health
	
	current_level.queue_free()
	current_level = null
	player = null
	

func _on_level_complete():
	#unload_level()
	level_complete.emit()
