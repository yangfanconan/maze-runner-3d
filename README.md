# 🎮 MazeRunner3D - 3D First-Person Maze Game | 3D第一人称迷宫游戏

[![Godot Engine](https://img.shields.io/badge/Godot-4.2-blue.svg)](https://godotengine.org)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20%7C%20macOS%20%7C%20Web%20%7C%20Android-lightgrey.svg)](https://godotengine.org)

A 3D first-person maze game with Minecraft-style aesthetics, built with Godot 4.2. Features procedurally generated mazes, skill system, and 15 progressive difficulty levels.

一款使用 Godot 4.2 开发的 3D 第一人称迷宫游戏，具有 Minecraft 风格的方块美学。特色包括程序化迷宫生成、技能系统和 15 个渐进难度关卡。

---

## 📖 Table of Contents | 目录

- [Features | 功能特性](#features--功能特性)
- [Screenshots | 游戏截图](#screenshots--游戏截图)
- [Installation | 安装说明](#installation--安装说明)
- [Controls | 操作说明](#controls--操作说明)
- [Game Mechanics | 游戏机制](#game-mechanics--游戏机制)
- [Technical Details | 技术细节](#technical-details--技术细节)
- [Development | 开发相关](#development--开发相关)
- [License | 许可证](#license--许可证)

---

## ✨ Features | 功能特性

### English

- **Procedural Maze Generation**: Every playthrough is unique with recursive backtracking algorithm
- **First-Person Controls**: Smooth WASD movement with mouse look (CS:GO/Minecraft style)
- **15 Progressive Levels**: 5 beginner, 5 intermediate, 5 advanced difficulties
- **Skill System**:
  - 🛤️ Path Highlighting - Shows the way to the exit
  - ⚡ Teleportation - Instant movement to visible location
  - 💥 Wall Destruction - Break through obstacles
- **Minecraft-Style Aesthetics**: Block-based 3D graphics
- **Cross-Platform Support**: PC, WebGL, Android
- **God Mode**: Press Y for minimap overview (debug feature)
- **Save System**: Local progress saving with star ratings

### 中文

- **程序化迷宫生成**：使用递归回溯算法，每次游戏都是独特的迷宫
- **第一人称控制**：流畅的 WASD 移动和鼠标视角（CS:GO/我的世界风格）
- **15 个渐进关卡**：5 个初级、5 个中级、5 个高级难度
- **技能系统**：
  - 🛤️ 路径高亮 - 显示通往出口的道路
  - ⚡ 瞬移 - 瞬间移动到可见位置
  - 💥 破墙 - 破坏障碍物
- **Minecraft 风格美学**：基于方块的 3D 图形
- **跨平台支持**：PC、WebGL、Android
- **上帝模式**：按 Y 键查看小地图（调试功能）
- **存档系统**：本地进度保存，带星级评分

---

## 🎮 Controls | 操作说明

| Action | Key | 动作 | 按键 |
|--------|-----|------|------|
| Move Forward | W | 向前移动 | W |
| Move Backward | S | 向后移动 | S |
| Move Left | A | 向左移动 | A |
| Move Right | D | 向右移动 | D |
| Jump | Space | 跳跃 | 空格 |
| Sprint | Shift | 冲刺 | Shift |
| Look Around | Mouse | 环顾四周 | 鼠标 |
| Path Highlight | 1 | 路径高亮 | 1 |
| Teleport | 2 | 瞬移 | 2 |
| Wall Destruction | 3 | 破墙 | 3 |
| Pause | ESC | 暂停 | ESC |
| God Mode | Y | 上帝模式 | Y |
| Release Mouse | ESC | 释放鼠标 | ESC |

---

## 🎯 Game Mechanics | 游戏机制

### Level Difficulty | 关卡难度

| Difficulty | Maze Size | Time Limit | Skills |
|------------|-----------|------------|--------|
| Beginner | 10×10 | 60-100s | Path, Teleport |
| Intermediate | 20×20 | 120-200s | Path, Teleport, Wall (Lv.3+) |
| Advanced | 30×30 | 240-400s | All Skills |

| 难度 | 迷宫大小 | 时间限制 | 技能 |
|------|----------|----------|------|
| 初级 | 10×10 | 60-100秒 | 路径、瞬移 |
| 中级 | 20×20 | 120-200秒 | 路径、瞬移、破墙(3关后) |
| 高级 | 30×30 | 240-400秒 | 全部技能 |

### Star Rating | 星级评分

- ⭐⭐⭐ 3 Stars: Complete in under 50% of time limit | 限时50%内完成
- ⭐⭐ 2 Stars: Complete in under 75% of time limit | 限时75%内完成
- ⭐ 1 Star: Complete the level | 完成关卡

---

## 🔧 Technical Details | 技术细节

### Built With | 构建技术

- **Game Engine**: Godot 4.2
- **Programming Language**: GDScript
- **Rendering**: Vulkan (Forward+)
- **Architecture**: Node-based scene system

### Project Structure | 项目结构

```
maze_runner_3d/
├── scenes/              # Game scenes | 游戏场景
│   ├── Main.tscn       # Main game scene | 主游戏场景
│   └── MainMenu.tscn   # Main menu | 主菜单
├── scripts/
│   ├── player/         # Player controllers | 玩家控制器
│   ├── level/          # Level management | 关卡管理
│   ├── singletons/     # Global managers | 全局管理器
│   ├── ui/             # UI components | UI组件
│   └── utils/          # Utilities | 工具类
├── project.godot       # Project configuration | 项目配置
└── README.md
```

### Key Systems | 核心系统

- **MazeGenerator**: Recursive backtracking algorithm with guaranteed path
- **FirstPersonController**: CharacterBody3D with smooth movement
- **LevelManager**: Dynamic maze building and level progression
- **SkillSystem**: Energy-based skill cooldowns
- **GameManager**: Global state and progress management
- **SaveManager**: JSON-based local storage

---

## 🚀 Installation | 安装说明

### Prerequisites | 前置要求

- Godot Engine 4.2 or later | Godot 引擎 4.2 或更高版本

### Run the Game | 运行游戏

1. Clone the repository | 克隆仓库:
   ```bash
   git clone https://github.com/yourusername/maze-runner-3d.git
   ```

2. Open Godot Engine 4.2 | 打开 Godot 引擎 4.2

3. Import the project | 导入项目:
   - Click "Import" | 点击"导入"
   - Navigate to the cloned folder | 导航到克隆的文件夹
   - Select `project.godot` | 选择 `project.godot`

4. Run the game | 运行游戏:
   - Press F5 or click the Play button | 按 F5 或点击播放按钮

### Build for Export | 导出构建

1. Project → Export... | 项目 → 导出...
2. Add export preset (Windows/Linux/macOS/Web/Android) | 添加导出预设
3. Configure export settings | 配置导出设置
4. Click "Export Project" | 点击"导出项目"

---

## 🛠️ Development | 开发相关

### Debug Features | 调试功能

- **God Mode** (Y key): Shows minimap with maze layout and player position
- **Console Debug**: Maze layout printed to console on level load

### Contributing | 贡献指南

Contributions are welcome! Please feel free to submit a Pull Request.

欢迎贡献代码！请随时提交 Pull Request。

1. Fork the project | Fork 项目
2. Create your feature branch | 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. Commit your changes | 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch | 推送到分支 (`git push origin feature/AmazingFeature`)
5. Open a Pull Request | 打开 Pull Request

---

## 📄 License | 许可证

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

本项目采用 MIT 许可证 - 详情请参阅 [LICENSE](LICENSE) 文件。

---

## 🙏 Acknowledgments | 致谢

- [Godot Engine](https://godotengine.org) - The amazing free and open-source game engine
- Minecraft - Inspiration for the block-based aesthetic
- The Godot community for documentation and support

---

## 📞 Contact | 联系方式

If you have any questions or suggestions, feel free to open an issue on GitHub.

如有任何问题或建议，欢迎在 GitHub 上提交 issue。

---

<p align="center">
  <b>Enjoy the game! | 祝您游戏愉快！</b>
</p>
