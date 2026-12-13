class_name TimerTriggerData
extends ItemTriggerData

@export var interval : float = 10

func create_runtime() -> ItemTrigger:
	return TimerTrigger.new()
