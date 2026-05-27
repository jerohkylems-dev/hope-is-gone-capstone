extends Camera2D

@export var target: Node2D  # assign MainCharacter in inspector
@export var smooth_speed := 5.0

func _process(delta: float) -> void:
	if target:
		# Smooth follow using Vector2.lerp
		global_position = global_position.lerp(target.global_position, smooth_speed * delta)
