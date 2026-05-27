extends Node

class_name Settings

@onready var back_btn: Button = $back_btn
@onready var sound_fx_btn: TextureButton = $sound_fx_btn
@onready var sound_msc_btn: TextureButton = $sound_msc_btn

#Preloading Image
var speaker_on_state = preload("res://assets/icons/setting_ui/setting_ui_on.png")
var speaker_off_state = preload("res://assets/icons/setting_ui/setting_ui_off.png")
var isOn = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	back_btn.pressed.connect(_on_back_btn_pressed)
	sound_fx_btn.pressed.connect(_on_sound_fx_btn_pressed)
	sound_msc_btn.pressed.connect(_on_sound_msc_btn_pressed)
	
func _on_back_btn_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/MainScreen.tscn")
	
func _on_sound_fx_btn_pressed() -> void:
	if isOn:
		sound_fx_btn.texture_normal = speaker_on_state
	else:
		sound_fx_btn.texture_normal = speaker_off_state
	
	isOn = !isOn

func _on_sound_msc_btn_pressed() -> void:
	if isOn:
		sound_msc_btn.texture_normal = speaker_on_state
	else:
		sound_msc_btn.texture_normal = speaker_off_state
	
	isOn = !isOn
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
