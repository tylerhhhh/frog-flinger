class_name LevelBase
extends Node2D

signal level_complete

var level : Level
@export var player : Player

func _ready() -> void:
	pass

func setup(p_level : Level) -> void:
	level = p_level
