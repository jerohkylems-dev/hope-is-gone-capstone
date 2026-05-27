extends Node
class_name Level2

# ============================
# NODE REFERENCES
# ============================
@onready var player: MainCharacter = $MainCharacter
@onready var camera: Camera2D = $Camera2D
@onready var enemies_node: Node = $Enemies
@onready var spikes_node: Node = $Spikes
@onready var elevators_node: Node = $Elevators
@onready var puzzle_blocks := $PuzzleBlocks.get_children()
@onready var diamonds := $Diamonds.get_children()

@onready var mini_ide: MiniIDE = $CanvasLayer/MiniIDE
@onready var all_ui: CanvasLayer = $CanvasLayer/AllUi
@onready var game_over_screen: Control = $CanvasLayer/AllUi/GameOverScreen
@onready var boss_battle: BossBattle = $CanvasLayer/BossBattle
@onready var ui_script: Ui = $CanvasLayer/AllUi/UI
@onready var companion: CompanionRobot = $CompanionRobot
@onready var instruction_dialogue: InstructionDialogue = $CanvasLayer/AllUi/InstructionDialogue
@onready var panels_node: Node = $Panels

# ============================
# BOSS SCENE
# ============================
@onready var boss_scene := preload("res://entities/enemies/boss/level2/Boss.tscn")
var boss_node: Node2D

# ============================
# GAME STATE
# ============================
var game_over := false
var current_puzzle := -1

# ============================
# CAMERA SETTINGS
# ============================
@export var camera_smooth_speed := 5.0

# ============================
# READY
# ============================
func _ready() -> void:
	# Panel texts
	$Panels/Panel1.panel_text = "Welcome to Level 2!\n\nLearn decision-making in C++ using conditionals."
	$Panels/Panel2.panel_text = "The if statement runs code when a condition is true."
	$Panels/Panel3.panel_text = "else runs when the if condition is false."
	$Panels/Panel4.panel_text = "else if checks multiple conditions."
	$Panels/Panel5.panel_text = "Logical operators:\n&& (AND)  || (OR)  ! (NOT)"

	# Setup panels
	for panel in panels_node.get_children():
		if panel is LCDPanel:
			panel.setup_panel(player, instruction_dialogue)

	companion.set_target(player)

	# Camera
	camera.make_current()
	camera.global_position = player.global_position

	# UI
	all_ui.process_mode = Node.PROCESS_MODE_ALWAYS
	mini_ide.process_mode = Node.PROCESS_MODE_ALWAYS
	game_over_screen.visible = false
	boss_battle.visible = false
	mini_ide.visible = true

	# Connect signals
	player.died.connect(_on_player_died)
	mini_ide.answer_submitted.connect(_on_answer_submitted)

	# Spikes
	for spike in spikes_node.get_children():
		if spike is Area2D:
			spike.body_entered.connect(_on_spike_body_entered)

	# Elevators
	for elevator in elevators_node.get_children():
		if elevator.has_method("start_movement"):
			elevator.start_movement()

	# Enemies
	for enemy in enemies_node.get_children():
		enemy.add_to_group("Enemies")

	# Diamonds
	for i in range(diamonds.size()):
		var d = diamonds[i]
		if d is Diamond:
			d.diamond_id = i
			# Make sure we use "interacted" signal correctly
			d.interacted.connect(Callable(self, "_on_diamond_interacted"))

	# Enable player weapon
	player.enable_weapon(preload("res://entities/other-entities/weapon/Laser.tscn"))


# ============================
# DIAMOND INTERACTION
# ============================
func _on_diamond_interacted(id: int) -> void:
	current_puzzle = id

	if id == 2:
		await get_tree().create_timer(0.2).timeout
		trigger_boss_battle()
		return

	var c = get_challenge(id)
	if mini_ide:
		mini_ide.open(c.problem, c.code, c.answer)


# ============================
# MINIIDE ANSWER
# ============================
func _on_answer_submitted(correct: bool) -> void:
	if current_puzzle < 0:
		return

	var puzzle := puzzle_blocks[current_puzzle]
	var stairs: TileMap = puzzle.get_node_or_null("Stairs")
	var walls: TileMap = puzzle.get_node_or_null("Walls")

	match current_puzzle:
		0:
			if correct:
				_disable_tilemap(stairs)
				_disable_tilemap(walls)
		1:
			if correct:
				_disable_tilemap(walls)
			else:
				_disable_tilemap(stairs)
				_disable_tilemap(walls)


# ============================
# CHALLENGES
# ============================
func get_challenge(id: int) -> Dictionary:
	var challenges := [
		{
			"problem": "C++ Conditional Challenge 1:\n\nWhat is the output?",
			"code": "#include <iostream>\nusing namespace std;\nint main() {\n\tint x=10;\n\tif(x>5){ cout<<\"Yes\"; }\n\telse{ cout<<\"No\"; }\n\treturn 0;\n}",
			"answer": "Yes"
		},
		{
			"problem": "C++ Conditional Challenge 2:\n\nWhat is printed?",
			"code": "#include <iostream>\nusing namespace std;\nint main() {\n\tint score=45;\n\tif(score>=75){ cout<<\"High\"; }\n\telse if(score>=50){ cout<<\"Medium\"; }\n\telse{ cout<<\"Low\"; }\n\treturn 0;\n}",
			"answer": "Low"
		},
		{
			"problem": "BOSS BATTLE ⚔️\n\nType the exact code to defeat the boss!",
			"code": "#include <iostream>\nusing namespace std;\nint main() {\n\tint sum=0;\n\tfor(int i=1;i<=5;i++){\n\t\tsum+=i;\n\t}\n\tcout<<sum;\n\treturn 0;\n}",
			"answer": "15"
		}
	]
	return challenges[id]


# ============================
# BOSS TRIGGER
# ============================
func trigger_boss_battle() -> void:
	if boss_node:
		return

	# Hide MiniIDE for battle
	mini_ide.visible = false

	# Spawn boss in the world
	boss_node = boss_scene.instantiate()
	boss_node.position = Vector2(1200, 300)
	add_child(boss_node)

	# Hide player and enemies
	player.visible = false
	for enemy in enemies_node.get_children():
		enemy.visible = false

	# Show BossBattle scene
	boss_battle.visible = true
	boss_battle.start_battle(player, boss_node, _on_boss_defeated)


func _on_boss_defeated() -> void:
	if boss_node:
		boss_node.queue_free()
		boss_node = null

	# Hide BossBattle
	boss_battle.visible = false

	# Restore player and enemies
	player.visible = true
	mini_ide.visible = true
	for enemy in enemies_node.get_children():
		enemy.visible = true


# ============================
# TILEMAP HELPERS
# ============================
func _disable_tilemap(tilemap: TileMap) -> void:
	if not tilemap:
		return
	tilemap.visible = false
	for body in tilemap.get_children():
		if body is StaticBody2D:
			body.visible = false
			for shape in body.get_children():
				if shape is CollisionShape2D:
					shape.disabled = true

func _enable_tilemap(tilemap: TileMap) -> void:
	if not tilemap:
		return
	tilemap.visible = true
	for body in tilemap.get_children():
		if body is StaticBody2D:
			body.visible = true
			for shape in body.get_children():
				if shape is CollisionShape2D:
					shape.disabled = false


# ============================
# SPIKES
# ============================
func _on_spike_body_entered(body: Node) -> void:
	if body == player and not game_over:
		player.die()


# ============================
# CAMERA & ENEMY LOGIC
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


# ============================
# PLAYER DEATH
# ============================
func _on_player_died() -> void:
	if game_over:
		return
	game_over = true
	game_over_screen.visible = true
	get_tree().paused = true


# ============================
# PLAYER INPUT FOR MINIIDE
# ============================


func player_enable_input() -> void:
	if player:
		player.can_move = true
