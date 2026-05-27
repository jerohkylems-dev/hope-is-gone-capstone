extends Node2D
class_name Computer

# ============================
# Node references
# ============================
@onready var area: Area2D = $Area2D
@onready var label: Label = $Label

# ============================
# State
# ============================
var player_in_range := false

# ============================
# READY
# ============================
func _ready() -> void:
	label.visible = false
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

# ============================
# PROCESS
# ============================
func _process(_delta: float) -> void:
	if player_in_range and Input.is_action_just_pressed("interact"):
		open_computer()

# ============================
# INTERACTION
# ============================
func open_computer() -> void:
	# We emit a signal instead of hard-coding MiniIDE
	emit_signal("computer_used")

# ============================
# AREA SIGNALS
# ============================
func _on_body_entered(body: Node) -> void:
	if body is MainCharacter:
		player_in_range = true
		label.visible = true
		label.text = "Press E"

func _on_body_exited(body: Node) -> void:
	if body is MainCharacter:
		player_in_range = false
		label.visible = false

# ============================
# SIGNALS
# ============================
signal computer_used
