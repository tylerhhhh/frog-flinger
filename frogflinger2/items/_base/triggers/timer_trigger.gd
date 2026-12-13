class_name TimerTrigger
extends ItemTrigger

var time_remaining : float

func setup(trigger_data : ItemTriggerData):
	super.setup(trigger_data)
	time_remaining = (data as TimerTriggerData).interval

func update(delta : float):
	time_remaining -= delta
	
	if time_remaining <= 0:
		triggered.emit()
		time_remaining = (data as TimerTriggerData).interval
