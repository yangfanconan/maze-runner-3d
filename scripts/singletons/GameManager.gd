extends Node

signal level_started(level_id: int)
signal level_completed(level_id: int, time: float)
signal level_timeout
signal game_paused
signal game_resumed
signal skill_used(skill_name: String)

enum GameState { MENU, PLAYING, PAUSED, LEVEL_COMPLETE, GAME_OVER }

var current_state: GameState = GameState.MENU
var current_level: int = 1
var player_progress: Dictionary = {}
var settings: Dictionary = {}

const MAX_LEVELS: int = 15
const LEVELS_PER_DIFFICULTY: int = 5

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_init_settings()

func _init_settings() -> void:
	settings = {
		"master_volume": 1.0,
		"music_volume": 0.8,
		"sfx_volume": 1.0,
		"mouse_sensitivity": 0.002,
		"invert_y": false,
		"fullscreen": false
	}

func change_state(new_state: GameState) -> void:
	current_state = new_state
	match new_state:
		GameState.PAUSED:
			get_tree().paused = true
			game_paused.emit()
		GameState.PLAYING:
			get_tree().paused = false
			game_resumed.emit()
		_:
			get_tree().paused = false

func start_level(level_id: int) -> void:
	if level_id < 1 or level_id > MAX_LEVELS:
		return
	current_level = level_id
	current_state = GameState.PLAYING
	level_started.emit(level_id)

func complete_level(completion_time: float) -> void:
	var stars: int = calculate_stars(current_level, completion_time)
	
	if not player_progress.has(current_level):
		player_progress[current_level] = {}
	
	player_progress[current_level]["completed"] = true
	player_progress[current_level]["time"] = completion_time
	player_progress[current_level]["stars"] = stars
	player_progress[current_level]["best_time"] = completion_time
	
	current_state = GameState.LEVEL_COMPLETE
	
	level_completed.emit(current_level, completion_time)

func calculate_stars(level_id: int, time: float) -> int:
	var config = get_level_config(level_id)
	var time_limit = config.get("time_limit", 300.0)
	var ratio = time / time_limit
	
	if ratio <= 0.5:
		return 3
	elif ratio <= 0.75:
		return 2
	else:
		return 1

func get_level_config(level_id: int) -> Dictionary:
	var difficulty: String
	var local_id: int
	
	if level_id <= LEVELS_PER_DIFFICULTY:
		difficulty = "beginner"
		local_id = level_id
	elif level_id <= LEVELS_PER_DIFFICULTY * 2:
		difficulty = "intermediate"
		local_id = level_id - LEVELS_PER_DIFFICULTY
	else:
		difficulty = "advanced"
		local_id = level_id - LEVELS_PER_DIFFICULTY * 2
	
	return {
		"difficulty": difficulty,
		"local_id": local_id,
		"maze_size": get_maze_size(difficulty),
		"time_limit": get_time_limit(difficulty, local_id),
		"destructible_walls": difficulty != "beginner",
		"skills_enabled": get_skills_enabled(difficulty, local_id)
	}

func get_maze_size(difficulty: String) -> int:
	match difficulty:
		"beginner": return 10
		"intermediate": return 20
		"advanced": return 30
		_: return 10

func get_time_limit(difficulty: String, local_id: int) -> float:
	var base_times = {
		"beginner": [60.0, 70.0, 80.0, 90.0, 100.0],
		"intermediate": [120.0, 140.0, 160.0, 180.0, 200.0],
		"advanced": [240.0, 280.0, 320.0, 360.0, 400.0]
	}
	if base_times.has(difficulty) and local_id >= 1 and local_id <= 5:
		return base_times[difficulty][local_id - 1]
	return 120.0

func get_skills_enabled(difficulty: String, local_id: int) -> Dictionary:
	return {
		"path_highlight": true,
		"teleport": true,
		"break_wall": difficulty == "advanced" or (difficulty == "intermediate" and local_id >= 3)
	}

func is_level_unlocked(level_id: int) -> bool:
	if level_id == 1:
		return true
	return player_progress.has(level_id - 1) and player_progress[level_id - 1].get("completed", false)

func get_total_stars() -> int:
	var total: int = 0
	for level_data in player_progress.values():
		total += level_data.get("stars", 0)
	return total

func pause_game() -> void:
	if current_state == GameState.PLAYING:
		change_state(GameState.PAUSED)

func resume_game() -> void:
	if current_state == GameState.PAUSED:
		change_state(GameState.PLAYING)

func emit_skill_used(skill_name: String) -> void:
	skill_used.emit(skill_name)
