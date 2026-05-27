extends Node2D
class_name LCDPanel

# ============================
# Exported
# ============================
@export var panel_text: String = "Default lesson text"

# ============================
# Node references
# ============================
@onready var label: Label = $Label
@onready var area: Area2D = $Area2D  # Add an Area2D to the panel scene

# ============================
# Internal state
# ============================
var player: Node = null
var instruction_dialogue: InstructionDialogue = null
var player_inside: bool = false  # Tracks if player is inside the panel area

# ============================
# SETUP
# ============================
func setup_panel(_player: Node, _instruction_dialogue: InstructionDialogue) -> void:
	player = _player
	instruction_dialogue = _instruction_dialogue
	label.visible = false

	# Connect Area2D signals
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

# ============================
# SIGNALS
# ============================
func _on_body_entered(body: Node) -> void:
	if body == player:
		player_inside = true
		label.visible = true

func _on_body_exited(body: Node) -> void:
	if body == player:
		player_inside = false
		label.visible = false

# ============================
# PROCESS
# ============================
func _process(_delta: float) -> void:
	if player_inside and Input.is_action_just_pressed("interact") and not instruction_dialogue.visible:
		instruction_dialogue.show_dialogue(panel_text)
