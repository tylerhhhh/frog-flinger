class_name MovingState
extends State

func enter() -> void:
	var frog := entity as Frog
	if frog.sprite:
		frog.sprite.play("moving")

func physics_process(delta: float) -> void:
	var frog := entity as Frog
	
	frog.velocity = frog.velocity.move_toward(Vector2.ZERO, frog.friction * 100 * delta)
	
	if frog.velocity.length_squared() < 200:
		state_machine.change_state(frog.idle_state)
		return

func input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return
	
	var frog := entity as Frog
	if frog.can_start_drag() and frog.velocity.length() < frog.max_velocity_to_start_drag:
		state_machine.change_state(frog.aiming_state)


func on_hitbox_entered(area: Area2D) -> void:
	var enemy := area.get_parent() as Enemy
	if not enemy:
		return
	Events.enemy_smash.emit(entity.global_position, entity.velocity.length())
	enemy.hit(1, entity.velocity, entity.global_position, entity.knockback_force, Events.DamageSource.DIRECT)
