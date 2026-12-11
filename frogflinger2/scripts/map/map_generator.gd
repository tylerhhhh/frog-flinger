class_name MapGenerator
extends Node

var x_dist : float
var y_dist : float
const PLACEMENT_RANDOMNESS := 16

const FLOORS := 10
const MAP_WIDTH := 7
const PATHS := 6

#const FIGHT_ROOM_WEIGHT := 10.0
#const SHOP_ROOM_WEIGHT := 4.0
#const CAMPFIRE_ROOM_WEIGHT := 3.5

#var random_room_type_weights = {
	#Room.Type.FIGHT: 0.0,
	#Room.Type.CAMPFIRE: 0.0,
	#Room.Type.SHOP: 0.0
#}

#var random_room_type_total_weight := 0.0

@export_group("Level Types")
@export var boss_level_type : LevelData
@export var campfire_level_type : LevelData
@export var fight_level_type : LevelData
@export var shop_level_type : LevelData
@export var start_level_type : LevelData
@export var treasure_level_type : LevelData

@export_group("Random Pool")
@export var random_level_pool : Array[LevelData]

var rng := RandomNumberGenerator.new()

var map_data : Array[Array]

func generate_map() -> Array[Array]:
	var viewport_size = get_viewport().get_visible_rect().size
	x_dist = (viewport_size.x * .7) / MAP_WIDTH
	y_dist = (viewport_size.y * .2)
	
	map_data = _generate_initial_grid()
	var starting_points : Array[int] = _get_random_starting_points()
	
	for j in starting_points:
		var current_j := j
		for i in FLOORS - 1:
			current_j = _setup_connection(i, current_j)
	
	_setup_boss_level()
	_setup_level_types()
	
	return map_data

func _generate_initial_grid() -> Array[Array]:
	var result : Array[Array] = []
	
	for i in FLOORS:
		var adjacent_levels : Array[Level] = []
		
		for j in MAP_WIDTH:
			var current_level := Level.new()
			var offset := Vector2(rng.randf(), rng.randf()) * PLACEMENT_RANDOMNESS
			current_level.position = Vector2(j * x_dist, i * -y_dist) + offset
			current_level.row = i
			current_level.column = j
			current_level.next_levels = []
			
			# Boss room has a non-random Y
			if i == FLOORS - 1:
				current_level.position.y = (i + .5) * -y_dist
			
			adjacent_levels.append(current_level)
		
		result.append(adjacent_levels)
	
	return result

func _get_random_starting_points() -> Array[int]:
	var y_coordinates : Array[int]
	var unique_points : int = 0
	
	while unique_points < 2:
		unique_points = 0
		y_coordinates = []
	
		for i in PATHS:
			var starting_point := rng.randi_range(0, MAP_WIDTH - 1)
			if not y_coordinates.has(starting_point):
				unique_points += 1
			
			y_coordinates.append(starting_point)
	
	return y_coordinates

func _setup_connection(i : int, j : int) -> int:
	var next_level : Level
	var current_level := map_data[i][j] as Level
	
	while not next_level or _would_cross_existing_path(i, j, next_level):
		var random_j := clampi(rng.randi_range(j - 1, j + 1), 0, MAP_WIDTH - 1)
		next_level = map_data[i + 1][random_j]
	
	if not current_level.next_levels.has(next_level):
		current_level.next_levels.append(next_level)
	
	return next_level.column

func _would_cross_existing_path(i : int, j : int, level : Level) -> bool:
	var left_neighbour : Level
	var right_neighbour : Level
	
	if j > 0:
		left_neighbour = map_data[i][j - 1]
	if j < MAP_WIDTH - 1:
		right_neighbour = map_data[i][j + 1]
	
	if right_neighbour and level.column > j:
		for next_level : Level in right_neighbour.next_levels:
			if next_level.column < level.column:
				return true
	
	if left_neighbour and level.column < j:
		for next_level : Level in left_neighbour.next_levels:
			if next_level.column > level.column:
				return true
	
	return false

func _setup_boss_level() -> void:
	var middle := floori(MAP_WIDTH * .5)
	var boss_level := map_data[FLOORS - 1][middle] as Level
	
	for j in MAP_WIDTH:
		var current_level = map_data[FLOORS - 2][j] as Level
		if current_level.next_levels:
			current_level.next_levels = [] as Array[Level]
			current_level.next_levels.append(boss_level)
	
	boss_level.type = boss_level_type

#func _setup_random_room_weights() -> void:
	#random_room_type_weights[Room.Type.FIGHT] = FIGHT_ROOM_WEIGHT
	#random_room_type_weights[Room.Type.CAMPFIRE] = CAMPFIRE_ROOM_WEIGHT + FIGHT_ROOM_WEIGHT
	#random_room_type_weights[Room.Type.SHOP] = SHOP_ROOM_WEIGHT + CAMPFIRE_ROOM_WEIGHT + FIGHT_ROOM_WEIGHT
	#
	#random_room_type_total_weight = random_room_type_weights[Room.Type.SHOP]

func _setup_level_types() -> void:
	#First floor is always a fight
	for level : Level in map_data[0]:
		if level.next_levels.size() > 0:
			level.type = fight_level_type
	
	#60% is always treasure
	for level : Level in map_data[floori(FLOORS * .6 )]:
		if level.next_levels.size() > 0:
			level.type = treasure_level_type
	
	#Last floor before boss is always a campfire
	for level : Level in map_data[FLOORS - 2]:
		if level.next_levels.size() > 0:
			level.type = campfire_level_type
	
	#Rest of rooms
	for current_floor in map_data:
		for level : Level in current_floor:
			for next_level : Level in level.next_levels:
				if not next_level.type:
					_set_level_randomly(next_level)

func _set_level_randomly(level_to_set : Level) -> void:
	var valid_pool : Array[LevelData] = []
	var weights : Array[float] = []
	
	for candidate in random_level_pool:
		if level_to_set.row < candidate.min_floor or level_to_set.row > candidate.max_floor:
			continue
		if not candidate.can_be_consecutive and _level_has_parent_of_type(level_to_set, candidate):
			continue
		valid_pool.append(candidate)
		weights.append(candidate.spawn_weight)
	
	if valid_pool.is_empty():
		#Fall back to fight if no valid candidates
		level_to_set.type = fight_level_type
		return
	
	var chosen_index := rng.rand_weighted(PackedFloat32Array(weights))
	level_to_set.type = valid_pool[chosen_index]

func _level_has_parent_of_type(level : Level, type : LevelData) -> bool:
	var parents : Array[Level] = []
	#Left parent
	if level.column > 0 and level.row > 0:
		var parent_candidate := map_data[level.row - 1][level.column - 1] as Level
		if parent_candidate.next_levels.has(level):
			parents.append(parent_candidate)
	#Middle parent
	if level.row > 0:
		var parent_candidate := map_data[level.row - 1][level.column] as Level
		if parent_candidate.next_levels.has(level):
			parents.append(parent_candidate)
	#Right parent
	if level.column < MAP_WIDTH - 1 and level.row > 0:
		var parent_candidate := map_data[level.row - 1][level.column + 1] as Level
		if parent_candidate.next_levels.has(level):
			parents.append(parent_candidate)
	
	for parent : Level in parents:
		if parent.type == type:
			return true
	
	return false
