class_name HealthBar
extends Node2D

@onready var progress_bar : ProgressBar = $ProgressBar

func update_health(current : int, maximum : int):
	progress_bar.value = (float(current) / maximum) * 100
