extends Control

@onready var play_button: Button = $VBoxContainer/ButtonsContainer/PlayButton
@onready var level_select_button: Button = $VBoxContainer/ButtonsContainer/LevelSelectButton
@onready var settings_button: Button = $VBoxContainer/ButtonsContainer/SettingsButton
@onready var quit_button: Button = $VBoxContainer/ButtonsContainer/QuitButton

@onready var level_select_panel: Control = $LevelSelectPanel
@onready var level_grid: GridContainer = $LevelSelectPanel/VBoxContainer/ScrollContainer/LevelGrid
@onready var level_back_button: Button = $LevelSelectPanel/VBoxContainer/BackButton

@onready var settings_panel: Control = $SettingsPanel
@onready var settings_back_button: Button = $SettingsPanel/VBoxContainer/BackButton

func _ready() -> void:
	setup_buttons()
	generate_level_buttons()

func setup_buttons() -> void:
	if play_button != null:
		play_button.pressed.connect(_on_play_button_pressed)
	if level_select_button != null:
		level_select_button.pressed.connect(_on_level_select_button_pressed)
	if settings_button != null:
		settings_button.pressed.connect(_on_settings_button_pressed)
	if quit_button != null:
		quit_button.pressed.connect(_on_quit_button_pressed)
	if level_back_button != null:
		level_back_button.pressed.connect(_on_back_button_pressed)
	if settings_back_button != null:
		settings_back_button.pressed.connect(_on_settings_back_button_pressed)

func generate_level_buttons() -> void:
	if level_grid == null:
		return
	
	for child in level_grid.get_children():
		child.queue_free()
	
	for level_id in range(1, GameManager.MAX_LEVELS + 1):
		var button = Button.new()
		button.custom_minimum_size = Vector2(80, 80)
		
		var is_unlocked = GameManager.is_level_unlocked(level_id)
		
		if is_unlocked:
			button.text = str(level_id)
			button.disabled = false
		else:
			button.text = "X"
			button.disabled = true
		
		button.pressed.connect(_on_level_button_pressed.bind(level_id))
		level_grid.add_child(button)

func _on_play_button_pressed() -> void:
	GameManager.current_level = 1
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_level_select_button_pressed() -> void:
	generate_level_buttons()
	if level_select_panel != null:
		level_select_panel.show()

func _on_settings_button_pressed() -> void:
	if settings_panel != null:
		settings_panel.show()

func _on_quit_button_pressed() -> void:
	get_tree().quit()

func _on_back_button_pressed() -> void:
	if level_select_panel != null:
		level_select_panel.hide()

func _on_settings_back_button_pressed() -> void:
	if settings_panel != null:
		settings_panel.hide()

func _on_level_button_pressed(level_id: int) -> void:
	if GameManager.is_level_unlocked(level_id):
		GameManager.current_level = level_id
		get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_master_volume_changed(value: float) -> void:
	GameManager.settings["master_volume"] = value / 100.0

func _on_music_volume_changed(value: float) -> void:
	GameManager.settings["music_volume"] = value / 100.0

func _on_sfx_volume_changed(value: float) -> void:
	GameManager.settings["sfx_volume"] = value / 100.0

func _on_sensitivity_changed(value: float) -> void:
	GameManager.settings["mouse_sensitivity"] = value / 500.0

func _on_invert_y_toggled(toggled: bool) -> void:
	GameManager.settings["invert_y"] = toggled

func _on_fullscreen_toggled(toggled: bool) -> void:
	GameManager.settings["fullscreen"] = toggled
	if toggled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
