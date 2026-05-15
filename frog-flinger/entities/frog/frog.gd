class_name Frog
extends Character

#region Base Stats
@export var base_max_drag_distance: float = 100
@export var base_distance_to_start_drag: float = 64
@export var base_max_velocity_to_start_drag: float = 100
@export var base_launch_power: float = 500
@export var base_friction: float = 5
@export var base_bounce_damping: float = 0.6
@export var base_max_health: int = 20
@export var base_knockback_force: float = 300
@export var base_invincibility_time: float = 2
@export var base_damage: int = 1
#endregion

#region Current Stats
var max_drag_distance          : float
var distance_to_start_drag     : float
var max_velocity_to_start_drag : float
var launch_power               : float
#var friction                   : float
var bounce_damping             : float
#var max_health                 : int
#var knockback_force            : float
#var invincibility_time         : float
var damage                     : int
#var health                     : int
#endregion

#region References
# Node references for states
#@onready var state_machine: StateMachine = $StateMachine
@onready var aim_line: Line2D = $AimLine
#@onready var sprite: AnimatedSprite2D = $Sprite
@onready var hurtbox: Area2D = $HurtBox
@onready var hitbox: Area2D = $HitBox
#@onready var invincibility_timer: Timer = $InvincibilityTimer
@onready var flicker_timer: Timer = $FlickerTimer

# Store states as variables for easier access
@onready var idle_state: State = $StateMachine/Idle
@onready var aiming_state: State = $StateMachine/Aiming
@onready var moving_state: State = $StateMachine/Moving
#@onready var HURT: State = $StateMachine/Hurt
#@onready var KNOCKBACK: State = $StateMachine/Knockback

# Inventory Reference
@onready var inventory: Inventory = $Inventory
#endregion

func _ready() -> void:
	reset_stats()
	health = max_health
	
	# Set invincibility
	invincibility_timer.wait_time = invincibility_time
	# Start statemachine
	state_machine.start()

#func _physics_process(delta: float) -> void:
	#super._physics_process(delta)

func reset_stats() -> void:
	max_drag_distance          = base_max_drag_distance
	distance_to_start_drag     = base_distance_to_start_drag
	max_velocity_to_start_drag = base_max_velocity_to_start_drag
	launch_power               = base_launch_power
	friction                   = base_friction
	bounce_damping             = base_bounce_damping
	max_health                 = base_max_health
	knockback_force            = base_knockback_force
	invincibility_time         = base_invincibility_time
	damage                     = base_damage

func hit(damage: int, hit_velocity: Vector2, hit_position: Vector2, force: float, source: Events.DamageSource, is_perp: bool = true) -> void:
	super.hit(damage, hit_velocity, hit_position, force, source, is_perp)
	Events.player_damaged.emit(global_position)
	UiManager.health_changed.emit(health, max_health)

#func take_damage(source_position: Vector2) -> void:
	#if health <= 0:
		#return
	#
	#health -= 1
	#
	#UiManager.health_changed.emit(health, max_health)
	#Events.player_damaged.emit(global_position)
	#
	#if health <= 0:
		#die()
		#return
	#
	## Knockback to the sides
	#var hit_dir := global_position - source_position
	#var to_enemy := source_position - global_position
	#var perp := Vector2(-hit_dir.y, hit_dir.x)
	#if perp.dot(to_enemy) < 0:
		#perp = -perp
		#
	## Knockback with forward and perpendicular direction
	#var knockback_dir := (perp + hit_dir * randf_range(.4,.6)).normalized()
	#
	##var knockback_dir := global_position - source_position
	#velocity = knockback_dir.normalized() * knockback_force
	#state_machine.change_state(HURT)

func heal(amount: int) -> void:
	health += amount
	if health > max_health:
		health = max_health
	UiManager.health_changed.emit(health, max_health)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("use_active"):
		inventory.use_active()
		return
	if event.is_action_pressed("pause_game"):
		GameManager.pause_game(true)

func apply_movement(delta) -> void:
	var collision := move_and_collide(velocity * delta)
	if collision:
		velocity = velocity.bounce(collision.get_normal()) * bounce_damping
	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0

func can_start_drag() -> bool:
	if global_position.distance_to(get_global_mouse_position()) < distance_to_start_drag:
		return true
	else:
		return false

func die(source: Events.DamageSource):
	velocity = Vector2.ZERO
	flicker_timer.stop()
	sprite.modulate = Color.WHITE
	Events.player_died.emit(global_position)

func attempt_pickup(pickup: ItemPickup, item: ItemData) -> void:
	#print("Attempt Pickup: ", pickup.name, " - ", item.item_name)
	if inventory.receive_item(item):
		pickup.destroy()

func _on_hit_box_area_entered(area: Area2D) -> void:
	if state_machine.current_state:
		state_machine.current_state.on_hitbox_entered(area)

func _on_hurt_box_area_entered(area: Area2D) -> void:
	if state_machine.current_state:
		state_machine.current_state.on_hurtbox_entered(area)

func _on_invincibility_timer_timeout() -> void:
	if state_machine.current_state == hurt_state:
		state_machine.change_state(idle_state)
