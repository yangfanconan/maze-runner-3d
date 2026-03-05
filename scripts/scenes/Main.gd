extends Node3D

@onready var player: FirstPersonController = $Player
@onready var skill_system: SkillSystem = $Player/SkillSystem
@onready var level_manager: LevelManager = $LevelManager
@onready var maze_container: Node3D = $MazeContainer
@onready var hud: CanvasLayer = $HUD

var god_mode_enabled: bool = false

func _ready() -> void:
	call_deferred("_setup_game")

func _setup_game() -> void:
	level_manager.setup(maze_container, player)
	skill_system.setup(player, null)
	hud.setup(skill_system, level_manager, player)
	
	level_manager.level_timeout.connect(_on_level_timeout)
	
	_start_game()

func _start_game() -> void:
	var level_to_load = GameManager.current_level
	if level_to_load < 1:
		level_to_load = 1
	
	print("Loading level: ", level_to_load, " (GameManager.current_level = ", GameManager.current_level, ")")
	
	level_manager.load_level(level_to_load)
	skill_system.setup(player, level_manager.current_maze)
	GameManager.start_level(level_to_load)
	
	player.set_mouse_captured(true)

func _input(event: InputEvent) -> void:
	if GameManager == null:
		return
	
	if event is InputEventKey and event.keycode == KEY_Y and event.pressed:
		toggle_god_mode()
		return
	
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	
	if event.is_action_pressed("skill_path_highlight"):
		skill_system.use_skill("path_highlight")
	elif event.is_action_pressed("skill_teleport"):
		skill_system.use_skill("teleport")
	elif event.is_action_pressed("skill_break_wall"):
		skill_system.use_skill("break_wall")

func toggle_god_mode() -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	
	god_mode_enabled = not god_mode_enabled
	
	if hud != null and hud.has_method("set_god_mode"):
		hud.set_god_mode(god_mode_enabled, level_manager.current_maze, player)
	
	print("God Mode: ", "ON" if god_mode_enabled else "OFF")

func _on_level_timeout() -> void:
	GameManager.current_state = GameManager.GameState.GAME_OVER
	GameManager.level_timeout.emit()
