extends Control

@onready var wave_label: Label = $HBoxContainer/LeftPanel/NinePatchRect/MarginContainer/VBoxContainer/WaveLabel
@onready var score_label: Label = $HBoxContainer/LeftPanel/NinePatchRect/MarginContainer/VBoxContainer/ScoreLabel
@onready var combo_label: Label = $HBoxContainer/LeftPanel/NinePatchRect/MarginContainer/VBoxContainer/ComboLabel
@onready var charges_bar: ProgressBar = $HBoxContainer/RightPanel/VBoxContainer/NinePatchRect/MarginContainer/VBoxContainer/ActiveSection/ChargesBar
@onready var passive_slots: Array[TextureRect] = [
	$HBoxContainer/RightPanel/VBoxContainer/NinePatchRect2/MarginContainer/PassiveSection/PassiveContainer/Slot1,
	$HBoxContainer/RightPanel/VBoxContainer/NinePatchRect2/MarginContainer/PassiveSection/PassiveContainer/Slot2,
	$HBoxContainer/RightPanel/VBoxContainer/NinePatchRect2/MarginContainer/PassiveSection/PassiveContainer/Slot3]
@onready var active_slot: TextureRect = $HBoxContainer/RightPanel/VBoxContainer/NinePatchRect/MarginContainer/VBoxContainer/ActiveSection/TextureRect/ActiveSlot

func _ready() -> void:
	UiManager.health_changed.connect(_on_health_changed)
	UiManager.score_changed.connect(_on_score_changed)
	UiManager.combo_changed.connect(_on_combo_changed)
	UiManager.wave_changed.connect(_on_wave_changed)
	UiManager.active_changed.connect(_on_active_changed)
	UiManager.passives_changed.connect(_on_passives_changed)
	UiManager.charges_changed.connect(_on_charges_changed)
	UiManager.refresh(3, 3, 0, 0, 0, null, 0, 0, [])

func _on_health_changed(current: int, max: int) -> void:
	$HBoxContainer/LeftPanel/NinePatchRect/MarginContainer/VBoxContainer/HealthContainer.update_hearts(current, max)

func _on_score_changed(score: int) -> void:
	score_label.text = "%d" % score

func _on_combo_changed(combo: int) -> void:
	combo_label.text = "x%d" % combo

func _on_wave_changed(wave: int) -> void:
	wave_label.text = "WAVE %d" % wave

func _on_active_changed(active: ActiveItemData) -> void:
	if active != null:
		active_slot.texture = active.icon
	else:
		active_slot.texture = null

func _on_passives_changed(passives: Array[PassiveItemData]) -> void:
	for i in range(passive_slots.size()):
		if i < passives.size():
			passive_slots[i].texture = passives[i].icon
		else:
			passive_slots[i].texture = null

func _on_charges_changed(charges: int, max: int) -> void:
	charges_bar.max_value = max
	charges_bar.value = charges
