extends Node2D
class_name ComputerLVL3

# Node references
@onready var area: Area2D = $Area2D
@onready var label: Label = $Label  # "Press E"

func _ready() -> void:
	label.visible = false
