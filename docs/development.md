# 开发说明

## 当前里程碑：工程框架

本仓库已经从“只有设计文档”进入 Godot 4 工程阶段。当前版本是可运行的框架占位场景，不代表正式美术或完整玩法。

已落地：

- Godot 4 项目配置、1280×720 画布、像素纹理过滤关闭；
- WASD/方向键移动、E 交互、J/鼠标左键攻击占位、空格/Shift 闪避占位；
- 青溪谷占位地图：破屋、溪流、药田、谷口竹林、镇灵碑；
- 主角与阿棠占位角色、相机跟随、HUD；
- Autoload 管理器：事件总线、数据注册、游戏状态、时间、背包、任务、对话、存档；
- JSON 数据表：物品、第一章任务、第一章对话、NPC 作息、烹饪与炼丹配方；
- 系统 API 骨架：采集、烹饪、炼丹、建造网格、战斗伤害、伙伴派活；
- Python 数据校验工具。

## 目录约定

```text
scenes/      Godot 场景（世界、角色、UI）
scripts/     GDScript（core / player / npc / systems / ui / world）
data/        策划数据表（JSON）
assets/      正式素材（sprites / tilesets / ui / audio）
docs/        设计文档与概念图
tools/       Python 校验与素材处理工具
```

## 开发原则

1. **数据驱动**：物品、配方、任务、对话、NPC 作息优先写进 `data/`，不要硬编码在场景脚本里。
2. **信号解耦**：系统之间通过 `EventBus` 或管理器信号通信，避免互相持有节点引用。
3. **存档只存耐久状态**：变量、背包、任务、建筑、好感、世界状态；不存临时演出状态。
4. **占位先行**：先用色块验证移动、交互和循环，再替换像素素材，避免美术产能阻塞玩法。
5. **小步提交**：每个里程碑单独提交，提交前运行数据校验。

## 本地运行

1. 安装 Godot 4.8 stable（或更新的稳定版）。
2. 用 Godot 打开仓库根目录的 `project.godot`。
3. 按 F5 运行。操作：WASD 移动，E 交互，Esc 快速存档到槽位 1。

数据校验：

```bash
python3 tools/validate_data.py
```

## 下一里程碑建议

> 完整的序章、第一章原型范围、阶段验收与后续路线见 `docs/prototype-plan-v1.md`。

1. 静态序章《残碑》的分镜播放、跳过与角色创建衔接；
2. 青溪谷正式 TileMapLayer、碰撞边界与 B 模式建造网格；
3. 主角/阿棠像素精灵与四方向行走动画；
4. 采集点刷新、背包 UI、烹饪 UI；
5. 第一章开场演出与任务推进接线；
6. 昼夜光照与睡觉存档循环。

## 在线调试（Web）

`export_presets.cfg` 定义了单线程 Web 导出（关闭 thread support，避免 GitHub Pages 缺少跨源隔离响应头时无法启动）。`.github/workflows/deploy-web.yml` 会在推送到 `main` 后用 Godot 4.8 导出 Web 调试版并部署到 GitHub Pages：<https://yuzhaozheng.github.io/qingxi-jianghu-lu/>。
