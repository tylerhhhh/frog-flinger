class_name Map

extends Node2D

const SCROLL_SPEED := 15
const MAP_LEVEL = preload("res://scenes/map/map_level.tscn")
const MAP_LINE = preload("res://scenes/map/map_line.tscn")

@onready var map_generator : MapGenerator = $MapGenerator
@onready var lines : Node2D = %Lines
@onready var levels : Node2D = %Levels
@onready var visuals : Node2D = $Visuals
@onready var camera : Camera2D = $Camera2D

var map_data : Array[Array]
#var floors_climbed : int
#var last_room : Room
var camera_edge_y : float

func _ready() -> void:
	GameManager.run_started.connect(_on_run_started)

func _on_run_started():
	# Clear children - remove first due to delay in queue_free()
	for child in lines.get_children():
		lines.remove_child(child)
		child.queue_free()
	for child in levels.get_children():
		levels.remove_child(child)
		child.queue_free()
	
	generate_new_map()
	unlock_floor(0)

func _input(event: InputEvent) -> void:
	if not camera.enabled:
		return
	
	if event.is_action_pressed("scroll_up"):
		camera.position.y -= SCROLL_SPEED
	elif event.is_action_pressed("scroll_down"):
		camera.position.y += SCROLL_SPEED
	
	camera.position.y = clamp(camera.position.y, -camera_edge_y, 0)

func generate_new_map() -> void:
	#floors_climbed = 0
	map_data = map_generator.generate_map()
	camera_edge_y = map_generator.y_dist * (map_generator.FLOORS - 1)
	create_map()

func create_map() -> void:
	for current_floor : Array in map_data:
		for level : Level in current_floor:
			if level.next_levels.size() > 0:
				_spawn_level(level)
	
	#Handle boss room
	var middle := floori(map_generator.MAP_WIDTH * .5)
	_spawn_level(map_data[map_generator.FLOORS - 1][middle])
	
	var map_width_pixels := map_generator.x_dist * (map_generator.MAP_WIDTH - 1)
	visuals.position.x = (get_viewport_rect().size.x - map_width_pixels) / 2
	visuals.position.y = get_viewport_rect().size.y / 2

func _spawn_level(level : Level) -> void:
	var new_map_level := MAP_LEVEL.instantiate() as MapLevel
	levels.add_child(new_map_level)
	new_map_level.level = level
	new_map_level.selected.connect(_on_map_level_selected)
	_connect_lines(level)
	
	if level.selected and level.row < GameManager.floors_climbed:
		new_map_level.show_selected()

func _connect_lines(level : Level) -> void:
	if level.next_levels.is_empty():
		return
	
	for next : Level in level.next_levels:
		var new_map_line := MAP_LINE.instantiate() as Line2D
		var middle_point := (next.position + level.position) / 2
		middle_point.x = randf_range(
			middle_point.x - map_generator.PLACEMENT_RANDOMNESS,
			middle_point.x + map_generator.PLACEMENT_RANDOMNESS
			)
		middle_point.y = randf_range(
			middle_point.y - map_generator.PLACEMENT_RANDOMNESS,
			middle_point.y + map_generator.PLACEMENT_RANDOMNESS
			)
		new_map_line.add_point(level.position)
		new_map_line.add_point(middle_point)
		new_map_line.add_point(next.position)
		lines.add_child(new_map_line)

func _on_map_level_selected(level : Level) -> void:
	for map_level : MapLevel in levels.get_children():
		if map_level.level.row == level.row:
			map_level.available = false
	
	#last_room = room
	#floors_climbed += 1
	GameManager.on_level_selected(level)

@warning_ignore("shadowed_global_identifier")
func unlock_floor(floor : int) -> void:
	for map_level : MapLevel in levels.get_children():
		if map_level.level.row == floor:
			map_level.available = true

func unlock_next_levels() -> void:
	for map_level : MapLevel in levels.get_children():
		if GameManager.last_level.next_levels.has(map_level.level):
			map_level.available = true

func show_map() -> void:
	#show()
	camera.enabled = true

func hide_map() -> void:
	#hide()
	camera.enabled = false
