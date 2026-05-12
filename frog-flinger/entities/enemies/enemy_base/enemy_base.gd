class_name EnemyBase
extends Area2D

@export var speed: float = 40
@export var knockback_force: float = 300
@export var friction: float = 5
@export var max_health: int = 1

@export var loot_pools: Array[LootPool]
@export var drop_chance: float = .1

var health: int
var neighbors: Array[EnemyBase] = []
var hitbox_radius: float
var neighbor_radius: float
var velocity: Vector2

@onready var state_machine: StateMachine = $StateMachine
@onready var sprite: AnimatedSprite2D = $Sprite2D
@onready var hitbox: CollisionShape2D = $HitBox
@onready var neighbor_detector: Area2D = $NeighborDetector
@onready var neighbor_shape: CollisionShape2D = $NeighborDetector/CollisionShape2D
@onready var HURT: State = $StateMachine/Hurt

func _ready() -> void:
	health = max_health
	
	add_to_group("enemies")
	
	neighbor_detector.area_entered.connect(_on_neighbor_entered)
	neighbor_detector.area_exited.connect(_on_neighbor_exited)
	
	# Set up collisions
	hitbox_radius = hitbox.shape.radius
	neighbor_radius = hitbox_radius * 1.2
	neighbor_shape.shape.radius = neighbor_radius
	
	state_machine.start()

func _physics_process(delta: float) -> void:
	apply_movement(delta)

func apply_movement(delta: float) -> void:
	global_position += velocity * delta
	
	# Clamp to arena size
	global_position.x = clampf(global_position.x, 0, 256)
	global_position.y = clampf(global_position.y, 0, 256)
	
	# Update sprite flip
	update_sprite_flip(velocity)

func get_player() -> CharacterBody2D:
	return get_tree().get_first_node_in_group("player")

func direction_to_entity(entity) -> Vector2:
	return global_position.direction_to(entity.global_position)

func take_damage(source: Events.DamageSource, amount: int = 1, knockback_dir: Vector2 = Vector2.ZERO) -> void:
	if health <= 0:
		return
	
	health -= amount
	if health <= 0:
		destroy(source)
	
	# Enter hurt state with knockback
	var player := get_player()
	if knockback_dir != Vector2.ZERO:
		velocity = knockback_dir * knockback_force
		state_machine.change_state(HURT)

func update_sprite_flip(velocity: Vector2) -> void:
	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0

func _on_neighbor_entered(area: Area2D) -> void:
	var other_enemy := area.get_parent() as EnemyBase
	if other_enemy and other_enemy != self:
		neighbors.append(other_enemy)

func _on_neighbor_exited(area: Area2D) -> void:
	var other_enemy := area.get_parent() as EnemyBase
	if other_enemy:
		neighbors.erase(other_enemy)

func _try_spawn_drop() -> void:
	if loot_pools == null or randf() > drop_chance:
		return
		
	var loot_pool = loot_pools.pick_random()
	var item = loot_pool.pick_random(WaveManager.current_wave)
	
	if item == null:
		return
	
	var pickup := preload("res://systems/items/item_pickup.tscn").instantiate()
	
	pickup.item_data = item
	pickup.global_position = global_position
	
	var arena := get_tree().get_first_node_in_group("arena")
	var item_container = arena.item_container
	item_container.call_deferred("add_child", pickup)

func destroy(source: Events.DamageSource) -> void: 
	if is_queued_for_deletion():
		return
	
	Events.enemy_died.emit(global_position, source)
	WaveManager.report_killed()
	_try_spawn_drop()
	queue_free()
