extends Control
class_name MiniIDELVL4

# ============================
# Node references
# ============================
@onready var code_list: ItemList = $Panel/VBoxContainer/HBoxContainer/CodeList
@onready var code_editor: TextEdit = $Panel/VBoxContainer/HBoxContainer/CodeEditor
@onready var status_label: Label = $Panel/VBoxContainer/StatusLabel
@onready var run_button: Button = $Panel/VBoxContainer/HBoxContainer2/RunButton
@onready var close_button: Button = $Panel/VBoxContainer/HBoxContainer2/CloseButton

# ============================
# State
# ============================
var collected_scripts: Array[String] = []
var required_scripts: Array[String] = []

# ============================
# READY
# ============================
func _ready() -> void:
	visible = false
	status_label.text = ""
	code_editor.text = ""
	code_editor.placeholder_text = "// Type your C++ code here"

	# Make TextEdit typing area bigger
	code_editor.set_custom_minimum_size(Vector2(300, 300))  # width x height

	run_button.pressed.connect(Callable(self, "_on_run_pressed"))
	close_button.pressed.connect(Callable(self, "_on_close_pressed"))

# ============================
# SET REQUIRED SCRIPTS
# ============================
func set_required_scripts(scripts: Array[String]) -> void:
	required_scripts = scripts.duplicate()

# ============================
# ADD COLLECTED PILL
# ============================
func add_collected_script(script: String) -> void:
	if script in collected_scripts:
		return
	collected_scripts.append(script)
	refresh_code_list()

# ============================
# REFRESH ITEM LIST (display collected pills)
# ============================
func refresh_code_list() -> void:
	code_list.clear()
	for script in collected_scripts:
		# Only show the pill text in the list for reference
		code_list.add_item(script)

# ============================
# RUN / VALIDATE
# ============================
func _on_run_pressed() -> void:
	var typed_code := code_editor.text.strip_edges()
	if typed_code.is_empty():
		status_label.text = "❌ No code typed"
		return

	for required in required_scripts:
		if not typed_code.contains(required):
			status_label.text = "❌ Missing required function"
			return

	status_label.text = "✅ Code is correct!"
	emit_signal("code_completed")

# ============================
# CLOSE IDE
# ============================
func _on_close_pressed() -> void:
	visible = false
	get_tree().paused = false

# ============================
# SIGNALS
# ============================
signal code_completed
