extends Node2D

@export var speed: float = 100          # pixels per second
@export var up_distance: float = 157    # how far the platform moves up from start
@export var down_distance: float = 0    # how far it can descend from start (usually start_position.y)

var direction: int = 0                  # 1 = up, -1 = down, 0 = stopped
var moving: bool = false
var start_position: Vector2

@onready var label: Label = $Label
@onready var area: Area2D = $Area2D
var player_on_platform: bool = false
var player: CharacterBody2D = null

func _ready() -> void:
	start_position = global_position
	label.visible = false
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)

func _process(delta: float) -> void:
	if moving:
		# Move platform
		global_position.y += speed * direction * delta

		# Stop at limits
		if global_position.y <= start_position.y - up_distance:
			global_position.y = start_position.y - up_distance
			moving = false
		elif global_position.y >= start_position.y + down_distance:
			global_position.y = start_position.y + down_distance
			moving = false

		# Move player with platform if standing on it
		if player_on_platform and player:
			player.global_position.y += speed * direction * delta

func _on_body_entered(body: Node) -> void:
	if body.name == "MainCharacter":
		player_on_platform = true
		player = body
		label.visible = true

func _on_body_exited(body: Node) -> void:
	if body.name == "MainCharacter":
		player_on_platform = false
		player = null
		label.visible = false

func _input(event):
	if player_on_platform and event.is_action_pressed("interact"):
		# Determine direction: move up first if at start
		if global_position.y >= start_position.y:  # at base
			direction = -1  # up
		elif global_position.y <= start_position.y - up_distance:  # at top
			direction = 1  # down
		moving = true
		label.visible = false  # hide label while moving

# Optional: stop movement manually
func stop_moving() -> void:
	moving = false
