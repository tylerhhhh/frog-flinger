class_name ItemTrigger
extends RefCounted

signal triggered

var data : ItemTriggerData

func setup(trigger_data : ItemTriggerData):
	data = trigger_data

func update(delta : float):
	pass
