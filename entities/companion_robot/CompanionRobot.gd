extends CharacterBody2D
class_name CompanionRobot

# ============================
# Settings
# ============================
@export var follow_distance: float = 40.0
@export var move_speed: float = 120.0
@export var smooth_factor: float = 0.15
@export var floating_strength: float = 2.0
@export var floating_speed: float = 5.0

# ============================
# Node References
# ============================
@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

# ============================
# State
# ============================
var target: Node2D = null
var follow_enabled: bool = true
var base_y: float

# ============================
# Ready
# ============================
func _ready() -> void:
	base_y = anim.position.y
	anim.play()   # single animation (idle = follow)

# ============================
# Public API (called by Levels)
# ============================
func set_target(player: Node2D) -> void:
	target = player

func enable_follow() -> void:
	follow_enabled = true

func disable_follow() -> void:
	follow_enabled = false
	velocity = Vector2.ZERO

# ============================
# Follow Logic
# ============================
func _physics_process(delta: float) -> void:
	if not follow_enabled or target == null:
		return

	var distance := global_position.distance_to(target.global_position)

	if distance > follow_distance:
		var direction := (target.global_position - global_position).normalized()
		var desired_velocity := direction * move_speed
		velocity = velocity.lerp(desired_velocity, smooth_factor)
	else:
		velocity = Vector2.ZERO

	move_and_slide()

# ============================
# Floating Effect (Visual Only)
# ============================
func _process(delta: float) -> void:
	anim.position.y = base_y + sin(Time.get_ticks_msec() * 0.001 * floating_speed) * floating_strength
