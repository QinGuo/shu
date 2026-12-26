# X1 Lite 主开发环境

客户端日期：2026-10-24，America/Los_Angeles。本页是后续工作的本机入口；[原交接快照](X1_LITE_HANDOFF.md)保存 Mac 成果汇合的来源，[整合规划](CHENGPING_INTEGRATION_PLAN.md)保存《蜀》养成与《承平》城镇系统的接入顺序。

## 开发位置与源码基准

- 主开发机：X1 Lite，Fedora 44 KDE 原生 Linux，实际用户 `x1-lite`，当前执行 shell 为 Bash；未发现 PowerShell。
- 《蜀》主工作副本（Canonical Path）：`/home/x1-lite/Work/agy/games/shu`（原 `/home/x1-lite/games/shu` 副本已于 2026-12-16 合并并删除；下方早期交接步骤中提及的旧路径为历史记录），`origin` 为 `https://github.com/QinGuo/shu.git`（任何来自 X1 Lite 的项目统一推送至 `https://github.com/QinGuo`，旧 `jggagi/shu` 远端已弃用）。
- 本次全历史 clone 的初始基线：`main` / `391689938173e3dc9d8d59fd6d4531a13a5c7e16`，已含 Mac 快照 `bf2afa5` 和原远端 `7ef9ec1`。初始工作区干净；原文档及城镇分支 `codex/x1-shu-integration-plan` 已通过 PR #13 合并并删除，此处仅保留来源快照。
- 单目录统一结构（2026-12-25 收敛完成）：本机仅保留 `/home/x1-lite/Work/agy/games/shu` 一个游戏工作目录。原独立 `sub` 仓库的全部 35 组支线原稿已合入本仓库 `story/sub/` 并移除外部副本；原《承平》本地参考副本（`0.3.5-alpha`，`codex/vertical-slice` / `a4a6c1cc1ed9ab4ad7d49291bc8b8d7222c9f6c6`）已删除本地目录，需要溯源时查阅远端 `https://github.com/QinGuo/chengping.git`。
- `origin/main` 是唯一源码基准，主工作副本当前使用 `main` 并跟踪 `origin/main`。后续需要临时功能分支时从最新远端 `main` 建立 `codex/` 分支，获授权合并后删除并回到 `main`；上面的 SHA 是来源快照，不是要求永久停留的版本。已有修改或分叉先审阅，不能强制重置。`gh-pages` 只保留既有公开试玩产物，不能作为开发起点。
- Mac mini 停止《蜀》的后续编辑、构建和功能开发，仅保留既有源码、制作源工程、素材中间件、QA 和存档；可继续作为访问 X1 桌面的客户端。Windows 保留为目标平台，实际验收另行执行。

源码通过 Git 交换已提交内容；每机 `.git`、`.godot`、构建与存档独立。接入《承平》时按清单审查、适配选定模块和数据并保留来源，不以目录覆盖或整仓历史合并代替系统迁移。

## 本轮已实测的工具条件

| 项目 | X1 实测结果 |
| --- | --- |
| Godot | `4.7.2.stable.official.ed1daf0bf`，Standard / GDScript；项目 `.engine-version` 为 `4.7.2` |
| 实际引擎 | `/opt/agent-creator/godot/bin/godot` |
| 命令包装器 | `/home/x1-lite/.local/bin/godot`，指向既有 `set-up/scripts/creator-godot.py`；没有在本轮修改包装器或全局配置 |
| 导出模板 | 已有 `4.7.2.stable`，包含 Web 单线程 release/debug、Linux x86_64 模板；引擎及抽查模板的 SHA256 与既有官方来源 manifest 一致 |
| 基础工具 | Python 3.14.8、Git 2.56.0、Git LFS 3.8.1、Node 24.18.0；Chrome、Firefox、FFmpeg、Inkscape、ImageMagick 已存在 |
| 资源 | Ryzen 7 255 / Radeon 780M，约 29 GiB 内存；检查时磁盘约 800 GiB 可用，属于瞬时容量记录 |
| 桌面 | KDE Wayland 会话活跃；当前 agent shell 未设置 `DISPLAY` / `WAYLAND_DISPLAY`，不代表图形试玩已经通过 |
| 音频 | PipeWire 可访问，检查时只有 `auto_null` 输出；远程设备发声与人物听感未验证 |

现有引擎与模板满足首次验证的版本条件，无需重新安装或升级。运行 Git 中选定的 PNG 图集、JSON、WAV 和字体不需要云端密钥、Blender 或再次生成素材。素材再制作工具及源工程是否齐备是另一项检查，不能从游戏可运行推定。

## 当前游戏入口

| 入口 | 实际范围 |
| --- | --- |
| `scenes/demos/cultivation_engine_v274_bridge_staff.tscn` | 石桥棍手用前后脚承接挥棍，棍尖按实际受击格落到药篓，可近看重放。[试玩](http://127.0.0.1:18820/bridge-staff/) · [切片](DEVELOPMENT.md#2026-12-02--桥上看棍) |
| `scenes/demos/cultivation_engine_v273_bridge_guard_footwork.tscn` | 石桥复用听岚交替落脚，实际护篓时先站稳架剑，接触后更新药篓耐久，支持原战报重放。[试玩](http://127.0.0.1:18820/bridge-guard-footwork/) · [切片](DEVELOPMENT.md#2026-12-02--桥头架剑) |
| `scenes/demos/cultivation_engine_v272_courtyard_footwork.tscn` | 松院听岚移步交替着地，木轮撞中时屈身收势，动作可在实战记录中重放。[试玩](http://127.0.0.1:18820/courtyard-footwork/) · [切片](DEVELOPMENT.md#2026-12-02--听岚落脚) |
| `scenes/demos/cultivation_engine_v271_courtyard_mentor_archive.tscn` | 听雨廊原师父点评可免费打开松院首胜的对应实战，返回同一句。[试玩](http://127.0.0.1:18820/courtyard-mentor-archive/) · [切片](DEVELOPMENT.md#2026-12-02--廊下展阵) |
| `scenes/demos/cultivation_engine_v270_courtyard_eaves.tscn` | 松院增加檐下木作、纸灯、侧光实影和浅色细纹石板。[试玩](http://127.0.0.1:18820/courtyard-eaves/) · [切片](DEVELOPMENT.md#2026-12-02--松院廊影) |
| `scenes/demos/cultivation_engine_v269_courtyard_departure.tscn` | 松院预演在石板上比较原锁格与冲空前弟子所在格，采用分工后可实战核对。[试玩](http://127.0.0.1:18820/courtyard-departure/) · [切片](DEVELOPMENT.md#2026-12-02--松院引冲) |
| `scenes/demos/cultivation_engine_v268_courtyard_impact.tscn` | 松院以格边短牌和贴地扬尘区分实战撞中和冲空，支持近看重放两种结果。[试玩](http://127.0.0.1:18820/courtyard-impact/) · [切片](DEVELOPMENT.md#2026-12-02--松院识冲) |
| `scenes/demos/cultivation_engine_v267_bamboo_canopy.tscn` | 竹径新增近景与远岸竹叶、蕨丛、投影和风动，交手时收起常态棋格。[试玩](http://127.0.0.1:18820/bamboo-canopy/) · [切片](DEVELOPMENT.md#2026-12-02--竹径林荫) |
| `scenes/demos/cultivation_engine_v266_receipt_layout.tscn` | 养成回报操作按中栏宽度换行，支持 Tab 跨行，练剑回报两侧保持可见。[试玩](http://127.0.0.1:18820/receipt-layout/) · [切片](DEVELOPMENT.md#2026-12-02--回报排版) |
| `scenes/demos/cultivation_engine_v265_first_duel_archive.tscn` | 从首胜回报或听雨廊回看剑坪实战，支持挡伤、首次交手与原近看重放。[试玩](http://127.0.0.1:18820/first-duel-archive/) · [切片](DEVELOPMENT.md#2026-12-02--剑坪留招) |
| `scenes/demos/cultivation_engine_v264_pine_duel_rehearsal.tscn` | 练松风后按实际已学剑式免费切磋，实战挡伤可回看，可带原阵进入首战。[试玩](http://127.0.0.1:18820/pine-duel-rehearsal/) · [切片](DEVELOPMENT.md#2026-12-02--松风试锋) |
| `scenes/demos/cultivation_engine_v263_bridge_arrival_preview.tscn` | 石桥照面预演所指命令的首拍落脚、目标和药篓受击，开打收网格，复盘恢复。[试玩](http://127.0.0.1:18820/bridge-arrival-preview/) · [切片](DEVELOPMENT.md#2026-12-02--桥上择步) |
| `scenes/demos/cultivation_engine_v262_courtyard_portrayal.tscn` | 松院照面、石坪布阵和收网格的自动交手，复盘保留实战格位，包含竹径问阵。[试玩](http://127.0.0.1:18820/courtyard-portrayal/) · [切片](DEVELOPMENT.md#2026-12-01--松院临阵) |
| `scenes/demos/cultivation_engine_v260_trial_morning_review.tscn` | 竹径战报直接回看实际定桩挡伤或活步移格，并展示同阵推演。[试玩](http://127.0.0.1:18820/trial-morning-review/) · [切片](DEVELOPMENT.md#2026-12-01--竹径验晨课) |
| `scenes/demos/cultivation_engine_v259_journey_morning_handoff.tscn` | 首程实际回报可接归廊记行、确认跨日与同场景晨课。[试玩](http://127.0.0.1:18820/journey-morning-handoff/) · [切片](DEVELOPMENT.md#2026-12-01--归廊晨课) |
| `scenes/demos/cultivation_engine_v258_courtyard_route_choice.tscn` | 松院冲阵并排预演两条分工，指向选项查看棋盘锁格，点选后实打复盘。[试玩](http://127.0.0.1:18820/courtyard-route-choice/) · [切片](DEVELOPMENT.md#2026-12-01--松院试路) |
| `scenes/demos/cultivation_engine_v257_courtyard_charge.tscn` | 松院破栅和实际冲撞格留到拍末，收场可直达原锁格并切到对应结果。[试玩](http://127.0.0.1:18820/courtyard-charge/) · [切片](DEVELOPMENT.md#2026-12-01--松院观阵) |
| `scenes/demos/cultivation_engine_v256_bridge_delivery_handoff.tscn` | 正式交割把药篓耐久和退阵写入药铺回条，返廊后可直接免费复命。[试玩](http://127.0.0.1:18820/bridge-delivery-handoff/) · [切片](DEVELOPMENT.md#2026-12-01--石桥交账) |
| `scenes/demos/cultivation_engine_v255_trial_archive.tscn` | 正篇竹径从行动回报和听雨廊打开带校验的逐拍战报。[试玩](http://127.0.0.1:18820/trial-archive/) · [切片](DEVELOPMENT.md#2026-12-01--竹径留报) |
| `scenes/demos/cultivation_engine_v254_bamboo_rock_preview.tscn` | 点竹径山石查看双方首次绕行，换位时保留石头并重算来路。[试玩](http://127.0.0.1:18820/bamboo-rock-preview/) · [切片](DEVELOPMENT.md#2026-12-01--竹径看路) |
| `scenes/demos/cultivation_engine_v253_bridge_route.tscn` | 石桥布阵点敌人或药篓查看当前路线、首次交锋及耐久。[试玩](http://127.0.0.1:18820/bridge-route/) · [切片](DEVELOPMENT.md#2026-12-01--石桥探路) |
| `scenes/demos/cultivation_engine_v252_paused_beat_summary.tscn` | 自动交手暂停时，四处战场显示最近已完成拍次的关键动作。[试玩](http://127.0.0.1:18820/paused-beat-summary/) · [切片](DEVELOPMENT.md#2026-12-01--拍末战况) |
| `scenes/demos/cultivation_engine_v251_courtyard_terrain.tscn` | 松院可点三维木栅和矮墙查看占格、首击与当前南路。[试玩](http://127.0.0.1:18820/courtyard-terrain/) · [切片](DEVELOPMENT.md#2026-12-01--松院辨路) |
| `scenes/demos/cultivation_engine_v250_sword_court_clay.tscn` | 正篇和免费剑坪共用双层青瓦屋面，正式切磋回报在一处完整显示。[试玩](http://127.0.0.1:18820/sword-court-clay/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪青瓦) |
| `scenes/demos/cultivation_engine_v249_court_debrief_handoff.tscn` | 松院首胜接回廊原阵图、问剑题目与到镇时辰，含存档续玩。[试玩](http://127.0.0.1:18820/court-debrief-handoff/) · [切片](DEVELOPMENT.md#2026-12-01--阵后问剑) |
| `scenes/demos/cultivation_engine_v248_formation_beat_step.tscn` | 四处战场可暂停、单拍、续播，松院第二拍可停在实际锁格。[试玩](http://127.0.0.1:18820/formation-beat-step/) · [切片](DEVELOPMENT.md#2026-12-01--单拍观阵) |
| `scenes/demos/cultivation_engine_v247_duel_loss_journey.tscn` | 剑坪败局保留实际首伤，同屏显示下山与重试后的到镇时辰及药铺开放状态。[试玩](http://127.0.0.1:18820/duel-loss-journey/) · [切片](DEVELOPMENT.md#2026-12-01--败后择程) |
| `scenes/demos/cultivation_engine_v246_battlefield_cover.tscn` | 「初次下山」封面用当前实战画面和说明呈现剑坪、松院、石桥、竹径演练，可返回当前修行及继续首程。[试玩](http://127.0.0.1:18820/battlefield-cover/) · [切片](DEVELOPMENT.md#2026-12-01--四处战场) |
| `scenes/demos/cultivation_engine_v245_sword_court_ground.tscn` | 剑坪试招、切磋与复试在地面显示实际落脚、直刺剑路及回澜的山石阻挡，近景可重放。[试玩](http://127.0.0.1:18820/sword-court-ground/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪剑路) |
| `scenes/demos/cultivation_engine_v244_bamboo_footpath.tscn` | 竹径守篓标出实际落脚和擦身经过的山石格，复盘可逐步近看重放。[试玩](http://127.0.0.1:18820/bamboo-footpath/) · [切片](DEVELOPMENT.md#2026-12-01--竹径绕石) |
| `scenes/demos/cultivation_engine_v243_bridge_ground.tscn` | 石桥演练、首趟和补运显示实际落脚的贴地箭头，分格标出棍击药篓与同伴挡伤。[试玩](http://127.0.0.1:18820/bridge-ground/) · [切片](DEVELOPMENT.md#2026-12-01--石桥接应) |
| `scenes/demos/cultivation_engine_v242_court_arrivals.tscn` | 剑坪首胜后并列预计三条到镇路线，练剑与松院实际收场后可按原时辰继续下山。[试玩](http://127.0.0.1:18820/court-arrivals/) · [切片](DEVELOPMENT.md#2026-12-01--首胜择程) |
| `scenes/demos/cultivation_engine_v241_courtyard_ground.tscn` | 松院简阵开打后压淡普通六角格，实际移步以贴地箭头和落点呈现，锁格、命中和复盘跟随原事件。[试玩](http://127.0.0.1:18820/courtyard-ground/) · [切片](DEVELOPMENT.md#2026-12-01--松院足迹) |
| `scenes/demos/cultivation_engine_v240_duel_pine_followup.tscn` | 剑坪首胜后可直接闯松院、练松风再带招入阵或返廊，沿用原回执、时辰与存档。[试玩](http://127.0.0.1:18820/duel-pine-followup/) · [切片](DEVELOPMENT.md#2026-12-01--胜后习松风) |
| `scenes/demos/cultivation_engine_v239_duel_terrain.tscn` | 剑坪布阵点石显示实际障碍，穿云受阻与回澜退路随站位显示，复盘标出实际阻挡点。[试玩](http://127.0.0.1:18820/duel-terrain/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪辨石) |
| `scenes/demos/cultivation_engine_v238_duel_arrival.tscn` | 剑坪正式切磋、复试和封面首次试招先照面，比较进身、守位的实际首拍，再原地展开六角格。[试玩](http://127.0.0.1:18820/duel-arrival/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪照面) |
| `scenes/demos/cultivation_engine_v237_courtyard_contacts.tscn` | 松院免费与正篇在实际接触格旁显示失血、挡伤和退阵，多目标逐格提示，近景可重放。[试玩](http://127.0.0.1:18820/courtyard-contacts/) · [切片](DEVELOPMENT.md#2026-12-01--松院见招) |
| `scenes/demos/cultivation_engine_v236_courtyard_simple.tscn` | 松院免费及正篇默认显示分工、落位格和选中弟子的下一步，可直接交换分工。完整推演通过「布阵详情」进入。[试玩](http://127.0.0.1:18820/courtyard-simple/) · [切片](DEVELOPMENT.md#2026-12-01--松院简阵) |
| `scenes/demos/cultivation_engine_v235_bridge_arches.tscn` | 石桥正式护药和免费演练使用四孔石拱及近水，保持同一布阵、实际走位和逐拍复盘。[试玩](http://127.0.0.1:18820/bridge-arches/) · [切片](DEVELOPMENT.md#2026-12-01--石桥拱影) |
| `scenes/demos/cultivation_engine_v234_courtyard_south.tscn` | 松院石坪与南阶石路更新材质，实战可跟踪实际绕行与入阵，两名弟子都可重放南路移步。[试玩](http://127.0.0.1:18820/courtyard-south/) · [切片](DEVELOPMENT.md#2026-12-01--松院南路) |
| `scenes/demos/cultivation_engine_v233_bamboo_ground_light.tscn` | 竹径正式和免费守篓共用土路磨损、碎石与跟随模型的贴地柔影，实战和复盘都可看击退。[试玩](http://127.0.0.1:18820/bamboo-ground-light/) · [切片](DEVELOPMENT.md#2026-12-01--竹径地影) |
| `scenes/demos/cultivation_engine_v232_formation_keyboard.tscn` | 竹径、剑坪、松院和石桥支持 Tab 进入棋盘，方向键选格、回车落位或换位、End 聚焦开打。[试玩](http://127.0.0.1:18820/formation-keyboard/) · [切片](DEVELOPMENT.md#2026-12-01--键盘布阵) |
| `scenes/demos/cultivation_engine_v231_bamboo_rehearsal.tscn` | 竹径免费和正篇收场可直达实际失守或首伤，保留站位与剑式实际换令并比较耐久。[试玩](http://127.0.0.1:18820/bamboo-rehearsal/) · [切片](DEVELOPMENT.md#2026-12-01--竹径换令) |
| `scenes/demos/cultivation_engine_v230_bamboo_arrival.tscn` | 竹径免费与正式守篓先看听岚立绘，选择迎敌或守篓，预看实际首拍并带令布阵。[试玩](http://127.0.0.1:18820/bamboo-arrival/) · [切片](DEVELOPMENT.md#2026-12-01--竹径照面) |
| `scenes/demos/cultivation_engine_v229_bamboo_terrain.tscn` | 竹径免费与正式守篓共用石阶、土路与场内山石，点击山石可查看实际阻挡格。[试玩](http://127.0.0.1:18820/bamboo-terrain/) · [切片](DEVELOPMENT.md#2026-12-01--竹径石阶) |
| `scenes/demos/cultivation_engine_v228_bamboo_details.tscn` | 免费与正篇竹径默认精简布阵，首击和同阵对照在「布阵详情」中。[试玩](http://127.0.0.1:18820/bamboo-details/) · [切片](DEVELOPMENT.md#2026-12-01--竹径简阵) |
| `scenes/demos/cultivation_engine_v227_knot_return.tscn` | 学扣绳回报可沿原街路返山，竹径可同阵比较紧结作用并回看实际修复。[试玩](http://127.0.0.1:18820/knot-return/) · [切片](DEVELOPMENT.md#2026-12-01--扣绳返山) |
| `scenes/demos/cultivation_engine_v226_duel_town_route.tscn` | 初到后山可比较切磋与练剑切磋后的到镇时辰，沿原返廊和下山行动抵达药铺。[试玩](http://127.0.0.1:18820/duel-town-route/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪与药铺) |
| `scenes/demos/cultivation_engine_v225_first_duel_route.tscn` | 师父对话回报可赴后山，抵达后可直接切磋或先练松风再携剑切磋。[试玩](http://127.0.0.1:18820/first-duel-route/) · [切片](DEVELOPMENT.md#2026-12-01--听教赴剑坪) |
| `scenes/demos/cultivation_engine_v224_duel_exchange.tscn` | 剑坪试招和正篇切磋显示出手、气血变化与挡伤，收场直达第一击。[试玩](http://127.0.0.1:18820/duel-exchange/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪过招) |
| `scenes/demos/cultivation_engine_v223_bamboo_pine.tscn` | 后山正式习得松风剑后，竹径可同阵对照起手，并跳到本局实际挡伤。[试玩](http://127.0.0.1:18820/bamboo-pine/) · [切片](DEVELOPMENT.md#2026-12-01--竹径验松风) |
| `scenes/demos/cultivation_engine_v222_wooden_winning_pine.tscn` | 符合守势条件的正篇首胜回报可原阵免费试松风，对照正式战报，再选择原松风剑功课。[试玩](http://127.0.0.1:18820/wooden-winning-pine/) · [切片](DEVELOPMENT.md#2026-12-01--松院续学) |
| `scenes/demos/cultivation_engine_v221_courtyard_trial_compare.tscn` | 松院收场可直达实际首伤。免费演阵可恢复试落前完整开局再打一场，对照两局。[试玩](http://127.0.0.1:18820/courtyard-trial-compare/) · [切片](DEVELOPMENT.md#2026-12-01--松院验阵) |
| `scenes/demos/cultivation_engine_v220_courtyard_drag_preview.tscn` | 松院拖动落位前可对照原阵和试落前四拍的首伤与气血，同伴格按交换试算。[试玩](http://127.0.0.1:18820/courtyard-drag-preview/) · [切片](DEVELOPMENT.md#2026-12-01--松院试落) |
| `scenes/demos/cultivation_engine_v219_courtyard_route_dialogue.tscn` | 照面对白同时标出实际松木栅、南路和两人起手路线；悬停或 Tab 比较、点选后布阵。[试玩](http://127.0.0.1:18820/courtyard-route-dialogue/) · [切片](DEVELOPMENT.md#2026-12-01--松院指路) |
| `scenes/demos/cultivation_engine_v218_wooden_replay_archive.tscn` | 正式松院首胜回报与听雨廊可打开同一场 3D 逐拍战报，随正篇存档保存。[试玩](http://127.0.0.1:18820/wooden-replay-archive/) · [切片](DEVELOPMENT.md#2026-12-01--松院留报) |
| `scenes/demos/cultivation_engine_v217_jiang_battle_costume.tscn` | 松院、剑坪、石桥、竹径使用砚秋的原画服装版 3D 模型，实战与近看使用同一套剑术动作。[试玩](http://127.0.0.1:18820/jiang-costume/) · [切片](DEVELOPMENT.md#2026-12-01--砚秋战衣) |
| `scenes/demos/cultivation_engine_v216_courtyard_exchange_readout.tscn` | 松院交手右上显示当前出手、受击、守势和木轮结果，逐拍复盘可回看同一击。[试玩](http://127.0.0.1:18820/courtyard-exchange-readout/) · [切片](DEVELOPMENT.md#2026-12-01--松院来招) |
| `scenes/demos/cultivation_engine_v215_courtyard_pine_shadows.tscn` | 松院五株松树用成簇针叶和实时投影。照面、布阵、交手与复盘共用此场景。[试玩](http://127.0.0.1:18820/pine-shadows/) · [切片](DEVELOPMENT.md#2026-12-01--松影入院) |
| `scenes/demos/cultivation_engine_v214_pine_lesson.tscn` | 正篇免费试松风后可翻谱修习，从练剑回报按试招阵谱闯正式冲阵。[试玩](http://127.0.0.1:18820/pine-lesson/) · [切片](DEVELOPMENT.md#2026-12-01--松风入谱) |
| `scenes/demos/cultivation_engine_v213_south_form.tscn` | 松院可同阵免费试松风剑。实打后对照留阵气血并跳到守势挡伤。[试玩](http://127.0.0.1:18820/south-form/) · [切片](DEVELOPMENT.md#2026-12-01--松风留阵) |
| `scenes/demos/cultivation_engine_v212_courtyard_south_step.tscn` | 免费松院受阻后可试摆一人。画出原格和新格，实打后对照两局的入阵和收场。[试玩](http://127.0.0.1:18820/courtyard-south-step/) · [切片](DEVELOPMENT.md#2026-12-01--南路试摆) |
| `scenes/demos/cultivation_engine_v211_courtyard_bottleneck.tscn` | 松院收场可跳到实战第一次南路受阻，在原棋盘显示停步格和占道格。[试玩](http://127.0.0.1:18820/courtyard-bottleneck/) · [切片](DEVELOPMENT.md#2026-12-01--松院卡口) |
| `scenes/demos/cultivation_engine_v210_courtyard_roles.tscn` | 在松院对白中决定谁破栅、谁走南路。亮格后两张预演卡可换整组分工，同阵实打看差异。[试玩](http://127.0.0.1:18820/courtyard-roles/) · [切片](DEVELOPMENT.md#2026-12-01--松院分路) |
| `scenes/demos/cultivation_engine_v209_courtyard_arrival.tscn` | 进松院先看原地照面和听岚立绘，再展开六角布阵。西侧回廊延伸到画框边缘。[试玩](http://127.0.0.1:18820/courtyard-arrival/) · [切片](DEVELOPMENT.md#2026-12-01--松院照面) |
| `scenes/demos/cultivation_engine_v208_bridge_relay_lineup.tscn` | 石桥失守回报的成功演练可以记下两人格位，后续在轻篓补运布阵中核对和采用。[试玩](http://127.0.0.1:18820/bridge-relay-lineup/) · [切片](DEVELOPMENT.md#2026-12-01--带阵补运) |
| `scenes/demos/cultivation_engine_v207_bridge_report_redeployment.tscn` | 石桥复命可在原战场按师父建议试摆一人，确认后免费实打，再回原回报。[试玩](http://127.0.0.1:18820/bridge-report-redeployment/) · [切片](DEVELOPMENT.md#2026-12-01--廊下换位) |
| `scenes/demos/cultivation_engine_v206_bridge_actual_comparison.tscn` | 石桥布阵与同阵换令收场对照药篓和退阵，两局各自复盘后回对照。[试玩](http://127.0.0.1:18820/bridge-actual-comparison/) · [切片](DEVELOPMENT.md#2026-12-01--石桥两局) |
| `scenes/demos/cultivation_engine_v205_bridge_retreat_motion.tscn` | 石桥两名弟子在实际最后一击后低身收剑，格边提示退阵，近看复盘重放同一动作。[试玩](http://127.0.0.1:18820/bridge-retreat-motion/) · [切片](DEVELOPMENT.md#2026-12-01--桥上退阵) |
| `scenes/demos/cultivation_engine_v204_linked_courtyard.tscn` | 正篇和免费松院的南阶接山道，近景松竹与东墙延伸到棋区外，交手镜头留出入口。[试玩](http://127.0.0.1:18820/linked-courtyard/) · [切片](DEVELOPMENT.md#2026-12-01--松院山道) |
| `scenes/demos/cultivation_engine_v202_bridge_aftermath.tscn` | 石桥收场对白与复命读取实际退阵，底栏可直达最后一击。[试玩](http://127.0.0.1:18820/bridge-aftermath/) · [切片](DEVELOPMENT.md#2026-12-01--桥后回话) |
| `scenes/demos/cultivation_engine_v201_bridge_arrival_orders.tscn` | 石桥照面可直接选听岚迎敌或守篓，木牌试阵出发可沿用原阵。[试玩](http://127.0.0.1:18820/bridge-arrival-orders/) · [切片](DEVELOPMENT.md#2026-12-01--桥头分工) |
| `scenes/demos/cultivation_engine_v200_bridge_arrival_scene.tscn` | 正篇首趟、补运和封面石桥演练先在实际战场用听岚立绘交代药篓，再展开六角布阵。[试玩](http://127.0.0.1:18820/bridge-arrival-scene/) · [切片](DEVELOPMENT.md#2026-12-01--石桥照面) |
| `scenes/demos/cultivation_engine_v199_courtyard_charge_review.tscn` | 正篇和免费松院冲阵可在同一次锁格、撞中、冲空或截势间切换。[试玩](http://127.0.0.1:18820/courtyard-charge-review/) · [切片](DEVELOPMENT.md#2026-12-01--木轮复盘) |
| `scenes/demos/cultivation_engine_v198_courtyard_charge_trace.tscn` | 木轮蓄势用贴石板的箭纹指向实际锁格，冲空与截势结束箭纹，复盘可重看。[试玩](http://127.0.0.1:18820/courtyard-charge-trace/) · [切片](DEVELOPMENT.md#2026-12-01--木轮来势) |
| `scenes/demos/cultivation_engine_v197_courtyard_overview.tscn` | 松院自动交手看得到更多回廊和南阶，褐色细格线标出原棋盘。[试玩](http://127.0.0.1:18820/courtyard-overview/) · [切片](DEVELOPMENT.md#2026-12-01--松院远景) |
| `scenes/demos/cultivation_engine_v196_bridge_report_study.tscn` | 石桥正式交割后可从复命按原阵免费复演，换一条命令比较药篓耐久。[试玩](http://127.0.0.1:18820/bridge-report-study/) · [切片](DEVELOPMENT.md#2026-12-01--石桥原阵复演) |
| `scenes/demos/cultivation_engine_v195_bridge_packing.tscn` | 首趟交运木牌试阵可按同一阵形对照桥心与近岸装法，返回原布阵正式出发。[试玩](http://127.0.0.1:18820/bridge-packing/) · [切片](DEVELOPMENT.md#2026-12-01--石桥装法对照) |
| `scenes/demos/cultivation_engine_v194_first_trial_choice.tscn` | 第一式回报可免费查看正式竹径布阵，开打前可返回并按原行程下山。[试玩](http://127.0.0.1:18820/first-trial-choice/) · [切片](DEVELOPMENT.md#2026-12-01--竹径试剑与下山) |
| `scenes/demos/cultivation_engine_v193_duel_courtesy.tscn` | 剑坪完整交手后，两位剑客在实际落点收剑相礼，并可切回棋面复盘。[试玩](http://127.0.0.1:18820/duel-courtesy/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪收剑礼) |
| `scenes/demos/cultivation_engine_v192_duel_retry.tscn` | 剑坪正式败局建议随回报存读。正篇可按建议重新布阵，开打前可返回原回报。[试玩](http://127.0.0.1:18820/duel-retry/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪败局再试) |
| `scenes/demos/cultivation_engine_v191_duel_defeat.tscn` | 剑坪落败可直达首次失血复盘，能通过单项调整获胜时给出实际重算的建议，免费试招可按建议布阵。[试玩](http://127.0.0.1:18820/duel-defeat/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪败局复盘) |
| `scenes/demos/cultivation_engine_v190_duel_recoil.tscn` | 剑坪回澜实际击退时听岚交替撤步，落点、阻挡和重放读原战斗事件。[试玩](http://127.0.0.1:18820/duel-recoil/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪撤步) |
| `scenes/demos/cultivation_engine_v189_guard_difference.tscn` | 石桥布阵可看迎敌与守篓首次耐久差异的落位及药篓受击来路。[试玩](http://127.0.0.1:18820/bridge-guard-difference/) · [切片](DEVELOPMENT.md#2026-12-01--石桥命令对照) |
| `scenes/demos/cultivation_engine_v188_bridge_deployment.tscn` | 石桥布阵默认保留目标、迎敌／守篓与开战，可展开详情换剑式和试摆。支持免费演练、首趟与补运。[试玩](http://127.0.0.1:18820/bridge-deployment-details/) · [切片](DEVELOPMENT.md#2026-12-01--石桥布阵详情) |
| `scenes/demos/cultivation_engine_v187_battle_entrance.tscn` | 剑坪、松院、石桥和竹径开打时从布阵构图接入整盘交手，第一拍在镜头停稳后启动。[试玩](http://127.0.0.1:18820/battle-entrance/) · [切片](DEVELOPMENT.md#2026-12-01--开阵镜头) |
| `scenes/demos/cultivation_engine_v186_practice_cover.tscn` | 正篇开始和续档、四处免费练场共用《初次下山》封面。[试玩](http://127.0.0.1:18820/practice-cover/) · [切片](DEVELOPMENT.md#2026-12-01--封面演练) |
| `scenes/demos/cultivation_engine_v185_wooden_sweep_retry.tscn` | 正式木人阵失利后，练斜影可从练剑回报带原败阵阵形复战。[试玩](http://127.0.0.1:18820/wooden-sweep-retry/) · [切片](DEVELOPMENT.md#2026-12-01--斜影复阵) |
| `scenes/demos/cultivation_engine_v184_duel_opening_orders.tscn` | 剑坪可选首拍进身或守位，比较同站位、同剑式的实际走法和预计收场。[试玩](http://127.0.0.1:18820/duel-opening-orders/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪守位) |
| `scenes/demos/cultivation_engine_v183_court_walkways.tscn` | 剑坪接到西侧石院、山门后路及下层石道。免费、正式首战与复试共用院地。[试玩](http://127.0.0.1:18820/court-walkways/) · [切片](DEVELOPMENT.md#2026-12-01--山门连院) |
| `scenes/demos/cultivation_engine_v182_bamboo_first_strike.tscn` | 竹径显示撞阵木人来路，切剑式可查实际规则推演的首击与预计耐久。[试玩](http://127.0.0.1:18820/bamboo-first-strike/) · [切片](DEVELOPMENT.md#2026-12-01--竹径试锋) |
| `scenes/demos/cultivation_engine_v181_bridge_guard_rehearsal.tscn` | 石桥收场可免费同阵换令实打，对照两场耐久和复盘，再回原收场。[试玩](http://127.0.0.1:18820/bridge-guard-rehearsal/) · [切片](DEVELOPMENT.md#2026-12-01--石桥换令) |
| `scenes/demos/cultivation_engine_v180_bridge_footwork.tscn` | 石桥摆阵对照拦桥客原来路与新来路，实战四人踏步，逐拍复盘可重放真实移格。[试玩](http://127.0.0.1:18820/bridge-footwork/) · [切片](DEVELOPMENT.md#2026-12-01--石桥截步) |
| `scenes/demos/cultivation_engine_v179_courtyard_steps.tscn` | 两名弟子在真实移格时交替落脚，第 1 拍可近看重放中路和南路。[试玩](http://127.0.0.1:18820/courtyard-steps/) · [切片](DEVELOPMENT.md#2026-12-01--松院踏步) |
| `scenes/demos/cultivation_engine_v178_courtyard_contact.tscn` | 松院缩小场上人物，压淡常态脚环和格线，标清第二拍破栅、锁格及第三拍实际受击。[试玩](http://127.0.0.1:18820/courtyard-contact/) · [切片](DEVELOPMENT.md#2026-12-01--松院破栅) |
| `scenes/demos/cultivation_engine_v177_river_insight.tscn` | 行记显示遗签归还代价，可经原茶棚回话返山，在正式竹径试剑对照识势。[试玩](http://127.0.0.1:18820/river-insight/) · [切片](DEVELOPMENT.md#2026-12-01--北巷识势) |
| `scenes/demos/cultivation_engine_v176_morning_footwork.tscn` | 晨课选课前可看定桩和活步的竹径首拍，再由原回报去正式试剑。[试玩](http://127.0.0.1:18820/morning-footwork/) · [切片](DEVELOPMENT.md#2026-12-01--晨课试步) |
| `scenes/demos/cultivation_engine_v175_full_battlefield.tscn` | 剑坪、竹径与石桥也使用全景交手，相应气血、耐久和复盘沿用各场实际结算。[试玩](http://127.0.0.1:18820/full-battlefield/) · [切片](DEVELOPMENT.md#2026-12-01--山桥全景) |
| `scenes/demos/cultivation_engine_v174_courtyard_field.tscn` | 松院布阵详情按需展开，实战铺满画面，气血和操作置于边缘。[试玩](http://127.0.0.1:18820/courtyard-field/) · [切片](DEVELOPMENT.md#2026-12-01--松院全景) |
| `scenes/demos/cultivation_engine_v173_bridge_sound.tscn` | 石桥脚步、侧刀、棍击和散篓按实战出声，实际护篓可同时听见格挡与竹篓受击。[试玩](http://127.0.0.1:18820/bridge-sound/) · [切片](DEVELOPMENT.md#2026-12-01--石桥闻声) |
| `scenes/demos/cultivation_engine_v172_bridge_river.tscn` | 石桥阶道、岸坡与桥墩连接手绘远景，水纹随暂停与逐拍复盘定格。[试玩](http://127.0.0.1:18820/bridge-river/) · [切片](DEVELOPMENT.md#2026-12-01--石桥两岸) |
| `scenes/demos/cultivation_engine_v171_bridge_receipt.tscn` | 石桥收场可按药篓耐久跳到对应拍，正式街口回执可直接去药铺或返山复命。[试玩](http://127.0.0.1:18820/bridge-receipt/) · [切片](DEVELOPMENT.md#2026-12-01--桥头回报) |
| `scenes/demos/cultivation_engine_v170_bridge_bandit_motion.tscn` | 石桥首趟、补运和封面演练的抬棍与横刀各有 3D 蓄势和接触姿势，实战与复盘共用。[试玩](http://127.0.0.1:18820/bridge-motion/) · [切片](DEVELOPMENT.md#2026-12-01--桥上交锋) |
| `scenes/demos/cultivation_engine_v169_bridge_approach.tscn` | 正式首趟及封面首趟演练用桥面实算来路指引布阵，开场和收场有听岚立绘。[试玩](http://127.0.0.1:18820/bridge-approach/) · [切片](DEVELOPMENT.md#2026-12-01--石桥来路) |
| `scenes/demos/cultivation_engine_v168_bamboo_knot.tscn` | 西街扣绳学成后，正式试剑可看紧结落脚格、实打收绳与近看重放。[试玩](http://127.0.0.1:18820/trial-knot/) · [切片](DEVELOPMENT.md#2026-12-01--竹径紧结) |
| `scenes/demos/cultivation_engine_v167_first_town_handoff.tscn` | 首次回廊复命预告抵达时辰和药铺差事，进镇后可从回报走到苏阿禾处，按实际时辰进入原有事件。[试玩](http://127.0.0.1:18820/first-town/) · [切片](DEVELOPMENT.md#2026-12-01--下山问药) |
| `scenes/demos/cultivation_engine_v166_trial_corridor_study.tscn` | 正篇回廊复命可根据真实试剑的站位、武学和耐久免费试另一条听岚命令。[试玩](http://127.0.0.1:18820/trial-study/) · [切片](DEVELOPMENT.md#2026-12-01--回廊复演) |
| `scenes/demos/cultivation_engine_v165_trial_guard_detail.tscn` | 后山正式试剑和封面竹径演练可在布阵看两条听岚命令第一次分出耐久的交手。[试玩](http://127.0.0.1:18820/trial-detail/) · [切片](DEVELOPMENT.md#2026-12-01--竹径看招) |
| `scenes/demos/cultivation_engine_v164_trial_practice.tscn` | 封面直接打竹径守篓，可重摆右上或左下开局，实打、逐拍复盘和按原布阵再打一局。[试玩](http://127.0.0.1:18820/trial-practice/) · [切片](DEVELOPMENT.md#2026-12-01--竹径演练) |
| `scenes/demos/cultivation_engine_v163_trial_orders.tscn` | 后山试剑用同一布阵比较听岚迎敌、守篓两个命令。实战、回放及回执记录实际选择。[试玩](http://127.0.0.1:18820/trial-orders/) · [切片](DEVELOPMENT.md#2026-12-01--竹径守篓) |
| `scenes/demos/cultivation_engine_v162_trial_exchanges.tscn` | 后山试剑的撞杆、扫棍各有立体蓄势和接触动作，沿用原试剑流程和近看重放。[试玩](http://127.0.0.1:18820/trial-exchanges/) · [切片](DEVELOPMENT.md#2026-12-01--竹径木阵) |
| `scenes/demos/cultivation_engine_v161_bamboo_trial.tscn` | 首次练剑回报接入竹坡土径的 3D 守篓场地，从实战、复盘到回廊复命沿用已有流程。[试玩](http://127.0.0.1:18820/bamboo-trial/) · [切片](DEVELOPMENT.md#2026-12-01--竹径试剑) |
| `scenes/demos/cultivation_engine_v160_duel_landings.tscn` | 免费和正篇剑坪可在「首拍落位」预演中按当前起手比较所有可站格的实际损血。[试玩](http://127.0.0.1:18820/duel-landings/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪落位) |
| `scenes/demos/cultivation_engine_v159_blade_trails.tscn` | 剑坪和松院按实际剑刃绘制不同形状的剑光，封面试剑可借穿云，近看复盘可重放。[试玩](http://127.0.0.1:18820/blade-trails/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪剑光) |
| `scenes/demos/cultivation_engine_v158_jiang_guard.tscn` | 免费试剑与正篇切磋用实际守势事件表现砚秋横剑、接触短停及原格收势，近看与重放对应真实气血。[试玩](http://127.0.0.1:18820/jiang-guard/) · [切片](DEVELOPMENT.md#2026-12-01--松风横剑) |
| `scenes/demos/cultivation_engine_v157_woven_basket.tscn` | 石桥和后山试剑的立体竹篓随耐久松盖、倒伏及修整，静态复盘和慢放还原对应外观。[试玩](http://127.0.0.1:18820/woven-basket/) · [切片](DEVELOPMENT.md#2026-12-01--石桥药篓) |
| `scenes/demos/cultivation_engine_v156_escort_contact.tscn` | 石桥及后山试剑常驻显示药篓耐久，实战及慢放集中指示出手、护篓和受击的角色。[试玩](http://127.0.0.1:18820/escort-contact/) · [切片](DEVELOPMENT.md#2026-12-01--守篓见招) |
| `scenes/demos/cultivation_engine_v155_mountain_duel_court.tscn` | 正式切磋与免费试剑共用青瓦回廊、山门石阶、南阶和松边花池，布阵全景和交手近景分别构图。[试玩](http://127.0.0.1:18820/mountain-duel-court/) · [切片](DEVELOPMENT.md#2026-12-01--松门剑坪) |
| `scenes/demos/cultivation_engine_v154_duel_practice.tscn` | 封面直接免费和听岚切磋，比较松风挡招、回澜退格与上侧山石，可按原起手重试。[试玩](http://127.0.0.1:18820/duel-practice/) · [切片](DEVELOPMENT.md#2026-12-01--封面试剑) |
| `scenes/demos/cultivation_engine_v153_duel_contact.tscn` | 正式切磋和复试在更近的固定镜头展示起手、实际挡伤、击退落点及山石阻挡。[试玩](http://127.0.0.1:18820/duel-contact/) · [切片](DEVELOPMENT.md#2026-12-01--剑坪接招) |
| `scenes/demos/cultivation_engine_v151_courtyard_focus.tscn` | 松院实战将姓名集中到当前出手者和目标，布阵与复盘显示全阵姓名。[试玩](http://127.0.0.1:18820/courtyard-focus/) · [切片](DEVELOPMENT.md#2026-12-01--松院看招) |
| `scenes/demos/cultivation_engine_v150_courtyard_routes.tscn` | 松院路线预演并列两路的实际首击与气血，点选即采用。[试玩](http://127.0.0.1:18820/courtyard-routes/) · [切片](DEVELOPMENT.md#2026-12-01--松院两路) |
| `scenes/demos/cultivation_engine_v149_courtyard_dusk.tscn` | 正篇松院按入阵时辰切换日光、暖侧光和酉时檐灯，实战和复盘保留本场天色。[试玩](http://127.0.0.1:18820/courtyard-dusk/) · [切片](DEVELOPMENT.md#2026-12-01--松院暮色) |
| `scenes/demos/cultivation_engine_v148_duel_to_courtyard.tscn` | 切磋首胜从回报进入正篇松院预演，开打前可免费返回。[试玩](http://127.0.0.1:18820/duel-to-courtyard/) · [切片](DEVELOPMENT.md#2026-12-01--首胜入阵) |
| `scenes/demos/cultivation_engine_v147_courtyard_strikes.tscn` | 松院普通出手前在石面显示来势，真实命中时人物沿来势后仰，实战和重放共用。[试玩](http://127.0.0.1:18820/courtyard-strikes/) · [切片](DEVELOPMENT.md#2026-11-30--松院出手) |
| `scenes/demos/cultivation_engine_v146_duel_openings.tscn` | 正式切磋可在同一站位比较基础剑式和已学起手的两拍实际气血，开打显示双方人物卡。[试玩](http://127.0.0.1:18820/duel-openings/) · [切片](DEVELOPMENT.md#2026-11-30--剑坪试招) |
| `scenes/demos/cultivation_engine_v145_trial_battle.tscn` | 首次练剑可进入统一的正式试剑布局，拖放、预演、现场气血、药篓来招与慢放都接入实战。[试玩](http://127.0.0.1:18820/trial-battle/) · [切片](DEVELOPMENT.md#2026-11-30--后山守篓) |
| `scenes/demos/cultivation_engine_v144_basket_contact.tscn` | 石桥来招、护篓脚下格及耐久变化贴到实际接触位置，复盘可近看与慢放。[试玩](http://127.0.0.1:18820/basket-contact/) · [切片](DEVELOPMENT.md#2026-11-30--药篓受击) |
| `scenes/demos/cultivation_engine_v143_charge_tile.tscn` | 木轮在实际目标格边显示锁定、格内人物、命中、冲空或被截。逐拍复盘可看同一处。[试玩](http://127.0.0.1:18820/charge-tile/) · [切片](DEVELOPMENT.md#2026-11-30--木轮锁格) |
| `scenes/demos/cultivation_engine_v142_courtyard_exchange.tscn` | 松院开打用更近的整阵镜头，布阵和收场恢复原全景，修正 Web 触摸取消。[试玩](http://127.0.0.1:18820/courtyard-exchange/) · [切片](DEVELOPMENT.md#2026-11-30--松院交手) |
| `scenes/demos/cultivation_engine_v141_touch_formation.tscn` | 横屏触摸选人、点格、拖动换位和取消，沿用原实战与复盘。[试玩](http://127.0.0.1:18820/touch-formation/) · [切片](DEVELOPMENT.md#2026-11-30--触屏布阵) |
| `scenes/demos/cultivation_engine_v140_first_trail.tscn` | 第一次练剑回报直接接回廊和下山，出发前显示真实验货时限。[试玩](http://127.0.0.1:18820/first-trail/) · [切片](DEVELOPMENT.md#2026-11-30--收剑下山) |
| `scenes/demos/cultivation_engine_v139_attack_replay.tscn` | 松院、石桥逐拍复盘可慢放实际招式的接触、挡伤、退格与横扫，并可停止。[试玩](http://127.0.0.1:18820/attack-replay/) · [切片](DEVELOPMENT.md#2026-11-30--交手重放) |
| `scenes/demos/cultivation_engine_v138_close_review.tscn` | 松院、石桥复盘可近看实际击退、护篓和横扫，随时切回全阵。[试玩](http://127.0.0.1:18820/close-review/) · [切片](DEVELOPMENT.md#2026-11-30--交手近看) |
| `scenes/demos/cultivation_engine_v137_guard_comparison.tscn` | 石桥布阵比较两种听岚命令、收场与首次差异，点结果即可选择命令。[试玩](http://127.0.0.1:18820/guard-comparison/) · [切片](DEVELOPMENT.md#2026-11-30--同阵守篓) |
| `scenes/demos/cultivation_engine_v136_bridge_dispatch.tscn` | 城镇交运木牌可免费演练当前护运，站位、起手与守篓按原费带入正篇。[试玩](http://127.0.0.1:18820/bridge-dispatch/) · [切片](DEVELOPMENT.md#2026-11-30--木牌试阵) |
| `scenes/demos/cultivation_engine_v135_exchange_portraits.tscn` | 松院和石桥交手时，人物卡同步显示出招、实际受击和挡伤。[试玩](http://127.0.0.1:18820/exchange-portraits/) · [切片](DEVELOPMENT.md#2026-11-30--交手见招) |
| `scenes/demos/cultivation_engine_v134_manual_comparison.tscn` | 剑谱试招并排预演同一布阵的两种起手，点结果换招后实打。[试玩](http://127.0.0.1:18820/manual-comparison/) · [切片](DEVELOPMENT.md#2026-11-30--同阵试剑) |
| `scenes/demos/cultivation_engine_v133_manual_formation.tscn` | 从五式剑谱借当前招式进入六角木人演阵，复盘后回同一页按原规则正式修习。[试玩](http://127.0.0.1:18820/manual-formation/) · [切片](DEVELOPMENT.md#2026-11-30--剑谱入阵) |
| `scenes/demos/cultivation_engine_v132_bridge_review.tscn` | 正式和免费石桥收场可直接回看药篓受击、护篓挡伤及回澜动作。[试玩](http://127.0.0.1:18820/bridge-review/) · [切片](DEVELOPMENT.md#2026-11-30--石桥复盘) |
| `scenes/demos/cultivation_engine_v131_impact_focus.tscn` | 松院与石桥实际命中时短暂停在接触姿势，随后续播退格及收势，并使用贴地出手格和受击格。[试玩](http://127.0.0.1:18820/impact-focus/) · [切片](DEVELOPMENT.md#2026-11-30--交锋一瞬) |
| `scenes/demos/cultivation_engine_v130_cover_practice.tscn` | 封面直接选择松院木人演阵和石桥演练，石桥可免费实打首趟及补运。[试玩](http://127.0.0.1:18820/cover-practice/) · [切片](DEVELOPMENT.md#2026-11-30--封面演练) |
| `scenes/demos/cultivation_engine_v129_bridge_tide.tscn` | 石桥正式护送与演练给已学回澜的阵容并排显示两种起手预判，交手时呈现实际落脚、挡路与停手拍数。[试玩](http://127.0.0.1:18820/bridge-tide/) · [切片](DEVELOPMENT.md#2026-11-30--石桥试锋) |
| `scenes/demos/cultivation_engine_v128_returning_tide.tscn` | 免费和正篇松院显示回澜剑的实际退势、落点及挡路边，逐拍复盘同样可见。[试玩](http://127.0.0.1:18820/returning-tide/) · [切片](DEVELOPMENT.md#2026-11-30--回澜落脚) |
| `scenes/demos/cultivation_engine_v127_courtyard_approach.tscn` | 免费和正篇松院共用连到南阶、木回廊和院门的石坪，沿用原六角布阵与自动交手。[试玩](http://127.0.0.1:18820/courtyard-approach/) · [切片](DEVELOPMENT.md#2026-11-30--松门回廊) |
| `scenes/demos/cultivation_engine_v126_formal_charge.tscn` | 在后山用免费演阵记下的冲阵阵谱打开正式冲阵，沿用首胜结算、回执和阵后问剑。[试玩](http://127.0.0.1:18820/formal-charge/) · [切片](DEVELOPMENT.md#2026-11-30--阵谱闯冲阵) |
| `scenes/demos/cultivation_engine_v125_wheeled_charge.tscn` | 松院轮式木人实战演出后压蓄势、转轮、命中、冲空与被截。[试玩](http://127.0.0.1:18820/wheeled-charge/) · [切片](DEVELOPMENT.md#2026-11-30--木轮冲阵) |
| `scenes/demos/cultivation_engine_v124_rehearsal_review.tscn` | 免费木人演阵可对照紧邻的两局同阵形实战，并定位实际冲阵动作。[试玩](http://127.0.0.1:18820/rehearsal-review/) · [切片](DEVELOPMENT.md#2026-11-30--两阵复盘) |
| `scenes/demos/cultivation_engine_v123_deployment_readout.tscn` | 松院与石桥固定显示实际目标，集中切换预演。石桥待确认的试摆保留耐久预判。[试玩](http://127.0.0.1:18820/deployment-readout/) · [切片](DEVELOPMENT.md#2026-11-30--阵前观势) |
| `scenes/demos/cultivation_engine_v122_paved_courtyard.tscn` | 免费和正篇松院用稍低的斜俯视镜头、暖石板和随布阵及交手分层的六角格。[试玩](http://127.0.0.1:18820/paved-courtyard/) · [切片](DEVELOPMENT.md#2026-11-30--松院石坪) |
| `scenes/demos/cultivation_engine_v120_bridge_focus.tscn` | 首趟护药、补运和回廊演练的实战显示药篓耐久与实际挡伤，演练可逐拍复盘。[试玩](http://127.0.0.1:18820/bridge-focus/) · [切片](DEVELOPMENT.md#2026-11-30--石桥护篓) |
| `scenes/demos/cultivation_engine_v119_wooden_focus.tscn` | 木人阵开打后扩大场地，实时显示两名弟子的气血，收场可复盘与重摆。[试玩](http://127.0.0.1:18820/wooden-focus/) · [切片](DEVELOPMENT.md#2026-11-30--松院临阵) |
| `scenes/demos/cultivation_engine_v118_wooden_lesson.tscn` | 正篇木人阵部分退阵回报可直达斜影剑谱，玩家按原功课条件练习并决定是否再闯阵。[试玩](http://127.0.0.1:18820/wooden-lesson/) · [切片](DEVELOPMENT.md#2026-11-30--退阵翻谱) |
| `scenes/demos/cultivation_engine_v117_wooden_charge.tscn` | 免费冲阵木人先锁格再冲，预演和复盘显示命中、冲空或被截。[试玩](http://127.0.0.1:18820/wooden-charge/) · [切片](DEVELOPMENT.md#2026-11-30--松院避锋) |
| `scenes/demos/cultivation_engine_v116_wooden_approach.tscn` | 冲阵路线预演同时显示队伍进阵和移动木人的前两拍。[试玩](http://127.0.0.1:18820/wooden-approach/) · [切片](DEVELOPMENT.md#2026-11-30--松院来路) |
| `scenes/demos/cultivation_engine_v115_wooden_mobile.tscn` | 免费演阵第三套冲阵含能主动移步的轮式木人，可在头两拍预演和实战观察敌人改道。[试玩](http://127.0.0.1:18820/wooden-mobile/) · [切片](DEVELOPMENT.md#2026-11-30--松院冲阵) |
| `scenes/demos/cultivation_engine_v114_wooden_reach.tscn` | 布阵可看各木人的攻击范围、伤害和实际遮挡，切换阵形后按新站位重算。[试玩](http://127.0.0.1:18820/wooden-reach/) · [切片](DEVELOPMENT.md#2026-11-30--木人射界) |
| `scenes/demos/cultivation_engine_v113_tinglan_guard.tscn` | 听岚在木人阵接应与石桥护篓时转向来招并架剑，可逐拍复盘查看姿势。[试玩](http://127.0.0.1:18820/tinglan-guard/) · [切片](DEVELOPMENT.md#2026-11-30--听岚横剑) |
| `scenes/demos/cultivation_engine_v112_contact_effects.tscn` | 实际接触处显示 3D 剑光、护势青弧、破栅木屑与击退扬尘，跟随暂停和倍速。[试玩](http://127.0.0.1:18820/contact-effects/) · [切片](DEVELOPMENT.md#2026-11-30--临阵落剑) |
| `scenes/demos/cultivation_engine_v111_wooden_plan.tscn` | 正篇后山免费演阵可记下阵谱，再按当前所学带入正式木人阵。[试玩](http://127.0.0.1:18820/wooden-plan/) · [切片](DEVELOPMENT.md#2026-11-30--松院阵谱) |
| `scenes/demos/cultivation_engine_v110_wooden_staggered.tscn` | 免费木人演阵支持原阵与错落阵，可对照斜影命中格及两种阵形的实际结果。[试玩](http://127.0.0.1:18820/wooden-staggered/) · [切片](DEVELOPMENT.md#2026-11-30--松院错落) |
| `scenes/demos/cultivation_engine_v109_wooden_cover.tscn` | 正篇学过护篓可给听岚下接应指令，免费演阵可直接试用并比较实际战果。[试玩](http://127.0.0.1:18820/wooden-cover/) · [切片](DEVELOPMENT.md#2026-11-30--松院接应) |
| `scenes/demos/cultivation_engine_v107_wooden_opening_target.tscn` | 木人阵可为砚秋指定起手目标并预演首击，免费演阵的重摆保留该选择与实际结果。[试玩](http://127.0.0.1:18820/wooden-opening-target/) · [切片](DEVELOPMENT.md#2026-11-30--松院择敌) |
| `scenes/demos/cultivation_engine_v108_wooden_opening_trace.tscn` | 木人阵可在布阵时预演砚秋首击前的实际走位、首次受击和累计伤害。[试玩](http://127.0.0.1:18820/wooden-opening-trace/) · [切片](DEVELOPMENT.md#2026-11-30--松院探路) |
| `scenes/demos/cultivation_engine_v106_wooden_comparison.tscn` | 免费木人演阵重试后可对照上一局，布阵显示改动项，收场显示两局实际战果。[试玩](http://127.0.0.1:18820/wooden-comparison/) · [切片](DEVELOPMENT.md#2026-11-30--两阵对照) |
| `scenes/demos/cultivation_engine_v105_pine_gate_collapse.tscn` | 松木栅在实战命中归零时折倒。中路可见残木，逐拍复盘可往返查看破栅时机。[试玩](http://127.0.0.1:18820/pine-gate-collapse/) · [切片](DEVELOPMENT.md#2026-11-30--松栅应声) |
| `scenes/demos/cultivation_engine_v104_wooden_mentor_review.tscn` | 木人阵首胜后，叶知闲根据正式战报说出实际路线，并按队员分工或所用剑式点评。[试玩](http://127.0.0.1:18820/wooden-mentor-review/) · [切片](DEVELOPMENT.md#2026-11-30--师门问阵) |
| `scenes/demos/cultivation_engine_v103_veranda_courtyard.tscn` | 正式木人阵与免费演阵使用带回廊、院门及阶道的松院，贴地格线和战斗提示共用。[试玩](http://127.0.0.1:18820/veranda-courtyard/) · [切片](DEVELOPMENT.md#2026-11-30--松院回廊) |
| `scenes/demos/cultivation_engine_v102_wooden_ground_actions.tscn` | 松院木人阵打起来后保留贴地六角格，按实际演出分别标出手格、受击格与移步落点。[试玩](http://127.0.0.1:18820/wooden-ground-actions/) · [切片](DEVELOPMENT.md#2026-11-30--松院交锋) |
| `scenes/demos/cultivation_engine_v101_wooden_deployment.tscn` | 松院木人阵与封面演阵支持直接拖动弟子，松手后刷新来势或路线预演。[试玩](http://127.0.0.1:18820/wooden-deployment/) · [切片](DEVELOPMENT.md#2026-11-30--松院移阵) |
| `scenes/demos/cultivation_engine_v100_wooden_rehearsal.tscn` | 从《初次下山》封面和后山免费试玩松院木人阵，四种起手、路线预演、重摆与复盘均可用。[试玩](http://127.0.0.1:18820/wooden-rehearsal/) · [切片](DEVELOPMENT.md#2026-11-30--开卷演阵) |
| `scenes/demos/cultivation_engine_v99_jiang_sword_contact.tscn` | 江砚秋四类实时剑招按实际命中呈现起手与收势，剑身亮线跟随右手骨骼。[试玩](http://127.0.0.1:18820/jiang-sword-contact/) · [切片](DEVELOPMENT.md#2026-11-30--砚秋出剑) |
| `scenes/demos/cultivation_engine_v98_bridge_rehearsal_handoff.tscn` | 廊下演练使用正式石桥布阵，可记下两人站位供当前游戏的正式补运选用。[试玩](http://127.0.0.1:18820/bridge-rehearsal-handoff/) · [切片](DEVELOPMENT.md#2026-11-30--廊下对阵) |
| `scenes/demos/cultivation_engine_v97_wooden_entry_preview.tscn` | 正式木人阵布阵用青、金两色预演两名弟子头三拍的移步、击栅和进阵。[试玩](http://127.0.0.1:18820/wooden-entry-preview/) · [切片](DEVELOPMENT.md#2026-11-30--松院观势) |
| `scenes/demos/cultivation_engine_v96_wooden_courtyard.tscn` | 正式木人阵试用练武院构图，北侧瓦檐和围墙包住后山，暖色石板引向可绕行的南侧缺口。[试玩](http://127.0.0.1:18820/wooden-courtyard/) · [切片](DEVELOPMENT.md#2026-11-30--松院破阵) |
| `scenes/demos/cultivation_engine_v94_bridge_mentor_report.tscn` | 叶知闲在石桥复命回报按实际结果给出指点，保留桥口演练和原同门合练结算。[试玩](http://127.0.0.1:18820/bridge-mentor/) · [切片](DEVELOPMENT.md#2026-11-30--回廊问阵) |
| `scenes/demos/cultivation_engine_v93_battle_contact_log.tscn` | 正式交手在右上保留最近三条命中与援护，显示实际拍数、对象与耐久，并与暂停、倍速和复盘配合。[试玩](http://127.0.0.1:18820/battle-contact/) · [切片](DEVELOPMENT.md#2026-11-30--临阵战报) |
| `scenes/demos/cultivation_engine_v92_bridge_deployment_drag.tscn` | 上桥后可拖动弟子到合法青格或交换站位，支持试摆、取消和落位后更新来势。[试玩](http://127.0.0.1:18820/bridge-deployment/) · [切片](DEVELOPMENT.md#2026-11-30--桥头移阵) |
| `scenes/demos/cultivation_engine_v91_battle_portrait.tscn` | 石桥和剑坪的战前及收场对白使用原创听岚半身立绘，战斗预判和复盘让出棋盘。[试玩](http://127.0.0.1:18820/battle-portrait/) · [切片](DEVELOPMENT.md#2026-11-30--听岚临阵) |
| `scenes/demos/cultivation_engine_v90_bridge_site_light.tscn` | 首趟护药与补运的桥面采用错缝铺石，真实侧光和手绘河景跟随进场时辰。[试玩](http://127.0.0.1:18820/bridge-site-light/) · [切片](DEVELOPMENT.md#2026-11-30--石桥斜照) |
| `scenes/demos/cultivation_engine_v89_bridge_placement_trial.tscn` | 石桥布阵可以试摆，观察同一拍的两套药篓耐久与试摆路线，确认后落位。[试玩](http://127.0.0.1:18820/bridge-placement/) · [切片](DEVELOPMENT.md#2026-11-30--桥头试摆) |
| `scenes/demos/cultivation_engine_v88_bridge_returning_tide.tscn` | 后山所学回澜剑可作石桥护药与补运的起手，击退和停手进入首两拍来势、实战、复盘和交运回报。[试玩](http://127.0.0.1:18820/bridge-returning-tide/) · [切片](DEVELOPMENT.md#2026-11-30--桥头回澜) |
| `scenes/demos/cultivation_engine_v87_bridge_dialogue.tscn` | 石桥护药与补运的开场对白按药篓摆放分支，结束时按实际耐久、挡伤者和胜负回应。[试玩](http://127.0.0.1:18820/bridge-dialogue/) · [切片](DEVELOPMENT.md#2026-11-30--桥头叙话) |
| `scenes/demos/cultivation_engine_v86_battle_pacing.tscn` | 正式自走交手中可暂停和切换两档演出速度，动作和声音随本场播放状态更新。[试玩](http://127.0.0.1:18820/battle-pacing/) · [切片](DEVELOPMENT.md#2026-11-30--交手节奏) |
| `scenes/demos/cultivation_engine_v85_bridge_orders.tscn` | 正式石桥护药与补运可切换听岚迎敌或守篓，来势、实战、复盘和回报反映已选指令。[试玩](http://127.0.0.1:18820/bridge-orders/) · [切片](DEVELOPMENT.md#2026-11-30--桥上守篓) |
| `scenes/demos/cultivation_engine_v84_battle_review.tscn` | 正式自走交手收场逐拍复盘，点实际行动定位出手格、受击格和退路，再回收场收取回报。[试玩](http://127.0.0.1:18820/battle-review/) · [切片](DEVELOPMENT.md#2026-11-30--逐拍复盘) |
| `scenes/demos/cultivation_engine_v83_trial_puppets.tscn` | 开篇后山试剑的撞阵与扫阵木人以撞梁和横杆表现两类威胁，模型按实际击退路线移位。[试玩](http://127.0.0.1:18820/trial-puppets/) · [切片](DEVELOPMENT.md#2026-11-30--试剑木人) |
| `scenes/demos/cultivation_engine_v82_bridge_bandits.tscn` | 正式护药与补运用立体拦桥客和侧路客，棍势与短刀沿实际交手目标播放。[试玩](http://127.0.0.1:18820/bridge-bandits/) · [切片](DEVELOPMENT.md#2026-11-30--桥头两客) |
| `scenes/demos/cultivation_engine_v81_guarded_exchange.tscn` | 石桥两端接入引道和石阶。首趟、补运与后山试剑在实际命中时更新耐久和伤害提示。[试玩](http://127.0.0.1:18820/guarded-exchange/) · [切片](DEVELOPMENT.md#2026-11-30--石桥守篓) |
| `scenes/demos/cultivation_engine_v80_court_dialogue.tscn` | 切磋、复试和木人阵在同场显示听岚的开场对白，收场按实际胜负与路线回应。[试玩](http://127.0.0.1:18820/court-dialogue/) · [切片](DEVELOPMENT.md#2026-11-30--剑坪叙话) |
| `scenes/demos/cultivation_engine_v79_court_sound.tscn` | 切磋、复试和木人阵的脚步、出剑、命中与破栅随实际事件出声，场内可切换音效。[试玩](http://127.0.0.1:18820/court-sound/) · [切片](DEVELOPMENT.md#2026-11-30--剑坪声响) |
| `scenes/demos/cultivation_engine_v78_tinglan_fighter.tscn` | 正式切磋、复试和木人阵的听岚可随走位转身、迈步、直刺和收剑。[试玩](http://127.0.0.1:18820/tinglan-fighter/) · [切片](DEVELOPMENT.md#2026-11-30--听岚出剑) |
| `scenes/demos/cultivation_engine_v77_duel_forecast.tscn` | 正式切磋、复试和木人阵可推演双方头两拍，按站位、起手和路线显示移步与命中。[试玩](http://127.0.0.1:18820/duel-forecast/) · [切片](DEVELOPMENT.md#2026-11-30--剑坪推演) |
| `scenes/demos/cultivation_engine_v76_wooden_puppets.tscn` | 木人阵用三具不同漆色的立体机关，实际扫击和远射驱动转轴、木臂和命中表现。[试玩](http://127.0.0.1:18820/wooden-puppets/) · [切片](DEVELOPMENT.md#2026-11-30--木人机关) |
| `scenes/demos/cultivation_engine_v75_ordered_duels.tscn` | 剑坪切磋与木人阵按规则顺序播出招、接触、扣血和退阵，播完才收回报。[试玩](http://127.0.0.1:18820/ordered-duels/) · [切片](DEVELOPMENT.md#2026-11-30--剑坪交手) |
| `scenes/demos/cultivation_engine_v74_court_readability.tscn` | 正式切磋及木人阵试用紧凑界面，突出青色布阵格、南路缺口和朱色实际受击格。[试玩](http://127.0.0.1:18820/court-readability/) · [切片](DEVELOPMENT.md#2026-11-30--剑坪明阵) |
| `scenes/demos/cultivation_engine_v73_mountain_duels.tscn` | 正式切磋、复试和木人阵采用同一处松下剑坪。木人阵显示实际挡路的矮墙、中间的可破木栅和南侧缺口。[试玩](http://127.0.0.1:18820/mountain-duels/) · [切片](DEVELOPMENT.md#2026-11-30--松下比剑) |
| `scenes/demos/cultivation_engine_v72_sword_forms.tscn` | 正式切磋和破阵用真实事件呈现穿云剑线、松风入守、挑月截势、回澜击退与斜影命中格。[试玩](http://127.0.0.1:18820/sword-forms/) · [切片](DEVELOPMENT.md#2026-11-30--剑式交锋) |
| `scenes/demos/cultivation_engine_v71_bridge_forecast.tscn` | 正式首趟护药和补运都可预判头两拍，显示石栏绕路、调息和护篓实际减伤。[试玩](http://127.0.0.1:18820/bridge-forecast/) · [切片](DEVELOPMENT.md#2026-11-30--桥头来势) |
| `scenes/demos/cultivation_engine_v70_opening_forecast.tscn` | 松下剑坪可看头两拍来势，随站位和起手试算木人行动与药篓耐久。[试玩](http://127.0.0.1:18820/opening-forecast/) · [切片](DEVELOPMENT.md#2026-11-30--开场来势) |
| `scenes/demos/cultivation_engine_v69_mountain_court.tscn` | 后山试剑采用嵌入山路的石坪、松林与山门，山石对齐实际阻挡格。[试玩](http://127.0.0.1:18820/mountain-court/) · [切片](DEVELOPMENT.md#2026-11-30--松下剑坪) |
| `scenes/demos/cultivation_engine_v68_sword_impact.tscn` | 后山试剑显示真实的回澜命中、击退格数、退路阻挡和听岚截势。[试玩](http://127.0.0.1:18820/sword-impact/) · [切片](DEVELOPMENT.md#2026-11-30--回澜剑势) |
| `scenes/demos/cultivation_engine_v67_trial_formation.tscn` | 第一次练剑回报与后山试剑进入同一六角格守篓实战。可选起手剑式，按原时辰结算和下山。[试玩](http://127.0.0.1:18820/trial-formation/) · [切片](DEVELOPMENT.md#2026-11-30--后山试剑布阵) |
| `scenes/demos/cultivation_engine_v66_wooden_formation.tscn` | 首胜后的双人木人阵采用六角格，两人分选路线，斜影可打多目标并接原阵后问剑。[试玩](http://127.0.0.1:18820/wooden-formation/) · [切片](DEVELOPMENT.md#2026-11-30--双路破阵) |
| `scenes/demos/cultivation_engine_v65_duel_formation.tscn` | 后山正式切磋和复试采用六角格自走战斗，开打前可选已学起手。[试玩](http://127.0.0.1:18820/duel-formation/) · [切片](DEVELOPMENT.md#2026-11-30--剑坪选招) |
| `scenes/demos/cultivation_engine_v64_relay_formation.tscn` | 首趟与补运采用 2D／3D 六角格自走战斗，补运可在相同站位比较所学和借护篓。[试玩](http://127.0.0.1:18820/relay-formation/) · [切片](DEVELOPMENT.md#2026-11-30--回桥试阵) |
| `scenes/demos/cultivation_engine_v63_bridge_formation.tscn` | 正式首趟石桥护药采用 2D／3D 六角格自走战斗，验货落点和已学武学实际生效。[试玩](http://127.0.0.1:18820/bridge-formation/) · [切片](DEVELOPMENT.md#2026-11-30--石桥布阵) |
| `scenes/demos/cultivation_engine_v62_hybrid_formation.tscn` | 后山斜俯视 3D 石坪、六角格布阵及自动交手，复用 2D 山景与立绘。[试玩](http://127.0.0.1:18820/hybrid-formation/) · [切片](DEVELOPMENT.md#2026-11-30--后山演阵) |
| `scenes/demos/cultivation_engine_v60_duel_rematch.tscn` | 剑坪首胜后可与听岚在上侧开局复试，带实际学过的剑式与晨课。沿用验货簿存档。[试玩](http://127.0.0.1:18820/duel-rematch/) · [切片](DEVELOPMENT.md#2026-11-30--剑坪复试) |
| `scenes/demos/cultivation_engine_v59_noon_journal.tscn` | 在江湖志选去向，实地看木牌与竹匾。保留验货及收簿记录，读交运木牌后可核对药篓落点。[试玩](http://127.0.0.1:18820/noon-journal/) · [切片](DEVELOPMENT.md#2026-11-30--验货簿) |
| `scenes/demos/cultivation_engine_v58_first_chapter.tscn` | 「初次下山」开篇、继续首程、归廊小记和江湖志晨课。沿用桥后试课存档，从「其他篇章」可入溪亭。[试玩](http://127.0.0.1:18820/first-chapter/) · [切片](DEVELOPMENT.md#2026-11-30--初次下山开篇) |
| `scenes/demos/cultivation_engine_v57_bridge_lesson.tscn` | 石桥撤回复命后，在待启程的补运棋盘预试护篓，与已学打法对照。后山实际学过才可带进正式补运。与听雨调息共用存档。[试玩](http://127.0.0.1:18820/bridge-lesson/) · [切片](DEVELOPMENT.md#2026-11-30--桥后试课) |
| `scenes/demos/cultivation_engine_v56_bridge_breathing.tscn` | 随叶知闲调息后，砚秋在石桥首轮带守势。可对照同一站位在首趟、补运和桥口演练的实际受击。与补运试阵共用存档。[试玩](http://127.0.0.1:18820/bridge-breathing/) · [切片](DEVELOPMENT.md#2026-11-30--听雨调息) |
| `scenes/demos/cultivation_engine_v55_relay_rehearsal.tscn` | 撤回复命后提前演练轻篓，切换首趟与补运，并可在正式补运复现。与晨课随行共用存档。[轻量版](http://127.0.0.1:18820/compact-motion/) · [原版](http://127.0.0.1:18820/relay-rehearsal/) · [切片](DEVELOPMENT.md#2026-11-30--补运试阵) |
| `scenes/demos/cultivation_engine_v54_lesson_schedule.tscn` | 晨课与听岚合练可试排，临场换课按实际回执重算后续功课。与棋上行止共用存档。[试玩](http://127.0.0.1:18820/lesson-schedule/) · [切片](DEVELOPMENT.md#2026-11-30--晨课随行) |
| `scenes/demos/cultivation_engine_v53_combat_status.tscn` | 后山与石桥的实时人物状态、步数、减伤预判与复盘。与同门先手共用存档。[试玩](http://127.0.0.1:18820/combat-status/) · [切片](DEVELOPMENT.md#2026-11-30--棋上行止) |
| `scenes/demos/cultivation_engine_v52_partner_opening.tscn` | 晨课和旧合练开放听岚的互补起手，后山试剑及双人破阵首轮可用。可续入首程回望，新篇另存。[试玩](http://127.0.0.1:18820/partner-opening/) · [切片](DEVELOPMENT.md#2026-11-30--同门先手) |
| `scenes/demos/cultivation_engine_v51_first_journey_review.tscn` | 首日路线重见验货时辰与精力，实际到镇时间和战斗结果回到师门记行，再接次日晨课。与随身江湖志共用存档。[试玩](http://127.0.0.1:18820/first-journey-review/) · [切片](DEVELOPMENT.md#2026-11-30--首程回望) |
| `scenes/demos/cultivation_engine_v50_journey_journal.tscn` | 山上与集镇共读待续差事与真实回执，镇中按当前时辰走到原互动点。与剑坪来势共用存档。[试玩](http://127.0.0.1:18820/journey-journal/) · [切片](DEVELOPMENT.md#2026-11-30--随身江湖志) |
| `scenes/demos/cultivation_engine_v49_mountain_battle.tscn` | 后山棋子、预计受伤格、木栅和真实回合复盘。与匾脚旧印共用存档。[试玩](http://127.0.0.1:18820/mountain-battle/) · [切片](DEVELOPMENT.md#2026-11-30--剑坪来势) |
| `scenes/demos/cultivation_engine_v48_tray_mark.tscn` | 送还竹匾并归廊记行后查两条旧印线索，送还药铺或留摊核认。可续入剑坪换手，新篇另存。[试玩](http://127.0.0.1:18820/tray-mark/) · [切片](DEVELOPMENT.md#2026-11-30--匾脚旧印) |
| `scenes/demos/cultivation_engine_v47_companion_handoff.tscn` | 石桥复命后与听岚练习换手，砚秋可领换位或接护篓。可续入初程，新篇另存。[试玩](http://127.0.0.1:18820/companion-handoff/) · [切片](DEVELOPMENT.md#2026-11-30--剑坪换手) |
| `scenes/demos/cultivation_engine_v46_first_outing.tscn` | 首日在后山对照练剑、试剑、下山验货，实际收场后继续走随行笺。与剑路共用存档。[试玩](http://127.0.0.1:18820/first-outing/) · [切片](DEVELOPMENT.md#2026-11-30--初程) |
| `scenes/demos/cultivation_engine_v45_sword_training.tscn` | 单式三练可熟招移步，五式练齐可贯通接守势。与识势共用存档。[试玩](http://127.0.0.1:18820/sword-training/) · [切片](DEVELOPMENT.md#2026-11-30--剑路) |
| `scenes/demos/cultivation_engine_v44_read_intent.tscn` | 理解达三点可在守篓场使用识势，对手停在原地出招。与河畔遗签共用存档。[试玩](http://127.0.0.1:18820/read-intent/) · [切片](DEVELOPMENT.md#2026-11-30--识势) |
| `scenes/demos/cultivation_engine_v43_river_tag.tscn` | 归廊记行后再访茶棚，北巷亲还木签或托行栈代收。续入歇至明早进度，新章另存。[试玩](http://127.0.0.1:18820/river-tag/) · [切片](DEVELOPMENT.md#2026-11-30--河畔遗签) |
| `scenes/demos/cultivation_engine_v42_dawn_rest.tscn` | 看清剩余时辰和药铺窗口后，一次歇到下日卯时。与次日晨课共用存档。[试玩](http://127.0.0.1:18820/dawn-rest/) · [切片](DEVELOPMENT.md#2026-11-30--歇至明早) |
| `scenes/demos/cultivation_engine_v41_morning_lesson.tscn` | 归廊记行次日起可学定桩或活步，改变后山交手首轮。支持续入初试身手档，晨课另存。[试玩](http://127.0.0.1:18820/morning-lesson/) · [切片](DEVELOPMENT.md#2026-11-29--次日晨课) |
| `scenes/demos/cultivation_engine_v40_first_trial.tscn` | 第一剑回报可带招试剑，并比较下山时辰。与招式名册共用存档。[试玩](http://127.0.0.1:18820/first-trial/) · [切片](DEVELOPMENT.md#2026-11-29--初试身手) |
| `scenes/demos/cultivation_engine_v39_skill_roster.tscn` | 剑谱可查各场出战人手和招式，点功课回原修习和合练。与西街扣绳共用存档。[试玩](http://127.0.0.1:18820/skill-roster/) · [切片](DEVELOPMENT.md#2026-11-29--招式名册) |
| `scenes/demos/cultivation_engine_v38_knot_practice.tscn` | 过了验货时辰可随空匾学紧结，回后山试剑补药篓耐久。与随行笺共用存档。[试玩](http://127.0.0.1:18820/knot-practice/) · [切片](DEVELOPMENT.md#2026-11-29--西街扣绳) |
| `scenes/demos/cultivation_engine_v37_day_route.tscn` | 把今日行程接到实际行动回报，按结算推进与重算，到镇显示真实窗口。与今日行程共用存档。[试玩](http://127.0.0.1:18820/day-route/) · [切片](DEVELOPMENT.md#2026-11-29--随行笺) |
| `scenes/demos/cultivation_engine_v36_day_plan.tscn` | 听雨廊与后山免费试排四步，预估精力、时辰和验货。与桥口演练共用存档。[试玩](http://127.0.0.1:18820/day-plan/) · [切片](DEVELOPMENT.md#2026-11-29--今日行程) |
| `scenes/demos/cultivation_engine_v35_bridge_rehearsal.tscn` | 复命后用当前所学免费重排一回合，对照药篓耐久。与桥后记招共用存档。[试玩](http://127.0.0.1:18820/bridge-rehearsal/) · [切片](DEVELOPMENT.md#2026-11-29--桥口演练) |
| `scenes/demos/cultivation_engine_v34_bridge_reflection.tscn` | 归廊记行对照实际交运回执与同门招式，允许从并肩护篓续玩。[试玩](http://127.0.0.1:18820/bridge-reflection/) · [切片](DEVELOPMENT.md#2026-11-29--桥后记招) |
| `scenes/demos/cultivation_engine_v33_escort_cover.tscn` | 后山提供换位与护篓两门合练，护药和补运可用护篓挡下首击三点，允许从石桥列阵续玩。[试玩](http://127.0.0.1:18820/escort-cover/) · [切片](DEVELOPMENT.md#2026-11-29--并肩护篓) |
| `scenes/demos/cultivation_engine_v32_bridge_tokens.tscn` | 石桥以独立剪影、耐久条和朱边呈现角色、药篓与受击格。[试玩](http://127.0.0.1:18820/bridge-tokens/) · [切片](DEVELOPMENT.md#2026-11-29--石桥列阵) |
| `scenes/demos/cultivation_engine_v31_bridge_rounds.tscn` | 石桥护药和补运可复盘真实回合，街口回执记录实际耐久与结束原因。[试玩](http://127.0.0.1:18820/bridge-rounds/) · [切片](DEVELOPMENT.md#2026-11-29--石桥复盘) |
| `scenes/demos/cultivation_engine_v30_counter_evidence.tscn` | 柜前对照已读线索、依时辰指路，提前交代石桥药篓落点。[试玩](http://127.0.0.1:18820/counter/) · [切片](DEVELOPMENT.md#2026-11-29--柜前对照) |
| `scenes/demos/cultivation_engine_v29_street_hours.tscn` | 河畔画景随时辰改变，药铺及交匾名牌随任务更新。[试玩](http://127.0.0.1:18820/street-hours/) · [切片](DEVELOPMENT.md#2026-11-29--晨昏街巷) |
| `scenes/demos/cultivation_engine_v28_sword_trial.tscn` | 在剑谱和练剑回执打开木人坪，用正式规则试一回合。[试玩](http://127.0.0.1:18820/wooden-yard/) · [切片](DEVELOPMENT.md#2026-11-29--木人试招) |
| `scenes/demos/cultivation_engine_v27_painted_town.tscn` | 集镇用原创河畔画景，点名牌走近互动，沿用归廊记行存档。[试玩](http://127.0.0.1:18820/riverside/) · [切片](DEVELOPMENT.md#2026-11-29--河畔茶街) |
| `scenes/demos/cultivation_engine_v26_journey_home.tscn` | 四种首程结果返山后由师父回应，可记江湖志再继续修行，Web 18820/homecoming/ 可续入剑谱和收簿之后，见[归廊记行切片](DEVELOPMENT.md#2026-11-29--归廊记行) |
| `scenes/demos/cultivation_engine_v25_sword_manual.tscn` | 听雨廊与后山可读五剑并在后山直接修习，Web 18820/manual/ 与收簿之后同用存档，见[剑谱切片](DEVELOPMENT.md#2026-11-29--剑谱) |
| `scenes/demos/cultivation_engine_v24_evening_tray.tscn` | 收簿后替苏阿禾还空匾，可学扣绳并用于下次练剑，Web 18820/evening/ 可续入阵后问剑，见[收簿之后切片](DEVELOPMENT.md#2026-11-29--收簿之后) |
| `scenes/demos/cultivation_engine_v23_formation_debrief.tscn` | 破阵后回廊向师父复盘，两种成长选择与实际进城时辰，Web 18820/debrief/ 可续入后山破阵，见[阵后问剑切片](DEVELOPMENT.md#2026-11-29--阵后问剑) |
| `scenes/demos/cultivation_engine_v22_formation_trial.tscn` | 赢下剑坪切磋后双人闯木人阵，Web 18820/formation/ 可续入点按预览存档，见[后山破阵切片](DEVELOPMENT.md#2026-11-29--后山破阵) |
| `scenes/demos/cultivation_engine_v21_touch_combat.tscn` | 横屏触屏可先看招式落点、再确认行动，Web 18820/touch/ 与五剑实战共用存档，见[点按预览切片](DEVELOPMENT.md#2026-11-29--点按预览) |
| `scenes/demos/cultivation_engine_v20_swordbook.tscn` | 五套修习都可影响四种交手，Web 18820/swords/ 与药铺回条版共用存档，见[五剑实战切片](DEVELOPMENT.md#2026-11-29--五剑实战) |
| `scenes/demos/cultivation_engine_v19_delivery_followup.tscn` | 重访药铺可看待补、石桥签收或官道转递回条，Web 18820/receipts/ 可续入剑坪切磋存档，见[药铺回条切片](DEVELOPMENT.md#2026-11-29--药铺回条) |
| `scenes/demos/cultivation_engine_v18_mountain_duel.tscn` | 后山四回合切磋，首胜奖励，Web 18820/duel/ 可续入下山时辰的存档，见[剑坪切磋切片](DEVELOPMENT.md#2026-11-29--剑坪切磋) |
| `scenes/demos/cultivation_engine_v17_mountain_itinerary.tscn` | 听雨廊、后山可比较行动前后下山的抵达时辰，Web 18820/itinerary/，见[下山时辰切片](DEVELOPMENT.md#2026-11-29--下山时辰) |
| `scenes/demos/cultivation_engine_v16_town_route.tscn` | 集镇右栏提示验货、书铺、交运、复命及补运，沿原石路走近，Web 18820/streets/，见[街巷指路切片](DEVELOPMENT.md#2026-11-29--街巷指路) |
| `scenes/demos/cultivation_engine_v15_battle_playback.tscn` | 按真实规则结果演出，支持跳过及与书铺档双向读取，Web 18820/battle/，见[交手演出切片](DEVELOPMENT.md#2026-11-29--交手演出) |
| `scenes/demos/cultivation_engine_v14_bookstall_notes.tscn` | 柳知衡的渡口存根校订、集镇理解路线与江湖志书铺页，Web 18820/bookstall/，见[书铺校记切片](DEVELOPMENT.md#2026-11-29--书铺校记) |
| `scenes/demos/cultivation_engine_v13_companion_drill.tscn` | 后山同门合练，换位可用于试剑及护药，Web 18820/companions/，见[同门合练切片](DEVELOPMENT.md#2026-11-29--同门合练) |
| `scenes/demos/cultivation_engine_v12_bridge_relay.tscn` | 首次撤回返山后可隔日补运，Web 18820/relay/ 可续入旧档，见[石桥补运切片](DEVELOPMENT.md#2026-11-29--石桥补运) |
| `scenes/demos/cultivation_engine_v11_tactical_forecast.tscn` | 对手走位和伤害预判、原创石桥画景，Web 18820/tactics/ 接续旧档，见[交手预判切片](DEVELOPMENT.md#2026-11-29--交手预判) |
| `scenes/demos/cultivation_engine_v10_bridge_escort.tscn` | 午时验货延伸至街口交运、石桥护药和返山复命，独立 Web 18820，见[石桥护药切片](DEVELOPMENT.md#2026-11-29--石桥护药) |
| `scenes/demos/cultivation_engine_v09_sparring.tscn` | 后山两回合护篓演练，独立 Web 18819，见[后山试剑切片](DEVELOPMENT.md#2026-11-29--后山试剑) |
| `scenes/demos/cultivation_engine_v08_town_journal.tscn` | 在午时验货上加行程提示和江湖志，Web 18818/jianghu/ 沿用旧档，见[江湖志切片](DEVELOPMENT.md#2026-11-29--江湖志) |
| `scenes/demos/cultivation_engine_v07_town_delivery.tscn` | 此前候选加入验货窗口与两种处理，Web 18818 根路径，见[午时验货切片](DEVELOPMENT.md#2026-11-29--午时验货) |
| `scenes/demos/cultivation_engine_v06_town_residents.tscn` | 此前候选在街坊流程上加入行动预览，独立 Web 18817，见[今日行止切片](DEVELOPMENT.md#2026-11-29--今日行止)。此前 Web 18816 见[街坊切片](DEVELOPMENT.md#2026-11-26--山下集镇街巷相逢) |
| `scenes/demos/cultivation_engine_v05_town_hd2d.tscn` | 此前混合场景，独立表现包版本`0.3.1-town-hd2d`，沿用 P1b 内容与原生存档，Web 18814/hd2d/ 及 18815，见[混合场景切片](P1B_TOWN_HD2D_SLICE.md) |
| `scenes/demos/cultivation_engine_v04_town_walk.tscn` | 此前 P1b 可走城镇，`0.3.1-town-walk`；独立 `shu_town_walk`＋原 `stream_study`，新本机入口18814，见[P1b记录](P1B_TOWN_WALK_SLICE.md) |
| `scenes/demos/cultivation_engine_v03_town.tscn` | 此前 P1a 进城返山，`0.3.0-town-return`；同一 `EngineSession` 运行隔离的 `shu_town_return` 与原 `stream_study`，见[P1a 记录](P1A_TOWN_RETURN_SLICE.md) |
| `scenes/demos/cultivation_engine_v02_mentor.tscn` | 已获用户认可的 P0 入口，`0.2.2-mentor-loop`；运行 `shu_mentor_loop` 与 `stream_study`，保持回归和旧存档 |
| `games/mentor_loop_catalog.json` | 上述有声师徒包及无声验证包的目录；每包独立存档 |
| `project.godot` 的 F5 / `scenes/main.tscn` | 旧正式五剑养成流程，继续使用 `DemoState`；不能当成新内核整合入口 |
| `scenes/demos/cultivation_engine_v02_tea.tscn` | 新内核《两盏茶》A/B 物件接入；未包含旧正式版完整 C–I / 结局 |

当前师徒新内核已有听教、五剑任一练习、复命、歇息跨日和安全阶段存读档。旧正式版的完整 Tea、天气与生趣尚未整体迁入新内核。具体接口以[运行库 API](../addons/cultivation_mode/README.md)、[内容包说明](../games/README.md)和[师徒整合切片](CULTIVATION_ENGINE_MENTOR_LOOP.md)为准。

## P0 当前结果与复现步骤

规划文档已先提交推送为 `403a254`。随后已完成同源独立 stage 的导入、六组状态测试、两尺寸原生窗口自动流程、跨进程存档、Web 导出与 HTTP 完整读回；详细结果及未验证项见[P0 验证记录](X1_LITE_P0_VALIDATION.md)。目前交付用户试玩，浏览器实际操作／刷新恢复与设备听感仍待确认。以下保留复现方法，不能把命令清单视为未注明项目的通过证明。

### 1. 导入和状态检查

在 X1 Bash 中执行；每轮使用新的日志子目录，保存实际 commit、dirty 状态、命令、完整日志与退出码。

```bash
cd /home/x1-lite/games/shu
pwd
whoami
git status --short --branch
git rev-parse HEAD
GODOT_BIN=/opt/agent-creator/godot/bin/godot
"$GODOT_BIN" --version
"$GODOT_BIN" --headless --path . --editor --quit
"$GODOT_BIN" --headless --path . --script res://tests/cultivation_engine_mentor_loop_test.gd
```

同一候选还需运行已存在的基础、五剑、物件、事件结束与语音专项：`tests/cultivation_engine_test.gd`、`cultivation_engine_motion_test.gd`、`cultivation_engine_quest_test.gd`、`cultivation_engine_event_completion_test.gd`、`cultivation_engine_voice_player_test.gd`（均在 `tests/`）。检查日志中的 `SCRIPT ERROR`、`ERROR`、警告及测试总结，不能只看进程退出码。自动检查使用已有测试的隔离存档目录。

### 2. 原生画面和真实输入

从已登录 X1 远程桌面的终端启动，不向整个系统硬编码显示环境：

```bash
cd /home/x1-lite/games/shu
/opt/agent-creator/godot/bin/godot --windowed --path . res://scenes/demos/cultivation_engine_v02_mentor.tscn
```

真实走通：点师父 → 听教选择 → 后山任选五剑 → 动作收势与唯一结算 → 回廊复命 → 歇息跨日 → 安全阶段保存 → 正常退出并重启 → 继续恢复；再切溪亭包确认两包隔离。记录实际画面尺寸、键鼠、退出行为和资源日志。声音开关和 WAV 解码成功不能代替设备听感验收。

在原仓库直接指定场景不会应用独立构建器的 `--user-dir` 项目覆盖；只用于检查此本机入口。需要与旧正式试玩完全隔离时，以独立 stage 生成的项目为准，并核对其 `project.godot` 用户目录。

### 3. Web 单线程与浏览器存档

```bash
cd /home/x1-lite/games/shu
mkdir -p /home/x1-lite/games/shu/.local/build/x1-mentor-baseline
python3 tools/build_cultivation_engine.py \
  --output /home/x1-lite/games/shu/.local/build/x1-mentor-baseline \
  --entry scenes/demos/cultivation_engine_v02_mentor.tscn \
  --title '蜀山·听教练剑' \
  --app-version 0.2.2-mentor-loop \
  --user-dir shu-cultivation-engine-mentor-loop
```

构建器只准备独立资源闭包，并输出实际 `stage-<id>` 路径；默认入口是 Tea，因此上述显式参数不可省略。用固定 Godot 对输出的 stage 导入，再使用该 stage 的 `Web` 预设导出到它的 `web/index.html`。Linux 首次构建不使用 macOS APFS 专用 `--reuse-stage` 或 `agent-dev` 命令。

复建「补运试阵轻量版」时，把入口改为 `scenes/demos/cultivation_engine_v55_relay_rehearsal.tscn`，使用 `--title '蜀 · 补运试阵轻量版'`、`--app-version 0.4.41-compact-motion`、`--user-dir shu-cultivation-engine-bridge-escort` 并加入 `--compact-motion-atlases`。导入前的 stage 收据 `build-info.json` 会列出采用轻量配置的图集和质量。[体积与画面对比](DEVELOPMENT.md#2026-11-30--补运试阵轻量版)

在确认端口空闲后，以该 stage 的 `web/` 为目录启动本机 HTTP 服务，再在 X1 浏览器检查加载、真实按钮、保存刷新、两包隔离与控制台。当前 P0 已在 X1 启动 [18812 本机预览](http://127.0.0.1:18812/)，README 历史 `127.0.0.1:88xx` 仍是 Mac 当时的服务。Web 存档依赖浏览器及站点来源，同一候选的刷新恢复使用同一浏览器／来源，换机器、端口或浏览器不视为存档迁移。

本机预览可在导出后预压缩引擎、游戏包和启动脚本。把下例路径替换为实际的 Web 导出目录。服务根据浏览器的 `Accept-Encoding` 返回 gzip 或原文件，导出更新后重新生成压缩文件。

```bash
python3 tools/serve_preview.py --directory /absolute/path/to/web --precompress-only
python3 tools/serve_preview.py --directory /absolute/path/to/web --port 18824
```

## 验收与保留资料

- 先建立 X1 同提交的导入／状态、原生画面／输入、Web／刷新恢复三层基线，再开始城镇系统改动；Mac 既有结果只作来源证据。
- Linux 原生通过不代表 Windows 或 Steam Deck 通过；Web 优先与后续 Windows／Steam 目标保持，主开发机已改为 X1。
- 原 A/B 剧情插件退出问题仍是已知项；当前师徒入口不加载这些插件，不能因此将旧问题标为修复。
- Mac 的 `.local/`、Blender 工程、模型／贴图源、原始生成资料、QA 和试玩存档继续保留。以后确需继续编辑的资料先逐项清点、核对可打开与来源，再另行归档；本次不复制目录、不迁移凭据、不清理 Mac。
- 下一具体任务与后续城镇／战斗切片见[整合规划](CHENGPING_INTEGRATION_PLAN.md)。

## 城镇整合后的本地入口

P1b与2D／3D表现整合已通过 [PR #13](https://github.com/jggagi/shu/pull/13) 合入 `main`。继续在 **`/home/x1-lite/games/shu`** 开发，当前分支 `main`，跟踪 `origin/main`；8个已合并远端功能分支及本地城镇分支已清理，全部提交历史仍可从 `main` 到达。承平`/home/x1-lite/games/chengping`继续只是固定来源。没有创建新的合并目录或转回Mac；GitHub归档、分支用途与复现入口见[归档说明](X1_TOWN_INTEGRATION_GITHUB.md)。
