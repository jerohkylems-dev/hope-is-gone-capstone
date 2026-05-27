extends Node2D

@onready var anim: AnimatedSprite2D = $gate_sprite
@onready var label: Label = $Label
@onready var body_collision: CollisionShape2D = $CollisionShape2D

var opened := false

func _ready() -> void:
	label.visible = false

	# Disable looping for the "open" animation (Godot 4 way)
	if anim.sprite_frames and anim.sprite_frames.has_animation("open"):
		anim.sprite_frames.set_animation_loop("open", false)

	anim.animation_finished.connect(_on_open_finished)

func open_gate() -> void:
	if opened:
		return

	opened = true
	label.visible = false
	body_collision.disabled = true

	anim.play("open")

func _on_open_finished() -> void:
	# Make the whole gate invisible after opening
	visible = false
