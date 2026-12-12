extends Area2D

@export var item_data : ItemData
@export var is_shop_item := false

@onready var sprite : Sprite2D = $Sprite2D

func _ready() -> void:
	if not item_data:
		push_warning(name, " was not assigned any item data.")
		return
	
	sprite.texture = item_data.icon
	body_entered.connect(_on_body_entered)

func _on_body_entered(body : Node2D):
	if is_queued_for_deletion():
		return
	
	if not body is Player:
		return
	
	if is_shop_item:
		if not GameManager.spend_gold(item_data.price):
			return
	
	InventoryManager.add_item(item_data)
	queue_free()
