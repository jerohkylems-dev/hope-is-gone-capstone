extends Node
class_name Ui

# Health bar textures (5 PNGs)
@export var health_textures: Array[Texture2D] = []

@onready var health_bar: TextureRect = $setting_ui_layer/hp_bar

var player: MainCharacter

func _ready() -> void:
	# Load default textures if none assigned in Inspector
	if health_textures.size() == 0:
		health_textures = [
			preload("res://assets/icons/hp_bar/hp_100.png"),
			preload("res://assets/icons/hp_bar/hp_80.png"),
			preload("res://assets/icons/hp_bar/hp_60.png"),
			preload("res://assets/icons/hp_bar/hp_40.png"),
			preload("res://assets/icons/hp_bar/hp_20.png")
		]

	# Find player
	player = get_tree().get_current_scene().get_node_or_null("MainCharacter")
	if player:
		player.health_changed.connect(update_health)
		update_health(player.health)
	else:
		push_warning("UI: MainCharacter not found")

func update_health(current_health: int) -> void:
	if not player or health_textures.size() != 5:
		return

	# Clamp health just in case
	current_health = clamp(current_health, 0, player.max_health)

	# Health thresholds (100,80,60,40,20)
	var index := 0

	if current_health > 80:
		index = 0
	elif current_health > 60:
		index = 1
	elif current_health > 40:
		index = 2
	elif current_health > 20:
		index = 3
	else:
		index = 4

	health_bar.texture = health_textures[index]
