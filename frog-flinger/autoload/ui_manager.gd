class_name UIManager
extends Node

signal health_changed(current: int, max: int)
signal score_changed(score: int)
signal combo_changed(combo: int)
signal wave_changed(wave: int)
signal active_changed(item: ActiveItemData)
signal charges_changed(charges: int, max_charges: int)
signal passives_changed(items: Array[PassiveItemData])

func refresh(health: int, max_health: int, score: int, combo: int, wave: int, active: ActiveItemData, charges: int, max_charges: int, passives: Array[PassiveItemData]) -> void:
	health_changed.emit(health, max_health)
	score_changed.emit(score)
	combo_changed.emit(combo)
	wave_changed.emit(wave)
	active_changed.emit(active)
	charges_changed.emit(charges, max_charges)
	passives_changed.emit(passives)
