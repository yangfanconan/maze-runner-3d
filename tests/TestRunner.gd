extends Node

var test_results: Dictionary = {}
var total_tests: int = 0
var passed_tests: int = 0
var failed_tests: int = 0

func _ready() -> void:
	run_all_tests()

func run_all_tests() -> void:
	print("=== 迷宫冒险 3D 测试套件 ===")
	print("")
	
	test_maze_generator()
	test_level_config()
	test_skill_system()
	test_save_manager()
	
	print_results()

func test_maze_generator() -> void:
	print("测试迷宫生成器...")
	
	var generator = MazeGenerator.new(10, 10)
	generator.generate("beginner")
	
	assert_test("maze_size_correct", generator.width == 10 and generator.height == 10, "迷宫尺寸正确")
	assert_test("maze_has_start", generator.get_cell(1, 1) == MazeGenerator.CellType.START, "有起点")
	assert_test("maze_has_goal", generator.get_cell(8, 8) == MazeGenerator.CellType.GOAL, "有终点")
	assert_test("maze_has_path", generator.get_path().size() > 0, "存在路径")
	
	var generator2 = MazeGenerator.new(20, 20)
	generator2.generate("intermediate")
	assert_test("maze_medium_size", generator2.width == 20, "中等迷宫尺寸正确")
	
	var generator3 = MazeGenerator.new(30, 30)
	generator3.generate("advanced")
	assert_test("maze_large_size", generator3.width == 30, "大型迷宫尺寸正确")
	
	print("")

func test_level_config() -> void:
	print("测试关卡配置...")
	
	var config1 = GameManager.get_level_config(1)
	assert_test("level_1_difficulty", config1["difficulty"] == "beginner", "关卡1是初级")
	assert_test("level_1_size", config1["maze_size"] == 10, "关卡1迷宫尺寸10")
	assert_test("level_1_time", config1["time_limit"] == 60.0, "关卡1时限60秒")
	
	var config6 = GameManager.get_level_config(6)
	assert_test("level_6_difficulty", config6["difficulty"] == "intermediate", "关卡6是中级")
	assert_test("level_6_size", config6["maze_size"] == 20, "关卡6迷宫尺寸20")
	
	var config11 = GameManager.get_level_config(11)
	assert_test("level_11_difficulty", config11["difficulty"] == "advanced", "关卡11是高级")
	assert_test("level_11_size", config11["maze_size"] == 30, "关卡11迷宫尺寸30")
	
	print("")

func test_skill_system() -> void:
	print("测试技能系统...")
	
	var skills = SkillSystem.new()
	skills.initialize_skills()
	
	assert_test("skill_path_highlight_exists", skills.skills.has("path_highlight"), "路径高亮技能存在")
	assert_test("skill_teleport_exists", skills.skills.has("teleport"), "瞬移技能存在")
	assert_test("skill_break_wall_exists", skills.skills.has("break_wall"), "破墙技能存在")
	
	assert_test("skill_path_highlight_cost", skills.skills["path_highlight"]["cost"] == 20.0, "路径高亮消耗20")
	assert_test("skill_teleport_cost", skills.skills["teleport"]["cost"] == 30.0, "瞬移消耗30")
	assert_test("skill_break_wall_cost", skills.skills["break_wall"]["cost"] == 40.0, "破墙消耗40")
	
	print("")

func test_save_manager() -> void:
	print("测试存档管理器...")
	
	var test_progress = {
		1: {"completed": true, "stars": 3, "time": 45.5},
		2: {"completed": false, "stars": 0, "time": 0}
	}
	
	assert_test("save_progress", SaveManager.save_progress(test_progress), "保存进度成功")
	
	var loaded = SaveManager.load_progress()
	assert_test("load_progress", loaded.has(1), "读取进度成功")
	
	if loaded.has(1):
		assert_test("progress_data_correct", loaded[1]["completed"] == true, "进度数据正确")
	
	var test_settings = {
		"master_volume": 0.8,
		"music_volume": 0.6,
		"mouse_sensitivity": 0.003
	}
	
	assert_test("save_settings", SaveManager.save_settings(test_settings), "保存设置成功")
	
	var loaded_settings = SaveManager.load_settings()
	assert_test("load_settings", loaded_settings.has("master_volume"), "读取设置成功")
	
	print("")

func assert_test(name: String, condition: bool, description: String) -> void:
	total_tests += 1
	
	if condition:
		passed_tests += 1
		test_results[name] = {"passed": true, "description": description}
		print("  ✓ " + description)
	else:
		failed_tests += 1
		test_results[name] = {"passed": false, "description": description}
		print("  ✗ " + description)

func print_results() -> void:
	print("=== 测试结果 ===")
	print("总计: " + str(total_tests) + " 个测试")
	print("通过: " + str(passed_tests) + " 个")
	print("失败: " + str(failed_tests) + " 个")
	
	if failed_tests > 0:
		print("")
		print("失败的测试:")
		for test_name in test_results.keys():
			if not test_results[test_name]["passed"]:
				print("  - " + test_name + ": " + test_results[test_name]["description"])
	
	print("")
	if failed_tests == 0:
		print("所有测试通过!")
	else:
		print("存在失败的测试,请检查!")

func get_test_results() -> Dictionary:
	return {
		"total": total_tests,
		"passed": passed_tests,
		"failed": failed_tests,
		"results": test_results
	}
