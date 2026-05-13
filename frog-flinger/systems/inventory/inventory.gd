class_name Inventory
extends Node

@export var active: ActiveItemData = null
var passives: Array[PassiveItemData] = []
var current_charges: int = 0
var max_charges: int = 0
var current_uses: int = 0

func _ready() -> void:
	Events.player_damaged.connect(charge_on_damage)
	Events.enemy_died.connect(charge_on_kill)

func charge_on_damage(_pos: Vector2) -> void:
	if active != null:
		current_charges += active.charges_on_damaged
	if current_charges >= max_charges:
		current_charges = max_charges
	UiManager.charges_changed.emit(current_charges, max_charges)

func charge_on_kill(_pos: Vector2, source: Events.DamageSource) -> void:
	if active != null and source == Events.DamageSource.DIRECT:
		current_charges += active.charges_per_kill
	if current_charges >= max_charges:
		current_charges = max_charges
	UiManager.charges_changed.emit(current_charges, max_charges)

func receive_item(item: ItemData) -> bool:
	if item is ConsumableItemData:
		if _consume(item):
			return true
	elif item is PassiveItemData:
		if _try_equip_passive(item):
			return true
	elif item is ActiveItemData:
		if _try_equip_active(item): 
			return true
	return false

func _consume(item: ConsumableItemData) -> bool:
	var frog := get_parent() as Frog
	frog.heal(item.heal_amount)
	return true

func _try_equip_passive(item: PassiveItemData) -> bool:
	if passives.size() >= 3:
		return false
	passives.append(item)
	_recalculate_stats()
	UiManager.passives_changed.emit(passives)
	return true

func _try_equip_active(item: ActiveItemData) -> bool:
	if active != null:
		return false
	active = item
	current_charges = 0
	max_charges = active.charges_needed
	
	UiManager.active_changed.emit(active)
	UiManager.charges_changed.emit(current_charges, max_charges)
	return true

func use_active() -> bool:
	if active == null:
		return false
	if current_charges < active.charges_needed:
		return false
	
	current_charges -= active.charges_needed
	UiManager.charges_changed.emit(current_charges, max_charges)
	
	var arena := get_tree().get_first_node_in_group("arena")
	
	# Spawn Visual
	var effect := active.effect_scene.instantiate()
	arena.add_child(effect)
	effect.global_position = get_parent().global_position
	
	# Execute gameplay effect
	if active.gameplay_effect:
		for gameplay_effect in active.gameplay_effect:
			gameplay_effect.execute(get_parent(), self)
	
	return true

func _recalculate_stats() -> void:
	var frog := get_parent() as Frog
	frog.reset_stats()
	for passive in passives:
		frog.max_drag_distance          += passive.max_drag_distance
		frog.distance_to_start_drag     += passive.distance_to_start_drag
		frog.max_velocity_to_start_drag += passive.max_velocity_to_start_drag
		frog.launch_power               += passive.launch_power
		frog.friction                   += passive.friction
		frog.bounce_damping             += passive.bounce_damping
		frog.max_health                 += passive.max_health
		frog.knockback_force            += passive.knockback_force
		frog.invincibility_time         += passive.invincibility_time
		frog.damage                     += passive.damage
	
	UiManager.health_changed.emit(frog.health, frog.max_health)
