extends Control

signal level_selected(level_id: int)

var level_buttons: Array[Button] = []

func setup(max_levels: int, progress: Dictionary) -> void:
	generate_buttons(max_levels, progress)

func generate_buttons(max_levels: int, progress: Dictionary) -> void:
	for child in get_children():
		child.queue_free()
	
	level_buttons.clear()
	
	for level_id in range(1, max_levels + 1):
		var button = create_level_button(level_id, progress)
		add_child(button)
		level_buttons.append(button)

func create_level_button(level_id: int, progress: Dictionary) -> Button:
	var button = Button.new()
	button.custom_minimum_size = Vector2(60, 60)
	
	var is_unlocked = check_unlocked(level_id, progress)
	
	if is_unlocked:
		button.text = str(level_id)
		button.disabled = false
		
		if progress.has(level_id) and progress[level_id].get("completed", false):
			var stars = progress[level_id].get("stars", 0)
			button.tooltip_text = "关卡 %d - %s" % [level_id, "★".repeat(stars)]
		else:
			button.tooltip_text = "关卡 %d" % level_id
	else:
		button.text = "🔒"
		button.disabled = true
		button.tooltip_text = "完成上一关解锁"
	
	button.pressed.connect(func(): level_selected.emit(level_id))
	
	return button

func check_unlocked(level_id: int, progress: Dictionary) -> bool:
	if level_id == 1:
		return true
	
	return progress.has(level_id - 1) and progress[level_id - 1].get("completed", false)

func update_progress(progress: Dictionary) -> void:
	for i in range(level_buttons.size()):
		var level_id = i + 1
		var button = level_buttons[i]
		var is_unlocked = check_unlocked(level_id, progress)
		
		if is_unlocked:
			button.text = str(level_id)
			button.disabled = false
			
			if progress.has(level_id) and progress[level_id].get("completed", false):
				var stars = progress[level_id].get("stars", 0)
				button.tooltip_text = "关卡 %d - %s" % [level_id, "★".repeat(stars)]
		else:
			button.text = "🔒"
			button.disabled = true
