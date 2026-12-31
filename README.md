# 青溪江湖录

《青溪江湖录》是一款 Q 版像素风中国武侠沙盒生存游戏，使用 **Godot 4 + GDScript** 开发，PC 版优先。

天下灵脉将断之时，你守着一座无名山谷，把破屋建成江湖人人想回的家，再决定这个江湖的未来。主线负责解锁区域、系统与世界状态；玩家随时可以停下来种田、盖房、钓鱼、招待江湖客人。

## 当前状态

- 设计文档与概念图已归档在 `docs/`；
- Godot 工程框架已搭建：占位青溪谷、玩家移动/交互、HUD、时间/背包/任务/对话/存档管理器、JSON 数据表；
- 正式像素素材、完整战斗、建造与第一章演出尚未完成。

## 启动项目

项目使用 **Godot 4.8**，不需要安装 Node.js，也不需要另起本地服务器。

### Windows

1. 安装 Godot 4.8；已经安装可跳过：

   ```powershell
   winget install --id GodotEngine.GodotEngine --version 4.8 --exact
   ```

2. 重新打开 PowerShell，进入项目根目录（即包含 `project.godot` 的目录）。

3. 选择一种方式启动：

   - **直接运行游戏**：

     ```powershell
     Godot_v4.8-stable_win64 --path .
     ```

   - **打开 Godot 编辑器进行开发**：

     ```powershell
     Godot_v4.8-stable_win64 --path . --editor
     ```

     编辑器打开后按 `F5` 运行项目。

首次启动会自动导入图片、音频等资源，可能需要等待几十秒。如果通过其他方式安装且命令已加入 `PATH`，也可以把上面的可执行文件名替换为 `godot`。

### 其他系统

安装 Godot 4.8 后，在项目根目录执行：

```bash
godot --path .          # 直接运行游戏
godot --path . --editor # 打开编辑器，再按 F5 运行
```

### 游戏操作

- 主菜单：鼠标点击；
- 序章：自动播放，播放开始 1.5 秒后可点击、按空格或 `Esc` 跳过；
- 游戏内：`WASD`/方向键移动，`E` 交互，`J`/鼠标左键攻击（占位），空格/`Shift` 闪避（占位），`Esc` 快速存档。

## 在线调试

Web 调试版由 GitHub Actions 自动导出并发布到 GitHub Pages：<https://yuzhaozheng.github.io/qingxi-jianghu-lu/>。推送到 `main` 后会自动更新；首次使用需要在仓库 Settings → Pages 中将 Source 设为 GitHub Actions。

## 文档

- [世界观与主线](docs/world-and-story-v1.md)
- [序章静态动画脚本](docs/prologue-script-v1.md)
- [玩法设计](docs/gameplay-design-v1.md)
- [任务推进、成长与招式功法](docs/progression-martial-arts-v1.md)
- [武器、招式与成长弧线命名](docs/weapon-technique-naming-growth-v1.md)
- [锻造与秘境刷图](docs/forging-dungeon-design-v1.md)
- [Boss 与独立战斗场景](docs/boss-and-battle-arena-design-v1.md)
- [角色与地图](docs/characters-and-map-design-v1.md)
- [人物、场景与交互图谱](docs/characters-scenes-interactions-atlas-v1.md)
- [第一章剧情脚本](docs/chapter-01-script-v1.md)
- [技术路线](docs/tech-route-v1.md)
- [开发说明](docs/development.md)
- [序章与第一章原型及开发计划](docs/prototype-plan-v1.md)
- [音乐与音效设计](docs/audio-design-v1.md)
- [沙盒建造系统设计](docs/building-system-design-v1.md)
- [概念图](docs/concept-art/)

## 数据校验

Windows：

```powershell
python tools/validate_data.py
```

macOS / Linux：

```bash
python3 tools/validate_data.py
```
