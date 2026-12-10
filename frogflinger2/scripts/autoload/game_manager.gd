extends Node

signal map_requested
signal room_requested(room : Room)
signal run_started
signal run_ended

var floors_climbed : int = 0
var last_room : Room

# Player data
var player_health : int

func _input(event: InputEvent) -> void:
	if Input.is_key_pressed(KEY_SPACE):
		start_run()

func start_run() -> void:
	floors_climbed = 0
	last_room = null
	player_health = 30
	
	run_started.emit()
	map_requested.emit()

func on_room_selected(room : Room) -> void:
	last_room = room
	floors_climbed += 1
	room_requested.emit(room)
