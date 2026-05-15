class_name HurtState
extends State

func enter() -> void:
	var frog := entity as Frog
	frog.sprite.modulate = Color(1,1,1,0.4)
	frog.flicker_timer.start()
	frog.invincibility_timer.start()

func physics_process(delta: float) -> void:
	var frog := entity as Frog
	frog.velocity = frog.velocity.move_toward(Vector2.ZERO, frog.friction * 100 * delta)

func input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return
	
	var frog := entity as Frog
	if frog.can_start_drag():
		state_machine.change_state(frog.aiming_state)

func on_hurtbox_entered(area: Area2D) -> void:
	var enemy := area.get_parent() as Enemy
	var frog := entity as Frog
	if not enemy:
		return
		
	var push_dir := entity.global_position.direction_to(enemy.global_position)
	
	enemy.hit(0, push_dir, entity.global_position, frog.knockback_force, Events.DamageSource.NONE, true)

func exit() -> void:
	var frog := entity as Frog
	frog.sprite.modulate = Color.WHITE
	frog.flicker_timer.stop()
