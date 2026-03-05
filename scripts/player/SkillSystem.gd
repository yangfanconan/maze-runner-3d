class_name SkillSystem
extends Node

signal skill_activated(skill_name: String)
signal skill_energy_changed(current: float, max_energy: float)

var max_energy: float = 100.0
var current_energy: float = 100.0
var skills: Dictionary = {}
var cooldowns: Dictionary = {}

var player: FirstPersonController
var current_maze: MazeGenerator

func _ready() -> void:
	initialize_skills()

func initialize_skills() -> void:
	skills = {
		"path_highlight": {"cost": 20.0, "cooldown": 30.0},
		"teleport": {"cost": 30.0, "cooldown": 20.0},
		"break_wall": {"cost": 40.0, "cooldown": 45.0}
	}
	
	for skill_name in skills.keys():
		cooldowns[skill_name] = 0.0

func setup(controller: FirstPersonController, maze: MazeGenerator) -> void:
	player = controller
	current_maze = maze

func _process(delta: float) -> void:
	regenerate_energy(delta)
	update_cooldowns(delta)

func regenerate_energy(delta: float) -> void:
	if current_energy < max_energy:
		current_energy = min(current_energy + 5.0 * delta, max_energy)
		skill_energy_changed.emit(current_energy, max_energy)

func update_cooldowns(delta: float) -> void:
	for skill_name in cooldowns.keys():
		if cooldowns[skill_name] > 0:
			cooldowns[skill_name] = max(0, cooldowns[skill_name] - delta)

func use_skill(skill_name: String) -> bool:
	if not skills.has(skill_name):
		return false
	if cooldowns[skill_name] > 0:
		return false
	if current_energy < skills[skill_name]["cost"]:
		return false
	
	var success = false
	match skill_name:
		"path_highlight":
			success = activate_path_highlight()
		"teleport":
			success = activate_teleport()
		"break_wall":
			success = activate_break_wall()
		_:
			success = false
	
	if success:
		current_energy -= skills[skill_name]["cost"]
		cooldowns[skill_name] = skills[skill_name]["cooldown"]
		skill_activated.emit(skill_name)
		skill_energy_changed.emit(current_energy, max_energy)
	
	return success

func activate_path_highlight() -> bool:
	return true

func activate_teleport() -> bool:
	if player == null:
		return false
	
	var forward = player.get_forward_direction()
	var teleport_pos = player.global_position + forward * 10.0
	teleport_pos.y = player.global_position.y
	player.teleport_to(teleport_pos)
	return true

func activate_break_wall() -> bool:
	return true

func get_skill_cooldown(skill_name: String) -> float:
	return cooldowns.get(skill_name, 0.0)

func is_skill_ready(skill_name: String) -> bool:
	return cooldowns.get(skill_name, 0.0) <= 0 and current_energy >= skills[skill_name]["cost"]

func get_energy_percentage() -> float:
	return current_energy / max_energy
