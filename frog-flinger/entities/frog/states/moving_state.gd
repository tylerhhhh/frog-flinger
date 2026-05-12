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
		state_machine.change_state(frog.IDLE)
		return
	
	frog.apply_movement(delta)

func input(event: InputEvent) -> void:
	if not event is InputEventMouseButton:
		return
	if event.button_index != MOUSE_BUTTON_LEFT or not event.pressed:
		return
	
	var frog := entity as Frog
	if frog.can_start_drag() and frog.velocity.length() < frog.max_velocity_to_start_drag:
		state_machine.change_state(frog.AIMING)


func on_hitbox_entered(area: Area2D) -> void:
	if area is EnemyBase:
		var frog := entity as Frog
		var enemy := area as EnemyBase
		
		Events.enemy_smash.emit(frog.global_position, frog.velocity.length())
		
		# Knockback to the sides
		var hit_dir := frog.velocity.normalized()
		var to_enemy := enemy.global_position - frog.global_position
		var perp := Vector2(-hit_dir.y, hit_dir.x)
		if perp.dot(to_enemy) < 0:
			perp = -perp
		
		# Knockback with forward and perpendicular direction
		var knockback_dir := (perp + hit_dir * 0.5).normalized()
		enemy.take_damage(Events.DamageSource.DIRECT, frog.damage, knockback_dir)
