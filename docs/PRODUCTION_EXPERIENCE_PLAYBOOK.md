# 《蜀 · 蜀山剑心录》全栈制作经验与工程避坑宝典（2026-12-19 更新）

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
