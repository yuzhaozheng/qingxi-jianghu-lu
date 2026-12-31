# 《青溪江湖录》技术路线 v1

## 一、先说结论

**推荐主线：Godot 4 + GDScript，先做 Windows/PC 版，同步保留 Android 与 Web 导出。**
后端暂时不需要；将来要云存档、排行榜、运营活动时，再加 Python/FastAPI。React 只做官网和运营后台，不进游戏本体。

唯一的例外：如果第一发布平台定死是**微信小游戏**，那就改选 **Cocos Creator + TypeScript**。引擎选择由第一平台决定，选完不要中途换。

## 二、候选引擎对比

| 引擎 | 语言 | 适合 | 不适合 | 结论 |
|---|---|---|---|---|
| Godot 4 | GDScript（像 Python）/ C# | 2D 像素、TileMap、独立开发、Steam/PC/Android/Web、免费无抽成、项目文件是文本便于 AI 协作与 Git 管理 | 微信小游戏官方适配弱；主机需第三方 | **推荐** |
| Cocos Creator 3.x | TypeScript | 微信/抖音小游戏、H5、前端程序员上手快、国内生态与支付登录链路完整 | PC/Steam 独立游戏生态弱于 Godot；版本迭代快教程易过期 | 微信优先时选它 |
| Phaser（Web） | TypeScript | 浏览器即开即玩、分享链接验证玩法、与 React 整合 | 长期大体量沙盒的编辑器工具链弱；上 Steam/移动要套壳 | 只适合做一次性验证原型 |
| Unity | C# | 移动端、主机、资源商店、团队协作 | 对纯 2D 像素过重；授权与包体成本；学习曲线陡 | 不选，杀鸡用牛刀 |
| RPG Maker | 事件指令/JS | 剧情 RPG 快速出活 | 沙盒建造、实时战斗、NPC 作息都要魔改 | 不选，玩法装不下 |

为什么 Godot 适合我们这个游戏：俯视角瓦片地图、Y 轴排序、2D 光照（夜晚灯笼、灵潮紫雾）、粒子、导航寻路（NPC 作息）、动画状态机都是引擎原生能力；GDScript 语法接近 Python，你和我都能快速读写；场景与资源是文本格式，版本管理与 AI 辅助改代码都顺。

## 三、推荐架构（Godot 路线）

```
qingxi-jianghu/
├── project.godot
├── scenes/            # 场景：谷、镇、秘境、建筑室内、UI
│   ├── valley/  town/  dungeon/  battles/  ui/
├── scripts/
│   ├── autoload/      # 全局管理器：GameState/Time/Inventory/Quest/Save/Audio
│   ├── player/  npc/  enemy/  companion/  boss/
│   ├── systems/       # 建造/耕种/烹饪/锻造/炼丹/武学/秘境/客人/灵潮
│   └── data/          # 数据加载与校验
├── data/              # 数据表（JSON/CSV，策划可改不碰代码）
│   ├── items/items.json
│   ├── recipes/cooking.json  alchemy.json
│   ├── crops/crops.json
│   ├── quests/chapter_01.json  main/  side/  bounties/  trials/
│   ├── dialogues/chapter_01.json
│   ├── npcs/npcs.json  guests/guests.json
│   ├── martial_arts/techniques.json  manuals.json  schools.json
│   ├── forging/materials.json  recipes.json  blueprints.json  equipment.json  enhancements.json
│   ├── building/buildings.json  building_recipes.json  building_upgrades.json  building_sets.json
│   ├── dungeons/dungeons.json  rooms.json  encounter_tables.json  drop_tables.json
│   └── bosses/bosses.json  arenas.json  boss_phases.json  drop_tables.json
├── assets/
│   ├── sprites/  tilesets/  ui/  audio/
└── tools/             # Python 小工具：数据校验、素材切图、数值模拟
```

关键设计决定：

1. **数据驱动**：物品、配方、任务、武学招式、心法、蓝图、装备、秘境房间、Boss 阶段、独立战场、掉落表、NPC 作息与对话全部进数据表。加内容 = 加数据行，不改代码。这是沙盒游戏能持续扩内容的前提。
2. **管理器 + 信号总线**：时间、背包、任务、存档各自独立，靠信号通信，避免一个巨型脚本。
3. **NPC 状态机**：作息表驱动（时段→地点→动作），天气与事件可覆盖。伙伴派活、客人投宿都是同一套状态机的不同配置。
4. **地图分块加载**：青溪谷、青石镇、秘境是独立场景，传送门切换；秘境程序生成用随机房间拼接。
5. **存档**：本地 JSON 存档（多槽位），版本字段预留迁移；云存档后期接后端。
6. **像素规范**：瓦片 32×32，角色 48×64，纹理过滤关闭（保持像素锐利），整数缩放适配分辨率。

## 四、美术与音频管线

- 像素绘制：Aseprite（角色动画、瓦片集）；概念图用 AI 生成做方向参照，最终素材按规格重绘或 AI 生成后人工修整，风格统一靠色板锁定。
- 地图编辑：Godot 内置 TileMapLayer；复杂区域可先用 Tiled 拼再导入。
- 音频：笛箫古筝氛围 BGM 分区域/昼夜切换；音效先用合成与免费库，正式版再定制。
- 字体：开源中文像素字体或思源字体，注意商用授权核查。

## 五、后端要不要（Python 的位置）

单机版不需要服务器。以下功能出现时再加 Python/FastAPI + PostgreSQL：

- 云存档与账号、排行榜、每日委托/活动配置下发、数据埋点分析；
- 客人事件/节日活动的远程开关；
- 将来联机（好友串门）需另行评估：Godot 高层多人 API 或专用服务器，这是大工程，MVP 明确不做。

React 的位置：游戏官网、下载页、运营后台（看数据、配活动），与 TypePro 的技术栈复用。

## 六、开发节奏（按 P0 切片）

| 阶段 | 目标 | 验收 |
|---|---|---|
| 第 0 步 | Godot 工程骨架：移动、碰撞、相机、昼夜、存档 | 角色能在空谷里走、睡觉存档 |
| 第 1 步 | 青溪谷：采集、耕种、烹饪、建造网格 | 完成一天经营循环 |
| 第 2 步 | 战斗与武学：普攻三段、绝技、闪避、人/黄阶招式、心法槽、野兽/山贼 AI、独立 Boss 战场框架 | 夜里守谷并击败罗三刀 |
| 第 3 步 | 阿棠+沈孤舟：作息、派活、随行、对话送礼 | 伙伴系统跑通 |
| 第 4 步 | 青石镇：店铺、任务板、锻造、镖局、破庙事件 | 出谷—赶集—锻造—回谷循环 |
| 第 5 步 | 废弃矿洞重复秘境 + 掉落保底 + 灵潮夜 + 第一章剧情 | P0 完整可玩，找人试玩 |
| 之后 | 按 P1 扩竹海/雪岭/黄沙与白小满唐小锤，P2 天门终章 | 每扩一区先过试玩反馈 |

每一步都导出 Windows 版实机验证；Web 版只在里程碑时导出给朋友试玩（注意浏览器跨域隔离响应头要求）。

## 七、风险与对策

- **内容量爆炸**：51 个场景是全量设计，开发严格按 P0→P1→P2，数据驱动让加内容变便宜。
- **美术产能**：像素素材是最大瓶颈。先用占位素材跑通玩法，风格验证后再批量生产；角色先做主角+阿棠+沈孤舟三套动画。
- **数值失衡**：用 Python 写数值模拟工具（一天收益、作物周期、战斗 DPS），数据表改完先跑模拟再进游戏。
- **中途换引擎**：选定 Godot 就不再回头；微信小游戏若成刚需，在立项前改选 Cocos，而不是做一半迁移。

## 八、待你拍板

1. 第一发布平台：PC/Steam（选 Godot）还是微信小游戏（选 Cocos）？
2. 是否先做一个网页小原型验证手感（Phaser，一次性），还是直接 Godot 工程起步？
3. 美术：AI 生成修整为主，还是找像素画师合作？
