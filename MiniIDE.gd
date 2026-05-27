extends Control
class_name MiniIDE

signal answer_submitted(correct: bool)

@onready var problem_label: RichTextLabel = $Panel/VBoxContainer/ProblemLabel
@onready var scroll_container: ScrollContainer = $Panel/VBoxContainer/ScrollContainer
@onready var code_snippet: RichTextLabel = $Panel/VBoxContainer/ScrollContainer/CodeSnippet
@onready var input_field: LineEdit = $Panel/VBoxContainer/InputField
@onready var submit_button: Button = $Panel/VBoxContainer/SubmitButton
@onready var feedback_label: Label = $Panel/VBoxContainer/FeedbackLabel

var correct_answer: String = ""

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	submit_button.pressed.connect(_on_submit_pressed)

	problem_label.bbcode_enabled = false
	problem_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	problem_label.fit_content = true

	code_snippet.bbcode_enabled = false
	code_snippet.autowrap_mode = TextServer.AUTOWRAP_OFF
	code_snippet.fit_content = true
	code_snippet.scroll_active = false

	scroll_container.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll_container.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO

func open(problem_text: String, code_text: String, answer: String) -> void:
	correct_answer = answer.strip_edges()
	problem_label.text = problem_text
	code_snippet.text = code_text

	input_field.text = ""
	feedback_label.text = ""
	visible = true
	z_index = 100
	input_field.grab_focus()

	# Instead of pausing the tree, disable player input
	if get_tree().current_scene.has_method("player_disable_input"):
		get_tree().current_scene.player_disable_input()

	await get_tree().process_frame
	scroll_container.scroll_vertical = 0

func _on_submit_pressed() -> void:
	var user_answer := input_field.text.strip_edges()
	var is_correct := user_answer == correct_answer

	feedback_label.text = "✔ Correct!" if is_correct else "✖ Wrong"
	answer_submitted.emit(is_correct)

	await get_tree().create_timer(0.8).timeout
	close()

func close() -> void:
	visible = false
	if get_tree().current_scene.has_method("player_enable_input"):
		get_tree().current_scene.player_enable_input()
