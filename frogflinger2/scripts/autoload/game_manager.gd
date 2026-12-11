extends Node

signal map_requested
signal level_requested(level : Level)
signal run_started
signal run_ended

var floors_climbed : int = 0
var last_level : Level

# Player data
var player_health : int
var player_gold : int

func _input(event: InputEvent) -> void:
	if Input.is_key_pressed(KEY_SPACE):
		start_run()

func start_run() -> void:
	floors_climbed = 0
	last_level = null
	player_health = 30
	player_gold = 0
	
	run_started.emit()
	map_requested.emit()

func on_level_selected(level : Level) -> void:
	last_level = level
	floors_climbed += 1
	level_requested.emit(level)

func add_gold(amount : int):
	player_gold += amount

func spend_gold(amount : int) -> bool:
	if player_gold < amount:
		return false
	
	player_gold -= amount
	return true
