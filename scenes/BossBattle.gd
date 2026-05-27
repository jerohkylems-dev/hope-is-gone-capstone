extends CanvasLayer
class_name BossBattle

enum Turn { PLAYER, BOSS }

# ==========================
# UI references
# ==========================
@onready var boss_ui: CanvasLayer = $BossBattleUI
@onready var falling_code_wrapper: Control = boss_ui.get_node("FallingCodeWrapper")
@onready var falling_code: RichTextLabel = falling_code_wrapper.get_node("FallingCode")
@onready var typed_summary: RichTextLabel = boss_ui.get_node("TypedSummary/RichTextLabel")
@onready var typing_input: LineEdit = boss_ui.get_node("TypingInput")
@onready var turn_info: RichTextLabel = boss_ui.get_node("TurnInfo")
@onready var health_bar: Sprite2D = $Boss/HealthBar 

# ==========================
# Battle state
# ==========================
var player_ref
var boss_ref
var on_battle_end: Callable
var turn := Turn.PLAYER
var line_index := 0

var code_lines := [
	"#include <iostream>",
	"using namespace std;",
	"",
	"int main() {",
	"    int total = 0;",
	"    for(int i = 1; i <= 5; i++) {",
	"        total += i;",
	"        cout << total << endl;",
	"    }",
	"    return 0;",
	"}"
]

@export var fall_speed := 60.0  # pixels per second

# ==========================
# READY
# ==========================
func _ready() -> void:
	boss_ui.visible = false
	if typing_input:
		typing_input.text_submitted.connect(_on_submit)
		typing_input.clear()
	if typed_summary:
		typed_summary.clear()
	if turn_info:
		turn_info.text = ""
	if falling_code:
		falling_code.clear()
		falling_code.position.y = 0

# ==========================
# Start the battle
# ==========================
func start_battle(player, boss, callback: Callable) -> void:
	player_ref = player
	boss_ref = boss
	on_battle_end = callback
	line_index = 0

	# Reset UI
	if typed_summary:
		typed_summary.clear()
	if typing_input:
		typing_input.clear()
		typing_input.editable = true
		typing_input.grab_focus()
	if falling_code:
		falling_code.clear()
		falling_code.position.y = 0

	turn = Turn.PLAYER
	if turn_info:
		turn_info.text = "Your Turn"

	# Reset boss health
	if boss_ref and boss_ref.has_node("HealthBar"):
		var bar: Sprite2D = boss_ref.get_node("HealthBar")
		bar.scale.x = 1.0

	boss_ui.visible = true
	if boss_ref:
		boss_ref.visible = true
		if boss_ref.has_method("play"):
			boss_ref.play("idle")

	show_line()

# ==========================
# Show current line
# ==========================
func show_line() -> void:
	if line_index < code_lines.size() and falling_code:
		falling_code.clear()
		falling_code.append_text(code_lines[line_index])
		falling_code.position.y = 0

# ==========================
# Process falling code movement
# ==========================
func _process(delta: float) -> void:
	if not boss_ui.visible or turn != Turn.PLAYER:
		return

	if falling_code and falling_code.text != "":
		falling_code.position.y += fall_speed * delta
		if falling_code.position.y > falling_code_wrapper.rect_size.y:
			falling_code.position.y = 0  # reset to top

# ==========================
# Handle typing input
# ==========================
func _on_submit(text: String) -> void:
	if turn != Turn.PLAYER or typing_input == null:
		return

	typing_input.editable = false

	if line_index >= code_lines.size():
		return

	if text.strip_edges() == code_lines[line_index]:
		handle_correct()
	else:
		start_boss_turn()

# ==========================
# Handle correct typing
# ==========================
func handle_correct() -> void:
	# Append typed line to summary
	if typed_summary:
		typed_summary.append_text(code_lines[line_index] + "\n")
		var container = typed_summary.get_parent() as ScrollContainer
		if container:
			container.scroll_vertical = container.get_v_scrollbar().max_value

	# Damage boss
	if boss_ref and boss_ref.has_method("take_damage"):
		boss_ref.take_damage(15)
		update_boss_health()

	line_index += 1

	if line_index >= code_lines.size():
		end_battle()
	else:
		if typing_input:
			typing_input.text = ""
			typing_input.editable = true
			typing_input.grab_focus()
		show_line()

# ==========================
# Boss turn
# ==========================
func start_boss_turn() -> void:
	turn = Turn.BOSS
	if turn_info:
		turn_info.text = "Boss Turn!"

	if boss_ref and boss_ref.has_method("play"):
		boss_ref.play("attack")

	await get_tree().create_timer(0.8).timeout

	if player_ref and player_ref.has_method("take_damage"):
		player_ref.take_damage(20)

	await get_tree().create_timer(0.3).timeout

	# Back to player
	turn = Turn.PLAYER
	if turn_info:
		turn_info.text = "Your Turn"
	if typing_input:
		typing_input.text = ""
		typing_input.editable = true
		typing_input.grab_focus()

	show_line()

# ==========================
# End battle
# ==========================
func end_battle() -> void:
	if falling_code:
		falling_code.clear()
		falling_code.append_text("[center]BOSS DEFEATED[/center]")

	if typing_input:
		typing_input.editable = false

	await get_tree().create_timer(1.0).timeout

	boss_ui.visible = false
	if boss_ref:
		boss_ref.visible = false

	if on_battle_end:
		on_battle_end.call()

# ==========================
# Update boss health bar
# ==========================
func update_boss_health() -> void:
	if boss_ref and boss_ref.has_node("HealthBar"):
		var bar: Sprite2D = boss_ref.get_node("HealthBar")
		if bar:
			var ratio: float = float(boss_ref.health) / float(boss_ref.max_health)
			bar.scale.x = clamp(ratio, 0, 1)
