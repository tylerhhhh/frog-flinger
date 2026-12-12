class_name HealthComponent
extends Node

signal health_changed(health, max_health)
signal health_zero

var health : int
var previous_health : int
@export var max_health : int = 10

@onready var health_bar : HealthBar = $HealthBar

func _ready() -> void:
	set_health(max_health)
	health_changed.connect(health_bar.update_health)
	health_bar.update_health(health, max_health)

func modify_health(amount : int):
	previous_health = health
	health = clampi(health + amount, 0, max_health)
	health_changed.emit(health, max_health)
	
	# Check previous health incase modify_health is called while at 0 already
	if health == 0 and previous_health > 0:
		health_zero.emit()

func set_health(amount : int):
	health = clampi(amount, 0, max_health)
	health_changed.emit(health, max_health)

func set_max_health(value : int):
	max_health = value
	set_health(min(health, max_health))
