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

@export_group("Room Types")
@export var boss_room_type : RoomData
@export var campfire_room_type : RoomData
@export var fight_room_type : RoomData
@export var shop_room_type : RoomData
@export var start_room_type : RoomData
@export var treasure_room_type : RoomData

@export_group("Random Pool")
@export var random_room_pool : Array[RoomData]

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
	
	_setup_boss_room()
	#_setup_random_room_weights()
	_setup_room_types()
	
	return map_data

func _generate_initial_grid() -> Array[Array]:
	var result : Array[Array] = []
	
	for i in FLOORS:
		var adjacent_rooms : Array[Room] = []
		
		for j in MAP_WIDTH:
			var current_room := Room.new()
			var offset := Vector2(rng.randf(), rng.randf()) * PLACEMENT_RANDOMNESS
			current_room.position = Vector2(j * x_dist, i * -y_dist) + offset
			current_room.row = i
			current_room.column = j
			current_room.next_rooms = []
			
			# Boss room has a non-random Y
			if i == FLOORS - 1:
				current_room.position.y = (i + .5) * -y_dist
			
			adjacent_rooms.append(current_room)
		
		result.append(adjacent_rooms)
	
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
	var next_room : Room
	var current_room := map_data[i][j] as Room
	
	while not next_room or _would_cross_existing_path(i, j, next_room):
		var random_j := clampi(rng.randi_range(j - 1, j + 1), 0, MAP_WIDTH - 1)
		next_room = map_data[i + 1][random_j]
	
	if not current_room.next_rooms.has(next_room):
		current_room.next_rooms.append(next_room)
	
	return next_room.column

func _would_cross_existing_path(i : int, j : int, room : Room) -> bool:
	var left_neighbour : Room
	var right_neighbour : Room
	
	if j > 0:
		left_neighbour = map_data[i][j - 1]
	if j < MAP_WIDTH - 1:
		right_neighbour = map_data[i][j + 1]
	
	if right_neighbour and room.column > j:
		for next_room : Room in right_neighbour.next_rooms:
			if next_room.column < room.column:
				return true
	
	if left_neighbour and room.column < j:
		for next_room : Room in left_neighbour.next_rooms:
			if next_room.column > room.column:
				return true
	
	return false

func _setup_boss_room() -> void:
	var middle := floori(MAP_WIDTH * .5)
	var boss_room := map_data[FLOORS - 1][middle] as Room
	
	for j in MAP_WIDTH:
		var current_room = map_data[FLOORS - 2][j] as Room
		if current_room.next_rooms:
			current_room.next_rooms = [] as Array[Room]
			current_room.next_rooms.append(boss_room)
	
	boss_room.type = boss_room_type

#func _setup_random_room_weights() -> void:
	#random_room_type_weights[Room.Type.FIGHT] = FIGHT_ROOM_WEIGHT
	#random_room_type_weights[Room.Type.CAMPFIRE] = CAMPFIRE_ROOM_WEIGHT + FIGHT_ROOM_WEIGHT
	#random_room_type_weights[Room.Type.SHOP] = SHOP_ROOM_WEIGHT + CAMPFIRE_ROOM_WEIGHT + FIGHT_ROOM_WEIGHT
	#
	#random_room_type_total_weight = random_room_type_weights[Room.Type.SHOP]

func _setup_room_types() -> void:
	#First floor is always a fight
	for room : Room in map_data[0]:
		if room.next_rooms.size() > 0:
			room.type = fight_room_type
	
	#60% is always treasure
	for room : Room in map_data[floori(FLOORS * .6 )]:
		if room.next_rooms.size() > 0:
			room.type = treasure_room_type
	
	#Last floor before boss is always a campfire
	for room : Room in map_data[FLOORS - 2]:
		if room.next_rooms.size() > 0:
			room.type = campfire_room_type
	
	#Rest of rooms
	for current_floor in map_data:
		for room : Room in current_floor:
			for next_room : Room in room.next_rooms:
				if not next_room.type:
					_set_room_randomly(next_room)

func _set_room_randomly(room_to_set : Room) -> void:
	#region Old Random
	#Rules are violated if true
	#var campfire_below_halfway := true
	#var consecutive_campfire := true
	#var consecutive_shop := true
	#var campfire_on_last := true
	#
	#var type_candidate : Room.Type
	#
	#while campfire_below_halfway or consecutive_campfire or consecutive_shop or campfire_on_last:
		#type_candidate = _get_random_room_type_by_weight()
		#
		#var is_campfire := type_candidate == Room.Type.CAMPFIRE
		#var has_campfire_parent := _room_has_parent_of_type(room_to_set, Room.Type.CAMPFIRE)
		#var is_shop := type_candidate == Room.Type.SHOP
		#var has_shop_parent := _room_has_parent_of_type(room_to_set, Room.Type.SHOP)
		#
		#campfire_below_halfway = is_campfire and room_to_set.row < floori(FLOORS * .5)
		#consecutive_campfire = is_campfire and has_campfire_parent
		#consecutive_shop = is_shop and has_shop_parent
		#campfire_on_last = is_campfire and room_to_set.row == FLOORS - 3
	#
	#room_to_set.type = type_candidate
	#endregion
	var valid_pool : Array[RoomData] = []
	var weights : Array[float] = []
	
	for candidate in random_room_pool:
		if room_to_set.row < candidate.min_floor or room_to_set.row > candidate.max_floor:
			continue
		if not candidate.can_be_consecutive and _room_has_parent_of_type(room_to_set, candidate):
			continue
		valid_pool.append(candidate)
		weights.append(candidate.spawn_weight)
	
	if valid_pool.is_empty():
		#Fall back to fight if no valid candidates
		room_to_set.type = fight_room_type
		return
	
	var chosen_index := rng.rand_weighted(PackedFloat32Array(weights))
	room_to_set.type = valid_pool[chosen_index]

func _room_has_parent_of_type(room : Room, type : RoomData) -> bool:
	var parents : Array[Room] = []
	#Left parent
	if room.column > 0 and room.row > 0:
		var parent_candidate := map_data[room.row - 1][room.column - 1] as Room
		if parent_candidate.next_rooms.has(room):
			parents.append(parent_candidate)
	#Middle parent
	if room.row > 0:
		var parent_candidate := map_data[room.row - 1][room.column] as Room
		if parent_candidate.next_rooms.has(room):
			parents.append(parent_candidate)
	#Right parent
	if room.column < MAP_WIDTH - 1 and room.row > 0:
		var parent_candidate := map_data[room.row - 1][room.column + 1] as Room
		if parent_candidate.next_rooms.has(room):
			parents.append(parent_candidate)
	
	for parent : Room in parents:
		if parent.type == type:
			return true
	
	return false

#func _get_random_room_type_by_weight() -> Room.Type:
	#var roll := randf_range(0.0, random_room_type_total_weight)
	#
	#for type : Room.Type in random_room_type_weights:
		#if random_room_type_weights[type] > roll:
			#return type
	#
	#return Room.Type.FIGHT
