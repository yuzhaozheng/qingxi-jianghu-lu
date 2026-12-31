# 青溪江湖录

《青溪江湖录》是一款 Q 版像素风中国武侠沙盒生存游戏，使用 **Godot 4 + GDScript** 开发，PC 版优先。

天下灵脉将断之时，你守着一座无名山谷，把破屋建成江湖人人想回的家，再决定这个江湖的未来。主线负责解锁区域、系统与世界状态；玩家随时可以停下来种田、盖房、钓鱼、招待江湖客人。

## 当前状态

- 设计文档与概念图已归档在 `docs/`；
- Godot 工程框架已搭建：占位青溪谷、玩家移动/交互、HUD、时间/背包/任务/对话/存档管理器、JSON 数据表；
- 正式像素素材、完整战斗、建造与第一章演出尚未完成。

## 运行

1. 安装 Godot 4.8 stable（或更新稳定版）。
2. 打开根目录 `project.godot`。
3. 按 F5 运行。

操作：WASD/方向键移动，E 交互，J/鼠标左键攻击（占位），空格/Shift 闪避（占位），Esc 快速存档。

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
- [概念图](docs/concept-art/)

## 数据校验

```bash
python3 tools/validate_data.py
```
