# 《蜀山侠客传》（shu）Skill Retrospective & Evolution

日期：2026-12-16 · 基线：`main` / `13fb647`（56 commits，含 2026-10-04 至 2026-12-02 实际开发记录）

> 本文档按「知识分类先于建 Skill」「区分内在复杂性与模型/工具能力限制」「未验证经验不标 Active」的原则，记录《蜀》截至 `13fb647` 的开发经验沉淀与演化状态。

## 1. 关键事实与证据摘要

| 阶段 | 提交范围 | 关键证据与可观察事实 |
| --- | --- | --- |
| **紧密人机闭环期**（2026-10-04 ~ 10-24） | `ee55743` ~ `34051e4`（PR #1–#13） | 每次 1–2 个可玩切片交用户试玩拍板：`D028`（否定复杂光影 `Lighting v1`）、`Clouds v1`（增强飘动后获认可）、`D038`（水彩橘猫替换违和 SVG）、`D049–D052`（香炉比例、桌面猫、手形光标）、`D054–D058`（山门庭院、溪边茶亭 v1.3 获批）、`ANIMATION_OPTIONS_LAB`（A 路线→CMU 灰模→固定模型五剑闭环 `v0.2`）、`DIALOGUE_TOOLS_LAB`（发现 Dialogic 退出 `signal 11` 与 Godot 4.7.2 `#111039` 崩溃）、`P0`（`shu_mentor_loop` 试玩通过）、`P1a` 获批、`CHENGPING_P1B_SOURCE_AUDIT`（逐文件 SHA256 审查与算法适配）。 |
| **开放式高速扩量期**（2026-11-26 ~ 12-02） | `7c992c5` ~ `13fb647` | 新增 `EngineSession` + 集镇 + 3D 斜俯视六角自走战斗整合：`addons/cultivation_mode/` 增至 `115` 文件（`*_mode_view.gd` 单继承链深 **51 层**），`scripts/formation_skirmish/` 增至 `75` 文件（`*_stage.gd` 单继承链深 **18 层**），`scenes/demos/` 累计 **289** 个场景，`games/` 累计 **263** 个文件。自动化覆盖极高（`49` 组 `3,683` 项状态测试、`6,950` 种战斗对照、原生双分辨率 + Chrome），但 `DECISIONS.md` 中 `264` 条均为「实施候选」，`DEVELOPMENT.md` 中 `55` 处注明「玩家试玩待验证」。 |

---

## 2. 知识分类表（先分类，后决定存放位置）

| 知识条目 | 知识类型 | 复用范围 | 当前存放位置 | 理由 |
| --- | --- | --- | --- | --- |
| 江砚秋／叶知闲／余观涛人物表、听雨廊／后山／石桥坐标、五剑数值与《两盏茶》故事 | Project-specific knowledge | Shushan-specific | [SPEC.md](SPEC.md)、[shu-binding.md](../.agents/skills/game-cultivation-build/references/shu-binding.md) | 绑定具体世界观、人物与数值，不可抽象为通用规则 |
| `EngineSession`、`SaveStore`、`walks_contract`、`town_navigation`、`EnvironmentPresenter`、`AmbientLifePresenter`、`formation_skirmish` 规则内核 | Reusable executable capability | Shushan-specific / Genre-specific | `addons/cultivation_mode/`、`scripts/`、`tools/` | 可执行能力留在宿主代码与工具脚本，不复制进 `SKILL.md` |
| 分层游戏验证流程（L1 静态闭包/字库 → L2 无头规则/Oracle → L3 多视口/像素差分 → L4 导出/跨进程/Chrome → L5 人类试玩边界） | Reusable procedural knowledge | General | [game-verification-layered](../.agents/skills/game-verification-layered/SKILL.md) | 跨项目可复用，直接解决“测试全绿但视觉/Web/退出崩坏”问题 |
| 切片迭代治理（单状态权威、紧密试玩闭环、Second-Adopter 抽取门槛、隔离 A/B 实验、跨仓 SHA256 审查移植） | Reusable procedural knowledge | General | [game-slice-iteration](../.agents/skills/game-slice-iteration/SKILL.md) | 经 `shu` 全程正反两面证据检验的 AI-Native 开发工作流 |
| 养成／画景／生趣／动作／美术五大制作工作流 | Reusable procedural knowledge | Genre-specific / General | `.agents/skills/game-{cultivation,painted-scene,ambient-life,image-motion}-build/`、`.agents/skills/game-art/` | 更新现有 Skill，避免重复造轮 |
| 各 Skill 对比验证案例、5 层验收矩阵与日志洁癖清单 | Quality criteria | General / Genre-specific | 各 Skill 下 `references/evaluation-case.md`、[evidence-matrix.md](../.agents/skills/game-verification-layered/references/evidence-matrix.md) | 保持 `SKILL.md` 精炼，验收与对照标准按需加载 |
| 3D 斜俯视六角自走战斗交互设计（`v117–v274` 预览、照面、对比复盘） | Unverified insight | Genre-specific | 本文第 4 节 Candidate Registry | `264` 个候选切片尚缺人类玩家试玩拍板，严禁标为 Active |
| 有界切片合并上限（连续 `≤ 3–5` 未试玩切片停下来验收；继承链 `≤ 3–4` 层） | Unverified insight | General | [game-slice-iteration](../.agents/skills/game-slice-iteration/SKILL.md)（标为 `Candidate`） | 基于 `13fb647` 深度 51 继承链事后提炼，待下一轮多切片迭代实测 |

---

## 3. Skill 生命周期与复杂度归因表

| Skill | 路径 | 复用范围 | 生命周期 | 核心驱动（Intrinsic vs. Capability-induced） | Last Validated | 主要 Review Triggers |
| --- | --- | --- | --- | --- | --- | --- |
| `game-verification-layered` | [SKILL.md](../.agents/skills/game-verification-layered/SKILL.md) | General | **Active** | **Intrinsic**：软件/视觉/手感多层事实分离；**Capability**：Godot 4.7.2 `#111039`、JSON float、系统字体掩盖 Web 缺字 | 2026-12-16 | Godot 升级越过 `4.7.2`；更换渲染后端；引入新视觉 QA 工具 |
| `game-slice-iteration` | [SKILL.md](../.agents/skills/game-slice-iteration/SKILL.md) | General | **Active** *(防膨胀上限标 `Candidate`)* | **Intrinsic**：单状态权威、品味由人拍板；**Capability**：非破坏性并排增量导致继承链膨胀 | 2026-12-16 | 下一轮多切片周期验证 `≤ 3–5` 切片 / `≤ 3–4` 继承上限效果 |
| `game-cultivation-build` | [SKILL.md](../.agents/skills/game-cultivation-build/SKILL.md) | Genre-specific | **Active** | **Intrinsic**：有限时间机会成本、对象中心交互、R15 语音边界 | 2026-12-16 | 引擎接入完整 `cue`/回忆播放；整合深度 51 视图继承链 |
| `game-painted-scene-build` | [SKILL.md](../.agents/skills/game-painted-scene-build/SKILL.md) | Genre-specific | **Active** | **Intrinsic**：玩家可见收益优先于复杂度；**Capability**：固定桌面底图拉伸需局部裁剪修复（`D050`） | 2026-12-16 | 转向纯 3D 场景为主；新底图彻底分离可缩放道具 |
| `game-ambient-life-build` | [SKILL.md](../.agents/skills/game-ambient-life-build/SKILL.md) | Genre-specific | **Active** | **Intrinsic**：栖息地真实能力门禁、Busy 注意力退让、固定 seed 可复现 | 2026-12-16 | 扩展到自由行走 3D 城镇动态避障动物 |
| `game-image-motion-build` | [SKILL.md](../.agents/skills/game-image-motion-build/SKILL.md) | Genre-specific | **Active (Route B)** / **Under Review (Route A)** | **Intrinsic**：全身发力与锚点策略；**Capability**：Route A 视频生成难稳控双手兵器且需双模型 ONNX 局部抠像 | 2026-12-16 | 视频生成具备原生真 Alpha 且双手兵器稳定；或全面转向实时 3D |
| `game-art` | [SKILL.md](../.agents/skills/game-art/SKILL.md) | General | **Active** | **Intrinsic**：实景校准与双阶段分工；**Capability**：Qwen 3.0 无原生透明输出且易偏移需局部多边形合成（`D049`） | 2026-12-16 | 图像模型支持原生透明通道与像素锁定局部编辑 |

---

## 4. Candidate Knowledge Registry（未验证经验，严禁提前升格为 Active）

1. **斜俯视 3D 六角自走战斗交互模式（`v117–v274`）**：包括“照面选令展开棋盘 → 首拍/路线悬停预演 → 实战隐藏常态格线 → 逐拍近看重放与师父复盘”。虽已通过自动化与多端构建，但 `264` 个候选切片**尚未经人类制作人试玩拍板**，故暂存为 Candidate，不抽象为独立 Combat Skill。
2. **山下集镇 HD2D 混合视觉调优（`P1B_TOWN_HD2D_SLICE.md`）**：数据与存档合同已过技术验证，但镜头构图、四向人物与行走节奏仍待人类试玩确认。
3. **叶知闲 `mentor_zhixian` v2 声线与 X1 真实设备听感**：`player_yanqiu` v3 获认可，但 `mentor_zhixian` v2 尚未确认，且 X1 仅测得 PipeWire `auto_null` 虚拟输出。
4. **有界切片合并上限（`≤ 3–5` 未试玩切片 / `≤ 3–4` 继承层数）**：已在 `game-slice-iteration` 中显式标为 `Candidate`，待下轮实战校准阈值。

---

## 5. 被拒绝沉淀的经验与反模式

| 条目 | 处理结果 | 拒绝或淘汰原因 |
| --- | --- | --- |
| 将 `runtime-contract.md` 旧拟议类当作现行引擎接口 | 标为 **Deprecated proposal** | 已被实际实现的 `addons/cultivation_mode/README.md`（`EngineSession`）取代 |
| 无限制 `vN extends vN-1` 非破坏式叠加（`51` 层 view、`18` 层 stage、`289` 场景） | **反模式记录** | 虽保护了旧演示不回归，但未设合并周期导致严重维护债务 |
| `D028` 复杂实时 2D 光影管线（`DirectionalLight2D` + 遮挡器 + 软影） | **拒绝作为默认方案** | `266` 项检查全绿但玩家肉眼无感知，性价比不成立 |
| 一次性全局阈值清除视频抠像背景（`v4` 早期试错） | **拒绝** | 会误擦细剑与衣带；必须保护核心前景并局部修正 |
| 在单一实景后直接抽取通用 `shu_scene_runtime` Addon | **拒绝** | 遵循 Second-Adopter 原则，先经多场景验证再讨论抽取 |
| 直接接入 Dialogic `2.0-alpha-20` 或全量拷贝 `Chengping` `GameState` | **拒绝** | 隔离实验暴露原生退出 `signal 11` 与 Web UID 警告；直接拷贝会破坏单状态权威 |

---

## 6. 当前验证状态与缺失证据

- **已完成检查**：`game-cultivation-build/scripts/validate_package.py --repo .`（`30` 引用、`6` 节点、`10` 阶段、`2` 物件及历史源码哈希通过）、`game-art/scripts/doctor.py --no-network`（本地就绪；未配置云端 Key）、`game-art` `35` 项 mock 单元测试、全部 `7` 个 `SKILL.md` Frontmatter／结构／相对链接离线校验、`git diff --check`。
- **缺失证据（明确标记为未验证）**：
  1. 尚未开展 **Agent with Skill vs. Agent without Skill** 的真实对照任务实验（各主要 Skill 下均已提供可执行 `references/evaluation-case.md`，状态均标记为 `Ready to execute — Not yet run`）。
  2. `264` 个 Nov–Dec 战斗/整合切片的人类制作人试玩认可。
  3. Windows 实机、Steam Deck、物理触屏与真实设备外放听感。

---

## 7. 下一次 Skill Retrospective 的触发条件

满足以下任一条件时，启动下一轮 Retrospective：
1. **人类制作人完成 `v117–v274` 战斗与整合切片试玩**（决定哪些六角自走/复盘模式从 `Candidate` 晋升为新的 `game-tactical-skirmish` Skill 或被废弃）。
2. **完成一轮 `addons/cultivation_mode/` 或 `scripts/formation_skirmish/` 架构收拢**（验证 `game-slice-iteration` 的有界合并上限是否有效）。
3. **执行完至少 2 组 `evaluation-case.md` 的 With-Skill vs. Without-Skill 对照实验**（用实测 rework、耗时与缺陷数据修订 Skill）。
4. **核心依赖发生重大变更**：Godot 升级越过 `4.7.2`、图像/视频模型获得原生 Alpha 与双手兵器稳定输出，或新增多人/桌面原生发行目标。
