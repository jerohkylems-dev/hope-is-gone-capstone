extends Node

class_name MainScreen

@onready var sprite: AnimatedSprite2D = $main_screen
@onready var play_button: Button = $play_button
@onready var setting_button: Button = $setting_button

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite.play("default")
	setting_button.pressed.connect(_on_setting_button_pressed)
	play_button.pressed.connect(_on_play_button_pressed)

func _on_setting_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Settings.tscn")
	
func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/Level1.tscn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
