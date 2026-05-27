extends Area2D
class_name Weapon

@export var weapon_name := "LaserGun"
@export var laser_scene: PackedScene = preload("res://entities/other-entities/weapon/Laser.tscn")

@onready var label: Label = $Label

var player_in_range := false
var player_ref: MainCharacter = null

func _ready() -> void:
	label.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	if player_in_range and Input.is_action_just_pressed("interact"):
		_pickup_weapon()

func _on_body_entered(body: Node) -> void:
	if body is MainCharacter:
		player_in_range = true
		player_ref = body
		label.visible = true
		# Set laser_scene meta so player can get it
		set_meta("laser_scene", laser_scene)

func _on_body_exited(body: Node) -> void:
	if body is MainCharacter:
		player_in_range = false
		player_ref = null
		label.visible = false

func _pickup_weapon() -> void:
	if player_ref == null:
		return
	player_ref.can_attack = true
	if has_meta("laser_scene"):
		player_ref.laser_scene = get_meta("laser_scene")
	label.visible = false
	queue_free()
