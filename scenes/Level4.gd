extends Node
class_name Level4

# ============================
# Node references
# ============================
@onready var player: MainCharacter = $MainCharacter
@onready var camera: Camera2D = $Camera2D

@onready var enemies_node: Node = $Enemies
@onready var spikes_node: Node = $Spikes
@onready var elevators_node: Node = $Elevators

@onready var interactibles_node: Node = $Interactibles
@onready var codepills_node: Node = $Interactibles/CodePills
@onready var computer: Computer = $Interactibles/Computer

@onready var all_ui: CanvasLayer = $CanvasLayer/AllUi
@onready var game_over_screen: Control = $CanvasLayer/AllUi/GameOverScreen
@onready var mini_ide: MiniIDELVL4 = $CanvasLayer/AllUi/MiniIDELVL4
@onready var instruction_dialogue: InstructionDialogue = $CanvasLayer/AllUi/InstructionDialogue

# ✅ LCD PANEL (SAFE – matches Level1–3)
@onready var lcd_panel := $CanvasLayer/AllUi/LCDPanel if has_node("CanvasLayer/AllUi/LCDPanel") else null

@onready var companion: CompanionRobot = $CompanionRobot

# ============================
# Game state
# ============================
var game_over := false
var collected_scripts: Array[String] = []

# Required C++ instructions
var required_scripts: Array[String] = [
	"Greet the player with a hello message",
	"Add two integers",
	"Subtract two integers",
	"Multiply two integers",
	"Divide two integers",
	"Check if a number is even"
]

# Required code snippets
var required_code_snippets: Array[String] = [
	"void greet() { cout << \"Hello!\"; }",
	"int add(int a, int b) { return a + b; }",
	"int subtract(int a, int b) { return a - b; }",
	"int multiply(int a, int b) { return a * b; }",
	"float divide(int a, int b) { return float(a)/b; }",
	"bool is_even(int n) { return n % 2 == 0; }"
]

@export var camera_smooth_speed := 5.0

# ============================
# READY
# ============================
func _ready() -> void:
	$Panels/Panel1.panel_text = "Welcome to Level 4!\n\nNow you'll learn functions in C++."
	$Panels/Panel2.panel_text = "A function performs a specific task."
	$Panels/Panel3.panel_text = "Example:\nint add(int a, int b) {\n    return a + b;\n}"
	$Panels/Panel4.panel_text = "Variables inside a function have local scope."
	$Panels/Panel5.panel_text = "Void functions do not return a value."

	companion.set_target(player)

	camera.make_current()
	camera.global_position = player.global_position

	player.enable_weapon(preload("res://entities/other-entities/weapon/Laser.tscn"))
	player.died.connect(_on_player_died)

	game_over_screen.visible = false
	all_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	mini_ide.visible = false
	instruction_dialogue.visible = false

	# ✅ LCD PANEL SAFETY
	if lcd_panel:
		lcd_panel.visible = false

	# Elevators
	for elevator in elevators_node.get_children():
		if elevator.has_method("start_movement"):
			elevator.start_movement()

	# Spikes
	for spike in spikes_node.get_children():
		if spike.has_signal("body_entered"):
			spike.body_entered.connect(_on_spike_body_entered)

	# Enemies
	for enemy in enemies_node.get_children():
		enemy.add_to_group("Enemies")

	# Code pills
	for pill in codepills_node.get_children():
		if pill.has_signal("pill_collected"):
			pill.pill_collected.connect(_on_codepill_collected)

	# Computer
	if computer and computer.has_signal("computer_used"):
		computer.computer_used.connect(_on_computer_interacted)

# ============================
# PROCESS LOOP
# ============================
func _process(delta: float) -> void:
	if game_over:
		return

	camera.global_position = camera.global_position.lerp(
		player.global_position,
		camera_smooth_speed * delta
	)

	for enemy in get_tree().get_nodes_in_group("Enemies"):
		if enemy.global_position.distance_to(player.global_position) < 16:
			player.die()

# ============================
# SPIKES
# ============================
func _on_spike_body_entered(body: Node) -> void:
	if body == player:
		player.die()

# ============================
# CODE PILL COLLECTED
# ============================
func _on_codepill_collected(script_text: String) -> void:
	if script_text in collected_scripts:
		return

	collected_scripts.append(script_text)

	if mini_ide.visible and mini_ide.has_method("add_collected_script"):
		mini_ide.add_collected_script(script_text)

# ============================
# COMPUTER INTERACTION
# ============================
func _on_computer_interacted() -> void:
	if instruction_dialogue:
		instruction_dialogue.show_dialogue("""
Welcome to Level 4!

Collect all code pills to build your C++ scripts.
After collecting all pills, type the required functions
in the MiniIDE.
""")
		instruction_dialogue.button_continue.pressed.connect(
			_show_mini_ide,
			CONNECT_ONE_SHOT
		)
	else:
		_show_mini_ide()

# ============================
# SHOW MINI IDE
# ============================
func _show_mini_ide() -> void:
	mini_ide.visible = true

	for pill_text in collected_scripts:
		mini_ide.add_collected_script(pill_text)

	mini_ide.set_required_scripts(required_code_snippets)

	if not mini_ide.is_connected("code_completed", _on_code_completed):
		mini_ide.code_completed.connect(_on_code_completed)

	get_tree().paused = true

# ============================
# CODE COMPLETED
# ============================
func _on_code_completed() -> void:
	get_tree().paused = false
	get_tree().change_scene("res://scenes/Level5.tscn")

# ============================
# GAME OVER
# ============================
func _on_player_died() -> void:
	if game_over:
		return

	game_over = true
	game_over_screen.visible = true
	get_tree().paused = true
