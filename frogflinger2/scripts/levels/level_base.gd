class_name LevelBase
extends Node2D

signal room_cleared

var room : Room
@export var player : Player

func _ready() -> void:
	pass

func setup(p_room : Room) -> void:
	room = p_room
