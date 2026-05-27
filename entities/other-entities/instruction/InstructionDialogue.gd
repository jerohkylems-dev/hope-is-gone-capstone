extends Control
class_name InstructionDialogue

# ============================
# Node references
# ============================
@onready var label_text: Label = $VBoxContainer/Label_Title
@onready var background: TextureRect = $Background
@onready var button_skip: Button = $VBoxContainer/HBoxContainer/Button_Skip
@onready var button_continue: Button = $VBoxContainer/HBoxContainer/Button_Continue

# ============================
# State
# ============================
var full_text: String = ""
var char_index: int = 0
var typing_speed: float = 0.05
var typing: bool = false
var timer: Timer

# ============================
# Signals
# ============================
signal finished  # Emit when dialogue ends

# ============================
# READY
# ============================
func _ready() -> void:
	visible = false
	label_text.text = ""
	button_continue.disabled = true

	# Connect buttons
	button_skip.pressed.connect(self._on_skip_pressed)
	button_continue.pressed.connect(self._on_continue_pressed)

	# Timer for typing effect
	timer = Timer.new()
	timer.wait_time = typing_speed
	timer.one_shot = false
	timer.autostart = false
	add_child(timer)
	timer.timeout.connect(self._on_timer_timeout)

# ============================
# PUBLIC API
# ============================
func show_dialogue(text: String) -> void:
	visible = true
	full_text = text
	char_index = 0
	label_text.text = ""
	button_continue.disabled = true
	typing = true
	timer.start()

# ============================
# TIMER CALLBACK
# ============================
func _on_timer_timeout() -> void:
	if char_index >= full_text.length():
		timer.stop()
		typing = false
		button_continue.disabled = false
		return

	label_text.text += full_text[char_index]
	char_index += 1

# ============================
# BUTTONS
# ============================
func _on_skip_pressed() -> void:
	if typing:
		timer.stop()
		label_text.text = full_text
		typing = false
		button_continue.disabled = false
	else:
		visible = false
		emit_signal("finished")  # emit signal when skipped

func _on_continue_pressed() -> void:
	visible = false
	emit_signal("finished")  # emit signal when dialogue continues
