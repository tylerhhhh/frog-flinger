extends Control

# Left Panel
@onready var health_label: Label = $HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/HealthNumber
@onready var wave_label: Label = $HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/WaveNumber
@onready var score_label: Label = $HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/ScoreNumber
@onready var combo_label: Label = $HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/ComboNumber

@onready var hearts: Array[TextureRect] = [
	$HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/HeartsHBox/Heart1,
	$HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/HeartsHBox/Heart2,
	$HBoxContainer/LeftPanel/LeftPanelMargins/LeftPanelVBox/StatsVBox/HeartsHBox/Heart3
	]
@export var empty_heart_icon: Texture2D
@export var heart_icon: Texture2D

@onready var inventory: Inventory = get_tree().get_first_node_in_group("player").get_node("Inventory")
@onready var active_icon: TextureRect = $HBoxContainer/RightPanel/RightPanelMargins/RightPanelVBox/InventoryVBox/ActiveShadow/ActiveIcon
@onready var passive_icon_1: TextureRect = $HBoxContainer/RightPanel/RightPanelMargins/RightPanelVBox/InventoryVBox/PassivesVBox/HBoxContainer/PassiveShadow1/PassiveIcon1
@onready var passive_icon_2: TextureRect = $HBoxContainer/RightPanel/RightPanelMargins/RightPanelVBox/InventoryVBox/PassivesVBox/HBoxContainer/PassiveShadow2/PassiveIcon2
@onready var passive_icon_3: TextureRect = $HBoxContainer/RightPanel/RightPanelMargins/RightPanelVBox/InventoryVBox/PassivesVBox/PassiveShadow3/PassiveIcon3
var passive_icons: Array[TextureRect] = [passive_icon_1, passive_icon_2, passive_icon_3]
@onready var charges_label: Label = $HBoxContainer/RightPanel/RightPanelMargins/RightPanelVBox/InventoryVBox/ChargesLabel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Events.score_changed.connect(_on_score_changed)
	Events.health_changed.connect(_on_health_changed)
	WaveManager.wave_started.connect(_on_wave_changed)
	inventory.active_changed.connect(_on_active_changed)
	inventory.charges_changed.connect(_on_charges_changed)
	inventory.passives_changed.connect(_on_passives_changed)

func _on_active_changed(item: ActiveItemData):
	if item != null:
		active_icon.texture = item.icon
	else:
		active_icon.texture = null

func _on_charges_changed(current: int, max: int):
	charges_label.text = "Charges: %d/%d" % [current, max] 

func _on_passives_changed(items: Array[PassiveItemData]):
	for icon in passive_icons:
		if items[icon]:
			icon.texture = items[icon].icon
		else:
			icon.texture = null

func _on_wave_changed(wave: int) -> void:
	wave_label.text = "%d" % wave

func _on_score_changed(score: int, combo: int) -> void:
	score_label.text = "%d" % score
	combo_label.text = "x%d" % combo if combo > 1 else "x0"

func _on_health_changed(health: int) -> void:
	health_label.text = "%d" % health
	for heart in hearts:
		if health > 0:
			health -= 1
			heart.texture = heart_icon
		else:
			heart.texture = empty_heart_icon
