extends Control
class_name GameOver

@onready var retry_button: Button = $retry_btn
@onready var home_button: Button = $home_btn

func _ready() -> void:
	retry_button.pressed.connect(_on_retry_pressed)
	home_button.pressed.connect(_on_home_pressed)

func _on_retry_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_home_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/MainScreen.tscn")
