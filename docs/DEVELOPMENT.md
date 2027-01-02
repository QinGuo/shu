# 开发流程与扩展计划

## 2026-12-29 · 真实民乐母带·全中后期纯单人剧场与全套测试归零（第二波精修）

接续同日三大支柱工作树（基线 `8040eab`，仍待用户试玩认可并授权后提交/推送至 `QinGuo/shu`）：

- **#1 · 修复历史测试滞后断言，全仓 11 套核心套件 100% 全绿**：
  - 修正 [ch0_ch1_vertical_slice_test.gd](../tests/ch0_ch1_vertical_slice_test.gd) 第 4 章状态机前置旗标（补齐 `ch3_fengliu_knife_found` 与 `journey_in_chengdu` 以对齐既有两段式入蜀规则），并将 [fast_smoke_test.gd](../tests/fast_smoke_test.gd) 第 0 章第 0 拍语音断言改为动态读取当前 `ShuChapterLoader` 剧本。
- **#2 · 第 4/5/6/8 章全中后期纯单人舞台剧改写 + 增量 VoxCPM2 单人配音**：
  - 改写 [ch04_chengdu_journey.json](../trunk/chapters/ch04_chengdu_journey.json)（7 幕 26 拍）、[ch05_hangzhou_sword.json](../trunk/chapters/ch05_hangzhou_sword.json)（7 幕 24 拍）、[ch06_cangxuan_altar.json](../trunk/chapters/ch06_cangxuan_altar.json)（4 幕 19 拍，叶知闲自陈书独立由师父原声诵读）与 [ch08_yanmen_pass.json](../trunk/chapters/ch08_yanmen_pass.json)（6 幕 20 拍，拆分冯六/周师傅/林楚汐/萧止戈/莫笑生全部双人混合拍），全第 0/3/4/5/6/7/8 章实现 **0 处 `"A · B"` 混合说话人**，并全面加入 `pause_sec` 戏剧停顿；完整保留所有测试锚定拍序、多分支 `*_variants` 与动态回响键。
  - 重建全部 11 套圆体字库并执行 Godot 4.7.2 重导（`ShuChapter1Serif.otf` 2,853 字形，全仓 **`missing=0`**）。保留 867 条既有高质量纯单人语音缓存，经 `agy-heavy-run` 串行增量合成 **44 条**新增纯单人语音，`.local/voices/manifest.json` 扩展至 **909 条 `.ogg` / 880 键 / 11,271.8s / 94.69 MB**（主包 `+0 KB`）。
- **#3 · 开源真实民乐音色库（MIT SF2 + CC0 实录二胡）升级全部 11 首流式 OST**：
  - 新增溯源清单 [audio_stream_sources.json](../assets/audio/audio_stream_sources.json)，登记 MIT 许可 `MuseScore_General.sf2` v0.2.0（Koto / Taisho Koto / Orchestral Harp / Shamisen / Shakuhachi / Flute / Pan Flute / Cello / Strings Slow / Taiko Drum / Concert Bass Drum / Woodblock / Tubular & Church Bells，SHA-256 `ee51d2c4…bf3`）与 CC0-1.0 许可 `sfzinstruments/aliexpress-erhu`（40 条 24-bit 立体声近场实录二胡采样，commit `6615047b…`）。
  - 新增零外部二进制依赖的纯 Python 渲染引擎 [sf2_acoustic_engine.py](../tools/sf2_acoustic_engine.py)（支持 SF2 2.01 区域继承、无缝延音循环、实测 F0 音准校正、2× 轮循二胡采样、实时国风滑音/揉弦重采样与自动可复现拉取+校验），并接入 [build_audio_stream_pack.py](../tools/build_audio_stream_pack.py) 与音乐厅母带 EQ，重渲全部 **11 首** 48kHz 立体声流式 OST 与 3 组 Boss 二阶段相位锁定副轨（总包 `5.33 MB`，RMS `0.107–0.139`，零削波，主包 `+0 KB`）。
- **全量验证证据**（Godot 4.7.2，独立 `XDG_DATA_HOME`，基线 `8040eab` dirty）：
  - **全部 11 套无头套件 8,353 项 0 失败**：`top_tier_polish_test` **45/0**（含 SF2+Erhu 引擎与 7 章零混合说话人断言）、`ch0_ch1_vertical_slice_test` **116/0**、`fast_smoke_test` **111/0**（6.58s）、`chapter1_wentian_departure_test` 跨进程 **59/0 + 20/0**、`chapter1_chengdu_lu_arena_test` **39/0**、`chapter1_r4_jianghu_climax_test` **50/0**、`phase4_full_matrix_test` **499/0**、`romance_state_machine_test` **158/0**、`story_graph_audit_test` 四全线 **225/0**、`verify_all_quests_and_ui_audit` **5291/0**（0 警告、0 缺字、0 UI 越界/重叠/裁切、`orphans=0->0`）、`chapter1_full_e2e_test` **1771/0**。
  - 双档 Web 导出通过：紧凑包 `index.pck = 30.92 / 36.00 MB`（gzip `28.84 MB`）、`hangzhou.pck = 65.71 / 68.50 MB`、启动 gzip `39.06 MB`、itch 净包 `178.97 MB`；HD-LAN 4K 包 `index.pck = 72.30 MB`（gzip `70.09 MB`）已同步至 `0.0.0.0:18825`，实测 `HTTP 200` + `gzip` + `audio_stream v2 (sf2_musescore_general_mit+aliexpress_erhu_cc0)` + `909` 条语音。Chrome 158 WebGL2/Audio 启动 `ready=true`、`webgl2=true`、`errors=[]`、5/5 Ogg 解码通过。
  - **验证边界（未验证项）**：Mac mini 硬件加速实机帧率、真实扬声器/耳机下的真实民乐 OST 与第 4/5/6/8 章新单人语音听感、实体手柄手感及完整盲玩节奏待玩家确认。

## 2026-12-29 · 天籁清音·孤雪剧场与水墨奥义（行业顶尖向三大支柱全量打磨）

基于 `origin/main`（`8040eab`，工作树未提交），完成三大行业顶尖向品质支柱的实装与全栈验证，同时严守 `EngineSession` 存档指纹不变与 `index.pck <= 36.00 MB` 零膨胀预算：

- **支柱 #1 · 流式 48kHz 母带国风原声（含相位锁定 Boss 二阶段动态音轨）+ 3× 轮循分层战阵 Foley**：
  - 新增 [build_audio_stream_pack.py](../tools/build_audio_stream_pack.py)，生成 `.local/audio_stream/`（外部流式 `5.05 MB` Ogg Vorbis 48kHz，主包零膨胀）：含 **11 首** 立体声母带曲目与垂向强度副轨（`shushan_leitmotif_calm`、`shushan_spring_breeze`、`shushan_autumn_frost`、`two_cups_elegy`、`cities_jinjiang_westlake`、`sword_skirmish_base/intense`、`boss_storm_base/p2`、`north_pass_anthem/p2`，映射 `WuxiaMusicDirector.SUITES` 全 20 套场景曲库）与 **54 条** 分层战阵 Foley（18 组核心打击/格挡/蓄势/破甲/合璧信号 × 3 轮循变体 `_v0/_v1/_v2.ogg`，融合仓库实录声源与物理金属/低频共鸣）。
  - 新增 [wuxia_audio_stream_loader.gd](../scripts/chapter1/wuxia_audio_stream_loader.gd)（桌面端按 `res://.local/audio_stream` → `<exe>/audio_stream` → `user://audio_stream` 加载；Web 端经 `HTTPRequest` 拉取，支持 `?audio_cdn=` / `window.SHU_AUDIO_CDN_URL` 与同源回退；无头环境零孤儿节点）；更新 [wuxia_music_director.gd](../scripts/chapter1/wuxia_music_director.gd)（流式 Ogg 播放 + `_layer_player` 相位锁定 `set_intensity_layer(0.0..1.0)` 垂向淡入淡出 + 原程序化合成器无缝回退 + 手柄按键解锁）、[wuxia_combat_audio.gd](../scripts/chapter1/wuxia_combat_audio.gd)（3× 轮循分层 Foley + 合成回退 + `has_layered_foley()`）、[chapter1_mode_view.gd](../scripts/chapter1/chapter1_mode_view.gd)（第 0/3/4/5/6/7/8 章与《两盏茶》剧场按情境切曲）及 [build_chapter1_web.py](../tools/build_chapter1_web.py)（构建后自动同步 `web/audio_stream/`，并在 `sw.js` 排除 `/audio_stream/` 避免挤占 CacheStorage）。
- **支柱 #2 · 三大高潮章舞台剧改写 + 标点呼吸停顿与语音立绘微动 + VoxCPM2 增量全单人配音**：
  - 将 [ch07_tianheng_summit.json](../trunk/chapters/ch07_tianheng_summit.json)（5 拍 970 字混合摘要扩展为 15+9 = **24 拍**纯单人对峙演剧）、[ch00_teahouse_rain.json](../trunk/chapters/ch00_teahouse_rain.json)（4 幕拆为干脆单人节拍，严格保留保密约束、4 条早结局与 `origin_variants`）与 [ch03_wentian_departure.json](../trunk/chapters/ch03_wentian_departure.json)（3 幕改写为纯单人辞行戏，每幕 ≤ 6 拍，保留 `departure_memory`、`silver: 120` 与 4 出身变体）全部消除 `"A · B"` 混合说话人摘要块。
  - 更新 [chapter1_story_theatre_overlay.gd](../scripts/chapter1/chapter1_story_theatre_overlay.gd)：新增标点呼吸停顿表 `PUNCT_PAUSE_TABLE` / `punctuation_pause_for_char()`、逐拍 `pause_sec` 静默留白、随语音音量起伏的半身像呼吸微动（`_dlg_avatar_frame`）与手柄 `A`/`B` 推进/跳过支持。
  - 重建全部 11 套圆体字库并执行 `godot --headless --path . --import --quit`（`ShuChapter1Serif.otf` 2,850 字形；全仓 454 文件 / 2,701 唯一字符 **`missing=0`**）。经 `agy-heavy-run`（`--threads 5`）运行 `tools/build_voice_slice.py --tier all` 复用 820 条并增量合成 **67 条**纯单人新对白（`ch0: 25` / `ch3: 18` / `ch7: 24`，女声均通过 `< 255 Hz` 质检），`.local/voices/manifest.json` 达 **887 条 `.ogg` / 858 键 / 11339.9s / 95.30 MB**（主包零膨胀）。
- **支柱 #3 · 1.8s 宣纸水墨奥义展开 + 一等手柄操控/震动 + 黄金首小时封面 + 本地试玩遥测面板**：
  - 更新 [wuxia_battle_hud.gd](../scripts/chapter1/wuxia_battle_hud.gd) 与 [courtyard_human_stage.gd](../scripts/chapter1/courtyard_human_stage.gd)：新增 `XUAN_INK_DOMAIN_SHADER_CODE` + `XuanInkDomainVeil` + `play_xuan_ink_domain_cutin(..., 1.80)`，在剑路绝学 `[F]`（`style_sig` / `ultimate_art`）与侠侣合璧 `[5]`（`combo_super`）触发 1.8s 宣纸晕墨全屏展开、非对称 `0.110s` 顿帧、`0.18s` `0.38×` 慢镜收势、英雄推进镜头 `0.75` 与手柄力回馈震动。
  - 更新 [hd2d_manual_tactics_controller.gd](../scripts/chapter1/hd2d_manual_tactics_controller.gd) 与 [xiake_release_title_screen.gd](../scripts/chapter1/xiake_release_title_screen.gd)：接入完整手柄导航（十字键/左摇杆带死区与连发节流选格、`LB`/`RB` 切换招式、`LT`/`RT` 切换同门、`A`/`B`/`X`/`Y` 确认/撤步/换人/结束回合、`trigger_gamepad_rumble()`）、Boss 觉醒联动 `_set_battle_music_intensity(1.0/0.0)`，并为新档封面新增 `ReleaseFirstHourRibbon` 引导条（保留 `WASD` 与手柄双键提示及既有按键不变式）。
  - 新增 [wuxia_playtest_telemetry.gd](../scripts/chapter1/wuxia_playtest_telemetry.gd)（100% 本地 `user://playtest_telemetry.json`，零联网、不触碰 `EngineSession` 存档结构，统计场次/胜率/手操占比/撤回/均值决策耗时/绝学合击/手柄输入/重开热点），并在 [wuxia_settings_overlay.gd](../scripts/chapter1/wuxia_settings_overlay.gd) 新增第 8 栏 `TelemetryReportCard`（一键复制 JSON / 清空统计 / 手柄 `B` 关闭）。
- **验证与证据**（Godot 4.7.2，独立 `XDG_DATA_HOME`，基线 `8040eab` dirty）：
  - 新增 [top_tier_polish_test.gd](../tests/top_tier_polish_test.gd) **43/0**；全量回归 10 套套件全绿：`fast_smoke_test` **111/0**、`chapter1_wentian_departure_test` 跨进程 `write+read` **0 失败**、`chapter1_chengdu_lu_arena_test` **39/0**、`chapter1_r4_jianghu_climax_test` **50/0**、`phase4_full_matrix_test` **499/0**、`romance_state_machine_test` **158/0**、`story_graph_audit_test` 四全线 **225/0**、`verify_all_quests_and_ui_audit` **5003/0**（0 警告、0 缺字、0 UI 越界/重叠/裁切、`orphans=0->0`）、`chapter1_full_e2e_test` **1771/0**（0 脚本报错、0 泄漏）。
  - 双档 Web 导出通过：紧凑包（`.local/build/chapter1-web/web`）`index.pck = 30.91 / 36.00 MB`（gzip `28.84 MB`）、`hangzhou.pck = 65.71 / 68.50 MB`、`chengdu.pck = 55.43 MB`、`sword_arts.pck = 15.77 MB`、启动 gzip `39.06 MB`、itch 净包 `178.96 MB`；HD-LAN 4K 包（`.local/build/chapter1-web-hd/web`）`index.pck = 72.29 MB`（gzip `70.09 MB`）已挂载 `0.0.0.0:18825` 并实测 `HTTP 200` + `gzip` + `/audio_stream/` & `/voices/` 响应正常。
  - Chrome 158 WebGL2 + Audio 启动核验 `ready: true`、`webgl2: true`、`errors: []`、5/5 Ogg Vorbis 48kHz 解码通过；原生 OpenGL + Chrome 四张验收截图已落盘 `.local/qa/top_tier_polish_20261229/`（封面引导条、第 7 章纯单人对峙剧场、宣纸水墨奥义展开、设置页遥测导出卡）并经肉眼检查零重叠零裁切。
  - **验证边界（未验证项）**：Mac mini 硬件加速与实机帧率、真实扬声器/耳机下 48kHz OST 与 67 条新语音听感、实体手柄物理按键/震动手感，以及人类玩家完整盲玩节奏仍待玩家实玩确认。

## 2026-12-28 · 侠道三星·阵眼流派与因果入阵（第五轮战术深度与零瑕疵收官）

- **UI 层级与战斗底栏零瑕疵**：修正 `Chapter2JianghuOverlay`（`1350`）遮挡子面板问题，统一设置 `z_as_relative = false` 并分层排序（`SwordTowerOverlay` / `ShushanPuzzleOverlay` / `ShushanDailyTrialOverlay` `1355` < `Chapter1BuildOverlay` `1365` < `Settings` / `Save` / `Codex` `1370` < `StoryTheatreOverlay` `1390`）。修复 `WuxiaBattleHud` `_build()` 与 `_apply_responsive_layout()` 中 `HudActionBox` 宽度（桌面 `-348` / 平板 `-320`，`服药` / `调息` `SIZE_SHRINK_END`），彻底消除 `转向[Q]` / `换兵[E]` 右缘裁切。
- **三大剑路机制质变**：`松风正剑`（合璧或护翼赠助阵同门 `护体` 2 回合且下招耗气 `-10`）、`听雨快剑`（避开敌方朱砂锁格令其落空时触发 `听雨残影` 回刺 `3` 伤并附 `湿缓`）、`苍崖重剑`（震退撞壁/撞碑/撞人/逼水返还 `+15` 真气并激起邻格 `2` 伤 `震岳余波` + `破绽`）。
- **敌阵三大协同 AI 与阵眼地面纹章**：在常规手操战局（`_is_standard_tactical_battle()`，保持残局/序章/问天剑坛首领脚本 100% 确定性）实装 `铁卫护主-2`、`牵丝入锁!`、`阵眼鼓舞 & 阵眼崩裂`；并在 [wuxia_tactical_hex_grid.gd](../scripts/chapter1/wuxia_tactical_hex_grid.gd) 绘制淡金双环菱纹 `阵眼` 地面光环（击破后即时消散），头顶状态同步标注 `阵眼`。
- **三星侠道绝技评定与赏银持久化**：新增 `evaluate_battle_challenges()`（`破阵克敌` / `巧破杀招` / `破背合璧`）与 `ShushanAchievementsDirector.claim_battle_star_reward()`（首成三星 `+28 文`、二星 `+12 文`、常规复战三星 `+6 文`，持久化 `battle_stars` 与 `three_star_battles`，保持既有 25 项 `ACHIEVEMENTS` 不变式），在战中 `★侠道` 徽标与结算卷轴 `SettlementChallengesRow` 实时展示。
- **江湖因果入阵、打击感与 10 条专属战中语音**：实装蜀山《两盏旧茶》、锦官城「锦里茶肆泼茶助阵」（前排 `湿缓` + `破绽` + 本合震退 `+1`）、临安城「西湖画舫琴音破雾」（破锁回气）、药谷「百草香囊」（危机半血回血清暗伤）；强化撞壁/借刀非对称顿帧、`shield_break` 音效与镜头冲拳；使用本地 `VoxCPM2` 增量补录 10 条专属 Ogg Vorbis 战中接话/因果短语音（`bark_jiang_crash`、`bark_jiang_borrow`、`bark_jiang_banner_break`、`bark_tinglan_duet`、`bark_tinglan_guard`、`bark_hongying_duet`、`bark_chuxi_duet`、`bark_xiaotang_duet`、`bark_yunzhou_duet`、`bark_causality_jinli_tea`），`manifest.json` 扩展至 **848** 条流式语音（包体零膨胀）。

## 2026-12-27 · 听雨断闸·此世剑印（第四轮超高/高 ROI 全量打磨）

- **ROI #1 · 第五章杭州《十招听雨·孤山叠单》体验对齐**：
  - 十章杭州护试后拆分为两段式城内节奏：第一段（`story_ch5_m5_gushan` → `story_ch5_l4_shushan_letter`）结束后 `next_action=""` 返回西湖长卷整备；第二段（`story_ch5_m5_fire_and_c4` → `story_ch5_q_yunzhou_map` → 新增 `story_ch5_xie_pavilion_prep` 登台前策，含杭州风物/西湖剑心 `city_hz` 动态加成及林楚汐助战邀约）衔接听剑楼十招约战；补齐 `journey_mode` 第五章逐幕幂等防刷。
  - 新增 `pending_hangzhou_pre_duel_scene`、`active_hangzhou_boon_from_flags`、十章入杭默认同行切顾云舟（保留手动改选），以及七章 `story_ch2_hangzhou_pre` → `story_ch5_xie_pavilion_prep` 与战后 `story_ch2_hangzhou_post` 触发对齐。
  - `ch2_hangzhou_pavilion` 升级为 `WentianBossRules`（`sanctum_kind="hangzhou_pavilion"`、`beat_limit=10` 实装十回合制、开放 `[2,1]` 处「栏边碧荷诱饵伞」`decoy_umbrella` 破罡断招回血 +3/回气 +15、二阶段两格扇剑合流 + `xihu_flute_scholar` 副锁格），战后按真实关键拍（`ev_hangzhou_pavilion_witness`）回应 `第{beat}拍`，选项一支持一键装配《墨竹点穴扇》（`fan_ink`）。
- **ROI #2 · 终章《江湖判词》「此世剑印」零幻觉实录**：
  - [shu_verdict_generator.gd](../scripts/chapter1/shu_verdict_generator.gd) 新增 `_build_sword_imprints()`，仅依据 `chronicle_ledger` 真实战局印记（松院/问天/万里桥/听剑楼/苍玄/天衡/雁门）归纳成名剑风（「借物破局·机巧入剑」「并肩护人·同袍共担」「让锋避格·慢半步制敌」「迎锋截势·快剑断浪」；无记录时保持「青锋留白」不臆造），写入判词诗并在 [xiake_ending_gallery.gd](../scripts/chapter1/xiake_ending_gallery.gd) 新增「十二 · 此世剑印（实战成名剑风）」（终章顺延为十三）与 3:4 海报同步呈现。
- **ROI #3 · `index.pck` 36 MB 预算瘦身与分包去重**：
  - [build_chapter1_web.py](../tools/build_chapter1_web.py) 将 5 套冗余/旧实验字库、54 张非开局且非静态 `preload` 半身像、6 张后期/可选战场底图（`cangxuan_ruins` / `tianheng_summit` / `north_pass_snow` / `autumn_arena` / `qingcheng_gate` / `century_music_square`）迁入分包，并在紧凑档对 `hd2d_poses_allies/bosses/rivals` 对齐 `1× size_limit=1792`（`--hd-lan` 保留全分辨率 2×）；同步修复 `cd`/`hz` 闭包未排除 `sword_arts` 资产引发的跨包重复。
  - 实测紧凑包：`index.pck` **`35.66 MB` → `30.82 / 36.00 MB`（-4.84 MB，余量 5.18 MB）**；`hangzhou.pck` **`65.70 / 68.50 MB`**；`chengdu.pck` **`55.42 MB`**；`sword_arts.pck` **`15.77 MB`**；启动三件套 gzip **`43.86 MB` → `38.98 MB`**；itch 净包 **`178.85 MB`**。同步补齐 [wuxia_battle_hud.gd](../scripts/chapter1/wuxia_battle_hud.gd)、[xiake_character_actor.gd](../scripts/chapter1/xiake_character_actor.gd) 与 [xiake_cast_dossier_overlay.gd](../scripts/chapter1/xiake_cast_dossier_overlay.gd) 分包加载前空缓存防护与回退，以及论剑塔/每日试剑 `ensure_stage_plate_loaded` 校验。
- **ROI #4 & #5 · 第六/七/八章终战首领机制与雁门水门逆木楔**：
  - 启用 `ch2_ancient_altar`（`cangxuan_altar`）、`ch2_tianheng_summit`（`tianheng_summit` 双首领副锁 + 双柱齐破）与 `ch3_north_pass_finale`（`north_pass` 三路线机关：正线双「水门逆木楔」→ `三楔尽退·寒潮灌阵`、孤锋线单「千斤断闸栓」、奇袭线双「火油木楔」→ `双桩连爆·火吞连营`，100% 保留 `phase4` 既有单位/拒马不变式），在 [wuxia_scenic_battle_stage.gd](../scripts/chapter1/wuxia_scenic_battle_stage.gd) 渲染 3D 碧荷伞、木楔与火油桩；战后分别记录 `ev_cangxuan_altar_witness`、`ev_tianheng_summit_witness`、`ev_north_pass_witness` 并写入第六/七/八章战后对白（修复 `story_ch2_altar_post` `elif` 遮蔽 L5 动态质问的顺序问题）。
- **ROI #6 · 字库重建与 VoxCPM2 增量流式配音**：
  - 重建全部 11 套圆体字库并执行 `godot --headless --path . --import` 刷新 `.fontdata` 缓存（`ShuChapter1Serif.otf` 2855 字形，全仓 451 文件 / 2706 字符 `missing=0`）。
  - 导出 694 条语料并经 `agy-heavy-run` 串行增量合成（新增 8 条），最终 `.local/voices/manifest.json` 覆盖 **838 条 `.ogg` 语音 / 819 个文本索引键 / 11137.0s / 93.57 MB**（包体零膨胀，SHA-256 与 HD-LAN `web/voices/manifest.json` 一致）。注：重跑 dry-run 余 3 条 `story_ch2` 占位/模板待核对条目。
- **验证与证据**（Godot 4.7.2，独立 `XDG_DATA_HOME`，日志与浏览器证据见 `/home/x1-lite/game-qa/runs/shu/jianghu-r4-20261227/`）：
  - 新增 [chapter1_r4_jianghu_climax_test.gd](../tests/chapter1_r4_jianghu_climax_test.gd) **50/0**；回归全绿：`fast_smoke_test` **91/0**（断言 15→21 分包底图）、`chapter1_chengdu_lu_arena_test` **39/0**、`chapter1_wentian_departure_test` 跨进程 **79/0 × 2**、`phase4_full_matrix_test` **499/0**（断言更新为杭州一段式停驻）、`romance_state_machine_test` **158/0**、`story_graph_audit_test` 4 路线 **225/0**、`verify_all_quests_and_ui_audit` **4583/0**（0 警告、0 缺字、0 UI 碰撞、0 孤儿节点）、`chapter1_full_e2e_test` **1771/0**（0 `INCENSE_OUTLINE` 孤立字符串）。
  - 验证边界：无头浏览器实测覆盖紧凑包三视口与高清预览包桌面端启动/资源校验；Mac mini 硬件加速、真机触控、音频实听与中后期全程手操仍待玩家确认。

## 2026-12-27 · 三刀断锁·锦官夜账（第三轮打磨与试玩交付）

- 接续前两轮未提交工作树，将第四章护船后的长串演剧拆为两段式城内节奏：第一段（万里桥暗铁账 → 醉仙居九灯 → 封埠放船决断）后回成都长卷逛坊整备，第二段接唐小棠夜市巡诊与新增 `story_ch4_lu_arena_prep` 登台方略（按条件开放成都风物/武侯八阵 `city_cd` 加成及十章放船线祝红缨助战），并补齐 `journey_mode` 逐幕幂等防刷。
- 十章入蜀自动将默认同行从留山的沈听岚切为同舟唐小棠（保留手动改选）；保持第二轮 `chengdu_visited` 首次返城 +40 钱文时机，改为通过 `journey_chengdu_arrived` 解锁小棠与红缨。同时在 `games/shu_chapter1/game.json` 保留第二轮指纹 `e85f54c6b7e8d36127547147ac06b309315141e64533fda6b14f40fbf8dc252e` 并补齐此前缺失的 `companion_ally_xiaozhige`、`companion_ally_moxiaosheng` 初始旗标，消除切同伴后的读档校验失败。
- 陆沉舟首领战（`ch2_chengdu_arena`）在 `Chapter2Director.make_ch2_board` 内挂载 `WentianBossRules` 与 `[2, 1]` 处的 `观台玄铁暗锁`（不动原始 `chapter2_encounters.json`，隔离论剑塔）。一阶段保护半血转阶段下限，二阶段觉醒两格重劈 `第三刀·断浪裂台斩`（不解问天归真剑）并配合神射手副锁格；贴近暗锁可破罡断刀、回血 +3、回气 +15。`WuxiaScenicBattleStage` 绘制 3D 绞盘铁缆与光环。
- 战斗操控与反馈：`Esc` 先取消非默认选招/待确认格，常态下需 3 秒内连按两次才暂离；托管 `[B]` 优先贴近未触发机关并给出接手提示；结算与战后对白引用实际关键拍号（`第{beat}拍`），补充「叶知闲 · 蜀山回音」家书与一键将《断水斩浪刀》装入四格剑匣（满格自动替下末槽）。剑法三流派卡片新增战术定位说明，并提示新获跨派武学入匣。
- 技术与触控收尾：`INCENSE_OUTLINE` 移入 `incense_silhouette()` 消除长测退出字符串回收诊断；Web 导出脚本为主/分包工程补 `import/use_multiple_threads=false`，紧凑与 HD-LAN 两次导出均零 `-11` 重试；微调紧凑模式 `century_park_bg.webp` / `song_dynasty_grand_map.webp` 参数；窄屏/竖屏招式钮放大至 `62/64px`、结算按钮最小高度增至 `44px`。
- 验证（Godot 4.7.2，独立 `XDG_DATA_HOME`）：新增 [chapter1_chengdu_lu_arena_test.gd](../tests/chapter1_chengdu_lu_arena_test.gd) 39/0；连同前两轮与全量回归共 15 套测试全绿（`chapter1_full_e2e_test` 1771/0、`verify_all_quests_and_ui_audit` 4529/0、`story_graph_audit_test` 217/0、`phase4_full_matrix_test` 496/0、`romance_state_machine_test` 158/0、`chapter1_wentian_departure_test` 59/0 + 20/0 等），`INCENSE_OUTLINE` 孤立字符串 0 条。
- 紧凑包（`.local/build/shu-chengdu-r3-20261227/web`）`index.pck = 35.66 / 36.00 MB`、启动 gzip `43.80 MB`、`hangzhou.pck = 65.65 / 68.50 MB`；HD-LAN 包（`.local/build/chapter1-web-hd/web`）同步刷新供 `0.0.0.0:18825` 试玩。Chrome 无头三视口及带种启动均 `ready=true`、零报错零警告。证据见本机 `~/game-qa/runs/shu/chengdu-r3-20261227/验收.md`。
- 验证边界：无头浏览器实测覆盖标题三视口与进入拜师演剧，未在 Chrome 内手工打完成都新流程实时 WebGL 对局；Mac mini 硬件加速、音频听感、真机触控及杭州后段全程实玩待玩家确认。

## 2026-12-27 · 问天剑坛与万里桥（第二轮本机试玩）

- 登坛时，同门接上松院那一拍。玄霄锁住实际站位，初式原伤 12，二式 15。走开会让剑落空，换人踏入仍会中剑；与同门并肩可减 4。可用挑月破势、截风断脉等破招。两枚青色剑石各可触发一次，破罡、为存活同门各补最多 3 点气血，触发后转金。首轮即使高伤也要等第二次预告后才能击败玄霄。
- 结算按已保留的战报选最近一次有效应对，未应对则记录实际中剑或剑石。点击可定位到具体拍和动作。正式行旅首胜记入现有行记，叶知闲在原对白末尾说一句临别嘱托。文字原稿见[第三章](../trunk/chapters/ch03_wentian_departure.json)和[第四章](../trunk/chapters/ch04_chengdu_journey.json)，已有语音顺序不变。
- 七章、十章保留各自的出山选项与奖励。十章顺接镇口茶棚、刻刀与万里桥。桥头说明护船对象，打开地图、手札或菜单时停用底层行动。卷内标明城内位置和下一步。刷新可回成都，主动回山后留在山上。新增位置标记缺失时不自动搬动已完成成都差事的旧档；旧十章若无抵达或后续记录，可能补看一次成都开场。
- 新增[问天规则](../tests/chapter1_wentian_tactics_test.gd)、[实战回看](../tests/chapter1_wentian_review_test.gd)、[出山与跨进程读档](../tests/chapter1_wentian_departure_test.gd)、[万里桥界面](../tests/chapter1_chengdu_bridge_hud_test.gd)专项。用独立 XDG_DATA_HOME 测试，跨进程套件的 `-- write` 和 `-- read` 共享同一个临时目录。
- 最终包重跑首章完整综合 1771 项、十章剧情图 209 项、14 组专项 1915 项，各自零失败。专项与综合有重叠，剧情图的四条路线有部分战斗指定胜负。两项长测退出各留一条 INCENSE_OUTLINE 字符串诊断，无 ObjectDB 或资源占用报错。成都分包导出首次返回 -11，自动重试成功，四包内 3844 项通过校验。
- Chrome 两个隔离新档各打到成都志 1/5。七章让剑落空后交托管，问天 4 回合 14 拍。十章并肩、借石后接回手操，挑月破势 4 回合 10 拍，临别师评点出第 10 拍。两线刷新可续护船，均 2 回合 8 拍获胜。SH-01 至 SH-05 仍通过。
- 通用检查工具的临时服务器对音频工作线程返回 403，直接访问本机交付地址的三种视口均返回 200。静音软件 WebGL 下两线护船后回城各见 6 条缓冲区警告，未阻碍继续。硬件、真机、音频听感和后期浏览器流程仍待验。完整证据见本机 `~/game-qa/runs/shu/wentian-final-20261227/验收.md`。

## 2026-12-27 · 慢半步·松院问剑（本机试玩）

- 标题与新手指南区分十章完整江湖、七章速通。行旅存档簿由卷内快照推导路线、章节、地点、钱文和下一步，保留原有装配、时间和存档码。旧卷信息不足时不臆测进度。
- 七章、十章拜师后都可点听雨廊的叶知闲。调息用 1 时辰、精力 8、理解 +1，仅下一次练剑多得 6 修为。自行练剑或直接进松院也能推进。后山结算列出招式、熟练度和入匣情况。
- 松院首次正式试锋在换人后保留施招者的真气明细。复盘可选一拍「带回问剑」，直接收场也会从有效记录中选一拍。撤回、免费演练和失败不写师评。重试可先换装。读回战场快照时按当拍气血恢复站姿与可见性。
- 首胜结算把一条事实记入现有行记。叶知闲按该拍给出文字点评，缺少记录时用中性台词。点评本身不追加奖励。七章回到听岚原有选择，十章保留铁楔、封坊和「慢半寸」。剧情原稿见 [第二章](../trunk/chapters/ch02_shushan_trial.json)。
- 专项覆盖 [师徒与双线存读档](../tests/chapter1_mentor_journey_test.gd)、[养成入口](../tests/chapter1_mentor_entry_test.gd)、[战斗与复盘](../tests/chapter1_battle_review_test.gd) 和 [标题与存档簿](../tests/chapter1_journey_entry_save_test.gd)。完整回归分别使用 [首章综合测试](../tests/chapter1_full_e2e_test.gd) 和 [剧情图审计](../tests/story_graph_audit_test.gd)，两者都使用独立的临时 XDG_DATA_HOME。
- 最终导出使用 Godot 4.7.2，目录为 `.local/build/shu-wenjian-r2-20261227/`，含语音的本地包为 `shu-slow-step-web.zip`。启动三文件 gzip 43.84 MB。九项专项套件共 1,417 项断言，首章综合 1,771 项，十章四路线剧情审计 209 项，各自零失败。综合与审计均退出 0，未再报告对象或资源未释放，详细模式各有 1 条 `INCENSE_OUTLINE` 字符串未回收诊断。
- Chrome 隔离试玩。七章练松风与直接试锋分别以 3 回合 11 拍、4 回合 14 拍获胜，读回两卷并核对师评前后续接。十章从溪畔夜雨入山，自练挑月剑，试锋后经铁楔、封坊、听岚到问天，卷二恢复后打过剑坛，进入第四章成都万里桥。浏览器复测为软件 WebGL、静音、模拟触控。竖屏显示偏小。图文证据在 `/home/x1-lite/game-qa/runs/shu/wenjian-r2-20261227/report.html`。未提交、未发布。
- 待玩家试听与实玩确认。一倍速下能否看懂并肩回气和离开锁定格的取舍，师父说到的是否是自己想问的那一剑，是否愿意换一种走法再试一次。

## 2026-12-27 · 松院战斗与逐拍复盘

- 手操和托管每次演出前记录战场快照，战报与复盘共用拍号。双方完成一轮行动计一个回合，结算区分回合和拍数。撤步和重拍一并撤销对应的复盘记录。
- 初战引导按金色格说明移动，托管与战后隐藏。招式按钮、说明和真气判定共用实际消耗，注明减免来源。战斗栏向内扩展，收场对白换行，长局可用上一拍、下一拍逐步核对。
- 专项回归见 [chapter1_battle_review_test.gd](../tests/chapter1_battle_review_test.gd)。在 Linux 使用独立的临时存档运行。Web 复测按 960×600、1152×720、1280×720 确认转向和收场按钮完整，核对首拍松木栅 6→0、倒序切拍、收场末击与战后对白。

```sh
XDG_DATA_HOME="$(mktemp -d)" godot --headless --path . --script tests/chapter1_battle_review_test.gd
```

## 2026-12-02 · 蜀山三日首章（M1 + M2 + M3 阶段交付）

整合完成《蜀》第一章「蜀山三日」（`v0.5.0-chapter1`），将单一正式入口切换到 [scenes/chapter1.tscn](../scenes/chapter1.tscn)，并构建独立轻量化 Web 导出包。

- **M1 · 架构收敛与松院真人短交锋**：
  - 将 263 层 `.tscn` 继承链收敛为单层 15 行 `scenes/chapter1.tscn`（`scripts/chapter1/chapter1_mode_view.gd`），并将 6 层 `base_manifest` 内容包拍平为自包含主章包 `games/shu_chapter1/`（`tools/build_chapter1_pack.py`，保留 `stream_study` 独立隔离）。
  - `project.godot` 主入口切换至 `res://scenes/chapter1.tscn`（旧 `scenes/main.tscn` 完整保留）。
  - 新增 **松院真人短交锋**（`scripts/chapter1/courtyard_human_stage.gd`、`games/shu_chapter1/courtyard_human_encounter.json`）：江砚秋与沈听岚 2v2 在松院石坪迎战持棍「青崖棍客」与持刀「松门刀客」，支持封面免费试锋及正篇解锁后正式 1 时辰结算与存读档。
  - 新增 `tools/build_chapter1_web.py`，仅打包第一章资源闭包并对暂存 PNG 启用高画质 lossy WebP 导入与 gzip 预压缩；在新增《两盏茶》全套过去场景画、山门庭院、听雨廊雨声/橘猫及三位新人物立绘后，Web 启动三文件传输量仍从 64.72 MB 降至 **46.98 MB**（578 个构建输入）。
- **M2 · 既有精品氛围合流与完整《两盏茶》支线迁移**：
  - 新增持久化氛围控制器 `scripts/chapter1/chapter1_atmosphere.gd`：在不改 `EngineSession` 修订/时辰/数值的前提下，将六时辰天气、雨声与檐滴环境音、桌案橘猫/飞鸟与香炉细烟接入听雨廊，将山门庭院实时画景与檐下橘猫接入正式场景 `mountain_gate`，并为后山叠加时辰/天气氛围层次。顶栏提供「天色」「雨声」快捷开关。
  - 扩展 `addons/cultivation_mode/quest_runtime.gd`（向后兼容旧 `shu_entry`），完整迁入 **《两盏茶》A–I 及静默双杯添茶结局**（保留 `assets/data/tea.json` 与 `assets/data/tea-full-source.json` 原稿文字、`scripts/tea_memory_scene.gd` 过去场景演出、程序绘制茶面与 2000ms/1500ms 停顿，支持支线内任意安全点存读档）。
- **M3 · 群像登场、第二件城镇小案与三日首章小结**：
  - 为 **余观涛**（师叔）、**唐小棠**（采药同门）、**顾云舟**（读书同门）制作原创透明站姿立绘（`assets/art/chapter1_cast/`，`tools/render_chapter1_cast.py`，已登记 `source.json`）。
  - 落地山门庭院「闲逛山门」机会成本：第 1 日闲逛无固定数值收益；第 2 日起闲逛或主动见礼触发 **余观涛师叔「山门问心」** 事件并开放松院真人交锋；唐小棠「山草辨潮」与顾云舟「对册辨微」提供非剑术成长与城镇破局能力。
  - 新增山下集镇第 2–3 日限时多解法小案 **「渡口旧单」**（何守川开案、周小满/柳知衡/罗松年免费取证、第 3 日午时封单窗口，支持药理辨潮 / 核册对笔 / 居中调停 / 错过窗口四种结局，并在街景铭牌与江湖志实时呈现）。
  - 新增非评分式 **《蜀山三日 · 首章小结》** 覆盖层（`scripts/chapter1/chapter1_summary_overlay.gd`），第 3 日酉时后自动呈现或随时由顶栏「三日行记」打开。
- **验证状态**：
  - 全部 48 组既有 `cultivation_engine_*_test.gd` 回归 48/48 通过，新增端到端测试 `tests/chapter1_full_e2e_test.gd` 通过 110/110 项（覆盖场景加载、字库覆盖、氛围无副作用、完整《两盏茶》A–I 与中途存读、Day 1/2 山门与余观涛、唐小棠/顾云舟、松院真人交锋、渡口旧单四路线与三日小结对比）。
  - Godot 4.7.2 Compatibility 隔离导入与 Web 导出通过。Windows 实机、设备听感、实体触控与玩家完整试玩待验证。

## 2026-12-02 · 桥上看棍

石桥拦桥客抬棍时先稳住后脚，挥棍时前脚抬起再着地。棍尖根据本次实战的起手格和受击格，落在药篓靠近来势的一侧。棍手、听岚护篓和耐久变化在同一接触事件发生，实战和近看重放共用动作。侧路刀客仍负责攻击弟子。[X1 本机试玩](http://127.0.0.1:18820/bridge-staff/) · [桥头架剑对照](http://127.0.0.1:18820/bridge-guard-footwork/)

- 免费演练选「你守药篓」，将砚秋移到桥面左上角可落位格 `(0, 0)`，听岚留在 `(3, 4)`。一倍速第二拍药篓由 12 降到 6。收场从耐久记录进入该拍，可近看并重放棍击。
- 正篇补运沿用护篓合练存档。照面选「你先迎敌」，将听岚放在 `(1, 2)`，一倍速查看第二拍。听岚挡 3，药篓由 8 降到 5。收场点该拍药篓耐久，选「近看」重放。
- X1 原生 960×600 免费演练通过 29 项，实际落位、前脚抬起、落棍、近看重放与返回封面均通过。1152×720 正篇通过 46 项，涵盖现场前脚抬起及着地、棍尖与真实目标、重放落点重合、一次一时辰结算、存读档及重开后的师父选择。
- Chrome 960×600 实点照面和免费演练、复盘与返回封面，正篇存档未写入。Chrome 1152×720 从补运存档实际换位、开打、重放并保存，核对重放恢复原接触前画面、一时辰与药篓 5 点耐久。浏览器和 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径和石桥共 6950 种结算与基线逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 1014 个构建输入和七份本机 Web 响应。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Windows 实机、设备听感、实体触控及玩家试玩待验证。日志和截图保存在 `.local/qa/shu-bridge-staff/`。[素材清单](../art/manifest.jsonl)
- 下一场样板拟用松院的院落、照面和六角布阵，安排一次真人短交锋。重点比较人物在院落里的比例，以及常速下能否看清接敌、攻击目标和接招者。待玩家试玩。

## 2026-12-02 · 桥头架剑

石桥实战复用松院听岚的交替落脚，以实际走格决定步幅。交手事件含听岚护篓时，按来招方向先迈前脚，再收后脚站稳，同时压低身体、架剑。角色保持原六角格，接触时更新真实挡伤和药篓耐久。逐拍静态复盘和近看重放沿用同一事件与站姿。[X1 本机试玩](http://127.0.0.1:18820/bridge-guard-footwork/) · [上版石桥对照](http://127.0.0.1:18820/bridge-arrival-preview/)

- 验收时从封面进「石桥演练 · 免费」，照面选「你守药篓」，用一倍速看听岚沿桥走格。正篇已合练护篓后，补运设听岚在 `(1, 2)` 并选迎敌，可核对来棍时听岚实际挡下 3 点，药篓从 8 降至 5。收场后近看同一击。
- X1 原生 960×600 免费演练通过 12 项。14 帧实际回护采样中，支撑脚的最大漂移低于百万分之一场景单位。实际结算与原阵模拟一致，重摆及退出保留正篇。松院一倍速走格、被撞和重点重放另通过 35 项。
- X1 原生 1152×720 正式补运通过 49 项。第二拍拦桥客抬棍时，听岚双脚已分开着地、药篓仍为 8；接触时挡 3，药篓余 5。原六角格、静态复盘、慢放接触、正式一时辰结算、存读档和重开后的同场景师父选择均通过。
- Chrome 960×600 实点免费石桥的照面悬停、键盘换令、自动交手、复盘和返回封面，未写正篇存档。Chrome 1152×720 从实际补运存档实点换位与交手，核对架剑接触重放及复原，存档记下 5 点药篓耐久与一时辰。浏览器和 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径和石桥共 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 1012 个构建输入及七份 Web 响应。原创动作源码来源与 SHA256 已登记。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Windows 实机、设备听感、实体触控及玩家试玩待验证。截图与日志在 `.local/qa/shu-bridge-guard-footwork/`。[素材清单](../art/manifest.jsonl)

## 2026-12-02 · 听岚落脚

松院免费与正篇用听岚原有三维模型，按实际落格的距离让两只靴子交替着地。移动和重放以同一拍、同一落格决定先迈哪只脚。实战遭木轮撞中且仍在阵、无击退时，脚留在实战格，上身下沉，剑臂和另一只手随来势收回。接触短停、气血更新和冲阵提示沿用实际命中事件。收势回到站姿，重放结束恢复该拍动作前的姿势与气血。[X1 本机试玩](http://127.0.0.1:18820/courtyard-footwork/) · [上一版](http://127.0.0.1:18820/courtyard-mentor-archive/)

- 验收时从封面进「木人演阵 · 免费」，分工后选「冲阵」。用默认布阵一倍速看第一拍听岚迈向南路、第三拍气血 9→5。收场后选第一拍移步和第三拍冲撞，分别近看重放并核对初始站姿恢复。
- X1 原生 960×600 免费演阵通过 35 项。在默认阵第一拍读取两只靴子的世界坐标，实战和重放各取到多帧有效样本，支撑脚的最大漂移低于百万分之一场景单位，另一只脚确实抬起。核对第三拍听岚在原格屈身、气血 9→5、重放回到 9 点及重试。
- X1 原生正篇 1152×720 通过 68 项，含正式首胜、听雨廊师父点评、存读和重开。原剑坪 960×600 的回澜击退、山石挡退路和松风挡伤另通过 62 项。Chrome 960×600 实点移步和撞击重放，核对两个动作的像素变化及恢复，浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，四处战斗的 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动、Web 和 Windows x86-64 导出通过，含 1010 个构建输入及七份核对后的本机 Web 响应。原创程序动作与来源哈希已登记。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Windows 实机、设备听感、实体触控和玩家试玩待验证。截图及日志在 `.local/qa/shu-courtyard-footwork/`。[素材清单](../art/manifest.jsonl)

## 2026-12-02 · 廊下展阵

养成事件为听雨廊叶知闲的 `formation_debrief`，由正式松院首胜开放。原「阵后问剑」和「改日再谈」免费，开阵选择结算一时辰并加 6 剑术，接应选择结算一时辰并加 3 理解，均不耗精力。选择成功后的师父点评可以免费打开同一场首胜战报，按当时的修习和阵形还原逐拍记录。开阵定位砚秋实出的剑式、破栅或首次相关出剑，接应定位首个已结的冲阵、挡伤或听岚首次相关出手。没有记录可还原的旧档继续出现原师父点评。退出复盘回到同一句与原按钮，继续后收下原回报。[X1 本机试玩](http://127.0.0.1:18820/courtyard-mentor-archive/) · [原主线台词](../trunk/wooden-mentor-review.json)

- 验收时从正篇松院首胜回到听雨廊，点「阵后问剑」，选「复盘接应」，在师父点评上打开第三拍木人冲撞。可切回第二拍锁格，近看并重放，返回时仍在同一句。开阵分支可核对砚秋的出剑或破栅。两项沿用原先择一、收费一次的养成规则。实现复用 `EngineSession` 事件和 `WoodenWinningReview`，台词原稿和存档结构沿用已有版本。
- X1 原生 960×600 接应分支通过 68 项，1152×720 开阵分支通过 67 项。均从实际切磋首胜档再打正式冲阵，原战报摘要一致。接应跳到第三拍听岚 9→5，开阵跳到砚秋击破耐久 6 的松木栅。改日再谈、两项原成长、退出重放后原对白和键盘焦点、反复打开、存读及重开均通过。另有 14 项旧档检查通过，覆盖早期首胜无逐拍记录的对话。
- Chrome 960×600 载入实打首胜后的听雨廊存档，实点原对话、接应战报、重放与返回，确认新存档仅记一时辰和 3 理解，精力保持原值。浏览器和 WebGL 无报错。
- 49 组状态测试通过 3683 项，四处战斗的 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动、Web 和 Windows x86-64 导出通过，1008 个构建输入及七份本机 Web 响应与产物一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Windows 实机、设备听感、实体触控和玩家试玩待验证。截图和日志在 `.local/qa/shu-courtyard-mentor-archive/`。

## 2026-12-02 · 松院廊影

松院三座廊面加入原创的檐下木作，西廊与近处廊段各加一盏纸灯。白日采用偏西的暖侧光与冷一些的环境填光，檐和柱的实际阴影铺到石板。八组原石板网格改用更淡的斑驳和细一些的石纹。申时和酉时沿用原环境色，新增纸灯只在酉时点亮。照面立绘、六角布阵、自动交手和复盘共用同一座松院。[X1 本机试玩](http://127.0.0.1:18820/courtyard-eaves/) · [原松院引冲](http://127.0.0.1:18820/courtyard-departure/)

- 玩家验收点为从封面进「木人演阵 · 免费」，在照面看西廊影，再分工并选「冲阵」。一倍速看第二拍锁格和第三拍撞中，核对照面、布阵、实战和复盘的同一块地面。
- X1 原生白日 960×600 免费演阵通过 31 项。在同一画面关闭真实太阳投影，中央取景区有 25,748 个像素亮度上升至少 16 级。三座廊面、两盏纸灯和八组石板网格均来自新场景，原第三拍撞中听岚并扣 4 点气血，免费演阵保留正篇状态。
- X1 原生 1152×720 从首胜存档实际休息到酉时，保存阵谱并进正式冲阵，通过 44 项。两盏新增纸灯只在酉时产生暖光，照面、布阵、交手和复盘沿用当时光照。正式结算一时辰跨到次日。
- X1 原生 1152×720 正篇再通过 90 项，涵盖逐拍、倍速、近看重放、正式结算、存读档和重开后的同场师父选择。Chrome 960×600 对照新版与上一版的同阵石坪，实点换位、选择分工、开打、复盘和退出，浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径和石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动和 Web、Windows x86-64 导出通过，构建包含 1007 个输入，七份本机 Web 响应与产物一致，三份原创美术源码的 SHA256 已登记。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Windows 实机、设备听感、实体触控和玩家试玩待验证。截图与日志在 `.local/qa/shu-courtyard-eaves/`。[素材清单](../art/manifest.jsonl)

## 2026-12-02 · 松院引冲

在松院原「冲阵预演」中，用金格和金色箭线标出木人的首次锁格。若该次木轮实际冲空，且当初锁定的弟子仍在阵并已离格，用青格标出冲撞前一刻的实际位置，青色虚线连接这两个格。鼠标指向或键盘聚焦仍可查看另一组分工，点击才采用。开打后试算标记收起，实际锁格、接触和复盘接手。[X1 本机试玩](http://127.0.0.1:18820/courtyard-departure/) · [旧版对照](http://127.0.0.1:18820/courtyard-impact/)

- 玩家验收点为先看默认阵第三拍的撞中，再用基础剑式，把砚秋摆到木栅左上 `(2, 1)`、听岚摆到左下 `(2, 3)` 并打开「听岚接应」。回到「冲阵预演」读第三拍锁格和听岚第四拍实际所在格。开打一倍速，从「回看冲阵」核对第四拍冲空。
- X1 原生 960×600 免费演阵通过 80 项。换位后预演的第三拍锁格为 `(3, 2)`，第四拍听岚在 `(2, 3)`。实战模型和逐拍复盘都落在青格，冲空时实战气血保持 4。键盘切换分工预演、复盘重放和再次进入均通过。
- X1 原生 1152×720 正篇通过 69 项，实点另一组分工并核对正式锁格、命中、单次一时辰结算、存读、重开和同场景师父选择。独立枚举 2520 组免费冲阵，其中 51 组首次冲空，27 组符合在阵且离开原格的条件，青格均和实际行动位置一致。
- Chrome 960×600 对照新旧版本，实点同一阵形和接应，核对石坪新增青格与相同的两项分工试算。实点切换分工、换位、开打和锁格配对复盘。冲空重放的局部截图核对了实际变化和复原。免费演阵未写正篇存档，浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径和石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动和 Web、Windows x86-64 导出通过，构建包含 1005 个输入，七份本机 Web 响应与产物一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Windows 实机、设备听感、实体触控和玩家试玩待验证。截图与日志在 `.local/qa/shu-courtyard-departure/`。

## 2026-12-02 · 松院识冲

免费演阵与正篇共用原松院临阵的斜俯视院落、照面与布阵。木人实际抵达锁格时，尘土沿来势贴着石板散开，使用和场景相同的 3D 深度遮挡。撞中的扣血和挡伤放在受击格边，身体附近只留实际接触火星与动作。冲空使用原锁格和独立的地面反馈。收场仍能切换锁格与真实结果的复盘，近看可以重放撞中或冲空。[X1 本机试玩](http://127.0.0.1:18820/courtyard-impact/) · [松院临阵对照](http://127.0.0.1:18820/courtyard-portrayal/)

- 验收时从封面进「木人演阵 · 免费」。先分工，再选「冲阵」，用默认布阵一倍速观察第二拍锁格与第三拍撞中。再用基础剑式，将砚秋移至 `(2, 1)`、听岚移至 `(2, 3)`，在详情中打开接应，观察第四拍冲空并比较两局近看重放。
- X1 原生 960×600 免费演阵通过 62 项。默认阵第三拍听岚气血 9→5，格边显示一块扣血短牌。调整阵形后第四拍听岚保持 4 点气血，扬尘位于空着的锁格。两种近看重放使用同一实战事件，播放完成恢复动作前的画面和气血。两局的逐拍事件与结果和同阵规则模拟一致。
- X1 原生 1152×720 正篇通过 90 项。实际试玩含阵谱、逐拍与倍速、近看重放、一时辰结算、存读档和重开后同场景师父选择。Chrome 960×600 实点照面、布阵、自动交手和实战接触重放。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径和石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动、Web 和 Windows x86-64 导出通过，构建包含 1004 个输入，七份本机 Web 响应与产物一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Windows 实机、设备听感、实体触控和玩家试玩待验证。截图与日志在 `.local/qa/shu-courtyard-impact/`。

## 2026-12-02 · 竹径林荫

竹径的近处、远岸与两侧加入原创三维竹秆、簇叶和蕨丛，路缘增加偏湿的土色与细碎落叶。暖光穿过竹冠，把实际投影带到土径，叶尖轻摆。暂停与复盘固定叶影。照面保留 2D 立绘，布阵色格贴在原地面，自动交手收起常态格线，药篓、绕石和接触仍按本局动作显示，复盘重显常态格线。[X1 本机试玩](http://127.0.0.1:18820/bamboo-canopy/) · [原回报排版版](http://127.0.0.1:18820/receipt-layout/)

- 玩家验收点为封面进竹径，完成照面后选「摆左下位」，点撞阵木人背后的山石。开打后看落脚箭线及绕石轮廓，暂停时可读清双方的位置，再从第一拍复盘近看重放同一个动作。
- X1 原生 960×600 免费守篓通过 59 项。检查新竹冠与蕨叶网格的投影视线、照面和布阵、暂停停叶、实际绕石及复盘。用同一阵形和镜头单独关闭新增竹秆和竹冠的投影，至少 22,379 个场景像素亮度上升 8 级，显示新增光影来自实际投影。
- X1 原生 1152×720 正篇通过 53 项。用实走取得的紧结存档，物件接触影与主光同向，药篓以 4/12 收场。正式结算一时辰、回看紧结、返廊师父选择与重开通过。
- Chrome 960×600 用同一布阵对照前后版，实点山石、改站位、模拟触摸重新查看，连续交手后近看并重放第一拍的实际绕石。浏览器、WebGL 和着色器无报错。
- 49 组状态测试通过 3683 项，四处战场共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 1002 个构建输入和七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Windows 实机、设备听感、实体触控及玩家试玩待验证。截图及日志在 `.local/qa/shu-bamboo-canopy/`。

## 2026-12-02 · 回报排版

养成回报区在各场景添加完行动后，按中栏可用宽度排列实有按钮。保留原按钮节点、顺序、回报和行动回调，继续修行加入 Tab 顺序。窗口可同时显示右侧行动栏、顶部语音开关、场景和回报。[X1 本机试玩](http://127.0.0.1:18820/receipt-layout/) · [原剑坪留招](http://127.0.0.1:18820/first-duel-archive/)

- 玩家验收点为练完松风，将窗口缩小仍可看到五项回报操作。用鼠标试免费剑坪、竹径和返廊，用 Tab 从第一项逐个移动到下一行的继续修行。首胜及返廊回报也可按原位置关系继续操作。
- X1 原生 960×600 使用同一真实练剑存档对照。原版右栏末端为 1503 逻辑像素，超过 1440 的画布，语音开关也被裁切。新版右栏止于 1416，五个操作分为两行，Tab 实测跨行。打开并关闭剑坪试招、撤回未开打的竹径布阵以及返廊均通过，共 26 项。
- X1 原生 1152×720 的正式首胜回报及 960×600 的听雨廊回报分别验证 13 和 14 项。切磋战报与返廊后的原始动作可正常打开，确认都在画面内。
- X1 原生从新局实走修习、免费试招、正式切磋、战报、返廊、同场景师父复命及重开，通过 229 项。Chrome 用同一存档对照裁切，实点免费试招并返回。将视口从 960×600 缩到 768×480 后，实点第二行的继续修行并存档，原时辰、精力及练剑回报完整保留。
- 49 组状态测试通过 3683 项，四处战斗共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动、Web 和 Windows x86-64 导出通过。核对 999 个构建输入和七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图和日志在 `.local/qa/shu-receipt-layout/`。

## 2026-12-02 · 剑坪留招

正式剑坪首胜由原结算写下起始格、剑式、首拍指令和当时的修习状态。打开战报用同一战斗规则复原，并和本局逐拍摘要核对。从首胜行动回报或返听雨廊后可以免费打开。在实战发生松风挡伤时，进入直接选听岚回刺，可以在「首次交手」和「挡下 3 · 回刺」之间切换。其它剑式直达实战的第一击，原近看与逐拍重放继续可用。阅读期间保留当前行程与回报，正式首胜仍由原 `EngineSession` 结算。[X1 本机试玩](http://127.0.0.1:18820/first-duel-archive/) · [松风试锋](http://127.0.0.1:18820/pine-duel-rehearsal/)

- 玩家验收点为正式首胜后翻看原战，重放松风同一拍的出剑与回刺，关闭后继续选择回廊或松院。返廊保存并重开后，仍能翻看相同动作。旧版只有文字回报的首胜档可继续原行程。
- X1 原生松风路线 960×600 通过 229 项，基础剑式路线 1152×720 通过 161 项。两场实打原始事件、同档存读、返廊存读和复盘逐拍一致。非法格与错误摘要不显示为真实战报。同场景师父选择、重开和旧首胜存档返廊通过，旧档检查另有 7 项。
- Chrome 960×600 从实打首胜存档打开第一击与松风回刺，原返廊行动仍为免费。刷新后在廊中重新打开同一动作，保存验证查阅前后会话内容一致。Chrome 与 WebGL 无报错。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径和石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动、Web 与 Windows x86-64 导出通过。核对 998 个构建输入与七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、设备听感、实体触控及玩家试玩待验证。日志与截图在 `.local/qa/shu-first-duel-archive/`。

## 2026-12-02 · 松风试锋

后山首次正式修习松风的回报增加「先到剑坪试招 · 免费」。玩家以当前气血和已学剑式进入原松门剑坪，默认选中松风，可用基础剑式对照，同一局可逐拍复盘。若松风出招后同一拍真的挡伤，收场按钮直接定位听岚回刺。这是独立的战斗棋局，关掉会回到原练剑回报。若选择「按此阵切磋」，则带起始站位、剑式和首拍指令进入正篇布阵，由原 `EngineSession` 在正式交手收场收费并结算。[X1 本机试玩](http://127.0.0.1:18820/pine-duel-rehearsal/) · [此前首战入口](http://127.0.0.1:18820/first-duel-route/)

- 玩家验收点为练完松风，从回报打开试招。砚秋站听岚左边相邻的 `(3, 2)`，选松风和首拍守位。实战首拍松风击中，听岚回刺时气血由 16 降至 13，松风挡掉 3 点。回看后按此阵正式切磋，核对两场的动作、收场与实际花费。
- X1 原生 960×600 走完师父调息、修习松风、免费试招、正式首胜和返廊复命，通过 148 项。实际修习扣 22 精力。免费可退出并恢复原回报，交手、挡伤回看和采用前均维持原会话。采用后正式实打与免费逐拍记录完全相同，首次胜利只花一时辰并加 6 剑术。存读档、师父的同场景选择和重开均通过。
- X1 原生 1152×720 直接从后山抵达回报切磋，通过 80 项。未修习时只有基础剑式，原照面选项和首胜流程均可用。原行动边界额外通过 8 项。
- Chrome 960×600 从真实练剑回报存档续玩，实点试招、回看挡伤与按阵切磋。正式首胜存档记录松风和挡 3，只增加一时辰与 6 剑术，练松风次数与精力一致。Chrome 与 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径和石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 996 个构建输入和七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图与日志在 `.local/qa/shu-pine-duel-rehearsal/`。

## 2026-12-02 · 桥上择步

石桥引入剑坪青瓦和松院临阵的构图处理。照面仍使用原 2D 立绘，给桥头亭、桥拱和 2D 远岸留出位置。鼠标指向或键盘聚焦命令，按本趟实际初阵、武学和所指命令试算，在原 3D 桥面显示听岚的首拍落脚及行动目标。左上显示药篓的首次耐久变化与当次挡伤。已从交运木牌带阵出发时，照面显示该阵和原命令的预演，点击后进入原布阵。交手时收起常态格线，实际落脚、出招、挡伤可见，复盘恢复棋面。[X1 本机试玩](http://127.0.0.1:18820/bridge-arrival-preview/) · [原松院临阵](http://127.0.0.1:18820/courtyard-portrayal/)

- 玩家验收点为从封面免费上桥，先看迎敌与守篓预演。初阵两项首拍均走到同一格，迎敌时场上另外标出拦桥客，守篓时目标是药篓。可用 Tab 换焦点，再按 Enter 确定接下来的阵形命令。正篇补运可对照迎敌首拍出剑和守篓首拍移步，以及药篓是否受击。
- X1 原生免费演练、正篇桥心及近岸带阵分别通过 70、70、74 项。照面用鼠标和键盘比较时，原阵形、命令与时辰保持一致。六角格点击、实战和复盘均可读取同一位置。正式护送结算一次并可存读，免费练完可重摆。
- 两场补运各通过 67 项。两局都保留照面阵形和起手，迎敌首拍先出剑，药篓第五拍由 8 降到 2，收场为 2/8。守篓首拍向药篓迈步，药篓全程未受击，收场为 8/8。实战均与照面预演一致。
- Chrome 960×600 实点照面，从鼠标悬停切换到键盘操作，再进布阵、自动交手、复盘及免费退出。未写正篇存档，Chrome 与 WebGL 无报错。
- X1 原生封面与正篇另通过 132 项，实点四处免费入口、剑坪切磋、同场景师父选择、继续存档与重开。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径和石桥共 6950 种结算比对逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动、Web 和 Windows x86-64 导出通过。核对 994 个构建输入和七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感及玩家试玩待验证。日志与截图在 `.local/qa/shu-bridge-arrival-preview/`。

## 2026-12-01 · 松院临阵

复用松院观阵的墙、栅、落位和自动交手，免费演阵与正篇都用剑坪的分层青瓦、檐角与瓦脊。照面镜头给屋面和听岚立绘留出位置，分工后切到整个石坪，青色标可落位格，亮青色标选中格，暖褐细线标其余可走格。开打进入原交手镜头时收起常态格线。脚下路线、破栅、锁格和命中仍取实际行动，逐拍复盘重新显示格线。[X1 本机试玩](http://127.0.0.1:18820/courtyard-portrayal/) · [原松院试路](http://127.0.0.1:18820/courtyard-route-choice/) · [原剑坪青瓦](http://127.0.0.1:18820/sword-court-clay/)

- 玩家验收点为封面进木人演阵，选砚秋破栅、听岚走南路，再选「冲阵」。保留默认站位和基础剑式，以一倍速读出第二拍的破栅与锁格，第三拍能看出木人撞到原格、听岚实际受伤。收场回看同一组锁格和命中。
- X1 原生 960×600 免费演阵通过 26 项。实点照面、分工和开打，一倍速连续交手验证第二拍破栅与锁格、第三拍同格命中，听岚气血 9→5。收场回看原锁格，地面格线重新可见。
- X1 原生 1152×720 正篇通过 90 项，使用实际首胜存档走免费试阵、记阵和正式演阵。单拍与两倍速续播中，全部动作和战果与原规则逐拍一致。近看重放、正式一时辰结算、存读档、重开及同场景师父选择均通过。
- Chrome 960×600 实点照面、布阵、自动交手和两条冲阵复盘，退出回封面。免费演阵未写正篇存档，浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径和石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 992 个构建输入和 7 份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Windows 实机、设备听感、实体触控及玩家试玩待验证。截图与日志在 `.local/qa/shu-courtyard-portrayal/`。

## 2026-12-01 · 竹径问阵

竹径正篇的行动回报可直接走原返廊行动。到听雨廊后，阵图批注从本场可校验战报采集实际定桩挡伤、活步步数或紧结修复量。试阵沿用本局起始站位、队伍和剑式，只把听岚的命令切到迎敌或守篓的另一项，返廊回报上先显示两局预计耐久，免费演完仍能回看原战报。[同版试玩](http://127.0.0.1:18820/courtyard-portrayal/)

- 玩家验收点为正式试剑后免费返廊，核对师父批注里的数值与逐拍战报，尝试另一条命令后核对实际耐久与预演。关闭试阵后回到原回报，存档、读档后仍可翻原战报和再试。
- X1 原生定桩、活步与紧结分别通过 62、47、47 项。原免费返廊已实际核对，读档可复原批注，实打结果与预计一致，退出恢复原回报和焦点。紧结一局在原阵实际补了 4 点，该局收场保住 4/12，保持站位和剑式换听岚守篓后为 0/12。日志在 `.local/qa/shu-trial-return-debrief/`。
- Chrome 960×600 读入已结算的定桩存档，实点免费返廊和换令试阵。关闭后还原原批注，另存一份会话内容完全相同的正常存档。浏览器与 WebGL 无报错。

## 2026-12-01 · 竹径验晨课

学完晨课走原示例进竹径。首拍实际因定桩挡伤或活步多走时，收场出现「回看定桩」或「回看活步」。入口指向实战动作，复盘同拍对照撤去砚秋该晨课后的首拍气血或步数。试算沿用原站位、武学、听岚命令和本局队伍。结算照原流程，打开存档战报后可从同一首拍入口查看。先按原战报入口进入时，紧结和药篓的既有定位依旧可用。[X1 本机试玩](http://127.0.0.1:18820/trial-morning-review/) · [上一版](http://127.0.0.1:18820/journey-morning-handoff/)

- 玩家验收点是学定桩后按示例入阵，砚秋首拍实际挡 3，收场点「回看定桩」，首拍后实际气血 15，同阵推演为 12。活步示例可核对首拍实际走 2 格，同阵推演走 1 格。换拍后点「第 1 拍」的晨课入口返回原动作。
- X1 原生 960×600 定桩与 1152×720 活步各通过 77 项。使用已经实走首程取得的晨起档，在同场景选择晨课并实打。核对收场跳转、换拍、返回焦点、正篇一时辰结算、存读档、回廊重开战报和原师父选择。免费未学晨课的演练另通过 11 项，逐拍可用，晨课对照按实际战况出现。
- Chrome 960×600 读入实际定桩试剑存档，从动作回报打开战报，实点定桩、切拍和返回。保存核对整个会话一致，浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径和石桥的 6950 组结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入及启动通过，Web 和 Windows x86-64 均已导出。核对 987 个构建输入、1116 个字库码位和七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、声音及玩家试玩待验证。日志和截图在 `.local/qa/shu-trial-morning-review/`。

## 2026-12-01 · 归廊晨课

首趟石桥交割、补运交割或官道转递照常复命，回报可直接找叶知闲记行。街西还匾在实际返廊回报接对应的原记行选择。写入江湖志免费，回报列剩余时辰与精力，玩家可继续修行或确认歇至次日。晨起可从回报直接打开同场景晨课，定桩与活步各走原一时辰、八点精力和已学起手。首趟失守仍依原补运条件继续行程。[X1 本机试玩](http://127.0.0.1:18820/journey-morning-handoff/) · [上一版](http://127.0.0.1:18820/courtyard-route-choice/)

- 玩家验收点是从已交割或还匾的真实回廊回报打开记行，先试改日再写，再写入。取消歇息后回同一页，确认后核对晨起时辰与精力。晨起直接向师父学一门晨课，再去后山查看第一拍。
- X1 原生首趟交割、补运交割、官道转递分别通过 105、72、72 项。首趟使用实战取得的回执，核对改日再写、回报保存、歇息取消和确认、存读晨课，以及定桩带往正式竹径后首拍挡 3 点、气血 16→15。首趟失守额外通过 8 项，返廊先完成原复命，保留补运步骤。
- X1 原生 1152×720 从新局实走街西还匾到活步，通过 148 项。实际同行、回廊、落笔、隔日选择、耗时与消耗均核对过。原路径的走路、地图存读、同场景师父选择和新开局也已实测。
- Chrome 960×600 读入真实首趟记行档，取消歇息后保存核对当前状态完全一致，再实际确认跨日并从晨起回报学定桩。保存核对原时辰、精力与只记一次的行旅。浏览器与 WebGL 无报错。
- 49 组状态测试共 3683 项，剑坪、松院、竹径和石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入和启动通过，Web 与 Windows x86-64 导出通过。核对 986 个构建输入、1116 个字库码位和七份 Web 响应。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实际触屏、声音及玩家试玩待验证。日志与截图在 `.local/qa/shu-journey-morning-handoff/`。

## 2026-12-01 · 松院试路

免费与正篇的松院冲阵都可在布阵时展开「冲阵预演」。两项选择使用当前站位、起手、目标与接应，分别推演砚秋破栅或听岚破栅，读出木人的首次锁格及对应结果。悬停或键盘聚焦可把该分工的金色锁格和箭线投到院落石板，点击后将分工带入自走交手。换位后就地重算。开打沿用原交手和结算，实战回放取本局事件。[X1 本机试玩](http://127.0.0.1:18820/courtyard-route-choice/) · [对照上一版](http://127.0.0.1:18820/courtyard-charge/)

- 玩家验收点是展开预演后，把砚秋从 `(1, 2)` 移到 `(1, 3)`。同一个站位下，砚秋破栅会让木人在第三拍锁定 `(4, 4)` 后未能冲出。听岚破栅则在第三拍锁定 `(3, 4)`，第四拍撞中砚秋并扣 4 点气血。各选一局实打复盘。
- X1 原生 960×600 免费演阵通过 44 项，核对实点及悬停、键盘焦点、落位重算、原详情开合、锁格后未冲出和重置。1152×720 正篇通过 69 项，使用真实首胜档开启正式冲阵，核对另一组分工的实际锁格与命中。正篇照常结算一时辰，存读、重开和同场景师父选择通过。
- Chrome 960×600 实点打开两项选择，悬停对照后移开恢复锁格，换位并采用另一分工，打完进入配对复盘再返回封面。浏览器与 WebGL 无报错。
- 单独核对免费冲阵的全部合法双人站位、可用起手、接应开关和两种分工，共 2520 组。各组首次锁格与冲撞结果都匹配实算，涵盖撞中、冲空、截势、未冲出及未蓄势。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径和石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动及 Web、Windows x86-64 导出通过。核对 985 个构建输入、1116 个字库码位及七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验证。日志与截图在 `.local/qa/shu-courtyard-route-choice/`。

## 2026-12-01 · 松院观阵

沿用松院辨路的斜俯视院落与贴地六角格。实战击破松木栅后，栅格留有浅金色角标到拍末。冲阵的金色锁格在实际交手后变为暖红命中、浅绿格挡或灰色冲空及截势提示。后续普通动作使用原来的脚下箭线。收场点「回看冲阵」可打开实际首次锁格，再用相邻的复盘按钮跳到配对结果。[X1 本机试玩](http://127.0.0.1:18820/courtyard-charge/) · [松院辨路](http://127.0.0.1:18820/courtyard-terrain/) · [战场源码](../scripts/formation_skirmish/courtyard_charge_stage.gd)

- 玩家验收点为从封面进木人演阵，选砚秋破栅、听岚走南路与「冲阵」。保留初始站位和基础剑式，以一倍速读出第二拍木栅被破、木人锁听岚所在的 `(4, 4)`，第三拍同格命中、听岚气血 9→5。收场从「回看冲阵」核对同一锁格和命中。
- X1 原生 960×600 免费演阵通过 65 项。用暂停和单拍定位实际锁格与命中，比较完整事件和原结算，实点近看重放、返回、复位及离场。
- X1 原生 960×600 连续一倍速另通过 16 项。实际第二拍同屏出现破栅角标和金色锁格，第三拍命中同格，气血减至 5。全局播完后回看实际锁格。
- X1 原生 1152×720 正篇通过 90 项。用实际剑坪首胜档从后山记下免费冲阵阵谱，打开正篇冲阵并应用阵谱。每拍依次与原规则核对，回放后由原行动结算一次、花一时辰。存读档、重开与同场景师父选择通过。
- Chrome 960×600 实点单拍并核对破栅、锁格和命中格的画面，恢复交手，收场依次打开两条配对记录，实际返回封面。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径和石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动及 Web、Windows x86-64 导出通过。核对 984 个构建输入、1116 个字库码位及七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验证。日志与截图在 `.local/qa/shu-courtyard-charge/`。

## 2026-12-01 · 石桥交账

正篇药铺按本趟实际交割或转递的收场，显示药篓剩余耐久、有人接应时挡下的数值和退阵名单。到柜前查看免费，原抄回条花一时辰并加 2 理解。返山前显示预计回廊时辰，首趟失守且仍待复命时同时提示补运日期。实际返廊后可直接点「向师父复命 · 免费」。[X1 本机试玩](http://127.0.0.1:18820/bridge-delivery-handoff/)

- X1 原生 960×600 实打首趟签收 48 项、补运签收 50 项和补运转递 52 项。三份药篓实际耐久分别为 6/12、5/8 和 0/8，补运签收保留挡 3 点和砚秋退阵。柜前核对抄录的原耗时、理解及存读档。
- X1 原生 960×600 首趟失守返山 68 项。返廊实到时辰与预报一致，免费复命使用原行动一次，存读档、重开和同场景师父选择通过。Chrome 960×600 从同一实打返廊回报实际点击复命，保存后核对已复命、时辰与原渡桥回执。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，四处战斗共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动及 Web、Windows x86-64 导出通过。核对 982 个构建输入及七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控和玩家试玩待验证。日志与截图在 `.local/qa/shu-bridge-delivery-handoff/`。

## 2026-12-01 · 竹径留报

正篇后山试剑结算后，从行动回报和听雨廊可免费打开本局战报。战报复用原布阵、武学与命令，以实际逐拍序列的 SHA256 核对重建结果。进入时优先选中首次紧结，再按首次药篓受击或首拍定位。可切拍、近看、重放和返回原画面。已存在的 `EngineSession` 继续处理试剑的一时辰及收益、返廊与师父通报。[X1 本机试玩](http://127.0.0.1:18820/trial-archive/) · [上一版](http://127.0.0.1:18820/bamboo-rock-preview/) · [存档合同](../scripts/formation_skirmish/trial_formation_session.gd)

- 玩家验收点为学过紧结后到竹径正式试剑，砚秋落在 `(1, 2)`、听岚落在 `(1, 4)`，选基础剑式和迎敌。结算后从回报点「翻看竹径战报 · 免费」，近看重放第三拍的药篓耐久 6→10。返听雨廊、通报和存读档后可回到这场交手。
- 竹径留报可读取旧进度。原战报缺少逐拍摘要时沿用旧文字和同阵演练入口。含新战报的存档使用本版读取。
- X1 原生 960×600 胜局通过 123 项。胜局只结算一次，实战和还原记录逐拍一致，落在实际第三拍紧结。核对错误的摘要和非法落位无法还原。原回报、存读后的回报、返廊与师父选择后都核对同一场，查看和离开时会话一致，最后重开清空上局战报。
- X1 原生 1152×720 的失守局通过 110 项，从第一处药篓受击打开并验证返廊存读。960×600 中途退场另通过 13 项，退场走原回报，听雨廊还能翻看此前完整交手。旧档通过 12 项，原有同阵演练实际打开并返回。
- Chrome 960×600 读入本轮实打胜局的正常存档，从行动回报打开第三拍紧结并切到首拍。关闭后存档逐字节一致。由原回报实际返廊，重新打开同一紧结动作并保存返程回报，摘要和精力均核对通过。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径与石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动及 Web、Windows x86-64 导出通过。核对 981 个构建输入、1116 个字库码位与七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验证。截图和日志在 `.local/qa/shu-trial-archive/`。

## 2026-12-01 · 竹径看路

免费守篓和正篇试剑可从已有的三维山石表面查看双方各自的第一次绕行。预演显示实际拍次、人物、方向及落脚格，换站位、命令或起手后就地刷新。点同一块石收起，原拍次预演可以接手。开打与复盘沿用同一套贴石步法和原动作记录。[X1 本机试玩](http://127.0.0.1:18820/bamboo-rock-preview/) · [上一版](http://127.0.0.1:18820/bridge-route/) · [战场源码](../scripts/formation_skirmish/bamboo_rock_preview_stage.gd)

- 玩家验收点为免费竹径选「摆左下位」，点撞阵木人后方的山石 `(3, 1)`。在原阵中核对撞阵木人第一拍、听岚第三拍的方向和落点。把砚秋挪到 `(0, 0)`，看友方绕行变为砚秋第五拍。两种站位都可实打并在相应拍次核对。
- X1 原生 960×600 免费守篓分别通过 47 和 21 项。点实际三维岩面、落位时保留选择、触摸收起及恢复预演。原阵实打核对撞阵木人第一拍、听岚第三拍的绕行，近看重放核对木人落脚。换阵后第五拍复盘核对砚秋从 `(2, 1)` 移到 `(3, 2)`，绕同一块山石。两场离场无正篇存档。
- X1 原生 1152×720 正篇试剑通过 53 项。使用实际取得的紧结存档，选已学招式后核对点石预演、紧结复盘与原耐久。收场用一时辰，返廊与师父通报、存读档和重开通过。
- Chrome 960×600 鼠标点岩面和调换位置，模拟触控收起及重新打开同一块石头。恢复站位后打完整局，从第一拍实录近看重放，浏览器、WebGL 与着色器无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径和石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 独立导入、启动及 Web、Windows x86-64 导出通过。核对 979 个构建输入、1116 个字库码位和七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验证。实机截图和日志在 `.local/qa/shu-bamboo-rock-preview/`。

## 2026-12-01 · 石桥探路

石桥布阵中可点两名拦路客或药篓的立体表面。金色箭线呈现当前阵形的走法，暖红标出初次交锋的格和实际来向。点人显示其第一次出手或受击，点篓显示第一次遭袭时的耐久和接应。变更站位、命令或起手后重算，开打前可按同一对象收起，整阵预演和两种命令对照仍从原入口打开。[X1 本机试玩](http://127.0.0.1:18820/bridge-route/) · [上一版](http://127.0.0.1:18820/paused-beat-summary/) · [战场源码](../scripts/formation_skirmish/bridge_route_stage.gd)

- 玩家验收点为免费石桥选听岚「你先迎敌」，点拦桥客看默认第二拍挨砚秋一剑。把听岚挪到 `(2, 1)`，看原来路改变，再点药篓核对第五拍耐久 12→6。开打后从药篓耐久条打开第五拍复盘。
- X1 原生 960×600 免费试阵通过 49 项。实际点按两个角色的立体表面，模拟触摸切换侧路客，移动听岚实时刷新。两种命令对照和点按来路可相互切换。药篓预测与实战及原复盘逐事件一致，离场回封面无正篇存档。
- X1 原生 1152×720 正篇补运通过 61 项。读入实战取得的补运档，守篓命令下预测第二拍耐久 8→5，听岚挡 3，实战复盘核对同一命中。正常结算一次并消耗一时辰，存读结果、重开与同场景师父选择通过。
- Chrome 960×600 用鼠标点拦桥客、模拟触控点侧路客，换位后查询药篓，再从实际收场打开第五拍复盘。回封面无正篇存档，浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径及石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 977 个构建输入、1116 个字库码位和七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验证。截图和日志在 `.local/qa/shu-bridge-route/`。

## 2026-12-01 · 拍末战况

剑坪、松院、石桥和竹径的自动交手在暂停时显示最近一拍已经结算的两条关键动作，沿用逐拍复盘的招式、对象和气血或耐久变化。动作播完才写入战况，半途中暂停仍显示最近播完的一拍，开打前及续播时收起。优先显示木人锁格和实际冲阵结果、守篓与紧结、接应挡伤等。收场仍可逐拍查看完整记录。[X1 本机试玩](http://127.0.0.1:18820/paused-beat-summary/) · [上一版](http://127.0.0.1:18820/courtyard-terrain/) · [战况界面](../scripts/formation_skirmish/formation_skirmish_view.gd)

- 玩家验收点为「木人演阵 · 免费」选砚秋破栅、听岚走南路和「冲阵」。暂停后单拍到第二拍，在同一画面看到木栅 6→0 和木人蓄势。下一拍核对听岚气血 9→5，续播后战况条收起，收场的复盘仍能定位同一拍。待玩家确认两条动作是否够用。
- X1 原生 960×600 四处免费战斗与封面通过 377 项，四场都核对战况与原逐拍记录一致。松院在第三拍动画中途暂停仍显示第二拍，继续单拍到拍末才显示实际撞中。1152×720 正篇松院通过 71 项，实际结算一次并消耗一时辰，随后存读、重开与师父对话通过。
- Chrome 960×600 实点松院冲阵，暂停后依次停在第一拍、锁格拍和撞中拍，核对战况条出现、更新与停稳。续播正常收场、回封面，免费战斗无正篇存档，浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径及石桥共 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动和 Web、Windows x86-64 导出通过。当前 stage 有 975 个构建输入，核对 1116 个字库码位和七份 Web 响应。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验证。实机截图和日志在 `.local/qa/shu-paused-beat-summary/`。

## 2026-12-01 · Web 首载减量

X1 本机预览为松院辨路的引擎、游戏包和启动脚本提供预压缩 gzip。浏览器支持时，三份文件共传输 64,718,837 字节，原文件合计 97,249,997 字节，减少 33.5%。引擎文件从 39,514,754 字节降至 10,150,165 字节。压缩表示通过 HTTP 协商提供，原导出的七份文件逐字节核对一致。[X1 本机试玩](http://127.0.0.1:18820/courtyard-terrain/) · [预览工具](../tools/serve_preview.py)

- X1 Chrome 960×600 模拟 40 Mbps 下载、45 ms 延迟并禁用缓存。三份文件完成从 20.3 秒到 14.0 秒，首次封面从 27.6 秒到 21.2 秒。实测 gzip 与普通响应、类型、响应长度、HEAD 和条件请求。公开 Web 站点的传输未测。
- 在原试玩地址用真实按钮完成师父调息选择并存档。替换本机 HTTP 服务后，用同一个浏览器刷新，点「继续」再存档，核对档内内容逐字节一致。历史模板地址仍可访问。
- 压缩服务下用 Chrome 鼠标点木栅、模拟触控点矮墙，完成交换分工、邻格落位、实际破栅及逐拍复盘。免费演练回封面无正篇存档，浏览器与 WebGL 无报错。
- 沿用 Godot 4.7.2 的松院辨路导出。X1 的 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。测试截图、传输数据和存读档校验在 `.local/qa/shu-web-transfer/`。

## 2026-12-01 · 松院辨路

免费与正篇松院的布阵可点木栅或矮墙表面。鼠标或触控命中的立体木梁和石块映射到原六角格。木栅显示耐久、当前谁会先出手和实际试算的拍次及伤害。矮墙圈出阻挡格并画出当前的南路走法，前几拍无人从南路入阵时说明预演结果。交换分工会更新正在查看的预演，落位和开打后由各自原有提示接手。[X1 本机试玩](http://127.0.0.1:18820/courtyard-terrain/) · [上一版](http://127.0.0.1:18820/sword-court-clay/) · [场景源码](../scripts/formation_skirmish/courtyard_terrain_stage.gd)

- 玩家验收点为选砚秋破栅、听岚走南路，点栅顶和墙帽找出占格。交换两人分工后观察首击改变，把砚秋挪到栅旁并用实战及复盘核对首拍破栅。
- X1 原生 960×600 免费冲阵通过 57 项，1152×720 正篇通过 61 项。实际点选投影超过占格边缘的木梁、矮墙，模拟触摸选墙，交换分工后就地刷新，核对木人射界可同时查看。移砚秋至栅旁后第一拍正式破栅，回看原事件。正篇首胜、存读和回廊问剑、改日再谈及重开均通过。
- Chrome 960×600 鼠标点木栅、模拟触控点矮墙，验证交换分工时即时换人、邻格落位改为首拍击栅、实际破栅与逐拍复盘。回封面后无正篇存档，浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径及石桥 6950 种规则对照逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 974 个构建输入、1116 个字库码位和新旧版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验证。截图和日志在 `.local/qa/shu-courtyard-terrain/`。

## 2026-12-01 · 剑坪青瓦

剑坪回廊与山门由原来连排的瓦脊改用逐行叠瓦。檐口有实际瓦鼻，屋坡两端微微挑起，瓦面在青灰间作轻微变化。每面屋顶用合并的黏土瓦网格和独立底板渲染。程序建模沿用原屋顶位置与日照，免费剑坪、正篇首战、上侧复试及近看共用场景。正篇详细切磋结果集中在行动回报，给布阵与返廊按钮留出空间。[X1 本机试玩](http://127.0.0.1:18820/sword-court-clay/) · [上一版](http://127.0.0.1:18820/court-debrief-handoff/) · [屋面源码](../scripts/formation_skirmish/sword_court_clay_stage.gd)

- 玩家验收点为在免费试招的布阵镜头辨认回廊的瓦缝和檐角，同时看清两名剑客脚下的格。换到上侧用回澜实打并近看重放，观察石头挡住退格。正篇带松风首胜后可以当场点下一步。
- X1 原生 960×600 新旧免费场分别通过 66 和 56 项。用画面投影及屋顶三角面检查布阵、交手和近看视野，逐格核对角点与人物高度。两场实际验证穿云绕石、回澜受阻、重放与离场。同镜头对照显示叠瓦区变化明显，布阵底栏逐像素一致。
- X1 原生 960×600 和 1152×720 两次松风首胜各通过 144 项。核对师父同场景对白和选择、原松风消耗、原首胜、存读档、返廊复命与重开。两种窗口的正式回报都完整显示去松院、返廊和继续修行。960×600 实战败退、首伤、存档和午时下山另通过 79 项。
- Chrome 960×600 从新旧封面进入同一布阵，实测青瓦显示、点石占格、上侧切磋与逐拍近看，离场回封面。免费场未生成正篇存档，浏览器和 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径及石桥的 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 972 个构建输入、1116 个字库码位和新旧版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验证。截图和日志在 `.local/qa/shu-sword-court-clay/`。

## 2026-12-01 · 阵后问剑

松院首胜回报可返听雨廊，从返廊回报直接打开叶知闲原「阵后问剑」。先比较直接下山和完成复盘后到镇的时辰，原有阵图点评沿用实战中的分路和起手记录。回廊与开口问剑免费，选择复盘开阵花一时辰并加 6 剑术，复盘接应花一时辰并加 3 理解，原事件允许改日再谈。问剑收场仍可沿原路下山。既有剧情原稿、事件与行动契约继续使用同一份养成会话。[X1 本机试玩](http://127.0.0.1:18820/court-debrief-handoff/) · [上一版](http://127.0.0.1:18820/formation-beat-step/) · [师父阵图原稿](../trunk/wooden-mentor-review.json) · [原行动](../games/shu_journey_home/activities.json)

- 玩家验收点为早场用基础剑式实打松院首胜，返廊比较午时直接到镇和复盘后申时到镇。听师父认出砚秋破栅、听岚绕南路，再决定赶药铺或复盘。若带松风过阵，可从「复盘开阵」听实际松风起手。
- X1 原生实打五次松院首胜。1152×720 直接下山通过 66 项，带松风破阵后复盘开阵通过 86 项。960×600 复盘接应通过 86 项，改日再谈通过 80 项，先歇息再经后山行动栏入阵通过 68 项。核对原分路、松风起手、两种数值成长、返廊和战报存读、问剑后按原行程下山、药铺实际事件和重开。过期的问剑请求保留原回报。
- Chrome 960×600 续入本轮实打的松院首胜存档。从回报返廊，实点复盘接应，存档读回一时辰与 3 理解。正常下山后在申时找到苏阿禾并接下空竹匾。浏览器和 WebGL 无报错。
- 49 组状态测试通过 3683 项，战斗结算 6950 种对照逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 970 个构建输入、1116 个字库码位和新旧版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验证。截图和日志在 `.local/qa/shu-court-debrief-handoff/`。

## 2026-12-01 · 单拍观阵

剑坪、松院、石桥和竹径自动交手时，可暂停后点「单拍」，按当前倍速播到下一次拍末。若暂停在一拍中途，先播完这一拍。拍末保留真实站位、气血和仍有效的锁格。最后一拍结束即出原来的收场界面，仍可用逐拍复盘查看交手。[X1 本机试玩](http://127.0.0.1:18820/formation-beat-step/) · [上一版](http://127.0.0.1:18820/duel-loss-journey/)

- 玩家验收点为松院免费冲阵选砚秋破栅、听岚走南路。暂停后点单拍走到第 2 拍，看听岚脚下真实锁格。再走一拍观察该格实际受击，恢复自动直到收场，从复盘核对同一动作。
- X1 原生 960×600 四场免费演练通过 296 项。核对剑坪一拍中途停住再完成同拍、松院逐拍直到收场、石桥与竹径单拍后续播。松院第二拍保留实际锁格，第三拍只结算同一次撞击。逐拍和连续演出的规则事件及结算一致，单拍后键盘焦点回到该按钮。免费演练保留原正篇和存档。
- X1 原生 1152×720 正篇松院通过 59 项，续用实打首胜档单拍运行并恢复自动，结算一个时辰后存读、重开及原师父对话选项通过。
- Chrome 960×600 实点松院免费冲阵，从第 1 拍单拍到第 3 拍。每次停拍都跨过正常自动播放间隔复查时钟与站位，实际看到第二拍锁格及第三拍听岚气血 9→5。恢复自动后正常收场，回封面无正篇存档，浏览器和 WebGL 无报错。
- 49 组状态测试通过 3683 项，战斗结算 6950 种对照逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 969 个构建输入、1116 个字库码位和新旧版 14 个 HTTP 文件。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验证。截图和日志在 `.local/qa/shu-formation-beat-step/`。

## 2026-12-01 · 败后择程

剑坪正篇败局从实际交手写下首次失血的拍次、招式及气血变化。有可实行的重试建议时，用正式路线和药铺时钟并排显示现在下山和再切磋后到镇的结果。两次结算保留原有时辰费用，尚无胜绩时再次败退可继续从回报下山。[X1 本机试玩](http://127.0.0.1:18820/duel-loss-journey/) · [上一版](http://127.0.0.1:18820/battlefield-cover/)

- 玩家验收点为随师父调息后，用基础剑式从 `(1, 2)` 进身并收下败局回报。确认能看懂循锋直刺造成的首伤、守位建议、两条路在药铺的结果，再沿其中一条实走。
- X1 原生 960×600 直接下山通过 79 项，按建议守位取胜后再下山通过 96 项。1152×720 按原指令再败后下山通过 98 项。三次实际确认首伤气血 16→10、午时验货或申时问空匾、存读档、重开和同场景师父对白与选择。从重试布阵返回败局回报仍是原时辰。
- Chrome 960×600 从实打存档读回败局，实点返廊、下山、到药铺和逐匾复核。正常存档记录午时到镇及验货费用，浏览器和 WebGL 无报错。
- 49 组状态测试通过 3683 项，战斗结算的 6950 种对照逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 968 个构建输入、1116 个字库码位和新旧版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验证。截图和日志在 `.local/qa/shu-duel-loss-journey/`。

## 2026-12-01 · 四处战场

《初次下山》封面用当前实战画面更新原来的四张演练卡，画面放大到能看清人物、地面轮廓和关键地形。剑坪取回澜遇石，松院取实际冲阵锁格，石桥取首次棍击药篓，竹径取撞阵木人贴石进路。卡上的短说明对应各自玩法，点击进入当前版本的免费战场。缩略图由 Godot 从实际交手取景，素材源文件和校验值可复查。[X1 本机试玩](http://127.0.0.1:18820/battlefield-cover/) · [上一版](http://127.0.0.1:18820/sword-court-ground/) · [取景记录](../assets/art/battlefield_cover/source.json)

- 玩家验收点为由同一封面依次进入四处演练，能认出卡面展示的行动。至少实打一场并查看复盘，返回后继续当前养成或恢复原存档。
- X1 原生 960×600 通过 162 项，四张卡均实打到收场并打开逐拍复盘。1152×720 通过 141 项，核对四处入场、剑坪实打、封面确认框和选中卡焦点。两种尺寸下都验证了师父对白与选择、继续未存的修行、恢复旧档、重开及演练前后的存档字节一致。
- Chrome 1152×720 实点四张卡图，剑坪自动交手与复盘通过。四场各自返回封面，读回的 Web 存档在演练前后逐字节一致，浏览器和 WebGL 无报错。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径和石桥的 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动以及 Web、Windows x86-64 导出通过。核对 967 个构建输入、1116 个字库码位、四张新图与其取景源码的校验值，以及新旧版共 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控与玩家试玩待验证。截图及日志在 `.local/qa/shu-battlefield-cover/`。

## 2026-12-01 · 剑坪剑路

剑坪免费试招、正篇切磋和上侧复试在开打后压淡石板上的普通六角格。两人的重心随落脚转移，贴地短箭显示实际落点。循锋直刺和穿云剑以金色标出蓄势时的真实剑路，接触沿用原命中、失血和守势提示。回澜剑的击退受山石限制时，实际受击、退格和挡路山石按原记录在地面同时标明。近景重放使用同一套反馈。[X1 本机试玩](http://127.0.0.1:18820/sword-court-ground/) · [上一版](http://127.0.0.1:18820/bamboo-footpath/)

- 玩家验收点为封面进剑坪，用一倍速看听岚直刺时金线和接触落点。换到上侧用回澜，观察实际出剑为何推不开听岚，再从收场重放。
- X1 原生 960×600 免费两处布局通过 53 项。检查三处山石占格，核对受阻穿云的预演和实际首拍移步，观测听岚直刺目标格在命中前后变化。上侧回澜扣除实际气血而退零格，慢放再现同一挡路山石。
- 空出剑路后实打两格穿云通过 13 项，金线显示实际目标，接触前后分别读取原来的 10 点气血与实际扣减。
- X1 正篇练松风再切磋通过 133 项，含原师父对白、布阵、战果及首胜回报、原时辰结算、存读档和重开。
- Chrome 960×600 实点山石、比较穿云的两处站位，再用上侧回澜实打。近景慢放捕捉到实际接触，浏览器和 WebGL 无报错。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径及石桥 6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 960 个构建输入、1116 个字库码位及新旧版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控及玩家试玩待验。截图和日志在 `.local/qa/shu-sword-court-ground/`。

## 2026-12-01 · 竹径绕石

竹径守篓开打后压淡普通六角格。弟子和木人移步沿用松院与石桥的贴地短箭。一次移步的起点和落点都贴同一块山石时，石脚和落格同时亮起。逐拍复盘可选这次真实移步，在同一处场景近看重放。点石查看占格、分工、武学和耐久结算走原流程。[X1 本机试玩](http://127.0.0.1:18820/bamboo-footpath/) · [上一版](http://127.0.0.1:18820/bridge-ground/)

- 玩家验收点为免费竹径选守篓与左下位，预演第 1 拍，开打后看看哪次移步沿石边经过，再从逐拍复盘重放同一步。
- X1 原生 960×600 免费演练通过 35 项。点实物确认它占据的阻挡格，核对第 1 拍预演、撞阵木人实际落脚和战报中的同一步。暂停同时定住人物及箭头，近景重放再现地形提示，演练无正式写入。
- X1 原生正篇通过 46 项。从已学扣绳的实档实打，紧结照常触发，药篓收场 4/12。实测修复回看、一时辰回执、返廊师父选择与重开。
- Chrome 960×600 实点山石和首拍预演，打完从第 1 拍选中撞阵木人的实际移步。近看重放捕捉到位置与贴地提示变化，浏览器与 WebGL 无报错。
- 石桥补运的共用箭头回归通过 53 项，复核贴地移步、听岚护篓挡伤和药篓 8→5 的实际重放。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径及石桥的 6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 958 个构建输入、1116 个字库码位和新旧版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控与玩家试玩待验。截图和日志在 `.local/qa/shu-bamboo-footpath/`。

## 2026-12-01 · 石桥接应

石桥免费演练、首趟和补运沿用松院的贴地箭头。拦桥客、侧路客和弟子的箭头分别使用暖金、灰紫和青色，箭头从人物脚边指向实际落格。棍势指向药篓时在桥面亮金圈，棍击落下后显示暖红的受击格和实际耐久。护篓发生时，另以青色标出挡伤者所站格及挡下的点数。实际重放沿用同一表现。[X1 本机试玩](http://127.0.0.1:18820/bridge-ground/) · [上一版](http://127.0.0.1:18820/court-arrivals/)

- 玩家验收点为从「石桥演练 · 免费」选迎敌，把听岚摆到 `(2, 1)`，放慢到一倍速观察药篓第一次从 12 降到 6。收场点耐久时间线，近看重放同一棍。
- X1 原生 960×600 免费演练通过 36 项，上一版对照通过 34 项。实际观察拦桥客落脚、袭篓预警、耐久 12→6→0，以及从时间线重放同一击。正式补运通过 53 项，实际听岚挡 3、药篓 8→5，重放回到原战报，结算一时辰并可存读。
- X1 原生近岸护送通过 80 项。检查了已可见的落位格、水面暂停、拦桥客近景重放、返回街口的一时辰回执及重开后的原师父对白。
- Chrome 960×600 对照新旧布阵，实打后从耐久时间线近看重放药篓受击。浏览器与 WebGL 无报错。松院共用箭头在两种分工下重复实打与复盘通过 141 项。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径及石桥的 6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 956 个构建输入、1116 个字库码位和新旧版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控和玩家试玩待验证。截图与日志在 `.local/qa/shu-bridge-ground/`。

## 2026-12-01 · 首胜择程

剑坪首胜回报并列显示直接下山、闯松院后下山、练松风再闯的到镇时辰与药铺收货窗口。练剑回报只比较余下路线。松院收场后可从原胜败回报返廊，再用原行动下山。首胜、松风修习和松院收场的顺序从已有行旅回执恢复。[X1 本机试玩](http://127.0.0.1:18820/court-arrivals/) · [上一版](http://127.0.0.1:18820/courtyard-ground/)

- 玩家验收点为听完指点选「先回去自己试试」，剑坪首胜后比较巳时、午时和申时的到镇预报。实走任一路线，进镇问苏阿禾可办的事。
- X1 原生 960×600 从同一份真实首胜存档验证三条路线。直接下山巳时到、先闯松院午时到，两条都可验货。花一时辰和 22 精力练松风、实打松院后申时到，开启空匾差事。三条分别通过 62、79、94 项，含回报存读、实际走到药铺、重开和师父同场景选择。
- X1 另实打松院首胜及途中收阵，各通过 82 项。开打前取消回到原预报且免费，开打后的胜、败及收阵均按原规则耗一时辰。小窗口里翻剑谱和返廊可从同一行点击。
- Chrome 960×600 从上述首胜档修习松风、打完松院、返廊下山，实地打开苏阿禾的空匾差事。读回原浏览器存档的时辰、练剑费用和交手次数，浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，剑坪、松院、竹径及石桥共 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 954 个构建输入、1116 个字库码位和新旧版 14 个 HTTP 文件。X1 的 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控和玩家试玩待验证。截图与日志在 `.local/qa/shu-court-arrivals/`。

## 2026-12-01 · 松院足迹

松院免费演阵和正篇开打后，普通六角格压入石板纹理。移步时从角色脚下向实际落格画出 3D 短箭，弟子用青色，木人用浅砂色。南路保留简短的人名提示。木人蓄势、命中和伤害继续读取实际锁格和接触事件，移步重放沿用同样的地面箭头。[X1 本机试玩](http://127.0.0.1:18820/courtyard-ground/) · [上一版](http://127.0.0.1:18820/duel-pine-followup/)

- 玩家验收点为在「冲阵」下分别让听岚、砚秋绕南路。一倍速看第 1 拍的落脚，再看第 2 拍金色锁格与第 3 拍撞中。收场后选南路移步近看重放。
- X1 原生 960×600 免费两种分工共通过 141 项，上一版对照通过 134 项。验证第 2 拍锁格与第 3 拍实击落在同一格，暂停保留人物位置和箭头，两名弟子的复盘移步都复用实际落点。同镜头布阵的石坪裁区逐像素一致。
- X1 原生 960×600 正篇练松风入阵通过 172 项，确认同一战场用于正式交手，挡伤复盘、耗时结算、存读档、返廊师父对白和重开通过。
- Chrome 960×600 实点照面、布阵和自动交手，再从收场选择实际南路移步，近看重放并回到封面。浏览器、WebGL 与着色器无报错。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径及石桥共 6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 953 个构建输入、1116 个字库码位和新旧版 14 个 HTTP 文件。X1 的 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控和玩家试玩待验证。截图及日志在 `.local/qa/shu-courtyard-ground/`。

## 2026-12-01 · 胜后习松风

正篇剑坪首胜回报并列保留直接去松院和返廊，尚未习松风且满足原行动条件时可在同一回报练剑。练剑走原时辰、精力、剑术和演练动作。紧接首胜的松风回报可直接进入松院原阵，默认起手松风剑，简阵下方显示所选起手。照面仍可选破栅与绕行，开打前可以返回练剑回报。续档从原回报和行旅顺序恢复入口。已记下的松风冲阵阵谱继续指向自己的阵形。[X1 本机试玩](http://127.0.0.1:18820/duel-pine-followup/) · [上一版](http://127.0.0.1:18820/duel-terrain/)

- 玩家验收点为首胜后比较直接闯松院和多花一时辰学松风。学完入阵，看底栏起手，再用「我破栅，你走南路」实打，收场点「看松风守势」，核对同拍反击实际挡下几点。
- X1 原生 960×600 直接入阵及返廊通过 127 项，练松风再闯松院通过 171 项，原阵谱冲阵回归通过 104 项。核对费用、过期请求、精力不足、存读档、退回原回报、松风实际挡伤及复盘、正篇回廊师父互动和重开。
- Chrome 960×600 读取原生实战的首胜存档，从回报修习松风并经过完整动作。核对存档只记一次修习和首胜，随后实打松院，第 5 拍复盘显示实际挡 3 点。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径与石桥的 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 951 个构建输入、1116 个字体码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感和玩家验收待验证。截图与日志在 `.local/qa/shu-duel-pine-followup/`。

## 2026-12-01 · 剑坪辨石

免费与正篇剑坪在布阵时可以点山石或其伴生碎石，圈出占用的实际格。穿云的直线两格之间有山石时，箭线和提示止在阻挡格。回澜则使用实际首拍事件，提示山石前能退几格。近景复盘标记这一次击退遇到的同一块山石。山石交互复用竹径的实体射线判断。[X1 本机试玩](http://127.0.0.1:18820/duel-terrain/) · [上一版剑坪](http://127.0.0.1:18820/duel-arrival/)

- 玩家验收点为在初阵选穿云剑，将砚秋摆到中间山石下方的格，再回到原起点比较两条直线。换到上侧后用回澜开打，近看第一击时确认听岚受击留在石前。
- X1 原生 960×600 免费通过 39 项、先练松风的正篇通过 133 项。核对三处山石的主体及碎石点选、布阵及换位、穿云受阻的实际首拍绕行、回澜受击时的零格击退和近景复盘。正篇核对修习、战果、原时辰与回廊师父对话及重开。
- 竹径 960×600 免费回归通过 43 项。核对三个山石仍可从表面点选，合法格可落位，随后实打、复盘及返回封面。
- Chrome 960×600 实点山石和穿云的两处站位，在上侧实打回澜并近看第一击的阻挡格，随后返回封面。浏览器和 WebGL 无报错。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径与石桥的 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 950 个构建输入、1116 个字体码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，验证使用含未提交改动的工作树。Windows 实机、实体触控、设备听感和玩家验收待验证。截图及日志在 `.local/qa/shu-duel-terrain/`。

## 2026-12-01 · 剑坪照面

第一次打开封面剑坪试招，或进入正篇切磋与复试时，听岚在实际 3D 剑坪上用原立绘和对白交代对练，由玩家选择首拍进身或守位。鼠标悬停或键盘聚焦进身、守位，用当前站位与起手试算原首拍，显示实际落脚和直刺。确认后在同一片石坪亮出六角格，可继续换位、选剑或改令。新版首次免费试招使用正篇起始距离，便于看出两种命令；再摆一局与切换上侧沿用原布阵入口。[X1 本机试玩](http://127.0.0.1:18820/duel-arrival/) · [上一版](http://127.0.0.1:18820/courtyard-contacts/)

- 玩家验收点为悬停或用 Tab 在两条命令间切换，先看进身虚线，再看守位时直刺移回原站位。选守位开打，从逐拍复盘核对第一拍。正篇可在听师父指点后直接切磋，也可先习松风再带入同一照面。
- X1 原生 960×600 免费通过 43 项，正篇直接切磋通过 97 项，先练松风通过 126 项，首胜再赴上侧复试通过 106 项。验证了悬停、键盘切换、实际站位与首拍一致、照面后落位、实战和复盘。正篇核对一时辰、首胜剑术、存读档、师父原场景选择和重开。上侧复试只计原一时辰。
- Chrome 960×600 从封面分别预看进身和守位，对照实景的落脚和受击格。实点守位进入布阵，打完并查看实战第一击，再返回封面。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径与石桥的 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web 和 Windows x86-64 导出通过。核对 948 个构建输入、1116 个字体码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感和玩家验收待验证。原生截图和日志在 `.local/qa/shu-duel-arrival/`。

## 2026-12-01 · 松院见招

免费与正篇松院在实际接触时，把失血、挡伤与退阵写在各自的受击格旁，用短线连回实际接触点。斜影一次命中多具木人时，每一格只显示自己的实际失血，落位会避开人物、名牌和同次出手的其他提示。松木栅沿用破栅标记。近景重放在实际接触时读取同一次气血变化。[X1 本机试玩](http://127.0.0.1:18820/courtyard-contacts/) · [上一版松院](http://127.0.0.1:18820/courtyard-simple/)

- 玩家验收点为用原阵斜影剑，在第 5 拍看三具木人的格旁各显示「−4」。另用基础剑式打冲阵，在第 2 拍看听岚的「−5」和实际气血 14→9，收场再近看重放同一击。
- X1 原生 960×600 免费通过 37 项。检查实际伤害、破栅、退阵、三处斜影接触格、暂停与恢复，以及逐拍复盘还原实际接触。对照暂停画面中开关提示的像素变化，确认局部标记实际绘出。
- X1 原生 960×600 正篇通过 104 项。用实际尚未学松风的续档完成试招、正式习得和再次交手，第三拍两次各挡 3 点均标到砚秋的实际受击格。原时辰、首胜结算、存读档、回廊师父对白与重开通过。
- Chrome 960×600 从封面实打冲阵，选中第 2 拍听岚受击，近景重放显示同一「−5」及接触格，随后返回封面。浏览器、WebGL 和着色器无报错。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径与石桥的 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web 和 Windows x86-64 导出通过。核对 947 个构建输入、1116 个字体码位及两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，验证使用含未提交改动的工作树。Windows 实机、实体触控、设备听感和玩家验收待验证。原生截图和日志在 `.local/qa/shu-courtyard-contacts/`。

## 2026-12-01 · 松院简阵

免费演阵与正篇松院共用简化后的布阵。照面选定分工后，默认画面显示合法六角格、当前分工以及选中弟子实际路线上的第一个动作。可从底栏交换分工，也可直接选人落位。「布阵详情」展开后才出现推演菜单、择敌、起手及两条路线的对照。收起会清掉详细标记，保留站位、分工和推演选项。实战和逐拍复盘继续读取当局事件。[X1 本机试玩](http://127.0.0.1:18820/courtyard-simple/) · [旧默认画面对照](http://127.0.0.1:18820/bridge-arches/)

- 玩家验收点为照面选择砚秋破栅、听岚走南路，轮流点两名弟子查看下一步。交换分工并落位，确认箭线随计划更新。打开路线预演，收起后直接开打，再从第 2 拍开始回看实际绕行。
- X1 原生 960×600 免费两种分工共通过 113 项、正篇通过 72 项。验证了 15 个合法格可见、实际点击落位、整组换令、完整路线推演、折叠恢复和实际南路移步的近景重放。收起详情给棋盘多留出超过 60 个逻辑像素的高度。正篇一时辰回报、保存、重开及同场景师父选择通过。
- Chrome 960×600 对照新旧默认布阵，实际点击交换分工、打开路线推演并折叠恢复。另从新封面实打冲阵，选择第 2 拍动作、近看重放并返回封面。完整对照录制的最后一次截屏超时，单独复跑实战和复盘通过，无浏览器、WebGL 或着色器报错。
- 49 组状态测试通过 3683 项。剑坪、松院、竹径与石桥共 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 945 个构建输入、1116 个字体码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，验证使用含未提交改动的工作树。Windows 实机、实体触控、设备听感和玩家验收待验证。截图和日志在 `.local/qa/shu-courtyard-simple/`。

## 2026-12-01 · 石桥拱影

正式护药与封面石桥演练共享四孔石拱。拱石、桥腹和近水为实时 3D，沿用原有 2D 手绘远岸及听岚立绘。近水与远岸水纹共用同一进度，暂停和逐拍复盘时一起定格。布阵、走位与结算使用既有棋盘。[X1 本机试玩](http://127.0.0.1:18820/bridge-arches/) · [上一版石桥对照](http://127.0.0.1:18820/courtyard-south/)

- 玩家验收点为从照面进入布阵，辨认药篓、石栏旁的可落位格与拱间水面。正式护药或免费演练选好分工，开打后从逐拍复盘选择拦路客的一次实际移步近看重放。
- X1 原生 960×600 免费通过 67 项，正篇通过 80 项。核对四孔实际贯通、全部可布阵格仍在画内、石栏旁落位、近远水纹同相暂停及实际移动重放。正篇读取近岸石栏起点，交割回街口按原一时辰结算，回听雨廊的师父对白、选择与重开通过。
- Chrome 960×600 对照两版石桥的桥腹与近水，在新场实打、进入逐拍复盘，近看并重放实际移动后返回封面。浏览器、WebGL 和着色器无报错。原生截图另核对关闭近水前后的局部像素变化。
- 49 组状态测试通过 3683 项。切磋、松院、竹径与石桥共 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 通过隔离导入、启动及 Web、Windows x86-64 导出。核对 944 个构建输入、1116 个字体码位及两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，验证使用含未提交改动的工作树。Windows 实机、实体触控、设备听感及玩家验收待验证。日志与截图在 `.local/qa/shu-bridge-arches/`。

## 2026-12-01 · 松院南路

松院石板增加磨边与细石纹，南路偏暖的磨痕以木栅南侧的实际通道为中心。站位、分工与开场的 2D 立绘沿用现有战场。战斗中的路线箭线随原事件开始呈现，弟子越过木栅所在列时写出从南路入阵。复盘选到该次移动可近看并重放，起点和落脚取自战报。[X1 本机试玩](http://127.0.0.1:18820/courtyard-south/) · [竹径地影版对照](http://127.0.0.1:18820/bamboo-ground-light/)

- 玩家验收点为进松院选择砚秋破栅、听岚走南路，切到「冲阵」再开打。第 2 拍跟着箭线看到她从南路入阵。在逐拍复盘选该次移步并重放，再反过来分工对照砚秋的路线。
- X1 原生 960×600 免费两组分工通过 67 项，正篇通过 51 项。实打确认每条箭线对应当前拍的实际弟子与走位事件，两人各自的南路移步能在近景重放到原落脚格。正篇一时辰回报、保存、重开、同场景师父对白和选择均通过。检查了回廊及周边建筑到棋盘的视线，并以同一镜头分别开关石纹取得松院与南阶的实际材质差分。
- Chrome 960×600 对照新旧松院石坪，实打「冲阵」，进入第 2 拍并近看重放听岚的实际移步。返回封面通过。浏览器、WebGL 和着色器无报错。
- 49 组状态测试通过 3683 项。切磋、松院、竹径与石桥 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 通过隔离导入、启动、Web 与 Windows x86-64 导出。核对 941 个构建输入、1116 个字体码位及两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，验证使用含未提交改动的工作树。Windows 实机、实体触控、设备听感及玩家验收待验证。日志、截图和材质差分在 `.local/qa/shu-courtyard-south/`。

## 2026-12-01 · 竹径地影

竹径原土路增加细碎石与沿出入口走向变浅的辙痕。暖色斜光与环境色区分山石受光面及阴面。两名弟子、两具木人、药篓和三处阻挡山石的影子在渲染时从模型变换直接投到地面。阵营色环与六角格仍随原布阵规则展示。照面沿用听岚的 2D 立绘与原对白。[X1 本机试玩](http://127.0.0.1:18820/bamboo-ground-light/) · [键盘布阵对照](http://127.0.0.1:18820/formation-keyboard/)

- 玩家验收点为选「摆左下位」，把听岚移到左上青格，用回澜剑开打，观察第 2 拍木人被推过两格。在逐拍复盘选该次出手，近看并重放。
- X1 原生 960×600 免费通过 42 项，正篇通过 46 项。检查了八处投影与光向、初始照面、回澜剑实际推退途中的影子、近景复盘、返听雨廊的同场景师父选择及重开。正篇仍为实际紧结后的 4/12 和一时辰回报。另从同一画面分别关闭柔影和土路细节，对照局部 RGB 像素，确认两项材质在实际渲染中可见。
- Chrome 960×600 在新旧试玩页打开同一竹径照面并对照地面，实点布阵、打完回澜、选第 2 拍的击退、近看重放并返回封面。浏览器、WebGL 和着色器无报错。
- 49 组状态测试通过 3683 项。切磋、松院、竹径与石桥 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 通过隔离导入、启动与 Web、Windows x86-64 导出。核对 939 个构建输入、1116 个字体码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，验证使用含未提交改动的工作树。Windows 实机、实体触控、设备听感及玩家验收待验证。日志、截图及渲染差分在 `.local/qa/shu-bamboo-ground-light/`。

## 2026-12-01 · 键盘布阵

竹径、剑坪、松院和石桥共用键盘落位。Tab 进棋盘，金框从选中弟子的当前格开始。方向键按场地在屏幕上的方向选择合法格，双人阵可用 1 或 2 选人，回车落位，落到另一名弟子脚下即交换。按 End 聚焦开打，再按回车确认。Tab 离开棋盘时收起金框。开场对白、实战和复盘的键盘焦点留在各自的操作上。[X1 本机试玩](http://127.0.0.1:18820/formation-keyboard/) · [竹径换令对照](http://127.0.0.1:18820/bamboo-rehearsal/)

- 玩家验收点为从封面进竹径，选择守篓后按 Tab 直到出现棋盘金框。按 2 选听岚，用方向键移到砚秋格，回车交换。再移到空青格落位，按 End 选中开打，再按回车。收场的逐拍复盘应显示按键摆出的开局。
- X1 原生 960×600 四处免费战场共通过 100 项，正篇竹径通过 47 项。四张实测棋盘的合法格分别为竹径 18、剑坪 18、松院 15、石桥 18，从每个合法格都可到达其余合法格。实点检查开场、光标与鼠标来回切换、空格落位、同伴交换、End 选中开打、实战开局和复盘。正篇核对紧结 4/12、一时辰回报、同场景师父互动及重开。
- Chrome 960×600 在竹径实测 Tab 进棋盘、1/2 选人、方向键选格、回车换位与落位，按 End 聚焦再确认开战。实打、复盘和返回封面通过。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项。切磋、松院、竹径与石桥 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 通过隔离导入、启动、Web 与 Windows x86-64 导出。核对 936 个构建输入、1116 个字体码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，验证使用含未提交改动的工作树。Windows 实机、实体键盘与触控设备、设备听感及玩家验收待验证。日志与截图在 `.local/qa/shu-formation-keyboard/`。

## 2026-12-01 · 竹径换令

守篓收场可直达药篓失守的一击，守成但受损则直达首次实际损伤。点「换守篓」或「换迎敌」，用当场阵形、砚秋起手与已学武艺打另一场。收场比较两次实际耐久，定位到首次不同的那一拍，可分别打开两场复盘。对应一侧当拍无耐久变化时，查看该拍末的阵形。免费演练结束后回原收场，正篇始终按原战收下回报。[X1 本机试玩](http://127.0.0.1:18820/bamboo-rehearsal/) · [竹径照面对照](http://127.0.0.1:18820/bamboo-arrival/)

- 玩家验收点为从封面选迎敌后用预设阵形开打。看药篓失守的一击，再换守篓实打。两张按钮都可跳到各自战报中的首次耐久分歧。关闭复盘回到对照，关闭对照回到第一次交手的原收场。
- X1 原生 960×600 免费通过 64 项，正篇通过 81 项。免费原战迎敌 0/12，换守篓 12/12，第 5 拍出现首次耐久差异。正篇用学过紧结的回山实档，迎敌与守篓分别实打 4/12 和 0/12，第 4 拍出现首次差异。逐局检查原开局、实际受损或失守、两场定位和回原收场，也核对中途退出演练、演练期间存档字节、原战一时辰回报、回廊师父互动及重开。
- Chrome 960×600 从封面实际打完迎敌和守篓两场，实点失守、对照中的两场复盘、回原收场和返回封面。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，切磋、松院、竹径和石桥 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 通过隔离导入、启动与 Web、Windows x86-64 导出。核对 935 个构建输入、1113 个字体码位及两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，验证使用含未提交改动的工作树。Windows 实机、实体触控、设备听感及玩家验收待验证。日志、截图与导出收据在 `.local/qa/shu-bamboo-rehearsal/`。

## 2026-12-01 · 竹径照面

竹径免费守篓和正篇试剑开场在同一个 3D 场地显示听岚的 2D 立绘与分工问句。鼠标停在选项或使用键盘换焦点时，按当前阵形、剑式和选项试算首拍。金边标药篓，金色箭头标木人实际取篓的来路，青色箭头或脚下轮廓标听岚移步或留守。两种选项若经过同一格，会在场边标出各自目标。选定后原地亮格，可继续换位、选起手和改令。台词随主线资源打包。[X1 本机试玩](http://127.0.0.1:18820/bamboo-arrival/) · [竹径石阶对照](http://127.0.0.1:18820/bamboo-terrain/) · [对白来源](../trunk/bamboo-trial-exchange.json)

- 玩家验收点为从封面打开免费守篓，比较听岚出迎与篓边留守。确认后察看布阵里的当前分工，开始演阵，再用逐拍复盘核对听岚本局第一步。免费换阵和重摆直接回到布阵。
- X1 原生 960×600 免费通过 42 项、正篇通过 58 项。键盘和鼠标预看两种命令，核对预演时站位、命令与养成进度，确认后用同一场景实战。免费首拍复盘和预测事件一致，重摆保留分工，离场不产生存档。正篇核对同一首步对应不同目标、紧结 4/12 收场、实际修复复盘、一时辰回报、回廊师父互动及重开。
- Chrome 960×600 对照上一版，实测键盘与鼠标预演、选择迎敌、亮格、自动打完、复盘、按原阵重摆及返回封面。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，切磋、松院、竹径和石桥 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 通过隔离导入、启动、Web 与 Windows x86-64 导出。核对 933 个构建输入、1113 个字体码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，验证使用含未提交改动的工作树。Windows 实机、实体触控、设备听感和玩家验收待验证。日志和截图在 `.local/qa/shu-bamboo-arrival/`。

## 2026-12-01 · 竹径石阶

这轮用旧模板分工对照用户给的三张战斗画面。后山演阵验证布阵换位与自动交手，松门剑坪验证斜俯视 3D 场地与 2D 立绘，松院破栅验证地形与命中对应到同一实际格。竹径的西侧加了八级场外石阶，阶脚和右侧竹间土路都接入棋盘下的空地。三块山石各占一处原有阻挡格。布阵时点击石面会用琥珀色圈出实际阻挡格，并在场地左上显示「山石 · 不可落位」。[X1 本机试玩](http://127.0.0.1:18820/bamboo-terrain/) · [竹径简阵对照](http://127.0.0.1:18820/bamboo-details/)

- 玩家验收点为从封面进「竹径守篓 · 免费」，点右侧山石，能认出被圈的阻挡格。再点青格落位，确认提示收起，实打一局并从复盘辨认同一场地。
- X1 原生 960×600 通过免费 42 项、正篇 64 项。逐个点击三个凸起山石的顶面，核对它们的实际格位和全部 18 个可落位格。免费实打、复盘及返回封面通过。正篇用原学扣绳的进度检查 4/12 收场、实际修复重放、一时辰回报、返听雨廊师父互动与重开。
- Chrome 960×600 对照两版竹径，实点山石核对阻挡轮廓与左上提示，落位后清除标记。实打、逐拍复盘和返回封面通过。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项。切磋、松院、竹径和石桥 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动和 Web、Windows x86-64 导出通过。核对 930 个构建输入、1113 个字体码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感和玩家试玩待验证。截图与日志在 `.local/qa/shu-bamboo-terrain/`。

## 2026-12-01 · 竹径简阵

竹径默认显示剑式、听岚两条命令与各自预计守篓耐久。打开「布阵详情」可看首击、命令分歧及已学招式的试算。顶部普通预演独立保留，收起详情可回到先前选拍及当前阵形。重新布阵时保留本局实际命令和剑式，详情默认收起。[X1 本机试玩](http://127.0.0.1:18820/bamboo-details/) · [扣绳返山对照](http://127.0.0.1:18820/knot-return/)

- 玩家验收点为封面竹径守篓进入左下位，选守篓与首拍预演，打开详情看首击。收起详情后首拍预演和原布阵仍在，可直接开打、按原阵重摆和返回封面。
- 正篇同样可收起详情直接落位。展开后可按当前阵形查看松风与紧结。两种布局都完整显示全部可落位格。旧竹径从默认来路切到指定拍时，清空来路使用正确的类型，免于保留旧提示。
- X1 原生 960×600 免费演练通过 54 项，正篇通过 65 项。免费验证切令、先选普通预演再看首击、收起恢复、实打、原阵重摆和回封面。正篇用原扣绳实档摆阵，详情展开时棋盘高 591 逻辑像素，收起后 693；共 18 个可落位格，两种布局均在画内。第三拍实际紧结、收场 4/12、回看、一时辰回执、返廊原师父选择与重开通过。
- Chrome 960×600 从封面实点左下位与守篓，切到首拍预演、展开详情、看首击并收起恢复。实打后重摆并回到原封面。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项。切磋、松院、竹径和石桥 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动以及 Web 和 Windows x86-64 导出通过。核对 928 个构建输入、1113 个字体码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感和玩家试玩待验证。截图和日志在 `.local/qa/shu-bamboo-details/`。

## 2026-12-01 · 扣绳返山

在申时走原空匾差事，跟罗松年学扣绳，回报可直接沿石阶返山。进入竹径后按相同站位、起手和听岚命令试算已学与未学紧结的收场药篓耐久。收场的「看紧结」定位到本场首次实际修复，可用原场景近看和重放。[X1 本机试玩](http://127.0.0.1:18820/knot-return/) · [剑坪与药铺对照](http://127.0.0.1:18820/duel-town-route/)

- 验收点为在竹径把砚秋摆在 `(1, 2)`、听岚摆在 `(1, 4)`，选基础剑式和迎敌。布阵看到紧结可让收场由 0/12 到 4/12。实打后跳到第三拍，重放砚秋将药篓由 6 修到 10 的动作。
- 未学对照以原棋盘试算，只去掉砚秋的修复招式，与实际布阵独立。空匾、扣绳、返山和正式试剑仍由原会话结算。接匾、走路、查看预演和复盘沿用原免时行为。新增内容为场景入口、回报衔接、试算与复盘入口，素材和对白来源沿用现有版。
- X1 原生 960×600 从新的正篇存档实走听教、练松风、首胜、申时接匾、学扣绳、沿石阶返山并实打竹径，通过 109 项。核对布阵、第三拍真实修复、4/12 收场、近看、同一修复重放、正式一时辰回报、正常存读和重开。封面演练没有本局正式习得的紧结对照。
- Chrome 960×600 读取同一趟返山实档，重新选剑摆阵、打开紧结预演、实打并直达实际修复。浏览器存档记录修复 4 点、收场 4/12 和正式用时一时辰。浏览器与 WebGL 无报错。
- 49 组状态测试共 3683 项通过，切磋、松院、竹径和石桥 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 927 个构建输入、1113 个字库码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感和玩家试玩待验证。截图和日志在 `.local/qa/shu-knot-return/`。

## 2026-12-01 · 剑坪与药铺

首趟后山抵达回报并列显示直接切磋和先练松风再切磋后的到镇时辰。随叶知闲调息后，前一条预计午时到，仍可验货。后一条预计申时到，药铺已经收簿。首次切磋收场可直接返廊，回廊抵达后仍由玩家选择是否下山。[X1 本机试玩](http://127.0.0.1:18820/duel-town-route/) · [听教赴剑坪对照](http://127.0.0.1:18820/first-duel-route/)

- 玩家验收点为用同一个调息选项从听雨廊出发，各走一回切磋路线。到镇都实际走到苏阿禾处，午时打开验货选择，申时打开空匾选择。
- 后山预报沿用养成时钟及原收货窗口。切磋胜负仍由战斗处理，收场回报按实际状态预估返廊后到镇的时辰。返廊与下山是两次原有行动，可读回廊回报继续出发。首胜仍可转进木人阵。
- X1 原生 960×600 从同一个师父调息选择实走两条路线。直接切磋午时到镇，实地完成逐匾复核，通过 90 项。先练松风再战在申时到镇，实际接空匾、走到罗松年并学扣绳，通过 97 项。两条均核对首胜、回廊存读、无行程缓存时继续下山、真实走路、返山与重开。
- 原生首次主动收剑仍按原规则结算一时辰，回报可继续返廊下山，到镇后可正常返山，通过 50 项。Chrome 从新开局实打首胜，返廊保存并刷新后继续午时下山，实际走到苏阿禾处逐匾复核。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，切磋、松院、竹径和石桥 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 与 Windows x86-64 导出通过，核对 926 个构建输入、1113 个字库码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图及日志在 `.local/qa/shu-duel-town-route/`。

## 2026-12-01 · 听教赴剑坪

完成「慢半步」师父对话后，可在同场景回报里点「前往后山」。原抵达回报下方并排显示「与听岚切磋 · 1时辰」和「练松风剑 · 1时辰 · 22精力」。松风剑首次修习回报仍可预看竹径，同时可进入正式切磋，直接选中已习得的松风剑。[X1 本机试玩](http://127.0.0.1:18820/first-duel-route/) · [剑坪过招对照](http://127.0.0.1:18820/duel-exchange/)

- 玩家验收点为新开局听完叶知闲指点，不滚动右侧行动栏即可进入两个选择。直接切磋只带基础剑式，先练则完成原动作后带松风剑。两条路线都能在正式棋盘开打、回看第一击并收下首胜回报。
- 回报按钮读取 EngineSession 的原可用行动。换回报、存读档、重复点击、精力不足等情况仍走原状态校验。资源、功课动画、师父调息加成和首次切磋奖赏沿用原规则。第一次松风修习回报仍给出竹径守篓、回廊下山与继续修行的原选择。
- 改动位于 `duel_formation_session.gd` 的原行动衔接、`duel_formation_mode_view.gd` 的回报布局以及 v225 试玩入口。素材和原对白来源沿用现有包。
- X1 原生 960×600 直接切磋通过 79 项，调息后先练松风通过 108 项。两条路线都实打首胜、回看第一击并核对回报。先练路线核对修习动作、精力 −22、剑术 +10、调息修为 +6，进入正式布阵实际选中松风剑。也核对了抵达存读、同场景返廊复命与重开。
- Chrome 960×600 从新开局走师父对白、后山抵达、直接切磋和首击复盘。正式浏览器存档记录首胜耗一时辰、剑术 +6。浏览器与 WebGL 无报错。状态边界检查另通过 8 项，包括 21 精力时的修习拒绝和过期回报操作。
- 49 组状态测试通过 3683 项，切磋、松院、竹径和石桥 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 与 Windows x86-64 导出通过，核对 925 个构建输入、1113 个字库码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图及日志在 `.local/qa/shu-first-duel-route/`。

## 2026-12-01 · 剑坪过招

封面剑坪试招与正篇剑坪切磋共用松门剑坪。右上角在出剑时显示拍数、出手者、招名与指向，接触时再更新目标实际气血与挡伤。场内原有来势和接触落格保留。收场可从「回看首次交手」直达第一击，使用逐拍复盘原有的慢放和近看。[X1 本机试玩](http://127.0.0.1:18820/duel-exchange/) · [竹径验松风](http://127.0.0.1:18820/bamboo-pine/)

- 玩家验收点为在封面进「剑坪试招 · 免费」，以一倍速使用默认松风剑。砚秋起手时看听岚仍为满血，听岚还手后看砚秋气血由 16 变为 13、守势挡 3 点。收场可选中第一击并重放，回到收场后仍可按原阵再试或返回封面。
- 提示从实际演出发出的出手和接触事件读取，复盘从本局实际拍数与动作中选中第一击。正篇首胜按原养成规则结算，再接松院和听雨廊。正篇回执沿用现有格式。
- X1 原生 960×600 免费试招通过 51 项，包括暂停核对提示、实际挡伤、提示与顶部控件排版、首击慢放、近看、重新布阵与返回封面。正篇通过 61 项，包括开场同场景师父对白、首胜、逐拍复盘、结算一时辰与剑术 +6、存读、练剑后返廊复命及新开局。
- Chrome 960×600 从封面实点开始并截到起手和实际挡伤。收场直达第一击，可点慢放再返回原封面。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项，切磋、松院、竹径和石桥 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 与 Windows x86-64 导出通过，核对 924 个构建输入、1113 个字库码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图与日志在 `.local/qa/shu-duel-exchange/`。

## 2026-12-01 · 竹径验松风

练成松风剑后，竹径布阵按当前站位与听岚命令并列试算基础剑式和松风剑。两项各自显示预计砚秋气血与药篓耐久，可直接选用为起手。松风实打挡伤后，收场可直达首个实际挡伤动作。页首先显示收场短句，完整战报留在行动回报内。[X1 本机试玩](http://127.0.0.1:18820/bamboo-pine/) · [松院续学](http://127.0.0.1:18820/wooden-winning-pine/)

- 玩家验收点为在第一套松风剑的练剑回报开始后山试剑。砚秋站 `(3, 0)`、听岚站 `(2, 1)`，命令选「迎敌」时，基础剑式预计砚秋余 8、松风剑余 11，药篓均余 12/12。切换听岚命令时两式同时重算。正式松风交手结束后可回看第三拍实际挡下的 3 点伤害。
- 复用第一套剑式的免费布阵入口、竹径六角格交手和同一个养成会话。取消布阵回到原练剑回报。选定开打后，竹径正式收场耗一时辰，再由原行动返听雨廊复命并下山。
- X1 原生 960×600 从实际松院首胜档复试、正式修习、取消与重开竹径、实打松风、回看挡伤、检查收场排版、复命、入镇与重开，通过 87 项。用同一修习回报选择基础剑式实打，气血与药篓耐久均对上预计，通过 41 项。
- Chrome 960×600 读取实际修习回报，拖动两人、切换两种起手、实打松风并回看挡伤。正式存档回报记下松风剑、挡伤 3 点、药篓 12/12 与消耗一时辰。浏览器与 WebGL 无报错。
- 49 组状态测试通过 3683 项。切磋、松院、竹径和石桥的 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动与 Web、Windows x86-64 导出通过，核对 923 个构建输入、1113 个字库码位和两版 14 个本机 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感与玩家试玩待验证。截图和日志在 `.local/qa/shu-bamboo-pine/`。

## 2026-12-01 · 松院续学

当正篇松院首胜有一人退阵且尚未习松风剑，从同一战报重算原阵，只换松风剑。守势实际挡伤且两人都能留阵破阵时，首胜回报显示「同阵试松风剑 · 免费」。试招可随时返回首胜回报。同阵实打挡伤并两人留阵后，可主动收下首胜回报，再翻看原剑谱。存档沿用原首胜战报和功课回执。[X1 本机试玩](http://127.0.0.1:18820/wooden-winning-pine/) · [松院验阵对照](http://127.0.0.1:18820/courtyard-trial-compare/)

- 玩家验收点为用基础剑式正式冲阵，让砚秋走南路且站 `(2, 3)`，听岚在 `(2, 4)` 破栅。原首胜第八拍收场，砚秋退阵。该回报可用松风在同阵免费实打，对照两场气血，重放第三拍实际挡伤，再决定是否修习。
- 复用后山 `back_mountain` 的 `pine_wind` 功课与原松风剑页。翻阅、试招与关闭免费。功课依原 `EngineSession` 规则结算一时辰、减 22 精力、加 10 剑术。学习后可通过原行动返听雨廊，继续叶知闲复命。剑式原稿 SHA256 为 `1f94b2a420a15821e85d8c142c333e20f033ba65f79dd1322c8d2ebcd46b64c4`。[原剑式资料](../games/shu_delivery_followup/swordbook_training.json)
- X1 原生 960×600 已实打首次破阵、读回首胜、开关试招、同阵挡伤、并排复盘、翻谱修习、再次存读、同场景师父对话与重开，98 项通过。两次挡伤各 3 点，免费试招第七拍破阵，砚秋余 3 点、听岚余 5 点。斜影剑原败阵回路和首伤复盘回归通过 118 项。
- Chrome 960×600 读取实际首胜存档，核对返回原回报、再次进入、实打松风及翻到原剑谱。退出剑谱后保存的时辰、精力、成长及行动次数与首胜档一致，浏览器及 WebGL 无报错。
- 实测已习松风和已收下首胜回报时入口收起，v221 可读取本轮实打首胜文件及重建原战报。49 组状态测试共通过 3683 项，核对切磋、松院、竹径和石桥的 6950 种结算逐字节一致。
- Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 922 个构建输入、1113 个字库码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感与玩家试玩待验证。截图与日志在 `.local/qa/shu-pine-remedy/`。

## 2026-12-01 · 松院验阵

收场显示实际第一次扣气血的拍数、角色与剩余气血，通过「回看首伤」直达原交手格。若开打沿用最后一次拖动确认的布阵，同时给出拖动前的开局推算。免费演阵可选「照原阵实打」，用拖动前的完整开局再打一场。原阵结束后，两场实际首伤和结局并排显示，既有对照复盘可看每一拍。[X1 本机试玩](http://127.0.0.1:18820/courtyard-trial-compare/) · [松院试落对照](http://127.0.0.1:18820/courtyard-drag-preview/)

- 玩家验收点为在冲阵实打砚秋与听岚的同格交换，从收场回看第四拍，再照原阵打一次。只换站位的实测中，换位后第四拍砚秋气血 16→12，最终到时。原阵第二拍听岚气血 14→9，最终破阵。
- 拖动前的开局和两场免费演阵的记录保留在本次演阵中。正式场沿用原时辰、回报及存档。取消拖动或后续更改分工、招式及站位时，实战首伤继续取本局事件。
- X1 原生 960×600 两局实打与对照复盘共通过 66 项。实测点击首伤直达原招、关闭后回到该按钮、恢复原阵、再开打以及切换两局复盘。改分工后开打的 28 项检查通过，收场只显示实际受击。正篇 118 项通过，包含同场景师父对白、拖动取消、正式首伤复盘、收取回报、存读档与重开。
- Chrome 960×600 通过实际换位、两次开打、从收场进入和关闭首伤复盘，以及两局收场对照。浏览器与 WebGL 无报错。1680 种候选落位与实际事件一致，其中 265 种在第四拍后第一次失血，25 种全局无人失血。X1 另实打全程无人失血的冲阵，通过 17 项，收场明确显示本局无人失血。截图与日志在 `.local/qa/shu-courtyard-trial-compare/`。
- 49 组状态测试共通过 3683 项。核对切磋、松院、竹径和石桥共 6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 921 个构建输入、1113 个字库码位与新旧试玩的 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感与玩家试玩待验证。

## 2026-12-01 · 松院试落

木人阵布阵可按住弟子拖到合法落位格，查看原阵与试落后前四拍的首次失血。两行提示使用实际出手者、受击者与气血，候选受击格和来势同步标在六角格上。同伴占位时，用两人交换后的站法试算。移过木栅等无效格或按 Esc 取消时恢复原阵提示，合法落位在松手时应用。[X1 本机试玩](http://127.0.0.1:18820/courtyard-drag-preview/) · [松院指路对照](http://127.0.0.1:18820/courtyard-route-dialogue/)

- 玩家验收点为从封面的免费木人演阵选砚秋破栅、听岚绕南路，切到冲阵。原阵第二拍中阵木人击中听岚，气血 14→9。把砚秋拖到听岚格上试交换，可见第四拍冲阵木人击中砚秋，气血 16→12。松手后在同一阵形实打并查看第四拍。
- X1 原生 960×600 免费实打通过 34 项，正篇通过 114 项。核对空格、同伴格、越过无效格、Esc 取消、模拟触屏取消以及复盘中的实战事件。原师父对白、胜负结算、练剑、复命、存读档与重开均通过。Chrome 实测无效落点、取消和松手交换，浏览器与 WebGL 无报错。
- 1680 种候选落位与实际四拍事件一致，覆盖 120 种换位及 290 种前四拍无人失血的开局。49 组状态测试共 3683 项通过，另核对 6950 种切磋、松院、竹径与石桥结算逐字节一致。
- Godot 4.7.2 Compatibility 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 920 个构建输入、1113 个字库码位和两版 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触屏及设备听感待验证。截图和日志在 `.local/qa/shu-courtyard-drag-preview/`。

## 2026-12-01 · 松院指路

听岚在斜俯视松院的原对白中提到两条路时，按松木栅和南路的实际格位写出执行者，砚秋和听岚分别用青色和金色。鼠标停在分工按钮或按 Tab 换焦点时，用当前棋盘试算开局前三拍的对应路线。箭头贴在 3D 石坪上，虚线标移动，实线标击栅，人物和木栅按场景深度遮挡箭头。确认后同一场地显示六角格，正式和免费入阵共用这段提示。[X1 本机试玩](http://127.0.0.1:18820/courtyard-route-dialogue/) · [松院留报对照](http://127.0.0.1:18820/wooden-replay-archive/)

- 玩家验收点为在照面换一次分工，从实际木栅和院边南路读出两人任务，再点选一组进布阵。打完后到第二拍逐拍复盘，看实际破栅者是否符合起手计划。
- 确认前用当前棋盘的副本试算。点选后进入原布阵流程，战果和时辰由正式交手结算。
- 两组免费实打沿用相同站位和剑式。砚秋破栅的一组获胜，听岚破栅的一组打平，两组都在第二拍由所选角色破栅。正篇实测从师父对话到正式破阵、败后修习斜影剑、复战获胜、存读档、回听雨廊复命与重开。
- X1 原生 960×600 的两组实打和正篇分别通过 76 项及 113 项。Chrome 960×600 核对悬停、鼠标留在原按钮时按 Tab、点击布阵和退出免费演阵，浏览器与 WebGL 无报错。核对了 919 个构建输入、1113 个字库码位及新旧试玩 14 个 HTTP 文件。日志和截图位于 `.local/qa/shu-courtyard-route-dialogue/`。
- 49 组状态测试共通过 3683 项，切磋、松院、竹径及石桥共 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 与 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感与玩家试玩待验证。

## 2026-12-01 · 松院留报

从正式松院首胜回报或听雨廊进入本局的 3D 逐拍复盘。战果随回报保存原阵形、走法、剑式、目标、接应与当时的修习状态，用实际逐拍记录的 SHA256 校验重建结果。玩家可在原六角格上回看出手、受击与落点。打开、切拍及返回均沿用当前正篇进度和时辰。[X1 本机试玩](http://127.0.0.1:18820/wooden-replay-archive/)

- 玩家验收点为实际完成一次正式破阵，从回报翻看一拍，存读档后回听雨廊重看同一拍，接着与师父对话。对照松风剑第三拍可看到砚秋两次各挡 3 点的真实接触。
- X1 原生 960×600 从旧切磋存档实打免费试招、修习和正式冲阵，全路线通过 181 项。核对首胜回报、听雨廊、同一拍两次挡伤、存读档、师父复命和重开。最终导出源码用同一对存档分别复核两个入口，各通过 26 项，实测接触重放和关闭后返回原场景与按钮焦点。
- Chrome 960×600 在最终 Web 包分别读取实打首胜与复命后的存档，用鼠标打开两个入口、选第三拍挡伤、退出并重新保存。复存的正篇状态与原存档一致，浏览器与 WebGL 无报错。
- 战报只从本候选产生的正式首胜开始收录。已在旧版破阵的进度可正常读取，原文字回报和复命照常可用。写入新战报的存档需由本候选读取。玩家仍可从封面试用免费木人演阵及本局复盘。
- 49 组状态测试共通过 3683 项。切磋、松院、竹径与石桥共 6950 种结算逐字节一致。另有 17 项检查实际斜影剑原阵、旧版首胜存档和不匹配的战报摘要。
- Godot 4.7.2 Compatibility 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 918 个构建输入、1113 个字库码位和新旧试玩 14 个 HTTP 文件。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Windows 实机、实体触控、设备听感与玩家试玩待验证。日志在 `.local/qa/shu-wooden-replay-archive/`。

## 2026-12-01 · 砚秋战衣

用仓库内原画服饰候选作为砚秋的战斗模型。对照原创江砚秋立绘，将躯干与分片衣摆调成蓝色，保留米白袖和浅蓝发带，深棕发使用原网格和纹样。松院、剑坪、石桥与竹径通过同一 3D 战斗入口取用该模型。旧样衣、原画、已验收的后山练剑图集继续由各自的既有入口使用。配色、SHA256、作者、许可与再生步骤见[素材来源](../assets/art/jiang_battle_costume/source.json)。[X1 本机试玩](http://127.0.0.1:18820/jiang-costume/) · [上一版对照](http://127.0.0.1:18820/courtyard-exchange-readout/)

- 玩家验收点为从封面进入松院，先在同一场照面认出砚秋和听岚，再看选择砚秋破栅时的出剑与衣摆。收场后在复盘选第二拍破栅并近看，也可从正篇的松风试招看第三拍挡伤。
- 离线核对基版、原画服饰候选和战斗袍的 31 根骨骼、93 条动画轨道、绑定矩阵及剑身坐标逐字节一致。本次调色衍生与原画服饰候选的几何、法线、UV、权重和原贴图一致。Web 游戏包较上一版增加约 3.2 MiB。
- X1 原生 1152×720 的松院一倍速破栅、近看、复盘及重摆通过 151 项，同阵战斗记录与松院来招逐字节一致。封面四处免费演练的加载和退出另通过 25 项，四场均实例化战斗袍及原出剑、守势动作。960×600 正篇从旧切磋首胜档续玩，通过 97 项，实测新袍的松风守势、正式破阵、存读档、师父对白和重开。
- Chrome 1152×720 从封面进入松院，核对同一照面镜头中新袍和发带的可见差异，实打后打开逐拍复盘并返回封面。浏览器和 WebGL 无报错。
- 49 组状态测试通过 3683 项。切磋、松院、竹径与石桥共 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 与 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。核对 916 个构建输入、1113 个字库码位及新旧试玩 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图和日志在 `.local/qa/shu-jiang-costume/`。

## 2026-12-01 · 松院来招

松院实战右上角从三条交手记录换成两行提示。上行读出手者、招式和拍数，下行读出手目标、实际气血、挡伤、破栅或落定后的击退。木轮蓄势与金色锁格同步，下一拍按实际命中、冲空或截势提示。换倍速与暂停沿用原交手时序。正篇和免费演阵共用这套提示，收场及逐拍复盘继续显示本局的原始记录。[X1 本机试玩](http://127.0.0.1:18820/courtyard-exchange-readout/) · [松影入院对照](http://127.0.0.1:18820/pine-shadows/)

- 玩家验收点为同一阵形用一倍速开打。看第二拍砚秋对准松木栅，接触后才显示 `6 → 0` 与破栅；随后木人蓄势在地面圈格，下一拍实际命中后看到听岚 `9 → 5`。用松风的阵形可核对第三拍两次各挡 3 点，停在复盘还能看原受击格。
- X1 原生 1152×720 默认冲阵通过 145 项。核对起手时木栅仍为 6 点、接触后才扣到 0，暂停切速保留来招提示，木轮锁格与命中共用同一受击格，右上提示收场时退出。复盘和重摆后可回到原流程。与松影入院的同阵逐拍记录逐字节一致。
- X1 原生另外实打换位冲空和回澜截势。冲空时确认原锁格为空且未扣气血，回澜截势时先显示落定的击退，再显示木轮收势。960×600 正篇通过 96 项，核对第三拍两次各挡 3 点和对应出手者，以及正常练剑扣费、破阵回报、存读档、师父对话与重开。
- Chrome 1152×720 从封面实打冲阵，实景连线与右上提示同时显示第二拍中阵扫击。暂停切换倍速时同一块提示的画面一致，随后打完、打开逐拍复盘并返回封面。浏览器及 WebGL 无报错。
- 49 组状态测试共通过 3683 项。切磋、松院、竹径与石桥共 6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 与 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。核对 912 个构建输入、1113 个字库码位及新旧试玩的 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图和日志在 `.local/qa/shu-exchange-readout/`。

## 2026-12-01 · 松影入院

松院原有五株松树改用分叉枝干和成簇针叶。针叶按树合批，用实时侧光把树冠投影落到石坪边缘。石板保留原纹理和拼缝，压低材质里的宽泛暗斑，部署格、速度显示、锁格和复盘由原交手逻辑绘制。松院照面、免费演阵与正篇使用同一场景。针叶为程序化网格，测试时用同一镜头比较旧版、新版和临时关闭松影的新版。[X1 本机试玩](http://127.0.0.1:18820/pine-shadows/) · [上一版对照](http://127.0.0.1:18820/pine-lesson/)

- 玩家验收点为封面进木人演阵，选砚秋破栅、听岚走南路，切到冲阵且用一倍速开打。注意西南侧松影从树根延进石坪，青色部署格在人脚边可读。第二拍锁格与第三拍命中仍落在 `(4, 4)`，收场可回看同一格。
- X1 原生 1152×720 新版通过 137 项，上一版对照通过 129 项。两版用同一阵形实打并核对锁格、接触、气血变化与胜负，战斗记录逐字节一致。用真实相机、三角面和逐格视线核对照面、实战和复盘的人物头脚与棋格角点。同镜头关闭五株针叶的投影后，西南侧石坪裁区中有 18562 像素的平均 RGB 亮度上升至少 8 级。
- X1 原生 960×600 正篇从早期切磋首胜档续玩，通过 85 项。实测免费演阵、练剑、松院布阵取消与重进、正式破阵、存读档、听雨廊师父对话及重开。
- Chrome 1152×720 从两版封面向同一阵形实点布阵，核对同一镜头下的松枝。新版打完冲阵、进入逐拍复盘并回到封面，浏览器和 WebGL 无报错。
- 49 组状态测试共通过 3683 项。切磋、松院、竹径与石桥共 6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 与 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。核对 910 个构建输入、1113 个字库码位及新旧试玩的 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图和日志在 `.local/qa/shu-pine-shadows/`。

## 2026-12-01 · 松风入谱

在正篇后山，免费冲阵以松风剑实打挡伤并两人留阵时，可记下这局阵谱并翻到松风剑。入口要求首次后山切磋已胜、尚未学松风且正式木人阵未破。翻谱不花时辰与精力，修习使用原 `pine_wind` 动作及演出。练剑回报带实打的站位、分工和起手进入正式冲阵。开打前退出回到练剑回报，实打收场进入原首胜回报。阵谱沿用本次打开游戏的当前角色，修习和战果按原规则存档。[X1 本机试玩](http://127.0.0.1:18820/pine-lesson/) · [只看免费试招](http://127.0.0.1:18820/south-form/)

- 玩家验收点为在冲阵放砚秋于 `(2, 3)`、听岚于 `(2, 4)`，并选听岚破栅。基础剑式八拍破阵后砚秋退阵。免费借松风实打第三拍挡伤两次，每次 3 点，第七拍破阵，两人余 3 和 5 点气血。翻谱后自由决定是否修习。修习花一个时辰和 22 点精力，剑术加 10。用同阵正式打赢时另结算一个时辰，修为加 8。
- X1 原生从旧版真实切磋首胜档续玩，1152×720 通过 81 项、960×600 通过 85 项。实点免费演阵、练剑、取消布阵并回同一练剑回报、正式破阵、原存读档、听雨廊师父对话与选择、重开；小窗另验证翻谱后合上不扣资源。过期的练剑回报无法重复发起正式入阵。
- Chrome 1152×720 从同一旧档实打两场免费演阵、翻谱练剑、进正式布阵后取消并重进，再实际破阵。读回两次正常存档，核对修习一次与一次正式首胜的时辰、精力、剑术、修为及守势记录。浏览器与 WebGL 无报错。
- 49 组状态测试共通过 3683 项。切磋、松院、竹径与石桥共 6950 种旧战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 与 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。核对 908 个构建输入、1113 个字库码位及新旧试玩的 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图与日志在 `.local/qa/shu-pine-lesson/`。

## 2026-12-01 · 松风留阵

免费松院演阵实战从南路入阵、已经破阵但只有一人留阵时，按原阵形试算松风剑。若只换起手就能破阵且两人留阵，收场提供「同阵试松风剑 · 免费」和预计气血。试招可在战前比较基础剑式、松风剑的收场。正式与免费松院若实际用松风进入守势并挡伤，收场可直达该次受击，脚下标出本次挡伤。[X1 本机试玩](http://127.0.0.1:18820/south-form/) · [南路试摆对照](http://127.0.0.1:18820/courtyard-south-step/)

- 玩家验收点是在冲阵保持砚秋 `(2, 3)`、听岚 `(2, 4)` 和听岚破栅。基础剑式八拍破阵、砚秋退阵，听岚余 5；松风剑第三拍两次各挡 3 点，第七拍破阵，砚秋余 3、听岚余 5。
- X1 原生免费演阵 1152×720 与 960×600 各通过 160 项。走完原阵受阻、南路试摆、原阵式破阵、同阵借松风剑、两局对照和实际守势受击。免费演练前后的正篇状态一致。
- Chrome 手动摆成同一阵形，先以基础剑式实打，再借松风剑实打，收场直达实际挡招。核对复盘的气血和挡伤，并确认返回封面后没有新增正篇存档。浏览器与 WebGL 无报错。
- 960×600 正篇从真实首胜存档分别验证未学和已学，通过 20 和 37 项。免费借招的阵谱可带入站位，正式未学时退回基础剑式。正常习松风剑花一时辰、22 点精力，原阵谱可带入已学剑式，实打两次挡伤后正常结算和存读。原阵、败后学斜影、同场师父对白与选择、存读和重开另通过 109 项。
- 49 组状态测试共通过 3683 项，切磋、松院、竹径和石桥的 6950 种结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 与 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。核对 907 个构建输入、1113 个字库码位及两个试玩的 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图与日志在 `.local/qa/shu-south-form/`。

## 2026-12-01 · 南路试摆

松院免费演阵未能破阵且实战出现南路受阻时，用该局实际布阵试算首次受阻弟子的可用空格。只有比第一次停步更早入阵又能破阵的落点才出现「试摆」。试摆用原战场和同样的武学及分工，画出原落点与新落点，可还原原位或继续编辑。再次实打后两局卡片记录实际南路入阵拍数、胜负和余下气血，可分别打开实战复盘。[X1 本机试玩](http://127.0.0.1:18820/courtyard-south-step/) · [松院卡口对照](http://127.0.0.1:18820/courtyard-bottleneck/)

- 玩家从封面选「你破栅，我走南路」，用基础剑式和默认站位打冲阵。原局八拍到时，砚秋 16、听岚退阵。试摆只把砚秋从 `(1, 2)` 换到 `(2, 3)`，听岚留 `(2, 4)`。实打可在第二拍过卡口、第八拍清场，砚秋退阵，听岚余 5 点气血。
- X1 原生 1152×720 与 960×600 的两组分工及南路试摆各通过 130 项。实际还原原落点，再点回新落点开打。收场以「只换站位」并列两局，可回看原局第三拍受阻和新局第二拍动作。免费演练前后正篇状态一致。正篇原阵、败后学剑、复战、同场师父对白和选择、存读与重开另通过 109 项。
- Chrome 实打原阵，查看受阻后采用试摆，再实打进入两局对照。返回封面，免费演练未写正篇存档。浏览器和 WebGL 无报错。
- 试摆规则定向检查通过 8 项。49 组状态测试共通过 3683 项，切磋、松院、竹径和石桥的 6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。核对 906 个构建输入、1113 个字库码位及两个试玩的 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图与日志在 `.local/qa/shu-courtyard-south-step/`。

## 2026-12-01 · 松院卡口

松院实战的走南路命令遇到占道停步时，记录该名弟子的所在格和实际占道格。收场可直接打开首次受阻的那一拍。复盘在斜俯视棋盘给停步格描青线，给当拍足以堵住路线的占道格描金线，近看同时收入这些格。原阵、错落阵与冲阵的免费演练及正式木人阵使用这套复盘。[X1 本机试玩](http://127.0.0.1:18820/courtyard-bottleneck/) · [松院分路对照](http://127.0.0.1:18820/courtyard-roles/)

- 玩家从封面选「你破栅，我走南路」，沿默认位置和基础剑式打冲阵。第三拍砚秋在 `(1, 3)` 停步，出口 `(4, 4)` 被冲阵木人占住。第四拍听岚也占住 `(3, 4)`，两格一同标记。第六拍木人已经退场，听岚仍在 `(3, 4)`。切回收场再打一局，让砚秋破栅、听岚走南路，比较听岚实际入阵时的走法。
- 24 个实算布阵逐拍核对 27 条受阻记录，433 项通过。标记中的角色都位于该拍行动前的对应格。保留标记时的其余真实行动和战斗结算与原规则一致。960×600 原生正篇从真实切磋首胜档走到冲阵，冲阵受阻后实点复盘，收下原回报只结算一时辰，存档读回同一份回报，共通过 26 项。
- X1 原生 1152×720 和 960×600 的免费演阵各通过 91 项。实打两组分工，核对无阻塞的收场、首次受阻直达、双格近看、后续占道者变化和返回同一收场。
- 正篇原阵、败后学斜影、复战、同场师父对白与选择、存读和重开另通过 109 项。Chrome 实打听岚破栅的冲阵，从收场直达第三拍，逐帧核对停步格与出口格，返回封面时无正篇存档，浏览器与 WebGL 无报错。
- 49 组状态测试共通过 3683 项，既有切磋、松院、竹径与石桥 6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。X1 HEAD 与本机 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。核对 905 个构建输入、1113 个字库码位及两个试玩的 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图与日志在 `.local/qa/shu-courtyard-bottleneck/`。

## 2026-12-01 · 松院分路

免费木人演阵和正篇入阵在听岚原对白后给出两个答法。选「我破栅，你走南路」会让砚秋走中路、听岚走南路，另一个答法对调两人的路线。确认后在同一座松院开棋格，进入路线预演。两张分工卡按真实路线估算砚秋首次击中木人的拍次和首击前气血，点击可同时修改两人的命令。玩家可继续换落点、择敌、改剑式，或在布阵详情给每人单独改路。[X1 本机试玩](http://127.0.0.1:18820/courtyard-roles/) · [初版照面对照](http://127.0.0.1:18820/courtyard-arrival/)

- 玩家验收点为保持砚秋 `(1, 2)`、听岚 `(2, 4)` 和基础剑式，在「冲阵」各试一组分工。砚秋破栅时听岚第二拍进南路，第七拍停下三具木人。听岚破栅时同样在第二拍打破栅栏，打满八拍后尚有两具木人。两局可从第二拍的实战记录核对出手者。
- X1 原生 1152×720 和 960×600 各通过 62 项。核对两组选项的排版、预演卡来回更换整组命令、同阵实打、第二拍破栅及返回封面。两场免费演练后正篇状态一致。
- 960×600 原生从已有的切磋首胜存档进入正篇，实际让听岚破栅，砚秋从南路入阵。回报写下两人的真实动作并结算一时辰，存档读回同一份回报，共通过 17 项。
- 960×600 正篇另通过 109 项。从切磋首胜回报入阵，选定分工后返回同一回报。核对实打、败后学斜影、按败阵复战、返听雨廊同师父对话及选问剑、存读与重开。
- Chrome 以键盘选砚秋破栅、鼠标选听岚破栅，两组都走完布阵、冲阵、复盘和返回封面。核对实际走法和两份收场的画面差异。免费演练未生成正篇存档，浏览器与 WebGL 无报错。
- 49 组状态测试共通过 3683 项，切磋、松院、竹径和石桥原有 6950 种结算逐字节一致。四种阵地的八组分工实际结果与原先分开改两条命令逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。核对 904 个构建输入、1113 个字库码位与两个试玩的 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图与日志在 `.local/qa/shu-courtyard-roles/`。

## 2026-12-01 · 松院照面

用「松院山道」的石坪和南阶，向南接长西回廊，让青瓦从画框左侧伸进来。从封面进入演阵，或从后山行动栏和切磋首胜回报进入正式松院，镜头先围绕两名弟子与木人实际站位取景。听岚用原立绘交代中路松木栅和南边入口，棋格、脚环、血条和战术按钮此时收起。确认后同一场景展开六角格。切换演阵、重摆和按败阵复战可直接布阵。[X1 本机试玩](http://127.0.0.1:18820/courtyard-arrival/) · [松院山道对照](http://127.0.0.1:18820/linked-courtyard/)

- 玩家验收点是从封面进「木人演阵 · 免费」，先找出回廊、中路松木栅和南阶。点「开始布阵」后辨认两人原来的落点。切到「冲阵」用一倍速看破栅、第二拍锁格和第三拍命中，再在逐拍复盘核对同一格。
- X1 原生 1152×720 和 960×600 的免费演阵各通过 129 项，覆盖照面、实际鼠标点格、布阵、实打与复盘。逐格检查新增回廊和松竹在布阵、交手与复盘镜头均未遮挡棋格和人物高度。宽屏冲阵与上一版的同阵实战记录逐字节一致。
- 960×600 正篇通过 107 项，核对从首胜回报进松院后可原路返回、正式布阵和实战、败阵学斜影、按败阵复战、同场师父对白与选择、存读和重开。Chrome 实点完成照面、布阵、冲阵、逐拍复盘与返回封面。免费演练未生成正篇存档，浏览器与 WebGL 无报错。
- 49 组状态测试共通过 3683 项，切磋、松院、竹径和石桥的 6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。核对 903 个构建输入、1113 个字库码位与新旧 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图与日志在 `.local/qa/shu-courtyard-arrival/`。

## 2026-12-01 · 带阵补运

首趟石桥未交割并完成回廊复命后，叶知闲提示的换位若在免费复演中取得胜利，可点「记作补运布阵」。正常存档会记录这两个格位，旧档可继续读取，含记阵的新档用 v208 或后续版本继续。次日交运木牌按真实轻篓阵地核对落点，在免费或正式布阵可点「按演练落位」。落点被轻篓等占用时可手动布阵。点记阵与确认落位不收费，正式完成后仍按原规则走回报。[X1 本机试玩](http://127.0.0.1:18820/bridge-relay-lineup/)

- X1 原生 1152×720 从正式首趟失守 0/12 开始，在听雨廊只换砚秋到 `(2, 1)`，听岚留在 `(1, 0)`。原桥面免费实打为 12/12，记阵并通过游戏界面存档。重启应用续入存档，从次日木牌采用原落点并正式打出 8/8。补运只结算一时辰，首趟失守回执仍在，第二次回报可存读并返山复命。共通过 123 项。960×600 的旧回执加占格夹具通过 14 项，核对被轻篓占用时仍可手动调整。
- Chrome 续入原生实际记阵存档，在木牌采用落点并正式护送 8/8，保存后核对首趟失守和本趟一时辰，浏览器与 WebGL 无报错。读回旧档及拒收异常落点共通过 12 项；49 组状态测试通过 3683 项，6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 导入、启动、Web 与 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。核对 902 个构建输入、1113 个字库码位和 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家试玩待验证。截图与日志在 `.local/qa/shu-bridge-relay-lineup/`。

## 2026-12-01 · 廊下换位

听雨廊复命从本趟原阵找一处单人换位。使用当时的场地、武学和听岚命令。能守住药篓，且在耐久、同门退阵或胜负上有所改善时，师父指出该换位的人。点「看换位 · 免费」在原来的 3D 石桥打开试摆，可确认实打或取消回原阵。复演收场写明「演练」，正式行记继续读取本趟交割。[X1 本机试玩](http://127.0.0.1:18820/bridge-report-redeployment/) · [石桥两局对照](http://127.0.0.1:18820/bridge-actual-comparison/)

- 玩家用砚秋 `(2, 1)`、听岚 `(0, 0)`、基础剑式和迎敌走完正式首趟，带药篓 12/12 与砚秋退阵回廊。建议把砚秋试摆到 `(3, 2)`。确认后以同一命令实打，验证药篓 12/12、两人留阵。退出后仍能从原回执继续写行记。原阵已完好交割且两人留阵时可以自行复演。
- X1 原生 1152×720 正篇通过 162 项。完成原战、交割、回廊复命、存读、看建议、取消试摆、按建议实打和逐拍复盘。回报、焦点、时辰及原回执一致，后续行记仍从正式交割起笔。
- 960×600 原生从旧补运回报开始通过 55 项，原战药篓 5/8，演练药篓 8/8 且两人留阵。封面、师父对白、选择及重开另通过 131 项。Chrome 从实际首趟存档进入复命，实打换位并回同一回报，重新保存的正篇状态与原档一致，浏览器及 WebGL 无报错。
- 三份实际回报的建议分别和独立的单人落点枚举比较。核对完好且两人留阵时的建议条件。49 组状态测试通过 3683 项，6950 种切磋、松院、竹径和石桥战斗结算逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动，Web 与 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。核对 901 个构建输入、1113 个字库码位、新旧共 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。截图与日志在 `.local/qa/shu-bridge-report-redeployment/`。

## 2026-12-01 · 石桥两局

把战前命令比较带入正式和免费石桥。布阵可以先比较药篓和同门退阵，分别打开对应拍的来势。原战结束后用同一阵形、同一起手免费实打另一条命令。两局结果并排显示药篓、胜负和退阵者。选择「药篓」或「退阵」后，可以查看两条战报在首次出现该项区别时的实际交手。没有对应出手的一边显示那一拍结束时的气血和落位。看完回两局对照，再回原收场办理正式交割。[X1 本机试玩](http://127.0.0.1:18820/bridge-actual-comparison/) · [桥上退阵对照](http://127.0.0.1:18820/bridge-retreat-motion/)

- 玩家用砚秋 `(2, 3)`、听岚 `(3, 2)`、基础剑式和守篓打完，再用「同阵试迎敌 · 免费」。对照第五拍药篓 12/12 与 6/12、第六拍砚秋退阵与留阵。也可用 `(0, 0)` 与 `(2, 0)`、迎敌开始，两局药篓都是 6/12，单独比较听岚退阵。两项均相同时仍可分别打开实际战报。
- X1 原生 1152×720 通过 166 项，960×600 同耐久异退阵通过 141 项。原生实点命令、战前来势和试摆，完成两局后分别查看实际来招与另一局同一拍末的落位，返回对照时恢复所选项和焦点。相同战果仍可查两份战报，960×600 通过 96 项。排版与原战记录逐项核对。
- X1 1152×720 正篇通过 129 项。完成免费试阵、切换两局复盘并返回后，原战仍记药篓 12/12 和砚秋退阵，交割仅结算一时辰，存读后回廊复命保持同一份回执。师父同场对白、选择及重开另通过 131 项。Chrome 实打两次，分别打开两份战报并返回原收场，免费演练未写正篇存档，浏览器及 WebGL 无报错。
- 桥心、近岸和补运的 1768 个阵形组合逐拍核对预演与实际退阵。49 组既有状态测试共 3683 项，切磋、松院、竹径、石桥的 6950 种战斗结算逐字节一致。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过。X1 HEAD 及本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。核对 900 个构建输入、1112 个字库码位与新旧共 14 个 HTTP 文件。Windows 实机、实体触控、设备听感和玩家拍板待验证。截图和日志在 `.local/qa/shu-bridge-actual-comparison/`。

## 2026-12-01 · 桥上退阵

石桥的同门退阵由真实气血归零触发。砚秋收剑并屈身，听岚压低前身并回脚。两人都在实际接触格短暂停留，格边出现「退阵」，随后离开棋面。近看重放使用同一次出手、气血变化和动作。正式与免费石桥，以及同阵换令的实打使用同一表现。[X1 本机试玩](http://127.0.0.1:18820/bridge-retreat-motion/) · [桥后回话对照](http://127.0.0.1:18820/bridge-aftermath/)

- 玩家在封面石桥保留砚秋 `(2, 3)`，将听岚放到 `(3, 2)`，选守篓并用一倍速打到第六拍，观察药篓 12/12 与砚秋在受击格退阵。收场打开砚秋名牌并近看重放。另可把两人分别摆到 `(0, 0)` 和 `(2, 0)`、选迎敌，观察听岚的动作。
- X1 原生 1152×720 砚秋退阵通过 84 项，960×600 听岚退阵通过 86 项。分别拍到砚秋第六拍 `(4, 0)`、听岚第六拍 `(4, 2)` 的气血归零、实际落点和低姿态，近景重放与原击一致，关闭复盘和重摆恢复正常站姿。Chrome 实打守篓、打开最后一击并近看重放，再返原收场和封面，免费演练未写正篇存档，浏览器及 WebGL 无报错。
- X1 原生 1152×720 正篇通过 103 项，实打药篓完好、砚秋退阵。交割只结算一时辰，街口、行记与听雨廊复命都引用该份战果，存读档后仍能看到同一回报。
- 960×600 原生的两人留阵局通过 67 项，收场名牌保持普通状态。四处封面演练、师父对白、同场选择、续档与重开另通过 131 项。
- 49 组既有状态测试通过 3683 项。切磋、松院、竹径与石桥的 6950 种结算对照逐字节一致。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。核对 899 个构建输入、1112 个字库码位与新旧共 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志和截图在 `.local/qa/shu-bridge-retreat-motion/`。

## 2026-12-01 · 松院山道

从「松院远景」的斜俯视画面继续打磨。南阶下方的石路转向山道，东侧院墙沿园地折出，松树与竹丛把前景接到画框外。自动交手仍在松院原六角格推进，镜头为石阶和山道多留一段画面。免费和正篇木人阵共用这一套布景。[X1 本机试玩](http://127.0.0.1:18820/linked-courtyard/) · [松院远景对照](http://127.0.0.1:18820/courtyard-overview/)

- 玩家从封面进「木人演阵 · 免费」，选冲阵，一倍速看开阵镜头与南阶。留意第二拍金色锁格与第三拍受击；收场点「逐拍复盘」核对同一格，再重摆试玩。请对照旧松院，看南阶在开打后是否有明确去向，靠边落点是否仍一眼可辨。
- X1 原生 1152×720 和 960×600 免费演阵各通过 123 项。实际拖放、预演、暂停、倍速、收场及重摆通过。以布阵、实战和复盘镜头逐格检查，新增松竹和院墙未遮挡六角格的角点与人物站立位置。Chrome 实打后打开复盘，离场回原封面，免费演阵未写正篇存档，浏览器和 WebGL 无报错。
- X1 原生 960×600 正篇通过 98 项。新院落中败阵后学斜影、按原阵复战得胜，保存回报并返听雨廊。叶知闲对白和选择读取实际破栅与斜影战果，最后以界面的确认操作重开。
- 比对「松院远景」的同阵实打，第二拍锁定 `(4, 4)`，第三拍仍命中同格，整局布阵、战报与收场逐字节一致。另通过 49 组既有状态测试的 3683 项检查，以及切磋、松院、竹径和石桥的 6950 种战斗结算对照。
- X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 898 个构建输入、1112 个字库码位和新旧共 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-linked-courtyard/`。

## 2026-12-01 · 桥后回话

听岚的石桥收场对白读取本次药篓与同门气血。护送成功但有弟子退阵时，同一张战场交代谁来提药、谁先扶栏。点退阵者的底栏名牌，直接查看造成退阵的实际招式和接触格，可继续用逐拍复盘近看重放。从复盘返回恢复本局收场朝向。正式交割回执记录本次退阵者，叶知闲复命时读取这一份实战记录。旧档可继续读，有退阵名单的新档用 v202 或后续版本继续。[X1 本机试玩](http://127.0.0.1:18820/bridge-aftermath/) · [上一版](http://127.0.0.1:18820/bridge-arrival-orders/) · [石桥原阵复演](#2026-12-01--石桥原阵复演)

- 玩家验收点是封面石桥让砚秋在 `(2, 3)`、听岚在 `(3, 2)` 并选守篓，观察药篓 12/12 与砚秋退阵如何同时出现在收场。点砚秋名牌检查最后一击，退出核对原收场。实际正篇的首拍调息会改变这一阵的气血，测试另一组站位 `(2, 1)` 与 `(0, 0)`、迎敌，验证同样的完好交割与砚秋退阵可带到复命。
- X1 原生 1152×720 正篇完好交割、砚秋退阵、点名牌重放、返回原收场、一次一时辰结算、存读回执及与叶知闲复命通过 94 项。旧版实际复命存档仍可读，拒收无效名单、重复人物和胜局中两人退阵。另核对药篓失守和两人均未退阵的收场，同场师父对白、选择和重开通过 131 项。
- 960×600 封面演练中，听岚退阵通过 75 项，砚秋退阵与同阵换令通过 79 项。换令演练播放自己的回话，返回仍显示原交手的对白与结果。
- Chrome 实点退阵名牌，回看最后一击并返回原构图与对白，退出回封面。免费演练未写正篇存档，浏览器与 WebGL 无报错。49 组状态测试通过 3683 项，6950 种战斗结算与「石桥装法对照」逐字节一致。
- X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 与 Windows x86-64 导出通过。核对 896 个构建输入、1112 个字库码位及新旧各七个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家验收待验证。日志与截图在 `.local/qa/shu-bridge-aftermath/`。

## 2026-12-01 · 桥头分工

听岚根据桥心、近岸或轻篓询问怎么护药。「你先迎敌」和「你守药篓」选中实际布阵的对应命令，进入棋面即可看原预演、调位置或改令。从交运木牌按试阵出发时用「按原阵布阵」，已选站位、命令与起手一起进入交手。[X1 本机试玩](http://127.0.0.1:18820/bridge-arrival-orders/) · [上一版](http://127.0.0.1:18820/bridge-arrival-scene/)

- 玩家验收点是在桥心把砚秋置于 `(2, 3)`、听岚置于 `(3, 2)`，保持基础剑式，分别在对白选迎敌、守篓后实打。同阵结果分别为 6/12 与 12/12。也可从近岸交运木牌先试阵，带守篓和回澜出发，确认照面时使用已选阵形。
- X1 原生两次桥心首趟各通过 59 项，核对对白、棋面命令、同阵实打、正式回执与读档。近岸木牌试阵到正式出发通过 69 项，核对定好的站位、守篓和回澜带入正篇。补运通过 58 项、封面实打及改令通过 59 项。师父对白、选择和重开另通过 131 项。
- Chrome 以键盘选迎敌、鼠标选守篓，在相同阵形实打 6/12 与 12/12，进入逐拍复盘后回到封面。免费演练未写正篇存档，浏览器与 WebGL 无报错。49 组状态测试通过 3683 项，6950 种结算与「石桥装法对照」逐字节一致。
- X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 与 Windows x86-64 导出通过。核对 895 个构建输入、1112 个字库码位及新旧各七个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-bridge-arrival-orders/`。

## 2026-12-01 · 石桥照面

沿用斜俯视的石桥、真实开局站位与听岚立绘。初入桥面收起棋格、脚环、气血与预演，镜头把两名弟子、两名拦路客和药篓收入画面。拦桥客面向本趟药篓，听岚用原桥心、近岸或补运对白交代位置。点「开始布阵」在同一场地展开原战术界面。封面演练重摆、交运木牌的装法对照和复命后的原阵复演可直接布阵。[X1 本机试玩](http://127.0.0.1:18820/bridge-arrival-scene/) · [上一版](http://127.0.0.1:18820/courtyard-charge-review/) · [石桥装法对照](#2026-12-01--石桥装法对照)

- 玩家验收点是在封面进「石桥演练」，先看药篓、来敌方向与听岚对白。按「开始布阵」看同一批人物的落位和来势，移动听岚，选择守篓后实打。正篇逐匾复核与按记号分装可比较桥心和近岸，补运对白交代轻篓。
- X1 原生 1152×720 封面演练与桥心首趟分别通过 53、55 项，960×600 近岸首趟与补运分别通过 60、55 项。核对所有实战人物和药篓在开场可见，布阵前点石板不会落位，进入布阵保留实际开局。近岸从木牌试阵对照另一装法后正式出发。三种正篇路径打完实际交割、仅收取一时辰并读回存档。正篇开场主动撤回通过 29 项，同场景师父对白、选择与重开另通过 131 项。
- Chrome 实点封面及石板，以 Enter 进入布阵，打完后打开复盘、离场，回到原封面。免费演练未写正篇存档，浏览器与 WebGL 无报错。49 组状态测试通过 3683 项，6950 种结算与「石桥装法对照」逐字节一致。
- X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 与 Windows x86-64 导出通过。核对 894 个构建输入、1111 个字库码位及新旧共 14 个 HTTP 文件。Windows 实机、实体触控、设备听感与玩家拍板待验证。日志与截图在 `.local/qa/shu-bridge-arrival-scene/`。

## 2026-12-01 · 木轮复盘

松院冲阵的逐拍复盘首次打开时可直接跳到本局第一次锁格。选中蓄势时，右侧按钮按实际结果显示「看撞中」「看冲空」或「看截势」。从结果也能回到对应的锁格。正篇冲阵和免费演阵使用同一入口，免费演阵切换对照局后按所选局定位。[X1 本机试玩](http://127.0.0.1:18820/courtyard-charge-review/) · [上一版](http://127.0.0.1:18820/courtyard-charge-trace/)

- 玩家验收点是用默认阵形打完，点「逐拍复盘」，用右侧按钮依次看第二拍锁格、第三拍撞中和原锁格。换阵搭配听岚接应再次打完，核对第三拍锁格与第四拍冲空，再切回「上一局」核对先前的撞中。
- X1 原生 1152×720 与 960×600 免费演阵各通过 149 项。实打并双向定位撞中、换位冲空与回澜截势，查看两局不同锁格，重放命中途中也能切回正确蓄势画面。复盘后可回到原收场并重摆，正篇状态一致。
- 960×600 正篇实际从阵谱发起冲阵，打开锁格与命中对照，再交回原战果、存读回报、向叶知闲复命，83 项通过。另核对相同格但不同木人、本拍没有后续冲撞、后起锁格与已结束的旧冲撞，都不会接错。
- Chrome 从实战收场点「看锁格」再看命中，回看锁格的棋面逐像素一致。退出回到原封面，未写正篇存档，浏览器和 WebGL 无报错。49 组状态测试通过 3683 项，6950 种结算与「石桥装法对照」逐字节一致。
- X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过，核对 893 个构建输入、1111 个字库码位及新旧共 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-courtyard-charge-review/`。

## 2026-12-01 · 木轮来势

在松院远景的石板上画三枚金色箭纹和金边锁格，沿本拍实际蓄势事件从木轮朝目标排开。箭纹可被 3D 人物和场物遮挡，普通出手仍用原短箭。锁格在击中、冲到空格或势头被截时结束，命中走原红格和气血更新。点逐拍复盘里的蓄势动作可查看同一立体落点。[X1 本机试玩](http://127.0.0.1:18820/courtyard-charge-trace/) · [松院远景](http://127.0.0.1:18820/courtyard-overview/) · [木轮锁格](#2026-11-30--木轮锁格)

- 玩家验收点是从封面选「冲阵」以一倍速开打，读出第二拍来势与第三拍实际命中。换阵时把砚秋放 `(2, 1)`、听岚放 `(2, 3)`，开启「听岚接应」。再打一场，等第四拍提示空格后核对木轮仍冲向同一锁格，并查逐拍复盘。
- X1 原生 1152×720 和 960×600 免费演阵各通过 115 项。实打命中、换位冲空和回澜截势。来势起终点取自实际战报，暂停与切倍速保留箭纹，结算和重摆清除箭纹，复盘重建同一组 3D 坐标。960×600 正篇冲阵通过 75 项，沿阵谱发起正式挑战，验证场上锁格、首胜一时辰、存读回报及叶知闲按实际冲撞点评。
- Chrome 一倍速看到贴地金色箭纹，收场无来势残留，离开复盘后回到原封面，免费演阵未写正篇存档。浏览器和 WebGL 无报错。49 组状态测试通过 3683 项，6950 种结算与「石桥装法对照」逐字节一致。
- X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过。核对 892 个构建输入、1111 个字库码位及新旧各七个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-courtyard-charge-trace/`。

## 2026-12-01 · 松院远景

用同一局松院冲阵比较原镜头与扩大 14% 的正交视野。回廊、南阶与棋区一起入镜，实战常态保留暖褐细格线，锁格和受击继续使用原有金色与暖红。保留开打的镜头过渡，逐拍复盘可近看同一击。免费和正篇木人阵使用这套画面。[X1 本机试玩](http://127.0.0.1:18820/courtyard-overview/) · [原镜头](http://127.0.0.1:18820/bridge-report-study/) · [松院破栅](#2026-12-01--松院破栅)

- 玩家验收点是从封面进入「木人演阵 · 免费」，选「冲阵」，以一倍速看第二拍金色锁格和第三拍实际命中。收场点「逐拍复盘」，选第三拍的「近身冲击」，核对同一格，再重摆一局。对照版本从封面用相同步骤。
- X1 原生 1152×720 对照前后及 960×600 新镜头各通过 117 项。核对镜头停稳后全部棋格和状态栏可见，布阵可拖动，暂停和倍速可用，实打锁格及受击在同一格。三次阵形、战报和结算逐字节一致。正篇 960×600 通过 97 项，实打松院败阵，学斜影后按原阵取胜，回廊向叶知闲问剑，再从界面重开。
- Chrome 实点冲阵、暂停、倍速、收场和复盘，退出回同一封面，免费演阵未写正篇检查点。浏览器及 WebGL 无报错。49 组状态测试通过 3683 项，切磋、松院、竹径和石桥 6950 种结算与「石桥装法对照」逐字节一致。
- X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过。核对 891 个构建输入、1111 个字库码位及对照用的 14 个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-courtyard-overview/`。

## 2026-12-01 · 石桥原阵复演

正式护药或补运走完，在听雨廊复命时可打开带实际站位、武学、装法和入阵时辰的免费复演。保留本趟正式交割，再按当时的局面比较迎敌和守篓。之后新学的剑式用于「按当前所学试阵」。旧档打开原复命流程，带原阵的新档使用 v196 或后续版本。[X1 本机试玩](http://127.0.0.1:18820/bridge-report-study/) · [上一版对照](http://127.0.0.1:18820/bridge-packing/)

- 玩家验收点是桥心让砚秋站 `(2, 3)`、听岚站 `(3, 2)`，用基础剑式和迎敌打完首趟，正式药篓耐久为 6/12。回廊复命后按原阵复演，只把迎敌改成守篓，比较免费实打的 12/12 与原战果。
- X1 原生 1152×720 正式首趟通过 77 项，960×600 次日补运通过 63 项。两路实际存读回报，按原阵免费打完并返回。首趟在交割后新学穿云剑，原阵仍用当时的招式。首趟继续写入原归山行记。
- 另核对旧回执可读、撤回只有原撤回回执、异常站位和后来修习记录被拒收，以及可合法读取但复算结果已不同的回执不会给出原阵入口。X1 同场师父对白、选择和重开通过 131 项。日志在 `.local/qa/shu-bridge-report-study/`。
- Chrome 在 v197 续入实际首趟复命档，换守篓实打到 12/12，退出回原师父回报并保存。复演前后的正式战果和完整状态一致。

## 2026-12-01 · 石桥装法对照

交运木牌的首趟免费试阵展示实际验货对应的药篓落点。并排预计桥心与近岸石栏后的收场耐久。打开另一种装法后，以原站位、起手和命令在同一石桥布景里查看真实绕栏来势，也可开打一局。回到本趟保留原阵与交运木牌回报。对照中的改阵和交手只留在该次演练。若两种装法无法使用同一站位，先提示占格，仍可按本趟出发。[X1 本机试玩](http://127.0.0.1:18820/bridge-packing/) · [上一版对照](http://127.0.0.1:18820/first-trial-choice/) · [验货簿](#2026-11-30--验货簿)

- 玩家验收点是逐匾复核后从交运木牌试阵，让砚秋站 `(2, 3)`，听岚站 `(3, 2)` 并选守篓。照常出剑时桥心预计 12/12，近岸预计 6/12。对照石栏和走位后回到本趟，正式交割仍用桥心。
- X1 原生 1152×720 从新局实走师门、练剑、午时验货和交运木牌，通过 94 项。试摆到另一装法的药篓格时，只禁用对照。合法同阵下核对实际来路、免费实打、改令后返回、正式出发与一次一时辰的交割回报，并读回存档。
- X1 原生 960×600 从新局实读街口牌和罗松年的竹匾，按记号分装后走近岸，通过 102 项。反向对照桥心、实打、用 Esc 回本趟、正式交割并读档。另从旧版近岸木牌档续玩，同一流程通过 71 项。封面、同场景师父对白、选择与重开另通过 131 项。
- Chrome 续入实际木牌档，实摆同一阵形，对照近岸，按 Esc 返回原桥心。正式出发、取胜、存档并刷新后，核对一次护运、一时辰、12/12 耐久及原验货选择。浏览器和 WebGL 无报错。
- 49 组状态测试共 3683 项通过，切磋、松院、竹径和石桥 6950 种结算与竹径试剑与下山版逐字节一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过。核对 889 个构建输入、1111 个字库码位及新旧两版各七个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-bridge-packing/`。

## 2026-12-01 · 竹径试剑与下山

第一式练成后的正篇回报进入实际竹径布阵，可移动两人、切换已学剑式、打开首击推演。战场显示同一次练剑回报的两条抵达预告与正式开打的时辰费用。开打前回到原回报可继续下山，开始交手后使用原结算和逐拍复盘。准备期间的摆法留在战场，重新打开时用原站位与实际所学重新布阵。[X1 本机试玩](http://127.0.0.1:18820/first-trial-choice/) · [上一版对照](http://127.0.0.1:18820/duel-courtesy/) · [下山问药](#2026-12-01--下山问药)

- 玩家验收点是在同一个第一天巳时练成回澜后看竹径布阵。在木人会袭篓的阵形比较基础剑式和回澜剑，选择退出则可赶上午时验货，选择实打则可在申时问空匾。两条路线使用原行旅和药铺对白。
- X1 原生 1152×720 通过 74 项。从新局听教和练回澜，读回实际练剑存档，核对真实布阵、首击、退出复位、重复打开和过期返回。免费退出后实走回廊、午时抵达、走到苏阿禾处进入验货选择。
- X1 原生 960×600 通过 91 项。点击开打后，镜头尚在过渡、战斗仍为第零拍时已锁定正式试剑。回澜实打推退撞阵木人两格，药篓保满 12/12，收场只记一次一时辰。读回正式回报后申时到镇，走到苏阿禾处进入空匾选择。封面、同场景师父对白与选择和重开另通过 131 项。
- Chrome 从实际练剑存档续入，点击首击推演、取消、保存、刷新，确认原回报的时间、精力、收益和行动记录一致。继续到午时集镇并用抵达回报走到药铺，浏览器和 WebGL 无报错。
- 49 组状态测试共 3683 项通过，切磋、松院、竹径和石桥 6950 种结算与剑坪收剑礼版逐字节一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过。核对 888 个构建输入、1111 个字库码位及新旧两版各七个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-first-trial-choice/`。

## 2026-12-01 · 剑坪收剑礼

沿用「松门剑坪」的 3D 石院、两位剑客与听岚的 2D 对白。真实最后一拍播完后，两位剑客留在实际落点，转身对看、垂剑、俯身相礼。镜头推近，收起地格、脚环和场上气血牌，底栏气血及双方结果继续可读。落败建议如果涉及换格，收场仍在该格标出落位。逐拍复盘恢复原棋格和交手事件，回到收场恢复两人相对站立。[X1 本机试玩](http://127.0.0.1:18820/duel-courtesy/) · [上一版对照](http://127.0.0.1:18820/duel-retry/) · [松门剑坪](#2026-12-01--松门剑坪)

- 玩家验收点是在免费下侧剑坪用 `(1, 2)`、基础剑式和进身打到落败，点「按建议布阵」改守位后实打取胜。以 `(0, 0)`、基础剑式和守位可对照四拍和局。三场都能从收场进入逐拍复盘再返回。正篇下侧可在败局回报存读档、返回和正式再战。
- X1 原生 1152×720 通过三种收场共 89 项。核对最后一拍双方仍在场、俯身动作、真实落点与气血、画面留位、打开复盘与返回。原生 960×600 的正篇读档、取消布阵、败局再战、一时辰和首胜奖励通过 109 项。
- 960×600 上侧剑坪通过 35 项。实点慢放最后一击，复盘播出原退阵动作，回到收场恢复相礼后的站姿。封面、师父对白与选择和重开另通过 131 项。共用脚环实现的松院演阵通过 114 项，核对破栅、命中、复盘和重摆。
- Chrome 实点败局、首伤复盘、返回同一收剑构图、按建议重摆并取胜。免费试玩没有写入正篇存档，浏览器和 WebGL 无报错。
- 49 组状态测试共 3683 项通过，切磋、松院、竹径和石桥 6950 种结算与剑坪败局再试版逐字节一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过。核对 887 个构建输入、1110 个字库码位及新旧两版各七个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-duel-courtesy/`。

## 2026-12-01 · 剑坪败局再试

沿用剑坪败局复盘与松院的回报复战入口。正篇剑坪收剑时保存实际开局及重算能取胜的单项调整。当前回报显示建议和正式切磋耗时。点「按建议再切磋」用当下的武学和可用时间重新核对，进入布阵后还可调整。「返回败局回报」保留原结算。开打后使用正常的收剑与回报流程。[X1 本机试玩](http://127.0.0.1:18820/duel-retry/) · [上一版对照](http://127.0.0.1:18820/duel-defeat/) · [斜影复阵](#2026-12-01--斜影复阵)

- 玩家验收点是在正篇下侧剑坪用 `(1, 2)`、基础剑式和进身实际落败。收剑后保存回报再读档，查看原站位和改守位的建议。进入布阵，退回原回报，再重新进场实打。核对两场各耗一时辰，首胜按原规则增加 6 点剑术。
- X1 原生 1152×720、960×600 各通过 73 项。实点回报、存读、返回和再战，核对旧回执和新战斗分别归档。封面、师父对白与选择、重开另通过 131 项。
- v191 实际档案与旧格式的败局回报均可读。验证存档会拒收越界、跨两格、同时改两项以及无效剑式等异常建议。入口只在建议剑式可用、场地对应且按建议可取胜时显示。带建议的新存档用 v192 继续。
- 重算 360 种上下侧剑坪开局，88 个败局的建议分布与 v191 一致。Chrome 从实际败局档续入，实点返回和重新布阵，取胜后核对正式耗时、剑术奖励和历史回执，再次刷新读回。浏览器和 WebGL 无报错。
- 49 组状态测试共 3683 项通过，切磋、松院、竹径和石桥 6950 种结算与剑坪败局复盘版逐字节一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过。核对 886 个构建输入、1110 个字库码位及新旧两版各七个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-duel-retry/`。

## 2026-12-01 · 剑坪败局复盘

剑坪收场直接标取胜、落败或和局。落败时显示砚秋首次失血的拍数与气血，点该条直接定位真实复盘。用原阵形和所学武学重算可取胜的单项调整，依次试首拍命令、相邻站位、已可用剑式。有站位建议时在实际青格标记。免费试招可应用建议后回到布阵，手动确认开打。正篇可以先复盘，再收原切磋回报。[X1 本机试玩](http://127.0.0.1:18820/duel-defeat/) · [上一版对照](http://127.0.0.1:18820/duel-recoil/) · [剑坪守位](#2026-12-01--剑坪守位)

- 玩家验收点是把砚秋摆到下侧剑坪 `(1, 2)`，用基础剑式与进身实打。落败后回看第一拍 16→10，再按建议改守位，同站位实打查看收场。换到上侧并用同一格与基础剑式可验证反向建议。
- 建议只在自动交手实际落败、且一项合法调整能带来胜局时出现。其他败局仍可回看首次失血。
- 1152×720 下侧和 960×600 上侧分别通过 47 和 48 项，首拍建议随听岚的实际站位反转。原生另实打换位、换剑、无可取胜调整三例，通过 71 项。打开首次失血复盘可回到原收场及按钮焦点，采用建议后临阵尚可再调整。
- 枚举 360 种下侧和上侧的站位、起手、首拍命令组合。88 个败局中，47 个建议改命令、21 个建议相邻换位、19 个建议换剑、1 个只提供实战复盘。能取胜的建议均验证恰好改变一项。另验证无首拍命令可选、主动离场与其他收场。
- 正式首战实打落败，回看首伤、收取原一时辰回报、存档并读回，通过 54 项。封面、同场景师父对白与选择、重开另通过 131 项。
- Chrome 实点落败、首伤复盘、回到收场、按建议重摆以及实打转胜。免费试招未写正篇档案，浏览器和 WebGL 未见报错。
- 49 组状态测试共 3683 项通过，切磋、松院、竹径和石桥 6950 种结算与剑坪撤步版逐字节一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过，核对 885 个构建输入、1110 个字库码位及新旧两版各七个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-duel-defeat/`。

## 2026-12-01 · 剑坪撤步

免费剑坪与正式切磋、复试沿用听岚的 3D 棋子。回澜剑接触时短停，随后模型面向来剑，在实际退路上交替抬脚。每次身体后移时保住支撑脚的地面位置。最后双脚回到站姿，再显示实际退到哪一格。山石完全阻挡时继续原地受力并标出障碍。松风抬剑、暂停、倍速和逐拍重放沿用同一套交手事件。[X1 本机试玩](http://127.0.0.1:18820/duel-recoil/) · [上一版对照](http://127.0.0.1:18820/bridge-guard-difference/)

- 玩家验收点是在下侧把砚秋挪到 `(3, 1)` 并选回澜。一倍速观察听岚受击、后撤、站稳，再在复盘重放。切到上侧用相邻默认站位对照山石挡路，再用松风看格挡。
- X1 原生 1152×720、960×600 分别通过 62 和 64 项。两脚交替抬落，角色移动而支撑脚的世界位置在连续取样中保持一致。暂停中姿态保持，可切到二倍速再接着撤步。落格提示出现时角色到达实际落点，慢放后还原原复盘静态姿势。上侧实打回澜由 `(5, 1)` 山石挡住，听岚留在原格。松风实打仍挡 3 点。
- Chrome 实点布阵、回澜、开打和逐拍重放，核对重放结束后战场恢复原复盘画面。免费试招未写正篇档案，浏览器和 WebGL 未见报错。
- 正式回澜从原修习入口打完并结算，通过 267 项，核对原战斗落点及一时辰。直刺剑光补上零长度保护。起手零长度、投影重合及正常延伸三例在原生画面提交，渲染日志无报错。
- 正式松风与上侧复试通过 514 项，核对挡伤、撞石、复盘及一时辰回执。封面、原师父对白与选择、重开另通过 131 项。
- 49 组状态测试共 3683 项通过，切磋、松院、竹径和石桥 6950 种结算与石桥命令对照版逐字节一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过。核对 884 个构建输入、1110 个字库码位、两版各七个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-duel-recoil/`。

## 2026-12-01 · 石桥命令对照

在石桥迎敌与守篓第一次出现药篓耐久差异的那一拍，提供「看第几拍」。桥面用暖金和青色分别标记两种命令下听岚的落位，同格时合写两项。该拍有造成耐久损失的来招时，从实际出招格画向药篓。关闭对照会恢复之前的预演或开场对白。确认站位、换剑式或试摆时跟随当前方案重算，开打收起对照。[X1 本机试玩](http://127.0.0.1:18820/bridge-guard-difference/) · [上一版对照](http://127.0.0.1:18820/bridge-deployment-details/)

- 玩家验收点是把砚秋放到药篓右下 `(3, 2)` 青格。两种命令到第 4 拍的药篓耐久相同，第 5 拍分别为 6/12 和 12/12。先看听岚的第 5 拍落位，再按同一阵形分别实打，核对落位、受击和耐久。
- X1 原生 1152×720、960×600 各通过 74 项。实点试摆、打开对照、取消、确认布阵、恢复原预演、换预演和开打。两条实际战斗复盘的第 5 拍落点与药篓受击事件逐项匹配对照。免费演练未写正篇档案。
- 正式首趟和补运各通过 53 项。首趟可在实际分歧的阵形上打开对照，补运核对相同耐久时的入口状态。交割、返山报告、存读和一时辰结算继续通过。封面、原师父对白与选择、重开另通过 131 项。
- 对桥心、近岸和补运的 2652 种阵形与武学组合逐拍核对预测数据。27395 拍的落位、退阵、耐久与受击事件一致，其中 1177 种可定位首次耐久差异。其余阵形按各自结果显示原有说明。
- Chrome 实点打开对照、收起、点回同一普通预演、实打守篓和打开复盘。试玩未写正篇档案，浏览器和 WebGL 未见报错。
- 49 组状态测试共 3683 项通过，切磋、松院、竹径与石桥 6950 种结算与石桥布阵详情版逐字节一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过，核对 883 个构建输入、1110 个字库码位和新旧两版各七个 HTTP 文件。Windows 实机、实体触控、设备听感及玩家拍板待验证。日志与截图在 `.local/qa/shu-guard-difference/`。

## 2026-12-01 · 石桥布阵详情

沿用松院的「布阵详情」，给石桥默认布阵留出更多纵向空间。听岚原立绘对白、青色落位格、拦桥客来路及截路提示继续在桥景上呈现。下方直接选迎敌或守篓，并比较实际规则试算的药篓耐久。打开详情可选已学起手、进入试摆，或在有记录时按演练落位。收起详情时，已选回澜剑仍显示在按钮上。[X1 本机试玩](http://127.0.0.1:18820/bridge-deployment-details/) · [上一版对照](http://127.0.0.1:18820/battle-entrance/)

- 玩家验收点是首次进桥就能看到药篓和截路格，读懂听岚命令的差别，再试一个新落点。试摆中的详情保持展开，直到确认或取消。首趟／补运切换仍可直接点选，交手、复盘与正篇回执沿用既有流程。
- X1 原生用相同阵形与上一版对照。默认棋盘逻辑高度从 494 增至 649，宽度保持 1422。可见的立绘对白、主命令、实际落位与战场变化均从真实窗口验证。
- 1152×720、960×600 免费演练各通过 80 项。实点回澜、折叠、改守篓、试摆取消及确认、自动交手、逐拍复盘、重摆和切换补运。正式首趟交割与补运返山分别通过 48 和 52 项，核对收场、存读及一次一时辰。封面、原师父对白与选择、重开另通过 131 项。
- 960×600 从师门回报进入真实补运演练，改位、记阵、进城后展开「布阵详情」选「按演练落位」，正式交手并只结算一时辰，27 项通过。
- Chrome 实点折叠、展开、切换起手和守篓、开打、复盘与重摆，浏览器与 WebGL 未见错误。免费演练未写正篇档案。
- 49 组状态测试共 3683 项通过，切磋、松院、竹径和石桥 6950 种结算与开阵镜头版逐字节一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过，核对 882 个构建输入、1110 个字库码位和新旧两版各七个 HTTP 文件。Windows 实机、实体触控、设备听感与玩家拍板待验证。日志与截图在 `.local/qa/shu-bridge-deployment-details/`。

## 2026-12-01 · 开阵镜头

沿用「松门剑坪」的斜俯视石院和现有全景交手构图。点击开打时，界面让出地面，镜头先保住布阵时角色在屏幕上的位置，再移至覆盖整张六角棋盘的交手视野。第一拍在镜头停稳后启动。剑坪、松院、石桥和竹径的免费练场与正篇采用同一入口过渡，并沿用原战斗事件和逐拍复盘。[X1 本机试玩](http://127.0.0.1:18820/battle-entrance/) · [上一版对照](http://127.0.0.1:18820/practice-cover/) · [早期模板](#2026-11-30--后山演阵)

- 玩家验收点是用一倍速先打一场剑坪，再走一场石桥。看开打前后能否跟住刚摆好的角色，认出第一招接触的位置或第一步走到的格。可在过渡中间暂停及切换倍速。
- 在低帧率限制镜头每帧推进量，第一拍时钟在镜头过渡完成时才启动。过渡中的停播与倍速沿用交手控制。
- X1 原生 1152×720、960×600 实打四处练场，各 109 项通过。两种尺寸下，首帧队员脚下和头顶的投影误差均小于一个逻辑像素，镜头停稳后六角格全盘可见。两种倍速与暂停、第一拍、收场、复盘和离场均通过。另复测同场景师父对白、选择与重开，以及正篇斜影复阵和阵后问剑，分别通过 131 和 108 项。
- 在最终构建以 1152×720 复核 136 项。松院、石桥与竹径首拍的移动角色最终站在战报记录的同一格。镜头过渡中返回封面再进剑坪，旧战斗没有开始首拍，新棋盘停在布阵。
- Chrome 实点四处练场、复现剑坪开打至复盘，并核对试玩前后的正篇档案。逐帧取样可见多个开阵构图，浏览器和 WebGL 未见报错。
- 49 组状态测试共 3683 项通过，切磋、松院、石桥和竹径 6950 种结算与封面演练版逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过，核对 881 个构建输入、1110 个字库码位和两版各七个 HTTP 文件。Windows 实机、实体触控、设备听感和玩家拍板待验证。日志与截图在 `.local/qa/shu-battle-entrance/`。

## 2026-12-01 · 封面演练

《初次下山》封面保留听雨廊画景，将开始与续档放到篇章介绍下。在同页「战场演练」选剑坪试招、木人演阵、石桥演练或竹径守篓。四张图直接取景于已存在的原创 3D 战场，保留地形、棋子、格线和石桥原水面。整张卡可以点击，退出后恢复该卡焦点。已有活跃正篇时，从封面「回到当前修行」继续当前会话。[X1 本机试玩](http://127.0.0.1:18820/practice-cover/) · [上轮封面](http://127.0.0.1:18820/wooden-sweep-retry/) · [缩略图来源](../assets/art/practice_cover/source.json)

- 玩家验收点是在四张图中找出要练的能力，直接开一场，结束后回到所选卡。正篇有存档时，再检查「继续首程」和「回到当前修行」分别恢复档案与当前会话。
- 新封面沿用原篇章入口、确认与存档。四张练场图共约 125 KB，可按来源记录用固定版本 Godot 重新从 v185 的实际画面取景。
- X1 原生 960×600 核对四个入口、对应焦点、首次师父对白与选择、未保存进度往返、续档确认和重开，共 131 项通过。读档确认出现时缩小卡图，保留按钮和安全边距。
- X1 原生 1152×720 四处实打并打开逐拍复盘，回封面继续正篇与存读，共 152 项通过。960×600 从新封面完整走过斜影复阵和阵后问剑，再通过 108 项。Chrome 从四张缩略图实点入场，以 Escape 返回；另实打剑坪、查看复盘，并验证正篇存档在演练往返前后逐字节一致。
- 49 组状态测试共 3683 项通过，切磋、松院、竹径与石桥 6950 种既有结算逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动及 Web、Windows x86-64 导出通过，核对 880 个构建输入、1110 个字库码位、四张图及其来源校验、两版各七个 Web 文件。Windows 实机、实体触控和玩家拍板待验证。日志与截图在 `.local/qa/shu-practice-cover/`。

## 2026-12-01 · 斜影复阵

沿用「退阵翻谱」的实算建议。正式失利后，只有原阵形换斜影能横扫至少两具并取胜时，回报才保存可复阵的开局。斜影功课按原费用结算，练剑回报的「按败阵复战」直接进入正式布阵，用同样的落位、路线、起手目标、接应和场地，起手选择已学斜影。开打前可以返回练剑回报。正式复战与阵后问剑继续沿用原流程。[X1 本机试玩](http://127.0.0.1:18820/wooden-sweep-retry/) · [既有退阵翻谱](#2026-11-30--退阵翻谱)

- 玩家验收点是首战回报进松院，将砚秋放在最上排第二格、听岚放在中排靠木栅的青格，再选中阵木人作首击目标。从真实败阵翻斜影页，练成后按败阵复战，观察两人是否回原位，以及斜影怎样扫中几具木人。
- 败阵阵形随原行记回执保存与读回。已有的回执仍可续玩，复阵入口读取本轮新增的阵形记录。斜影若是第一式，练剑回报同时显示原守药篓与下山选项。
- X1 原生 1152×720 和 960×600 各通过 108 项。实改两人位置及首击目标，以基础剑式落败，读回败阵，习得斜影后再次存读。不花时辰往返练剑回报和布阵，复战实扫三具并获得首胜八点修为，返廊从原师门选择读出点评。原师父对白、选择与重开通过。
- Chrome 从实际败阵存档续玩并练剑，核对阵形及中阵木人目标准确带入。返回练剑回报后重新布阵，实打取胜，打开逐拍复盘。存档记录实际横扫及首胜八点修为，浏览器和 WebGL 未见报错。
- 49 组状态测试共 3683 项通过。切磋、松院、竹径和石桥的 6950 种既有战斗结算与上一版逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动、Web 和 Windows x86-64 导出通过，核对 872 个构建输入、1110 个字库码位、两版各七个 Web 文件。Windows 实机、实体触控和玩家拍板待验证。日志与截图在 `.local/qa/shu-wooden-sweep-retry/`。

## 2026-12-01 · 剑坪守位

免费试招、正式首战和复试可给砚秋下达「进身」或「守位」。首拍够得着仍立即出剑。守位时够不着便停在原格，次拍起照常接敌。两条按钮按实际站位和剑式显示全场预计胜、和、败。选择一条就在场上画出真实首拍，已有的两拍气血和落位预演也随命令重算。开打后锁定命令，免费重摆保留布阵、剑式和命令，正式回报记录实际停步。[X1 本机试玩](http://127.0.0.1:18820/duel-opening-orders/) · [上一版](http://127.0.0.1:18820/court-walkways/)

- 验收点是在首战将砚秋摆到左侧中排第二格 `(1, 2)`，用基础剑式分别点两条命令。进身两拍后砚秋 4、听岚 10，收场败。守位两拍后砚秋 10、听岚 10，收场胜。听岚换到上侧，同一格与剑式让两项结果反转。
- X1 原生 1152×720 免费实打首战两令、核对首两拍事件、复盘和重摆，共 56 项。960×600 免费追加上侧两场，四场预演及收场均相符，共 73 项。960×600 正篇实打守位首胜，回报记一时辰、剑术加 6 和停步，存读通过，共 59 项。同场景师父对白、选择及重开 16 项。
- Chrome 从封面实点布阵，在同一格分别打完进身和守位，查看首条守位记录。免费两局无正篇存档，浏览器与 WebGL 未见报错。
- 49 组状态测试共 3671 项通过，原有命令下切磋、松院、竹径、石桥的 6950 种结算与上一版逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动及 Web、Windows x86-64 导出通过，核对 871 个构建输入、1110 个字库码位、两版各七个 Web 文件。Windows 实机、实体触控和玩家拍板待验证。日志与截图在 `.local/qa/shu-duel-opening-orders/`。

## 2026-12-01 · 山门连院

「松门剑坪」的西侧延伸出与棋区同高的石板院地。山门后路延伸到院外，南阶接到下层石道。院落灯光照到三段新石道，交手镜头保持斜俯视并覆盖整盘。免费试招、正式首战和上侧复试共用院地。[X1 本机试玩](http://127.0.0.1:18820/court-walkways/) · [上一版同入口](http://127.0.0.1:18820/bamboo-first-strike/) · [布景代码](../scripts/formation_skirmish/mountain_duel_court_stage.gd)

- 玩家验收点是在封面两版中分别打开「剑坪试招 · 免费」，对照左边石板与南阶下的地面。开打后观察松风剑挡伤，换到上侧后看回澜剑被同一块山石挡住。
- X1 原生 1152×720 与 960×600 免费各 102 项通过。32 个可用格的地面及两处人物高度视线均可见，三处占格山石与战斗数据一致。实点布阵、松风剑挡 3 点、回澜击退、回看、重摆及离场。原同场景师父对白、选择与重开 16 项通过。
- X1 原生 960×600 正式首战和复试 514 项通过。以松风挡下 3 点，再在上侧用回澜看原山石阻住退路。实际格、气血和逐拍复盘相符。
- Chrome 从新旧封面的同入口对照西院和南阶。新院实际打完首战和上侧复试，分别打开逐拍复盘，离场后无正篇存档。浏览器与 WebGL 未见报错。正篇竹径试锋在最终候选中从学剑到复命复核 84 项通过。
- 49 组状态测试共 3662 项通过，切磋、松院、竹径和石桥的 6950 种既有结算逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动及 Web、Windows x86-64 导出通过。核对 870 个构建输入、1110 个字库码位、两版各七个 Web 文件。Windows 实机、实体触控和玩家拍板待验证。日志与截图在 `.local/qa/shu-court-walkways/`。

## 2026-12-01 · 竹径试锋

免费竹径与正篇后山试剑在 3D 地面标出撞阵木人前两拍朝药篓的试算路线。点「看首击」切到当前剑式第一次实际命中的局面，画出接触格和击退，并给出药篓预计剩余耐久。可就地换剑式，也可返回布阵改站位和听岚命令。正篇从第一式回澜的原学习回报进阵，按原流程结算和复命。[X1 本机试玩](http://127.0.0.1:18820/bamboo-first-strike/) · [早期模板](#2026-11-30--后山演阵) · [剑式交锋](#2026-11-30--剑式交锋)

- 玩家可从封面选「摆左下位」，把听岚移到左上角青格。用基础剑式点「看首击」可读到药篓预计 6/12，切成回澜剑可看第二拍击退两格和 12/12。同阵开打后可复盘该击。
- X1 原生正式从师父处开课，学回澜后进阵，核对实际击退、12/12、原一时辰回执及存读，返听雨廊向师父复命，共 84 项。1152×720 与 960×600 的免费竹径各 52 项通过。原同场景师父对白、选择及重开 16 项通过。
- Chrome 从封面实点换阵、基础剑式、回澜剑、开打及复盘。免费预演和交手均未写入正篇存档，WebGL 和浏览器未见报错。
- 49 组状态测试共 3662 项通过，切磋、松院、竹径及石桥的 6950 种结算与上一版逐字节一致。X1 的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Godot 4.7.2 Compatibility 导入、启动、Web 与 Windows x86-64 导出通过，核对 869 个构建输入、1110 个字库码位及两版各七个 Web 文件。Windows 实机、实体触控和玩家拍板待验证。日志与截图在 `.local/qa/shu-bamboo-first-strike/`。

## 2026-12-01 · 石桥换令

石桥首趟、补运及免费演练收场可点「同阵试守篓」或「同阵试迎敌」。演练复制实际开局的场地、双方站位、武学与起手，仅反转听岚命令。它使用同一套 3D 石桥和自动交手，拥有自己的时间线与逐拍复盘。演练收场并列两场的实际耐久、命令和结果，可随时回原收场，正式交割、撤回和存档仍读取原回执。[X1 本机试玩](http://127.0.0.1:18820/bridge-guard-rehearsal/) · [上一版](http://127.0.0.1:18820/bridge-footwork/)

- X1 原生 1152×720 免费从迎敌 6/12 换守篓 12/12 通过 53 项，960×600 反向从 12/12 换到 6/12 通过 54 项。两场使用各自的时间线，中途退出与完成后返回都回到原收场。
- X1 原生 960×600 正篇交割 66 项，原战失守 65 项。原战 6/12 和 0/12 分别可以同阵演练到 12/12。保存并读回正式回执时分别记录原战 6/12 和 0/12，只结算一次一时辰。成功可走到苏阿禾处交割，失守回执显示返山入口。补运换令、原回执存读、实际返山复命共 60 项。
- Chrome 实点第五拍落棍、开同阵演练、看演练复盘并回到原来耐久条。免费从封面进入和离场的两场交手均未写入正篇存档，WebGL 与浏览器未见报错。
- 重开及原师父选择通过 16 项。49 组状态测试共 3658 项，切磋、松院、竹径及石桥的 6950 种结算与上一版逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动及 Web、Windows x86-64 导出通过，核对 868 个构建输入、1110 个字库码位，两版各七个 Web 文件。日志与截图在 `.local/qa/shu-bridge-guard-rehearsal/`。Windows 实机、实体触控和玩家拍板待验证。
- 玩家验收是先用迎敌看第五拍药篓从 12 降到 6，在同阵演练让听岚守篓后，看实战能否保住 12。两次战况可分别复盘，从演练回来仍看到原第五拍的落棍和交割按钮。

## 2026-12-01 · 石桥截步

免费演练和首趟护药用原听岚立绘交代桥心或近岸药篓。占住标出的截路格后，左上提示灰色虚线为原来路，新的实线金箭来自当前站位的真实前两拍推演。开打收起立绘和两条预演线，砚秋、听岚与两名拦路客按实际六角格交替落脚。拦桥客的落脚用金色，侧路客用灰紫色。常态脚环和底格压淡，青色部署格、药篓边框和实战受击依旧可辨。逐拍复盘可近看重放两名弟子和两名拦路客的实际移步。[X1 本机试玩](http://127.0.0.1:18820/bridge-footwork/) · [上一版](http://127.0.0.1:18820/courtyard-steps/)

- X1 原生 1152×720 免费演练 35 项，960×600 换听岚站位的侧路样例 46 项。前两拍金箭与交手记录逐项一致。两名拦路客实际跨格、抬脚和暂停定格均可查看，近看重放到同一落脚格后回原条目。
- 首趟从城镇验货实走到桥头，桥心与近岸分别通过 66 项和 60 项。两处都核对原立绘、实际格上的改道和一时辰回执。桥心收场药篓 6/12，保存、读回并走到药铺核对原交割 48 项通过。补运实打、逐拍查看耐久、返山复命 52 项通过。
- Chrome 实点截路格，对照出现的灰线说明、金箭及同场立绘，打完近看重放拦桥客移步，返回同一条目。WebGL 和浏览器未见报错。
- 松院回归 116 项，重开与听雨廊同场景师父选择 16 项。49 组状态测试共 3658 项，切磋与木人阵 1578 种、竹径 1836 种、石桥 3536 种结算与上一版逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 Compatibility 导入、启动及 Web、Windows x86-64 导出通过。核对 866 个构建输入、1110 个字库码位，两版各七个已服务 Web 文件。日志与截图在 `.local/qa/shu-bridge-footwork/`。Windows 实机、实体触控和玩家拍板待验证。
- 玩家验收点是让砚秋占青格，在同一处画面看清拦桥客怎样绕开，再在一倍速和逐拍复盘里找到实际走过的同一格。首趟可用两种验货结果比较桥心和近岸。

## 2026-12-01 · 松院踏步

松院冲阵的中路和南路使用江砚秋原动作模型的腿部骨骼及沈听岚的靴、衣摆与马尾关节。一格用约 0.33 秒演出双脚交替，落脚回到原持剑姿势。脚步沿用原落点和格上提示。逐拍复盘为弟子的移步增加「重放移步」，可配合「近看」从该动作起点慢放，回到原选中条目。动作镜头和落脚读取同一条记录。[X1 本机试玩](http://127.0.0.1:18820/courtyard-steps/) · [上一版](http://127.0.0.1:18820/courtyard-contact/)

- X1 原生 1152×720 通过 56 项。用一倍速看砚秋从 `(1, 2)` 到 `(2, 2)`，听岚从 `(2, 4)` 到 `(3, 4)`。暂停中途改倍速仍保有当时骨骼和位置。两条近看重放到准确落格，重复播放砚秋的同一步使用同一只起脚，回到原动作时可继续查第三拍冲撞。
- 960×600 原生免费冲阵通过 116 项，开局、每拍事件、收场与上一版逐字节一致。正篇切磋到松院退阵、修习斜影、同阵复战和听雨廊复命通过 96 项。重开和同场景师父选择通过 16 项。
- Chrome 以真实点击完成冲阵，展开布阵详情、预演、暂停及倍速，收场近看两名弟子在第 1 拍的移步并回到各自原条目。
- 49 组状态测试共 3658 项通过。切磋和木人阵 1578 种、竹径 1836 种、石桥 3536 种原布阵结果逐字节对照通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Godot 4.7.2 Compatibility 导入、启动及 Web、Windows x86-64 导出通过，核对 865 个构建输入、1110 个字库码位及两版各七个 Web 文件。日志与截图在 `.local/qa/shu-courtyard-steps/`。Windows 实机、实体触控和玩家拍板待验证。
- 玩家验收点是在一倍速先看砚秋进中路和听岚向南绕行，收场后选第 1 拍的两条「移步」，比较谁先踩上哪块石板。第三拍的近身冲击仍可从同一个复盘界面重放。

## 2026-12-01 · 松院破栅

「后山演阵」是六角自走战斗的原型。以「松院全景」的院落和边缘界面承接石板、回廊及矮墙构图。松院免费演阵与正篇共享下调到 88% 的战斗模型、较细的半透明脚环和压淡的底格。青色部署边线保留。破栅时在场上标出被击破的松木栅，木人蓄力用金线圈出真实锁格，接触时由实战的暖红落点和气血接手。逐拍复盘读取同一个锁格与冲撞记录。[X1 本机试玩](http://127.0.0.1:18820/courtyard-contact/) · [上一版对照](http://127.0.0.1:18820/courtyard-field/)

- X1 原生 1152×720 和 960×600 以真实输入各通过 116 项。默认冲阵一倍速第 2 拍砚秋破松木栅，栅的气血 6→0，随后木人锁在听岚脚下的 `(4, 4)`。第 3 拍近身冲击命中同格，听岚气血 9→5。逐拍复盘定位同格，拖放、预演、暂停、倍速、重摆和离场均通过。两版的整场事件及收场记录逐字节一致。
- 960×600 原生正篇从第一天经过后山切磋、松院退阵、修习斜影、同阵复战和听雨廊复命，共 96 项。重开及同场景师父对白与选择通过 16 项。
- Chrome 从封面实点「冲阵」，核对战前布阵详情和第二拍预演，进入全景后暂停切换倍速，收场实点复盘。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3658 项通过，切磋与木人阵 1578 种、竹径 1836 种、石桥 3536 种布阵结果与之前逐字节一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，使用含未提交改动的工作树。Godot 4.7.2 Compatibility 导入、启动及 Web、Windows x86-64 导出通过，读回 864 个构建输入、1110 个字库码位、两版各七个 Web 文件。日志与截图在 `.local/qa/shu-courtyard-contact/`。Windows 实机、实体触控和玩家拍板待验证。
- 玩家验收点为一倍速顺着第二拍的破栅和锁格看到第三拍实际受击，并能从收场复盘找到同一格。可在两个试玩入口使用同一阵形并排比较。

## 2026-12-01 · 北巷识势

遗签入手后，城镇提示和行记注明亲手归还收一时辰及 8 精力，获得 3 点理解，托客栈代收免费。回报直接走原街路去茶棚听原对白，达到识势门槛后可沿石阶返山。正式竹径试剑读取已学状态，用当场开局并排模拟有无识势收场，点开可查看木人停步或继续行进的实际格。[X1 本机试玩](http://127.0.0.1:18820/river-insight/)

- X1 原生 1152×720 亲自归还通过 84 项，960×600 客栈代收通过 54 项。两条路线分别保存并读回原回报，核对时辰、精力和茶棚原对白。个人分支的默认基础剑式站位在有无识势时收场分别为 6/12 与 12/12。把砚秋移至上侧青格 `(2, 1)`，有识势时首拍截停并保住 6/12，无识势时木人改道且药篓失守。正式交手的首拍、耐久和回执与预演相符。
- 49 组状态测试共 3658 项通过。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 导入、启动及 Web、Windows x86-64 导出通过。截图与日志在 `.local/qa/shu-river-insight/`。原生两条支路已实点，浏览器交互、Windows 实机和玩家拍板待验证。

## 2026-12-01 · 晨课试步

「归廊记行」后的原晨课对话加入免费竹径首拍预演。切换定桩、活步时，两人站位、基础剑式和听岚命令一致。靠前方案的定桩将 4 点扫击减为 1 点。退一格时，活步可多走一格，实际提前进入扫击范围。关闭预演回同一选择。学课、去后山和正式试剑走原行动，玩家可在抵达回报选择按示例布阵。未听过开篇指点的旧档仍按原条件开放后山。[X1 本机试玩](http://127.0.0.1:18820/morning-footwork/) · [上一版](http://127.0.0.1:18820/full-battlefield/)

- 首拍用同一个战斗定义模拟，示例站位放在试剑会话里。原话本 `trunk/morning-lesson.json` 与作者记录保持。预演免费，晨课依原回执收一时辰和 8 点精力，正式试剑收场一时辰。
- X1 原生 1152×720 定桩通过 95 项，960×600 活步通过 99 项。从真实旧档到同一师父选项，在两处站位分别切课。收起预演后完整状态与原对话一致。实际选课、上山、存读抵达回报及正式试剑都通过，正式首拍与预演事件逐项一致，收场分别写入挡 3 点和多移一格。
- 未听过开篇指点的旧档通过 62 项，可预看和学课，收到先听指点的提示。重开回到原第一天听雨廊、完成同场景师父选择通过 16 项。
- Chrome 继续旧档，实点两种站位并返回选课。保存后山抵达回报、刷新并读取，按示例实打，档案记录定桩挡 3 点和一时辰试剑回执。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3651 项通过，覆盖抵达入口拒绝过期操作、一次开局和正常结算。切磋与松院、竹径和石桥共 6950 种原布阵结算与上一版逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 导入、启动及 Web、Windows x86-64 导出通过。核对 862 个构建输入、1110 个字库码位与新旧各七个 Web 文件。截图和日志在 `.local/qa/shu-morning-footwork/`。
- 玩家验收点是先比较靠前站位的伤害，再退一格看活步的多走一步。选课后去后山用示例，收场核对实际发生的挡伤或移步。

## 2026-12-01 · 山桥全景

剑坪切磋、竹径试剑、石桥首趟及补运的正篇和封面演练开打后沿用松院的全幅场景。操作和战报靠上，弟子气血靠左下，守篓场次在同一处显示实时耐久。交手镜头留白保证边缘格和落脚位置可辨认。布阵、收场、逐拍复盘以及近看继续使用各场原有构图。[X1 本机试玩](http://127.0.0.1:18820/full-battlefield/) · [上一版](http://127.0.0.1:18820/courtyard-field/)

- X1 原生 960×600 正篇竹径从已学紧结的在途档实打，砚秋修篓时耐久 6→10，收场保住 4/12，近看与重放仍回到原第三拍。保存、读回和原来的一时辰回执通过，共 67 项。
- X1 原生 1152×720 石桥免费演练先失守再以同阵守篓打到 12/12，共 47 项。1152×720 首趟实打 6/12，保存、读回并沿原街路交到药铺，共 48 项。960×600 补运从旧档实打，第二拍 8→5，正常交割、返山及复命，共 52 项。
- X1 原生正篇切磋通过 1152×720 挡招和撞石 532 项、960×600 穿云剑两格首击与回执 80 项。三片新场地的 32 个可用格均留在顶栏与气血之间。松院冲阵回归通过 101 项，重开与听雨廊原师父选项通过 16 项。
- 石桥音效在全景界面完成 48 项原生检查，受击、暂停、静音、逐拍重放及离场按原实况混音。
- Chrome 从封面实点三场演练，画面两侧铺满、暂停切换倍速时气血保持，石桥收场点第六拍耐久变化打开 6→0 的实际棍击，复盘恢复场框。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3631 项通过。切磋及木人阵 1578 种、竹径 1836 种、石桥 3536 种结算分别与上一版逐字节一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 导入、启动及 Web、Windows x86-64 导出通过，核对 860 个构建输入、1110 个字库码位、新旧各七个 Web 文件。配套截图与日志在 `.local/qa/shu-full-battlefield/`。Windows 实机、实体触控和玩家试玩待验证。
- 玩家验收点是用一倍速观察剑坪山石挡住退路或桥上药篓受击，再进入逐拍复盘找到同一格。

## 2026-12-01 · 松院全景

正篇与免费松院木人阵默认收起招式、路线和择敌。可点「布阵详情」修改，青格落位和顶部预演始终可用。开打后 3D 院落铺满窗口，左下显示弟子气血，操作靠上，招式字幕和战报在操作栏下方。镜头保留全部六角格，收场与逐拍复盘恢复有边框的布局。[本机试玩](http://127.0.0.1:18820/courtyard-field/) · [上一版](http://127.0.0.1:18820/bridge-sound/)

- X1 原生免费演阵 1152×720、960×600 各通过 101 项。同一冲阵开局两版的布阵、所有交手事件和收场逐字节一致。在 1440×900 逻辑画面中，交手场地由 1386×721 扩到 1440×900，35 格边角均位于顶栏和气血之间。实点展开和收起、路线切换、次拍预演、拖动、暂停、倍速、第三拍命中复盘、重摆和离场。
- 正篇 960×600 通过 96 项，从开篇听教走到松院试阵。实打退阵、读回完整回报、练斜影、同阵复战、回听雨廊复命及重开均通过。正式两场各收一时辰，首胜修为奖励只发一次。
- Chrome 实点展开、收起、选择次拍来势，核对开打铺到画面边缘、暂停时倍速切换未改变气血，以及复盘时恢复场框。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3631 项。切磋与木人阵 1578 种结算和上一版逐字节一致。X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 隔离导入、启动及 Web、Windows x86-64 导出通过，核对 859 个构建输入、1110 个字库码位与新旧各七个 Web 文件。截图和对照记录在 `.local/qa/shu-courtyard-field/`。Windows 实机、实体触控和玩家试玩待验证。
- 玩家验收点是在「木人演阵 · 免费」选「冲阵」，一倍速看砚秋第二拍破栅、听岚脚下锁格，再看冲阵木人第三拍命中同一格。

## 2026-12-01 · 石桥闻声

首趟、补运与封面演练的石板脚步、侧刀、棍风和竹篓接触各取独立声音。以实际耐久决定普通受击或散篓，护篓后仍扣耐久时同时保留格挡和竹篓受击声。河水循环在接触时压低一瞬。暂停和静音沿用原战斗控制，静态复盘停住河水，重放只发出该次交手的声音，返回收场恢复河水。声音为项目合成，源文件含生成器、版次和校验值。[X1 本机试玩](http://127.0.0.1:18820/bridge-sound/) · [音源记录](../assets/audio/bridge/source.json) · [混音入口](../scripts/formation_skirmish/bridge_sound.gd)

- X1 原生 1152×720 免费演练与 960×600 补运分别通过 48 和 47 项。实打 12→6、6→0 和护篓 8→5，核对脚步、侧刀、棍风、普通棍击、散篓及挡伤被送到实际音频输出总线。PulseAudio 路径采出的静音、暂停、静态复盘和离场段峰值均为零。重放有声、退出复盘有水声，状态、耐久和正式一时辰回执保持原规则。
- Chrome 实点静音、暂停、第五拍静态复盘、重放和返回封面。Web Audio 采样确认静音期为零，录到第五拍的棍击，退出复盘后水声恢复，返回封面后归零。浏览器与 WebGL 未见报错，免费演练无存档。
- 六个 32 kHz 单声道 PCM 音源与记录从生成器逐字节复现。混音录音和证据位于 `.local/qa/shu-bridge-sound/`。原生重开后同场景师父对白与听教另通过 16 项。
- 49 组状态测试共 3631 项通过。石桥 3536 种布阵结算与前版逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 858 个构建输入、1109 个字库码位及新旧各七个 Web 文件。实体触控、Windows 实机、扬声器听感及玩家验收待验证。
- 玩家验收点是从封面以一倍速打一次失败的迎敌阵，试听第五拍棍击和第六拍散篓的区别，再选择最后一拍重放，听水声何时回来。

## 2026-12-01 · 石桥两岸

石桥首趟、补运和封面演练继续用原画的远岸、屋舍和树冠。近水从原画水面取色，避免拉近时叠出画上的桥栏。3D 前景从已有石阶接到有碎石、青苔和芦苇的缓坡，桥下加三级桥墩底座。水纹取轻微不规则流动，在暂停、命中短停与逐拍复盘期间定住。[X1 本机试玩](http://127.0.0.1:18820/bridge-river/) · [场景源码](../scripts/formation_skirmish/bridge_river_stage.gd) · [素材记录](../art/manifest.jsonl)

- X1 原生 1152×720 免费演练与 960×600 首趟分别通过 41 和 43 项。核对岸坡几何位于布阵外，全部可用格在布阵和开打两种镜头中完整可见。实测暂停冻住水纹，继续交手恢复流动，近看仍选到药篓 12→6 的原棍击。正篇交割照常记一时辰。
- 960×600 原生补运从旧档实打到 5/8，按拍复盘、存读、返山和复命通过 48 项。Chrome 实点暂停、继续及逐拍复盘，截取河面验证暂停和复盘静止、继续后恢复流动。免费演练返回封面无存档，浏览器和 WebGL 未见报错。
- 原生重开、同场景师父对白与选择听教另通过 16 项。初稿和最终构图、前后动作状态截图在 `.local/qa/shu-bridge-river/`。
- 49 组状态测试共 3631 项通过。石桥 3536 种布阵结算与前版逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 847 个构建输入、1109 个字库码位及新旧各七个 Web 文件。Windows 实机、实体触控、设备听感及玩家验收待验证。
- 玩家验收点是先看两端石阶与岸坡，再开打一倍速，看桥下浅纹是否足够轻。暂停时仍能读清全盘，收场可点第五拍近看棍击。

## 2026-12-01 · 桥头回报

石桥首趟、补运与封面演练的收场按本局实际拍数显示药篓耐久。点耐久下降的一拍会选中造成该拍最终耐久的攻击记录，可以继续近看或重放。点耐久不变的一拍可查看当时站位。回到收场可继续原交割或重摆。正式回执只在当前药铺已有回条时提供去看回条，另可从返山石阶走回听雨廊。走去药铺时沿用原事件，返山抵达石阶才触发原来的一时辰旅程，复命继续用原师父行动。[X1 本机试玩](http://127.0.0.1:18820/bridge-receipt/) · [收场界面](../scripts/formation_skirmish/bridge_formation_view.gd) · [回执路线](../scripts/formation_skirmish/first_town_handoff_mode_view.gd)

- X1 原生 1152×720 首趟实打 6/12，点第五拍直达棍击，正式交割、存读和走到苏阿禾的原回条事件共通过 44 项。960×600 首趟实打第六拍 6→0，点该拍核对失守。现场收场、存读、从回执原路返山并免费向师父复命，共通过 48 项。两趟各只结算一次原护运。
- 960×600 原生补运从旧档实打至 5/8，点第二拍回看 8→5，正常存读后从回执返山并完成原补运复命，48 项通过。
- 960×600 封面演练通过 57 项。同阵两令分别打出 0/12 和 12/12，再换回澜在第五拍守到 12/12，时间线上第六拍随实际提前结束消失。复盘往返恢复焦点，免费演练不写正篇存档。原生重开、同场景师父对话和选择听教另通过 16 项。
- Chrome 从封面实打到第五拍耐久下降，从该按钮进入对应复盘后回收场。另读入原生实打形成的正篇回执并点击返山，保存后确认实际返山费用一时辰与护药结算次数为一。浏览器与 WebGL 未见报错。截图和日志在 `.local/qa/shu-bridge-receipt/`。
- 49 组状态测试共 3631 项。石桥 3536 种布阵结算与上版逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 843 个构建输入、1109 个字库码位及新旧各七个 Web 文件。Windows 实机、实体触控、设备听感及玩家验收待验证。
- 玩家验收点是看见耐久下降时能否不翻找战报，直接点到对应棍击，再从正式回执选药铺或返山。

## 2026-12-01 · 桥上交锋

石桥首趟、补运和封面演练沿用原有两名拦路客。拦桥客抬棍、前脚探出，出手时按药篓高度压肩。侧路客转肩蓄势，出刀时由 3D 刀锋生成轨迹，隔两格的出手保留通往实际目标的刀风。命中短停在动作接触位。逐拍复盘的近看显示蓄势，重放达到相同的接触姿势和扣减时机，播完返回动作前。[X1 本机试玩](http://127.0.0.1:18820/bridge-motion/) · [人物动作](../scripts/formation_skirmish/bridge_bandit.gd) · [素材来源](../art/manifest.jsonl)

- X1 原生实打首趟 1152×720、补运及封面演练 960×600，分别通过 60、59 和 57 项。首趟和演练的第一拍侧刀使听岚从 14 降至 10，第五拍木棍接触让药篓从 12 降至 6。补运第二拍药篓从 8 降至 5。暂停中刀尖和气血保持，横刀的三维轨迹在接触帧可见。近看重放两种攻击后复原，正式交割各记一时辰。
- Chrome 实点封面演练、首拍预演、开打、复盘、再布阵与回封面。在第五拍近看重放棍击，核对重放结束后回到同一蓄势画面。未生成正篇存档，浏览器与 WebGL 无报错。截图与记录在 `.local/qa/shu-bridge-motion/`。
- 960×600 原生重开再进听雨廊，实点师父对话与听教选项，通过 16 项。49 组状态测试共 3631 项通过，石桥 3536 种布阵结算与上版逐字节一致。
- X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 842 个构建输入、1109 个字库码位及新旧各七个 Web 文件。Windows 实机、实体触控、设备听感及玩家验收待验证。
- 玩家验收点是把砚秋摆进「可截路」，以一倍速观察第一拍侧刀和第五拍棍击。收场近看这两拍，辨认兵器、出手方向与气血或耐久变化发生的顺序。

## 2026-12-01 · 石桥来路

正式首趟及封面首趟演练使用石桥原有 3D 场地和听岚原画。开场对白压在透明渐变的前景底边，青色六角格仍可操作。拦桥客的淡金箭头来自当前布阵前两拍，标出他经过的首个合法布阵格。若站位截住原路，箭头跟着实际预演改道。逐拍预演、交手和复盘收起开场标记和立绘，交手用近一些的全阵镜头，回到收场用实际耐久和挡伤结果选择原对白。[X1 本机试玩](http://127.0.0.1:18820/bridge-approach/) · [桥面演出](../scripts/formation_skirmish/bridge_formation_stage.gd)

- X1 原生 1152×720 从首次抵达集镇的存档实走药铺、逐匾复核、上桥、布阵、自动交手、复盘和保存交割回执，63 项通过。960×600 读取旧版按记号分装的存档实打近岸护药，57 项通过。实测两局药篓使用各自的真实落点，开场和交手的全部可用格均在画内，交割各结算一时辰。
- X1 原生 1152×720 封面演练通过 52 项。Chrome 也实点落位、首拍预演、交手、复盘、再摆及回封面，未生成正篇存档。浏览器与 WebGL 未见错误。截图与日志在 `.local/qa/shu-bridge-approach/`。
- 960×600 原生从旧档走正常重开流程，再进听雨廊与师父对话并选择听教，16 项通过。
- 49 组状态测试共 3631 项通过。石桥两种命令共 3536 个布阵的结算与上一版逐字节一致。X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 隔离导入、启动及 Web 和 Windows x86-64 导出通过。核对 841 个构建输入、1109 个字库码位及新旧各七个 Web 文件。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是从封面进「石桥演练 · 免费」，选砚秋并点「可截路」标出的格，确认淡金前路改道，再打完查看听岚的实际收场对白和首拍复盘。

## 2026-12-01 · 竹径紧结

西街扣绳学成后，后山正式试剑可以看紧结何时会触发。当前布阵没有机会时，按钮会说明要等药篓受损并留在相邻格。可触发时，预演使用真实拍数、动作前站位和耐久。实战两手伸向药篓绑带，收绳与耐久更新同步。逐拍复盘从侧面近看并重放同一个紧结，放完恢复动作前耐久。正式回执记下实际修复量和最后药篓余量。[X1 本机试玩](http://127.0.0.1:18820/trial-knot/) · [紧结演出](../scripts/formation_skirmish/bamboo_trial_knot_stage.gd) · [素材清单](../art/manifest.jsonl)

- X1 原生 960×600 与 1152×720 各通过 65 项。从上一版实学扣绳并练剑的存档续入，两人实际落位，验证一倍速下收绳前耐久为 6、接触时为 10、收场为 4。演练封面无借招，正式回执记一次紧结补 4 和一时辰，并用正常加载恢复。
- 实战暂停保留绳结姿势。复盘侧面近景的标题保持第三拍，可慢放整段或在收绳中止，恢复耐久 6 的画面和砚秋剑具。源码与原生画面证据在 `.local/qa/shu-trial-knot/`。
- 原生重开清除扣绳与原档状态，并重新实点听雨廊师父对话和调息选择，16 项通过。
- Chrome 从上一版实际习得扣绳的存档续玩，点击布阵、紧结预演、实战、侧面近看和重放，读回回执确认只结算一次正式试剑、实际补 4 点且收场为 4/12。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3631 项通过，其中新增五项对照同样布阵的已学与未学结果、预演与实际事件。1578 种切磋和松院、1836 种后山试剑及 3536 种石桥两令的结算与前版逐字节一致。
- X1 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 隔离导入、启动、Web 及 Windows x86-64 导出通过。核对 840 个构建输入、1109 个字库码位及新旧各七个 Web 文件。Windows 实机、设备听感、实体触控和玩家验收待验证。
- 玩家验收点是把砚秋摆在药篓左邻，听岚放在下排从左数第二格，用基础剑式迎敌。看第三拍紧结，实打确认耐久 6→10，最终保住 4 点，再从收场复盘近看。

## 2026-12-01 · 下山问药

首次回廊复命的回报显示现在出发的抵达时辰，以及苏阿禾届时仍在收货还是有空匾待还。按「下山」执行一次原旅行，从首次抵达回报可以直接选药铺，砚秋沿现有石路走近再进入对话。验货和问空匾按实到时辰使用原有城镇规则，复命和看预告保持原费用。[X1 本机试玩](http://127.0.0.1:18820/first-town/) · [首次下山入口](../scripts/formation_skirmish/first_town_handoff_mode_view.gd)

- X1 原生 960×600 从新局完成听教、练剑和复命，午时抵达，走到药铺逐匾复核，存读后从交运木牌进入正式石桥战场，71 项通过。
- X1 原生 1152×720 续入上一版正式试剑失守后的复命存档，申时抵达。走到苏阿禾处接匾，再赴西街学扣绳。存读后返回后山，实际领到下一次练剑的五点修为，并在正式试剑确认「紧结」随已学武学进入战场，62 项通过。
- Chrome 从试剑后档案继续，点击回报里的下山、保存并刷新，在恢复的抵达回报点药铺。真实抵达苏阿禾处并接下空竹匾，计数只记一次旅行，步行和接匾保持原时辰。浏览器及 WebGL 未见报错。截图和日志在 `.local/qa/shu-first-town/`。
- 原生读取抵达档后从正常按钮重开，确认回到第一天听雨廊，旧回报与前往药铺的入口随进度重置。49 组状态测试共 3626 项通过，1578 种切磋与松院、1836 种后山试剑及 3536 种石桥两令的结算与前版逐字节一致。
- X1 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 838 个构建输入、1109 个字库码位及新旧各七个 Web 文件。Windows 实机、设备听感、实体触控与玩家验收待验证。
- 玩家验收点是用同一个第一天开局对照练一式后下山和先花一时辰试剑再下山。前者午时到，可选逐匾复核，后者申时到，可向苏阿禾问空匾并随罗松年学扣绳。

## 2026-12-01 · 回廊复演

后山正式试剑把实际开局、当时的修习条件和药篓余量带进原回执。第一次回廊复命可查看最近一次完成的正式战报。完成原有师徒对话后，回报并排显示实战结果和同阵换令的预计耐久。点「同阵复演 · 免费」重新开局，使用当时的两人站位、学过的剑式和本局起手，预选另一条听岚命令。可自由换令、摆阵、开打及复盘，回到听雨廊时延续原回报。[X1 本机试玩](http://127.0.0.1:18820/trial-study/) · [开局与存档规则](../scripts/formation_skirmish/trial_formation_session.gd)

- 正式试剑仍以原回执结算一时辰。复命对话、查看比较、免费复演和重试由原养成状态提供上下文。玩家可以选稍后回报，或完成回报后继续下山。
- X1 原生 960×600 和 1152×720 各通过 84 项。迎敌实打失守后回廊，两种布局均核对过稍后回报、完成原对白、存读、按原阵换守篓实打保满 12/12、再次开局和返回。复演前后的正篇状态完全一致，之后成功用原有时辰下山。
- Chrome 从原生实打失守后的正式存档续入，实点完成复命、保存刷新、进入同阵复演并返回听雨廊。再次保存读出的正篇状态与进入复演前一致。浏览器及 WebGL 未见报错。截图和日志在 `.local/qa/shu-trial-study/`。
- 49 组状态测试共 3626 项通过，新增七项覆盖真实开局、师徒复命、档案还原、原武学和演练前后状态。1578 种切磋与松院、1836 种后山试剑、3536 种石桥两令结算与前版逐字节一致。
- X1 的 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 836 个构建输入、1109 个字库码位与新旧各七个 Web 文件。Windows 实机、实体触控、设备听感与玩家验收待验证。
- 玩家验收点是让右上位以基础剑式迎敌失守，回听雨廊完成复命，直接按原阵换守篓实打。再回廊收下回报，查看时辰是否仍可用于下山。

## 2026-12-01 · 竹径看招

「看第 N 拍」在原 3D 棋盘显示迎敌和守篓首次分出耐久的交手。角色摆到该动作前的实际落脚格，箭头标实际出手和目标，顶部显示这一拍的药篓耐久变化。点另一条命令会留在同一拍换看那条走法。改招即时重算。返回布阵或选择人物卡后可继续摆位，直接开战使用原开局和当前命令。[X1 本机试玩](http://127.0.0.1:18820/trial-detail/) · [竹径界面](../scripts/formation_skirmish/trial_formation_view.gd)

- X1 原生 1152×720 通过 85 项。在右上预设比较第五拍两条命令并用迎敌实打归零，复盘的实际事件与预计相符。正篇听教并练成回澜后，实拖听岚到右上位、用基础剑式选守篓，从预演直接开战，收到保住 12/12 的一时辰回报并回廊复命。
- X1 原生 960×600 通过 65 项。左下预设比较第四拍，实打迎敌保持 12/12。核对两种布局中的棋子落脚格、人物卡气血、恢复布阵和演练重试。
- Chrome 从封面实际比较两令，关闭并重开预演，再从对照画面开战、查看收场复盘并回封面。未写入正篇存档，浏览器与 WebGL 未见报错。截图与日志在 `.local/qa/shu-trial-detail/`。
- 49 组状态测试共 3619 项通过，新增 34 项核对预演的拍数、动作和动作前站位。1578 种切磋和松院布阵、1836 种原后山试剑及 3536 种含两条命令的石桥护送，结算与前版逐字节一致。
- X1 的 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 导入、启动、Web 和 Windows x86-64 导出通过。核对 835 个构建输入、1109 个字库码位以及新旧各七个 Web 文件。Windows 实机、实体触控、设备听感与玩家验收待验证。
- 玩家验收点是比较右上位第五拍在两条命令下的来势，直接选一条开战，从收场复盘查看同一拍。再摆左下位，确认回澜开局时哪条命令容易保住药篓。

## 2026-12-01 · 竹径演练

在封面进入「竹径守篓 · 免费」，共用正篇的竹径、六角格、木人动作和逐拍复盘。右上格用基础剑式时，守篓能保住 12 点耐久，迎敌时药篓归零。左下格借回澜时，迎敌能保满，守篓时药篓归零。两套预设可继续移动棋子或更换命令，收场按实际开局重来。演练独立于正篇修习与存档。[X1 本机试玩](http://127.0.0.1:18820/trial-practice/) · [演练界面](../scripts/formation_skirmish/trial_practice_view.gd)

- X1 原生 960×600 与 1152×720 分别实打两套预设，各通过 74 项。实际结果与预判一致，复盘打开真实交手，重试还原布阵并回满耐久。后续正式练松风剑进试剑时，演练借用的回澜未加入已学剑式。
- Chrome 从封面实打两套预设，完成复盘、同阵重试、改阵及返回封面，浏览器档案中没有新增正篇存档。浏览器与 WebGL 未见报错。截图和日志在 `.local/qa/shu-trial-practice/`。
- 49 组状态测试共 3585 项通过。新检查覆盖两套预设的相反结果、合法重试布阵和正篇武学隔离。1578 种切磋和松院布阵、1836 种原后山试剑及 3536 种含听岚命令的石桥护送，结算与前版逐字节一致。
- X1 的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`，工作树含未提交改动。Godot 4.7.2 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 834 个构建输入、1109 个字库码位和新旧各七个 Web 文件。Windows 实机、实体触控、设备听感与玩家验收待验证。
- 玩家验收点是从封面在两套布阵各打一局，查一次逐拍复盘，再摆回上一套自行换一条命令，看看能否从战前预计读出选错的代价。

## 2026-12-01 · 竹径守篓

后山试剑布阵时可给听岚下令迎敌或守篓。迎敌照最近的木人接战，守篓沿合法格回到篓旁并就近出手。两张按钮按同一站位、同一剑式各跑一场，显示药篓收场耐久和首次差别。换命令、站位或剑式会重算，前两拍预演同时画出听岚的实际走法。开打后锁定该令，留守和出手进入逐拍复盘，正式回报记录所选命令和实际耐久。[X1 本机试玩](http://127.0.0.1:18820/trial-orders/) · [命令规则](../scripts/formation_skirmish/trial_formation_rules.gd)

- X1 原生 960×600 用右上相邻格与基础剑式实打守篓，67 项通过，药篓保住 12/12。1152×720 同阵实打迎敌，57 项通过，药篓归零。再用左下相邻格与回澜实打迎敌，66 项通过，药篓保住 12/12。960×600 同阵实打守篓，58 项通过，药篓归零。四局的实际首两拍、逐拍耐久、复盘、一时辰回执和读档相符。两次胜局均回听雨廊复命。
- Chrome 实拖到右上相邻格，切换命令核对前两拍走法，按守篓实打并存读。档案记录试剑一次、药篓 12/12 和所用命令。浏览器和 WebGL 未见报错。截图及日志在 `.local/qa/shu-trial-orders/`。
- 49 组状态测试共 3574 项通过，其中新增 50 项核对两种命令的相反胜负、回护走位、逐拍耐久和战中锁定。1578 种切磋和松院、1836 种旧后山试剑与前版结算逐字节一致。复用走位的石桥用迎敌和守篓分别重算，共 3536 局，前后结算逐字节一致。
- X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 832 个构建输入、1109 个字库码位和新旧各七个 Web 文件。Windows 实机、实体触控、设备听感与玩家验收待验证。
- 玩家验收点是保持砚秋原位，让听岚在药篓右上相邻格用基础剑式比较两令，再换到左下相邻格用回澜。分别用守篓和迎敌打一场，确认何时该留在篓旁、何时要抢先接敌。

## 2026-12-01 · 竹径木阵

撞阵木人先收回横木，俯身发力时，两条导轨随撞杆伸出。撞杆到药篓边时短停，耐久和火星随实际命中更新。扫阵木人先转腰带棍蓄势，长棍挥过来势的方向后回架，底座留在原格。近看保留接触前的姿势，重放取同一件木具的动作。回澜先把木人截退时，场上按原战斗事件显示击退。[X1 本机试玩](http://127.0.0.1:18820/trial-exchanges/) · [木人动作](../scripts/formation_skirmish/bamboo_trial_exchange_stage.gd) · [素材清单](../art/manifest.jsonl)

- X1 原生 960×600 基础剑式实打通过 164 项。第一拍扫阵木人转腰蓄棍，扫击与实际受击路线对齐。第二拍撞杆先收回，篓仍为 12，接触篓沿才变 6。命中火星沿实际杆头出现，药篓留在原格。两次近看和重放均核对实际姿势、位置及气血，收场后存读并回廊复命。
- X1 原生 1152×720 回澜通过 132 项。实打推开撞阵木人两格，药篓维持 12/12，撞杆未触发，扫棍照实际出手播放。逐拍重放击退后，收下一时辰回报、读档及复命均通过。
- Chrome 实打基础剑式，点第二拍袭篓记录进入近看并重放。画面在动作结束后回到同一蓄势姿态。刷新可读到药篓 6/12 且只结算一个时辰的回执。浏览器与 WebGL 未见报错。截图和日志在 `.local/qa/shu-trial-exchanges/`。
- 49 组状态测试共 3524 项通过。1578 种切磋与松院阵法、1768 种石桥护送及 1836 种后山试剑与前版结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 831 个构建输入、1109 个字库码位和新旧各七个 Web 文件。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是以一倍速看第一拍扫阵木人转腰、第二拍撞阵木人触篓，再在复盘里分别点两次木人的动作，比较各自的起手和命中。

## 2026-12-01 · 竹径试剑

正式后山试剑走进开在竹坡之间的土径。竹节、细叶、踏石和落叶为原创三维几何，侧光让竹影投在土路。旧山石仍落在原规则格，竹林沿棋盘外围展开，药篓和来敌路线留在开阔处。布阵能看到整条坡路，交手镜头固定靠近并容纳全部棋格，近看跟随所选事件。沿用已有 2D 头像、布阵、药篓规则和师门回执。[X1 本机试玩](http://127.0.0.1:18820/bamboo-trial/) · [竹径场景源码](../scripts/formation_skirmish/bamboo_trial_stage.gd) · [素材清单](../art/manifest.jsonl)

- X1 原生 960×600 基础剑式通过 129 项，实打药篓 12→6。1152×720 回澜通过 126 项，实打击退两格并保住 12/12。两种尺寸用真实投影检查所有可用格的边和人物中心，布阵与实战均无竹秆或叶片遮挡采样点，山石与阻挡格对齐。两局完成暂停、近看重放、一时辰回报、读档及回廊复命。
- Chrome 从新局实点听教和修习回澜，进入竹径后拖听岚并换基础剑式。核对新场景、来势、耐久扣减、逐拍复盘及刷新续玩。实际档案记一次试剑，药篓 6/12。浏览器与 WebGL 未见报错。日志和截图在 `.local/qa/shu-bamboo-trial/`。
- 49 组状态测试共 3524 项通过。1578 种切磋与松院阵法、1768 种石桥护送、1836 种后山试剑与前版结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 的隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 829 个构建输入、1109 个字库码位和新旧各七个 Web 文件。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是从首次练剑带回澜进竹径，在一倍速下分辨远侧扫阵木人、近侧冲击和药篓受击格，再在第二拍近看重放。

## 2026-12-01 · 剑坪落位

免费和正式剑坪的「预演」加入「首拍落位」。按所选起手，让每个合法布阵格各跑一次原第一拍。红格显示实际损血，金格表示守势减伤后仍有损血，青格表示首拍保住气血。当前落位同时显示实际出手、移步、挡伤与退路。点格或拖人继续布阵，换招即时重算，开打前收起预演。首战与上侧复试各用实际地形和来招。[X1 本机试玩](http://127.0.0.1:18820/duel-landings/) · [落位试算](../scripts/formation_skirmish/duel_formation_rules.gd)

- X1 原生 1152×720、960×600 免费试招各通过 62 项。核对 18 个合法格、贴身格随剑式在红、金、青之间切换、拖放、普通次拍预演、首拍实战及退出。默认回澜推开两格，首拍仍 16 气血。上侧被山石挡住，首拍由 16 降至 10。960×600 正式松风通过 34 项，核对已学招式、实际挡 3、一次时辰结算及存读。
- Chrome 在同一贴身格实际切换三式，核对画面分别出现红、金、青。实点换位、关预演、开打、选首拍复盘，再看上侧并返回封面。前后无正篇存档，浏览器及 WebGL 未见报错。截图与日志在 `.local/qa/shu-duel-landings/`。
- 49 组状态测试共 3524 项通过，其中新增 292 项核对首战和上侧四种起手的逐格预演、实际首拍、占格排除和状态隔离。1578 种切磋和松院阵法、1768 种石桥护送、1836 种后山试剑与前版结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 826 个构建输入、1109 个字库码位和新旧各七个 Web 文件。Windows 实机、实体触控、设备听感与玩家验收待验证。
- 玩家验收点是用同一个贴身格比较三式，再把回澜带到上侧，核对收场复盘中山石挡路后的首拍回刺。

## 2026-12-01 · 剑坪剑光

免费与正式剑坪、松院使用剑尖和护手的三维轨迹绘制剑光。穿云用贴近剑尖的细蓝轨迹，回澜用青色弧面，斜影用较宽的淡紫横扫。剑光随动作出现并淡去，在战场里参与深度遮挡。原六角格仍标明攻击范围、实际受击格和回澜落点。暂停与命中短停会停住剑光，近看重放按同一记出手重新绘制。封面试剑可借穿云，正篇仍从已有修习取得上阵权限。[X1 本机试玩](http://127.0.0.1:18820/blade-trails/) · [剑光几何](../scripts/formation_skirmish/jiang_blade_trail.gd)

- X1 原生免费穿云在 1152×720、免费回澜和斜影在 960×600 各通过 29 项。核对一倍速下真实剑尖与轨迹终点、暂停前后几何一致、近看回放后清除剑光及回到封面。穿云隔两格扣 4 点，回澜命中后退两格，斜影同一动作击中三具木人。正式穿云及复试通过 79 项，正式松风挡伤与上侧回澜受阻通过 530 项。
- Chrome 从封面实打回澜，采集一倍速和近看慢放的剑光，确认回放结束恢复所选复盘画面，并返回封面。未生成正篇存档，浏览器与 WebGL 未见报错。截图与日志在 `.local/qa/shu-blade-trails/`。
- 49 组状态测试共 3232 项通过。用相同脚本核对 1578 种切磋和松院阵法、1768 种石桥护送与 1836 种后山试剑，前后版结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 825 个构建输入、1109 个字库码位和新旧各七个 Web 文件。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是以一倍速分别打一场两格穿云、近身回澜及松院斜影，比较剑光形状、来势和实际受击格是否容易对上，再用近看重放核对。

## 2026-12-01 · 松风横剑

从已有江砚秋剑术样本取横向剑姿，接入正式切磋和免费试剑。实际带守势的来招起手时，砚秋面向来势举剑。接触时短停，来招剑光落在砚秋剑身上，挡伤与剩余气血同时出现。实战按原规则自动走位和出剑，收势留在同一格。近看静帧保留接招前的姿势与气血，重放再走完整接触。[X1 本机试玩](http://127.0.0.1:18820/jiang-guard/) · [剑术动作来源](../assets/art/sword_jiang/source.json)

- X1 原生 1152×720 和 960×600 各通过 530 项。正式切磋实打松风挡 3 点，横剑时气血仍为 16，碰剑时降至 13，砚秋留在原格。近看慢放重现同一次接招，回澜复试仍由原山石挡路。960×600 基础剑式另通过 67 项，听岚回刺扣 6 点并播放普通受击，正式回执和读档通过。
- Chrome 从封面实打免费试剑，点选首拍的听岚回刺，核对近看、慢放、收起复盘及重打一局。浏览器和 WebGL 未见报错。截图与日志在 `.local/qa/shu-jiang-guard/`。
- 49 组状态测试共 3232 项通过。1578 种切磋和松院阵法、1836 种后山试剑及 1768 种石桥护送与前版结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 823 个构建输入、1109 个字库码位及新旧各七个 Web 文件。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是同一站位分别用松风和基础剑式开打，观察听岚回刺时的肢体动作，以及气血是否在碰剑时变化。

## 2026-12-01 · 石桥药篓

石桥首趟、补运、免费演练及后山试剑的药篓使用程序建模的竹编篓、木盖、束带和纸包，可接收光照并投影。扣减耐久时沿实际来势晃动，篓盖随损坏程度逐渐松开，失守时盖与药包散落在原格。紧结按真实修复量收拢盖子。界面沿用原药篓图标和 0/8 标记。静态复盘显示动作发生前的样子，慢放在实际接触时同步更新模型、耐久与格旁短牌。[X1 本机试玩](http://127.0.0.1:18820/woven-basket/) · [竹篓模型](../scripts/formation_skirmish/medicine_basket.gd)

- X1 原生 1152×720 免费石桥通过 183 项。核对 2→0 来招前的松盖、接触后的倒伏与三个散落药包，以及重摆后闭合。实截图确认命中短停时格旁已换成扣损提示。960×600 正式补运通过 99 项，核对 8→5 的挡伤、松盖与重放，保留一时辰回执及返山复命。
- 正式石桥首趟通过 33 项，实打 12→6 并保存交割回执。960×600 后山正式试剑通过 118 项，核对起手、真实扣减、松盖、复盘及回廊续接。另用独立后山事件测试通过 10 项，从实际紧结规则动作验证 6→10 时篓盖在同一帧收拢。修正紧结交手信号的数组类型，实测信号及外观同时更新。
- Chrome 实打免费补运，对照前版同一格的失守画面，确认新竹篓和散落物仍在场。近看、重放及重摆通过，浏览器和 WebGL 未见报错，且没有写入正篇存档。截图及日志在 `.local/qa/shu-woven-basket/`。
- 49 组状态测试共 3232 项通过。1578 种切磋和松院阵法、1836 种后山试剑及 1768 种石桥护送与前版结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 822 个构建输入、1109 个字库码位及新旧各七个 Web 文件。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是实打一次默认补运，再用近看重放 2→0，比较命中前松着的篓盖和命中后留在原格的药包。重摆后查看盖好并装满的样子。

## 2026-12-01 · 守篓见招

在免费石桥、正式首趟、次日补运和后山试剑沿用松院名牌做法。未参与本招的棋子以短血条显示，药篓常驻显示当前与最大耐久。起手用金边标出手者，浅边标目标。接触时才用青边标实际护篓者、暖红标受损目标，保留药篓脚边的实扣和护篓线。随下一次交手换掉旧来势。失守后红边的 0 耐久仍标在原格。静态复盘显示选中动作开始前的阵地，慢放在实际接触时更新名牌和耐久。[X1 本机试玩](http://127.0.0.1:18820/escort-contact/) · [战场名牌](../scripts/formation_skirmish/formation_skirmish_stage.gd)

- X1 原生 1152×720 正式首趟通过 33 项，近岸实打 12→6，按原一时辰结算并读回存档。960×600 正式补运通过 97 项，实打核对起手 8/8、接触 5/8、三方名牌、青色护篓和近看慢放，收场回执保存 5/8 并返山复命。后山试剑在 960×600 与 1152×720 分别通过 117、114 项，比较同场回澜击退带来的 12/12 和基础出剑后的 6/12，后续动作会清除旧袭篓标记。
- X1 原生 1152×720 免费石桥通过 182 项。补运最后一击在实战结果和近看慢放均标 0/8，静态复盘显示受击前的 2/8。Chrome 从封面实打同一补运，核对失守、复盘、慢放和重摆，前后无正篇存档。浏览器及 WebGL 未见报错。截图和日志在 `.local/qa/shu-escort-contact/`。
- 49 组状态测试共 3232 项通过。1578 种切磋和松院阵法、1836 种后山试剑及 1768 种石桥护送与前版结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 819 个构建输入、1109 个字库码位及新旧各七个 Web 文件。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是观察普通走位时的药篓耐久。下一次袭篓时顺着来势找实际护篓者，确认牌边与真实扣减同步。免费补运用回澜走默认阵形，失守后从红边 0/8 对照回看的 2→0。

## 2026-12-01 · 松门剑坪

免费试剑、正式切磋和上侧复试共用《蜀》自己的 3D 石院。砌石平台接南阶、山门阶道和有青瓦、木柱、纸灯的回廊，东侧用松树和花池收边。模拟的侧光让屋檐和树冠向石板投影。布阵视野较宽，可同时看到出入口与布阵格，开打恢复较近的整盘镜头。沿用现有 2D 立绘和手绘远景，三处山石留在原阻挡格。[X1 本机试玩](http://127.0.0.1:18820/mountain-duel-court/) · [剑坪布景代码](../scripts/formation_skirmish/mountain_duel_court_stage.gd)

- X1 原生 1152×720 通过 97 项，960×600 按正常正式收场通过 100 项。核对 32 个无障碍六角格的地面和人物高度视线、三处准确的占格山石、四批石板及实打的守势和退格。960×600 第一遍在正式切磋仍打开时结束测试，脚本进程退出超时，正常收场的复测退出成功。共用瓦顶做法的木人冲阵另通过 323 项。
- Chrome 从同一封面位置分别打开原剑坪和新院落，实际打完新场地两局，核对石坪上的起手与松风挡招，以及上侧复盘的山石阻挡。浏览器与 WebGL 未见报错。截图与日志在 `.local/qa/shu-mountain-duel-court/`。
- 49 组状态测试共 3232 项通过。1578 种切磋和松院阵法、1836 种后山试剑及 1768 种石桥护送与前版结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 818 个构建输入、1109 个字库码位及新旧各七个 Web 文件。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是从封面试剑拖砚秋到回廊前的青格，确认阴影下的落点与人物清楚。再在上侧用回澜，观察旁边山石挡路的缘由，并在逐拍复盘定位同一格。

## 2026-12-01 · 封面试剑

从「初次下山」封面直接打开剑坪试招，与木人演阵和石桥演练并列。首战采用正篇首次切磋的对手位置，砚秋默认站在听岚正左一格，起手松风。切到上侧即用正篇复试阵地，起手回澜。两种阵地均可改站位与起手、看两拍预演、自动交手、逐拍复盘，或按本局原站位再试。[X1 本机试玩](http://127.0.0.1:18820/duel-practice/) · [独立演练棋盘](../scripts/formation_skirmish/duel_formation_session.gd)

- X1 原生 1152×720、960×600 各通过 88 项。实际从封面体验首战挡 3 点、上侧山石挡路和首战退两格。重摆读回玩家所选的剑式及移动后的起点。返回封面后可进入原木人和石桥演练。新开正篇，正式切磋仍须按原规则先学会剑式。
- Chrome 从前版保存练过穿云的后山进度，在新封面实打两局并复盘，比对存档字节完全一致。刷新继续正篇后打开切磋，起手仍只有基础剑式和穿云剑。浏览器与 WebGL 未见报错。日志与截图位于 `.local/qa/shu-duel-practice/`。
- 49 组状态测试共 3232 项通过。1578 种切磋和松院阵法、1836 种后山试剑及 1768 种石桥护送与「剑坪接招」的结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 816 个构建输入、1109 个字库码位及新旧各七个 Web 文件。Windows 实机、实体触控、设备听感及玩家验收待验证。
- 玩家验收点是从封面直接打完第一局，再用上侧阵地看山石阻挡。将回澜用于首战阵地的近身位置，比较受击、退两格及上侧在原地停住，之后返回封面继续正篇。

## 2026-12-01 · 剑坪接招

从 v62 后山演阵复用斜俯视棋盘，从现有切磋复用立绘、布阵预演和实战复盘。剑坪边框收窄，交手用固定近景，整张棋盘仍在视野内。沿用《承平》的命中短停和原战斗事件，将来势指向目标，实际挡伤写在守势角色脚边，最后标出击退落脚格或挡路的山石。布阵和收场返回原视角，逐拍复盘可再次定位和重放。[X1 本机试玩](http://127.0.0.1:18820/duel-contact/) · [切磋战场](../scripts/formation_skirmish/duel_formation_stage.gd)

- X1 原生 1152×720 通过 514 项，实打松风剑，看听岚回刺被挡 3 点、砚秋气血 16→13，并在上侧复试看回澜命中后被山石挡住。960×600 通过 267 项，实打回澜，听岚先受击、后退两格至原规则的落点。两种尺寸检查整盘边缘、布阵、暂停、复盘及原一时辰收场。1152×720 穿云首胜、旧档读回及复试另通过 79 项。
- Chrome 从新篇练松风剑，实际布阵并打完首战。逐帧核对来势和挡伤两段画面，点选第一拍的回刺并重放，收下首胜回报后刷新读档。回执记一时辰与首次的六点剑术。浏览器与 WebGL 未见报错。截图及日志在 `.local/qa/shu-duel-contact/`。
- 49 组状态测试共 3232 项通过。1578 种切磋和松院阵法、1836 种后山试剑及 1768 种石桥护送同「松院看招」结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 815 个构建输入、1109 个字库码位以及新旧各七个 Web 文件。Windows 实机、实体触控、设备听感及玩家验收待验证。
- 玩家验收点是用一倍速看一次松风剑收守后被直刺，再看一次回澜剑命中后的完整退步。比较实战中能否用脚下的六角格分清原受击处、最终落点和山石。

## 2026-12-01 · 松院看招

免费及正篇松院开打后，用短血条表示暂未参与这次交手的棋子。起手时金边标出手者，浅边标来势目标。实际扣血时目标牌边转红，同时显示现有气血。斜影一次扫中多具木人时一并标出，退阵者在受击时短暂显示零气血。布阵、收场和复盘继续显示仍在场者的完整名牌。[X1 本机试玩](http://127.0.0.1:18820/courtyard-focus/) · [战场名牌](../scripts/formation_skirmish/formation_skirmish_stage.gd)

- X1 原生 1152×720 和 960×600 免费演阵各通过 323 项。默认冲阵从走位时的短血条切到普通扫击及木轮撞中的两张牌，跟随气血变化。换位后木轮冲空。原阵实打斜影同时显示三个被击中的木人。暂停、慢放和重摆分别核对气血、名称及阵形。
- 960×600 正篇酉时通过 95 项，实打核对名牌和红格同步、晚间复盘及跨日结算。Chrome 实点默认阵和换位接应阵，逐帧核对出手金边、目标浅边、命中朱边及旁侧短血条，完成冲中、冲空和复盘。浏览器与 WebGL 未见报错。
- 49 组状态测试共 3232 项通过。1578 种切磋和松院阵法、1836 种后山试剑及 1768 种石桥护送与「松院两路」的结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 814 个构建输入、1109 个字库码位及新旧各七个 HTTP 文件。日志和截图位于 `.local/qa/shu-courtyard-focus/`。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是用一倍速打默认冲阵，跟随中阵木人扫击以及木轮撞击时的两张名牌，观察听岚哪一刻实际掉血。再用斜影对照同一剑打中的多个木人，或在复盘中找回全阵姓名。

## 2026-12-01 · 松院两路

在正篇和免费松院的「路线预演」并列砚秋中路与南路两种走法。两项各自在同一阵形中实算第一击的对象、拍数和出手前剩余气血。首击前已退阵或收场前未打到木人也直接显示。点一项即可采用并查看场上路线。换站位、目标、剑招或听岚指令会同时更新两项。布阵结束后收起对照，实战与复盘继续使用实际交手事件。[X1 本机试玩](http://127.0.0.1:18820/courtyard-routes/) · [路线界面](../scripts/formation_skirmish/wooden_formation_view.gd)

- X1 原生 1152×720 和 960×600 各通过 90 项。默认中路第 5 拍首击、此前气血 11/16，南路第 8 拍、此前气血 2/16。换位并指定南阵后，中路首击前退阵，南路实际第 7 拍首击、此前气血 7/16。原生实打对照首击事件、复盘、正式首胜入阵后一时辰结算、回廊及重置。
- Chrome 在封面演阵实点切南路、换穿云并观察重算。续入旧首胜档，进入正篇后点南路、打完整场并保存。回报记录南路入阵以及一次时辰结算。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3232 项通过。1578 种切磋和松院阵法、1836 种后山试剑及 1768 种石桥护送与「松院暮色」的结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 813 个构建输入、1109 个字库码位及新旧各七个 HTTP 文件。日志与截图位于 `.local/qa/shu-courtyard-routes/`。Windows 实机、实体触控、设备听感及玩家验收待验证。
- 玩家验收点是默认阵形先比较第 5 拍的中路和第 8 拍的南路，再把砚秋拖到木栅左邻、指定南阵为起手目标。对照一条路线首击前退阵、另一条路仍可出剑，再选一条实打核对。

## 2026-12-01 · 松院暮色

正式木人阵和正篇内的免费演阵读取入场时辰。白日沿用原有光照，申时以暖侧光让柱影横过石板，酉时让庭院转入冷色并点亮回廊两盏原有灯笼。天色只作用于战场和远景，六角格、立绘和数值提示继续使用原配色。一局内的预演、开打及复盘沿用同一片光照，封面演阵维持白日。[X1 本机试玩](http://127.0.0.1:18820/courtyard-dusk/) · [松院场景](../scripts/formation_skirmish/veranda_courtyard_stage.gd)

- X1 原生 1152×720 和 960×600 各通过 94 项。从剧情首胜入阵看辰时，再用原歇息推进到申时、酉时，取同一阵地和站位对照，底部布阵界面像素一致。酉时正式战实看扫击、暂停、红格、听岚气血和晚间复盘，收场记一时辰进入次日卯时，重开恢复开篇时钟。
- Chrome 续入旧版首胜档，实点歇息并在辰、申、酉三时对照同一演阵。核对场地像素明显变化、底部界面逐像素一致。再打完酉时正式木人阵并复盘，存档写入次日卯时与一次松院结算。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3229 项通过。1578 种切磋和松院阵法、1836 种后山试剑及 1768 种石桥护送与「首胜入阵」的结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 812 个构建输入、1109 个字库码位及新旧各七个 HTTP 文件。日志与截图位于 `.local/qa/shu-courtyard-dusk/`。Windows 实机、实体触控、设备听感及玩家验收待验证。
- 玩家验收点是从后山在白日和酉时各进一次「木人演阵 · 免费」，看廊柱投影和灯笼。再在酉时开一场正式破阵，看接触时的红格、人物后仰和气血变化能否同时辨认。

## 2026-12-01 · 首胜入阵

剑坪首胜回报连接正篇木人阵的原阵。回报按正式行动显示收场一时辰、首胜修为八点。直接入阵显示中路和南路的实际路线预演，仍可修改站位、路线和已学起手。开打前可以返回原回报，检查存档或继续修行。开打后走原有结算和阵后问剑。[X1 本机试玩](http://127.0.0.1:18820/duel-to-courtyard/) · [回报入口](../scripts/formation_skirmish/wooden_formation_mode_view.gd)

- X1 原生 1152×720 和 960×600 各通过 129 项。从开篇听教打到切磋首胜，进入正式松院预演，切砚秋去南路后退回。核对整份回执、时辰与剑术，读档再进入。开打后回到原结算，首闯只记一时辰。再从后山练斜影、同阵破阵并回廊问师傅，核对首胜一次修为 +8 和重开。
- Chrome 用空档听教、练穿云、切磋首胜。实点进松院、换砚秋走南路、退回并保存。重载后从同一回报再入阵，选已学的穿云剑，实打并保存本场结算。存档记录同一角色、一次首胜奖励和一次松院时辰。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3229 项通过，新增覆盖旧首胜回报、免费返回、过期操作和第一拍后的拒绝返回。1578 种切磋和松院阵法、1836 种后山试剑及 1768 种石桥护送与「松院出手」的结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 811 个构建输入、1109 个字库码位及新旧各七个 HTTP 文件。日志与截图位于 `.local/qa/shu-duel-to-courtyard/`。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是首胜后直接看两条入阵路线，先返回核对时辰，再入阵修改砚秋的路线并开始。正式收场时核对一次结算；如果先去练剑，也可从原后山行动进入。

## 2026-11-30 · 松院出手

免费演阵与正篇木人阵沿用「松院交手」的近景。普通出招前给人物留出 0.14 秒蓄力，并以贴石板的金线连起真实出手格与目标格。命中时去掉来势线，实际受击格亮红，气血更新，人物顺来势后仰。木轮命中用更大的后仰幅度，冲空继续播放到空格。逐拍重放继续从记下的事件播放出手与受击。[X1 本机试玩](http://127.0.0.1:18820/courtyard-strikes/) · [战场演出](../scripts/formation_skirmish/formation_skirmish_stage.gd)

- X1 原生 1152×720 和 960×600 各通过 310 项。中阵木人扫击时金线先亮，听岚的气血从 14 降至 9 并背离出手方后仰。下一拍木轮撞中后降至 5。暂停可定格来势或后仰，慢放可对照同一记扫击。重摆后木轮冲向空格。960×600 正篇 90 项通过，走过退阵、学斜影、再战破阵、向师傅复盘和重开。
- Chrome 从封面实点进冲阵。一倍速依次捕捉普通出手的金线与红格、木轮锁格与实际命中，再拖动两人换位并打完整局。在逐拍复盘中核对木轮冲向的空格。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3220 项通过。1578 种切磋和松院阵法、1836 种后山试剑及 1768 种石桥护送与「剑坪试招」的结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 810 个构建输入、1109 个字库码位及新旧各七个 HTTP 文件。日志与截图位于 `.local/qa/shu-courtyard-strikes/`。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是用一倍速打冲阵，先看地面来势和后仰认出普通剑击或扫击的受击者，再对照战报。改站位打第二局，比较木轮撞中听岚和冲向空格时的动作及气血。

## 2026-11-30 · 剑坪试招

正式切磋、复试引入松院和后山的战前拖放、预演菜单与交手人物卡。只有已学进阶起手时才出现对照。两个按钮用同站位和真实规则分别推进两拍，显示砚秋与听岚的气血，并可点选该剑式看投影里的第一、第二拍。换格会重算，改选进阶式会将其与基础剑式比较。交手、复盘和结算沿用正式场次。[X1 本机试玩](http://127.0.0.1:18820/duel-openings/) · [剑坪界面](../scripts/formation_skirmish/duel_formation_view.gd)

- X1 原生 960×600 基础剑式通过 66 项，1152×720 穿云和复试通过 79 项。默认相隔两格时，基础剑式第二拍首击 6 点，两拍后砚秋和听岚各剩 4 点。穿云第一拍首击 4 点，两拍后分别剩 4、6。实际第二拍与卡片预判一致。拖到相邻格重算，再拖回可恢复原预判。首胜回报花一时辰，复试独立结算，未重复发放首胜六点剑术。
- Chrome 从空档听教、练穿云、实点比较两种起手并打完整局，打开实际首拍近看。核对同一角色的两次检查点，切磋花一时辰、首胜加六点剑术。重载后可续玩，浏览器和 WebGL 未见报错。
- 49 组状态测试共 3220 项通过。1578 种正式切磋及松院布阵、1836 种后山试剑与 1768 种石桥护送结算逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 809 个源文件、1109 个字库码位及新旧各七个 HTTP 文件。日志和截图位于 `.local/qa/shu-duel-openings/`。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是练穿云后保留两格距离，比较基础剑式首拍移步及穿云首拍命中，再拖到相邻青格看两项怎样变。

## 2026-11-30 · 后山守篓

第一次练剑回报带入的正式试剑接上松院的交手布局与石桥的药篓反馈。目标和预演菜单在布阵期同屏，拖放根据可见人物选取，支持点格和触摸。开打后棋盘扩展，底部卡显示药篓、砚秋和听岚气血。药篓收到真实攻击才更新耐久，阵地标记和慢放读取同一次实际动作。试剑和石桥共用药篓提示与护篓取格。收取回报沿用原有时辰、武学与师傅对话。[X1 本机试玩](http://127.0.0.1:18820/trial-battle/) · [试剑场景入口](../scripts/formation_skirmish/trial_formation_mode_view.gd)

- X1 原生 960×600 以注入触摸拖听岚通过 115 项，基础剑式实打药篓 12→6。1152×720 鼠标通过 112 项，按住重叠处的听岚并拖到同一格，回澜剑实打截退木人两格，耐久 12/12。两局实点预演、复盘、重放、收取一时辰回报和存读，再回廊完成所选师傅对话。石桥正式补运的相同受击和复命路径通过 88 项回归。
- Chrome 从空档听教、练成回澜、从回报进入试剑。实拖听岚，切到基础剑式并打完整局。核对耐久条在实战中变化，存档写入 6/12 和一次试剑结算。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3220 项通过。1836 种试剑布阵及起手、1578 种切磋及木人阵、1768 种石桥护送与上一版结算逐字节一致。X1 含改动工作树的 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 808 个源文件、1109 个字库码位及新旧各七个 HTTP 文件。日志和截图位于 `.local/qa/shu-trial-battle/`。Windows 实机、实体触控、设备听感及玩家验收待验证。
- 玩家验收点是把听岚移到最上面的青格，预演同一阵的基础剑式和回澜剑，再以一倍速开打。看得出原本会袭篓的木人是实际撞到药篓，还是被刚练成的剑式截退。

## 2026-11-30 · 药篓受击

石桥实际袭篓的出手指向药篓格，接触才显示损伤和挡伤。药篓侧面的短牌显示此次耐久前后值。护篓时以当时弟子脚下的格画青线，未挡住的部分照实际扣除。收场后可在近看和慢放里回看同一笔变化。首趟、补运及免费演练共用场景提示。[X1 本机试玩](http://127.0.0.1:18820/basket-contact/) · [场上提示源码](../scripts/formation_skirmish/bridge_formation_stage.gd)

- X1 原生 960×600 正式补运通过 88 项。来招时药篓维持 8/8，实际接触后标出「药篓 8→5 · 听岚挡 3」，青线从听岚走到的格指向药篓。近看与重放还能核对同一次挡伤。交割花一时辰，5/8 回执可存读并返山复命。1152×720 免费试阵通过 175 项，覆盖完好交割、多局重摆和补运的最后一击「2→0 · 失守」。
- Chrome 从空档实打免费补运，近看确认「2→0 · 失守」在药篓侧面，慢放后恢复到同一帧。重摆与退回封面未写入存档，浏览器和 WebGL 未见报错。同构建的松院锁格回归通过 318 项。
- 49 组状态测试共 3220 项通过。1578 种切磋及松院结算、1768 种石桥结算与木轮锁格版逐字节一致。X1 含改动工作树的 HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 807 个源文件、1109 个字库码位及新旧各七个 HTTP 文件。日志和截图位于 `.local/qa/shu-basket-contact/`。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是用一倍速看袭篓方向、听岚有没有贴到药篓旁，以及耐久条何时变化。收场再点「药篓受击」或挡伤回看，核对格子与交割回执。

## 2026-11-30 · 木轮锁格

在松院交手的固定近景里，把木轮警示放到实际锁定的六角格旁。金色虚线仍从木轮指向原格，旁边短牌随画面上脚下的位置显示格中人物，等人物离开才变成「锁格 · 已空」。实际接触后用暖红标「撞中」，冲空或被回澜截断用浅色标记。逐拍复盘读所选动作的站位与结果，战后和再布阵时清除交手提示。[X1 本机试玩](http://127.0.0.1:18820/charge-tile/) · [场上提示源码](../scripts/formation_skirmish/wooden_formation_stage.gd)

- X1 原生 1152×720 和 960×600 各通过 318 项。默认冲阵从金色锁格转为暖红命中，听岚气血 9→5。换位接应在第四拍先变「已空」，随后冲过原格且未造成撞击伤害。回澜击退的另一局显示「冲势被截」。三条使用实际出手事件，复盘可定位到原格。960×600 正篇练剑、退阵翻谱、再战和回廊复命通过 90 项。
- Chrome 一倍速实打默认和换位两局。默认局采集到金色在格提示和接触后的暖红命中，换位局用「看冲阵」跳到第四拍，从同次整帧核对浅色「冲空」短牌贴在原格旁。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3220 项通过。1578 种切磋及松院结算、1768 种石桥结算与松院交手版逐字节一致。X1 含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 806 个源文件、1108 个字库码位及新旧各七个 HTTP 文件。日志和截图位于 `.local/qa/shu-charge-tile/`。Windows 实机、实体触控、设备听感和玩家验收待验证。
- 玩家验收点是用一倍速打默认冲阵，再把砚秋和听岚放到木栅左侧上下青格，打开听岚接应后打一次。对照锁格之后谁留在格里、谁已退开，以及气血在哪个时刻改变。

## 2026-11-30 · 松院交手

沿用「后山演阵」的自动交手和「松院石坪」的画面构图。免费和正篇木人阵开打后，用投影里的全部棋格和人物头顶高度取景。固定斜俯视角，给姓名牌和回廊多留一点上沿空间。收场、全阵复盘及再摆一局使用原全景，复盘内「近看」仍按实际动作取景。[旧模板与参考场景](#2026-11-30--后山演阵) · [松院石坪](#2026-11-30--松院石坪) · [X1 本机试玩](http://127.0.0.1:18820/courtyard-exchange/)

松院和石桥也提前接收浏览器画布上的系统触摸取消，先取消同一根手指的当前拖放。Godot 4.7.2 的 Web 版把浏览器取消和常规松手送成同一种输入。离开棋盘时撤销该监听。Godot 4.7.2 的 Web 输入源码

- X1 原生 1152×720 和 960×600 各通过 293 项。交手镜头中人物投影线性尺寸较原全景增加约 21%，35 格的每个角点与开局姓名牌均在画内。默认冲阵在第二拍锁格，第三拍实际命中，听岚从 9 降至 5。换位接应后木轮冲向空格，收场和重摆回到原全阵。960×600 正篇 90 项通过，照常从退阵翻谱、修习斜影到再战和向师傅复命。
- Chrome 鼠标实点核对布阵画面、松院近景、暂停、复盘全景与近看，以及重摆后的实际拖放。横屏触摸模拟完成石桥选人、落位、系统取消、多指取消、交换、交手与复盘重放。免费演练返回封面且未写入存档。X1 原生石桥触摸 32 项与鼠标 175 项通过。两条 Chrome 路径均未见浏览器或 WebGL 报错。
- 49 组状态测试共 3220 项通过。1578 种切磋及松院结算、1768 种石桥结算与触屏布阵版逐字节一致。含改动工作树的 HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 805 个输入、1108 个字库码位及新旧各七个 HTTP 文件。日志与截图在 `.local/qa/shu-courtyard-exchange/`。Windows 实机、实体触控、设备听感与玩家验收待验证。
- 玩家验收时可用默认冲阵和换位接应各打一局。一倍速下对照锁定格、角色先后经过哪格、命中时气血，以及收场后能否顺畅回到全阵重摆。

## 2026-11-30 · 触屏布阵

松院与石桥的实际 3D 棋盘接入触摸单指布阵。点弟子模型只选择，点击空青格让选中者落位，拖到同伴所在格可实际互换。轻微滑动仍算轻点，合法落点的提示移到手指上方。每个手指通过触摸编号跟踪，系统取消、第二指进入棋盘或拖到障碍会放弃当前落位。触摸在棋盘内独立处理，其他界面继续用原按钮。[X1 本机试玩](http://127.0.0.1:18820/touch-formation/) · [Godot 触摸事件文档](https://docs.godotengine.org/en/stable/classes/class_inputeventscreentouch.html)

- X1 原生 960×600 注入真实触摸事件通过 32 项。验证轻微滑动选人、点格、系统取消、多指取消、障碍、触摸互换、松院选人和石桥实战复盘。1152×720 鼠标回归通过 175 项，包含原试摆、回澜退格、复盘及重放。
- 此版 Web 在浏览器发送系统取消时可复现误落位。后续切片修正并实测此情形。[松院交手](#2026-11-30--松院交手)
- 玩家验收点是横屏进入石桥演练，轻点砚秋，换到石栏缺口。再把他拖到听岚格换位，试一次中途取消，接着开打与回看。

## 2026-11-30 · 收剑下山

第一次后山练剑的回报从到镇提示直接连到「回廊准备下山」。使用原 `return_to_corridor` 行动，不花时辰也不扣精力。在真实回廊回报中可按显示的时间和药铺窗口决定是否点击「下山去集镇」。计算从当前回报派生，只在选择实际行动后由原 EngineSession 结算。独立存读后可从原行旅回执接续，活跃的随行安排继续按原规则处理。[X1 本机试玩](http://127.0.0.1:18820/first-trail/)

- X1 原生 1152×720 空档通过 90 项。听叶知闲指点、练回澜后，巳时免费回廊，午时到镇验货。在木牌试阵带已习回澜出发，击退两格且以 12/12 交割，可重放、返山复命和存读。960×600 空档通过 78 项，早先歇息一时辰，申时到镇时药铺已收簿，走原街西还匾，返山入志并保存重读。
- Chrome 从空档做到首练及回廊，在回廊保存后刷新，从同一回执恢复「下山去集镇」。实际出发只结算一时辰，进镇验货、上桥完好交割、返山复命和存档均串在同一局。浏览器及 WebGL 未见报错。
- 49 组状态测试共 3220 项通过。1578 种切磋及松院结算、1768 种石桥结算与交手重放版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 803 个输入、1108 个字库码位及新旧各七个 HTTP 文件。证据和切片卡在 `.local/qa/shu-first-trail/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是从空档听课、练一式，看回报里的到达时间，沿两个按钮下山。按时抵达走药铺和石桥，迟到则走街西还匾，返山看实际回报。

## 2026-11-30 · 交手重放

松院和石桥可在逐拍复盘里按「重放交手」，按原动作序列以 0.65 倍速播放出手、接触、扣减、挡伤与实际退格。斜影同一式各个命中从同一个起手时刻重放。近景与全阵都能用，停止、换拍或回到收场会恢复所选情境。行旅结算仍读本场交手的结果。[X1 本机试玩](http://127.0.0.1:18820/attack-replay/)

- X1 原生 1152×720 石桥通过 175 项。近看重放先从真实受击前气血起步，接触时扣减，随后两格击退落到原格。核对自然结束、手动停止、实际换拍，以及接触停顿时返回收场。960×600 正式补运通过 82 项，护篓重放在接触时把药篓从 8 降到 5，回到静态复盘后显示原起始 8。交割、存读与复命仍记实际战果。1152×720 剑谱通过 156 项，从斜影第二个命中进入，三个目标随同一式受击，收势后回到原选中行。
- Chrome 从空档实打首趟与补运，比较实际播放帧和原静态近景，验证同一动作行未变、结束画面恢复、切换拍数及重新进入复盘，浏览器及 WebGL 未见报错。
- 49 组状态测试共 3220 项通过。1578 种切磋及松院结算、1768 种石桥结算与交手近看版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 802 个输入、1108 个字库码位及新旧各七个 HTTP 文件。证据在 `.local/qa/shu-attack-replay/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是石桥回澜近景慢放，观察接触时的气血和之后两格退路。再点停止或切到下一拍，确认复盘定位仍正常。

## 2026-11-30 · 交手近看

松院和石桥在原逐拍复盘中添加「近看」。近景保留斜俯视方向，按选中动作框入实际出手、命中、退路、挡边与相护落点。近看砚秋会使用同一剑式的命中姿势，斜影主动作显示当时扫到的各个六角格。选另一项会重新取景，切回全阵保留同一复盘动作，回到收场会恢复初始镜头。[X1 本机试玩](http://127.0.0.1:18820/close-review/)

- X1 原生 1152×720 石桥从封面实打并近看第一拍回澜与末拍药篓失守，通过 150 项。首击切近景时验证原角度、实战命中姿势与两格退路，切回恢复原机位。960×600 正式补运通过 76 项，护篓事件的出手者、药篓与听岚同框，继续完成交割、存读及复命。1152×720 剑谱斜影及原修习流程通过 149 项，扫中三具木人的三处实际受击格均出现在近景。
- Chrome 从空档实打首趟与补运。近景切换前后所选招式的列表行逐像素相同，切回全阵后桥面截图逐像素复原。退出近景后从另一场重新打开，默认全阵，实打、复盘及浏览器与 WebGL 无报错。
- 49 组状态测试共 3220 项通过。1578 种切磋及松院结算、1768 种石桥结算与同阵守篓版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 801 个输入、1107 个字库码位及新旧各七个 HTTP 文件。证据在 `.local/qa/shu-close-review/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是从石桥收场的击退入口进入复盘，对同一动作切换「近看」和「看全阵」，核对两格退路和场上方向。松院用斜影扫中三具木人后，可对照近景的三处实际受击格。

## 2026-11-30 · 同阵守篓

免费石桥演练、交运木牌试阵和正式护运，用当前站位与起手实算迎敌和守篓的药篓耐久。布阵中点结果可直接换命令，试摆时比较临时落位，取消后恢复。两条路线有差异时显示第一次耐久分歧，也能从实际预演事件看到首次受击、挡伤和拦桥客退阵。已经学过的护篓继续按真实接触触发。[X1 本机试玩](http://127.0.0.1:18820/guard-comparison/)

- X1 原生 1152×720、960×600 各通过 43 项。封面实打两局，听岚在药篓上方时，迎敌第五拍使药篓从 12 降到 6，第六拍失守。守篓第二拍截住拦桥客，六拍守到 12/12。两套收场与首次差异均匹配预演，失守可从收场直达第六拍。确认了重摆、临时试摆和取消。960×600 正式补运通过 60 项，从木牌选守篓并携阵出发，最终 5/8 交割，读档及复命通过。
- Chrome 从空档实点两种命令并各打一局，验证失守、末拍复盘、重摆、完好交割及返回封面。两次演练后仍无行旅存档，浏览器及 WebGL 未见报错。
- 三种桥面、不同所学起手和队伍下，3536 条命令演算与独立对局逐项相符，包括每拍耐久、首击、挡伤和截敌。49 组状态测试共 3220 项通过。1578 种切磋及松院结算、1768 种石桥结算与木牌试阵版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 800 个输入、1107 个字库码位及新旧各七个 HTTP 文件。证据在 `.local/qa/shu-guard-comparison/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是同一站位比较两种命令。听岚在药篓正上方时，先用迎敌实打，再重摆选守篓，检查第五拍的耐久差异和实际收场。

## 2026-11-30 · 木牌试阵

从街口交运木牌进入免费石桥试阵，使用本次首趟或补运的实际场地、当前药篓和队伍所学。可直接出发，也可试摆或交手后，从试阵按原布阵进入正式护运。原交运木牌继续提供直接上桥及暂缓。引擎复核出发资格与整套布阵，正式交割或撤回才结算一时辰。[X1 本机试玩](http://127.0.0.1:18820/bridge-dispatch/)

- X1 原生 1152×720 首趟通过 61 项，960×600 补运通过 60 项。取消试阵后回同一木牌，免费实打前后时辰、精力和原回执相同。首趟沿石栏缺口用回澜、听岚守篓，六拍送到 12/12。补运让听岚贴邻守篓，同样用六拍送到 5/8。两次都把原阵带入正篇并得到相同耐久。无效站位被拒绝，正常交割只提交一次。街口存读后可返山复命。
- 原生另实走到木牌重读后出发，通过 65 项。近岸分装从试摆直接进入正式桥面，通过 60 项，药篓按实际记录放在石栏后，五拍送到 12/12。Chrome 实打首趟试阵和正篇，核对原位回澜、守篓、交割与一时辰消耗。交手见招版能读回同一正式回执，浏览器与 WebGL 未见报错。
- 49 组状态测试共 3220 项通过。1578 种切磋及松院结算、1768 种石桥结算与交手见招版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 799 个输入、1107 个字库码位及新旧各七个 HTTP 文件。证据和切片卡在 `.local/qa/shu-bridge-dispatch/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是首趟从交运木牌实际走一次「先行试阵」，对照原站位和变更后的走法。看完收场按此阵出发，核对正式开局、实际回执和时辰。

## 2026-11-30 · 交手见招

松院与石桥的 2D 人物卡对应斜俯视 3D 战场上的实际角色。己方起手亮金边及招式名，来招指向己方时标出对手。进入接触帧后，受击用朱边，挡伤和接应用青边。药篓耐久、气血和卡片反馈共用现场事件。下方仍可在布阵时使用原起手、路线和站位控制，交手后显示实战卡片，收场回到战报与原复盘。[X1 本机试玩](http://127.0.0.1:18820/exchange-portraits/)

- X1 原生 1152×720 松院冲阵通过 375 项。实战出招提示来自对应动作，受击卡和气血同步，木轮命中与冲空仍可在原版复盘看到。960×600 正式石桥补运通过 56 项。起手时药篓耐久为 8，第二拍接触降为 5，听岚卡同帧显示「护篓 · 挡 3」。实际按暂停、切两倍速后在同一帧核对卡面，复盘及正式存读复命通过。
- Chrome 从空档实打石桥首趟与补运，分别看到砚秋卡上实际回澜招式和药篓卡上实际受击。两局均可从结果直达原动作复盘并重摆，浏览器与 WebGL 未见报错。
- 1152×720 同阵试剑原生回归通过 127 项，五式借用、两次实打、回剑谱正式修习及存读均可走通。49 组状态测试共 3220 项通过。1578 种切磋及松院结算、1768 种石桥结算与同阵试剑版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 798 个输入、1106 个字库码位及新旧各七个 HTTP 文件。证据在 `.local/qa/shu-exchange-portraits/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是从封面打开石桥演练，与松院一倍速交手各比一次。暂停查看底部一张卡上的受击、招式或挡伤，核对场上对应人物和目标。

## 2026-11-30 · 同阵试剑

在剑谱的免费松院试招里，布阵页按同一局的站位、路线、目标与接应，实算基础剑式和当前比较的剑式。可点两项切换起手，首击路线会随之重算。再摆或换阵时保留对照的剑式。正式修习继续在原剑谱页结算。[X1 本机试玩](http://127.0.0.1:18820/manual-comparison/)

- X1 原生 1152×720 和 960×600 各通过 127 项。五式都从同一剑谱入口进入。默认原阵用基础剑式实打到第七拍退阵，剩两具木人。原位再摆用斜影剑，到第七拍击倒全部三具木人。两项预演与实打相同。回同一页后按原费修习，存读后正式切磋可选斜影剑。
- Chrome 实际切招、重摆并打完两场，返回同一剑谱页，免费演练保持原存档。正式修习消耗一时辰与 22 点精力，剑谱入阵版可读取同一回执。浏览器与 WebGL 未见报错。
- 五式、三种阵形、两种布阵的 60 个预演结果与独立对局逐项相符。49 组状态测试共 3220 项通过。1578 种切磋及松院结算、1768 种石桥结算与剑谱入阵版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 797 个输入、1106 个字库码位及新旧各七个 HTTP 文件。证据与切片卡在 `.local/qa/shu-manual-comparison/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是从斜影剑页入场，依次点基础剑式和斜影剑，保持同一站位各实打一场，再回剑谱决定要不要花下一时辰修习。

## 2026-11-30 · 剑谱入阵

《初次下山》的剑谱试招连到松院的斜俯视 3D 六角战场。五页传入对应的稳定武学 ID，开场已选该式，并打开真实首击路线。松风、挑月等随所选剑页在演阵借用。可换阵形、重摆或逐拍复盘，返回恢复原页与按钮焦点。免费试招结算留在松院对局。后山「练习此式」沿用 EngineSession 原资格、动作、时辰及精力，由同一存档记录所学。[X1 本机试玩](http://127.0.0.1:18820/manual-formation/)

- X1 原生 1152×720 与 960×600 各通过 109 项。新局走过听雨廊的师父选择，从后山剑谱分别借五式。换阵携带松风和挑月，实打斜影扫中三具木人、复盘再摆、返回原页。点正式修习后，斜影剑只结算一时辰及 22 点精力，保存重读后可在正式切磋选用。
- 五式各用松院原阵跑过首击实算，核对第一目标与预演、松风守势、穿云两格直刺、回澜实际击退、挑月停手和斜影三目标。
- Chrome 从原生无习剑档打开斜影页、实打、回到原页并按原费修习存档。「石桥复盘」能读回同一回执，浏览器与 WebGL 未见报错。49 组状态测试共 3220 项通过。1578 种切磋及木人阵结算、1768 种石桥结算与石桥复盘版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 796 个输入、1106 个字库码位和新旧各七个 HTTP 文件。证据与养成切片卡位于 `.local/qa/shu-manual-formation/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是练剑前先试一局斜影，比较原阵与错落阵的首击范围。收场回到同一页时核对原时辰、精力与学会标记，再决定是否练这一式。

## 2026-11-30 · 石桥复盘

正式护药、补运和免费石桥演练在收场按实际动作显示带拍数的回看按钮。药篓完好时可回看当场用过的回澜剑。药篓受击时显示实际耐久，损尽则定位最后一次扣减。护篓挡伤的动作能回到同门与药篓的实际站位，画出护篓线。回到收场时焦点回到打开复盘的按钮，重摆后按新一局更新。首次较早结束的战斗也预留桥上六拍的复盘页签，供后来打满六拍的对局使用。[X1 本机试玩](http://127.0.0.1:18820/bridge-review/)

- X1 原生 1152×720 从封面实打四局，依次回看两格击退、药篓受击与补运失守。核对五拍后重摆的六拍复盘、同场再布阵、换桥形和返回封面，通过 103 项。Chrome 从空档实打首趟及补运，分别点到第一拍回澜及第六拍失守，重摆返回，浏览器与 WebGL 未见报错。
- 正式桥心分别核对完好交割、石栏挡路和普通受击，通过 76、68、54 项。960×600 正式补运通过 58 项，点「第 2 拍 · 听岚挡 3」直达药篓 8→5 的实际事件，标出听岚移动后的所在格。复盘后走通正式保存重读及回廊复命。原生松院比较复盘继续通过 374 项。
- 49 组状态测试共 3220 项通过。1578 种切磋及木人阵结算、1768 种石桥结算与交锋一瞬版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过，核对 795 个输入、1105 个字库码位和新旧各七个 HTTP 文件。证据位于 `.local/qa/shu-bridge-review/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是从首趟用回澜完成 12/12 交割的演练，点收场「第 1 拍 · 回澜击退 2 格」查看真实退路。换补运并用默认站位回澜，点药篓耐久回看失守的最后一击。再重摆，检查按钮随新一局出现。

## 2026-11-30 · 交锋一瞬

沿用《承平》按实际命中短暂停顿的思路。松院及石桥出手时亮金边，接触时更新受击格、气血和战报，在接触姿势上停一瞬，再播放后仰、击退和收势。常规命中 45 毫秒，挡伤、击退、重击和多目标命中 75 毫秒。朱边标受伤，挡住整击时该格用青边。暂停和倍速作用于战场演出，交割与养成继续读实际规则。[X1 本机试玩](http://127.0.0.1:18820/impact-focus/)

- X1 原生 1152×720 和 960×600 分别通过 388 项及 374 项。实打时观察到木轮的轮角、接触姿势和火花在撞中帧一起停留，冲空连续播完；另核对了击退截下冲势及两局复盘。
- 1152×720 从旧档实打正式护药，实际接触帧切暂停及倍速，核对棋子位置、出剑姿势、伤害和战斗播放进度，续播后退满两格、完好交割并回廊复命，通过 75 项。960×600 从补运档实打护篓挡伤和回报存读，通过 55 项。
- Chrome 从空档实打石桥与松院冲阵并返回封面。复核接触后恢复现场动画的路径，浏览器与 WebGL 未见报错。49 组状态测试、共 3220 项通过。1578 种切磋及木人阵结算、1768 种石桥结算与封面演练版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 794 个输入、1105 个字库码位和新旧各七个 HTTP 文件。证据位于 `.local/qa/shu-impact-focus/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是从封面进冲阵，用一倍速看第三拍木轮命中时的落点和听岚气血。再把砚秋、听岚各放到松木栅左上和左下的青格，打开接应，比较第四拍冲空。石桥缺口回澜可对照先接触、再退格的节奏。

## 2026-11-30 · 封面演练

在「初次下山」封面并排放置木人演阵和石桥演练。新入口用正式首趟及补运的阵地和目标数据，仅给演练阵容借用回澜剑。可看首、次拍和两种起手预判，试摆确认后实际自动交手。收场可逐拍复盘、重新布阵，或在首趟与补运间切换。两个桥形在本次演练中各记自己的站位。点「返回封面」或按 Escape 回到入口，原有正篇及廊下练习继续沿用现有会话。[X1 本机试玩](http://127.0.0.1:18820/cover-practice/)

- X1 原生 1152×720 无存档直接进入首趟，把砚秋摆到缺口，实收 12/12。复盘第一拍两格击退，重摆并切到补运，实收 8/8，再回封面切进松院，通过 78 项。960×600 从已经保存的其他篇章返回封面，完成同样流程，通过 84 项。核对原会话、存档哈希以及 Escape 后的按钮焦点。
- X1 原生续入旧版练剑档实打正式护药、存读并向叶知闲复命、打开廊下演练，通过 67 项。Chrome 从空档实打石桥和松院冲阵，切补运并返回封面。两场演练未生成正篇存档，浏览器与 WebGL 未见报错。
- 49 组状态测试共 3220 项通过。1578 种切磋及木人阵结算、1768 种石桥结算与石桥试锋版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 793 个输入、1105 个字库码位和新旧各七个 HTTP 文件。证据位于 `.local/qa/shu-cover-practice/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是从空档封面直接选石桥，用一场试摆看懂缺口对回澜的作用，再切到 8 点耐久的补运阵，最后回封面打开木人冲阵。

## 2026-11-30 · 石桥试锋

练过回澜剑后，正式护送、补运和免费演练可在砚秋的两种起手旁看到预计胜负及收场耐久。两种结果用当前站位、听岚指令、药篓位置及武学独立试算。换站位、试摆、取消、确认和演练借护篓时刷新。开打后复用松院的实际退格、落脚与撞障演出，被推开的拦路客按本场事件在药篓旁显示停手拍数。[X1 本机试玩](http://127.0.0.1:18820/bridge-tide/)

- X1 原生从旧版练剑档接入正式桥心护药。1152×720 实打先手推开两格和被石栏挡住，分别各通过 59 项。960×600 在缺口照常出剑，通过 45 项。两种起手在缺口分别实收 6/12 和 12/12。试摆、取消与确认核对两种预判及选定位置，单次收场、存档和重读继续使用原行动。
- 960×600 续入旧廊下档，实点补运预判、移动同门、借护篓、回澜开打、复盘和重摆，通过 48 项。原站位预判照常守住 2/8、回澜失守 0/8。听岚改到最上方首个青格后，回澜实战守到 8/8。
- 1152×720 从完好交割的存档返廊复命，叶知闲读到药篓完好，并可从同场景进入桥口演练，通过 67 项。Chrome 实点试摆、取消、确认及回澜实战，结算一次时辰、药篓 12/12 和两格击退。「回澜落脚」读回同一回执。浏览器及 WebGL 未见报错。
- 用桥心、近岸和补运共 3536 种合法组合，将两个收场预判分别与正常开打的结果核对，其中 1154 种组合的两种起手结果有差别。49 组状态测试共 3220 项通过。1578 种切磋及木人阵结算、1768 种石桥结算与回澜落脚版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动以及 Web 与 Windows x86-64 导出通过。核对 792 个输入、1105 个字库码位及新旧各七个 HTTP 文件。证据位于 `.local/qa/shu-bridge-tide/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是在桥心原阵读到照常 12/12 与回澜 6/12。试摆砚秋到药篓右侧缺口，观察预判反转。若用回澜实打，第一拍应看见拦桥客退出两格、药篓保持完整。也可让砚秋在起始格向左移一格，观察击中后石栏挡路时退势为什么停在原格。

## 2026-11-30 · 回澜落脚

以《承平》招式样板的命中、位移和撞障反馈为参考。免费及正篇松院使用既有回澜剑事件的受击格、终点和挡路格。先显示剑伤及气血变化，再沿木人退势画线。退到实落格时加青边，退路被占或到场边时在阻挡边扬尘、亮短金线并播放现有短音。战报在落脚时补全实际退格及受阻原因。复盘仍定格在出招前，叠画本次终点及阻挡边。[X1 本机试玩](http://127.0.0.1:18820/returning-tide/)

- X1 原生 1152×720 分别实打场边停步与退满两格，各通过 28 项。960×600 实打退路被占，通过 26 项。核对首次命中扣血、暂停恢复、实际落脚、阻挡位置、短音调用和逐拍复盘。960×600 从旧档实际练回澜、记谱、进入正篇冲阵，第四拍截断冲势，收场保存与重读通过 60 项。Chrome 实打原阵及冲阵，分开复盘一格停步和两格畅退，未见浏览器或 WebGL 报错。
- 49 组状态测试共 3220 项通过。1578 种切磋及木人阵结算、1768 种石桥结算与松门回廊版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 791 个输入、1105 个字库码位及新旧各七个 HTTP 文件。日志与截图位于 `.local/qa/shu-returning-tide/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是在原阵默认站位选回澜，能否在第五拍看出先受剑伤、再退一格、最后停在场边。然后换冲阵，把砚秋移到最左下青格，比较第六拍退满两格时有无阻挡反馈。收场后可选同拍的回澜事件回看。

## 2026-11-30 · 松门回廊

在阵谱闯冲阵的松院铺出连续的错缝石坪，让南阶、木回廊、东侧矮栏和门外踏石接到同一处院落。免费演阵和正篇木人阵共用场地。延续「后山演阵」的斜俯视六角布阵和自动交手。木栅和石障在原规则格上，格线、路线及受击提示继续读取本场实际事件。[后山演阵](#2026-11-30--后山演阵) · [场景源码](../scripts/formation_skirmish/courtyard_approach_stage.gd) · [X1 本机试玩](http://127.0.0.1:18820/courtyard-approach/)

- X1 原生 1152×720 和 960×600 免费演阵各通过 372 项。核对可布阵格点击、靠近新增构件的视线，以及实际冲中、冲空与对照复盘。960×600 正篇从旧档实点记谱、套阵、首胜、保存重读及听雨廊复盘，通过 69 项。Chrome 完成两局实打和对照，浏览器与 WebGL 未见报错。
- 49 组状态测试共 3220 项通过。1578 种切磋及木人阵结算、1768 种石桥结算与阵谱闯冲阵版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 790 个输入、1105 个字库码位和新旧各七个 HTTP 文件。日志和截图位于 `.local/qa/shu-courtyard-approach/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是布阵时能否直接找到靠回廊与南阶的落脚格，开打一倍速能否跟上绕栅走位和木人冲到的格。

## 2026-11-30 · 阵谱闯冲阵

击败听岚且首次破阵尚未结算时，后山行动菜单随本次游玩的冲阵阵谱开放「与听岚闯冲阵」。从演阵退出时，行止选择滚到新入口，旁边仍可选原木人阵。两者共用 `begin_formation_trial`、`formation_trial_pass` 和 `formation_trial_close`。`EngineSession` 在收场结算一时辰，首胜八点修为。正式应用阵谱时使用准备好的站位、路线、目标及当前所学招式。阵谱采用原会话内记录，安全存档采用原 schema 与正式行动回执。叶知闲从首胜回执读取本场第一记实际冲势，在原听雨廊师门活动里回答，沿用既有选择、奖励和结束方式。[正式遭遇代码](../scripts/formation_skirmish/wooden_formation_session.gd) · [原创对白来源](../trunk/wooden-mentor-review.json) · [X1 本机试玩](http://127.0.0.1:18820/formal-charge/)

- X1 原生 1152×720 从旧版切磋首胜档实练斜影、记阵、正式第六拍破阵并返廊选「复盘接应」，共通过 76 项。960×600 沿用同站位和路线，未学斜影时按基础剑式第七拍破阵，同样能从旧师门入口读到第三拍听岚受击，共通过 68 项。退出演阵后的新入口露出、开战时禁止存档、结算后保存重读与重复提交核对通过。
- 960×600 回澜剑路线第四拍击退木人并截断冲势，第八拍到时，收场一时辰、无首胜修为。木轮冲阵版以原存档约定读回本次胜利和到时两个回执，冲阵文字和游戏进度一致。原阵第一个正式胜负与斜影问剑路径跑过 99 项。
- Chrome 读入旧版切磋首胜档，实点记谱、退出后直接进入右栏新入口、按阵谱布阵、首胜和保存。回执保存了第三拍冲中听岚的实际伤害与唯一的一时辰结算。浏览器和 WebGL 未见错误。
- 复用同一份正式遭遇数据的轮式木人配置以及叶知闲既有师门事件。新增对白来源为 `trunk/wooden-mentor-review.json` 中 `team.charge`，构建输入清单记录该文件 SHA256，主持状态继续使用原来的存档合同。
- 49 组状态测试共 3220 项通过，1578 种原切磋及木人阵结算和 1768 种石桥结算与木轮冲阵版逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 788 个输入、1105 个字库码位和新旧各七个 HTTP 文件。日志与截图位于 `.local/qa/shu-formal-charge/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是从免费布阵回到后山，能否分辨原阵和冲阵入口，能否看懂借招、真实修习与首胜之间的关系。回廊的「复盘接应」应指出上一场正式首胜里实际发生的冲中、冲空或被截。

## 2026-11-30 · 木轮冲阵

在两阵复盘基础上给松院轮式木人加独立冲阵动作。蓄势时木架向后压，金色锁格保留到接触。真正冲出时模型探身向前，两轮按展示距离转动，在收势时回到规则格。撞中时现有气血、红格与命中效果跟随实际事件，冲空时到接触才亮浅色格并出「冲向空格」提示。回澜击退截断时收回蓄势姿态。动作使用现有暂停与倍速。[场上动作源码](../scripts/formation_skirmish/wooden_formation_stage.gd) · [X1 本机试玩](http://127.0.0.1:18820/wheeled-charge/)

- X1 原生 1152×720 完整跑三局，通过 377 项。960×600 跑命中和冲空，通过 363 项。实测暂停冻结轮转、木架和气血，恢复后命中时听岚 9→5，冲空时 4→4。回澜击退后轮式木人未向前探身，场上和复盘都记录「冲势被截」。
- Chrome 完成两局实打、切换逐拍复盘和重摆，未见浏览器或 WebGL 错误。49 组状态测试共 3220 项通过。1578 种切磋及木人阵结算和 1768 种石桥结算与两阵复盘逐字节一致。
- X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 787 个输入、1105 个字库码位及新旧各七个 HTTP 文件。日志与截图位于 `.local/qa/shu-wheeled-charge/`。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 玩家验收点是常速能否看清木人从后压、推轮到接触。默认站位的红格出现时听岚气血应同时下降。换位接应后观察浅色空格出现时，听岚气血是否保持在该拍原值。

## 2026-11-30 · 两阵复盘

在阵前观势基础上，免费木人演阵保留紧邻两局的实际逐拍记录。同阵形连续打两局后，从收场可进「对照复盘」，在同一座 3D 松院切换两局。切换保留拍数，若该局已结束则停在它的收场拍。冲阵摘要读第一记实际冲势，点「看冲阵」跳到对应选中动作和格位。只有蓄势记录时显示蓄势，换阵形则从本局单独复盘。[演阵视图](../scripts/formation_skirmish/wooden_rehearsal_view.gd) · [X1 本机试玩](http://127.0.0.1:18820/rehearsal-review/)

- X1 原生 1152×720 通过 345 项，960×600 通过 351 项，实打默认阵和改站位接应后的两局，对照第三拍冲中听岚 4 点与第四拍冲向空格。实点切局、定位冲阵、第八拍切到较短的七拍局、返回当前收场、重开以及换阵形后的单局复盘。
- 1152×720 含第三局的路径通过 356 项。回澜剑实际击退木人，第四拍冲势被截。对照自动滚动为刚打完的冲空局与被截局。Chrome 实点两局、切换并复现冲中与冲空、回到收场和重摆，未见浏览器或 WebGL 错误。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 49 组状态测试共 3220 项通过。1578 种切磋及木人阵结算、1768 种石桥结算与阵前观势逐字节一致。960×600 石桥演练继续通过 57 项。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动及 Web、Windows x86-64 导出通过，核对 786 个输入、1105 个字库码位、新旧各七个 HTTP 文件。日志与截图位于 `.local/qa/shu-rehearsal-review/`。
- 玩家验收点是在换位后能否从两个实战落点和听岚气血说明冲中与冲空的差别，再看两局各自为什么破阵或到时。

## 2026-11-30 · 阵前观势

在松院石坪的镜头、石板和地面格线上接入布阵预演选择器。目标和选择器固定在同一位置，切换预演时可同时读到实际胜利条件。松院可看首拍、次拍、路线、首击路线和木人射界。石桥可看首拍与次拍，试摆有待确认落点时暂禁关闭预演，仍可切换拍数。开打收起布阵控件，演练重摆恢复目标和可选预演。[布阵视图](../scripts/formation_skirmish/formation_skirmish_view.gd) · [X1 本机试玩](http://127.0.0.1:18820/deployment-readout/)

- X1 原生 1152×720 和 960×600 松院各通过 312 项。实点菜单五种预演、关闭后清除图层、选择器位置、射界选木人、拖动、交手和复盘。正篇木人阵通过 99 项，960×600 记阵谱与正式取用通过 88 项。正式石桥补运通过 81 项，试摆期间能切换两拍并保留待确认站位，实打和回执均记录 5/8 耐久与挡伤 3。桥口演练通过 57 项，可借招、复盘并重新布阵。
- Chrome 实点松院首拍，按 Escape 收起菜单并保留当前预演，随后实打、复盘及重摆。续入旧石桥补运档，实点暂禁的关闭项后耐久预演保留，确认落位并实际交割，回执记录一次补运、5/8 耐久与挡伤 3。两条路径均未见浏览器或 WebGL 错误。Windows 实机、实体触控、设备听感和玩家认可待验证。
- 49 组状态测试共 3220 项通过。1578 种切磋及木人阵结算和 1768 种石桥结算分别与松院石坪构建逐字节一致。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 785 个输入、1105 个字库码位和新旧各七个 HTTP 文件。日志和截图位于 `.local/qa/shu-deployment-readout/`。
- 玩家验收点是从原阵选「首拍来势」再选「关闭预演」，看听岚重新开口且目标仍在。石桥补运选择「次拍来势」，先试摆听岚，再确认是否采用该站位。

## 2026-11-30 · 松院石坪

以前一版已验证的石桥护篓为基底，调整免费与正篇松院木人阵。斜俯视镜头稍降低，石板呈暖色，青瓦、阶道和院墙围住交手区。布阵边线保留青色及选中亮框，常态六角格减淡。实际移步、出手、锁格或命中继续在对应脚下提亮。听岚沿用原立绘与开场对白，开打让位给两名弟子的气血条。[场景源码](../scripts/formation_skirmish/veranda_courtyard_stage.gd) · [X1 本机试玩](http://127.0.0.1:18820/paved-courtyard/)

- X1 原生 1152×720 和 960×600 各通过 285 项。核对开场立绘、部署格对比、35 格全部角点、第三拍实际受击格、气血同步、换位冲空及逐拍复盘。正篇 960×600 通过 89 项，完整走过退阵翻谱、练斜影、复战破阵和回廊问阵。
- Chrome 在最终本机 Web 构建实点布阵、开打、暂停、倍速、逐拍复盘和重摆，未见浏览器或 WebGL 错误。Windows 实机、实体触控、设备听感和玩家认可仍待验证。
- 49 组状态测试共 3220 项通过。1578 种切磋及木人阵结算和 1768 种石桥结算均与各自上一版逐字节一致，分别重建 11819 和 9021 拍。
- X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动和 Web、Windows x86-64 导出通过。核对 784 个输入、1105 个字库码位，以及新旧试玩各七个 HTTP 文件。日志与截图位于 `.local/qa/shu-paved-courtyard/`。
- 玩家验收点是常速看清第二拍锁格、下一拍冲到哪格，以及听岚气血何时变化。可在同一个原阵入口对照上一版，再去冲阵换位验证走法。[松院临阵](http://127.0.0.1:18820/wooden-focus/)

## 2026-11-30 · 石桥护篓

松院临阵的交手布局用于正式石桥护药、次日补运及回廊桥口演练。开打让出原布阵区，左下以药篓原图、金色耐久条和两名弟子的头像显示实战状态。画面实际播放到护篓挡下的命中时，才标出挡伤者与挡下数值。逐拍复盘仍读同一批事件，新增到桥口演练，退出后可重摆和借招。按钮、资质、回执和养成时辰继续走原流程。[石桥交手布局](../scripts/formation_skirmish/bridge_formation_view.gd) · [X1 本机试玩](http://127.0.0.1:18820/bridge-focus/)

- X1 原生 960×600 首趟护药和 1152×720 次日补运各通过 54 项。正式开打后桥面高从 607 增至 724 个逻辑像素。首趟药篓受击从 12 到 6。补运时实际播放到命中后才亮「听岚护篓 · 挡 3」并将耐久从 8 改为 5。暂停与倍速切换冻结当时三张卡片。两局各一次结算一时辰，原回执存读与返廊复命通过。
- 960×600 桥口演练通过 45 项。借招实战守住 5/8，第二拍复盘可以读出挡 3 的一击。回到收场后重摆，药篓恢复 8/8，原布阵选项恢复，正篇状态保持在进入前。
- Chrome 读入旧版次日补运档，实点临阵、暂停、倍速、复盘和交割。观察药篓耐久条在命中时更新，在暂停中保持；存下 5/8 和挡 3 的正式回执。浏览器和 WebGL 未见报错。
- 松院共同布局的 1152×720 回归通过 277 项。49 组状态测试共 3220 项通过。桥心、近岸、补运的 1768 种结算逐字节一致，逐拍重建 9021 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 783 个素材及源码输入、1105 个字库码位、新旧各 7 个 HTTP 文件。日志和截图在 `.local/qa/shu-bridge-focus/`。
- 玩家验收点是在正式补运和借招演练里看懂药篓从 8 到 5 的那一击，随后在第二拍复盘查出挡下的 3 点。Windows 实机、实体触控、设备声音和玩家认可待验证。

## 2026-11-30 · 松院临阵

免费演阵和正篇木人阵新增交手布局。开战时收起布阵面板，让院子向下展开。左下保留砚秋和听岚的头像、气血数字和血条，随实际命中更新。暂停时与人物和场上标记一起定格。仍可暂停、变速和离阵。收场显示原战报和复盘入口，重摆恢复布阵选项。头像裁区引用项目原立绘，战斗规则沿用相同布阵和逐事件播放。[交手布局](../scripts/formation_skirmish/wooden_formation_view.gd) · [X1 本机试玩](http://127.0.0.1:18820/wooden-focus/)

- X1 原生 1152×720 和 960×600 各通过 277 项。场地在布阵到交手时从 642 增至 738 个逻辑像素高，35 个六角格的所有角点均在画面内。实测气血随命中更新，暂停中切换倍速时气血和冲阵木人的锁格、蓄势姿势同时保持。两局结算、比对和重摆均通过。
- 正篇 960×600 通过 89 项。实战确认采用同一布局，收场还原退阵回报，完整走过读档翻谱、练斜影、同阵复试、回廊向叶知闲选复盘开阵和确认重置。
- Chrome 实点布阵、开打、暂停、倍速、恢复、逐拍复盘及重摆。截图核对交手时的双头像、暂停中未发生变化的气血与重摆后的布阵按钮。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3220 项通过。原有 1578 种结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 782 个素材及源码输入、1105 个字库码位、新旧各 7 个 HTTP 文件。截图与日志在 `.local/qa/shu-wooden-focus/`。
- 玩家验收点是在常速下看清木人的锁格标记、接触以及对应弟子的气血。Windows 实机、实体触控、设备声音和玩家认可待验证。

## 2026-11-30 · 退阵翻谱

正篇木人阵从真实开场记下布阵、路线、首击目标和接应指令。败阵或到时收场时，用一份隔离对局仅换斜影起手。能横扫至少两具并破阵才显示听岚的建议。若主动离场、不满足解法或本场已用斜影，回报按原流程呈现。免费演阵只结算场内结果。听岚的点评为本切片新拟主线文字，原稿 SHA256 为 `36f1d6ba0e1f716d1c9316f660fe8afb36ed932664d35ea37ff6b217bb726928`。[对白原稿](../trunk/wooden-learning-note.json) · [X1 本机试玩](http://127.0.0.1:18820/wooden-lesson/)

- 退阵仍结算一时辰。选「收下回报，翻看斜影剑」先确认原回报，再打开已有剑谱页。查看和合上不耗资源，练习沿用 `swift_swallow` 的一时辰、22 精力和剑术收益。回报附在原存档回执正文，后续由同一 EngineSession 处理修习、正式再次破阵及阵后问剑。
- X1 原生 1152×720、960×600 各通过 73 项。实际从师父交谈选择开始，赢下首次切磋，从木人阵败退、存读档、翻谱及习得斜影，再用同阵形换起手获胜。两次斜影共打到三具木人，首胜一次结算八点修为。
- 1152×720 另实走回听雨廊后向叶知闲选「复盘开阵」，点评读出两次斜影实际扫中的三具木人，原功课给六点剑术。确认新开局后，本轮败阵、修习与战报不再出现在当前进度。这条完整路径通过 85 项。
- Chrome 由真实败阵存档恢复，上一版「松院避锋」能读并重新保存原样。新版从同一回报打开斜影页、合上并存档，时辰、精力与行动次数均保持原值。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3220 项通过，其中木人阵 99 项。原有 1578 种规则结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 781 个素材及源码输入、1105 个字库码位、新旧各 7 个 HTTP 文件。证据在 `.local/qa/shu-wooden-lesson/`。
- 玩家验收点是能否从听岚的战后话找到对应剑谱，再从同一布阵的第二次实战读出所练招式的作用。Windows 实机、实体触控、设备听感及玩家认可待验证。

## 2026-11-30 · 松院避锋

免费「冲阵」试用定点冲击。木人接敌后花这一拍蓄势，以金色边线和来招拍数标出目标格，模型向后压低蓄势。下一拍目标格内有弟子便造成 4 点伤害，格空则冲空。回澜实际击退并截势时，已经锁定的冲击取消。路线预演显示冲阵木人头四拍，保留两名弟子的前三拍路径。逐拍复盘可停在锁格或冲空那一刻。[X1 本机试玩](http://127.0.0.1:18820/wooden-charge/)

- 默认布阵用基础剑式，木人第二拍锁定 `(4, 4)`，第三拍命中听岚，两人各剩 1 点气血，第七拍破阵。把砚秋放到栅左上 `(2, 1)`、听岚放到栅左下 `(2, 3)` 并开启听岚接应后，木人第三拍锁住 `(3, 2)`。第四拍听岚带着 4 点气血退到 `(2, 3)` 接近砚秋，木人冲空。此局到第八拍结束，余下木人仍未全部停下。
- X1 原生 1152×720 与 960×600 各通过 52 项。实点布阵、拖放、接应，与预演对照两局，核对暂停时保留姿势和警示、从来势预演切换、逐拍点选蓄势和冲空。复盘确认冲空前后的听岚气血都是 4。
- 正篇 960×600 通过 94 项。可从免费冲阵记阵、退出，在正式木人阵取用符合当前修习的配置。实打第六拍破阵，结算一时辰和八点修为并存档。
- Chrome 实点两局、拖动两名弟子并开启接应。第二局在第四拍复盘点选「冲向空格」，听岚 4→4，返回收场再退出。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3214 项通过，其中木人阵 93 项，含回澜实际击退使冲势中断。原有 1578 种切磋及破阵结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 779 个素材与源码输入、1105 个字库码位、新旧各 7 个 HTTP 文件。截图与日志在 `.local/qa/shu-wooden-charge/`。
- 玩家验收点是从战场里的金格看出哪一拍会冲，再用接应指令和布阵试出冲空。Windows 实机、实体触控、设备声音及玩家认可待验证。

## 2026-11-30 · 松院来路

未选其他预演时，切到「冲阵」默认打开路线预演。场上同时可见两名弟子前三拍的路线与冲阵木人头两拍的真实事件。红虚箭标敌方移步，红实箭和受击格标出手，数字对应拍数，左上显示预计目标和伤害。切换首拍、次拍或射界时显示对应预演，开始演阵后由实时动作接管。重摆时会再次打开路线预演。[X1 本机试玩](http://127.0.0.1:18820/wooden-approach/)

- 默认布阵显示木人首拍往南进一格，次拍击中听岚 4 点。把砚秋放到 `(0, 4)`、听岚放到 `(2, 1)` 并走中路后，木人前两拍改为朝破开的木栅走两步。预演跟随拖动和路线选择重算。
- X1 原生 1152×720 与 960×600 各通过 62 项。两种布阵的预演和实战木人动作逐项相同，默认第七拍退阵，调整后用同一剑式第八拍破阵。正篇 960×600 通过 94 项，核对记阵、离开、按谱落位、破阵和存档。
- Chrome 实际开关路线预演、拖动两名弟子并切换听岚路线，完成同样两局，收场对照显示第七拍退阵与第八拍破阵。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3208 项通过。原有 1578 种切磋及破阵结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 778 个素材及源码输入、1104 个字库码位、新旧各 7 个 HTTP 文件。证据在 `.local/qa/shu-wooden-approach/`。
- 玩家验收点是先从红线判断第一次接触，再开战核对。Windows 实机、实体触控和玩家认可待验证。

## 2026-11-30 · 松院冲阵

免费演阵加入第三套「冲阵」。南侧换成有轮和撞梁的冲阵木人，拥有 10 点耐久，近身冲击为 4 点。够得着弟子时出手，尚未接敌时向最近弟子移动至多一格。移动和命中都是现有逐拍事件。实战中滚轮跟随移步，目的格标红。原阵、错落阵和正篇沿用各自遭遇。资料独立在[冲阵数据](../games/shu_formation_trial/rehearsal_mobile.json)。[X1 本机试玩](http://127.0.0.1:18820/wooden-mobile/)

- 默认布阵下，冲阵木人第一拍由 `(5, 3)` 进到 `(5, 4)`，第二拍冲击 `(4, 4)` 的听岚，打 4 点。基础剑式第七拍退阵。保持基础剑式，砚秋挪到 `(0, 4)`、听岚到 `(2, 1)` 并走中路，它首拍会改向 `(4, 3)`。第八拍破阵，听岚余 5 点气血。
- X1 原生 1152×720 与 960×600 各通过 56 项。实打两局并核对滚轮、暂停、头两拍来势、射界、复盘与重摆对照。通过对比可看到第二局只改了站位和路线。
- 原生 960×600 正篇通过 94 项。演阵同时显示三套阵形、射界和记谱按钮。记谱后退出，在正式原阵取用站位和已学招式，第六拍破阵，领取八点修为并存档。Chrome 实点「冲阵」、木人射界和次拍来势，实打至退阵，核对第二拍受击并回到封面。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3208 项通过，其中木人阵 87 项。原有 1578 种切磋及破阵结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 777 个素材和源码输入、1103 个字库码位、新旧各 7 个 HTTP 文件。截图和日志在 `.local/qa/shu-wooden-mobile/`。
- 玩家验收点是从第一拍来势读懂冲阵木人会去哪，再用同一剑式换个布阵验证。Windows 实机、实体触控和玩家认可待验证。

## 2026-11-30 · 木人射界

正篇和免费木人阵新增「木人射界」。选择木人后，石坪上的红格显示它从当前站位的攻击范围，白虚线和交叉标记说明矮墙、松木栅或占格棋子在哪里挡住攻击。可看招式、距离和基础伤害。查看射界时仍可调整布阵和起手目标，切换原阵与错落阵后保留查看的木人。射界按当前棋面计算，开战后由实时动作接管场上标记。[X1 本机试玩](http://127.0.0.1:18820/wooden-reach/)

- 1152×720 与 960×600 原生免费演阵各通过 55 项。原阵中阵的近格可达，松木栅与北、南木人给出遮挡。错落阵南阵面前的矮墙遮住直线。实打南路并读逐拍事件，听岚第一拍走到 `(3, 4)` 时仍在南阵射界外，第二拍到 `(4, 4)` 后吃到南阵的 4 点扫击。实测点击换木人、拖动、预演切换与开打时清除标记。
- 960×600 原生正篇通过 94 项。后山演阵的阵谱按钮与射界可同屏操作，正式阵按谱落位后可以查看射界，实打首胜并存档。Chrome 实点中阵与北阵、换成错落阵看南阵，打完查看第二拍复盘，浏览器与 WebGL 未见报错。
- 49 组状态测试共 3202 项通过，其中木人阵 81 项。原有 1578 种切磋及破阵结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 775 个素材及源码输入、1103 个字库码位及新旧各 7 个 HTTP 文件。截图与日志在 `.local/qa/shu-wooden-reach/`。
- 玩家验收点是在错落阵看出南路第二步会接敌，并能读懂白虚线止于矮墙的原因。Windows 实机、实体触控和玩家认可待验证。

## 2026-11-30 · 听岚横剑

沿用《蜀》已有的听岚立体角色。她替砚秋接应或护住石桥药篓时，朝实际攻击格转身，抬臂横剑，接触时刃口亮一下，再收剑。动作取自真实减伤事件，保持人物所在格位。逐拍复盘点选这记来招，定格显示架剑及行动前的气血。普通出手、移步与接敌仍用各自原有姿势。[动作源码](../scripts/formation_skirmish/tinglan_fighter.gd) · [X1 本机试玩](http://127.0.0.1:18820/tinglan-guard/)

- 木人阵原生 1152×720 和 960×600 各通过 35 项。实打默认站位、基础剑式和听岚接应，第三拍架剑后挡 3 点，砚秋气血 16→14。检验实际来势朝向、接触亮刃、暂停冻结、倍速完成、逐项复盘与收剑。对同一暂停棋面切换姿势，核对实际渲染像素差异。Chrome 实打后在第三拍往返点选受击与移步，画面随动作切换，浏览器与 WebGL 未见报错。
- 石桥原生 1152×720 用旧档实走补运，通过 48 项。药篓受到实际攻击时听岚架剑，在对应复盘项可看到同一姿势。交运后核对存读档，回山完成复命。
- 49 组状态测试共 3198 项通过，原有 1578 种切磋及破阵结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 774 个素材及源码输入、1101 个字库码位及新旧各 7 个 HTTP 文件。截图与日志在 `.local/qa/shu-tinglan-guard/`。
- 玩家验收点是常速下辨认听岚何时架剑，收场从第三拍核对接应的人与伤害。Windows 实机、实体触控、设备听感和玩家认可待验证。

## 2026-11-30 · 临阵落剑

松院和石桥的斜俯视 3D 场景在实际命中时出光。普通剑招、穿云与斜影按真实落点起光，斜影的一挥可在多个受击点同时闪现。回澜把对手推出原格时，石尘沿着实际退势扬起。护势减伤亮青弧，击破松木栅则与折栅一起溅出木屑。命中、气血、格线和战报都等各自的接触时机。效果为项目原创建模代码，沿用同一镜头和播放控制。[X1 本机试玩](http://127.0.0.1:18820/contact-effects/)

- 1152×720 原生演阵通过 47 项，实打斜影破栅、三具同时受击、回澜推退和逐拍复盘。960×600 通过 32 项，实际接应挡伤 3 点、砚秋气血 16→14，并以倍速走完。暂停在接触处，逐一比对同一帧开关特效的实际像素，核对木屑、横扫命中、接应与击退扬尘均可见。
- 1152×720 原生石桥用旧档实走补运。暂停出手前，引导与气血都停在真实起势。倍速后药篓受击在自身高度出现光点及护篓青弧。复盘、存读档及回山复命通过 43 项。
- Chrome 实打原阵斜影，暂停、切换倍速并看第五拍复盘，关闭后回到原收场。浏览器与 WebGL 未见报错。
- 49 组状态测试共 3198 项通过，原有 1578 种切磋及破阵结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 773 个素材及源码输入、1101 个字库码位及新旧各 7 个 HTTP 文件。截图与日志在 `.local/qa/shu-contact-effects/`。
- 玩家验收点是在普通速度下看见斜影实际打到的三处，再换回澜确认起击与退位。Windows 实机、实体触控、设备听感和玩家认可待验证。

## 2026-11-30 · 松院阵谱

从正篇后山的「木人演阵 · 免费」可记下布阵中的配置或该局开场的配置。正式破阵用「按阵谱布阵」主动带入站位、路线和择敌。已学起手和接应照谱应用，欠缺的剑式用基础剑式，未学护篓时听岚照分路行动。若来自错落阵，提示正篇用原阵并开启按正式棋面重算的首击路线。可以先微调，再一键取回记录。阵谱随本次打开游戏的当前角色暂存，封面演阵可独立玩，正式结算仍用原养成会话。[X1 本机试玩](http://127.0.0.1:18820/wooden-plan/)

- 1152×720 原生 82 项通过。从听岚切磋首胜进免费错落阵，布置砚秋贴栅、指定中阵，借用穿云与接应。记下后进入正篇，屏上说明采用基础剑式与原分路。按谱落位后，首拍破栅、第四拍首击中阵、第六拍破阵。核对存档结算一时辰和首胜八点修为。
- 960×600 原生 91 项通过。实打免费演阵并在收场记下开场阵谱，再按原入口合练护篓、修习穿云。在正篇应用同一份阵谱，确实带入穿云和接应，第三拍穿云命中，第八拍到时。核对临场微调、重新应用、正式时辰结算和存档。
- Chrome 续用 v72 后山存档，实拖砚秋、记录阵谱、返回正篇按谱落位、破阵并存档。比对旧档在演阵期间保持一致，正式战报记下第一拍破栅，首胜只结算一时辰与八点修为。浏览器与 WebGL 未见报错。
- 49 组状态测试共 3198 项通过，其中木人阵 77 项。原有切磋及破阵 1578 种结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 771 个源码输入、1101 个字库码位及新旧各 7 个 HTTP 文件。截图和日志在 `.local/qa/shu-wooden-plan/`。
- 玩家验收点是演阵试出可用的站位后，在正篇一键落位，能看懂哪些设置按现有修习落地。Windows 实机、实体触控与玩家认可待验证。

## 2026-11-30 · 松院错落

免费木人演阵在同一院落增加错落阵。北木人由 `(5, 1)` 退至 `(6, 0)`，南木人由 `(5, 3)` 前移至 `(4, 3)`，中阵、敌人耐久和招式照旧。玩家换阵可保留站位、入阵路线、起手、指定目标、接应与正在看的预演。斜影首击用紫色六角格和命中数量说明实际覆盖。收场对照标出只换阵形或只换起手。阵形坐标单列于[演阵数据](../games/shu_formation_trial/rehearsal_staggered.json)。[X1 本机试玩](http://127.0.0.1:18820/wooden-staggered/)

- X1 原生 1152×720 通过 64 项，实打三局。默认站位的斜影剑于第五拍首击，原阵扫中三具、第七拍破阵。只换错落阵，首击扫中一具，第八拍到时。保留错落阵和默认站位，只换穿云剑，第四拍刺中中阵，最终第八拍破阵，砚秋余 3 点气血、听岚余 5 点。
- X1 原生 960×600 免费演阵通过 32 项。实拖砚秋、改路线、起手、择敌和接应后往返切阵，确认当前预演及设置保留。正篇通过 26 项，从听岚切磋进入原木人阵，实打首胜并存档，确认一时辰和八点修为。Chrome 实打三局，打开第四拍复盘，退出后仍是两阵对照。浏览器与 WebGL 未见报错。
- 49 组状态测试共 3192 项通过，其中木人阵 71 项。原有切磋及破阵的 1578 种结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 770 个源码输入、1099 个字体码位及新旧各 7 个 HTTP 文件。截图和日志在 `.local/qa/shu-wooden-staggered/`。
- 玩家验收点是在出手前看见错落阵把北、南木人带出了斜影首击，换成穿云后从实际交手确认能否提前接敌。Windows 实机、实体触控和玩家认可待验证。

## 2026-11-30 · 松院接应

木人阵布阵增加可选的「听岚接应」。砚秋第一次命中木人前，听岚找可达邻格。她贴邻并仍在阵中时，替砚秋挡下一击的最多 3 点伤害。接应生效或砚秋首击后，听岚按原路线行动。开场仍选原来的分路。正篇由原合练护篓解锁，免费木人演阵可借试。松院首击预演画出听岚的接应走位，来不及挡就显示「接应未成」。实战、逐拍复盘与正式战报共用实际挡伤记录。[X1 本机试玩](http://127.0.0.1:18820/wooden-cover/)

- 免费演阵用默认布阵、路线和基础剑式，基准在第七拍退阵。只开接应，中阵木人第三拍打向位于栅后的砚秋，听岚挡 3 点，砚秋气血 16→14。听岚随后绕南路，终局第八拍到时、听岚余 10 点气血。1152×720 原生 50 项通过，包含暂停观察实际接触、逐拍点选及重摆复用。
- 960×600 原生 53 项通过。实走后山切磋、进入正式木人阵确认接应未开放、与听岚合练护篓、再开正式阵、复盘和存档。战报记下第三拍挡伤，按原规则结算一时辰。Chrome 实打两局，打开第三拍复盘并回到原两阵对照，浏览器与 WebGL 未见报错。
- 49 组状态测试共 3186 项通过，其中木人阵 65 项。原分路下 1578 种切磋与破阵结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 768 个源码输入、1099 个字体码位及新旧各 7 个 HTTP 文件。截图和日志在 `.local/qa/shu-wooden-cover/`。
- 玩家验收点是用原布阵只换听岚的接应指令，在画面里辨认她先挡的一击，再决定是否值得让她晚些走南路。Windows 实机、实体触控、设备听感和玩家认可待验证。

## 2026-11-30 · 松院探路

沿用松院的斜俯视六角战场。正式木人阵和免费演阵可用「首击路线」查看砚秋怎样接近选定目标、在哪里先挨打，以及出剑前累计受伤多少。换目标、起手、站位或入阵路线会重算。出手前退阵时预演停在退阵。开战后可从实战逐拍复盘核对。[X1 本机试玩](http://127.0.0.1:18820/wooden-opening-trace/)

- 测试用默认站位、路线和斜影剑。两种打法都在第二拍破栅、第四拍第一次被中阵击中。自择受伤 5 点后于第五拍首击中阵，第七拍破阵。指定北阵需向北多走一格，累计受伤 14 点后才于第六拍首击北阵，同拍退阵。
- X1 原生 1152×720 通过 184 项，实点预演切换，核对免费演阵和正篇的实际走位、第一次受击和累计伤害。正篇破阵后回廊问剑并存档。960×600 通过 72 项，实拖砚秋到栅边，预演当场变为北阵首击前退阵，拖回后恢复原路线。Chrome 实点两种首击路线并打到收场，从逐拍复盘返回同一份两阵对照，浏览器与 WebGL 未见报错。
- 49 组状态测试共 3178 项通过。1578 种原有切磋与破阵组合的结算逐字节一致，重建 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 767 个源码输入、1098 个字体码位及新旧各 7 个 HTTP 文件。截图与日志在 `.local/qa/shu-wooden-opening-trace/`。
- 玩家验收点是保留站位、路线和斜影剑，只改起手目标，能从图上指出绕北的一格和第一个来招的位置。Windows 实机、实体触控及玩家认可待验证。

## 2026-11-30 · 松院择敌

正篇木人阵和免费演阵在开战前可给砚秋选起手目标。可以点下方按钮，也可点木人脚下的格子。中路先破栅，南路先绕过矮墙。开始对木人交手后，砚秋优先靠近指定木人，目标退阵或无法接近时自行择敌。第一击结束后继续自动择敌。布阵预演用实际战斗规则计算砚秋第一击的对象、发生拍数与伤害，危险走法可能在出手前就退阵。[X1 本机试玩](http://127.0.0.1:18820/wooden-opening-target/)

- 免费演阵重摆会保留上局起手目标。收场时左右并列指定目标、第一击的实际对象及原来的胜负、破栅和剩余气血。
- X1 原生 1152×720 通过 164 项，960×600 通过 53 项。实点木人格和目标按钮，确认清除、预演、开战锁定、重摆继承及实战一致。1152×720 也从正篇给砚秋选中阵，按预演在第四拍实际命中，再回廊完成问剑与存档。
- Chrome 实打默认阵形的两局斜影。自择在第五拍首击中阵，第七拍破阵。只换北阵后第六拍才首击北阵，并在该拍退阵。两局都由砚秋在第二拍破栅。来回进入逐拍复盘，并核对恢复原对照。浏览器与 WebGL 未见报错。
- 49 组状态测试共 3173 项通过。原自择的 1578 种切磋与破阵组合与基准结算逐字节相同，共对照 11819 拍。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 766 个源码输入、新旧各 7 个 HTTP 文件及 1097 个字体码位。截图与日志在 `.local/qa/shu-wooden-opening-target/`。
- 玩家验收点是使用同一套站位、路线和斜影剑，只换目标，看懂首击拍数为什么不同。Windows 实机、实体触控和玩家认可待验证。

## 2026-11-30 · 两阵对照

免费木人演阵用刚结束的实战做对照。点「再摆一局」保留上一局的站位、路线和起手作为开局，界面随实际编辑提示改动项。打完左右并列两局的剑式、胜负、收场拍数、实际破栅者和拍数、两名弟子剩余气血。再重摆时，以刚打完的一局为对照。玩家仍可进入逐拍复盘，看完回到同一份对照。[X1 本机试玩](http://127.0.0.1:18820/wooden-comparison/)

- Chrome 从封面实打两局。基础剑式第七拍退阵，同一套站位和路线换斜影，第七拍破阵，砚秋余一气血。进入逐拍复盘后返回，复盘前后的对照画面相同。浏览器与 WebGL 未见报错。
- X1 原生 960×600 通过 96 项，实点拖动和换招，核对改一项、改两项及复原时的提示。第三局只换路线，两人改走南路，右栏显示松木栅仍立。退出再进，演阵开启新的一组对照。1152×720 通过 191 项，另实走从正篇进入演阵再退出、正式破阵和阵后问剑，核对正篇的原结算与进度。
- 49 组状态测试共 3165 项通过。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 765 个源码输入、新旧各 7 个 HTTP 文件及 1097 个字体码位。截图和日志在 `.local/qa/shu-wooden-comparison/`。
- 玩家验收点是能否只换斜影起手，就用两局的胜负与气血解释差别，再只改一条路线查看木栅。Windows 实机、实体触控和玩家认可待验证。

## 2026-11-30 · 松栅应声

正式木人阵和免费演阵的松木栅在实际接触把耐久降到零时分开折倒。两截木料留在中路两旁，场上队员踩进已打开的格子时能看见原来的障碍位置。绕南路时，未挨打的松木栅保持站立。复盘沿用每项行动发生前的棋面，往前看时栅栏立起，切到破栅后的行动时显示落地姿势。[X1 本机试玩](http://127.0.0.1:18820/pine-gate-collapse/)

- 木料建模与倒下的姿势由《蜀》项目程序制作。折栅由原命中时机触发，与现有的木栅断裂音效共用接触点。暂停时木料会停在当前姿势。[场景源码](../scripts/formation_skirmish/wooden_formation_stage.gd) · [美术清单](../art/manifest.jsonl)
- X1 原生 1152×720 通过 166 项，实测砚秋首拍击栅、折倒中途暂停、次拍经中路进阵，以及复盘来回切换后回到收场。960×600 实打听岚破栅、砚秋走南路并回廊复命，通过 147 项。两种尺寸的免费演阵均核对双人绕南时木栅保持立起，以及重摆后立起的初始状态。
- Chrome 在封面演阵实点布阵与开战，打完后往返第一、二拍复盘，核对完整木栅与落地残木。回到收场后退出到封面，浏览器与 WebGL 未见报错。
- 49 组状态测试共 3165 项通过。1578 种切磋与破阵组合与基准的结算逐字节相同，重建 11819 拍的实际格位和耐久。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 764 个源码输入与新旧各 7 个 HTTP 文件。证据在 `.local/qa/shu-pine-gate-collapse/`。
- 玩家验收点是能否一眼辨清剑落时木栅从哪里折开，以及下一拍谁已经走过缺口。Windows 实机、实体触控、设备听感及玩家认可待验证。

## 2026-11-30 · 师门问阵

正篇后山首次破阵的战报保留实际破栅者、南路入阵者和两处动作发生的拍数。回听雨廊点 `open_formation_debrief`，叶知闲在原 `formation_debrief` 对话里摊开阵图。「复盘开阵」点评实际出手的剑式，无已记剑式时按实际路线说退步。「复盘接应」按实际破栅和绕行的人给出提示。对白为原创主线补笔，保留原人物、问剑顺序和下一步养成入口。[主线对白](../trunk/wooden-mentor-review.json) · [X1 本机试玩](http://127.0.0.1:18820/wooden-mentor-review/)

- 胜利回报保留一时辰和八点修为。打开问剑免费，选 `debrief_blade` 或 `debrief_team` 各花一时辰，分别可得六点剑术或三点理解，共择一次。「改日再谈」可之后打开。选项显示既有成长和时辰预报。
- 复盘读原有战报正文，已记拍数和原有未记拍数的两种回报都能引用。答复由同一个养成会话按实际记录选择，正式首胜结算时写入。免费演阵中的出招与推进不进入正篇战报。
- X1 原生 1152×720 实走砚秋首拍破栅、听岚次拍绕入，通过 140 项。960×600 实走听岚第二拍破栅、砚秋第三拍绕入，通过 130 项。两种打法均实际回廊、延期、重开、选接应、确认一次收益并存档。
- Chrome 接续已练斜影的旧档，实打两次横扫、横扫共涉及三具木人。收下胜利回报后回廊，选复盘开阵并存档，核对一时辰与六点剑术。上一版「松院回廊」读回相同战报及复盘结果。浏览器与 WebGL 未见报错。
- 49 组状态测试共 3165 项通过，覆盖原有未记拍数的胜局、两路互换、已学斜影、延期及重复结算。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 763 个源码输入、新旧各 7 个 HTTP 文件和 1097 个字库码位。日志与截图在 `.local/qa/shu-wooden-mentor-review/`。
- 玩家验收点是正式交手后，师父能否认出实际破栅和绕南路的人，以及改变起手后能否听出点评差异。Windows 实机、实体触控、设备听感及玩家认可待验证。

## 2026-11-30 · 松院回廊

松院木人阵与免费演阵采用同一座山门院落。训练厅设青瓦回廊、格窗和灯笼，后侧粉墙接半开的院门，庭院石板向前接下山台阶，两旁是矮石花池。原来的 2D 山景继续在实时 3D 场地外延伸。侧光在瓦檐、围墙、木栅和人物之间形成阴影，南路用较暖的石色提示。[X1 本机试玩](http://127.0.0.1:18820/veranda-courtyard/)

- 回廊、院门、台阶、竹丛及花池由《蜀》项目程序建模。瓦件使用实例批次，光照在本场景内计算。来源、作者与 SHA256 记录在美术清单。[场景源码](../scripts/formation_skirmish/veranda_courtyard_stage.gd) · [美术清单](../art/manifest.jsonl)
- X1 原生 1152×720 与 960×600 各通过 113 项。两处阶道在战斗格外。实际操作覆盖拖动、首拍破栅、南路落点、斜影的三个受击格、重摆、逐拍复盘，以及正篇收回报与存档。
- Chrome 从封面实际拖人到木栅左邻，核对路线预演，开战至破阵并回封面。浏览器和 WebGL 未见报错。浏览器和两种原生画面都能看见院门、南侧石阶及场内路线。
- 49 组状态测试共 3154 项通过。1578 种切磋及破阵组合与「松院交锋」结算逐字节相同，逐拍复盘重建 11819 拍的格位和耐久。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 761 个源码输入、新旧各 7 个 HTTP 文件及现用字库。截图与日志在 `.local/qa/shu-veranda-courtyard/`。
- 玩家验收点是能否认出这是蜀山的练剑院落，并在正常速度下看清木栅和听岚绕行。Windows 实机、实体触控、设备声音及玩家认可待验证。

## 2026-11-30 · 松院交锋

免费演阵和正式木人阵在布阵后保留褐色六角格。逐事件播放每一步时，青框标实际落点。出剑先亮琥珀出手格，刀剑接触时才把实际受击格标成暖红。斜影一次击中多具木人时，各受击格一起亮。提示建在石板高度，能被场上的人物和障碍遮挡。暂停时停在当时的出手或落点，收场清掉临时亮格。[X1 本机试玩](http://127.0.0.1:18820/wooden-ground-actions/)

- X1 原生 1152×720 与 960×600 各通过 111 项。实点正篇切磋、演阵和正式破阵，核对首剑接触时松木栅的耐久从 6 到 0，听岚的落点亮在实际南路上。演阵另核对斜影的三个受击格。暂停、暂停时切换倍速、重摆、逐拍复盘与正式结算均通过。
- Chrome 实际拖到栅边、开战、看完胜负并退出演阵，浏览器与 WebGL 未见报错。字体构建纳入战斗脚本与主线对白，本版共有 1093 个码位，浏览器画面已显示原来缺字的「倍速」。
- 49 组状态测试共 3154 项通过。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 759 个源码输入和新旧各 7 个 HTTP 文件。证据在 `.local/qa/shu-wooden-ground-actions/`。
- 玩家验收点是顺着第一拍，看清砚秋从哪一格击中松木栅、听岚下一步往哪儿走。也可原样重摆，换斜影比较单目标和多目标命中。Windows 实机、实体触控、设备声音及玩家认可待验证。

## 2026-11-30 · 松院移阵

正式木人阵和免费演阵共用石桥的拖动逻辑。按住弟子时标原位与可用落点，松手才更改布阵。落到同伴脚下会交换，落到墙格或场外会回原位。Escape 可取消当前拖动。更新玩家正在看的首拍、次拍或路线预演，无预览时显示路线预演。开战锁定站位。石桥试摆继续用屏幕上显示的试摆位置作为拖动起点。[X1 本机试玩](http://127.0.0.1:18820/wooden-deployment/)

- X1 原生 1152×720 与 960×600 各通过 91 项。实点砚秋身体并拖向栅边、挡墙、场外和同伴，核对落位前后规则数据、取消和预演刷新。把砚秋移到木栅左邻，预演从次拍击栅更新为首拍。正式战斗以基础剑式取胜，领取八点修为、扣一时辰。
- 石桥原生走完廊下对阵、借招、试摆、采用旧站位、正式补运和返廊复命，通过 80 项；首趟石桥另通过 55 项，包含从画面显示的试摆位置发起拖动、确认、交割及存读。
- Chrome 分别用鼠标和模拟触摸试放矮墙，再从人物身体移到栅边青格。两条都触发首拍击栅预演，并以基础剑式在第六拍破阵，浏览器和 WebGL 未见报错。
- 49 组状态测试共 3154 项通过。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 758 个源码输入、各版 7 个 HTTP 文件及新增字形。截图和日志在 `.local/qa/shu-wooden-deployment/`。
- 玩家验收点是能否直接从弟子身上抓取并看清合法落点，松手后能否从来势看懂自己改阵带来的变化。Windows 实机、实体触摸、设备听感及玩家认可待验证。

## 2026-11-30 · 开卷演阵

在《初次下山》封面和后山可点「木人演阵 · 免费」。演阵从经过校验的正式木人阵定义创建临时战斗，沿用矮墙、木栅、南路、两拍来势、路线预演和实际剑招演出。可选基础剑式、穿云、回澜或斜影。收场可逐拍复盘，点「再摆一局」用原来的开局站位、路线和所选起手重开。随时离开会回到进入前的封面或后山。[X1 本机试玩](http://127.0.0.1:18820/wooden-rehearsal/)

- 初始站位用基础剑式落败，原样重摆后换斜影，两次出手共扫中三具木人并破阵。两局均能复盘，重试后打开的是本局片段。
- X1 原生 1152×720 与 960×600 各通过 71 项。实走正篇首次切磋并存档，从后山进入演阵打到一半按 Escape。核对会话、完整养成快照与存档描述，以及正式木人阵的原武学条件和一时辰撤回。Chrome 从无档封面实打两局并返回，存档目录无新增检查点，浏览器和 WebGL 未见报错。
- 49 组状态测试共 3154 项通过。X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 757 个源码输入、新旧各 7 个 HTTP 文件和新增文字字形。截图与日志在 `.local/qa/shu-wooden-rehearsal/`。
- 玩家验收点是能否从封面直接找到战斗，能否只换起手或站位就读出两场交手的差别。Windows 实机、设备听感和玩家认可待验证。

## 2026-11-30 · 砚秋出剑

正式后山与石桥的逐事件演出使用已有砚秋 3D 骨架，为基础剑式、穿云、回澜和斜影各定起手、接触与收势。每式在交手接触点取对应骨骼姿势，剑身亮线用右手骨骼上的剑格和刃尖定位，另用实际规则标示受击格与伤害。演练中的砚秋也可用这些动作。资源来源与许可沿用已有研究模型。[X1 本机试玩](http://127.0.0.1:18820/jiang-sword-contact/) · [动作来源](../assets/art/sword_jiang/source.json)

- X1 原生 1152×720 实打切磋和复试，共 134 项。穿云接触时听岚气血 10→6，砚秋仍有 16，之后才播放听岚反击。核对剑身指向、出剑位置、命中帧、结算及原复命。
- 原生 960×600 木人阵共 195 项。斜影从低位转身横扫，同一接触帧让三具木人各掉 4 点耐久。核对入阵、扫击、复盘、存读和阵后问剑。
- 石桥回澜和基础剑式分别通过 86 及 84 项。回澜实推两格，正式交割 12/12。基础剑式在命中前暂停，切换两倍速时剑尖与动作时间保持，再继续交割为 6/12。Chrome 达成回澜实战、存档和前版读回，浏览器及 WebGL 未见报错。
- 49 组状态测试共 3154 项通过。X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 755 个源码输入及新旧各 7 个 HTTP 文件。截图和日志在 `.local/qa/shu-jiang-sword-contact/`。
- 玩家验收点是能否在正常速度下先读出砚秋的起手，接着认出剑身和实际命中的目标。Windows 实机、设备听感及玩家认可待验证。

## 2026-11-30 · 廊下对阵

首趟退回或失守后，听雨廊复命可进入免费补运演练。使用正式石桥的六角格、拖动落位和首两拍来势，借护篓时可在同一阵形比较结果。点「记作补运布阵」可在本次开启的同一局游戏内取用两名弟子的站位。重新打开演练时可回到记下的阵形；到交运木牌开正式补运时，点「按演练落位」选用，正式出招以已学功课和当场选择为准。[X1 本机试玩](http://127.0.0.1:18820/bridge-rehearsal-handoff/)

- 修复重新布阵时倒地棋子残留上一局姿态的问题。重开演练会一并恢复气血、开局位置和棋子站姿。
- 以同样站位实打，按所学守到药篓 2/8，借护篓挡下 3 点，守到 5/8。演练期间完整养成快照保持原值。到交运木牌载入这套站位，正式补运以 2/8 交割，交割结算一时辰，旧回执照常存取。
- X1 原生 960×600 和 1152×720 均完成两场免费演练、重开记阵、首趟试阵切换、正式试摆与载入、交割和返山复命，各有 80 项操作检查通过。Chrome 实拖、借招、记阵和交割，上一版「松院观势」读回同一回执。合并版另从旧档实打木人阵和路线预演，浏览器与 WebGL 均未见报错。
- 49 组状态测试共 3154 项通过。X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 753 个源码输入、新旧各 7 个 HTTP 文件和新增字形。截图和日志在 `.local/qa/shu-bridge-rehearsal-handoff/`。
- 玩家验收点是能否从演练认识借护篓对同阵的作用，并在正式战场自选站位、看出与廊下演练是否一致。Windows 实机、设备听感与玩家认可待验证。

## 2026-11-30 · 松院观势

在正式木人阵的布阵顶部点「路线预演」，场上按青、金两色显示弟子的移步落点和击栅，左上标明第一次击栅或越过分界的拍数。用本场规则副本试跑前三拍，只取入阵前的行动。换位、切换路线和起手会刷新；点首拍或次拍可转去看详细来势。箭头在姓名与气血下方绘制，棋盘继续接收布阵点击。预演免费，开战后自动收起。[X1 本机试玩](http://127.0.0.1:18820/wooden-entry-preview/)

- X1 原生 960×600 实点默认分路、两人同走南路、贴栅换位和次拍来势。默认第二拍，砚秋击栅、听岚从南路进阵。把砚秋放到栅边，预演显示首拍击栅。核对预演时养成与场上状态、开战收起、生效的实际行动、复盘、结算和存读档，通过 193 项。
- Chrome 1152×720 从旧档实点路线预演，换走南路再切回，核对战场结果提示随后恢复。实打破栅、绕行和两次斜影，原「剑式交锋」读回同一结算。浏览器和 WebGL 未见报错。
- 49 组状态测试共 3154 项通过。新增检查逐条比对两名弟子的预演路线与实战早期行动。X1 工作树含改动，本机 HEAD 与已记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 752 个源码输入、新旧各 7 个 HTTP 文件及新增字形。截图和日志在 `.local/qa/shu-wooden-entry-preview/`。
- 玩家验收点是能否读出青线和金线分别属于谁，并预先看懂贴栅抢首拍和两人同走南路的差别。Windows 实机、设备听感及玩家认可待验证。

## 2026-11-30 · 松院破阵

从「回廊问阵」继续，首胜后正式木人阵使用独立的练武院布景。北侧瓦檐、围墙和两座花圃围出院落，暖色石板经过南侧实际开放的一排。中路木栅及挡路石墙按原战斗格位显示，木栅耐久归零后先倒下再让开。模型由场内几何构成，远景与沈听岚立绘沿用现有原创素材。[X1 本机试玩](http://127.0.0.1:18820/wooden-courtyard/) · [场地代码](../scripts/formation_skirmish/wooden_courtyard_stage.gd)

- X1 原生 960×600 实走开篇、剑坪首胜和木人阵，核对 35 格投影、墙格拒绝落位和首拍破栅预测。北位起手实打落败，学过斜影后再打，实际破栅、南路入阵、复盘、结算一时辰、首胜八点修为、存读和阵后问剑，共通过 173 项。
- Chrome 1152×720 从同一旧档进入新旧院落比对，点选斜影并打完整局。「剑式交锋」读回同一回执，含砚秋破栅、听岚绕行及两次斜影共扫中三具木人，未见浏览器或 WebGL 报错。
- 49 组状态测试共 3152 项通过。X1 工作树含改动，本机 HEAD 和记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 751 个源码输入及新旧各 7 个 HTTP 文件。实机截图、日志和产物校验在 `.local/qa/shu-wooden-courtyard/`。
- 玩家验收点是打开布阵后能否先从场地认出中路木栅和南侧缺口，再用首拍验证选的站位。Windows 实机、设备听感及玩家认可待验证。

## 2026-11-30 · 回廊问阵

首趟或补运完成复命后，听雨廊的行动回报读这趟实际交运事实，由叶知闲按完好、受损、撤回或已挡伤给一句指点。受损且未学护篓时，计划允许合练便显示原功课费用，可前往后山。旅程使用 `go_to_mountain`，习得仍需与沈听岚确认原 `drill_basket_cover`。去后山用时和精力从原行动读取，合练实扣一时辰及 8 精力。桥口演练免费。新对白为《蜀》主线候选，SHA256 为 `e9653892011923ef3580f66193d6eb24815f715b695e1161385a2347006845bb`。[对白原稿](../trunk/bridge-mentor-report.json) · [X1 本机试玩](http://127.0.0.1:18820/bridge-mentor/)

- 原生 1152×720 从实际护药 6/12 交割走到复命、试阵、合练与返廊，共 65 项。原阵未练护篓时失守于 0/12，练成后以 3/12 守住。两次演练的时辰、精力和存档状态均保持原值。新习得的护篓存读一致。
- 原生 960×600 以轻篓 5/8 交割并复命，共 27 项。叶知闲说出实际挡下的 3 点。另有 10 项分支检查，包含已学但未挡伤、满篓、撤回、力竭和缺少战术明细的旧回执。
- 修正关闭逐拍复盘的免费自走演练在首拍的类型错误，新增 2 项回归检查。Chrome 从实际复命档走到原合练，核对上山用时和一次合练结算，「临阵战报」读回相同的学习回执。浏览器及 WebGL 无报错。
- 49 组状态测试共 3149 项。X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 749 个源码输入及新旧各 7 个 HTTP 文件。截图和日志在 `.local/qa/shu-bridge-mentor/`。
- 玩家验收点是能否从师傅的话找到护篓或站位的下一次尝试，以及能否在同阵练前练后认出挡伤。Windows 实机、设备听感与玩家认可待验证。

## 2026-11-30 · 临阵战报

正式交手的右上保留最近三条实际命中和援护。战报在呈现命中时读对应的气血或耐久，并写出调息、护篓挡伤、击退和其他实际效果。药篓用受击格和耐久标示命中，具体数值可在战报读取。收场保留最后三条，复盘时收起，返回收场后恢复。[X1 本机试玩](http://127.0.0.1:18820/battle-contact/)

- 原生 1152×720 护药与 960×600 补运各通过 40 项。起手时暂停，战报和气血保持原样；切到两倍速继续，条目与真实逐拍行动顺序一致。桥心看到药篓 12→6，轻篓看到 8→5 及听岚实际挡 3。核对收场、复盘往返、交割和读档。
- 原生 960×600 木人阵通过 137 项，同一次斜影横扫呈现三具木人的实际受击。另以合法布阵在隔离播放中核对紧结恢复、识势停步和换位各自的战报。
- Chrome 实点布阵和开打，核对命中后右上新增信息、暂停期间保留画面、继续到正式交割。「桥头移阵」读回相同回执，浏览器和 WebGL 无报错。
- 49 组状态测试共 3147 项通过。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 746 个源码输入及新旧各 7 个 HTTP 文件。截图和日志在 `.local/qa/shu-battle-contact/`。
- 玩家验收点是能否在正常速度下从最近三条认出出手人、受击对象和挡伤，再通过逐拍复盘定位一击发生在哪个格子。Windows 实机与设备听感待验证。

## 2026-11-30 · 桥头移阵

正式石桥护药和补运的布阵可以直接按住弟子移位。起点和合法落点会亮，松开时才落位或换位。已有来势保持选中的拍数并更新，没有打开来势时显示次拍。试摆仍需确认，原有底部选人后点格的入口也可用。开战锁定布阵。[X1 本机试玩](http://127.0.0.1:18820/bridge-deployment/)

- 原生 1152×720 桥心护药与 960×600 轻篓补运各通过 53 项。实点从人物身上开始拖动，两人可换位。石栏、药篓、敌格和棋盘外会拒绝落位，Escape 可取消。试摆可取消或确认，确认后的正式交手、结算、存读和复命均已通过。
- Chrome 分别用鼠标和模拟触摸，从同一正式存档拖动未选中的砚秋、试投石栏、开打并交割，均以 6/12 交割。「听岚临阵」读回对应回执，浏览器与 WebGL 无报错。
- 49 组状态测试共 3147 项通过。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 745 个源码输入、新旧各 7 个 HTTP 文件和新操作提示的字体覆盖。截图和日志在 `.local/qa/shu-bridge-deployment/`。
- 玩家验收点是能否通过起点和落点标记知道抓住谁、准备放到哪一格，以及松手后能否从来势看清站位带来的变化。Windows 实机、实体触摸和设备听感待验证。

## 2026-11-30 · 听岚临阵

沈听岚的半身立绘进入石桥护药、补运、后山切磋与复试、木人阵的开场和收场。立绘在左下从对白板上方露出，文字集中在底边，原棋盘继续响应布阵输入。来势、交手和复盘阶段收起立绘，退出复盘后恢复实际结局对白。[X1 本机试玩](http://127.0.0.1:18820/battle-portrait/)

- 基于《蜀》现有听岚角色稿，用内置 ImageGen 绘制新姿势，青玉发结、马尾、青衣和佩剑沿用角色设计。选用的 830×900 透明 WebP 为 194070 字节，核对了须保存的原稿、参考和入包文件 SHA256。[素材记录](../assets/art/tinglan/court-portrait-source.json) · [制作提示](../art/prompts/tinglan-court-portrait.txt)
- Linux 原生实点 1152×720 桥心护药和 960×600 补运，各通过 108 项和 80 项。立绘边界与可布阵格分开。核对来势收起、开战、复盘往返、收取正式回执和返山。960×600 木人阵实打胜负及阵后问剑，共 136 项。1152×720 切磋及复试共 128 项，核对两种开场和收场。
- Chrome 以同一存档对照新旧开场，像素差异落在左下对白区域。实点试摆、交手和交割后，「石桥斜照」读回原回执，浏览器与 WebGL 无报错。
- 49 组状态测试共 3147 项通过。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 744 个源码输入和新旧各 7 个 HTTP 文件。截图和日志在 `.local/qa/shu-battle-portrait/`。
- 玩家验收点是能否在桥面和剑坪认出同一个听岚，同时看清青格和实际交手目标。Windows 实机、实体输入和设备听感待验证。

## 2026-11-30 · 石桥斜照

正式护药与补运使用错缝石板，桥面、石栏与两岸台阶采用相近的石色。方向光让岸亭、石栏、人物和药篓在板面落影。白日保持较亮，申时的侧光偏暖，酉时加长投影并让河景转冷。进场从养成时钟读时辰，六角格继续与实际石栏对应。[X1 本机试玩](http://127.0.0.1:18820/bridge-site-light/)

- 原生 1152×720 从同一份申时存档走进上一版和新桥面，两场各通过 60 项。相同镜头的画面比对中，战场上方和下方的界面像素一致。按同一试摆开打并交割，结果同为 6/12。
- 960×600 另实测辰时补运和酉时近岸护药，各 60 项。酉时存档由正式街口档返山、歇息、再下山并重读交运木牌取得。实点试摆、确认、开战、读档和复命，酉时交割在次日得到原流程的回报。
- Chrome 用同一旧档比对新旧桥面，随后完成试摆、确认及交割，为 6/12。「桥头试摆」读回相同回执。浏览器与 WebGL 无报错。
- 49 组状态测试共 3147 项通过。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 740 个源码输入及新旧各 7 个 HTTP 文件。截图和日志在 `.local/qa/shu-bridge-site-light/`。
- 玩家验收点是能否从石栏投影、石板缝和青格分辨缺口，并在申时和酉时都看清脚下的格位。Windows 实机、实体输入和设备听感待验证。

## 2026-11-30 · 桥头试摆

正式护药和补运的布阵提供「试摆」。选弟子后点青格，人物和格线显示试摆位置。右上在同一拍对照原阵与试摆的药篓耐久，场上画出试摆阵形的实际移步与受击。点「确认落位」才采用这个阵形，点「取消试摆」恢复原位。日常布阵仍可直接点青格落位。[X1 本机试玩](http://127.0.0.1:18820/bridge-placement/)

- 原生实点桥心、近岸和轻篓补运，各 56 项。桥心把砚秋试摆到药篓左邻，次拍药篓从原阵 12 点变为试摆 6 点。960×600 轻篓试摆比较 8 点和 5 点，预览同时显示实际护篓挡伤。检查石栏阻挡、换位、取消与重新选人、切换守篓时刷新、确认开打、正式交割、存读及返山复命。
- Chrome 从已练剑的旧档进入桥心，实点试摆、取消、再确认与开打。确认前开始按钮保持锁定，交割后收取 6/12 的回执，「桥头回澜」能读回相同存档。浏览器与 WebGL 无报错。
- 49 组状态测试共 3147 项通过。X1 工作树含改动，HEAD 与本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动及 Web／Windows x86-64 导出通过。核对 739 个源码输入、新旧各 7 个 HTTP 文件和新增文本的字体覆盖，证据在 `.local/qa/shu-bridge-placement/`。
- 玩家验收点是能否在开打前找到拦住拦桥客的站位，能否辨认当前显示的是试摆还是已确认的阵形。Windows 实机、实体输入和设备听感待验证。

## 2026-11-30 · 桥头回澜

在现有六角格战斗中，把后山学成的回澜剑接入正式护药和补运。砚秋可在布阵时选起手。近身第一次命中时造成 2 点伤害，沿实际退路最多推两格。被推开的敌人本拍停手，遇到石栏或占位会缩短退路。两拍来势显示击退方向和停手，复盘和交割回报保留实际效果。[X1 本机试玩](http://127.0.0.1:18820/bridge-returning-tide/)

- 原生 1152×720 从师傅调息、后山练剑和镇上验货走到桥心交运。砚秋落在药篓右侧缺口，听岚留在原位迎敌。同一阵形实打出 6/12 和 12/12，分别通过 77 项和 84 项原生检查。回澜首拍将拦桥客推两格，开战锁定选择。回看该击、交割一时辰、存读和返山复命均已通过。
- Chrome 从原生流程存下的练剑档继续，实点相同站位和回澜起手，收取 12/12 的正式回报。「桥头叙话」读回同一存档和回报，浏览器与 WebGL 无报错。规则试算比较了轻篓补运的同阵起手，并复核石栏挡路、退路被占两种阻挡。
- 49 组现有状态测试共 3147 项通过。沿用先前的全阵形对照，迎敌与守篓各 1768 种布阵，以及后山试剑和剑坪切磋的对应结果逐字节一致。
- X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 及 Windows x86-64 导出通过。核对 738 个源码输入、新旧各 7 个 HTTP 文件和新增文本的字体覆盖，证据在 `.local/qa/shu-bridge-returning-tide/`。
- 玩家验收点是能否从首拍来势找到推开拦桥客的站位，再在实战认出哪一拍拦住他。补运新起手的实机交割、Windows 实机、实体输入和设备听感待验证。

## 2026-11-30 · 桥头叙话

正式护药和补运沿用剑坪的 2D 听岚立绘与对白面板。开场根据实际桥心、近岸石栏或轻篓说一句。布阵可以直接进行，点来势或开打会收起对白。收场读实际药篓剩余耐久、胜负和挡伤者。复盘时收起，从复盘回到收场会还原那一句。[X1 本机试玩](http://127.0.0.1:18820/bridge-dialogue/)

- 新对白为《蜀》主线现场短句，原稿归档于 `trunk/`。核对全部 91 个不同的对白字符可由包内字体显示。[对白源码](../trunk/stone-bridge-exchange.json) · [立绘来源](../assets/art/tinglan/source.json)
- 1152×720 原生实打桥心护药至完整药篓，106 项。960×600 从旧补运档进入，实际护篓挡 3、以 5/8 交割，78 项。两条路线均实点来势、恢复开场、打开并退出复盘、交割、存读和返山复命。
- 1152×720 另实打受损交割和药篓失守，分别以 6/12 与 0/12 显示对应短句，83 项和 60 项。用合法布阵的隔离试算复核砚秋实际挡伤及双方力竭的台词分支。Chrome 实点近岸分装与补运，核对开场、收场及交割，前一版「交手节奏」读回相同回执，浏览器与 WebGL 无报错。
- 原生木人阵回归 135 项，复核同用对白面板在预判和复盘之间的收起及恢复。49 组现有状态测试共 3123 项通过。
- X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动及 Web／Windows x86-64 导出通过。核对 737 个输入和新旧各 7 个 HTTP 文件，证据在 `.local/qa/shu-bridge-dialogue/`。
- 玩家验收点是能否从听岚的开场找到该留意的通路，交手之后能否认出她回应的是哪一击。Windows 实机、实体输入和设备听感待验证。

## 2026-11-30 · 交手节奏

正式后山试剑、切磋、复试、木人阵、护药与补运开战后出现暂停和两档倍速。暂停同时停住等拍、人物动作、剑光、气血显示和现场音效。可在暂停中切换倍速，继续后从原处接上交手。收场时两键收起，恢复原复盘和收取回报入口。[X1 本机试玩](http://127.0.0.1:18820/battle-pacing/)

- X1 原生续旧补运档，实际在等首拍和侧路客起手中暂停，核对等拍余量、刀尖、气血、拍数和音效播放状态。暂停中切到两倍速，继续后原来那一击只出现一次，交割、存读和返山通过，共 74 项。
- 同一个 960×600 补运布阵实点一倍和两倍，分别约 7.0 秒及 3.5 秒收场。逐拍行动、规则结算及正式交割结果一致，均以 5/8 交割。两种速度各通过 65 项原生检查。
- X1 原生以两倍速实打切磋与木人阵，共 135 项，覆盖南路步态、北阵远射、斜影横扫、破栅回看和阵后问剑。Chrome 实点暂停与倍速，核对冻结期间的棋盘像素，再继续至复盘和交割。「桥上守篓」读回同一回报，浏览器与 WebGL 无报错。
- 49 组状态测试共 3123 项通过。X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 及 Windows x86-64 导出通过。核对 735 个输入和新旧各 7 个 HTTP 文件，证据在 `.local/qa/shu-battle-pacing/`。
- 玩家验收点是看到起手时能否及时暂停，常速与倍速下是否都能看清命中，能否顺利进入原复盘。Windows 实机、实体输入和扬声器听感待验证。

## 2026-11-30 · 桥上守篓

正式护药与补运布阵时，可把听岚的「迎敌」切成「守篓」。她沿棋盘可行路线靠到药篓旁，到了就守在篓边，敌人进射程时出手。跟实际修习得到的「护篓」一起使用时，挡伤仍来自这门功课。两拍来势会列出回护或留守，开打后锁住指令，收场可按原来的步骤复盘和交割。[X1 本机试玩](http://127.0.0.1:18820/bridge-orders/)

- 固定布阵对照里，桥心首趟让砚秋站到药篓右侧，听岚留原位。守篓让听岚首拍回到篓边，结果为 12/12；在同样阵形用迎敌则守到 6/12。补运让听岚站到轻篓左下方，迎敌守到 8/8；守篓时她实际挡下 3，轻篓仍受伤到 5/8。两种指令各有适用阵形。
- 布阵与推演期间核对规则状态和养成快照。实际动作在开始后按选定指令走，回护和留守进本场复盘，正式回报记下实际使用的守篓指令，仍由交割入口结算一时辰。
- X1 原生 1152×720 实点桥心两种指令，分别通过 70 项和 92 项。960×600 续入旧护篓档实点补运迎敌和守篓，分别通过 41 项和 64 项。Chrome 实点补运守篓、复盘和交割，新回报由「逐拍复盘」读回，浏览器与 WebGL 无报错。
- 分别枚举 1768 种迎敌和守篓方案。迎敌正式结果与上轮逐字节一致。守篓 9021 拍的复盘起点、拍末气血和格位与实际规则输出一致。
- 49 组状态测试共 3123 项，包含新增的守篓指令、真实回护路线、开战锁定和交割检查。
- X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动及 Web／Windows x86-64 导出通过。核对 734 个输入、新旧各 7 个 HTTP 文件，证据在 `.local/qa/shu-bridge-orders/`。
- 玩家验收点是能否从同一布阵的两拍来势判断哪种指令值得选，实战中能否看明白听岚在留守还是向篓边移动。Windows 实机、实体输入和设备听感待验证。

## 2026-11-30 · 逐拍复盘

正式后山试剑、切磋、复试、木人阵和石桥护药、补运，收场时可按拍查阅实际行动。选中一条后，棋盘回到动作前的位置与气血，显示这一步的移动、命中或退路。每拍列出两名弟子及药篓或木栅的前后数值。复盘记录只在当前收场保留，退出后恢复原棋盘、结局文字与对白。[X1 本机试玩](http://127.0.0.1:18820/battle-review/)

- 原生实际点击验证三条路线。后山试剑定位第二拍回澜与两格退路，共 118 项。补运定位轻篓从 8 到 5 和听岚挡 3，共 76 项。木人阵从收场回查木栅由 6 到 0，再恢复倒下的木栅与胜利对白，共 135 项。来回复盘期间核对规则状态和养成快照，正式交割或收取回报后核对一次结算、存读和返山。
- Chrome 用旧补运档实打后点第二拍与护篓记录，核对攻击线、选中行和返回收场。交割后「试剑木人」读回同一回执，浏览器与 WebGL 无报错。用实际招式定义和合法阵形的隔离检查另核对紧结、识势和换位的记录。
- 枚举 5182 种合法布阵与起手，逐条比对复盘来源、目标格、拍末气血与位置，共核对 30268 拍。对应正式结算与原基线逐字节一致。49 组现有状态测试共 3101 项通过。
- X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动及 Web／Windows x86-64 导出通过。核对 733 个输入及新旧各 7 个 HTTP 文件，证据在 `.local/qa/shu-battle-review/`。
- 玩家验收点是能否先找到改变结果的一拍，再从记录和场上位置解释它。Windows 实机、实体输入和设备听感待验证。

## 2026-11-30 · 试剑木人

后山守药篓用两具立体机关。朱漆撞阵木人移步向前，冲篓时前倾撞梁；蓝箍扫阵木人转动横杆，沿实际两格攻击线亮到受击处。木人转向、命中与退路由同一场交手驱动。模型复用正式木人阵的底座、转轴和木纹。[X1 本机试玩](http://127.0.0.1:18820/trial-puppets/)

- 造型与动作由《蜀》项目使用 Codex 制作。新增撞梁和横杆用原机关程序生成，来源、版次及 SHA256 已记入美术清单。[机关源码](../scripts/formation_skirmish/wooden_puppet_stage.gd) · [美术清单](../art/manifest.jsonl)
- X1 960×600 从师父指点开始，实练回澜后选基础剑式作对照。扫阵先打中两格外的砚秋，随后朱漆木人在第二拍撞篓，耐久到 6/12。X1 1152×720 同样落位，改用回澜击退同一具木人两格，模型移到算出的落点，药篓守到 12/12。两条分别通过 100 项和 103 项原生检查，包含存读、复命及下山时辰。
- 正式木人阵在同包复核北阵远射、松木栅、南路、斜影横扫和阵后问剑，共 118 项原生检查。Chrome 用旧版初练档实点回澜守篓，以 12/12 收场，「桥头两客」读回同一回执。浏览器与 WebGL 无报错。
- 49 组状态测试共 3101 项通过。枚举 1836 种试剑布阵与起手和 1578 种切磋与破阵组合，正式结果分别与原基线逐字节一致。
- X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动及 Web／Windows x86-64 导出通过。核对 731 个输入、新旧各 7 个 HTTP 文件，证据在 `.local/qa/shu-trial-puppets/`。
- 玩家验收点是能否看明白谁会先出手，以及回澜怎样用击退替代一次硬挡。Windows 实机、实体输入和设备听感待验证。

## 2026-11-30 · 桥头两客

正式首趟和补运的拦桥客、侧路客改用可转身和迈步的立体人物。赤衣拦桥客对实际目标压肩挥棍，侧路客以斗笠、蓝灰衣和短刀区分，旋身后沿实际攻击线出刀。棍势和刀光从可见武器末端引出，接触时按实际结果亮受击格。场上队伍标记改用细环，落脚处保留淡影。[X1 本机试玩](http://127.0.0.1:18820/bridge-bandits/)

- 两套造型与关节动画由《蜀》原棋子图稿重建，源文件直接生成几何。造型沿用原稿的红头巾、木棍、斗笠及短刀，来源、版次、作者和 SHA256 记录在美术清单。[角色源码](../scripts/formation_skirmish/bridge_bandit.gd) · [美术清单](../art/manifest.jsonl)
- X1 960×600 用原实练护篓档打开补运。验证拦桥客实际迈步和压肩、侧路客转身带刀、攻击线从木棍末端开始，以及药篓命中时才从 8 降到 5。一时辰交割、旧档读入和返山复命均通过，共 61 项原生检查。
- X1 1152×720 从师父调息实点到桥心首战及返山复命，通过 84 项原生检查。Chrome 续入近岸分装档和已练护篓的补运档，实打并交割，两份回执均由「石桥守篓」读回。浏览器和 WebGL 无报错。
- 49 组状态测试共 3101 项通过。枚举 1768 种石桥布阵与修习组合，首趟及补运的正式结算与「石桥守篓」逐字节一致。
- X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动与 Web／Windows x86-64 导出通过。核对 729 个输入、新旧各 7 个 HTTP 文件，证据在 `.local/qa/shu-bridge-bandits/`。
- 玩家验收点是能否只看服色、轮廓和动作就分清两路威胁。Windows 实机、实体输入和设备听感待验证。

## 2026-11-30 · 石桥守篓

正式首趟护药和补运的桥面通过石阶与引道接到两岸，近岸有一处低瓦亭，岸边碎石接入原河景。新构件在棋格外围，盘内石栏仍与对应障碍格对齐。亮青线示意布阵，实际受击时才标朱边。后山试剑、石桥护药和补运沿用剑坪的逐事件演出、3D 听岚和音效开关。[X1 本机试玩](http://127.0.0.1:18820/guarded-exchange/)

- 首趟在实际验货后进入桥心布阵。移动听岚时次拍预判从 12 变为 6，回原位又恢复为 12。守完带回交割与复命。补运用已练护篓旧档，轻篓在第二拍起手仍显示 8，接触后显示 5，场上并列显示药篓受击 3 和听岚挡 3，并在当刻播放格挡音效。两趟分别通过 78 项与 53 项原生检查，包含实际点击、正式一时辰结算和原样存读。
- 后山试剑的紧结修复、识势停步和同门换位都在各自真实事件上显示。用实际招式定义和合法阵形的隔离演出检查，覆盖耐久加回、木人停步和两人互换。石桥和后山的动作播放完再开放收回报。
- Chrome 实点旧补运档的落位、来势和护送，轻篓以 5/8 交割。旧练剑档实打后山试剑，回澜击退两格并守住 12/12。两份回执均由「剑坪叙话」读回，浏览器与 WebGL 无报错。
- X1 原生后山试剑通过 92 项，覆盖初练、守篓、存读、复命和下山验货。正式切磋与复试在同一版本复核对白、推演、跨场静音和师父回报，共 128 项。
- 49 组状态测试共 3101 项通过。枚举 1768 种石桥阵形、1836 种后山试剑阵形与起手、1578 种切磋与木人阵阵形及起手，正式结算分别与旧基线逐字节一致。
- X1 工作树含改动，HEAD 和本机记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动及 Web／Windows x86-64 导出通过。核对 727 个输入、新旧各 7 个 HTTP 文件，证据在 `.local/qa/shu-guarded-exchange/`。
- 玩家验收点是布阵时能否认清两岸和石栏，开打后能否把冲撞、减伤和药篓耐久对上。Windows 实机、实体输入和扬声器听感待验证。

## 2026-11-30 · 剑坪叙话

在同一片 3D 战场上，复用听岚已有的后山立绘，在布阵和收场时显示她的屏上对白。初次切磋提示直刺，复试照应北边的新站位，木人阵先商量中路与南路。打开推演或实战时收起对白。收场按实际胜负选词。中路破栅和南路绕行由两人分别完成时，听岚会提到把这两路画下来，和原「阵后问剑」接上。[X1 本机试玩](http://127.0.0.1:18820/court-dialogue/)

- 对白由《蜀》为现有后山主线交锋编写，归档在 `trunk/`。角色头像沿用有来源记录的原后山立绘，版次、源文件与检查哈希见构建清单。[对白源码](../trunk/sword-court-exchange.json) · [立绘源记录](../assets/art/tinglan/source.json)
- 1152×720 原生通过 128 项，含初次切磋与复试的不同开场和胜利回应、推演切换、音效开关、回执和复命。960×600 原生通过 118 项，含木人阵先失利再胜、实际分路对白及阵后问剑。1680 种布阵与路线试算覆盖木人阵的失利、到时、一般得胜和两种实际分路得胜。
- 49 组状态测试共 3101 项通过。Chrome 从旧斜影档续入，实点推演核对对白收起与复现，实际完成木人阵并显示收场对白。「剑坪声响」读回同一回执。浏览器与 WebGL 未见错误，数字音频也通过关闭及恢复核对。
- 枚举 1578 种部署与起手，结算及出招回报与「剑坪声响」逐字节一致。X1 含改动工作树的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 726 个输入及新旧各 7 个 HTTP 文件，证据在 `.local/qa/shu-court-dialogue/`。
- 玩家验收点是开场是否像同门在剑坪商量、是否容易继续布阵，以及收场能否认出双方刚才走过的路线。Windows 实机、实体输入、扬声器听感和玩家验收待验证。

## 2026-11-30 · 剑坪声响

切磋、复试和木人阵加入落脚、挥剑、直刺、远射、普通接触、格挡、木击和破栅八种短音效。脚步和挥剑各有播放器，连续发生时都能听到。命中时按命中事件选择接触声，木栅归零时响一次破裂声。右上音效按钮可在战斗中停止声音，并带入本次运行的下场交手。[X1 本机试玩](http://127.0.0.1:18820/court-sound/)

- 音效由《蜀》项目使用 Codex 合成，WAV 为 32 kHz 单声道 16 位 PCM。八段均可从同一生成器逐字节复现，源记录包含用途、长度、版次与 SHA256。[音效源记录](../assets/audio/formation/source.json) · [生成器](../tools/render_formation_sfx.py)
- 原生 1152×720 通过 110 项，含实点音效关闭及恢复、静音跨入复试、直刺和接触按事件出声。960×600 通过 111 项，含南路落脚、北阵远射、木栅归零、斜影同一记横扫、存读档及阵后问剑。
- X1 的 PipeWire 音频监视器捕获到原生木人阵进程的数字输出，峰值约为满幅的 26%。49 组状态测试共 3101 项通过；1578 种布阵与起手的结算与上一版逐字节一致。
- Chrome 实打时监测该浏览器进程的单独输出。开启时有有效音频，关闭后连续一秒的采样值均为零，恢复后能读到后续交手信号。木人阵完成后，「听岚出剑」读回同一回执。采样记录在 `.local/qa/shu-court-sound/final-browser/device-level.json`。
- X1 含改动工作树的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 723 个输入和新旧各 7 个 HTTP 文件。证据在 `.local/qa/shu-court-sound/`。
- 玩家验收点是能否听出脚步、起手、受击和破栅的区别，以及各声效在正常播放速度下的音量。Windows 实机、实体输入和扬声器听感待验证。

## 2026-11-30 · 听岚出剑

给正式切磋、复试和木人阵中的沈听岚做有光照的立体角色。以原后山站像为造型依据，保留深色衣袍、青色发带和高马尾。她转向实际移步的方向，双脚交替，发带随动作变化。切磋的直刺由实际剑尖引出剑光，收剑跟随交手节奏。[X1 本机试玩](http://127.0.0.1:18820/tinglan-fighter/)

- 造型与动作由《蜀》项目使用 Codex 程序制作，作为原创游戏素材随当前代码管理。造型来源是原后山站像及其源记录。模型版本 `v0.4.64`，源文件和站像的 SHA256 在该版本构建清单中可查。[模型源码](../scripts/formation_skirmish/tinglan_fighter.gd) · [原画来源](../assets/art/tinglan/source.json)
- 1152×720 原生初次切磋与复试核对实际进攻方向、剑尖在战场上的投影、命中、退阵和回廊复命，共 97 项。960×600 原生沿南路入阵，核对步态、斜影破阵、存读和阵后问剑，共 108 项。
- 49 组状态测试共 3101 项通过。Chrome 续入旧档，实点两拍推演后用斜影取胜，再从「剑坪推演」读回同一回执。浏览器与 WebGL 未见错误。
- 枚举 1578 种布阵与起手，结算和招式回报与「剑坪推演」逐字节一致。X1 含改动工作树的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 711 个输入和新旧各 7 个 HTTP 文件，证据在 `.local/qa/shu-tinglan-fighter/`。
- 玩家验收点是能否从俯视画面区分同门听岚、看清她朝谁出剑，并跟上南路入阵。Windows 实机、声音、实体输入和玩家验收待验证。

## 2026-11-30 · 剑坪推演

切磋、复试和木人阵加入「首拍来势」与「次拍来势」。从当前布阵复制一局，用实战规则试算双方的行动。图中虚线表示移步，实线表示出手，朱边显示受击格，左上按顺序列出行动和气血或耐久变化。换剑式、落位或改走中路和南路时，当前一拍随之更新。再次点选或实战开打会收起推演。[X1 本机试玩](http://127.0.0.1:18820/duel-forecast/)

- 1152×720 原生切磋和复试实点两拍、换穿云、换行及收起。首拍依次显示听岚 10→6、砚秋 16→10，实打结果和回执一致，共 91 项。960×600 原生切换中路与南路的次拍，砚秋贴栅时首拍预测栅栏 6→0，实物仍处于布阵状态。实打斜影取胜、存读档和阵后问剑，共 105 项。
- 49 组状态测试共 3101 项。新增检查覆盖推演重复读、路线切换和实战行动逐项对照。
- Chrome 从旧斜影档续入，实点首拍、次拍和收起，再以斜影取胜。「木人机关」读回同一回执，未见浏览器或 WebGL 错误。
- 枚举 5988 种合法布阵、剑式与路线组合，逐个核对 11976 个开场拍的气血和行动，推演与实战一致。与「木人机关」相比，1578 种结算和招式回报逐字节一致。
- X1 含改动工作树的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 709 个输入及新旧各 7 个 HTTP 文件的 SHA256，证据在 `.local/qa/shu-duel-forecast/`。
- 玩家验收点是开打前能否从箭线和行动顺序看懂一次换位或换招的效果。Windows 实机、设备听感、实体输入及玩家验收待验证。

## 2026-11-30 · 木人机关

「与听岚闯木人阵」的中、北、南三阵用程序建模。八棱底座和木轴对应实际站位，施加木纹和各自漆色，关节随实际出手转动并受场景光照。中阵、南阵转身扫击，北阵的远射用短箭光显示真实起止位置。受击时依照「剑坪交手」扣血，归零后木人从脚下向一侧倒下。[X1 本机试玩](http://127.0.0.1:18820/wooden-puppets/)

- X1 原生 960×600 通过 99 项。实点砚秋到北排最右格，第七拍看到北阵远射。再练斜影，用默认站位实打，两次扫中同三具木人，核对木轴随扫击转动、木人倒下后才收回报、存读档和阵后问剑。
- 以「剑坪交手」为基线复核 1578 种切磋、破阵布阵和起手组合，结算与招式回报逐字节一致。
- 49 组状态测试共 3096 项通过。Chrome 从旧斜影档续入，实打木人阵，核对破栅、南路、两次横扫及八点首胜修为。「剑坪交手」读回同一回执，浏览器及 WebGL 未报错。
- X1 含改动工作树的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 708 个输入及新旧各 7 个 HTTP 文件的 SHA256，证据在 `.local/qa/shu-wooden-puppets/`。
- 玩家验收点是能否凭色彩、轮廓和动作分清三具机关，看清扫击和远射的方向。Windows 实机、实体输入、设备听感和玩家验收待验证。

## 2026-11-30 · 剑坪交手

切磋、复试和木人阵逐个播放同一拍内的移步、起手和反击。接触时一起显示受击格、伤害、场上气血和底栏气血，出手名跟随当前招式。两格直刺用剑线，斜影的同一记横扫在接触时同时更新三个目标。击退走真实落点，熟招随后补步。木栅耐久归零后倒下，最后一拍的退阵结束才可收回报。[X1 本机试玩](http://127.0.0.1:18820/ordered-duels/)

- 1152×720 原生初次切磋和复试中，第一拍穿云先将听岚的气血从 10 降到 6，砚秋仍有 16。听岚反击后砚秋降到 10。终局等退阵播完才开放回报，复试存读和回廊复命通过，共 77 项。另以回澜剑的真实事件验证接触于原格、对手退两格、砚秋随后进一格。
- 960×600 原生木人阵在同一记斜影接触前保留三具气血，接触时同时扣血。木栅归零的当帧仍在场，倒下后消失。核对两次横扫、南路、首胜收益、续档和阵后问剑，共 87 项。
- 49 组状态测试共 3096 项通过。
- Chrome 续入旧斜影档，实打后记下破栅、绕行、两次横扫和八点首胜修为。「剑坪明阵」读回同一回执，未见浏览器或 WebGL 错误。
- 枚举与上一版相同的 1578 种正式切磋及破阵组合，结算与出招回报逐字节一致。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 706 个输入及新旧各 7 个 HTTP 文件。X1 含改动工作树的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`。证据在 `.local/qa/shu-ordered-duels/`。
- 玩家验收点是能否在同一拍内分清先手和反击，能否看见一剑横扫多具木人，以及当前播放速度是否容易跟上。Windows 实机、设备听感、实体输入及玩家验收待验证。

## 2026-11-30 · 剑坪明阵

松下剑坪的切磋、复试和木人阵试用紧凑面板。布阵及起手信息各用单行，木人阵把路线和剑式并排。青格用深色外边和亮青内边压住石板纹理，选中弟子脚下加亮。开打后可布阵提示收起，朱边按实际命中事件标出，横扫和对手的反击都能看到落点。南路用虚线箭头指向矮墙外的缺口。[X1 本机试玩](http://127.0.0.1:18820/court-readability/)

- 960×600 原生实点中路、南路和斜影，核对点击矮墙不移位，起手和路线同一行，自动交手前后镜头稳定。斜影两次各扫中三具，实际破栅、绕行、取胜、存读档并向师父问剑，通过 86 项。
- 同尺寸截图中，木人阵战场外框比「松下比剑」高约 75 像素。1152×720 原生实点初次切磋和复试，核对两格穿云剑、原首胜结算、存读档和回廊复命，通过 65 项。
- Chrome 从旧斜影档续玩，实际选择起手并完成木人阵。记录两条路线、两次横扫与八点首胜修为，「松下比剑」能读回同一回执，未见浏览器或 WebGL 错误。
- 49 组状态测试通过 3096 项。与「松下比剑」逐项比对 1578 种正式切磋以及木人阵布阵、起手组合，结算与出招回报逐字节一致。
- X1 含改动工作树的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 705 个输入及新旧各 7 个 HTTP 文件的 SHA256，证据在 `.local/qa/shu-court-readability/`。
- 玩家验收点是开打前能否直接看出放人范围和南路缺口，能否从受击格和场上动作看懂横扫与反击。隔离原生会话未能打开音频输出。Windows 实机、设备听感、实体输入及玩家验收待验证。

## 2026-11-30 · 松下比剑

正式切磋、复试和木人阵复用「松下剑坪」的石路、山门和松林，场内障碍按各战斗的实际格位摆放。剑坪上的山石挡路，木人阵中的矮墙留出南路，松木栅被击破后从场上消失。[X1 本机试玩](http://127.0.0.1:18820/mountain-duels/)

- 「后山演阵」保留为可从封面直达的基础模板。正式遭遇复用它的斜俯视镜头、六角格布阵及自动交手。逐事件演出沿用「剑式交锋」，同一批 1578 种切磋和破阵组合与上版结算逐字节一致。[后山演阵](#2026-11-30--后山演阵) · [剑式交锋](#2026-11-30--剑式交锋)
- 49 组状态测试通过 3096 项。X1 原生 1152×720 实点正式切磋、复试和回廊复命，通过 65 项。960×600 实点切磋、破阵、练斜影后以原站位取胜，核对木栅消失、续档及阵后问剑，通过 82 项。
- X1 含改动工作树的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 704 个输入及新旧各 7 个 HTTP 文件的 SHA256。证据在 `.local/qa/shu-mountain-duels/`。
- Chrome 续入 v72 的练剑档，实打木人阵并记下两条路线、斜影横扫和首胜收益。另续入 v69 的初练档，换位后带回澜击退木人，守住药篓。v72 读回两份相同回执，两条路线均未见浏览器或 WebGL 错误。
- 试玩观察点是能否认出同一处后山，能否从木栅、矮墙和缺口判断如何走中路和南路。Windows 实机、实体输入、设备听感及玩家验收待验证。

## 2026-11-30 · 剑式交锋

在后山实练剑式，带入听岚切磋或木人阵。穿云剑按真实起止格画出清直剑光，松风出剑入守后亮起护圈，挑月斩断来势时标记被截的目标。回澜显示真实击退距离与挡路。斜影横扫由一段挥剑带出多格命中，落点按实际伤害事件逐格亮起。[X1 本机试玩](http://127.0.0.1:18820/sword-forms/)

- 两格穿云实际打出 4 点伤害，中间有山石时这条剑路没有命中事件。松风的实战反击从 6 点降为 3 点，回执记下实际挡住的 3 点。挑月截势时对手本拍没有反击。
- 默认双路木人阵用基础剑式失利，实练斜影后用原布阵，连续两拍各扫中三具，共削去 20 点耐久。每次挥剑只播放一次，六次命中的伤害各自显示。按原规则花一时辰，首胜得八点修为并开放阵后问剑。
- 49 组状态测试共 3096 项通过。隔离导入、启动及 Web／Windows x86-64 导出通过。X1 含改动工作树的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，Godot 为 4.7.2。核对 703 个输入和新旧各 7 个 HTTP 文件。1768 组石桥布阵和 1836 组后山试剑布阵及起手的新旧正式结算逐字节一致。
- 同一批 1578 个正式切磋和双路破阵组合在 v71、v72 的结算与出招回报逐字节一致。1152×720 原生实练并实点穿云、挑月、松风三式，保存松风首胜后回廊复命，共 72 项。960×600 从师傅开篇走到先输木人阵、练斜影、同位取胜和阵后问剑，共 73 项。
- Chrome 续入 v71 的斜影档，实打木人阵并写入八点修为和两次横扫事实。v71 读回同一回执，浏览器与 WebGL 未报错。
- 玩家验收点是能否从剑光分清直刺、守势、截势与横扫，以及是否看得出伤害落在哪一格。Windows 实机、实体输入和设备听感待验证。证据在 `.local/qa/shu-sword-forms/`。

## 2026-11-30 · 桥头来势

从交运木牌进入正式首趟或次日补运，两场都可切换首拍与次拍。虚线指实际试算的移步，朱框指预计受击格，金线圈出这一趟实际的药篓落点。调息与护篓的抵伤写在预判和实战的对应一击旁。[X1 本机试玩](http://127.0.0.1:18820/bridge-forecast/)

- 首趟逐匾复核，药篓留在桥心，同一布阵下次拍受击 6。按记号分装，药篓在近岸石栏后；次拍仍为 12，拦桥客继续绕栏。已有调息时，首拍侧路客对砚秋的伤害是 1，挡下 3。
- 补运用 8 点耐久轻篓。砚秋留原位、听岚在药篓左侧相邻格时，原试阵按所学是 8→2，学完护篓后正式预判和实战均为 8→5，写明听岚挡 3。沿用免费借招演练与实际次日门槛。
- 49 组状态测试共 3087 项通过。1152×720 原生从师父调息、验货走完首趟及复命，共 76 项。960×600 续入 v70 实练护篓的补运存档，实点邻格、核对减伤、交割、存读并复命，共 50 项。
- Chrome 分别从 v70 的近岸分装档和已练护篓的补运档续玩，实际切次拍、落位和交运，再由 v70 读回逐字段相同的回执。后山来势的同阵换招也在新场景入口重新实测。
- Godot 4.7.2 导入、启动和 Web／Windows x86-64 导出通过。X1 含改动工作树的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`。比对 702 个输入及新旧各 7 个 HTTP 文件。两版对同一批 1768 种合法桥上布阵和修习组合、1836 种后山布阵与起手组合的正式结算逐字节一致。
- 玩家验收点是能否从两种验货落点看懂石栏带来的绕路，以及能否在学过护篓后把听岚摆到能挡住的位置。Windows 实机、实体输入、声音听感及玩家验收待验证。证据在 `.local/qa/shu-bridge-forecast/`。

## 2026-11-30 · 开场来势

松下剑坪开打前可以看「首拍来势」和「次拍来势」。场上虚线表示实际试算的走位，朱框表示预判受击格。药篓栏显示当前查看那一拍的起止耐久，左上记下木人追谁、谁受击以及哪具木人停手。再点同一拍可收起预判。开始守篓后进入实时战斗显示。[X1 本机试玩](http://127.0.0.1:18820/opening-forecast/)

- 试算复制布阵和已选起手，由副本实际推进两拍。调位置和换剑式会刷新提示，查看期间原阵、药篓、所学招式和养成时辰保持原值。正式试剑仍在收场时记一时辰。
- 砚秋留在原位、听岚站远排左端。基础剑式预判次拍药篓 12→6，实战也降到 6。换回练过的回澜，同阵的撞阵木人停手，实战药篓保持 12。
- 49 组状态测试共 3081 项通过。原生 1152×720 实点换成回澜，共 92 项。960×600 保留基础剑式验证药篓受击，共 90 项。两边都实点切拍、关闭预判、移动听岚、开战、存读并回廊复命。
- Chrome 从 v69 的练剑存档续玩，实点次拍、移开听岚、比较两个起手，再用回澜守到药篓 12/12。v69 读回逐字段相同的回执，浏览器与 WebGL 未报错。
- X1 上 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，从含改动的工作树验证。Godot 4.7.2 隔离导入、启动，Web 和 Windows x86-64 导出通过。比对 703 个输入和新旧各 7 个 HTTP 文件。新旧版对同一批 1836 组合法站位与起手的收场数据逐字节一致。
- 玩家验收点是能否看懂虚线和朱框，开战前能否通过挪人或换招保住药篓。Windows 实机、实体输入、声音听感和玩家验收待验证。证据在 `.local/qa/shu-opening-forecast/`。

## 2026-11-30 · 松下剑坪

在「后山试剑」换上连接山路的练剑场。保留后山水墨远景，增设实体山门、阶梯、石墙和层叠的松林。石板铺进两侧山地，角色在石面上用接地影与细队伍环区分敌我。镜头略向山门一侧移，完整六角格仍在可见范围内。[X1 本机试玩](http://127.0.0.1:18820/mountain-court/)

- 三块盘内山石的水平中心来自障碍格。场边松树、石柱和散岩落在棋盘外围。石板用四组材质批量绘制，沿用后山石面着色器并加松荫明暗。Web 主资源包比上版增加 9768 字节。
- 从练剑回报进场，可点到最远的可布阵格。点盘内山石会保留原站位。回澜仍按实战结果显出击退路和山石阻挡。新旧版在 1836 组合法布阵与起手组合中生成逐字节相同的结算状态。
- 49 组状态测试共 3072 项通过。X1 原生 1152×720 与 960×600 分别通过 95 和 99 项。两种尺寸都检查了全部棋格的投影、三块山石位置、实际点击、原结算、存读档及回廊复命。
- Chrome 用 v68 的练剑存档进入新场地，打完实际守篓并保存。回到 v68 后读回同一回执，浏览器和 WebGL 未报错。
- X1 上 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，从含改动工作树验证。Godot 4.7.2 隔离导入、启动，Web 和 Windows x86-64 导出通过。比对 700 个输入和新旧各 7 个 HTTP 文件的 SHA256。
- 玩家验收点是能否第一眼看出这是后山的练剑场，以及能否顺手认出青格、护住药篓并避开山石。Windows 实机、实体输入、设备听感及玩家验收待验证。画面和构建日志在 `.local/qa/shu-mountain-court/`。

## 2026-11-30 · 回澜剑势

从练剑回报带回澜剑去守药篓。出剑时沿实际剑路亮起青色剑光，命中后木人沿地上的箭头滑到退路终点。山石、占格和场边按规则产生金色阻挡标记。招式与结果显示在战场左上角。听岚截下冲撞时也会亮出截势提示。[X1 本机试玩](http://127.0.0.1:18820/sword-impact/)

- 每个提示读取实际命中事件及合法退路。受阻但零位移时，木人仍可按原规则自行走位。伤害、胜负与一时辰回执沿用原试剑；回报会记下实际击退格数和阻挡原因。
- 默认布阵在第二拍击退两格。砚秋改站远排左端、听岚站药篓左邻，听岚第三拍截势，回澜第四拍击退一格后遇山石。两条路线从同一练剑回报开始。
- 49 组状态测试共 3072 项通过，包含原站位、退一格遇山石、零位移遇山石、占格及场边。X1 开发副本的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，从含改动的工作树验证。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。比对 698 个输入及新旧各 7 个 HTTP 文件的 SHA256。
- 比对 v67 与 v68 同一试剑数据下的 1836 种合法站位与起手组合，所有结算状态逐字节相同。Chrome 从 v67 练剑回报续玩，两格击退写入一时辰回执，v67 读回同一回执。证据存于 `.local/qa/shu-sword-impact/`。
- X1 原生 1152×720 验证两格击退，共 84 项。960×600 验证听岚截势、击退一格和山石标记，共 88 项。两种窗口都实际完成结算、存读档、返廊复命和下山。并行抓帧曾错过击退前的采样窗口，最终版改为串行抓取起手与落点。
- 玩家验收点是能否从同一招的两次交手看懂实际退了几格和为什么停步。Windows 实机、实体输入、声音听感及玩家验收待验证。

## 2026-11-30 · 后山试剑布阵

第一式练成后，玩家可从回报直接带它试剑，也可在后山点「后山试剑」。场地采用斜俯视的 3D 剑坪、2D 山景和六角格，沿用[原试剑阵地与木人数据](../games/shu_sparring/encounter.json)。点青格给砚秋和听岚落位，保护金边格内的药篓。守六拍或击退两具木人即可告成。[X1 本机试玩](http://127.0.0.1:18820/trial-formation/)

- 回报默认带入刚练的剑式，开战前可换起手。先近身或找到直线剑路，再自行出招。听岚对进入冲撞范围的木人可截势一次。学过的紧结、识势、换位与护篓按受损、来路、站位等对应条件自行触发。
- 收场由原 EngineSession 结算一时辰。回执写药篓实际耐久和出过的剑式。今日行程通过同一结算接口在临时进度里预估时辰；练剑回报仍会区分午时赶到验货与申时收簿。
- X1 上 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，从含改动的工作树验证。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。比对 697 个输入及新旧各 7 个 HTTP 文件的 SHA256。
- 49 组状态测试共 3057 项通过。1152×720 原生窗口中从师傅指点练到回澜剑，用默认布阵守到药篓 12/12，存读试剑回报，回廊复命后按申时进入收簿分支，共 88 项。960×600 将两人移到上边一排，药篓失守后重新开局，共 40 项。
- Chrome 从 v66 的首次练剑回报续玩，回澜实际出手一次，药篓 12/12，收场花一时辰。同一浏览器里的 v66 可读回逐字段相同的回执。
- 截图、检查记录和构建校验在 `.local/qa/shu-trial-formation/`。玩家验收点是能否从药篓和木人的位置选出拦路的站位，以及能否在决定开战前看懂验货时辰的变化。Windows 实机、实体触控和设备听感待验证。

现有战斗样板可继续复用。v62「后山演阵」的斜俯视、六角格投影、双人布阵与自动交手已经由本切片继承。「交手演出」的逐事件播放和《承平》战斗招式样板的命中时机、位移和撞障反馈，可用于区分本场的回澜与基础剑式。后续可先在守篓战试用，验收时能从画面辨认命中、击退距离、退路受阻和截下冲撞。[后山演阵](#2026-11-30--后山演阵) · [交手演出](#2026-11-29--交手演出)

## 2026-11-30 · 双路破阵

切磋首胜后，正式木人阵用六角格自动交手。砚秋与听岚可分别选「中路破栅」或「走南路」，再落到青格。完好的木栅会挡路和挡住直线剑路，普通出剑可破栅。对局有八拍，三具木人都停下才算破阵。[X1 本机试玩](http://127.0.0.1:18820/wooden-formation/)

- 原场地、耐久、首胜门槛和阵后问剑都沿用[既有木人阵](../games/shu_formation_trial/formation_encounter.json)。沿用[木人美术来源](../assets/art/back_mountain_battle/token-source.json)，在后山场景摆出实际木栅。南路有现场位置标记。木人照固定站位发动自己的攻击。
- 砚秋选择一式练过的起手，并把它留给木人。斜影朝木人较多的一侧横扫，最多同时命中三具，仍可同时扫到两具时会再用一次。收场记真实破栅者、走南路者及命中结果。
- 原站位和默认分路用基础剑式落败。实练斜影后选同一套布阵，斜影出手两次，命中三具，共削去 20 点耐久并破阵。基础路线可让砚秋靠到栅边，早一拍开路，听岚照走南路。
- 收场仍由原 EngineSession 记一时辰、首胜八点修为及后续谈话资格。
- X1 验证时 HEAD 与已记录的 `main baseline` 都是 `7c992c5`，工作树含改动。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过，核对 690 个输入和新旧各 7 个 HTTP 文件。
- 48 组状态测试共 3037 项通过。1152×720 原生实玩先用默认站位失守，再练斜影用同阵取胜，通过 69 项。960×600 用基础剑式先贴栅并分路，通过 61 项。两条都存读破阵回执并完成原「阵后问剑」。Chrome 续入上一版首胜与斜影的存档，实际破阵后由上一版读回同一回执。
- 日志、截图与构建校验在 `.local/qa/shu-wooden-formation/`。Windows 实机、实体触控、设备听感及玩家验收待验证。下轮试玩验收是能否根据场上阻挡和已学剑式安排两人，破阵后能否读懂师父的开阵或接应建议。

## 2026-11-30 · 剑坪选招

把后山正式切磋和首胜后的复试接入 2D／3D 六角格自动交手。开打前选砚秋的站位和一式已学的起手剑招。够不着时先移步，有机会就出手，起手过后改用基础剑式。四拍收场。[X1 本机试玩](http://127.0.0.1:18820/duel-formation/)

- 复用[原切磋布阵](../games/shu_mountain_duel/duel_encounter.json)、[上侧复试](../games/shu_partner_opening/duel_rematch.json)和[原剑术参数](../games/shu_delivery_followup/swordbook_training.json)。听岚直刺两格，山石挡住移动和剑路。首次默认基础剑式，实练后可选穿云、回澜、松风、挑月和斜影。
- 穿云在两格直线上出手。回澜击退至多两格，实际推开时听岚本拍收势。松风命中后当拍带守势，挑月打断本拍来势，斜影在单人切磋中击中听岚。熟招起手后有空间可再近一格。定桩和活步继续按实际晨课带入。
- 开打前显示当前站位的起手距离。收场记实际使出的起手、位移和守势。原 EngineSession 结算一时辰，首胜记六点剑术并开放破阵。复试及主动收剑沿用原回执与存档。
- Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。X1 验证时 HEAD 与已记录的 `main baseline` 都是 `7c992c5`，工作树含改动。比对 683 个输入和上轮、本轮各 7 个 HTTP 产物。
- 47 组状态测试共 3012 项通过。1152×720 原生完成首战、实练穿云、复试两格命中与存读档，通过 70 项。960×600 完成首战、实练三次回澜、击退一格、熟招前移和存读档，通过 71 项。Chrome 续入上一版首胜与穿云存档，首拍命中 4 点并赢下复试，结算一时辰，上一版读回相同快照。
- 同一候选另以 1152×720 重跑首趟撤回、试阵、合练和次日补运，106 项通过。日志、实机图及产物收据在 `.local/qa/shu-duel-formation/`。Windows 实机、实体触控、设备听感与玩家验收待验证。
- 下一验收点是能否从山石、距离和听岚站位挑出合适的起手，以及先练哪门剑式能否成为自然的日程选择。

## 2026-11-30 · 回桥试阵

首趟失守或撤回后，到听雨廊复命即可打开「试走补运」。练习使用正式补运的 2D／3D 六角格、8 点耐久轻篓和前移的听岚。交运木牌的正式补运依然在首趟后的次日开放，守住六拍或击退拦路人即可交割。[X1 本机试玩](http://127.0.0.1:18820/relay-formation/)

- 演练使用独立对局，切换首趟和补运时保留本次各自的布阵。符合护篓合练条件时，界面按同一站位列出已学招式和借护篓两种结果。两种状态可以实际演练。借招只在本次演练使用，原日程、精力和存档保持原值。
- 补运实例中，砚秋留在原位，听岚落在药篓左上相邻青格。按所学时药篓剩 2/8，借护篓时剩 5/8。实际合练消耗一时辰和 8 点精力，正式补运再用同一阵形，会按已学效果挡下 3 点。
- 正式补运的胜负、药篓耐久和护篓挡伤由原 EngineSession 一次写入，返回交运木牌，再接原复命与江湖志。沿用原存档格式与[石桥素材](../assets/art/shanxia_stone_bridge/source.json)。
- Godot 4.7.2 隔离导入、启动以及 Web、Windows x86-64 导出通过。X1 的 HEAD 与已记录的 `main baseline` 都是 `7c992c5`，以含改动的工作树验证。复核 676 个源文件和上轮、本轮各 7 个 HTTP 产物。
- 46 组状态测试共 2951 项通过。1152×720、960×600 原生窗口各通过 106 项，从首趟撤回走完试阵、合练、次日补运、复命和重载。Chrome 读入上一版复命档演练，保存的进度相同。另从上一版已合练的交运木牌档，实点同一站位并以 5/8 交割，上一版能读回完全相同的回执。
- 一次隔离导入收到 SIGABRT，原 stage 单独重跑成功。日志和截图在 `.local/qa/shu-relay-formation/`。Windows 实机、实体触控、设备听感与用户试玩待验。
- 下一验收点是玩家能否从对比结果看懂花一个时辰合练的价值，并在到日后用实练的功课完成补运。

## 2026-11-30 · 石桥布阵

把正式首趟石桥护药接入六角格自走战斗。验货后仍从交运木牌出发。近岸和桥心沿用原验货结果，石栏阻挡落位和走位。拦桥客直取药篓，侧路客找最近的队员。护住药篓六拍或击退两人即可交割。[X1 本机试玩](http://127.0.0.1:18820/bridge-formation/)

- 斜俯视场地以实时 3D 石板、石栏和江砚秋为近景。复用[原石桥水墨画](../assets/art/shanxia_stone_bridge/source.json)和[原人像、药篓图](../assets/art/shanxia_stone_bridge/token-source.json)，放在对应六角格中。
- 师父调息在首拍减少砚秋每次所受伤害 3 点。学过穿云剑时，隔两格的直线可自动出招，居中的石栏和人物会挡住剑路。学过护篓且队员与药篓相邻时，可自动挡下首次符合条件的药篓受击中的 3 点。站位、遮挡和援护都以实际交手为准。
- 交割、失守和主动撤回沿用原 EngineSession 回执，收场一次花一时辰，放回街口原位置。复命、江湖志、补运资格引用同一结果。候选范围是首趟护药，补运、后山演阵和其他遭遇各用原入口。
- X1 的 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动的工作树验收。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过，核对 671 个输入及新旧预览各 7 个 HTTP 文件的 SHA256。
- 45 组状态测试共 2906 项通过，其中本切片 105 项覆盖三种收场、重复提交、两种验货落点及实练招式。独立原生窗口 1152×720 走复核保全线，通过 72 项。960×600 把两人移离药篓后失守，通过 75 项。两线都回到原交运木牌并复命、存读档。
- Chrome 从原版交运木牌存档继续，药篓以 12/12 交割，调息实挡 3 点，结算一时辰。原版重新读回完全相同的回执和位置。证据在 `.local/qa/shu-bridge-formation/`。Windows 实机、实体触控、设备听感及用户试玩待验证。
- 玩家下一验收点是在药铺选一种验货法，再根据落点布阵。看能否判断拦桥路线和如何把练过的招式用出来。

## 2026-11-30 · 后山演阵

按用户发来的三张战斗画面，固定斜俯视角看石坪、山门和实时 3D 棋子，地面标真实六边格，保留《蜀》的 2D 山景与人物立绘。开篇封面和后山就绪页都能打开演阵。玩家给砚秋和护阵木人换位，开打后双方按距离自动移动或出招。[X1 本机试玩](http://127.0.0.1:18820/hybrid-formation/)

- 演阵是当前视觉和机制候选。青色两列允许落位，点已占格会交换，开始后锁定布阵。交手时气血和伤害跟随实际结算，结尾显示先接敌的队员与退阵顺序。可保留阵形重试或离场。演练进度仅存在于本场，返回后交由原 EngineSession 继续正篇。
- 复用[后山画景](../assets/art/back_mountain_training/source.json)、[江砚秋模型与动作来源](../assets/art/sword_jiang/source.json)和原 2D 立绘。山门、石坪、木人和贴地格线为本次实时建模。江砚秋使用既有动作研究模型，正式战斗形象待玩家看过后决定。
- X1 本地 HEAD 和已记录的 `main baseline` 均为 `7c992c5`，以含改动的工作树验证。Godot 4.7.2 隔离启动及 Web、Windows x86-64 导出通过。比对 664 个输入及新旧两个预览各 7 个 HTTP 文件的 SHA256。Windows 实机、实体触控、声音及玩家验收待验证。
- 44 组既有状态测试共 2801 项通过。枚举 56 种阵形，23 种取胜、33 种落败，复打结果相同。X1 原生 1152×720 与 960×600 各通过 54 项，实际点击互换后由败转胜，也在正篇演阵中途离场并核对完整状态。
- Chrome 1152×720 从开篇实点进入，原阵第 9 拍落败，点击青格交换两人后在第 10 拍取胜，离场回到开篇。浏览器与 WebGL 未见错误。截图、测试及导出回执在 `.local/qa/shu-hybrid-formation/`。
- 第一验收点是能否从画面看清两队、可部署位置和出手，能否仅改站位打出不同结果。正式遭遇中的招式、养成和时辰结算作为后续逐场验收点。

## 2026-11-30 · 剑坪复试

首次在后山切磋取胜后，右侧恢复切磋选择，听岚换到剑坪上侧。带新练的剑式回来试距离、击退与收势。定桩和活步也可用于剑坪切磋首轮。[X1 本机试玩](http://127.0.0.1:18820/duel-rematch/)

- 首胜仍记一次六点剑术，并按原规则开放后山破阵。复试至多四回合，无论得胜、撤回或到时，都沿用一时辰的收剑回执。真实复试胜利与用过的熟招写入该回执；原存档能读回。
- 新站位单列在 [复试布阵](../games/shu_partner_opening/duel_rematch.json)。初次切磋沿用 [原场地](../games/shu_mountain_duel/duel_encounter.json) 和原人物。候选 v0.4.46 使用「验货簿」的内容包、存档与轻量图集参数。
- X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动工作树验证。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 655 个输入、7 个新文件和 357 个已有试玩文件的 SHA256。
- 44 组状态测试共 2801 项通过。1152×720 原生从首胜练三次回澜，在复试击退后多移一格，第三轮得胜，通过 81 项。960×600 首胜后练穿云，从两格外命中再收剑，通过 63 项。两条路线都核对一时辰、首胜奖励、续档与重开。
- Chrome 续入 v59 的首胜、活步和穿云剑存档，在新站位实点移步和穿云，听岚气血由 10 到 6。收剑后原版能读回相同回执。Windows 实机、实体触控和设备声音待验证。证据在 `.local/qa/shu-duel-rematch/`。
- 玩家下一验收点是练一式后回剑坪，利用其射程或移步改变开场，再决定是否愿意多花时辰练成熟招。

## 2026-11-30 · 验货簿

在苏阿禾处选「先到街上看看」后，把原验货簿接入江湖志。「待续」可选先走向街口木牌或罗松年的摊子。实际走到并查看后才抄入原见闻，两个线索都到手才显示推断。可从同页回药铺，或按实际剩余时辰去书铺校记。[X1 本机试玩](http://127.0.0.1:18820/noon-journal/)

- 原走路、线索、理解和时辰由同一 Session 结算。逐匾复核仍用一时辰并把匾留在柜边待取，按记号分装当场交还一匾。江湖志引用实际回执；调查中错过收簿，已经看过的线索随收簿状态留在「已记」，空匾仍按原规则出现。
- 走到交运木牌后，验货记录补上读过的药篓摆放说明。分装为近岸石栏后，复核为桥心宽处。v0.4.45 沿用「初次下山」的内容包、原对白、存档与轻量图集参数。
- X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动工作树验证。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 649 个输入、7 个新文件和 350 个已有试玩文件的 SHA256。
- 43 组状态测试共 2756 项通过。1152×720 原生先去罗松年再去木牌，校订到午时后分装，实际药篓在近岸，通过 72 项。960×600 先去木牌，午时逐匾复核。重开后故意抄录到申时，已记保留原线索，走到苏阿禾处可打开原空匾选项，共通过 113 项。
- Chrome 续入 v58 尚未见两条线索的旧档，从江湖志走到罗松年处，只落下这一条见闻，时辰和人物状态维持原值。v58 读回完全相同的位置和见闻。Windows 实机、实体触控和设备声音待验证。证据在 `.local/qa/shu-noon-journal/`。
- 玩家下一验收点是先去任一处看线索，比较还要不要花时辰校记，再核对药铺和石桥是否确实记住了选法。

## 2026-11-30 · 初次下山开篇

入口以现有听雨廊原画呈现「初次下山」。已有存档时优先给出继续，新局开始时仍由玩家决定先练剑还是赶早下山。「其他篇章」沿用原目录与溪亭篇独立存档。[X1 本机试玩](http://127.0.0.1:18820/first-chapter/)

- 首程落笔时显示实际路线、初到集镇时刻与药铺状态。归廊记行后，江湖志「待续」显示实际晨课开放日。在开放日、听雨廊且可行动时，从此处打开原 `open_morning_lesson` 对话。原选项结算时辰与精力，学过后收起待续条目。
- 候选 v0.4.44 沿用「桥后试课」的规则、对白、图片、轻量图集参数和两篇存档。本次只整理入口、归廊标题和晨课入口。原《初次下山》18856 的用户验收是独立工作树中的早期短章。
- X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动工作树验证。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 646 个输入、7 个新文件和 343 个既有试玩文件的 SHA256。
- 43 组状态测试共 2756 项通过。1152×720 原生从新局走到午时验货、石桥交割、归廊和定桩，通过 153 项。960×600 走到申时收柜、街西还匾、归廊和活步，通过 144 项。两条路线覆盖溪亭入口、落笔存读、取消歇息、到日从江湖志请教、各自的实战起手和重开。
- Chrome 从新标题用 Enter 读取 v57 实际还匾后存档，通过江湖志学定桩，再回 v57 读回同一份首程和晨课回执。Windows 实机、实体触控和设备声音待验证。证据在 `.local/qa/shu-first-chapter/`。
- 玩家下一验收点是选一条首日路线，读懂落笔页为何是这个结果，并能从江湖志找到下一门晨课。

## 2026-11-30 · 桥后试课

石桥撤回并复命后，如果补运还未出发、护篓尚未学过且本次能安排合练，「试走补运」多一个「预试护篓」页。两页用同一张轻篓布阵，可以分别行动和复位，方便比较跟着已学功课走一次与借招走一次的效果。[X1 本机试玩](http://127.0.0.1:18820/bridge-lesson/)

- 从原报告时点的检查档复制出一份临时行程，模拟上后山、学 `drill_basket_cover`、回听雨廊。沿用退回后的实际资格、同门选项、费用和既有战斗定义。学费预告取该模拟回执。
- 屏上标明借招及实际学费。免费演练只保留本次打开期间的对照，时辰、精力、正式补运次数、书写回执与武学进度由实际流程结算。真实合练完成后，直接使用原「补运布阵」。
- v0.4.43 沿用「听雨调息」的内容包、对白、存档和轻量图集参数。X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动工作树验证。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 643 个输入、7 个新试玩文件和 336 个原试玩文件的 SHA256。
- 43 组状态测试共 2756 项通过。1152×720 和 960×600 原生各通过 117 项。以同样站位留在药篓旁，按所学演练的耐久为 8→2，借护篓为 8→5。两种分辨率都从零走到同门实际合练与正式补运，并复现首轮结果。演练后可存读原复命记录，重开可重新选择。
- Chrome 读入 v54 的实际撤回复命档，完成两种演练，核对 8→2 和 8→5。回廊后保存，v56 能读回完全相同的复命状态。Windows 实机、实体触控和设备声音待验证。证据在 `.local/qa/shu-bridge-lesson/`。
- 玩家下一验收点是挑同一个站位，在准备页看两次掉耐久的差异，再决定现在去学，还是保留时辰试截势。

## 2026-11-30 · 听雨调息

把叶知闲原有的调息功课带到石桥。第一次听教时，原选择继续花一个时辰、8 点精力。新增的战术效果在选项和交运木牌前说明。砚秋在首轮入场时带守势，实际受击按原规则最多减三，第二轮照常行动。[X1 本机试玩](http://127.0.0.1:18820/bridge-breathing/)

- 使用 `claim_mentor_lesson` 原回执里的 `mentor_lesson_accepted`。首趟、补运和对应的免费演练都从同一交手准备方法读取这项所学。砚秋的练剑加成照原活动结算，药篓、听岚、验货时段与补运日期使用原规则。
- 原有叶知闲对白和百炼配音沿用 [慢半步原稿](../trunk/mentor-slow-half-step.json) 及已接入内容。新文字只用于选项预告、交运提示和棋盘标记。候选入口 v0.4.42 沿用「同门先手」内容包和「补运试阵」存档，采用显式轻量构建参数。
- X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动工作树验证。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 639 个输入、7 个新试玩文件和 329 个原试玩文件的 SHA256。
- 42 组状态测试共 2736 项通过。1152×720 原生选择调息，砚秋站到同一格时预报掉 1 点，结算 16→15。960×600 选择早点下山，预报掉 4 点，结算 16→12。两种走法各通过 73 项，覆盖师徒原对白、返山复命、补运演练、存读和重开。
- Chrome 续入 v55 的交运木牌存档，实点上桥、走位和结束回合，气血从 16 降到 15。撤回按原规则结算一个时辰，v55 能读回完整相同的撤回存档。Windows 实机、实体触控和设备声音待验证。证据在 `.local/qa/shu-bridge-breathing/`。
- 玩家下一验收点是比较两条首日路线。先看一个时辰是否值得，再去石桥用兵刃、走位和受击预判完成实际选择。

## 2026-11-30 · 补运试阵轻量版

在同一「补运试阵」入口试用轻量构建。由剑法清单选出五式共 40 页动作图集，在独立构建目录为它们采用 Godot 的 WebP 有损导入，质量设为 0.92。两版使用同一套动作源 PNG、帧表和存档。[X1 本机试玩](http://127.0.0.1:18820/compact-motion/) · [Godot 图像导入说明](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/importing_images.html)

- Web 的 `index.pck` 从 83.1 MiB 降至 47.4 MiB，减少 42.9%。PCK 和 WASM 合计从 120.8 MiB 降至 85.1 MiB，减少 29.5%。Windows x86-64 的 EXE 与 PCK 合计从 187.3 MiB 降至 151.7 MiB。
- 对两版各解码全部 40 页。所有像素的透明度逐点相同，按透明度加权的每页 RGB 平均绝对误差最大为 2.26/255。实际窗口中核对五式出剑截图和结算。
- X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动的工作树验证。Godot 4.7.2 独立导入、启动、Web 与 Windows x86-64 导出通过。核对 634 个输入和 329 个本机 HTTP 文件的 SHA256。与原版的 634 个输入相比，只有构建脚本的 SHA256 有差异。
- 41 组状态测试共 2673 项通过。1152×720 和 960×600 的原生动作回归各通过 277 项，五式都经实际操作到达出剑帧并结算。两个尺寸的补运试阵回归通过 99 项和 88 项。
- Chrome 在原版存下后山进度，轻量版继续后练完松风剑并结算一次。原版读回完整相同的回执。另从 v54 续入撤回复命档，在轻量版演练两种布阵后，v54 读回相同存档。Windows 实机、实体触控、设备声音与实际外网下载耗时未验证。证据在 `.local/qa/shu-compact-motion/`。
- 玩家下一验收点是从原版继续，在后山练一式并留意剑锋、衣袖和收势，再回听雨廊试走补运。

## 2026-11-30 · 补运试阵

首趟石桥撤回复命后，听雨廊可以提前试走正式补运的起始布阵。可切回首趟对照。补运轻篓为 8 点耐久，听岚从更靠前的一格出发。两张棋盘都带入当前真实所学。[X1 本机试玩](http://127.0.0.1:18820/relay-rehearsal/)

- 演练限一回合，可复位。切换布阵会显示各自上一次实际演练的药篓和同门损伤。关闭返回原来的复命或继续行动面板。
- 演练不消耗时辰、精力或正式出发次数。正式补运仍从原日期起，在集镇交运木牌出发。此切片沿用原有角色、对白、布阵及内容包，与 v54 共用存档。
- X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动工作树验证。Godot 4.7.2 隔离导入、启动和 Web、Windows x86-64 导出通过。核对 634 个输入、新试玩 7 个文件和既有 315 个文件的 SHA256。
- 41 组状态测试共 2673 项通过。1152×720 原生对照 12 点与 8 点布阵，补运等待 8→2，截势 8→8。隔日正式补运复现截势，首轮保住 8 点并完成交割，通过 99 项。960×600 原生再学护篓，回廊试阵实为 8→5，通过 88 项。原「桥口演练」另通过 188 项原生回归。
- Chrome 续入 v54 的撤回复命档，在两种布阵间切换并查看上次结果，退回廊下后整个存档保持一致，v54 可原样读回。Windows 实机、实体触控及设备声音未验证。证据在 `.local/qa/shu-relay-rehearsal/`。
- 玩家下一验收点是先看出听岚在两张棋盘的起点差异，选一个守轻篓的办法，再到正式补运复现。

## 2026-11-30 · 晨课随行

「今日行程」可把晨课定桩、活步和听岚的互补起手排入原四步随行笺。晨课开放日、同门旧合练与场景门槛都从原行动读取。试排显示各步到时、剩余精力和开场武学效果。[X1 本机试玩](http://127.0.0.1:18820/lesson-schedule/)

- 可以把晨课、上山、练护篓、与听岚合练排成同一天。临时改练另一门晨课时，实际回执算完成这一步，余下合练按最终学到的起手重算。选「改日再练」时仍保留这一步。
- 随行笺逐步打开原对话，玩家在现场选定或推迟。键盘焦点先落在试排的选项，也可移到另一门课。归廊记行后，行程收起首日验货提示。实际所学照常存读，随行笺跟当前游玩会话。v0.4.40 与 v53 共用内容包和存档。
- X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动工作树验证。Godot 4.7.2 隔离导入、启动和 Web、Windows x86-64 导出通过。核对 631 个输入、新试玩 7 个文件和既有 308 个文件的 SHA256。
- 41 组状态测试共 2658 项通过。1152×720 原生推迟晨课后仍按原计划练定桩，听岚最后练活步，通过 108 项。960×600 原生临场换课，按新路线让听岚练定桩，通过 103 项。两条线路都花三个时辰、24 点精力，另核对试剑依然可排、存读和实际棋盘状态。
- Chrome 从 v53 已归廊的真实存档续入，先试排定桩，再用 Tab 切到活步并结算。v53 可原样读回这次晨课。Windows 实机、实体触控和设备声音未验证。证据在 `.local/qa/shu-lesson-schedule/`。
- 玩家下一验收点是试排时能否对照两种开场，并在临场换课后顺手完成同门合练。

## 2026-11-30 · 棋上行止

后山与石桥的原棋板显示当前定桩、活步、守势、熟招可再移一步及药篓护势。棋子旁的行止签跟实际人物，侧栏显示可移步数、是否已经移步、是否还能出招。预计受伤签随预判落点移动，方便在出手前辨别站位和护持。[X1 本机试玩](http://127.0.0.1:18820/combat-status/)

- 活步走完即撤签，定桩和普通守势结算后消退，护篓按原规则消耗。人物的预判仍从原战斗规则试算，未确认的守势与移动只影响预判，当前状态签仍依已落子状态。
- 预判和回合复盘中分别显示实际受击量与守势挡下的点数。守势使用原有减伤规则，药篓仍使用既有护篓结算。合上复盘或重看后回到当前回合。
- v0.4.39 沿用「同门先手」的内容包和存档。玩家可从前一版已完成合练的进度直接进实战。此次改动为状态、预判和实际受击的表现。
- X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动工作树验证。Godot 4.7.2 隔离导入、启动和 Web、Windows x86-64 导出通过。核对 627 个输入、新试玩 7 个文件和既有 301 个文件的 SHA256。
- 40 组状态测试共 2638 项通过。1152×720 原生用活步走完四格、让定桩听岚站到来势前。预报和实结算均为守势挡三、受伤三，听岚 14→11，药篓保持 12/12。重看复盘后当前回合原样保留，共 118 项通过。960×600 原生核对人物守势、药篓护势、红签和结算，实际药篓 12→9，共 62 项通过。
- Chrome 从 v52 已合练的实际存档续入，完成卡位和首轮结算，药篓保持 12/12，v52 可读回同一结果。Windows 实机、实体触控和设备声音未验证。证据在 `.local/qa/shu-combat-status/`。
- 玩家下一验收点是能否在看见来势时先认出谁有守势、谁还走得动，以及能否从复盘对上预判。

## 2026-11-30 · 同门先手

晨课和一次同门练习会让沈听岚在后山提出合练起手。她的开场话、两人的站法和可用走位都随玩家实际所学变化。《侠客风云传》的发行说明把人物互动与有条件开启的剧情列为特色，这次检验一段同门关系能否通过以前的共同练习和下一场的实际站位表现出来。[X1 本机试玩](http://127.0.0.1:18820/partner-opening/) · [Steam 发行页](https://store.steampowered.com/app/377530/Tale_of_Wuxia/?l=schinese)

- 练过换位或护篓其一，并学过晨课，点后山的听岚可合一遍起手。合练用一时辰和八点精力，只结算一次。可以免费推迟，保留再次开口的机会。
- 砚秋选定桩，听岚习得活步。砚秋选活步，听岚习得定桩。砚秋保留原晨课效果。两种效果到首轮结束为止，只在两人同场的后山试剑或破阵使用。既有场上减伤与移动规则继续结算。
- 原创支线原稿位于 `独立支线归档位置` 的 `shanxia-partner-opening/episode.json`，运行内容包记录原稿哈希与来源。v0.4.38 可从「首程回望」和更早已支持的存档续入，新篇另存。
- X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动工作树验证。Godot 4.7.2 隔离导入、启动和 Web、Windows x86-64 导出通过。核对 624 个输入、新试玩 7 个文件和既有 294 个文件的 SHA256，并比对原稿、对白与实际回报。
- 40 组状态测试共 2636 项通过，覆盖旧档续入、相同操作重试、首轮效果结束、双人破阵和独自切磋。1152×720 原生选定桩后实际让听岚走出四格，通过 99 项。960×600 选活步后让听岚卡位，预报受击三点，实际气血从 14 到 11，通过 100 项。两种窗口均覆盖推迟合练、结算、恢复和新开局。
- Chrome 从 v51 实际完成晨课和护篓的存档续入，在后山点听岚合练，刷新后恢复新进度，v51 可原样再次读取旧档。Windows 实机、实体触控和设备声音未验证。证据在 `.local/qa/shu-partner-opening/`。
- 待试玩的是两人的起手能否改变第一回合的站位，以及这点变化是否值得为同门留出一个时辰。

## 2026-11-30 · 首程回望

补回「剑坪换手」与「匾脚旧印」内容包漏掉的药铺调查界面。以当前版本新开局时，后山「试排首日行程」和实际到镇回报再次显示药铺时段。[X1 本机试玩](http://127.0.0.1:18820/first-journey-review/)

- 对照直接下山、练完下山和练完试剑再下山。试排按钮显示累计时辰、到达精力与药铺时段，实际选择才按原养成及战斗规则结算。
- 归廊记行前，叶知闲处的回顾显示实际下山前试剑回执、初到镇里的地点与时辰。记行后能从江湖志重读；回顾以第一次真正进镇为准，后续重访和额外练习不会替换初程。
- 记行回报显示晨课实际开放日期。原有「定桩」「活步」二择一、收日和结算门槛保持。v0.4.37 与「随身江湖志」共用内容包和存档，已有存档也可从旧回执重建初到集镇。此轮为旧事件的回执界面，沿用已登记对白。
- X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动工作树验证。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 616 个输入、7 个新试玩文件及 287 个既有文件的 SHA256。
- 39 组状态测试共 2586 项通过。1152×720 从听师父指点到午时验货、石桥交割、归廊记行、隔日定桩，通过 118 项。960×600 实走申时收柜、送还竹匾和隔日活步，通过 109 项。两种走法都在下一场后山试剑确认起手已生效。随身江湖志另过 99 项原生回归。
- Chrome 用 v50 的实际送匾存档重建申时到镇记录，歇到已提示的晨课当天；新进度仍可用 v50 原样读回。Windows 实机、实体触控及设备声音未验证。证据在 `.local/qa/shu-first-journey-review/`。
- 待试玩的验收点是能否在练剑前知道多试一场会影响什么，返山时能否把药铺的回应、实际到达时辰和次日功课对起来。

## 2026-11-30 · 随身江湖志

在山上和集镇从顶部打开江湖志，左页继续手上的差事，右页回看已经写下的经过。读档后可直接找到待还的木签、已经读过的旧印证据和当前的下一处去向。右页显示真实归廊记行及实际选择的木签、旧匾去处。[X1 本机试玩](http://127.0.0.1:18820/journey-journal/)

- 寻路仍经过集镇原有石路，走到人物或物件旁才触发互动。打开江湖志可暂停正在走的路。翻阅和合上都不推进时辰、精力或剧情。对话与战斗中需先处理眼前的事。
- 北巷在卯时显示今日辰时再来，午时过后显示明日辰时再来，闭柜时仍可走去行栈。辰时至午时可以亲还或托收。是否结算与原有时间、精力、行动条件一致。
- 切片 `v0.4.36` 使用 `v49` 同一内容包、人物、动作和存档。只读现有 Session 的进度与回执，共用原有街巷指路。没有新增剧情原稿。脚本入口为 `cultivation_engine_v50_journey_journal.tscn` 和 `journey_journal_mode_view.gd`。
- X1 本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`，以含改动工作树验证。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 613 个输入、7 个新试玩文件及 280 个既有文件的 SHA256。
- 39 组状态测试共 2586 项通过。1152×720 原生完成存读档、回廊过夜、辰时亲还，经实际结算增加三点理解，通过 111 项。960×600 原生在卯时免费托行栈代收，通过 99 项。两种路线都在真实走路中打开江湖志，合上后继续原路，并验证旧匾进度与新开局。
- Chrome 续入 v49 有两条未办差事的真实存档，走到街口读借匾记，刷新后保留新线索与尚未交回的木签，v49 也能读回同一状态。Windows 实机、实体触控及声音未验证。证据在 `.local/qa/shu-journey-journal/`。
- 待试玩的验收点是隔一天打开存档，能否在同一处认出两件未办的事，并知道这一时辰还能走去找谁。

## 2026-11-30 · 剑坪来势

后山试剑、同门切磋和木人阵回到后山原有三层画景。砚秋、听岚和药篓沿用游戏已有素材，木人和松木栅采用本轮 ImageGen 原创图集。[X1 本机试玩](http://127.0.0.1:18820/mountain-battle/) · [图集](../assets/art/back_mountain_battle/wooden-tokens.png) · [生成提示](../art/prompts/back-mountain-combat-tokens.txt)

- 每格红签直接显示按当前来势预计实际受的伤害。鼠标悬停或点按预览会随走位、招式更新。预计受伤的位置随假设走位移动，人物棋子在确认前仍留在原处。点一路来势可单独查看它的移动路线和攻击格。
- 回合复盘读取真实效果，查看药篓和同门的前后数值，重看原棋子走位与命中。木人阵里可在复盘中看到松木栅实际受击并从棋盘撤去。
- X1 工作树含未提交改动，本地 HEAD 与已记录 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对 610 个输入、7 个新试玩文件及 273 个既有文件的 SHA256，并核对图集的透明区、裁切范围和原稿哈希。
- 39 组状态测试共 2586 项通过。1152×720 原生预览取消或卡位，药篓预计的六点伤害转给砚秋，首轮实际药篓 12/12、砚秋 10/16。复盘后继续获胜，共通过 53 项。960×600 原生从切磋进入木人阵，预判拆栅、实际清空格并重放，通过 49 项。石桥原图集与复盘另过 56 项原生检查。
- Chrome 从 v48 的真实练剑存档进入后山试剑，卡位守住药篓 12/12，v48 可以读回同一结果。Windows 实机、实体触控与声音未验证。证据在 `.local/qa/shu-mountain-battle/`。
- 沿用「匾脚旧印」存档，后山与石桥使用各自棋子和画景。玩家下一验收点是能否从红签找到下一击会落在哪，试一步阻断它，再在实际复盘里认出对应的走位。

## 2026-11-30 · 匾脚旧印

送还竹匾并归廊记行后，第二趟进镇可同时访问茶棚的木签和罗松年的旧匾。旧匾查的是借匾记与修补短横的区别。阅读街口木牌和问苏阿禾都免费，江湖志只记录实际取得的证据。[X1 本机试玩](http://127.0.0.1:18820/tray-mark/)

- 两份证据齐全，并有扣绳所学或至少两点理解，可花一时辰、八点精力把旧匾归还药铺，得两点理解。免费留在街西等人来认也是完整结局。也可以先去看别处，待查清再回罗松年摊前。
- 归药铺后可到柜前看苏阿禾的新记法。留摊后去罗松年处看留匾纸条。地点、显示与回执按玩家实际选择分开。可从「剑坪换手」续入，新篇另存。
- 原创支线在 `独立支线归档位置` 的 `shanxia-tray-mark/episode.json`。本仓库保存带 SHA256 的运行快照。
- 以 X1 含改动工作树验证，本地 HEAD 与已记录的 `main baseline` 均为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对了 604 个输入、7 个新试玩文件及 266 个既有文件的 SHA256，并核对支线原稿与运行对白。
- 39 组状态测试共 2586 项通过。实查街口木牌前必须走到互动点。可中途存读、免费结案、一次付费结案；学扣绳和从书铺学到两点理解都能支持付费办法。书铺路线的理解增长可接到已有「识势」。
- 1152×720 原生从首日送匾起步，实际厘清旧印并重访药铺，通过 92 项。960×600 原生完成免费留摊并重访罗松年，通过 91 项。集镇札记顶部可在选择时对照两条已读证据。
- Chrome 从「剑坪换手」的真实送匾记录续入，走到木牌读了第一条线索后刷新，保存了实际站位与未完成进度，旧篇存档原样保留。Windows 实机、实体触控和声音未验证。证据在 `.local/qa/shu-tray-mark/`。
- 下一试玩验收是能否从木牌和口述理解原来为什么抄错，以及愿不愿花一个时辰，替街坊把借印与修补印分开记。

## 2026-11-30 · 剑坪换手

完成石桥复命后回后山，沈听岚会提到实际挡下的一击、用过的换位或撤回的经历。旧回执缺细节时按真实交割结果回应。练过相关功课后可以商量换手，也可以改日再练。[X1 本机试玩](http://127.0.0.1:18820/companion-handoff/)

- 一次合练花一时辰、八点精力，从换位和护篓中选一项。砚秋领换位时，交换位置后由砚秋进入守势。砚秋接护篓时可在药篓旁从首击中挡下最多三点伤害，听岚可把这次出招留给别的动作。正式交手每轮全队可用一次换位或护篓。
- 后山试剑可以验证两种分工。石桥补运沿用约定。有同门的木人阵只带入换位。出招预判、招式名册和正式回报从实际阵容或回执读取结果。
- 可从「初程」续入，新篇另存。新支线原稿在 `独立支线归档位置` 的 `shanxia-companion-handoff/episode.json`。本仓库保存运行快照与来源哈希。
- 以 X1 含改动工作树验证，本地 HEAD 与已记录的 `main baseline` 同为 `7c992c5`。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对了 595 个输入、7 个新试玩文件、259 个既有文件及支线原稿的 SHA256 和运行对白。
- 38 组状态测试共 2528 项通过。1152×720 原生从实际护篓、交割到砚秋接护，药篓首轮耐久实为 12→9，通过 100 项。960×600 原生从主动撤回到砚秋实际发起换位并入守势，通过 91 项。状态测试还在正式补运中交替使用换位与护篓，核对了战斗回执和重载。
- Chrome 从「初程」的实际交割检查档续入，合练接护篓并刷新读回，新旧存档分别保留。Windows 实机、实体触控与声音未验证。证据在 `.local/qa/shu-companion-handoff/`。
- 玩家下一验收点是听岚的回话是否听得出真实经历，以及换手后的分工是否值得专程合练。

## 2026-11-30 · 初程

第一天到后山，可在画景下方「试排首日行程」。先看直接进镇的抵达时辰，再选一式剑法，对照练完下山和练完试剑再下山。点选路线只填入原「今日行程」，开始才执行第一步。与「剑路」共用存档。[X1 本机试玩](http://127.0.0.1:18820/first-outing/)

《侠客风云传》的发行说明将角色养成和玩家选择列为特色。这次据此检验《蜀》的首日安排是否能让玩家及早读出一次行动改变的后果。[Steam 发行页](https://store.steampowered.com/app/377530/Tale_of_Wuxia/?l=schinese)

- 「今日行程」可排后山试剑。实际交手按原规则结算，进场不消耗时间，取胜或收剑离场均在收场时花一时辰。附带行程等真实回执才继续，战斗前后按当前时辰重算。
- 卯时在后山试排，直接下山辰时到，练一式后巳时到，练剑再试剑午时到。若先用一个时辰随师父调息，练剑后仍赶得上验货，再加试剑就会在申时到镇。药铺剧情沿用实际时段。
- 以 X1 本地 HEAD 与已记录的 `main baseline` `7c992c5` 的含改动工作树验证。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。核对 587 个输入、7 个新试玩文件及 252 个既有文件的 SHA256。
- 37 组状态测试共 2484 项通过。1152×720 原生从师父对话开始，学回澜剑、赢下试剑并在午时实际验货，通过 75 项。960×600 原生选择调息、学剑、主动收剑并在申时替苏阿禾接竹匾，通过 70 项。两种窗口均查看了首程对照与到镇回报。
- Chrome 读入 v45 的真实后山存档，执行「练完下山」，实际完成回澜剑并在巳时到镇，v45 可原样读回新存档。Windows 实机、实体触控与声音未验证。证据在 `.local/qa/shu-first-outing/`。
- 玩家下一验收点是第一次到后山时能否自己找到比较，选完剑式后能否理解取舍，以及试剑结束后能否顺手继续走首程。

## 2026-11-30 · 剑路

剑谱在原修习入口显示单式与五式进度，练到门槛的当次回报会说明能如何出招。沿用原五剑行动、时辰、精力和历史次数。「识势」的存档可直接续用。[X1 本机试玩](http://127.0.0.1:18820/sword-training/)

- 同一式实际练过三次后，先移步再用此式命中，可额外移动到一个相邻空格。走出这一步才花掉全场机会，本轮结束前有效。已有剑式的伤害和效果照常结算。
- 五式各实际练过一次后，先命中一式，再换另一式命中，若砚秋尚无守势，本轮每次受击少三点。已有守势时保留这次机会。两种效果可在同一存档获得，出招预判与回报会显示实际生效的效果。
- 以 X1 本地 HEAD 和已记录的 `main baseline` `7c992c5` 的含改动工作树验证。Godot 4.7.2 隔离导入、启动、Web 与 Windows x86-64 导出通过。583 个输入、7 个新试玩文件和 245 个既有文件的 SHA256 核对通过。
- 36 组状态测试共 2457 项通过。1152×720 原生完成三次回澜剑、后山试剑、熟招多走一格和存读档，通过 77 项。960×600 原生从五式分练到松风换穿云触发守势，通过 83 项。紧凑侧栏修正后，两种额外效果的点按预判、确认和结束回合均能读到并点击。对照状态测试确认同一来势下贯通实际少掉气血。
- Chrome 加载 v44 的真实两练存档，完成第三练，后山试剑实际追加一步并保住药篓 12/12，再由 v44 读回同一新存档。Windows 实机、实体触控和声音未验证。
- 玩家下一验收点是第三次回澜剑能否改变护篓站位，以及愿不愿花另一个修行日去练齐五式。门槛和战术价值待试玩反馈。

## 2026-11-30 · 识势

理解达到三点后，砚秋在后山试剑、石桥护药和补运中能用识势。北巷亲还木签可一次取得三点，师父调息与书铺校记也可累计。人物状态、跨越门槛的回报与上阵名册会显示这项成长。[X1 本机试玩](http://127.0.0.1:18820/read-intent/)

- 选三格内、视线畅通、预告中确实将要移步的对手。识势占一次出招，每场一次，对手是在原地照常出招。点按预判会显示实际攻击格和预计受击。它本身不造成伤害，次轮重新生成来势。
- 原收场回报、石桥复盘和演出会说明实际出过识势。桥口免费演练可带入已习招式。v43 和 v44 共用存档，理解直接来自已有成长回执。
- X1 本地与远端 `main` 均为 `7c992c5`，以含未提交改动的工作树验证。Godot 4.7.2 隔离导入、启动和 Web、Windows x86-64 导出通过。核对了 578 个输入、7 个新试玩文件与 238 个既有文件的 SHA256。
- 35 组状态测试共 2441 项通过。1152×720 原生从北巷亲还走到后山试剑，通过 116 项。960×600 原生用师父调息和书铺校记开启识势，再去石桥，通过 62 项。两场原本首轮预估药篓 12→6，识势后实际保住 12/12。状态测试还把听岚移进木人停步后保留的攻击格，实际受伤六点。Windows 实机、实体触控和设备听感待验。证据在 `.local/qa/shu-read-intent/`。
- Chrome 读入由 v43 实际完成北巷亲还得到的检查档，实走后山识势，守到 6/12 并保存。v43 能读回相同的正式试剑回执。页面和控制台无错误。
- 试玩观察点是能否认清停步后仍会受击的格子，以及何时愿意用掉本场唯一一次识势。阈值、距离和使用次数待试玩拍板。

## 2026-11-30 · 河畔遗签

归廊记行后再进镇，茶摊掌柜会问起周小满掉下的取货木签。沿原有街道到茶棚取签，再走去北巷亲还或托行栈代收。[X1 本机试玩](http://127.0.0.1:18820/river-tag/)

- 北巷每日辰时至午时点货。陪小满清点耗一时辰、八点精力，得三点理解。何守川全天可代收，拿签、走路与代收均免费。木签可以带回山，也能改日下山接着办。
- 交接只结算一次。江湖志显示木签的去处，茶棚听到的是对应的回话。北巷与行栈名牌可分别点选。v43 可续入 v42 的实际进度，新章独立保存。
- 原创支线稿在独立仓库 [shanxia-river-lost-tag/episode.json](/home/x1-lite/games/sub/shanxia-river-lost-tag/episode.json)，运行包记载原稿 SHA256。新对白采用文字。
- X1 本地和远端 `main` 均为 `7c992c5`，以含未提交改动的工作树验证。Godot 4.7.2 隔离导入、启动及 Web、Windows x86-64 导出通过。核对了 573 个输入、7 个新试玩文件和 231 个既有文件的 SHA256，以及支线原稿与实际运行文字。
- 34 组状态测试共 2408 项通过。1152×720 原生通过 81 项，先交割石桥，再于辰时拿签、陪小满清点、读档并回茶棚。960×600 原生通过 78 项，先还空匾，重访时于申时托行栈代收，再读档回茶棚。另用状态测试走过持签返山、重入镇时北巷已收簿、改托行栈的流程。Windows 实机、实体触控和设备听感待验。证据在 `.local/qa/shu-river-tag/`。
- Chrome 续入用 v42 实际完成交割、记行与跨日产生的检查档。实走茶棚至北巷亲还，从辰时到巳时，精力 100→92，理解 0→3。v43 刷新后读回同一结算，v42 读回原档，页面和控制台无错误。
- 试玩观察点是玩家能否在晚到时自然找到行栈，以及两条路线的代价和街坊回话是否足够清楚。点货时辰、增益与叙述待用户拍板。

## 2026-11-30 · 歇至明早

听雨廊与后山的行止栏在「歇息片刻」下提供「歇至明早」。确认前显示今天余下时间、按原休息规则估算的精力，以及此刻下山能赶及却会被跨日错过的验货窗口。取消后可继续安排今天。[X1 本机试玩](http://127.0.0.1:18820/dawn-rest/)

- 一次回报结算至次日卯时。恢复速度沿用每时辰 34 点，并受精力上限约束。已排在随行笺里的步骤留到次日按实际状态重算，手选的「歇息片刻」仍只走一时辰。
- 晨起回顾昨日实际修习增益和行止，提示此刻已经开放的晨课或补运。恢复晨课篇章的江湖志和药铺时限显示。与 v41 共用内容包和存档，前版用同一休息回执继续。
- X1 本地和远端 `main` 均为 `7c992c5`，以含未提交改动的工作树验证。Godot 4.7.2 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 564 个输入、7 个新试玩文件和 224 个既有文件的 SHA256。
- 33 组状态测试共 2370 项通过，覆盖实际结算、过期确认、随行计划和前后版互读。1152×720 原生通过 51 项，实走练剑、取消、再次确认跨日，进镇接到收簿后的空匾差事。960×600 原生通过 61 项，实走还匾、记行、跨日、读档和点开次日晨课。Windows 实机、实体触控和设备听感待验。证据在 `.local/qa/shu-dawn-rest/`。
- Chrome 实走 v41 练剑回廊，续入 v42 取消一次再确认。完整存档表明取消没有推进，确认一次实际消耗五个时辰，精力 78→100。刷新 v42 后重新显示同一晨起回报，v41 也读回相同状态，页面和控制台无错误。
- 试玩观察点是能否看着药铺关闭时辰决定是否收束今天，以及醒来后能否顺手接回下一轮养成。确认文案与回顾内容待试玩拍板。

## 2026-11-29 · 次日晨课

归廊记行后，下一日起在听雨廊点叶知闲或「次日晨课」。对话从江湖志里实际写下的石桥交割、隔日补运、官道转递或街西还匾说起，再选一门起手。[X1 本机试玩](http://127.0.0.1:18820/morning-lesson/)

- 「定桩」让砚秋在后山试剑与破阵首轮带守势入场，每次伤害少受三点。「活步」让他首轮移步距离加一格。之后各轮恢复原规则。两门各花一时辰和八点精力，每局只选一门，改日再练免费。
- 沿用原 EngineSession，晨课作为新章加载。v41 可续入 v40 的存档，交运事实和江湖志原样继承，新章进度独立保存。原创主线衔接稿保存在 [trunk/morning-lesson.json](../trunk/morning-lesson.json)，运行包固定其 SHA256，新对白采用文字。
- X1 本地与远端 `main` 均为 `7c992c5`，以含未提交改动的工作树验证。Godot 4.7.2 隔离导入、启动及 Web、Windows x86-64 导出通过。核对了 559 个输入、7 个新试玩文件和 217 个既有文件的 SHA256。
- 32 组状态测试共 2353 项通过。1152×720 原生从石桥交割走到定桩，通过 80 项，首轮扫击预估伤害 1，普通开场为 4。960×600 从街西还匾走到活步，通过 86 项，砚秋实际移动了四格。状态测试验证第二回合恢复普通规则，并核对破阵和切磋的适用范围。Windows 实机、实体触控和设备听感待验。证据在 `.local/qa/shu-morning-lesson/`。
- Chrome 读入由 v40 引擎实际走完石桥交割和归廊记行所产生的检查档，实点休息跨日和学习定桩。刷新后 v41 读回相同的晨课存档，v40 仍读回原检查档，页面和控制台无错误。
- 试玩观察点是两种下山经历是否自然接到次日晨课，选了不同起手后，首轮站位是否确实值得改变。触发时机、数值和叙述待用户试玩拍板。

## 2026-11-29 · 初试身手

听雨廊和后山的「师门功课」按实际完成的听教、练剑和复命逐项记进度。后山在第一次练剑前将五门基础课列在前面，原有切磋、试剑和返廊仍可从同一行动栏选择。[X1 本机试玩](http://127.0.0.1:18820/first-trial/)

- 首次练剑回报可直接带此式进入完整的后山试剑。木人坪短练和收下回报仍可选。试剑与收场共一个时辰，按原试剑回执结算。回报写出药篓的实际剩余耐久及砚秋实际使出的已习剑式，预判与无效出招不计。
- 仍赶得上药铺验货时，回报对照现在下山和先试剑再下山的抵达时辰与收货状态。原有首日窗口、对话和存档沿用。玩家可以先回廊复命，再按自己选择的时间进城。
- X1 本地与远端 `main` 均为 `7c992c5`，测试使用含未提交改动的工作树。Godot 4.7.2 隔离导入、启动及 Web、Windows x86-64 导出通过。核对 550 个输入、7 个新试玩文件和 210 个既有文件的 SHA256。
- 31 组状态测试共 2312 项通过。1152×720 原生实走试剑路线，通过 64 项。回澜剑实际击退木人一次，药篓 12/12，复命后申时到镇，药铺已收簿。960×600 实走先复命再下山，通过 54 项，午时到镇仍可验货。Windows 实机、实体触控和设备听感待验。证据在 `.local/qa/shu-first-trial/`。
- Chrome 续入 v39 实际首剑回报，用回澜剑击退木人并守到 12/12，试剑结束只多花一时辰。v39 读回完全相同的新试剑回执，页面和控制台无错误。
- 试玩观察点是能否从第一套剑法自然接到第一次实战，以及药铺快收簿时会如何取舍。开局入口、提示位置和文案待用户试玩拍板。

## 2026-11-29 · 招式名册

听雨廊和后山的剑谱可翻到招式名册。每场列出战斗目标、玩家方阵容及当前能带入战斗的招式。先开放后山试剑、石桥护药与剑坪切磋页，走到原有进度后可查看后山破阵与石桥补运。[X1 本机试玩](http://127.0.0.1:18820/skill-roster/)

- 名册从正式战斗定义按当前修习回执生成。学过紧结后会列入砚秋的后山试剑阵容，护篓只随听岚带进石桥护药与补运。
- 翻页免费，待习功课列出正式的用时和精力消耗。点击剑式回到对应的剑谱和原修习按钮，在后山可打开听岚的原合练对话。听雨廊的「前往后山」沿原行动结算。和 v38 共用游戏内容包与存档。
- X1 本地与远端 `main` 均为 `7c992c5`，验证使用含未提交改动的工作树。Godot 4.7.2 隔离导入、启动及 Web、Windows x86-64 导出通过。核对了 545 个输入、7 个新试玩文件和 203 个既有文件的 SHA256。
- 30 组状态测试共 2299 项通过。1152×720 和 960×600 的原生流程分别通过 54、58 项。大窗从名册点松风剑回原剑谱并修习，实扣 22 精力和一时辰。小窗进入原合练，学护篓实扣 8 精力和一时辰，回名册可在石桥查到该招。Windows 实机、实体触控和设备听感待验。证据在 `.local/qa/shu-skill-roster/`。
- Chrome 续入 v38 的廊下档，翻阅和关闭后核对了完整状态，再从名册前往后山、学护篓，v38 继续读回完全相同的修习回执。页面和控制台无错误。
- 试玩时可先对照后山和石桥，再选松风剑或护篓，学完回来核对上阵招式。版式和功课入口待玩家拍板。

## 2026-11-29 · 西街扣绳

原路在窗口内可验货护药。错过收货后，苏阿禾仍托人送空竹匾，罗松年可免费收回空匾，或花原有一时辰教扣绳。学过后可把手艺带回后山试剑。[X1 本机试玩](http://127.0.0.1:18820/knot-practice/)

- 「紧结」由砚秋在受损药篓相邻格使用，每场一次，占一次出招。修复最多四点，满耐久时点击不会消耗。棋盘预判与实际结算分别显示修复和随后受击。
- 练剑的一次五点修为所得仍按原结算。紧结则由学过扣绳的正式回执开启，两个效果可各自观察。内容包、剧情原稿与 v37 共用，正式存档沿用原格式。
- X1 本地和远端 `main` 均为 `7c992c5`，测试使用含未提交改动的工作树。Godot 4.7.2 隔离导入、启动及 Web、Windows x86-64 导出通过。核对了 540 个输入、7 个新试玩文件与 196 个旧文件的 SHA256。
- 29 组状态测试共 2285 项通过。1152×720 原生实走准时验货交割，通过 56 项；960×600 实走晚到、还匾、学绳、返山试剑，通过 79 项。第二轮预判药篓 6→0，紧结先补至 10，实际回合结算剩 4/12。Chrome 续入 v37 实际迟到档，走到正式学绳并由 v37 读回同一状态，页面和控制台无错误。Windows 实机、实体触控和设备听感待验。证据在 `.local/qa/shu-knot-practice/`。
- 试玩观察点是收簿后是否愿意多留一时辰学一门课，回后山能否看懂什么时候补药篓更划算。数值和文字待用户试玩。

## 2026-11-29 · 随行笺

开始今日行程后，收下行动回报便可在画景下继续看下一步。查看、重排或收起均免费，练剑与合练继续由人亲自点选，经原路演出结算。[X1 本机试玩](http://127.0.0.1:18820/day-route/)

- 随行按本次运行的新回执和步骤顺序计数。打开合练或点「改日再练」会保留当前步骤。临时歇息消耗实际时辰，余下行程重新计算。若在错误的地点安排合练，会提示暂不可做，可返回合练地点继续或从当前位置重排。
- 走完最后一步显示实际结果。镇上将到达时辰和药铺验货窗口放在同一张回报里，收下回报后照常沿街互动。正式存档与 v36 共用，读档或新开局从实际世界进度开始一份新路线。
- X1 本地与远端 `main` 均为 `7c992c5`，使用含未提交改动的工作树。Godot 4.7.2 隔离导入、启动、Web 和 Windows x86-64 导出通过。核对了 535 个输入、7 个新试玩文件和 189 个旧文件的 SHA256。
- 28 组状态测试共 2252 项通过。1152×720 和 960×600 原生流程分别通过 58、73 项。两尺寸实走四步，确认改日保留合练，正常巳时到镇仍可验货，小窗实走先回廊再回后山歇两次后申时到镇、已经收簿。Chrome 续入 v36 档，先歇息再单独点下一步，结算到镇后由 v36 读回同一存档，页面与控制台无错误。Windows 实机、实体触控和设备听感待验。证据在 `.local/qa/shu-day-route/`。
- 试玩观察点是能否照着随行走完一次合练与下山，再有意在途中歇息或回廊，观察提示是否说得清变化。布局和文案待用户拍板。

## 2026-11-29 · 今日行程

在听雨廊或后山打开顶部「今日行程」，可试排最多四步。每一步显示实际计划用时、消耗、预计完成时辰与剩余精力。先排一次护篓再下山，可看到仍赶得上验货或已经收簿；歇息恢复受精力上限约束，跨日按原历法推进。[X1 本机试玩](http://127.0.0.1:18820/day-plan/)

- 试排使用原会话的独立副本逐步检查资格与结算。已学的合练在之后步骤中移出菜单。关闭可放弃，撤回可重排末步。只将第一步送入原有行动；合练跳到听岚的对话再选。草案仅在打开时保留。
- X1 本地与远端 `main` 均为 `7c992c5`。Godot 4.7.2 的隔离导入、启动及 Web、Windows x86-64 导出通过。核对了 530 个输入、7 个新试玩文件及 182 个既有试玩文件的 SHA256。
- 27 组状态测试共 2223 项通过。1152×720 和 960×600 的原生流程分别通过 62、66 项。卯时排同一路线预计巳时到镇，仍可验货；巳时才开始则申时到镇，已经收簿。两条路线都显示护篓后剩 92 精力。另核对试排撤回、只执行首步、原合练选择、存读及新开局。证据在 `.local/qa/shu-day-plan/`。
- Chrome 从 v35 续入现有档，试排歇息和下山，关页后读回完全相同的状态。再从行程开始第一步，实际只结算歇息，v35 可读回新回执。浏览器页面与控制台无错误。Windows 实机、实体触控和设备听感待验。
- 与桥口演练、桥后记招共用原内容包及存档。当前切片验收是能否看着同一条时间线，在修习、歇息和当天的药铺窗口之间安排顺序。日程项数量与布局待用户试玩。

## 2026-11-29 · 桥口演练

在叶知闲收到护药复命后，从回报或听雨廊的继续行动面板进入免费演练。以首趟或已复命的补运为起始布阵，带入当前所学的招式，做一回合实际移步、护篓、卡位或出剑。

- 一轮演练以实战规则计算耐久与同门受伤。复位恢复所有棋子与来势，并保留上一轮数据供比较。关闭回到原回报或行动状态，不推进时辰、不扣精力。旧档和新入口共用 v34 的内容包、运行状态与存档。[X1 本机试玩](http://127.0.0.1:18820/bridge-rehearsal/)
- X1 本地与远端 `main` 均为 `7c992c5`。含未提交改动的工作树在 Godot 4.7.2 隔离导入、启动并导出 Web、Windows x86-64。核对了 525 个输入、7 个新文件及 175 个旧试玩文件的 SHA256，12 份 v34 内容与目录文件逐字节一致。
- 26 组状态测试共 2193 项通过。1152×720 原生鼠标和 960×600 点按预览流程分别通过 158、188 项。实测同一开局，两人靠护篓守到 9/12、合计受伤 4 点，砚秋卡位守到 12/12、合计受伤 6 点。回廊后可照常学习换位，再回演练出招。
- Chrome 实走 v34 护药及复命，续入 v35 做两轮对照后返回，再由 v34 读回同一份完整存档。浏览器页面与控制台无错误。Windows 实机、实体触控和设备听感待验。证据在 `.local/qa/shu-bridge-rehearsal/`。
- 玩家随后可去后山按原有价格习得另一门招式，回廊再开棋盘就能试新学的招。试玩观察点是先比较一种站位与一种护篓方式，再决定下一时辰的功课。用户认可待验。

## 2026-11-29 · 桥后记招

学一门功课、带去实战、返山说出它的效果。原有护药复命后点叶知闲做归廊记行。回执列出每趟的结局与药篓余量，有换位则写次数，护篓按学过未使、摆势未挡或实际挡伤呈现。首趟与隔日补运按发生顺序陈列。新文字是叶知闲与砚秋对照手势和纸笔的叙述，原稿保存在独立的 `独立支线归档位置` 本机工作副本。[原稿索引](../games/shu_bridge_reflection/reflection_source.json)

- 实际落子和敌方结算才累计招式数据。交运结算随原回执一次保存，复盘与指向预判由各自的副本呈现。改日或落笔均免费，落笔后江湖志保留这一程，玩家可回到原有养成。[X1 本机试玩](http://127.0.0.1:18820/bridge-reflection/)
- v34 可续入「并肩护篓」及其原有旧版来源，新增记录保存于 v34 存档槽。已经结算的旧回执注明「未录招式」。
- X1 本地与远端 `main` 均为 `7c992c5`。Godot 4.7.2 使用含未提交改动的工作树，隔离导入、启动、Web 和 Windows x86-64 导出通过。核对了 520 个输入、7 个新试玩文件与 168 个既有试玩文件的 SHA256。
- 25 组状态测试共 2141 项通过。X1 虚拟 Wayland 的 1152×720 鼠标与 960×600 点按预览流程分别通过 151、176 项，包含合练、实际护篓、街口结算、返山复命、改日、落笔、存读、继续养成与重置。Windows 实机、实体触控与设备听感待验。日志和截图在 `.local/qa/shu-bridge-reflection/`。
- 另用规则实走的补运档在 960×600 续入，返山记行及落笔显示两趟，首趟摆势未挡而撤回时是 12/12，补运挡下三点并交割时是 5/8。该流程通过 26 项排版和实点检查。
- Chrome 从 v33 已学护篓的档接着玩，在 v34 实际守住石桥、返山复命并免费落笔。刷新读回了同一份事实与江湖志；回到 v33 仍读到原来的修习存档。页面及控制台无错误。
- 试玩观察点是在返山时能不能从这两行辨认两趟打法的实际区别，还想不想回后山换一门功课。用户认可待验。

## 2026-11-29 · 并肩护篓

在后山点沈听岚，先看练换位、练护篓或改日再练。每门课各花一时辰、八点精力。若合练后出发会错过验货，选择页会预告抵达时辰。旧木匣叙事原稿存于独立 `独立支线归档位置` 本机工作副本，运行包记录原稿位置与 SHA256。[原稿索引](../games/shu_escort_cover/cover_source.json)

- 听岚在石桥护药或补运贴邻药篓使用护篓，消耗一次出招。本回合第一次命中少受三点，未受击则回合结束时消失。格子预判、棋子护圈、复盘和街口回执使用同一个战斗结果。[X1 本机试玩](http://127.0.0.1:18820/escort-cover/)
- v33 可续入石桥列阵及同用归廊记行内容包的旧档。已学换位的记录保留，新训练另有进度。v33 写入独立的存档槽。
- X1 本地与远端 `main` 均为 `7c992c5`，验证使用含未提交改动的工作树及 Godot 4.7.2。隔离导入、启动、Web 和 Windows x86-64 导出通过，503 个构建输入、7 个新版 Web 文件和 161 个既有试玩文件已核对 SHA256。
- 24 组状态测试共 2055 项通过，覆盖首击消耗、未命中到期、普通木人坪的招式范围、隔日补运与旧版换位回执。X1 虚拟 Wayland 的 1152×720 鼠标流程通过 105 项，960×600 点按预览流程与收簿提示通过 130 项。实测药篓首回合预判由 12→6 改为 12→9，复盘记下挡住三点，实际交割剩 3/12。
- Chrome 实走 v32 的换位后，从旧档续入 v33，再练护篓、刷新续玩并完成交割。两版的实际存档均已回读，未见浏览器页面或控制台错误。Windows 实机、实体触控与设备听感待验。日志和截图在 `.local/qa/shu-escort-cover/`。
- 下一试玩验收是出发前是否会在练剑、练换位和练护篓之间取舍，以及玩家能否在战斗中看清伤害预判并站到药篓旁兑现所选功课。用户认可待验。

## 2026-11-29 · 石桥列阵

将石桥护药和补运的四个角色与药篓画成五件独立棋子。江砚秋使用已认可的全身待机图，沈听岚使用后山站像。拦桥客、侧路客和药篓取自新画的一张透明样张，分别用红褐衣、灰斗笠和浅竹编让玩家迅速分辨。[素材来源、裁区和 SHA256](../assets/art/shanxia_stone_bridge/token-source.json)

- 气血、耐久、落点与朱边都从现有实际棋盘或当前预判读取。移动、击退、换位及复盘重播沿用原演出事件和同一套棋子。v32 与 v31 使用同一旅程包与存档。[X1 本机试玩](http://127.0.0.1:18820/bridge-tokens/)
- X1 的本地和远端 `main` 均为 `7c992c5`，用含未提交改动的工作树在 Godot 4.7.2 构建。隔离入口导入、启动和 Web、Windows x86-64 导出通过。已按 SHA256 核对 487 个构建输入、7 个新版 Web 文件和 154 个旧试玩文件，并复核五件棋子的透明通道和裁区。
- 23 组状态测试共 2012 项通过。X1 虚拟 Wayland 的 1152×720 卡位守住交割、960×600 药篓失守分别通过 56、50 项。补运实走另通过 68 项，确认轻篓在原位置显示 8 点耐久。旧复盘入口 1152×720 回归通过 65 项。Chrome 从 v31 的交运木牌档续玩，观察了实际棋子与重播，v31 也可读回结算。日志及截图在 `.local/qa/shu-bridge-tokens/`。
- 试玩观察点是能否一眼识别两名队友、两名拦路人和药篓，认清预判时的受击格，并在重播结束后重新接回当前棋盘。
- Windows 实机、实体触控、设备听感及新版美术的用户认可待验。

## 2026-11-29 · 石桥复盘

石桥护药与补运的棋盘可以回看实际走过的回合。每页列出药篓和队友的状态变化，写明谁打中谁、挨了多少，以及已执行的走位、守势、击退、截势和换位。可重看同一回合或跳过演出，结束后回到当前棋盘和当前回合。

- 回合页读取现有战斗规则返回的动作和前后快照。预览、重看与跳过只动表现。走下石桥时仍由原 EngineSession 一次结算。
- 街口的原回执增加本次实际结束原因和药篓耐久。主动撤回可显示尚好的药篓，失守显示耐久耗尽。回执随原存档保留，逐回合演出在本场棋盘内查看。v31 和 v30 沿用同一旅程内容包与存档格式。[X1 本机试玩](http://127.0.0.1:18820/bridge-rounds/)
- X1 的本地和远端 `main` 均为 `7c992c5`，用含未提交改动的工作树在 Godot 4.7.2 构建。隔离入口导入、启动和 Web、Windows x86-64 导出通过。已按 SHA256 核对 480 个构建输入、7 个新版 Web 文件和 147 个旧试玩文件。
- 23 组状态测试共 2012 项通过。X1 虚拟 Wayland 的 1152×720 守住交割、960×600 失守后隔日补运分别通过 65、78 项。回合重看与跳过都回到原来的棋盘，原交手演出入口另通过 58 项。Chrome 从 v30 交运木牌档接续，重看首回合后实际打到失守，刷新及回到 v30 均读回同一回执。日志和截图在 `.local/qa/shu-bridge-rounds/`。
- 试玩观察点是能否借复盘指出药篓为什么少了耐久，能否重看挡在桥口的那一步，再顺利回到下一轮或按回执去复命。
- Windows 实机、实体触控、设备听感及新版复盘的用户认可待验。

## 2026-11-29 · 柜前对照

在药铺柜前把街口木牌和罗松年的竹匾摆在一起。每一张纸只显示实际看过的原文，未读时写明去处。两份都看过才显示原有判断。先到街上看看后，指路会依据见闻、理解与截止时辰给出下一去处。

- 分装和复核继续由原 EngineSession 判定与结算。逐匾复核显示耗时和结束时辰；条件齐备时可以当场分装。到书铺校记时可看一时辰和两时辰的结果各会不会赶上收簿。两种一时辰的答法使用同一时间提示。
- 交运木牌从实际石桥布阵读取说明。逐匾复核后的药篓在桥心宽处；按记号分装后，药篓可提到近岸石栏后。两条路线随后进入各自原有的正式棋盘。
- v30 沿用 v29 的 `shu_journey_home` 内容包、原稿与存档。验货截止时辰、线索获取位置和各分支条件沿用已有规则。[X1 本机试玩](http://127.0.0.1:18820/counter/)
- X1 的本地和远端 `main` 均为 `7c992c5`，用含未提交改动的工作树在 Godot 4.7.2 构建。隔离入口导入、启动及 Web、Windows x86-64 导出通过。已按 SHA256 核对 475 个构建输入、7 个新版 Web 文件及 140 个旧试玩文件。
- 23 组状态测试共 2012 项通过。X1 虚拟 Wayland 的 1152×720 校记与分装、960×600 午时复核分别通过 104、91 项。覆盖实际跑腿、线索逐条显示、书铺到药铺的时限、选项排版、存档和两种石桥药篓位置。Chrome 从 v29 旧档续玩，按指路只看了第一份线索，刷新及回到 v29 都恢复到同一状态。日志及截图在 `.local/qa/shu-counter-evidence/`。
- 试玩观察点是看一份和两份证据的差别是否直观，巳时到书铺能否理解学习的取舍，以及能否在出发前预料药篓放在何处。
- Windows 实机、实体触控、设备听感及新版提示的用户认可待验。

## 2026-11-29 · 晨昏街巷

山上的行动安排会改变下山后看到的街景和可办的事。辰时仍能验货，申时药铺收簿且街面偏暖，酉时河水与屋檐转青蓝。接了空匾后可循罗松年的「收匾」名牌到街西。学完扣绳后，苏阿禾的名牌显示「空匾已还」。

- 固定河畔画景按 EngineSession 当前时辰设置色调。调色限于街景与人物，纸色面板和名牌对比度保持独立。无独立动态时钟，阅读、普通走路和现实等待都沿用原时间规则。
- 收货、收簿和交还提示读取当前内容包的窗口与回执状态，点击后仍由步行和互动规则决定结果。v29 沿用 v28 的 `shu_journey_home` 内容包与存档。[X1 本机试玩](http://127.0.0.1:18820/street-hours/)
- X1 的本地和远端 `main` 均为 `7c992c5`，用含未提交改动的工作树在 Godot 4.7.2 构建。隔离入口导入、启动和 Web、Windows x86-64 导出通过。已按 SHA256 核对 472 个构建输入、7 个新版 Web 文件与 133 个旧试玩文件。
- 23 组状态测试共 2012 项通过。X1 虚拟 Wayland 的 1152×720 上午到酉时、960×600 收簿至还匾分别通过 73、93 项，覆盖由真实行动进入辰、午、申、酉四个时辰、九个牌面排版、点击走近、存读档、跨日返山和重置。比对同一处石路与画框外的纸色像素，确认色调变化限于街景。Chrome 从 v28 的申时存档继续，在新版点击两张名牌完成交匾，刷新及回到 v28 仍可读取同一状态。日志与各时辰截图在 `.local/qa/shu-street-hours/`。
- 河畔茶街旧入口的 1152×720 回归另通过 143 项。新版试玩观察点是能否直接从街上认出店铺当前阶段，以及在酉时较暗的街景里是否仍能认清人物、路面和返山去处。
- Windows 实机、实体触控、设备听感及新版画景的用户认可待验。

## 2026-11-29 · 木人试招

让玩家先用自己选的站位试出一剑，再判断哪一式值得花一时辰修习。剑谱仍可翻阅五式例图。进入木人坪后，朱线标木人的来势，金框标出剑范围，可沿青框移步一次，再选方向或目标。出招实际执行一回合，显示双方剩余气血、格挡与击退结果，复位后可试另一种站位。

- 木人坪复用正式 `SparringRules`，练剑结算仍由原 EngineSession 处理。练完一式后可从回执打开同一式的木人演练。关页回到原回执，可照常存档、继续修行或进入切磋。打开、试招、复位和切换剑式都免费。
- v28 与 v27 共用 `shu_journey_home` 和原存档。原内容包、武学解锁条件、城镇画景及走位合同继续沿用。[X1 本机试玩](http://127.0.0.1:18820/wooden-yard/)
- X1 的本地和远端 `main` 均为 `7c992c5`，用含未提交改动的工作树在 Godot 4.7.2 构建。隔离入口导入和启动通过，Web 与 Windows x86-64 已导出。已按 SHA256 核对 466 个构建输入、7 个新版 Web 文件和 126 个旧试玩文件。
- 23 组状态测试共 2012 项通过。X1 虚拟 Wayland 的 1152×720、960×600 各 89 项通过，覆盖移步、斜向出剑拒绝、山石格挡、单回合反击、复位、从刚练完的回执进入、读档与正式两格刺击。旧剑谱的 1152×720 回归另通过 93 项。Chrome 从 v27 档续玩，实际点击演练的走位与出剑，刷新及返回 v27 时读取同一状态。日志和截图在 `.local/qa/shu-sword-trial/`。
- 试玩观察点是玩家何时想到先移步，能否看懂穿云剑在原地打中两具木人但会挨反击，侧移后打一具却能躲过来势。
- Windows 实机、实体触控、设备听感及玩家对新版的认可待验。

## 2026-11-29 · 河畔茶街

《侠客风云传》的官方介绍把养成、人物互动和条件触发的剧情放在一起。《蜀》这一轮聚焦其中一段体验，玩家下山后能从石路、茶摊、街坊和返山石阶认出自己所在的地方，走近想交谈的人，再把实际选择带回师门。[《侠客风云传》官方介绍](https://store.steampowered.com/app/377530/Tale_of_Wuxia/?l=schinese)

- 复用《初次下山》在独立工作副本的原画和相机标定，来源提交为 `36760937d1c643a53652ccc5cffd8001ff785a1c`。画里只含环境。江砚秋、茶摊掌柜和五位街坊分开绘制，随落脚点排序。两处障碍、九个目的地、走近互动和原存档继续使用现有的 EngineSession。[画景来源与 SHA256](../assets/art/town_painted_street/source.json)
- v27 的试玩入口使用 v26 的 `shu_journey_home` 内容包和存档。在同一个浏览器和站点来源里，可以从尚在街上的存档进入。地图人物和路标可以直接点，旁边的指路面板仍提示期限和当前任务。[X1 本机试玩](http://127.0.0.1:18820/riverside/)
- X1 的本地和远端 `main` 均为 `7c992c5`，构建取自含未提交改动的工作树。Godot 4.7.2 的隔离入口导入、启动、Web 及 Windows x86-64 导出通过。已按 SHA256 核对 463 个构建输入、7 个新版 Web 文件和 119 个旧试玩文件。主工作树全量编辑器扫描另报一处旧剑术研究素材缺失，隔离入口导入正常。
- 23 组状态测试共 2012 项通过。X1 虚拟 Wayland 1152×720 的石桥交割和 960×600 的街西还匾分别通过 143、140 项，包括九个标记的排版与投影、实点绕路、点名牌走近、存档、师父回应与重置。Chrome 从 v26 的实际街上档续入，点击柳知衡完成校记，刷新后保留原坐标与结果，v26 也能读回。日志和截图在 `.local/qa/shu-riverside/`。实体触控、Windows 实机、设备听感及新画景的用户认可待验。
- 试玩观察点是第一次到镇上能否把人名和人物对上，沿石路绕过茶桌是否自然，能否自己找到返山的石阶。

## 2026-11-29 · 归廊记行

石桥交割、隔日补运、官道转递或街西还匾后，回听雨廊见叶知闲。从真实结果中选出对应的话，玩家可写入江湖志或改日再谈。护药路线先完成原有复命。第一次撤回须等补运最终结果，还匾路线在交还空匾后即可返山记行。

- 免费对话与选择走原 EngineSession。同一局只记一次。结尾和江湖志显示来路、落笔时间、真实验货做法及当时已经练过的剑法或学过的扣绳。之后继续修行或读档时保留这笔记录。
- Web 与本地预览沿用原浏览器／用户目录，可从 `shu_evening_tray` 续入，新增一个初值为假的记行旗标。可选的城镇小案收尾原稿归独立支线仓库 `shanxia-journey-home/story.json`。[本机试玩](http://127.0.0.1:18820/homecoming/) · [原稿来源](../games/shu_journey_home/journey_home_source.json)
- X1 本地和远端 `main` 基线均为 `7c992c5`，以含未提交改动的工作树构建。Godot 4.7.2 导入、启动、Web 导出通过。按 SHA256 核对 457 个构建输入、7 个新版文件及 112 个既有试玩文件。Windows x86-64 的 EXE 与 PCK 已导出并核对 SHA256。
- 23 组状态检查共 2012 项通过，其中本片 115 项覆盖四个实际末段、改日、一次结算和后续修习。日志和截图在 `.local/qa/shu-journey-home/`。
- 虚拟 Wayland 1152×720 的石桥交割和 960×600 的街西还匾分别通过 89、84 项，覆盖真实行动、师父回应、免费落笔、结局记录、读档与继续修行。Chrome 从「剑谱」的实际还匾档续入，完成返山、改日、记行和刷新，旧版仍可读回原档。实体触控、Windows 实机和设备听感待验。
- 试玩观察点是返山后能否找到师父，能否分清实地交割与交给行栈，以及能否在合上江湖志后自然接回修行。

## 2026-11-29 · 剑谱

听雨廊和后山的顶部加入「剑谱」。并列显示松风、穿云、回澜、挑月、斜影的修习状态和次数。单页出招用原格网规则算命中和每具木人的伤害，也显示松风守势、挑月截势及回澜落点。穿云、回澜、斜影可放置或移走山石，比较相同出招的变化。

- 比较棋格、开合剑谱或按 Esc 均免费。后山可选择「练习此式」，显示同一个 Session 的费用、预计时辰、成长及精力不足原因。练习演出、结算、修习计数和上场解锁沿用原入口。
- 同用 `shu_evening_tray` 内容包与既有本机存档。[18820/manual/](http://127.0.0.1:18820/manual/)
- X1 本地与远端 `main` 基线均为 `7c992c5`，以含未提交改动的工作树构建。Godot 4.7.2 导入、启动、Web 导出通过。核对 435 个构建输入、7 个新试玩文件和 105 个既有试玩文件的 SHA256。原有 209 个游戏 JSON 输入与上一版完全一致。Windows x86-64 的 EXE 和 PCK 已导出并核对 SHA256。
- 22 组状态检查共 1897 项通过。虚拟 Wayland 1152×720 和 960×600 分别通过 93、90 项，验证五式翻阅、山石变化、正常修习、动作回报、读档与重置。穿云路线还在实际切磋中隔两格命中。Chrome 完成旧档继续、免费推演、练习和刷新，并让旧版读回相同的练习进度。截图与日志在 `.local/qa/shu-sword-manual/`。实体移动设备、Windows 实机和设备听感待验。
- 试玩观察点为能否凭木人的位置选出合适的剑法，以及练完后能否迅速认出哪一式已经可以上场。

## 2026-11-29 · 收簿之后

当午时验货错过且未完成，到药铺可接下空竹匾，沿既有石路交还给罗松年。城中指路从药铺切换到街西摊位，江湖志会记下待送和已归还。差事可暂搁，返山或跨日后仍可继续。

- 沿用街坊对话、行走距离校验和 EngineSession 结算。可免费交还，或留一时辰学扣绳，下次任一原有剑法修习额外得五点修为。选择、存读档、两次练剑与真实成长由同一回执机制管理。
- 首日午时验货的机会成本保留。错过后才有空匾差事，按时完成验货仍可走旧护药路线。窗口合同新增同一话事人收簿后的入口。
- 独立内容包 `shu_evening_tray` 可从「阵后问剑」续入，只补三个初值为假的旗标。新原稿归独立支线仓库 `shanxia-evening-tray/story.json`。[本机试玩](http://127.0.0.1:18820/evening/) · [原稿来源](../games/shu_evening_tray/evening_tray_source.json)
- X1 本地与远端 `main` 基线均为 `7c992c5`，以含未提交改动的工作树构建。Godot 4.7.2 导入、启动和 Web 导出通过。按 SHA256 核对 429 个构建输入、7 个新版文件及 98 个既有试玩文件。Windows x86-64 的 EXE 和 PCK 已导出并核对 SHA256。
- 21 组状态检查共 1878 项通过，覆盖正常验货、收簿后接匾、拒绝或跨日再送、两种归还、存档及修习只得一次加成。虚拟 Wayland 1152×720 与 960×600 分别通过 83、82 项，走通学扣绳及直接归还两路和实际练剑、存读档、重置。日志和截图在 `.local/qa/shu-evening-tray/`。
- 旧街巷指路的迟到流程通过 41 项界面回归。Chrome 1152×720 从旧版迟到档继续，接匾后刷新可继续交还，随后返山练松风剑获得五点额外修为，再次刷新读回同一回报。Windows 实机、实体触控和设备听感待验。
- 试玩观察点为能否看出药铺已收簿、沿路找到罗松年，以及玩家是否愿意多留一时辰把街上学的一点东西带回后山。

## 2026-11-29 · 阵后问剑

第一次闯过木人阵后，返回听雨廊，与画面中的叶知闲交谈。可复盘开阵、复盘接应或免费改日再谈。两种复盘各花一时辰、不费精力，同一局只能结算其一。选项提前显示预计结束时辰和资源上限内的实际收益，师父回复和行旅回报随选择变化。

- 沿用 `EngineSession` 的对话选项和一次性结算。后山回廊行动会提示有复盘可做。巳时回廊且午时仍可验货时，从现有行程和收货窗口计算复盘后的实际抵达时辰，提示会不会错过。复盘进度、时辰和所得跟随原存档机制。
- 可从 `shu_formation_trial` 续入，只加入一个问剑旗标，继续保留旧版独立存档。对话原稿在独立支线仓库的 `shanxia-formation-debrief/story.json`。[本机试玩](http://127.0.0.1:18820/debrief/) · [原稿来源](../games/shu_formation_debrief/debrief_source.json)
- X1 本地与远端 `main` 基线均为 `7c992c5`，以含未提交改动的工作树构建。Godot 4.7.2 导入、启动、Web 导出通过。按 SHA256 核对 408 个构建输入、7 个新版文件和 91 个既有试玩文件。Windows x86-64 的 EXE 与 PCK 已导出并核对 SHA256。
- 20 组状态检查共 1821 项通过，覆盖免费告退、两项复盘、原收货窗口、单次结算和续档。虚拟 Wayland 的 1152×720 与 960×600 各通过 87 项，分别走通开阵和接应的原画对话、选择、结果、读档与重置。日志和截图在 `.local/qa/shu-formation-debrief/`。
- Chrome 1152×720 从实打的破阵档续入，点廊下师父打开对话，先改日再选接应，刷新后读回完整回报。此次未验 Windows 实机、实体触控与设备听感。
- 试玩观察点为从破阵回报能否自然找到师父，以及玩家能否直接看出「留在山上复盘」和「下山赶药铺」的取舍。对白、时长和奖励待玩家确认。

## 2026-11-29 · 后山破阵

剑坪切磋取胜后，在后山可与听岚闯木人阵。基础剑式一击可劈开中路的松木栅，听岚可以从南面绕行。练过斜影剑可选择正前一格，预览并横扫前排三具木人。两种走法均在第三回合通关，空等四回合会超时。首胜给八点修为，胜、负或离场均在收场时花一时辰，失败后可重试。

- 木栅显示耐久，预判显示「松木栅 6 → 0 · 通路打开」，确认后才改变棋盘。三条敌情、点按确认区和结束回合保留在同一屏内。
- X1 本机 Web 可从「点按预览」续入同一局，新增一个破阵旗标，新存档使用独立的内容包 `shu_formation_trial`。[18820/formation/](http://127.0.0.1:18820/formation/)
- X1 本地与远端 `main` 基线均为 `7c992c5`，以含未提交改动的工作树构建。Godot 4.7.2 导入、启动和 Web 导出通过。按 SHA256 核对 388 个构建输入、7 个新版文件和 84 个既有试玩文件。Windows x86-64 的 EXE 与 PCK 已导出并核对 SHA256。
- 19 组状态检查共 1789 项通过。虚拟 Wayland 1152×720 的基础剑式路线和 960×600 的斜影路线分别通过 94、116 项，包含师父对话、棋盘预判、回报、读档与重置。原点按预览另通过 75 项界面回归。日志和截图在 `.local/qa/shu-formation-trial/`。
- Chrome 的 844×390 横屏触控验证了木栅预览、取消和确认。1152×720 鼠标流程从旧档续入，实际破阵后刷新可读回相同胜果，旧档逐字段一致。实体移动设备、竖屏、Windows 实机和设备听感待验。
- 新叙述原稿写入独立支线仓库的 `shanxia-formation-trial/story.json`，适配来源与 SHA256 见[来源记录](../games/shu_formation_trial/formation_source.json)。
- 试玩观察点为能否一眼看懂木栅和南路的分工，以及斜影剑的三格范围是否值得专门练一次。布阵、时限和回报待玩家拍板。

## 2026-11-29 · 点按预览

触屏上点选移动或武学目标，可先看落脚格、招式范围、预计伤害和对手来势。换点可比较，取消会撤去预判，显式确认才执行。守势和结束回合也复用这套确认。横屏触控时招式区用三列，确认按钮靠近结束回合的位置。

- 棋盘以真实触屏事件或 Godot 标记的触屏模拟鼠标输入开启两步操作。鼠标默认原有悬停和单击，标题栏可手动开启「点按预览」。[Godot InputEvent](https://docs.godotengine.org/en/4.7/classes/class_inputevent.html)
- 确认绑定当前棋盘的修订号。切换队员、招式或进入演出会清除旧预判。移动、武学和回合由原棋盘执行，EngineSession 结算交手。重复离场信号沿用已结算的单次结果。
- X1 Web [18820/touch/](http://127.0.0.1:18820/touch/) 沿用 `shu_delivery_followup` 的内容和存档，可与五剑实战双向继续。
- X1 本地和远端 `main` 基线均为 `7c992c5`，以含未提交改动的工作树构建。Godot 4.7.2 导入、启动、Web 导出通过。逐 SHA256 核验 369 个构建输入、7 个新版文件及 77 个既有试玩文件。Windows x86-64 的 EXE 和 PCK 已导出并核对 SHA256。
- 18 组状态检查共 1756 项通过。X1 虚拟 Wayland 1152×720 和 960×600 分别通过 81 和 75 项，覆盖默认鼠标单击、手动开启、触摸事件、重复点选、取消、守势、回合确认、单次结算和读档。原石桥演出通过 58 项界面回归。
- Chrome 在 844×390 横屏模拟中，使用浏览器触屏事件完成一场切磋，确认取消与重复点格保留原位，旧版可以读回逐字段相同的胜果。截图与日志在 `.local/qa/shu-touch-combat/`。实体手机、竖屏、Windows 实机、设备听感和玩家试玩待验。
- 试玩观察点为横着握手机时能否顺手比较两格、找准确认，以及结束回合前是否看得清实际风险。

## 2026-11-29 · 五剑实战

把后山剩下三套剑法用到棋盘。松风剑近身造成四点伤害，出招后守势，本轮每次受伤减三。挑月剑近身造成两点并打断来势。斜影剑先选正前的一格定向，扫及其两侧，范围内每名对手各受四点。现有穿云直刺两格、回澜击退沿用原有数值。

- 五套剑法按各自的真实修习次数解锁。对局预判与演出调用同一规则，斜影也遵循石障遮挡。基础剑式、队友合练、出招次数及每场时辰继续由原规则和 EngineSession 管理。
- 松风、挑月、斜影的实战资料写入同一份 `swordbook_training.json`。v20 场景读取它，保留 `shu_delivery_followup` 内容及存档身份。保存的是既有修习和交手结果。X1 Web 入口 [18820/swords/](http://127.0.0.1:18820/swords/) 可与药铺回条版双向继续。
- X1 本地与远端 `main` 基线均为 `7c992c5`，以含未提交改动的工作树构建。Godot 4.7.2 导入、启动和 Web 导出通过。逐 SHA256 核验 365 个构建输入、7 个新版文件及 70 个既有试玩文件。药铺回条版的原内容数据逐字节一致。Windows x86-64 的 EXE 和 PCK 已导出并核对 SHA256。
- 18 组状态检查共 1756 项通过，包含四种棋盘的学习解锁、松风减伤、挑月截势、斜影对多个目标的范围和四回合重复挑月的到时结果。
- X1 虚拟 Wayland 1152×720 和 960×600 分别通过 69 和 56 项，实走修习动作、松风接挑月取胜、斜影斜侧命中、存读档和重开。原药铺回条流程另通过 69 项界面回归。Chrome 续用药铺回条版练过松风的档案，实打切磋，回到旧版读出逐字段相同的胜果。证据在 `.local/qa/shu-swordbook/`。Windows 实机、触控、设备听感和玩家试玩待验。
- 试玩观察点为能否从出招预判区分守势和截势，以及斜影能否让靠侧面布置的两名对手成为一个有价值的目标。

## 2026-11-29 · 药铺回条

护药的结果会在重访苏阿禾时留在药铺柜上。普通验货和首趟派送仍走原流程。首趟撤回时只看到待补一联，交割成功后可翻看出库和对岸签收两联。再撤回而改走官道时，行栈接手已经登记，最后一栏仍待签收。

- 玩家沿原石路走近，可免费翻看和离开。选择校录才由 EngineSession 结算一时辰和两点理解，同一局结算一次。江湖志留已查看的原件及校录所得，返山后可继续回看。
- `walks.interactions.followup_actions` 使用共用的行动旗标，继承原来的距离、遮挡和操作编号检查。现有定时验货优先，重访按实际结局切换。文书使用现成的并排阅读界面。
- X1 Web [18820/receipts/](http://127.0.0.1:18820/receipts/) 使用独立包 `shu_delivery_followup`。初次继续可续入「剑坪切磋」等旧档，新回条进度另存。
- 新叙述与文书原稿在本机 `独立支线归档位置` 的 `shanxia-handoff-receipts/story.json`，当前未提交。既有角色对白沿用原稿与音频。[原稿来源与 SHA256](../games/shu_delivery_followup/handoff_source.json)
- X1 本地与远端 `main` 基线均为 `7c992c5`，从含未提交改动的工作树构建。Godot 4.7.2 导入、启动和 Web 导出通过。逐 SHA256 核验 360 个构建输入、7 个新版文件、63 个既有试玩文件及回条原稿。Windows x86-64 的 EXE 和 PCK 已导出并核对 SHA256。
- 17 组状态检查共 1707 项通过。X1 虚拟 Wayland 1152×720 和 960×600 分别通过 69 和 68 项，实走石桥签收与官道转递、免费重读、一次校录、返山回查、读档和重开。补运成功后改读石桥签收另有状态检查。原书铺在同一构建中通过 64 项界面回归。
- Chrome 从「剑坪切磋」的真实交割档续入，走回药铺校录，刷新后读回相同进度，旧版交割档逐字段一致。截图和日志在 `.local/qa/shu-delivery-followup/`。Windows 实机、触控、设备听感和玩家试玩待验。
- 试玩观察点为能否从两联看清是谁接了药、哪一栏已经签收，以及是否愿意花一时辰将回条校录进自己的行旅经验。

## 2026-11-29 · 剑坪切磋

在听过师父点拨后的剑坪加入一对一切磋。听岚会提前亮出直线剑势，玩家可绕到侧翼用基础剑式，也可用习得的穿云剑先出招再移步。

- 剑坪规则要求四回合内让听岚收剑。原棋盘负责预判与演出，打满四回合或江砚秋力竭时也会返回后山。每场由原 EngineSession 在回报时结算一时辰。首胜增加六点剑术，失利后可再试。
- X1 Web [18820/duel/](http://127.0.0.1:18820/duel/) 使用独立内容包 `shu_mountain_duel`。初次「继续」可从「下山时辰」等已有存档续入，新切磋进度另存。仍可在后山选择原试剑和同门合练。
- 新叙述原稿在本机 `独立支线归档位置` 的 `shanxia-mountain-duel/story.json`，当前未提交。复用原后山画景、人物和棋盘渲染。[原稿来源与 SHA256](../games/shu_mountain_duel/duel_source.json)
- X1 本地和远端 `main` 基线均为 `7c992c5`，构建使用含未提交改动的工作树。Godot 4.7.2 导入、启动和 Web 导出通过。逐 SHA256 核验 343 个构建输入、7 个新版文件、56 个既有试玩文件及叙述原稿。Windows x86-64 的 EXE、PCK 已导出并核对 SHA256。
- 16 组状态检查共 1620 项通过。X1 虚拟 Wayland 1152×720 和 960×600 分别通过 55 和 54 项，覆盖原师父选择、基础剑式胜负、读档和重开。穿云剑开局与四回合到时另有状态检查。原石桥演出在同一构建中通过 58 项回归。
- Chrome 从「下山时辰」的真实后山存档续入，完成侧面走位、两次剑式、取胜与刷新后读档，旧版进度逐字段一致。截图和日志在 `.local/qa/shu-mountain-duel/`。Windows 实机、触控、设备听感与玩家试玩待验。
- 试玩观察点为第一次看到直线来势时能否找到侧面落脚格，以及先练剑花掉的一时辰是否换来了值得用的出手空间。

## 2026-11-29 · 下山时辰

实施候选，待玩家试玩。把山上修习与集镇的限时见闻放在同一个决策里。参考《侠客风云传》在养成与城镇游历间切换的结构，本轮用《蜀》已有的首日验货做首次取舍。[参考作品的 Steam 页面](https://store.steampowered.com/app/377530/Tale_of_Wuxia/?l=schinese)

- 听雨廊与后山的「下山时辰」同时显示即刻启程和先做一项可执行行动再启程的到达时间。后山按实际行程先回听雨廊。候选行动取自当前养成面板的可用、有时长且结算后留在原地的行动。
- 时辰推演复用 EngineSession 的时钟，验货开闭取自现有药铺窗口。试算仅更新显示。实际行动、精力、修习与返山继续由同一宿主结算；对话、动作、回报与确认期间收起面板。
- X1 Web [18820/itinerary/](http://127.0.0.1:18820/itinerary/) 沿用 `shu_bookstall_notes` 内容和本机存档。实施涉及 `session.gd` 的时钟查询、v17 场景与行程面板，无新增剧情。
- X1 本地和远端 `main` 基线均为 `7c992c5`，使用含未提交修改的工作树。Godot 4.7.2 导入、启动及 Web 导出通过。逐 SHA256 核验 327 个构建输入、7 个新版文件和 49 个既有试玩文件。Windows x86-64 的 EXE、PCK 已导出并核对 SHA256。
- 15 组状态检查共 1584 项通过。X1 虚拟 Wayland 1152×720 和 960×600 分别通过 36 和 51 项，实走先休息错过验货、先合练仍赶到午时，以及师父选择、读档与重开。Chrome 从街巷指路档续入，实际试算并抵达已收簿的集镇，进度由旧版逐字段读回。截图和日志在 `.local/qa/shu-mountain-itinerary/`。Windows 实机、触控、设备听感和玩家试玩待验。
- 试玩观察点为能否在第一天巳时一眼看清「现在下山赶得上」「再歇一回会错过」，以及后山的课业能否让最后一个时辰的用途值得斟酌。

## 2026-11-29 · 街巷指路

把集镇连贯游玩的下一步放到右栏。首日验货可办时显示截止时辰，验货后能直接选交运木牌。撤回后提示先返山复命，开运后再推荐木牌。书铺尚未校完时保留入口，验货收簿后也能去。返山按钮标出原有的一时辰代价。

- 指路按钮和地图人物都走原有地面寻路，允许途中改道。走近后才打开见闻、对白或交运选择。对白、回报和确认期间暂停指路。
- X1 Web 入口为 [18820/streets/](http://127.0.0.1:18820/streets/)。入口沿用 `shu_bookstall_notes` 数据与存档目录，可与交手演出和书铺校记继续同一局。
- X1 本地和远端 `main` 基线均为 `7c992c5`，以含未提交改动的工作树构建。Godot 4.7.2 导入、启动和 Web 导出通过。逐 SHA256 核验 324 个构建输入、7 个新版文件及 42 个既有试玩文件。Windows x86-64 的 EXE 和 PCK 已导出并核对 SHA256。
- 15 组状态检查共 1584 项通过。X1 虚拟 Wayland 在 1152×720 和 960×600 分别通过 83 和 41 项，覆盖师父选择、途中改道、收簿、晚到仍可校书、交运、复命、次日补运、读档及重开。旧版街坊的地图点击另通过 70 项。Chrome 从交手演出档继续，点指路验货和走到交运木牌，进度由旧版逐字段读回。截图与日志在 `.local/qa/shu-town-route/`。Windows 实机、触控、设备听感和玩家试玩待验。
- 试玩观察点为首次下山能否看懂验货期限，喜欢自由走动时指路是否碍眼，以及验货、复命和补运是否能在少翻札记的情况下办完。

## 2026-11-29 · 交手演出

把原来直接跳到下一回合的棋盘结算分步显示。适用于后山试剑、石桥护药和补运，重点是玩家能在预判之后看见真实的走位与受击。

- 玩家和对手沿已结算的格网路径移动。出招时点亮实际覆盖格，显示招式名；命中时在目标格跳出伤害并更新耐久或血量。换位、击退、截势和守势也各有对应反馈。
- 演出期间棋盘暂缓接收下一次操作。右上角可跳过到同一个已结算结果。胜败与时辰仍由原宿主在玩家收回报时唯一提交，活动中的棋盘继续沿用原存档边界。
- X1 Web 入口为 [18820/battle/](http://127.0.0.1:18820/battle/)。沿用 `shu_bookstall_notes` 的数据指纹和存档目录，可与书铺校记预览双向继续。
- X1 本地与远端 `main` 基线均为 `7c992c5`，取用含未提交改动的工作树。Godot 4.7.2 导入、启动及 Web 导出通过。逐 SHA256 核验 321 个输入、7 个新版 HTTP 文件和 35 个既有试玩文件。Windows x86-64 的 EXE、PCK 已导出并核对 SHA256。
- 15 组状态检查共 1584 项通过。X1 原生虚拟 Wayland 1152×720、960×600 各通过 58 项检查，覆盖师父选择、逐步走位、伤害、忙碌时连点、跳过、一次结算、读档和重开。换位、截势和击退另在原生棋盘验证。Chrome 从书铺校记档续入，实走护药，跳过末回合演出并由原版读回同一胜果。日志与截图在 `.local/qa/shu-battle-playback/`。Windows 实机、触控、听感及玩家试玩待验。
- 试玩观察点为能否看出哪一击命中了谁，跳过后的结果是否一眼可读，以及一次回合的节奏是否合适。

## 2026-11-29 · 书铺校记

给山下集镇补一项有成长回报的日常选择。玩家可以先去书铺用时间换理解，用它解决药铺分装，也可以在验货结束后单独来校书。

- 走近柳知衡才会翻开两张渡口存根。并排阅读与离开免费。校订答对花一时辰得两点理解，答错花一时辰、可回读重校。逐条抄录花两时辰得一点理解。两种成功结果共享一次修习结算。
- 仍需亲自读过街口木牌、观察罗松年的竹匾，才可用理解分装，截止依然是首日午时。江湖志「书铺」页展示已查看的原件和实际结果，返山可读。
- 新增 `walks.interactions.event_offer`，登记免时的走近事件与完成旗标，复用原距离、忙碌和操作编号检查。午时验货仍使用有日期的 `event_window`，旧档的柳知衡见闻仍可继续读取。
- X1 入口 [18820/bookstall/](http://127.0.0.1:18820/bookstall/)，内容包 `shu_bookstall_notes`。无新版档时依次查同门合练、补运、原护药／预判档。新旧档分别保存。支线原稿在本机 `独立支线归档位置` 的 `shanxia-bookstall-notes/story.json`，当前未提交。新增文字为操作提示、叙述及原件文书。[原稿来源与 SHA256](../games/shu_bookstall_notes/bookstall_source.json)
- X1 本地和远端 `main` 基线均为 `7c992c5`，从含未提交改动的工作树构建。Godot 4.7.2 导入、启动及 Web 导出通过。逐 SHA256 核验 316 个构建输入、7 个新版 HTTP 文件和 28 个既有试玩文件。Windows x86-64 的 EXE、PCK 已导出并核对 SHA256。
- 15 组状态检查共 1584 项通过，其中书铺专项 81 项。原生虚拟 Wayland 1152×720 和 960×600 分别通过 64 和 54 项检查，覆盖角色走近、两个修习路线、分装、读档与重开。旧江湖志在 1152×720 另外通过 68 项检查。证据在 `.local/qa/shu-bookstall-notes/`。
- Chrome 从同门合练版的柳知衡见闻存档续入，实际校订、读两条街上证据、完成分装，再刷新读回同一进度。旧版档逐字段一致。Windows 实机、设备听感、触控和玩家试玩待验。
- 试玩观察点为能否从两张存根推断方向，以及先去书铺再验货的时间取舍是否容易理解。

## 2026-11-29 · 同门合练

把一项后山同行修习带到同一队伍的三场交手。玩家花一时辰和八点精力，可让听岚习得换位；这一步也影响当天什么时候下山。

- 听师父点拨后上后山，能看到沈听岚并选择「与听岚合练」。同一局只结算一次。江湖志记录所学，训练回执可存读，上场能力由已完成的行动次数决定。
- 选听岚，在棋盘上点「换位」并指向相邻队友。点击前预览交换后的位置和受伤者；执行花听岚的一次出招，并让她本轮每次受击少受三点伤害。两人的普通移动额度照常。后山、石桥护药和补运均可用。
- X1 入口为 [18820/companions/](http://127.0.0.1:18820/companions/)，新包 `shu_companion_drill`。无新包存档时，继续优先读取补运档，其次读取原护药／预判档。续入只补缺失的新旗标；保存写入新内容包目录。
- 后山立绘用内置 ImageGen 按用户确认的角色设定图生成，透明素材约 158 KiB。支线原稿归档在本机 `独立支线归档位置` 的 `shanxia-companion-drill/story.json`，当前未提交。[立绘来源与 SHA256](../assets/art/tinglan/source.json) · [生成提示词](../art/prompts/tinglan-back-mountain.txt) · [原稿来源](../games/shu_companion_drill/companion_source.json)
- X1 本地和远端 `main` 基线均为 `7c992c5`，候选从含未提交改动的工作树构建。Godot 4.7.2 导入、启动和 Web 导出通过，逐 SHA256 核验 301 个输入、7 个新版 HTTP 文件与 21 个既有试玩文件。Windows x86-64 的 EXE 和 PCK 已导出且通过哈希核对。14 组状态检查共 1503 项通过，另在补运中通过 32 项路径与换位检查。
- X1 虚拟 Wayland 的 1152×720 和 960×600 各通过 66 项检查，包括师父选择、合练回执、读档、换位预判与实际减伤。Chrome 从真实补运版存档续入，走完合练和石桥换位，再刷新读回同一交割结果。日志和截图在 `.local/qa/shu-companion-drill/`。Windows 实机、触控、设备听感与玩家试玩待验。
- 试玩观察点为是否能从合练预览理解时辰与实战的取舍，以及能否通过悬停预判把桥上的攻击交给更能接招的同伴。

## 2026-11-29 · 石桥补运

把首趟撤回后的「等下一趟」做成可玩的后续，对应整合计划 P4 的返山反馈与继续养成。首次交割的路线仍可照常复命。

- 首次撤回后，交运木牌与江湖志提示返山复命。复命免费，补运从首趟撤回的下一日起开放一次。下山行动预告抵达时是否符合日期，歇息、练剑或旅途照原养成时钟推进。
- 药铺换成耐久 8 的轻篓，听岚起步更靠前，可先截势。补运胜利完成交割，再次撤回则由行栈改走官道。两种结果均花一时辰，回到原街口。江湖志保留两次结果，回听雨廊可免费补记，之后照常养成。
- 入口为 [18820/relay/](http://127.0.0.1:18820/)，内容包 `shu_bridge_relay`。点「继续」优先读新版存档，尚无新版存档时可读取校验过的 18820 原版／交手预判版检查点。续入保留原有日期、位置、回执与运行标识，仅初始化三项补运旗标。保存时另写新版内容包目录。
- 续段原稿已按支线规则归档在本机 `独立支线归档位置` 的 `shanxia-bridge-relay/story.json`，当前未提交。所有新增文字为行动提示或结果叙述。[来源与 SHA256](../games/shu_bridge_relay/relay_source.json)
- X1 本地和远端 `main` 基线均为 `7c992c5`，构建取用含未提交修改的工作树。Godot 4.7.2 导入、启动、Web 导出通过，逐 SHA256 核对 285 个输入、7 个新版 HTTP 文件及 14 个既有试玩文件。同一工程的 Windows x86-64 EXE、PCK 已导出并核对 SHA256。13 组状态检查共 1448 项通过，其中补运专项 124 项。
- X1 原生虚拟 Wayland 1152×720 与 960×600 分别通过 77 与 60 项检查，覆盖提示、跨日、两种补运结局、读档、复命与重开。Chrome 从旧版真实撤回档续入，次日截势交割，刷新读回同一结果并比对原存档。6 项浏览器断言全部通过，脚本写完证据后在退出阶段收到 SIGTERM。日志和截图在 `.local/qa/shu-bridge-relay/`。Windows 实机、触控、设备听感和玩家试玩待验。
- 试玩观察点为是否能从撤回回报找到返山复命，第二次下山前是否清楚何时开放，以及轻篓布阵能否让玩家想到用听岚截势。

## 2026-11-29 · 交手预判

打磨石桥护药与后山试剑共用的方格交手，对应整合计划 P3 的位置与目标反馈。玩家可以先看当前布局结束回合的后果，再比较想走的一步或想出的招是否能护住药篓。

- 朱格显示实际攻击覆盖。虚线标记敌方走位，点右侧某一路来势会标出攻击方向。悬停到可达落点或合法招式目标，更新路径、药篓耐久、队员损伤与本次出招伤害。移动预判能看到挡在桥心前会使药篓少受 6 点伤，同时由江砚秋挡住来势。
- 预判在临时对局副本上调用真实行动和回合规则。护送由原 EngineSession 按已有回执结算。场次、关卡数值、时辰及存档合同沿用石桥护药。原生使用同一用户目录，Web 由 [18820/tactics/](http://127.0.0.1:18820/tactics/) 接续 18820 根路径的同源存档。
- 石桥画景使用内置 ImageGen 生成的原创宋式山水候选，运行 WebP 为约 463 KiB。行走、石栏和攻击位置继续由棋盘格定义。[素材来源与 SHA256](../assets/art/shanxia_stone_bridge/source.json) · [生成提示词](../art/prompts/shanxia-stone-bridge.txt)
- X1 本地与远端 `main` 均为 `7c992c5`，候选取用带未提交修改的工作树。此版用 Godot 4.7.2 导入、启动和 Web 导出，核验 267 个构建输入及新旧各 7 个 HTTP 文件。12 组状态检查共 1324 项通过，其中预判专项 43 项。
- X1 原生虚拟 Wayland 的 960×600 和 1152×720 各 65 项检查通过，覆盖师父选择、敌方来势、预判、生效、交割、读档及重开。Chrome 1152×720 从旧版存档直接上桥，悬停查看并守住药篓，回街口后再从旧版读回同一交割快照。Windows x86-64 的 EXE 与 PCK 已导出并核对 SHA256。验收截图和日志在 `.local/qa/shu-tactical-forecast/`。
- 试玩观察点为是否能在第一次交手前找到挡路格，能否从位置和耐久预估理解护篓的代价。Windows 实机、移动触控、设备听感与玩家试玩待验证。

## 2026-11-29 · 石桥护药

从首日验货接到交运，再回听雨廊复命。在城镇选择、养成剑法与方格交手之间建立同一局可见的因果，对应整合计划 P3。

- 验货完成后，走近街右的交运木牌可以出发或暂缓。逐匾复核把药篓放在桥心，按记号分装则放到近岸石栏后。用基础站位和剑式可以守住桥心，完成相应修习会解锁穿云剑或回澜剑。
- 交割、失守或主动撤回均回到出发的街口，整个交手由 EngineSession 一次结算一时辰。已交割与交割暂缓分别记录在江湖志，返山只显示实际发生的复命行动。复命免费，只能登记一次。可在上桥前和交手结算后存读档。
- 独立包 `shu_bridge_escort`、原生用户目录和 X1 Web 入口 [18820](http://127.0.0.1:18820/)。方格规则复用后山试剑，桥上背景复用集镇路线草图，交运木牌用现有木牌组件搭建。支线原稿在本机 `独立支线归档位置` 的 `shanxia-bridge-escort/story.json`，当前未提交。[原稿版本与 SHA256](../games/shu_bridge_escort/bridge_source.json)
- X1 本地与远端 `main` 基线均为 `7c992c5`，构建使用含未提交修改的工作树。Godot 4.7.2 导入、Web 导出、260 个构建输入及 7 个 HTTP 产物逐 SHA256 核对通过。同一工程另导出 Windows x86-64 的 EXE 与 PCK 并核对文件类型与 SHA256。11 组状态检查共 1281 项通过，其中护药专项 94 项。
- X1 原生 Wayland 960×600 与 1152×720 分别通过 60 与 77 项检查，覆盖主动撤回、分装后的交割、原位读档、复命及版式。Chrome 1152×720 实走普通验货、用基础剑式守桥、保存刷新和返山复命，并另测新开局清除当前进度。日志和截图在 `.local/qa/shu-bridge-escort/`。
- 试玩验收点为是否容易找到交运木牌，是否看得懂石栏和预告格带来的差异，返山后是否能找到本次结果。Windows 实机、设备听感、实体输入与用户试玩待验。

## 2026-11-29 · 后山试剑

在养成、城镇与江湖志之外，用同一局先验证修习如何改变方格玩法。听教后登后山，从养成行动进入两回合护篓演练。玩家能切换江砚秋与沈听岚，走格、出招、看目标预览和木人的攻击格。两个回合直接略过会失守，移位挡路、截势及击退均可改变局势。

- 江砚秋练过穿云剑才可沿直线刺两格，练过回澜剑才可击退木人。沈听岚可用截势打断本回合的进攻。基础剑式和守势也可使用。
- 胜利、失守与收剑离场均在同一 EngineSession 结算一次时辰，收下回报后回到后山。演练期间按活动占用处理，存档从养成的安全阶段继续。午时验货与江湖志可在本篇章继续游玩。
- 规则取自《初次下山》归档提交 `3676093`，沿用格网、命中预览、位移与回合结算。场地、护篓参数、出招与养成连接为本轮候选，背景复用已有后山远景。[规则来源](../games/shu_sparring/sparring_source.json)
- Web 入口 [18819](http://127.0.0.1:18819/)，独立包 `shu_sparring` 和原生存档目录。试玩验收点为能否从预告格读懂威胁，以及练过的招式是否提供清楚的解法。
- 本地及远端 `main` 基线为 `7c992c5`，候选构建使用含未提交改动的工作树。Godot 4.7.2 导入及 Web 导出通过，243 个构建输入与七个 HTTP 产物逐 SHA256 核对。10 组状态检查共 1187 项通过。
- X1 虚拟 Wayland 原生 960×600 和 1152×720 各 61 项检查通过，覆盖落点预览、格宽、失守、胜利和读档。Chrome 1152×720 实走原师父选择、练回澜、击退、胜利结算与刷新后恢复原回报。日志和截图在 `.local/qa/shu-sparring/`。棋盘表现与难度待用户试玩，Windows 实机、设备听感和实体输入待验。

## 2026-11-29 · 江湖志

午时验货的线索原本散在行旅札记的最近八条行动里。本轮在听雨廊和山下集镇加入独立的个案记录，使玩家能回查所见、对照判断、继续处理或回顾结果。对应 R01、R03、R07 及整合计划 P2 的江湖志验收。

- 选择「下山进城」前会看到抵达时是否还能验货。显示取自实际行动预览与同一个窗口判定，截止仍含午时。下山、阅读和处理继续沿用原 Session 结算。
- 「江湖志」先列待查看的去处，玩家看过什么就显示什么。两条都查到才显示判断，处理后显示实际走到的分支。返山仍能查阅。旁边可随时切回原行旅札记，切换不消耗时辰。
- 新视图沿用 `shu_town_delivery`、应用用户目录和存档结构。案例展示配置单列为 [journal_ui.json](../games/shu_town_delivery/journal_ui.json)，原版本的内容指纹覆盖文件保持原字节。构建使用 Godot 4.7.2 和 Compatibility。新入口为 [18818/jianghu/](http://127.0.0.1:18818/jianghu/)。
- X1 本机及远端 `main` 基线为 `7c992c5`，试玩构建取自含未提交改动的工作树。9 组状态检查共 1138 项通过。新版七个 Web 产物逐 SHA256 核对，旧根路径的七个产物与原收据一致。
- 两种 Linux 窗口各 68 项鼠标及布局检查，验证新增八条见闻后仍保留线索、切换标签不改变存档状态、抵达午时可赴约及抵达申时会错过。Chrome 用老页面实玩写档，从新地址读回同一存档，并验证处理、返山及刷新后回查。证据在 `.local/qa/shu-town-journal/`。Windows 实机、设备听感、实体输入与用户试玩待验。
- 玩家验收点为下山前是否容易看出会不会迟到，查一条和查齐时记录是否符合所见，返山是否能立刻找到这次处理。待试玩拍板。

## 2026-11-29 · 午时验货

本轮将「今日行止」能预见的时辰用到一个实际选择。参考《侠客风云传》在养成和闲逛之间分配时间的体验，复用同一养成时钟和街坊素材，对应 R01、R03、R05、R07 及整合计划的证据与后果小案。[《侠客风云传》官方养成专题](https://wulin.fhyx.com/news/150703/45.html)

- 听雨廊的场景提示写明首日辰时至午时窗口。进镇后走近街口木牌，读到本批验收记号。罗松年手中的竹匾能核实实物上的绳结。两次阅读免费，行旅札记记下观察。
- 到苏阿禾处可花一时辰逐匾复核，留一匾等罗松年领回。理解至少一点且看过货牌和竹匾时，可当场分装并见到罗松年取回另一匾。处理结果进入札记与存档，收簿后重访回到街坊见闻。迟到仍可以走街、查看线索和返山。
- `walks.interactions.*.event_window` 可在指定日期及闭区间时辰内将一次走近互动接入既有事件图。Session 依次检查距离、阻挡、日期、时辰和已处理旗标。事件入口和证据不推进时辰，处理由选项行动一次提交，存档合同沿用。新包、场景和原生用户目录均独立，历史 Web 地址各自保留。
- 原稿已放到本机 `独立支线归档位置` 工作副本的 `shanxia-noon-delivery/story.json`，当前未提交。运行适配保留来源和 SHA256。[运行包来源](../games/shu_town_delivery/source.json)
- X1 本地及远端 `main` 基线均为 `7c992c5`。候选包含原街坊与两轮改动，工作树有未提交内容。Godot 4.7.2 导入及 Web 导出通过，220 个取用源文件与 7 个 HTTP 读回产物逐 SHA256 核对。9 组状态检查共 1128 项通过，其中午时验货专项 61 项。
- X1 原生虚拟显示在 960×600 与 1152×720 各完成 46 项鼠标及布局检查，覆盖按时交收、结算、重开、迟到与返山。Chrome 1152×720 实走听教、练剑、赶到午时、查两条线索、分装及保存刷新。日志和画面在 `.local/qa/shu-noon-delivery/`。实体输入、声音、Windows 实机与用户试玩待验证。
- 试玩验收点为比较按时到、先调息后查验、过了午时到的三种体验，观察期限是否自然、线索能否推断出选项。下一轮继续扩展培养和街坊回应的联系。

## 2026-11-29 · 今日行止

用户目标为打磨《蜀》，对标《侠客风云传》。该作官方养成专题将修习、交游和闲逛事件放在同一养成体验中。本轮先解决其中的行动取舍，对应 R01、R03、R05、R07 及已确认的有限时间方向。[《侠客风云传》官方养成专题](https://wulin.fhyx.com/news/150703/45.html)

- 实施基线为 X1 主副本 `main` 与远端 `main` 的 `7c992c5`，叠加已有街坊候选和本轮未提交改动。《初次下山》及成都、杭州行旅候选分属其他工作树，本轮适用范围为主副本的养成视图。
- 可玩路线从听雨廊出发，使用原师父互动选择、后山五剑、下山和返山。满精力的歇息显示实际恢复 0，酉时的耗时行动会标出次日卯时。接受调息后，第一剑同时预告精力 −22、剑术 +10、修为 +6，实际计入后，下一剑的预览回到普通收益。下山前可比较抵达时刻，结果页显示实际起止时辰。
- `EngineSession.available_actions(true)` 为当前可用的菜单行动附加只读 `forecast`。计算与正式结算共用属性上限、旗标加成和时钟函数。现有内容包、回执及存档合同继续适用。试玩入口为 [X1 本机 Web](http://127.0.0.1:18817/)，应用版本 `0.3.3-action-forecast`，独立浏览器来源和原生应用数据目录。
- 最终候选以 Godot 4.7.2 导入并导出 Web，源闭包 207 个文件，HTTP 读回 7 个产物并比对 SHA256。8 组共 1067 项自动检查通过。X1 虚拟 Wayland 原生渲染中，两种窗口尺寸的师徒流程各 150 项通过，960×600 街坊流程 70 项通过，覆盖鼠标点击、布局、五位街坊、返山与重置。首次在共享桌面等待截图信号超时，原生验收改在独立虚拟显示完成。
- Chrome 1152×720 通过鼠标操作检查听教选择、第一剑前后预览与回执、歇息跨日和进城抵达，保存后刷新并恢复同一城镇回执。浏览器自动化等 IndexedDB 落盘后再刷新。收据与截图在 `.local/qa/shu-action-forecast/`。Windows 实机、实体输入、设备听感与用户试玩待验证。
- 玩家验收点为先看预览再决定练剑、歇息或下山，确认结果符合预期。下一轮待该点确认后，按[整合规划](CHENGPING_INTEGRATION_PLAN.md#5-分期与验收)选择一个有时辰窗口、受既有培养影响的原创城镇事件做成小片。

## 2026-11-26 · 山下集镇「街巷相逢」

用户要求从美术资源管理器把人物加入《蜀》，按游戏风格改名。首批选用库中当天一起发布的五个《海疆》人物造型，在山下集镇给他们安排本地身份。玩家可点击全身像或名牌，复用已有寻路与到达后结算，查看一则人物见闻。见闻只产生原有的行动回报与札记，时辰和属性费用均为零。返山仍走原石阶，保留同一 EngineSession 的师徒与五剑流程。适配对应 R01、R03、R04 和 R07，角色与站位待用户试玩。

| 资产库人物 | 《蜀》人物 | 集镇身份 |
| --- | --- | --- |
| 郑芝龙 | 何守川 | 行栈掌柜 |
| 郑成功 | 罗松年 | 药材行商 |
| 郑经 | 柳知衡 | 书铺抄书人 |
| 少年郑森 | 周小满 | 递信少年 |
| 郑克塽 | 苏阿禾 | 药铺学徒 |

人物、见闻及落点在 [shu_town_residents 内容包](../games/shu_town_residents/game.json)，显示身高在 [v06 场景](../scenes/demos/cultivation_engine_v06_town_residents.tscn)。本场景使用独立包与存档目录。原资产库、原版人物 ID 和既有试玩档保留；显示名通过新包的人物表解析。街坊文本为原创环境见闻，无配音和支线。

五个发布版模型与待机来源固定在[素材清单](../assets/art/shanxia_residents/source.json)。复现时将清单所列的动作包文件去掉 `runtime/godot/` 前缀，放入临时 Godot 项目，并按 `cast.json` 的相对路径放入五个 GLB。临时 `project.godot` 设 `config_version=5`、`[rendering]` 及 `renderer/rendering_method="gl_compatibility"`。把[渲染脚本](../tools/render_town_residents.gd)放到临时项目根目录，以锁定 Godot 的图形驱动运行 `--script res://render_town_residents.gd -- /绝对输出目录`。脚本读取源资产的待机姿态，以正交相机烘焙透明 PNG 并裁去透明边距。五张 PNG 已重新烘焙并逐字节比对；游戏包读取透明图。

本机 Web 试玩[18816](http://127.0.0.1:18816/)可在 X1 打开。标准构建器以 `scenes/demos/cultivation_engine_v06_town_residents.tscn` 为入口，应用版本 `0.3.2-town-residents`，独立用户目录 `shu-cultivation-engine-town-residents`。X1 验证基线为本地和远端 `main` 的 `7c992c5`，候选带本轮未提交改动。锁定 Godot 4.7.2 导入、Web 导出及本机 HTTP 交付通过。已有城镇状态 124 项及师徒状态 207 项通过，实际原生渲染的 960×600、1152×720 各 70 项通过，覆盖点击人物和名牌、走近后显示见闻、存读档、返山、师夫对话与选择、新开局。测试以 Godot 鼠标事件注入执行。收据与截图在 `.local/qa/asset-manager-cast/`。浏览器实际操作、Windows 实机及用户试玩待验证。

## 当前执行入口：X1 P1a 最小城镇往返（2026-10-24）

按本 chat 用户决定，后续开发迁到 X1 Lite / Fedora，Mac mini 停止后续《蜀》开发并保留制作资料。原创《蜀》采用“蜀山养成＋城镇游玩”，《承平》作为城镇系统来源；有限时间取舍是玩法，战斗先采用轻量空间小队回合制。确认来源见[决定日志](DECISIONS.md)，产品约束见[SPEC](SPEC.md)。

- 本轮从 `main baseline` / `391689938173e3dc9d8d59fd6d4531a13a5c7e16` 全历史克隆至 `/home/x1-lite/games/shu`，在 `codex/x1-shu-integration-plan` 整理文档；《承平》参考基线仍为独立 `codex/vertical-slice` / `a4a6c1c`。
- X1 已有 Godot `4.7.2.stable.official.ed1daf0bf` 与匹配 Web 单线程／Linux 模板，本轮核对版本和既有来源校验；没有新安装或全局配置修改。
- P0 新内核基线入口是 `scenes/demos/cultivation_engine_v02_mentor.tscn`，包括双包、听教、五剑、复命、跨日和独立存档。F5 的旧 `DemoState` 流程单独保留；旧文档“没有存档／内核未实现”不能用于描述该基线或当前 P1a 入口。
- 规划已先以 `403a254` 提交并推送至 `origin/codex/x1-shu-integration-plan`。随后 P0 在 X1 完成导入、781 项状态检查、两尺寸原生窗口各 142 项自动检查和 85 项跨进程存档检查；Web 导出与完整 HTTP 哈希读回通过。命令、来源绑定、初次失败及边界见[P0 验证记录](X1_LITE_P0_VALIDATION.md)。
- 用户随后反馈 P0「试玩没问题」，授权 P1a 的进城与返山。P0 [18812](http://127.0.0.1:18812/) 继续保留；没有用用户笼统认可补签浏览器专项、物理键鼠或设备听感证据。
- P0 仅修正语音测试退出清理的两行时序，没有修改游戏规则、剧情、运行库或素材；初次试玩交付时修正与验收文档保留在本地，用户随后明确授权将它们一并提交推送到当前分支。
- P1a 新包 `shu_town_return` 复用原内核与 11 个师徒／五剑行动，增加听雨廊下山进城、免费环顾街口和返山回廊。旅行每程暂定 1 时辰、不扣精力，零精力可返山；新入口、用户目录和存档独立，P0 JSON 未改。941 项状态、两尺寸合计 240 项原生窗口检查和 81 项跨进程存档检查通过；导入／Web 导出／7 文件 HTTP 完整读回通过，提供原生窗口与 [18813 本机试玩](http://127.0.0.1:18813/)。浏览器实际操作与设备听感未验收，最终证据见[P1a 切片](P1A_TOWN_RETURN_SLICE.md)。
- 本片仅新内容数据、原创路线示意与字体补字，运行库 digest 与 P0 相同；构建器补齐新入口的已有来源文件。初次交付后用户追加授权 P1a 提交推送，并新开任务实际接入承平。P1b 自由行走与人物／出口热点尚未实现，执行起点见[新任务交接](CHENGPING_P1B_HANDOFF.md)。

历史 D01、三日 M1／M2 与 E1 的阶段记录保留；已有能力不重做，缺项按当前源码核对。后续每片仍交付可玩结果，由用户试玩调整；本次规划不把后续阶段写成已实现或已验收。

## 2026-10-24：合并归档与 X1 Lite 接手

用户授权将本地快照 bf2afa5 合入远端 main，保留 PR #12 等远端已有历史；后续开发以远端 main 为准。隔离工作树只解决文档／技能／素材清单冲突，原 Mac main 与本机制作资料保持。新增加 [X1 Lite 交接](X1_LITE_HANDOFF.md)，明确最新养成入口、固定引擎、双包／存档试玩，以及仍在 Mac 的源工程与未验证平台边界。合并内容和推送结果以最终 Git 提交及远端引用为准；下文未提交／未发布等描述保留为各历史轮次的状态。

## 2026-10-24：有声师徒与五剑养成整合

用户要求完成听教→练剑→复命与内容包接入。新增 `shu_mentor_loop`、独立目录／用户数据与8812入口；原九句复用，复命新增百炼五句96字，PCM一致的规范WAV，原始输出和来源保留。运行时只读本地音频。室内沿用2D、后山沿用已认可五套模型帧；剧情、配音绑定、触发条件与完成旗标均在内容包，内核没有人物／故事ID分支。

当前状态检查781项0失败；新完整UI两尺寸各142项／11图，旧Tea142项／10图、五剑277项／20图，共703项／52图0失败，接受的检查均退出0、未见资源残留。最终772码点字库、148项源文件绑定和Web导出通过，无脚本／资源警告错误；实际Web已走通听教、练剑结算后保存刷新续玩、回廊复命、歇息跨日后再次保存刷新续玩，以及溪亭包独立行动与存档，控制台空，已留在新局。详见[本片记录](CULTIVATION_ENGINE_MENTOR_LOOP.md)。原A/B插件退出缺陷、Windows实机、长期运行和新台词听感分别保留为未验收，不用本片正常退出替代其结论。

过程保留首次GUI按帧等待过短／数值预期错误、旧鼠标回归的跨帧手势、截图相位漂移与静止画面等待失败。仅修复验收时序；旧五剑出剑截图和忙碌按钮检查短暂固定表现时钟，恢复后真实播放至中性收势。新整合UI正常播放，不用该暂停代替完整动作验收。新截图脚本明确请求绘制；仅结束了已核对的自有挂起QA进程，没有停止旧预览。源JSON与旧预览保持，未提交、推送或公开发布。

## 2026-10-23：《慢半步》桌案构图反馈

用户指出桌案悬空。现有素材为无桌腿前景条幅，本次将桌沿放到画面下缘，师徒和师傅点击区同步下移，保留原画比例及桌面接触关系。只修改独立试样视图，没有新增美术／云端调用或改剧情、结算与存档。960×600实际画面及鼠标流程重测56项／四图／0失败；Web重新导出成功，原生资源残留的既有局限保持。新构图供用户继续试玩，详细记录见[桌案反馈修订](MENTOR_VOICE_SCENE.md#桌案悬空反馈修订)。

## 2026-10-23：《慢半步》有声师徒情节

用户授权制作具体师徒情节验证。新增九句原创对白与调息／自行练剑两分支，原稿归档 `trunk/mentor-slow-half-step.json`。听雨廊与师徒统一2D；仅人物对白使用预制百炼音频，江砚秋沿用获认可的longanyang配置，叶知闲使用longlaobo_v3长者候选，任务／系统／选择消耗／结算保持文字。运行时没有云端调用；九次生成170字、两条分支音频共约45秒，运行WAV仅重写流式容器头，逐段PCM与原始输出一致。

独立试玩为[《慢半步》8811](http://127.0.0.1:8811/)，独立用户目录与每工具SaveStore，不覆盖8809及旧养成包。沿用唯一Session结算，调息−8精力／一时辰／理解+1，下次修习额外6修为。两工具100项功能断言通过；A原生两尺寸各56项／四图。真实Web验证调息→修习→结算→存档刷新续玩。发现B原生对话层阻挡语音按钮后，将该按钮单独放到高层CanvasLayer，实际鼠标开关已复查；B自行练剑的两句回应→结算→返回→保存也完成，不扣资源／时辰。控制台警告／错误为空，两侧保存新局后停在A待开始。最终1036项来源绑定、26项原核心／旧包、音频和台词副本、632码点覆盖一致。

最终Web导出成功且无脚本／资源错误，退出有两个ObjectDB残留。功能断言完成后的原生关闭仍signal11／134，A画面测试退出0但有资源残留，未接受桌面稳定性。先前失败候选保留；新台词听感、Windows与长期运行待验收，用户试听认可与文件／功能检查分开。详见[本轮情节与验收](MENTOR_VOICE_SCENE.md)，没有Git提交或公开发布。

## 2026-10-23 人物对白配音试听准备

产品边界已确认：作者编写的角色对白可使用百炼生成的预制配音，原文字幕始终可见；任务目标、选项文字与消耗标签、结算回执及系统消息保持文字。角色对白即使谈到机制或数字，仍按角色说话处理。配音文件先离线暂存。

Root 已用既有对白生成两段试听：叶知闲使用 `longtian_v3`、语速 0.92，江砚秋使用 `longyingxun_v3`、语速 1.0；百炼 CLI 2.5.1 与技能／npm 当前版本一致，返回模型为 `cosyvoice-v3-flash`，返回音色与请求一致。没有安装／升级、改全局配置、克隆或额外 ASR。原文、逐段 WAV、SHA256、请求／返回非敏感字段与解码检查保存在 `.local/qa/dialogue-voice-audition-20261023/`，不保存临时音频下载地址或密钥。

两段文件可完整解码；这属于文件检查，实际听感与声线选择待用户试听。当前未接入游戏运行时或重建 Web，8809 仍为上一轮 2D 人物试样；后续按试听反馈绑定角色音频，再检查继续／跳过／退出／切换时的播放与停止。历史听雨廊环境声音与剧情工具对照试样各自保持原范围。

首轮试听反馈后，使用同样原文生成 v2：叶知闲改为 `longlaobo_v3`（语速 0.96），江砚秋改为 `longyichen_v3`（语速 1.0）；[百炼官方音色表](https://help.aliyun.com/zh/model-studio/cosyvoice-voice-list)将两者分别列为长者男声与洒脱青年男声，均属于原 `cosyvoice-v3-flash` 模型支持的预置音色，不使用音高后处理或声音克隆。实际返回模型、音色一致，两段完整解码通过；旧片段保留，新文件、原文、清单与检查记录位于 `.local/qa/dialogue-voice-audition-20261023/v2/`。声音是否符合人物仍待用户试听，Web 未变。

江砚秋 v2 再收到「太像播音或表演腔，想要自然说话」反馈。第三轮仅为江砚秋生成一段同文试听，采用同模型的 `longanyang`、语速 1.0，按官方支持格式请求「你正在进行闲聊互动，你说话的情感是neutral。」前两版请求未包含风格指令；v3 的 CLI 返回模型和音色符合请求，但没有回显 instruction，记录为已请求、未单独回显，实际效果仍以试听为准。新原文、WAV、缓存键及完整解码检查保存在 `.local/qa/dialogue-voice-audition-20261023/v3/`；保留此前候选，叶知闲不重新生成，也不推定其已获认可。未做 ASR、克隆、Web 重建或运行时接入。

用户随后对江砚秋 v3 回复「不错」，本轮已同步 SPEC、决定日志及 v3 清单中的声线认可状态，固定后续制作配置。没有新云端调用或游戏构建；当前 8809 仍是未接语音的 2D 对照试样，叶知闲声线保留为待确认候选。

## 2026-10-23：人物视觉统一反馈

用户确认室内养成／对白统一使用 2D，3D 人物模型只用于练武／战斗等动作场景。听雨廊 A/B 试样将江砚秋的模型待机帧替换为 `assets/art/v2/jiang-yanqiu-v2.png`，与叶知闲使用同系列 2D 原画；独立构建不再携带未使用的练剑图集。对白、唯一 Session、存档格式和五套剑法保持。SPEC 与决定日志已同步；本轮画面与 Web 验证追记于[试样记录](DIALOGUE_TOOLS_LAB.md)，上一轮原生断言与退出限制仍属于各自原候选。

## 2026-10-23：剧情工具对照试样

按用户“先试样，看demo再推荐”制作独立8809：同一师徒口诀分别由固定Dialogue Manager v4.1.0与Dialogic 2.0-alpha-20真实解析／运行。共用未改的养成Session、纸面／原生时间线两种呈现；接受后92精力／辰时，修习70精力／18修为／午时，两工具分别存档。真实Web完成两侧对白与结算；分别保存刷新，恢复A的70／18／午时与B休息后的100／18／申时，控制台空。已恢复两侧新局，A页保留供试玩，尚未推荐正式工具。

候选原生交互断言通过（A两尺寸各56项、B各27项，各4张截图）；退出仍有ObjectDB/resource残留，B还发生signal11，不能视为原生稳定性通过。Web导出使用官方插件钩子并排除未使用C#伙伴场景；原始对白被导入替换的问题以构建时逐字节相同文本副本解决。最终导出无脚本／资源错误，编辑器退出仍有2个ObjectDB残留。源／stage 1024项及原核心／旧包26项基线保持，约47MiB本机Web包；来源、容量处理、失败候选及详细门槛见[试样记录](DIALOGUE_TOOLS_LAB.md)。Windows、声音、长时和通用制作工作台未验收，无Git或公开发布。

## 2026-10-23：养成引擎v0.2物件支线第二片

用户认可8807并同意先迁移《两盏茶》开篇委托与双杯调查。已增加可选quests、场景objects、免费直接查看、每杯一次行为、阶段／整条返回门禁和安全阶段存档，原14字段状态由Session唯一结算；旧正式完整Tea、五剑素材和8805–8807构建保持。新本机试玩8808已保存听雨廊新局，点《归剑问天》开始。

最终同源515项状态0失败（184基础＋179五剑＋152支线）；支线两尺寸各142项／10张、原五剑两尺寸各277项／20张，合计838项／60张／0失败。Godot导入／Web导出无警告／错误，107个消费文件绑定最终stage；731码点字库覆盖通过。真实浏览器验证1/2与2/2两种进度、一次修补／询问、支线休息、保存后刷新保留数值／时辰／物件／阶段；最终新导航控制台空。自动／原生／浏览器与用户认可分别记录，当前新版本仍待用户试玩，Windows／听感／长期未验证。

过程中的类型与确认面板、浮层按下时抢先重建，以及QA按钮生命周期／单杯保存顺序／间歇输入问题均保留失败候选后修正。独立审查的旗标写入与进出回执一致性已补负例。开发卷仅对无占用旧候选做相同字节APFS克隆回收，恢复容量门槛后构建；浏览器首次刷新遇预览大包ENOBUFS，限定修复8808流式传输并完整HTTP哈希读回，之后刷新成功。来源、现有完整stage与校验收据见[物件切片](CULTIVATION_ENGINE_V02_TEA_SLICE.md)。没有新原稿、美术生成、云端费用、依赖安装、Git或公开发布。

当前制作方法入口：[Shu fixed-scene production method](SCENE_REUSE_HANDOFF.md)。2026-10-07用户同意将听雨廊经验沉淀为两份scene/ambient skills v1.1及[听雨廊复用案例](../.agents/skills/game-painted-scene-build/references/tingyu-corridor.md)。共用模块与场景适配分开，新场景按实际构图、能力点与玩家目标选效果；已有v1方法和Git记录留作历史，实时分支状态需另行核对。

人物离线图像动作入口：[制作方法 v1](IMAGE_MOTION_PRODUCTION_METHOD.md)、[game-image-motion-build](../.agents/skills/game-image-motion-build/SKILL.md) 与[单招式任务卡](../.agents/skills/game-image-motion-build/references/shot-brief-template.md)。当前后山单式 v4 已获用户认可，工具通用化与多招式产量仍按独立门槛验证。

以下为截至2026-10-11的历史阶段资料；当前执行入口见本页顶部。产品要求以 [SPEC.md](SPEC.md) 为准。

## 历史切片状态（2026-10-07）

听雨廊 P0–P2 本地实现已接入，包括四个局部合成角色姿态；Godot 原生预览检查了自然眨眼、Static 冻结／恢复、修炼、休息、倾听、点拨、重置与 960×600 休息画面。新 Web 与 Windows 包均导出成功；Web 实际鼠标行动流程、键盘天气／动静切换已复核，控制台无警告／错误。Windows 实机、设备听感和用户试玩仍待完成。此前 610 秒久留与混音录音属于新姿态 PNG 集成前的历史证据，不代表当前候选已完成相同长测或听感验收。详见[听雨廊完整记录](TINGYU_COMPLETE_SLICE.md)。

### 当前反馈修订：香炉（2026-10-07）

用户指出香炉比例不对并要求冒烟。本地修正原桌面拉伸带来的香炉压扁：原图运行时独立采样、原落脚点、84×84 场景局部布局，加入从炉盖上方升起并淡散的细烟。复用既有环境时钟、风与 Static；用户在新版试玩后回复「很好」，认可本轮比例与细烟，保留当前版本。实际画面记录及最新启动日志见 [香炉切片](TINGYU_INCENSE_SLICE.md)。上一轮 Web／Windows 包未包含这次修订。

### 当前反馈修订：猫常来与桌面走动（2026-10-07）

用户要求更常出现和更多姿态。新增一张同身份水彩六姿态参考图，原样透明 PNG 接入；沿用原八姿态与摸猫，并在右侧空桌面增加短路径，收窄等待、延长停留。本地实现与实际原生渲染检查完成：约6.2秒自然出现，新六姿态、左右走动、Busy站定、Static冻结／恢复、小雨、摸猫回调、Tea离场与重置均已查看；原生鼠标点击、长期密度与用户试玩仍待完成。旧 Web／Windows 包未包含此次修订。见 [猫走动切片](TINGYU_CAT_DESK_SLICE.md)。

### 当前反馈修订：摸猫手形光标（2026-10-07）

按D052新增原创透明SVG手形光标，仅听雨廊可摸猫热点使用；走动热点沿用，Busy／Static禁用时恢复箭头，其他按钮保持原指针。制作记录见[猫走动切片](TINGYU_CAT_DESK_SLICE.md)，Godot4.7.2导入与实际原生加载／释放预览已通过，40×40素材和专用形状正确注册，预览无运行错误；用户反馈首版像举手后，当前换成掌心向下、并拢轻弯手指的v2，热点对齐指尖；导入与原生预览已检查，实际悬停手感待用户试玩。

### 制作方法更新：动态场景复用 v1.1（2026-10-07）

用户同意更新现有`game-painted-scene-build`与`game-ambient-life-build`，并新增一个共用听雨廊案例。入口保存选效果、协调注意力／声音、Static接续、姿态接触点／热点等方法；案例保存实际配置与源码入口、踩坑说明和新场景交接清单。纠正已有“听雨廊尚未复用”的当前入口描述，保留历史版本状态和平台证据限制。具体制作数据仍归场景，不将本轮猫频率、手形、坐标或香炉遮罩升级为全项目标准。

本轮只整理skill与文档；两份skill的skill-creator frontmatter检查均通过，8份相关文档的210个本地链接全部存在，新案例resident段落锚点及11个效果配置键已核对，`git diff --check`通过。没有运行游戏构建或测试；这些文档检查不替代新场景的真实制作／试玩。不新增addon／素材／全局安装，也未commit或push。下一使用点：新场景按案例填写背景图层、实际落点／路径、宿主状态来源、选定效果与可观察的试玩目标。

## 环境与当前入口（D01-weather3 历史快照）

- 来源： main。初始空仓库，文档基准提交为 3fe203f55f555505fa5fd6159d8bf1c29bc17e81。
- Windows 主开发目录：C:\Users\guoqi\GameDev\projects\shu。运行与构建使用仓库相对路径；其他机器使用独立 checkout。
- D01 锁定 Godot **4.7.2.stable.official.ed1daf0bf**，匹配导出模板 **4.7.2.stable**。复用本机既有安装；没有升级全局工具。
- GDScript、Compatibility 渲染、1440×900 设计画布、等比缩放；D01-weather3 是听雨廊环境动态历史起点；当前完整候选状态见本页上方；Windows 默认最大化；Web 单线程导出。启动／导出／养成检查见 [README.md](../README.md)。
- 本机 Git 身份与 CLI 登录仍未配置；通过已连接 远端仓库 保存原子提交，再校验并同步同一内容。未修改全局 Git 身份或认证。

| 检查项目 | D01-weather3 历史状态 |
| --- | --- |
| 场景导入／主场景启动 | PASS：导入与启动无脚本错误。 |
| 状态自动检查 | PASS：14 项养成检查；另有 8 项天气检查，覆盖循环范围、静态停用、对白／属性保持与双时钟独立。 |
| Web 构建／启动 | PASS：单线程模板导出，本机 HTTP 服务启动，浏览器加载实际画面。 |
| Web 真实 UI 试玩 | PASS：Codex 内置浏览器在 1152×720 完成修炼 → 点击师傅 → 天气切换 → 口诀 → 继续／加成修炼 → 休息跨日 → 重置；960×600 检查布局与 4／5 天气快捷键。 |
| Windows 构建／启动 | PASS：本版 x86_64 导出包实际启动，AMD Radeon 780M 的 OpenGL Compatibility 初始化，退出码 0，无脚本错误；本版未复测原生鼠标流程。测试使用 Dummy 音频驱动，音频未实现。 |
| Chrome／Edge | 本天气版未复测；不以旧版记录代替当前版本验证。 |
| 用户试玩／排版反馈 | 整体美术风格已获认可；天气强度、具体图层、布局与数值待本轮试玩拍板。 |
| 实际渲染／遮挡 | PASS：静态／云／风／雨截图与真实帧序列；雨开关差异仅在廊外窗口内，人物／桌案实心区域及状态／对白区没有雨线。 |
| 手机／音频／存档／WSL／Linux／Steam Deck | 未验证或未实现，本轮不声称支持。 |

开发产物位于 `.local/build/windows` 与 `.local/build/web`；HTTP 服务仅监听 127.0.0.1，默认 8765 端口。该地址只在运行服务的电脑上可用，尚未公开部署。

## 每轮协作

1. **Codex 定一个小切片**：写清本轮目标、对应需求、玩家能看到的结果和验收点；将新设计标为提案。每轮优先只解决一个玩法或布局问题。
2. **Codex 实现并交付**：提供本次可玩入口、对应 commit、短试玩步骤、已验证结果和已知问题。布局与玩法数据分开，便于 Codex 根据试玩反馈调整排版。
3. **用户试玩拍板**：通过截图标注、文字反馈或参考图说明希望怎样改变、哪些部分保留，并对玩法、布局和方向拍板。
4. **Codex 修订**：先检查现有修改，保留用户内容；按反馈调整玩法与排版，复查受影响流程。用户认可的结果才记录为确认。
5. **Codex 复盘与计划**：更新本文件的当前切片状态与下一个验收点；新产品决定写入决定日志并同步规格。用户仍在调整的部分不作为扩大内容量的依据。

普通、已授权的切片修订持续推进，不重复索要确认。引擎迁移、核心玩法或角色方向变更先给具体方案；购买素材、公开发布或其他超出当次任务的操作需有相应授权。

### 反馈与复盘模板

每轮在本文件下方追加短记录即可，无需另建管理系统。

- Demo／commit：
- 试玩步骤与设备／浏览器：
- 用户希望调整：位置、比例、字体、色彩、人物表现或交互：
- 用户希望保留：
- 发现的问题及复现步骤：
- Codex 修订与验证结果：
- 决定状态：提案／待用户评审／用户确认；相关决定编号：
- 下一切片与验收点：

## D01：听雨廊首课（已实现，待用户验收）

对应 R01、R03、R04、R05、R07、R08。目标是让用户在约 5 分钟内判断构图与基本养成节奏。以下为 demo 提案，不是完整玩法的定稿。

**范围**：一个固定听雨廊背景；江砚秋与叶知闲；时间、精力、修炼进度三个最小状态；「修炼」「请教师傅」「休息」三个行动；短小原创师傅对话与一个选择；结果反馈与重置。

**玩家可观察的验收点**：

- 打开 Web 入口能看见完整养成场景、状态面板与对话区，主角和师傅均在此画面内。
- 修炼推进时间、消耗精力、增加修炼进度；效果立即可见，精力不足时给出可理解的提示。
- 请教师傅在原场景开启短对话，选择后得到明确反馈并返回行动状态；操作不能重复结算。
- 休息推进时间并恢复精力；重置能回到已知初始状态，便于反复评审。
- 在 Windows 的 Edge／Chrome 中实际操作上述循环；复查窗口缩放后对话和操作区是否被遮挡，记录所用窗口尺寸。
- 从同一 Godot 工程导出 Windows 原生版本，启动并实际操作同一循环；分别记录 Web 与 Windows 的构建、启动和试玩结果。
- 用户提出一次排版调整后，Codex 能改人物位置、面板比例或字体，无需重写行动规则。

当前不实现长篇剧情、完整战斗、地图漫游、多人、账号服务或 Steam 集成；这是分阶段安排，后续是否需要以产品讨论为准。

**最小复用边界**：场景展示／布局参数、人物与对话资料、状态与行动结算分开。只有第二个用例实际出现时才抽取共用模块；数值先用小型数据表，不建内容编辑器。

## D01 时期扩展路线图（历史）

以下状态保留原时点；双包、存档与五剑等后续成果见当前页顶部及运行库记录，不能据此从 D02／D03 重新开始。

| 阶段 | 当前状态 | 具体交付 | 扩大前的条件 |
| --- | --- | --- | --- |
| D00 文档接入 | 已完成 | 规格、决定日志、工作约定与首切片计划。 | 文档保存并核对。 |
| D01 首场景 | 已实现／待用户验收 | 用已确认的 Godot／GDScript 实现上述循环，验证 Web 与 Windows 两种运行版本，供用户试玩拍板。 | 两种版本分别通过核心流程，用户认可场景构图与交互。 |
| D02 验证复用 | 未开始 | 沿用同一场景加入余观涛的一段原创互动及第二项养成活动；检验人物、对话与行动的复用。 | 新人物／活动无需复制整套界面，用户确认节奏与表现。 |
| D03 Web 小样 | 未开始 | 简单短期目标、少量事件、版本化本地存档／读取／重置，形成约 10 分钟内容；同场景加入必要的生活养成活动。 | 重开与读取一致；用户确认内容量；核心背景／角色美术及来源记录齐备。 |
| D04 Web 首发准备 | 未开始／范围待定 | 确认首发范围，补浏览器兼容、加载／存档异常处理、素材许可与发布说明。 | 用户确认范围与质量，有明确发布授权，实际验证发布版本。 |
| D05 Steam 准备 | 未开始／范围待定 | 沿用 Godot 桌面导出，按需接入 Steam 功能，验证输入、窗口适配、存档与发布包。 | Web 核心稳定，另行确认 Steam 工作范围与发布授权。 |

每轮更新状态与条件，不用长期计划替代可玩的切片。遇到性能、存档或内容维护问题，先记录实际现象，再提出规模扩展方案。

## 已确认技术方案

2026-10-04：用户确认 **Godot 4 稳定版 + GDScript**，选择时考虑后续 Steam。D01 已锁定 Godot 4.7.2 stable 与匹配导出模板，工程沿用该方案。

- D01 已使用 Compatibility 渲染模式与单线程 Web 导出，并检查浏览器加载与窗口适配；加入音效后再验证音频兼容。[Godot Web 导出说明](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)
- 固定背景、Q 版人物、状态面板与对话统一使用 Godot 场景和控件；玩法、人物／对话数据与布局分开维护。
- 同一工程分别生成 Web 试玩版与 Windows 原生版，持续检验两端核心流程；[Windows 导出说明](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html)。
- 后续存档数据采用明确版本，分别验证浏览器持久化和桌面文件读写；不能将一端成功当作另一端已验证。
- Steam 成就、云存档等在桌面阶段按需接入，平台功能与核心玩法分开；首个 demo 保持短小范围。

## 素材建议的时机

以下素材来源仍为候选，尚未导入：

| 候选 | 何时有帮助／本项目判断 |
| --- | --- |
| [Kenney 素材目录](https://kenney.nl/assets) | 有 UI、2D 与音频分类，可在占位按钮／提示音需要时筛选；是否符合宋式审美要逐项评审，不能替代已确认的美术方向。 |
| [OpenGameArt](https://opengameart.org/content/faq) | 需要基础音效或其他占位素材时查找。官方 FAQ 要求遵循每份素材的许可与署名条件，不能把整站当作统一授权。 |

用户现已授权按概念图打磨美术。D01-art2 用内置 imagegen 分层生成首场景的背景、两位人物、桌案与纸木面板；参考原图原样归档，PNG 图层分别保存且记录生成提示与 SHA256。用户已认可整体风格，并授权首轮环境动态；下一步先收天气强度与构图反馈，再补少量人物表情与微动；其他七位人物与地图在实际切片需要时制作。未购买素材。

素材一旦导入，放入项目 assets/ 或 vendor/，同时记录来源、作者、版本、许可／署名要求、改动与 SHA256；需要的素材随项目管理或有可复现获取步骤。运行不能依赖本机素材库的绝对路径。验证截图、日志、缓存放被忽略的 .local/；版本化发布产物与开发材料分开。

## 本轮复盘

- 2026-10-04：检查空仓库与参考截图；按用户重述记录 R01–R07；用户授权命名后补定人物姓名。
- 初始轮交付：文档与开发流程，随后实现 D01；正式美术与公开发布尚未进行。
- 技术决定：用户已确认 Godot 4 稳定版 + GDScript；D01 锁定 4.7.2 stable。
- 当前切片：D01-weather3 已交付，风格方向已确认，具体环境动态等待用户试玩拍板；先按反馈修订，再推进 D02。

### D01 占位版交付记录（2026-10-04，历史）

- Demo：问心院首课，版本 0.1.0-demo1；提交见本记录的 Git 历史。
- 可玩内容：顾青岚修炼（精力 -22／修为 +12／两时辰）；陆松风两项原创对话选择；吐纳点拨使下一次修炼额外 +6；休息最多恢复 34；修为达到 60 完成首课；一键重置。
- UI 实测序列：100 精力／0 修为 → 修炼 78／12 → 口诀选择 70／12、领悟 1 → 继续后修炼 48／30 → 休息 82／30、次日卯时 → 重置 100／0、首日卯时。Windows 与 Web 分别操作。
- 原创 SVG 背景与人物由 `tools/make_art.py` 生成；只用于构图试玩。Noto Sans SC 字库按当前 309 个码点子集化并重命名为 Shu Demo Sans，记录 OFL、原始来源和 SHA256；新增对白时需扩充字库。引擎与第三方署名由当前 Godot 内置许可信息导出，随试玩包提供。
- 已修问题：高缩放屏幕的初始桌面窗口太小，改为默认最大化；同一等比布局保留完整面板和对白区。
- 已知范围：没有存档、音效或地图／战斗；刷新后重开。Web 初次载入需要下载引擎文件；桌面窗口优先，手机竖屏未设计。
- 用户反馈：尚未收到。验收重点为人物大小／位置、面板和字体、对话选择、修炼与休息节奏。
- 下一步：先修订 D01；用户认可后 D02 加入余观涛原创互动和第二项养成活动，检验复用；构图稳定后再建议正式分层背景、人物表情与简单动画素材。

### D01-art2 美术修订（2026-10-04）

- 版本：0.1.1-art2；工作标题「蜀山行记 · 听雨廊」。人物名单已按用户确认替换为概念图九人，当前出场江砚秋与叶知闲；姓名表、按钮、说话人和对白称呼一致。
- 画面：分层的中国画听雨廊、透明 Q 版师徒、前景桌案、木铜框／宣纸面板与宋体字库；上方状态、中部师徒、下方对白和行动。旧 SVG 占位稿保留。
- 来源：[三张用户原图](concepts/README.md)逐字节归档；运行图层及提示见 `assets/art/v2/source.json`，字体来源／OFL／校验值见 `assets/fonts/source-serif.json`。环境提示保存为明确标注的重构摘要，其余为完整生成提示。
- 实测：100／0 → 修炼 78／12 → 口诀 70／12、领悟 1 → 继续与修炼 48／30、点拨消耗 → 休息 82／30、第二日卯时 → 重置 100／0。14 项状态检查 PASS；两端构建 PASS；Web 实际交互与较小窗口通过，Windows 启动通过，原生鼠标流程待复测。
- 修正：选择按钮隐藏时底板一同隐藏；姓名牌与长标题不被框边裁切；结果文字与禁用状态保留纸木风格。
- 状态：美术质量与构图等待用户试玩拍板；未把这轮生成图视为用户验收或最终发行素材。
- 下一步：先按用户反馈微调构图／色调／人物大小；通过后为当前两人各补少量表情、呼吸与香烟微动，再在 D02 加入余观涛一段原创互动及第二项行动。判断复用成功后，再扩第二场景与其余人物，不先批量铺地图或长剧情。

### D01-weather3 环境动态（2026-10-04）

- 版本：0.1.2-weather3；对应 R09、D017／D018。用户认可整体风格并同意先做动态演示；动态强度与具体素材等待试玩验收。
- 呈现：约 30 秒薄云过境 → 微风拂竹 → 山间小雨 → 雨歇云散循环；保留纸木面板与师徒构图，局部竹叶、云影、远山雾气、廊外雨线和檐下滴水分别控制。
- 试玩：右上「静态对比」暂停环境并还原原图材质，再点「开启动态」恢复原阶段；「切换天气」快速预览下一阶段。键盘 4／5 同步可用。天气时钟独立于养成回合，读取对白时继续，开关不改变精力、修为、时辰或对话。
- 美术：清除原背景前景竹叶，另存透明竹叶图层供局部变形；两张生成 PNG 原样保存，提示、引用文件与 SHA256 见 `assets/art/weather3/source.json`。原概念图与 art2 图层校验仍通过。字体扩到当前 379 码点，新增天气字样无缺字。
- 实现：Compatibility 下使用 3 个局部雨线着色层、2 个局部薄雾层、竹叶／竹影图层与美术专用光影材质；复用一张 128×128 噪声纹理，天气参数约 30 Hz 更新。纸面和文字不参与光影。静态时恢复原材质、隐藏风雨／薄雾并停止天气更新。
- 渲染验证：使用真实 1152×720 Compatibility 渲染捕获静态、云、风、雨及 24 帧短序列。固定同一天气时刻比较雨开／关，1239 个可见差异像素均在廊外开口中；人物和桌案高不透明区域没有雨线，状态／对白区无差异。风与雨的不同时间帧均实际变化。
- 本机开销：AMD Radeon 780M，截图编码后的监控数据预热，再各取 120 帧；静态／小雨绘制批次 55／61，处理均值 32.07／32.54 ms，单次天气参数更新约 0.103 ms。这是同机有限抽样，包含当前运行与同步开销，不当作跨设备、GPU 总耗时或 60 fps 保证；更低配置和完整 Web 帧率基准待后续验证。
- 流程验证：14 项状态检查与 8 项天气检查 PASS。Web 实测精力／修为 100／0 → 78／12 → 口诀 70／12、领悟 1 → 加成修炼 48／30 → 休息 82／30、第二日卯时 → 重置 100／0；对白期间静态／动态切换保持选择。两端构建 PASS，Windows 导出包启动／退出 PASS；原生鼠标流程本轮未复测。
- 当前范围：雨线为轻量局部着色效果；没有加入战斗、地图、音效、存档或新人物内容。Windows／Web 都沿用同一工程，Steam、低配和手机仍另行验证。
- 下一验收点：用户判断风雨是否太强、竹叶位置是否合适、云影与雾是否过白／过暗；Codex 根据反馈调 `weather.json` 与局部着色参数。通过后再补人物表情和呼吸／香烟微动，然后 D02 引入余观涛与第二行动验证复用。

天气实现依据：[Godot 2D 着色说明](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/canvas_item_shader.html)。技术参数与分层是本轮实现选择，并非新的产品定稿。


### 养成模式 skill 收尾与 tea 新 chat 交接（2026-10-04）

- 交付：仓库级 `game-cultivation-build` 0.1.0、活动/事件/tea 阶段样例、标准库包检查脚本、工具包设计与交接 prompt。
- 复核：修正文书确认接口与失败分支的占用规则；格式、引用、示例图及茶杯复用/原稿校验通过，检查工具能拒绝悬空边、循环和白名单外行动。证据见 [检查记录](CULTIVATION_MODE_CHECKS.md)。
- 状态：制作 skill 可按仓库文件读取；运行模块与 EditorPlugin 尚未实现。没有修改 D01 游戏代码/素材，没有全局安装或更换引擎；本轮不进行游戏构建或新的平台验收。
- 下一切片：用户决定在新 chat 开始 tea。按 [交接说明](TEA_HANDOFF.md) 先做 A/B（归剑委托与两杯调查），形成进入/调查/退出后继续养成的闭环，再由用户试玩拍板。原路线图 D02 余观涛用例仍保留待后续安排，不作为开始 tea 的前置。
- 保真与归档：沿用原稿信息顺序和结局，同一茶杯 ID 前后复用；历史 `story/sub/tea` 不迁移，新支线仍遵守 `独立支线归档位置` 归档规则。完整 tea、存档、音频与后续美术按实际阶段再实现和验证。

### TEA-AB（2026-10-05）

- 当前版本 0.1.3-tea-ab：A/B 委托、固定剑坪、独立两杯点击/确认与返回养成已实现。继承 D01-weather3；未安装养成 addon、未扩展完整剧情引擎。
- UI/游戏数据分离；会话/阅读令牌在宿主状态校验，普通取消保留确认线索，重置/重开清空；支线调查独立于养成时辰及天气时钟。
- 新背景/透明杯用内置 imagegen，普通旧剑用配置 Qwen。精确提示与引用在 art/prompts、候选 art/work、选定图层 assets/art/tea；approved 是制作选用，用户验收待反馈。原始生成图未做破坏编辑，杯体通过 AtlasTexture 加透明边距。
- 构建/启动/自动回归/Web 真实点击与窗口缩放记录见 [TEA_VALIDATION](TEA_VALIDATION.md)。Windows 实际启动通过，原生鼠标工具授权等待超时，因此原生试玩未验证。
- 没有存档或音效；初始制作阶段未提交/推送，后续发布与源码归档见下节。保留本机原有 game-art/AGENTS/忽略规则未提交修改。
- 归档：本轮只有原稿既有文字的运行快照，没有新剧情稿；独立支线归档位置 无法访问，下一次新稿先恢复指定归档入口。
- 下一唯一验收点：用户试玩 A/B，判断委托与传闻的语气、两杯尺寸/热点、确认步骤和返回养成节奏。Codex 按反馈修订，获得验收后再拟阶段 C 的最小切片；保留顾青萝/谢长安人物选择、原稿揭示顺序和同一杯 ID。

### public playtest hosting 在线试玩（客户端日期 2026-10-04）

用户完成 远端仓库 登录后继续发布；0.1.3-tea-ab 已上线  repository.io/shu/ 。仅将 Web 导出提交到独立 playtest publishing branch 分支，主源码工作树与已有配置仍未提交。Pages 部署及公网两杯确认、返回修炼/休息已验证；详见 TEA_VALIDATION 的发布记录。下一步仍由用户试玩拍板 A/B，未据此开始阶段 C。

### 源码归档与在线更新（客户端日期 2026-10-04）

用户确认「提交源码 → 推送 远端仓库 → 更新在线试玩」。本次聚焦 tea A/B 运行代码、数据、选定美术/字体、三份精确提示、测试和必要文档；初始 game-art 工具、art/config.json、候选、混合来源 manifest、AGENTS 与忽略规则保留且不纳入提交。发布元数据记录源码提交，在线构建从本次已提交源码生成；发布分支仅保存导出文件。用户对玩法与美术的验收仍待反馈，后续阶段尚未启动。

### TEA-AB 物品中心交互修订（2026-10-05）

按用户明确反馈将查看提交改为一次 host view_tea；两杯自动达成本段条件并保留场景。热点／浮层只呈现和发出 intent，宿主校验资源、会话和一次性行动回执；普通行为没有确认按钮。底部为 88px 札记，原右侧菜单在剑坪隐藏；听雨廊仍沿用原养成面板。用户确认姓名继续沿用叶知闲；没有新美术生成，没有移动原稿，没有接阶段 C。当前本地试玩、源码修改和线上 0.1.3 分开记录，实际检查见 TEA_VALIDATION。本轮不提交／推送／发布。

### Skill 0.1.1 与支线返回门槛（2026-10-05）

按用户 approve 更新仓库级 skill、合同、任务卡及物件示例，普通调查无需确认，新增包校验规则。用户进一步要求整条支线完成前不回养成主流程；宿主新增 tea_quest_complete 与 stage flag 分离，旧取消／结束入口也受门槛保护，UI 只在终点许可后显示返回。当前双杯阶段完成后留在剑坪，明示后续尚未开放；支线内歇息保留，后续剧情未扩 scope。检查与实测在 TEA_VALIDATION／CULTIVATION_MODE_CHECKS 记录；本轮无提交／推送／发布。

## 2026-10-05：0.1.4 交付授权

用户对当前物品交互和支线停留规则反馈“很好”，并要求“一键三连”。发布候选0.1.4-tea-objects（内容tea-ab-object-2、skill0.1.1），沿用 shu main → 既有 playtest publishing branch →  repository.io/shu/ 路径；先提交／PR合并，再从合并源码的固定快照导出，仅将 Web产物、许可与源码绑定build-info上传发布分支。当前C–I仍未实现，2/2不代表整条支线结束。game-art／Qwen本机工具、art配置、混合manifest及.gitignore原有未提交改动排除并保留；没有新增生图或改动凭据。

本次验证与部署提交、上线散列及真实公网输入记录另存本chat outputs/release-0.1.4，正式运行版本以线上 build-info.json 为准。不将以前的“本地未发布”记录当成本次交付结果。

### 后山表现实验（客户端日期 2026-10-05）

用户授权在 Mac mini 当前 checkout 制作独立「蜀山后山 · 独自修炼」，任务卡与验证见 [BACK_MOUNTAIN_SLICE](BACK_MOUNTAIN_SLICE.md)，决定 D026。四层中国画、新静修角色姿态与场景专用微动只用于本实验；养成状态沿用 DemoState／rules，正式入口和 tea 原流程保留。具体氛围、动作和参数待试玩，不扩为新玩法或正式美术验收。

下一唯一验收点：用户判断动态后山是否成为愿意停留修炼的地方；按反馈调整表现与构图。既有 tea A/B 与阶段 C 门槛保持。本轮不提交／推送／发布。


### Back Mountain Lighting v1（2026-10-05）

用户已授权实现（D027），试玩后认为变化不大，决定后续简化（D028）。后山独立世界画布采用原画调色、一个低强度方向光、两个遮挡轮廓、柔接触／日影与 16 秒慢云影；DemoState 仍为唯一时辰权威，六个时辰参数与布局／玩法分离。4 切动静、L 切光影原画／增强，两个开关互不依赖；正式入口、main／tea／rules／天气与原始美术保持。

本机状态 128 项、Apple M4 Compatibility 实际渲染 138 项 PASS；固定时钟 Lighting OFF 与本轮开始 v0 世界逐像素一致。六时辰、接触影、云影与修炼 1.05 秒过渡截图已观察。新版窗口启动；CUA 指向旧实例，本轮 v1 原生 OS 输入未验证，Web／Windows 与低配性能未验证。文件、证据及准确复跑命令见 [BACK_MOUNTAIN_SLICE](BACK_MOUNTAIN_SLICE.md)。没有提交／推送／发布。

本轮试玩反馈已收到：变化不明显，不值得继续承担这套复杂度。停止 Lighting v1 继续打磨；后续优先原画、简单调色与少量微动。现有实现作为实验记录保留，本次不删除／回滚代码或更改默认开关。下一验收点由下一个已授权切片的玩家可感知改善确定，不再重复本轮光影验收。


### 后山源码归档（2026-10-05）

用户要求「推到 远端仓库」，授权提交与推送后山独立切片、Lighting v1 实验记录和简化反馈，以及 Codex reference → Qwen 批量素材的项目级 skill。交付到既有 main baseline；准确提交与远端状态以 Git 记录为准。game-art 离线 35 项测试及选定美术 SHA256 复核通过；此前后山状态 128 项、实际渲染 138 项 PASS 记录保留。候选、缓存、运行日志及凭据不入库；本次没有新的 Web／Windows 构建或 playtest publishing branch 部署。


### Back Mountain Clouds v1（客户端日期 2026-10-05）

在独立后山中加入一层高空远云、两层山腰云气，使用现有固定种子噪声与一个小 shader。山腰云穿在远／中／近景层之间，人物与 UI 在云前；4 静态保留云并冻结，动态继续。表现独立于养成与复杂 Lighting，没有新增云影或玩法。详见 [BACK_MOUNTAIN_SLICE](BACK_MOUNTAIN_SLICE.md)，D030。

首版过淡，按真实截图只调云的遮山强度、山腰高度与速度差；不增加环境系统。用户明确要求优先肉眼可感知收益。最终检查结果见切片记录；尚待用户试玩，Web／Windows 与低配性能未验证。本轮不提交／推送／发布，保留本机 tea C 的并行修改。下一唯一验收点为云是否让后山活起来，同时保留江砚秋的视觉主体。


### Clouds v1 流动增强反馈轮（2026-10-05）

用户认为云飘动不易察觉，当前将山腰横移由 4 调至 12 px/s、高空由 7 调至 14 px/s；轻 shader 调成更易追踪的薄碎云，降低整层淡出的幅度。没有新技术层或玩法。状态 153／真实渲染 158 条 PASS；新增 5 秒截图并实际观察。初版证据保留，新窗口以「流动增强版」区分旧实例。下一验收仍为用户能否直接看出山腰云在流动，并保持人物焦点；未提交／推送。


Clouds v1 流动增强版已获用户试玩认可（2026-10-05，用户「很好 我喜欢」），本轮视觉验收完成。保留现有参数与153／158检查记录，后续切片尚未安排；提交／推送／发布尚未授权。


### Clouds v1 一键三连交付（2026-10-05）

用户已认可流动增强版，并要求「一键三连」。本次范围为 Clouds 源码与独立 `/back-mountain/` Web 试玩；沿用 main baseline → PR → canonical main 合并快照 → 既有 playtest publishing branch。根路径 A/B 与本机 tea C 并行修改保留。发布快照明确记录 standalone 主场景／标题／版本覆盖，正式工程不改入口。准确交付与真实浏览器输入结果由独立入口 build-info.json 和本轮 release 收据记录；不将旧桌面／截图验证冒充本轮 Web 验证。

### Back Mountain Environment v1（客户端日期 2026-10-05）

已授权制作，尚待用户试玩拍板（D032）。真实 DemoState 时辰驱动薄 presenter，后山适配器复用现有云／雾和云影 shader，增加分层天空／远山罩染与场景细雨。时辰 1.2 秒、天气 8 秒两条独立表现过渡；雨停先用 4 秒淡出，云雾随后散开。7／8／9 选晴／多云／小雨，0 夜景 QA；4／L／R 与原修炼保留。夜景不改变游戏时辰，重置退出夜景但保留选择的天气与 A/B 开关。

本轮没有新素材生成或养成规则变更；听雨廊／tea 并行修改保持。准确文件、执行命令、截图、自评与平台验证范围见 [Environment v1 记录](BACK_MOUNTAIN_SLICE.md#back-mountain-environment-v1客户端日期-2026-10-05)。下一验收只回答：不看文字能否感到一天流逝，三种天气是否像三个不同的蜀山时刻。用户认可前不迁移第二场景。

### Environment v1.1 天气辨识度修订（2026-10-05）

用户反馈晴／多云／小雨差异不明显。本轮只修后山表现：晴更通透，多云增厚云带／遮光，小雨增厚低云与雨雾、增加可见细雨；远／中景共同罩染，雨在前景和人物后。沿用原云移动节奏与独立表现过渡，不改养成、听雨廊或 tea。

本机状态／修炼回归与真实 Compatibility 渲染通过；雨单独开关及运动均有可见像素变化，完整 UI 和脸部实心区域不受雨覆盖。证据和数值见 [后山任务卡](BACK_MOUNTAIN_SLICE.md#environment-v11-天气反馈修订2026-10-05)。新版窗口标题含 Environment v1.1；未提交、推送或发布，Web／Windows 未验证。下一唯一验收：用户无需看按钮文字，能否直接区分晴、多云和小雨。

### Environment v1.2 晴天太阳（2026-10-06）

用户要求为晴天加入太阳。后山增加淡金／暖橙日轮，位于原画天空之后的云／山遮挡关系内；真实时辰驱动升高、落低和暖色变化，天气沿原 8 秒过渡遮隐，夜景不显示。没有新美术生成、光照模拟或养成数值变化。

运行窗口标题 Environment v1.2；文件与本机检查见 [太阳修订记录](BACK_MOUNTAIN_SLICE.md#environment-v12-晴天太阳2026-10-06)。同日用户反馈「不错 我喜欢」，太阳表现验收通过，保留当前参数。本轮收尾，下一切片尚未安排；未提交、推送或发布。

### Ambient Life v1（2026-10-06）

按 D035 在同一后山独立场景添加偶发远鸟、松枝松鼠和岩石边静卧猫。薄 AmbientLifePresenter 只观察 Environment 状态和显式 capabilities；后山适配器负责路径、落点与小型原创素材。配置使用固定 seed 与定时机会采样，避免逐帧随机；修炼期间抑制新事件，明显动态事件最多一个。当前无适合水域，鱼不适用。

QA 控件 A／B／S／C／U 与既有 1／4／7／8／9／0／L／R 不冲突。强制查看暂停自动，恢复自动不改概率、配置或玩法；关闭动态后鸟和松鼠隐藏，猫恢复完整静止姿态。参数、实际验证与视觉自评见 [任务卡](BACK_MOUNTAIN_SLICE.md#ambient-life-v12026-10-06)。待用户试玩，未提交、推送或发布。

下一验收点仅为：这些偶尔出现的小生命，是否让蜀山更有自然生命和人间烟火，同时保留安静、松弛的山间气质。

Ambient Life v1.1 反馈修订：用户希望猫和松鼠随环境有小动作。后山适配器使用每种动物四帧原创小型 SVG 姿态，猫清晨／多云偶发抬头、晴天中午偏静卧，风力参数影响轻摆尾；松鼠迈腿、轻微起伏、停下调整尾巴。事件调度器、出现频率、路径、落点与玩法不变；静态归零姿态，猫在修炼／鸟或松鼠经过时保持安静。证据见 [动作修订](BACK_MOUNTAIN_SLICE.md#ambient-life-v11猫与松鼠的小动作2026-10-06)，待用户判断动作是否自然可见且不抢镜。

### 大橘猫 v1（2026-10-06）

按 D036，后山猫改为圆脸胖肚的橘色虎斑，增加实际点击摸摸回应，以及短暂舔爪、拨叶子、翻身自娱。猫在原岩石落点更容易出现、停留更久；局部热点跟随实际显示位置，修炼／静态／雨景／夜景与生趣关闭时限制互动。只更新猫表现与提示，不改养成或环境状态。

当前窗口标题「蜀山后山 · 大橘猫 v1 · 摸摸与自娱」。参数和分层验证见 [任务卡](BACK_MOUNTAIN_SLICE.md#大橘猫-v1摸摸与自娱2026-10-06)。下一验收点：这只大橘是否足够可爱，摸摸回应和自己玩是否自然可见。未提交、推送或发布。

### 大橘猫 v2 水彩画风（2026-10-06）

按 D038，以实际后山与主角为参考重新设计八姿态橘猫 PNG，细线轮廓、水彩毛色、毛发笔触和低饱和暖色与现有画面靠拢。局部 adapter 改取二维图集与落脚锚点，保留逻辑尺寸、热点和全部 v1 行为。实际透明度、姿态、鼠标输入与状态隔离检查通过；真实八张窗口图由 Codex 查看，画风认可仍待用户。素材和分层证据见 [本轮记录](BACK_MOUNTAIN_SLICE.md#大橘猫-v2水彩画风2026-10-06)。未提交、推送或发布。

### 大橘猫 v2 试玩认可与源码归档（2026-10-06）

用户「很好 我喜欢 保存到 远端仓库」，认可当前水彩橘猫，授权本轮提交与推送。归档包含可复现后山猫及天气／生趣依赖，使用独立功能分支，保留并行剧情修改；在线部署未授权。验收和归档结果见后山任务卡。

### TEA-C 本机评审（2026-10-05）

- 基线 35acdc0 / 正式版 0.1.4-tea-objects；本机候选 0.1.5-tea-c-local。只接旧院生活物件、账册日期与第一次认知变化，未做 D–I。
- 宿主分别管理 A/B、C、整条终点；场景切换更换会话，旧回调不能收费或推进。生活痕迹是账册前置，C 不发奖、不设终点、不返回养成；歇息和往返保留进度。
- 任务／来源／验收见 TEA_C_SLICE 与 TEA_C_VALIDATION。美术是选入本机试玩的一张原创生成旧院参考，提示与 SHA256 随项目；画面与阅读节奏已于2026-10-05获用户验收。
- 用户反馈：本 chat「验收通过」。阶段 C 收尾；下一候选为 D「药匣中的旧页」：复用旧院物件与阅读浮层，先日期、再诊录，呈现第二次认知变化。该候选尚未开始，不含 E–I；提交、推送或发布仍未授权。

### TEA 完整支线本机评审（2026-10-05）

用户随后授权做完整条支线，覆盖前述 D 候选尚未开始的历史状态。当前候选 0.1.6-tea-full-local；从已验收 C 接通 D–I 与原双杯添茶，逐份证据与阅读实例由 DemoState 管理，只有真实终点释放养成主流程。见 TEA_FULL_SLICE、TEA_FULL_VALIDATION 和 D031。

当前运行内进度，无磁盘保存；无音频、新奖励或核心数值变更。保留并行后山工作，未提交、推送或发布。下一验收点：完整调查节奏与最后添茶的情感收束，由用户试玩拍板。

### TEA 日记演出修订（2026-10-05）

用户认为日记阅读浮层不能让玩家身临其境，要求场景切到过去（D033）。当前本机候选 0.1.7-tea-memory-local：日记进入有顾青萝与谢长安生活的全屏旧院，人物对白、独坐后回来喝茶与最后傍晚由小型阅读适配器呈现；关闭回到当下调查。宿主、原稿及剧情快照不变，过去视图不持另一套进度，不扩养成或结局。

任务、素材来源与分层证据见 [任务卡](TEA_MEMORY_SLICE.md)、[验证](TEA_MEMORY_VALIDATION.md)。本轮真实 Web 首次长文排版问题已修正，并新增首次呈现与旧按钮回调检查；完整功能与新表现仍须用户试玩拍板。未提交、推送或发布，保留并行后山版本。

### TEA 节奏收尾（2026-10-06）

0.1.8-tea-pacing-local：按 D034 收尾当前调查提示、镜头与明确停顿的继续门槛、回忆收起后的空院以及双杯静默结尾。表现计时仅属于 main／memory 适配器，DemoState 与正文不变。见 [任务卡](TEA_PACING_SLICE.md) 和 [本轮验证](TEA_PACING_VALIDATION.md)。本轮不提交、推送或发布，保留后山天气与太阳修订。

### TEA 过去片段沉浸修订（2026-10-06）

按 D037 在既有回忆适配器中补医者诊察、顾青萝写信与后事弟子／午后双杯。0.1.9-tea-past-local，来源正文与宿主不改；日期及当下判断不改写成过去对白。见 [任务卡](TEA_PAST_ALL_SLICE.md)、[验证](TEA_PAST_ALL_VALIDATION.md)。四张分镜已获单独生成授权，专项618项（本机副本619项）、完整2257项、原生2359项通过；Web／Windows导出及真实Web全流程通过，分层证据见验证记录。新画面与完整体验待用户拍板，未提交、推送或发布。

### TEA 远端仓库 源码与交接归档（2026-10-06）

按D039，当前完整支线和过去片段归档至 `codex/tea-full-past-scenes`，从已合入后山橘猫的main `07bd2ee`开始。仅提交tea代码、布局、必要字体、九张运行背景及来源、精确提示、测试和文档，不纳入后山新增修改或`.local`产物。当前完整体验仍待用户试玩；线上0.1.4保持。新chat入口 [TEA_HANDOFF](TEA_HANDOFF.md)，本次复核与远端交付边界 [TEA_源码归档_HANDOFF](TEA_ARCHIVE_HANDOFF.md)。


### Tingyu Corridor — Second Adopter：时辰／天气第一切片（2026-10-06）

最新 `main baseline` / `7f34a5347e60c87fb982df1fb3d488a41d4d4f40` 上创建独立 worktree，分支 `codex/tingyu-environment-v1`。原 checkout 的 main、tracked 文件、本机产物和安全快照保持；本轮不提交／推送／PR／合并／部署。

按 D041，只将听雨廊自己的天气 adapter 接到已有 EnvironmentPresenter，六时辰读取 DemoState，晴／多云／小雨用独立 profile；不复制后山构图或控制器，不接动物与剧情。Static 保留完整场景并冻结环境时钟，主动切换仍过渡；原行动／师傅／物件／Tea／重置保持。参数与分层验收见 [当前任务卡](TINGYU_ENVIRONMENT_SLICE.md)。下一验收点仅为用户判断天气辨识度、时辰氛围、自然动态与师徒可读性；用户试玩认可尚未完成。


Tingyu 源码归档交付追记（2026-10-06）：用户随后明确授权创建PR并merge，包含必要的commit/push。最新主分支基线仍为7f34a53，候选源码与已验证包的源文件哈希一致；交付前只补授权记录，不重复构建/游戏检查。范围为本轮17文件，`.local`日志、截图、试玩包与安全快照不入Git。源码合并与本机试玩认可分开；不部署或同步原local main。具体远端结果以PR合并状态/commit为准。

### 听雨廊环境声音 v1（2026-10-06，本地候选；新姿态 PNG 前历史）

- 用户同意雨声＋檐滴、雨停余韵、Busy 退让、声音开关与音量；D046，见 [声音切片](TINGYU_AUDIO_SLICE.md)。之前“无音频”记录对应历史版本；《两盏茶》及后山声音仍未实现。
- Godot 4.7.2 Compatibility 实际窗口及引擎内部输出已记录；首次导入的动态宿主类型错误已修正，Web 初次导出目录缺失已修复。最终导入与单线程 Web 导出成功。
- 实际混音含雨声、师傅降音量、三滴雨后余水及清空 Reset；浏览器可点击声音按钮及切换天气，控制台无错误。浏览器设备最终扬声器／耳机输出与主观听感仍待用户试听，不能以按钮、资源或混音数据代替。
- 此轮没有新增／运行自动测试；Windows、手机、长时稳定性未验证；本地实现未授权 commit/push/PR/merge/发布。


### 听雨廊完整场景候选（2026-10-07）

按 D047 与完整计划 A–D，真实 Luna worker 完成环境、猫、声音、人物 controller，根代理完成 UI、器物和集成。用户已明确授权发送两张原角色 PNG 参考图及四个精确姿态提示；四次 Qwen Image 3.0 生成均成功，无重试。原始 RGB 输出（包括带烘焙棋盘格的 `mentor-listen`）由 `tools/compose_tingyu_actors.gd` 在本地局部合入原始 RGBA 角色图。四张 1086×1448 素材保持原 alpha，合成多边形范围外的 RGBA 像素不变；Godot 导入和原生四姿态预览通过。新 Web 与 Windows 包导出均以退出码 0 完成。

原生预览中自然眨眼发生于环境时钟 9.643092；Static 冻结眨眼，前后两张冻结 PNG 的 SHA256 同为 `5425bbc70ee424d4a5b4ab5be026c3e3b39edfa5bf94d793cd501dc024446aaa`，恢复后回到基础姿态。修炼、休息、倾听、点拨、继续、再次修炼和重置均使用相应姿态并保留既有结算；960×600 休息画面已检查，预览无引擎错误／警告。此前 610 秒久留与混音录音是新 PNG 前的历史证据，不代表当前候选重复完成长测或设备听感验收。

Web 新包在 IAB 完成鼠标行动流程与键盘天气／动静复核，控制台警告／错误为空。Windows 包尚未在 Windows 实机运行；设备听感与用户试玩也未完成，因此仍不宣称跨平台或整体最终验收。本轮未新增／运行自动测试套件。见[完整候选](TINGYU_COMPLETE_SLICE.md)。


### 山门庭院：独立方法复用切片（2026-10-07）

用户明确确认最新版听雨廊Web试玩收尾通过，覆盖前述候选“Web认可待完成”；Windows实机、设备听感等仍按原证据保留未验证项。按D054，从最新主分支基线 `9cab32a`建立 `codex/mountain-gate-courtyard-v1` 隔离工作树，原main与既有worktree/.local保持。

根代理负责原创庭院构图、环境适配、集成及原生／Web审核，真实luna_worker完成单猫配置、短路径helper最小提取和合同检查。复用EnvironmentPresenter、AmbientLifePresenter、橘猫图集与抚摸光标；庭院重新制作遮罩、路径、参数和adapter。无剧情／养成奖励／addon。最终导入与Web导出成功、猫41项通过、原生20张完整渲染0失败、实际Web鼠标天气／猫／动静／重置通过；旧听雨廊套件12失败与未改基线逐项相同。用户随后在本chat确认「验收通过」，庭院首轮独立试玩认可完成；Windows等独立验收仍未完成。

范围、启动命令、逐层证据与下一验收点见 [庭院任务卡](COURTYARD_SLICE.md)，实际复用问题见 [庭院案例](../.agents/skills/game-painted-scene-build/references/mountain-gate-courtyard.md)。本轮没有commit/push/merge/公开发布授权。


## 历史里程碑：蜀山三日 · 养成纵切 v1（规划，2026-10-08）

本节的“下一入口 M1”和暂缓存档描述属于当时提案。场景往返、正式练剑及新内核存档已在后续实现，当前后续路线见[整合规划](CHENGPING_INTEGRATION_PLAN.md)；本节不再作为接手后的下一任务。

当前 main 已经拥有听雨廊、后山和山门庭院三个成熟度不同但已实际验证的固定场景，以及可复用的时辰／天气和环境生趣能力。下一阶段优先从“继续制作独立场景表现”转向“把已有场景组成连续养成游戏”。

完整拆解见 [蜀山三日 · 养成纵切 v1 规划](THREE_DAY_VERTICAL_SLICE_PLAN.md)。总路线拆为六个独立验收切片：M1 多场景养成骨架 → M2 后山练剑 → M3 山门闲逛 → M4 余观涛首次偶遇 → M5 三日养成循环 → M6 整体纵切收尾。预计总 Agent 实施量约 10–14 小时；每个切片独立试玩后再决定下一步。

当前只确定**下一实施入口为 M1**；该规划不等于 M1–M6 已获一次性实现授权，也不据此创建 `shu_scene_runtime`、存档、完整技能树、战斗、关系系统或随机天气模型。三日纵切的核心验收是：玩家是否开始在有限时间中做有机会成本的成长／地点选择，并感到世界会对这些安排作出回应。

## 溪边茶亭独立切片（客户端日期 2026-10-07）

按D054已完成本地候选：[STREAM_TEAHOUSE_SLICE](STREAM_TEAHOUSE_SLICE.md)。独立画景、六时辰三天气、水面流动／雨圈、露天石岸居民猫及摸摸，Static／Resume／Reset接入。起点为隔离worktree detached `9cab32a`，clean；没有改主入口／DemoState／Tea。Root使用tiered-coding，两个real luna_worker分别负责水面shader与猫adapter／测试，Root完成原画／几何／controller／整合和最终验证。

最终猫56项、主规则14项通过；真实Compatibility75项／30截图／0失败，含18种环境、两个窗口尺寸、完整Static帧一致与晴天水域像素确实变化。像素对照发现并修复了无纹理polygon的UV整合问题，最终全部重跑、重新Web／Windows导出；浏览器真实输入与控制台复核。Windows实机、手机、长时与用户视觉认可继续待验。当前原画／猫石岸承托和水域mask已由Codex审核，下一验收点仅为用户试玩新构图、水动强度和猫步态。没有提交／推送／PR／合并／公开发布。

溪边茶亭 v1 验收追记（2026-10-07）：用户明确「验收通过」。下一轮方案为从一段远瀑的向下细流纹／局部微扰动／落点薄雾开始，先用真实窗口动静对照验收，再扩到溪水急流。本轮只读核对现有后山 waterfall shader 与当前水面，更新验收资料；没有 runtime、素材或构建修改。

溪边茶亭 v1.1 远瀑实施追记（D057）：用户对方案回复「好」后本地完成。real luna_worker 负责两份独立 shader，Root 负责原画水路 polygon、落点雾范围、调色绑定、强度调优和最终验收。两个效果仅共用原有呈现时钟；原画与主场景入口不变。真实 Compatibility 重跑至97项／50张完整截图／0失败，包含独立瀑布动态像素和邻山稳定检查；Static整幅图像字节一致，18环境和两尺寸审核。证据保存至 `.local/qa/stream-teahouse-v1.1/`，v1旧证据与本轮baseline保留。最终独立Web／Windows重导出，24依赖SHA256与receipt一致；浏览器实际正午晴、Static／Resume、雨中暮色和Reset复核。新视觉效果等待用户试玩，Windows实机与长时未验证，没有Git或发布动作。

溪边茶亭 v1.2 暮色反馈修订：实际确认户外遮罩斜边与未跟随暮色调色的亮雾造成局部不连贯。仅修改两份现有效果shader、宿主参数绑定及独立包版本；原图与profile不变。Compatibility 104项／54张完整截图／0失败，18环境与两尺寸审核；暮色新增遮罩边缘回归、谷内雾保留及全帧Static一致性。此前问题边缘的红色通道增亮24/255，修正后同位置为0/255。Web／Windows本地导出成功、24份依赖哈希一致；Windows实机、长时和修正后用户认可仍待验。证据在 `.local/qa/stream-teahouse-v1.2/` 与 `.local/qa/stream-dusk-fix/`，旧QA保留，未提交或公开发布。

暮色修订Web复核：实际加载v1.2，键盘切至暮色小雨并切换Static／Resume，控制台警告／错误为空；保留该画面供用户继续试玩。

溪边茶亭v1.3河流水面增强（D058）：Root用tiered-coding将单份shader委派real luna_worker，自己校准5点河道／边缘参数、整合、检查shader与真实渲染并增强偏淡的第一版。所有原画采样位置固定，未新增素材或玩法。最终Compatibility134项／81张完整截图／0失败，18种环境及1152×720／960×600审核；独立远近水域像素变化、石岸区域逐像素相同，完整Static与暮色接缝回归通过。最终QA在 `.local/qa/stream-teahouse-v1.3/`，本轮baseline及日志在 `.local/qa/stream-river-v1/`，v1.2旧证据保留。新动感仍待用户试玩，Windows实机、低端和长时未验证；没有Git或公开发布动作。

v1.3导出与Web复核：独立Web／Windows包完成，24依赖哈希一致。真实Web加载v1.3并键盘切正午晴、动静与暮色小雨，控制台警告／错误为空。新动感待用户试玩。

2026-10-07收尾：用户接受溪边茶亭v1.3并授权PR／merge。基于最新main c83c8ff集成，保留庭院，决定号D056–D058；独立包补齐CatResidentMotion依赖。最终基线猫56项、主规则14项、原生134项／81截图均通过；Web／Windows导出及25份依赖哈希通过，Web实际Static／Resume／Reset和环境切换无控制台警告／错误。原工作区与历史QA保留。Windows实机和长时运行仍未验证，未部署公开试玩页。

合并前代码审查补修：重复构建使用新staging以排除历史资源污染；猫淡入达到50%后才启用摸摸。构建stdlib回归2项（模拟Godot）、猫63项、实际渲染134项／81截图均通过；真实Web／Windows重建25份哈希匹配，旧stage canary保留且未进入新stage。修复后Web实际操作无控制台警告／错误。


### 动作方案零付费探索（2026-10-07）

用户授权先零付费探索，购买另行确认。独立 `codex/animation-options-lab` worktree 提供原生 2D 骨骼、Blender 透明序列、Blender GLB 实时 3D 三路同动作对照；正式 main 与原 M2 试玩保持。来源、构建、真实 UI／渲染与自动检查见 [动作方案对照](ANIMATION_OPTIONS_LAB.md)。研究角色／身法不是最终产品方案，用户选择尚待完成；未 commit／push／PR／merge／公开部署。


2026-10-08 用户明确授权将动作对照实验发布到 public playtest hosting。采用独立 `/animation-lab/`，从既有发布快照恢复缺失的 Pages／发布分支，并保持原入口文件不变；源码归档至 `codex/animation-options-lab`，不合入正式 main。玩法／美术路线选择仍待试玩，发布证据见 [动作方案对照](ANIMATION_OPTIONS_LAB.md) 与该入口 `build-info.json`。


2026-10-08 用户明确「我们选A」，确认后续采用 Godot 原生 2D 骨骼与分层美术。选择已写入 SPEC／DECISIONS／[实验记录](ANIMATION_OPTIONS_LAB.md)，B/C 留作历史对照；下一切片为真实江砚秋分层／关节绑定与一段剑术动作打磨，再验证双手持棍。路线选择不等于研究造型或全部身法验收。本轮仅文档更新，正式 M2／已发布 Demo 不变，没有新增提交或发布。


### 真人动作对照研究（2026-10-11）

用户反馈原生 2D 背转仍不协调，回复「好」授权完整 3D 骨架＋真人来源的零付费灰模研究。独立 CMU 02_09 同源 B/C 对照完成：60 项交互／0 失败、517 帧 16027 个骨位置／0 失败、实际 Compatibility 两窗口 37 项及16截图／0 失败，独立 Web 导出与浏览器复核。原 main、M2、Tea 与历史 A 素材保持；只是本地候选，用户身体自然度认可和最终 B/C 选择待完成。制作边界、全部证据、成本与可重建入口见 [SWORD_MOCAP_STUDY](SWORD_MOCAP_STUDY.md)。未提交、推送或部署。

真人动作灰模反馈追记（2026-10-11）：用户「这效果不错」，认可当前小样的动作效果。B/C 输出方式、江砚秋造型与握剑／脚步细节仍待后续选择和验收；下一建议为同一动作的主角造型切片。此次只更新反馈记录，没有新增实现、测试或发布。

### 江砚秋同源造型小样（2026-10-11）

独立原创体积角色、连续蒙皮衣袖、分片衣摆和固定剑柄方向，复用已认可CMU时序；小幅近手IK与脚趾停稳修正。5项动作检查、角色权重smoke、517帧16027骨导入、60项新交互、60项灰模回归、真实两窗口37项／16截图和Web输入均通过。灰模／正式流程保持；用户角色试玩和最终B/C选择待完成。记录与重建见 [SWORD_JIANG_STUDY](SWORD_JIANG_STUDY.md)，本机8792，未提交／推送／部署。


江砚秋美术方向反馈（2026-10-11）：用户不认可当前三维形象，要求准确3D动作驱动精美生成图像。停止服饰几何候选制作，保留模型、抽帧与旧试玩；该候选没有完整渲染、Web导出或验收。审阅官方Wan2.2 Animate／ComfyUI参考图＋动作视频流程，下一提案为2–3秒背转加斜劈的离线时序生成验证。尚未安装或推理，手、剑、衣服及Q版背转一致性均待验证；本轮仅资料审阅与文档追记，没有新增运行测试、上传、采购或发布。见 [SWORD_JIANG_STUDY](SWORD_JIANG_STUDY.md)。


三维动作驱动原画研究（2026-10-11）：根代理审计官方推理入口与本机条件，real luna_worker负责限定文件的离线输入准备。已确定样本0–144的约2.4秒转身挥剑片段；官方ModelScope当前为Wan-Animate-2。原画上传因自动审批要求明确素材／目的地许可而停止，未推理或产生生成动画。输入工具、证据与待验门槛见 [图像驱动研究](SWORD_IMAGE_DRIVEN_STUDY.md)。旧试玩与正式玩法保持。


图像驱动输入验证追记（2026-10-11）：离线input-v2完成，原画逐字节一致；60fps145帧／2.416667秒、15fps37帧／2.466667秒，两份384×384 H.264完整解码通过，已有输出覆盖拒绝通过。Root独立复核SHA、媒体参数、解码与522份原文件保护，只有授权文档追加变化。用户已明确批准这两份素材上传到官方ModelScope，仅零付费；浏览器选择器未弹出，公开API403／专用API401要求认证，尚无上传或推理。证据 `.local/qa/sword-image-driven-v1/`；生成结果与实际效果仍未验证。


### 图像动作后山单式（2026-10-11）

Root负责脚底定位、既有画景／环境整合、播放器、独立构建及最终验收；real luna_worker仅负责61帧离线alpha与固定图集。复用现有模型CPU处理，无安装、下载、上传或收费调用。最终player194项／0失败、实际Compatibility41项／16张／0失败，1152×720与960×600检查；原state14项与后山environment通过，真实Web按钮／键盘、完整Static一致与控制台复核通过。构建、原生、Web和用户认可分开记录，后山内效果仍待试玩。完整证据、源片限制与本地入口见 [后山单式小样](SWORD_IMAGE_BACK_MOUNTAIN_SLICE.md)，`.local/qa/sword-image-back-mountain-v1/`；无正式M2／Tea／SPEC变更或远端交付。


后山单式融合v2（2026-10-11）：Root按用户反馈完成场景专属调色、暖肤色保护、亚像素边缘与渐变接地影及前后切换；real luna_worker只扩展两份检查，Root修正其scope变量／坐标映射并最终验证。260项状态保持、97项实际渲染／30张／0失败，两个标准窗口、同帧原／融合、完整Static及暮雨通过；Web真实比较、恢复、重播与控制台复核通过。源帧和播放锚点源码哈希不变，正式M2／Tea／SPEC保持。记录与证据见 [后山单式v2](SWORD_IMAGE_BACK_MOUNTAIN_SLICE.md)，`.local/qa/sword-image-scene-blend-v2/`；融合视觉认可待用户判断，未提交或发布。


后山单式轻纸感v3（2026-10-11）：Root实现固定画景纹理、肤色／墨线／轮廓保护和比较按钮，real luna_worker只扩展两份已有检查。原片、图集和clip_actor源码逐字节保持。新stage导入／Web导出成功；player312项／0失败、实际Compatibility133项／38截图／0失败，1152×720与960×600同帧开关、几何与深状态快照、完整Static及暮雨通过。真实Web开关／恢复／两速度重播、静态字节一致与无警告错误复核通过，浏览器当前小面板的动态观察另记限制。记录／备份／原文件保护在 `.local/qa/sword-image-paper-v3/`，详见 [切片记录](SWORD_IMAGE_BACK_MOUNTAIN_SLICE.md)。v2反馈「好一些了」为改善认可，v3最终视觉验收待用户；正式M2／Tea／SPEC保持，零付费，无Git或公开发布动作。


后山单式边缘清理v4（2026-10-11）：用户明确问题为人物残影／白边／脏块。Root采用已安装模型的离线alpha修正，仅清理左侧已审阅背景并保护飘带；新旧图集并存、整幅RGB与61帧／25fps／锚点逐字节保持。real luna_worker只扩展两份已有检查，Root审阅与最终执行。新68输入独立stage导入／Web导出成功；素材306项、player411项、真实Compatibility294项／50张均0失败，两窗口同姿态清理前后、完整Static、深状态与纸感／调色回归通过。实际Web A/B、两速度、Static／Resume和无控制台警告错误复核通过；全尺寸动态人眼、Windows与少量源片细边模糊仍有验证／素材限制。8793默认干净边缘；完整范围、候选保护与证据在 [切片v4](SWORD_IMAGE_BACK_MOUNTAIN_SLICE.md) 和 `.local/qa/sword-image-matte-v4/`。v3「很好」是正向反馈，v4验收待用户；零付费，无正式流程或远端交付变更。

### 图像动作制作方法 v1（2026-10-11）

用户「已经很好了」认可后山单式 v4 并要求方法复用。Root 负责职责划分、制作流程、工具成熟度审计、扩量／缓存／加载成本和文档整合；real luna_worker 仅制作新招式任务卡并只读审计既有工具。新增 skill 与任务卡，补充 AGENTS 入口，并追记当前用户认可；无运行代码、素材、包、服务器或正式玩法变化。

下一建议是独立验证“不同剑式＋溪边茶亭双手棍法”，包括全动作武器留边、单双手接触、真实位移及场景配色；通过实际差异选择最小工具参数化，再统计生成合格率、修整时间与 Web 包／内存成本。该建议尚未实施，不将单式的局部遮罩、帧数或后山参数当作量产默认值。文档／skill 验证与本轮文件保护记录统一保存在 `.local/qa/image-motion-method-v1/`；游戏构建和渲染沿用未修改的 v4 证据，不冒称本轮重跑。

本轮文档验收：新 skill 的 skill-creator 检查通过；9 份本轮相关文档／skill 的 176 个本地链接及 Markdown 锚点全部存在，格式与 `git diff --check` 通过。556 份原文件逐个 SHA256 复核，仅 6 份预定文档／路由文件改变，新增 3 份方法／skill／任务卡，全部运行代码和素材保持。Root 按“不同剑路且含腾空”和“茶亭双手棍”两种任务检查流程是否会要求正确留边、位移、接触保护和场景校准；这是方法审阅，不是已制作或运行这些新动作。

### 图像动作源码与方法 PR 归档（2026-10-11）

用户授权创建 PR 并合并。本次归档覆盖独立动作对照、后山图像动作 v4、来源素材与方法／skill；正式 project／main／DemoState／Tea 保持。只对三份 `study.glb.import` 增加 Git 忽略例外，避免 fresh checkout 丢失三维动作的 60fps、无损导入约定；其他缓存继续忽略。CMU 原始 ASF／AMC 用精确属性例外保留原字节，避免 Git 换行转换破坏来源 SHA；保留第三方原始空白，仅整理三份自有 Python 文件的末尾空行。离线 alpha 工具依赖已记录的 Python 库／模型／FFmpeg，未声明从零环境安装已通过。

本次交付检查、来源与构建输入哈希、路径清单、评审及原工作树保护证据位于 `.local/qa/image-motion-pr-v1/`，既有分阶段真实渲染与用户认可保留在 v4／方法记录。远端仓库 合并与 Pages 部署分开，本次只交付源码 PR。

本次 PR 的干净源码检查：提交 `1ea8fe1` 的新 checkout 未携带历史缓存；新独立 staging 导入均通过。图像播放器 411 项、养成 state 14 项、Tea full-state 153 项、后山 environment、CMU 转换器 7 项、灰模／江砚秋各 60 项交互及各 517 帧／16027 骨位置导入均通过，日志无 WARNING／ERROR。素材 306 项检查通过；4 份原始 CMU 文件、68 份已验收 v4 输入和 9 份既有 Web 文件 SHA256 一致。现有工具链仍为验证边界，没有从零安装环境。新 PR 树另清理一处早期对照脚本的空白行；方法 skill、182 个本地文档链接和完整 PR diff 格式检查通过。此前 v4 的 294 项／50 张真实渲染及 Web／用户认可仍为原证据，本次没有重做画面或部署。


### 江砚秋剑、棍、拳三招输入准备（客户端日期2026-10-11）

用户选择剑法＋双手棍法＋拳掌各一招。Root制作三张同身份参考候选，选定CMU02_08横抹、原staff进步扎棍、CMU02_05单次冲拳，固定镜头输出30／60／32帧、15fps、2／4／2.133333秒灰模。Real luna_worker只实施单招离线输入打包器与保护检查，Root独立检查11项通过，实际三段编码／完整解码及参考复制SHA通过。浏览器查看／正常或半速播放检查通过；未生成主角动作、alpha或Godot新段，未做游戏构建／Windows或用户成片验收。

新增三张PNG＋三段MP4的官方ModelScope仅零付费各一次许可已询问，当前待用户回复；旧两份素材许可不扩大使用。来源、任务卡、本机8794制作预览与后续逐招成片／场景验收在[本轮记录](HERO_MARTIAL_THREE_SLICE.md)。原v4、正式M2、Tea与公开入口保持，未提交／推送／发布。


三招上传授权追记（2026-10-11）：用户回复「新的素材上传」，批准已列明三张角色PNG＋三段灰模MP4至官方ModelScope Wan-AI/Wan2.2-Animate、Move／wan-pro各一次、零付费；不再次询问同一许可。Mac已由用户手动解锁，但文件选择器接口未响应且原生Open禁用；未完成新文件上传／未提交生成。浏览器安全策略拒绝扩展设置页，当前请用户手动开启文件URL访问或手动上传。详见[本轮记录](HERO_MARTIAL_THREE_SLICE.md)。


浏览器执行条件追记（2026-10-11）：用户确认文件URL访问已开启；选择器仍未完成，原制作路径与相同SHA的临时上传副本均为Open禁用。Chrome页面提示开关需要重启后生效，等待用户重启或手动上传；未把设置改变记为上传成功，仍无新生成任务。


三招首段输出追记（2026-10-11）：剑法两份输入经原生选择器上传成功，官方ModelScope一次生成成功，任务2d28d6b8-3748-4088-bdd2-7b613f027546。Root保存960方形／25fps／50帧／2秒原片，并用已安装模型离线产出独立50帧与5图集；8项新保护检查及逐帧RGB／图集／SHA核验通过，5代表帧已看，画景融合与玩家认可尚未执行。棍、拳仍未上传，当前阻塞为Mac再次锁屏；既有六份上传许可继续有效。详见[本轮记录](HERO_MARTIAL_THREE_SLICE.md)。

### 三招当前交付与检查（2026-10-12）

后两组上传及两次明确批准的额外任务均已执行。棍法两次FAILED，无源片／原因；拳掌首片马尾裁切拒收，留白v2成功。剑／拳分别50／53帧，所有RGB、atlas单元、文件与冻结来源收据SHA通过；剑人工看5个480方格代表帧，拳另看全部53帧240方格浅深底序列，用户最终质量认可仍待执行。

独立`hero_martial_sword.tscn`／`hero_martial_fist.tscn`复用后山研究呈现，仅增加包路径／标题／字体／固定尺度位置和固定源锚点选择。新包不套用旧局部清理；旧v4默认路径、平滑、清理alpha A/B、旧字体保持。新OFL字形子集补齐标题，正式project／DemoState／M2／Tea未改。Real luna_worker执行已确定的参数化与场景／测试／构建器，Root审核集成、字体修订及最终检查。

最终Godot4.7.2 GL Compatibility导入和Web单线程导出通过；新场景行为检查剑280／拳295项，均0失败。两段原生真实渲染各36项／14张图，检查1152×720与960×600、起／中／末帧、Static像素保持、晴天／酉时小雨及材质A/B；Root查看代表画面。最终字体选择参数加入后，在新的独立legacy staging运行原v4未改测试，411项0失败，日志在`/Volumes/AgentDev/Builds/shu-hero-martial-three-v1/legacy-regression-final-v1/`，不以旧源码检查替代。

剑法Web实际UI载入并操作正常／半速、暂停重播、Static／Resume、时辰天气；浏览器视口较小，上述两窗口尺寸只属于原生证据。拳掌Web只观察到加载进度，随后工具超时／重置；恢复被浏览器URL安全策略拒绝，停止浏览器操作，未采取替代浏览器或间接恢复。其Web实际UI、Windows、性能及用户认可均未验证。试玩入口、最终构建收据、重建命令及未完成门见[本轮记录](HERO_MARTIAL_THREE_SLICE.md)。原锁屏／文件选择器限制已解决，不再作为当前阻塞。当前棍法门为未知原因的生成FAILED；本轮没有额外生成、付费、提交／推送或发布。

Skill维护追记（2026-10-12）：用户对当前预览反馈「不错」，询问skill是否需要更新。`game-image-motion-build`更新为1.1.0，保留原路由并补充拳法；任务卡增加输入／源片／包修订、逐次任务和已用尝试次数、固定／逐帧锚点与尺度转换、诊断区域定义、UI导出字体及分平台结果。选包复用可依据已验证剑／拳实施，不能据此宣称棍法握持已验证；失败招式不阻塞其他可用片段独立交付。生成任务回执保持不可变，下载事件超时先核实已有结果，零付费也遵守获准次数。Mac上传排查及本轮数值仍留在案例，不设为通用流程。仅修改skill／模板／文档，未改运行代码或重建游戏；基础skill校验、引用与diff格式检查通过，不代表做了新的行为模拟。

PR归档授权（2026-10-12）：用户明确要求「Create PR and merge」，授权本轮两招素材、独立研究入口、来源／提示、制作工具／检查与skill1.1.0的提交、推送、PR及合并；不扩大到线上部署、正式宿主替换或新的外部生成。提交前保存限定路径快照；新字体记录补充可移植重建模板，保留历史实际命令与原字体SHA。PR将从干净的Git归档树复核依赖及Web导出；具体检查结果追加记录，历史原生／Web／用户证据不冒充新的平台检查。

PR干净源码验证：提交`5d949cd74e2822a3147115bc531d1651a07e3499`的Git归档不含`.local`／`.godot`，598份文件SHA256与限定写集及原文件基线全部一致。现有工具链下19项输入／片段保护检查、剑280／拳295项场景检查、原v4的411项回归均通过；两个全新白名单staging导入与Web导出成功，相关日志无WARNING／ERROR。Skill基础校验和186个本地文档目标检查通过。没有重新执行浏览器、原生图片或Windows验收；此前观察的画面证据保留。记录位于`.local/qa/hero-martial-pr-v1/`及AgentDev的`shu-hero-martial-pr-v1/5d949cd74e28/`。远端仓库 Pages当前发布源为`playtest publishing branch`，本次只归档并合并到`main`。

PR #12审查修复：正式`export_presets.cfg`两预设增加本轮研究资产／场景／字体排除规则，避免普通游戏下载携带未接入的图集；独立构建器模板仍载入选定包。使用同一干净源码与同一导入缓存前后导出Web／Windows资源ZIP：473→442成员，各只移除31个研究成员，约13.7MB；主场景、其他成员及普通payload一致。脚本类缓存仅重排、记录集合相同，UID映射仅去掉研究纹理／字体；该差异已按实际结构核验，不靠全局忽略缓存差异放行。独立staging两次保留各自5图集，skill／任务卡补充正式与独立导出边界。资源包检查不等于Windows运行验收。证据在AgentDev的`shu-hero-martial-pr-v1/export-boundary-v1/`。

### 江砚秋固定模型三视图（客户端日期 2026-10-22）

用户明确先确认静态造型，再制作两秒持剑转身。Root 负责模型和材质修整、三视图实际渲染与审阅；real luna_worker 只读定位既有 fixed painted 资产并制作独立审阅包装脚本。现有 Blender 4.5.9、原画和四张固定贴图复用，无新安装或外部生成。第二版修正实际侧视中的衣摆悬空和领口贴合，三张 1200×1200 RGBA 由同一模型的三台正交相机输出，保留内嵌贴图 `.blend`、来源和重建代码。

本地入口和验证见[静态候选记录](image-motion/jiang-static-lookdev-20261022.md)，产物在 `.local/qa/jiang-static-lookdev-20261022/`。本轮用户造型认可待完成，动画尚未开始；正式入口和全部既有素材保持，没有游戏构建或远端交付。下一唯一验收点为江砚秋正／侧／背造型是否可作为后续持剑动画的固定角色。

### 胸像结构研究与美术交接（同日）

用户随后指出全身候选简陋，同意先建立头肩胸像质量样板。Root 新建独立胸像，重新处理立体脸、眼皮／眼表、鼻口、耳朵、发束及衣领；real luna_worker 只制作六图审阅包装。三版实渲均保留；前两版暴露几何与 Eevee 灰模替换问题，第三版用实际材质槽替换，输出三角度 × 上色／灰模六图。

同时以原画作唯一图像参考，用内置 imagegen 一次生成胸像美术目标；精确执行提示和候选来源已保存，没有转成正式美术批准。实际程序模型仍未达到目标，专业角色雕刻与专用贴图仍待执行，不将技术检查冒充造型验收。目标、交接和边界见[胸像制作要求](image-motion/jiang-bust-art-brief-20261022.md)，实际产物在 `.local/qa/jiang-bust-20261022/`；不开始全身扩展或动画，无安装、聘用、Git 交付或部署。

### Codex 自行制作胸像修订（同日）

用户指定由 Codex 制作后，Root 完成新的静态模型构建器；real luna_worker 只负责来源文档和四角度评审包装扩展。尝试过整脸重塑但未采用，最终候选为独立脸／眼眶／完整眼球和新发型服装，Snow v3 仅复用裁切重塑后的耳壳。下载官方免费基模并记录 CC BY 4.0、署名和 SHA256，不执行其内置脚本，不安装插件。构建时清理未使用的外部 rig、driver、shape key 和 Text 数据。

最新候选、同模型四角度 × 上色／灰模八张实际渲染、可编辑工程与复现命令见[本轮模型记录](image-motion/jiang-bust-refined-20261022.md)。造型仍待用户审阅；没有动画、Godot 集成、正式素材替换、提交或 push。

### Meshy 在线胸像小样（同日）

用户选择免费点数先看新版在线质量后，完成一次 Meshy 7.1 Standard 带贴图生成，提交按钮实际报价 30 点。Root 在真实网页旋转检查正、侧、背及同一最终资产的 Solid Mode，保存完整 UI 截图与参数／哈希记录，并保留命名后的在线预览；只提交一次，无重试、充值、订阅或社区发布。输入单人参考由内置 imagegen 从现有目标图整理一次，精确提示与来源已入美术 manifest。实际模型观感、限制和截图定位见[Meshy 小样记录](image-motion/jiang-meshy-bust-20261022.md)。

此轮按登录后明确的新范围交付在线质量预览；没有把免费账户中不可下载的结果声称为本地 GLB、Blender 修模、动画成品或正式游戏集成。

### 腾讯混元免费胸像到 Blender（同日）

用户指定改用腾讯混元免费额度，并使用同一张输入图。用户亲自完成 TokenHub 开通后，领取 HY-3D-3.1 免费 100 积分，后付费关闭；单次图生 3D（500k、几何＋纹理）实际使用 30 积分，剩余 70。原始 GLB 已下载并在 Blender 4.5.9 LTS 导入：1 个网格、491,266 面、3 张内嵌 4K 纹理。八张同模型上色／灰模视图、几何不变、Alpha 配对一致、文件哈希及保存工程重开均通过；首轮无效的 Eevee 灰模覆盖保留历史并由 v2 修正。

来源、可编辑工程和 QA 入口见[混元胸像检查记录](image-motion/jiang-hunyuan-bust-20261022.md)。脸、马尾及衣领造型待用户审阅；细发束、厚重马尾和眼部仍需精修，一体高面数网格尚未分件、绑定或动画。没有充值、开启后付费、创建密钥、正式游戏替换、提交或 push。

### 江砚秋「可爱帅气」修订（同日）

按用户造型反馈，先从实际三维渲染做二维表情与发型改稿，再用选定参考生成独立的 HY-3D-3.1 免费小样。新 GLB 已导入 Blender 并输出同模型四角度 × 上色／灰模八图；校正约 45 度相机朝向，几何不变、贴图打包、保存工程重开及审阅包检查通过。新模型 499,842 面；本轮使用免费 30 积分，累计已用 60／100、剩余 40，后付费仍关闭。原版保留，静态造型仍待用户确认；未开始全身、绑定或持剑动画。产物、来源与限制见[修订记录](image-motion/jiang-cute-handsome-20261022.md)。

### 已认可胸像扩展全身与两秒持剑转身（同日）

用户明确认可这版方向并要求继续。新全身参考经用户明确授权上传到腾讯云后，单次免费生成并导出；本轮 30 积分，累计 90／100、剩余 10，后付费关闭。Root 复用已认可 GLB 的头脸和长马尾，校准头颈，建立手工骨架／连续权重、原创闭合握剑手与独立剑，制作右脚支撑、左脚换步的 115 度转身。real luna_worker 负责限定的手剑几何、媒体包装和工程验证器；Root 处理坐标、蒙皮、接合问题并最终运行和观图。

最终 `rig-v5` 及 60 张 1000×1000 RGBA 生成，2.000 秒／30 fps MP4、全身三视图、可编辑内嵌贴图工程和正常／半速／逐帧审阅页交付；工程重开 16 项、媒体完整解码、透明轮廓和实际浏览器播放检查通过。内部盘保存检查工程曾空间不足，后续重建产物放在已核验的 AgentDev 开发卷，原项目不迁移。用户动作自然度和全身造型仍待审阅，衣摆／马尾为简化运动、未做生产拓扑／游戏性能或正式集成。来源、实际检查和输出定位见[全身转身记录](image-motion/jiang-fullbody-turn-20261022.md)。无购买、安装、Git 提交或公开发布。

### 转身自然度修订与真实后山同帧对比（同日）

用户回复「可以」后，Root 用现有 v5 本地工程改肩腰节奏、右靴足底支撑、左脚换步、马尾与四片衣摆跟随，并补领口／手腕接缝；头部原网格和六份 4K 贴图载荷保持。限定 worker 制作独立后山比较场景、工程检查器和独立 OFL 字体子集，Root 集成、校准并运行实际渲染。没有新增云端调用或积分消耗，旧版全部保留。

最终工程重开 26 项、实际 Compatibility 两尺寸 73 项／23 张截图、60 帧透明图与 2 秒媒体完整解码通过。Web 首轮暴露字体缺字，专用子集修正后重新导出并实际检查正常／半速、重播、滑条、第 30 帧 A/B 和末帧保持；浏览器无 warn/error。独立预览不改正式入口或 DemoState，未验证 Windows 和生产性能，用户动作认可仍待完成。产物、复现参数、失败检查保留与下一验收点见[本轮任务记录](image-motion/jiang-turn-refined-20261022.md)。无提交、push 或公网部署。

交付后用户反馈「不错」，当前后山两秒转身小样的视觉效果获正向认可，作为后续动作基准。下一提案为 3–5 秒「起势—出剑—收势」单招，检验速度、力量感和手剑稳定；尚未启动新的制作或云端任务。交付包保持原快照，本仓库记录追加反馈。

### 暖色人物与四秒持剑单招（同日）

用户同意继续单招并要求调整「惨白」色调。Root 用已有模型的本地材质和顶点颜色属性增加暖肤、棕发、蓝衣与米白层次，再制作四秒起势／斜劈／收势；修复新抬手暴露的左手权重拉长、右腕折角和左脚最终悬空。四网格原始几何、UV 与六份 4K 贴图载荷保持，零新上传、云端调用或积分。限定 real luna_worker 负责 60／120 帧审阅合同、字体、工程验证和交付包装，Root 集成并实际运行。

最终工程重开 27 项通过；120 对原色／暖色透明帧逐像素 alpha 完全一致、动作报告一致，四秒 MP4 完整解码通过。实际 Compatibility 两尺寸 84 项／27 张／0 失败，包括午晴／卯云／暮雨、同帧切换、完整 Static 和 DemoState 保持；Web 导出及实际原暖、正常／半速、重播、滑条／逐帧、静态截图一致与无 warn/error 检查通过。浏览器实际面板尺寸与原生标准窗口分别记录，不把请求的视口参数冒称实际测量结果。

本轮曾遇到内部盘写满及 Eevee Metal 等待，保留中间结果，通过可恢复的两份重复工程去重及分段渲染继续完成；具体恢复凭据、最终工程、媒体、完整来源与重建脚本见[暖色单招记录](image-motion/jiang-warm-sword-20261022.md)。本机入口 8798，原两秒预览保留。新色调／新动作仍待用户审阅，Windows、生产拓扑和长期性能未验收；无正式入口替换、提交、push 或公开发布。

暖色反馈追记（客户端日期 2026-10-22）：用户明确「不错，色调就按这版」，确认当前人物配色；SPEC、决定日志与任务记录同步。只读复核当前工程报告、浏览器记录及动作键值：四秒单招已完成技术检查，但末姿与首姿不同，当前不具备无缝回到同一待机的衔接。下一提案为补持剑待机与回位过渡，在同一后山做「点击练剑→完整单招→自然回待机」小切片，验收首尾不跳、脚底稳定、手剑连续及正常速度力量感；提案尚未启动。此轮没有新渲染、云端调用或交付包重写。

保存反馈时再次遇到内部盘写满；原文档均完整并先保留校验备份。仅对本会话可爱版胸像两份 50,384,248 字节的相同 GLB 副本完成 SHA256／无占用复核、保留恢复副本，再改为指向未改变内部原始 GLB 的相对链接；逻辑重复字节减少 100,768,496，原路径继续可读。写入恢复后完成文档同步；收据在本轮外置产物的 `internal-duplicate-recovery/feedback-20261022/receipt.json`。未迁移源码、Git 或活数据，未操作其他任务。

### 后山持剑待机与完整练剑循环（客户端日期 2026-10-23）

用户明确要求沿用获批色调／模型，完成待机、出剑、收势回待机并放到后山试玩。Root 复用原暖色 Blender 工程，补两秒轻呼吸待机及六秒完整单招，左脚抬起回位、肩腰重心和手剑回到同一中性姿态；限定 real luna_worker 负责独立播放器／图集与字体、模型检查器和交付包装。点击「练剑」或空格执行一次后自动回待机，繁忙重复触发不重启，支持半速、完整 Static／Resume 和重置；接地阴影及人物继续参与原世界调色。正式入口、主场景和 DemoState 行动结算保持。

模型／材质保持及全动作重开检查 64 项通过，240 张 1000² 原生透明帧、六秒媒体完整解码通过；单招／待机边界姿态和网格一致，渲染边界只有 6–15 个像素最多一级色阶差。实际 Compatibility 两尺寸 71 项／18 张／0 失败，Web 导出及真实浏览器正常／半速回待机、重复点击、Static／Resume 和重置均通过，静态两次截图字节相同，控制台无 warn/error。实际浏览器面板约 685×428，与原生标准窗口证据分别记录，临时视口已恢复。

本机试玩入口 8799，页面保持打开；编辑工程、完整透明帧、独立后山 Web 与分层 QA 封存到 `jiang-sword-cycle-20261023/review-cycle-final-v1/` 并做完整 SHA256 读回校验，具体来源、路径、失败候选与复现入口见[完整循环记录](image-motion/jiang-sword-cycle-20261023.md)。本轮无新上传、云端调用、积分、费用、安装、提交、push 或公开部署；旧 8798 色调对照和历史交付保留。用户对动作自然度／力量感的验收、Windows、生产拓扑及长期性能仍未验证。

### 完整单招的力度反馈修订（同日）

用户正向反馈循环后指出「这个招式力度不够」。Root 在原固定模型与暖色工程上新增默认关闭的 `power-v1` 动作参数，重新处理反向蓄力、0.20 秒主劈、腰胯先行、前送重心、落脚和约 0.26 秒定势，再回到原中性待机；保留 balanced 路径和所有旧产物。限定 real luna_worker 只负责 phase 标签／对应 QA 与时间速度比较器，Root 审查、修正比较器字段和终段／返步识别并最终运行。养成结算接入尚未开始。

新动作及原待机通过 64 项保存工程检查；新渲染 180 张 RGBA 动作帧，待机复用原 60 帧及其原 `.blend`。17 项时间／速度指标通过，主劈旧采样区间约 0.467 秒、新设定 0.20 秒，躯干峰值转速为旧版约 3.22 倍；第一步离地峰值约 7.48 cm，约 1.667 秒落地。该报告测量源骨骼参数，不声明实际力度已获认可。

透明边界复核显示中性首末 alpha 相同，9–14 个像素最多相差 2／255 色阶；第一次包装按旧版一级阈值中止，实测并对照几何／材质保持检查后改用明确的两级舍入上限，没有重新抠像或修改颜色。时间比较器首轮峰值字段交换、返步和连续 guard 识别问题均已修正，原报告留作历史，最终使用 `power-metrics-v2.json`。

后山实际 Compatibility 两尺寸 77 项／18 张／0 失败及 Web 导出通过，模型、配色、接地阴影与环境关系保持。新本机入口 8800，旧 8799 和旧封存保留；后续浏览器操作与封存结果见[力度修订记录](image-motion/jiang-sword-power-20261023.md)。无新上传、云端调用、积分、费用、安装、提交、push 或公开部署，用户对力度的判断、Windows 和长期性能仍分别待验。

浏览器收尾：默认窄面板实际 224×325，正常／半速练剑后回待机、重复点击、4 静态／恢复、R 重置均实际操作；静态 JPEG 字节相同，控制台无 warn/error。未为截图改变视口；原生两个标准窗口与浏览器面板证据分别记录。最终封存目录 `jiang-sword-power-20261023/review-power-final-v1/`，包含全部本轮可编辑源、媒体、独立场景与复现／QA 并对完整 SHA256 清单读回；用户力度判断仍待反馈。

### 参照剑术示范修订单招剑路（同日）

用户明确认可力度，同时指出剑法怪异。本轮保留 0.20 秒主劈、六秒完整回位、原待机、暖色与同一模型，以国际武联初级剑术劈剑视频为主要参考，重新编排提剑／前劈／副手／收剑、减小躯干侧转；未下载参考视频或接养成结算。Root 主导动作与视觉，real luna_worker 承担来源调查、JSON 检查器及独立只读复核。

当前采用 `motion-v5`。早期候选的剑轴绕后／翻腕及高举副手宽袖鼓包经实际渲染发现后修正；未改服装网格、权重和固定手型。保存工程实际检查 64 项、JSON 动作契约 14 项通过；101 个与 v4 逐骨架矩阵完全相同的帧按源哈希证明复用，另 79 帧重渲，原待机 60 帧复用。总计 240 张 RGBA、媒体完整解码及首末中性边界通过，边界仅 9–16 个像素一级色阶差。

实际 Compatibility 两尺寸 77 项／18 张／0 失败，Web 导出成功，新本机试玩 8802。源动作、参考观察、渲染失败历史、浏览器与最终封存见[剑路记录](image-motion/jiang-sword-jianshu-20261023.md)。旧 8800 及其封存保留；用户仅认可力度，新剑路自然度、Windows 与长期性能继续分别待验。零新云端调用／积分／安装／采购，无 Git 或公开部署。

浏览器检查发现速度按钮焦点会消费空格而再次切速，播放器只对该按钮关闭键盘焦点，重新构建独立 stage；首次图形检查窗口切换超时保留，重试对最终同一源 77 项／18 张／0 失败并重新导出。8802 实际验证半速后空格仍启动练剑，Static 两次 JPEG 字节一致，完整循环／重置继续按实际观察验收，不引用 8801 中间候选当最终结果。

最终 8802 正常／半速回待机、切半速后空格、Static／Resume、重置与控制台检查通过，临时视口恢复，页面保持可试玩。`review-jianshu-final-v1/` 的 416 个文件完整 SHA256 读回通过；默认面板实际 224×325，核对输入时的临时 DOM 为 685×428，两者均与原生两窗口证据分开。

### 五套短剑法本地扩展（2026-10-23）

用户认可8802单式并确认总计五套短剑法。Root沿用同一warm-v4模型、镜头和色调，编排松风（下劈接平刺）、穿云（双刺）、回澜（横抹反斩）、挑月（低扫上挑）、斜影（三段斜击），每套180帧／30fps／6秒，复用60帧待机。real luna_worker承担限定的catalog播放器／包装／字体、JSON检查器和逐招任务卡；Root设计动作、实际渲染与集成验收；JSON数字类型问题由Root发现、Luna按限定任务修正，状态栏由Root补齐。Godot将JSON数值解析为float，已用实际引擎探针验证并接受有限整数值。

五份模型各64项共320项、JSON125项和10组差异通过。167帧骨骼矩阵在1e-8容差内匹配旧素材（实际最大残差1.50e-34），733帧新渲染，83批共591.834秒、0超时；960张RGBA边界检查和5段媒体完整解码通过，各套首末RGBA完全一致。Root实看15个源关键姿态、5张后山合成出剑捕获，未逐帧人工看完900帧。首轮斜影末端剑轴偏差超门槛及挑月低扫方向已改为v2，历史保留。

独立后山新增五个选择按钮，仅空闲且动态时可换；按需持有当前8页动作及3页待机引用，状态栏显示当前剑法。最终两种窗口各122项／22张／0失败（合计244项／44张），旧无catalog消费者headless9项通过；Web9文件共101.83MiB，单一PCK仍包含全部五套。新字体178码点且实际glyph检查无缺失。最终本机入口8804；旧8802及中间8803保留。浏览器与封存完成后见[逐套记录](image-motion/jiang-five-sword-sets-20261023.md)。无正式入口／DemoState结算修改，无新上传、云端生成、积分、安装、采购、Git或公开部署。Windows、长时及新五套用户认可仍分别待验。

五套收尾：最终8804在真实浏览器逐套选择、练剑后回待机，半速、动作中Static／Resume、首尾快捷切换及R重置通过；两次动作暂停JPEG字节一致，控制台无warn/error。临时视口reset已执行，收尾实际DOM685×428；与原生两窗口证据分开。`review-five-sets-final-v1/` 清单1322项及字节数／完整集合SHA256读回PASS（另含清单本身，共1323文件），本机收据 `.local/qa/jiang-five-sword-sets-20261023/finalize-receipt.json`。试玩留在8804，旧版保留；新五套用户认可、Windows与长时未验证。

### 已确认五套动作接入正式养成（2026-10-23）

用户确认五套按8804版本并授权完整练剑／结算／返回闭环。当前主checkout导入既有未提交M1/M2宿主的限定15文件，相关5个既有目标文件先核对d7e3002基线并备份，旧工作树逐文件保持；新五套逐字节复用，资源、OFL字库与复现工具入库。宿主一次结算，表现层仅发完成通知，资源预检早于扣费；保留既有manual稳定键与遍数，每谱一段当前确认组合。状态14、练剑状态81、Tea153、场景路由669项通过，新正式主场景290项检查通过，均无引擎警告／错误。真实渲染／Web／用户试玩结果分别追记至[正式切片](FORMAL_FIVE_SWORD_CYCLE_SLICE.md)，没有Git或公开发布。

正式五套收尾：真实Compatibility两窗口各85项／19张捕获／0失败，导入与Web导出无警告／错误；真实8805五次练习（含Static）、一次休息、精力不足、跨日、重复点击／Esc及重置完整观察通过，控制台空。五次剑术达到50、休息后第五次最终精力24／第2日卯时；页面已重置为新开局并保留供试玩。开发卷构建包9文件约137MiB；源码169消费文件与获批动作包50文件逐SHA256绑定。内部盘写满仅处理一份46MB已验证相同的历史临时输入副本，原路径相对链接、内部原始GLB与外部恢复副本均保持；详细收据、封存与限制见[正式切片](FORMAL_FIVE_SWORD_CYCLE_SLICE.md)。没有Git或公开发布。

正式接入最终封存 `jiang-five-formal-20261023/review-formal-final-v1/` 清单348文件及完整集合SHA256读回PASS（另含清单本身，共349文件）。本机试玩8805已重置并保留；新正式闭环用户认可、Windows、长时和听感分别待验。

### 人物动作与正式养成方法沉淀（2026-10-23）

按用户“先总结沉淀skills”更新仓库级 `game-image-motion-build` 1.1.0、`game-cultivation-build` 0.2.0及方法v2／任务卡。稳定模型直接RGBA与生成视频alpha分路；固定角色／握持、力量与自然剑路、共同待机／回位、差异化catalog、完整依赖缓存、纹理引用与包下载区别进入动作参考。真实宿主定位、结算前资源预检、真实receipt／action ID、busy／完成／返回、正式Static和师傅姿态占用进入养成参考。案例数字与机器路径不提升为全局规则，未复制runtime进skill或安装addon。

本轮记录用户对8805的正向反馈；不执行M3、新动作、构建、云端生成或Git交付。两个技能没有现存全局安装副本，因此只更新仓库发现的版本。两个技能结构检查、185处本地链接与diff空白检查通过；养成包验证19份参考、6个事件节点、10个茶阶段、2个场景物件及固定来源。链接校验器另外通过7个边界用例：默认限制技能目录，显式指定repo后允许仓库内文档／同级技能，继续拒绝越界、符号链接逃逸与缺失目标。独立Luna只读演练覆盖扩到七套、材质变化后的缓存、审阅Static接入正式流程及移动端性能宣称四种情境；按演练反馈补明源帧与合成产物的缓存边界。这些属于方法／结构验证，未重新运行游戏，也不补齐设备试玩门槛。476个运行代码、资源和工具文件逐SHA256保持；验证收据位于 `.local/qa/skill-distill-20261023/validation.json`。

### 养成模式引擎：方向与第一版边界（2026-10-23）

用户倾向把后续工作转向“添加人物、场景、剧情即可制作游戏”的养成引擎。本轮以 `tiered-coding` 由Root负责范围与架构、real Luna只读盘点源码：当前结算、物品、动作与场景组件已有可用基础；场景、人物入口、行动和Tea推进仍有专用绑定，无通用内容包入口或游戏存读档。

新增[引擎 v0.1 范围与验收](CULTIVATION_ENGINE_V0_PLAN.md)，记录共用运行层／内容包／制作工具职责；首个建议里程碑为E1：同一运行代码加载蜀山基础包及第二个最小验证包，完成行动、选择、结果、返回与存读档。E2再迁移完整动作／Tea，E3补内容工具。该安排为实施提案；本轮仅保存方向与方案，运行代码、现有试玩与存档状态未改变，未执行构建、云端生成或Git交付。验证收据归 `.local/qa/cultivation-engine-direction-20261023/`。

### 养成引擎 v0.1：已授权 E1 双包试玩（同日）

用户进一步授权同一内核运行两包、完整养成循环及存读档。新增独立 `addons/cultivation_mode`、`games/shu_entry` 与 `games/stream_study`，数据提供人物／地点／属性／规则／普通事件；通用界面只呈现，EngineSession原子结算并保存真实回执。预检、陈旧回调／重复输入保护、对话占用、一次性加成和目标达成后继续养成均实现。完整Tea／五套表现未迁移；旧正式476文件逐SHA256保持。

最终同源184项状态／存档检查0失败，两种真实窗口各464项鼠标／排版检查、18张捕获、0失败。锁定Godot导入与Web导出无警告／错误。真实8806浏览器分别完成请教／练剑、提示／读书及结算，保存后刷新恢复两包各自数值、地点、时辰、结果和札记，继续行动无重复加成；再次读取蜀山确认隔离，控制台warn/error为空。真实浏览器画布尺寸单独记录，不冒充原生960×600或1152×720证据。

共用源43文件绑定独立stage，Web7文件共53,666,215字节；新OFL字体602码点覆盖检查通过。首轮JSON整数读回、立绘边距／前景，以及验收脚本布局更新后的点击时机问题均已修正，候选历史保留。制作命令、最终来源、存档边界和完整分层记录见[切片](CULTIVATION_ENGINE_V0_SLICE.md)。本机入口8806已打开保留，旧8805保持。下一验收点为用户分别试玩两包与存档续玩，E2／编辑器、Windows、声音和长期表现保持未验证；无新上传、云端费用、依赖安装、Git或公开部署。

### 养成引擎 v0.2 第一片：内容包五剑循环（同日）

用户授权五套获批动作通过内容包接入新引擎，完成动作／结算／返回／存档续玩。新增可选motions数据、通用图集预检与播放器、performing阶段及当前run／operation完成门禁；EngineSession保持唯一数值权威，扣费前完成资源预检，安全结果页读档不重播／计奖。蜀山包声明五套动作、剑术属性和独立次数；溪亭不声明动作，使用同一内核。新入口和v0.2用户目录独立，旧8805、8806与旧存档保持。完整Tea、天气／生趣、编辑器未迁移。

Root负责合同、资源加载、构建、集成和最终验收，real Luna承担限定的状态、播放器／界面、内容和测试。最终同源基础状态184项、动作状态179项，共363项0失败；真实Compatibility两个窗口各277项／20张捕获／0失败，共554项／40张。锁定Godot导入及Web导出无引擎警告／错误，98个消费文件绑定最终stage；Web7文件114,954,459字节，字体658码点无缺字。原正式476文件、溪亭JSON及v0.1封存43个消费文件逐SHA256保持。动作50个获批文件90,810,703字节逐字节复用。

真实8807浏览器逐套完成五剑，精力不足／休息／跨日与返回听雨廊均观察，最终剑术50、精力24、第2日卯时、每套一次。第一套和五套完成后分别保存并立即刷新，精确恢复原结果且无重播／重复计奖。溪亭读书65／8／第1日暮同样保存刷新成功；重新加载蜀山保持24／50及各一次，确认存档隔离。控制台warn/error为空；浏览器762×429原始捕获与原生标准窗口分别记录，不冒称手机或Windows验证。试玩页最终回到后山新局100／0／五套0次并保存，供用户直接选择。

失败候选保留：改名测试遗漏两个speaker引用由Root修正夹具；离屏原生QA的process帧数超时在实时时钟只推进约1.4秒时提前中止，改为真实时钟期限、QA限60fps及稳定点击矩形后完整通过。运行源码冻结后仅重绑修订的QA文件，保留旧测试源码与对应收据并重跑状态／两尺寸／Web。播放器待机起招与回中性停留经限定修订；独立审查的最近动作纹理引用由Root确定为有界缓存（待机＋最近一段，另一动作替换、离场释放），无全五套累积；整体Web包仍下载全部资源。

最终来源、复现、候选诊断、分层证据和同卷可恢复快照见[本轮切片](CULTIVATION_ENGINE_V02_SWORD_SLICE.md)，本机收据归`.local/qa/cultivation-engine-v02/`。仓库技能绑定同步实际v0.2 API，未复制runtime或安装全局副本。下一验收点为用户试玩当前五剑循环和刷新续玩；Windows、听感、长期表现与新版本用户认可保持未验证。无新上传、云端调用、积分、费用、依赖安装、Git提交／push或公开发布。

## 2026-10-24 · X1 P1b 承平城镇适配

从Shu codex/x1-shu-integration-plan / e1e682a继续，实际pwd /home/x1-lite/games/shu、whoami x1-lite、Bash，开始clean；先确认18812／18813及原生窗口仍运行，未覆盖旧入口。完整审查两仓必读资料，以承平固定a4a6c1c的navigation/location_controller/world_state及数据／测试为来源，选择性适配四邻接AStar、共用膨胀障碍、接近终点与到达后单次交互。承平没有统一原创代码LICENSE，本片按用户两仓适配授权记录，不伪称MIT或CC0；未复制其素材或剧情。

新增独立包、v04入口、town_mode_view/walker/navigation及walks合同；EngineSession逐帧提交合法整数脚点，只更改位置与revision，互动核对run/revision/phase/scene/距离/通路后由原行动事务结算。旧包14字段与原指纹保持，新包仅加schema1 exploration位置表，内容和应用目录独立，不迁旧档。全身四向人物、街景为原创程序简绘；原听教、五剑、复命、溪亭及存档规则保留。

并行只读审查发现薄墙格网边漏检、高fps逐帧取整停步、奇数格距半像素路点及障碍内互动锚点合同缺口，分别修为精确网格边碰撞、跨帧距离预算、偶数格距和可走锚点校验。原生检查注入真实Godot鼠标事件，不冒称物理输入或浏览器；浏览器工具inventory为空、设备听感等仍未验收。最终同源stage、各测试计数、首次导入退出异常与重试、产物／服务及复现步骤完整记录在[P1b切片](P1B_TOWN_WALK_SLICE.md)。本轮无提交、push、main合并或公开部署。

## 2026-10-24 · P1b混合场景适配

在X1 Shu现有dirty P1b基础继续，承平固定a4a6c1c只读。新增表现子类复用原walker，摄像机反投影得到旧逻辑脚点，原Session仍唯一结算；3D舞台与原创SVG人物素材独立于内容指纹。原town JSON及5个核心文件保持原字节，旧stage真实writer生成的隔离档在新UI继续，原生custom userdir不变。SubViewport部分固定Godot MIT原文与承平原创代码用户授权分别记录，未复制源人物／地图／剧情。

按首图修正偏黄高光、街外纹理波纹与脚点接地。最终stage-a1adc95d2b7a绑定195输入，1065状态、85跨stage兼容、两尺寸384原生输入和192导出PCK输入均0失败；release默认UI另有5帧启动证据。原生试玩与Web本机服务已启动，18814/hd2d/仅新增指向新Web产物的同源路径，旧页面13文件／PID保持。浏览器未能实际操作，不以源码推断替代IndexedDB继续／刷新验收。完整产物、SHA256、失败QA候选、命令与边界见[本轮切片](P1B_TOWN_HD2D_SLICE.md)。未提交、推送或公开部署。

## 2026-10-24 · 用户授权源码归档

用户在混合场景交付后明确要求“保存项目快照，并告诉我合并后的本地开发路径”。据此将P1b行走／存档合同与混合场景表现一并提交到当前`codex/x1-shu-integration-plan`，正常推送origin，不强推、不自行合并main，不触碰旧试玩服务。Git fetch确认原分支与e1e682一致、main仍3916899；发布工作区仅含本轮源码／原创资源／来源与验证文档，忽略产物及用户档不入库。源／stage哈希及现有1065状态、85兼容、384原生输入和192 PCK检查保持，不因纯文档／归档重复构建。持续开发路径为`/home/x1-lite/games/shu`，入口`scenes/demos/cultivation_engine_v05_town_hd2d.tscn`；承平保持独立来源。详见[归档说明](X1_TOWN_INTEGRATION_HANDOFF.md)。

## 2026-10-24 · main统一源码与分支清理

用户随后明确要求“清理其他 branch，让 main 作为 source of truth”。PR #13 从已核对的 `a25f6fb` 采用 merge 合并为 `34051e4`，保留全部历史；合并tree与该已验证候选完全一致。主副本 `/home/x1-lite/games/shu` 已切回 `main` 并快进同步远端。逐个确认祖先关系后原子删除8个已合并远端 `codex/` 分支，并安全删除本地城镇分支；没有强推或覆盖独有源码。

public playtest hosting API确认 `playtest publishing branch` 正在发布原公开试玩，故只保留它作为生成产物分支，head与配置未改；`main`是唯一开发源码基准。更新当前入口与工作约定，历史阶段记录保留。此轮仅文档及Git操作，检查文档链接、diff、来源哈希、提交可达与远端／本地一致性，不重复游戏构建或补签试玩验收。具体分支清单及入口见[归档说明](X1_TOWN_INTEGRATION_HANDOFF.md)。
