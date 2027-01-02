# 《蜀》（蜀道侠客行 / shu）Infinity 自治待办

> **阶段北极星**：将画面表现力与核心玩法体验打造成 **3A 游戏水准**。自治会话仅在 `/home/x1-lite/infinity/worktrees/shu`（`auto/infinity-*` 分支）中执行，重构建/语音/Godot 批量任务需经 `/home/x1-lite/.local/bin/agy-heavy-run` 包装。

## Auto-Eligible Queue (自治绿灯任务)

- [x] `[P1][auto][visual]` **3A 级 HD-2D 景深光影、角色立体感去纸片化与武学水墨粒子演出升级** — 围绕 `scripts/chapter1/hd2d_wuxia_vfx.gd`、`courtyard_human_stage.gd`、`wentian_boss_hd2d_stage.gd`、`city_pack_streamer.gd` 强化角色法线受光/边缘背光/真实落地阴影、刀光剑气与宣纸晕墨粒子分层，提升成都/杭州/蜀山场景层次与氛围纵深（`verify: python3 tools/audit_story_graph.py`） _(Infinity 2027-01-02 04:11: commit 20cdd80)_
- [ ] `[P1][auto][gameplay]` **3A 级武侠战棋见招拆招、武学连携深度与养成抉择张力打磨** — 围绕 `scripts/chapter1/hd2d_battle_director.gd`、`hd2d_manual_tactics_controller.gd`、`formation_skirmish_stage.gd`、`wuxia_battle_hud.gd` 强化剑路/内功克制反馈、Boss 多阶段破绽反制、顿帧/受击反馈与高辨识度侠侣合击战术爽感（`verify: godot --headless --path . --script tests/fast_smoke_test.gd`）
- [ ] `[P2][auto][visual]` **多分辨率战斗与养成 HUD 3A 排版质感与零瑕疵巡检** — 按 `godot-quest-and-ui-audit` 规范并通过 `/home/x1-lite/.local/bin/agy-heavy-run` 优化 4K / 桌面 / 移动横屏下字号清晰度、动效过渡与零越界零重叠（`verify: godot --headless --path . --script tests/fast_smoke_test.gd`）
- [ ] `[P2][auto][qa]` **剧情图谱全分支完整性与孤岛/死路节点清理** — 针对 `tools/audit_story_graph.py` 报出的 ch4/ch5 孤岛与死路节点逐一核验并收口，保障四全线剧情连贯零断层（`verify: python3 tools/audit_story_graph.py`）
- [ ] `[P2][auto]` 为 CourtyardHumanStage 蜀山松院原画场景补充斜向丁达尔晨光体积光柱与松风浮尘微粒，对齐问天剑坛光影纵深（verify: fast_smoke_test.gd + DISPLAY=:0 前后对比）
- [ ] `[P2][auto]` 核查并优化全部 21 张分包战斗底板（成都/杭州/蜀山）的水面 water_rect 与 lantern_flicker 参数，避免周期高光渗入雾空并统一湿石倒影质感

## Needs Human Taste (需人类拍板)

- [ ] `[P1][human]` **3A HD-2D 国风美术质感标杆确认** — 在 Mac mini 试玩 `http://192.168.18.70:18825/` 后，拍板人物立体渲染风格、宣纸奥义演出时长与手绘宋代大地图精细度目标
- [ ] `[P2][human]` **第二章剧情高潮节奏与 itch.io / 小红书首发实机片定调** — 拍板首批对外实机演示片段的镜头脚本与上线时间点
- [ ] `[P2][human]` 在对比墙审视 after_main.png 的问天剑石造型（青金石碑+双旋转虚环）与 after_hangzhou_westlake.png 丝绸水波，确认是否作为其余秘境舞台统一美术标杆

## Completed / Blocked Log
