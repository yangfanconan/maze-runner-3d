extends CanvasLayer

@onready var level_label: Label = $MarginContainer/VBoxContainer/TopBar/LevelLabel
@onready var timer_label: Label = $MarginContainer/VBoxContainer/TopBar/TimerLabel
@onready var timer_progress: ProgressBar = $MarginContainer/VBoxContainer/TopBar/TimerProgress
@onready var energy_bar: ProgressBar = $MarginContainer/VBoxContainer/EnergyBar
@onready var energy_label: Label = $MarginContainer/VBoxContainer/EnergyLabel

@onready var skill_1_button: Button = $MarginContainer/VBoxContainer/SkillBar/Skill1
@onready var skill_2_button: Button = $MarginContainer/VBoxContainer/SkillBar/Skill2
@onready var skill_3_button: Button = $MarginContainer/VBoxContainer/SkillBar/Skill3

@onready var pause_menu: Control = $PauseMenu
@onready var level_complete_panel: Control = $LevelCompletePanel
@onready var game_over_panel: Control = $GameOverPanel

var skill_system: SkillSystem
var level_manager: LevelManager
var player: FirstPersonController

var god_mode_panel: Control
var god_mode_minimap: Control
var god_mode_label: Label
var current_maze: MazeGenerator
var player_ref: FirstPersonController
var god_mode_active: bool = false

const CELL_SIZE: int = 8

func _ready() -> void:
	setup_ui()
	_create_god_mode_panel()

func setup_ui() -> void:
	if pause_menu != null:
		pause_menu.hide()
	if level_complete_panel != null:
		level_complete_panel.hide()
	if game_over_panel != null:
		game_over_panel.hide()

func _create_god_mode_panel() -> void:
	god_mode_panel = Control.new()
	god_mode_panel.name = "GodModePanel"
	god_mode_panel.visible = false
	god_mode_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	god_mode_panel.offset_left = -260
	god_mode_panel.offset_top = 10
	god_mode_panel.offset_right = -10
	god_mode_panel.offset_bottom = 270
	add_child(god_mode_panel)
	
	var background = ColorRect.new()
	background.name = "Background"
	background.color = Color(0, 0, 0, 0.8)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	god_mode_panel.add_child(background)
	
	god_mode_label = Label.new()
	god_mode_label.name = "Label"
	god_mode_label.text = "上帝模式 (Y键关闭)"
	god_mode_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	god_mode_label.add_theme_color_override("font_color", Color(1, 1, 0))
	god_mode_label.offset_left = 0
	god_mode_label.offset_top = 5
	god_mode_label.offset_right = 250
	god_mode_label.offset_bottom = 25
	god_mode_panel.add_child(god_mode_label)
	
	god_mode_minimap = Control.new()
	god_mode_minimap.name = "Minimap"
	god_mode_minimap.set_anchors_preset(Control.PRESET_FULL_RECT)
	god_mode_minimap.offset_left = 5
	god_mode_minimap.offset_top = 25
	god_mode_minimap.offset_right = -5
	god_mode_minimap.offset_bottom = -5
	god_mode_minimap.draw.connect(_draw_minimap)
	god_mode_panel.add_child(god_mode_minimap)

func setup(skills: SkillSystem, level: LevelManager, controller: FirstPersonController) -> void:
	skill_system = skills
	level_manager = level
	player = controller
	
	if GameManager != null:
		GameManager.level_completed.connect(_on_level_completed)
		GameManager.level_timeout.connect(_on_level_timeout)

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		toggle_pause()
	
	if god_mode_active and god_mode_minimap != null:
		god_mode_minimap.queue_redraw()
	
	update_hud_info()

func update_hud_info() -> void:
	if level_label != null and GameManager != null:
		level_label.text = "关卡 " + str(GameManager.current_level)

func toggle_pause() -> void:
	if GameManager == null:
		return
	if GameManager.current_state == GameManager.GameState.PLAYING:
		GameManager.pause_game()
		if player != null:
			player.set_mouse_captured(false)
		if pause_menu != null:
			pause_menu.show()
	elif GameManager.current_state == GameManager.GameState.PAUSED:
		GameManager.resume_game()
		if player != null:
			player.set_mouse_captured(true)
		if pause_menu != null:
			pause_menu.hide()

func set_god_mode(enabled: bool, maze: MazeGenerator, player_controller: FirstPersonController) -> void:
	if god_mode_panel == null:
		return
	
	god_mode_active = enabled
	god_mode_panel.visible = enabled
	
	if enabled:
		current_maze = maze
		player_ref = player_controller
		if god_mode_minimap != null:
			god_mode_minimap.queue_redraw()
	else:
		current_maze = null
		player_ref = null

func _draw_minimap() -> void:
	if current_maze == null:
		return
	
	var maze_size = current_maze.get_size()
	var panel_size = god_mode_minimap.size
	
	var cell_w = panel_size.x / maze_size.x
	var cell_h = panel_size.y / maze_size.y
	
	for y in range(maze_size.y):
		for x in range(maze_size.x):
			var cell_type = current_maze.get_cell(x, y)
			var rect = Rect2(x * cell_w, y * cell_h, cell_w, cell_h)
			
			match cell_type:
				current_maze.CellType.WALL:
					god_mode_minimap.draw_rect(rect, Color(0.3, 0.25, 0.2))
				current_maze.CellType.FLOOR:
					god_mode_minimap.draw_rect(rect, Color(0.5, 0.5, 0.5))
				current_maze.CellType.START:
					god_mode_minimap.draw_rect(rect, Color(0.2, 0.6, 1.0))
				current_maze.CellType.GOAL:
					god_mode_minimap.draw_rect(rect, Color(0.2, 0.9, 0.3))
				_:
					god_mode_minimap.draw_rect(rect, Color(0.4, 0.4, 0.4))
	
	if player_ref != null:
		var player_pos = player_ref.global_position
		var block_size = level_manager.BLOCK_SIZE
		var map_x = (player_pos.x / block_size) * cell_w
		var map_y = (player_pos.z / block_size) * cell_h
		
		var player_rect = Rect2(map_x - 3, map_y - 3, 6, 6)
		god_mode_minimap.draw_rect(player_rect, Color(1, 0, 0))

func _on_resume_button_pressed() -> void:
	GameManager.resume_game()
	if player != null:
		player.set_mouse_captured(true)
	if pause_menu != null:
		pause_menu.hide()

func _on_restart_button_pressed() -> void:
	GameManager.resume_game()
	get_tree().reload_current_scene()

func _on_main_menu_button_pressed() -> void:
	GameManager.change_state(GameManager.GameState.MENU)
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_next_level_button_pressed() -> void:
	var next_level = GameManager.current_level + 1
	print("Next level button pressed. Current: ", GameManager.current_level, " Next: ", next_level)
	if next_level <= GameManager.MAX_LEVELS:
		GameManager.current_level = next_level
		GameManager.current_state = GameManager.GameState.PLAYING
		get_tree().reload_current_scene()
	else:
		_on_main_menu_button_pressed()

func _on_skill_1_pressed() -> void:
	if skill_system != null:
		skill_system.use_skill("path_highlight")

func _on_skill_2_pressed() -> void:
	if skill_system != null:
		skill_system.use_skill("teleport")

func _on_skill_3_pressed() -> void:
	if skill_system != null:
		skill_system.use_skill("break_wall")

func _on_level_completed(level_id: int, time: float) -> void:
	if player != null:
		player.set_mouse_captured(false)
	
	if level_complete_panel != null:
		var stars_label = level_complete_panel.get_node_or_null("VBoxContainer/StarsLabel")
		var time_label = level_complete_panel.get_node_or_null("VBoxContainer/TimeLabel")
		
		if stars_label != null:
			var stars = GameManager.player_progress.get(level_id, {}).get("stars", 1)
			stars_label.text = "*".repeat(stars)
		
		if time_label != null:
			var minutes = int(time) / 60
			var seconds = int(time) % 60
			time_label.text = "完成时间: %02d:%02d" % [minutes, seconds]
		
		level_complete_panel.show()

func _on_level_timeout() -> void:
	if player != null:
		player.set_mouse_captured(false)
	
	if game_over_panel != null:
		game_over_panel.show()
