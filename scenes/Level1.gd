extends Node
class_name Level1

@onready var player: MainCharacter = $MainCharacter
@onready var camera: Camera2D = $Camera2D
@onready var spikes: Node = $Spikes
@onready var all_ui: CanvasLayer = $AllUi
@onready var game_over_screen: Control = $AllUi/GameOverScreen
@onready var companion: CompanionRobot = $CompanionRobot

# LCD Panels
@onready var panels_node: Node = $Panels
@onready var instruction_dialogue: InstructionDialogue = $AllUi/InstructionDialogue

func _ready() -> void:
	# Assign texts to panels
	$Panels/Panel1.panel_text = "Welcome to Level 1!\n\nIn this level, you'll learn the basics of C++ \nprogramming.\n\nWe'll start with syntax, variables, and simple output."
	$Panels/Panel2.panel_text = "Variables store data in memory.\n\nC++ requires you to declare the type of variable.\n\nExample:\nint age = 20;\ndouble price = 9.99;"
	$Panels/Panel3.panel_text = "Common C++ data types:\n\n- int: integers\n- float: decimal numbers\n- double: larger decimal numbers\n- char: single characters\n- string: text\n- bool: true/false"
	$Panels/Panel4.panel_text = "Operators perform actions on data.\n\nArithmetic operators: +, -, *, /, %\nComparison operators: ==, !=, >, <, >=, <=\nLogical operators: &&, ||, !"
	$Panels/Panel5.panel_text = "Use 'cout' to display information on the screen.\n\nExample:\n#include <iostream>\nusing namespace std;\n\ncout << \"Hello, World!\" << endl;"
	# Companion robot
	companion.set_target(player)

	# Camera setup (Godot 4)
	camera.make_current()
	camera.global_position = player.global_position

	# UI should work even when paused
	all_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	game_over_screen.visible = false

	# Center Game Over UI
	_setup_game_over_ui()

	# Player death
	player.died.connect(_on_player_died)

	# Spike collisions
	for spike in spikes.get_children():
		if spike is Area2D:
			spike.body_entered.connect(_on_spike_body_entered)

	# --------------------------
	# Setup all LCD Panels
	# --------------------------
	for panel in panels_node.get_children():
		if panel is LCDPanel:
			panel.setup_panel(player, instruction_dialogue)

func _process(_delta: float) -> void:
	# Follow player ONLY while alive
	if is_instance_valid(player):
		camera.global_position = player.global_position

func _on_spike_body_entered(body: Node) -> void:
	if body == player:
		player.die()

func _on_player_died() -> void:
	_show_game_over()

func _show_game_over() -> void:
	game_over_screen.visible = true
	get_tree().paused = true

func _setup_game_over_ui() -> void:
	game_over_screen.anchor_left = 0.5
	game_over_screen.anchor_top = 0.5
	game_over_screen.anchor_right = 0.5
	game_over_screen.anchor_bottom = 0.5
	game_over_screen.position = Vector2.ZERO
