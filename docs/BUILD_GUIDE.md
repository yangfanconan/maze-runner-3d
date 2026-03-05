# 迷宫冒险 3D Maze Runner - 打包指南

## 项目概述

- **游戏名称**: 迷宫冒险 (MazeRunner3D)
- **引擎版本**: Godot 4.2+
- **编程语言**: GDScript
- **目标平台**: Windows/macOS/Linux, Web (WebGL), Android

---

## 一、环境准备

### 1.1 必需软件

| 软件 | 版本要求 | 下载地址 |
|------|----------|----------|
| Godot Engine | 4.2+ | https://godotengine.org/download |
| Android SDK | API 33+ | 通过 Android Studio 安装 |
| Android NDK | r23+ | 通过 Android Studio SDK Manager 安装 |
| JDK | 17+ | https://adoptium.net/ |
| Visual Studio | 2022 (Windows) | 仅 Windows 构建 |

### 1.2 Godot 导出模板

1. 打开 Godot 编辑器
2. 进入 `编辑器` → `管理导出模板`
3. 点击 `下载并安装` 获取官方模板

---

## 二、PC 平台打包

### 2.1 Windows

**步骤:**
1. `项目` → `导出...`
2. 添加 `Windows Desktop` 预设
3. 配置选项:
   - **导出格式**: EXE (便携式) 或 ZIP
   - **图标**: 设置 `icon.ico`
   - **控制台**: 取消勾选 (正式发布)

**命令行打包:**
```bash
godot --headless --export-release "Windows Desktop" ./builds/windows/MazeRunner3D.exe
```

### 2.2 macOS

**步骤:**
1. 添加 `macOS` 预设
2. 配置选项:
   - **签名证书**: 配置 Apple Developer 证书
   - **权限**: 设置 entitlements

**命令行打包:**
```bash
godot --headless --export-release "macOS" ./builds/macos/MazeRunner3D.dmg
```

### 2.3 Linux

**步骤:**
1. 添加 `Linux/X11` 预设
2. 配置选项:
   - **导出格式**: 可执行文件

**命令行打包:**
```bash
godot --headless --export-release "Linux/X11" ./builds/linux/MazeRunner3D.x86_64
```

---

## 三、Web 平台打包 (WebGL)

### 3.1 导出配置

**步骤:**
1. 添加 `Web` 预设
2. 配置选项:
   - **可扩展内存**: 启用
   - **VRAM 纹理压缩**: 启用 (减小包体)
   - **确保交叉源隔离**: 启用 (SharedArrayBuffer)

**命令行打包:**
```bash
godot --headless --export-release "Web" ./builds/web/
```

### 3.2 Web 服务器配置

生成的文件需要正确的 HTTP 头:

**Nginx 配置:**
```nginx
location ~ \.wasm$ {
	types { application/wasm wasm; }
	add_header Cross-Origin-Opener-Policy same-origin;
	add_header Cross-Origin-Embedder-Policy require-corp;
}

location ~ \.js$ {
	add_header Cross-Origin-Opener-Policy same-origin;
	add_header Cross-Origin-Embedder-Policy require-corp;
}
```

**Apache 配置 (.htaccess):**
```apache
<IfModule mod_headers.c>
	<FilesMatch "\.(wasm|js)$">
		Header set Cross-Origin-Opener-Policy "same-origin"
		Header set Cross-Origin-Embedder-Policy "require-corp"
	</FilesMatch>
</IfModule>
```

### 3.3 WebGL 优化建议

| 优化项 | 建议 |
|--------|------|
| 纹理压缩 | 启用 VRAM 压缩 |
| 音频压缩 | 使用 Vorbis 格式 |
| 首屏加载 | 使用加载动画 |
| 内存限制 | 控制在 256MB 以内 |

---

## 四、Android 平台打包

### 4.1 环境配置

**设置 Android SDK/NDK 路径:**
1. `编辑器` → `编辑器设置` → `导出` → `Android`
2. 配置以下路径:
   - Android SDK 路径
   - Android NDK 路径
   - JDK 路径

### 4.2 创建导出预设

**步骤:**
1. 添加 `Android` 预设
2. 配置选项:
   - **包名**: `com.yourcompany.mazerunner3d`
   - **版本号**: 1
   - **版本名称**: 1.0.0
   - **最低 SDK**: 24 (Android 7.0)
   - **目标 SDK**: 33
   - **屏幕方向**: 横屏

### 4.3 生成 APK/AAB

**调试版 APK:**
```bash
godot --headless --export-debug "Android" ./builds/android/MazeRunner3D-debug.apk
```

**发布版 AAB:**
```bash
godot --headless --export-release "Android" ./builds/android/MazeRunner3D.aab
```

### 4.4 签名配置

**创建密钥库:**
```bash
keytool -keyalg RSA -genkeypair -alias mazerunner3d -keyalg RSA -keysize 2048 -validity 10000 -keystore mazerunner3d.keystore
```

**在 Godot 中配置:**
1. 导出预设 → `Keystore` 部分
2. 设置调试密钥库和发布密钥库路径
3. 输入别名和密码

### 4.5 Android 权限

项目需要的权限 (在导出设置中配置):
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.VIBRATE" />
```

---

## 五、性能优化建议

### 5.1 通用优化

| 优化项 | 方法 |
|--------|------|
| 纹理压缩 | 使用 ETC2/ASTC 压缩 |
| 网格合并 | 合并静态网格减少 Draw Call |
| LOD | 为远处物体启用剔除 |
| 遮挡剔除 | 启用 Occlusion Culling |

### 5.2 移动端特定优化

```gdscript
# 在游戏启动时应用移动端优化
func apply_mobile_optimizations():
	if PlatformConfig.is_mobile_platform():
		# 降低 MSAA
		ProjectSettings.set_setting("rendering/anti_aliasing/quality/msaa_3d", 0)
		# 减少阴影距离
		ProjectSettings.set_setting("rendering/shadows/directional_shadow/max_distance", 30.0)
		# 降低纹理质量
		# 限制帧率
		Engine.max_fps = 30
```

### 5.3 Web 端特定优化

- 启用 VRAM 纹理压缩
- 压缩 JavaScript 和 WASM
- 使用 CDN 加速资源加载
- 实现渐进式加载

---

## 六、自动化构建脚本

### 6.1 一键构建脚本 (PowerShell)

```powershell
# build.ps1
$projectPath = "f:\AIgc\trae_project"
$outputPath = ".\builds"

# 创建输出目录
New-Item -ItemType Directory -Force -Path $outputPath

# Windows 构建
Write-Host "Building for Windows..."
godot --headless --path $projectPath --export-release "Windows Desktop" "$outputPath\windows\MazeRunner3D.exe"

# Web 构建
Write-Host "Building for Web..."
godot --headless --path $projectPath --export-release "Web" "$outputPath\web\"

# Android 构建
Write-Host "Building for Android..."
godot --headless --path $projectPath --export-release "Android" "$outputPath\android\MazeRunner3D.aab"

Write-Host "Build complete!"
```

### 6.2 GitHub Actions CI/CD

```yaml
# .github/workflows/build.yml
name: Build Game

on:
  push:
	tags:
	  - 'v*'

jobs:
  build:
	runs-on: ubuntu-latest
	steps:
	  - uses: actions/checkout@v3
	  
	  - name: Setup Godot
		uses: chickensoft-games/setup-godot@v1
		with:
		  version: 4.2.0
	  
	  - name: Build Web
		run: |
		  godot --headless --export-release "Web" ./builds/web/
	  
	  - name: Upload Web Build
		uses: actions/upload-artifact@v3
		with:
		  name: web-build
		  path: builds/web/
```

---

## 七、测试清单

### 7.1 功能测试

- [ ] 迷宫生成正确性 (所有尺寸)
- [ ] 第一人称控制响应
- [ ] 跳跃和冲刺功能
- [ ] 技能系统 (路径高亮/瞬移/破墙)
- [ ] 能量方块收集
- [ ] 关卡完成检测
- [ ] 计时器准确性
- [ ] 进度保存/读取
- [ ] 暂停/恢复功能

### 7.2 性能测试

- [ ] PC: 60 FPS 稳定
- [ ] 移动端: 30 FPS 稳定
- [ ] 内存占用 < 500MB (移动端)
- [ ] 加载时间 < 5秒

### 7.3 兼容性测试

- [ ] Windows 10/11
- [ ] macOS 12+
- [ ] Android 8.0+
- [ ] Chrome/Firefox/Safari (WebGL)

---

## 八、常见问题

### Q1: Android 导出失败
**解决**: 检查 SDK/NDK 路径配置,确保使用正确版本

### Q2: WebGL 黑屏
**解决**: 检查服务器 HTTP 头配置,确保启用 Cross-Origin 头

### Q3: 移动端帧率低
**解决**: 应用移动端优化设置,降低纹理质量和阴影

---

**文档版本**: 1.0.0  
**更新日期**: 2024
