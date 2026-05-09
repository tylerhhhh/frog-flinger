extends CanvasLayer

@export var width: int = 256
@onready var splash_banner: Control = $SplashTextureRect
@onready var splash_text: Label = $SplashTextureRect/SplashLabel

func _ready() -> void:
	Events.show_splash.connect(show_splash)

func show_splash(text: String, duration: float) -> void:
	splash_banner.position.x = -width
	splash_text.text = text
	visible = true
	var tween := create_tween()
	tween.tween_property(splash_banner, "position:x", 0, 0.25)
	tween.tween_interval(duration)
	tween.tween_property(splash_banner, "position:x", width, 0.25)
