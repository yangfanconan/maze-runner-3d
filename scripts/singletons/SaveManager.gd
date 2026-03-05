extends Node

const SAVE_PATH: String = "user://save_data.save"
const SETTINGS_PATH: String = "user://settings.cfg"

func save_progress(data: Dictionary) -> bool:
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	return true

func load_progress() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var json_string = file.get_as_text()
	file.close()
	var json = JSON.new()
	if json.parse(json_string) != OK:
		return {}
	return json.data

func save_settings(settings: Dictionary) -> bool:
	var config = ConfigFile.new()
	for key in settings.keys():
		config.set_value("settings", key, settings[key])
	return config.save(SETTINGS_PATH) == OK

func load_settings() -> Dictionary:
	var config = ConfigFile.new()
	if not FileAccess.file_exists(SETTINGS_PATH):
		return {}
	if config.load(SETTINGS_PATH) != OK:
		return {}
	var settings = {}
	for key in config.get_section_keys("settings"):
		settings[key] = config.get_value("settings", key)
	return settings

func clear_progress() -> bool:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	return true

func has_save_data() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func get_level_progress(level_id: int) -> Dictionary:
	var progress = load_progress()
	if progress.has(level_id):
		return progress[level_id]
	return {}
