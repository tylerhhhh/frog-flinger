class_name LootPool
extends Resource

@export var entries: Array[LootPoolEntry] = []
var valid_entries: Array[LootPoolEntry] = []

func pick_random(wave: int) -> ItemData:
	
	valid_entries.clear()
	
	for entry in entries:
		if entry.min_wave <= wave:
			valid_entries.append(entry)
	
	var total_weight := 0.0
	for entry in valid_entries:
		total_weight += entry.weight
	var roll := randf() * total_weight
	var cumulative := 0.0
	for entry in valid_entries:
		cumulative += entry.weight
		if roll <= cumulative:
			return entry.item
	return null
