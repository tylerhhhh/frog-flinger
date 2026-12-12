class_name LevelTreasure
extends LevelBase

@export var gold_reward : int
@export var chest : TreasureChest

func _ready() -> void:
	super._ready()
	_setup_chest()

func _setup_chest():
	chest.gold_reward = gold_reward
	chest.chest_opened.connect(_on_chest_opened)

func _on_chest_opened():
	await get_tree().create_timer(3).timeout
	level_complete.emit()
