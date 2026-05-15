class_name AreaDamageEffect
extends ItemGameplayEffect

@export var radius: float = 48
@export var damage: int = 1
@export var knockback_force: float = 150

func execute(caster: Node2D, inventory: Inventory) -> void:
	var enemies := caster.get_tree().get_nodes_in_group("enemies")
	
	for enemy in enemies:
		enemy = enemy as Character
		if enemy.global_position.distance_to(caster.global_position) <= radius:
			var knockback_dir = (enemy.global_position - caster.global_position).normalized()
			
			enemy.hit(damage, knockback_dir, enemy.global_position, knockback_force, Events.DamageSource.ITEM)
