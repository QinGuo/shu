# 《蜀 · 蜀山剑心录》全栈制作经验与工程避坑宝典（2026-12-23 更新）

本文档系统沉淀《蜀 · 蜀山剑心录》从四季庭院养成、双城长卷漫游、世纪公园全角色彩蛋到 14 座 3D HD-2D 实景战棋打磨全过程中总结出的**美术管线、空间遮挡、武侠叙事、战棋手感、WebGL2 工程红线与自动化验证方法论**。配合 [HD2D_BATTLE_STANDARD.md](HD2D_BATTLE_STANDARD.md) 与 [SHUSHAN_MILESTONE_SUMMARY.md](SHUSHAN_MILESTONE_SUMMARY.md) 共同使用。

---

## 一、美术管线、头身比统一与角色立体化

### 1. 双轨头身比与 6 帧步跑管线
| 现象 / 痛点 | 根因 | 标准解法 |
| :--- | :--- | :--- |
| 世纪公园、主城与战棋中人物一会儿大一会儿小，Q 版与修长角色混站违和 | 早期静止站姿图与奔跑图集头身比不一致，且旧探索沿用 Q 版缩放 | 1. **四季养成庭院严格保留 Q 版**，保住日常轻松亲和感；<br>2. **探索漫游与 3D 战棋统一对齐至「约 3 头身新女主/反派奔跑态比例」**；<br>3. 所有核心角色通过 [pack_character_locomotion.py](../tools/pack_character_locomotion.py) 产出 `1×` 基准图集（`1536×576`、`256×288`/格、`foot_y=276`、身高 `236px`），再经 [upscale_character_atlases_2x.py](../tools/upscale_character_atlases_2x.py) 带 `PAD=16` 透明隔离带无串边超分至 **`2×` 规格 `3072×1152`（`512×576`/格，第 0 行走、第 1 行跑）**。 |

### 2. 战棋立绘世界高度梯队与主城超采样清晰度
- **战棋角色高度对齐**：在 [courtyard_human_stage.gd](../scripts/chapter1/courtyard_human_stage.gd) 的 `_standee_spec_for` 中显式校准各类单位世界高度，避免敌方机关师、刀客在透视远端显矮：
  - `fire_artificer`（唐震）设为 `1.86m`
  - `blade_disciple` / `cliff_apprentice` / `market_cutthroat` 等刀手护卫设为 `1.78m`
  - `tinglan`（沈听岚）保留 `1.60m` 娇小基准，与主角及双城红颜拉开自然体态层次。
- **主城漫游清晰度与等高比例**：在 [shu_chengdu_district_walker.gd](../addons/cultivation_mode/shu_chengdu_district_walker.gd)、[shu_hangzhou_resident_walker.gd](../addons/cultivation_mode/shu_hangzhou_resident_walker.gd) 与 [town_volumetric_standee.gdshader](../scripts/chapter1/town_volumetric_standee.gdshader) 中启用演员层 SubViewport 超采样、1:1 Billboard、线性过滤与边缘 Alpha 抗锯齿；城内角色身高统一遵循 `2.096427 × display_scale` 基准（严禁回退 `1.52 × display_scale`，否则视觉偏矮约 `28%`）。

### 3. 全员 20 角色 × 3 情绪半身像 & 固定图集红线
- **3 情绪半身像闭环**：全部 20 位角色配齐 `smile / fierce / worried` 共 60 张居中扩边半身像，打通剧情剧场、[xiake_cast_dossier_overlay.gd](../scripts/chapter1/xiake_cast_dossier_overlay.gd)（人物志）与 [wuxia_battle_hud.gd](../scripts/chapter1/wuxia_battle_hud.gd) 实时战斗表情切换（破招/暴击切 `fierce`、濒危受创切 `worried`、回春破敌切 `smile`）。
- **自适应 UV 图集缩放与法线禁缩红线**：6 处角色切片器统一接入 `authored_atlas_scale(tex)`，使 1× 基准 `Rect2` 坐标在桌面端/`--hd-lan`（2×）自动放大 `2.0`，而在 [build_chapter1_web.py](../tools/build_chapter1_web.py) 紧凑版公网导出中可安全对 19 张角色图集施加 `size_limit`（`1536 / 2688 / 3584 / 1024 / 512`）压回 1× 且身高/脚底锚点完全不变；所有 2.5D 法线高度图（`*_normal.webp`，由 [bake_hd2d_character_normals.py](../tools/bake_hd2d_character_normals.py) 烘焙）**仍必须保持 `size_limit = 0` 并关闭 `process/fix_alpha_border`**，防止透明扩展破坏高度通道。

---

## 二、手绘实景台板与前景深度遮挡（重中之重）

| 痛点 | 根因 | 标准解法 |
| :--- | :--- | :--- |
| **边缘走位格悬空于江面/水池外** | 手绘台板 `PAINTED_STAGE_PLATES` 的 `target / yaw / pitch / size` 未与 `6×5` 六角格 `unproject_position` 联调 | 修改 [wuxia_scenic_battle_stage.gd](../scripts/chapter1/wuxia_scenic_battle_stage.gd) 任一台板机位（如 `stage_chengdu_wanli` 的 `Vector3(3.18, 0.20, -1.25), size=12.85`）后，必须遍历全部 `30` 个六角格在 `1280×720` 下的投影坐标，确认四角与边缘格 `100%` 落在可行走石板地面以内。 |
| **角色踏入前排格位后半身截断或彻底消失；3D 货箱隐形** | `*_occ.webp` 前景遮罩误用整块矩形包围盒涂满了码头地面（如 [plate_chengdu_wanli_occ.webp](../assets/art/occluder_masks/plate_chengdu_wanli_occ.webp) 曾含 `g=0xbd` 大矩形覆盖可行走石板，`prop_base_v = 0.741` 大于角色 `foot_v`），导致 [foreground_depth_occluder.gdshader](../scripts/chapter1/foreground_depth_occluder.gdshader) 将空地面覆盖画在演员与 3D 货箱上方 | 1. 前景遮罩的 `R` 通道只能精确抠出真正立于镜头最前端的灯柱、垂柳、石栏前沿轮廓，**严禁把低矮栏杆背后的平坦地面涂入 `occ_mask`**；<br>2. `G` 通道准确标注遮挡物触地基线 `prop_base_v`；<br>3. 制作完成务必让角色走遍前排格位实机验图。 |
| **千篇一律的松木栅破坏场景沉浸感** | 14 座战场共用了单一木栅阻挡物样式 | 在 [courtyard_human_stage.gd](../scripts/chapter1/courtyard_human_stage.gd) 通过 `_resolve_barricade_style` 与 `_rebuild_styled_gate_debris` 按舞台构建 6 类匹配路障与对应碎裂残骸：`marble_balustrade`（西湖/音乐广场/北关汉白玉断栏）、`cargo_crates`（成都/市井丝帛木箱）、`sword_pedestal`（问天/天衡镇剑石台）、`ruined_arch_rubble`（苍玄残碑石块）、`bamboo_fence`（竹亭/药谷青竹篱）、`pine_palisade`（松崖/庭院松木栅）。 |

---

## 三、武侠叙事架构与群像张力设计

1. **四层剥茧人物弧光**：
   - 双红颜（杭州 **林楚汐** · 天心剑谱末代守卷人；成都 **祝红缨** · 古蜀赤卫军遗孤首领）与双反派（**莫笑生** · 青城弃徒残戏客；**萧止戈** · 悲剧圣徒天衡尊者）全部采用 **「市井/误导表象 $\rightarrow$ 反常细节伏笔 $\rightarrow$ 立场与人性拷问 $\rightarrow$ 终局身世反转」** 四层揭秘结构，令前期每个闲笔都能在后期收束回响。
2. **双雄镜像的剑心终问**：
   - 莫笑生走向极致的「失序」（看穿名门画皮后以疯癫拆台撕伪）；萧止戈走向极致的「秩序」（以「止戈为武」强夺秘籍封绝武林，却算漏民间侠气抽空后权奸坐大、塞外铁骑压境）。主角与林、祝二人的回答立于两极之间：**剑非为粉饰太平或宣泄毁灭，而是明知世道有裂痕，仍愿替身后之人挡下风雨。**
3. **群像张力矩阵与双线体验**：
   - 围绕主要角色整理「外在身份 / 身世秘密 / 不为人知的美好面 / 阴暗面 / 互相误解与评价」，转化为 [chapter1_full_journey_director.gd](../scripts/chapter1/chapter1_full_journey_director.gd) 与 [xiake_cast_dossier_overlay.gd](../scripts/chapter1/xiake_cast_dossier_overlay.gd) 中的街区偶遇与阵前互评（Ensemble Banter）。
   - **宋境九州大地图 $\times$ 世纪公园**：主界面接入《山河舆图·宋境九州》手绘写实空间点击直达；右下角保留 [century_park_stage.gd](../scripts/chapter1/century_park_stage.gd)《世纪公园》现代彩蛋广场，集齐 20 位角色用于对话彩蛋与音乐广场三阶实战试武，实现剧情沉浸与高频研发调试的优雅解耦。

---

## 四、现代回合制武侠战棋手感与交互设计

1. **打击爽感三件套**：
   - **近战位移闭环**：出手前摇先顺剑风向量滑步贴近受击格，命中瞬间执行非对称顿帧（攻方定格极伸展帧、受方 `58Hz` 高频受创震颤），收招顺滑撤回原位。
   - **宋韵弹道书法印章**：在 [courtyard_human_stage.gd](../scripts/chapter1/courtyard_human_stage.gd) 实装 `crit` / `break` / `water` / `flank` / `parry` / `heal` 六类宣纸金边弹道印章，替代早期调试白字。
   - **大招特写与终结镜头**：江砚秋施展高阶绝学触发半身像立绘 Cut-in，最后一击触发镜头微推与顿帧收尾。
2. **现代自动托管（`[B] 托管中`）范式**：
   - **绝对不隐藏战斗 HUD**：开启 `[B]` 托管保持 `manual_mode = true` 且 [wuxia_battle_hud.gd](../scripts/chapter1/wuxia_battle_hud.gd) 全程可见（[chapter1_mode_view.gd](../scripts/chapter1/chapter1_mode_view.gd) 顶栏按钮与 HUD 内 `HudAutoPilotButton` 双向同步），玩家点任意战棋格即瞬时切回手动。
   - **AI 战术决策顺序**：低血量服药 $\rightarrow$ 高真气群体天书 $\rightarrow$ 躲避地面蓄势红格 $\rightarrow$ 优先破招与**逼水落澜**地形震退。
3. **低门槛高频爽点机制（[hd2d_manual_tactics_controller.gd](../scripts/chapter1/hd2d_manual_tactics_controller.gd)）**：
   - **指敌直连**：点击射程外但「走位可达 + 可出招」的敌人，自动择优走位并衔接出招；
   - **同伴夹击追斩**：主角与友方构成夹击态势时，自动触发同伴补刀追斩并弹出 `夹击!` 金琥珀印章；
   - **真·逼水落澜与连锁破招**：桥畔/水岸震退触发 [hd2d_wuxia_vfx.gd](../scripts/chapter1/hd2d_wuxia_vfx.gd) `spawn_water_splash_burst_3d` 溅水并附加 `湿缓`（`wet_slow`）；震退撞入邻格蓄势火雷圈直接炸断蓄势；地面 `compute_charging_danger_cells()` 常驻危险警示格。
4. **新旧 HUD 图层隔离铁律**：
   - 当 `WuxiaBattleHud` 可见时（`_is_modern_wuxia_hud_active()`），底层舞台必须同步屏蔽 `_show_contact_plaque`、`_draw_damage_number`、`_draw_field_caption`（左上角招式字）、`_draw_exchange_readout`（右上角「第 0 拍」白卡）与 `_vfx.show_cutin`，杜绝重影与文字穿透。

---

## 五、Godot 4 + WebGL2 渲染与四分包工程红线

| 领域 | 工程红线 / 坑点 | 正确做法 |
| :--- | :--- | :--- |
| **WebGL 透明视口着色器** | 在 `transparent_bg = true` 的 3D `SubViewport` 内使用 `blend_add` 会导致 Alpha 混合异常、水花/特效泛黑或半透明边缘发污 | 一律改用 **`blend_mix`** 并显式输出 **`ALPHA`**（如 `spawn_water_splash_burst_3d`）。 |
| **9 语 Web 字体缺字** | 打包进 `index.pck` 的 9 套字体字形有限，生僻字或 Emoji 在异地浏览器会显示 `□` 方框（例如曾用「滞」缺字，后改用已收录的 `湿缓`） | 严禁在 UI 文案使用 Emoji；每次改字必跑 [check_web_fonts.py](../../../.agents/skills/shu-verify/scripts/check_web_fonts.py)，确保 `MISSING_IN_9_WEB_FONTS: {}`。 |
| **GDScript 4 强类型数组** | 1. `[...] if cond else [...]` 不能直接赋给 `Array[T]`；<br>2. 通过 `.call("fn", ..., [Vector2i(2,0)])` 反射调用接受 `Array[Vector2i]` 的函数会触发运行时 `Invalid type (via call)` 报错 | 三元赋给无类型 `: Array`；反射 `.call()` 前必须先声明强类型局部变量：`var cells: Array[Vector2i] = [Vector2i(2, 0)]`。 |
| **四分包体积与资源扫描** | 首屏包过大或动态拼接 `res://` 路径导致 Web 导出漏包（`build_chapter1_web.py` 依赖正则扫描字面量） | 控制 `index.pck <= 36.0 MB`、`hangzhou.pck <= 68.5 MB`（必要时微调 `battle_plates` WebP 压缩质量 `0.56 -> 0.53`）；所有 `res://` 路径须保留完整字面量供 `RES_REF_RE` 扫描。 |
| **Web 移动端适配** | 运行时在 Web 端切换 `CONTENT_SCALE_ASPECT_EXPAND` 不会重设画布贴图比例，画面仍按旧 16:9 裁剪 | 在初始化阶段根据移动端横屏视口（CSS 高 `< 560`）设定 720 高等比例设计帧；切勿依赖运行时切 `Expand`。 |

---

## 六、四阶段自动化验证与无头实机录屏方法论

1. **全量 E2E 的耗时规划与确定性隔离**（[chapter1_full_e2e_test.gd](../tests/chapter1_full_e2e_test.gd)）：
   - 全量测试现已达 `1,618+` 项检查，CPU 无头完整跑完约需 `400~450` 秒，工具通知超时须设为 **`500s`**，切勿误判为卡死而中途强杀。
   - 校验存活态减益（如击退附加 `wet_slow`）时，必须预先清空同格多余敌兵站位并赋予受试目标足够血量（如 `hp = 80`），避免前置测试或随机暴击直接击杀目标导致减益未挂上的假阴性失败。
2. **Chrome 无头流畅实机录屏（SwiftShader 提速配方）**：
   - 在无头 SwiftShader 下，单次全尺寸 PNG `Page.captureScreenshot` 耗时约 `0.55s`（仅 `~1.7 fps`），动作招式极易漏帧。
   - **标准做法**：仅用 PNG `captureScreenshot` 抓取静态对比大图；动态战斗过程改用 CDP **`Page.startScreencast`（`format="jpeg", quality=92, everyNthFrame=1` + 收到帧即刻异步回复 `screencastFrameAck`）** 记录每帧墙钟时间戳，再用 Python 按 **`15 fps`** 单调时钟重采样，最后用系统 `/usr/bin/ffmpeg` 配合 **`-c:v libopenh264 -b:v 4M -pix_fmt yuv420p -movflags +faststart`** 封装（当前系统无 `libx264`，且 FFmpeg 9 抽帧须用 **`-fps_mode vfr`** 替代已移除的 `-vsync vfr`）。
3. **逐帧目视终检不可替代**：
   - `Console errors: 0` 无法捕获「前景遮罩误吞角色」「六角格漂浮」「旧白卡透底叠字」等空间视觉缺陷；每次重要视觉/战斗改动后，必须对交付 PNG 与视频关键帧逐张调用 `read_file` 亲眼核验通过后再清理 `/tmp/shu_verify_*` 并交付。

---

## 七、4K 混合超分、物理接地软阴影与双档导出/快速冒烟经验（2026-12-19）

### 1. 266 张美术资产 4K/2× 混合超分管线与避坑红线
- **分层模型选型**：
  - 116 张成杭城市背景（1.5× 轻超分）：`realesr-animevideov3-x2 -s 2` 速度约快 5×，相关性 `r >= 0.98`。
  - 60 张半身像、5 张 UI/大地图与 19 张角色战斗/漫游图集：`realesrgan-x4plus-anime -s 4` → LANCZOS 精准回缩至目标 2×/2.5K 尺寸，线条最锐利。
  - 剧情 CG 与手绘台板：百炼 `qwen-image-3.0-pro` 精修至 `2560×1440`；**必须串行执行并间隔 ~10s**（并发会触发 HTTP 429）。提示词里的“去字/无文字”约束会擦除原图内嵌题字（如 `cg_story_heroines_duo.webp`），须逐张复查并保留 `.local/upscale_4k/orig/` 备份。
- **严禁超分的着色器数据图**：`*mask*`、`*-water.png`、`*-occlusion.png`、`*_normal.webp` 及低色数小尺寸遮罩 PNG 绝不可超分（超分会扩散颜色边界并令体积暴涨 ~10×）。
- **RGBA 前景掩码相关性门控**：透明像素 RGB 噪声会导致全图 RGB 相关性失真；RGBA 资产必须同时校验 `r_alpha >= 0.985` 与前景区域（原图 `A > 32`）掩码 RGB 相关性 `r_rgb_masked >= 0.975`。
- **网格图集零串边与自适应切片**：通过 [upscale_character_atlases_2x.py](../tools/upscale_character_atlases_2x.py) 对每格四周填充 `PAD=16` 透明隔离带后再 4× 超分回贴 2× 网格，强制校验全部分格边界 `border_px == 0`（可用 `--verify-only` 秒级自检）。全端 6 处切片器（[hd2d_standee_fighter.gd](../scripts/chapter1/hd2d_standee_fighter.gd)、[wuxia_character_motion.gd](../scripts/chapter1/wuxia_character_motion.gd)、[century_park_stage.gd](../scripts/chapter1/century_park_stage.gd)、[tea_walk_stage.gd](../scripts/chapter1/tea_walk_stage.gd)、[chengdu_actor.gd](../addons/cultivation_mode/chengdu_actor.gd)、[painted_town_walker.gd](../addons/cultivation_mode/painted_town_walker.gd)）统一通过 `authored_atlas_scale(tex)` 自适应缩放 1× 切帧坐标。
- **例外边界**：顶点像素空间与遮挡图强耦合的 `Sprite2D` 图集（如 [shu_qiantang_resident.gdshader](../addons/cultivation_mode/shu_qiantang_resident.gdshader) 中 `VERTEX * art_scale` 绑定 `1536×1024` 遮挡图）不盲目放大，避免破坏遮挡对齐。

### 2. 14 关实景台板物理软阴影与全漫游共享剪影阴影
- **乘算压暗底图，拒用死灰半透明贴片**：3D 战斗阴影在 [hd2d_standee_fighter.gd](../scripts/chapter1/hd2d_standee_fighter.gd) 中经裁剪空间 UV 采样真实台板底色并乘以 `pow(shadow_mul_tint, 2.2)` 线性压暗；2D 漫游统一复用 [roam_silhouette_shadow.gd](../scripts/chapter1/roam_silhouette_shadow.gd) 的 `blend_mul` 剪影着色器（覆盖世纪公园、茶街与成杭街区居民）。
- **亮度比标定法**：按 [wuxia_scenic_battle_stage.gd](../scripts/chapter1/wuxia_scenic_battle_stage.gd) 的 `STAGE_STANDEE_LIGHTING` 逐关对齐太阳方位，实测角色落影与同图手绘固有阴影（如战鼓/石柱影）亮度比，标定目标 **`0.62 ~ 0.66`**。
- **12-tap Vogel 软半影与零悬空锚定**：采用 12-tap Golden-Angle Vogel disk 实现接触硬化软半影 + 鞋底接触 AO；缓存 `_compute_boot_pad_frac` / `_compute_boot_pad` 自动扫描贴图底端透明留白，保证阴影紧贴鞋底；路障统一使用 6 类解析投影 `BarricadeGroundShadow`。
- **主城 3D 投影两条铁律**：在 [chengdu_actor.gd](../addons/cultivation_mode/chengdu_actor.gd) 与 [shu_chengdu_district_walker.gd](../addons/cultivation_mode/shu_chengdu_district_walker.gd) 中必须读取局部 `sun.basis.z`（严禁 `global_basis.z`，因初始化在入树前执行）；且阴影长度须限制在 **`<= 0.40 ~ 0.45 × 身高`**，防止投影爬上背景手绘垂直墙面。

### 3. 公网紧凑包与局域网 4K 满血包双档导出
- [build_chapter1_web.py](../tools/build_chapter1_web.py) 维护两档职责分离的 Web 产物：
  - **公网 itch.io 紧凑档**（默认）：严守 `index.pck <= 36.00 MB`（当前 **`35.93 MB`**）与 `hangzhou.pck <= 68.50 MB`（当前 `64.55 MB`），19 张 2× 角色图集自动通过 `size_limit` 回缩 1× 并保持 `q=0.38` 紧凑上限。
  - **Mac mini 4K 满血档**（`--hd-lan --output .local/build/chapter1-web-hd`）：覆盖所有尺寸与画质上限（`q=0.88, slim=0`），`index.pck = 83.55 MB`（gzip `81.37 MB`）。
- 异机试玩通过 `tools/serve_preview.py --host 0.0.0.0 --port 18825` 部署，回复前必查 `HTTP 200`、`Content-Encoding: gzip` 与最新 `Last-Modified`，并提醒 **`Cmd + Shift + R`** 强刷浏览器缓存。

### 4. 分层验证提速 47×：`< 9s` 快速冒烟 + `~7 min` 全量回归
- 新增单实例快速冒烟门禁 [fast_smoke_test.gd](../tests/fast_smoke_test.gd)（只实例化 **1 次** `scenes/chapter1.tscn`，串联数据包/叙事/`SHU1:` 存档、4K/2× 资源尺寸、3D 战棋/14 关阴影/背向走跑、世纪公园、茶街、成杭城市场景 6 大模块），**`66 checks, 0 failures`** 仅需 **`~8.9s`**（提速约 47×）。
- 日常改动先跑 `fast_smoke_test.gd` + 必要 `DISPLAY=:0` 实拍截图（`verify_clarity.gd` / `verify_shadows.gd` / `verify_park_shadows.gd` / `verify_roam_shadows.gd`）；版本收口再跑全量 [chapter1_full_e2e_test.gd](../tests/chapter1_full_e2e_test.gd)（当前 `1639 checks, 0 failures`）。

---

## 八、全主线/支线 + Web 字库 + 多分辨率跨容器 UI + 内存泄漏 `< 35s` 全栈审计与画质三档沉淀（2026-12-23）

### 1. 4 层单实例 `< 35s` 全栈审计架构（复用技能 `godot-quest-and-ui-audit`）
沉淀为独立审计脚本 [verify_all_quests_and_ui_audit.gd](../tests/verify_all_quests_and_ui_audit.gd) 与可复用技能 [godot-quest-and-ui-audit](../.agents/skills/godot-quest-and-ui-audit/SKILL.md)（同步安装至全局 `~/.gemini/config/skills/godot-quest-and-ui-audit/`），全程只实例化 **1 次** 主场景，约 **`32s`** 完成 `4,077` 项深度体检：
1. **Layer 1（`~0.45s` 数据与剧情路由）**：全量核验 10 章外部 JSON（39 幕 × 4 旗标变体）、52 幕内部剧场、`4×3` 出身突围与 5 条 Ch0–Ch9 全路线结局判词、茶道 9 阶 38 动作、成杭双城十景/主幕/支线、奇遇、20 月度事件、Ch2 七站、Ch3 四站、8 棋局、7 层剑塔与每日试炼的脚本、配图与舞台引用完整性。
2. **Layer 2（`~0.30s` Web 打包字库真值扫描）**：严格按 `index.pck` 实际打包的 8 套 `FontFile.has_char(cp)` 校验（剔除宿主机 `SystemFont` 回退带来的假阳性），扫描全部 `449` 个 `.gd / .json` 文件共 `2,665` 个唯一字符。
3. **Layer 3（`~31s` 36 界面 × 3 分辨率跨容器 UI 与孤儿节点审计）**：在单实例下切换 **`1600×900`（4K 16:9）**、**`1440×900`（16:10 桌面）** 与 **`844×390`（移动横屏 `720p` 等比帧）** 共 `108` 次实机界面检查；结合 `ScrollContainer` / `clip_contents` 祖先有效裁剪区与顶层模态遮罩作用域，零误报检测 `OOB`、跨容器 `BTN_OVERLAP`、`FPS_OVERLAP`、`TEXT_SQUASH`、`TEXT_CLIP`、`TINY_BTN`、`BAD_TEXT` 及 `Performance.OBJECT_ORPHAN_NODE_COUNT`。
4. **Layer 4（`DISPLAY=:0` 防 DPMS 假死硬件 OpenGL 实拍拼图）**：物理显示器处于休眠/省电时，`await RenderingServer.frame_post_draw` 会无限阻塞等待 X11 vsync；改为窗口化 + `RenderingServer.force_draw(true)` 后，瞬时在 `AMD Radeon 780M` OpenGL 上抓拍 51 张实机帧，并用 [stitch_contact_sheet.py](../.agents/skills/godot-quest-and-ui-audit/scripts/stitch_contact_sheet.py) 拼为 5 张 Contact Sheet 逐帧目视复核。

### 2. 实战捕获并清零的 10 项真实隐患清单
| 类别 | 位置 | 问题与根因 | 修复方案 |
| :--- | :--- | :--- | :--- |
| 剧情坏路径 | [chapter1_full_journey_director.gd](../scripts/chapter1/chapter1_full_journey_director.gd) | `story_ch3_finale` 误指不存在的 `battle_plates/plate_pine_cliff.webp` | 修正为 `stroll_scenes/stroll_pine_cliff.webp` |
| Web 字库缺字 | [chapter1_chengdu_host_view.gd](../scripts/chapter1/chapter1_chengdu_host_view.gd)、[chapter1_hangzhou_host_view.gd](../scripts/chapter1/chapter1_hangzhou_host_view.gd) | 9 处按钮/提示使用了 Web 字体包未收录的 `▾ / ☾ / ⚔` | 替换为已收录的 `· / ◆ / ★`，实现 `2,665` 字符零缺字 |
| 紧凑高溢出 | [chapter1_build_overlay.gd](../scripts/chapter1/chapter1_build_overlay.gd) | `844×390`（设计高 `720px`）下经脉图过高导致底部提示文字溢出至 `y=725` | `vp.y < 780` 时收紧上下边距（`20/18px`）并将经脉图限高 `260px` |
| 名牌碰撞与裁边 | [century_park_stage.gd](../scripts/chapter1/century_park_stage.gd) | 世纪公园 NPC/灵兽头顶名牌在窄屏越界且相互重叠 | 增加全宽视口裁边保护与 3 轮纵向碰撞推挤 |
| 列表溢出 | [chapter1_mode_view.gd](../scripts/chapter1/chapter1_mode_view.gd) | `TenStagesGrid` 在 `844×390` 下第 13–14 行溢出底边 | 外包 `TenStagesScroll`（`ScrollContainer`） |
| 主线栏遮挡图钉 | [chapter1_hangzhou_host_view.gd](../scripts/chapter1/chapter1_hangzhou_host_view.gd) | `HangzhouMainQuestBar` 置于 `(18, 110)` 遮挡西湖运河与黄龙洞图钉 | 下移至左下缩放条上方（`offset_top=-104, offset_bottom=-52`） |
| 快捷入图卡遮挡 | [xiake_song_grand_map_overlay.gd](../scripts/chapter1/xiake_song_grand_map_overlay.gd) | 大地图快捷入图卡仅 4 候选方位，仍压住青城图钉 | 扩展为 8 候选防重叠方位 |
| 桌面宽屏提示遮挡 | [xiake_cultivation_stage.gd](../scripts/chapter1/xiake_cultivation_stage.gd) | `1440×900` 下首日微提示条压住顶栏 `HudQuickStrollButton` | 阈值改为 `top_y = 72.0 if vp.x < 1560.0 else 18.0` |
| 浮标遮挡杭州底栏 | [chapter1_mode_view.gd](../scripts/chapter1/chapter1_mode_view.gd) | `LiveFpsHudBadge` 默认左下 `x=12` 覆盖杭州地图缩放/图幅按钮 | 增加 `_sync_fps_hud_badge_layout()`，杭州大地图打开时自适应右移至 `offset_left = 324` |
| `CanvasItem` / `ObjectDB` 泄漏 | [wuxia_battle_hud.gd](../scripts/chapter1/wuxia_battle_hud.gd) | 无头像杂兵先 `TextureRect.new()` 创建 `IntentUnitAvatar` 再判空纹理，导致未入树孤儿节点退出泄漏 | 改为先取 `av_tex` 并判 `!= null` 后再实例化（用 `Node.print_orphan_nodes()` 秒级定位），进程退出 `0` 泄漏 |

### 3. Mac mini 4K 三档软阴影画质与 `F3` 实时帧率浮标
- 在 [wuxia_settings_store.gd](../scripts/chapter1/wuxia_settings_store.gd) 与 [wuxia_settings_overlay.gd](../scripts/chapter1/wuxia_settings_overlay.gd) 持久化三档画质配置：**全效高配**（12-tap 软阴影 / `2.0x` 战斗 SubViewport 上限）、**均衡标准**（6-tap / `1.35x`）、**轻快省电**（4-tap / `1.0x`），并在战斗顶栏 `◆ 设置` 中同步暴露切换按钮。
- 实装 `[F3]` 快捷键开关的 `LiveFpsHudBadge`，实时显示 `FPS · ms · 画质档位(N采样)`；浮标默认贴左下安全角并随杭州底栏自动避让，零遮挡全端 36 处界面。

### 4. 圆润字体（`ChillRoundGothic_Medium`）与舒适大字三档缩放
- 通过 [rebuild_rounded_fonts.py](../tools/rebuild_rounded_fonts.py)（基于 SIL OFL 1.1 `ChillRoundGothic_Medium.otf`，开启 `hinting=1` 轻度微调与 `subpixel_positioning=1`）重建 11 套运行字库，将剧场对白抬升至 `20px`、选项 `18px`、基础主题 `19px`，并整体抬升全端 49 个界面共 867 处硬编码字号 `+2px`；同时在「系统设置」提供 `ui_font_scale` 三档实时缩放（**紧凑细腻 `960p` / 舒适大字 `900p` 默认 / 特大护眼 `810p`**）。
- **去重保预算**：`ShuChapter1Serif.otf` 承载全量 `~2,823` 字形并集，而 `ShuCultivationEngineSerif.ttf` 严格按 `source-cultivation-engine.json` 裁剪至 `~1,116` 核心字形，避免在 `index.pck` 内双份重复存储导致紧凑包突破 `36.00 MB`。

## 九、13 人黄金声纹双模型 TTS、包外零膨胀流式配音与场景底图纯空景规范（2026-12-23）

### 1. 双模型本地 TTS 声纹一致性与反“夹子音”铸造体系
- **Step 1（定音选角 · 避免短视频“夹子音”）**：使用 `Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign` 生成全角色棚录级胸混真声黄金母带（`.local/voice_bible/anchors/*.wav`，定版后 `chmod a-w` 只读封存；规格归档于 [voice_bible_v1.json](narrative_design/voice_bible_v1.json)）。标定台词须使用**句号结尾的平和陈述句**（禁用感叹号/问号，避免引擎自动拔高音调）。
- **硬指标门控与 MBTI 情绪上限**：以 `librosa.pyin` 校验 `median_F0` 基频（**全女角 `< 248 Hz`** 杜绝动漫/夹子音，**全男角 `< 185 Hz`**），并为每个角色设定 MBTI 情绪护栏（如林楚汐 22 岁 INFP 锁定 `~206 Hz` 自然青年女真声，即使触及底线也不暴怒嘶吼；谢清秋按列传核实为 28 岁女性女中音 `~183 Hz`）。
- **Step 2（全游戏一致克隆生产）**：使用 `openbmb/VoxCPM2` 可控声音克隆（`reference_wav_path` 锁死黄金母带音色 + `(control)` 情绪导演词）批量生成 `48 kHz` 实机台词与战斗喝声，确保同一角色跨全游戏章节音色高度统一。

### 2. 包外零膨胀（`index.pck +0 KB`）流式语音接入
- **解码格式铁律**：Godot 4.7 `AudioStreamOggVorbis.load_from_buffer()` 仅支持 **Ogg Vorbis（`ffmpeg -c:a libvorbis -q:a 3`）**，不支持 `libopus`。
- **台词清洗与确定性索引**：[build_voice_slice.py](../tools/build_voice_slice.py) 自动剥离对话中的第三人称舞台提示，仅由角色朗读 `「...」` 引号对白（纯动作句交由说书旁白 `narrator`），并以 `md5(display_text.strip())[:12]` 作为 `manifest.json` 键名，天然覆盖全部 `origin_variants` 分支。
- **Web 端流式播放器**：[wuxia_voice_streamer.gd](../scripts/chapter1/wuxia_voice_streamer.gd) 在 Web 端通过 `JavaScriptBridge` 解析完整基准 URL 且强制 `http.use_threads = false`；`sw.js` 排除 `/voices/` 与 `/tts_demo/` 以防 CacheStorage 膨胀；Headless 模式自动静默以保持 UI 审计 `0` 孤儿节点。同步实装「人声配音音量」（默认 `90%`）、「重听对白」按钮以及等语音播完再留 `0.65s` 气口翻页的「自动演剧」。

### 3. 通用剧场/闲逛底图“纯空景（Empty Plate）”铁律与开局 CG 进首包
- **严禁背景画死路人**：`assets/art/stroll_scenes/*.webp`（听雨回廊、百草药圃、翠竹凉亭、蜀山古街、松崖云海，以及新增的雨夜茶寮 `stroll_teahouse_rain.webp`）等叠加前景立绘的通用背景图，必须为 100% 无人的纯空景建筑山水；早期画死的写实比例白衣路人已通过百炼 `qwen-image-3.0-pro` 全部擦除并无缝修复。
- **开局必看剧情 CG 纳入首包 + 异步立绘隐藏**：将 `cg_story_baishi.webp` 与 `cg_story_ch0_teahouse_rain.webp` 直接加入 [build_chapter1_web.py](../tools/build_chapter1_web.py) 的 `core` 集合，保证十章主线、七章江湖篇及一月/一年养成模式首帧即显示正确奉茶拜师 CG（紧凑档 `index.pck = 35.87 / 36.00 MB`）。同时在 [chapter1_story_theatre_overlay.gd](../scripts/chapter1/chapter1_story_theatre_overlay.gd) 与 [xiake_month_event_overlay.gd](../scripts/chapter1/xiake_month_event_overlay.gd) 的 `ensure_sword_arts_loaded` 回调中同步隐藏前景双人立绘槽并柔化雾层，防止后续章节异步 CG 就绪后出现立绘叠画。

---

## 十、2026-12-26 · `v1.0.0-rc1` 二十九景 × 二十八群像 × 二十一声纹收官沉淀

### 1. 84 张全员三情绪半身像（Bailian 白底洪水填充透明化管线）
- 对新增 8 位原创名宿（司徒清墨、厉苍崖、苍澜客、赤松子、花千络、裴清辞、柳千盏、沈秋水）沿用既有单张 `1024×1024` RGBA 半身像作为底图参考，经 `qwen-image-3.0-pro`（`--workers 2`、`--watermark false --prompt-extend false`）补生 16 张同源兄弟情绪（`smile / fierce / worried`），达成全员 **`28 × 3 = 84` 张**。
- 后处理统一采用 **边界洪水填充白底抠图**（`cmin >= 238 & sat <= 18` 种子区域）+ **2px 软抗锯齿过渡带** + **底部 `42px` 纵向渐隐**，严防眼白与素白衣袖被误掏空；拼图（`8×3` 暖宣纸 `#F5F0E6` 底）逐帧目视验收后再入库，同步接入 `XiakeCharacterActor.BUST_EXPR_PATHS` 与 `XiakeCastDossierOverlay.BUST_EXPR_MAP`。

### 2. 21 声纹双模型离线 TTS 扩展与防误匹配红线
- X1 Lite 默认 `python3` 为 `cp315`，而本地缓存 PyTorch/TTS wheel 面向 `cp312`；离线调用须显式指定 `uv run --offline --python 3.12 --extra-index-url https://download.pytorch.org/whl/cpu --index-strategy unsafe-best-match`。
- [build_voice_slice.py](../tools/build_voice_slice.py) 扩充至 **21 位**声纹：新增 `hua_qianluo`、`shen_qiushui` 纳入 `FEMALE_SPEAKERS`（基频硬门控 `< 248 Hz` 并软化感叹号防止滑入尖细音）；**关键防错**：必须在 `s.startswith("沈")` 前显式匹配 `"沈秋水"` / `"秋水"`，防止与 `沈听岚` 串音。
- 增量补生采用 `VoxCPM2` 双分片并行（`--shard 0/2` & `--shard 1/2`，各 `--threads 8`）后 `--manifest-only` 归并；`corpus_export.json` 与 `trunk/chapters/ch00..ch09_*.json` 实时台词统一以 `md5(display_text.strip())[:12]` 索引并校验 100% 命中。

### 3. 桌面独立版外置 `voices/` 目录探测与 `v1.0.0-rc1` 发布对齐
- [wuxia_voice_streamer.gd](../scripts/chapter1/wuxia_voice_streamer.gd) 的 `_desktop_voice_dir()` 在 `res://.local/voices` 与 `user://voices` 之间增加 **`OS.get_executable_path().get_base_dir().path_join("voices")`**，使导出的 Windows / Linux 独立桌面包无需打大 `.pck` 即可自动读取同级外置 `voices/` 流式语音包。
- 统一升版 `project.godot`（`1.0.0-rc1`）与 `export_presets.cfg`（`1.0.0.0`，`蜀道侠客行`），并将人物志、世纪公园、发行指南与里程碑文档同步至 **十章主线 × 29 名景战场 × 28 全规格群像 × 35 支线原稿 × 21 声纹**。
