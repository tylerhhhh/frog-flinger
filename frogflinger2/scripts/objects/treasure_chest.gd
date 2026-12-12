class_name TreasureChest
extends StaticBody2D

signal chest_opened

@export var gold_reward := 5

@onready var animated_sprite : AnimatedSprite2D = $AnimatedSprite2D
@onready var health_component : HealthComponent = $HealthComponent

var opened := false

func _ready() -> void:
	health_component.health_zero.connect(_on_health_zero)

func take_damage(amount : int):
	if opened:
		return
	
	animated_sprite.play("hit")
	health_component.modify_health(-amount)

func _on_health_zero():
	opened = true
	GameManager.add_gold(gold_reward)
	print("Chest opened, received ", gold_reward, " gold.")
	
	chest_opened.emit()
	animated_sprite.play("open")
