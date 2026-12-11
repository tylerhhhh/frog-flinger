class_name TreasureChest
extends StaticBody2D

signal chest_opened

@export var gold_reward := 5

@onready var health_component : HealthComponent = $HealthComponent

var opened := false

func _ready() -> void:
	health_component.health_zero.connect(_on_health_zero)

func take_damage(amount : int):
	if opened:
		return
	
	health_component.modify_health(-amount)

func _on_health_zero():
	opened = true
	GameManager.add_gold(gold_reward)
	print("Chest opened, received ", gold_reward, " gold.")
	
	chest_opened.emit()
	queue_free() # Update later
