class_name Enemy
extends Character

@export var speed: float = 80
#@export var health: int = 1
#@export var friction: float = 4

@export var loot_pools: Array[LootPool]
@export var drop_chance: float = 0.15

#@onready var state_machine: StateMachine = $StateMachine
#@onready var sprite: AnimatedSprite2D = $Sprite
@onready var chase_state: State = $StateMachine/Chase
#@onready var hurt_state: State = $StateMachine/Hurt
#@onready var knockback_state: State = $StateMachine/Knockback

#var pending_knockback: Vector2

# Cached States, values are null if not used
#@onready var chase_state: State = $StateMachine/Chase
#@onready var stunned_state: State = $StateMachine/Stunned
#@onready var charge_state: State = $StateMachine/Charge

# Optional nodes, values are null if not used
@onready var charge_cooldown_timer: Timer = $ChargeCooldownTimer

func _physics_process(delta: float) -> void:
	apply_movement(delta)

func hit(damage: int, hit_velocity: Vector2, hit_position: Vector2, force: float, source: Events.DamageSource, is_perp: bool = true) -> void:
	#health -= damage
	super.hit(damage, hit_velocity, hit_position, force, source, true)
	if damage > 0:
		Events.enemy_smash.emit(global_position, hit_velocity.length())
	#
	#if damage > 0:
		#Events.enemy_smash.emit(global_position, hit_velocity.length())
	#
	#if health <= 0:
		#die(source)
		#return
	#
	#pending_knockback = calculate_knockback(hit_velocity, hit_position, is_perp)
	#
	#state_machine.change_state(knockback_state)

#func calculate_knockback(hit_velocity: Vector2, hit_position: Vector2, is_perp: bool) -> Vector2:
	#var hit_dir := hit_velocity.normalized()
	#
	#if is_perp:
		#var to_self := global_position - hit_position
		#var perp := Vector2(-hit_dir.y, hit_dir.x)
		#if perp.dot(to_self) < 0:
			#perp = -perp
		#
		## Knockback with forward and perpendicular direction
		#var knockback_dir := (perp + hit_dir * randf_range(.4,.6)).normalized()
		#return knockback_dir * hit_velocity.length()
	#else:
		#return hit_dir * hit_velocity.length()

func get_player() -> Frog:
	return get_tree().get_first_node_in_group("player")

#func apply_movement(delta: float) -> void:
	#super.apply_movement(delta)
	#global_position.x = clamp(global_position.x, 0, 256) 
	#global_position.y = clamp(global_position.y, 0, 256)
##
#func flip_sprite() -> void:
	#if velocity.x != 0:
		#sprite.flip_h = velocity.x < 0

func _try_spawn_drop() -> void:
	if loot_pools == null:
		return
	if randf() > drop_chance:
		return
		
	var pool = loot_pools.pick_random()
	var item = pool.pick_random(WaveManager.current_wave)
	
	if item == null:
		return
	
	var pickup := preload("res://systems/items/item_pickup.tscn").instantiate()
	pickup.item_data = item
	pickup.global_position = global_position
	
	var arena := get_tree().get_first_node_in_group("arena")
	arena.call_deferred("add_child", pickup)

func die(source: Events.DamageSource):
	if is_queued_for_deletion():
		return
	#print("DESTROYING: ", name, " ID:", get_instance_id())
	#print_stack()
	WaveManager.report_killed()
	Events.enemy_died.emit(global_position, source)
	_try_spawn_drop()
	queue_free()

func start_charge_cooldown() -> void:
	if charge_cooldown_timer:
		charge_cooldown_timer.start()
func can_charge() -> bool:
	if charge_cooldown_timer == null:
		return true
	return charge_cooldown_timer.is_stopped()
