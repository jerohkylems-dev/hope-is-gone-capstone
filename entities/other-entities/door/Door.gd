extends Node2D
class_name Door

# ============================
# Exported
# ============================
@export_file("*.tscn") var next_scene  # The scene to load

# ============================
# Nodes
# ============================
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var area: Area2D = $Area2D
@onready var label: Label = $Label

# ============================
# Internal state
# ============================
var player_inside := false
var opened := false
var transitioning := false
var player: Node = null

# ============================
# Ready
# ============================
func _ready():
	label.visible = false
	sprite.play("closed")  # Start with closed animation

	# Connect Area2D signals
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	sprite.animation_finished.connect(_on_anim_finished)

	# Find the player node directly
	player = get_tree().get_current_scene().get_node_or_null("MainCharacter")
	if player == null:
		print("Warning: MainCharacter node not found in scene! Door won't work.")

# ============================
# Process input
# ============================
func _process(_delta):
	# Only open the door if the player is inside and presses interact
	if player_inside and not opened and Input.is_action_just_pressed("interact"):
		opened = true
		label.visible = false
		sprite.play("open")  # Play the open animation
		print("Door opened!")  # Debug

# ============================
# Player enters area
# ============================
func _on_body_entered(body):
	if body == player:
		player_inside = true
		label.visible = true  # Show "Press E"
		print("Player entered door area")  # Debug

# ============================
# Player exits area
# ============================
func _on_body_exited(body):
	if body == player:
		player_inside = false
		label.visible = false
		print("Player exited door area")  # Debug

# ============================
# Animation finished
# ============================
func _on_anim_finished():
	if transitioning:
		return
	if sprite.animation == "open":
		transitioning = true
		print("Door animation finished, changing scene to:", next_scene)
		get_tree().change_scene_to_file(next_scene)
