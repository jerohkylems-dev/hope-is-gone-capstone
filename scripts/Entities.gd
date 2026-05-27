extends CharacterBody2D
class_name Entities

# ============================
# Base Stats
# ============================
@export var speed: float = 150.0
var direction: Vector2 = Vector2.ZERO

# ============================
# Components
# ============================
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

# ============================
# Movement Helper
# ============================
func move_entity() -> void:
	velocity.x = direction.x * speed
	move_and_slide()

# ============================
# Animation Helper (ONE ONLY)
# ============================
func play(anim_name: String) -> void:
	if sprite and sprite.animation != anim_name:
		sprite.play(anim_name)

# ============================
# Facing Direction
# ============================
func update_facing() -> void:
	if direction.x != 0:
		sprite.flip_h = direction.x < 0

# ============================
# Damage / Death
# ============================
func take_damage(amount := 1) -> void:
	print("%s took damage: %s" % [name, amount])

func die() -> void:
	queue_free()
