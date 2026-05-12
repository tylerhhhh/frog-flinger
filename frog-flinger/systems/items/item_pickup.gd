class_name ItemPickup
extends Area2D

var item_data: ItemData

@export var pickup_delay: float = 0.4
var can_pickup: bool = false

@export var despawn_time: float = 2

func _ready() -> void:
	$Sprite2D.texture = item_data.icon
	$Sprite2D.modulate = Color(1,1,1,.4)
	$CollisionShape2D.disabled = true
	
	var pickup_timer := get_tree().create_timer(pickup_delay)
	pickup_timer.timeout.connect(_enable_pickup)
	
	var despawn_timer := get_tree().create_timer(despawn_time)
	despawn_timer.timeout.connect(_despawn)

func _enable_pickup() -> void:
	can_pickup = true
	$CollisionShape2D.disabled = false
	$Sprite2D.modulate = Color(1,1,1,1)

func _despawn() -> void:
	if is_queued_for_deletion():
		return
	queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("attempt_pickup"):
		body.attempt_pickup(self, item_data)
		return

func destroy():
	queue_free()
