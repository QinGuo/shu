# 《蜀 · 蜀山剑心录》阶段沉淀总结与工程规范（2026-12-16）

本文档沉淀截至 2026-12-16 的已验证版本基线、新增角色/美术管线、关键工程红线及下一阶段开发路线图；完整踩坑复盘与实操细则另见 [PRODUCTION_EXPERIENCE_PLAYBOOK.md](PRODUCTION_EXPERIENCE_PLAYBOOK.md) 与 [HD2D_BATTLE_STANDARD.md](HD2D_BATTLE_STANDARD.md)。

---

## 一、当前已验证版本基线

1. **发行版封面与双入口架构**
   - 发行版主封面（[xiake_release_title_screen.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/xiake_release_title_screen.gd)）保留高分辨率山水廊檐视觉与新手引导，右下角提供 **调试模式** 小入口直达完整测试总控台。
2. **四季长卷养成与渐进习武**
   - 四季庭院环境光影、脚底锚点贴合、昼夜行者层（[xiake_cultivation_stage.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/xiake_cultivation_stage.gd)、[xiake_scenic_walker_layer.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/xiake_scenic_walker_layer.gd)）。
   - 主角武艺随修行渐进解锁习得（[chapter1_build_system.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/chapter1_build_system.gd)）。
   - 《两盏茶》问天峰漫游重制（[tea_walk_stage.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/tea_walk_stage.gd)），以杭州城漫游交互方式重构景点探索。
3. **3D HD-2D 六角战棋与素雅 HUD**
   - 素雅浅色半透明战棋 HUD（[wuxia_battle_hud.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/wuxia_battle_hud.gd)），默认 `0.5x` 战斗演出速度，支持自动战斗 `[B]`、撤回 `[Z]`、镜头跟随棋盘绑定与丝滑进出战过渡。
4. **自由演武沙盘、双城游历与志录体系**
   - 自由演武沙盘（[shushan_sandbox_arena_director.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/shushan_sandbox_arena_director.gd)）：**11 处名景战场 × 5 位同行同门 × 8 套敌阵首领 × 5 项试剑词条**。
   - 双城按需分包漫游（成都 `chengdu.pck`、杭州 `hangzhou.pck`、剑技动作 `sword_arts.pck`）。
   - **人物志**（[xiake_cast_dossier_overlay.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/xiake_cast_dossier_overlay.gd)）已扩充至 **20 位**（含林楚汐、祝红缨、莫笑生、萧止戈），联动 **博物图鉴**（[chapter1_codex_overlay.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/chapter1_codex_overlay.gd)）与 **结局/剧情 CG 画廊**（[xiake_ending_gallery.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/xiake_ending_gallery.gd)）。

---

## 二、角色图集与战斗特效管线

### 1. 7 姿态战斗图集与法线贴图
使用最小 Alpha 谷值切分（避免邻帧或半身像边缘串色），配套法线贴图烘焙脚本 [bake_hd2d_character_normals.py](file:///home/x1-lite/Work/agy/games/shu/tools/bake_hd2d_character_normals.py)：

| 图集名 | 对应脚本 / 说明 |
| :--- | :--- |
| `hd2d_poses_jiang` / `allies` / `rivals` / `bosses` | 主角与蜀山同门、江湖名宿、古坛首领基础 7 姿态图集 |
| `hd2d_poses_heroines` | 双城红颜打包脚本 [pack_heroine_combat_poses.py](file:///home/x1-lite/Work/agy/games/shu/tools/pack_heroine_combat_poses.py) |
| `hd2d_poses_villains` + `mo_mask_phases.webp` | 双反派首领打包脚本 [pack_villain_combat_poses.py](file:///home/x1-lite/Work/agy/games/shu/tools/pack_villain_combat_poses.py) |

### 2. 已实装新角色与核心战棋机制
- **林楚汐（杭州红颜）**：清风折扇（拂荷、清涟叠浪、孤山飞花）× 碧荷油纸伞（收伞点水、听雨擎澜、烟雨归荷），青碧+淡荷粒子与轻顿帧，偏控场与护阵。
- **祝红缨（成都红颜）**：双股短刀（双刀·斩风）× 红缨长枪（红缨·破阵、炽凰裂阵），赤朱+银杏金粒子与重顿帧，偏突袭破防。
- **莫笑生（残戏客 · 青城变脸）**：`"mask_opera"` 风格；**一袖换面**四相轮转（白面·笑面生 / 赤面·怒目将 / 墨面·泣血鬼 / 裂面·破相），破招或合击打入 1 回合眩晕易伤；四相图标同步渲染于 **Boss 头顶浮标 (`BossMaskPhaseFloat`)、顶部行动条角标 (`MaskPhaseBadge`)、右上角敌阵意图卡 (`IntentMaskIcon`)**。
- **萧止戈（天衡尊者 · 玄铁无锋重剑）**：`"heavy_iron"` 风格；开局自带 2 层 `sword_shield`、正面受击触发「玄铁反震」、半血觉醒《归寂封剑》。
- **剧情 CG 新增**：`cg_story_heroines_duo.webp`、`cg_story_hongying_ginkgo.webp`、`cg_story_six_heroes_alliance.webp`、`cg_story_villains_showdown.webp`。

---

## 三、工程红线与避坑沉淀（Engineering Guardrails）

1. **9 字体 SFNT `cmap` 红线**
   - 严禁在 GDScript UI 文案中使用 Unicode Emoji。
   - 新增中文文案后必须重编 `ShuChapter1Serif.otf` 并运行 `.agents/skills/shu-verify/scripts/check_web_fonts.py`，保证输出 `MISSING_IN_9_WEB_FONTS: {}`。
2. **WebGL 四包体积与固定图集 UV 红线**
   - 包体上限：`index.pck <= 36.0 MB`（当前 `35.82 MB`），`hangzhou.pck <= 68.0 MB`（当前 `61.97 MB`）。
   - 在 [build_chapter1_web.py](file:///home/x1-lite/Work/agy/games/shu/tools/build_chapter1_web.py) 中，所有 `is_fixed_atlas` 与 `hd2d_combat_poses` **必须保持 `size_limit = 0`**，严禁缩放分辨率，否则 [courtyard_human_stage.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/courtyard_human_stage.gd) 中的固定像素 `Rect2` 会切帧错位。
   - 所有动态拼接加载的 `res://` 纹理路径必须在打包脚本中保留字面量，供 `RES_REF_RE` 扫描归入对应分包。
3. **GDScript 4 语法与战棋浮标锚点**
   - 禁止将三元列表字面量 `[...] if cond else [...]` 直接赋值给类型化 `Array[T]`（需声明为无类型 `: Array`）。
   - 战棋 `compact` 模式下会隐藏单位标签 `_tags[mi]`；所有头顶状态浮标（如 `BossMaskPhaseFloat`）必须直接锚定 `standee.card_anchor()`。
4. **4 阶段验证门禁（`shu-verify`）**
   - Stage 1 字体审计 → Stage 2 无头全量 E2E（当前 `chapter1_full_e2e_test.gd`：**`1365 checks, 0 failures`**，`0` `SCRIPT ERROR`）→ Stage 3 WebGL 四包导出与包体检查 → Stage 4 Chrome Headless CDP（强制 `1440×900` `Emulation.setDeviceMetricsOverride` + `--password-store=basic --use-mock-keychain`，`Console errors: 0`，逐张 `read_file` 目视验收）。

---

## 四、已知轻微遗留与下一阶段开发路线图

- **已知小项**：（已处理）沙盘顶部计数文案已与按钮对齐。
- **候选方向 A（主线与双城剧情实装反派双煞）**：将 **莫笑生（成都夜巷伏击）** 与 **萧止戈（问天古阶 / 苍玄古坛守关）** 正式接入第二/三章主线战前对峙过场（联动 `cg_story_villains_showdown.webp`）与通关奖励结算。
- **候选方向 B（双城红颜四幕情感解密支线）**：串通 **林楚汐（西湖听雨阁 / 天心剑谱）** 与 **祝红缨（锦里醉仙居 / 赤卫军遗孤）** 的「初识 → 渐知 → 相恋 → 揭秘」四段养成剧情战与二阶觉醒合击。
- **候选方向 C（战棋表现力与产品打磨）**：为莫笑生变脸/破面追加慢镜与戏剧鼓点音效、为萧止戈玄铁重击增加震屏与金属余响、补全沙盘UI计数文案与发行版首页新手引导闭环。

---

## 五、2026-12-12 增量沉淀

### 1. 统一 6 帧步跑管线（约 3 头身）
- 打包工具：[pack_character_locomotion.py](file:///home/x1-lite/Work/agy/games/shu/tools/pack_character_locomotion.py)：`--walk-in/--run-in/--out`，输出 `1536×576` RGBA WebP（`256×288` 单格、`foot_y=276`、身高 `236px`，第 0 行走、第 1 行跑）。
- 已有图集：`jiang`、`tinglan`、`xiaotang`、`yunzhou`、`chuxi`、`hongying`、`moxiaosheng`、`xiaozhige`、`ye_zhixian`，共 **9 位核心角色**均已配齐独立 6 帧走 + 6 帧跑 `1536×576` WebP 图集（`RUN_ROW_REUSES_WALK = {}`）。
- 接入点：动效器 [wuxia_character_motion.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/wuxia_character_motion.gd)（`COMPANION_LOCOMOTION_PATHS`）、3D 战棋 `courtyard_human_stage._standee_spec_for`（`locomotion_tex`）、世纪公园巡游 `_init_companion_patrols`、杭州/成都街景 [chengdu_actor.gd](file:///home/x1-lite/Work/agy/games/shu/addons/cultivation_mode/chengdu_actor.gd)、山下集镇 [painted_town_walker.gd](file:///home/x1-lite/Work/agy/games/shu/addons/cultivation_mode/painted_town_walker.gd)。养成模式 Q 版不动。
- 城市街景身高红线：广告牌身高 = `2.096427 × display_scale`（与原 `jiang-town.glb` 等高），不要再用 `1.52 × display_scale`（会矮约 28%）。成都仍加载 GLB 但隐藏，只作居民动作片段来源。

### 2. 红颜合击与差异化音效
- 合成音效（零体积）：`lotus_flute_slash`、`crimson_flame_burst`、`opera_mask_gong`、`heavy_iron_bell`、`heroine_combo_duet`（[wuxia_combat_audio.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/wuxia_combat_audio.gd)）。
- 合击演出 `play_combo_cinematic_fx(..., combo_style)`：`lotus_duet` / `phoenix_duet`；HUD 合击横幅后 1.3s 内的敌方剧情横幅会顺延，避免抢镜。
- 音乐广场试招栏新增 `合击试演[C]`（`demo_duet_combo()`）：搭档自动贴身、真气充满、一键施放；射程内无敌时主角先瞬移到最近敌人身旁（仅试招模式）。

### 3. 首玩引导与移动端
- 主线城市横幅：未结识时提示「结识楚汐 / 结识红缨」，结识即计入城中事件；城中伴行（杭州楚汐、成都红缨）在主线中需先结识。
- 手机横屏（CSS 高 < 560）：设计帧改为高 720、宽按屏幕比例（KEEP），字号与点击区约大 25%、无黑边。**运行时切 `CONTENT_SCALE_ASPECT_EXPAND` 在 Web 上不生效（仍按旧 16:9 贴图），不要用。** 竖屏沿用 HTML 横屏提示。
- 世纪公园：`交谈[E]` 触控按钮、逻辑宽 < 1180 时顶栏紧凑。

### 4. 测试沉淀
- E2E 中查找战斗控制器请用 `get_node_or_null("Hd2dManualTacticsController")`；此前用不存在的 `_manual_controller` 属性导致音乐广场整段断言静默跳过，已修复。
- 依赖全局状态（如当前剑派）的断言不要写死起始值。
- 2026-12-12 基线：`index.pck` ≈ `34.29 MB`，`hangzhou.pck` ≈ `64.33 MB`。

---

## 六、2026-12-13 ~ 2026-12-16 里程碑增量与最新基线

1. **大地图、14 座实景战场与世纪公园彩蛋沙盒**：
   - 主页接入《山河舆图·宋境九州》手绘写实大地图直达；名景演武台扩展至 **14 座战场**（新增「世纪公园·音乐喷泉广场」「天衡绝顶·归寂封剑台」「雁门北关·风雪关城头」）。
   - 《世纪公园》（[century_park_stage.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/century_park_stage.gd)）容纳 20 位角色自由对话与三阶实战试武。
2. **剧情深度、全员三情绪立绘与成就闭环**：
   - 完成双反派（莫笑生、萧止戈）四层剥茧主线与终局对比扩充；实装全部 **20 角色 × 3 情绪（60 张 `smile / fierce / worried`）** 半身像、群像互评对话（Ensemble Banter）、**21 项功业碑成就**（[shushan_achievements_director.gd](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/shushan_achievements_director.gd)）与收束尾声。
3. **主城高清比例与方案 C 现代战棋全量升级**：
   - 修复成都主城漫游超采样清晰度与等高比例（[shu_chengdu_district_walker.gd](file:///home/x1-lite/Work/agy/games/shu/addons/cultivation_mode/shu_chengdu_district_walker.gd)、[town_volumetric_standee.gdshader](file:///home/x1-lite/Work/agy/games/shu/scripts/chapter1/town_volumetric_standee.gdshader)）。
   - 方案 C 实装落地：宋韵弹道书法跳字印章、近战贴步顿帧、主角绝学特写与终结微推镜头、成都万里桥台板格位对齐与前景遮罩修复（[plate_chengdu_wanli_occ.webp](file:///home/x1-lite/Work/agy/games/shu/assets/art/occluder_masks/plate_chengdu_wanli_occ.webp)）、6 类场景匹配碎裂路障、保留完整 HUD 的 `[B] 托管中`、指敌直连、蓄势红格常驻、同伴夹击追斩、逼水落澜水花与 `湿缓` 连锁破招。
4. **当前已验证门禁基线（2026-12-16）**：
   - 全量无头 E2E（[chapter1_full_e2e_test.gd](file:///home/x1-lite/Work/agy/games/shu/tests/chapter1_full_e2e_test.gd)）：**`CHAPTER1_FULL_E2E: 1618 checks, 0 failures`**，`0` `SCRIPT ERROR`。
   - WebGL 四分包体：`index.pck = 35.69 MB`（≤ 36.0 MB）、`hangzhou.pck = 67.21 MB`（≤ 68.5 MB）、`chengdu.pck = 90.48 MB`、`sword_arts.pck = 13.59 MB`。
   - 系统制作踩坑宝典已沉淀至 [PRODUCTION_EXPERIENCE_PLAYBOOK.md](file:///home/x1-lite/Work/agy/games/shu/docs/PRODUCTION_EXPERIENCE_PLAYBOOK.md)。

---

## 七、2026-12-26 `v1.0.0-rc1` 全里程碑收官增量

1. **单仓统一架构**：原独立 `sub` 仓库全部 35 组支线原稿已完整合入 [story/sub/README.md](file:///home/x1-lite/Work/agy/games/shu/story/sub/README.md)。
2. **十章主线 × 29 名景战场大合流**：新增蜀山 5 景、成都巴蜀 5 景、杭州西湖 5 景共 **15 座**新 3D HD-2D 实景舞台（总计 **29 座**），全面接入 `Ch01`–`Ch09` 十章主线与自由演武沙盘，并通过 `DISPLAY=:0` 硬件 OpenGL 实拍巡检。
3. **28 位全规格群像闭环**：新增司徒清墨、厉苍崖、苍澜客、赤松子、花千络、裴清辞、柳千盏、沈秋水 **8 位原创名宿**，补齐缺失的 16 张情绪半身像（达成 **28 × 3 = 84 张**），全量收录至 **人物志（28 人）** 与 **世纪公园（28 人）**。
4. **21 声纹包外流式全配音 2.0**：`voice_bible_v1.json` 扩充至 **21 位**黄金母带，补生 `104` 条新增及修订主线/名景对白，实现 `trunk/chapters/ch00..ch09` 与 `corpus_export.json` 全量覆盖；桌面版 `WuxiaVoiceStreamer` 新增 exe 同级 `voices/` 目录探测。
5. **跨平台发布产物**：升级版本号 `1.0.0`，更新公网紧凑包（`chapter1-web` / `shu-itch-web.zip`）、Mac mini 4K 满血预览包（`chapter1-web-hd`）及 `Windows Desktop` 独立导出包。

---

## 八、2026-12-26 `v1.0.0` GA（Milestone 1 / 2 / 3 合流）

1. **Milestone 1（`v1.0.0` 正式收官）**：修复 8 位新名宿在 `WuxiaBattleHud` 中的全部 16 条三情绪立绘映射（28 × 3 = 84 张全量动态情绪）；`WuxiaVoiceStreamer` 支持 `voice_cdn` 参数 / `window.SHU_VOICE_CDN_URL` 外置 CDN 覆盖与同源自动回退；版本号正式晋升 `1.0.0`。
2. **Milestone 2（双城烟火 · `story/sub/` 支线合流）**：自 `story/sub/` 提炼并适配 **8 篇**有声多分支市井剧场（杭州：良渚一梦 / 东岸水路 / 北岸渡线，`11 → 14` 卷支线；成都：合江夜渡 / 罗城橘猫 / 一页雨痕 / 秤上两枚星 / 一匹锦的落款，`11 → 16` 卷支线），完整联动 `ShuPersonaState`、`ShuChronicleLedger` 及城内漫游收尾旗标。
3. **Milestone 3（宗师战棋深化 · 名宿助战、地形、残局谱下卷与传承）**：开放 **5 位**新名宿为可招募助战同伴（司徒清墨 / 苍澜客 / 花千络 / 沈秋水 / 厉苍崖，总计 **12 位**可控同伴并配专属双侠合击）；新增 `turn_shield` / `extra_shatter` / `splash_adj_dmg` 三项地形交互机制；**蜀山残局谱**扩充至 **16 局**（含 Web 分包自动流式加载）；新增 **2 项**宗师词条（共 `7` 项）与二周目传承信物 **「剑心酒葫芦」**。
