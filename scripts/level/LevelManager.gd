class_name LevelManager
extends Node

signal timer_updated(time_remaining: float)
signal level_timeout

var level_timer: float = 0.0
var time_limit: float = 300.0
var is_timer_running: bool = false

var current_maze: MazeGenerator
var maze_container: Node3D
var player: FirstPersonController

const BLOCK_SIZE: float = 2.0
const WALL_HEIGHT: float = 2.0

func setup(container: Node3D, controller: FirstPersonController) -> void:
	maze_container = container
	player = controller

func load_level(level_id: int) -> void:
	clear_level()
	
	var config = GameManager.get_level_config(level_id)
	time_limit = config.get("time_limit", 300.0)
	level_timer = time_limit
	
	var maze_size = config.get("maze_size", 10)
	current_maze = MazeGenerator.new(maze_size, maze_size)
	current_maze.generate(config.get("difficulty", "beginner"))
	
	current_maze.debug_print_maze()
	
	build_maze_geometry()
	place_player_at_start()
	
	is_timer_running = true

func build_maze_geometry() -> void:
	if maze_container == null or current_maze == null:
		return
	
	var size = current_maze.get_size()
	
	var floor_material = StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.5, 0.5, 0.5)
	
	var wall_material = StandardMaterial3D.new()
	wall_material.albedo_color = Color(0.4, 0.35, 0.3)
	
	var goal_material = StandardMaterial3D.new()
	goal_material.albedo_color = Color(0.2, 0.8, 0.3)
	goal_material.emission_enabled = true
	goal_material.emission = Color(0.1, 0.5, 0.2)
	
	for y in range(size.y):
		for x in range(size.x):
			var cell_type = current_maze.get_cell(x, y)
			var world_pos = Vector3(x * BLOCK_SIZE, 0, y * BLOCK_SIZE)
			
			match cell_type:
				MazeGenerator.CellType.FLOOR, MazeGenerator.CellType.START:
					create_floor_block(world_pos, floor_material)
				MazeGenerator.CellType.WALL:
					create_wall_block(world_pos, wall_material)
				MazeGenerator.CellType.GOAL:
					create_floor_block(world_pos, floor_material)
					create_goal_area(world_pos, Vector2i(x, y), goal_material)
				MazeGenerator.CellType.ENERGY_CUBE:
					create_floor_block(world_pos, floor_material)
				MazeGenerator.CellType.DESTRUCTIBLE_WALL:
					create_wall_block(world_pos, wall_material)

func create_floor_block(position: Vector3, material: StandardMaterial3D) -> void:
	var static_body = StaticBody3D.new()
	static_body.position = position - Vector3(0, 0.1, 0)
	
	var collision = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(BLOCK_SIZE, 0.2, BLOCK_SIZE)
	collision.shape = box_shape
	static_body.add_child(collision)
	
	var mesh_instance = MeshInstance3D.new()
	var box_mesh = BoxMesh.new()
	box_mesh.size = Vector3(BLOCK_SIZE, 0.2, BLOCK_SIZE)
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = material
	static_body.add_child(mesh_instance)
	
	maze_container.add_child(static_body)

func create_wall_block(position: Vector3, material: StandardMaterial3D) -> void:
	var mesh_instance = MeshInstance3D.new()
	var box_mesh = BoxMesh.new()
	box_mesh.size = Vector3(BLOCK_SIZE, WALL_HEIGHT, BLOCK_SIZE)
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = material
	mesh_instance.position = position + Vector3(0, WALL_HEIGHT / 2, 0)
	maze_container.add_child(mesh_instance)
	
	var static_body = StaticBody3D.new()
	var collision = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(BLOCK_SIZE, WALL_HEIGHT, BLOCK_SIZE)
	collision.shape = box_shape
	static_body.add_child(collision)
	static_body.position = position + Vector3(0, WALL_HEIGHT / 2, 0)
	maze_container.add_child(static_body)

func create_goal_area(position: Vector3, _cell: Vector2i, material: StandardMaterial3D) -> void:
	var area = Area3D.new()
	area.position = position + Vector3(0, 0.5, 0)
	area.collision_layer = 16
	area.collision_mask = 1
	area.monitoring = true
	
	var collision = CollisionShape3D.new()
	var box_shape = BoxShape3D.new()
	box_shape.size = Vector3(BLOCK_SIZE * 0.8, 1.5, BLOCK_SIZE * 0.8)
	collision.shape = box_shape
	area.add_child(collision)
	
	area.body_entered.connect(_on_goal_entered)
	maze_container.add_child(area)
	
	var frame_material = StandardMaterial3D.new()
	frame_material.albedo_color = Color(0.2, 0.8, 0.3)
	frame_material.emission_enabled = true
	frame_material.emission = Color(0.1, 0.6, 0.2)
	frame_material.emission_energy_multiplier = 2.0
	
	var door_material = StandardMaterial3D.new()
	door_material.albedo_color = Color(0.3, 0.9, 0.4, 0.7)
	door_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	door_material.emission_enabled = true
	door_material.emission = Color(0.2, 0.8, 0.3)
	door_material.emission_energy_multiplier = 1.5
	
	var pillar_size = Vector3(0.3, WALL_HEIGHT, 0.3)
	var left_pillar = MeshInstance3D.new()
	left_pillar.mesh = BoxMesh.new()
	left_pillar.mesh.size = pillar_size
	left_pillar.material_override = frame_material
	left_pillar.position = position + Vector3(-BLOCK_SIZE * 0.4, WALL_HEIGHT / 2, 0)
	maze_container.add_child(left_pillar)
	
	var right_pillar = MeshInstance3D.new()
	right_pillar.mesh = BoxMesh.new()
	right_pillar.mesh.size = pillar_size
	right_pillar.material_override = frame_material
	right_pillar.position = position + Vector3(BLOCK_SIZE * 0.4, WALL_HEIGHT / 2, 0)
	maze_container.add_child(right_pillar)
	
	var top_beam = MeshInstance3D.new()
	top_beam.mesh = BoxMesh.new()
	top_beam.mesh.size = Vector3(BLOCK_SIZE * 0.9, 0.3, 0.3)
	top_beam.material_override = frame_material
	top_beam.position = position + Vector3(0, WALL_HEIGHT - 0.15, 0)
	maze_container.add_child(top_beam)
	
	var door = MeshInstance3D.new()
	door.mesh = BoxMesh.new()
	door.mesh.size = Vector3(BLOCK_SIZE * 0.7, WALL_HEIGHT - 0.4, 0.1)
	door.material_override = door_material
	door.position = position + Vector3(0, WALL_HEIGHT / 2, 0)
	maze_container.add_child(door)
	
	var light = OmniLight3D.new()
	light.light_color = Color(0.3, 1.0, 0.4)
	light.light_energy = 2.0
	light.omni_range = 5.0
	light.position = position + Vector3(0, 1.5, 0)
	maze_container.add_child(light)
	
	print("Goal created at cell: ", _cell, " world pos: ", position)

func place_player_at_start() -> void:
	if player == null or current_maze == null:
		return
	
	var start_cell = current_maze.get_start_position()
	var world_pos = Vector3(start_cell.x * BLOCK_SIZE, 0.5, start_cell.y * BLOCK_SIZE)
	player.teleport_to(world_pos)

func _process(delta: float) -> void:
	if is_timer_running:
		level_timer -= delta
		timer_updated.emit(level_timer)
		
		if level_timer <= 0:
			level_timer = 0
			is_timer_running = false
			level_timeout.emit()

func _on_goal_entered(body: Node3D) -> void:
	print("Goal entered by: ", body.name, " player: ", player)
	if body == player:
		print("Level completed!")
		is_timer_running = false
		var completion_time = time_limit - level_timer
		GameManager.complete_level(completion_time)

func clear_level() -> void:
	is_timer_running = false
	
	if maze_container != null:
		for child in maze_container.get_children():
			child.queue_free()
	
	current_maze = null

func get_remaining_time() -> float:
	return level_timer

func get_progress_percentage() -> float:
	return level_timer / time_limit
