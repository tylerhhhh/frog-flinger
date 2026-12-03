extends Control

@export var arena_vp_container : SubViewportContainer
#@export var map_vp_container : SubViewportContainer
@export var map : Map

func start_run() -> void:
	return

func open_map():
	arena_vp_container.hide()
	map.show_map()

func close_map():
	arena_vp_container.show()
	map.hide_map()
