extends Area2D
class_name Diamond

signal interacted(id: int)

@export var diamond_id := 0
var player_inside := false

@onready var prompt: Label = $Label   # "Press E"

func _ready() -> void:
	prompt.visible = false
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)

func _process(_delta: float) -> void:
	if player_inside and Input.is_action_just_pressed("interact"):
		emit_signal("interacted", diamond_id)

func _on_enter(body: Node) -> void:
	if body is MainCharacter:
		player_inside = true
		prompt.visible = true

func _on_exit(body: Node) -> void:
	if body is MainCharacter:
		player_inside = false
		prompt.visible = false
