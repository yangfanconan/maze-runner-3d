class_name MazeGenerator
extends RefCounted

enum CellType { FLOOR, WALL, DESTRUCTIBLE_WALL, START, GOAL, ENERGY_CUBE }

var width: int = 10
var height: int = 10
var maze: Array = []
var start_pos: Vector2i = Vector2i(1, 1)
var goal_pos: Vector2i = Vector2i(8, 8)
var path: Array = []

func _init(maze_width: int, maze_height: int) -> void:
	width = maze_width
	height = maze_height
	_initialize_maze()

func _initialize_maze() -> void:
	maze = []
	for y in range(height):
		var row = []
		row.resize(width)
		for i in range(width):
			row[i] = CellType.WALL
		maze.append(row)

func generate(_difficulty: String = "beginner") -> void:
	_initialize_maze()
	
	_recursive_backtrack(1, 1)
	
	_ensure_path_to_goal()
	
	_set_start_and_goal()

func _recursive_backtrack(x: int, y: int) -> void:
	maze[y][x] = CellType.FLOOR
	
	var directions = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
	directions.shuffle()
	
	for dir in directions:
		var new_x = x + dir.x * 2
		var new_y = y + dir.y * 2
		
		if _is_valid_cell(new_x, new_y) and maze[new_y][new_x] == CellType.WALL:
			maze[y + dir.y][x + dir.x] = CellType.FLOOR
			_recursive_backtrack(new_x, new_y)

func _is_valid_cell(x: int, y: int) -> bool:
	return x > 0 and x < width - 1 and y > 0 and y < height - 1

func _ensure_path_to_goal() -> void:
	var goal_x = width - 2
	var goal_y = height - 2
	
	if goal_x % 2 == 0:
		goal_x -= 1
	if goal_y % 2 == 0:
		goal_y -= 1
	
	goal_pos = Vector2i(goal_x, goal_y)
	
	if maze[goal_y][goal_x] != CellType.FLOOR:
		maze[goal_y][goal_x] = CellType.FLOOR
		
		var neighbors = []
		if goal_x > 1 and maze[goal_y][goal_x - 1] == CellType.FLOOR:
			neighbors.append(Vector2i(goal_x - 1, goal_y))
		if goal_x < width - 2 and maze[goal_y][goal_x + 1] == CellType.FLOOR:
			neighbors.append(Vector2i(goal_x + 1, goal_y))
		if goal_y > 1 and maze[goal_y - 1][goal_x] == CellType.FLOOR:
			neighbors.append(Vector2i(goal_x, goal_y - 1))
		if goal_y < height - 2 and maze[goal_y + 1][goal_x] == CellType.FLOOR:
			neighbors.append(Vector2i(goal_x, goal_y + 1))
		
		if neighbors.is_empty():
			_carve_path_to_goal(goal_x, goal_y)
		else:
			var connector = neighbors.pick_random()
			if connector.x < goal_x:
				maze[goal_y][goal_x - 1] = CellType.FLOOR
			elif connector.x > goal_x:
				maze[goal_y][goal_x + 1] = CellType.FLOOR
			elif connector.y < goal_y:
				maze[goal_y - 1][goal_x] = CellType.FLOOR
			elif connector.y > goal_y:
				maze[goal_y + 1][goal_x] = CellType.FLOOR

func _carve_path_to_goal(goal_x: int, goal_y: int) -> void:
	var visited = {}
	var queue = [start_pos]
	visited[start_pos] = true
	var parent = {}
	
	while not queue.is_empty():
		var current = queue.pop_front()
		
		if current.x == goal_x and current.y == goal_y:
			break
		
		var directions = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
		for dir in directions:
			var next = current + dir
			if _is_valid_cell(next.x, next.y) and maze[next.y][next.x] == CellType.FLOOR:
				if not visited.has(next):
					visited[next] = true
					parent[next] = current
					queue.append(next)
	
	if parent.has(Vector2i(goal_x, goal_y)):
		return
	
	var current = Vector2i(goal_x, goal_y)
	while current != start_pos:
		maze[current.y][current.x] = CellType.FLOOR
		
		var directions = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]
		var moved = false
		for dir in directions:
			var next = current - dir
			if _is_valid_cell(next.x, next.y) and maze[next.y][next.x] == CellType.FLOOR:
				maze[current.y - dir.y][current.x - dir.x] = CellType.FLOOR
				current = next
				moved = true
				break
		
		if not moved:
			break

func _set_start_and_goal() -> void:
	start_pos = Vector2i(1, 1)
	maze[1][1] = CellType.START
	
	maze[goal_pos.y][goal_pos.x] = CellType.GOAL

func get_cell(x: int, y: int) -> int:
	if x >= 0 and x < width and y >= 0 and y < height:
		return maze[y][x]
	return CellType.WALL

func set_cell(x: int, y: int, cell_type: int) -> void:
	if x >= 0 and x < width and y >= 0 and y < height:
		maze[y][x] = cell_type

func get_start_position() -> Vector2i:
	return start_pos

func get_goal_position() -> Vector2i:
	return goal_pos

func get_path() -> Array:
	return []

func get_size() -> Vector2i:
	return Vector2i(width, height)

func get_all_cells_of_type(_cell_type: int) -> Array:
	return []

func debug_print_maze() -> void:
	print("=== Maze Layout ===")
	for y in range(height):
		var row_str = ""
		for x in range(width):
			match maze[y][x]:
				CellType.WALL: row_str += "#"
				CellType.FLOOR: row_str += "."
				CellType.START: row_str += "S"
				CellType.GOAL: row_str += "G"
				_: row_str += "?"
		print(row_str)
	print("===================")
