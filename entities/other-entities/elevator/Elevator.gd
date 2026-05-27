extends CharacterBody2D
class_name Elevator

@export var linked_elevator: NodePath  # The elevator this one links to

@onready var area: Area2D = $Area2D
@onready var exit_point: Marker2D = $ExitPoint
@onready var label: Label = $Label

var player: MainCharacter = null
var can_teleport := true

func _ready():
	# Hide label initially
	label.visible = false
	# Connect signals for detection
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _process(_delta):
	# Teleport player when in range and presses "interact"
	if player and Input.is_action_just_pressed("interact"):
		teleport_player()

func _on_body_entered(body):
	if body is MainCharacter:
		player = body
		label.visible = true  # Show the label when player enters

func _on_body_exited(body):
	if body is MainCharacter:
		player = null
		label.visible = false  # Hide the label when player leaves

func teleport_player():
	if not can_teleport:
		return
	if linked_elevator == NodePath("") or player == null:
		return

	var target: Elevator = get_node(linked_elevator)
	if target == null:
		return

	can_teleport = false
	player.global_position = target.exit_point.global_position

	# Add a small cooldown to avoid instant re-teleport
	await get_tree().create_timer(0.3).timeout
	can_teleport = true
