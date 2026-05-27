extends Node2D
class_name CodePill

signal pill_collected(script_text: String)

@export var script_text: String
@onready var prompt_label: Label = $Label
@onready var area: Area2D = $Area2D   # Reference the child Area2D

var player_inside := false
var collected := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # allow _process even when paused
	prompt_label.visible = false

	# Connect signals from child Area2D
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node) -> void:
	if body is MainCharacter:
		player_inside = true
		prompt_label.visible = true

func _on_body_exited(body: Node) -> void:
	if body is MainCharacter:
		player_inside = false
		prompt_label.visible = false

func _process(_delta: float) -> void:
	if collected:
		return

	if player_inside and Input.is_action_just_pressed("interact"):
		collected = true
		emit_signal("pill_collected", script_text)
		queue_free()
