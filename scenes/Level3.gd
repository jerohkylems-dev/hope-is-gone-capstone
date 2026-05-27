extends Node
class_name Level3

# ============================
# Node references
# ============================
@onready var player: MainCharacter = $MainCharacter
@onready var camera: Camera2D = $Camera2D
@onready var enemies_node: Node = $Enemies
@onready var spikes_node: Node = $Spikes
@onready var elevators_node: Node = $Elevators

@onready var gate: Node2D = $Gate
@onready var gate_area: Area2D = $Gate/Area2D
@onready var gate_label: Label = $Gate/Label

@onready var usb_key: CharacterBody2D = $USBKey
@onready var usb_label: Label = $USBKey/Label

@onready var all_ui: CanvasLayer = $CanvasLayer/AllUi
@onready var game_over_screen: Control = $CanvasLayer/AllUi/GameOverScreen

# ✅ LCD PANEL (SAFE)
@onready var lcd_panel := $CanvasLayer/AllUi/LCDPanel if has_node("CanvasLayer/AllUi/LCDPanel") else null

@onready var companion: CompanionRobot = $CompanionRobot

# Looping logic
@onready var loop_start: Marker2D = $LoopStart
@onready var loop_end: Area2D = $LoopEnd
@onready var loop_timer: Timer = $LoopTimer
@onready var timer_label: Label = $CanvasLayer/TimerLabel

# Computer interaction
@onready var computer: Node2D = $ComputerLVL3
@onready var computer_area: Area2D = $ComputerLVL3/Area2D
@onready var computer_label: Label = $ComputerLVL3/Label

# Instruction dialogue
@onready var instruction_dialogue: InstructionDialogue = $CanvasLayer/AllUi/InstructionDialogue

# ============================
# State
# ============================
var game_over := false
var has_usb_key := false
var loop_active := false
var loop_started := false
var timer_value := 5.0

@export var camera_smooth_speed := 5.0

# ============================
# READY
# ============================
func _ready() -> void:
	$Panels/Panel1.panel_text = "Welcome to Level 3!\n\nHere you'll learn loops in C++."
	$Panels/Panel2.panel_text = "The 'for' loop repeats code a known number of times."
	$Panels/Panel3.panel_text = "The 'while' loop runs while a condition is true."
	$Panels/Panel4.panel_text = "The 'do-while' loop runs at least once."
	$Panels/Panel5.panel_text = "Use 'break' and 'continue' to control loops."

	companion.set_target(player)

	camera.make_current()
	camera.global_position = player.global_position

	player.enable_weapon(preload("res://entities/other-entities/weapon/Laser.tscn"))
	player.died.connect(_on_player_died)

	game_over_screen.visible = false
	all_ui.process_mode = Node.PROCESS_MODE_ALWAYS

	usb_label.visible = false
	gate_label.visible = false
	computer_label.visible = false
	timer_label.visible = false

	# ✅ LCD PANEL SAFETY
	if lcd_panel:
		lcd_panel.visible = false

	for elevator in elevators_node.get_children():
		if elevator.has_method("start_movement"):
			elevator.start_movement()

	for spike in spikes_node.get_children():
		if spike.has_signal("body_entered"):
			spike.body_entered.connect(_on_spike_body_entered)

	for enemy in enemies_node.get_children():
		enemy.add_to_group("Enemies")

	instruction_dialogue.finished.connect(_on_instruction_finished)
	loop_timer.timeout.connect(_on_LoopTimer_timeout)
	loop_end.body_entered.connect(_on_LoopEnd_body_entered)

# ============================
# PROCESS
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

	_handle_usb_interaction()
	_handle_gate_interaction()

	if loop_active:
		timer_value = max(timer_value - delta, 0)
		update_timer_label()

	if not loop_started and computer_area.get_overlapping_bodies().has(player):
		computer_label.visible = true
		if Input.is_action_just_pressed("interact") and not instruction_dialogue.visible:
			instruction_dialogue.show_dialogue(
				"Reach the end before the timer runs out!"
			)
	else:
		computer_label.visible = false

# ============================
# USB KEY
# ============================
func _handle_usb_interaction() -> void:
	if has_usb_key or usb_key == null:
		return

	if player.global_position.distance_to(usb_key.global_position) < 32:
		usb_label.visible = true
		if Input.is_action_just_pressed("interact"):
			has_usb_key = true
			usb_key.queue_free()
	else:
		usb_label.visible = false

# ============================
# GATE
# ============================
func _handle_gate_interaction() -> void:
	if gate.opened:
		return

	if gate_area.get_overlapping_bodies().has(player):
		gate_label.visible = true
		if Input.is_action_just_pressed("interact") and has_usb_key:
			gate.open_gate()
	else:
		gate_label.visible = false

# ============================
# SPIKES
# ============================
func _on_spike_body_entered(body: Node) -> void:
	if body == player:
		player.die()

# ============================
# LOOP SYSTEM
# ============================
func start_loop() -> void:
	loop_active = true
	loop_started = true
	timer_value = loop_timer.wait_time
	timer_label.visible = true
	update_timer_label()
	loop_timer.start()

func _on_LoopTimer_timeout() -> void:
	if loop_active:
		reset_loop()

func reset_loop() -> void:
	player.global_position = loop_start.global_position
	timer_value = loop_timer.wait_time
	update_timer_label()
	loop_timer.start()

func _on_LoopEnd_body_entered(body: Node) -> void:
	if body == player:
		end_loop()

func end_loop() -> void:
	loop_active = false
	loop_timer.stop()
	timer_label.visible = false
	timer_value = 0

func update_timer_label() -> void:
	timer_label.text = "Time: " + str(round(timer_value))

# ============================
# CALLBACKS
# ============================
func _on_instruction_finished() -> void:
	start_loop()

# ============================
# GAME OVER
# ============================
func _on_player_died() -> void:
	if game_over:
		return
	game_over = true
	game_over_screen.visible = true
	get_tree().paused = true
