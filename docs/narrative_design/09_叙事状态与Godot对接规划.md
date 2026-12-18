# 09 · 叙事状态与 Godot 对接规划

> **工程基线**：Godot 4.7.2 stable + GDScript + Compatibility 渲染器（`.engine-version`）；遵循 [`AGENTS.md`](../../AGENTS.md) 与 [`shu-verify`](../../../../.agents/skills/shu-verify/SKILL.md) 4 阶段验证流水线，坚持以既有 `EngineSession` / `Chapter1Session` 为唯一状态宿主，做**最小侵入、向后兼容**的增量扩展。

---

## 一、 Phase 0 Godot 现有实现全量审计

| 模块 / 文件 | 已有有效实现（保留） | 与新顶层设计的差距与冲突 |
| :--- | :--- | :--- |
| **浪漫与暗线状态机**<br>[`shu_romance_state.gd`](../../scripts/chapter1/shu_romance_state.gd) | 949 行确定性引擎，含 `29` 个 `rm_*` 旗标、`trust/affection/harm_state`、`c_harm_cause`、`spare_key_holder`、16 组合穷举与 `to_dict/from_dict` | ① 仍对齐 `3c9da07`：《移人》台词仍写「攥青松木牌」「均南下转移证人」，尚未对齐 `e04bf3c`；② 尚缺 `sword_heart_stance` 独立字段；③ 因 9 字库缺字曾做临时替字（「恃→争」「焚→火」「乙→二」「吞→饮」「哑巴→孤独」） |
| **Ch7 承诺场切片**<br>[`tianheng_promise_camp_stage.gd`](../../scripts/chapter1/tianheng_promise_camp_stage.gd) | 1035 行，实现 30 秒倒计时雪阶营地行走、三隅（西廊/东角/南檐）独立交互、独行与带疤台词变体 | 需在后续 Ch7 实装时接上真正 Ch0 青石旧物道具展示及《江湖判词》事件写入 |
| **主线剧场编导**<br>[`chapter1_full_journey_director.gd`](../../scripts/chapter1/chapter1_full_journey_director.gd) | 3384 行，52 个 `STORY_SCENES`、已接部分 `rm_*` 选项与双城导演调用 | ① `CHAPTERS` 仍为 7 章，Ch6 胜后直接 `journey_completed`；② 缺独立 Ch0 四幕、`M1`–`M10` 与周师傅/杜承简/冯六戏份；③ `story_shushan_initiation` 合并 4 出身+破局+初心（缺 `talent_qiaoshou`/`talent_fengliu`）；④ `story_ch2_chengdu_post` 捆绑 `H2+L4`、`story_ch2_hangzhou_pre` 捆绑 `C2+H5`；⑤ 残留剧透词 `止戈师兄`、`中原大会` 与兵器 `双刀` |
| **会话宿主与迁移**<br>[`chapter1_session.gd`](../../scripts/chapter1/chapter1_session.gd) | 1465 行，统一承载养成时辰、渡口药单、松院 2v2、问天试炼及旧档 `restore()` | `restore()` 第 122–134 行将旧 `sword_heart_stance` 合并覆盖写进 `rm_oath_*`（`prologue_oath`）并擦除，违反 `03` 对 Ch0 与 Ch7 双镜分立的规范 |
| **偶遇与双城导演**<br>[`xiake_stroll_encounters.gd`](../../scripts/chapter1/xiake_stroll_encounters.gd)<br>[`chengdu_bashu_views_director.gd`](../../scripts/chapter1/chengdu_bashu_views_director.gd)<br>[`westlake_ten_views_director.gd`](../../scripts/chapter1/westlake_ten_views_director.gd) | 已接入 `rm_l2_a` / `rm_c2_a` / `rm_h2_b` 旗标与双城游历剧情 | `xiake_stroll_encounters.gd` 残留 `青城弃徒`（1 处）、`终局揭秘`（2 处）剧透；多处祝红缨兵器仍写 `双刀` / `红缨双刀` |
| **武学、兵器与结局馆**<br>[`chapter1_build_system.gd`](../../scripts/chapter1/chapter1_build_system.gd)<br>[`xiake_ending_gallery.gd`](../../scripts/chapter1/xiake_ending_gallery.gd) | 6 大命格、3 套剑路、5 位同伴与连携技、18 卷水墨结局卡及与 `ShuRomanceState` 互斥接入 | `heroine_hongying_weapon_blades` / `combo_hongying_phoenix`（炽凰双刃破）与主线红缨枪设定分裂；`xiake_ending_gallery.gd` 尚缺《江湖判词》手卷页签与 Ch0 4 早结卡片 |
| **存档与二周目**<br>[`chapter1_save_overlay.gd`](../../scripts/chapter1/chapter1_save_overlay.gd)<br>[`chapter1_ngplus.gd`](../../scripts/chapter1/chapter1_ngplus.gd) | 3 槽位本地持久化、`SHU1:` Zlib 压缩跨端存档码、浏览器防丢双备份、NG+ 遗产文件 | 未来需向 `state` 中平稳挂入 `persona` 与紧凑 `chronicle`（不得破坏既有 `SHU1:` 解码兼容） |
| **战斗与自动化测试**<br>[`wuxia_scenic_battle_stage.gd`](../../scripts/chapter1/wuxia_scenic_battle_stage.gd)<br>[`romance_state_machine_test.gd`](../../tests/romance_state_machine_test.gd) | HD-2D 六角自走棋战场；151 项浪漫状态机无头单测全通过；1,618+ 项全量 E2E | 需在 Phase 3/4 补齐 Ch0 1 回合鞘击教学战及 Ch8 双黑化差异化战局测试 |

---

## 二、 权威状态模型与增量扩展架构

原则：**保留 `EngineSession` + `game.json` 旗标体系为主干，所有新状态全部支持旧档无痛回填。**

### 1. `ShuRomanceState` 校准（对齐 `e04bf3c`）
- 新增独立字段：`var sword_heart_stance: String = ""`（`"" / "protect_folk" / "break_hypocrisy" / "middle_way"`），在 Ch7 正线绝顶破局时单独写入，**不再与 `prologue_oath` 互相覆盖**；新增旗标 `rm_stance_hypocrisy`、`rm_stance_middle`、`rm_stance_protect`（或集中存入紧凑 `state["romance_ext"]` 字典）。
- 修复 `chapter1_session.gd` 旧档迁移：若遇老版本遗留的 `flags["sword_heart_stance"]`，同时保留/映射至新的 Ch7 立场槽，不再误覆盖 Ch0 `rm_oath_*`。
- 更新 `shu_romance_state.gd` 的《移人》文本为「握蜀山掌门正印飞鸽急调江南/川西各分坛疏散」，并与 `romance_branch_simulator_standalone.html` 保持逻辑同构。

### 2. 新增 `ShuPersonaState`（隐性四维人格账本）
```text
state["persona"] = {
  "schema": 1,
  "observed_ids": ["obs_ch0_breakout", ...],   # 严格去重，防刷分
  "phases": {
    "p1": {"EI": [0, 0], "SN": [0, 0], "TF": [0, 0], "JP": [0, 0]},  # Ch0-Ch3
    "p2": {"EI": [0, 0], "SN": [0, 0], "TF": [0, 0], "JP": [0, 0]},  # Ch4-Ch6
    "p3": {"EI": [0, 0], "SN": [0, 0], "TF": [0, 0], "JP": [0, 0]}   # Ch7-Ch9
  }
}
```
- **绝对不存储**：点击耗时、跳过次数、操作间隔等鼠标/键盘行为遥测。
- **读取方式**：全剧运行期仅通过 `ShuPersonaState.dominant_axis(state, "SN")` 等纯只读查询接口供对白/任务微调；UI 层面直到 Ch9《江湖判词》展开前完全不可见。

### 3. 新增 `ShuChronicleLedger`（轻量事件溯源账本）
```text
state["chronicle"] = [
  {"id": "ev_ch0_tea_block", "ch": 0, "args": {"origin": "tea"}},
  {"id": "ev_ch4_h4_release", "ch": 4}
]
```
- **防膨胀红线**：只存短小确定性 `event_id` 与必要短枚举参数，**严禁在存档中存储渲染后的整段中文长文**，确保 `SHU1:` Zlib 跨端存档码体积保持在数 KB 级。
- **旧档迁移**：若读取早于本规范的旧存档且缺少 `persona` / `chronicle`，`Chapter1Session.restore()` 自动补齐空结构，`ShuPersonaState` 输出 `undetermined`，《江湖判词》则以 `ShuRomanceState` 已知旗标保守渲染而不虚构细节。

### 4. `trunk/chapters/` 外置章节 JSON 轻耦合规范（Q7 已拍板 · 2026-12-17）
为守住 WebGL `index.pck <= 36.0 MB`（实测 `34.33 MB`，余量 `1.67 MB`）红线并给 3,388 行的 `chapter1_full_journey_director.gd` 减负，自 Ch0 实装起采用**「代码归逻辑、JSON 载剧本」**的轻耦合架构：
- **归档路径**：`trunk/chapters/ch00_teahouse_rain.json` 至 `ch09_jianxin.json`（遵守 `AGENTS.md` 主线写入 `trunk/` 之规定，且保留旧 `STORY_SCENES` 向后兼容直到各章迁移完成）。
- **统一 JSON 顶层结构**：
  ```text
  {
    "schema_version": 1,
    "chapter_id": "ch01_init",
    "scenes": {
      "story_ch1_...": {
        "chapter": "...", "title": "...", "backdrop": "res://...",
        "beats": [...], "choices": [...]
      }
    },
    "persona_nodes": { "obs_id": {"phase": "p1", "axis": "...", "polarity": "...", "weight": 1} },
    "chronicle_events": ["ev_ch1_..."],
    "early_endings": {}
  }
  ```
- **打包与读取规则**：
  1. `Chapter1FullJourneyDirector.get_story_scene()` 优先查询已挂载的章节 JSON 缓存（`res://trunk/chapters/chXX_*.json`），未迁移章节平滑回退既有 `STORY_SCENES`；
  2. 所有在 JSON 中引用的新 `res://assets/...` 路径必须继续在打包脚本注册表 `const` 中保留字面量，防止被 `RES_REF_RE` 遗漏；
  3. 仅十章核心剧本 JSON 文本总体积预计 `< 0.45 MB`，连同 9 字库几百个高频字扩充（`~0.3 MB`）与 3 位新人物轻量化立绘（`~0.35 MB`），可将 `index.pck` 增量严格控制在 **`<= 1.1 MB`** 内（低于 `1.67 MB` 余量，必要时中后期 CG 挂入 `chengdu.pck` / `hangzhou.pck`）。

---

## 三、 WebGL 9 字库、包体预算与工程验证红线

### 1. 9-Web-Font SFNT `cmap` 缺字治理方案
根据 [`shu-verify`](../../../../.agents/skills/shu-verify/SKILL.md) 规范，WebGL 导出包只包含 `tools/build_chapter1_web.py` 打包的 9 个字体子集，任何未覆盖字符在浏览器里会变空白方块。
- **Phase 0 现状与 Q5 裁决（2026-12-17 已拍板）**：`shu_romance_state.gd` 此前因未重打包字库曾临时替字（「恃→争」「焚→火」「乙→二」「吞→饮」「哑巴→孤独」）。制作人已批准在后续逐章剧本落码时走下述标准扩字流，**不再通过替字妥协原文用字**（轻量前置补丁除外）。
- **长期治本工作流**：
  1. 在 **Phase 2 每章详案定稿且准入代码前**，将新增对白/UI 文本统一纳入字表扫描；
  2. 运行 `python3 .agents/skills/shu-verify/scripts/check_web_fonts.py <target_files>` 检查缺字；
  3. 优先通过 `tools/rebuild_chapter1_serif.py` 将核心武侠高频字（「恃」「焚」「乙」「吞」「哑」「鞘」「楔」「闸」「堰」「镖」等）增量打入子集字体并复测 `index.pck <= 36.0 MB` 预算，从而保证游戏文本与定稿剧本字字吻合、不再被迫改词。

### 2. 资源打包与四阶段验证门禁
- **打包正则硬规则**：所有动态加载的 `res://...` 贴图或 JSON 路径，必须在已打包 GDScript 中以完整字符串字面量或 `const` 出现，以被 `RES_REF_RE` 扫描进 `index.pck`。
- **包体红线**：`index.pck <= 36.0 MB`（raw）、`hangzhou.pck <= 68.5 MB`。
- **GDScript 4 语法陷阱防护**：绝不将三元列表字面量直接赋给 `Array[T]`；`call(...)` 传递 `Array[Vector2i]` 前先声明具名类型局部变量。
- **强制验证顺序**（代码改动阶段适用）：
  1. Stage 1：`check_web_fonts.py` → `MISSING_IN_9_WEB_FONTS: {}`；
  2. Stage 2：Godot 4.7.2 无头运行 `romance_state_machine_test.gd`（151+ 项）与 `chapter1_full_e2e_test.gd`（1,618+ 项），0 失败 0 `SCRIPT ERROR`；
  3. Stage 3：`python3 tools/build_chapter1_web.py` 导出 4-Pack 且预算达标；
  4. Stage 4：Chrome Headless CDP 冒烟 + 逐张截图 `read_file` 人工视觉查验。
