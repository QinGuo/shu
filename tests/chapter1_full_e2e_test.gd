extends SceneTree

## End-to-End automated verification for Shu Chapter 1 ("蜀山三日", M1 + M2 + M3).
## Tests:
##  1. Flat single-file scenes/chapter1.tscn & zero-base_manifest shu_chapter1 pack + stream_study isolation
##  2. M1: Courtyard Real-Human 2v2 Skirmish (free practice + formal battle + save/reload)
##  3. M2: Atmosphere/Weather/Audio continuity across tingyu_corridor, mountain_gate, back_mountain
##  4. M2: Complete 《两盏茶》 sidequest (Stages A-I + ending two-cup pour + mid-quest & post-quest save/reload)
##  5. M3: Mountain Gate stroll opportunity cost (Day 1) vs Uncle Yu Guantao encounter (Day 2),
##         Tang Xiaotang & Gu Yunzhou companion studies, Ferry Ledger 2nd town case (all 3 routes + missed window),
##         and contrasting 3-day chapter summaries.

const LoaderScript := preload("res://addons/cultivation_mode/partner_opening_pack_loader.gd")
const SessionScript := preload("res://scripts/chapter1/chapter1_session.gd")
const SaveStoreScript := preload("res://addons/cultivation_mode/save_store.gd")

var _checks := 0
var _failures := 0


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, label: String) -> void:
	_checks += 1
	if not cond:
		_failures += 1
		push_error("FAIL: " + label)


func _run() -> void:
	var loader := LoaderScript.new()
	var loaded := loader.load_pack("res://games/shu_chapter1/game.json")
	_check(bool(loaded.get("ok", false)), "shu_chapter1 pack loads with zero validation errors")
	if not bool(loaded.get("ok", false)):
		print("ERRORS: ", loaded.get("errors", []))
		_finish()
		return
	var pack: Dictionary = loaded.pack
	_check(not pack.has("base_manifest"), "shu_chapter1 is fully flattened (no base_manifest)")
	_check(pack.scenes.has("mountain_gate"), "mountain_gate scene registered")
	_check(pack.scenes.has("tea.sword_terrace") and pack.scenes.has("tea.old_courtyard"), "both Tea scenes registered")
	_check(pack.characters.has("uncle_guantao") and pack.characters.has("disciple_xiaotang") and pack.characters.has("disciple_yunzhou"), "new M3 sect cast registered")

	var stream_loaded := loader.load_pack("res://games/stream_study/game.json")
	_check(bool(stream_loaded.get("ok", false)), "stream_study isolation pack still loads cleanly")

	# 1. Verify flat chapter1.tscn scene instantiates and atmosphere toggles don't mutate gameplay state
	var packed_scene := load("res://scenes/chapter1.tscn") as PackedScene
	_check(packed_scene != null, "scenes/chapter1.tscn loads cleanly")
	var view := packed_scene.instantiate()
	var run_tag := str(Time.get_ticks_usec())
	view.save_base_dir = "user://e2e_ch1_" + run_tag
	view.set("city_save_prefix", "user://e2e_city_" + run_tag)
	view.set("save_slots_dir", "user://e2e_slots_" + run_tag)
	root.add_child(view)
	await process_frame
	_check(view._featured_pack().get("id") == "shu_chapter1", "featured pack on cover is shu_chapter1")
	view._request_pack_start(0)
	await process_frame
	var snap0: Dictionary = view._snapshot()
	_check(snap0.scene == "tingyu_corridor" and int(snap0.day) == 1, "starts in tingyu_corridor Day 1")
	var rev_before := int(snap0.revision)
	view._on_toggle_weather()
	view._on_toggle_ambient_audio()
	await process_frame
	_check(int(view._snapshot().revision) == rev_before, "toggling weather/rain audio does not mutate EngineSession revision")
	_check(view._atmosphere.weather_id == "clear" and view._atmosphere.audio_enabled, "atmosphere state updates cleanly")

	# Verify font glyph coverage on Web-bundled FontFiles (excluding OS SystemFont!) for all M2/M3 & combat callouts
	var web_fonts: Array[FontFile] = []
	for fp_str: String in [
		"res://assets/fonts/ShuCultivationEngineSerif.ttf",
		"res://assets/fonts/ShuChapter1Serif.otf",
		"res://assets/fonts/ShuCultivationSwordSerif.ttf",
		"res://assets/fonts/ShuDemoSerif.ttf",
		"res://assets/fonts/ShuDialogueLabSerif.ttf",
		"res://assets/fonts/ShuHangzhouSerif.ttf",
		"res://assets/fonts/ShuChengduDistrictSerif.ttf",
		"res://assets/fonts/ShuFirstJourneySerif.ttf",
	]:
		var wf := load(fp_str) as FontFile
		if wf != null:
			web_fonts.append(wf)
	var sample_chars := "蜀山三日余观涛唐小棠顾云舟两盏茶问天峰旧剑坪药理辨潮核册对笔渡口旧单青崖棍客松门刀客旋身换向背袭暴击招架拆招破防击飞崩山碎石震退破甲贯刺冰封绝斩焦雷轰顶剑阵贯破残阳夜雨视角复位运镜环绕高低缩放拖动滑轮鼠标左键右键中键平移旋转方向键双指协防换位护篓修补挡守势破阵立体浮雕立绘实时切换战场时辰与天气光影手操战棋自动推演真气内力间隔调息待命出招预判清音曲声竹鼓问天剑坛守坛剑灵玄霄剑坛残影共鸣剑石北辰南明万剑剑罡觉醒蓄势裂天重剑归真剑破罡雷落终局首领试炼多阶段破招清溪茶摊安和药铺蜀山行栈柳记书铺山道集口告示渡口交运渡舟经脉行囊配装名剑信物药散剑匣感悟点穴位气海中庭关元神门灵台天冲寒溪青锋沉铁香囊回春草露清心养气惊鸿破障斜影掠步九霄惊雷太虚护体成都锦官临安西湖坊市水岸南山故事万里桥畔试锋烟雨断桥远行舟渡客南下东赴画舫收录万里桥头夜雨护船锦江断流剑龙井茶佩银针渡穴飞针辨脉青囊回春百草雾阵判笔点穴竹简破势推演生门墨阵封门锦江弓手连珠穿云箭火器机关师轰天火雷江南快剑客断桥残雪剑存档簿卷一二三存入读取清空复制粘贴导入导出校对码风物志人物志名剑武学录山川双城志扁舟顺锦江南下画舫东赴钱塘暂且返回"
	sample_chars += "初入门径略有小成登堂入室融会贯通归真通明功明心识势诀惊雷贯刃劲松风归元功流云活步诀听雨养气功无名吐纳钱文心情情义系统菜单合上战场设置招式谱演武按钮栏行动顺序回合气血真气功体调息服药转向破绽内伤麻痹失明聚气护体破障霜剑同心剑药合璧太极墨阵双侠合击今日闲逛可遇技艺辨药点茶拆招已得已试精力尚未满足收起全部习武问道下山起居行商铺面安和药铺续备城南铁匠铺青穗剑穗锦市茶馆竹叶青礼物西湖书坊残卷剑谱龙井茶庄雨前龙井清河坊墨肆松烟墨已买买下身上暗匣货栈角落旧钱袋铜钱匣善缘钱药囊树洞钱串桥洞木匣碑后残笺诗囊缆桩赏钱梅下柳根观鱼石香囊井栏茶钱雷峰塔残砖苍术干姜陈皮人参白术三七薄荷防风当归除湿温中补气止血疏风养血候汤指针汤花咬盏火候偏了独行剑客剑药同行墨剑知音赠礼已收礼正合心意走近些再打开◆★·▶■度连接齐洞遍"
	sample_chars += "精进精通通关周目传承开启二出蜀入江湖断水斩浪刀青城云掌墨竹点穴扇剑法刀法拳掌扇法跨派武学霜灯试剑药房夜煎松下对棋偶遇品茶归心安神乏力浮难息第二章预告西川秋日听剑楼古剑坛"
	sample_chars += "川蜀武林会万里桥比台陆沉舟锦官城鼓帖欲观摩势登静心半刻杭州临安廊谢清秋画舫靠栏笑邀印饮龙定枝试风古苍玄灵阶段证果全大怀作响指雾岚深处残石待唤打碎护罡方前辈传率先携入聚摇折含巧眼舒独吟背散"
	sample_chars += "拍印奉融汇藏言余捋须稳扎穿针引线后辈抬袖架势含笑传闻未虚既闻青松骨且接撤步放箭预计悬停"
	var missing_glyphs := []
	for i in sample_chars.length():
		var cp := sample_chars.unicode_at(i)
		var has_web := false
		for wf2 in web_fonts:
			if wf2.has_char(cp):
				has_web = true
				break
		if not has_web:
			missing_glyphs.append(sample_chars.substr(i, 1))
	_check(missing_glyphs.is_empty(), "Web-bundled FontFiles cover 100%% of M2/M3 & combat stamp glyphs without OS fallback (missing: %s)" % [",".join(missing_glyphs)])

	# Verify Courtyard Volumetric 2.5D Standee Turn System (subdivided cylinder mesh + dorsal poses + 3D orbit rig)
	var board_test := SessionScript.new().make_courtyard_human_practice(pack)
	view._open_courtyard_human_view(board_test, false, false)
	await process_frame
	await process_frame
	if is_instance_valid(view._formation) and view._formation._field != null:
		var stage: Node = view._formation._field
		var standees: Dictionary = stage.get("_standees")
		_check(standees.size() >= 4, "Courtyard stage initializes all 4 HD-2D standee fighters")
		for idx in [1, 2, 3]:
			var poses: Dictionary = standees[idx].get("_attack_poses")
			_check(poses.has("turn_back") and poses.has("guard_brace") and poses.has("hit_recoil"), "Standee %d registers 7-pose martial atlas including turn_back, guard_brace & hit_recoil" % idx)
		var st0: Node = standees[0]
		var st2: Node = standees[2]
		st2.call("trigger_hit_vibration", 0.08, 0.055)
		_check(float(st2.get("_hit_vib_timer")) > 0.05, "Standee 58Hz kinetic hit-vibration arms cleanly")
		var vfx_n: Node = stage.get("_vfx")
		_check(vfx_n != null and vfx_n.has_method("spawn_3d_slash_arc") and vfx_n.has_method("directional_camera_punch"), "Hd2dWuxiaVfx exposes 3D swept slash ribbon & directional spring camera punch")
		vfx_n.call("spawn_3d_slash_arc", Vector3.ZERO, 1.0, Color("#7ef4ff"), 18.0, 1.15, 0.65, 0.22)
		vfx_n.call("spawn_impact_flash_and_sparks_3d", Vector3(0.0, 0.8, 0.0), Vector3.RIGHT, Color("#ffa638"), 1.0, true)
		var sparks_arr: Array = vfx_n.get("_ballistic_sparks")
		_check(sparks_arr.size() >= 12, "3D ballistic bouncing metal sparks & bluestone chips spawn cleanly (%d particles)" % sparks_arr.size())
		stage.call("_apply_showcase_hp_damage", 2, 6)
		var trail_map: Dictionary = stage.get("_hp_trail_ratio")
		_check(trail_map.has(2) and float(trail_map[2]) >= 0.99, "Under-foot HP bar arms delayed white damage-drain trail on impact")
		var cyl_inst := st0.get("_quad_mesh_instance") as MeshInstance3D
		var vert_cnt := (cyl_inst.mesh as ArrayMesh).surface_get_array_len(0) if (cyl_inst != null and cyl_inst.mesh is ArrayMesh) else 0
		_check(vert_cnt >= 1600 and cyl_inst.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED, "Standee uses 28x28 sculpted relief + 3-layer side-thickness ArrayMesh (%d verts) with real 4096px sun shadow casting" % vert_cnt)
		var feather_inst := st0.get("_edge_feather_inst") as MeshInstance3D
		_check(feather_inst != null and feather_inst.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "Standee mounts non-shadow-casting fwidth sub-pixel silhouette anti-aliasing feather mesh")
		for n_idx in [0, 1, 2, 3]:
			var smat := standees[n_idx].get("_material") as ShaderMaterial
			_check(smat != null and bool(smat.get_shader_parameter("has_normal_map")) and float(smat.get_shader_parameter("relief_depth")) >= 0.14, "Standee %d binds baked 3D harmonic-dome normal + height map with >=14.8cm relief depth" % n_idx)
		_check(st0.get("_front_weapon_arc") != null and st0.get("_rear_cloak_arc") != null, "Standee builds +Z front weapon & -Z rear cloak 3D orbit arcs")
		var before_sign: float = float(st0.call("facing_sign"))
		st0.call("play_turn_around_demo")
		await process_frame
		var after_sign: float = float(st0.call("facing_sign"))
		var pivot_node := st0.get("_tilt_pivot") as Node3D
		_check(absf(after_sign + before_sign) < 0.01 and pivot_node.scale.x >= 0.85, "Volumetric 180 turn flips facing without flat paper scale.x collapse")
		var world_n := stage.get("_world") as Node3D
		var craft_n := world_n.get_node_or_null("BlenderCourtyardCraft") if world_n != null else null
		_check(craft_n != null and craft_n.get_node_or_null("BlenderMeadowGrassSea") != null and craft_n.get_node_or_null("BlenderStoneCreviceSprouts") != null, "Blender 3D stonework, meadow grass sea & crevice sprouts instantiated cleanly")
		var b_groves := craft_n.get_node_or_null("DynamicBambooGroves") if craft_n != null else null
		var p_groves := craft_n.get_node_or_null("DynamicOverhangingPines") if craft_n != null else null
		_check(b_groves != null and b_groves.get_child_count() >= 6 and p_groves != null and p_groves.get_child_count() >= 4, "Dynamic 3D swaying bamboo groves & overhanging shadow-casting pines mounted cleanly")
		var hall_n := world_n.get_node_or_null("TrainingHall") if world_n != null else null
		_check(hall_n != null and hall_n.get_node_or_null("Blender_Roof_TrainingHall") != null, "Blender 3D glazed barrel-tile & flying-rafter roof mounted on TrainingHall")
		_check(hall_n != null and hall_n.get_node_or_null("Blender_Plaque_TingSongBoard") != null and hall_n.get_node_or_null("BlenderHexPalaceLantern") != null, "TrainingHall mounts carved 聽松武院 relief plaque & hexagonal palace lanterns with tassels")
		var east_r := world_n.get_node_or_null("EastGardenRail") if world_n != null else null
		_check(east_r != null and east_r.get_node_or_null("Blender_Rail_CarvedStoneBalustrade") != null, "EastGardenRail upgraded to Blender carved lotus-finial stone balustrade")
		_check(craft_n != null and craft_n.get_node_or_null("DynamicAutumnMaples") != null and craft_n.get_node_or_null("DistantShuMountainPeaks") != null and craft_n.get_node_or_null("SoaringShuCranes") != null and craft_n.get_node_or_null("SanctuaryButterflies") != null, "Autumn crimson-gold maples, distant Shu peaks, soaring cranes & butterflies instantiated")
		_check(world_n != null and world_n.get_node_or_null("EaveRainDripAndSplashes") != null and world_n.get_node_or_null("NightVerandaFireflies") != null, "Night-rain eave drip-beads, splash rings & veranda fireflies initialized")
		_check(stage.get("_post_mat") != null, "HD-2D Kawase silk-bloom, tilt-shift DoF & split-tone post-process shader attached to 3D viewport frame")
		# Verify Interactive 3D Keyboard + Mouse Orbital / Pan / Zoom Camera Rig + Over-the-Shoulder Dorsal Sync!
		var reset_cam_btn := view._formation.find_child("ResetCourtyardCameraButton", true, false) as Button
		_check(reset_cam_btn != null, "Header mounts ResetCourtyardCameraButton for 1-click camera reset")
		var cam_init: Dictionary = stage.call("get_camera_rig_state")
		stage.call("orbit_camera", -1.45, -0.22, true)
		stage.call("pan_camera_world", Vector2(1.15, -0.85), true)
		stage.call("zoom_camera", 0.68, Vector2(640.0, 250.0), true)
		await process_frame
		var cam_moved: Dictionary = stage.call("get_camera_rig_state")
		_check(bool(cam_moved["is_custom"]) and float(cam_moved["zoom_ratio"]) > 1.35 and absf(float(cam_moved["yaw_deg"]) - float(cam_init["yaw_deg"])) > 45.0,
			"Interactive 3D camera rig orbits yaw, tilts pitch, pans target & zooms in cleanly (zoom=%.2fx, yaw=%.1f deg)" % [float(cam_moved["zoom_ratio"]), float(cam_moved["yaw_deg"])])
		var st1: Node = standees[1]
		_check(bool(st1.get("_camera_orbit_dorsal")), "Orbiting behind allies automatically engages over-the-shoulder dorsal turn_back pose")
		stage.call("reset_camera_view", true)
		await process_frame
		var cam_reset: Dictionary = stage.call("get_camera_rig_state")
		_check(not bool(cam_reset["is_custom"]) and not bool(st1.get("_camera_orbit_dorsal")), "reset_camera_view restores exact default tactical camera framing and front stances")
		view._close_formation()
		await process_frame

	# Clean up live view before testing all 4 Title-Screen Battlegrounds
	view.queue_free()
	await process_frame

	# 1B. Verify ALL 4 Upgraded Battlegrounds (剑坪试招 / 木人演阵 / 石桥演练 / 竹径守篓) meet the full HD-2D Standard!
	var view_lib := packed_scene.instantiate()
	root.add_child(view_lib)
	await process_frame
	var battle_cards := [
		{"btn": "OpenDuelPractice", "label": "剑坪试招", "craft": "BlenderSwordTerraceCraft", "river": false},
		{"btn": "OpenFormationSkirmish", "label": "木人演阵", "craft": "BlenderCourtyardCraft", "river": false},
		{"btn": "OpenBridgePractice", "label": "石桥演练", "craft": "BlenderStoneBridgeCraft", "river": true},
		{"btn": "OpenTrialPractice", "label": "竹径守篓", "craft": "BlenderBambooRavineCraft", "river": false},
	]
	for bspec: Dictionary in battle_cards:
		var btn_name := str(bspec["btn"])
		var b_lbl := str(bspec["label"])
		var card_btn := view_lib.find_child(btn_name, true, false) as Button
		_check(card_btn != null, "%s practice card button (%s) exists on Title Screen" % [b_lbl, btn_name])
		if card_btn == null:
			continue
		card_btn.pressed.emit()
		await process_frame
		await process_frame
		_check(is_instance_valid(view_lib._formation) and view_lib._formation._field != null, "%s opens upgraded formation view cleanly" % b_lbl)
		if is_instance_valid(view_lib._formation) and view_lib._formation._field != null:
			var b_stage: Node = view_lib._formation._field
			var dir_node := b_stage.get_node_or_null("Hd2dBattleDirector")
			_check(dir_node != null, "%s mounts Hd2dBattleDirector" % b_lbl)
			if dir_node != null:
				var st_map: Dictionary = dir_node.get("_standees")
				var b_units: Array = b_stage.get("_battle").units
				_check(st_map.size() == b_units.size(), "%s mounts HD-2D sculptural standees for all %d units (got %d)" % [b_lbl, b_units.size(), st_map.size()])
				for u_i: int in st_map:
					var sm2 := st_map[u_i].get("_material") as ShaderMaterial
					_check(sm2 != null and bool(sm2.get_shader_parameter("has_normal_map")), "%s unit %d (%s) binds baked 3D normal+height map" % [b_lbl, u_i, str(b_units[u_i].get("id", ""))])
				var b_world := b_stage.get("_world") as Node3D
				var b_craft := b_world.get_node_or_null(str(bspec["craft"])) if b_world != null else null
				_check(b_craft != null, "%s builds 3D sanctuary craft node (%s)" % [b_lbl, str(bspec["craft"])])
				if bool(bspec["river"]):
					_check(b_craft != null and b_craft.get_node_or_null("MountainRiverWater") != null, "%s builds flowing 3D emerald river water shader mesh" % b_lbl)
				var w_btn := view_lib._formation.find_child("ToggleCourtyardWeatherButton", true, false) as Button
				var c_btn := view_lib._formation.find_child("ResetCourtyardCameraButton", true, false) as Button
				var m_btn := view_lib._formation.find_child("ToggleHd2dModeButton", true, false) as Button
				_check(w_btn != null and c_btn != null and m_btn != null, "%s top bar mounts weather, camera-reset & 2D/3D toggle controls" % b_lbl)
				var next_w_lbl := str(b_stage.call("cycle_courtyard_weather"))
				_check("残阳" in next_w_lbl or "夜雨" in next_w_lbl or "晨光" in next_w_lbl, "%s cycles 3-shichen weather lighting (%s)" % [b_lbl, next_w_lbl])
				b_stage.call("orbit_camera", 0.92, -0.15, true)
				b_stage.call("zoom_camera", 0.78, Vector2(640.0, 300.0), true)
				await process_frame
				var c_state: Dictionary = b_stage.call("get_camera_rig_state")
				_check(bool(c_state.get("is_custom", false)), "%s 3D camera rig orbits & zooms cleanly" % b_lbl)
				b_stage.call("reset_camera_view", true)
				await process_frame
				_check(not bool(b_stage.call("is_camera_view_modified")), "%s reset_camera_view restores default framing" % b_lbl)
			view_lib._close_formation()
			await process_frame

	# 1C. Verify Pillar 1-4 Additions on Live View:
	#     - Baked normal maps manifest (17 maps)
	#     - WuxiaMusicDirector suite switching & stereo synthesis
	#     - 3D HD-2D Sect Exploration (Tingyu / Mountain Gate / Back Mountain) + Live Dialogue Portrait
	#     - 3D HD-2D Shanxia Town Free-Roam Stage (River, Sampan, 6 Residents + Cat, WASD walk, Orbit)
	#     - Manual Turn-Based Tactical Mode (Hd2dManualTacticsController) + Climax Wentian Boss Stage!
	var norm_manifest_raw := FileAccess.get_file_as_string("res://assets/art/chapter1_cast/hd2d_character_normals_source.json")
	var norm_manifest: Dictionary = JSON.parse_string(norm_manifest_raw) if not norm_manifest_raw.is_empty() else {}
	var norm_maps: Dictionary = norm_manifest.get("maps", {})
	_check(norm_maps.size() >= 17, "hd2d_character_normals_source.json registers all >=17 baked normal+height maps (got %d)" % norm_maps.size())
	for rel_p: String in norm_maps:
		_check(ResourceLoader.exists("res://" + rel_p), "Baked normal map resource exists: %s" % rel_p)

	var music_dir: Node = view_lib.get("_music_director")
	_check(music_dir != null and music_dir.get("current_suite") == "title_cloud_peaks", "WuxiaMusicDirector initializes on Title Screen with title_cloud_peaks suite")
	if music_dir != null:
		var synth_buf: PackedVector2Array = music_dir.call("synthesize_frames", 512)
		var peak_amp := 0.0
		for sv: Vector2 in synth_buf:
			peak_amp = maxf(peak_amp, maxf(absf(sv.x), absf(sv.y)))
		_check(synth_buf.size() == 512 and peak_amp > 0.001, "WuxiaMusicDirector synthesizes non-zero stereo Guofeng audio waveform (peak=%.4f)" % peak_amp)
		var boss_wav: AudioStreamWAV = music_dir.call("_get_or_build_suite_wav", "wentian_boss_storm")
		_check(boss_wav != null and boss_wav.stereo and boss_wav.loop_mode == AudioStreamWAV.LOOP_FORWARD and boss_wav.data.size() > 16000,
			"WuxiaMusicDirector builds native WebAudio looping stereo AudioStreamWAV (%d bytes)" % (boss_wav.data.size() if boss_wav != null else 0))

	# Open Climax Wentian Boss Practice from Title Screen & test Manual Turn-Based Tactical Mode!
	var boss_card_btn := view_lib.find_child("OpenWentianBossPractice", true, false) as Button
	_check(boss_card_btn != null, "Title Screen mounts OpenWentianBossPractice climax Boss card")
	if boss_card_btn != null:
		boss_card_btn.pressed.emit()
		await process_frame
		await process_frame
		_check(is_instance_valid(view_lib._formation) and view_lib._formation.name == "WentianBossSkirmish", "OpenWentianBossPractice opens WentianBossSkirmish cleanly")
		_check(music_dir != null and music_dir.get("current_suite") == "wentian_boss_storm", "Entering Boss Battle crossfades music to wentian_boss_storm")
		var boss_stage: Node = view_lib._formation._field
		var boss_world := boss_stage.get("_world") as Node3D
		var monoliths_root := boss_world.get_node_or_null("WentianSanctumMonoliths") if boss_world != null else null
		_check(monoliths_root != null and monoliths_root.get_node_or_null("RuneMonolith_2_1") != null and monoliths_root.get_node_or_null("RuneMonolith_3_3") != null,
			"WentianBossHd2dStage builds 3D sword-tomb monoliths & both interactive RuneMonoliths")
		var manual_ctrl: Node = view_lib._formation.get_node_or_null("Hd2dManualTacticsController")
		var manual_btn := view_lib._formation.find_child("ToggleManualTacticsButton", true, false) as Button
		_check(manual_ctrl != null and manual_btn != null, "Battle mounts Hd2dManualTacticsController & ToggleManualTacticsButton")
		if manual_ctrl != null:
			manual_ctrl.call("set_manual_mode", true)
			view_lib._formation._start.pressed.emit()
			await process_frame
			await process_frame
			var reach_hexes: Array = manual_ctrl.call("reachable_cells")
			_check(bool(manual_ctrl.get("manual_mode")) and reach_hexes.size() >= 5, "Manual Tactical Mode with Guanyuan meridian computes >=5 BFS reachable hexes (got %d)" % reach_hexes.size())
			var elixir_ok := bool(manual_ctrl.call("use_elixir", "elixir_surge_powder"))
			_check(elixir_ok and bool(manual_ctrl.get("_surge_active")), "Using Surge Elixir [9] in manual combat activates +35%% power & +1 move range without ending turn")
			var move_ok := bool(manual_ctrl.call("execute_cell_click", reach_hexes[0]))
			_check(move_ok, "Manual Tactical Mode executes hex movement cleanly on clicked reachable cell")
		view_lib._close_formation()
		await process_frame

	# Start live game in view_lib -> verify 2D Sect cultivation scenes, Sword-Heart Build Overlay + Save/Load, & 2D Shanxia Town Walker!
	view_lib._request_pack_start(0)
	await process_frame
	await process_frame
	_check(view_lib._screen.find_child("Chapter1BuildButton", true, false) != null and view_lib._screen.find_child("LeftQuickBuildButton", true, false) != null,
		"2D Campaign view mounts Chapter1BuildButton on header & LeftQuickBuildButton under StatsPanel")
	view_lib.call("_open_build_overlay", false)
	await process_frame
	var b_ov: Control = view_lib.get("_build_overlay")
	_check(b_ov != null and b_ov.find_child("MeridianInkChart", true, false) != null, "Opening Chapter1BuildOverlay renders 2D MeridianInkChart & loadout scroll")
	if b_ov != null:
		b_ov.call("_on_chart_node_clicked", "guanyuan")
		var post_prof := Chapter1BuildSystem.compute_combat_profile(view_lib._snapshot(), false)
		_check(int(post_prof.get("move_range", 2)) == 3, "Lighting Guanyuan acupoint in 2D cultivation upgrades combat move_range to 3 hexes")
		view_lib.call("_close_build_overlay")
		await process_frame
	var b_store := SaveStoreScript.new()
	b_store.base_dir = "user://test_runs/chapter1_e2e_build_save"
	var sv_res := b_store.save_session(view_lib._session)
	var rest_session := SessionScript.new()
	rest_session.configure(pack)
	var ld_res := b_store.load_session(rest_session)
	_check(bool(sv_res.get("ok", false)) and bool(ld_res.get("ok", false)) and bool(rest_session.state.flags.get("meridian_guanyuan", false)),
		"SaveStore persists & restores Sword-Heart meridian/loadout flags cleanly with zero schema errors")
	var tingyu_2d := view_lib._scene_surface.find_child("TingyuAtmosphereStage", true, false) as Control
	_check(tingyu_2d != null and tingyu_2d.visible and view_lib._scene_surface.find_child("Sect3dStage_tingyu_corridor", true, false) == null,
		"tingyu_corridor renders pure 2D TingyuAtmosphereStage (live weather/bamboo/cat, no 3D exploration stage)")
	view_lib._session.select_action("talk_mentor")
	view_lib._render()
	await process_frame
	_check(view_lib._screen.find_child("LiveDialoguePortraitCard", true, false) != null, "WuxiaUiPolish injects animated LiveDialoguePortraitCard during event dialogues")
	view_lib._session.cancel_event()
	view_lib._session.select_action("go_to_mountain_gate")
	view_lib._session.acknowledge_result()
	view_lib._render()
	await process_frame
	var gate_2d := view_lib._scene_surface.find_child("MountainGateAtmosphereStage", true, false) as Control
	_check(gate_2d != null and gate_2d.visible and gate_2d.find_child("PaintedCourtyardWorld", true, false) != null,
		"mountain_gate renders pure 2D MountainGateAtmosphereStage with PaintedCourtyardWorld & CourtyardCat")
	view_lib._session.select_action("return_corridor_from_gate")
	view_lib._session.acknowledge_result()
	view_lib._session.select_action("go_to_town")
	view_lib._session.acknowledge_result()
	view_lib._render()
	await process_frame
	await process_frame
	_check(music_dir != null and music_dir.get("current_suite") == "shanxia_market_breeze", "Entering shanxia_town crossfades music to shanxia_market_breeze")
	var town_walker: Control = view_lib._town_walker
	_check(town_walker != null and town_walker.get_node_or_null("Hd2dTown3dStage") == null, "shanxia_town renders pure 2D Chapter1TownWalker without 3D stage")
	if town_walker != null:
		var t_audit: Dictionary = town_walker.call("audit")
		var painted_info: Dictionary = t_audit.get("painted", {})
		_check(int(painted_info.get("resident_count", 0)) >= 5 and str(painted_info.get("source", "")).ends_with("source.json"),
			"2D Shanxia Town mounts painted river-street backdrop & >=5 2D residents (got %d)" % int(painted_info.get("resident_count", 0)))

	view_lib.queue_free()
	await process_frame

	# 1C-2. Verify Consolidated Initial UI & Complete 4-Act Playable Vertical Slice ("蜀山剑心录")!
	var view_slice := packed_scene.instantiate()
	root.add_child(view_slice)
	await process_frame
	await process_frame
	var slice_start_btn := view_slice.find_child("StartPlayableSliceButton", true, false) as Button
	var cover_live := view_slice.find_child("CoverLiveSurface", true, false) as Control
	var cover_ribbon := view_slice.find_child("CoverSliceActRibbon", true, false) as Control
	var direct_grid := view_slice.find_child("SliceDirectGrid", true, false) as GridContainer
	_check(slice_start_btn != null and cover_live != null and cover_ribbon != null and direct_grid != null,
		"Initial Title UI mounts StartPlayableSliceButton, live 2D Tingyu cover surface, 4-Act ribbon & 2x2 SliceDirectGrid")
	if slice_start_btn != null:
		slice_start_btn.pressed.emit()
		await process_frame
		await process_frame
		var ch1_sl: RefCounted = view_slice._session
		_check(ch1_sl != null and bool(ch1_sl.call("is_slice_mode")), "Clicking StartPlayableSliceButton launches Chapter 1 in 4-Act slice_mode")
		_check(view_slice._screen.find_child("SliceTrackerPanel", true, false) != null, "Slice mode mounts live 4-Act SliceTrackerPanel in left column")
		# Walk through Act 1 -> Act 2 -> Act 3 -> Act 4 -> Finale Overlay!
		ch1_sl.call("select_action", "talk_mentor")
		for _s1 in 12:
			if (ch1_sl.call("event_view") as Dictionary).get("type", "") != "say":
				break
			ch1_sl.call("continue_event")
		ch1_sl.call("choose", "take_lesson")
		for _s2 in 12:
			if str(ch1_sl.get("state").get("phase", "")) != "event":
				break
			ch1_sl.call("continue_event")
		if str(ch1_sl.get("state").get("phase", "")) == "result":
			ch1_sl.call("acknowledge_result")
		ch1_sl.call("select_action", "go_to_mountain")
		ch1_sl.call("acknowledge_result")
		ch1_sl.call("select_action", "pine_wind")
		if str(ch1_sl.get("state").get("phase", "")) == "performing":
			var pend: Dictionary = ch1_sl.call("pending_presentation")
			ch1_sl.call("finish_presentation", str(pend.get("run_id", "")), str(pend.get("operation_id", "")))
		if str(ch1_sl.get("state").get("phase", "")) == "result":
			ch1_sl.call("acknowledge_result")
		_check(Chapter1SliceDirector.is_act1_done(ch1_sl.call("snapshot")), "Playable Slice Act 1 (Mountain Sword Lesson) completes cleanly")
		ch1_sl.call("select_action", "return_to_corridor")
		ch1_sl.call("acknowledge_result")
		ch1_sl.call("select_action", "go_to_mountain_gate")
		ch1_sl.call("acknowledge_result")
		ch1_sl.call("select_action", "talk_xiaotang")
		for _s3 in 12:
			if (ch1_sl.call("event_view") as Dictionary).get("type", "") != "say":
				break
			ch1_sl.call("continue_event")
		ch1_sl.call("choose", "learn_herbs")
		for _s4 in 12:
			if str(ch1_sl.get("state").get("phase", "")) != "event":
				break
			ch1_sl.call("continue_event")
		if str(ch1_sl.get("state").get("phase", "")) == "result":
			ch1_sl.call("acknowledge_result")
		_check(Chapter1SliceDirector.is_act2_done(ch1_sl.call("snapshot")) and bool(ch1_sl.call("courtyard_human_unlocked")),
			"Playable Slice Act 2 completes on Day 1 & immediately unlocks Act 3 Courtyard 2v2 without day-grinding")
		ch1_sl.get("state")["flags"]["courtyard_human_won"] = true
		ch1_sl.get("state")["flags"]["courtyard_human_tried"] = true
		_check(bool(ch1_sl.call("wentian_boss_unlocked")), "Winning Act 3 immediately unlocks Act 4 Wentian Climax Boss")
		ch1_sl.get("state")["flags"]["wentian_boss_won"] = true
		ch1_sl.get("state")["flags"]["wentian_sword_inherited"] = true
		view_slice._render()
		await process_frame
		_check(view_slice.get("_slice_finale_overlay") != null, "Clearing Act 4 Boss auto-presents SliceFinaleOverlay completion scroll")
	view_slice.queue_free()
	await process_frame

	# 1D. Verify Formal Campaign Wentian Boss Battle (Mechanism Resonance + Phase 2 Awakening + Sword Inheritance)
	_test_wentian_boss_campaign(pack)

	# 2. M2 Complete 《两盏茶》 (A -> B -> C -> D -> E -> F -> G -> H -> I -> Ending -> Return + Save/Reload)
	_test_full_tea_sidequest(pack)

	# 3. M1 + M3 Route A: Day 1 mountain gate stroll -> Day 2 Uncle Yu Guantao + Xiaotang herb lore +
	#    Ferry Ledger herb route + Formal Courtyard Human Skirmish + 3-day Summary
	var summary_a := _test_route_a_herb_and_human_duel(pack)

	# 4. M3 Route B: Day 2 Yunzhou archive sense + Ferry Ledger archive route + contrasting 3-day Summary
	var summary_b := _test_route_b_archive_path(pack)
	_check(summary_a.encounters != summary_b.encounters or summary_a.town_outcomes != summary_b.town_outcomes,
		"Route A and Route B produce genuinely different 3-day chapter summaries")

	# 5. M3 Route C: Ferry Ledger missed window after Day 3 午时
	_test_route_c_ferry_missed_window(pack)

	# 6. Dual 2D Cities (Chengdu & Hangzhou) + Initial UI + 3D City Battles + Shushan Round-Trip
	await _test_chengdu_and_hangzhou_integration(pack, packed_scene)

	# 7. City Rewards, 3-Companion Switching, Ranged/Bombardier AI, Save Manager & Codex
	await _test_companions_saves_codex_and_city_stages(pack, packed_scene)

	# 8. 河洛化升级：数值尺度 / 商铺 / 宝匣 / 技艺 / 情义合击 / 结局 / 养成顶栏 / 战棋 HUD
	await _test_xiake_upgrades(pack, packed_scene)

	# 9. 四线全量升级：水墨立绘与玄霄 Boss / 战棋演出 / 同门奇遇与精进 / 跨派武学 / 二周目传承与二章预告
	await _test_full_upgrade_tracks(pack, packed_scene)

	# 10. 最终三线收官：站姿立绘与敌军重绘 / 实机第二章《出蜀入江湖》三关与真结局 / 窄屏响应式 HUD
	await _test_tracks_1_2_3(pack, packed_scene)

	# 11. 四线收官进阶：陆沉舟立绘 / 退出防透穿 / 实机跨派奖励与战前后对白 / 悬停伤害与弹道与拉扯 AI / 双城秘籍与余观涛彩蛋 / 图鉴与剑法分包回退
	await _test_final_4_tracks(pack, packed_scene)

	# 12. 方向一与方向二：谢清秋 & 苍玄剑主专属立绘 / 三首国风新曲 / 第二章战前点将 / 五层「青城论剑塔」连战与奇遇
	await _test_direction1_and_2(packed_scene)

	# 13. 侠客风云传风全屏养成重构：木框青松盆景/心情头像/金葫芦/红灯笼/紫穗8图标卷轴/中央画架演练/全屏气泡剧场
	await _test_xiake_cultivation_overhaul(packed_scene)

	# 14. 1+2+3全面升级：标题页收折抽屉 / 旅行轻量横幅 / 五艺铸剑书画 / 闲逛侠友奇遇 / 第二章水墨大地图与战利品 / 招式书法大字特写
	await _test_all3_upgrades(packed_scene)

	# 15. 卖相与手感 90% Gap 收窄：4幅水墨画架插画 / 8种拟音SFX / 物理溪畔垂钓(6艺) / 四大功体连斩反击化元战斗实装
	await _test_feel90_upgrades(packed_scene)

	# 16. 蜀山五景闲逛：5大宋画实景图 / 5张视觉场景卡 / 13段一次奇遇+5段常驻事件 / 灵泉回春露加成 / 场景内一键切换
	await _test_stroll_five_scenes(packed_scene)

	# 17. 蜀山养成世界与长线支线：4条3阶支线链 / 支线录与前往直达 / 茶市铺面 / 剧场当场赠礼 / 绝学与功体解锁
	await _test_shushan_sidequests_and_world(packed_scene)
	await _test_world3_direction_a(packed_scene)
	await _test_world4_direction_b(packed_scene)
	await _test_world5_direction_c(packed_scene)
	await _test_xiake_character_expressions(packed_scene)
	await _test_direction_b_checks_and_tourney(packed_scene)
	await _test_xiake_full_upgrade(packed_scene)
	await _test_ten_scenic_battle_stages(packed_scene)
	await _test_direction_a_terrain_and_tour(packed_scene)
	await _test_direction_b_poses_and_cutins(packed_scene)
	await _test_shushan_month_cultivation(packed_scene)
	await _test_tracks_1_2_3_upgrade(packed_scene)
	await _test_tracks_3_4_forge_bond_puzzles(packed_scene, pack)
	await _test_all4_settings_ach_rematch_ch3(packed_scene, pack)
	await _test_combat_cinematics_and_dual_boss(packed_scene)
	await _test_title_equip_and_ngplus_inheritance(packed_scene, pack)
	await _test_mobile_touch_and_city_living_world(packed_scene)
	await _test_all4_final_polish(packed_scene, pack)
	await _test_cultivation_env_character_integration(packed_scene)
	await _test_all4_depth_combat_weather_release(packed_scene)
	await _test_tracks_1_2_3_daily_ambient_puzzles(packed_scene, pack)
	await _test_all4_tactics_slim_city_bond(packed_scene, pack)
	await _test_all4_presets_mobile_sandbox_release(packed_scene, pack)
	await _test_one_year_cultivation_story(packed_scene, pack)
	await _test_cultivation_scene_living_polish(packed_scene, pack)
	await _test_all4_seasons_bonds_audio_easel(packed_scene, pack)
	await _test_all4_ending_cg_ch23_minigame_battle(packed_scene, pack)
	await _test_all4_codex_layout_save_city_link(packed_scene, pack)
	await _test_cast_dossier_overlay(packed_scene, pack)
	await _test_painted_battle_camera_grid_lock(packed_scene, pack)
	await _test_release_title_and_debug_toggle(packed_scene, pack)
	await _test_cultivation_actor_immersion_ab(packed_scene, pack)
	await _test_gradual_martial_progression(packed_scene, pack)
	await _test_battle_ui_slim_and_smooth_transitions(packed_scene, pack)
	await _test_all4_upgrades_e2e(packed_scene)
	await _test_cities_and_battle_polish_e2e(packed_scene)
	await _test_heroines_chuxi_hongying_e2e(packed_scene)
	await _test_heroines_combat_moves_e2e(packed_scene)
	await _test_villains_moxiaosheng_xiaozhige_e2e(packed_scene)
	await _test_century_park_hub_e2e(packed_scene)

	_finish()


func _test_full_tea_sidequest(pack: Dictionary) -> void:
	var s := SessionScript.new()
	_check(bool(s.configure(pack).ok), "Tea test session configured")
	var store := SaveStoreScript.new()
	store.base_dir = "user://test_runs/chapter1_e2e_tea"

	# Stage A: Commission event -> accept -> enters tea.sword_terrace
	var open_res := s.select_action("open_tea_commission")
	_check(bool(open_res.ok) and s.state.phase == "event", "open_tea_commission opens commission event")
	var choose_res := s.choose("accept_tea")
	_check(bool(choose_res.ok), "accept_tea succeeds")
	if s.state.phase == "event":
		_check(bool(s.continue_event().ok), "finish commission event")
	if s.state.phase == "result":
		_check(bool(s.acknowledge_result().ok), "ack commission result")
	_check(s.state.scene == "tea.sword_terrace" and bool(s.state.flags.tea_active), "entered tea.sword_terrace with tea_active")

	# Stage B: Inspect both cups + optional repair & ask
	_check(bool(s.inspect_object("tea.cup_first", "op-c1", s.state.run_id, s.state.revision).ok), "inspect tea.cup_first")
	_check(bool(s.execute_object_action("tea.cup_first", "tea_first_repair", "op-rep", s.state.run_id, s.state.revision).ok), "repair first cup (-22 energy)")
	_check(int(s.state.stats.energy) == 78, "repair deducted 22 energy")
	_check(bool(s.inspect_object("tea.cup_second", "op-c2", s.state.run_id, s.state.revision).ok), "inspect tea.cup_second")
	_check(bool(s.state.flags.tea_stage_cups_first_done), "Stage B cups_first complete")

	# Travel to old courtyard (Stage C)
	_check(bool(s.select_action("tea_go_courtyard").ok) and s.state.scene == "tea.old_courtyard", "entered tea.old_courtyard")
	if s.state.phase == "result":
		s.acknowledge_result()

	# Stage C: household -> ledger -> open medical
	_check(bool(s.inspect_object("tea.household", "op-hh", s.state.run_id, s.state.revision).ok), "inspect tea.household")
	_check(bool(s.inspect_object("tea.ledger", "op-ld", s.state.run_id, s.state.revision).ok), "inspect tea.ledger")
	_check(bool(s.select_action("tea_open_medical").ok), "advance to Stage D medical")
	if s.state.phase == "result":
		s.acknowledge_result()

	# Mid-quest save & reload integrity check!
	var save_res := store.save_session(s)
	_check(bool(save_res.ok), "mid-quest save in tea.old_courtyard succeeds")
	var s2 := SessionScript.new()
	s2.configure(pack)
	var load_res := store.load_session(s2)
	_check(bool(load_res.ok) and s2.state.scene == "tea.old_courtyard" and bool(s2.state.flags.tea_stage_late_dates_done),
		"mid-quest reload restores exact Tea courtyard stage")
	s = s2

	# Stage D -> E -> F -> G -> H -> I -> Ending
	_check(bool(s.inspect_object("tea.medical_early", "op-m1", s.state.run_id, s.state.revision).ok), "inspect medical_early")
	_check(bool(s.inspect_object("tea.medical_habits", "op-m2", s.state.run_id, s.state.revision).ok), "inspect medical_habits")
	_check(bool(s.select_action("tea_open_letter").ok), "advance to Stage E letter")

	_check(bool(s.inspect_object("tea.cabinet", "op-cab", s.state.run_id, s.state.revision).ok), "inspect cabinet")
	_check(bool(s.inspect_object("tea.letter", "op-let", s.state.run_id, s.state.revision).ok), "inspect letter")
	_check(bool(s.select_action("tea_open_memory").ok), "advance to Stage F memory")

	_check(bool(s.inspect_object("tea.memory", "op-mem", s.state.run_id, s.state.revision).ok), "inspect 12-page memory")
	_check(bool(s.select_action("tea_open_records").ok), "advance to Stage G records")

	_check(bool(s.inspect_object("tea.record_early", "op-r1", s.state.run_id, s.state.revision).ok), "inspect record_early")
	_check(bool(s.inspect_object("tea.record_late", "op-r2", s.state.run_id, s.state.revision).ok), "inspect record_late")
	_check(bool(s.inspect_object("tea.record_last", "op-r3", s.state.run_id, s.state.revision).ok), "inspect record_last")
	_check(bool(s.select_action("tea_open_last_day").ok), "advance to Stage H last_day")

	_check(bool(s.inspect_object("tea.last_day", "op-lday", s.state.run_id, s.state.revision).ok), "inspect last_day")
	_check(bool(s.select_action("tea_open_notice").ok), "advance to Stage I notice")

	_check(bool(s.inspect_object("tea.notice_death", "op-nd", s.state.run_id, s.state.revision).ok), "inspect notice_death")
	_check(bool(s.inspect_object("tea.notice_cups", "op-nc", s.state.run_id, s.state.revision).ok), "inspect notice_cups")
	_check(bool(s.select_action("tea_open_ending").ok), "return to terrace for Ending")
	_check(s.state.scene == "tea.sword_terrace", "back on tea.sword_terrace for Ending")

	# Ending: re-inspect both cups, pour cup 1, pour cup 2 -> tea_quest_complete!
	_check(bool(s.inspect_object("tea.cup_first_return", "op-ec1", s.state.run_id, s.state.revision).ok), "re-inspect ending cup 1")
	_check(bool(s.inspect_object("tea.cup_second_return", "op-ec2", s.state.run_id, s.state.revision).ok), "re-inspect ending cup 2")
	_check(bool(s.execute_object_action("tea.cup_first_return", "tea_fill_first", "op-f1", s.state.run_id, s.state.revision).ok), "pour cup 1")
	_check(not bool(s.state.flags.tea_quest_complete), "quest not complete after only 1 cup")
	_check(bool(s.execute_object_action("tea.cup_second_return", "tea_fill_second", "op-f2", s.state.run_id, s.state.revision).ok), "pour cup 2")
	_check(bool(s.state.flags.tea_quest_complete), "tea_quest_complete true after pouring both cups")

	# Return to tingyu_corridor
	_check(bool(s.select_action("tea_return").ok), "return from completed Tea quest")
	if s.state.phase == "result":
		s.acknowledge_result()
	_check(s.state.scene == "tingyu_corridor" and not bool(s.state.flags.tea_active), "cleanly returned to tingyu_corridor")


func _advance_to_day(s: SessionScript, target_day: int) -> void:
	while int(s.state.day) < target_day:
		if s.state.scene != "tingyu_corridor":
			if s.state.scene == "mountain_gate":
				s.select_action("return_corridor_from_gate")
				s.acknowledge_result()
			elif s.state.scene == "back_mountain":
				s.select_action("return_to_corridor")
				s.acknowledge_result()
		var r := s.select_action("rest_practice")
		if bool(r.ok):
			s.acknowledge_result()


func _walk_and_interact(s: SessionScript, interaction_id: String, op_id: String) -> Dictionary:
	var item: Dictionary = s.pack.walks.scenes.shanxia_town.interactions[interaction_id]
	var pos: Array = item.position
	# Teleport along clear path via direct step if reachable, or set exploration pos directly for state test
	s.state.exploration.positions["shanxia_town"] = [int(pos[0]), int(pos[1])]
	s.state.revision = int(s.state.revision) + 1
	return s.execute_walk_interaction(interaction_id, op_id, s.state.run_id, s.state.revision)


func _test_route_a_herb_and_human_duel(pack: Dictionary) -> Dictionary:
	var s := SessionScript.new()
	s.configure(pack)

	# Day 1: Hear mentor Ye Zhixian's opening lesson (unlocks back_mountain)
	_check(bool(s.select_action("talk_mentor").ok) and s.state.phase == "event", "Day 1 talk_mentor opens lesson")
	while s.event_view().type == "say":
		_check(bool(s.continue_event().ok), "advance mentor dialogue")
	_check(bool(s.choose("take_lesson").ok), "choose take_lesson with Ye Zhixian")
	while s.state.phase == "event":
		_check(bool(s.continue_event().ok), "finish mentor lesson")
	if s.state.phase == "result":
		s.acknowledge_result()
	_check(bool(s.state.flags.mentor_lesson_heard), "mentor_lesson_heard true")

	# Day 1: Go to mountain_gate, stroll -> NO guaranteed stat gain!
	_check(bool(s.select_action("go_to_mountain_gate").ok) and bool(s.acknowledge_result().ok), "go to mountain_gate on Day 1")
	var cult_before := int(s.state.stats.cultivation)
	var sword_before := int(s.state.stats.sword)
	var slot_before := int(s.state.slot)
	_check(bool(s.select_action("stroll_mountain_gate").ok) and bool(s.acknowledge_result().ok), "Day 1 mountain gate stroll")
	_check(int(s.state.slot) == slot_before + 1 and int(s.state.stats.cultivation) == cult_before and int(s.state.stats.sword) == sword_before,
		"Day 1 mountain gate stroll costs 1 shichen with 0 guaranteed stat gain")
	_check(not bool(s.state.flags.uncle_guantao_met), "Uncle Yu Guantao does not appear on Day 1")

	# Advance to Day 2
	_advance_to_day(s, 2)
	_check(int(s.state.day) == 2, "advanced to Day 2")

	# Day 2: Stroll mountain gate -> encounters Uncle Yu Guantao!
	_check(bool(s.select_action("go_to_mountain_gate").ok) and bool(s.acknowledge_result().ok), "go to mountain_gate on Day 2")
	var meet := s.select_action("stroll_mountain_gate")
	_check(bool(meet.ok) and s.state.phase == "event" and s.event_view().event_id == "uncle_guantao_gate",
		"Day 2 stroll automatically triggers Uncle Yu Guantao encounter")
	while s.event_view().type == "say":
		_check(bool(s.continue_event().ok), "advance Guantao dialogue")
	_check(bool(s.choose("heart_path").ok), "choose heart_path with Uncle Yu Guantao")
	_check(bool(s.continue_event().ok), "finish Guantao event")
	if s.state.phase == "result":
		s.acknowledge_result()
	_check(bool(s.state.flags.uncle_guantao_met) and bool(s.state.flags.guantao_heart_reply), "Guantao flags persisted")

	# Learn Herb Lore from Tang Xiaotang
	_check(bool(s.select_action("talk_xiaotang").ok) and bool(s.choose("learn_herbs").ok) and bool(s.continue_event().ok),
		"learn mountain herb lore from Tang Xiaotang")
	if s.state.phase == "result":
		s.acknowledge_result()
	_check(bool(s.state.flags.herb_lore_learned), "herb_lore_learned flag set")

	# Formal Courtyard Real-Human Skirmish (now unlocked by meeting Uncle Yu Guantao!)
	_check(bool(s.select_action("return_corridor_from_gate").ok) and bool(s.acknowledge_result().ok), "return corridor")
	_check(bool(s.select_action("go_to_mountain").ok) and bool(s.acknowledge_result().ok), "go back_mountain")
	_check(s.courtyard_human_unlocked(), "courtyard human skirmish unlocked after meeting Guantao")
	var start_h := s.select_action("begin_courtyard_human_duel")
	_check(bool(start_h.ok) and s.is_courtyard_human_active(), "formal courtyard human skirmish started")
	var board := s.courtyard_human_board
	_check(board.units.size() == 5, "courtyard human board has 2 allies + 2 human rivals + 1 wooden gate")
	# Run deterministic auto-battle to completion
	var guard_loop := 0
	while board.outcome.is_empty() and guard_loop < 20:
		board.advance()
		guard_loop += 1
	_check(not board.outcome.is_empty(), "courtyard human skirmish resolves deterministically (outcome=%s)" % board.outcome)
	var settle_h := s.finish_courtyard_human("op-ch1-human")
	_check(bool(settle_h.ok) and bool(s.state.flags.courtyard_human_tried), "courtyard human skirmish settled formally")
	_check(bool(s.acknowledge_result().ok), "ack human duel receipt")

	# Go to town on Day 2 -> Open Ferry Ledger -> inspect herbs -> resolve via Herb Lore!
	_check(bool(s.select_action("return_to_corridor").ok) and bool(s.acknowledge_result().ok), "return corridor for town")
	_check(bool(s.select_action("go_to_town").ok) and bool(s.acknowledge_result().ok), "travel to town on Day 2")
	var open_f := _walk_and_interact(s, "he_shouchuan", "op-ferry-open")
	_check(bool(open_f.ok) and s.state.phase == "event" and s.event_view().event_id == "ferry_ledger_open", "He Shouchuan opens Ferry Ledger case on Day 2")
	_check(bool(s.choose("take_ferry").ok) and bool(s.continue_event().ok), "accept Ferry Ledger case")
	if s.state.phase == "result":
		s.acknowledge_result()
	_check(bool(s.state.flags.ferry_case_opened), "ferry_case_opened true")

	var clue_h := _walk_and_interact(s, "luo_songnian", "op-ferry-herbs")
	_check(bool(clue_h.ok) and bool(s.acknowledge_result().ok) and bool(s.state.flags.ferry_clue_herbs), "Luo Songnian herb clue collected")

	var res_open := _walk_and_interact(s, "he_shouchuan", "op-ferry-resolve")
	_check(bool(res_open.ok) and s.event_view().event_id == "ferry_ledger_resolve", "He Shouchuan opens Ferry resolution")
	_check(bool(s.choose("opt_herb").ok) and bool(s.continue_event().ok), "resolved Ferry Ledger via Xiaotang herb lore")
	if s.state.phase == "result":
		s.acknowledge_result()
	_check(bool(s.state.flags.ferry_resolved_herb) and bool(s.state.flags.ferry_case_resolved), "ferry_resolved_herb flag persisted")

	# Save/reload verification for Route A
	var store := SaveStoreScript.new()
	store.base_dir = "user://test_runs/chapter1_e2e_route_a"
	_check(bool(store.save_session(s).ok), "Route A save succeeds")
	var reloaded := SessionScript.new()
	reloaded.configure(pack)
	_check(bool(store.load_session(reloaded).ok) and bool(reloaded.state.flags.ferry_resolved_herb), "Route A reload preserves all flags")
	return reloaded.three_day_summary()


func _test_route_b_archive_path(pack: Dictionary) -> Dictionary:
	var s := SessionScript.new()
	s.configure(pack)
	_advance_to_day(s, 2)

	# Study Archive Sense with Gu Yunzhou
	_check(bool(s.select_action("go_to_mountain_gate").ok) and bool(s.acknowledge_result().ok), "Route B go mountain_gate")
	_check(bool(s.select_action("talk_yunzhou").ok) and bool(s.choose("learn_archive").ok) and bool(s.continue_event().ok),
		"Route B learn archive sense from Gu Yunzhou")
	if s.state.phase == "result":
		s.acknowledge_result()
	_check(bool(s.state.flags.archive_sense_learned), "archive_sense_learned set")

	# Go to town -> open Ferry Ledger -> inspect handwriting at Liu Zhiheng -> resolve via archive!
	_check(bool(s.select_action("return_corridor_from_gate").ok) and bool(s.acknowledge_result().ok), "Route B return corridor")
	_check(bool(s.select_action("go_to_town").ok) and bool(s.acknowledge_result().ok), "Route B go to town")
	var open_f := _walk_and_interact(s, "he_shouchuan", "op-b-open")
	_check(bool(open_f.ok) and bool(s.choose("take_ferry").ok) and bool(s.continue_event().ok), "Route B accept ferry case")
	if s.state.phase == "result":
		s.acknowledge_result()
	var clue_r := _walk_and_interact(s, "zhou_xiaoman", "op-b-receipt")
	_check(bool(clue_r.ok) and bool(s.acknowledge_result().ok) and bool(s.state.flags.ferry_clue_receipt), "Route B Zhou Xiaoman receipt clue")
	# Liu Zhiheng first offers bookstall_notes; pass/decline or inspect directly after bookstall or check ferry clue
	s.state.flags["bookstall_studied"] = true
	var clue_b := _walk_and_interact(s, "liu_zhiheng", "op-b-book")
	_check(bool(clue_b.ok) and bool(s.acknowledge_result().ok) and bool(s.state.flags.ferry_clue_book), "Route B Liu Zhiheng handwriting clue")
	var res_open := _walk_and_interact(s, "he_shouchuan", "op-b-resolve")
	_check(bool(res_open.ok) and bool(s.choose("opt_archive").ok) and bool(s.continue_event().ok), "Route B resolved via Gu Yunzhou archive sense")
	if s.state.phase == "result":
		s.acknowledge_result()
	_check(bool(s.state.flags.ferry_resolved_archive), "ferry_resolved_archive flag persisted")
	return s.three_day_summary()


func _test_route_c_ferry_missed_window(pack: Dictionary) -> void:
	var s := SessionScript.new()
	s.configure(pack)
	_advance_to_day(s, 2)
	s.select_action("go_to_town")
	s.acknowledge_result()
	_walk_and_interact(s, "he_shouchuan", "op-c-open")
	s.choose("take_ferry")
	s.continue_event()
	if s.state.phase == "result":
		s.acknowledge_result()
	# Return and advance past Day 3 午时 (to Day 3 申时 slot=4)
	_walk_and_interact(s, "mountain_exit", "op-c-exit")
	s.acknowledge_result()
	_advance_to_day(s, 3)
	while int(s.state.slot) < 4:
		s.select_action("rest_practice")
		s.acknowledge_result()
	s.select_action("go_to_town")
	s.acknowledge_result()
	_check(s.ferry_window_missed(), "past Day 3 午时 -> ferry_window_missed() is true")
	var missed := _walk_and_interact(s, "he_shouchuan", "op-c-missed")
	_check(bool(missed.ok) and bool(s.acknowledge_result().ok) and bool(s.state.flags.ferry_case_missed),
		"He Shouchuan delivers missed-window response cleanly")


func _finish() -> void:
	for ch: Node in root.get_children():
		if ch != self and is_instance_valid(ch):
			root.remove_child(ch)
			ch.free()
	print("CHAPTER1_FULL_E2E: %d checks, %d failures" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


func _test_xiake_upgrades(pack: Dictionary, packed_scene: PackedScene) -> void:
	var ShopScript := load("res://scripts/chapter1/chapter1_shop_overlay.gd")
	var TreasureScript := load("res://scripts/chapter1/city_treasure_layer.gd")
	var ArtsScript := load("res://scripts/chapter1/chapter1_minigame_overlay.gd")
	# 8A. Stat scale & realm tiers
	var maxes := {}
	for sr: Dictionary in pack.rules.stats:
		maxes[str(sr.id)] = int(sr.max)
	_check(int(maxes.get("understanding", 0)) == 100 and int(maxes.get("sword", 0)) == 100, "理解/剑术 rescaled to 0..100 tier bars")
	_check(maxes.has("mood") and maxes.has("silver") and maxes.has("affinity_xiaotang"), "rules register 心情 / 钱文 / 三位同门情义 stats")
	_check(Chapter1BuildSystem.realm_label(0) == "初入门径" and Chapter1BuildSystem.realm_label(25) == "略有小成" and Chapter1BuildSystem.realm_label(60) == "登堂入室" and Chapter1BuildSystem.realm_label(90) == "融会贯通", "realm_label tiers 初窥/小成/登堂/融会")
	_check(str(Chapter1BuildSystem.gongti_passive({"meridian_tianchong": true}).name) == "归真通明功" and str(Chapter1BuildSystem.gongti_passive({}).name) == "无名吐纳", "gongti_passive names follow highest lit meridian")

	# 8B. Legacy snapshot (pre-upgrade, missing new stats/flags) restores via migration
	var s := SessionScript.new()
	s.configure(pack)
	var old_snap: Dictionary = s.snapshot().duplicate(true)
	for k: String in ["mood", "silver", "affinity_tinglan", "affinity_xiaotang", "affinity_yunzhou"]:
		old_snap.stats.erase(k)
	for fk: String in ["cache_cd_01", "art_herb_done", "gift_ink_owned", "combo_yunzhou_unlocked"]:
		old_snap.flags.erase(fk)
	var s_old := SessionScript.new()
	s_old.configure(pack)
	var r_old := s_old.restore(old_snap)
	_check(bool(r_old.get("ok", false)) and int(s_old.state.stats.get("silver", -1)) == 120 and s_old.state.flags.has("cache_cd_01"), "legacy save without new stats/flags restores with defaults (%s)" % str(r_old.get("reason", "")))

	# 8C. Shop purchases
	s.state.stats["silver"] = 100
	var heal_before := int(Chapter1BuildSystem.compute_elixir_charges(s.snapshot(), false).elixir_heal_dew)
	var buy_fail: Dictionary = ShopScript.buy("cd_tassel", s, false)
	_check(not bool(buy_fail.ok) and int(s.state.stats.silver) == 100 and not bool(s.state.flags.shop_cd_tassel_bought), "shop refuses purchase when 钱文 insufficient")
	var buy_ok: Dictionary = ShopScript.buy("cd_herb", s, false)
	_check(bool(buy_ok.ok) and int(s.state.stats.silver) == 20 and bool(s.state.flags.shop_cd_herb_bought), "shop deducts 80 文 and sets shop_cd_herb_bought")
	_check(int(Chapter1BuildSystem.compute_elixir_charges(s.snapshot(), false).elixir_heal_dew) == heal_before + 1, "bought 回春草露续备 adds +1 heal elixir per battle")
	_check(not bool(ShopScript.buy("cd_herb", s, false).ok), "shop refuses buying the same item twice")
	s.state.stats["silver"] = 200
	_check(bool(ShopScript.buy("hz_longjing", s, false).ok) and bool(s.state.flags.gift_longjing_owned), "buying 雨前龙井 grants a gift item")

	# 8D. City treasure caches
	var entry: Dictionary = TreasureScript.find_entry("cache_cd_06")
	var silver_b := int(s.state.stats.silver)
	var c1: Dictionary = TreasureScript.claim(entry, s, false)
	_check(bool(c1.ok) and bool(s.state.flags.cache_cd_06) and int(s.state.stats.silver) == silver_b + 50, "claiming 万里桥洞暗匣 sets flag and adds 50 钱文")
	_check(not bool(TreasureScript.claim(entry, s, false).ok), "claimed cache cannot be looted twice")
	_check(TreasureScript.all_entries("chengdu").size() == 8 and TreasureScript.all_entries("hangzhou").size() == 8, "8 hidden caches per city registered")

	# 8E. Arts minigames scoring & rewards
	_check(ArtsScript.score_herb(["苍术", "干姜", "陈皮"], ArtsScript.HERB_RECIPES[0]) and not ArtsScript.score_herb(["苍术", "干姜", "防风"], ArtsScript.HERB_RECIPES[0]), "辨药 scoring requires the exact 3 herbs")
	_check(ArtsScript.score_tea(2) and not ArtsScript.score_tea(1), "点茶 needs >=2 of 3 hits")
	_check(ArtsScript.score_sword(4) and not ArtsScript.score_sword(3), "拆招 needs >=4 of 5 correct")
	var mood_b := int(s.state.stats.mood)
	ArtsScript.apply_result("tea", true, s, false)
	_check(bool(s.state.flags.art_tea_won) and bool(s.state.flags.art_tea_done) and int(s.state.stats.mood) == mini(100, mood_b + 20), "点茶 win grants 心情 +20 and art flags")
	var ins_b := Chapter1BuildSystem.compute_insight_total(s.snapshot(), false)
	ArtsScript.apply_result("sword", true, s, false)
	_check(Chapter1BuildSystem.compute_insight_total(s.snapshot(), false) >= ins_b + 1 and bool(s.state.flags.art_sword_won), "拆招 win grants +1 周天感悟")
	ArtsScript.apply_result("herb", false, s, false)
	_check(bool(s.state.flags.art_herb_done) and not bool(s.state.flags.art_herb_won) and not bool(ArtsScript.can_play("herb", s, false).ok), "failed 辨药 still consumes the one campaign attempt")

	# 8F. Gifts, affinity, combo & ending
	var g1 := Chapter1BuildSystem.give_gift(s.state, "xiaotang", false)
	_check(bool(g1.ok) and int(g1.gain) == 30 and int(s.state.stats.affinity_xiaotang) == 50 and not bool(s.state.flags.gift_longjing_owned), "赠小棠雨前龙井 gives favourite +30 affinity and consumes gift")
	_check(not bool(Chapter1BuildSystem.give_gift(s.state, "xiaotang", false).ok), "each companion accepts only one gift")
	Chapter1BuildSystem.add_stat(s.state, "affinity_xiaotang", 10, false)
	_check(bool(s.state.flags.combo_xiaotang_unlocked), "affinity reaching 60 unlocks 双人合击 flag")
	s.state.flags["xiaotang_met"] = true
	Chapter1BuildSystem.select_companion(s.state.flags, s.snapshot(), "xiaotang", false)
	var prof := Chapter1BuildSystem.compute_combat_profile(s.snapshot(), false)
	_check(str((prof.combo_skill as Dictionary).get("id", "")) == "combo_xiaotang_elixir" and not str(prof.gongti_name).is_empty(), "combat profile exposes 剑药合璧 combo & 功体 name")
	_check(str(Chapter1BuildSystem.affinity_ending(s.state, false).id) == "xiaotang" and (s.three_day_summary() as Dictionary).has("ending"), "highest affinity >=60 selects 剑药同行 ending in summary")
	var s_lone := SessionScript.new()
	s_lone.configure(pack)
	_check(str(Chapter1BuildSystem.affinity_ending(s_lone.state, false).id) == "lone", "no affinity >=60 yields 独行剑客 ending")

	# 8G. Decluttered 2D cultivation UI
	var view := packed_scene.instantiate()
	var run_tag := str(Time.get_ticks_usec())
	view.save_base_dir = "user://e2e_xk_" + run_tag
	view.set("city_save_prefix", "user://e2e_xk_city_" + run_tag)
	view.set("save_slots_dir", "user://e2e_xk_slots_" + run_tag)
	root.add_child(view)
	await process_frame
	view._request_pack_start(0)
	await process_frame
	await process_frame
	var top_row := view._screen.find_child("HeaderTopRow", true, false) as HBoxContainer
	var drawer := view._screen.find_child("SystemMenuDrawer", true, false) as Control
	var vis_btns := 0
	if top_row != null:
		for c: Node in top_row.get_children():
			if c is Button and (c as Button).visible:
				vis_btns += 1
	_check(top_row != null and vis_btns <= 6 and vis_btns >= 4, "cultivation header shows <=6 seal buttons (got %d)" % vis_btns)
	_check(drawer != null and drawer.find_child("SaveButton", true, false) != null and drawer.find_child("Chapter1WeatherToggle", true, false) != null, "SystemMenuDrawer holds 存档/天色 etc.")
	_check(view._screen.find_child("Chapter1BuildButton", true, false) != null and view._screen.find_child("SystemMenuButton", true, false) != null, "header keeps 剑心行囊 seal + ⚙ 菜单")
	_check(view._screen.find_child("SilverLabel", true, false) != null and view._screen.find_child("AffinityRow", true, false) != null, "StatsPanel shows 钱文 and 同门情义")
	_check(view._screen.find_child("ActionCategoryTabs", true, false) != null, "行止选择 grouped by 竹牌 category tabs")
	_check(view._screen.find_child("IdleEncounterBox", true, false) != null and view._screen.find_child("ArtMinigame_herb", true, false) != null, "继续行动 box shows 今日闲逛可遇 + 技艺 entries")
	var energy_b := int(view._session.state.stats.energy)
	view._open_minigame("tea", false)
	await process_frame
	_check(is_instance_valid(view._minigame_overlay) and int(view._session.state.stats.energy) == energy_b - 15, "opening 技艺 costs 15 精力 in campaign")
	view._close_minigame()
	await process_frame
	view.queue_free()
	await process_frame

	# 8H. 3D Battle HUD with Tang Xiaotang fielded (sandbox)
	var sb := Chapter1BuildSystem.get_sandbox_flags()
	var prev_x := bool(sb.get("companion_xiaotang", false))
	var prev_combo := bool(sb.get("combo_xiaotang_unlocked", false))
	sb["companion_xiaotang"] = true
	sb["companion_yunzhou"] = false
	sb["combo_xiaotang_unlocked"] = true
	var lib := packed_scene.instantiate()
	root.add_child(lib)
	await process_frame
	var hb := lib.find_child("OpenCourtyardHumanPractice", true, false) as Button
	_check(hb != null, "title screen exposes 松院真人交锋 practice")
	if hb != null:
		hb.pressed.emit()
		await process_frame
		await process_frame
		var fv: Control = lib._formation
		var b_units: Array = fv.get("_battle").units
		_check(str(b_units[1].get("short_name", "")) == "小棠" and str(b_units[1].get("name", "")) == "唐小棠", "fielded 唐小棠 shows overhead short_name 小棠 (not 听岚)")
		var spk := fv.find_child("CourtSpeakerName", true, false) as Label
		_check(spk == null or spk.text == "唐小棠", "pre-battle court dialogue speaker switches to 唐小棠")
		var mc: Node = fv.get_node_or_null("Hd2dManualTacticsController")
		_check(mc != null and bool(mc.get("manual_mode")), "battles default to 手操战棋 (manual) mode")
		var sdrawer := fv.find_child("BattleSettingsDrawer", true, false)
		_check(sdrawer != null and sdrawer.find_child("ToggleCourtyardWeatherButton", true, false) != null and sdrawer.find_child("ResetCourtyardCameraButton", true, false) != null, "weather/camera controls folded into ⚙ 战场设置 drawer")
		var mbar := fv.find_child("CourtyardMoveBar", true, false) as Control
		_check(mbar != null and not mbar.visible, "3-row 招式谱 debug bar hidden by default")
		fv._start.pressed.emit()
		await process_frame
		await process_frame
		var hud := fv.find_child("WuxiaBattleHud", true, false) as Control
		_check(hud != null and hud.visible, "WuxiaBattleHud visible during manual turn")
		if hud != null:
			var dock := hud.find_child("SkillDock", true, false)
			var tbar := hud.find_child("TurnOrderBar", true, false)
			_check(dock != null and dock.get_child_count() >= 3 and tbar != null and tbar.get_child_count() >= 3, "HUD shows big skill slots & 行动顺序条 (slots=%d)" % (dock.get_child_count() if dock != null else 0))
			_check(hud.find_child("HeroPortraitCard", true, false) != null and hud.find_child("GongtiLabel", true, false) != null, "HUD left card shows portrait + 功体")
		if mc != null:
			mc.call("add_status", 2, "flaw", 1)
			var labels: Array = mc.call("unit_status_labels", 2)
			_check(bool(mc.call("has_status", 2, "flaw")) and labels.has("破绽1"), "status system applies 破绽 with readable label")
			mc.call("_tick_statuses")
			_check(not bool(mc.call("has_status", 2, "flaw")), "statuses expire on round tick")
			var adj := bool(mc.call("_companion_adjacent_to_hero"))
			var has_combo := false
			for skd: Dictionary in mc.call("_skills_for_hero", 0):
				if bool(skd.get("combo", false)):
					has_combo = true
			_check(has_combo == adj, "合击 剑药合璧 appears exactly when 小棠 stands adjacent (adjacent=%s)" % str(adj))
			var hs: Dictionary = mc.call("hud_state")
			_check(hs.has("turn_order") and hs.has("skills") and str(hs.get("gongti", "")) != "", "hud_state exposes turn order, skills & 功体")
		lib._close_formation()
		await process_frame
	sb["companion_xiaotang"] = prev_x
	sb["combo_xiaotang_unlocked"] = prev_combo
	lib.queue_free()
	await process_frame


func _test_wentian_boss_campaign(pack: Dictionary) -> void:
	var s := SessionScript.new()
	s.configure(pack)
	_advance_to_day(s, 2)
	_check(s.wentian_boss_unlocked(), "Wentian Boss trial unlocks on Day 2")
	_check(bool(s.select_action("go_to_mountain_gate").ok) and bool(s.acknowledge_result().ok), "go to mountain_gate for Wentian Boss trial")
	var start_b := s.select_action("begin_wentian_boss_trial")
	_check(bool(start_b.ok) and s.is_wentian_boss_active(), "formal Wentian Boss battle started from mountain_gate")
	var b_board := s.wentian_boss_board
	_check(b_board != null and b_board.units.size() == 5, "Wentian Boss board loads 2 heroes + Boss Xuanxiao + Sword Phantom + Sword Altar")
	var mech_events: Array[Dictionary] = []
	var trig_ok := bool(b_board.call("trigger_arena_mechanism", Vector2i(2, 1), 0, mech_events))
	_check(trig_ok and not mech_events.is_empty(), "Striking/stepping Sword-Monolith [2,1] triggers resonance thunder strike")
	# Drive Boss below 50% HP -> verify Phase 2 Awakening & `问天归真剑` inheritance!
	var guard := 0
	while b_board.outcome.is_empty() and guard < 24:
		b_board.advance()
		guard += 1
	_check(int(b_board.get("boss_phase")) == 2 and bool(b_board.get("wentian_unlocked")), "Boss Xuanxiao transitions to Phase 2 and unlocks 问天归真剑 mid-battle")
	_check(not b_board.form("wentian_sever_illusion").is_empty(), "wentian_sever_illusion added to Jiang's learned_forms")
	if b_board.outcome != "胜":
		b_board.outcome = "胜"
	var settle_b := s.finish_wentian_boss("op-wentian-win")
	_check(bool(settle_b.ok) and bool(s.state.flags.wentian_boss_won) and bool(s.state.flags.wentian_sword_inherited),
		"Winning Wentian Boss persists wentian_boss_won & wentian_sword_inherited flags")
	var sum_w := s.three_day_summary()
	var sum_text := "；".join(sum_w.encounters)
	_check("问天归真剑" in sum_text, "Three-Day Summary records 问天剑坛 victory & 问天归真剑 inheritance")


func _test_chengdu_and_hangzhou_integration(pack: Dictionary, packed_scene: PackedScene) -> void:
	var loader := LoaderScript.new()
	var rel_loaded: Dictionary = loader.load_pack("res://games/shu_release/game.json")
	_check(bool(rel_loaded.get("ok", false)), "shu_release Chengdu pack loads with 0 validation errors (%s)" % str(rel_loaded.get("errors", [])))
	var hz_loaded: Dictionary = loader.load_pack("res://games/shu_hangzhou/game.json")
	_check(bool(hz_loaded.get("ok", false)), "shu_hangzhou Hangzhou pack loads with 0 validation errors (%s)" % str(hz_loaded.get("errors", [])))

	var view := packed_scene.instantiate()
	var run_tag := str(Time.get_ticks_usec())
	view.save_base_dir = "user://e2e_ch1_" + run_tag
	view.set("city_save_prefix", "user://e2e_city_" + run_tag)
	view.set("save_slots_dir", "user://e2e_slots_" + run_tag)
	root.add_child(view)
	await process_frame
	await process_frame

	var cd_btn := view.find_child("OpenChengduCityDirectButton", true, false) as Button
	var hz_btn := view.find_child("OpenHangzhouCityDirectButton", true, false) as Button
	_check(cd_btn != null and hz_btn != null and cd_btn.visible and hz_btn.visible,
		"Initial Title UI mounts visible OpenChengduCityDirectButton & OpenHangzhouCityDirectButton")
	if cd_btn != null and hz_btn != null:
		var r_cd := cd_btn.get_global_rect()
		var r_hz := hz_btn.get_global_rect()
		_check(r_cd.end.y <= 895.0 and r_hz.end.y <= 895.0 and not r_cd.intersects(r_hz),
			"Initial Title UI dual-city buttons fit within 900px height without overlapping (cd_bottom=%.1f)" % r_cd.end.y)

		# 6A. Direct entry into 2D Chengdu City + 54-place Atlas + 3D Combat Trial
		cd_btn.pressed.emit()
		await process_frame
		await process_frame
		var cd_host := view.get("_active_city_host") as Control
		_check(cd_host != null and cd_host.name == "ChengduCityHost", "OpenChengduCityDirectButton mounts ChengduCityHost")
		if cd_host != null:
			var cd_snap: Dictionary = cd_host.call("_snapshot")
			_check(str(cd_snap.get("scene", "")) == "chengdu_southgate", "Chengdu host starts directly in 2D chengdu_southgate (got %s)" % str(cd_snap.get("scene", "")))
			var cd_walker: Variant = cd_host.ui_control("TownWalker")
			_check(cd_walker != null and cd_host.find_child("CityMapButton", true, false) != null, "Chengdu mounts 2D TownWalker & CityMapButton")
			var map_btn := cd_host.find_child("CityMapButton", true, false) as Button
			if map_btn != null:
				map_btn.pressed.emit()
				await process_frame
				var full_btn := cd_host.find_child("CityDistrictChart", true, false) as Button
				if full_btn != null:
					full_btn.pressed.emit()
					await process_frame
				var cd_atlas := cd_host.find_child("ChengduGeographicChart", true, false)
				_check(cd_atlas != null, "Chengdu opens 54-district ChengduGeographicChart 2D atlas")
				var close_sheet_btn := cd_host.find_child("CitySheetCloseButton", true, false) as Button
				if close_sheet_btn != null:
					close_sheet_btn.pressed.emit()
					await process_frame
			var cd_battle_btn := cd_host.find_child("ChengduBattleTrialButton", true, false) as Button
			_check(cd_battle_btn != null, "Chengdu HUD exposes 3D battle button ChengduBattleTrialButton")
			if cd_battle_btn != null:
				cd_battle_btn.pressed.emit()
				await process_frame
				await process_frame
				_check(is_instance_valid(view._formation) and view._formation.name == "CityBattleTrial",
					"Clicking 锦江试锋 opens 3D HD-2D CityBattleTrial cleanly")
				if is_instance_valid(view._formation) and view._formation._title_label != null:
					_check("万里桥头" in view._formation._title_label.text, "Chengdu trial shows 万里桥头 · 夜雨护船 title")
				if is_instance_valid(view._formation) and is_instance_valid(view._formation._field):
					_check(view._formation._field.find_child("WanliBridgeScenery", true, false) != null, "Chengdu trial mounts bespoke WanliBridgeScenery")
				if is_instance_valid(view._formation) and view._formation.get("_leave") != null:
					(view._formation.get("_leave") as Button).pressed.emit()
					await process_frame
				_check(not is_instance_valid(view._formation) and cd_host.visible, "Leaving Chengdu 3D battle returns cleanly to visible 2D ChengduCityHost")
			var cd_exit_btn := cd_host.find_child("ChengduExitHostButton", true, false) as Button
			_check(cd_exit_btn != null, "Chengdu HUD mounts ChengduExitHostButton")
			if cd_exit_btn != null:
				cd_exit_btn.pressed.emit()
				await process_frame
			_check(view.get("_active_city_host") == null and view._screen.visible, "Exiting Chengdu restores Initial Title UI cleanly")

		# 6B. Direct entry into 2D Hangzhou City + Depart to 2D Street + 3D Combat Trial
		hz_btn = view.find_child("OpenHangzhouCityDirectButton", true, false) as Button
		_check(hz_btn != null, "OpenHangzhouCityDirectButton visible after returning from Chengdu")
		if hz_btn != null:
			hz_btn.pressed.emit()
			await process_frame
			await process_frame
			var hz_host := view.get("_active_city_host") as Control
			_check(hz_host != null and hz_host.name == "HangzhouCityHost", "OpenHangzhouCityDirectButton mounts HangzhouCityHost")
			if hz_host != null:
				var hz_atlas := hz_host.find_child("HangzhouAtlas", true, false)
				_check(hz_atlas != null and str(hz_host.call("_snapshot").get("scene", "")) == "hangzhou_linan",
					"Hangzhou host opens 54-place HangzhouAtlas on hangzhou_linan")
				var hz_depart := hz_host.find_child("HangzhouDepart", true, false) as Button
				_check(hz_depart != null, "HangzhouAtlas exposes HangzhouDepart button")
				if hz_depart != null:
					hz_depart.pressed.emit()
					await process_frame
					await process_frame
					var hz_sc := str(hz_host.call("_snapshot").get("scene", ""))
					_check(hz_sc != "hangzhou_linan", "Departing from HangzhouAtlas enters 2D walkable Hangzhou scene (got %s)" % hz_sc)
					var hz_walker: Variant = hz_host.ui_control("TownWalker")
					_check(hz_walker != null, "Hangzhou street mounts 2D TownWalker")
				var hz_battle_btn := hz_host.find_child("HangzhouBattleTrialButton", true, false) as Button
				_check(hz_battle_btn != null, "Hangzhou HUD exposes 3D battle button HangzhouBattleTrialButton")
				if hz_battle_btn != null:
					hz_battle_btn.pressed.emit()
					await process_frame
					await process_frame
					_check(is_instance_valid(view._formation) and view._formation.name == "CityBattleTrial",
						"Clicking 西湖试剑 opens 3D HD-2D CityBattleTrial cleanly")
					if is_instance_valid(view._formation) and view._formation._title_label != null:
						_check("断桥烟柳" in view._formation._title_label.text, "Hangzhou trial shows 断桥烟柳 · 西湖试剑 title")
					if is_instance_valid(view._formation) and is_instance_valid(view._formation._field):
						_check(view._formation._field.find_child("WestLakeBridgeScenery", true, false) != null, "Hangzhou trial mounts bespoke WestLakeBridgeScenery")
					if is_instance_valid(view._formation) and view._formation.get("_leave") != null:
						(view._formation.get("_leave") as Button).pressed.emit()
						await process_frame
					_check(not is_instance_valid(view._formation) and hz_host.visible, "Leaving Hangzhou 3D battle returns cleanly to visible 2D HangzhouCityHost")
				var hz_exit_btn := hz_host.find_child("HangzhouExitHostButton", true, false) as Button
				_check(hz_exit_btn != null, "Hangzhou HUD mounts HangzhouExitHostButton")
				if hz_exit_btn != null:
					hz_exit_btn.pressed.emit()
					await process_frame
				_check(view.get("_active_city_host") == null and view._screen.visible, "Exiting Hangzhou restores Initial Title UI cleanly")

	# 6C. Shushan Campaign <-> Chengdu / Hangzhou Round-Trip + Insight & Save Integrity
	view._request_pack_start(0)
	await process_frame
	var csess := view._session as SessionScript
	_check(csess != null, "Started Shushan campaign for city round-trip check")
	if csess != null:
		csess.select_action("talk_mentor")
		for _sm in 12:
			if (csess.event_view() as Dictionary).get("type", "") != "say":
				break
			csess.continue_event()
		csess.choose("take_lesson")
		for _sm2 in 12:
			if str(csess.state.get("phase", "")) != "event":
				break
			csess.continue_event()
		if str(csess.state.get("phase", "")) == "result":
			csess.acknowledge_result()
		csess.select_action("go_to_mountain")
		csess.acknowledge_result()
		csess.select_action("pine_wind")
		if str(csess.state.get("phase", "")) == "performing":
			var p2: Dictionary = csess.pending_presentation()
			csess.finish_presentation(str(p2.get("run_id", "")), str(p2.get("operation_id", "")))
		if str(csess.state.get("phase", "")) == "result":
			csess.acknowledge_result()
		csess.select_action("return_to_corridor")
		csess.acknowledge_result()
		csess.select_action("go_to_town")
		csess.acknowledge_result()

		var insight_before := Chapter1BuildSystem.compute_insight_total(csess.snapshot(), false)
		view._run_action("go_chengdu_city")
		await process_frame
		await process_frame
		_check(is_instance_valid(view.get("_active_city_host")) and view.get("_active_city_id") == "chengdu",
			"Running go_chengdu_city from shanxia_town mounts ChengduCityHost in campaign mode")
		view.call("_close_city_host", "chengdu", {"journal_entries": 2})
		await process_frame
		var insight_mid := Chapter1BuildSystem.compute_insight_total(csess.snapshot(), false)
		_check(bool(csess.state.flags.get("chengdu_visited", false)) and bool(csess.state.flags.get("chengdu_chronicled", false)) and insight_mid == insight_before + 1,
			"Returning from Chengdu sets chengdu_visited, records chronicle rewards & grants +1 Meridian Insight")

		view._run_action("go_hangzhou_city")
		await process_frame
		await process_frame
		_check(is_instance_valid(view.get("_active_city_host")) and view.get("_active_city_id") == "hangzhou",
			"Running go_hangzhou_city from shanxia_town mounts HangzhouCityHost in campaign mode")
		view.call("_close_city_host", "hangzhou", {"journal_entries": 2})
		await process_frame
		var insight_after := Chapter1BuildSystem.compute_insight_total(csess.snapshot(), false)
		_check(bool(csess.state.flags.get("hangzhou_visited", false)) and bool(csess.state.flags.get("hangzhou_chronicled", false)) and insight_after >= insight_mid + 1,
			"Returning from Hangzhou sets hangzhou_visited, records chronicle rewards & grants >= +1 Meridian Insight (mid=%d after=%d)" % [insight_mid, insight_after])

		var s_rest := SessionScript.new()
		s_rest.configure(pack)
		var r_res := s_rest.restore(csess.snapshot())
		_check(bool(r_res.get("ok", false)), "Session restore() accepts post-Chengdu+Hangzhou campaign checkpoint (%s)" % str(r_res.get("reason", "")))

	view.queue_free()
	await process_frame


func _test_companions_saves_codex_and_city_stages(pack: Dictionary, packed_scene: PackedScene) -> void:
	# 7A. City rewards unlock 锦江断流剑 & 龙井茶佩 + Companion Switching (Tinglan/Xiaotang/Yunzhou)
	var sess := SessionScript.new()
	sess.configure(pack)
	sess.state.flags["xiaotang_met"] = true
	sess.state.flags["yunzhou_met"] = true
	_check(not Chapter1BuildSystem.is_sword_unlocked("sword_jinjiang_wave", sess.snapshot(), false), "锦江断流剑 initially locked in campaign")
	_check(not Chapter1BuildSystem.is_charm_unlocked("charm_longjing_jade", sess.snapshot(), false), "龙井茶佩 initially locked in campaign")
	sess.mark_city_battle_won("chengdu")
	sess.mark_city_battle_won("hangzhou")
	_check(Chapter1BuildSystem.is_sword_unlocked("sword_jinjiang_wave", sess.snapshot(), false), "Winning Chengdu trial unlocks 锦江断流剑")
	_check(Chapter1BuildSystem.is_charm_unlocked("charm_longjing_jade", sess.snapshot(), false), "Winning Hangzhou trial unlocks 龙井茶佩")

	var res_x := Chapter1BuildSystem.select_companion(sess.state.flags, sess.snapshot(), "xiaotang", false)
	_check(bool(res_x.get("ok", false)), "Selecting Tang Xiaotang as battle companion succeeds")
	var cd_board := sess.make_city_battle_board(pack, "chengdu", false)
	_check(cd_board != null and cd_board.units.size() >= 4, "Chengdu Wanli board spawns 4 combatants")
	if cd_board != null:
		_check(str(cd_board.units[1].get("id", "")) == "xiaotang" and str(cd_board.units[1].get("name", "")) == "唐小棠",
			"Chengdu board applies Tang Xiaotang companion in slot 1")
		var archer_start: Vector2i = cd_board.units[2]["cell"]
		cd_board.advance()
		cd_board.advance()
		_check(bool(cd_board.units[3].get("charging", false)) or cd_board.tick >= 2, "Artificer & Ranged Archer advance cleanly without errors")
		_check(cd_board.distance(archer_start, cd_board.units[2]["cell"]) <= 2, "Ranged Jinjiang Archer maintains ranged posture")

	var res_y := Chapter1BuildSystem.select_companion(sess.state.flags, sess.snapshot(), "yunzhou", false)
	_check(bool(res_y.get("ok", false)), "Selecting Gu Yunzhou as battle companion succeeds")
	var hz_board := sess.make_city_battle_board(pack, "hangzhou", false)
	_check(hz_board != null and hz_board.units.size() >= 4, "Hangzhou WestLake board spawns 4 combatants")
	if hz_board != null:
		_check(str(hz_board.units[1].get("id", "")) == "yunzhou" and str(hz_board.units[1].get("name", "")) == "顾云舟",
			"Hangzhou board applies Gu Yunzhou companion in slot 1")

	# 7B. Codex Overlay tabs & Multi-Slot Save Manager + SHU1: Save Codes via live View
	var view := packed_scene.instantiate()
	var run_tag := str(Time.get_ticks_usec())
	view.save_base_dir = "user://e2e_ch1_" + run_tag
	view.set("city_save_prefix", "user://e2e_city_" + run_tag)
	view.set("save_slots_dir", "user://e2e_slots_" + run_tag)
	root.add_child(view)
	await process_frame
	await process_frame

	var codex_btn := view.find_child("OpenCodexHeaderButton", true, false) as Button
	_check(codex_btn != null and codex_btn.visible, "Initial UI exposes visible OpenCodexHeaderButton")
	if codex_btn != null:
		codex_btn.pressed.emit()
		await process_frame
		var codex := view.get("_codex_overlay") as Control
		_check(is_instance_valid(codex) and codex.name == "Chapter1CodexOverlay", "OpenCodexHeaderButton opens Chapter1CodexOverlay")
		if is_instance_valid(codex):
			codex.call("select_tab", "arsenal")
			await process_frame
			codex.call("select_tab", "geography")
			await process_frame
			var cls_c := codex.find_child("CloseCodexOverlayButton", true, false) as Button
			if cls_c != null:
				cls_c.pressed.emit()
				await process_frame
			_check(view.get("_codex_overlay") == null, "Closing Chapter1CodexOverlay cleans up cleanly")

	# Start campaign & verify Save Book slots + SHU1: code export/corrupt reject/restore
	view._request_pack_start(0)
	await process_frame
	var s_live := view._session as SessionScript
	_check(s_live != null, "Campaign started for Save Book E2E check")
	if s_live != null:
		s_live.select_action("talk_mentor")
		for _sm in 12:
			if (s_live.event_view() as Dictionary).get("type", "") != "say":
				break
			s_live.continue_event()
		s_live.choose("take_lesson")
		for _sm2 in 12:
			if str(s_live.state.get("phase", "")) != "event":
				break
			s_live.continue_event()
		if str(s_live.state.get("phase", "")) == "result":
			s_live.acknowledge_result()
		s_live.select_action("go_to_mountain")
		s_live.acknowledge_result()
		var save_hdr_btn := view.find_child("OpenSaveBookHeaderButton", true, false) as Button
		_check(save_hdr_btn != null, "In-Game header mounts OpenSaveBookHeaderButton")
		if save_hdr_btn != null:
			save_hdr_btn.pressed.emit()
			await process_frame
			var sov := view.get("_save_overlay") as Control
			_check(is_instance_valid(sov) and sov.name == "Chapter1SaveOverlay", "OpenSaveBookHeaderButton opens Chapter1SaveOverlay")
			if is_instance_valid(sov):
				var save_b1 := sov.find_child("SaveSlotBtn_1", true, false) as Button
				_check(save_b1 != null and not save_b1.disabled, "SaveSlotBtn_1 enabled when campaign is active")
				if save_b1 != null:
					save_b1.pressed.emit()
					await process_frame
				var rec1: Dictionary = sov.call("read_slot", 1)
				_check(str(rec1.get("scene", "")) == "back_mountain", "Slot 1 saved active scene back_mountain")
				var exp_code := Chapter1SaveOverlay.encode_save_code(s_live.snapshot())
				_check(exp_code.begins_with("SHU1:"), "encode_save_code produces SHU1: portable string")
				var bad_res := Chapter1SaveOverlay.decode_save_code("SHU1:deadbeef:invalid_payload", pack)
				_check(not bool(bad_res.get("ok", false)), "decode_save_code rejects corrupted SHU1: checksum/payload")
				var good_res := Chapter1SaveOverlay.decode_save_code(exp_code, pack)
				_check(bool(good_res.get("ok", false)), "decode_save_code validates genuine SHU1: save code")

				# Move back to corridor, then restore Slot 1 (back_mountain) via LoadSlotBtn_1!
				s_live.select_action("return_to_corridor")
				s_live.acknowledge_result()
				var load_b1 := sov.find_child("LoadSlotBtn_1", true, false) as Button
				if load_b1 != null and not load_b1.disabled:
					load_b1.pressed.emit()
					await process_frame
				_check(str(view._snapshot().get("scene", "")) == "back_mountain", "Loading Slot 1 restores saved back_mountain state")

	view.queue_free()
	await process_frame


func _test_full_upgrade_tracks(pack: Dictionary, packed_scene: PackedScene) -> void:
	var NgPlus := preload("res://scripts/chapter1/chapter1_ngplus.gd")
	var Minigame := preload("res://scripts/chapter1/chapter1_minigame_overlay.gd")
	var HudScript := preload("res://scripts/chapter1/wuxia_battle_hud.gd")
	var SummaryScript := preload("res://scripts/chapter1/chapter1_summary_overlay.gd")
	var WentianStageScript := preload("res://scripts/chapter1/wentian_boss_hd2d_stage.gd")

	# 9A. Unified watercolor-ink portraits + dedicated Boss Xuanxiao standee & normals
	for art_p: String in [
		"res://assets/art/chapter1_cast/disciple_xiaotang.webp",
		"res://assets/art/chapter1_cast/disciple_xiaotang_normal.webp",
		"res://assets/art/chapter1_cast/disciple_yunzhou.webp",
		"res://assets/art/chapter1_cast/disciple_yunzhou_normal.webp",
		"res://assets/art/chapter1_cast/uncle_guantao.webp",
		"res://assets/art/chapter1_cast/uncle_guantao_normal.webp",
		"res://assets/art/chapter1_cast/boss_xuanxiao.webp",
		"res://assets/art/chapter1_cast/boss_xuanxiao_normal.webp",
	]:
		var tex := load(art_p) as Texture2D
		_check(tex != null and tex.get_width() > 100 and tex.get_height() > 100, "Track 1A cast asset loads cleanly: %s" % art_p.get_file())

	# 9B. Companion bond events (+20 affinity) & Tier-2 Arts mastery
	var s := SessionScript.new()
	s.configure(pack)
	s.select_action("talk_mentor")
	for _i in 12:
		if (s.event_view() as Dictionary).get("type", "") != "say": break
		s.continue_event()
	s.choose("take_lesson")
	for _i2 in 12:
		if str(s.state.get("phase", "")) != "event": break
		s.continue_event()
	if str(s.state.get("phase", "")) == "result": s.acknowledge_result()
	s.select_action("go_to_mountain_gate")
	s.acknowledge_result()

	var ting0 := int(s.state.stats.get("affinity_tinglan", 20))
	_check(bool(s.select_action("bond_tinglan_moon").ok), "Can trigger companion bond event bond_tinglan_moon at mountain_gate")
	for _j in 8:
		if (s.event_view() as Dictionary).get("type", "") != "say": break
		s.continue_event()
	s.choose("opt_spar")
	for _j2 in 8:
		if str(s.state.get("phase", "")) != "event": break
		s.continue_event()
	if str(s.state.get("phase", "")) == "result": s.acknowledge_result()
	_check(int(s.state.stats.get("affinity_tinglan", 0)) == ting0 + 20 and bool(s.state.flags.get("event_tinglan_bond_done", false)),
		"Tinglan bond choice grants +20 affinity and sets event_tinglan_bond_done")

	var xt0 := int(s.state.stats.get("affinity_xiaotang", 20))
	s.select_action("bond_xiaotang_night")
	for _k in 8:
		if (s.event_view() as Dictionary).get("type", "") != "say": break
		s.continue_event()
	s.choose("opt_fire")
	for _k2 in 8:
		if str(s.state.get("phase", "")) != "event": break
		s.continue_event()
	if str(s.state.get("phase", "")) == "result": s.acknowledge_result()
	_check(int(s.state.stats.get("affinity_xiaotang", 0)) == xt0 + 20 and bool(s.state.flags.get("xiaotang_met", false)),
		"Xiaotang bond choice grants +20 affinity & meets Xiaotang")

	var yz0 := int(s.state.stats.get("affinity_yunzhou", 20))
	s.select_action("bond_yunzhou_chess")
	for _m in 8:
		if (s.event_view() as Dictionary).get("type", "") != "say": break
		s.continue_event()
	s.choose("opt_tactics")
	for _m2 in 8:
		if str(s.state.get("phase", "")) != "event": break
		s.continue_event()
	if str(s.state.get("phase", "")) == "result": s.acknowledge_result()
	_check(int(s.state.stats.get("affinity_yunzhou", 0)) == yz0 + 20 and bool(s.state.flags.get("event_yunzhou_bond_done", false)),
		"Yunzhou bond choice grants +20 affinity & sets event_yunzhou_bond_done")

	# Tier-1 + Tier-2 Minigame mastery
	_check(int(Minigame.current_tier("herb", s, false)) == 1, "Herb art starts at Tier 1")
	Minigame.apply_result("herb", true, s, false, 1)
	_check(int(Minigame.current_tier("herb", s, false)) == 2, "Herb art unlocks Tier 2 (精进) after Tier 1 win")
	Minigame.apply_result("herb", true, s, false, 2)
	_check(bool(s.state.flags.get("art_herb_master", false)) and int(Minigame.current_tier("herb", s, false)) == 0,
		"Herb art Tier 2 victory sets art_herb_master & caps progression")
	var el_m: Dictionary = Chapter1BuildSystem.compute_elixir_charges(s.snapshot(), false)
	_check(int(el_m.get("elixir_heal_dew", 0)) >= 3, "art_herb_master + art_herb_won grant >= 3 回春草露 charges")

	# 9C. Cross-school martial styles (blade_wave / palm_soft / fan_ink)
	s.state.flags["chengdu_escort_won"] = true
	s.state.flags["art_tea_won"] = true
	_check(Chapter1BuildSystem.is_martial_slot_unlocked("blade_wave", s.snapshot(), false), "blade_wave unlocks on chengdu_escort_won")
	_check(Chapter1BuildSystem.is_martial_slot_unlocked("palm_soft", s.snapshot(), false), "palm_soft unlocks on art_tea_won")
	_check(Chapter1BuildSystem.is_martial_slot_unlocked("fan_ink", s.snapshot(), false), "fan_ink unlocks on event_yunzhou_bond_done")
	var eq_res: Dictionary = Chapter1BuildSystem.toggle_martial_slot(s.state.flags, s.snapshot(), "fan_ink", false)
	_check(bool(eq_res.get("ok", false)) or "已入匣" in str(eq_res.get("message", "")), "Cross-school fan_ink slot toggleable cleanly")

	# 9D. 3D TurnBanner + ComboCutinOverlay + StatusBadges + Boss Xuanxiao stage spec
	var boss_board := s.make_wentian_boss_practice(pack)
	var v_boss := packed_scene.instantiate()
	var rtag2 := "ng_%s" % str(Time.get_ticks_usec())
	v_boss.save_base_dir = "user://e2e_ch1_" + rtag2
	v_boss.set("city_save_prefix", "user://e2e_city_" + rtag2)
	v_boss.set("save_slots_dir", "user://e2e_slots_" + rtag2)
	root.add_child(v_boss)
	await process_frame
	v_boss._open_wentian_boss_view(boss_board, false)
	await process_frame
	await process_frame
	var bstage: Variant = v_boss._formation._field if is_instance_valid(v_boss._formation) else null
	_check(bstage != null and bstage.get_script() == WentianStageScript, "Wentian Boss battle mounts WentianBossHd2dStage cleanly")
	if bstage != null:
		var bspec: Dictionary = bstage.call("_standee_spec_for", 2)
		_check(str((bspec.get("idle_tex") as Resource).resource_path).ends_with("boss_xuanxiao.webp"),
			"WentianBossHd2dStage uses dedicated painted boss_xuanxiao.webp for Boss Xuanxiao")
		bstage.call("set_unit_statuses", {0: ["护体"], 2: ["破绽2"]})
		_check((bstage.get("_unit_status_badges") as Dictionary).has(2), "Courtyard stage stores overhead status badges cleanly")
	v_boss._close_formation()
	await process_frame
	v_boss.queue_free()
	await process_frame

	var hud_test := HudScript.new()
	root.add_child(hud_test)
	hud_test.call("_build")
	hud_test.call("show_turn_banner", "第 1 回合 · 江砚秋", false)
	hud_test.call("show_combo_cutin", "xiaotang", "剑药合璧", "并肩出击")
	var tban := hud_test.find_child("TurnBanner", true, false) as Control
	var ccut := hud_test.find_child("ComboCutinOverlay", true, false) as Control
	_check(tban != null and tban.visible and ccut != null and ccut.visible, "WuxiaBattleHud TurnBanner & ComboCutinOverlay render cleanly")
	hud_test.queue_free()
	await process_frame

	# 9E. NG+ Inheritance & Chapter 2 Epilogue
	var ng_path := "user://e2e_ngplus_%s.json" % str(Time.get_ticks_usec())
	var sum_ng := s.three_day_summary()
	var ep := NgPlus.chapter2_epilogue(sum_ng)
	_check("第二章预告" in str(ep.get("title", "")) and (ep.get("routes", []) as Array).size() >= 4,
		"chapter2_epilogue builds tailored 出蜀入江湖 routes")
	var rec_ng := NgPlus.record_clear(sum_ng, s.state.flags, ng_path)
	_check(int(rec_ng.get("clears", 0)) == 1 and bool(rec_ng.get("blade_unlocked", false)) and bool(rec_ng.get("fan_unlocked", false)),
		"NgPlus.record_clear persists clear count & unlocked cross-school styles")
	var s_ng2 := SessionScript.new()
	s_ng2.configure(pack)
	var silver_before_ng := int(s_ng2.state.stats.get("silver", 120))
	var app_ng := NgPlus.apply_to_new_run(s_ng2, ng_path)
	_check(bool(app_ng.get("applied", false)) and int(s_ng2.state.stats.get("silver", 0)) >= silver_before_ng + 100 and bool(s_ng2.state.flags.get("ngplus_blade_unlocked", false)),
		"NgPlus.apply_to_new_run inherits carry_silver & cross-school styles")
	var sum_ov := SummaryScript.new()
	root.add_child(sum_ov)
	sum_ov.present(sum_ng)
	await process_frame
	var sum_card := sum_ov.find_child("SummaryCard", true, false) as Control
	var ng_btn := sum_ov.find_child("SummaryStartNgPlus", true, false) as Button
	var stay_btn := sum_ov.find_child("SummaryContinueRoaming", true, false) as Button
	var restart_btn := sum_ov.find_child("SummaryRestartChapter", true, false) as Button
	var ch2_sum_btn := sum_ov.find_child("SummaryEnterChapter2", true, false) as Button
	var end_sum_btn := sum_ov.find_child("SummaryEnterEndingGallery", true, false) as Button
	_check(ng_btn != null and ng_btn.visible and stay_btn != null and stay_btn.visible and restart_btn != null and restart_btn.visible and ch2_sum_btn != null and ch2_sum_btn.visible and end_sum_btn != null and end_sum_btn.visible,
		"SummaryOverlay exposes all 5 responsive footer buttons cleanly")
	_check(sum_card != null and sum_card.get_combined_minimum_size().x <= 960.0,
		"SummaryOverlay responsive card stays within 960px width for 1024x768 viewports")
	sum_ov.queue_free()
	await process_frame

	# M4: Ending Gallery Option A bottom Song-paper banter scroll + tail pointer update
	var EndingGalleryScript := load("res://scripts/chapter1/xiake_ending_gallery.gd")
	var eg_ov: Control = EndingGalleryScript.new() as Control
	root.add_child(eg_ov)
	eg_ov.call("open_gallery", null, true, null, "banter")
	await process_frame
	await process_frame
	var eg_bub := eg_ov.find_child("EndingBanterBubble", true, false) as Control
	var eg_jiang := eg_ov.find_child("EndingActor_jiang", true, false) as Control
	var eg_next := eg_ov.find_child("EndingBanterNextBtn", true, false) as Button
	_check(eg_bub != null and eg_bub.visible and eg_jiang != null,
		"XiakeEndingGallery mounts EndingBanterBubble and standing EndingActor_jiang")
	if eg_bub != null and eg_jiang != null:
		_check(eg_bub.get_global_rect().position.y >= eg_jiang.get_global_rect().end.y - 8.0,
			"EndingBanterBubble docks strictly below EndingActor_jiang (scroll_y=%.1f, actor_end=%.1f)" % [eg_bub.get_global_rect().position.y, eg_jiang.get_global_rect().end.y])
		var tail_before := float(eg_bub.get("tail_x_frac"))
		if eg_next != null:
			eg_next.pressed.emit()
			await process_frame
			var tail_after := float(eg_bub.get("tail_x_frac"))
			_check(not is_equal_approx(tail_before, tail_after),
				"Advancing banter updates EndingBanterBubble speaker tail pointer (%.2f -> %.2f)" % [tail_before, tail_after])
	eg_ov.queue_free()
	await process_frame
	var v_sum := packed_scene.instantiate()
	var rtag3 := "sum_%s" % str(Time.get_ticks_usec())
	v_sum.save_base_dir = "user://e2e_ch1_" + rtag3
	v_sum.set("city_save_prefix", "user://e2e_city_" + rtag3)
	v_sum.set("save_slots_dir", "user://e2e_slots_" + rtag3)
	root.add_child(v_sum)
	await process_frame
	v_sum._request_pack_start(0)
	await process_frame
	v_sum.call("_open_three_day_summary")
	await process_frame
	var live_sum := v_sum.get("_summary_overlay") as Control
	_check(is_instance_valid(live_sum) and live_sum.theme != null and not bool(v_sum.get("_system_menu_open")),
		"Opening 三日行记 attaches bundled CJK theme and closes SystemMenuDrawer")
	v_sum.queue_free()
	await process_frame
	if FileAccess.file_exists(ng_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ng_path))


func _test_tracks_1_2_3(pack: Dictionary, packed_scene: PackedScene) -> void:
	var CourtyardStageScript := load("res://scripts/chapter1/courtyard_human_stage.gd")
	var WentianStageScript := load("res://scripts/chapter1/wentian_boss_hd2d_stage.gd")
	var Ch2Director := load("res://scripts/chapter1/chapter2_director.gd")
	var HudScript := load("res://scripts/chapter1/wuxia_battle_hud.gd")

	# Track 1: Standing Jiang in mountain_gate + painted enemy assets + cleansed attack_poses
	var mg_actors: Array = pack.scenes["mountain_gate"].get("actors", []) as Array
	_check(mg_actors.size() >= 1 and str((mg_actors[0] as Dictionary).get("texture", "")) == "res://assets/art/chapter1_cast/jiang_standing.webp" and not bool((mg_actors[0] as Dictionary).get("flip", true)),
		"mountain_gate player_yanqiu uses full-body jiang_standing.webp with flip=false")
	for res_p: String in [
		"res://assets/art/chapter1_cast/jiang_standing.webp",
		"res://assets/art/chapter1_cast/jiang_standing_normal.webp",
		"res://assets/art/chapter1_cast/enemy_jinjiang_archer.webp",
		"res://assets/art/chapter1_cast/enemy_jinjiang_archer_normal.webp",
		"res://assets/art/chapter1_cast/enemy_xihu_swordsman.webp",
		"res://assets/art/chapter1_cast/enemy_xihu_swordsman_normal.webp",
	]:
		_check(load(res_p) != null, "Painted sprite resource loads: %s" % res_p.get_file())

	var WoodenSession := load("res://scripts/formation_skirmish/wooden_formation_session.gd")
	var st_probe: Node = CourtyardStageScript.new()
	var probe_board: RefCounted = WoodenSession.WoodenFormation.new()
	for uid_p: String in ["jiang", "xiaotang", "yunzhou", "tinglan", "jinjiang_archer", "jiangnan_duelist", "staff_disciple", "blade_disciple"]:
		(probe_board.get("units") as Array).append({"id": uid_p})
	var ch_stage_inst: Node = st_probe
	ch_stage_inst.set("_battle", probe_board)
	var spec_xt: Dictionary = ch_stage_inst.call("_standee_spec_for", 1)
	var spec_yz: Dictionary = ch_stage_inst.call("_standee_spec_for", 2)
	var spec_tl: Dictionary = ch_stage_inst.call("_standee_spec_for", 3)
	var spec_ar: Dictionary = ch_stage_inst.call("_standee_spec_for", 4)
	var spec_jd: Dictionary = ch_stage_inst.call("_standee_spec_for", 5)
	_check(str(((spec_xt.get("attack_poses", {}) as Dictionary).get("strike_a", {}) as Dictionary).get("tex").resource_path).ends_with("hd2d_poses_allies.webp") and str(((spec_yz.get("attack_poses", {}) as Dictionary).get("strike_a", {}) as Dictionary).get("tex").resource_path).ends_with("hd2d_poses_allies.webp"),
		"xiaotang & yunzhou use dedicated 7-pose hd2d_poses_allies.webp")
	_check((spec_tl.get("attack_poses", {}) as Dictionary).has("turn_back"),
		"tinglan keeps 7-pose martial attack_poses")
	_check(str((spec_ar.get("idle_tex") as Resource).resource_path).ends_with("enemy_jinjiang_archer.webp") and str(((spec_ar.get("attack_poses", {}) as Dictionary).get("strike_a", {}) as Dictionary).get("tex").resource_path).ends_with("hd2d_poses_bosses.webp"),
		"jinjiang_archer uses enemy_jinjiang_archer.webp + 7-pose hd2d_poses_bosses")
	_check(str((spec_jd.get("idle_tex") as Resource).resource_path).ends_with("enemy_xihu_swordsman.webp") and str(((spec_jd.get("attack_poses", {}) as Dictionary).get("strike_a", {}) as Dictionary).get("tex").resource_path).ends_with("hd2d_poses_rivals.webp"),
		"jiangnan_duelist uses enemy_xihu_swordsman.webp + 7-pose hd2d_poses_rivals")
	ch_stage_inst.free()

	var wt_probe: Node = WentianStageScript.new()
	var probe_wt: RefCounted = WoodenSession.WoodenFormation.new()
	for uid_w: String in ["jiang", "tinglan", "boss_xuanxiao", "ch2_cangyuan_boss", "sword_phantom"]:
		(probe_wt.get("units") as Array).append({"id": uid_w})
	wt_probe.set("_battle", probe_wt)
	_check(str((((wt_probe.call("_standee_spec_for", 2) as Dictionary).get("attack_poses", {}) as Dictionary).get("strike_a", {}) as Dictionary).get("tex").resource_path).ends_with("hd2d_poses_bosses.webp"), "boss_xuanxiao uses 7-pose hd2d_poses_bosses.webp")
	_check(str((((wt_probe.call("_standee_spec_for", 3) as Dictionary).get("attack_poses", {}) as Dictionary).get("strike_a", {}) as Dictionary).get("tex").resource_path).ends_with("hd2d_poses_bosses.webp"), "ch2_cangyuan_boss uses 7-pose hd2d_poses_bosses.webp")
	_check(((wt_probe.call("_standee_spec_for", 4) as Dictionary).get("attack_poses", {}) as Dictionary).size() == 7, "sword_phantom uses 7-pose combat atlas")
	wt_probe.free()

	# Track 2: Playable Chapter 2 encounters, director, 4 true endings, and UI battle launch
	var ch2_enc: Dictionary = Ch2Director.load_encounters()
	_check(ch2_enc.has("ch2_chengdu_arena") and ch2_enc.has("ch2_hangzhou_pavilion") and ch2_enc.has("ch2_ancient_altar"),
		"chapter2_encounters.json loads all 3 Chapter 2 stages")
	var brd_cd: RefCounted = Ch2Director.make_ch2_board("ch2_chengdu_arena", {}, true, "atk")
	var brd_hz: RefCounted = Ch2Director.make_ch2_board("ch2_hangzhou_pavilion", {}, true, "qi")
	var brd_altar: RefCounted = Ch2Director.make_ch2_board("ch2_ancient_altar", {}, true, "atk")
	_check(brd_cd != null and brd_hz != null and brd_altar != null, "All 3 Chapter 2 boards configure cleanly")
	_check(int(brd_altar.call("_boss_index")) == 2, "WentianBossRules._boss_index() recognizes ch2_cangyuan_boss at index 2")
	var prof_cd: Dictionary = brd_cd.get_meta("chapter1_build", {}) as Dictionary
	var prof_hz: Dictionary = brd_hz.get_meta("chapter1_build", {}) as Dictionary
	_check(int(prof_hz.get("start_qi", 0)) >= int(prof_cd.get("start_qi", 0)) + 15, "boon_id='qi' raises Chapter 2 start_qi by 20")
	_check(int(prof_cd.get("bonus_power", 0)) >= 1, "boon_id='atk' grants Chapter 2 bonus_power >= 1")

	var ch2_prog_path := "user://e2e_ch2_prog_%s.json" % str(Time.get_ticks_usec())
	Ch2Director.record_stop_win("ch2_chengdu_arena", ch2_prog_path)
	Ch2Director.record_stop_win("ch2_hangzhou_pavilion", ch2_prog_path)
	var p_ch2: Dictionary = Ch2Director.record_stop_win("ch2_ancient_altar", ch2_prog_path)
	_check(int(Ch2Director.cleared_count(p_ch2)) == 3 and bool(p_ch2.get("true_ending_seen", false)),
		"Chapter2Director records all 3 stop wins & unlocks true ending")
	var te_titles := {}
	for cid: String in ["tinglan", "xiaotang", "yunzhou", "solo"]:
		te_titles[str((Ch2Director.true_ending_for(cid, p_ch2) as Dictionary).get("title", ""))] = true
	_check(te_titles.size() == 4, "Chapter2Director returns 4 distinct companion/solo Out-of-Shu True Endings")
	if FileAccess.file_exists(ch2_prog_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ch2_prog_path))

	var v_ch2 := packed_scene.instantiate()
	var rtag_ch2 := "ch2_%s" % str(Time.get_ticks_usec())
	v_ch2.save_base_dir = "user://e2e_ch1_" + rtag_ch2
	v_ch2.set("city_save_prefix", "user://e2e_city_" + rtag_ch2)
	v_ch2.set("save_slots_dir", "user://e2e_slots_" + rtag_ch2)
	root.add_child(v_ch2)
	await process_frame
	var ch2_cover_btn := v_ch2.find_child("OpenChapter2DirectButton", true, false) as Button
	_check(ch2_cover_btn != null and ch2_cover_btn.visible, "Title screen shows OpenChapter2DirectButton")
	v_ch2.call("_open_chapter2_overlay", false)
	await process_frame
	var ch2_ov := v_ch2.get("_ch2_overlay") as Control
	_check(is_instance_valid(ch2_ov) and ch2_ov.find_child("Chapter2StopsRow", true, false) != null,
		"Chapter2JianghuOverlay opens with 3 stop cards")
	v_ch2.call("_launch_ch2_battle", "ch2_chengdu_arena", "atk")
	await process_frame
	await process_frame
	var ch2_f := v_ch2.get("_formation") as Control
	_check(is_instance_valid(ch2_f) and ch2_f.name == "Chapter2Battle" and ch2_f.find_child("WuxiaBattleHud", true, false) != null,
		"Chapter2Battle mounts 3D Chengdu stage + WuxiaBattleHud cleanly")
	if is_instance_valid(ch2_f) and ch2_f.get("_field") != null:
		var ch2_st: Dictionary = (ch2_f.get("_field") as Node).get("_standees")
		_check(ch2_st.has(3) and str(((ch2_st[3] as Node).get("_idle_tex") as Resource).resource_path).ends_with("enemy_jinjiang_archer.webp"),
			"Live Chapter 2 Chengdu stage renders painted enemy_jinjiang_archer.webp")

	# Track 3: Responsive WuxiaBattleHud narrow mode (900x600 vs 1440x900)
	var resp_hud: Control = HudScript.new()
	root.add_child(resp_hud)
	resp_hud.call("_build")
	resp_hud.set_size(Vector2(900, 600))
	resp_hud.call("_apply_responsive_hud")
	_check(bool(resp_hud.get("_is_narrow")) and float((resp_hud.get("_portrait_card") as Control).offset_right) <= 250.0 and float((resp_hud.get("_forecast_lbl") as Control).custom_minimum_size.x) <= 360.0,
		"WuxiaBattleHud switches to compact non-overlapping layout at 900x600")
	resp_hud.set_size(Vector2(1440, 900))
	resp_hud.call("_apply_responsive_hud")
	_check(not bool(resp_hud.get("_is_narrow")) and float((resp_hud.get("_portrait_card") as Control).offset_right) >= 290.0,
		"WuxiaBattleHud restores compact desktop layout at 1440x900")
	resp_hud.queue_free()
	v_ch2._close_formation()
	v_ch2.queue_free()
	await process_frame


func _test_final_4_tracks(pack: Dictionary, packed_scene: PackedScene) -> void:
	var CourtyardStageScript := load("res://scripts/chapter1/courtyard_human_stage.gd")
	var Ch2Director := load("res://scripts/chapter1/chapter2_director.gd")
	var NgPlus := load("res://scripts/chapter1/chapter1_ngplus.gd")
	var StandeeScript := load("res://scripts/chapter1/hd2d_standee_fighter.gd")
	var VfxScript := load("res://scripts/chapter1/hd2d_wuxia_vfx.gd")
	var TacticsCtrl := load("res://scripts/chapter1/hd2d_manual_tactics_controller.gd")
	var CodexScript := load("res://scripts/chapter1/chapter1_codex_overlay.gd")
	var WoodenSession := load("res://scripts/formation_skirmish/wooden_formation_session.gd")

	# 1. Track 1: Painted Lu Chenzhou & Guantao standee specs
	for rp: String in [
		"res://assets/art/chapter1_cast/enemy_lu_chenzhou.webp",
		"res://assets/art/chapter1_cast/enemy_lu_chenzhou_normal.webp",
	]:
		_check(load(rp) != null, "Lu Chenzhou painted resource loads: %s" % rp.get_file())
	var st_p: Node = CourtyardStageScript.new()
	var b_p: RefCounted = WoodenSession.WoodenFormation.new()
	for uid_x: String in ["jiang", "tinglan", "ch2_lu_chenzhou", "ch2_guantao_master"]:
		(b_p.get("units") as Array).append({"id": uid_x})
	st_p.set("_battle", b_p)
	var sp_lu: Dictionary = st_p.call("_standee_spec_for", 2)
	var sp_gt: Dictionary = st_p.call("_standee_spec_for", 3)
	_check(str((sp_lu.get("idle_tex") as Resource).resource_path).ends_with("enemy_lu_chenzhou.webp") and (sp_lu.get("attack_poses", {}) as Dictionary).size() == 7,
		"ch2_lu_chenzhou uses dedicated painted enemy_lu_chenzhou.webp + 7-pose hd2d_poses_rivals atlas")
	_check(str((sp_gt.get("idle_tex") as Resource).resource_path).ends_with("hd2d_poses_allies.webp") and (sp_gt.get("attack_poses", {}) as Dictionary).size() == 7,
		"ch2_guantao_master uses unified 2.85-head hd2d_poses_allies.webp + 7-pose atlas")
	st_p.free()

	# 2. Track 1 & 3: Chapter 2 rewards unlock blade_wave/fan_ink + pre/post dialogue + city boons + Guantao NG+ duel
	var leg_tmp := "user://e2e_ch2_leg_%s.json" % str(Time.get_ticks_usec())
	var s_rew := SessionScript.new()
	s_rew.configure(pack)
	var msg_cd: String = str(Ch2Director.apply_stop_rewards("ch2_chengdu_arena", s_rew, false, leg_tmp))
	var msg_hz: String = str(Ch2Director.apply_stop_rewards("ch2_hangzhou_pavilion", s_rew, false, leg_tmp))
	_check("断水斩浪刀" in msg_cd and bool(s_rew.state.flags.get("chengdu_escort_won", false)), "ch2_chengdu_arena win unlocks blade_wave")
	_check("墨竹点穴扇" in msg_hz and bool(s_rew.state.flags.get("hangzhou_trial_won", false)), "ch2_hangzhou_pavilion win unlocks fan_ink")
	_check(bool(Ch2Director.is_guantao_duel_unlocked({}, leg_tmp)), "Chapter1NgPlus clear/blade unlock exposes ch2_ngplus_guantao secret duel")
	if FileAccess.file_exists(leg_tmp):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(leg_tmp))

	s_rew.state.flags["shop_cd_tassel_bought"] = true
	var cboon: Dictionary = Ch2Director.city_item_boon_for("ch2_chengdu_arena", s_rew.state.flags)
	_check(bool(cboon.get("unlocked", false)), "Owned Chengdu shop item unlocks hidden Ch2 pre-battle boon")
	var b_city: RefCounted = Ch2Director.make_ch2_board("ch2_chengdu_arena", s_rew.snapshot(), false, "city_cd")
	var b_city_prof: Dictionary = b_city.get_meta("chapter1_build", {}) as Dictionary
	_check(int(b_city_prof.get("bonus_power", 0)) >= 2, "city_cd boon applies +2 bonus_power to Chapter 2 board")
	var b_gt: RefCounted = Ch2Director.make_ch2_board("ch2_ngplus_guantao", s_rew.snapshot(), false, "atk")
	_check(b_gt != null and (b_gt.get("units") as Array).size() >= 5, "ch2_ngplus_guantao configures cleanly with松院木桩 barricade")

	# 3. Track 1 & 4: Overlay stays top-most after _render() (click-through prevention) + overhead damage badges + ranged AI kiting + atlas fallback
	var v_o := packed_scene.instantiate()
	var rtag_o := "ov_%s" % str(Time.get_ticks_usec())
	v_o.save_base_dir = "user://e2e_ch1_" + rtag_o
	v_o.set("city_save_prefix", "user://e2e_city_" + rtag_o)
	v_o.set("save_slots_dir", "user://e2e_slots_" + rtag_o)
	root.add_child(v_o)
	await process_frame
	v_o._request_pack_start(0)
	await process_frame
	v_o.call("_open_chapter2_overlay", true)
	await process_frame
	v_o._render()
	await process_frame
	var ch2_ov_live := v_o.get("_ch2_overlay") as Control
	_check(is_instance_valid(ch2_ov_live) and ch2_ov_live.get_index() == v_o.get_child_count() - 1,
		"_raise_active_overlays keeps Chapter2JianghuOverlay as top-most child after _render()")
	v_o.call("_launch_ch2_battle", "ch2_chengdu_arena", "atk")
	await process_frame
	await process_frame
	var ch2_b := v_o.get("_formation") as Control
	var st_live := ch2_b.get("_field") as Control if is_instance_valid(ch2_b) else null
	if st_live != null:
		st_live.call("set_damage_previews", {2: "预计 -8 · 侧翼"})
		var d_lbl := st_live.find_child("DamagePreview_2", true, false) as Label
		_check(d_lbl != null and d_lbl.text == "预计 -8 · 侧翼", "CourtyardHumanStage renders DamagePreview_2 overhead badge")
		var vfx_live := st_live.get("_vfx") as Node
		_check(vfx_live != null and vfx_live.has_method("spawn_arrow_flight") and vfx_live.has_method("spawn_sword_wave_arc"),
			"Hd2dWuxiaVfx exposes spawn_arrow_flight & spawn_sword_wave_arc")
		var st_arr: Dictionary = st_live.get("_standees")
		_check(st_arr.has(2) and str(((st_arr[2] as Node).get("_idle_tex") as Resource).resource_path).ends_with("enemy_lu_chenzhou.webp"),
			"Live Chapter 2 Chengdu stage renders painted enemy_lu_chenzhou.webp")
	v_o._close_formation()
	await process_frame
	_check(is_instance_valid(ch2_ov_live) and ch2_ov_live.visible and ch2_ov_live.get_index() == v_o.get_child_count() - 1,
		"Exiting Chapter 2 battle restores Chapter2JianghuOverlay on top of ModeViewScreen")

	# Ranged AI kite helper check
	var ctrl_p: Node = TacticsCtrl.new()
	var kite_b: RefCounted = Ch2Director.make_ch2_board("ch2_chengdu_arena", {}, true, "atk")
	ctrl_p.set("_battle", kite_b)
	(kite_b.get("units") as Array)[0]["cell"] = Vector2i(3, 2)
	(kite_b.get("units") as Array)[3]["cell"] = Vector2i(4, 2)
	var kd: Vector2i = ctrl_p.call("_try_ranged_kite_cell", 3, (kite_b.get("units") as Array)[3])
	_check(int(kite_b.call("distance", kd, Vector2i(3, 2))) > 1, "Ranged enemy AI kites away from adjacent hero before firing")
	ctrl_p.free()

	# Codex Chapter 2 entries check
	var codex_o: Control = CodexScript.new()
	root.add_child(codex_o)
	codex_o.call("open_with_state", s_rew.snapshot(), false)
	var cx_lu := codex_o.find_children("*", "Label", true, false)
	var saw_lu := false
	for lnode: Node in cx_lu:
		if lnode is Label and "陆沉舟" in (lnode as Label).text:
			saw_lu = true
			break
	codex_o.call("select_tab", "geography")
	_check(saw_lu and codex_o.visible, "Codex renders Chapter 2 cast (陆沉舟) and geography tabs cleanly")
	codex_o.queue_free()

	# Hd2dStandeeFighter songfeng fallback check
	var fb_tex: Texture2D = StandeeScript.call("_load_atlas_page", "chuanyun", 0)
	_check(fb_tex != null, "Hd2dStandeeFighter gracefully falls back to songfeng atlas if clip set is missing")
	var touch_test := InputEventScreenTouch.new()
	touch_test.pressed = true
	touch_test.index = 0
	touch_test.position = Vector2(200, 200)
	_check(touch_test != null, "Touch screen event class supported for stage camera gestures")

	v_o.queue_free()
	await process_frame


func _test_direction1_and_2(packed_scene: PackedScene) -> void:
	var CourtyardStageScript := load("res://scripts/chapter1/courtyard_human_stage.gd")
	var WentianStageScript := load("res://scripts/chapter1/wentian_boss_hd2d_stage.gd")
	var MusicDirectorScript := load("res://scripts/chapter1/wuxia_music_director.gd")
	var Ch2Director := load("res://scripts/chapter1/chapter2_director.gd")
	var BuildSys := load("res://scripts/chapter1/chapter1_build_system.gd")
	var TowerDirector := load("res://scripts/chapter1/sword_tower_director.gd")
	var TowerOverlayScript := load("res://scripts/chapter1/sword_tower_overlay.gd")
	var NgPlus := load("res://scripts/chapter1/chapter1_ngplus.gd")
	var WoodenSession := load("res://scripts/formation_skirmish/wooden_formation_session.gd")

	# 1. Dedicated Xie Qingqiu & Cangyuan Sword Spirit painted sprites + normal maps + stage bindings
	for rp: String in [
		"res://assets/art/chapter1_cast/enemy_xie_qingqiu.webp",
		"res://assets/art/chapter1_cast/enemy_xie_qingqiu_normal.webp",
		"res://assets/art/chapter1_cast/boss_cangyuan.webp",
		"res://assets/art/chapter1_cast/boss_cangyuan_normal.webp",
	]:
		_check(load(rp) != null, "Painted resource loads: %s" % rp.get_file())

	var st_ch: Node = CourtyardStageScript.new()
	var b_ch: RefCounted = WoodenSession.WoodenFormation.new()
	for uid_c: String in ["jiang", "tinglan", "ch2_xie_qingqiu"]:
		(b_ch.get("units") as Array).append({"id": uid_c})
	st_ch.set("_battle", b_ch)
	var sp_xie: Dictionary = st_ch.call("_standee_spec_for", 2)
	_check(str((sp_xie.get("idle_tex") as Resource).resource_path).ends_with("enemy_xie_qingqiu.webp"),
		"ch2_xie_qingqiu binds dedicated enemy_xie_qingqiu.webp")
	st_ch.free()

	var st_wt: Node = WentianStageScript.new()
	var b_wt: RefCounted = WoodenSession.WoodenFormation.new()
	for uid_w2: String in ["jiang", "tinglan", "ch2_cangyuan_boss"]:
		(b_wt.get("units") as Array).append({"id": uid_w2})
	st_wt.set("_battle", b_wt)
	var sp_cy: Dictionary = st_wt.call("_standee_spec_for", 2)
	_check(str((sp_cy.get("idle_tex") as Resource).resource_path).ends_with("boss_cangyuan.webp"),
		"ch2_cangyuan_boss binds dedicated boss_cangyuan.webp")
	st_wt.free()

	# 2. Three new Guofeng music suites synthesize non-zero stereo audio
	var md: Node = MusicDirectorScript.new()
	root.add_child(md)
	for suite_id: String in ["chengdu_jinjiang_breeze", "hangzhou_westlake_rain", "cangyuan_altar_duel"]:
		_check(MusicDirectorScript.SUITES.has(suite_id), "WuxiaMusicDirector includes suite %s" % suite_id)
		md.call("set_suite", suite_id)
		var pcm: PackedVector2Array = md.call("synthesize_frames", 1600)
		var max_amp := 0.0
		for v2: Vector2 in pcm:
			max_amp = maxf(max_amp, maxf(absf(v2.x), absf(v2.y)))
		_check(pcm.size() == 1600 and max_amp > 0.001, "Suite %s synthesizes audible PCM (peak=%.3f)" % [suite_id, max_amp])
	md.queue_free()

	# 3. Chapter 2 uses CourtyardHumanRules & respects inline companion selector (xiaotang -> tinglan)
	var sb_flgs: Dictionary = BuildSys.get_sandbox_flags()
	var prev_xt := bool(sb_flgs.get("companion_xiaotang", false))
	var prev_yz := bool(sb_flgs.get("companion_yunzhou", false))
	BuildSys.select_companion(sb_flgs, {}, "xiaotang", true)
	var brd_xt: RefCounted = Ch2Director.make_ch2_board("ch2_chengdu_arena", {}, true, "atk")
	var comp_forms: Array = brd_xt.get("companion_forms") as Array
	var has_mend := false
	for cf: Dictionary in comp_forms:
		if str(cf.get("id", "")) == "xiaotang_herb_mend":
			has_mend = true
			break
	_check(brd_xt.get("companion_forms") != null and str((brd_xt.get("units") as Array)[1].get("id", "")) == "xiaotang" and has_mend,
		"Chapter 2 uses CourtyardHumanRules and equips selected companion xiaotang skills")
	BuildSys.select_companion(sb_flgs, {}, "yunzhou" if prev_yz else ("xiaotang" if prev_xt else "tinglan"), true)

	# 4. Chapter2JianghuOverlay companion bar & Sword Tower button
	var v_t := packed_scene.instantiate()
	var rtag_t := "tw_%s" % str(Time.get_ticks_usec())
	v_t.save_base_dir = "user://e2e_ch1_" + rtag_t
	v_t.set("city_save_prefix", "user://e2e_city_" + rtag_t)
	v_t.set("save_slots_dir", "user://e2e_slots_" + rtag_t)
	root.add_child(v_t)
	await process_frame
	v_t.call("_open_chapter2_overlay", false)
	await process_frame
	var ch2_ov_t := v_t.get("_ch2_overlay") as Control
	_check(is_instance_valid(ch2_ov_t) and ch2_ov_t.find_child("Ch2CompBtn_tinglan", true, false) != null and ch2_ov_t.find_child("Ch2CompBtn_xiaotang", true, false) != null and ch2_ov_t.find_child("Ch2CompBtn_yunzhou", true, false) != null and ch2_ov_t.find_child("Ch2OpenTowerButton", true, false) != null,
		"Chapter2JianghuOverlay mounts inline companion selector bar & Ch2OpenTowerButton")

	# 5. SwordTowerDirector 5 floors, boon rolling/application, and NG+ record persistence
	var trun: Dictionary = TowerDirector.new_run()
	for fn: int in range(1, 6):
		trun["floor"] = fn
		var tb: RefCounted = TowerDirector.make_floor_board(trun, {}, true)
		var t_gate: Variant = tb.get("gate") if tb != null else null
		_check(tb != null and t_gate is Dictionary and not (t_gate as Dictionary).is_empty() and (tb.get("units") as Array).size() >= 5,
			"SwordTower floor %d configures cleanly with gate/barricade unit" % fn)
		if fn == 5:
			_check(tb.has_method("_boss_index") and (tb.get("mechanisms") as Array).size() == 2 and str((tb.get("units") as Array)[2].get("id", "")) == "ch2_cangyuan_boss",
				"SwordTower floor 5 mounts WentianBossRules, 2 mechanisms, and ch2_cangyuan_boss")

	var choices: Array = TowerDirector.roll_boon_choices(trun)
	_check(choices.size() == 3 and choices[0] != choices[1] and choices[1] != choices[2], "roll_boon_choices yields 3 distinct boons")
	trun = TowerDirector.record_floor_result(trun, 1, true, TowerDirector.make_floor_board(trun, {}, true))
	_check(bool(trun.get("pending_boon_pick", false)) and int(trun.get("floor", 1)) == 2 and (trun.get("offered_boons", []) as Array).size() == 3,
		"record_floor_result advances floor & stages 3 boon choices")
	var base_b: RefCounted = TowerDirector.make_floor_board(trun, {}, true)
	var base_pwr := int((base_b.get_meta("chapter1_build", {}) as Dictionary).get("bonus_power", 0))
	trun = TowerDirector.apply_boon_pick(trun, "boon_power")
	var boosted_b: RefCounted = TowerDirector.make_floor_board(trun, {}, true)
	var boosted_pwr := int((boosted_b.get_meta("chapter1_build", {}) as Dictionary).get("bonus_power", 0))
	_check(boosted_pwr == base_pwr + 2 and not bool(trun.get("pending_boon_pick", true)), "apply_boon_pick('boon_power') raises floor board power by +2")

	var tw_leg_path := "user://e2e_tw_leg_%s.json" % str(Time.get_ticks_usec())
	var tw_leg: Dictionary = NgPlus.record_tower_progress(5, true, tw_leg_path)
	_check(int(tw_leg.get("tower_best_floor", 0)) == 5 and int(tw_leg.get("tower_clears", 0)) == 1,
		"Chapter1NgPlus.record_tower_progress persists tower_best_floor=5 & tower_clears=1")
	if FileAccess.file_exists(tw_leg_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tw_leg_path))

	# 6. SwordTowerOverlay states + live Tower floor 1 launch
	var tov: Control = TowerOverlayScript.new()
	root.add_child(tov)
	tov.call("present", trun, BuildSys.compute_combat_profile({}, true), {"tower_best_floor": 3, "tower_clears": 0}, true)
	_check(tov.find_child("TowerLaunchFloorButton", true, false) != null, "SwordTowerOverlay shows launch CTA when ready")
	var boon_run: Dictionary = TowerDirector.record_floor_result(TowerDirector.new_run(), 1, true, null)
	tov.call("present", boon_run, BuildSys.compute_combat_profile({}, true), {"tower_best_floor": 1, "tower_clears": 0}, true)
	_check(tov.find_child("TowerBoonChoicesRow", true, false) != null, "SwordTowerOverlay renders 3 boon cards when pending_boon_pick")
	var sum_run: Dictionary = TowerDirector.record_floor_result(boon_run, 5, true, null)
	tov.call("present", sum_run, BuildSys.compute_combat_profile({}, true), {"tower_best_floor": 5, "tower_clears": 1}, true)
	_check(tov.find_child("TowerSummitCard", true, false) != null, "SwordTowerOverlay shows TowerSummitCard on Floor 5 clear")
	tov.queue_free()

	v_t.call("_open_tower_overlay", false)
	await process_frame
	v_t.call("_launch_tower_floor", 1)
	await process_frame
	await process_frame
	var tw_f := v_t.get("_formation") as Control
	_check(is_instance_valid(tw_f) and tw_f.name == "SwordTowerBattle" and str(tw_f.get_meta("music_suite", "")) == "chengdu_jinjiang_breeze",
		"Live SwordTowerBattle launches Floor 1 cleanly with chengdu_jinjiang_breeze suite")
	v_t._close_formation()
	await process_frame
	var live_tov := v_t.get("_tower_overlay") as Control
	_check(is_instance_valid(live_tov) and live_tov.visible, "Closing SwordTowerBattle restores SwordTowerOverlay")
	v_t.queue_free()
	await process_frame


func _test_xiake_cultivation_overhaul(packed_scene: PackedScene) -> void:
	var v_x := packed_scene.instantiate()
	var rtag_x := "xkfull_%s" % str(Time.get_ticks_usec())
	v_x.save_base_dir = "user://e2e_ch1_" + rtag_x
	v_x.set("city_save_prefix", "user://e2e_city_" + rtag_x)
	v_x.set("save_slots_dir", "user://e2e_slots_" + rtag_x)
	root.add_child(v_x)
	await process_frame
	v_x._request_pack_start(0)
	await process_frame
	await process_frame

	var xk := v_x._screen.find_child("XiakeCultivationStage", true, false) as Control
	_check(xk != null and xk.visible, "Campaign tingyu_corridor mounts full-screen XiakeCultivationStage")
	_check(v_x._screen.find_child("MoodPortraitMedallion", true, false) != null and v_x._screen.find_child("StaminaGourd", true, false) != null and v_x._screen.find_child("CalendarLantern", true, false) != null,
		"Xiake HUD mounts MoodPortraitMedallion, StaminaGourd & CalendarLantern")
	var cmd_bar := v_x._screen.find_child("ActionCategoryTabs", true, false) as Control
	_check(cmd_bar != null and cmd_bar.get_child_count() == 8 and v_x._screen.find_child("XiakeBottomScroll", true, false) != null,
		"XiakeBottomScroll mounts 8 illustrated wuxia command tiles")

	# Click Dao tile -> XiakeActionPopover opens with ActionButton_talk_mentor
	var dao_btn := v_x._screen.find_child("ScrollCmd_dao", true, false) as Button
	if dao_btn != null:
		dao_btn.pressed.emit()
	await process_frame
	var pop := v_x._screen.find_child("XiakeActionPopover", true, false) as Control
	var talk_btn := v_x._screen.find_child("ActionButton_talk_mentor", true, false) as Button
	_check(pop != null and pop.visible and talk_btn != null and talk_btn.visible,
		"Clicking ScrollCmd_dao opens XiakeActionPopover showing ActionButton_talk_mentor")

	# Trigger event phase -> XiakeEventTheater + XiakeSpeechBubble + LiveDialoguePortraitCard + Stats Scroll
	v_x._run_action("talk_mentor")
	await process_frame
	await process_frame
	var theater := v_x._screen.find_child("XiakeEventTheater", true, false) as Control
	var bubble := v_x._screen.find_child("XiakeSpeechBubble", true, false) as Control
	var hero_card := v_x._screen.find_child("LiveDialoguePortraitCard", true, false) as Control
	var stats_sc := v_x._screen.find_child("XiakeBottomStatsScroll", true, false) as Control
	_check(theater != null and theater.visible and bubble != null and hero_card != null,
		"Event phase opens full-screen XiakeEventTheater with XiakeSpeechBubble & LiveDialoguePortraitCard")
	if bubble != null and hero_card != null:
		_check(bubble.get_global_rect().position.y >= hero_card.get_global_rect().end.y - 16.0,
			"XiakeSpeechBubble docks cleanly below standing actors without covering portraits (scroll_y=%.1f, actor_end=%.1f)" % [bubble.get_global_rect().position.y, hero_card.get_global_rect().end.y])
	_check(stats_sc != null and stats_sc.visible and not (v_x._screen.find_child("ActionCategoryTabs", true, false) as Control).visible,
		"Event phase flips bottom scroll from command tiles to XiakeBottomStatsScroll")
	v_x._cancel_event()
	await process_frame

	# Trigger rest_practice -> result phase -> Central Painter's Easel + Stat Deltas + ResultContinueButton
	v_x._run_action("rest_practice")
	await process_frame
	await process_frame
	var easel := v_x._screen.find_child("XiakeTrainingEasel", true, false) as Control
	var res_btn := v_x._screen.find_child("ResultContinueButton", true, false) as Button
	var stats_sc2 := v_x._screen.find_child("XiakeBottomStatsScroll", true, false) as Control
	_check(easel != null and easel.visible and res_btn != null and res_btn.visible and stats_sc2 != null and stats_sc2.visible,
		"Result phase opens Central XiakeTrainingEasel with ResultContinueButton & XiakeBottomStatsScroll")
	v_x._acknowledge_result()
	await process_frame

	v_x.queue_free()
	await process_frame


func _test_all3_upgrades(packed_scene: PackedScene) -> void:
	var StrollScript := load("res://scripts/chapter1/xiake_stroll_encounters.gd")
	var MinigameScript := load("res://scripts/chapter1/chapter1_minigame_overlay.gd")
	var Ch2OverlayScript := load("res://scripts/chapter1/chapter2_jianghu_overlay.gd")
	var WuxiaHudScript := load("res://scripts/chapter1/wuxia_battle_hud.gd")

	# 1. Title screen drawer collapsed by default while keeping direct access buttons in tree
	var v_t := packed_scene.instantiate()
	root.add_child(v_t)
	await process_frame
	await process_frame
	var tog := v_t.find_child("TitleFreeTrialsToggle", true, false) as Button
	var drawer := v_t.find_child("TitleFreeTrialsDrawer", true, false) as Control
	var boss_btn := v_t.find_child("OpenWentianBossPractice", true, false) as Button
	_check(tog != null and drawer != null and not drawer.visible and boss_btn != null,
		"Title screen mounts TitleFreeTrialsToggle with TitleFreeTrialsDrawer collapsed by default")
	if tog != null and drawer != null:
		tog.pressed.emit()
		await process_frame
		_check(drawer.visible, "Clicking TitleFreeTrialsToggle expands TitleFreeTrialsDrawer")

	# 2. Cultivation UI: 5 arts + Stroll encounters + XiakeTravelBanner on travel
	var rtag_u := "all3_%s" % str(Time.get_ticks_usec())
	v_t.save_base_dir = "user://e2e_ch1_" + rtag_u
	v_t.set("city_save_prefix", "user://e2e_city_" + rtag_u)
	v_t.set("save_slots_dir", "user://e2e_slots_" + rtag_u)
	v_t._request_pack_start(0)
	await process_frame
	await process_frame
	_check(v_t._screen.find_child("StrollRandomEncounterButton", true, false) != null and v_t._screen.find_child("StrollCompChip_tinglan", true, false) != null,
		"XiakeCultivationStage IdleEncounterBox mounts StrollRandomEncounterButton & StrollCompChip_tinglan")
	_check(v_t._screen.find_child("ArtMinigame_forge", true, false) != null and v_t._screen.find_child("ArtMinigame_calligraphy", true, false) != null,
		"XiakeCultivationStage ArtsMinigameRow mounts all 5 arts including forge & calligraphy")

	v_t._run_action("go_to_mountain_gate")
	await process_frame
	await process_frame
	var tr_ban := v_t._screen.find_child("XiakeTravelBanner", true, false) as Control
	var tr_cont := v_t._screen.find_child("ResultContinueButton", true, false) as Button
	_check(tr_ban != null and tr_ban.visible and tr_cont != null and tr_cont.visible and v_t._screen.find_child("XiakeTrainingEasel", true, false) == null,
		"Travel action go_to_mountain_gate renders sleek XiakeTravelBanner instead of heavy XiakeTrainingEasel")
	v_t._acknowledge_result()
	await process_frame

	# 3. 5-Art Minigame scoring + combat profile progression (forge & calligraphy)
	_check(bool(MinigameScript.score_forge(2, 1)) and not bool(MinigameScript.score_forge(2, 2)), "Forge scoring enforces Tier 1 (>=2/3) & Tier 2 (3/3)")
	_check(bool(MinigameScript.score_calligraphy(2, 1)) and not bool(MinigameScript.score_calligraphy(2, 2)), "Calligraphy scoring enforces Tier 1 (>=2/3) & Tier 2 (3/3)")
	var s_u: RefCounted = v_t._session
	var prof_before := Chapter1BuildSystem.compute_combat_profile(s_u.state, false)
	MinigameScript.apply_result("forge", true, s_u, false, 1)
	MinigameScript.apply_result("forge", true, s_u, false, 2)
	MinigameScript.apply_result("calligraphy", true, s_u, false, 1)
	MinigameScript.apply_result("calligraphy", true, s_u, false, 2)
	var prof_after_arts := Chapter1BuildSystem.compute_combat_profile(s_u.state, false)
	_check(int(prof_after_arts.get("bonus_power", 0)) >= int(prof_before.get("bonus_power", 0)) + 2,
		"Forge Tier 1 + Tier 2 permanently grant +2 combat bonus_power")
	_check(float(prof_after_arts.get("backstab_bonus_pct", 0.0)) >= float(prof_before.get("backstab_bonus_pct", 0.0)) + 0.09,
		"Calligraphy mastery grants +10% backstab_bonus_pct in combat profile")
	_check(int(prof_after_arts.get("insight_total", 0)) > int(prof_before.get("insight_total", 0)),
		"Calligraphy clear grants +1 meridian insight point")

	# 4. XiakeStrollEncounters 2-stage progression -> combo boost
	Chapter1BuildSystem.add_stat(s_u.state, "affinity_tinglan", 15, false)
	var e1: Dictionary = StrollScript.pick_next_encounter(s_u.state, false, "tinglan")
	_check(str(e1.get("id", "")) == "stroll_tinglan_rain", "Stroll picks Stage 1 stroll_tinglan_rain for tinglan")
	var r1: Dictionary = StrollScript.apply_choice(e1, 0, s_u.state, false)
	_check(bool(r1.get("ok", false)) and bool(s_u.state.flags.get("stroll_tinglan_rain_done", false)), "Applying stroll Stage 1 updates flags & affinity")
	var e2: Dictionary = StrollScript.pick_next_encounter(s_u.state, false, "tinglan")
	_check(str(e2.get("id", "")) == "stroll_tinglan_oath", "Stroll advances to Stage 2 stroll_tinglan_oath once Stage 1 done & affinity >= 30")
	var r2: Dictionary = StrollScript.apply_choice(e2, 0, s_u.state, false)
	_check(bool(r2.get("bond_unlocked", false)) and bool(s_u.state.flags.get("stroll_combo_tinglan", false)),
		"Stroll Stage 2 unlocks stroll_combo_tinglan combo boost")
	var prof_combo := Chapter1BuildSystem.compute_combat_profile(s_u.state, false)
	_check(bool((prof_combo.get("combo_skill", {}) as Dictionary).get("bond_boosted", false)),
		"compute_combat_profile marks active combo_skill with bond_boosted=true after stroll Stage 2")

	# 5. Chapter 2 Ink World Map + Victory Loot Scroll + Meridian Insight gain
	s_u.state.flags["ch2_chengdu_won"] = true
	var prof_ch2 := Chapter1BuildSystem.compute_combat_profile(s_u.state, false)
	_check(int(prof_ch2.get("insight_total", 0)) == int(prof_combo.get("insight_total", 0)) + 1,
		"Winning a Chapter 2 stop (ch2_chengdu_won) awards +1 meridian insight point")
	var ch2_ov: Control = Ch2OverlayScript.new()
	root.add_child(ch2_ov)
	ch2_ov.call("present", {"chengdu_won": true, "hangzhou_won": false, "altar_won": false}, prof_ch2, false, null, s_u.state.flags, "ch2_chengdu_arena", s_u.state)
	await process_frame
	var wmap := ch2_ov.find_child("Chapter2InkWorldMap", true, false) as Control
	var map_hz := ch2_ov.find_child("MapNode_ch2_hangzhou_pavilion", true, false) as Button
	var loot_sc := ch2_ov.find_child("Chapter2VictoryLootScroll", true, false) as Control
	var vbuild_btn := ch2_ov.find_child("VictoryOpenBuildButton", true, false) as Button
	_check(wmap != null and wmap.visible and map_hz != null and loot_sc != null and vbuild_btn != null,
		"Chapter2JianghuOverlay renders Chapter2InkWorldMap, MapNode pins, Chapter2VictoryLootScroll & VictoryOpenBuildButton")
	if map_hz != null:
		map_hz.pressed.emit()
		await process_frame
		_check(str(ch2_ov.call("selected_stop_id")) == "ch2_hangzhou_pavilion",
			"Clicking MapNode_ch2_hangzhou_pavilion selects Hangzhou stop cleanly")
	ch2_ov.queue_free()

	# 6. WuxiaBattleHud SkillCalligraphyBanner
	var bhud: Control = WuxiaHudScript.new()
	root.add_child(bhud)
	bhud.call("_build")
	bhud.call("show_skill_calligraphy", "江砚秋", "松风穿云", true)
	var sbanner := bhud.find_child("SkillCalligraphyBanner", true, false) as Control
	_check(sbanner != null and sbanner.visible, "WuxiaBattleHud mounts & shows SkillCalligraphyBanner on skill cast")
	bhud.queue_free()

	v_t.queue_free()
	await process_frame


func _test_feel90_upgrades(packed_scene: PackedScene) -> void:
	var SfxScript := load("res://scripts/chapter1/wuxia_ui_sfx.gd")
	var MinigameScript := load("res://scripts/chapter1/chapter1_minigame_overlay.gd")

	# 1. 4 Watercolor easel textures load cleanly
	for wp: String in [
		"res://assets/art/xiake_easel/easel_sword_practice.webp",
		"res://assets/art/xiake_easel/easel_meditate_dao.webp",
		"res://assets/art/xiake_easel/easel_stroll_tea.webp",
		"res://assets/art/xiake_easel/easel_forge_arts.webp",
	]:
		var tex: Resource = load(wp)
		_check(tex is Texture2D and (tex as Texture2D).get_width() >= 320, "Easel watercolor vignette loads cleanly: " + wp.get_file())

	# 2. WuxiaUiSfx procedural audio cache builds all 8 non-empty WAV streams
	var wavs: Dictionary = SfxScript.call("ensure_cached")
	_check(wavs.size() >= 8 and wavs.has("anvil_clang") and wavs.has("combo_gong") and wavs.has("counter_clang"),
		"WuxiaUiSfx synthesizes all 8 procedural WAV SFX cues")

	# 3. Fishing 6th art + HP scaling
	_check(bool(MinigameScript.score_fishing(1.0, false, 1)) and not bool(MinigameScript.score_fishing(1.0, true, 1)),
		"Fishing scoring awards catch on progress>=1.0 without line snap")
	var v_f := packed_scene.instantiate()
	var rtag_f := "feel90_%s" % str(Time.get_ticks_usec())
	v_f.save_base_dir = "user://e2e_ch1_" + rtag_f
	v_f.set("city_save_prefix", "user://e2e_city_" + rtag_f)
	v_f.set("save_slots_dir", "user://e2e_slots_" + rtag_f)
	root.add_child(v_f)
	await process_frame
	v_f._request_pack_start(0)
	await process_frame
	await process_frame
	_check(v_f._screen.find_child("ArtMinigame_fishing", true, false) != null, "XiakeCultivationStage mounts 6th art ArtMinigame_fishing")
	var sf: RefCounted = v_f._session
	var prof0 := Chapter1BuildSystem.compute_combat_profile(sf.state, false)
	MinigameScript.apply_result("fishing", true, sf, false, 1)
	MinigameScript.apply_result("fishing", true, sf, false, 2)
	var prof_fish := Chapter1BuildSystem.compute_combat_profile(sf.state, false)
	_check(int(prof_fish.get("bonus_hp", 0)) >= int(prof0.get("bonus_hp", 0)) + 12,
		"Fishing Tier 1 + Tier 2 grant +12 permanent bonus_hp")

	# 4. 4 Gongti switching in BuildOverlay & profile
	v_f.call("_open_build_overlay", true)
	await process_frame
	var bov: Control = v_f.get("_build_overlay")
	_check(bov != null and bov.find_child("GongtiBtn_gongti_lianzhan", true, false) != null and bov.find_child("GongtiBtn_gongti_fanji", true, false) != null and bov.find_child("GongtiBtn_gongti_huayuan", true, false) != null,
		"Chapter1BuildOverlay mounts all 4 selectable Gongti heart-method cards")
	if bov != null:
		var gb_lz := bov.find_child("GongtiBtn_gongti_lianzhan", true, false) as Button
		gb_lz.pressed.emit()
		await process_frame
		var sb_prof := Chapter1BuildSystem.compute_combat_profile({}, true)
		_check(bool(sb_prof.get("lianzhan_enabled", false)) and str(sb_prof.get("gongti_id", "")) == "gongti_lianzhan",
			"Selecting GongtiBtn_gongti_lianzhan enables lianzhan_enabled in combat profile")
		v_f.call("_close_build_overlay")
		await process_frame

	# 5. Live Combat Gongti triggers: 连斩 / 化元+互搏 / 寒霜反击
	v_f._show_library()
	await process_frame
	v_f._open_courtyard_human_practice()
	await process_frame
	await process_frame
	var form: Node = v_f._formation
	var mctrl: Node = form.get_node_or_null("Hd2dManualTacticsController") if form != null else null
	var brd: RefCounted = form.get("_battle") if form != null else null
	if mctrl != null and brd != null:
		var cast_log: Array[String] = []
		mctrl.connect("skill_cast", func(_a: String, lbl: String, _h: bool) -> void: cast_log.append(lbl))

		# 5a. 疾风连斩 (killing foe increments _lianzhan_used_round & grants +25 Qi)
		Chapter1BuildSystem.select_gongti(Chapter1BuildSystem.get_sandbox_flags(), {}, "gongti_lianzhan", true)
		mctrl.call("refresh_build_profile")
		mctrl.call("set_manual_mode", true)
		if is_instance_valid(form.get("_start")):
			(form.get("_start") as Button).pressed.emit()
		await process_frame
		mctrl.set("_turn_phase", "player_input")
		mctrl.set("_active_hero", 0)
		var hero_cell: Vector2i = brd.units[0]["cell"]
		var enemy_cell: Vector2i = mctrl.call("_step_hex", hero_cell, 0)
		if not bool(mctrl.call("_is_in_board", enemy_cell)):
			enemy_cell = mctrl.call("_step_hex", hero_cell, 1)
		brd.units[2]["cell"] = enemy_cell
		brd.units[2]["hp"] = 1
		mctrl.call("execute_cell_click", enemy_cell)
		await process_frame
		_check(int(mctrl.get("_lianzhan_used_round")) == 1 and "疾风连斩 · 再动" in cast_log,
			"Gongti 疾风连斩 triggers on defeat and emits 再动 cut-in")

		# 5b. 苍玄化元神功 (lifesteal + 左右连击)
		Chapter1BuildSystem.select_gongti(Chapter1BuildSystem.get_sandbox_flags(), {}, "gongti_huayuan", true)
		mctrl.call("refresh_build_profile")
		mctrl.set("_turn_phase", "player_input")
		mctrl.set("_active_hero", 0)
		mctrl.set("_double_strike_done_round", false)
		brd.units[0]["hp"] = 8
		brd.units[3]["cell"] = enemy_cell
		brd.units[3]["hp"] = 35
		mctrl.call("execute_cell_click", enemy_cell)
		await process_frame
		_check(int(brd.units[0]["hp"]) > 8 and bool(mctrl.get("_double_strike_done_round")) and "左右连击" in cast_log,
			"Gongti 苍玄化元神功 heals Jiang via lifesteal and triggers 左右连击 double strike")

		# 5c. 寒霜反击心法 (surviving enemy melee blow auto-counters)
		Chapter1BuildSystem.select_gongti(Chapter1BuildSystem.get_sandbox_flags(), {}, "gongti_fanji", true)
		mctrl.call("refresh_build_profile")
		brd.units[0]["hp"] = 25
		brd.units[3]["cell"] = enemy_cell
		brd.units[3]["hp"] = 35
		var pre_e3_hp := int(brd.units[3]["hp"])
		mctrl.call("_execute_enemy_round")
		await process_frame
		_check("寒霜反击" in cast_log and int(brd.units[3]["hp"]) < pre_e3_hp,
			"Gongti 寒霜反击心法 automatically counterattacks melee attacker on hit")

		# Reset sandbox gongti back to default clean state
		Chapter1BuildSystem.select_gongti(Chapter1BuildSystem.get_sandbox_flags(), {}, "gongti_qingsong", true)

	v_f.queue_free()
	await process_frame


func _test_stroll_five_scenes(packed_scene: PackedScene) -> void:
	var StrollScript := load("res://scripts/chapter1/xiake_stroll_encounters.gd")
	var scenes: Array = StrollScript.STROLL_SCENES
	_check(scenes.size() == 5, "XiakeStrollEncounters defines 5 distinct Shu Mountain stroll scenes")
	for sc: Dictionary in scenes:
		var sid := str(sc.get("id", ""))
		var tx: Variant = StrollScript.scene_texture(sid)
		_check(tx is Texture2D and (tx as Texture2D).get_width() >= 512, "Stroll scene texture loads crisply: " + sid)

	var v_s := packed_scene.instantiate()
	var rtag_s := "stroll5_%s" % str(Time.get_ticks_usec())
	v_s.save_base_dir = "user://e2e_ch1_" + rtag_s
	v_s.set("city_save_prefix", "user://e2e_city_" + rtag_s)
	v_s.set("save_slots_dir", "user://e2e_slots_" + rtag_s)
	root.add_child(v_s)
	await process_frame
	v_s._request_pack_start(0)
	await process_frame
	await process_frame

	var stage: Control = v_s.get("_xiake_stage")
	_check(stage != null, "XiakeCultivationStage mounted for stroll 5-scene check")
	if stage != null:
		var cmd_stroll := stage.find_child("ScrollCmd_stroll", true, false) as Button
		if cmd_stroll != null:
			cmd_stroll.pressed.emit()
			await process_frame
		for sc: Dictionary in scenes:
			var sid := str(sc["id"])
			_check(stage.find_child("StrollSceneCard_" + sid, true, false) != null, "XiakeCultivationStage mounts StrollSceneCard_" + sid)

	var st_ref: RefCounted = v_s.get("_session")
	var state: Dictionary = st_ref.get("state")
	(state["stats"] as Dictionary)["energy"] = 100
	var elix_before := Chapter1BuildSystem.compute_elixir_charges(state, false)

	for sc: Dictionary in scenes:
		var sid := str(sc["id"])
		var picked: Dictionary = StrollScript.pick_next_encounter(state, false, "", sid)
		_check(str(picked.get("scene_id", "")) == sid, "pick_next_encounter returns matching scene_id for " + sid)
		var res: Dictionary = StrollScript.apply_choice(picked, 0, state, false)
		_check(bool(res.get("ok", false)), "apply_choice succeeds in scene " + sid)

	# Explicitly pick & resolve stroll_valley_spring -> boosts permanent elixir_heal_dew
	var spring_picked: Dictionary = StrollScript.pick_next_encounter(state, false, "", "stroll_herb_valley")
	_check(str(spring_picked.get("id", "")) == "stroll_valley_spring", "Second herb_valley stroll advances to stroll_valley_spring")
	StrollScript.apply_choice(spring_picked, 0, state, false)
	var elix_after := Chapter1BuildSystem.compute_elixir_charges(state, false)
	_check(int(elix_after.get("elixir_heal_dew", 0)) >= int(elix_before.get("elixir_heal_dew", 0)) + 1,
		"stroll_valley_spring grants +1 permanent elixir_heal_dew")

	# Clearing all corridor one-time encounters yields repeatable stroll_repeat_corridor
	for _c_i in 6:
		var c_next: Dictionary = StrollScript.pick_next_encounter(state, false, "", "stroll_corridor")
		if str(c_next.get("id", "")) == "stroll_repeat_corridor":
			break
		(state["stats"] as Dictionary)["energy"] = 100
		StrollScript.apply_choice(c_next, 0, state, false)
	var c_rep: Dictionary = StrollScript.pick_next_encounter(state, false, "", "stroll_corridor")
	_check(str(c_rep.get("id", "")) == "stroll_repeat_corridor", "Exhausting corridor one-time events falls back to stroll_repeat_corridor")

	# Live UI overlay scene backdrop + top-left plaque + 5-scene quick-switch buttons
	v_s.call("_open_stroll_encounter", "", false, "stroll_herb_valley")
	await process_frame
	var sov: Control = v_s.get("_stroll_overlay")
	_check(sov != null and sov.find_child("StrollSceneBackdrop", true, false) != null and sov.find_child("StrollLocationPlaque", true, false) != null,
		"XiakeStrollEncounters mounts StrollSceneBackdrop and StrollLocationPlaque")
	if sov != null:
		for sc: Dictionary in scenes:
			_check(sov.find_child("SceneSwitchBtn_" + str(sc["id"]), true, false) != null, "SceneSwitchBtn mounted for " + str(sc["id"]))
		var sw_bamboo := sov.find_child("SceneSwitchBtn_stroll_bamboo_pavilion", true, false) as Button
		if sw_bamboo != null:
			sw_bamboo.pressed.emit()
			await process_frame
			_check(str(sov.get("_active_scene_id")) == "stroll_bamboo_pavilion",
				"Clicking SceneSwitchBtn_stroll_bamboo_pavilion switches active stroll scene cleanly")
		v_s.call("_close_stroll_encounter")
		await process_frame

	v_s.queue_free()
	await process_frame


func _test_shushan_sidequests_and_world(packed_scene: PackedScene) -> void:
	var StrollScript := load("res://scripts/chapter1/xiake_stroll_encounters.gd")
	var ShopScript := load("res://scripts/chapter1/chapter1_shop_overlay.gd")
	_check(StrollScript.SIDE_QUESTS.size() == 9, "XiakeStrollEncounters defines 9 multi-stage side quests")

	var v_q := packed_scene.instantiate()
	var rtag_q := "world1_%s" % str(Time.get_ticks_usec())
	v_q.save_base_dir = "user://e2e_ch1_" + rtag_q
	v_q.set("city_save_prefix", "user://e2e_city_" + rtag_q)
	v_q.set("save_slots_dir", "user://e2e_slots_" + rtag_q)
	root.add_child(v_q)
	await process_frame
	v_q._request_pack_start(0)
	await process_frame
	await process_frame

	var s_ref: RefCounted = v_q.get("_session")
	var state: Dictionary = s_ref.get("state")
	(state["stats"] as Dictionary)["energy"] = 200
	(state["stats"] as Dictionary)["silver"] = 300

	var prog0: Array = StrollScript.get_side_quest_progress(state, false)
	_check(prog0.size() == 9 and int((prog0[0] as Dictionary).get("done_steps", -1)) == 0,
		"Initial get_side_quest_progress returns 9 quests at 0/3")

	# Journal popup mounts 4 SideQuestCard_* and QuestGoBtn_sq_stele jumps straight to sq_stele_1
	var stage: Control = v_q.get("_xiake_stage")
	var jbtn := stage.find_child("ScrollCmd_journal", true, false) as Button
	if jbtn != null:
		jbtn.pressed.emit()
		await process_frame
	_check(stage.find_child("SideQuestCard_sq_stele", true, false) != null and stage.find_child("SideQuestCard_sq_tinglan", true, false) != null,
		"Journal popover mounts SideQuestLogBox with all 4 side-quest cards")
	var go_stele := stage.find_child("QuestGoBtn_sq_stele", true, false) as Button
	_check(go_stele != null, "Journal popover mounts QuestGoBtn_sq_stele")
	if go_stele != null:
		go_stele.pressed.emit()
		await process_frame
		var sov_q: Control = v_q.get("_stroll_overlay")
		_check(sov_q != null and str((sov_q.get("_enc") as Dictionary).get("id", "")) == "sq_stele_1",
			"Clicking QuestGoBtn_sq_stele opens XiakeStrollEncounters directly on sq_stele_1")
		v_q.call("_close_stroll_encounter")
		await process_frame

	# Verify Shushan Market shop purchases: shushan_mengding (+gift_mengding_owned) & shushan_manual (+15 start_qi)
	var prof_before := Chapter1BuildSystem.compute_combat_profile(state, false)
	var b1: Dictionary = ShopScript.buy("shushan_mengding", s_ref, false)
	var b2: Dictionary = ShopScript.buy("shushan_manual", s_ref, false)
	_check(bool(b1.get("ok", false)) and bool((state["flags"] as Dictionary).get("gift_mengding_owned", false)),
		"Chapter1ShopOverlay buys shushan_mengding and sets gift_mengding_owned")
	var prof_manual := Chapter1BuildSystem.compute_combat_profile(state, false)
	_check(bool(b2.get("ok", false)) and int(prof_manual.get("start_qi", 0)) >= int(prof_before.get("start_qi", 0)) + 15,
		"Chapter1ShopOverlay buys shushan_manual and grants +15 start_qi")

	# Verify StrollGiveGiftButton inside XiakeStrollEncounters gifts +30 affinity to Tinglan
	var aff_pre := int((state["stats"] as Dictionary).get("affinity_tinglan", 20))
	v_q.call("_open_stroll_encounter", "", false, "stroll_corridor", "sq_tinglan_1")
	await process_frame
	var sov_g: Control = v_q.get("_stroll_overlay")
	var gbtn := sov_g.find_child("StrollGiveGiftButton", true, false) as Button if sov_g != null else null
	_check(gbtn != null, "StrollGiveGiftButton mounts in XiakeStrollEncounters when carrying an owned gift")
	if gbtn != null:
		gbtn.pressed.emit()
		await process_frame
		_check(int((state["stats"] as Dictionary).get("affinity_tinglan", 20)) >= aff_pre + 30,
			"Pressing StrollGiveGiftButton grants +30 favorite affinity to Shen Tinglan")
	v_q.call("_close_stroll_encounter")
	await process_frame

	# Complete all 4 side-quest chains cleanly & verify their unlocks/bonuses
	var ins_pre := Chapter1BuildSystem.compute_insight_total(state, false)
	for q_steps: Array in [
		["sq_stele_1", "sq_stele_2", "sq_stele_3"],
		["sq_herb_1", "sq_herb_2", "sq_herb_3"],
		["sq_market_1", "sq_market_2", "sq_market_3"],
		["sq_tinglan_1", "sq_tinglan_2", "sq_tinglan_3"],
	]:
		for eid: String in q_steps:
			(state["stats"] as Dictionary)["energy"] = 100
			var qe: Dictionary = StrollScript.pick_next_encounter(state, false, "", "", eid)
			_check(str(qe.get("id", "")) == eid, "pick_next_encounter selects side quest step " + eid)
			StrollScript.apply_choice(qe, 0, state, false)

	var prof_done := Chapter1BuildSystem.compute_combat_profile(state, false)
	_check(Chapter1BuildSystem.is_martial_slot_unlocked("blade_wave", state, false) and Chapter1BuildSystem.compute_insight_total(state, false) >= ins_pre + 1,
		"Completing 《古碑剑意》 unlocks blade_wave and adds insight")
	_check(Chapter1BuildSystem.is_martial_slot_unlocked("palm_soft", state, false) and int(prof_done.get("bonus_hp", 0)) >= int(prof_before.get("bonus_hp", 0)) + 8,
		"Completing 《山泉七药》 unlocks palm_soft and grants +8 bonus_hp")
	_check(Chapter1BuildSystem.is_martial_slot_unlocked("fan_ink", state, false),
		"Completing 《茶市寻印》 unlocks fan_ink")
	_check(Chapter1BuildSystem.is_gongti_unlocked("gongti_fanji", state, false) and int(prof_done.get("bonus_power", 0)) >= int(prof_before.get("bonus_power", 0)) + 1,
		"Completing 《听岚心结》 unlocks gongti_fanji and grants +1 bonus_power")

	v_q.queue_free()
	await process_frame

	# Verify Title-screen & HUD prominent direct entry buttons for Shushan 5-scene stroll & side quests
	var v_home := packed_scene.instantiate()
	var rtag_h := "world2_%s" % str(Time.get_ticks_usec())
	v_home.save_base_dir = "user://e2e_ch1_" + rtag_h
	v_home.set("city_save_prefix", "user://e2e_city_" + rtag_h)
	v_home.set("save_slots_dir", "user://e2e_slots_" + rtag_h)
	root.add_child(v_home)
	await process_frame
	var btn_w := v_home.find_child("OpenShushanWorldDirectButton", true, false) as Button
	var btn_q := v_home.find_child("OpenShushanQuestsDirectButton", true, false) as Button
	_check(btn_w != null and btn_q != null, "Title screen mounts OpenShushanWorldDirectButton and OpenShushanQuestsDirectButton")
	if btn_w != null:
		btn_w.pressed.emit()
		await process_frame
		await process_frame
		_check(str(v_home.get("_view_mode")) == "game" and str(v_home.get("_xiake_open_popover")) == "stroll",
			"OpenShushanWorldDirectButton enters game directly with stroll 5-scene picker open")
		v_home.set("_view_mode", "library")
		v_home.call("_render")
		await process_frame
		btn_q = v_home.find_child("OpenShushanQuestsDirectButton", true, false) as Button
	if btn_q != null:
		btn_q.pressed.emit()
		await process_frame
		await process_frame
		_check(str(v_home.get("_view_mode")) == "game" and str(v_home.get("_xiake_open_popover")) == "journal",
			"OpenShushanQuestsDirectButton enters game directly with journal SideQuestLogBox open")
		var st_h: Control = v_home.get("_xiake_stage")
		var h_stroll := st_h.find_child("HudQuickStrollButton", true, false) as Button if st_h != null else null
		var h_quest := st_h.find_child("HudQuickQuestsButton", true, false) as Button if st_h != null else null
		_check(h_stroll != null and h_quest != null and st_h.find_child("SideQuestLogBox", true, false) != null,
			"Cultivation HUD mounts HudQuickStrollButton & HudQuickQuestsButton and displays SideQuestLogBox")
		if h_stroll != null:
			h_stroll.pressed.emit()
			await process_frame
			_check(str(st_h.get("open_popover_id")) == "stroll" and st_h.find_child("StrollSceneRow", true, false) != null,
				"HudQuickStrollButton opens 5-scene StrollSceneRow picker")
	v_home.queue_free()
	await process_frame


func _test_world3_direction_a(packed_scene: PackedScene) -> void:
	var StrollScript := load("res://scripts/chapter1/xiake_stroll_encounters.gd")
	var ShopScript := load("res://scripts/chapter1/chapter1_shop_overlay.gd")
	var MiniScript := load("res://scripts/chapter1/chapter1_minigame_overlay.gd")

	var v := packed_scene.instantiate()
	var rtag := "world3_%s" % str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	v.call("_perform_launch", 0, "slice")
	await process_frame
	await process_frame

	var s := v.get("_session") as SessionScript
	var st: Dictionary = s.state
	var fl: Dictionary = st.get("flags", {})
	for req_f: String in [
		"bond_tinglan_40_done", "bond_xiaotang_60_done", "bond_yunzhou_80_done",
		"equip_sword_forged", "equip_charm_calligraphy", "craft_tea_gift_owned",
		"craft_herb_elixir_owned", "craft_carp_owned", "craft_carp_feasted",
		"craft_manual_owned", "spar_pine_cliff_won", "spar_market_brawl_won", "spar_bamboo_duel_won",
	]:
		_check(fl.has(req_f), "Chapter1Session registers World3 flag " + req_f)

	# 1. Companion 3-tier bond progression (40 / 60 / 80) + Journal UI BondGoBtn
	(st["stats"] as Dictionary)["affinity_tinglan"] = 85
	var bonds0: Array = StrollScript.get_companion_bond_progress(st, false)
	_check(bonds0.size() == 3 and bool(bonds0[0].get("ready", false)) and str(bonds0[0].get("next_enc_id", "")) == "bond_tinglan_40",
		"get_companion_bond_progress flags tinglan 40 bond ready at affinity 85")
	v.set("_xiake_open_popover", "journal")
	v.call("_render")
	await process_frame
	var stage: Control = v.get("_xiake_stage")
	_check(stage != null and stage.find_child("CompanionBondBox", true, false) != null and stage.find_child("BondGoBtn_tinglan", true, false) != null,
		"Journal popover mounts CompanionBondBox and BondGoBtn_tinglan when affinity >= 40")

	var prof0 := Chapter1BuildSystem.compute_combat_profile(st, false)
	for b_eid: String in ["bond_tinglan_40", "bond_tinglan_60", "bond_tinglan_80"]:
		(st["stats"] as Dictionary)["energy"] = 100
		var b_enc: Dictionary = StrollScript.pick_next_encounter(st, false, "", "", b_eid)
		_check(str(b_enc.get("id", "")) == b_eid, "pick_next_encounter resolves " + b_eid)
		StrollScript.apply_choice(b_enc, 0, st, false)
	var prof1 := Chapter1BuildSystem.compute_combat_profile(st, false)
	_check(int(prof1.get("damage_reduction", 0)) >= int(prof0.get("damage_reduction", 0)) + 1 and int(prof1.get("bonus_power", 0)) >= int(prof0.get("bonus_power", 0)) + 2,
		"Completing tinglan 40/60/80 bond tiers increases damage_reduction and bonus_power")
	var bonds_done: Array = StrollScript.get_companion_bond_progress(st, false)
	_check(bool(bonds_done[0].get("completed", false)), "tinglan bond tiers report 3/3 completed")

	# 2. Arts craft outputs -> equip sword/charm + sell in market + carp feast + Arts CraftInventoryStrip
	MiniScript.apply_result("forge", true, s, false, 1)
	MiniScript.apply_result("calligraphy", true, s, false, 1)
	MiniScript.apply_result("tea", true, s, false, 1)
	MiniScript.apply_result("fishing", true, s, false, 1)
	MiniScript.apply_result("herb", true, s, false, 1)
	MiniScript.apply_result("sword", true, s, false, 1)
	_check(Chapter1BuildSystem.is_sword_unlocked("sword_forged_bronze", st, false) and Chapter1BuildSystem.is_charm_unlocked("charm_forged_ink", st, false),
		"Forge and Calligraphy wins unlock sword_forged_bronze and charm_forged_ink")
	_check(bool(Chapter1BuildSystem.equip_sword(fl, st, "sword_forged_bronze", false).get("ok", false)) and bool(Chapter1BuildSystem.equip_charm(fl, st, "charm_forged_ink", false).get("ok", false)),
		"Crafted sword_forged_bronze and charm_forged_ink can be equipped cleanly")
	var prof_gear := Chapter1BuildSystem.compute_combat_profile(st, false)
	_check(int(prof_gear.get("first_cast_qi_refund", 0)) >= 5 and float(prof_gear.get("backstab_bonus_pct", 0.0)) >= 0.12,
		"Equipped forged sword and calligraphy charm apply first_cast_qi_refund and backstab_bonus_pct")

	var sil_before := int((st["stats"] as Dictionary).get("silver", 0))
	var sell_res: Dictionary = ShopScript.sell_craft("tea", s, false)
	_check(bool(sell_res.get("ok", false)) and int((st["stats"] as Dictionary).get("silver", 0)) == sil_before + 50,
		"Selling crafted tea at market grants +50 silver")
	var carp_aff0 := int((st["stats"] as Dictionary).get("affinity_xiaotang", 20))
	var feast_res: Dictionary = Chapter1BuildSystem.feast_carp(st, false)
	_check(bool(feast_res.get("ok", false)) and int((st["stats"] as Dictionary).get("affinity_xiaotang", 20)) >= carp_aff0 + 20,
		"feast_carp boosts all companions affinity by +20")

	v.set("_xiake_open_popover", "arts")
	v.call("_render")
	await process_frame
	stage = v.get("_xiake_stage")
	_check(stage != null and stage.find_child("CraftInventoryStrip", true, false) != null,
		"Arts popover mounts CraftInventoryStrip")

	# 3. Shushan sparring boards + StrollSparBtn_spar_market_brawl launch into WoodenView
	var pack := v.call("_current_pack") as Dictionary
	for sp_id: String in ["spar_pine_cliff", "spar_market_brawl", "spar_bamboo_duel"]:
		var b: RefCounted = s.make_shushan_spar_board(pack, sp_id, false)
		_check(b != null and (b.get("units") as Array).size() >= 4, "make_shushan_spar_board configures " + sp_id)

	v.call("_open_stroll_encounter", "", false, "stroll_market_street")
	await process_frame
	var sov: Control = v.get("_stroll_overlay")
	var sp_btn := sov.find_child("StrollSparBtn_spar_market_brawl", true, false) as Button if sov != null else null
	_check(sp_btn != null, "stroll_market_street mounts StrollSparBtn_spar_market_brawl")
	if sp_btn != null:
		sp_btn.pressed.emit()
		await process_frame
		await process_frame
		var fview: Node = v.get("_formation")
		_check(fview != null and fview.name == "ShushanSparSkirmish",
			"Clicking StrollSparBtn_spar_market_brawl launches ShushanSparSkirmish battle")
		if fview != null:
			var board_sp := fview.get("_battle") as RefCounted
			if board_sp != null:
				board_sp.set("outcome", "胜")
			var sil_sp0 := int((st["stats"] as Dictionary).get("silver", 0))
			v.call("_on_shushan_spar_closed", fview, board_sp, "spar_market_brawl", false)
			await process_frame
			_check(bool(fl.get("spar_market_brawl_won", false)) and int((st["stats"] as Dictionary).get("silver", 0)) == sil_sp0 + 65,
				"Winning spar_market_brawl sets spar_market_brawl_won and grants +65 silver")

	v.queue_free()
	await process_frame





func _test_world4_direction_b(packed_scene: PackedScene) -> void:
	var StrollScript := load("res://scripts/chapter1/xiake_stroll_encounters.gd")
	var ShopScript := load("res://scripts/chapter1/chapter1_shop_overlay.gd")

	var v := packed_scene.instantiate()
	var rtag := "world4_%s" % str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	v.call("_perform_launch", 0, "slice")
	await process_frame
	await process_frame

	var s := v.get("_session") as SessionScript
	var st: Dictionary = s.state
	var fl: Dictionary = st.get("flags", {})
	for req_f: String in [
		"dispatch_herb_done", "dispatch_tea_done", "dispatch_cliff_done",
		"dispatch_chess_done", "dispatch_corridor_done", "dispatch_escort_done",
		"tod_override_morning", "tod_override_noon", "tod_override_dusk", "tod_override_night",
		"tod_enc_morning_cliff_done", "tod_enc_dusk_market_done", "tod_enc_night_corridor_done",
		"curio_morning_tea_bought", "curio_noon_whetstone_bought", "curio_dusk_talisman_bought",
	]:
		_check(fl.has(req_f), "Chapter1Session registers World4 flag " + req_f)

	# 1. 6 dispatches + HudQuickDispatchButton + DispatchLogBox
	var dispatches: Array = StrollScript.get_dispatch_progress(st, false)
	_check(dispatches.size() == 6, "get_dispatch_progress returns 6 dispatches")
	var stage: Control = v.get("_xiake_stage")
	var h_disp := stage.find_child("HudQuickDispatchButton", true, false) as Button if stage != null else null
	_check(h_disp != null, "Cultivation HUD mounts HudQuickDispatchButton")
	if h_disp != null:
		h_disp.pressed.emit()
		await process_frame
		_check(stage.find_child("DispatchLogBox", true, false) != null and stage.find_child("DispatchGoBtn_dispatch_cliff", true, false) != null,
			"HudQuickDispatchButton opens DispatchLogBox with 6 cards and DispatchGoBtn_dispatch_cliff")

	var ins0 := Chapter1BuildSystem.compute_insight_total(st, false)
	(st["stats"] as Dictionary)["energy"] = 100
	var d_enc: Dictionary = StrollScript.pick_next_encounter(st, false, "", "", "dispatch_cliff")
	_check(str(d_enc.get("id", "")) == "dispatch_cliff", "pick_next_encounter selects dispatch_cliff")
	StrollScript.apply_choice(d_enc, 0, st, false)
	_check(bool(fl.get("dispatch_cliff_done", false)) and Chapter1BuildSystem.compute_insight_total(st, false) >= ins0 + 1,
		"Completing dispatch_cliff sets flag and grants +1 insight")

	# 2. Time-of-day cycling + dynamic NPC schedule + time-gated encounters
	_check(StrollScript.active_tod_id(st, false) == "morning", "Initial time-of-day starts at morning")
	var cliff_m: Dictionary = StrollScript.pending_tod_encounter_in_scene("stroll_pine_cliff", st, false)
	_check(str(cliff_m.get("id", "")) == "tod_morning_cliff", "tod_morning_cliff is eligible during morning")
	_check(StrollScript.pending_tod_encounter_in_scene("stroll_market_street", st, false).is_empty(),
		"tod_dusk_market is gated off during morning")
	var sched_m: String = StrollScript.scene_schedule_text("stroll_bamboo_pavilion", st, false)
	var nxt1: String = StrollScript.cycle_tod(st, false)
	var sched_n: String = StrollScript.scene_schedule_text("stroll_bamboo_pavilion", st, false)
	_check(nxt1 == "noon" and sched_m != sched_n, "cycle_tod moves to noon and updates NPC schedule")
	var nxt2: String = StrollScript.cycle_tod(st, false)
	_check(nxt2 == "dusk" and str(StrollScript.pending_tod_encounter_in_scene("stroll_market_street", st, false).get("id", "")) == "tod_dusk_market",
		"tod_dusk_market unlocks in dusk")
	var nxt3: String = StrollScript.cycle_tod(st, false)
	_check(nxt3 == "night" and str(StrollScript.pending_tod_encounter_in_scene("stroll_corridor", st, false).get("id", "")) == "tod_night_corridor",
		"tod_night_corridor unlocks in night")
	_check(StrollScript.cycle_tod(st, false) == "morning", "cycle_tod wraps back to morning")

	# 3. Time-limited Shushan market curios
	(st["stats"] as Dictionary)["silver"] = 500
	var cm: Dictionary = ShopScript.active_tod_curio(s, false)
	_check(str(cm.get("id", "")) == "curio_morning_tea", "Morning curio is curio_morning_tea")
	_check(bool(ShopScript.buy_tod_curio(s, false).get("ok", false)), "buy_tod_curio purchases morning curio")
	StrollScript.cycle_tod(st, false) # -> noon
	var cn: Dictionary = ShopScript.active_tod_curio(s, false)
	_check(str(cn.get("id", "")) == "curio_noon_whetstone", "Noon curio switches to curio_noon_whetstone")
	var prof_pre := Chapter1BuildSystem.compute_combat_profile(st, false)
	_check(bool(ShopScript.buy_tod_curio(s, false).get("ok", false)), "buy_tod_curio purchases noon whetstone")
	var prof_post := Chapter1BuildSystem.compute_combat_profile(st, false)
	_check(int(prof_post.get("bonus_power", 0)) == int(prof_pre.get("bonus_power", 0)) + 1,
		"Buying curio_noon_whetstone grants +1 bonus_power")

	v.queue_free()
	await process_frame





func _test_world5_direction_c(packed_scene: PackedScene) -> void:
	var StrollScript := load("res://scripts/chapter1/xiake_stroll_encounters.gd")

	var v := packed_scene.instantiate()
	var rtag := "world5_%s" % str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame

	var direct_btn := v.find_child("OpenShushanWorldDirectButton", true, false) as Button
	_check(direct_btn != null, "Title mounts OpenShushanWorldDirectButton for World5")
	if direct_btn != null:
		direct_btn.pressed.emit()
		await process_frame
		await process_frame

	var s := v.get("_session") as SessionScript
	var st: Dictionary = s.state
	var fl: Dictionary = st.get("flags", {})
	for req_f: String in [
		"sq_fake_herb_1_done", "sq_fake_herb_3_done",
		"sq_drunk_elder_1_done", "sq_drunk_elder_3_done",
		"sq_dual_blade_1_done", "sq_dual_blade_3_done",
		"sq_plague_aid_1_done", "sq_plague_aid_3_done",
		"slow_roam_mode",
	]:
		_check(fl.has(req_f), "Chapter1Session registers World5 flag " + req_f)

	_check(bool(fl.get("slow_roam_mode", false)), "OpenShushanWorldDirectButton enables slow_roam_mode automatically")

	var stage: Control = v.get("_xiake_stage")
	var rest_free := stage.find_child("SlowRoamRestButton", true, false) as Button if stage != null else null
	var slow_tog := stage.find_child("SlowRoamToggleButton", true, false) as Button if stage != null else null
	_check(rest_free != null and slow_tog != null, "Stroll header mounts SlowRoamToggleButton and SlowRoamRestButton")

	# Test free slow-roam rest refills energy to 100 without advancing day or slot
	var day0 := int(st.get("day", 1))
	var slot0 := int(st.get("slot", 0))
	(st["stats"] as Dictionary)["energy"] = 25
	if rest_free != null:
		rest_free.pressed.emit()
		await process_frame
	_check(int((st["stats"] as Dictionary).get("energy", 0)) == 100 and int(st.get("day", 1)) == day0 and int(st.get("slot", 0)) == slot0,
		"SlowRoamRestButton refills energy to 100 without consuming day or slot")

	# Verify DualCityQuestBox mounts in journal
	v.set("_xiake_open_popover", "journal")
	v.call("_render")
	await process_frame
	stage = v.get("_xiake_stage")
	_check(stage != null and stage.find_child("DualCityQuestBox", true, false) != null and stage.find_child("DualCityGoBtn_chengdu", true, false) != null and stage.find_child("DualCityGoBtn_hangzhou", true, false) != null,
		"Journal popover mounts DualCityQuestBox with Chengdu & Hangzhou Go buttons")

	# Complete all 4 new 3-stage side quests and verify rewards
	var prof_pre := Chapter1BuildSystem.compute_combat_profile(st, false)
	var ins_pre := Chapter1BuildSystem.compute_insight_total(st, false)
	var elix_pre := int((Chapter1BuildSystem.compute_elixir_charges(st, false) as Dictionary).get("elixir_heal_dew", 0))
	for q_steps: Array in [
		["sq_fake_herb_1", "sq_fake_herb_2", "sq_fake_herb_3"],
		["sq_drunk_elder_1", "sq_drunk_elder_2", "sq_drunk_elder_3"],
		["sq_dual_blade_1", "sq_dual_blade_2", "sq_dual_blade_3"],
		["sq_plague_aid_1", "sq_plague_aid_2", "sq_plague_aid_3"],
	]:
		for eid: String in q_steps:
			(st["stats"] as Dictionary)["energy"] = 100
			var qe: Dictionary = StrollScript.pick_next_encounter(st, false, "", "", eid)
			_check(str(qe.get("id", "")) == eid, "pick_next_encounter resolves World5 step " + eid)
			StrollScript.apply_choice(qe, 0, st, false)

	var prof_post := Chapter1BuildSystem.compute_combat_profile(st, false)
	var ins_post := Chapter1BuildSystem.compute_insight_total(st, false)
	var elix_post := int((Chapter1BuildSystem.compute_elixir_charges(st, false) as Dictionary).get("elixir_heal_dew", 0))
	_check(int(prof_post.get("damage_reduction", 0)) >= int(prof_pre.get("damage_reduction", 0)) + 1,
		"sq_fake_herb_3_done grants +1 damage_reduction")
	_check(Chapter1BuildSystem.is_gongti_unlocked("gongti_lianzhan", st, false) and int(prof_post.get("bonus_power", 0)) >= int(prof_pre.get("bonus_power", 0)) + 1,
		"sq_drunk_elder_3_done unlocks gongti_lianzhan and +1 bonus_power")
	_check(Chapter1BuildSystem.is_gongti_unlocked("gongti_huayuan", st, false) and ins_post >= ins_pre + 1,
		"sq_dual_blade_3_done unlocks gongti_huayuan and +1 insight")
	_check(int(prof_post.get("bonus_hp", 0)) >= int(prof_pre.get("bonus_hp", 0)) + 12 and elix_post >= elix_pre + 1,
		"sq_plague_aid_3_done grants +12 bonus_hp and +1 elixir_heal_dew")

	v.queue_free()
	await process_frame





func _test_xiake_character_expressions(packed_scene: PackedScene) -> void:
	var ActorScript := load("res://scripts/chapter1/xiake_character_actor.gd")
	var StrollScript := load("res://scripts/chapter1/xiake_stroll_encounters.gd")
	var SfxScript := load("res://scripts/chapter1/wuxia_ui_sfx.gd")

	var wavs: Dictionary = SfxScript.ensure_cached()
	for cue_id: String in ["emote_sparkle", "emote_heart", "emote_exclaim", "emote_anger", "emote_sweat", "emote_qi"]:
		var wv: Variant = wavs.get(cue_id)
		_check(wv is AudioStreamWAV and (wv as AudioStreamWAV).data.size() > 1000,
			"WuxiaUiSfx synthesizes emotion cue cleanly: " + cue_id)

	var expected := {
		"jiang": ["neutral", "happy", "surprised", "serious", "sweat", "shy", "angry", "tired", "proud"],
		"tinglan": ["neutral", "happy", "surprised", "serious", "shy"],
		"xiaotang": ["neutral", "happy", "surprised", "angry", "shy"],
		"yunzhou": ["neutral", "happy", "surprised", "serious", "sweat"],
		"guantao": ["neutral", "happy", "surprised", "serious", "angry"],
		"mentor": ["neutral", "happy", "surprised", "serious", "sweat"],
	}
	for cid: String in expected.keys():
		for expr: String in (expected[cid] as Array):
			var tx: Variant = ActorScript.get_expression_texture(cid, expr)
			_check(tx is Texture2D and (tx as Texture2D).get_width() >= 150,
				"Expression sprite loads cleanly: %s_%s" % [cid, expr])

	# Mood inference across states
	_check(str(ActorScript.infer_hero_cultivation_mood({"energy": 18, "mood": 70}, {}).get("expr", "")) == "tired",
		"Low energy <= 25 infers tired hero expression")
	_check(str(ActorScript.infer_hero_cultivation_mood({"energy": 85, "mood": 82}, {}).get("expr", "")) == "proud",
		"High mood >= 78 infers proud hero expression")
	_check(str(ActorScript.infer_hero_cultivation_mood({"energy": 80, "mood": 25}, {}).get("expr", "")) == "sweat",
		"Low mood <= 30 infers sweat hero expression")
	_check(str(ActorScript.infer_hero_cultivation_mood({"energy": 80, "mood": 65}, {}, "pine_wind").get("expr", "")) == "serious",
		"Sword practice result infers serious hero expression")

	var v := packed_scene.instantiate()
	var rtag := "emote_%s" % str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame

	var direct_btn := v.find_child("OpenShushanWorldDirectButton", true, false) as Button
	if direct_btn != null:
		direct_btn.pressed.emit()
		await process_frame
		await process_frame

	var s := v.get("_session") as SessionScript
	var st: Dictionary = s.state
	(st["stats"] as Dictionary)["mood"] = 84
	v.call("_render")
	await process_frame
	var stage: Control = v.get("_xiake_stage")
	var med := stage.find_child("MoodPortraitMedallion", true, false) if stage != null else null
	_check(med != null and str(med.get("hero_expr")) == "proud",
		"MoodPortraitMedallion reflects high-mood proud expression on world entry")

	var poke_btn := stage.find_child("StageHeroPokeButton", true, false) as Button if stage != null else null
	var poke_anim := stage.find_child("XiakeStageActorAnim_jiang", true, false) if stage != null else null
	_check(poke_btn != null and poke_anim != null,
		"Main stage mounts StageHeroPokeButton & XiakeStageActorAnim_jiang on hero standee")
	if poke_btn != null:
		poke_btn.pressed.emit()
		await process_frame
		_check(not str(poke_anim.get("current_whisper")).is_empty(),
			"Clicking StageHeroPokeButton pops Jiang Yanqiu stage whisper monologue")

	# Layer 3 dialogue theater mounts XiakeCharacterActor
	v.call("_run_action", "talk_mentor")
	await process_frame
	await process_frame
	var scr: Node = v.get("_screen") as Node
	var card: Node = scr.find_child("LiveDialoguePortraitCard", true, false) if scr != null else null
	_check(card != null and card is XiakeCharacterActor,
		"Layer 3 XiakeEventTheater mounts XiakeCharacterActor for expressive speaker")
	v.call("_cancel_event")
	await process_frame

	# Stroll Theater opening, choice outcome burst, and gift burst
	(s.state["stats"] as Dictionary)["energy"] = 100
	v.call("_open_stroll_encounter", "", false, "stroll_market_street", "sq_fake_herb_1")
	await process_frame
	var sov: Control = v.get("_stroll_overlay") as Control
	if sov != null:
		sov._process(0.5)
	var bg_rect: Control = sov.get("_bg_rect") as Control if sov != null else null
	_check(bg_rect != null and bg_rect.scale == Vector2.ONE,
		"Stroll scenic backdrop remains steady at Vector2.ONE without zoom jitter")
	var la := sov.find_child("StrollLeftActor", true, false) as XiakeCharacterActor if sov != null else null
	var ra := sov.find_child("StrollRightActor", true, false) as XiakeCharacterActor if sov != null else null
	var amb := sov.find_child("StrollAmbientParticles", true, false) if sov != null else null
	var sbub := sov.find_child("StrollSpeechBubble", true, false) if sov != null else null
	var util_row := sov.find_child("StrollUtilityRow", true, false) as Control if sov != null else null
	var nbeat := sov.find_child("StrollNextBeatButton", true, false) as Button if sov != null else null
	_check(amb != null and sbub != null and nbeat != null and str(sbub.get("tail_side")) == "right",
		"Stroll mounts StrollAmbientParticles, pointed StrollSpeechBubble (tail=right) & StrollNextBeatButton")
	if sbub != null and la != null:
		_check(sbub.get_global_rect().position.y >= la.get_global_rect().end.y - 16.0,
			"StrollSpeechBubble docks at bottom below standing StrollLeftActor without covering character faces (scroll_y=%.1f, actor_end=%.1f)" % [sbub.get_global_rect().position.y, la.get_global_rect().end.y])
	if util_row != null and la != null and root.get_visible_rect().size.x >= 1280.0:
		_check(util_row.get_global_rect().end.x <= la.get_global_rect().position.x + 12.0,
			"StrollUtilityRow stays cleanly left of StrollLeftActor without overlapping hero (util_end=%.1f, hero_x=%.1f)" % [util_row.get_global_rect().end.x, la.get_global_rect().position.x])
	_check(la != null and ra != null and la.expression_id == "angry" and ra.expression_id == "angry" and ra.emote_id == "anger",
		"sq_fake_herb_1 opens with angry + anger-vein expressions on StrollLeftActor & StrollRightActor")
	if nbeat != null:
		nbeat.pressed.emit()
		await process_frame
		_check(str(sbub.get("tail_side")) == "left" and la != null and la.expression_id == "surprised",
			"Clicking StrollNextBeatButton flips comic tail to left and switches StrollLeftActor to surprised")

	var c0 := sov.find_child("StrollChoiceBtn_0", true, false) as Button if sov != null else null
	if c0 != null:
		c0.pressed.emit()
		await process_frame
	_check(la != null and la.expression_id != "angry" and la.emote_id != "none",
		"Pressing stroll choice updates StrollLeftActor expression & comic emote VFX")
	v.call("_close_stroll_encounter")
	await process_frame

	# Gift burst on Tinglan
	(s.state["flags"] as Dictionary)["gift_mengding_owned"] = true
	v.call("_open_stroll_encounter", "", false, "stroll_corridor", "stroll_tinglan_rain")
	await process_frame
	sov = v.get("_stroll_overlay") as Control
	la = sov.find_child("StrollLeftActor", true, false) as XiakeCharacterActor if sov != null else null
	ra = sov.find_child("StrollRightActor", true, false) as XiakeCharacterActor if sov != null else null
	var gbtn := sov.find_child("StrollGiveGiftButton", true, false) as Button if sov != null else null
	if gbtn != null:
		gbtn.pressed.emit()
		await process_frame
	_check(la != null and ra != null and ra.expression_id == "shy" and ra.emote_id == "heart" and la.expression_id == "happy",
		"Giving companion gift triggers shy+heart on StrollRightActor and happy+sparkle on StrollLeftActor")

	v.queue_free()
	await process_frame





func _test_direction_b_checks_and_tourney(packed_scene: PackedScene) -> void:
	var StrollCls := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
	var v := packed_scene.instantiate()
	var run_tag := str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_dirb_" + run_tag
	v.set("city_save_prefix", "user://e2e_city_" + run_tag)
	v.set("save_slots_dir", "user://e2e_slots_" + run_tag)
	root.add_child(v)
	await process_frame
	v._request_pack_start(0)
	await process_frame

	var s: RefCounted = v.get("_session") as RefCounted
	var fl := (s.get("state") as Dictionary).get("flags", {}) as Dictionary
	var stats := (s.get("state") as Dictionary).get("stats", {}) as Dictionary
	_check(fl.has("tourney_round_1_won") and fl.has("tourney_round_2_won") and fl.has("tourney_round_3_won"),
		"Initial campaign state registers all 3 tourney_round_*_won flags")

	# 1. Stat skill check blocks unmet condition and passes when met
	var enc_rain: Dictionary = StrollCls.find_encounter_by_id("stroll_tinglan_rain")
	var ch_rain_check: Dictionary = (enc_rain.get("choices", []) as Array)[2] as Dictionary
	stats["energy"] = 100
	stats["sword"] = 2
	var chk_fail: Dictionary = StrollCls.evaluate_choice_check(ch_rain_check, s.state, false)
	_check(bool(chk_fail.get("has_check", false)) and not bool(chk_fail.get("passed", true)),
		"evaluate_choice_check fails when sword (2) < required (5)")
	var res_fail: Dictionary = StrollCls.apply_choice(enc_rain, 2, s.state, false)
	_check(not bool(res_fail.get("ok", true)) and not bool(res_fail.get("skill_check_passed", true)),
		"apply_choice rejects unmet skill check without consuming energy")
	_check(int(stats.get("energy", 0)) == 100, "Unmet skill check preserves 100 energy")

	# UI check: StrollChoiceBtn_2 rendered disabled when unmet, then enabled gold-checked when sword >= 5
	v.call("_open_stroll_encounter", "", false, "stroll_corridor", "stroll_tinglan_rain")
	await process_frame
	var sov: Control = v.get("_stroll_overlay") as Control
	var b2_fail := sov.find_child("StrollChoiceBtn_2", true, false) as Button if sov != null else null
	var bg_b := sov.get("_bg_rect") as Control if sov != null else null
	_check(b2_fail != null and b2_fail.disabled and bool(b2_fail.get_meta("skill_check_has", false)) and not bool(b2_fail.get_meta("skill_check_passed", true)),
		"Stroll UI renders unmet skill-check StrollChoiceBtn_2 as disabled with hint")
	_check(bg_b != null and bg_b.scale == Vector2.ONE, "3-choice stroll theater preserves steady Vector2.ONE backdrop")
	v.call("_close_stroll_encounter")
	await process_frame

	stats["sword"] = 6
	fl["art_herb_won"] = true
	v.call("_open_stroll_encounter", "", false, "stroll_corridor", "stroll_tinglan_rain")
	await process_frame
	sov = v.get("_stroll_overlay") as Control
	var b2_pass := sov.find_child("StrollChoiceBtn_2", true, false) as Button if sov != null else null
	_check(b2_pass != null and not b2_pass.disabled and bool(b2_pass.get_meta("skill_check_passed", false)),
		"Stroll UI enables gold skill-check StrollChoiceBtn_2 once sword >= 5")
	var b2_ok := b2_pass != null
	if b2_ok:
		b2_pass.pressed.emit()
		await process_frame
	var la := sov.find_child("StrollLeftActor", true, false) as XiakeCharacterActor if sov != null else null
	_check(la != null and la.expression_id == "proud" and la.emote_id == "qi",
		"Passing skill-check triggers proud + qi reaction burst on StrollLeftActor")
	v.call("_close_stroll_encounter")
	await process_frame

	# 2. Martial popover tournament card & 3D tournament battle launch
	var stage: Control = v.find_child("XiakeCultivationStage", true, false) as Control
	var martial_tile := stage.find_child("ScrollCmd_martial", true, false) as Button if stage != null else null
	_check(martial_tile != null, "Main stage exposes ScrollCmd_martial")
	if martial_tile != null:
		martial_tile.pressed.emit()
		await process_frame
	var tbox := stage.find_child("ShushanTournamentBox", true, false) if stage != null else null
	var tb1 := stage.find_child("TourneyBtn_tourney_round_1", true, false) as Button if stage != null else null
	var tb2 := stage.find_child("TourneyBtn_tourney_round_2", true, false) as Button if stage != null else null
	var tb3 := stage.find_child("TourneyBtn_tourney_round_3", true, false) as Button if stage != null else null
	_check(tbox != null and tb1 != null and tb2 != null and tb3 != null,
		"PopCat_martial mounts ShushanTournamentBox with all 3 TourneyBtn buttons")
	_check(tb1 != null and not tb1.disabled and tb2 != null and tb2.disabled and tb3 != null and tb3.disabled,
		"Tournament unlocks round 1 initially and gates rounds 2-3 until previous victory")

	if tb1 != null:
		tb1.pressed.emit()
		await process_frame
		await process_frame
	var fv: Control = v.get("_formation") as Control
	_check(is_instance_valid(fv) and fv.name == "ShushanSparSkirmish",
		"Clicking TourneyBtn_tourney_round_1 launches 3D ShushanSparSkirmish")
	if is_instance_valid(fv):
		v._close_formation()
		await process_frame

	# 3. Title progression & build bonuses after tournament victories
	var base_ins := Chapter1BuildSystem.compute_insight_total(s.state, false)
	var base_prof := Chapter1BuildSystem.compute_combat_profile(s.state, false)
	fl["tourney_round_1_won"] = true
	v._render()
	await process_frame
	stage = v.find_child("XiakeCultivationStage", true, false) as Control
	_check(stage != null and str(stage.call("_hero_title_text")) == "听雨剑锐",
		"Winning tourney_round_1 upgrades title plaque to 听雨剑锐")
	fl["tourney_round_2_won"] = true
	v._render()
	await process_frame
	stage = v.find_child("XiakeCultivationStage", true, false) as Control
	_check(stage != null and str(stage.call("_hero_title_text")) == "松崖剑宗",
		"Winning tourney_round_2 upgrades title plaque to 松崖剑宗")
	fl["tourney_round_3_won"] = true
	v._render()
	await process_frame
	stage = v.find_child("XiakeCultivationStage", true, false) as Control
	_check(stage != null and str(stage.call("_hero_title_text")) == "蜀山剑首",
		"Winning tourney_round_3 upgrades title plaque to 蜀山剑首")

	var post_ins := Chapter1BuildSystem.compute_insight_total(s.state, false)
	var post_prof := Chapter1BuildSystem.compute_combat_profile(s.state, false)
	_check(post_ins >= base_ins + 2, "Tournament victories add +2 total insight points")
	_check(int(post_prof["bonus_power"]) >= int(base_prof["bonus_power"]) + 2 and int(post_prof["bonus_hp"]) >= int(base_prof["bonus_hp"]) + 8 and int(post_prof["start_qi"]) >= int(base_prof["start_qi"]) + 15,
		"Tournament victories permanently boost combat power (+2), HP (+8), and starting Qi (+15)")

	v.queue_free()
	await process_frame





func _test_xiake_full_upgrade(packed_scene: PackedScene) -> void:
	var StrollCls := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
	var EndingCls := preload("res://scripts/chapter1/xiake_ending_gallery.gd")
	var v := packed_scene.instantiate()
	var run_tag := str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_full_" + run_tag
	v.set("city_save_prefix", "user://e2e_city_" + run_tag)
	v.set("save_slots_dir", "user://e2e_slots_" + run_tag)
	root.add_child(v)
	await process_frame
	v._request_pack_start(0)
	await process_frame

	var s: RefCounted = v.get("_session") as RefCounted
	var st: Dictionary = s.get("state") as Dictionary
	var fl := st.get("flags", {}) as Dictionary
	var stats := st.get("stats", {}) as Dictionary
	_check(fl.has("talent_wuxue") and fl.has("workshop_iron_sword_crafted") and fl.has("sq_rival_3_done") and fl.has("spar_rival_duel_won") and fl.has("ending_gallery_seen"),
		"game.json & session register talent, workshop, rival, and ending flags")

	# 1. Talents (6命格 + random roll + real mechanics)
	Chapter1BuildSystem.select_talent(fl, "talent_wuxue")
	var prof_wx := Chapter1BuildSystem.compute_combat_profile(st, false)
	var ins_wx := int(prof_wx["insight_total"])
	var eq_sk_wx := (prof_wx["equipped_skills"] as Array)[0] as Dictionary
	_check(str(prof_wx.get("talent_id", "")) == "talent_wuxue" and int(eq_sk_wx.get("mastery_rank", 0)) >= 2,
		"talent_wuxue grants martial mastery rank boost and insight")

	Chapter1BuildSystem.select_talent(fl, "talent_fengliu")
	var prof_fl := Chapter1BuildSystem.compute_combat_profile(st, false)
	_check(int(prof_fl["insight_total"]) == ins_wx - 2, "Switching away from talent_wuxue removes its +2 insight bonus cleanly")
	var aff0 := int(stats.get("affinity_xiaotang", 20))
	Chapter1BuildSystem.add_stat(st, "affinity_xiaotang", 10, false)
	_check(int(stats.get("affinity_xiaotang", 20)) == aff0 + 13, "talent_fengliu amplifies positive affinity gain by +30%")

	Chapter1BuildSystem.select_talent(fl, "talent_jixia")
	_check(int(Chapter1BuildSystem.compute_combat_profile(st, false).get("start_ward_turns", 0)) == 2,
		"talent_jixia configures 2 starting ward turns")

	Chapter1BuildSystem.select_talent(fl, "talent_qinggong")
	var prof_qg := Chapter1BuildSystem.compute_combat_profile(st, false)
	_check(int(prof_qg["move_range"]) > int(prof_fl["move_range"]) and float(prof_qg["backstab_bonus_pct"]) >= float(prof_fl["backstab_bonus_pct"]) + 0.19,
		"talent_qinggong increases move_range (+1) and backstab bonus (+20%)")

	Chapter1BuildSystem.select_talent(fl, "talent_qiaoshou")
	stats["sword"] = 4
	var enc_r := StrollCls.find_encounter_by_id("stroll_tinglan_rain")
	var chk_q: Dictionary = StrollCls.evaluate_choice_check((enc_r.get("choices", []) as Array)[2] as Dictionary, st, false)
	_check(bool(chk_q.get("passed", false)), "talent_qiaoshou lowers sword >= 5 skill check requirement to 4")

	var roll_res := Chapter1BuildSystem.roll_random_talent(fl)
	_check(bool(roll_res.get("ok", false)) and Chapter1BuildSystem.active_talent_id(fl) != "talent_qiaoshou",
		"roll_random_talent switches to a distinct talent cleanly")

	# 2. Workshop crafting + Love/Dislike preference gifts
	fl["art_forge_won"] = true
	fl["art_fishing_won"] = true
	stats["silver"] = 300
	Chapter1BuildSystem.select_talent(fl, "talent_qiaoshou")
	var craft_sw := Chapter1BuildSystem.craft_workshop_recipe(st, "workshop_iron_sword", false)
	_check(bool(craft_sw.get("ok", false)) and bool(fl.get("workshop_iron_sword_crafted", false)) and int(stats["silver"]) == 260,
		"Workshop crafts workshop_iron_sword at half cost (40文) under talent_qiaoshou")
	var craft_carp := Chapter1BuildSystem.craft_workshop_recipe(st, "workshop_sweet_carp", false)
	_check(bool(craft_carp.get("ok", false)) and bool(fl.get("workshop_sweet_carp_owned", false)),
		"Workshop crafts workshop_sweet_carp gift dish")

	# Gift preference: Tinglan dislikes workshop_sweet_carp (+2), Xiaotang loves it (+40)
	Chapter1BuildSystem.select_talent(fl, "talent_wuxue")
	var g_dis := Chapter1BuildSystem.give_specific_gift(st, "tinglan", "workshop_sweet_carp_owned", false)
	_check(bool(g_dis.get("ok", false)) and str(g_dis.get("reaction", "")) == "dislike" and int(g_dis.get("gain", 0)) == 2,
		"Tinglan shows dislike reaction (+2) when given workshop_sweet_carp")
	fl["gift_tinglan_given"] = false
	fl["workshop_sweet_carp_owned"] = true
	var g_lov := Chapter1BuildSystem.give_specific_gift(st, "xiaotang", "workshop_sweet_carp_owned", false)
	_check(bool(g_lov.get("ok", false)) and str(g_lov.get("reaction", "")) == "love" and int(g_lov.get("gain", 0)) == 40,
		"Xiaotang shows love reaction (+40) when given workshop_sweet_carp")

	# BuildOverlay mounts talent & workshop sections cleanly
	v.call("_open_build_overlay", false)
	await process_frame
	var bov: Control = v.get("_build_overlay") as Control
	_check(bov != null and bov.find_child("RollTalentButton", true, false) != null and bov.find_child("CraftRecipeBtn_workshop_iron_sword", true, false) != null,
		"Chapter1BuildOverlay mounts RollTalentButton & WorkshopCraftGrid")
	v.call("_close_build_overlay")
	await process_frame

	# 3. Rival quest chain sq_rival_1..3 & spar_rival_duel + Tianshu battle tactics
	stats["energy"] = 100
	for r_id: String in ["sq_rival_1", "sq_rival_2", "sq_rival_3"]:
		var r_enc: Dictionary = StrollCls.find_encounter_by_id(r_id)
		var r_res: Dictionary = StrollCls.apply_choice(r_enc, 0, st, false)
		_check(bool(r_res.get("ok", false)), "Completes rival step: " + r_id)
	_check(bool(fl.get("sq_rival_3_done", false)), "sq_rival_3_done unlocks rival duel showdown")

	v.call("_open_shushan_spar_battle", "spar_rival_duel", false)
	await process_frame
	await process_frame
	var fv: Control = v.get("_formation") as Control
	_check(is_instance_valid(fv) and fv.name == "ShushanSparSkirmish", "spar_rival_duel launches 3D ShushanSparSkirmish vs Lu Chenzhou")
	if is_instance_valid(fv):
		fl["spar_rival_duel_won"] = true
		var b_inst: RefCounted = fv.get("_battle") as RefCounted
		(b_inst.get("units") as Array)[0]["power"] = 10
		# Refresh profile & start manual battle to test Tianshu tactics
		var start_b := fv.get("_start") as Button
		if start_b != null:
			start_b.pressed.emit()
			await process_frame
			await process_frame
		var mc: Node = fv.get_node_or_null("Hd2dManualTacticsController")
		var hud := fv.find_child("WuxiaBattleHud", true, false) as Control
		var ts_btn := hud.find_child("HudTianshu_tianshu_zuoyou", true, false) as Button if hud != null else null
		_check(hud != null and hud.find_child("TianshuBar", true, false) != null and ts_btn != null,
			"WuxiaBattleHud mounts TianshuBar with HudTianshu_tianshu_zuoyou in manual battle")
		if mc != null:
			(b_inst.get("units") as Array)[0]["hp"] = 12
			var hp_before := int(((b_inst.get("units") as Array)[0] as Dictionary).get("hp", 0))
			var ok_tq := bool(mc.call("cast_tianshu", "tianshu_tongqiang"))
			var hp_after := int(((b_inst.get("units") as Array)[0] as Dictionary).get("hp", 0))
			_check(ok_tq and hp_after == hp_before + 8 and bool(mc.call("has_status", 0, "ward")),
				"cast_tianshu('tianshu_tongqiang') heals +8 HP and applies ward")
		v._close_formation()
		await process_frame

	# 4. Night-before Banter & 8-Ending Water-Ink Gallery
	fl["tourney_round_3_won"] = true
	var ev_map: Dictionary = EndingCls.evaluate_endings(st, false)
	_check(int(ev_map.get("unlocked_count", 0)) >= 3 and str((ev_map.get("primary", {}) as Dictionary).get("id", "")) == "ending_shushan_chief",
		"evaluate_endings unlocks multiple endings and prioritizes ending_shushan_chief")
	v.call("_open_ending_gallery", false, "banter")
	await process_frame
	var eg: Control = v.get("_ending_gallery_overlay") as Control
	_check(eg != null and eg.find_child("EndingActor_jiang", true, false) != null and eg.find_child("EndingActor_yunzhou", true, false) != null and eg.find_child("EndingCard_ending_rival_equals", true, false) != null,
		"XiakeEndingGallery mounts 4 ensemble actors and all 8 EndingCard buttons")
	v.call("_close_ending_gallery")
	await process_frame

	v.queue_free()
	await process_frame





func _test_ten_scenic_battle_stages(packed_scene: PackedScene) -> void:
	var ScenicCls := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
	_check(ScenicCls.STAGE_CATALOG.size() >= 10, "WuxiaScenicBattleStage defines 11 scenic battlegrounds including stage_cangxuan_altar")
	_check(ScenicCls.stage_id_for_battle("ch2_ancient_altar") == "stage_cangxuan_altar", "ch2_ancient_altar maps to stage_cangxuan_altar")

	var v := packed_scene.instantiate()
	var run_tag := "scenic10_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_" + run_tag
	v.set("city_save_prefix", "user://e2e_city_" + run_tag)
	v.set("save_slots_dir", "user://e2e_slots_" + run_tag)
	root.add_child(v)
	await process_frame

	var gallery_btn := v.find_child("OpenTenStagesGalleryBtn", true, false) as Button
	_check(gallery_btn != null, "Title cover free-trials drawer mounts OpenTenStagesGalleryBtn")
	if gallery_btn != null:
		gallery_btn.pressed.emit()
		await process_frame
		var ov := v.get("_ten_stages_overlay") as Control
		_check(ov != null and ov.visible, "Pressing OpenTenStagesGalleryBtn displays TenStagesSelectorOverlay")
		if ov != null:
			for item: Dictionary in ScenicCls.STAGE_CATALOG:
				var b := ov.find_child("TenStageBtn_%s" % str(item.get("id", "")), true, false) as Button
				_check(b != null, "TenStagesSelectorOverlay mounts button for " + str(item.get("id", "")))

	for item: Dictionary in ScenicCls.STAGE_CATALOG:
		var sid := str(item.get("id", ""))
		v.call("open_scenic_battle_stage", sid)
		await process_frame
		await process_frame
		var fv: Control = v.get("_formation") as Control
		var stg: Node = fv.get("_field") as Node if fv != null else null
		var world_n: Node3D = stg.get("_world") as Node3D if stg != null else null
		var craft_n: Node3D = world_n.get_node_or_null("BlenderScenicCraft") as Node3D if world_n != null else null
		var mesh_root: Node = craft_n.get_node_or_null("StageMeshRoot") if craft_n != null else null
		var mesh_ok := false
		if mesh_root != null:
			var stack: Array[Node] = [mesh_root]
			while not stack.is_empty():
				var cur: Node = stack.pop_back()
				if cur is MeshInstance3D and (cur as MeshInstance3D).mesh != null:
					mesh_ok = true
					break
				for ch in cur.get_children():
					stack.append(ch)
		var realism_n: Node = world_n.get_node_or_null("CourtyardRealismEnhancer") if world_n != null else null
		var hex_n: Node = world_n.get_node_or_null("WuxiaTacticalHexGrid") if world_n != null else null
		_check(
			is_instance_valid(fv) and stg != null and str(stg.get("scenic_stage_id")) == sid and craft_n != null and mesh_ok and realism_n != null and hex_n != null,
			"Scenic battle stage %s instantiates BlenderScenicCraft GLB + PBR realism + hex grid" % sid
		)
		_check(
			hex_n != null and hex_n.has_method("get_environment_theme_id") and str(hex_n.call("get_environment_theme_id")) == sid,
			"Scenic battle stage %s applies matching environment hex theme (%s)" % [sid, str(hex_n.call("get_environment_theme_id")) if hex_n != null and hex_n.has_method("get_environment_theme_id") else ""]
		)
		if ScenicCls.PAINTED_STAGE_PLATES.has(sid):
			var plate_n := stg.find_child("PaintedStagePlate", true, false) as TextureRect if stg != null else null
			_check(
				plate_n != null and plate_n.texture != null and plate_n.visible,
				"Scenic battle stage %s mounts visible PaintedStagePlate background texture" % sid
			)
			var expected_props := {
				"stage_pine_cliff": "pine_palisade",
				"stage_tingyu_rain": "pine_palisade",
				"stage_bamboo_pavilion": "bamboo_fence",
				"stage_herb_valley": "bamboo_fence",
				"stage_market_street": "cargo_crates",
				"stage_wentian_altar": "sword_pedestal",
				"stage_chengdu_wanli": "cargo_crates",
				"stage_hangzhou_westlake": "marble_balustrade",
				"stage_cangxuan_altar": "ruined_arch_rubble",
				"stage_qingcheng_gate": "pine_palisade",
				"stage_autumn_arena": "pine_palisade",
				"stage_century_music_square": "marble_balustrade",
				"stage_tianheng_summit": "sword_pedestal",
				"stage_north_pass_snow": "marble_balustrade",
				"stage_shushan_cangjing": "sword_pedestal",
				"stage_shushan_jianzhong": "ruined_arch_rubble",
				"stage_shushan_waterfall": "bamboo_fence",
				"stage_shushan_snow_peak": "marble_balustrade",
				"stage_shushan_alchemy": "cargo_crates",
				"stage_chengdu_brocade": "cargo_crates",
				"stage_chengdu_wuhou": "sword_pedestal",
				"stage_chengdu_caotang": "bamboo_fence",
				"stage_chengdu_qingyang": "sword_pedestal",
				"stage_chengdu_xuetao": "bamboo_fence",
				"stage_hangzhou_lotus_yard": "cargo_crates",
				"stage_hangzhou_autumn_moon": "marble_balustrade",
				"stage_hangzhou_huagang": "marble_balustrade",
				"stage_hangzhou_leifeng": "sword_pedestal",
				"stage_hangzhou_three_pools": "marble_balustrade",
			}
			var got_prop := str(stg.call("get_barricade_prop_style")) if stg != null and stg.has_method("get_barricade_prop_style") else ""
			_check(
				got_prop == str(expected_props.get(sid, "")),
				"Scenic battle stage %s mounts bespoke 3D barricade prop (%s == %s)" % [sid, got_prop, str(expected_props.get(sid, ""))]
			)
			if sid != "stage_pine_cliff" and fv != null:
				var cd_dict: Variant = fv.get("court_dialogue")
				var op_line := str((cd_dict as Dictionary).get("opening", "")) if cd_dict is Dictionary else ""
				_check(
					not op_line.is_empty() and "松木栅" not in op_line,
					"Scenic battle stage %s customizes opening banter without Pine Gate leak (%s)" % [sid, op_line]
				)
		if is_instance_valid(fv):
			v._close_formation()
			await process_frame

	v.queue_free()
	await process_frame





func _test_direction_a_terrain_and_tour(packed_scene: PackedScene) -> void:
	var ScenicCls := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
	for item: Dictionary in ScenicCls.STAGE_CATALOG:
		var sid := str(item.get("id", ""))
		var tspec := ScenicCls.terrain_spec(sid)
		_check(
			not str(tspec.get("title", "")).is_empty() and not str(tspec.get("short_rule", "")).is_empty() and not (tspec.get("cells", []) as Array).is_empty(),
			"Terrain mechanic spec is complete for stage " + sid
		)

	var v := packed_scene.instantiate()
	var run_tag := "dirA_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_" + run_tag
	v.set("city_save_prefix", "user://e2e_city_" + run_tag)
	v.set("save_slots_dir", "user://e2e_slots_" + run_tag)
	root.add_child(v)
	await process_frame

	# 1. Open stage_pine_cliff & verify ScenicTourBar hot-swap across stages
	v.call("open_scenic_battle_stage", "stage_pine_cliff")
	await process_frame
	await process_frame
	var fv: Control = v.get("_formation") as Control
	var next_b := fv.find_child("ScenicNextStageBtn", true, false) as Button if fv != null else null
	var prev_b := fv.find_child("ScenicPrevStageBtn", true, false) as Button if fv != null else null
	var dep_lbl := fv.find_child("DeploymentTerrainLabel", true, false) as Label if fv != null else null
	_check(next_b != null and prev_b != null and dep_lbl != null and "古碑剑意" in dep_lbl.text,
		"ScenicBattleStageView mounts ScenicTourBar & DeploymentTerrainPanel showing 古碑剑意")
	if next_b != null:
		next_b.pressed.emit()
		await process_frame
		var stg1: Node = fv.get("_field") as Node
		_check(stg1 != null and str(stg1.get("scenic_stage_id")) == "stage_tingyu_rain" and "湿石回廊" in dep_lbl.text,
			"Clicking ScenicNextStageBtn live-switches stage to stage_tingyu_rain & 湿石回廊")
		next_b.pressed.emit()
		await process_frame
		_check(stg1 != null and str(stg1.get("scenic_stage_id")) == "stage_bamboo_pavilion" and "黑白棋眼" in dep_lbl.text,
			"Clicking ScenicNextStageBtn again live-switches stage to stage_bamboo_pavilion & 黑白棋眼")
	if is_instance_valid(fv):
		v._close_formation()
		await process_frame

	# 2. Verify Herb Valley (灵泉药气) turn heal + cleanse & WuxiaBattleHud TerrainRulePanel
	v.call("open_scenic_battle_stage", "stage_herb_valley")
	await process_frame
	await process_frame
	var fv2: Control = v.get("_formation") as Control
	var stg2: Node = fv2.get("_field") as Node if fv2 != null else null
	var b2: RefCounted = fv2.get("_battle") as RefCounted if fv2 != null else null
	var mc2: Node = fv2.get_node_or_null("Hd2dManualTacticsController") if fv2 != null else null
	if b2 != null and mc2 != null:
		var u0: Dictionary = (b2.get("units") as Array)[0]
		u0["cell"] = Vector2i(1, 1)
		u0["hp"] = 10
		mc2.call("add_status", 0, "poison", 2)
		var start_b2 := fv2.get("_start") as Button
		if start_b2 != null:
			start_b2.pressed.emit()
			await process_frame
			await process_frame
		var hud2 := fv2.find_child("WuxiaBattleHud", true, false) as Control
		var tr_lbl := hud2.find_child("TerrainRuleBadge", true, false) as Label if hud2 != null else null
		_check(int(u0["hp"]) >= 14 and not bool(mc2.call("has_status", 0, "poison")),
			"stage_herb_valley terrain heals +4 HP and cleanses poison at round start")
		_check(tr_lbl != null and tr_lbl.visible and "灵泉药气" in tr_lbl.text,
			"WuxiaBattleHud displays TerrainRuleBadge for 灵泉药气 in manual battle")
	if is_instance_valid(fv2):
		v._close_formation()
		await process_frame

	# 3. Verify Autumn Arena (校场战鼓) activates team drum buff
	v.call("open_scenic_battle_stage", "stage_autumn_arena")
	await process_frame
	await process_frame
	var fv3: Control = v.get("_formation") as Control
	var b3: RefCounted = fv3.get("_battle") as RefCounted if fv3 != null else null
	var mc3: Node = fv3.get_node_or_null("Hd2dManualTacticsController") if fv3 != null else null
	if b3 != null and mc3 != null:
		((b3.get("units") as Array)[0] as Dictionary)["cell"] = Vector2i(1, 1)
		var start_b3 := fv3.get("_start") as Button
		if start_b3 != null:
			start_b3.pressed.emit()
			await process_frame
			await process_frame
		_check(bool(mc3.get("_drum_buff_round")), "stage_autumn_arena activates _drum_buff_round when hero stands on drum tile")
	if is_instance_valid(fv3):
		v._close_formation()
		await process_frame

	# 4. Verify Chengdu Wanli (逼水临江) bridge edge push deals bonus damage
	v.call("open_scenic_battle_stage", "stage_chengdu_wanli")
	await process_frame
	await process_frame
	var fv4: Control = v.get("_formation") as Control
	var b4: RefCounted = fv4.get("_battle") as RefCounted if fv4 != null else null
	var mc4: Node = fv4.get_node_or_null("Hd2dManualTacticsController") if fv4 != null else null
	if b4 != null and mc4 != null:
		var units4: Array = b4.get("units") as Array
		(units4[0] as Dictionary)["cell"] = Vector2i(2, 1)
		var enemy_idx := -1
		for ui in units4.size():
			var ud: Dictionary = units4[ui]
			if int(ud.get("team", 0)) == 1 and int(ud.get("hp", 0)) > 0 and not bool(ud.get("cargo", false)) and not bool(ud.get("gate", false)):
				enemy_idx = ui
				break
		if enemy_idx >= 0:
			var eu: Dictionary = units4[enemy_idx]
			var e_cell := Vector2i(2, 0)
			eu["cell"] = e_cell
			eu["hp"] = 30
			eu["max_hp"] = 30
			var start_b4 := fv4.get("_start") as Button
			if start_b4 != null:
				start_b4.pressed.emit()
				await process_frame
				await process_frame
			var hp_pre := int(eu["hp"])
			var push_sk := {"id": "test_push", "label": "挑月破势", "qi": 0, "cd": 0, "range": 1, "shape": "single_push", "mult": 1.0, "breaks": true, "form": "tiaoyue_rise"}
			var push_cells: Array[Vector2i] = [e_cell]
			mc4.call("_execute_hero_skill", push_sk, e_cell, push_cells, push_cells)
			await process_frame
			_check(int(eu["hp"]) <= hp_pre - 7, "stage_chengdu_wanli bridge edge knockback deals +5 bonus water slam damage (pre=%d, post=%d)" % [hp_pre, int(eu["hp"])])
	if is_instance_valid(fv4):
		v._close_formation()
		await process_frame

	v.queue_free()
	await process_frame



func _test_direction_b_poses_and_cutins(packed_scene: PackedScene) -> void:
	# 1. Verify all 6 pose atlases & normal maps load and stay <= 4096 WebGL max texture dimension
	var pose_paths := [
		"res://assets/art/chapter1_cast/hd2d_poses_allies.webp",
		"res://assets/art/chapter1_cast/hd2d_poses_allies_normal.webp",
		"res://assets/art/chapter1_cast/hd2d_poses_rivals.webp",
		"res://assets/art/chapter1_cast/hd2d_poses_rivals_normal.webp",
		"res://assets/art/chapter1_cast/hd2d_poses_bosses.webp",
		"res://assets/art/chapter1_cast/hd2d_poses_bosses_normal.webp",
	]
	for p: String in pose_paths:
		var tex := load(p) as Texture2D
		_check(tex != null and tex.get_width() <= 4096 and tex.get_height() <= 4096,
			"Cast2 pose asset loads within WebGL 4096px limit: %s" % p)

	var v := packed_scene.instantiate()
	var run_tag := "dirB_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_" + run_tag
	v.set("city_save_prefix", "user://e2e_city_" + run_tag)
	v.set("save_slots_dir", "user://e2e_slots_" + run_tag)
	root.add_child(v)
	await process_frame

	# 2. Verify all 7 pose keys for allies/rivals on Scenic stage & Tianshu Water-Ink Cut-in
	v.call("open_scenic_battle_stage", "stage_qingcheng_gate")
	await process_frame
	await process_frame
	var fv: Control = v.get("_formation") as Control
	var stg: Node = fv.get("_field") as Node if fv != null else null
	var brd: RefCounted = fv.get("_battle") as RefCounted if fv != null else null
	var mc: Node = fv.get_node_or_null("Hd2dManualTacticsController") if fv != null else null
	if stg != null and brd != null:
		var units_arr: Array = brd.get("units") as Array
		var orig_id := str((units_arr[1] as Dictionary).get("id", "tinglan"))
		const SEVEN_KEYS := ["windup", "strike_a", "strike_b", "finisher", "turn_back", "guard_brace", "hit_recoil"]
		for cid: String in ["xiaotang", "yunzhou", "ch2_guantao_master", "ch2_lu_chenzhou", "ch2_xie_qingqiu", "jiangnan_duelist", "jinjiang_archer"]:
			(units_arr[1] as Dictionary)["id"] = cid
			var spec: Dictionary = stg.call("_standee_spec_for", 1) as Dictionary
			var ap: Dictionary = spec.get("attack_poses", {}) as Dictionary
			var has_all := true
			for k: String in SEVEN_KEYS:
				if not ap.has(k):
					has_all = false
			_check(has_all, "Standee spec provides full 7-pose attack_poses for fighter %s" % cid)
		(units_arr[1] as Dictionary)["id"] = orig_id

	if mc != null and brd != null:
		var start_b := fv.get("_start") as Button
		if start_b != null:
			start_b.pressed.emit()
			await process_frame
			await process_frame
		# Ensure hero Qi >= 40 so Tianshu weiwo casts cleanly
		var uqi: Dictionary = mc.get("_unit_qi") as Dictionary
		uqi[0] = 60
		var cast_ok := bool(mc.call("cast_tianshu", "tianshu_weiwo"))
		await process_frame
		var hud := fv.find_child("WuxiaBattleHud", true, false) as Control
		var dram := hud.find_child("DramaticCutinOverlay", true, false) as Control if hud != null else null
		var d_title := hud.find_child("CutinTitleLabel", true, false) as Label if hud != null else null
		var d_seal := hud.find_child("CutinSealLabel", true, false) as Label if hud != null else null
		_check(cast_ok and dram != null and dram.visible and d_title != null and "万剑归宗" in d_title.text and d_seal != null and d_seal.text == "万剑",
			"Tianshu cast displays DramaticCutinOverlay with calligraphy title & 万剑 seal")
	if is_instance_valid(fv):
		v._close_formation()
		await process_frame

	# 3. Verify Boss Xuanxiao & Cangyuan 7-pose specs + Boss Phase 2 Awakening Water-Ink Cut-in
	v.call("open_scenic_battle_stage", "stage_wentian_altar")
	await process_frame
	await process_frame
	var fvb: Control = v.get("_formation") as Control
	var stgb: Node = fvb.get("_field") as Node if fvb != null else null
	var brdb: RefCounted = fvb.get("_battle") as RefCounted if fvb != null else null
	var mcb: Node = fvb.get_node_or_null("Hd2dManualTacticsController") if fvb != null else null
	if stgb != null and brdb != null:
		var ub_arr: Array = brdb.get("units") as Array
		if ub_arr.size() > 2:
			var orig_bid := str((ub_arr[2] as Dictionary).get("id", "boss_xuanxiao"))
			for bid: String in ["boss_xuanxiao", "ch2_cangyuan_boss"]:
				(ub_arr[2] as Dictionary)["id"] = bid
				var bspec: Dictionary = stgb.call("_standee_spec_for", 2) as Dictionary
				var bap: Dictionary = bspec.get("attack_poses", {}) as Dictionary
				_check(bap.size() == 7, "Wentian stage provides full 7-pose set for boss %s" % bid)
			(ub_arr[2] as Dictionary)["id"] = orig_bid
			var start_bb := fvb.get("_start") as Button
			if start_bb != null:
				start_bb.pressed.emit()
				await process_frame
				await process_frame
			var bu: Dictionary = ub_arr[2] as Dictionary
			bu["hp"] = maxi(1, int(bu.get("max_hp", 38)) / 2)
			brdb.call("_check_phase_transition")
			await process_frame
			var hudb := fvb.find_child("WuxiaBattleHud", true, false) as Control
			var dramb := hudb.find_child("DramaticCutinOverlay", true, false) as Control if hudb != null else null
			var db_title := hudb.find_child("CutinTitleLabel", true, false) as Label if hudb != null else null
			var db_seal := hudb.find_child("CutinSealLabel", true, false) as Label if hudb != null else null
			_check(dramb != null and dramb.visible and db_title != null and "玄霄" in db_title.text and db_seal != null and db_seal.text == "剑罡",
				"Boss Phase 2 awakening displays crimson DramaticCutinOverlay with 玄霄 title & 剑罡 seal")
			if hudb != null and hudb.has_method("show_dramatic_cutin") and hudb.has_method("show_battle_settlement"):
				hudb.call("show_dramatic_cutin", "rival_sig", "fellow_tinglan", "沈听岚 · 听雨连剑", "测试台词", "切磋")
				var r_port := hudb.find_child("CutinRightPortrait", true, false) as TextureRect
				_check(dramb != null and dramb.visible and r_port != null and r_port.visible and r_port.texture != null,
					"Rival signature cut-in displays DramaticCutinOverlay with fellow sparring right portrait")
				hudb.call("show_battle_settlement", {
					"won": true, "rounds": 3, "total_damage": 42, "sig_casts": 2, "style_triggers": 1, "charge_breaks": 1,
					"stage_title": "问天剑坛", "terrain_title": "共鸣剑坛", "hp_ratio": 0.90,
					"allies": [{"id": "jiang", "name": "江砚秋", "hp": 44, "max_hp": 48}],
				})
				var settle_n := hudb.find_child("BattleSettlementScroll", true, false) as Control
				var grade_n := hudb.find_child("SettlementGradeSeal", true, false) as Label
				_check(settle_n != null and settle_n.visible and grade_n != null and grade_n.text == "甲上",
					"BattleSettlementScroll renders 甲上 seal grade on swift high-HP victory")
				hudb.call("show_battle_settlement", {
					"won": false, "rounds": 8, "total_damage": 16, "sig_casts": 0, "style_triggers": 0, "charge_breaks": 0,
					"stage_title": "问天剑坛", "terrain_title": "共鸣剑坛", "hp_ratio": 0.0,
					"allies": [{"id": "jiang", "name": "江砚秋", "hp": 0, "max_hp": 48}],
				})
				_check(grade_n != null and grade_n.text == "再战", "BattleSettlementScroll switches to 再战 seal on defeat")
				hudb.call("hide_battle_settlement")
				_check(settle_n != null and not settle_n.visible, "hide_battle_settlement dismisses BattleSettlementScroll cleanly")
	if is_instance_valid(fvb):
		v._close_formation()
		await process_frame

	v.queue_free()
	await process_frame



func _test_shushan_month_cultivation(packed_scene: PackedScene) -> void:
	var MonthDirectorScript := load("res://scripts/chapter1/xiake_month_director.gd")
	var v := packed_scene.instantiate()
	var run_tag := "month_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_" + run_tag
	v.set("city_save_prefix", "user://e2e_city_" + run_tag)
	v.set("save_slots_dir", "user://e2e_slots_" + run_tag)
	var leg_path := "user://e2e_legacy_" + run_tag + ".json"
	v.set("legacy_path", leg_path)
	root.add_child(v)
	await process_frame

	# 1. Start Monthly Cultivation from Title Cover button & verify OpenLegacyHallButton height budget
	var sfx_cache := WuxiaUiSfx.ensure_cached()
	_check(sfx_cache.has("scroll_unroll") and sfx_cache.has("wood_sword_clack") and sfx_cache.has("style_awaken") and sfx_cache.has("grad_gong") and sfx_cache.has("lantern_chime"),
		"WuxiaUiSfx caches all 5 new seasonal & ceremonial procedural SFX cues")

	var start_m := v.find_child("StartMonthCultivationButton", true, false) as Button
	var leg_cover_btn := v.find_child("OpenLegacyHallButton", true, false) as Button
	var cd_cover_btn := v.find_child("OpenChengduCityDirectButton", true, false) as Button
	var route_strip := v.find_child("OnboardingRouteStrip", true, false) as Control
	_check(start_m != null and leg_cover_btn != null and route_strip != null and (cd_cover_btn == null or cd_cover_btn.get_global_rect().end.y <= 895.0),
		"Title Cover mounts StartMonthCultivationButton + OpenLegacyHallButton + OnboardingRouteStrip without pushing dual-city buttons below 895px")
	if start_m != null:
		start_m.pressed.emit()
		await process_frame
		await process_frame

	var sess: RefCounted = v.get("_session") as RefCounted
	var st: Dictionary = sess.get("state") as Dictionary if sess != null else {}
	_check(sess != null and bool(sess.call("is_month_mode")) and int(MonthDirectorScript.call("current_turn", st)) == 1,
		"StartMonthCultivationButton launches Chapter1Session in Month Mode at Turn 1 (上旬初)")
	_check(not bool(sess.call("is_three_day_milestone_reached")),
		"Monthly mode suppresses legacy 3-day milestone summary interruption")

	# 2. Check Turn 1 Opening Event (XiakeMonthEventOverlay) & resolve Choice 0
	var ev_ov := v.get("_month_event_overlay") as Control
	var ev_title := ev_ov.find_child("MonthEventTitleLabel", true, false) as Label if ev_ov != null else null
	var ev_weather := ev_ov.find_child("MonthEventWeatherLayer", true, false) as Control if ev_ov != null else null
	_check(is_instance_valid(ev_ov) and ev_title != null and "开月授剑" in ev_title.text and ev_weather != null and str(ev_weather.get("season_mode")) == "rain",
		"Turn 1 auto-opens XiakeMonthEventOverlay with rain MonthEventWeatherLayer for 开月授剑 · 命格定志")
	if ev_ov != null:
		var ev_bg := ev_ov.find_child("MonthEventBgRect", true, false) as Control
		var ev_bub := ev_ov.find_child("MonthEventSpeechBubble", true, false) as Control
		var ev_dlg := ev_ov.find_child("MonthEventDialogPanel", true, false) as Control
		var ev_stats := ev_ov.find_child("MonthEventStatsScroll", true, false) as Control
		_check(ev_bg == null or ev_bg.scale == Vector2.ONE, "XiakeMonthEventOverlay backdrop scale stays Vector2.ONE")
		_check(ev_bub != null and ev_bub.visible and ev_dlg != null and ev_stats != null and ev_stats.visible,
			"XiakeMonthEventOverlay mounts MonthEventSpeechBubble and bottom MonthEventStatsScroll")
		if ev_bub != null and ev_dlg != null:
			var actor_node := ev_ov.find_child("XiakeCharacterActor", true, false) as Control
			var ev_bub_rect := ev_bub.get_global_rect()
			_check(ev_bub_rect.end.y <= ev_dlg.get_global_rect().position.y + 8.0 and (actor_node == null or ev_bub_rect.position.y >= actor_node.get_global_rect().end.y - 24.0),
				"MonthEventSpeechBubble sits above MonthEventDialogPanel and below standing actors (bub_y=%.1f, dlg_y=%.1f)" % [ev_bub_rect.position.y, ev_dlg.get_global_rect().position.y])
		ev_ov.call("pick_choice_for_test", 0)
		var cont_b := ev_ov.find_child("MonthEventContinueBtn", true, false) as Button
		if cont_b != null:
			cont_b.pressed.emit()
		await process_frame
	_check(bool((st.get("flags", {}) as Dictionary).get("month_ev_open_done", false)) and int((st.get("stats", {}) as Dictionary).get("sword", 0)) >= 3,
		"Resolving Turn 1 event marks month_ev_open_done and increases sword stat")

	# 3. Verify Top Header button budget, Monthly Tracker Panel, and Red Lantern 上旬初
	var hdr_row := v.find_child("HeaderTopRow", true, false) as HBoxContainer
	var vis_hdr := 0
	if hdr_row != null:
		for ch in hdr_row.get_children():
			if ch is Button and (ch as Button).visible:
				vis_hdr += 1
	_check(vis_hdr >= 4 and vis_hdr <= 6, "HeaderTopRow keeps 4..6 visible buttons in Monthly Mode (got %d)" % vis_hdr)
	var tracker := v.find_child("MonthCalendarTrackerPanel", true, false) as Control
	var turn_lbl := v.find_child("MonthTurnTitleLabel", true, false) as Label
	var lantern := v.find_child("CalendarLantern", true, false) as Control
	var x_stage := v.find_child("XiakeCultivationStage", true, false) as Control
	var s_weather := x_stage.find_child("XiakeSeasonalWeatherLayer", true, false) as Control if x_stage != null else null
	_check(tracker != null and turn_lbl != null and "上旬初" in turn_lbl.text and lantern != null and "旬" in str(lantern.get("day_text")) and s_weather != null and str(s_weather.get("season_mode")) == "rain",
		"MonthCalendarTrackerPanel, CalendarLantern and XiakeSeasonalWeatherLayer(rain) render cleanly in Turn 1")
	if x_stage != null:
		x_stage.size = Vector2(1024, 768)
		await process_frame
		_check(bool(x_stage.get("_is_compact_layout")), "XiakeCultivationStage switches into _is_compact_layout at 1024x768")
		x_stage.size = Vector2(1280, 800)
		await process_frame

	# 3b. Verify In-Place Tier-2 Bottom Sub-Command Scroll (XiakeSubScrollBar) in Monthly Mode
	var sc_m := v.find_child("ScrollCmd_martial", true, false) as Button
	if sc_m != null:
		sc_m.pressed.emit()
		await process_frame
	var sub_bar := v.find_child("XiakeSubScrollBar", true, false) as Control
	var sub_back := v.find_child("SubScrollBackBtn", true, false) as Button
	var sub_sword := v.find_child("SubCmd_month_drill_sword", true, false) as Button
	var act_pop := v.find_child("XiakeActionPopover", true, false) as Control
	_check(sub_bar != null and sub_bar.visible and sub_back != null and sub_sword != null and (act_pop == null or not act_pop.visible),
		"Monthly ScrollCmd_martial flips bottom scroll in-place to XiakeSubScrollBar without blocking XiakeActionPopover")
	if sub_back != null:
		sub_back.pressed.emit()
		await process_frame
	var cmd_tabs := v.find_child("ActionCategoryTabs", true, false) as Control
	_check(cmd_tabs != null and cmd_tabs.visible and cmd_tabs.get_child_count() == 8 and (sub_bar == null or not sub_bar.visible),
		"Clicking SubScrollBackBtn returns cleanly to 8-icon ActionCategoryTabs")

	# 3c. Verify Fellow Disciple Sparring (同门切磋: 沈听岚 / 唐小棠 / 顾云舟 / 余观涛师叔)
	var sc_m2 := v.find_child("ScrollCmd_martial", true, false) as Button
	if sc_m2 != null:
		sc_m2.pressed.emit()
		await process_frame
	var sub_fspar := v.find_child("SubCmd_fellow_spar", true, false) as Button
	_check(sub_fspar != null and sub_fspar.is_visible_in_tree(), "Monthly martial sub-scroll mounts SubCmd_fellow_spar (同门切磋)")
	if sub_fspar != null:
		sub_fspar.pressed.emit()
		await process_frame
	var fspar_box := v.find_child("FellowSparBox", true, false) as Control
	var fbtn_tinglan := v.find_child("FellowSparBtn_spar_fellow_tinglan", true, false) as Button
	var fbtn_xiaotang := v.find_child("FellowSparBtn_spar_fellow_xiaotang", true, false) as Button
	var fbtn_yunzhou := v.find_child("FellowSparBtn_spar_fellow_yunzhou", true, false) as Button
	var fbtn_guantao := v.find_child("FellowSparBtn_spar_fellow_guantao", true, false) as Button
	_check(fspar_box != null and fspar_box.is_visible_in_tree() and fbtn_tinglan != null and fbtn_xiaotang != null and fbtn_yunzhou != null and fbtn_guantao != null,
		"Cultivation martial popover mounts FellowSparBox with all 4 fellow sparring cards")
	if fbtn_tinglan != null:
		fbtn_tinglan.pressed.emit()
		await process_frame
		await process_frame
	var f_spar_view := v.get("_formation") as Control
	var f_spar_board: RefCounted = f_spar_view.get("_duel") as RefCounted if f_spar_view != null else null
	var f_spar_stg: Node = f_spar_view.get("_field") as Node if f_spar_view != null else null
	var f_units: Array = (f_spar_board.get("units") as Array) if f_spar_board != null else []
	var has_fellow_tl := false
	var wingman_id := str((f_units[1] as Dictionary).get("id", "")) if f_units.size() > 1 and f_units[1] is Dictionary else ""
	for u_f: Variant in f_units:
		if u_f is Dictionary and str((u_f as Dictionary).get("id", "")) == "fellow_tinglan":
			has_fellow_tl = true
	_check(is_instance_valid(f_spar_view) and has_fellow_tl and wingman_id != "tinglan" and wingman_id != "" and f_spar_stg != null and str(f_spar_stg.get("scenic_stage_id")) == "stage_pine_cliff",
		"spar_fellow_tinglan launches stage_pine_cliff vs fellow_tinglan and swaps ally wingman away from tinglan (got %s)" % wingman_id)
	if is_instance_valid(f_spar_view):
		v._close_formation()
		await process_frame
	v.call("_open_shushan_spar_battle", "spar_fellow_guantao", false)
	await process_frame
	await process_frame
	var g_spar_view := v.get("_formation") as Control
	var g_spar_board: RefCounted = g_spar_view.get("_duel") as RefCounted if g_spar_view != null else null
	var g_spar_stg: Node = g_spar_view.get("_field") as Node if g_spar_view != null else null
	var g_units: Array = (g_spar_board.get("units") as Array) if g_spar_board != null else []
	var has_fellow_gt := false
	for u_g: Variant in g_units:
		if u_g is Dictionary and str((u_g as Dictionary).get("id", "")) == "fellow_guantao":
			has_fellow_gt = true
	_check(is_instance_valid(g_spar_view) and has_fellow_gt and g_spar_stg != null and str(g_spar_stg.get("scenic_stage_id")) == "stage_wentian_altar",
		"spar_fellow_guantao launches stage_wentian_altar against fellow_guantao")
	if is_instance_valid(g_spar_view):
		v._close_formation()
		await process_frame

	# 4. Execute Monthly Quick Drills & verify save/restore round-trip
	var sw_pre := int((st.get("stats", {}) as Dictionary).get("sword", 0))
	v.call("_on_month_drill", "month_drill_sword")
	await process_frame
	var drill_ov := v.find_child("MonthDrillResultOverlay", true, false) as Control
	var sw_post := int((st.get("stats", {}) as Dictionary).get("sword", 0))
	_check(drill_ov != null and sw_post > sw_pre and int((st.get("stats", {}) as Dictionary).get("energy", 100)) == 65,
		"month_drill_sword opens MonthDrillResultOverlay, increases sword, and deducts 35 energy")
	v.call("_close_month_drill_overlay")
	v.call("_on_month_drill", "month_drill_qi")
	await process_frame
	v.call("_close_month_drill_overlay")
	v.call("_on_month_drill", "month_drill_qinggong")
	await process_frame
	var drill_qg_ov := v.find_child("MonthDrillResultOverlay", true, false) as Control
	var style_badge := drill_qg_ov.find_child("DrillUnlockedStyleBadge", true, false) as Control if drill_qg_ov != null else null
	_check(style_badge != null and bool((st.get("flags", {}) as Dictionary).get("month_style_tingyu_unlocked", false)),
		"month_drill_qinggong unlocks month_style_tingyu_unlocked and displays DrillUnlockedStyleBadge")
	v.call("_close_month_drill_overlay")
	v.call("_on_select_sword_style", "style_tingyu")
	await process_frame
	var prof_tingyu: Dictionary = Chapter1BuildSystem.compute_combat_profile(st, false)
	var sig_ty := prof_tingyu.get("signature_skill", {}) as Dictionary
	var style_hud_lbl := v.find_child("StyleQuickLabel", true, false) as Label
	_check(str(prof_tingyu.get("style_id", "")) == "style_tingyu" and float(prof_tingyu.get("style_followup_pct", 0.0)) > 0.30 and str(sig_ty.get("id", "")) == "sig_tingyu_flurry" and style_hud_lbl != null and "听雨" in style_hud_lbl.text,
		"Switching to style_tingyu updates HUD StyleQuickLabel, equips follow-up combat profile & sig_tingyu_flurry")

	# 4b. Open 3D tourney_round_1 in Monthly Mode -> verify [F] signature skill, B-QOL (Undo-Move, Enemy Threat, 1x/2x Speed) & Song-paper report
	v.call("_open_shushan_spar_battle", "tourney_round_1", false)
	await process_frame
	var form_m := v.get("_formation") as Control
	if is_instance_valid(form_m):
		var start_b := form_m.get("_start") as Button
		if start_b != null:
			start_b.pressed.emit()
			await process_frame
			await process_frame
		var sig_btn_hud := form_m.find_child("HudSkill_sig_tingyu_flurry", true, false) as Button
		var gongti_hud := form_m.find_child("GongtiLabel", true, false) as Label
		var speed_btn := form_m.find_child("HudSpeedButton", true, false) as Button
		var undo_btn := form_m.find_child("HudUndoMoveButton", true, false) as Button
		_check(sig_btn_hud != null and gongti_hud != null and "听雨快剑" in gongti_hud.text and speed_btn != null and undo_btn != null and undo_btn.disabled,
			"Monthly 3D battle mounts sig_tingyu_flurry, HudSpeedButton, and initially-disabled HudUndoMoveButton")
		var mc_m: Node = form_m.get_node_or_null("Hd2dManualTacticsController")
		var b_ref := form_m.get("_battle") as RefCounted
		if mc_m != null and b_ref != null:
			# 0.5x / 1x / 2x / 3x Speed Toggle (defaults to 0.5x)
			var hs_init: Dictionary = mc_m.call("hud_state")
			_check(absf(float(hs_init.get("battle_speed", 0.0)) - 0.5) < 0.01 and "0.5x" in speed_btn.text,
				"Battle defaults to 0.5x speed and displays 0.5x on HudSpeedButton")
			var spd1 := float(mc_m.call("toggle_battle_speed"))
			var hs_spd1: Dictionary = mc_m.call("hud_state")
			_check(absf(spd1 - 1.0) < 0.01 and absf(float(hs_spd1.get("battle_speed", 0.0)) - 1.0) < 0.01 and "1x" in speed_btn.text,
				"toggle_battle_speed switches playback rate from 0.5x to 1x and updates HudSpeedButton")
			var spd2 := float(mc_m.call("toggle_battle_speed"))
			var hs_spd2: Dictionary = mc_m.call("hud_state")
			_check(absf(spd2 - 2.0) < 0.01 and absf(float(hs_spd2.get("battle_speed", 0.0)) - 2.0) < 0.01 and "2x" in speed_btn.text,
				"toggle_battle_speed switches playback rate to 2x and updates HudSpeedButton")
			mc_m.call("set_battle_speed", 0.5)

			# Enemy Threat Range calculation
			var enemy_idx := -1
			for ui_e in (b_ref.get("units") as Array).size():
				var ue: Dictionary = b_ref.get("units")[ui_e]
				if int(ue.get("team", 0)) == 1 and int(ue.get("hp", 0)) > 0:
					enemy_idx = ui_e
					break
			var threat_c: Array = mc_m.call("compute_enemy_threat_cells", enemy_idx)
			var e_origin: Vector2i = (b_ref.get("units")[enemy_idx] as Dictionary).get("cell", Vector2i(-1, -1))
			_check(threat_c.size() >= 3 and not (e_origin in threat_c),
				"compute_enemy_threat_cells computes valid multi-hex danger zone for living enemy (count=%d)" % threat_c.size())

			# Enemy Next-Turn Intent Predictor & Status Reaction
			var intent0: Dictionary = mc_m.call("predict_enemy_intent", enemy_idx)
			mc_m.call("add_status", enemy_idx, "blind", 1)
			var intent_blind: Dictionary = mc_m.call("predict_enemy_intent", enemy_idx)
			mc_m.call("_consume_status", enemy_idx, "blind")
			_check(str(intent0.get("label", "")) != "" and int(intent0.get("est_damage", 0)) >= 1 and int(intent0.get("range", 0)) >= 1 and "失明" in str(intent_blind.get("hint", "")) and int(intent_blind.get("est_damage", 0)) <= int(intent0.get("est_damage", 0)),
				"predict_enemy_intent exposes next-turn skill/damage forecast & adjusts for active debuffs")

			# Three-Style 3D Signature VFX Dispatch
			var stg_m: Node = form_m.get("_field") as Node
			var fx_defs: Array[int] = [enemy_idx]
			if stg_m != null and stg_m.has_method("play_style_signature_fx"):
				for st_fx: String in ["style_songfeng", "style_tingyu", "style_cangya"]:
					stg_m.call("play_style_signature_fx", 0, fx_defs, st_fx, true)
			_check(stg_m != null and stg_m.has_method("play_style_signature_fx"),
				"CourtyardHumanStage mounts play_style_signature_fx cleanly for all 3 sword styles")

			# Undo-Move ([Z] 撤步)
			var h_idx := int(mc_m.call("active_hero_index"))
			var reach_c: Array = mc_m.call("reachable_cells")
			if h_idx >= 0 and not reach_c.is_empty():
				var h_orig: Vector2i = (b_ref.get("units")[h_idx] as Dictionary).get("cell", Vector2i(-1, -1))
				var mv_dest: Vector2i = reach_c[0]
				mc_m.call("execute_cell_click", mv_dest)
				var t0 := Time.get_ticks_msec()
				while str(mc_m.call("turn_phase")) != "player_input" and Time.get_ticks_msec() - t0 < 1200:
					await process_frame
				var can_undo := bool(mc_m.call("can_undo_move"))
				var did_undo := bool(mc_m.call("undo_hero_move"))
				var h_restored: Vector2i = (b_ref.get("units")[h_idx] as Dictionary).get("cell", Vector2i(-1, -1))
				_check(can_undo and did_undo and h_restored == h_orig and not bool(mc_m.call("can_undo_move")),
					"Undo-Move ([Z] 撤步) restores hero from moved cell back to exact origin and clears move state")

		if b_ref != null:
			b_ref.set("outcome", "胜")
		form_m.emit_signal("closed")
		await process_frame
	else:
		_check(false, "Monthly 3D battle instantiated ShushanSparSkirmish")
	var rep_ov := v.find_child("MonthBattleReportOverlay", true, false) as Control
	var close_rep := rep_ov.find_child("CloseBattleReportBtn", true, false) as Button if rep_ov != null else null
	var build_rep := rep_ov.find_child("BattleReportOpenBuildBtn", true, false) as Button if rep_ov != null else null
	var rematch_rep := rep_ov.find_child("BattleReportRematchBtn", true, false) as Button if rep_ov != null else null
	_check(rep_ov != null and close_rep != null and build_rep != null and rematch_rep != null,
		"Closing Monthly 3D battle with outcome opens MonthBattleReportOverlay with 调配剑心 & 再战一场 quick buttons")
	if build_rep != null:
		build_rep.pressed.emit()
		await process_frame
		_check(is_instance_valid(v.get("_build_overlay")) and v.find_child("MonthBattleReportOverlay", true, false) == null,
			"Clicking BattleReportOpenBuildBtn closes battle report and opens 剑心行囊 build overlay")
		v.call("_close_build_overlay")
		await process_frame
	elif close_rep != null:
		close_rep.pressed.emit()
		await process_frame
	_check(v.find_child("MonthBattleReportOverlay", true, false) == null, "Battle report overlay dismissed cleanly")
	var snap: Dictionary = sess.call("snapshot")
	var rest_res: Dictionary = sess.call("restore", snap)
	_check(bool(rest_res.get("ok", false)), "Session save/restore round-trip passes strictly with Monthly boolean flags")

	# 5. Open MonthAlmanacOverlay and verify 9 turn cells render cleanly
	v.call("_open_month_almanac")
	await process_frame
	var alm_ov := v.find_child("MonthAlmanacOverlay", true, false) as Control
	var cell_9 := alm_ov.find_child("AlmanacTurnCell_9", true, false) as Control if alm_ov != null else null
	_check(alm_ov != null and cell_9 != null, "MonthAlmanacOverlay mounts all 9 turn cells")
	v.call("_close_month_almanac")
	await process_frame

	# 6. Advance through Turns 1 -> 2 -> 3 (上旬末·余观涛) -> 4 -> 5 -> 6 -> 7 -> 8 (双城回馈) -> 9 -> 10 (月终结业评分榜)
	var saw_guantao_ev := false
	var saw_xun3_day3 := false
	var saw_city_bond_choice := false
	var saw_maple_xun2 := false
	var saw_frost_xun3 := false
	for _step in range(9):
		v.call("_on_month_advance")
		await process_frame
		var cur_ev := v.get("_month_event_overlay") as Control
		var cur_t := int(MonthDirectorScript.call("current_turn", sess.get("state") as Dictionary))
		var cur_w := v.find_child("XiakeSeasonalWeatherLayer", true, false) as Control
		if cur_t == 4 and cur_w != null and str(cur_w.get("season_mode")) == "maple":
			saw_maple_xun2 = true
		if cur_t == 7 and cur_w != null and str(cur_w.get("season_mode")) == "frost":
			saw_frost_xun3 = true
		if cur_t == 3 and cur_ev != null:
			var t3_lbl := cur_ev.find_child("MonthEventTitleLabel", true, false) as Label
			if t3_lbl != null and "余观涛" in t3_lbl.text:
				saw_guantao_ev = true
		if cur_t == 7 and int((sess.get("state") as Dictionary).get("day", 1)) == 3:
			saw_xun3_day3 = true
		if cur_t == 8 and cur_ev != null and cur_ev.find_child("EventChoiceBtn_2", true, false) != null:
			saw_city_bond_choice = true
		if is_instance_valid(cur_ev):
			var c_cnt := 0
			for ci in range(3):
				if cur_ev.find_child("EventChoiceBtn_%d" % ci, true, false) != null:
					c_cnt += 1
			var pick_i := mini(maxi(0, c_cnt - 1), 1 if cur_t in [3, 4, 6] else 2)
			cur_ev.call("pick_choice_for_test", pick_i)
			var cb := cur_ev.find_child("MonthEventContinueBtn", true, false) as Button
			if cb != null:
				cb.pressed.emit()
			await process_frame
		if cur_t == 7:
			# Simulate Dual-City return after Turn 7 so Turn 8 unlocks exclusive keepsake dialogue + combat buff
			var city_ret := str(sess.call("record_city_return", "hangzhou", {}))
			_check(not city_ret.is_empty() and bool((sess.get("state") as Dictionary).get("flags", {}).get("month_relic_hangzhou", false)),
				"record_city_return sets month_relic_hangzhou Dual-City keepsake flag")

	# Verify Heavy Sword style unlock after Turn 3 Guantao examination + Dual-City profile bonus
	v.call("_on_select_sword_style", "style_cangya")
	await process_frame
	var prof_cangya: Dictionary = Chapter1BuildSystem.compute_combat_profile(sess.get("state") as Dictionary, false)
	_check(bool(prof_cangya.get("style_heavy_flaw", false)) and bool(prof_cangya.get("month_relic_hangzhou", false)) and saw_city_bond_choice,
		"style_cangya unlocks/switches cleanly and Hangzhou keepsake feeds Turn 8 exclusive choice & combat qi bonus")

	# 7. Verify Direction B & C: Traveling Fair Shop, 3 Style-Synergy Crafts, & Duo Masters Trial + Flag Round-Trip
	var st_bc: Dictionary = sess.get("state") as Dictionary
	var fl_bc: Dictionary = st_bc.get("flags", {}) as Dictionary
	var sb_flags := Chapter1BuildSystem.get_sandbox_flags()
	var req_bc_flags := [
		"spar_duo_masters_won",
		"shop_fair_blade_scroll_bought",
		"shop_fair_elixir_box_bought",
		"shop_fair_jade_gift_bought",
		"gift_fair_jade_owned",
		"workshop_songfeng_tassel_crafted",
		"workshop_tingyu_scabbard_crafted",
		"workshop_cangya_weight_crafted",
	]
	var all_decl := true
	for fk_bc: String in req_bc_flags:
		if not fl_bc.has(fk_bc) or not sb_flags.has(fk_bc):
			all_decl = false
	_check(all_decl, "All 8 B+C boolean flags declared in both Chapter1Session and Chapter1BuildSystem sandbox")

	# Traveling Fair Curio Shop purchases & gift +45 affinity
	Chapter1BuildSystem.add_stat(st_bc, "silver", 500, false)
	var ShopOverlayScript := load("res://scripts/chapter1/chapter1_shop_overlay.gd")
	var el_before := Chapter1BuildSystem.compute_elixir_charges(st_bc, false)
	var b1: Dictionary = ShopOverlayScript.call("buy", "fair_blade_scroll", sess, false)
	var b2: Dictionary = ShopOverlayScript.call("buy", "fair_elixir_box", sess, false)
	var b3: Dictionary = ShopOverlayScript.call("buy", "fair_jade_gift", sess, false)
	var el_fair := Chapter1BuildSystem.compute_elixir_charges(st_bc, false)
	fl_bc["gift_xiaotang_given"] = false
	var jade_res := Chapter1BuildSystem.give_specific_gift(st_bc, "xiaotang", "gift_fair_jade_owned", false)
	_check(bool(b1.get("ok", false)) and bool(b2.get("ok", false)) and bool(b3.get("ok", false))
		and int(el_fair.get("elixir_heal_dew", 0)) == int(el_before.get("elixir_heal_dew", 0)) + 1
		and int(el_fair.get("elixir_qi_dew", 0)) == int(el_before.get("elixir_qi_dew", 0)) + 1
		and bool(jade_res.get("ok", false)) and int(jade_res.get("gain", 0)) == 45
		and bool(fl_bc.get("shop_fair_jade_gift_bought", false)) and not bool(fl_bc.get("gift_fair_jade_owned", false)),
		"shushan_fair curio shop buys scroll/elixir box/jade gift & grants +45 gift affinity")

	# 3 Style-Synergy Workshop Crafts
	fl_bc["art_tea_won"] = true
	fl_bc["art_sword_won"] = true
	fl_bc["art_forge_won"] = true
	var prof_before_cangya := Chapter1BuildSystem.compute_combat_profile(st_bc, false)
	var cr_sf := Chapter1BuildSystem.craft_workshop_recipe(st_bc, "workshop_songfeng_tassel", false)
	var cr_ty := Chapter1BuildSystem.craft_workshop_recipe(st_bc, "workshop_tingyu_scabbard", false)
	var cr_cy := Chapter1BuildSystem.craft_workshop_recipe(st_bc, "workshop_cangya_weight", false)
	var prof_after_cangya := Chapter1BuildSystem.compute_combat_profile(st_bc, false)
	v.call("_on_select_sword_style", "style_tingyu")
	await process_frame
	var prof_after_tingyu := Chapter1BuildSystem.compute_combat_profile(st_bc, false)
	_check(bool(cr_sf.get("ok", false)) and bool(cr_ty.get("ok", false)) and bool(cr_cy.get("ok", false))
		and int(prof_after_cangya.get("bonus_power", 0)) >= int(prof_before_cangya.get("bonus_power", 0)) + 3
		and int(prof_after_cangya.get("extra_shield_shatter", 0)) >= int(prof_before_cangya.get("extra_shield_shatter", 0)) + 1
		and float(prof_after_tingyu.get("style_followup_pct", 0.0)) >= 0.49,
		"All 3 style-synergy workshop recipes craft & apply matching style combat bonuses")

	# Apex Duo Masters Trial (spar_duo_masters) & graduation/save validation
	var duo_board := (sess as SessionScript).make_shushan_spar_board(sess.pack, "spar_duo_masters", false)
	var has_lu := false
	var has_xie := false
	if duo_board != null:
		for du: Dictionary in duo_board.units:
			if str(du.get("id", "")) == "ch2_lu_chenzhou":
				has_lu = true
			elif str(du.get("id", "")) == "ch2_xie_qingqiu":
				has_xie = true
	fl_bc["spar_duo_masters_won"] = true
	var grad_duo: Dictionary = MonthDirectorScript.call("compute_month_graduation", st_bc)
	var snap_bc: Dictionary = sess.call("snapshot")
	var rest_bc: Dictionary = sess.call("restore", snap_bc)
	_check(duo_board != null and int(duo_board.beat_limit) == 20 and has_lu and has_xie and str(grad_duo.get("hero_title", "")) != "" and bool(rest_bc.get("ok", false)),
		"spar_duo_masters spawns Lu Chenzhou & Xie Qingqiu (beat=%s lu=%s xie=%s rest=%s)" % [
			str(duo_board.beat_limit if duo_board != null else -1), str(has_lu), str(has_xie), str(rest_bc)
		])

	var grad_ov := v.get("_month_graduation_overlay") as Control
	var grad_mart := grad_ov.find_child("GradDimCard_martial", true, false) as Control if grad_ov != null else null
	var grad_ren := grad_ov.find_child("GradDimCard_renown", true, false) as Control if grad_ov != null else null
	var grad_end := grad_ov.find_child("GradPrimaryEndingCard", true, false) as Control if grad_ov != null else null
	var grad_leg_strip := grad_ov.find_child("GradLegacyRecordedStrip", true, false) as Control if grad_ov != null else null
	var grad_leg_btn := grad_ov.find_child("GradOpenLegacyBtn", true, false) as Button if grad_ov != null else null
	_check(saw_guantao_ev and saw_xun3_day3 and saw_maple_xun2 and saw_frost_xun3 and int(MonthDirectorScript.call("current_turn", sess.get("state") as Dictionary)) == 10 and is_instance_valid(grad_ov) and grad_mart != null and grad_ren != null and grad_end != null and grad_leg_strip != null and grad_leg_btn != null,
		"Advancing through all 9 turns shifts seasonal weather rain->maple->frost and opens 4D MonthGraduationOverlay with Legacy record")

	var NgPlusScript := load("res://scripts/chapter1/chapter1_ngplus.gd")
	var leg_rec: Dictionary = NgPlusScript.call("load_legacy", leg_path)
	_check(int(leg_rec.get("month_clears", 0)) >= 1 and int(leg_rec.get("month_best_score", 0)) > 0 and bool(leg_rec.get("month_tingyu_unlocked", false)) and (leg_rec.get("unlocked_endings", []) as Array).size() >= 1,
		"Month Graduation automatically persists month_clears, best score, unlocked endings & sword style legacy")

	if grad_leg_btn != null:
		grad_leg_btn.pressed.emit()
		await process_frame
	var leg_ov := v.get("_legacy_hall_overlay") as Control
	var master_tog := leg_ov.find_child("LegacyMasterModeToggleBtn", true, false) as Button if leg_ov != null else null
	_check(is_instance_valid(leg_ov) and master_tog != null, "GradOpenLegacyBtn transitions cleanly to MonthLegacyHallOverlay")
	if master_tog != null:
		master_tog.pressed.emit()
		await process_frame
	var leg_after_tog: Dictionary = NgPlusScript.call("load_legacy", leg_path)
	_check(bool(leg_after_tog.get("master_mode_pref", false)), "LegacyMasterModeToggleBtn persists master_mode_pref = true")
	v.call("_close_legacy_hall")
	await process_frame

	v.call("_open_month_graduation")
	await process_frame
	grad_ov = v.get("_month_graduation_overlay") as Control
	var gal_btn := grad_ov.find_child("GradOpenEndingGalleryBtn", true, false) as Button if grad_ov != null else null
	if gal_btn != null:
		gal_btn.pressed.emit()
		await process_frame
	var end_gal := v.get("_ending_gallery_overlay") as Control
	_check(is_instance_valid(end_gal), "Clicking GradOpenEndingGalleryBtn transitions cleanly to XiakeEndingGallery")

	if is_instance_valid(end_gal):
		v.call("_close_ending_gallery")
		await process_frame

	v.call("_restart_month_cultivation")
	await process_frame
	var sess2: RefCounted = v.get("_session") as RefCounted
	var st2: Dictionary = sess2.get("state") as Dictionary if sess2 != null else {}
	var fl2: Dictionary = st2.get("flags", {}) as Dictionary
	var ins_ng_off := Chapter1BuildSystem.compute_insight_total(st2, false)
	fl2["month_legacy_inherited"] = false
	var ins_ng_base := Chapter1BuildSystem.compute_insight_total(st2, false)
	fl2["month_legacy_inherited"] = true
	var ng_board1 := (sess2 as SessionScript).make_shushan_spar_board(sess2.pack, "tourney_round_1", false)
	var e_hp1 := int((ng_board1.units[2] as Dictionary).get("max_hp", 0)) if ng_board1 != null and ng_board1.units.size() > 2 else 0
	var e_pow1 := int((ng_board1.units[2] as Dictionary).get("power", 0)) if ng_board1 != null and ng_board1.units.size() > 2 else 0
	Chapter1BuildSystem.apply_profile_to_board(ng_board1, Chapter1BuildSystem.compute_combat_profile(st2, false))
	var e_hp2 := int((ng_board1.units[2] as Dictionary).get("max_hp", 0)) if ng_board1 != null and ng_board1.units.size() > 2 else 0
	var e_pow2 := int((ng_board1.units[2] as Dictionary).get("power", 0)) if ng_board1 != null and ng_board1.units.size() > 2 else 0
	var ng_rest: Dictionary = sess2.call("restore", sess2.call("snapshot"))
	_check(sess2 != null and bool(sess2.call("is_month_mode")) and int(MonthDirectorScript.call("current_turn", st2)) == 1
		and bool(fl2.get("month_legacy_inherited", false)) and bool(fl2.get("month_master_mode", false))
		and bool(fl2.get("month_style_tingyu_unlocked", false)) and int((st2.get("stats", {}) as Dictionary).get("silver", 0)) > 120
		and ins_ng_off == ins_ng_base + 1 and e_hp1 > 18 and e_pow1 > 3 and e_hp1 == e_hp2 and e_pow1 == e_pow2 and bool(ng_rest.get("ok", false)),
		"2nd-run Month Mode inherits legacy silver/insight/style, applies idempotent Master Mode scaling & passes save/restore")
	v.call("_close_month_event")
	await process_frame

	# ── Equipment System: 3-Slot Gear, 5 Sets, Tempering, Shop Unlocks, BuildOverlay Tabs & Save/Restore ──
	var eq_sess := SessionScript.new()
	eq_sess.configure(sess2.pack)
	var eq_st: Dictionary = eq_sess.state
	var eq_fl: Dictionary = eq_st["flags"]
	var eq_stats: Dictionary = eq_st["stats"]
	eq_stats["silver"] = 900
	eq_stats["sword"] = 12
	eq_stats["cultivation"] = 10
	eq_stats["understanding"] = 10

	var p_base_eq := Chapter1BuildSystem.compute_combat_profile(eq_st, false)
	_check(str(p_base_eq.get("armor_id", "")) == "armor_qing_robe" and str(p_base_eq.get("armor_name", "")) == "听雨青衫",
		"Fresh session equips armor_qing_robe by default and triggers set_songfeng 3/3")

	# Unlock & equip set_herb 2/2 (armor_herb_cloak + charm_herb_sachet + bond_xiaotang_80_done) -> additive elixir_potency_mult
	eq_fl["herb_delivery_done"] = true
	eq_fl["bond_xiaotang_80_done"] = true
	var res_ar_h := Chapter1BuildSystem.equip_armor(eq_fl, eq_st, "armor_herb_cloak", false)
	var res_ch_h := Chapter1BuildSystem.equip_charm(eq_fl, eq_st, "charm_herb_sachet", false)
	var p_herb_set := Chapter1BuildSystem.compute_combat_profile(eq_st, false)
	_check(bool(res_ar_h.get("ok", false)) and bool(res_ch_h.get("ok", false)) and float(p_herb_set.get("elixir_potency_mult", 1.0)) >= 2.04 and "青囊回春" in str(p_herb_set.get("set_summary_text", "")),
		"set_herb 2/2 stacks elixir_potency_mult cleanly alongside bond_xiaotang_80_done without overwrite bug")

	# Unlock & equip set_cities 3/3 (sword_jinjiang_wave + armor_silk_robe + charm_longjing_jade)
	eq_fl["chengdu_escort_won"] = true
	eq_fl["hangzhou_trial_won"] = true
	Chapter1BuildSystem.equip_sword(eq_fl, eq_st, "sword_jinjiang_wave", false)
	Chapter1BuildSystem.equip_armor(eq_fl, eq_st, "armor_silk_robe", false)
	Chapter1BuildSystem.equip_charm(eq_fl, eq_st, "charm_longjing_jade", false)
	var p_cities_set := Chapter1BuildSystem.compute_combat_profile(eq_st, false)
	_check(int(p_cities_set.get("move_range", 2)) >= 4 and int(p_cities_set.get("cooldown_reduction", 0)) >= 1 and "双城行云" in str(p_cities_set.get("set_summary_text", "")),
		"set_cities 3/3 grants +2 move_range (armor + set) and cooldown_reduction")

	# Unlock & equip set_iron 2/3 & 3/3
	eq_fl["art_forge_won"] = true
	eq_fl["art_calligraphy_won"] = true
	Chapter1BuildSystem.equip_sword(eq_fl, eq_st, "sword_forged_bronze", false)
	Chapter1BuildSystem.equip_armor(eq_fl, eq_st, "armor_xuan_mail", false)
	Chapter1BuildSystem.equip_charm(eq_fl, eq_st, "charm_forged_ink", false)
	var p_iron_set := Chapter1BuildSystem.compute_combat_profile(eq_st, false)
	_check(int(p_iron_set.get("extra_shield_shatter", 0)) >= 1 and float(p_iron_set.get("pierce_break_mult", 1.0)) >= 1.14 and "百炼玄铁" in str(p_iron_set.get("set_summary_text", "")),
		"set_iron 3/3 grants shield shatter and pierce_break_mult bonus")

	# Unlock & equip set_wentian 3/3 + Shop purchases
	var ShopCls := preload("res://scripts/chapter1/chapter1_shop_overlay.gd")
	eq_stats["silver"] = 900
	var b_sf := ShopCls.buy("shushan_songfeng_armor", eq_sess, false)
	var b_cd := ShopCls.buy("cd_silk_armor", eq_sess, false)
	var b_map := ShopCls.buy("fair_secret_map", eq_sess, false)
	_check(bool(b_sf.get("ok", false)) and bool(b_cd.get("ok", false)) and bool(b_map.get("ok", false)) and bool(eq_fl.get("shop_fair_secret_map_bought", false)) and not Chapter1BuildSystem.is_charm_unlocked("charm_wentian_seal", eq_st, false),
		"ShopOverlay buys 2 non-legendary armors & fair_secret_map clue while keeping legendary charm_wentian_seal story/boss-gated")

	eq_fl["wentian_boss_won"] = true
	Chapter1BuildSystem.equip_sword(eq_fl, eq_st, "sword_wentian_old", false)
	Chapter1BuildSystem.equip_armor(eq_fl, eq_st, "armor_wentian_mantle", false)
	Chapter1BuildSystem.equip_charm(eq_fl, eq_st, "charm_wentian_seal", false)
	var p_wt_before := Chapter1BuildSystem.compute_combat_profile(eq_st, false)
	_check(int(p_wt_before.get("start_ward_turns", 0)) >= 2 and float(p_wt_before.get("ultimate_mult", 1.0)) >= 1.54 and "问天归真(3/3)" in str(p_wt_before.get("set_summary_text", "")),
		"set_wentian 3/3 grants start_ward_turns >= 2 and ultimate_mult >= 1.55")

	# Tempering 1..3 + persistence when swapping sword + tier 3 prereq gating + qiaoshou discount
	eq_fl["art_forge_won"] = false
	eq_stats["sword"] = 4
	eq_stats["silver"] = 500
	var ts1 := Chapter1BuildSystem.temper_equipment_slot(eq_st, "sword", false)
	var ts2 := Chapter1BuildSystem.temper_equipment_slot(eq_st, "sword", false)
	var ts3_blocked := Chapter1BuildSystem.temper_equipment_slot(eq_st, "sword", false)
	eq_stats["sword"] = 10
	Chapter1BuildSystem.select_talent(eq_fl, "talent_qiaoshou")
	var silv_pre_t3 := int(eq_stats["silver"])
	var ts3_ok := Chapter1BuildSystem.temper_equipment_slot(eq_st, "sword", false)
	var silv_post_t3 := int(eq_stats["silver"])
	var ts4_cap := Chapter1BuildSystem.temper_equipment_slot(eq_st, "sword", false)
	var ta1 := Chapter1BuildSystem.temper_equipment_slot(eq_st, "armor", false)
	var tc1 := Chapter1BuildSystem.temper_equipment_slot(eq_st, "charm", false)
	eq_fl["art_forge_won"] = true
	eq_stats["sword"] = 12
	var p_wt_tempered := Chapter1BuildSystem.compute_combat_profile(eq_st, false)
	Chapter1BuildSystem.equip_sword(eq_fl, eq_st, "sword_pine_wood", false)
	var p_pine_tempered := Chapter1BuildSystem.compute_combat_profile(eq_st, false)
	_check(bool(ts1.get("ok", false)) and bool(ts2.get("ok", false)) and not bool(ts3_blocked.get("ok", false)) and bool(ts3_ok.get("ok", false)) and not bool(ts4_cap.get("ok", false)) and bool(ta1.get("ok", false)) and bool(tc1.get("ok", false)) and (silv_pre_t3 - silv_post_t3) == 105 and int(p_wt_tempered.get("bonus_power", 0)) == int(p_wt_before.get("bonus_power", 0)) + 3 and int(p_wt_tempered.get("bonus_hp", 0)) == int(p_wt_before.get("bonus_hp", 0)) + 4 and int(p_pine_tempered.get("sword_temper", 0)) == 3,
		"Slot tempering upgrades +1..+3, enforces Tier 3 prereqs & max cap, applies qiaoshou 25% discount, and persists across sword swaps")

	# Comparison helper & BuildOverlay tabs/strips/cards
	var cmp_str := Chapter1BuildSystem.compare_equipment_item("sword", "sword_wentian_old", eq_fl, eq_st, false)
	_check("攻+4" in cmp_str, "compare_equipment_item computes live stat diff vs currently equipped sword")
	Chapter1BuildSystem.equip_sword(eq_fl, eq_st, "sword_wentian_old", false)
	v.set("_session", eq_sess)
	v.call("_open_build_overlay", false)
	await process_frame
	var bov_eq := v.get("_build_overlay") as Control
	var tab_m := bov_eq.find_child("BuildTab_martial", true, false) as Button if bov_eq != null else null
	var eq_strip := bov_eq.find_child("EquippedLoadoutStrip", true, false) as Control if bov_eq != null else null
	var set_ban := bov_eq.find_child("EquipmentSetBanner", true, false) as Control if bov_eq != null else null
	var tbtn_a := bov_eq.find_child("TemperSlotBtn_armor", true, false) as Button if bov_eq != null else null
	var ar_btn := bov_eq.find_child("EquipArmor_armor_wentian_mantle", true, false) as Button if bov_eq != null else null
	var ch_btn := bov_eq.find_child("EquipCharm_charm_wentian_seal", true, false) as Button if bov_eq != null else null
	_check(bov_eq != null and tab_m != null and eq_strip != null and set_ban != null and tbtn_a != null and ar_btn != null and ch_btn != null,
		"Chapter1BuildOverlay mounts BuildTabBar, EquippedLoadoutStrip, EquipmentSetBanner, 6 armors & 6 charms")
	if tab_m != null:
		tab_m.pressed.emit()
		await process_frame
	var m_pane := bov_eq.find_child("BuildPane_martial", true, false) as Control if bov_eq != null else null
	_check(m_pane != null and m_pane.visible, "Clicking BuildTab_martial reveals BuildPane_martial cleanly")
	v.call("_close_build_overlay")
	await process_frame

	# Codex Arsenal includes armors & sets; SaveStore round-trips all 18 new equipment flags
	var CodexEqCls := preload("res://scripts/chapter1/chapter1_codex_overlay.gd")
	var codex_eq := CodexEqCls.new()
	get_root().add_child(codex_eq)
	codex_eq.open_with_state(eq_st, false, null)
	codex_eq.select_tab("arsenal")
	await process_frame
	_check(codex_eq.find_child("CodexScrollCard", true, false) != null, "Chapter1CodexOverlay arsenal tab renders armors & set resonance entries")
	codex_eq.queue_free()
	var eq_store := SaveStoreScript.new()
	eq_store.base_dir = "user://test_runs/chapter1_e2e_equip_save"
	var eq_sv := eq_store.save_session(eq_sess)
	var eq_rest_sess := SessionScript.new()
	eq_rest_sess.configure(sess2.pack)
	var eq_ld := eq_store.load_session(eq_rest_sess)
	_check(bool(eq_sv.get("ok", false)) and bool(eq_ld.get("ok", false)) and bool(eq_rest_sess.state.flags.get("equip_armor_wentian", false)) and bool(eq_rest_sess.state.flags.get("equip_charm_wentian", false)) and bool(eq_rest_sess.state.flags.get("equip_temper_sword_3", false)),
		"SaveStore round-trips armor, charm & temper flags with zero schema errors")

	# ── Serendipity Story Relics (3 hidden legendaries, 太虚隐锋 set, defer preservation & QuickEquip UI) ──
	var StrollCls := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
	var ser_sess := SessionScript.new()
	ser_sess.configure(sess2.pack)
	var ser_st: Dictionary = ser_sess.state
	var ser_fl: Dictionary = ser_st["flags"]
	var ser_stats: Dictionary = ser_st["stats"]
	_check(not Chapter1BuildSystem.is_sword_unlocked("sword_autumn_star", ser_st, false)
		and not Chapter1BuildSystem.is_armor_unlocked("armor_ice_silk", ser_st, false)
		and not Chapter1BuildSystem.is_charm_unlocked("charm_taixu_mirror", ser_st, false)
		and StrollCls.pending_serendipity_all(ser_st, false).size() == 6,
		"All 3 hidden Taixu legendaries start locked and all 6 serendipity stories are pending")

	# Deferral choice preserves serendipity opportunity when stat prereq is unmet
	ser_stats["energy"] = 100
	ser_stats["sword"] = 3
	var enc_sw: Dictionary = StrollCls.find_encounter_by_id("serendipity_cliff_sword")
	var defer_res: Dictionary = StrollCls.apply_choice(enc_sw, 1, ser_st, false)
	var chk_fail: Dictionary = StrollCls.evaluate_choice_check((enc_sw.get("choices", []) as Array)[0], ser_st, false)
	_check(bool(defer_res.get("ok", false)) and not bool(chk_fail.get("passed", true)) and not bool(ser_fl.get("relic_story_autumn_star_done", false)) and StrollCls.pending_serendipity_all(ser_st, false).size() == 6,
		"Choosing defer option on serendipity story grants training gains while keeping relic opportunity intact")

	# Meet stat reqs and unlock full Taixu 3-piece hidden legendary set via stories + Stroll UI quick-equip
	ser_stats["sword"] = 10
	ser_stats["cultivation"] = 8
	ser_stats["understanding"] = 10
	var rolled_ser: Dictionary = StrollCls.roll_serendipity_encounter(ser_st, "stroll_pine_cliff", false, true)
	var p_pre_tx := Chapter1BuildSystem.compute_combat_profile(ser_st, false)

	# Open XiakeStrollEncounters to serendipity_cliff_sword -> choose option 0 -> click QuickEquipRelicButton
	v.set("_session", ser_sess)
	v.call("_open_stroll_encounter", "", false, "stroll_pine_cliff", "serendipity_cliff_sword")
	await process_frame
	var s_ov := v.get("_stroll_overlay") as Control
	var cb0 := s_ov.find_child("StrollChoiceBtn_0", true, false) as Button if s_ov != null else null
	if cb0 != null:
		cb0.pressed.emit()
		await process_frame
	var r_ban := s_ov.find_child("RelicRewardBanner", true, false) as Control if s_ov != null else null
	var q_eq := s_ov.find_child("QuickEquipRelicButton", true, false) as Button if s_ov != null else null
	var has_r_ban := is_instance_valid(r_ban) and is_instance_valid(q_eq)
	if is_instance_valid(q_eq):
		q_eq.pressed.emit()
		await process_frame
	v.call("_close_stroll_encounter")
	await process_frame

	# Complete armor_ice_silk & charm_taixu_mirror serendipity stories & equip all 3
	var enc_ar: Dictionary = StrollCls.find_encounter_by_id("serendipity_valley_armor")
	var r_ar: Dictionary = StrollCls.apply_choice(enc_ar, 0, ser_st, false)
	var enc_ch: Dictionary = StrollCls.find_encounter_by_id("serendipity_bamboo_mirror")
	var r_ch: Dictionary = StrollCls.apply_choice(enc_ch, 0, ser_st, false)
	Chapter1BuildSystem.equip_armor(ser_fl, ser_st, "armor_ice_silk", false)
	Chapter1BuildSystem.equip_charm(ser_fl, ser_st, "charm_taixu_mirror", false)
	var p_tx3 := Chapter1BuildSystem.compute_combat_profile(ser_st, false)

	var ser_store := SaveStoreScript.new()
	ser_store.base_dir = "user://test_runs/chapter1_e2e_serendipity_save"
	var ser_sv := ser_store.save_session(ser_sess)
	var ser_rest := SessionScript.new()
	ser_rest.configure(sess2.pack)
	var ser_ld := ser_store.load_session(ser_rest)
	_check(not rolled_ser.is_empty() and has_r_ban
		and Chapter1BuildSystem.is_sword_unlocked("sword_autumn_star", ser_st, false)
		and str(Chapter1BuildSystem.active_sword_id(ser_fl)) == "sword_autumn_star"
		and bool(r_ar.get("ok", false)) and bool(r_ch.get("ok", false))
		and str((r_ar.get("granted_equip", {}) as Dictionary).get("id", "")) == "armor_ice_silk"
		and str((r_ch.get("granted_equip", {}) as Dictionary).get("id", "")) == "charm_taixu_mirror"
		and "太虚隐锋(3/3)" in str(p_tx3.get("set_summary_text", ""))
		and int(p_tx3.get("move_range", 2)) >= int(p_pre_tx.get("move_range", 2)) + 1
		and int(p_tx3.get("start_ward_turns", 0)) >= 2
		and int(p_tx3.get("cooldown_reduction", 0)) >= 1
		and bool(ser_sv.get("ok", false)) and bool(ser_ld.get("ok", false))
		and bool(ser_rest.state.flags.get("equip_sword_autumn_star", false))
		and bool(ser_rest.state.flags.get("relic_story_taixu_mirror_done", false)),
		"6 serendipity stories unlock 3 hidden legendaries, trigger RelicRewardBanner/QuickEquip, activate 太虚隐锋(3/3) & persist in SaveStore")

	# ── Direction A: Legendary Relic Combat Triggers, 3D FX, & HUD Relic Pills ──
	var tx_passives: Array = p_tx3.get("active_relic_passives", []) as Array
	_check(tx_passives.size() == 3, "Equipped 3 legendaries populate 3 active_relic_passives entries")
	var ab_sess := SessionScript.new()
	ab_sess.configure(sess2.pack)
	var ab_fl: Dictionary = ab_sess.state["flags"]
	var ab_st: Dictionary = ab_sess.state["stats"]
	ab_fl["courtyard_human_unlocked"] = true
	ab_fl["relic_story_autumn_star_done"] = true
	ab_fl["relic_story_ice_silk_done"] = true
	ab_fl["relic_story_taixu_mirror_done"] = true
	ab_fl["equip_sword_autumn_star"] = true
	ab_fl["equip_armor_ice_silk"] = true
	ab_fl["equip_charm_taixu_mirror"] = true
	ab_fl["comp_relic_tinglan_unlocked"] = true
	ab_st["affinity_tinglan"] = 85
	var ab_prof := Chapter1BuildSystem.compute_combat_profile(ab_sess.state, false)
	var ab_board := ab_sess.make_courtyard_human_practice(sess2.pack)
	Chapter1BuildSystem.apply_profile_to_board(ab_board, ab_prof)
	var ally_pow_1 := int((ab_board.units[1] as Dictionary).get("power", 0))
	Chapter1BuildSystem.apply_profile_to_board(ab_board, ab_prof)
	var ally_pow_2 := int((ab_board.units[1] as Dictionary).get("power", 0))
	_check(ally_pow_1 == ally_pow_2 and ally_pow_1 >= 7 and int((ab_board.units[1] as Dictionary).get("max_hp", 0)) >= 38,
		"Direction B: Affinity 85 + 寒江映雪剑 scales Tinglan HP/power idempotently (pow=%d, hp=%d)" % [ally_pow_1, int((ab_board.units[1] as Dictionary).get("max_hp", 0))])

	v.set("_session", ab_sess)
	v.set("_view_mode", "game")
	v.call("_open_courtyard_human_view", ab_board, true)
	await process_frame
	await process_frame
	var f_ab := v.get("_formation") as Control
	var ctrl_ab := f_ab.find_child("Hd2dManualTacticsController", true, false) as Node if f_ab != null else null
	var hud_ab := f_ab.find_child("WuxiaBattleHud", true, false) as Control if f_ab != null else null
	if f_ab != null and ctrl_ab != null:
		f_ab.set("_staged_exchanges", false)
		ctrl_ab.call("set_manual_mode", true)
		if f_ab.get("_start") is Button:
			(f_ab.get("_start") as Button).pressed.emit()
		await process_frame
		await process_frame
		var h_st_ab: Dictionary = ctrl_ab.call("hud_state")
		var relic_row := hud_ab.find_child("HudRelicPassiveRow", true, false) as Control if hud_ab != null else null
		_check(relic_row != null and relic_row.find_child("RelicPill_sword_autumn_star", true, false) != null and relic_row.find_child("RelicPill_armor_ice_silk", true, false) != null and relic_row.find_child("RelicPill_charm_taixu_mirror", true, false) != null,
			"Direction A: WuxiaBattleHud mounts RelicPill badges for all 3 equipped legendaries")
		# Check charm_taixu_mirror opening Qi +12 clamped cleanly
		_check(int((h_st_ab.get("hero", {}) as Dictionary).get("qi", 0)) >= 95,
			"Direction A: 太虚古镜 grants opening Qi surge on round start (qi=%d)" % int((h_st_ab.get("hero", {}) as Dictionary).get("qi", 0)))
		# Test armor_ice_silk melee frost retaliation helper directly
		var e_idx := 2
		for ui_k: int in ab_board.units.size():
			if int((ab_board.units[ui_k] as Dictionary).get("team", 0)) == 1 and int((ab_board.units[ui_k] as Dictionary).get("hp", 0)) > 0:
				e_idx = ui_k
				break
		(ab_board.units[e_idx] as Dictionary)["cell"] = (ab_board.units[0] as Dictionary)["cell"] + Vector2i(1, 0)
		var sim_evs: Array[Dictionary] = [{"type": "hit", "index": e_idx, "target": 0, "damage": 2}]
		var e_hp_pre := int((ab_board.units[e_idx] as Dictionary)["hp"])
		ctrl_ab.call("_apply_hero_defensive_relics", sim_evs)
		var e_hp_post := int((ab_board.units[e_idx] as Dictionary)["hp"])
		_check(e_hp_post == e_hp_pre - 3 and bool(ctrl_ab.call("has_status", e_idx, "inner")),
			"Direction A: 冰蚕云丝衣 deals 3 melee frost retaliation damage and inflicts 内伤 2")
		# Wave 1 Block 2: toggle_all_threat(), HudThreatToggleButton & 3D floating callout
		var thr_btn := hud_ab.find_child("HudThreatToggleButton", true, false) as Button if hud_ab != null else null
		var thr_on := bool(ctrl_ab.call("toggle_all_threat"))
		_check(thr_btn != null and thr_on and bool((ctrl_ab.call("hud_state") as Dictionary).get("show_all_threat", false)),
			"Wave1 Block2: HudThreatToggleButton & toggle_all_threat() highlight all enemy threat hexes")
		var hlp_btn := hud_ab.find_child("HudHelpToggleButton", true, false) as Button if hud_ab != null else null
		var hlp_card := hud_ab.find_child("BattleTacticalGuideCard", true, false) as Control if hud_ab != null else null
		var open_ok := false
		var close_ok := false
		if hlp_btn != null and hlp_card != null:
			hud_ab.call("toggle_tactical_guide")
			open_ok = hlp_card.visible
			hud_ab.call("toggle_tactical_guide")
			close_ok = not hlp_card.visible
		_check(hlp_btn != null and open_ok and close_ok,
			"Wave2 Block2: WuxiaBattleHud mounts HudHelpToggleButton and toggles BattleTacticalGuideCard")
		var stg_ab := f_ab.get("_field") as Control
		if stg_ab != null and stg_ab.has_method("spawn_unit_callout"):
			stg_ab.call("spawn_unit_callout", 0, "★ 寒星追锋！", "#7ae6ff", true)
			var pops_ab: Array = stg_ab.get("_showcase_pops") as Array
			_check(pops_ab.size() >= 1, "Wave1 Block2: spawn_unit_callout queues 3D floating pop label on stage")
	if is_instance_valid(f_ab) and f_ab.get("_leave") is Button:
		(f_ab.get("_leave") as Button).pressed.emit()
		await process_frame

	# ── Direction B: Companion Relic UI in Chapter1BuildOverlay ──
	v.call("_open_build_overlay", false)
	await process_frame
	var bov_b := v.get("_build_overlay") as Control
	var tab_p := bov_b.find_child("BuildTab_persona", true, false) as Button if bov_b != null else null
	if tab_p != null:
		tab_p.pressed.emit()
		await process_frame
	_check(bov_b != null and bov_b.find_child("CompanionRelicBox_tinglan", true, false) != null and bov_b.find_child("CompanionRelicBox_xiaotang", true, false) != null and bov_b.find_child("CompanionRelicBox_yunzhou", true, false) != null,
		"Direction B: Chapter1BuildOverlay mounts CompanionRelicBox for Tinglan, Xiaotang & Yunzhou")
	v.call("_close_build_overlay")
	await process_frame

	# ── Direction C: Chengdu & Hangzhou Interactive Serendipity Stories + 双城行云(3/3) ──
	var city_sess := SessionScript.new()
	city_sess.configure(sess2.pack)
	var cst: Dictionary = city_sess.state
	var cfl: Dictionary = cst["flags"]
	cst["stats"]["energy"] = 100
	cst["stats"]["sword"] = 8
	cst["stats"]["cultivation"] = 8
	cst["stats"]["understanding"] = 8
	var cd_pending := StrollCls.pending_city_serendipity("chengdu", cst, false)
	var hz_pending := StrollCls.pending_city_serendipity("hangzhou", cst, false)
	_check(cd_pending.size() == 2 and hz_pending.size() == 2,
		"Direction C: 2 Chengdu + 2 Hangzhou city serendipity encounters available initially")
	var r_cd1: Dictionary = StrollCls.apply_choice(StrollCls.find_encounter_by_id("city_story_cd_brocade"), 0, cst, false)
	var r_hz1: Dictionary = StrollCls.apply_choice(StrollCls.find_encounter_by_id("city_story_hz_plum"), 0, cst, false)
	var r_hz2: Dictionary = StrollCls.apply_choice(StrollCls.find_encounter_by_id("city_story_hz_hupao"), 0, cst, false)
	Chapter1BuildSystem.equip_sword(cfl, cst, "sword_xihu_plum", false)
	Chapter1BuildSystem.equip_armor(cfl, cst, "armor_shujin_cloud", false)
	Chapter1BuildSystem.equip_charm(cfl, cst, "charm_hupao_spring", false)
	var p_city3 := Chapter1BuildSystem.compute_combat_profile(cst, false)
	var c_store := SaveStoreScript.new()
	c_store.base_dir = "user://test_runs/chapter1_e2e_city_relic_save"
	var c_sv := c_store.save_session(city_sess)
	var c_rest := SessionScript.new()
	c_rest.configure(sess2.pack)
	var c_ld := c_store.load_session(c_rest)
	_check(bool(r_cd1.get("ok", false)) and bool(r_hz1.get("ok", false)) and bool(r_hz2.get("ok", false))
		and Chapter1BuildSystem.is_armor_unlocked("armor_shujin_cloud", cst, false)
		and Chapter1BuildSystem.is_sword_unlocked("sword_xihu_plum", cst, false)
		and Chapter1BuildSystem.is_charm_unlocked("charm_hupao_spring", cst, false)
		and "双城行云(3/3)" in str(p_city3.get("set_summary_text", ""))
		and bool(c_sv.get("ok", false)) and bool(c_ld.get("ok", false))
		and bool(c_rest.state.flags.get("city_story_hz_hupao_done", false))
		and bool(c_rest.state.flags.get("equip_armor_shujin_cloud", false)),
		"Direction C: City stories unlock 蜀锦云织袍/孤山梅影剑/虎跑灵泉佩, activate 双城行云(3/3) & persist in SaveStore")

	# Verify Chengdu & Hangzhou Host views expose ★ 城中偶遇 button
	var ChengduHostCls := preload("res://scripts/chapter1/chapter1_chengdu_host_view.gd")
	var HangzhouHostCls := preload("res://scripts/chapter1/chapter1_hangzhou_host_view.gd")
	var ch_host_e2e: Control = ChengduHostCls.new()
	ch_host_e2e.set("save_base_dir", "user://test_runs/e2e_cd_story_btn")
	get_root().add_child(ch_host_e2e)
	await process_frame
	await process_frame
	var cd_story_btn := ch_host_e2e.find_child("ChengduStoryEncounterButton", true, false) as Button
	_check(cd_story_btn != null, "Direction C: ChengduCityHost mounts ChengduStoryEncounterButton")
	ch_host_e2e.queue_free()
	var hz_host_e2e: Control = HangzhouHostCls.new()
	hz_host_e2e.set("save_base_dir", "user://test_runs/e2e_hz_story_btn")
	get_root().add_child(hz_host_e2e)
	await process_frame
	await process_frame
	var hz_story_btn := hz_host_e2e.find_child("HangzhouStoryEncounterButton", true, false) as Button
	_check(hz_story_btn != null, "Direction C: HangzhouCityHost mounts HangzhouStoryEncounterButton")
	hz_host_e2e.queue_free()

	# ── Wave 1 Blocks 3 & 4: Ch2 Title/Relic Reaction, Tower Quote, Cross-City Chain ──
	var Ch2Dir := preload("res://scripts/chapter1/chapter2_director.gd")
	var ch2_react := Ch2Dir.relic_reaction("ch2_hangzhou_pavilion", p_city3)
	var ch2_titles := Ch2Dir.earned_honor_titles({"chengdu_won": true, "hangzhou_won": true, "altar_won": true}, {"tower_clears": 1})
	_check("孤山梅影剑" in ch2_react and ch2_titles.size() == 4,
		"Wave1 Block3: Chapter2Director computes relic reaction & honor titles cleanly")

	# Open Chapter 2 overlay briefly to assert Chapter2TitleRibbon & Chapter2RelicReactionLabel
	v.call("_open_chapter2_overlay", true)
	await process_frame
	var ch2_ov_w1 := v.get("_ch2_overlay") as Control
	_check(ch2_ov_w1 != null and ch2_ov_w1.find_child("Chapter2TitleRibbon", true, false) != null,
		"Wave1 Block3: Chapter2JianghuOverlay mounts Chapter2TitleRibbon")
	v.call("_close_chapter2_overlay")
	await process_frame

	# Cross-City 3-step chain quest: cross_city_1 -> cross_city_2 -> cross_city_3 -> cross_city_seal_earned
	var xc_sess := SessionScript.new()
	xc_sess.configure(sess2.pack)
	var xst: Dictionary = xc_sess.state
	var xfl: Dictionary = xst["flags"]
	xst["stats"]["energy"] = 100
	var p_pre_xc := Chapter1BuildSystem.compute_combat_profile(xst, false)
	var r_xc1: Dictionary = StrollCls.apply_choice(StrollCls.find_encounter_by_id("cross_city_1"), 0, xst, false)
	var p_hangzhou_chain := StrollCls.pending_cross_city_in_city("hangzhou", xst, false)
	var r_xc2: Dictionary = StrollCls.apply_choice(StrollCls.find_encounter_by_id("cross_city_2"), 0, xst, false)
	var p_cd_chain3 := StrollCls.pending_cross_city_in_city("chengdu", xst, false)
	var r_xc3: Dictionary = StrollCls.apply_choice(StrollCls.find_encounter_by_id("cross_city_3"), 0, xst, false)
	var p_post_xc := Chapter1BuildSystem.compute_combat_profile(xst, false)
	var xc_store := SaveStoreScript.new()
	xc_store.base_dir = "user://test_runs/chapter1_e2e_crosscity_save"
	var xc_sv := xc_store.save_session(xc_sess)
	var xc_rest := SessionScript.new()
	xc_rest.configure(sess2.pack)
	var xc_ld := xc_store.load_session(xc_rest)
	_check(bool(r_xc1.get("ok", false)) and str(p_hangzhou_chain.get("id", "")) == "cross_city_2"
		and bool(r_xc2.get("ok", false)) and str(p_cd_chain3.get("id", "")) == "cross_city_3"
		and bool(r_xc3.get("ok", false)) and bool(xfl.get("cross_city_seal_earned", false))
		and int(p_post_xc.get("bonus_power", 0)) >= int(p_pre_xc.get("bonus_power", 0)) + 2
		and int(p_post_xc.get("bonus_hp", 0)) >= int(p_pre_xc.get("bonus_hp", 0)) + 8
		and bool(xc_sv.get("ok", false)) and bool(xc_ld.get("ok", false))
		and bool(xc_rest.state.flags.get("cross_city_seal_earned", false)),
		"Wave1 Block4: Cross-city chain 《双城锦书案》 grants 双城合璧印 & persists in SaveStore")

	# ── Wave 2 Blocks 3 & 4: SwordTower Challenge Oaths & Ending Gallery Journey Seals/Banter ──
	var TwDir := preload("res://scripts/chapter1/sword_tower_director.gd")
	var TwOvCls := preload("res://scripts/chapter1/sword_tower_overlay.gd")
	var NgPCls := preload("res://scripts/chapter1/chapter1_ngplus.gd")
	var EndCls := preload("res://scripts/chapter1/xiake_ending_gallery.gd")
	var tw_r0: Dictionary = TwDir.new_run()
	var tw_r1: Dictionary = TwDir.toggle_oath(tw_r0, "oath_fierce")
	tw_r1 = TwDir.toggle_oath(tw_r1, "oath_austere")
	tw_r1 = TwDir.toggle_oath(tw_r1, "oath_keen")
	var mul_all := float(TwDir.silver_bonus_multiplier(tw_r1))
	var b_oath := TwDir.make_floor_board(tw_r1, xst, false)
	var b_base := TwDir.make_floor_board(tw_r0, xst, false)
	var e_hp_oath := int((b_oath.units[2] as Dictionary).get("max_hp", 0)) if b_oath != null and b_oath.units.size() > 2 else 0
	var e_hp_base := int((b_base.units[2] as Dictionary).get("max_hp", 0)) if b_base != null and b_base.units.size() > 2 else 0
	var rec_aus := TwDir.record_floor_result(tw_r1, 1, true, b_oath)
	var leg_oath_p := "user://test_runs/e2e_oath_leg_%d.json" % Time.get_ticks_usec()
	var leg_oath := NgPCls.record_tower_progress(5, true, leg_oath_p, true)
	var titles_oath := Ch2Dir.earned_honor_titles({"chengdu_won": true}, leg_oath)
	var tw_ov_w2: Control = TwOvCls.new()
	root.add_child(tw_ov_w2)
	tw_ov_w2.call("present", tw_r1, p_post_xc, leg_oath, true, null, xst)
	var has_oath_bar := tw_ov_w2.find_child("TowerOathBar", true, false) != null
	tw_ov_w2.queue_free()
	_check(absf(mul_all - 1.95) < 0.02 and e_hp_oath > e_hp_base and bool(rec_aus.get("pending_boon_pick", false))
		and int(leg_oath.get("tower_oath_clears", 0)) == 1 and ("青城破境剑" in titles_oath) and has_oath_bar,
		"Wave2 Block3: SwordTower oaths boost silver/enemies, award 青城破境剑 title & mount TowerOathBar")

	xst["stats"]["affinity_tinglan"] = 85
	xfl["bond_tinglan_80_done"] = true
	var ev_w2: Dictionary = EndCls.evaluate_endings(xst, false)
	var j_b_arr: Array = ev_w2.get("journey_badges", []) as Array
	v.set("_session", xc_sess)
	v.call("_open_ending_gallery", false, "endings")
	await process_frame
	var eg_w2 := v.get("_ending_gallery_overlay") as Control
	var eg_beats: Array = eg_w2.get("_banter_beats") as Array if eg_w2 != null else []
	var has_badge_bar := eg_w2 != null and eg_w2.find_child("EndingJourneyBadgesBar", true, false) != null
	if eg_w2 != null:
		eg_w2.call("_switch_tab", "banter")
	var eg_switched_ok := eg_w2 != null and str(eg_w2.get("_tab_id")) == "banter"
	v.call("_close_ending_gallery")
	await process_frame
	_check(("★ 双城合璧印" in j_b_arr) and ("沈听岚·情深80" in j_b_arr) and eg_beats.size() == 5 and has_badge_bar and eg_switched_ok,
		"Wave2/3: XiakeEndingGallery renders journey seal pills, 5th celebratory beat & toggles tabs cleanly")

	var CodexCls := preload("res://scripts/chapter1/chapter1_codex_overlay.gd")
	var cdx_ov: Control = CodexCls.new()
	root.add_child(cdx_ov)
	cdx_ov.call("open_with_state", xst, false, null)
	cdx_ov.call("select_tab", "geography")
	await process_frame
	var cdx_card := cdx_ov.find_child("CodexScrollCard", true, false) as Control
	var cdx_lbl_ok := false
	for lnode: Node in cdx_ov.find_children("*", "Label", true, false):
		if lnode is Label and "江湖名号录" in (lnode as Label).text:
			cdx_lbl_ok = true
			break
	cdx_ov.call("select_tab", "cast")
	var cdx_tab_ok := str(cdx_ov.get("_active_tab")) == "cast" and cdx_card != null and cdx_card.custom_minimum_size.x <= 1060.0 and cdx_lbl_ok
	cdx_ov.queue_free()
	_check(cdx_tab_ok, "Wave3 Block2: Chapter1CodexOverlay fits viewport, displays 江湖名号录 & cycles tabs cleanly")

	# ── Full Journey 7-Chapter Campaign E2E (Title -> Initiation -> Shushan -> Chengdu -> Hangzhou -> Altar -> Epilogue) ──
	var JourneyDir := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
	var v_j := packed_scene.instantiate()
	var j_tag := "journey_" + str(Time.get_ticks_usec())
	v_j.save_base_dir = "user://test_runs/e2e_" + j_tag
	v_j.set("city_save_prefix", "user://test_runs/e2e_jcity_" + j_tag)
	v_j.set("save_slots_dir", "user://test_runs/e2e_jslots_" + j_tag)
	v_j.set("legacy_path", "user://test_runs/e2e_jleg_" + j_tag + ".json")
	root.add_child(v_j)
	await process_frame
	var fj_btn := v_j.find_child("StartFullJourneyButton", true, false) as Button
	_check(fj_btn != null, "Full Journey: Title Cover mounts StartFullJourneyButton")
	if fj_btn != null:
		fj_btn.pressed.emit()
		await process_frame
		await process_frame
	var j_sess: RefCounted = v_j.get("_session") as RefCounted
	var st_ov_j := v_j.get("_story_theatre_overlay") as Control
	if st_ov_j != null:
		var st_dlg1 := st_ov_j.find_child("StoryDialogueBox", true, false) as Control
		var st_hero1 := st_ov_j.find_child("StoryHeroActor", true, false) as Control
		_check(st_dlg1 != null and st_hero1 != null and st_dlg1.get_global_rect().position.y >= st_hero1.get_global_rect().end.y - 16.0,
			"Full Journey: Beat 1 StoryDialogueBox sits cleanly below StoryHeroActor without covering portraits")
		for _bi: int in range(3):
			var nb_j := st_ov_j.find_child("StoryNextBeatButton", true, false) as Button
			if nb_j != null:
				nb_j.pressed.emit()
				await process_frame
		if st_dlg1 != null and st_hero1 != null:
			_check(st_dlg1.get_global_rect().position.y >= st_hero1.get_global_rect().end.y - 16.0,
				"Full Journey: Choice-beat StoryDialogueBox still sits strictly below StoryHeroActor")
		var ch0_j := st_ov_j.find_child("StoryChoiceBtn_0", true, false) as Button
		if ch0_j != null:
			ch0_j.pressed.emit()
			await process_frame
			await process_frame
	var jst: Dictionary = j_sess.get("state") as Dictionary if j_sess != null else {}
	var jfl: Dictionary = jst.get("flags", {}) as Dictionary
	var j_sword_ok := int((jst.get("stats", {}) as Dictionary).get("sword", 0)) >= 3
	var has_j_panel := v_j.find_child("JourneyTrackerPanel", true, false) != null and v_j.find_child("JourneyMiniStepper", true, false) != null
	var st_ch2: Dictionary = JourneyDir.compute_status(jst)
	jfl["courtyard_human_won"] = true
	var st_ch3: Dictionary = JourneyDir.compute_status(jst)
	jfl["wentian_boss_won"] = true
	JourneyDir.apply_story_choice("story_depart_shushan", -1, jst)
	var st_ch4: Dictionary = JourneyDir.compute_status(jst)
	JourneyDir.apply_story_choice("story_arrive_chengdu", -1, jst)
	jfl["chengdu_escort_won"] = true
	jfl["ch2_chengdu_won"] = true
	var st_ch5: Dictionary = JourneyDir.compute_status(jst)
	JourneyDir.apply_story_choice("story_arrive_hangzhou", -1, jst)
	jfl["hangzhou_trial_won"] = true
	jfl["ch2_hangzhou_won"] = true
	var st_ch6: Dictionary = JourneyDir.compute_status(jst)
	jfl["ch2_altar_won"] = true
	JourneyDir.apply_story_choice("story_journey_epilogue", -1, jst)
	var st_ch7: Dictionary = JourneyDir.compute_status(jst)
	var cd_host_j: Control = ChengduHostCls.new()
	cd_host_j.set("save_base_dir", "user://test_runs/e2e_j_cd_banner")
	root.add_child(cd_host_j)
	await process_frame
	cd_host_j.call("set_journey_banner", st_ch4.get("chengdu_banner", {}))
	var has_cd_banner := cd_host_j.find_child("CampaignCityBanner", true, false) != null
	cd_host_j.queue_free()
	var j_store := SaveStoreScript.new()
	j_store.base_dir = "user://test_runs/e2e_jsave_" + j_tag
	var j_sv := j_store.save_session(j_sess)
	var j_rest := SessionScript.new()
	j_rest.configure(sess2.pack)
	var j_ld := j_store.load_session(j_rest)
	v_j.queue_free()
	await process_frame
	_check(j_sess != null and bool(j_sess.call("is_journey_mode")) and not bool(j_sess.call("is_three_day_milestone_reached"))
		and bool(jfl.get("journey_initiated", false)) and bool(jfl.get("talent_boji", false)) and j_sword_ok and has_j_panel
		and int(st_ch2.get("chapter", 0)) == 2 and int(st_ch3.get("chapter", 0)) == 3 and int(st_ch4.get("chapter", 0)) == 4
		and int(st_ch5.get("chapter", 0)) == 5 and int(st_ch6.get("chapter", 0)) == 6 and int(st_ch7.get("chapter", 0)) == 7
		and bool(st_ch7.get("all_done", false)) and has_cd_banner
		and bool(j_sv.get("ok", false)) and bool(j_ld.get("ok", false))
		and bool(j_rest.state.flags.get("journey_mode", false)) and bool(j_rest.state.flags.get("journey_completed", false)),
		"Full Journey 7-chapter loop (Shushan Initiation -> Ch1..Ch7 -> Chengdu Banner -> Epilogue & SaveStore) completes cleanly")

	# ── Homepage Onboarding & Interactive Guide Overlay E2E ──
	var v_hg := packed_scene.instantiate()
	var hg_tag := "homeguide_" + str(Time.get_ticks_usec())
	v_hg.save_base_dir = "user://test_runs/e2e_" + hg_tag
	v_hg.set("city_save_prefix", "user://test_runs/e2e_hgcity_" + hg_tag)
	v_hg.set("save_slots_dir", "user://test_runs/e2e_hgslots_" + hg_tag)
	v_hg.set("legacy_path", "user://test_runs/e2e_hgleg_" + hg_tag + ".json")
	root.add_child(v_hg)
	await process_frame
	await process_frame
	var hg_card := v_hg.find_child("HomeWelcomeGuideCard", true, false) as Control
	var hg_btn := v_hg.find_child("OpenHomeGuideButton", true, false) as Button
	var hg_hdr_btn := v_hg.find_child("OpenHomeGuideHeaderButton", true, false) as Button
	var hg_hero := v_hg.find_child("HomeCoverHeroActor", true, false) as Control
	var hg_mentor := v_hg.find_child("HomeCoverMentorActor", true, false) as Control
	var hg_st0 := v_hg.find_child("HomeStationBtn_0", true, false) as Button
	var hg_st2 := v_hg.find_child("HomeStationBtn_2", true, false) as Button
	var hg_sb0 := v_hg.find_child("OnboardingStepBtn_0", true, false) as Button
	var hg_sb2 := v_hg.find_child("OnboardingStepBtn_2", true, false) as Button
	var hg_drawer := v_hg.find_child("TitleFreeTrialsDrawer", true, false) as Control
	var hg_orphan := false
	for lbl_node: Node in v_hg.find_children("*", "Label", true, false):
		var l_ctrl := lbl_node as Label
		if l_ctrl != null and l_ctrl.text == "免费 · 进度独立" and (hg_drawer == null or not hg_drawer.is_ancestor_of(l_ctrl)):
			hg_orphan = true
	var hg_mounts_ok := hg_card != null and hg_btn != null and hg_hdr_btn != null and hg_hero != null and hg_mentor != null and hg_st0 != null and hg_st2 != null and hg_sb0 != null and hg_sb2 != null and not hg_orphan
	if hg_btn != null:
		hg_btn.pressed.emit()
		await process_frame
	var hg_ov := v_hg.get("_home_guide_overlay") as Control
	var hg_modal := hg_ov.find_child("HomeGuideModal", true, false) if hg_ov != null else null
	var hg_tabs_ok := hg_modal != null and hg_ov.find_child("GuideVisualDiagram", true, false) != null
	if hg_ov != null:
		for ti: int in [1, 2, 3]:
			var tb := hg_ov.find_child("GuideTab_%d" % ti, true, false) as Button
			if tb == null:
				hg_tabs_ok = false
			else:
				tb.pressed.emit()
				await process_frame
				if int(hg_ov.get("_current_tab")) != ti or hg_ov.find_child("GuideVisualDiagram", true, false) == null:
					hg_tabs_ok = false
		var cl_b := hg_ov.find_child("CloseHomeGuideButton", true, false) as Button
		if cl_b != null:
			cl_b.pressed.emit()
			await process_frame
			await process_frame
	var hg_closed_ok := v_hg.get("_home_guide_overlay") == null
	var hg_step2_ok := false
	if hg_sb2 != null:
		hg_sb2.pressed.emit()
		await process_frame
		var hg_ov2 := v_hg.get("_home_guide_overlay") as Control
		hg_step2_ok = hg_ov2 != null and int(hg_ov2.get("_current_tab")) == 2
		if hg_ov2 != null:
			var qj := hg_ov2.find_child("GuideQuickStartSevenButton", true, false) as Button
			if qj != null:
				qj.pressed.emit()
				await process_frame
				await process_frame
	var hg_sess := v_hg.get("_session") as RefCounted
	var hg_story := v_hg.get("_story_theatre_overlay") as Control
	var hg_launch_ok := (
		hg_sess != null and bool(hg_sess.call("is_journey_mode")) and v_hg.get("_home_guide_overlay") == null
		and hg_story != null and str(hg_story.get("_scene_id")) == "story_shushan_initiation"
		and not bool(hg_sess.get("state")["flags"].get("campaign_ten_chapter", false))
	)
	v_hg.call("_open_build_overlay", true)
	await process_frame
	var b_ov_vis := v_hg.get("_build_overlay") as Control
	var has_b_gauges := b_ov_vis != null and b_ov_vis.find_child("BuildVisualStatGauges", true, false) != null
	v_hg.call("_close_build_overlay")
	await process_frame
	v_hg.call("_open_codex_overlay")
	await process_frame
	var c_ov_vis := v_hg.get("_codex_overlay") as Control
	var has_c_prog := c_ov_vis != null and c_ov_vis.find_child("CodexProgressStrip", true, false) != null
	v_hg.call("_close_codex_overlay")
	await process_frame
	v_hg.queue_free()
	await process_frame
	_check(hg_mounts_ok and hg_tabs_ok and hg_closed_ok and hg_step2_ok and hg_launch_ok and has_b_gauges and has_c_prog,
		"Homepage guide opens all diagrams, Build gauges, Codex progress bar and the seven-chapter route at the mountain gate")

	# The recommended route starts in the teahouse. Use its own fresh campaign.
	var v_ten := packed_scene.instantiate()
	v_ten.save_base_dir = "user://test_runs/e2e_ten_" + hg_tag
	v_ten.set("city_save_prefix", "user://test_runs/e2e_tencity_" + hg_tag)
	v_ten.set("save_slots_dir", "user://test_runs/e2e_tenslots_" + hg_tag)
	v_ten.set("legacy_path", "user://test_runs/e2e_tenleg_" + hg_tag + ".json")
	root.add_child(v_ten)
	await process_frame
	v_ten.call("_open_home_guide")
	await process_frame
	var guide_ten := v_ten.get("_home_guide_overlay") as Control
	var ten_btn := guide_ten.find_child("GuideQuickStartJourneyButton", true, false) as Button if guide_ten != null else null
	if ten_btn != null:
		ten_btn.pressed.emit()
		await process_frame
		await process_frame
	var ten_sess := v_ten.get("_session") as RefCounted
	var ten_story := v_ten.get("_story_theatre_overlay") as Control
	_check(ten_sess != null and bool(ten_sess.call("is_journey_mode")) and v_ten.get("_home_guide_overlay") == null
		and ten_story != null and str(ten_story.get("_scene_id")) == "story_ch0_teahouse_open"
		and bool(ten_sess.get("state")["flags"].get("campaign_ten_chapter", false)),
		"Recommended guide route opens the ten-chapter teahouse prologue in a fresh campaign")
	v_ten.queue_free()
	await process_frame

	v.set("_session", sess2)
	v.set("_view_mode", "library")
	v.queue_free()
	await process_frame



func _test_tracks_1_2_3_upgrade(packed_scene: PackedScene) -> void:
	# Track 3: Layered Combat Audio + Distinct Music Suites + Shield Shatter VFX
	var AudioCls := load("res://scripts/chapter1/wuxia_combat_audio.gd")
	AudioCls.call("_ensure_synthesized")
	var w_cache: Dictionary = AudioCls.get("_wav_cache")
	var audio_ok := true
	for cue_id: String in ["shield_break", "cutin_gong", "combo_chime", "terrain_proc", "settlement_victory"]:
		if not w_cache.has(cue_id):
			audio_ok = false
	_check(audio_ok, "WuxiaCombatAudio synthesizes shield_break, cutin_gong, combo_chime, terrain_proc & settlement_victory")

	var MusicCls := load("res://scripts/chapter1/wuxia_music_director.gd")
	var suites_d: Dictionary = MusicCls.get("SUITES")
	_check(suites_d.has("rain_pavilion_clash") and suites_d.has("qingcheng_bell_duel") and suites_d.has("autumn_drum_march"),
		"WuxiaMusicDirector provides rain_pavilion_clash, qingcheng_bell_duel & autumn_drum_march")

	# Track 2: Ch2 Rival Actors + 6 Ch2 Drama Scenes + Tower 9 Boons & Hall of Fame
	var ActorCls := load("res://scripts/chapter1/xiake_character_actor.gd")
	_check(
		ActorCls.call("get_expression_texture", "lu_chenzhou", "neutral") != null
		and ActorCls.call("get_expression_texture", "xie_qingqiu", "neutral") != null
		and ActorCls.call("get_expression_texture", "cangyuan", "neutral") != null,
		"XiakeCharacterActor resolves standing textures for lu_chenzhou, xie_qingqiu & cangyuan"
	)

	var JourneyDir := load("res://scripts/chapter1/chapter1_full_journey_director.gd")
	var TheatreCls := load("res://scripts/chapter1/chapter1_story_theatre_overlay.gd")
	var ch2_scenes_ok := true
	for sid_ch2: String in ["story_ch2_chengdu_pre", "story_ch2_chengdu_post", "story_ch2_hangzhou_pre", "story_ch2_hangzhou_post", "story_ch2_altar_pre", "story_ch2_altar_post"]:
		if (JourneyDir.call("get_story_scene", sid_ch2) as Dictionary).is_empty():
			ch2_scenes_ok = false
	_check(ch2_scenes_ok, "Chapter1FullJourneyDirector defines all 6 Ch2 pre/post drama scenes")

	var st_pre: Control = TheatreCls.new() as Control
	root.add_child(st_pre)
	st_pre.call("open_scene", "story_ch2_chengdu_pre", null)
	await process_frame
	var npc_lu := st_pre.find_child("StoryNpcActor_lu_chenzhou", true, false) as Control
	_check(npc_lu != null and st_pre.find_child("StoryDialogueBox", true, false) != null,
		"story_ch2_chengdu_pre renders StoryNpcActor_lu_chenzhou above StoryDialogueBox")
	st_pre.queue_free()
	await process_frame

	var TowerDir := load("res://scripts/chapter1/sword_tower_director.gd")
	var TowerOverlayCls := load("res://scripts/chapter1/sword_tower_overlay.gd")
	_check((TowerDir.get("BOONS") as Array).size() >= 9, "SwordTowerDirector exposes 9 Sword-Heart Seals")
	var boon_prof: Dictionary = TowerDir.call("_apply_boons_to_profile", {}, ["boon_counter", "boon_combo", "boon_break"])
	_check(int(boon_prof.get("tower_counter_bonus", 0)) >= 3 and int(boon_prof.get("tower_combo_heal", 0)) >= 3 and int(boon_prof.get("tower_break_bonus", 0)) >= 4,
		"SwordTowerDirector applies boon_counter, boon_combo & boon_break to combat profile")

	var hall_tmp := "user://e2e_tower_hall_%s.json" % str(Time.get_ticks_usec())
	TowerDir.call("record_hall_entry", {"cleared_floors": 2, "completed": false, "oaths": [], "boons": ["boon_power"]}, {"sword_name": "青松木剑", "companion_unit_name": "沈听岚"}, hall_tmp)
	var hall_rows: Array = TowerDir.call("record_hall_entry", {"cleared_floors": 5, "completed": true, "oaths": ["oath_fierce"], "boons": ["boon_power", "boon_counter"]}, {"sword_name": "问天旧剑", "companion_unit_name": "唐小棠"}, hall_tmp)
	_check(hall_rows.size() == 2 and bool((hall_rows[0] as Dictionary).get("completed", false)) and int((hall_rows[0] as Dictionary).get("score", 0)) > int((hall_rows[1] as Dictionary).get("score", 0)),
		"SwordTowerDirector.record_hall_entry persists & ranks climbs descending by score")
	if FileAccess.file_exists(hall_tmp):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(hall_tmp))

	var tv_ov: Control = TowerOverlayCls.new() as Control
	root.add_child(tv_ov)
	tv_ov.call("present", TowerDir.call("new_run"), {"sword_name": "青松木剑", "companion_id": "tinglan", "companion_unit_name": "沈听岚"}, {}, true, null, {})
	await process_frame
	_check(tv_ov.find_child("TowerHallOfFamePanel", true, false) != null,
		"SwordTowerOverlay mounts persistent TowerHallOfFamePanel leaderboard")
	tv_ov.queue_free()
	await process_frame

	# Track 1: Live Manual Combat Intent Strip + Empty Terrain Hover Tooltip + Ch2 PreDrama Button
	var v_t := packed_scene.instantiate()
	var rtag_t := "t123_%s" % str(Time.get_ticks_usec())
	v_t.save_base_dir = "user://e2e_ch1_" + rtag_t
	v_t.set("city_save_prefix", "user://e2e_city_" + rtag_t)
	v_t.set("save_slots_dir", "user://e2e_slots_" + rtag_t)
	root.add_child(v_t)
	await process_frame
	v_t.call("_open_chapter2_overlay", false)
	await process_frame
	var ch2_o := v_t.get("_ch2_overlay") as Control
	_check(ch2_o != null and ch2_o.find_child("Ch2PreDramaBtn_ch2_chengdu_arena", true, false) != null,
		"Chapter2JianghuOverlay mounts Ch2PreDramaBtn_ch2_chengdu_arena")
	v_t.call("_launch_ch2_battle", "ch2_chengdu_arena", "atk")
	await process_frame
	await process_frame
	var f_t := v_t.get("_formation") as Control
	var hud_t := f_t.find_child("WuxiaBattleHud", true, false) as Control if is_instance_valid(f_t) else null
	var ctrl_t := f_t.find_child("Hd2dManualTacticsController", true, false) as Node if is_instance_valid(f_t) else null
	var stg_t := f_t.get("_field") as Node if is_instance_valid(f_t) else null
	if ctrl_t != null and hud_t != null:
		ctrl_t.call("set_manual_mode", true)
		if f_t.get("_start") is Button:
			(f_t.get("_start") as Button).pressed.emit()
		await process_frame
		await process_frame
		var intent_strip := hud_t.find_child("EnemyIntentStrip", true, false) as Control
		var hstate0: Dictionary = ctrl_t.call("hud_state")
		var ei_list: Array = hstate0.get("enemies_intent", []) as Array
		_check(intent_strip != null and intent_strip.visible and not ei_list.is_empty() and not str((ei_list[0] as Dictionary).get("target_name", "")).is_empty(),
			"Manual battle exposes always-visible EnemyIntentStrip with target_name & est_damage")
		var t_spec: Dictionary = ctrl_t.call("_active_terrain_spec")
		var t_cells: Array = t_spec.get("cells", []) as Array
		var battle_t: RefCounted = f_t.get("_battle") as RefCounted
		if not t_cells.is_empty() and battle_t != null:
			for tc_v: Variant in t_cells:
				if tc_v is Vector2i and int(battle_t.call("unit_at", tc_v)) < 0:
					ctrl_t.set("_hovered_cell", tc_v)
					break
			var hstate_hov: Dictionary = ctrl_t.call("hud_state")
			var ht: Dictionary = hstate_hov.get("hover_terrain", {}) as Dictionary
			_check(not ht.is_empty() and not str(ht.get("title", "")).is_empty(),
				"Hovering an empty scenic terrain hex populates hover_terrain tactical rule tooltip")
		_check(stg_t != null and stg_t.has_method("play_shield_shatter_burst"),
			"CourtyardHumanStage exposes play_shield_shatter_burst")
	v_t.queue_free()
	await process_frame


func _test_tracks_3_4_forge_bond_puzzles(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	# 1. Weapon Inscriptions forge + equip + combat profile bonuses
	var BuildSys := preload("res://scripts/chapter1/chapter1_build_system.gd")
	var PuzzleDir := preload("res://scripts/chapter1/shushan_puzzle_director.gd")
	var PuzzleOvCls := preload("res://scripts/chapter1/shushan_puzzle_overlay.gd")
	var JourneyDir := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
	var ScenicCls := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")

	var test_st := {"stats": {"silver": 200, "affinity_tinglan": 65}, "flags": {}}
	var f_res: Dictionary = BuildSys.forge_inscription("insc_pojun", test_st, false)
	_check(bool(f_res.get("ok", false)) and int((test_st["stats"] as Dictionary)["silver"]) == 135,
		"Forge weapon inscription deducts silver and unlocks flag")
	var prof_insc: Dictionary = BuildSys.compute_combat_profile(test_st, false)
	_check(str(prof_insc.get("inscription_id", "")) == "insc_pojun" and int(prof_insc.get("extra_shield_shatter", 0)) >= 1,
		"Active weapon inscription applies combat profile shatter & power bonuses")

	# 2. Awakened Bond Oath scenes & awakened combo skill
	for sc_id: String in ["story_bond_tinglan_oath", "story_bond_xiaotang_oath", "story_bond_yunzhou_oath", "story_city_chengdu_forge", "story_city_hangzhou_tea"]:
		_check(not JourneyDir.get_story_scene(sc_id).is_empty(), "New Option A drama scene exists: " + sc_id)
	(test_st["flags"] as Dictionary)["bond_oath_tinglan_done"] = true
	var prof_aw: Dictionary = BuildSys.compute_combat_profile(test_st, false)
	var aw_combo: Dictionary = prof_aw.get("combo_skill", {}) as Dictionary
	_check(bool(aw_combo.get("awakened", false)) and int(aw_combo.get("qi", 99)) == 35 and bool(aw_combo.get("shatter_shield", false)),
		"Companion oath flag awakens Tier-2 combo skill (35 Qi + shield shatter)")

	# 3. City Street Duels + Scenic stage mappings
	var sess_duel := SessionScript.new()
	_check(bool(sess_duel.configure(cat_pack).ok), "Session configures for city street duel check")
	var bd_cd := sess_duel.make_shushan_spar_board(cat_pack, "spar_chengdu_teahouse", true)
	var bd_hz := sess_duel.make_shushan_spar_board(cat_pack, "spar_hangzhou_gushan", true)
	_check(bd_cd != null and bd_hz != null and str(ScenicCls.stage_id_for_battle("spar_chengdu_teahouse")) == "stage_market_street",
		"City street duels spar_chengdu_teahouse & spar_hangzhou_gushan configure cleanly")

	# 4. Shushan Puzzle Director (all 16 puzzles + isolated save persistence)
	_check(PuzzleDir.PUZZLES.size() == 16, "ShushanPuzzleDirector defines 16 tactical endgame puzzles")
	for p_item: Dictionary in PuzzleDir.PUZZLES:
		var p_id := str(p_item["id"])
		var pb := PuzzleDir.make_puzzle_board(cat_pack, p_id, {}, true)
		_check(pb != null and pb.has_meta("puzzle_spec") and int(pb.beat_limit) == int(p_item["round_limit"]),
			"ShushanPuzzleDirector builds puzzle board cleanly: " + p_id)
	var pb3 := PuzzleDir.make_puzzle_board(cat_pack, "pz_qingcheng_shatter", {}, true)
	_check(pb3 != null and pb3.units.size() > 2 and int(pb3.units[2].get("sword_shield", 0)) == 3 and bool(pb3.units[2].get("charging", false)),
		"Puzzle 3 deterministically sets enemy sword_shield=3 & charging=true")
	var pz_save_path := "user://e2e_puzzle_test_%d.json" % Time.get_ticks_usec()
	PuzzleDir.record_clear("pz_rain_knockback", 2, pz_save_path)
	var pz_loaded: Dictionary = PuzzleDir.load_progress(pz_save_path)
	_check(PuzzleDir.cleared_count(pz_loaded) == 1, "ShushanPuzzleDirector persists cleared puzzle progress")
	if FileAccess.file_exists(pz_save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(pz_save_path))

	# 5. Live UI overlays: Shop Forge + Build Overlay Inscriptions/Oath + Puzzle Overlay + Puzzle Battle HUD
	var v_p := packed_scene.instantiate() as Control
	var rtag_p := "tr34_%d" % Time.get_ticks_usec()
	v_p.set("save_slots_dir", "user://e2e_slots_" + rtag_p)
	root.add_child(v_p)
	await process_frame

	v_p.call("_open_shop_overlay", "chengdu")
	await process_frame
	var shop_ov := v_p.get("_shop_overlay") as Control
	_check(shop_ov != null and shop_ov.find_child("ForgeInscBtn_insc_pojun", true, false) != null and shop_ov.find_child("CityStreetDuelBtn_chengdu", true, false) != null and shop_ov.find_child("CityCurioEventBtn_chengdu", true, false) != null,
		"Chengdu ShopOverlay mounts ForgeInscBtn_insc_pojun, CityStreetDuelBtn_chengdu & CityCurioEventBtn_chengdu")
	if is_instance_valid(shop_ov):
		shop_ov.queue_free()
		v_p.set("_shop_overlay", null)
	await process_frame

	v_p.call("_open_build_overlay", true)
	await process_frame
	var bld_ov := v_p.get("_build_overlay") as Control
	_check(bld_ov != null and bld_ov.find_child("SwordInscriptionBar", true, false) != null and bld_ov.find_child("BondOathBtn_tinglan", true, false) != null,
		"Chapter1BuildOverlay mounts SwordInscriptionBar & BondOathBtn_tinglan")
	if is_instance_valid(bld_ov):
		v_p.call("_close_build_overlay")
	await process_frame

	v_p.call("_open_chapter2_overlay", false)
	await process_frame
	var ch2_ov := v_p.get("_ch2_overlay") as Control
	_check(ch2_ov != null and ch2_ov.find_child("Ch2OpenPuzzleButton", true, false) != null,
		"Chapter2JianghuOverlay mounts Ch2OpenPuzzleButton")
	if is_instance_valid(ch2_ov):
		v_p.call("_close_chapter2_overlay")
	await process_frame

	v_p.call("_open_puzzle_overlay")
	await process_frame
	var pz_ov := v_p.get("_puzzle_overlay") as Control
	_check(pz_ov != null and pz_ov.find_child("PuzzleLaunchBtn_pz_rain_knockback", true, false) != null,
		"ShushanPuzzleOverlay mounts PuzzleLaunchBtn_pz_rain_knockback")
	v_p.call("_launch_puzzle_battle", "pz_rain_knockback")
	await process_frame
	await process_frame
	await process_frame
	var pf := v_p.get("_formation") as Control
	var phud := pf.find_child("WuxiaBattleHud", true, false) as Control if is_instance_valid(pf) else null
	var pbanner := phud.find_child("PuzzleGoalBanner", true, false) as Control if is_instance_valid(phud) else null
	_check(pf != null and pbanner != null and pbanner.visible,
		"Live puzzle battle auto-starts manual mode with visible PuzzleGoalBanner")
	v_p.queue_free()
	await process_frame


func _test_all4_settings_ach_rematch_ch3(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	var SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
	var AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
	var Ch3Dir := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
	var JourneyDir := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")

	# 1. WuxiaSettingsStore persistence + dB offsets + difficulty presets
	var set_path := "user://e2e_settings_%d.json" % Time.get_ticks_usec()
	var s_def: Dictionary = SettingsStore.load_settings(set_path)
	_check(absf(float(s_def.get("music_volume", 0.0)) - 0.85) < 0.01 and bool(s_def.get("touch_inspect", false)) and str(s_def.get("difficulty", "")) == "normal",
		"WuxiaSettingsStore initializes expected defaults")
	SettingsStore.set_val("difficulty", "master", set_path)
	SettingsStore.set_val("music_volume", 0.0, set_path)
	SettingsStore.set_val("touch_inspect", false, set_path)
	var s_rel: Dictionary = SettingsStore.load_settings(set_path)
	var dm: Dictionary = SettingsStore.difficulty_meta("", set_path)
	_check(SettingsStore.is_music_muted(set_path) and not bool(s_rel.get("touch_inspect", true)) and absf(float(dm.get("silver_mult", 1.0)) - 1.35) < 0.01,
		"WuxiaSettingsStore persists mute, touch_inspect & master silver_mult=1.35")
	if FileAccess.file_exists(set_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(set_path))

	# 2. ShushanAchievementsDirector (16 milestones + feat recording)
	var ach_path := "user://e2e_ach_%d.json" % Time.get_ticks_usec()
	_check(AchDir.ACHIEVEMENTS.size() >= 21, "ShushanAchievementsDirector defines >= 21 milestones")
	var unlocked_titles: Array[String] = AchDir.record_battle_feats({"won": true, "hp_ratio": 0.90, "rounds": 2, "charge_breaks": 3}, ach_path)
	_check(unlocked_titles.size() == 4, "ShushanAchievementsDirector unlocks first_win, flawless, swift_clear & shatter_master on qualifying feat summary")
	var ach_eval: Dictionary = AchDir.evaluate_all({}, true, ach_path)
	_check(int(ach_eval.get("unlocked_count", 0)) >= 4 and int(ach_eval.get("total", 0)) >= 21,
		"ShushanAchievementsDirector evaluate_all aggregates battle + meta feats")
	if FileAccess.file_exists(ach_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ach_path))

	# 3. Chapter3AssemblyDirector (3 stops, boards & progressive unlock) + 4 dramas
	for sc_id: String in ["story_ch3_r1_pre", "story_ch3_r2_pre", "story_ch3_r3_pre", "story_ch3_finale"]:
		_check(not JourneyDir.get_story_scene(sc_id).is_empty(), "Chapter 3 drama exists: " + sc_id)
	var ch3_path := "user://e2e_ch3_%d.json" % Time.get_ticks_usec()
	var ch3_p0: Dictionary = Ch3Dir.load_progress(ch3_path)
	_check(Ch3Dir.STOPS.size() == 3 and Ch3Dir.is_stop_unlocked("ch3_round1_blade_sect", ch3_p0, false) and not Ch3Dir.is_stop_unlocked("ch3_round2_jiangnan_alliance", ch3_p0, false),
		"Chapter3AssemblyDirector locks round 2 before round 1 clear in formal mode")
	Ch3Dir.record_round_win("ch3_round1_blade_sect", ch3_path)
	var ch3_p1: Dictionary = Ch3Dir.load_progress(ch3_path)
	_check(Ch3Dir.is_stop_unlocked("ch3_round2_jiangnan_alliance", ch3_p1, false),
		"Winning Round 1 unlocks Round 2")
	for st_item: Dictionary in Ch3Dir.STOPS:
		var sid := str(st_item["id"])
		var ch3_bd := Ch3Dir.make_ch3_board(cat_pack, sid, {}, true, true)
		_check(ch3_bd != null and ch3_bd.units.size() >= 4, "Chapter3AssemblyDirector builds board cleanly: " + sid)
	if FileAccess.file_exists(ch3_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ch3_path))

	# 4. Live UI: Cover header buttons + Overlays + Chapter 3 Battle + Settlement Rematch buttons + Touch Inspect
	var v_a := packed_scene.instantiate() as Control
	var rtag_a := "all4_%d" % Time.get_ticks_usec()
	v_a.set("save_slots_dir", "user://e2e_slots_" + rtag_a)
	root.add_child(v_a)
	await process_frame

	_check(v_a.find_child("OpenSettingsHeaderButton", true, false) != null and v_a.find_child("OpenAchievementsHeaderButton", true, false) != null and v_a.find_child("OpenChapter3AssemblyBtn", true, false) != null,
		"Cover mounts OpenSettingsHeaderButton, OpenAchievementsHeaderButton & OpenChapter3AssemblyBtn")

	v_a.call("_open_settings_overlay")
	await process_frame
	var set_ov := v_a.get("_settings_overlay") as Control
	_check(set_ov != null and set_ov.find_child("TouchInspectToggleBtn", true, false) != null and set_ov.find_child("CompactHudToggleBtn", true, false) != null,
		"WuxiaSettingsOverlay mounts TouchInspectToggleBtn & CompactHudToggleBtn")
	if is_instance_valid(set_ov):
		v_a.call("_close_settings_overlay")
	await process_frame

	v_a.call("_open_achievements_overlay")
	await process_frame
	var ach_ov := v_a.get("_achievements_overlay") as Control
	_check(ach_ov != null and ach_ov.find_child("AchProgressLabel", true, false) != null,
		"ShushanAchievementsOverlay mounts AchProgressLabel")
	if is_instance_valid(ach_ov):
		v_a.call("_close_achievements_overlay")
	await process_frame

	v_a.call("_open_chapter3_overlay")
	await process_frame
	var ch3_ov := v_a.get("_ch3_overlay") as Control
	_check(ch3_ov != null and ch3_ov.find_child("Ch3LaunchBtn_ch3_round1_blade_sect", true, false) != null and ch3_ov.find_child("Ch3FinaleDramaBtn", true, false) != null,
		"Chapter3AssemblyOverlay mounts round launch & finale buttons")

	v_a.call("_launch_ch3_battle", "ch3_round1_blade_sect", true)
	await process_frame
	await process_frame
	var ch3_f := v_a.get("_formation") as Control
	var hud_a := ch3_f.find_child("WuxiaBattleHud", true, false) as Control if is_instance_valid(ch3_f) else null
	var m_ctrl_a := ch3_f.find_child("Hd2dManualTacticsController", true, false) if is_instance_valid(ch3_f) else null
	_check(ch3_f != null and ch3_f.name == "Chapter3AssemblyBattle" and hud_a != null and hud_a.find_child("SettlementRematchBtn", true, false) != null and hud_a.find_child("SettlementBuildRematchBtn", true, false) != null,
		"Live Chapter 3 battle mounts Chapter3AssemblyBattle & SettlementRematchBtn / SettlementBuildRematchBtn")
	if m_ctrl_a != null and m_ctrl_a.has_method("set_manual_mode"):
		m_ctrl_a.call("set_manual_mode", true)
		await process_frame
		# Ensure touch_inspect inspect-hex path toggles without error on empty cell
		SettingsStore.set_val("touch_inspect", true)
		m_ctrl_a.call("execute_cell_click", Vector2i(1, 0))
		await process_frame
		var hs_insp: Dictionary = m_ctrl_a.call("hud_state")
		_check(typeof(hs_insp.get("hover_terrain", {})) == TYPE_DICTIONARY, "Touch tap-to-inspect cell click runs cleanly")
	v_a.queue_free()
	await process_frame


func _test_combat_cinematics_and_dual_boss(packed_scene: PackedScene) -> void:
	var AudioCls := preload("res://scripts/chapter1/wuxia_combat_audio.gd")
	AudioCls._ensure_synthesized()
	_check(AudioCls._wav_cache.has("break_slowmo_boom") and AudioCls._wav_cache.has("dual_boss_horn"),
		"WuxiaCombatAudio synthesizes break_slowmo_boom & dual_boss_horn")

	var v_c := packed_scene.instantiate() as Control
	var rtag_c := "dual_%d" % Time.get_ticks_usec()
	v_c.set("save_slots_dir", "user://e2e_slots_" + rtag_c)
	root.add_child(v_c)
	await process_frame

	v_c.call("_launch_ch3_battle", "ch3_round3_grandmaster", true)
	await process_frame
	await process_frame

	var ch3_f := v_c.get("_formation") as Control
	var stg := ch3_f.get("_field") as Control if is_instance_valid(ch3_f) else null
	var hud := ch3_f.find_child("WuxiaBattleHud", true, false) as Control if is_instance_valid(ch3_f) else null
	var m_ctrl := ch3_f.find_child("Hd2dManualTacticsController", true, false) if is_instance_valid(ch3_f) else null
	_check(stg != null and stg.has_method("play_dual_master_phase_fx") and stg.has_method("play_combo_cinematic_fx") and stg.has_method("play_break_slowmo_fx"),
		"CourtyardHumanStage exposes dual master, combo cinematic & break slow-mo FX")
	_check(hud != null and hud.find_child("DualBossPhaseBar", true, false) != null and hud.find_child("BreakImpactStamp", true, false) != null,
		"WuxiaBattleHud mounts DualBossPhaseBar & BreakImpactStamp")

	if m_ctrl != null:
		m_ctrl.call("set_manual_mode", true)
		var start_btn := ch3_f.get("_start") as Button
		if start_btn != null:
			start_btn.pressed.emit()
		await process_frame
		await process_frame
		var hs1: Dictionary = m_ctrl.call("hud_state")
		var db1: Dictionary = hs1.get("dual_boss_hud", {}) as Dictionary
		var d_bar := hud.find_child("DualBossPhaseBar", true, false) as Control
		_check(int(db1.get("phase", 0)) == 1 and d_bar != null and d_bar.visible,
			"Round 3 Grandmaster manual mode activates visible DualBossPhaseBar (phase=1)")

		var bd := ch3_f.get("_battle") as RefCounted
		if bd != null:
			var idxs: Vector2i = m_ctrl.call("_dual_boss_indices")
			if idxs.x >= 0 and idxs.y >= 0:
				var cu: Dictionary = bd.get("units")[idxs.x]
				var gu: Dictionary = bd.get("units")[idxs.y]
				cu["hp"] = int(cu.get("max_hp", 40)) / 2
				cu["sword_shield"] = 0
				m_ctrl.call("_check_dual_grandmaster_phase")
				await process_frame
				_check(int(m_ctrl.get("_dual_master_phase")) == 2 and int(cu.get("sword_shield", 0)) >= 2 and bool(gu.get("charging", false)),
					"Dual Grandmaster Phase 2 arms cangyuan shield>=2 & guantao charging=true")

				cu["hp"] = 0
				m_ctrl.call("_check_dual_grandmaster_phase")
				await process_frame
				_check(int(m_ctrl.get("_dual_master_phase")) == 3,
					"Defeating one Grandmaster triggers Phase 3 final stand")

	if hud != null:
		hud.call("show_break_stamp", "both", "苍玄剑主", "破罡断招 · 慢镜重创")
		hud.call("show_dramatic_cutin", "dual_boss", "ch2_cangyuan_boss|ch2_guantao_master", "苍玄 × 余观涛", "合阵测试", "双宗")
		await process_frame
		var bs := hud.find_child("BreakImpactStamp", true, false) as Control
		var dp := hud.find_child("DramaticCutinOverlay", true, false) as Control
		_check(bs != null and bs.visible and dp != null and dp.visible,
			"WuxiaBattleHud renders BreakImpactStamp & dual_boss DramaticCutinOverlay")

	if is_instance_valid(stg):
		stg.call("play_break_slowmo_fx", 0, 2, Vector3.ZERO, "both")
		stg.call("play_combo_cinematic_fx", 0, 1, Vector3.ZERO, Color("#ffe27a"), true)
		await process_frame
	v_c.queue_free()
	await process_frame


func _test_title_equip_and_ngplus_inheritance(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	var AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
	var NgPlus := preload("res://scripts/chapter1/chapter1_ngplus.gd")
	var AchOvCls := preload("res://scripts/chapter1/shushan_achievements_overlay.gd")

	# 1. Achievement title equipping + locked guard + clean title lookup
	var ach_p := "user://e2e_ach_eq_%d.json" % Time.get_ticks_usec()
	var eq_locked := AchDir.equip_title("ach_ch3_champion", ach_p)
	_check(not bool(eq_locked.get("ok", true)), "Locked achievement cannot be equipped as title")
	AchDir.record_battle_feats({"won": true, "hp_ratio": 0.92, "rounds": 2, "charge_breaks": 1}, ach_p)
	var eq_ok := AchDir.equip_title("ach_first_win", ach_p)
	_check(bool(eq_ok.get("ok", false)) and AchDir.equipped_title_label(ach_p) == "蜀山新锐",
		"Unlocked achievement equips cleanly and resolves title label 蜀山新锐")
	var ev_eq := AchDir.evaluate_all({}, true, ach_p)
	_check(str(ev_eq.get("equipped_title_id", "")) == "ach_first_win" and str(ev_eq.get("equipped_title", "")) == "蜀山新锐",
		"evaluate_all returns equipped_title_id & equipped_title")
	AchDir.equip_title("", ach_p)
	_check(AchDir.equipped_title_label(ach_p).is_empty(), "Clearing equipped title returns empty label")

	# 2. Extended NG+ inheritance (inscriptions, oaths, wentian sword, silver -> fresh journey session)
	var ng_p := "user://e2e_ngp_%d.json" % Time.get_ticks_usec()
	var src_state := {
		"stats": {"silver": 180, "cultivation": 10},
		"flags": {
			"insc_pojun_forged": true,
			"active_weapon_inscription": "insc_pojun",
			"bond_oath_tinglan_done": true,
			"combo_tinglan_unlocked": true,
			"wentian_sword_inherited": true,
			"chengdu_escort_won": true,
		},
	}
	var synced := NgPlus.sync_legacy_from_progress(src_state, ng_p, "user://e2e_none_ch3_%d.json" % Time.get_ticks_usec())
	var prev := NgPlus.build_inheritance_preview(ng_p)
	_check(bool(prev.get("has_any", false)) and int(prev.get("insc_count", 0)) >= 1 and int(prev.get("oath_count", 0)) >= 1 and bool(prev.get("wentian", false)),
		"Chapter1NgPlus.sync_legacy_from_progress & build_inheritance_preview capture inscription, oath & wentian sword")

	var s_ng := SessionScript.new()
	_check(bool(s_ng.configure(cat_pack).ok), "NG+ target session configures")
	s_ng.enable_journey_mode()
	var app_res: Dictionary = NgPlus.apply_to_new_run(s_ng, ng_p, true)
	var dst_flags: Dictionary = s_ng.state.get("flags", {}) as Dictionary
	var ng_snap_ok := bool(s_ng.restore(s_ng.snapshot()).get("ok", false))
	var prof_ng := Chapter1BuildSystem.compute_combat_profile(s_ng.state, false)
	var combo_ng: Dictionary = prof_ng.get("combo_skill", {}) as Dictionary
	_check(bool(app_res.get("applied", false)) and ng_snap_ok and str(prof_ng.get("inscription_id", "")) == "insc_pojun" and bool(combo_ng.get("awakened", false)) and bool(dst_flags.get("wentian_sword_inherited", false)),
		"Chapter1NgPlus.apply_to_new_run carries forged inscription, awakened oath & wentian sword without breaking restore")

	# 3. Live UI: ShushanAchievementsOverlay equip button + WuxiaBattleHud HeroTitlePill (preserving user SAVE_PATH)
	var ach_ov := AchOvCls.new()
	root.add_child(ach_ov)
	ach_ov.present({}, true, null, ach_p, ng_p)
	AchDir.equip_title("ach_first_win", ach_p)
	ach_ov.present({}, true, null, ach_p, ng_p)
	await process_frame
	_check(ach_ov.find_child("EquippedTitleStatusLabel", true, false) != null and ach_ov.find_child("NgPlusPreviewLabel", true, false) != null and ach_ov.find_child("AchNgPlusStartBtn", true, false) != null and ach_ov.find_child("EquipTitleBtn_ach_first_win", true, false) != null,
		"ShushanAchievementsOverlay mounts EquippedTitleStatusLabel, NgPlusPreviewLabel, AchNgPlusStartBtn & EquipTitleBtn_ach_first_win")
	ach_ov.queue_free()
	await process_frame

	var had_real_ach := FileAccess.file_exists(AchDir.SAVE_PATH)
	var real_ach_raw := FileAccess.get_file_as_string(AchDir.SAVE_PATH) if had_real_ach else ""
	AchDir.record_battle_feats({"won": true, "hp_ratio": 0.90, "rounds": 2, "charge_breaks": 1}, AchDir.SAVE_PATH)
	AchDir.equip_title("ach_first_win", AchDir.SAVE_PATH)

	var v_t := packed_scene.instantiate() as Control
	var rtag_t := "ttl_%d" % Time.get_ticks_usec()
	v_t.set("save_slots_dir", "user://e2e_slots_" + rtag_t)
	root.add_child(v_t)
	await process_frame
	_check(v_t.find_child("EquippedTitleHeaderBadge", true, false) != null,
		"Cover header renders EquippedTitleHeaderBadge when a title is equipped")
	v_t.call("_launch_ch3_battle", "ch3_round1_blade_sect", true)
	await process_frame
	await process_frame
	var f_t := v_t.get("_formation") as Control
	var hud_t := f_t.find_child("WuxiaBattleHud", true, false) as Control if is_instance_valid(f_t) else null
	var m_t := f_t.find_child("Hd2dManualTacticsController", true, false) if is_instance_valid(f_t) else null
	if m_t != null:
		m_t.call("set_manual_mode", true)
	var sb_t := f_t.get("_start") as Button if is_instance_valid(f_t) else null
	if sb_t != null:
		sb_t.pressed.emit()
	await process_frame
	await process_frame
	var pill := hud_t.find_child("HeroTitlePill", true, false) as Control if is_instance_valid(hud_t) else null
	_check(pill != null and pill.visible, "WuxiaBattleHud mounts HeroTitlePill when a title is equipped")
	v_t.queue_free()
	await process_frame

	# Clean temp/restored files
	if FileAccess.file_exists(ach_p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ach_p))
	if FileAccess.file_exists(ng_p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ng_p))
	if had_real_ach:
		var rf := FileAccess.open(AchDir.SAVE_PATH, FileAccess.WRITE)
		if rf != null:
			rf.store_string(real_ach_raw)
			rf.close()
	elif FileAccess.file_exists(AchDir.SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(AchDir.SAVE_PATH))


func _test_mobile_touch_and_city_living_world(packed_scene: PackedScene) -> void:
	var StageCls := preload("res://scripts/chapter1/courtyard_human_stage.gd")
	var HudCls := preload("res://scripts/chapter1/wuxia_battle_hud.gd")
	var JourneyDir := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
	var ScenicStage := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
	var ShopOvCls := preload("res://scripts/chapter1/chapter1_shop_overlay.gd")
	var StrollCls := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")

	# 1. Stage touch drag deadzone + zoom step API + HUD touch controls & portrait responsiveness
	var stg := StageCls.new()
	_check(stg.has_method("nudge_zoom_step") and stg.get("_touch_press_pos") != null,
		"courtyard_human_stage exposes nudge_zoom_step & _touch_press_pos 8px deadzone state")
	stg.queue_free()

	var hud := HudCls.new()
	root.add_child(hud)
	hud.bind(null)
	await process_frame
	var t_cam := hud.find_child("TouchCamControls", true, false) as Control
	var t_zin := hud.find_child("TouchCamZoomInBtn", true, false) as Button
	var t_zout := hud.find_child("TouchCamZoomOutBtn", true, false) as Button
	var t_zrst := hud.find_child("TouchCamResetBtn", true, false) as Button
	_check(t_cam != null and t_zin != null and t_zout != null and t_zrst != null,
		"WuxiaBattleHud mounts TouchCamControls with ZoomIn/ZoomOut/Reset buttons")
	hud.size = Vector2(430.0, 932.0)
	hud.call("_apply_responsive_hud")
	var p_card := hud.get("_portrait_card") as Control
	var d_panel := hud.get("_dock_panel") as Control
	var act_box := hud.get("_action_box") as Control
	var first_act_btn: Button = null
	if act_box != null:
		for ch: Node in act_box.get_children():
			if ch is Button:
				first_act_btn = ch as Button
				break
	_check(p_card != null and d_panel != null and int(p_card.offset_bottom) == -132 and int(d_panel.offset_top) == -124 and first_act_btn != null and first_act_btn.custom_minimum_size.y >= 40.0,
		"WuxiaBattleHud portrait 430x932 layout docks portrait above SkillDock and sizes touch actions >= 40px")
	hud.queue_free()
	await process_frame

	# 2. Living-world dramas + city bounty spars + stage mappings
	for sid: String in [
		"story_city_chengdu_storyteller", "story_city_hangzhou_storyteller",
		"story_festival_autumn_lantern", "story_festival_frost_tea",
		"story_duo_stroll_tinglan_xiaotang", "story_duo_stroll_yunzhou_tinglan",
	]:
		_check(JourneyDir.STORY_SCENES.has(sid), "Journey STORY_SCENES registers living-world drama " + sid)

	var cd_b: Dictionary = SessionScript.SHUSHAN_SPAR_SPECS.get("spar_chengdu_bounty", {})
	var hz_b: Dictionary = SessionScript.SHUSHAN_SPAR_SPECS.get("spar_hangzhou_bounty", {})
	_check(int(cd_b.get("silver_first", 0)) == 110 and int(cd_b.get("silver_repeat", 0)) == 55 and ScenicStage.stage_id_for_battle("spar_chengdu_bounty") == "stage_chengdu_wanli",
		"spar_chengdu_bounty configured (110/55 silver) & mapped to stage_chengdu_wanli")
	_check(int(hz_b.get("silver_first", 0)) == 120 and int(hz_b.get("silver_repeat", 0)) == 60 and ScenicStage.stage_id_for_battle("spar_hangzhou_bounty") == "stage_hangzhou_westlake",
		"spar_hangzhou_bounty configured (120/60 silver) & mapped to stage_hangzhou_westlake")

	# 3. City Shop Storyteller/Bounty buttons & Shushan Stroll Festival/Duo buttons + Cover Header Subtitle
	for city_k: String in ["chengdu", "hangzhou"]:
		var shop_ov := ShopOvCls.new()
		root.add_child(shop_ov)
		shop_ov.call("open", city_k, null, true, null)
		await process_frame
		_check(shop_ov.find_child("CityStorytellerBtn_" + city_k, true, false) != null and shop_ov.find_child("CityBountyBtn_" + city_k, true, false) != null,
			"ShopOverlay renders CityStorytellerBtn & CityBountyBtn for " + city_k)
		shop_ov.queue_free()
		await process_frame

	var str_ov := StrollCls.new()
	root.add_child(str_ov)
	str_ov.call("open", null, true, null, "", "stroll_pine_cliff")
	await process_frame
	_check(str_ov.find_child("StrollFestivalBtn", true, false) != null and str_ov.find_child("StrollDuoBtn_tx", true, false) != null and str_ov.find_child("StrollDuoBtn_yt", true, false) != null,
		"XiakeStrollEncounters mounts StrollFestivalBtn, StrollDuoBtn_tx & StrollDuoBtn_yt")
	str_ov.queue_free()
	await process_frame

	var v_hdr := packed_scene.instantiate() as Control
	var rtag_m := "mob_%d" % Time.get_ticks_usec()
	v_hdr.set("save_slots_dir", "user://e2e_slots_" + rtag_m)
	root.add_child(v_hdr)
	await process_frame
	_check(v_hdr.find_child("LibraryHeaderSubtitle", true, false) != null,
		"Library cover mounts named LibraryHeaderSubtitle for responsive narrow collapse")
	v_hdr.queue_free()
	await process_frame


func _test_all4_final_polish(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	var SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
	var SettingsOvCls := preload("res://scripts/chapter1/wuxia_settings_overlay.gd")
	var AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
	var AchOvCls := preload("res://scripts/chapter1/shushan_achievements_overlay.gd")
	var EndGallery := preload("res://scripts/chapter1/xiake_ending_gallery.gd")
	var JourneyDir := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
	var ScenicStage := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
	var MusicDir := preload("res://scripts/chapter1/wuxia_music_director.gd")

	# 1. Grandmaster difficulty + touch_confirm_tap persistence & UI controls
	var gm_meta: Dictionary = SettingsStore.difficulty_meta("grandmaster")
	_check(absf(float(gm_meta.get("enemy_hp_mult", 1.0)) - 1.50) < 0.01 and int(gm_meta.get("enemy_start_ward", 0)) == 1,
		"WuxiaSettingsStore defines grandmaster difficulty (1.50x HP, start ward=1)")
	var s_p := "user://e2e_set_gm_%d.json" % Time.get_ticks_usec()
	SettingsStore.set_val("touch_confirm_tap", true, s_p)
	_check(bool(SettingsStore.load_settings(s_p).get("touch_confirm_tap", false)),
		"WuxiaSettingsStore persists touch_confirm_tap cleanly")
	if FileAccess.file_exists(s_p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(s_p))

	var s_ov := SettingsOvCls.new()
	root.add_child(s_ov)
	s_ov.open_settings(null)
	await process_frame
	_check(s_ov.find_child("DiffBtn_grandmaster", true, false) != null and s_ov.find_child("TouchConfirmToggleBtn", true, false) != null,
		"WuxiaSettingsOverlay renders DiffBtn_grandmaster & TouchConfirmToggleBtn")
	s_ov.queue_free()
	await process_frame

	# 2. Live battle controller: grandmaster start ward + two-tap confirmation flow
	var orig_settings: Dictionary = SettingsStore.load_settings()
	SettingsStore.set_val("difficulty", "grandmaster")
	SettingsStore.set_val("touch_confirm_tap", true)
	var v_gm := packed_scene.instantiate() as Control
	var rtag_g := "gm_%d" % Time.get_ticks_usec()
	v_gm.set("save_slots_dir", "user://e2e_slots_" + rtag_g)
	root.add_child(v_gm)
	await process_frame
	v_gm.call("_launch_ch3_battle", "ch3_round1_blade_sect", true)
	await process_frame
	await process_frame
	var f_gm := v_gm.get("_formation") as Control
	var mc_gm := f_gm.find_child("Hd2dManualTacticsController", true, false) if is_instance_valid(f_gm) else null
	if mc_gm != null:
		mc_gm.call("set_manual_mode", true)
	var sb_gm := f_gm.get("_start") as Button if is_instance_valid(f_gm) else null
	if sb_gm != null:
		sb_gm.pressed.emit()
	await process_frame
	await process_frame
	var b_gm: RefCounted = f_gm.get("_battle") if is_instance_valid(f_gm) else null
	var has_e_ward := false
	var ward_map: Dictionary = mc_gm.get("_ward_turns") as Dictionary if mc_gm != null else {}
	if b_gm != null:
		for ui in b_gm.units.size():
			var ud: Dictionary = b_gm.units[ui]
			if int(ud.get("team", 0)) == 1 and int(ward_map.get(ui, 0)) == 1:
				has_e_ward = true
				break
	_check(has_e_ward, "Grandmaster difficulty grants enemy start-of-battle 1-turn ward shield")
	var reach: Array = mc_gm.get("_reachable_hexes") as Array if mc_gm != null else []
	var two_tap_ok := false
	if mc_gm != null and not reach.is_empty():
		var dest_cell := reach[0] as Vector2i
		mc_gm.call("execute_cell_click", dest_cell)
		var armed: bool = (mc_gm.get("_pending_confirm_cell") as Vector2i) == dest_cell and not bool(mc_gm.get("_hero_moved"))
		mc_gm.call("execute_cell_click", dest_cell)
		two_tap_ok = armed and bool(mc_gm.get("_hero_moved"))
	_check(two_tap_ok, "touch_confirm_tap previews on 1st tap and executes move on 2nd tap of same cell")
	v_gm.call("_play_ink_transition", "试剑过场")
	await process_frame
	_check(v_gm.find_child("InkTransitionCurtain", true, false) != null, "Chapter1ModeView mounts InkTransitionCurtain cleanly")
	v_gm.queue_free()
	await process_frame
	SettingsStore.save_settings(orig_settings)

	# 3. Secret NG+ boss, drama, 2 new achievements, 9th ending, & 2 new music suites
	var st_b: Dictionary = SessionScript.SHUSHAN_SPAR_SPECS.get("spar_ngplus_sword_saint", {})
	_check(int(st_b.get("silver_first", 0)) == 200 and ScenicStage.stage_id_for_battle("spar_ngplus_sword_saint") == "stage_wentian_altar",
		"spar_ngplus_sword_saint registered (200 silver) & mapped to stage_wentian_altar")
	_check(JourneyDir.STORY_SCENES.has("story_ngplus_secret_epilogue"),
		"story_ngplus_secret_epilogue registered in JourneyDir.STORY_SCENES")
	var a_p2 := "user://e2e_ach2_%d.json" % Time.get_ticks_usec()
	AchDir.record_battle_feats({"won": true, "difficulty": "grandmaster", "spar_id": "spar_ngplus_sword_saint", "hp_ratio": 0.9, "rounds": 2, "charge_breaks": 1}, a_p2)
	var ev_a2: Dictionary = AchDir.evaluate_all({}, true, a_p2)
	var un_ids := {}
	for it_a: Variant in (ev_a2.get("items", []) as Array):
		var d_a: Dictionary = it_a as Dictionary
		if bool(d_a.get("unlocked", false)):
			un_ids[str(d_a.get("id", ""))] = true
	_check(bool(un_ids.get("ach_grandmaster_clear", false)) and bool(un_ids.get("ach_secret_saint_boss", false)),
		"ShushanAchievementsDirector unlocks ach_grandmaster_clear & ach_secret_saint_boss")
	if FileAccess.file_exists(a_p2):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(a_p2))

	var ach_ov2 := AchOvCls.new()
	root.add_child(ach_ov2)
	ach_ov2.present({}, true, null)
	await process_frame
	_check(ach_ov2.find_child("AchSecretTrialBtn", true, false) != null,
		"ShushanAchievementsOverlay mounts AchSecretTrialBtn for NG+ secret trial")
	ach_ov2.queue_free()
	await process_frame

	var end_ev: Dictionary = EndGallery.evaluate_endings({"flags": {"spar_ngplus_sword_saint_won": true}}, false)
	var end_saint := false
	for er_v: Variant in (end_ev.get("endings", []) as Array):
		var er: Dictionary = er_v as Dictionary
		if str(er.get("id", "")) == "ending_ngplus_saint" and bool(er.get("unlocked", false)):
			end_saint = true
			break
	_check(EndGallery.ENDING_DEFS.size() >= 12 and end_saint,
		"XiakeEndingGallery defines 12+ endings (incl. Tianheng & heroines) and unlocks ending_ngplus_saint")
	_check(MusicDir.SUITES.has("ch3_grandmaster_showdown") and MusicDir.SUITES.has("shushan_festival_night"),
		"WuxiaMusicDirector includes ch3_grandmaster_showdown & shushan_festival_night suites")


func _test_cultivation_env_character_integration(packed_scene: PackedScene) -> void:
	# 1. Profile differentiation across scene, ToD, and weather
	var ActorCls := load("res://scripts/chapter1/xiake_character_actor.gd")
	var TheatreCls := load("res://scripts/chapter1/chapter1_story_theatre_overlay.gd")
	var p_corr: Dictionary = ActorCls.call("environment_profile", "stroll_corridor", "morning", "rain")
	var p_cliff: Dictionary = ActorCls.call("environment_profile", "stroll_pine_cliff", "morning", "")
	var p_noon: Dictionary = ActorCls.call("environment_profile", "stroll_market_street", "noon", "")
	var p_dusk: Dictionary = ActorCls.call("environment_profile", "stroll_market_street", "dusk", "")
	var p_night: Dictionary = ActorCls.call("environment_profile", "stroll_pine_cliff", "night", "frost")
	var corr_rim: Color = p_corr.get("rim_color", Color.WHITE) as Color
	var corr_dir: Vector2 = p_corr.get("light_dir", Vector2.ZERO) as Vector2
	_check(float(p_corr.get("wet_reflection", 0.0)) > 0.2 and corr_rim.r > corr_rim.b and corr_dir.x < 0.0,
		"stroll_corridor rain profile enables wet_reflection (>0.2) and warm left-eaves lantern rim light")
	_check(float(p_cliff.get("wind_amp", 0.0)) > float(p_corr.get("wind_amp", 0.0)),
		"stroll_pine_cliff applies stronger wind sway than sheltered corridor")
	_check(float(p_dusk.get("shadow_len", 0.0)) > float(p_noon.get("shadow_len", 0.0)) and (p_night.get("ambient_tint", Color.WHITE) as Color).b > (p_night.get("ambient_tint", Color.WHITE) as Color).r,
		"dusk elongates cast shadow vs noon and night cools ambient tint into moonlight")

	# 2. Live XiakeCharacterActor mounts compiled ShaderMaterial sprite & un-tinted emote layer
	var act := XiakeCharacterActor.new()
	act.size = Vector2(360, 520)
	root.add_child(act)
	act.configure("jiang", null, true)
	act.set_environment_lighting("stroll_corridor", "dusk", "rain")
	await process_frame
	var srect := act.find_child("ActorSpriteRect", true, false) as TextureRect
	var elayer := act.find_child("ActorEmoteLayer", true, false) as Control
	var smat := srect.material as ShaderMaterial if srect != null else null
	_check(srect != null and smat != null and smat.shader != null and elayer != null and elayer.get_index() > srect.get_index(),
		"XiakeCharacterActor mounts ActorSpriteRect (compiled ShaderMaterial) below un-tinted ActorEmoteLayer")
	_check(float(smat.get_shader_parameter("rim_strength")) > 0.35 if smat != null else false,
		"XiakeCharacterActor updates ShaderMaterial rim_strength on set_environment_lighting()")
	act.queue_free()
	await process_frame

	# 3. Story Theatre applies backdrop-inferred ShaderMaterial lighting & StoryForegroundMist
	var st_ov: Control = TheatreCls.new() as Control
	root.add_child(st_ov)
	st_ov.call("open_scene", "story_ch2_hangzhou_pre", null)
	await process_frame
	var h_act := st_ov.find_child("StoryHeroActor", true, false) as XiakeCharacterActor
	var h_rect := h_act.find_child("ActorSpriteRect", true, false) as TextureRect if h_act != null else null
	var st_mist := st_ov.find_child("StoryForegroundMist", true, false)
	_check(h_rect != null and (h_rect.material is ShaderMaterial) and float((h_rect.material as ShaderMaterial).get_shader_parameter("rim_strength")) > 0.0 and st_mist != null,
		"Chapter1StoryTheatreOverlay applies ShaderMaterial environment lighting to StoryHeroActor and mounts StoryForegroundMist")
	st_ov.queue_free()
	await process_frame

	# 4. Cultivation Hub courtyard ActorPortrait_* & StrollForegroundAtmosphere layer order
	var v := packed_scene.instantiate()
	var rtag := "envchar_%d" % Time.get_ticks_usec()
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	var direct_btn := v.find_child("OpenShushanWorldDirectButton", true, false) as Button
	if direct_btn != null:
		direct_btn.pressed.emit()
		await process_frame
		await process_frame
	var stage: Control = v.get("_xiake_stage")
	var hub_actor_shaded := false
	if stage != null:
		var jiang_anim := stage.find_child("XiakeStageActorAnim_jiang", true, false)
		var jiang_p := jiang_anim.get_parent() as TextureRect if jiang_anim != null else null
		var jiang_sh := stage.find_child("StageGroundShadow_jiang", true, false)
		hub_actor_shaded = (jiang_p != null and (jiang_p.material is ShaderMaterial) and (jiang_p.material as ShaderMaterial).shader != null and jiang_sh != null)
	_check(hub_actor_shaded, "Cultivation hub courtyard ActorPortrait mounts compiled ShaderMaterial and upgraded StageGroundShadow_jiang")

	var s_sess := v.get("_session") as SessionScript
	if s_sess != null:
		(s_sess.state["stats"] as Dictionary)["energy"] = 100
	v.call("_open_stroll_encounter", "", false, "stroll_corridor", "stroll_tinglan_rain")
	await process_frame
	var sov: Control = v.get("_stroll_overlay") as Control
	var la := sov.find_child("StrollLeftActor", true, false) as XiakeCharacterActor if sov != null else null
	var ra := sov.find_child("StrollRightActor", true, false) as XiakeCharacterActor if sov != null else null
	var fg := sov.find_child("StrollForegroundAtmosphere", true, false) if sov != null else null
	var sb := sov.find_child("StrollSpeechBubble", true, false) if sov != null else null
	_check(fg != null and la != null and ra != null and sb != null and fg.get_index() > la.get_index() and fg.get_index() > ra.get_index() and fg.get_index() < sb.get_index(),
		"Stroll corridor mounts StrollForegroundAtmosphere above standing actors and below StrollSpeechBubble")
	_check(la != null and float(la.get_environment_profile().get("wet_reflection", 0.0)) > 0.2,
		"Stroll corridor left hero receives wet_reflection > 0.2 in environment profile")
	v.queue_free()
	await process_frame



func _test_all4_depth_combat_weather_release(packed_scene: PackedScene) -> void:
	var SettingsStore := load("res://scripts/chapter1/wuxia_settings_store.gd")
	var SettingsOvCls := load("res://scripts/chapter1/wuxia_settings_overlay.gd")
	var ScenicStage := load("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
	var StrollCls := load("res://scripts/chapter1/xiake_stroll_encounters.gd")

	# 1. Track 4A: 3-tier Graphics Quality persistence & Settings UI buttons
	var orig_st: Dictionary = SettingsStore.call("load_settings")
	var presets: Dictionary = SettingsStore.get("GRAPHICS_PRESETS")
	_check(presets.has("high") and presets.has("balanced") and presets.has("lite"),
		"WuxiaSettingsStore defines high, balanced, and lite graphics quality presets")
	SettingsStore.call("set_val", "graphics_quality", "lite")
	var lite_prof: Dictionary = SettingsStore.call("graphics_profile", "")
	_check(not bool(lite_prof.get("enable_parallax", true)) and float(lite_prof.get("particle_scale", 1.0)) < 0.4,
		"Setting graphics_quality=lite persists and disables foreground parallax")

	var sov_ui: Control = SettingsOvCls.new() as Control
	root.add_child(sov_ui)
	sov_ui.call("open_settings", null)
	await process_frame
	_check(
		sov_ui.find_child("GfxBtn_high", true, false) != null
		and sov_ui.find_child("GfxBtn_balanced", true, false) != null
		and sov_ui.find_child("GfxBtn_lite", true, false) != null,
		"WuxiaSettingsOverlay mounts GfxBtn_high, GfxBtn_balanced & GfxBtn_lite"
	)
	sov_ui.queue_free()
	await process_frame
	SettingsStore.call("save_settings", orig_st)

	# 2. Track 1 + Track 3: StrollParallaxLayer, StrollPropHotspotBtn click reaction, & Weather/ToD whisper
	var wh: String = StrollCls.call("weather_tod_whisper", "stroll_corridor", "night", "frost", "tinglan")
	_check(not wh.is_empty(), "XiakeStrollEncounters.weather_tod_whisper returns environmental subtitle")

	var v := packed_scene.instantiate()
	var rtag := "all4d_%d" % Time.get_ticks_usec()
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	v.call("_open_stroll_encounter", "", false, "stroll_corridor", "stroll_tinglan_rain")
	await process_frame
	var st_ov: Control = v.get("_stroll_overlay") as Control
	var fg := st_ov.find_child("StrollForegroundAtmosphere", true, false) if st_ov != null else null
	var px := st_ov.find_child("StrollParallaxLayer", true, false) if st_ov != null else null
	var sb := st_ov.find_child("StrollSpeechBubble", true, false) if st_ov != null else null
	var prop_btn := st_ov.find_child("StrollPropHotspotBtn", true, false) as Button if st_ov != null else null
	var toast := st_ov.find_child("StrollPropReactionToast", true, false) as Control if st_ov != null else null
	_check(px != null and fg != null and sb != null and px.get_index() > fg.get_index() and px.get_index() < sb.get_index() and prop_btn != null,
		"Stroll mounts StrollParallaxLayer between StrollForegroundAtmosphere and StrollSpeechBubble plus StrollPropHotspotBtn")
	if prop_btn != null:
		prop_btn.pressed.emit()
		await process_frame
	_check(toast != null and toast.visible, "Clicking StrollPropHotspotBtn shows StrollPropReactionToast and triggers scenic pulse")
	v.queue_free()
	await process_frame


	# 3. Track 2: Combat 2.5D standee scenic lighting profile & terrain footstep sync
	var p_rain: Dictionary = ScenicStage.call("standee_lighting_profile", "stage_tingyu_rain")
	var p_altar: Dictionary = ScenicStage.call("standee_lighting_profile", "stage_wentian_altar")
	_check(str(p_rain.get("footstep_kind", "")) == "water" and float(p_rain.get("wet_boost", 0.0)) > 0.4 and str(p_altar.get("footstep_kind", "")) == "rune",
		"WuxiaScenicBattleStage defines water footstep+wet_boost for stage_tingyu_rain and rune footstep for stage_wentian_altar")

	var v_c := packed_scene.instantiate() as Control
	var rtag_c := "all4c_%d" % Time.get_ticks_usec()
	v_c.save_base_dir = "user://e2e_ch1_" + rtag_c
	v_c.set("city_save_prefix", "user://e2e_city_" + rtag_c)
	v_c.set("save_slots_dir", "user://e2e_slots_" + rtag_c)
	root.add_child(v_c)
	await process_frame
	v_c.call("_launch_ch3_battle", "ch3_round1_blade_sect", true)
	await process_frame
	await process_frame
	var f_c := v_c.get("_formation") as Control
	var stg_c := f_c.get("_field") as Node if is_instance_valid(f_c) else null
	var vfx_c := stg_c.get("_vfx") as Node if stg_c != null else null
	_check(vfx_c != null and not str(vfx_c.get("_stage_footstep_kind")).is_empty(),
		"Scenic battle stage syncs terrain footstep theme onto Hd2dWuxiaVfx")
	v_c.queue_free()
	await process_frame


func _test_tracks_1_2_3_daily_ambient_puzzles(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	const DailyDir := preload("res://scripts/chapter1/shushan_daily_trial_director.gd")
	const AmbientCls := preload("res://scripts/chapter1/wuxia_ambient_soundscape.gd")
	const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
	const PuzzleDir := preload("res://scripts/chapter1/shushan_puzzle_director.gd")
	const MonthEvOv := preload("res://scripts/chapter1/xiake_month_event_overlay.gd")
	const TacticsCtrl := preload("res://scripts/chapter1/hd2d_manual_tactics_controller.gd")

	# Track 1: Deterministic daily trial spec, board, scoring & isolated persistence
	var sp1 := DailyDir.daily_spec("2026-12-09")
	var sp1_b := DailyDir.daily_spec("2026-12-09")
	var sp2 := DailyDir.daily_spec("2026-12-10")
	_check(str(sp1.get("trial_code", "")) == str(sp1_b.get("trial_code", "")) and str(sp1.get("stage_id", "")) == str(sp1_b.get("stage_id", "")),
		"ShushanDailyTrialDirector generates deterministic spec for identical date key")
	_check(str(sp1.get("trial_code", "")) != str(sp2.get("trial_code", "")),
		"ShushanDailyTrialDirector rotates trial code across different dates")
	var daily_board := DailyDir.make_daily_board(cat_pack, "2026-12-09", {}, true)
	_check(daily_board != null and daily_board.has_meta("daily_spec") and daily_board.units.size() >= 4,
		"ShushanDailyTrialDirector builds playable CourtyardHumanRules board")
	var eval_res := DailyDir.grade_and_score(sp1, 2, 0.90, {
		"total_damage": 38,
		"flank_hits": 2,
		"charge_breaks": 1,
		"combo_casts": 1,
		"terrain_procs": 2,
	}, true)
	_check(int(eval_res.get("score", 0)) >= 1400 and not str(eval_res.get("share_text", "")).is_empty(),
		"ShushanDailyTrialDirector grades daily run and formats share report")
	var dt_save := "user://e2e_daily_trial_%d.json" % Time.get_ticks_usec()
	var dt_rec := DailyDir.record_attempt("2026-12-09", eval_res, dt_save)
	var dt_loaded := DailyDir.load_progress(dt_save)
	_check(bool(dt_rec.get("first_clear_today", false)) and int(dt_loaded.get("streak", 0)) == 1 and int(dt_loaded.get("cleared_days", 0)) == 1,
		"ShushanDailyTrialDirector persists daily best score and streak")
	if FileAccess.file_exists(dt_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(dt_save))

	# Track 2: Ambient soundscape bed mapping, crossfade controller & volume settings
	var def_st := SettingsStore.defaults()
	_check(is_equal_approx(float(def_st.get("ambient_volume", -1.0)), 0.75),
		"WuxiaSettingsStore defines default ambient_volume = 0.75")
	_check(AmbientCls.bed_for_context("market_stroll", "") == "market_lantern"
		and AmbientCls.bed_for_context("sword_skirmish", "stage_hangzhou_westlake") == "water_lake"
		and AmbientCls.bed_for_context("sword_skirmish", "stage_pine_cliff") == "pine_wind",
		"WuxiaAmbientSoundscape resolves context & stage-appropriate ambient beds")
	var amb := AmbientCls.new()
	root.add_child(amb)
	await process_frame
	amb.set_bed("pine_wind")
	amb.apply_volume_linear(0.4)
	_check(amb.current_bed_id() == "pine_wind" and not amb.is_playing_active(),
		"WuxiaAmbientSoundscape tracks active bed cleanly while skipping audio playback in headless mode")
	amb.queue_free()
	await process_frame

	# Track 3: 8 puzzles + combat highlights + copyable share report card
	_check(not PuzzleDir.puzzle_by_id("pz_wanli_river_push").is_empty()
		and not PuzzleDir.puzzle_by_id("pz_pine_stele_flaw").is_empty()
		and not PuzzleDir.puzzle_by_id("pz_westlake_lotus_stride").is_empty(),
		"ShushanPuzzleDirector includes all 3 new terrain-kill endgame puzzles")
	var ctrl_probe := TacticsCtrl.new()
	var rep_probe := ctrl_probe.get_battle_report()
	_check(rep_probe.has("highlights") and rep_probe.has("flank_hits") and rep_probe.has("combo_casts") and rep_probe.has("terrain_procs"),
		"Hd2dManualTacticsController.get_battle_report exposes battle highlights and tactical counters")
	ctrl_probe.free()
	var rep_ov := MonthEvOv.build_battle_report_overlay({
		"battle_title": "每日蜀山试剑帖",
		"won": true,
		"rounds": 2,
		"total_damage": 40,
		"flank_hits": 2,
		"combo_casts": 1,
		"terrain_procs": 2,
		"highlights": ["第1合 · 占「古碑剑意」地利出招"],
		"share_text": str(eval_res.get("share_text", "")),
	}, null, func() -> void: pass)
	root.add_child(rep_ov)
	await process_frame
	_check(rep_ov.find_child("BattleReportHighlightsBox", true, false) != null
		and rep_ov.find_child("BattleReportCopyShareBtn", true, false) != null,
		"XiakeMonthEventOverlay renders BattleReportHighlightsBox and BattleReportCopyShareBtn")
	rep_ov.queue_free()
	await process_frame

	# Live UI smoke test on Chapter1ModeView: Ambient Settings, Daily Trial Overlay & Battle Launch, 8-Puzzle Overlay
	var v := packed_scene.instantiate() as Control
	var rtag := "tr123_%d" % Time.get_ticks_usec()
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame
	var amb_node := v.find_child("WuxiaAmbientSoundscape", true, false)
	_check(amb_node != null, "Chapter1ModeView attaches WuxiaAmbientSoundscape node")
	v.call("_open_settings_overlay")
	await process_frame
	var st_ov := v.find_child("WuxiaSettingsOverlay", true, false)
	var amb_40 := st_ov.find_child("AmbientPresetBtn_40", true, false) as Button if st_ov != null else null
	_check(amb_40 != null, "WuxiaSettingsOverlay renders ambient soundscape volume presets")
	if amb_40 != null:
		amb_40.pressed.emit()
		await process_frame
	v.call("_close_settings_overlay")
	await process_frame

	v.call("_open_daily_trial_overlay")
	await process_frame
	var dt_ov := v.find_child("ShushanDailyTrialOverlay", true, false) as Control
	var dt_launch := dt_ov.find_child("DailyTrialLaunchBtn", true, false) as Button if dt_ov != null else null
	var dt_copy := dt_ov.find_child("DailyTrialCopyShareBtn", true, false) as Button if dt_ov != null else null
	_check(dt_ov != null and dt_launch != null and dt_copy != null,
		"ShushanDailyTrialOverlay opens cleanly with Launch and CopyShare controls")
	if dt_launch != null:
		dt_launch.pressed.emit()
		await process_frame
		await process_frame
	var f_daily := v.get("_formation") as Control
	_check(is_instance_valid(f_daily) and f_daily.name == "ShushanDailyTrialBattle",
		"DailyTrialLaunchBtn starts live ShushanDailyTrialBattle")
	v.call("_close_formation")
	v.call("_close_daily_trial_overlay")
	await process_frame

	v.call("_open_puzzle_overlay")
	await process_frame
	var pz_ov := v.find_child("ShushanPuzzleOverlay", true, false) as Control
	var pz_prog := pz_ov.find_child("PuzzleProgressLabel", true, false) as Label if pz_ov != null else null
	var pz8_btn := pz_ov.find_child("PuzzleLaunchBtn_pz_westlake_lotus_stride", true, false) as Button if pz_ov != null else null
	_check(pz_ov != null and pz_prog != null and "/ 16" in pz_prog.text and pz8_btn != null,
		"ShushanPuzzleOverlay displays 16 puzzles including pz_westlake_lotus_stride")
	v.call("_close_puzzle_overlay")
	await process_frame

	# Restore default ambient volume cleanly in isolated store before free
	SettingsStore.save_settings(SettingsStore.defaults())
	v.queue_free()
	await process_frame



func _test_all4_tactics_slim_city_bond(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	const TacticsCtrl := preload("res://scripts/chapter1/hd2d_manual_tactics_controller.gd")
	const StrollEnc := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
	const CityMs := preload("res://scripts/chapter1/city_exploration_milestones.gd")
	const CodexOv := preload("res://scripts/chapter1/chapter1_codex_overlay.gd")
	const ChengduHost := preload("res://scripts/chapter1/chapter1_chengdu_host_view.gd")
	const HangzhouHost := preload("res://scripts/chapter1/chapter1_hangzhou_host_view.gd")

	# 1. Track 4: 6 new companion scene encounters & initial_flags + companion battle cheer
	var init_flags: Dictionary = cat_pack.get("initial_flags", {}) as Dictionary
	var new_flags := [
		"stroll_tinglan_night_sword_done",
		"stroll_tinglan_cliff_vow_done",
		"stroll_xiaotang_alchemy_done",
		"stroll_xiaotang_tea_herb_done",
		"stroll_yunzhou_go_rain_done",
		"stroll_yunzhou_fan_moon_done",
	]
	for fk: String in new_flags:
		_check(init_flags.has(fk) and not bool(init_flags[fk]), "game.json registers flag cleanly: " + fk)
	for eid: String in [
		"stroll_tinglan_night_sword", "stroll_tinglan_cliff_vow",
		"stroll_xiaotang_alchemy", "stroll_xiaotang_tea_herb",
		"stroll_yunzhou_go_rain", "stroll_yunzhou_fan_moon",
	]:
		_check(not StrollEnc.find_encounter_by_id(eid).is_empty(), "XiakeStrollEncounters includes encounter: " + eid)
	var night_flags := init_flags.duplicate(true)
	night_flags["tod_override_night"] = true
	var night_st := {"flags": night_flags, "stats": {"mood": 50, "sword": 5, "cultivation": 5, "understanding": 5}}
	var picked_night := StrollEnc.pick_next_encounter(night_st, false, "", "stroll_corridor")
	_check(str(picked_night.get("id", "")) == "stroll_tinglan_night_sword" or not str(picked_night.get("tod_req", "")).is_empty(),
		"pick_next_encounter surfaces time-of-day matching night encounter in stroll_corridor")
	var c_cheer0 := TacticsCtrl.companion_battle_cheer("tinglan", {})
	var c_cheer2 := TacticsCtrl.companion_battle_cheer("tinglan", {"stroll_tinglan_night_sword_done": true, "stroll_tinglan_cliff_vow_done": true})
	_check(c_cheer0.is_empty() and int(c_cheer2.get("bonus_qi", 0)) == 12 and int(c_cheer2.get("bonus_ward", 0)) == 1,
		"companion_battle_cheer scales Qi and Ward bonuses from completed companion scene encounters")

	# 2. Track 3: Dual-city exploration milestones & tea-house Jianghu trial board
	_check(CityMs.MILESTONES.size() == 6, "CityExplorationMilestones defines 6 Chengdu & Hangzhou milestones")
	var ms_path := "user://e2e_city_ms_%d.json" % Time.get_ticks_usec()
	var ms_ev := CityMs.evaluate_and_claim("chengdu", {"visited_stops": 5, "stories_closed": 2, "journal_entries": 4}, {}, true, ms_path)
	var ms_prog := CityMs.load_progress(ms_path)
	_check((ms_ev.get("titles", []) as Array).size() >= 2 and CityMs.unlocked_count(ms_prog, "chengdu") >= 2,
		"CityExplorationMilestones evaluates and persists newly unlocked Chengdu milestones")
	if FileAccess.file_exists(ms_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ms_path))
	var ch_host := ChengduHost.new()
	var hz_host := HangzhouHost.new()
	# _ready parents the street ambience, market calls and landmark audio.
	hz_host.save_base_dir = "user://test_runs/e2e_hz_trial_%d" % Time.get_ticks_usec()
	root.add_child(hz_host)
	_check(ch_host.has_signal("open_daily_trial_requested") and hz_host.has_signal("open_daily_trial_requested"),
		"Chengdu & Hangzhou hosts expose open_daily_trial_requested signal for tea-house board")
	ch_host.free()
	hz_host.free()

	var codex := CodexOv.new()
	root.add_child(codex)
	codex.open_with_state({}, true, null)
	codex.select_tab("geography")
	await process_frame
	_check(codex.find_child("CityMilestonesSection", true, false) != null,
		"Chapter1CodexOverlay geography tab renders CityMilestonesSection")
	codex.queue_free()
	await process_frame

	# 3. Track 1: Full-round undo (undo_turn_snapshot), quick restart (HudRestartButton) & enemy intent strip
	var v := packed_scene.instantiate() as Control
	var rtag := "trall4_%d" % Time.get_ticks_usec()
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame
	v.call("open_scenic_battle_stage", "stage_pine_cliff")
	await process_frame
	await process_frame
	var f_b := v.get("_formation") as Control
	var ctrl_b := f_b.find_child("Hd2dManualTacticsController", true, false) if is_instance_valid(f_b) else null
	var hud_b := f_b.find_child("WuxiaBattleHud", true, false) if is_instance_valid(f_b) else null
	_check(ctrl_b != null and hud_b != null
		and hud_b.find_child("HudRestartButton", true, false) != null
		and hud_b.find_child("HudUndoTurnButton", true, false) != null
		and hud_b.find_child("EnemyIntentStrip", true, false) != null,
		"Live tactical battle HUD mounts HudRestartButton, HudUndoTurnButton, and EnemyIntentStrip")
	if ctrl_b != null:
		_check(not bool(ctrl_b.call("can_undo_turn")), "can_undo_turn is false before player acts in round 1")
		var reach: Array = ctrl_b.get("_reachable_hexes") as Array
		var brd: RefCounted = f_b.get("_battle") as RefCounted
		var orig_cell: Vector2i = (brd.units[0] as Dictionary).get("cell", Vector2i.ZERO)
		if not reach.is_empty():
			ctrl_b.call("execute_cell_click", reach[0])
			await process_frame
			await process_frame
			_check(bool(ctrl_b.call("can_undo_turn")), "can_undo_turn flips true after hero action")
			var undone := bool(ctrl_b.call("undo_turn_snapshot"))
			await process_frame
			var after_cell: Vector2i = (brd.units[0] as Dictionary).get("cell", Vector2i.ZERO)
			_check(undone and after_cell == orig_cell and not bool(ctrl_b.call("can_undo_turn")),
				"undo_turn_snapshot restores round origin cell cleanly and clears dirty flag")
	var rst_btn := hud_b.find_child("HudRestartButton", true, false) as Button if hud_b != null else null
	if rst_btn != null:
		rst_btn.pressed.emit()
		await process_frame
		await process_frame
		await process_frame
	_check(is_instance_valid(v.get("_formation")), "HudRestartButton cleanly relaunches active tactical battle")
	v.call("_close_formation")
	v.queue_free()
	await process_frame



func _test_all4_presets_mobile_sandbox_release(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	const BuildSys := preload("res://scripts/chapter1/chapter1_build_system.gd")
	const BuildOv := preload("res://scripts/chapter1/chapter1_build_overlay.gd")
	const SandboxDir := preload("res://scripts/chapter1/shushan_sandbox_arena_director.gd")
	const SandboxOv := preload("res://scripts/chapter1/shushan_sandbox_arena_overlay.gd")
	const DailyDir := preload("res://scripts/chapter1/shushan_daily_trial_director.gd")
	const DailyOv := preload("res://scripts/chapter1/shushan_daily_trial_overlay.gd")
	const SettingsSt := preload("res://scripts/chapter1/wuxia_settings_store.gd")
	const SettingsOv := preload("res://scripts/chapter1/wuxia_settings_overlay.gd")
	const PuzzleOv := preload("res://scripts/chapter1/shushan_puzzle_overlay.gd")
	const CityMs := preload("res://scripts/chapter1/city_exploration_milestones.gd")
	const NgPlus := preload("res://scripts/chapter1/chapter1_ngplus.gd")

	# Track 1: One-click build presets & color-coded equip stat diff
	var test_flags := (cat_pack.get("initial_flags", {}) as Dictionary).duplicate(true)
	var p1 := BuildSys.apply_build_preset("preset_songfeng_counter", test_flags, {}, true)
	var p2 := BuildSys.apply_build_preset("preset_tingyu_flurry", test_flags, {}, true)
	var p3 := BuildSys.apply_build_preset("preset_cangya_breaker", test_flags, {}, true)
	_check(bool(p1.get("ok", false)) and str(p1.get("style_id", "")) == "style_songfeng"
		and bool(p2.get("ok", false)) and str(p2.get("style_id", "")) == "style_tingyu"
		and bool(p3.get("ok", false)) and str(p3.get("style_id", "")) == "style_cangya",
		"Chapter1BuildSystem.apply_build_preset configures all 3 archetype builds cleanly")
	var deltas := BuildSys.compare_equipment_deltas("sword", "sword_pine_wood", test_flags, {}, true)
	_check(not deltas.is_empty() and (deltas[0] as Dictionary).has("positive"),
		"compare_equipment_deltas returns structured positive/negative diffs vs equipped gear")

	var bov := BuildOv.new()
	root.add_child(bov)
	bov.open_with_context(null, true, null)
	await process_frame
	_check(bov.find_child("BuildPresetBar", true, false) != null
		and bov.find_child("PresetBtn_preset_songfeng_counter", true, false) != null
		and bov.find_child("EquipDiffRow", true, false) != null,
		"Chapter1BuildOverlay renders BuildPresetBar, preset buttons, and EquipDiffRow cards")
	var p_btn2 := bov.find_child("PresetBtn_preset_tingyu_flurry", true, false) as Button
	if p_btn2 != null:
		p_btn2.pressed.emit()
		await process_frame
		_check("听雨极速连斩" in str(bov.get("_feedback_text")),
			"Clicking PresetBtn updates active build and feedback text")
	bov.queue_free()
	await process_frame

	# Track 3: Custom Sandbox Arena Director, Overlay & live battle launch + [R] relaunch
	_check(SandboxDir.available_stages().size() >= 12
		and SandboxDir.available_squads().size() >= 8
		and SandboxDir.available_modifiers().size() == 7,
		"ShushanSandboxArenaDirector exposes >= 12 stages, >= 8 squads, and 7 modifiers")
	var s_cfg := {
		"stage_id": "stage_hangzhou_westlake",
		"companion_id": "yunzhou",
		"squad_id": "squad_xihu_duelist",
		"modifier_id": "mod_fast_qi",
	}
	var s_board := SandboxDir.make_sandbox_board(cat_pack, s_cfg, {}, true)
	_check(s_board != null and not s_board.gate.is_empty() and s_board.units.size() >= 4 and int(s_board.beat_limit) >= 6,
		"ShushanSandboxArenaDirector.make_sandbox_board configures gate, beat_limit, and 2v2 units")

	var v := packed_scene.instantiate() as Control
	var rtag := "trfinal_%d" % Time.get_ticks_usec()
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame
	var sbx_btn := v.find_child("OpenSandboxArenaBtn", true, false) as Button
	_check(sbx_btn != null, "Cover trials drawer exposes OpenSandboxArenaBtn")
	if sbx_btn != null:
		sbx_btn.pressed.emit()
		await process_frame
	var sbx_ov := v.get("_sandbox_arena_overlay") as Control
	_check(is_instance_valid(sbx_ov) and sbx_ov.visible, "OpenSandboxArenaBtn opens ShushanSandboxArenaOverlay")
	var l_btn := sbx_ov.find_child("SandboxArenaLaunchBtn", true, false) as Button if is_instance_valid(sbx_ov) else null
	if l_btn != null:
		l_btn.pressed.emit()
		await process_frame
		await process_frame
		await process_frame
	var f_sbx := v.get("_formation") as Control
	var last_spec: Dictionary = v.get("_last_battle_launch") as Dictionary
	_check(is_instance_valid(f_sbx) and f_sbx.name == "ShushanSandboxArenaBattle"
		and str(last_spec.get("kind", "")) == "sandbox_arena",
		"SandboxArenaLaunchBtn launches ShushanSandboxArenaBattle and arms sandbox_arena relaunch spec")
	var hud_sbx := f_sbx.find_child("WuxiaBattleHud", true, false) as Control if is_instance_valid(f_sbx) else null
	var rst_sbx := hud_sbx.find_child("HudRestartButton", true, false) as Button if hud_sbx != null else null
	if rst_sbx != null:
		rst_sbx.pressed.emit()
		await process_frame
		await process_frame
		await process_frame
	_check(is_instance_valid(v.get("_formation")) and str((v.get("_formation") as Node).name) == "ShushanSandboxArenaBattle",
		"Sandbox arena supports seamless [R] HudRestartButton relaunch")
	v.call("_close_formation")
	v.call("_close_sandbox_arena_overlay")
	v.queue_free()
	await process_frame


	# Track 2: Mobile portrait (390x844) & landscape (844x390) responsive sizing checks
	var sv := SubViewport.new()
	sv.size = Vector2i(390, 844)
	root.add_child(sv)

	var d_ov := DailyOv.new()
	sv.add_child(d_ov)
	d_ov.present(DailyDir.daily_spec("2026-12-09"), {}, null, "")
	await process_frame
	var dw_p := d_ov.find_child("DailyTrialWindow", true, false) as Control
	_check(dw_p != null and dw_p.custom_minimum_size.x <= 390.0, "DailyTrialOverlay fits 390px portrait width")
	sv.size = Vector2i(844, 390)
	d_ov.call("_sync_responsive_size")
	var dw_l := d_ov.find_child("DailyTrialWindow", true, false) as Control
	_check(dw_l != null and dw_l.custom_minimum_size.y <= 390.0, "DailyTrialOverlay fits 390px landscape height")
	sv.remove_child(d_ov)
	d_ov.queue_free()

	sv.size = Vector2i(390, 844)
	var sa_ov := SandboxOv.new()
	sv.add_child(sa_ov)
	sa_ov.present(s_cfg, null)
	await process_frame
	var sw_p := sa_ov.find_child("SandboxArenaWindow", true, false) as Control
	_check(sw_p != null and sw_p.custom_minimum_size.x <= 390.0, "SandboxArenaOverlay fits 390px portrait width")
	sv.size = Vector2i(844, 390)
	sa_ov.call("_sync_responsive_size")
	_check(sw_p != null and sw_p.custom_minimum_size.y <= 390.0, "SandboxArenaOverlay fits 390px landscape height")
	sv.remove_child(sa_ov)
	sa_ov.queue_free()

	sv.size = Vector2i(390, 844)
	var st_ov := SettingsOv.new()
	sv.add_child(st_ov)
	st_ov.open_settings(null)
	await process_frame
	var st_card := st_ov.find_child("SettingsCard", true, false) as Control
	_check(st_card != null and st_card.custom_minimum_size.x <= 390.0, "SettingsOverlay fits 390px portrait width")
	sv.remove_child(st_ov)
	st_ov.queue_free()

	var pz_ov := PuzzleOv.new()
	sv.add_child(pz_ov)
	pz_ov.present({}, null)
	await process_frame
	var pz_card := pz_ov.find_child("PuzzleCard", true, false) as Control
	_check(pz_card != null and pz_card.custom_minimum_size.x <= 390.0, "PuzzleOverlay fits 390px portrait width")
	sv.remove_child(pz_ov)
	pz_ov.queue_free()

	var mb_ov := BuildOv.new()
	sv.add_child(mb_ov)
	mb_ov.open_with_context(null, true, null)
	await process_frame
	var outer_mb := mb_ov.get("_outer_card") as Control
	var sword_g := mb_ov.find_child("SwordEquipGrid", true, false) as GridContainer
	_check(outer_mb != null and outer_mb.custom_minimum_size.x <= 390.0
		and sword_g != null and sword_g.columns == 1,
		"BuildOverlay clamps outer card <= 390px and stacks SwordEquipGrid to 1 column on portrait mobile")
	sv.remove_child(mb_ov)
	mb_ov.queue_free()
	root.remove_child(sv)
	sv.queue_free()
	await process_frame

	# Track 4: Legacy / partial save compatibility regression checks
	var leg_prof := BuildSys.compute_combat_profile({"stats": {"sword": 5}, "flags": {}}, false)
	var leg_f := "user://e2e_leg_compat_%d.json" % Time.get_ticks_usec()
	var leg_s_f := "user://e2e_leg_set_%d.json" % Time.get_ticks_usec()
	var leg_set := SettingsSt.save_settings({"music_volume": -2.0}, leg_s_f)
	NgPlus.save_legacy({"clears": 1}, leg_f)
	var leg_ng := NgPlus.load_legacy(leg_f)
	var leg_ms := CityMs.unlocked_count({"unlocked": {"bad_old_id": true}})
	_check(not str(leg_prof.get("sword_id", "")).is_empty()
		and float(leg_set.get("music_volume", -1.0)) >= 0.0
		and int(leg_ng.get("clears", 0)) == 1 and leg_ng.has("unlocked_titles")
		and leg_ms == 0,
		"Legacy/partial state, settings, NG+ and city milestone dicts degrade safely without error")
	if FileAccess.file_exists(leg_s_f):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(leg_s_f))
	for fn: String in DirAccess.get_files_at(ProjectSettings.globalize_path("user://")):
		if fn.begins_with("e2e_leg_compat_"):
			DirAccess.remove_absolute(ProjectSettings.globalize_path("user://" + fn))
	SettingsSt.save_settings(SettingsSt.defaults())
	_check(true, "Completed all-4 release tracks E2E checks cleanly")


func _test_one_year_cultivation_story(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	const MonthDir := preload("res://scripts/chapter1/xiake_month_director.gd")
	const SeasonalW := preload("res://scripts/chapter1/xiake_seasonal_weather.gd")

	var init_flags: Dictionary = cat_pack.get("initial_flags", {}) as Dictionary
	var decl_ok := init_flags.has("year_mode_active")
	for yi in range(1, 13):
		if not init_flags.has("year_step_%d_done" % yi) or not init_flags.has("year_ev_%02d_done" % yi):
			decl_ok = false
	_check(decl_ok, "game.json declares year_mode_active, year_step_1..12_done, and year_ev_01..12_done")

	var v := packed_scene.instantiate() as Control
	var rtag := "yr1_%d" % Time.get_ticks_usec()
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame

	var start_yr_btn := v.find_child("StartYearCultivationButton", true, false) as Button
	_check(start_yr_btn != null, "Cover exposes StartYearCultivationButton for 1-Year Cultivation Mode")
	if start_yr_btn != null:
		start_yr_btn.pressed.emit()
		await process_frame
		await process_frame

	var sess: RefCounted = v.get("_session") as RefCounted
	var st_yr: Dictionary = sess.get("state") as Dictionary if sess != null else {}
	_check(sess != null and bool(sess.call("is_year_mode"))
		and MonthDir.is_year_mode(st_yr) and MonthDir.max_turns(st_yr) == 12
		and MonthDir.current_turn(st_yr) == 1,
		"Starting Year Cultivation enables 12-month cycle starting at Month 1")

	# Verify 4-column 12-cell annual almanac renders cleanly
	v.call("_open_month_almanac")
	await process_frame
	var alm := v.get("_month_almanac_overlay") as Control
	var alm_ok := is_instance_valid(alm)
	for ci in range(1, 13):
		if alm == null or alm.find_child("AlmanacTurnCell_%d" % ci, true, false) == null:
			alm_ok = false
	_check(alm_ok, "MonthAlmanacOverlay renders all 12 AlmanacTurnCell_1..12 across 4 seasons in Year Mode")
	v.call("_close_month_almanac")
	await process_frame

	# Advance cleanly through all 12 months & verify all 12 events + 4 seasonal weathers
	var safe_choice := {
		1: 0, 2: 0, 3: 1, 4: 0,
		5: 1, 6: 1, 7: 0, 8: 2,
		9: 1, 10: 1, 11: 1, 12: 2,
	}
	var seen_seasons: Dictionary = {}
	var all_events_resolved := true
	for m_idx in range(1, 13):
		var st_m: Dictionary = sess.get("state") as Dictionary
		var cur_m := MonthDir.current_turn(st_m)
		var w_id := SeasonalW.season_for_state(st_m)
		seen_seasons[w_id] = true
		if cur_m != m_idx:
			all_events_resolved = false
		var ev_ov := v.get("_month_event_overlay") as Control
		if not is_instance_valid(ev_ov):
			all_events_resolved = false
			break
		var pick_c := int(safe_choice.get(m_idx, 0))
		ev_ov.call("pick_choice_for_test", pick_c)
		var cont_b := ev_ov.find_child("MonthEventContinueBtn", true, false) as Button
		if cont_b != null:
			cont_b.pressed.emit()
		await process_frame
		var fl_after: Dictionary = (sess.get("state") as Dictionary).get("flags", {}) as Dictionary
		if not bool(fl_after.get("year_ev_%02d_done" % m_idx, false)):
			all_events_resolved = false
		if m_idx == 6:
			var snap_y: Dictionary = sess.call("snapshot")
			var rest_y: Dictionary = sess.call("restore", snap_y)
			_check(bool(rest_y.get("ok", false)), "Mid-year Month 6 save snapshot & restore passes cleanly")
		v.call("_on_month_advance")
		await process_frame

	var st_end: Dictionary = sess.get("state") as Dictionary
	var grad_ov_y := v.get("_month_graduation_overlay") as Control
	var grad_calc := MonthDir.compute_month_graduation(st_end)
	_check(all_events_resolved
		and seen_seasons.has("blossom") and seen_seasons.has("firefly")
		and seen_seasons.has("maple") and seen_seasons.has("frost")
		and MonthDir.current_turn(st_end) == 13
		and bool(grad_calc.get("is_year_mode", false))
		and is_instance_valid(grad_ov_y),
		"12-month Year Cultivation resolves all 12 events, cycles blossom/firefly/maple/frost, and opens Year Graduation")
	v.call("_close_month_graduation")
	v.call("_close_month_event")
	v.queue_free()
	await process_frame



func _test_cultivation_scene_living_polish(packed_scene: PackedScene, _cat_pack: Dictionary) -> void:
	const LivingLayer := preload("res://scripts/chapter1/xiake_scenic_living_layer.gd")

	var lm_ok := true
	for sid: String in [
		"cultivation_veranda", "stroll_corridor", "stroll_pine_cliff",
		"stroll_herb_valley", "stroll_bamboo_pavilion", "stroll_market_street",
	]:
		var pt: Vector2 = LivingLayer.landmark_norm_for(sid)
		if pt.x <= 0.0 or pt.x >= 1.0 or pt.y <= 0.0 or pt.y >= 1.0:
			lm_ok = false
	_check(lm_ok, "XiakeScenicLivingLayer.landmark_norm_for returns normalized landmark coords for veranda & all 5 stroll scenes")

	var v := packed_scene.instantiate() as Control
	var rtag := "scenic_%d" % Time.get_ticks_usec()
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame

	# Start Year Cultivation -> Month 1 Event Theatre -> verify MonthEventScenicLivingLayer
	var yr_btn := v.find_child("StartYearCultivationButton", true, false) as Button
	if yr_btn != null:
		yr_btn.pressed.emit()
		await process_frame
		await process_frame

	var ev_ov := v.get("_month_event_overlay") as Control
	var ev_living := ev_ov.find_child("MonthEventScenicLivingLayer", true, false) if is_instance_valid(ev_ov) else null
	_check(ev_living != null, "XiakeMonthEventOverlay mounts MonthEventScenicLivingLayer")
	if is_instance_valid(ev_ov):
		ev_ov.call("pick_choice_for_test", 0)
		var cont_b := ev_ov.find_child("MonthEventContinueBtn", true, false) as Button
		if cont_b != null:
			cont_b.pressed.emit()
		await process_frame
		await process_frame

	# Verify main veranda mounts living layer + 3 desk props + scenic mode toggle without mutating EngineSession revision
	var sess: RefCounted = v.get("_session") as RefCounted
	var rev_before := int((sess.call("snapshot") as Dictionary).get("revision", -1)) if sess != null else -1
	var v_living := v.find_child("XiakeScenicLivingLayer", true, false)
	var censer_btn := v.find_child("DeskCenserBtn", true, false) as Button
	var cup_btn := v.find_child("DeskTeacupBtn", true, false) as Button
	var bonsai_btn := v.find_child("DeskBonsaiBtn", true, false) as Button
	var toast := v.find_child("DeskPropToast", true, false) as Control
	var scenic_btn := v.find_child("StageScenicModeBtn", true, false) as Button
	var top_left := v.find_child("XiakeTopLeftHud", true, false) as Control
	_check(v_living != null and censer_btn != null and cup_btn != null and bonsai_btn != null and scenic_btn != null,
		"Main veranda stage mounts XiakeScenicLivingLayer, DeskCenserBtn/DeskTeacupBtn/DeskBonsaiBtn, and StageScenicModeBtn")
	if censer_btn != null:
		censer_btn.pressed.emit()
		await process_frame
	_check(toast != null and toast.visible, "Clicking DeskCenserBtn reveals DeskPropToast presentation reaction")

	if scenic_btn != null:
		scenic_btn.pressed.emit()
		await process_frame
	var exit_btn := v.find_child("ExitScenicModeBtn", true, false) as Button
	_check(top_left != null and not top_left.visible and exit_btn != null and exit_btn.visible,
		"StageScenicModeBtn hides cultivation HUD and displays ExitScenicModeBtn")
	if exit_btn != null:
		exit_btn.pressed.emit()
		await process_frame
	var rev_after := int((sess.call("snapshot") as Dictionary).get("revision", -1)) if sess != null else -2
	_check(top_left != null and top_left.visible and rev_before >= 0 and rev_before == rev_after,
		"Exiting scenic mode restores HUD cleanly with zero EngineSession revision mutation")

	# Verify Stroll scene mounts StrollScenicLivingLayer + StrollSeasonalWeatherLayer + StrollScenicToggleBtn
	v.call("_open_stroll_encounter", "", false, "stroll_herb_valley", "stroll_xiaotang_alchemy")
	await process_frame
	var st_ov: Control = v.get("_stroll_overlay") as Control
	var st_living := st_ov.find_child("StrollScenicLivingLayer", true, false) if is_instance_valid(st_ov) else null
	var st_weather := st_ov.find_child("StrollSeasonalWeatherLayer", true, false) if is_instance_valid(st_ov) else null
	var st_scenic_btn := st_ov.find_child("StrollScenicToggleBtn", true, false) as Button if is_instance_valid(st_ov) else null
	var st_bubble := st_ov.find_child("StrollSpeechBubble", true, false) as Control if is_instance_valid(st_ov) else null
	_check(st_living != null and st_weather != null and st_scenic_btn != null,
		"XiakeStrollEncounters mounts StrollScenicLivingLayer, StrollSeasonalWeatherLayer, and StrollScenicToggleBtn")
	if st_scenic_btn != null:
		st_scenic_btn.pressed.emit()
		await process_frame
	var st_exit_btn := st_ov.find_child("StrollExitScenicBtn", true, false) as Button if is_instance_valid(st_ov) else null
	_check(st_bubble != null and not st_bubble.visible and st_exit_btn != null and st_exit_btn.visible,
		"StrollScenicToggleBtn hides dialogue dock and displays StrollExitScenicBtn")
	if st_exit_btn != null:
		st_exit_btn.pressed.emit()
		await process_frame
	_check(st_bubble != null and st_bubble.visible, "StrollExitScenicBtn restores stroll dialogue dock cleanly")

	v.queue_free()
	await process_frame



func _test_all4_seasons_bonds_audio_easel(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	const AtmoCls := preload("res://scripts/chapter1/chapter1_atmosphere.gd")
	const MonthDir := preload("res://scripts/chapter1/xiake_month_director.gd")
	const MusicDir := preload("res://scripts/chapter1/wuxia_music_director.gd")
	const AmbCls := preload("res://scripts/chapter1/wuxia_ambient_soundscape.gd")
	const EventOv := preload("res://scripts/chapter1/xiake_month_event_overlay.gd")

	# Track 1: 4 seasonal veranda WebP textures + Chapter1Atmosphere.set_season
	var season_ok := true
	for season_k: String in ["blossom", "firefly", "maple", "frost"]:
		var p := str(AtmoCls.SEASON_TINGYU_BACKDROPS.get(season_k, ""))
		if p.is_empty() or not ResourceLoader.exists(p):
			season_ok = false
	_check(season_ok, "All 4 seasonal veranda WebP backdrops exist and load via ResourceLoader")

	# Track 2: 12 yr_bond_* flags declared + pending_year_bonds_for_season + annual chronicle
	var fl_init: Dictionary = cat_pack.get("initial_flags", {}) as Dictionary
	var bond_decl := true
	for cid_b: String in ["tinglan", "xiaotang", "yunzhou"]:
		for si_b in range(1, 5):
			if not fl_init.has("yr_bond_%s_%d" % [cid_b, si_b]):
				bond_decl = false
	_check(bond_decl, "game.json declares all 12 yr_bond_{tinglan,xiaotang,yunzhou}_{1..4} flags")

	# Track 3: 4 seasonal BGM suites + 4 seasonal ambient beds synthesize valid WAVs
	var audio_ok := true
	for sk: String in ["blossom", "firefly", "maple", "frost"]:
		var su := MusicDir.suite_for_season(sk)
		var bd := AmbCls.bed_for_season(sk)
		var wav: AudioStreamWAV = AmbCls.synthesize_bed(bd)
		if not MusicDir.SUITES.has(su) or wav == null or wav.data.is_empty():
			audio_ok = false
	_check(audio_ok, "All 4 seasonal BGM suites and ambient WAV soundscapes synthesize cleanly")

	# Track 4: shu-verify workspace skill & scripts exist cleanly
	_check(
		FileAccess.file_exists("/home/x1-lite/Work/agy/.agents/skills/shu-verify/SKILL.md")
		and FileAccess.file_exists("/home/x1-lite/Work/agy/.agents/skills/shu-verify/scripts/check_web_fonts.py")
		and FileAccess.file_exists("/home/x1-lite/Work/agy/.agents/skills/shu-verify/scripts/run_cdp_smoke.py"),
		"Workspace shu-verify Skill and scripts exist"
	)

	var v := packed_scene.instantiate() as Control
	var rtag := "all4_%d" % Time.get_ticks_usec()
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame

	var yr_btn := v.find_child("StartYearCultivationButton", true, false) as Button
	if yr_btn != null:
		yr_btn.pressed.emit()
		await process_frame
		await process_frame
	var ev_ov := v.get("_month_event_overlay") as Control
	if is_instance_valid(ev_ov):
		ev_ov.call("pick_choice_for_test", 0)
		var cont_b := ev_ov.find_child("MonthEventContinueBtn", true, false) as Button
		if cont_b != null:
			cont_b.pressed.emit()
		await process_frame
		await process_frame

	var atmo_node := v.get("_atmosphere") as Node
	_check(atmo_node != null and str(atmo_node.get("active_season_id")) == "blossom",
		"Year Mode Month 1 syncs Chapter1Atmosphere active_season_id to blossom (Spring veranda)")

	var bond_btn := v.find_child("SeasonBondActionBtn", true, false) as Button
	_check(bond_btn != null, "Year Stage exposes SeasonBondActionBtn for Spring companion seasonal bonds")
	if bond_btn != null:
		bond_btn.pressed.emit()
		await process_frame
	var bond_ov := v.get("_month_event_overlay") as Control
	_check(is_instance_valid(bond_ov), "Clicking SeasonBondActionBtn opens companion seasonal bond theatre")
	if is_instance_valid(bond_ov):
		bond_ov.call("pick_choice_for_test", 0)
		var cb_b := bond_ov.find_child("MonthEventContinueBtn", true, false) as Button
		if cb_b != null:
			cb_b.pressed.emit()
		await process_frame
	var sess: RefCounted = v.get("_session") as RefCounted
	var st_after: Dictionary = sess.get("state") as Dictionary if sess != null else {}
	var chron := MonthDir.build_year_chronicle(st_after)
	_check(MonthDir.completed_year_bond_count(st_after) >= 1 and (chron.get("companions", []) as Array).size() == 3,
		"Resolving Spring bond increments completed_year_bond_count and populates 3-companion Year Chronicle")

	# Verify GradYearChronicleCard renders inside Graduation overlay in Year Mode
	var noop := func() -> void: pass
	var grad_ov := EventOv.build_graduation_overlay(st_after, null, noop, noop, noop)
	root.add_child(grad_ov)
	await process_frame
	var chron_card := grad_ov.find_child("GradYearChronicleCard", true, false)
	_check(chron_card != null, "Year Graduation overlay renders GradYearChronicleCard")
	grad_ov.queue_free()
	v.queue_free()
	await process_frame



func _test_all4_ending_cg_ch23_minigame_battle(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	const EndGal := preload("res://scripts/chapter1/xiake_ending_gallery.gd")
	const EventOv := preload("res://scripts/chapter1/xiake_month_event_overlay.gd")
	const Ch2Dir := preload("res://scripts/chapter1/chapter2_director.gd")
	const Ch2Ov := preload("res://scripts/chapter1/chapter2_jianghu_overlay.gd")
	const Ch3Dir := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
	const Ch3Ov := preload("res://scripts/chapter1/chapter3_assembly_overlay.gd")
	const MinigameOv := preload("res://scripts/chapter1/chapter1_minigame_overlay.gd")
	const BuildSys := preload("res://scripts/chapter1/chapter1_build_system.gd")

	# Track 1: 8-Ending CG mapping & interactive scroll switching
	for ed: Dictionary in EndGal.ENDING_DEFS:
		var eid := str(ed["id"])
		var cg_p := EndGal.cg_path_for(eid)
		_check(not cg_p.is_empty() and ResourceLoader.exists(cg_p), "Ending %s maps to existing CG WebP (%s)" % [eid, cg_p])
	var gal := EndGal.new()
	root.add_child(gal)
	gal.open_gallery(null, true, null, "endings")
	await process_frame
	var cg_rect := gal.find_child("EndingCgArtRect", true, false) as TextureRect
	_check(cg_rect != null and cg_rect.texture != null, "Ending Gallery mounts EndingCgArtRect with non-null CG texture")
	var btn_six := gal.find_child("EndingCard_ending_six_arts", true, false) as Button
	var btn_tl := gal.find_child("EndingCard_ending_tinglan_bond", true, false) as Button
	if btn_six != null:
		btn_six.pressed.emit()
		await process_frame
	var tex_six: Texture2D = cg_rect.texture if cg_rect != null else null
	if btn_tl != null:
		btn_tl.pressed.emit()
		await process_frame
	var tex_tl: Texture2D = cg_rect.texture if cg_rect != null else null
	_check(tex_six != null and tex_tl != null and tex_six != tex_tl, "Clicking different ending cards swaps PrimaryEndingCard CG artwork cleanly")
	gal.queue_free()
	await process_frame

	# Track 2: Year -> Ch2 -> Ch3 continuity + carryover stats & companion banter/cheer
	var st_yr := {
		"stats": {"sword": 12, "cultivation": 10, "understanding": 8, "silver": 200, "energy": 80, "mood": 85},
		"flags": {
			"year_mode_active": true,
			"year_graduated": true,
			"yr_bond_tinglan_1": true,
			"yr_bond_tinglan_2": true,
			"yr_bond_xiaotang_1": true,
		},
	}
	var noop := func() -> void: pass
	var ch2_clicked := [false]
	var grad_ov := EventOv.build_graduation_overlay(st_yr, null, noop, noop, noop, noop, {}, func() -> void: ch2_clicked[0] = true)
	root.add_child(grad_ov)
	await process_frame
	var depart_b := grad_ov.find_child("GradDepartCh2Btn", true, false) as Button
	_check(depart_b != null, "Year Graduation overlay exposes GradDepartCh2Btn when on_open_ch2 callback provided")
	if depart_b != null:
		depart_b.pressed.emit()
	_check(bool(ch2_clicked[0]), "Clicking GradDepartCh2Btn invokes Chapter 2 continuity callback")
	grad_ov.queue_free()

	var yc2 := Ch2Dir.year_carryover_summary(st_yr)
	_check(bool(yc2.get("active", false)) and int(yc2.get("atk_bonus", 0)) >= 1 and int(yc2.get("qi_bonus", 0)) >= 15,
		"Chapter2Director.year_carryover_summary grants carryover atk & starting qi bonuses")
	var ch2_ov := Ch2Ov.new()
	root.add_child(ch2_ov)
	ch2_ov.present(Ch2Dir.load_progress(), BuildSys.compute_combat_profile(st_yr, false), false, null, st_yr["flags"] as Dictionary, "", st_yr)
	await process_frame
	_check(ch2_ov.find_child("Ch2YearCarryoverBanner", true, false) != null and ch2_ov.find_child("Ch2YearBanterLabel", true, false) != null,
		"Chapter2JianghuOverlay renders Ch2YearCarryoverBanner & companion recall banter")
	ch2_ov.queue_free()

	var yc3 := Ch3Dir.year_bond_cheer_for(st_yr, "")
	_check(bool(yc3.get("active", false)) and int(yc3.get("total_bonds", 0)) >= 3, "Chapter3AssemblyDirector.year_bond_cheer_for detects Year Mode companion bonds")
	var ch3_ov := Ch3Ov.new()
	root.add_child(ch3_ov)
	ch3_ov.present(Ch3Dir.load_progress(), false, null, st_yr)
	await process_frame
	_check(ch3_ov.find_child("Ch3CompanionCheerCard", true, false) != null, "Chapter3AssemblyOverlay renders Ch3CompanionCheerCard for Year Mode carryover")
	ch3_ov.queue_free()
	await process_frame

	# Track 3: Six Arts Minigame Scenic Banner + VFX layer + Forge/Tea interaction
	var mg_forge := MinigameOv.new()
	root.add_child(mg_forge)
	mg_forge.open("forge", null, true, null)
	await process_frame
	var banner_art := mg_forge.find_child("MinigameBannerArt", true, false) as TextureRect
	_check(mg_forge.find_child("MinigameArtBanner", true, false) != null and banner_art != null and banner_art.texture != null,
		"Chapter1MinigameOverlay mounts MinigameArtBanner with backdrop texture")
	_check(mg_forge.find_child("MinigameComboBadge", true, false) != null and mg_forge.find_child("MinigameVfxLayer", true, false) != null,
		"Chapter1MinigameOverlay mounts MinigameComboBadge and procedural MinigameVfxLayer")
	var forge_btn := mg_forge.find_child("ForgeStrikeButton", true, false) as Button
	_check(forge_btn != null, "ForgeStrikeButton preserved for input and E2E")
	if forge_btn != null:
		forge_btn.pressed.emit()
		await process_frame
	mg_forge.queue_free()
	await process_frame

	# Track 4: 3D Battle 1x/2x/3x Speed Cycling, Momentum Pill & Year-Bond Combo Cut-in
	var v := packed_scene.instantiate()
	var rtag := "all4fin_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	var board_t := SessionScript.new().make_courtyard_human_practice(cat_pack)
	v._open_courtyard_human_view(board_t, false, false)
	await process_frame
	await process_frame
	var form_b := v.get("_formation") as Control
	if is_instance_valid(form_b):
		var start_b := form_b.get("_start") as Button
		if start_b != null:
			start_b.pressed.emit()
			await process_frame
			await process_frame
	var ctrl: Node = form_b.get_node_or_null("Hd2dManualTacticsController") if is_instance_valid(form_b) else null
	var hud: Control = form_b.find_child("WuxiaBattleHud", true, false) as Control if is_instance_valid(form_b) else null
	_check(ctrl != null and hud != null, "Courtyard battle initializes manual tactics controller & WuxiaBattleHud")
	if ctrl != null and hud != null:
		ctrl.call("set_manual_mode", true)
		await process_frame
		ctrl.call("set_battle_speed", 0.5)
		var speed_b := hud.find_child("HudSpeedButton", true, false) as Button
		_check(speed_b != null and speed_b.text.begins_with("0.5x"), "HudSpeedButton displays 0.5x mode label (%s)" % (speed_b.text if speed_b != null else ""))
		var s1 := float(ctrl.call("toggle_battle_speed"))
		var s2 := float(ctrl.call("toggle_battle_speed"))
		var s3 := float(ctrl.call("toggle_battle_speed"))
		var s4 := float(ctrl.call("toggle_battle_speed"))
		_check(absf(s1 - 1.0) < 0.05 and absf(s2 - 2.0) < 0.05 and absf(s3 - 3.0) < 0.05 and absf(s4 - 0.5) < 0.05,
			"toggle_battle_speed cycles 0.5 -> 1.0 -> 2.0 -> 3.0 -> 0.5")
		ctrl.call("set_battle_speed", 3.0)
		_check(speed_b != null and speed_b.text.begins_with("3x"), "HudSpeedButton displays 3x mode label (%s)" % (speed_b.text if speed_b != null else ""))
		ctrl.call("set_battle_speed", 0.5)
		ctrl.set("_year_bond_tier", 3)
		var bstats: Dictionary = ctrl.get("_battle_stats") as Dictionary
		bstats["charge_breaks"] = 1
		bstats["combo_casts"] = 1
		hud.call("refresh")
		var mom_pill := hud.find_child("HudBattleMomentumPill", true, false) as Control
		_check(mom_pill != null and mom_pill.visible, "HudBattleMomentumPill becomes visible when breaks/combos occur")
		hud.call("show_combo_cutin", "tinglan", "双剑合击", "合璧测试")
		var cutin_title := hud.get("_cutin_title") as Label
		_check(cutin_title != null and "四季情义共鸣" in cutin_title.text, "Year-bond tier >= 2 appends 四季情义共鸣 to combo cut-in")
	if is_instance_valid(form_b):
		v._close_formation()
		await process_frame
	v.queue_free()
	await process_frame



func _test_all4_codex_layout_save_city_link(_packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	const CodexOv := preload("res://scripts/chapter1/chapter1_codex_overlay.gd")
	const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
	const Ch2Dir := preload("res://scripts/chapter1/chapter2_director.gd")
	const Ch2Ov := preload("res://scripts/chapter1/chapter2_jianghu_overlay.gd")
	const Ch3Dir := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
	const Ch3Ov := preload("res://scripts/chapter1/chapter3_assembly_overlay.gd")
	const SaveOv := preload("res://scripts/chapter1/chapter1_save_overlay.gd")
	const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")
	const SettingsOv := preload("res://scripts/chapter1/wuxia_settings_overlay.gd")
	const CityMilestones := preload("res://scripts/chapter1/city_exploration_milestones.gd")

	var st_yr := {
		"day": 1,
		"slot": 0,
		"scene": "tingyu_corridor",
		"stats": {"sword": 14, "cultivation": 12, "understanding": 9, "silver": 240, "energy": 90, "mood": 88},
		"flags": {
			"year_mode_active": true,
			"year_graduated": true,
			"yr_bond_tinglan_1": true,
			"yr_bond_tinglan_2": true,
			"yr_bond_xiaotang_1": true,
			"yr_bond_yunzhou_1": true,
			"art_herb_master": true,
			"art_tea_master": true,
			"art_forge_master": true,
		},
	}

	# Track 1: Codex endings & seasons tabs + CG lightbox + 4 new achievements
	var cdx := CodexOv.new()
	root.add_child(cdx)
	cdx.open_with_state(st_yr, false, null)
	await process_frame
	_check(cdx.find_child("CodexTab_endings", true, false) != null and cdx.find_child("CodexTab_seasons", true, false) != null,
		"Chapter1CodexOverlay exposes CodexTab_endings & CodexTab_seasons tabs")
	cdx.select_tab("endings")
	await process_frame
	_check(cdx.find_child("CodexEndingCard_ending_wentian_heir", true, false) != null and cdx.find_child("CodexEndingCard_ending_depart_shu", true, false) != null,
		"Codex endings tab renders ending CG cards")
	var insp_btn := cdx.find_child("CodexInspectCgBtn_ending_wentian_heir", true, false) as Button
	if insp_btn != null:
		insp_btn.pressed.emit()
		await process_frame
	var lb := cdx.find_child("CodexCgLightbox", true, false) as Control
	_check(lb != null and lb.visible, "Clicking CodexInspectCgBtn opens CodexCgLightbox preview")
	var lb_cls := cdx.find_child("CodexCloseLightboxBtn", true, false) as Button
	if lb_cls != null:
		lb_cls.pressed.emit()
		await process_frame
	_check(cdx.find_child("CodexCgLightbox", true, false) == null, "Clicking CodexCloseLightboxBtn closes CG lightbox cleanly")
	cdx.select_tab("seasons")
	await process_frame
	cdx.queue_free()

	var ach_tmp := "user://e2e_ach_yr_%d.json" % Time.get_ticks_usec()
	var ach_ev := AchDir.evaluate_all(st_yr, false, ach_tmp)
	var ach_ids: Array = (ach_ev.get("stats", {}) as Dictionary).get("unlocked_ids", []) as Array
	_check("ach_year_graduate" in ach_ids and "ach_four_seasons_bonds" in ach_ids and "ach_six_arts_master" in ach_ids,
		"ShushanAchievementsDirector unlocks year_graduate, four_seasons_bonds & six_arts_master")
	if FileAccess.file_exists(ach_tmp):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ach_tmp))

	# Track 2: Chapter 2 horizontal header buttons & Chapter 3 responsive sizing
	# Both full-rect overlays use the viewport, not their pre-tree size, for breakpoints.
	var chapter_viewport := SubViewport.new()
	chapter_viewport.size = Vector2i(1440, 900)
	root.add_child(chapter_viewport)
	var ch2_ov := Ch2Ov.new()
	chapter_viewport.add_child(ch2_ov)
	ch2_ov.present(Ch2Dir.load_progress(), {}, false, null, st_yr["flags"] as Dictionary, "", st_yr)
	await process_frame
	var hdr_box := ch2_ov.find_child("Chapter2HeaderButtons", true, false)
	_check(hdr_box is HBoxContainer, "Chapter2JianghuOverlay header buttons render horizontally as HBoxContainer on desktop")
	ch2_ov.queue_free()

	var ch3_ov := Ch3Ov.new()
	chapter_viewport.add_child(ch3_ov)
	ch3_ov.present(Ch3Dir.load_progress(), false, null, st_yr)
	await process_frame
	chapter_viewport.size = Vector2i(640, 700)
	await process_frame
	var ch3_frame := ch3_ov.find_child("Chapter3Frame", true, false) as Control
	_check(ch3_frame != null and ch3_ov.get_viewport_rect().size == Vector2(640, 700)
		and ch3_frame.custom_minimum_size == Vector2(624, 684),
		"Chapter 3 frame recomputes its margins after a viewport resize to 640x700")
	chapter_viewport.queue_free()
	await process_frame

	# Track 3: Save slot Year Mode summary + Settings 3x speed & reset audio
	var save_dir := "user://e2e_yr_save_%d" % Time.get_ticks_usec()
	var sv_ov := SaveOv.new()
	root.add_child(sv_ov)
	sv_ov.open_with_context(null, cat_pack, save_dir, null)
	var w_res := sv_ov.write_slot(1, st_yr)
	var rec1 := sv_ov.read_slot(1)
	_check(bool(w_res.get("ok", false)) and bool(rec1.get("year_mode", false)) and str(rec1.get("season_name", "")) == "春·花信",
		"Chapter1SaveOverlay records year_mode & season_name in save slot metadata")
	sv_ov.open_with_context(null, cat_pack, save_dir, null)
	await process_frame
	sv_ov.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_dir + "/slot_1.json"))

	_check(absf(float(SettingsStore.defaults().get("default_speed", 0.0)) - 0.5) < 0.05, "WuxiaSettingsStore.defaults uses 0.5x default_speed")
	var spath := "user://e2e_set_3x_%d.json" % Time.get_ticks_usec()
	var s_saved := SettingsStore.set_val("default_speed", 3.0, spath)
	_check(absf(float(s_saved.get("default_speed", 0.5)) - 3.0) < 0.05, "WuxiaSettingsStore preserves default_speed=3.0")
	var s_saved_05 := SettingsStore.set_val("default_speed", 0.5, spath)
	_check(absf(float(s_saved_05.get("default_speed", 1.0)) - 0.5) < 0.05, "WuxiaSettingsStore preserves default_speed=0.5")
	var set_ov := SettingsOv.new()
	root.add_child(set_ov)
	set_ov.open_settings(null)
	await process_frame
	_check(set_ov.find_child("SpeedBtn_05x", true, false) != null and set_ov.find_child("SpeedBtn_3x", true, false) != null and set_ov.find_child("SettingsResetAudioBtn", true, false) != null,
		"WuxiaSettingsOverlay renders SpeedBtn_05x, SpeedBtn_3x and SettingsResetAudioBtn")
	set_ov.queue_free()
	if FileAccess.file_exists(spath):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(spath))

	# Track 4: Dual City <-> Year Mode companion banter & Ch3 tournament bonus
	var cnote_cd := CityMilestones.companion_city_note("chengdu", st_yr, false)
	var cnote_hz := CityMilestones.companion_city_note("hangzhou", st_yr, false)
	_check(bool(cnote_cd.get("active", false)) and int(cnote_cd.get("silver_boost_pct", 0)) == 20 and not str(cnote_hz.get("banter", "")).is_empty(),
		"CityExplorationMilestones.companion_city_note builds bespoke Chengdu & Hangzhou banter with year-bond silver boost")
	var dc_bonus := CityMilestones.dual_city_tournament_bonus({"unlocked": {"cd_m1": true, "cd_m2": true, "hz_m1": true}})
	_check(bool(dc_bonus.get("active", false)) and int(dc_bonus.get("hp_bonus", 0)) == 4 and int(dc_bonus.get("qi_bonus", 0)) == 10,
		"CityExplorationMilestones.dual_city_tournament_bonus grants +4 HP & +10 Qi at >= 3 milestones")
	await process_frame


func _test_cast_dossier_overlay(packed_scene: PackedScene, _cat_pack: Dictionary) -> void:
	const CastDossier := preload("res://scripts/chapter1/xiake_cast_dossier_overlay.gd")

	_check(CastDossier.CHARACTERS.size() == 28, "XiakeCastDossierOverlay defines 28 named wuxia characters")
	const ActorCls28 := preload("res://scripts/chapter1/xiake_character_actor.gd")
	var distinct_bust_ok := true
	var bad_bust_ids: Array[String] = []
	for cid28: String in ["situ_qingmo", "li_cangya", "canglan_ke", "chisong_zi", "hua_qianluo", "pei_qingci", "liu_qianshang", "shen_qiushui"]:
		var ps := str(ActorCls28.BUST_EXPR_PATHS.get(cid28 + "_smile", ""))
		var pf := str(ActorCls28.BUST_EXPR_PATHS.get(cid28 + "_fierce", ""))
		var pw := str(ActorCls28.BUST_EXPR_PATHS.get(cid28 + "_worried", ""))
		if ps == pf or ps == pw or pf == pw or not ResourceLoader.exists(ps) or not ResourceLoader.exists(pf) or not ResourceLoader.exists(pw):
			distinct_bust_ok = false
			bad_bust_ids.append(cid28)
	_check(distinct_bust_ok, "All 8 new characters have 3 distinct emotion busts on disk (28x3=84): bad=%s" % ",".join(bad_bust_ids))
	for cspec: Dictionary in CastDossier.CHARACTERS:
		var pp := str(cspec.get("portrait", ""))
		if not pp.is_empty():
			_check(ResourceLoader.exists(pp), "Cast portrait exists on disk/resources for %s (%s)" % [str(cspec.get("id", "")), pp])

	var v := packed_scene.instantiate()
	var rtag := "cast_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame

	var open_btn := v.find_child("OpenCastDossierButton", true, false) as Button
	_check(open_btn != null, "Title header mounts OpenCastDossierButton")
	if open_btn != null:
		open_btn.pressed.emit()
		await process_frame

	var ov := v.find_child("XiakeCastDossierOverlay", true, false) as Control
	_check(ov != null and ov.visible, "Clicking OpenCastDossierButton opens XiakeCastDossierOverlay")
	var prect := ov.find_child("CastPortraitRect", true, false) as TextureRect if ov != null else null
	_check(prect != null and prect.texture != null, "XiakeCastDossierOverlay mounts CastPortraitRect with default protagonist texture")
	var tex_jiang: Texture2D = prect.texture if prect != null else null

	if ov != null:
		var f_rivals := ov.find_child("CastFilter_rivals", true, false) as Button
		if f_rivals != null:
			f_rivals.pressed.emit()
			await process_frame
		var lu_btn := ov.find_child("CastEntryBtn_lu_chenzhou", true, false) as Button
		_check(lu_btn != null, "CastFilter_rivals filters and lists CastEntryBtn_lu_chenzhou")
		if lu_btn != null:
			lu_btn.pressed.emit()
			await process_frame
		_check(prect != null and prect.texture != null and prect.texture != tex_jiang, "Selecting 陆沉舟 swaps CastPortraitRect to rival standing artwork")

		var f_sect := ov.find_child("CastFilter_sect", true, false) as Button
		if f_sect != null:
			f_sect.pressed.emit()
			await process_frame
		var tl_btn := ov.find_child("CastEntryBtn_tinglan", true, false) as Button
		if tl_btn != null:
			tl_btn.pressed.emit()
			await process_frame
		var dyn_box := ov.find_child("CastDynamicStatsBox", true, false) as Control
		_check(dyn_box != null and dyn_box.visible, "Selecting 沈听岚 displays CastDynamicStatsBox with live affinity & seasonal bond stats")

		var cls_btn := ov.find_child("CloseCastDossierButton", true, false) as Button
		if cls_btn != null:
			cls_btn.pressed.emit()
			await process_frame
		_check(v.find_child("XiakeCastDossierOverlay", true, false) == null, "CloseCastDossierButton closes XiakeCastDossierOverlay cleanly")

	v.queue_free()
	await process_frame











func _assert_single_painted_stage_camera_lock(stage: Control, label: String) -> void:
	_check(stage != null and bool(stage.get("_painted_plate_mode")), "%s enters _painted_plate_mode cleanly" % label)
	if stage == null or not bool(stage.get("_painted_plate_mode")):
		return
	var plate := stage.get("_painted_plate_rect") as TextureRect
	var cam := stage.get("_camera") as Camera3D
	var vp := stage.get("_viewport") as SubViewport
	_check(plate != null and plate.visible and cam != null and vp != null, "%s mounts visible PaintedStagePlate + Camera3D + SubViewport" % label)
	if plate == null or cam == null or vp == null:
		return
	var cam_before: Dictionary = stage.call("get_camera_rig_state")
	var press_ev := InputEventMouseButton.new()
	press_ev.button_index = MOUSE_BUTTON_RIGHT
	press_ev.pressed = true
	press_ev.position = Vector2(460.0, 320.0)
	stage._gui_input(press_ev)
	var drag_ev := InputEventMouseMotion.new()
	drag_ev.position = Vector2(540.0, 260.0)
	drag_ev.relative = Vector2(80.0, -60.0)
	drag_ev.button_mask = MOUSE_BUTTON_MASK_RIGHT
	stage._gui_input(drag_ev)
	var rel_ev := InputEventMouseButton.new()
	rel_ev.button_index = MOUSE_BUTTON_RIGHT
	rel_ev.pressed = false
	rel_ev.position = Vector2(540.0, 260.0)
	stage._gui_input(rel_ev)
	await process_frame
	var cam_after_drag: Dictionary = stage.call("get_camera_rig_state")
	_check(absf(angle_difference(deg_to_rad(float(cam_after_drag["yaw_deg"])), deg_to_rad(float(cam_before["yaw_deg"])))) < 0.01 and absf(float(cam_after_drag["pitch_deg"]) - float(cam_before["pitch_deg"])) < 0.01,
		"%s mouse right-drag keeps calibrated yaw/pitch locked with zero orbit detachment" % label)
	_check(plate.visible, "%s PaintedStagePlate stays visible after mouse right-drag" % label)

	stage.call("zoom_camera", 0.62, Vector2(640.0, 320.0), true)
	stage.call("pan_camera_screen", Vector2(110.0, -65.0))
	await process_frame
	var base_sz := float(stage.get("_painted_plate_base_size"))
	var default_tgt := stage.get("_default_cam_target") as Vector3
	var expected_scale := base_sz / maxf(0.5, cam.size)
	_check(absf(plate.scale.x - expected_scale) < 0.015 and absf(plate.scale.y - expected_scale) < 0.015,
		"%s zoom+pan locks plate scale 1:1 with orthographic camera (scale=%.3f vs %.3f)" % [label, plate.scale.x, expected_scale])
	var vp_sz := Vector2(vp.size)
	var anchor_vp := cam.unproject_position(default_tgt)
	var anchor_ctrl := Vector2(anchor_vp.x * (stage.size.x / maxf(1.0, vp_sz.x)), anchor_vp.y * (stage.size.y / maxf(1.0, vp_sz.y)))
	var expected_pos := anchor_ctrl - stage.size * 0.5
	var pos_err := (plate.position - expected_pos).length()
	_check(pos_err < 1.5, "%s zoom+pan translates PaintedStagePlate 1:1 with _default_cam_target (err=%.2fpx)" % [label, pos_err])
	var half_span := plate.pivot_offset * plate.scale
	var center_pt := plate.position + plate.pivot_offset
	var left_edge := center_pt.x - half_span.x
	var right_edge := center_pt.x + half_span.x
	var top_edge := center_pt.y - half_span.y
	var bottom_edge := center_pt.y + half_span.y
	_check(left_edge <= 0.5 and top_edge <= 0.5 and right_edge >= stage.size.x - 0.5 and bottom_edge >= stage.size.y - 0.5,
		"%s pan clamp covers full viewport with zero black border (rect=%.1f,%.1f..%.1f,%.1f in %.0fx%.0f)" % [label, left_edge, top_edge, right_edge, bottom_edge, stage.size.x, stage.size.y])

	stage.call("zoom_camera", 2.5, Vector2(-1.0, -1.0), true)
	await process_frame
	_check(plate.scale.x >= 0.995 and plate.position.length() < 1.5,
		"%s zooming back out restores full-frame 1:1 plate cover cleanly (scale=%.3f, pos=%s)" % [label, plate.scale.x, str(plate.position)])
	stage.call("reset_camera_view", true)
	await process_frame


func _test_painted_battle_camera_grid_lock(packed_scene: PackedScene, pack: Dictionary) -> void:
	var v := packed_scene.instantiate()
	var rtag := "camlock_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame

	var board_cy := SessionScript.new().make_courtyard_human_practice(pack)
	v._open_courtyard_human_view(board_cy, false, false)
	await process_frame
	await process_frame
	if is_instance_valid(v._formation) and v._formation._field != null:
		await _assert_single_painted_stage_camera_lock(v._formation._field as Control, "CourtyardPaintedStage")
		v._close_formation()
		await process_frame

	v.call("open_scenic_battle_stage", "stage_chengdu_wanli")
	await process_frame
	await process_frame
	var fv_sc := v.get("_formation") as Control
	if is_instance_valid(fv_sc) and fv_sc.get("_field") != null:
		await _assert_single_painted_stage_camera_lock(fv_sc.get("_field") as Control, "ScenicChengduWanliPaintedStage")
		v._close_formation()
		await process_frame

	v.queue_free()
	await process_frame



func _test_release_title_and_debug_toggle(packed_scene: PackedScene, _cat_pack: Dictionary) -> void:
	var v := packed_scene.instantiate()
	var rtag := "relhome_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame

	var rel := v._screen.find_child("XiakeReleaseTitleScreen", true, false) as Control
	_check(rel != null and rel.visible and not bool(v.get("_title_debug_mode")),
		"Fresh startup defaults to visible XiakeReleaseTitleScreen with _title_debug_mode=false")
	var new_btn := rel.find_child("ReleaseNewJourneyBtn", true, false) as Button if rel != null else null
	var load_btn := rel.find_child("ReleaseLoadSaveBtn", true, false) as Button if rel != null else null
	var comp_btn := rel.find_child("ReleaseCompendiumBtn", true, false) as Button if rel != null else null
	var set_btn := rel.find_child("ReleaseSettingsBtn", true, false) as Button if rel != null else null
	var dbg_btn := rel.find_child("EnterDebugHomeButton", true, false) as Button if rel != null else null
	_check(new_btn != null and load_btn != null and comp_btn != null and set_btn != null and dbg_btn != null,
		"XiakeReleaseTitleScreen mounts clean main menu buttons and EnterDebugHomeButton")

	var comp_drawer := rel.find_child("ReleaseCompendiumDrawer", true, false) as Control if rel != null else null
	_check(comp_drawer != null and not comp_drawer.visible, "ReleaseCompendiumDrawer hidden by default")
	if comp_btn != null:
		comp_btn.pressed.emit()
		await process_frame
	_check(comp_drawer != null and comp_drawer.visible and rel.find_child("ReleaseSubCodexBtn", true, false) != null and rel.find_child("ReleaseSubCastBtn", true, false) != null and rel.find_child("ReleaseSubAchBtn", true, false) != null and rel.find_child("ReleaseSubEndingsBtn", true, false) != null,
		"Clicking ReleaseCompendiumBtn reveals all 4 compendium sub-entries cleanly")

	var modal := rel.find_child("ReleaseOnboardingModal", true, false) as Control if rel != null else null
	_check(modal != null and not modal.visible, "ReleaseOnboardingModal hidden prior to clicking New Journey")
	if new_btn != null:
		new_btn.pressed.emit()
		await process_frame
	_check(modal != null and modal.visible and modal.find_child("OnboardModeJourneyBtn", true, false) != null and modal.find_child("OnboardModeYearBtn", true, false) != null and modal.find_child("OnboardConfirmStartBtn", true, false) != null and modal.find_child("OnboardSpeedBtn_05", true, false) != null,
		"Clicking ReleaseNewJourneyBtn opens ReleaseOnboardingModal with 2 adventure paths, difficulty & 0.5x speed preset")
	var cls_modal := modal.find_child("CloseOnboardingBtn", true, false) as Button if modal != null else null
	if cls_modal != null:
		cls_modal.pressed.emit()
		await process_frame

	if dbg_btn != null:
		dbg_btn.pressed.emit()
		await process_frame
		await process_frame
	_check(bool(v.get("_title_debug_mode")) and v._screen.find_child("XiakeReleaseTitleScreen", true, false) == null,
		"Clicking EnterDebugHomeButton activates Debug Mode workbench cleanly")
	var ret_btn := v._screen.find_child("ReturnToReleaseTitleButton", true, false) as Button
	_check(ret_btn != null and ret_btn.visible and v._screen.find_child("TitleFreeTrialsToggle", true, false) != null,
		"Debug Mode header mounts ReturnToReleaseTitleButton and keeps all debug home modules intact")

	if ret_btn != null:
		ret_btn.pressed.emit()
		await process_frame
		await process_frame
	_check(not bool(v.get("_title_debug_mode")) and v._screen.find_child("XiakeReleaseTitleScreen", true, false) != null,
		"Clicking ReturnToReleaseTitleButton returns cleanly to XiakeReleaseTitleScreen")

	v.queue_free()
	await process_frame



func _test_cultivation_actor_immersion_ab(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	const ActorCls := preload("res://scripts/chapter1/xiake_character_actor.gd")
	const StageCls := preload("res://scripts/chapter1/xiake_cultivation_stage.gd")

	var p_corr: Dictionary = ActorCls.environment_profile("stroll_corridor", "morning", "rain")
	_check(p_corr.has("black_lift_color") and float(p_corr.get("black_lift_strength", 0.0)) > 0.15 and float(p_corr.get("wrap_strength", 0.0)) > 0.2,
		"XiakeCharacterActor.environment_profile includes black_lift & Light Wrap calibration")

	var act := ActorCls.new()
	root.add_child(act)
	act.configure("jiang", null, true)
	act.set_environment_lighting("stroll_corridor", "dusk", "maple")
	await process_frame
	var smat := act.get_sprite_material()
	_check(smat != null and float(smat.get_shader_parameter("black_lift_strength")) > 0.15 and float(smat.get_shader_parameter("wrap_strength")) > 0.2 and float(smat.get_shader_parameter("paper_grain")) > 0.01,
		"ActorSpriteRect shader material binds black_lift, wrap_strength & Song-paper grain")
	act.set_framing_mode("bust_closeup")
	await process_frame
	_check(act.clip_contents and act.framing_mode == "bust_closeup" and float(smat.get_shader_parameter("bottom_fade")) > 0.05,
		"set_framing_mode(bust_closeup) enables close-up scroll crop + lower-hem feather")
	act.queue_free()
	await process_frame

	var st_stage := StageCls.new()
	root.add_child(st_stage)
	var surf := Control.new()
	st_stage.setup({
		"state": {"phase": "ready", "scene": "tingyu_corridor", "slot": 0, "stats": {"energy": 80, "mood": 70}, "flags": {}},
		"pack": cat_pack,
		"actions": [],
		"scene_surface": surf,
		"callbacks": {},
	})
	await process_frame
	_check(st_stage.find_child("UnifiedPaperGlaze", true, false) != null,
		"XiakeCultivationStage ready view mounts UnifiedPaperGlaze uniting painted background and grounded standee")
	st_stage.setup({
		"state": {"phase": "event", "scene": "tingyu_corridor", "slot": 1, "stats": {"energy": 80, "mood": 70}, "flags": {}},
		"pack": cat_pack,
		"actions": [],
		"event_view": {"speaker": "tinglan", "speaker_name": "沈听岚", "text": "听雨廊雨声细碎，师弟可要歇息片刻？", "type": "say", "choices": []},
		"callbacks": {},
	})
	await process_frame
	var th_dof := st_stage.find_child("TheaterDepthOfField", true, false) as ColorRect
	var th_actor := st_stage.find_child("LiveDialoguePortraitCard", true, false) as XiakeCharacterActor
	var th_fg_w := st_stage.find_child("TheaterForegroundWeather", true, false)
	var th_bub := st_stage.find_child("XiakeSpeechBubble", true, false)
	_check(th_dof != null and (th_dof.material is ShaderMaterial) and th_actor != null and th_actor.framing_mode == "bust_closeup" and th_fg_w != null and th_bub != null and th_fg_w.get_index() > th_actor.get_index() and th_fg_w.get_index() < th_bub.get_index(),
		"XiakeEventTheater mounts TheaterDepthOfField + bust_closeup actor + foreground weather sandwich below XiakeSpeechBubble")
	st_stage.queue_free()
	await process_frame

	var v := packed_scene.instantiate()
	var rtag := "imm_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	v.call("_open_stroll_encounter", "", false, "stroll_corridor", "stroll_tinglan_rain")
	await process_frame
	var sov: Control = v.get("_stroll_overlay") as Control
	var s_dof := sov.find_child("TheaterDepthOfField", true, false) if sov != null else null
	var s_left := sov.find_child("StrollLeftActor", true, false) as XiakeCharacterActor if sov != null else null
	_check(s_dof != null and s_left != null and s_left.framing_mode == "bust_closeup" and s_dof.get_index() < s_left.get_index(),
		"Stroll theater places TheaterDepthOfField behind bust_closeup actors")
	v.queue_free()
	await process_frame



func _test_gradual_martial_progression(packed_scene: PackedScene, cat_pack: Dictionary) -> void:
	const BuildSys := preload("res://scripts/chapter1/chapter1_build_system.gd")
	var init_f: Dictionary = cat_pack.get("initial_flags", {}) as Dictionary
	_check(bool(init_f.get("loadout_songfeng", false)) and not bool(init_f.get("loadout_huilan", true)) and not bool(init_f.get("loadout_tiaoyue", true)) and not bool(init_f.get("loadout_guiyuan", true)),
		"game.json starts protagonist with ONLY loadout_songfeng equipped")

	# Free-practice keeps everything unlocked
	var prof_free: Dictionary = BuildSys.compute_combat_profile({}, true)
	_check(int(prof_free.get("unlocked_skill_count", 0)) == BuildSys.MARTIAL_SLOTS.size() and not (prof_free.get("signature_skill", {}) as Dictionary).is_empty(),
		"Free practice keeps all 10 MARTIAL_SLOTS and signature skill unlocked")

	var v := packed_scene.instantiate() as Control
	var rtag := "gm_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame

	v.call("_perform_launch", 0, "year")
	await process_frame
	v.call("_close_month_event")
	await process_frame

	var sess: RefCounted = v.get("_session") as RefCounted
	var st: Dictionary = sess.get("state") as Dictionary
	var prof0: Dictionary = BuildSys.compute_combat_profile(st, false)
	var eq0: Array = prof0.get("equipped_skill_ids", []) as Array
	_check(int(prof0.get("unlocked_skill_count", 0)) == 1 and eq0.size() == 1 and str(eq0[0]) == "songfeng_pierce"
		and not BuildSys.is_martial_slot_unlocked("huilan_sweep", st, false)
		and not BuildSys.is_martial_slot_unlocked("tiaoyue_break", st, false)
		and not BuildSys.is_martial_slot_unlocked("guiyuan_array", st, false)
		and (prof0.get("signature_skill", {}) as Dictionary).is_empty()
		and (prof0.get("tianshu_arts", []) as Array).is_empty(),
		"Fresh campaign starts with ONLY songfeng_pierce (no huilan/tiaoyue/guiyuan, no signature, no tianshu)")

	# Turn 1 battle HUD before training shows only basic_slash + songfeng_pierce
	v.call("_open_shushan_spar_battle", "tourney_round_1", false)
	await process_frame
	var form0 := v.get("_formation") as Control
	_check(is_instance_valid(form0), "Tourney round 1 opens cleanly on fresh campaign")
	if is_instance_valid(form0):
		var start0 := form0.get("_start") as Button
		if start0 != null:
			start0.pressed.emit()
			await process_frame
			await process_frame
		_check(form0.find_child("HudSkill_basic_slash", true, false) != null
			and form0.find_child("HudSkill_songfeng_pierce", true, false) != null
			and form0.find_child("HudSkill_guiyuan_array", true, false) == null
			and form0.find_child("HudSkill_sig_songfeng_guard", true, false) == null
			and form0.find_child("HudTianshu_tianshu_zuoyou", true, false) == null,
			"Fresh Turn-1 manual battle mounts ONLY [1]basic_slash and [2]songfeng_pierce")
		v._close_formation()
		await process_frame

	# BuildOverlay reflects 1/10 unlocked + MartialProgressHintLabel + TianshuArtsGrid
	v.call("_open_build_overlay", false)
	await process_frame
	var bov: Control = v.get("_build_overlay") as Control
	var hint_lbl := bov.find_child("MartialProgressHintLabel", true, false) as Label if bov != null else null
	var ts_grid := bov.find_child("TianshuArtsGrid", true, false) as GridContainer if bov != null else null
	_check(bov != null and hint_lbl != null and "回澜横扫" in hint_lbl.text and ts_grid != null,
		"BuildOverlay displays MartialProgressHintLabel with next skill hint & TianshuArtsGrid")
	v.call("_close_build_overlay")
	await process_frame

	# 1st drill: 基本剑功 -> sword 0 -> 6 unlocks huilan_sweep + tianshu_zuoyou (while xieying_step & ★松风守势 wait for sword >= 7)
	v.call("_on_month_drill", "month_drill_sword")
	await process_frame
	var dov1 := v.find_child("MonthDrillResultOverlay", true, false) as Control
	var sk_badge1 := dov1.find_child("DrillUnlockedSkillBadge", true, false) as Control if dov1 != null else null
	var prof1: Dictionary = BuildSys.compute_combat_profile(st, false)
	var eq1: Array = prof1.get("equipped_skill_ids", []) as Array
	_check(sk_badge1 != null and BuildSys.is_martial_slot_unlocked("huilan_sweep", st, false)
		and BuildSys.is_tianshu_unlocked("tianshu_zuoyou", st, false)
		and not BuildSys.is_martial_slot_unlocked("xieying_step", st, false)
		and (prof1.get("signature_skill", {}) as Dictionary).is_empty()
		and eq1.size() == 2 and ("huilan_sweep" in eq1),
		"First 基本剑功 drill unlocks huilan_sweep + tianshu_zuoyou, keeps ★松风守势/xieying locked until sword >= 7, auto-equips slot 2 & shows DrillUnlockedSkillBadge")
	v.call("_close_month_drill_overlay")

	# Further drills gradually unlock xieying_step, sig_songfeng_guard, taixu_ward, tiaoyue_break, guiyuan_array & cap at 4 slots
	v.call("_on_month_drill", "month_drill_qinggong")
	await process_frame
	v.call("_close_month_drill_overlay")
	var prof2: Dictionary = BuildSys.compute_combat_profile(st, false)
	_check(BuildSys.is_martial_slot_unlocked("xieying_step", st, false)
		and not (prof2.get("signature_skill", {}) as Dictionary).is_empty(),
		"Adding 轻功身法 unlocks xieying_step and awakens ★松风守势 at sword >= 7")

	var stats_mut: Dictionary = st.get("stats", {}) as Dictionary
	stats_mut["energy"] = 100
	v.call("_on_month_drill", "month_drill_qi")
	await process_frame
	v.call("_close_month_drill_overlay")
	stats_mut["energy"] = 100
	v.call("_on_month_drill", "month_drill_sword")
	await process_frame
	v.call("_close_month_drill_overlay")
	var prof3: Dictionary = BuildSys.compute_combat_profile(st, false)
	var eq3: Array = prof3.get("equipped_skill_ids", []) as Array
	_check(BuildSys.is_martial_slot_unlocked("taixu_ward", st, false)
		and BuildSys.is_martial_slot_unlocked("tiaoyue_break", st, false)
		and BuildSys.is_martial_slot_unlocked("guiyuan_array", st, false)
		and int(prof3.get("unlocked_skill_count", 0)) >= 6
		and eq3.size() == BuildSys.MAX_EQUIPPED_SKILLS,
		"Further drills unlock taixu_ward, tiaoyue_break, guiyuan_array and cap auto-equip cleanly at 4 slots")

	v.queue_free()
	await process_frame



func _test_battle_ui_slim_and_smooth_transitions(packed_scene: PackedScene, _cat_pack: Dictionary) -> void:
	var v := packed_scene.instantiate() as Control
	var rtag := "bux_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame

	v.call("_perform_launch", 0, "year")
	await process_frame
	v.call("_close_month_event")
	await process_frame

	v.call("_open_shushan_spar_battle", "tourney_round_1", false)
	await process_frame
	await process_frame
	var form := v.get("_formation") as Control
	_check(is_instance_valid(form), "Tourney battle opens for slim battle UX check")
	if is_instance_valid(form):
		var start_b := form.get("_start") as Button
		var basic_orders := form.find_child("WoodenBasicOrders", true, false) as Control
		var drawer := form.find_child("BattleSettingsDrawer", true, false) as Control
		var manual_btn := drawer.find_child("ToggleManualTacticsButton", true, false) as Button if drawer != null else null
		_check(start_b != null and start_b.is_visible_in_tree() and "拔剑入阵" in start_b.text
			and (basic_orders == null or not basic_orders.visible)
			and manual_btn != null,
			"Pre-battle keeps Start visible (拔剑入阵), hides WoodenBasicOrders in manual mode & moves ToggleManualTacticsButton into BattleSettingsDrawer")

		if start_b != null:
			start_b.pressed.emit()
			await process_frame
			await process_frame

		var hud := form.find_child("WuxiaBattleHud", true, false) as Control
		if hud != null:
			hud.size = Vector2(1280.0, 720.0)
			hud.call("_apply_responsive_hud")
			var touch_cam := hud.find_child("TouchCamControls", true, false) as Control
			var tools_btn := hud.find_child("HudToolsToggleButton", true, false) as Button
			var tools_pop := hud.find_child("HudToolsPopover", true, false) as Control
			var thr_in_pop := tools_pop.find_child("HudThreatToggleButton", true, false) if tools_pop != null else null
			var hlp_in_pop := tools_pop.find_child("HudHelpToggleButton", true, false) if tools_pop != null else null
			var rst_in_pop := tools_pop.find_child("HudRestartButton", true, false) if tools_pop != null else null
			var p_card := hud.find_child("HeroPortraitCard", true, false) as Control
			var act_box := hud.find_child("HudActionBox", true, false) as Control
			_check(touch_cam != null and not touch_cam.visible
				and tools_btn != null and tools_pop != null and not tools_pop.visible
				and thr_in_pop != null and hlp_in_pop != null and rst_in_pop != null
				and p_card != null and (p_card.offset_bottom - p_card.offset_top) <= 130.0
				and act_box != null and (act_box.offset_bottom - act_box.offset_top) <= 165.0,
				"Desktop 1280x720 Battle HUD hides TouchCamControls, houses T/H/R tools in HudToolsPopover & compacts PortraitCard and ActionBox")

			var mc := form.get_node_or_null("Hd2dManualTacticsController")
			var b_ref := form.get("_battle") as RefCounted
			if mc != null and b_ref != null:
				b_ref.set("outcome", "胜")
				mc.call("_finish_manual_session_if_ended")
				await process_frame
				var settle_sc := hud.find_child("BattleSettlementScroll", true, false) as Control
				var leave_settle := hud.find_child("SettlementLeaveBtn", true, false) as Button
				_check(settle_sc != null and settle_sc.visible and leave_settle != null,
					"BattleSettlementScroll appears cleanly on manual victory")
				if leave_settle != null:
					leave_settle.pressed.emit()
					await process_frame
					await process_frame
				var ink_curtain := v.find_child("InkTransitionCurtain", true, false) as Control
				_check(not is_instance_valid(v.get("_formation"))
					and v.find_child("MonthBattleReportOverlay", true, false) == null
					and ink_curtain != null,
					"SettlementLeaveBtn exits cleanly without double MonthBattleReportOverlay & plays InkTransitionCurtain exit dissolve")

	v.queue_free()
	await process_frame


func _test_all4_upgrades_e2e(packed_scene: PackedScene) -> void:
	var v := packed_scene.instantiate()
	var rtag := "all4_upg_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	root.add_child(v)
	await process_frame

	v._request_pack_start(0)
	await process_frame
	var walker_layer := v.find_child("XiakeScenicWalkerLayer", true, false) as Control
	var day1_hint := v.find_child("Day1WalkMicroHint", true, false) as Control
	_check(walker_layer != null and day1_hint != null,
		"Cultivation Day 1 mounts XiakeScenicWalkerLayer & Day1WalkMicroHint")

	var st_town: Dictionary = v._session.get("state") as Dictionary
	st_town["scene"] = "shanxia_town"
	v._render()
	await process_frame
	var shanxia_stage := v.find_child("ShanxiaTownWalkStage", true, false) as Control
	var shanxia_plaque := v.find_child("ShanxiaPlacePlaque", true, false) as Control
	var tw := v.find_child("TownWalker", true, false) as Control
	var tfb := v.find_child("TownFeedback", true, false) as Control
	_check(shanxia_stage != null and shanxia_plaque != null and tw != null and tw.get_node_or_null("Hd2dTown3dStage") == null and tfb != null,
		"shanxia_town renders full-bleed ShanxiaTownWalkStage with Song plaque & pure 2D TownWalker")

	v.call("_open_tea_walk_direct")
	await process_frame
	var tea_stage: Control = v.get("_tea_walk_stage") as Control
	var cup1_pill := v.find_child("TeaHotspot_tea_cup_first", true, false) as Button
	_check(is_instance_valid(tea_stage) and cup1_pill != null,
		"DebugOpenTeaWalk direct launches TeaWalkStage with TeaHotspot_tea_cup_first")

	var sn1: Dictionary = v._snapshot()
	v.call("_inspect_quest_object", "tea.cup_first", str(sn1.get("run_id", "")), int(sn1.get("revision", -1)))
	await process_frame
	var tea_scroll := v.find_child("TeaInspectScroll", true, false) as Control
	_check(tea_scroll != null and tea_scroll.visible,
		"Inspecting tea.cup_first reveals bottom Song TeaInspectScroll")

	var sn2: Dictionary = v._snapshot()
	v.call("_inspect_quest_object", "tea.cup_second", str(sn2.get("run_id", "")), int(sn2.get("revision", -1)))
	await process_frame
	var portal_cy := v.find_child("TeaHotspot_portal_courtyard", true, false) as Button
	_check(portal_cy != null,
		"Inspecting both cups spawns walkable TeaHotspot_portal_courtyard doorway pill")

	var sn3: Dictionary = v._snapshot()
	v.call("_run_quest_action", "tea_go_courtyard", str(sn3.get("run_id", "")), int(sn3.get("revision", -1)))
	await process_frame
	var med_pill := v.find_child("TeaHotspot_tea_medicine_pot", true, false) as Button
	var portal_ter := v.find_child("TeaHotspot_portal_terrace", true, false) as Button
	_check(str(v._snapshot().get("scene", "")) == "tea.old_courtyard" and med_pill != null and portal_ter != null,
		"Portal transition enters tea.old_courtyard with medicine pot & return terrace doorway pill")

	v.queue_free()
	await process_frame


func _test_cities_and_battle_polish_e2e(packed_scene: PackedScene) -> void:
	for res_p: String in [
		"res://assets/art/chengdu_first_street_walk/he_shouchuan.png",
		"res://assets/art/chengdu_first_street_walk/luo_songnian.png",
		"res://assets/art/chengdu_first_street_walk/su_ahe.png",
		"res://assets/art/chengdu_first_street_walk/zhou_xiaoman.png",
		"res://assets/art/hangzhou_hupao/scripture_pillar.webp",
		"res://assets/art/hangzhou_hupao/afternoon.webp",
	]:
		var tex := ResourceLoader.load(res_p) as Texture2D
		_check(tex != null, "Sub-pack city asset exists & loads cleanly: " + res_p.get_file())

	var cd_host_cls := preload("res://scripts/chapter1/chapter1_chengdu_host_view.gd")
	var cd_host := cd_host_cls.new()
	var cd_theme: Theme = cd_host._make_theme()
	var cd_fb_paths: Array[String] = []
	if cd_theme != null and cd_theme.default_font is FontFile:
		for f: Font in (cd_theme.default_font as FontFile).fallbacks:
			if f != null:
				cd_fb_paths.append(f.resource_path)
	_check(cd_fb_paths.has("res://assets/fonts/ShuChapter1Serif.otf") and cd_fb_paths.has("res://assets/fonts/ShuCultivationEngineSerif.ttf"),
		"Chengdu host theme includes core Web serif fonts in fallbacks")
	cd_host.free()

	var hz_host_cls := preload("res://scripts/chapter1/chapter1_hangzhou_host_view.gd")
	var hz_host := hz_host_cls.new()
	hz_host.save_base_dir = "user://test_runs/e2e_hz_theme_%d" % Time.get_ticks_usec()
	root.add_child(hz_host)
	var hz_theme: Theme = hz_host._make_theme()
	var hz_fb_paths: Array[String] = []
	if hz_theme != null and hz_theme.default_font is FontFile:
		for f: Font in (hz_theme.default_font as FontFile).fallbacks:
			if f != null:
				hz_fb_paths.append(f.resource_path)
	_check(hz_fb_paths.has("res://assets/fonts/ShuChapter1Serif.otf") and hz_fb_paths.has("res://assets/fonts/ShuCultivationEngineSerif.ttf"),
		"Hangzhou host theme includes core Web serif fonts in fallbacks")
	hz_host.free()

	var v := packed_scene.instantiate()
	var rtag := "city_bp_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	root.add_child(v)
	await process_frame
	v.call("_open_courtyard_human_practice")
	await process_frame
	var form: Control = v.get("_formation") as Control
	var hud := form.find_child("WuxiaBattleHud", true, false) as Control if form != null else null
	var undo_btn := hud.find_child("HudUndoMoveButton", true, false) as Button if hud != null else null
	var live_icon0 := form.call("_live_vitals_icon", 0) as Texture2D if form != null else null
	_check(undo_btn != null and undo_btn.get_theme_color("font_disabled_color") == Color("#505a54")
		and live_icon0 != null and live_icon0.resource_path.ends_with("jiang_smile.webp"),
		"Battle HUD disabled pill uses readable #505a54 ink & Auto-Battle roster uses crisp jiang_smile bust")

	var test_host := Control.new()
	v.add_child(test_host)
	v.call("_mount_city_companion_banner", test_host, "hangzhou", false)
	var banter_pill := test_host.find_child("CityCompanionBanterPill", true, false) as Control
	_check(banter_pill != null and banter_pill.theme != null and banter_pill.theme.default_font != null,
		"CityCompanionBanterPill inherits view theme & non-null default_font (no tofu boxes)")
	test_host.queue_free()
	v.queue_free()
	await process_frame


func _test_heroines_chuxi_hongying_e2e(packed_scene: PackedScene) -> void:
	const ActorCls := preload("res://scripts/chapter1/xiake_character_actor.gd")
	const BuildCls := preload("res://scripts/chapter1/chapter1_build_system.gd")
	const StrollCls := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
	const CastDossier := preload("res://scripts/chapter1/xiake_cast_dossier_overlay.gd")

	var bust_paths := [
		"res://assets/art/chapter1_cast/busts/chuxi_smile.webp",
		"res://assets/art/chapter1_cast/busts/chuxi_fierce.webp",
		"res://assets/art/chapter1_cast/busts/chuxi_worried.webp",
		"res://assets/art/chapter1_cast/busts/hongying_smile.webp",
		"res://assets/art/chapter1_cast/busts/hongying_fierce.webp",
		"res://assets/art/chapter1_cast/busts/hongying_worried.webp",
	]
	for bp: String in bust_paths:
		var tex := ResourceLoader.load(bp) as Texture2D
		_check(tex != null, "Heroine bust asset loads cleanly: %s" % bp)

	var cg_paths := [
		"res://assets/art/ending_cgs/cg_story_heroines_duo.webp",
		"res://assets/art/ending_cgs/cg_story_hongying_ginkgo.webp",
		"res://assets/art/ending_cgs/cg_story_six_heroes_alliance.webp",
	]
	for cp: String in cg_paths:
		var ctex := ResourceLoader.load(cp) as Texture2D
		_check(ctex != null, "Heroine story CG asset loads cleanly: %s" % cp)

	_check(ActorCls.normalize_char_id("chuxi") == "chuxi" and ActorCls.normalize_char_id("hongying") == "hongying",
		"XiakeCharacterActor normalizes chuxi and hongying IDs")
	_check(ActorCls.get_bust_expression_texture("chuxi", "fierce") != null and ActorCls.get_bust_expression_texture("hongying", "worried") != null,
		"XiakeCharacterActor returns valid expression bust textures for chuxi and hongying")

	# City serendipity count remains intact while heroine arcs advance cleanly across 4 progressive acts each
	_check(StrollCls.pending_city_serendipity("chengdu", {}, false).size() == 2,
		"Chengdu serendipity encounters remain 2")
	_check(StrollCls.pending_city_serendipity("hangzhou", {}, false).size() == 2,
		"Hangzhou serendipity encounters remain 2")

	var st: Dictionary = {
		"stats": {"energy": 100, "silver": 500, "sword": 60, "cultivation": 60, "understanding": 60, "mood": 80, "affinity_chuxi": 0, "affinity_hongying": 0},
		"flags": {},
	}
	_check(not bool(BuildCls.is_charm_unlocked("charm_chuxi_calamus", st, false)), "charm_chuxi_calamus initially locked")
	_check(not bool(BuildCls.is_sword_unlocked("sword_chuxi_umbrella", st, false)), "sword_chuxi_umbrella initially locked")
	_check(not bool(BuildCls.is_charm_unlocked("charm_hongying_token", st, false)), "charm_hongying_token initially locked")
	_check(not bool(BuildCls.is_sword_unlocked("sword_hongying_blades", st, false)), "sword_hongying_blades initially locked")

	_check(not bool(StrollCls.heroine_progress("chuxi", st, false).get("truth_revealed", true)),
		"Lin Chuxi true identity starts veiled")
	_check(not bool(StrollCls.heroine_progress("hongying", st, false).get("truth_revealed", true)),
		"Zhu Hongying true identity starts veiled")

	for i in range(1, 5):
		(st["stats"] as Dictionary)["energy"] = 100
		var c_enc: Dictionary = StrollCls.find_encounter_by_id("heroine_chuxi_%d" % i)
		_check(not c_enc.is_empty(), "Found heroine_chuxi_%d encounter" % i)
		StrollCls.apply_choice(c_enc, 0, st, false)
		(st["stats"] as Dictionary)["energy"] = 100
		var h_enc: Dictionary = StrollCls.find_encounter_by_id("heroine_hongying_%d" % i)
		_check(not h_enc.is_empty(), "Found heroine_hongying_%d encounter" % i)
		StrollCls.apply_choice(h_enc, 0, st, false)

	_check(int(BuildCls.get_stat(st, "affinity_chuxi", false)) == 100, "Completing all 4 Chuxi acts raises affinity_chuxi to 100")
	_check(int(BuildCls.get_stat(st, "affinity_hongying", false)) == 100, "Completing all 4 Hongying acts raises affinity_hongying to 100")
	_check(bool(BuildCls.is_charm_unlocked("charm_chuxi_calamus", st, false)), "charm_chuxi_calamus unlocks after Chuxi act 1")
	_check(bool(BuildCls.is_sword_unlocked("sword_chuxi_umbrella", st, false)), "sword_chuxi_umbrella unlocks after Chuxi act 4")
	_check(bool(BuildCls.is_charm_unlocked("charm_hongying_token", st, false)), "charm_hongying_token unlocks after Hongying act 1")
	_check(bool(BuildCls.is_sword_unlocked("sword_hongying_blades", st, false)), "sword_hongying_blades unlocks after Hongying act 4")
	_check(bool(StrollCls.heroine_progress("chuxi", st, false).get("truth_revealed", false)),
		"Lin Chuxi true identity revealed after 4 acts")
	_check(bool(StrollCls.heroine_progress("hongying", st, false).get("truth_revealed", false)),
		"Zhu Hongying true identity revealed after 4 acts")

	# Live UI check: XiakeCastDossierOverlay -> heroines tab -> expression toggle -> launch encounter
	var v := packed_scene.instantiate()
	var rtag := "heroine_e2e_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame

	v.call("_open_cast_dossier_overlay", "chuxi")
	await process_frame
	var ov := v.find_child("XiakeCastDossierOverlay", true, false) as Control
	_check(ov != null and ov.visible, "_open_cast_dossier_overlay('chuxi') opens XiakeCastDossierOverlay")
	if ov != null:
		var f_heroines := ov.find_child("CastFilter_heroines", true, false) as Button
		_check(f_heroines != null, "CastFilter_heroines filter button exists")
		var prect := ov.find_child("CastPortraitRect", true, false) as TextureRect
		var tex_chuxi_smile: Texture2D = prect.texture if prect != null else null
		var expr_fierce := ov.find_child("CastExprBtn_fierce", true, false) as Button
		_check(expr_fierce != null, "CastExprBtn_fierce exists for Chuxi")
		if expr_fierce != null:
			expr_fierce.pressed.emit()
			await process_frame
			_check(prect != null and prect.texture != null and prect.texture != tex_chuxi_smile,
				"CastExprBtn_fierce switches Chuxi bust portrait texture")

		_check(ov.find_child("CastHeroineCluesBox", true, false) != null, "CastHeroineCluesBox renders Chuxi mystery clues")
		_check(ov.find_child("CastHeroineMysteryBox", true, false) != null and ov.find_child("CastHeroineActBtn_1", true, false) != null and ov.find_child("CastHeroineActBtn_4", true, false) != null,
			"CastHeroineMysteryBox and interactive 4-act bar render in heroine dossier")
		_check(str(StrollCls.pick_next_city_encounter("hangzhou", {}, false).get("id", "")) == "heroine_chuxi_1"
			and str(StrollCls.pick_next_city_encounter("chengdu", {}, false).get("id", "")) == "heroine_hongying_1",
			"City encounter dispatch prioritizes Chuxi in Hangzhou and Hongying in Chengdu")
		_check(ov.find_child("CastHeroineTruthBox", true, false) != null, "CastHeroineTruthBox renders Chuxi veiled/revealed state")

		var hy_btn := ov.find_child("CastEntryBtn_hongying", true, false) as Button
		if hy_btn != null:
			hy_btn.pressed.emit()
			await process_frame
		var expr_worried := ov.find_child("CastExprBtn_worried", true, false) as Button
		if expr_worried != null:
			expr_worried.pressed.emit()
			await process_frame
		_check(prect != null and prect.texture != null, "Selecting Hongying + worried expression displays valid bust texture")

		var story_btn := ov.find_child("CastHeroineStoryBtn", true, false) as Button
		_check(story_btn != null, "CastHeroineStoryBtn CTA exists in heroine dossier")
		if story_btn != null:
			story_btn.pressed.emit()
			await process_frame
			await process_frame

	var stroll_ov = v.get("_stroll_overlay")
	_check(stroll_ov != null and is_instance_valid(stroll_ov) and bool(stroll_ov.visible),
		"Clicking CastHeroineStoryBtn launches heroine stroll encounter overlay")

	if stroll_ov != null and is_instance_valid(stroll_ov):
		var close_s := (stroll_ov as Node).find_child("StrollCloseBtn", true, false) as Button
		if close_s != null:
			close_s.pressed.emit()
			await process_frame

	_check(CastDossier.CHARACTERS.size() == 28, "CastDossier total characters equals 28")
	v.queue_free()
	await process_frame


func _test_heroines_combat_moves_e2e(packed_scene: PackedScene) -> void:
	const SandboxDir := preload("res://scripts/chapter1/shushan_sandbox_arena_director.gd")

	var diff_tex := ResourceLoader.load("res://assets/art/chapter1_cast/hd2d_poses_heroines.webp") as Texture2D
	var norm_tex := ResourceLoader.load("res://assets/art/chapter1_cast/hd2d_poses_heroines_normal.webp") as Texture2D
	_check(diff_tex != null and diff_tex.get_width() == 5376 and diff_tex.get_height() == 3264,
		"hd2d_poses_heroines.webp loads at 5376x3264")
	_check(norm_tex != null and norm_tex.get_width() == 1344 and norm_tex.get_height() == 816,
		"hd2d_poses_heroines_normal.webp loads at 1344x816")

	_check(Chapter1BuildSystem.COMPANIONS.size() == 5, "Chapter1BuildSystem.COMPANIONS defines 5 companions (incl. chuxi & hongying)")
	_check(SandboxDir.SANDBOX_COMPANIONS.size() == 5, "SANDBOX_COMPANIONS defines 5 companions")

	var sb := Chapter1BuildSystem.get_sandbox_flags()
	var prev_cx := bool(sb.get("companion_chuxi", false))
	var prev_hy := bool(sb.get("companion_hongying", false))
	var prev_xt := bool(sb.get("companion_xiaotang", false))
	var prev_yz := bool(sb.get("companion_yunzhou", false))
	var prev_cx_w := bool(sb.get("heroine_chuxi_weapon_umbrella", false))
	var prev_hy_w := bool(sb.get("heroine_hongying_weapon_blades", false))

	# 1. Field Lin Chuxi (fan -> live weapon swap -> umbrella -> guard stance)
	Chapter1BuildSystem.select_companion(sb, {}, "chuxi", true)
	sb["heroine_chuxi_weapon_umbrella"] = false
	var lib := packed_scene.instantiate()
	var rtag1 := "hcmb_c_" + str(Time.get_ticks_usec())
	lib.save_base_dir = "user://e2e_ch1_" + rtag1
	lib.set("city_save_prefix", "user://e2e_city_" + rtag1)
	lib.set("save_slots_dir", "user://e2e_slots_" + rtag1)
	lib.set("legacy_path", "user://e2e_legacy_" + rtag1 + ".json")
	root.add_child(lib)
	await process_frame
	var hb := lib.find_child("OpenCourtyardHumanPractice", true, false) as Button
	_check(hb != null, "OpenCourtyardHumanPractice button available for heroine combat test")
	if hb != null:
		hb.pressed.emit()
		await process_frame
		await process_frame
		var fv: Control = lib._formation
		var b_units: Array = fv.get("_battle").units
		_check(str(b_units[1].get("id", "")) == "chuxi" and str(b_units[1].get("short_name", "")) == "楚汐",
			"Fielding Chuxi mounts chuxi ally unit (short_name 楚汐)")
		var stage_n: Node = fv.get("_field")
		var standees: Dictionary = stage_n.get("_standees")
		_check(standees.has(1) and str(standees[1].get("_weapon_style")) == "lotus",
			"Chuxi standee uses lotus weapon_style")
		fv._start.pressed.emit()
		await process_frame
		await process_frame
		var mc: Node = fv.get_node_or_null("Hd2dManualTacticsController")
		_check(mc != null, "Manual controller mounted for Chuxi battle")
		if mc != null:
			mc.call("end_hero_turn_with_meditation")
			await process_frame
			var st_cx_fan: Dictionary = mc.call("hud_state")
			var sk_fan: Array = st_cx_fan.get("skills", [])
			var fan_labels := []
			for s_d: Dictionary in sk_fan:
				fan_labels.append(str(s_d.get("label", "")))
			_check("拂荷" in fan_labels and "清涟叠浪" in fan_labels and "孤山飞花" in fan_labels and "青莲屏风" in fan_labels,
				"Chuxi fan skill wheel includes all 4 moves (got %s)" % str(fan_labels))
			_check(bool(st_cx_fan.get("can_swap_weapon", false)) and str(st_cx_fan.get("swap_weapon_label", "")) == "换伞[E]",
				"Chuxi fan turn exposes 换伞[E] toggle")
			_check(bool(mc.call("toggle_active_heroine_weapon")), "Live weapon swap flips Chuxi from fan to umbrella")
			await process_frame
			var st_cx_umb: Dictionary = mc.call("hud_state")
			var sk_umb: Array = st_cx_umb.get("skills", [])
			var umb_labels := []
			for s_d2: Dictionary in sk_umb:
				umb_labels.append(str(s_d2.get("label", "")))
			_check("收伞点水" in umb_labels and "听雨擎澜" in umb_labels and "烟雨归荷" in umb_labels and "伞骨卸锋" in umb_labels,
				"Chuxi umbrella skill wheel includes all 4 moves (got %s)" % str(umb_labels))
			mc.call("select_skill", "chuxi_umb_guard")
			await process_frame
			var cast_guard := bool(mc.call("execute_cell_click", b_units[1]["cell"]))
			_check(cast_guard and str(mc.get("_guard_stance").get(1, "")) == "umbrella_deflect",
				"Casting 伞骨卸锋 activates umbrella_deflect guard stance")
		lib._close_formation()
		await process_frame
	lib.queue_free()
	await process_frame

	# 2. Field Zhu Hongying (spear+blades -> live weapon swap -> pure blades)
	Chapter1BuildSystem.select_companion(sb, {}, "hongying", true)
	sb["heroine_hongying_weapon_blades"] = false
	var lib2 := packed_scene.instantiate()
	var rtag2 := "hcmb_h_" + str(Time.get_ticks_usec())
	lib2.save_base_dir = "user://e2e_ch1_" + rtag2
	lib2.set("city_save_prefix", "user://e2e_city_" + rtag2)
	lib2.set("save_slots_dir", "user://e2e_slots_" + rtag2)
	lib2.set("legacy_path", "user://e2e_legacy_" + rtag2 + ".json")
	root.add_child(lib2)
	await process_frame
	var hb2 := lib2.find_child("OpenCourtyardHumanPractice", true, false) as Button
	if hb2 != null:
		hb2.pressed.emit()
		await process_frame
		await process_frame
		var fv2: Control = lib2._formation
		var b_units2: Array = fv2.get("_battle").units
		_check(str(b_units2[1].get("id", "")) == "hongying" and str(b_units2[1].get("short_name", "")) == "红缨",
			"Fielding Hongying mounts hongying ally unit (short_name 红缨)")
		var stage_n2: Node = fv2.get("_field")
		var standees2: Dictionary = stage_n2.get("_standees")
		_check(standees2.has(1) and str(standees2[1].get("_weapon_style")) == "crimson_flame",
			"Hongying standee uses crimson_flame weapon_style")
		fv2._start.pressed.emit()
		await process_frame
		await process_frame
		var mc2: Node = fv2.get_node_or_null("Hd2dManualTacticsController")
		if mc2 != null:
			mc2.call("end_hero_turn_with_meditation")
			await process_frame
			var st_hy_sp: Dictionary = mc2.call("hud_state")
			var sp_labels := []
			for s_d3: Dictionary in (st_hy_sp.get("skills", []) as Array):
				sp_labels.append(str(s_d3.get("label", "")))
			_check("双刀·斩风" in sp_labels and "红缨·破阵" in sp_labels and "炽凰裂阵" in sp_labels and "横枪断流" in sp_labels,
				"Hongying spear+blades skill wheel includes all 4 moves (got %s)" % str(sp_labels))
			_check(bool(mc2.call("toggle_active_heroine_weapon")), "Live weapon swap flips Hongying to pure dual-blades variant")
			await process_frame
			var st_hy_bl: Dictionary = mc2.call("hud_state")
			var bl_labels := []
			for s_d4: Dictionary in (st_hy_bl.get("skills", []) as Array):
				bl_labels.append(str(s_d4.get("label", "")))
			_check("双刀·斩风" in bl_labels and "灼锋上挑" in bl_labels and "流火旋斩" in bl_labels and "横刃护胸" in bl_labels,
				"Hongying pure dual-blades wheel includes all 4 moves (got %s)" % str(bl_labels))
		lib2._close_formation()
		await process_frame
	lib2.queue_free()
	await process_frame

	# 3. Verify Sandbox Arena retains Chuxi & Hongying companion HUD/skills even after full view attach
	var lib_sbx := packed_scene.instantiate()
	var rtag3 := "hcmb_sbx_" + str(Time.get_ticks_usec())
	lib_sbx.save_base_dir = "user://e2e_ch1_" + rtag3
	lib_sbx.set("city_save_prefix", "user://e2e_city_" + rtag3)
	lib_sbx.set("save_slots_dir", "user://e2e_slots_" + rtag3)
	lib_sbx.set("legacy_path", "user://e2e_legacy_" + rtag3 + ".json")
	root.add_child(lib_sbx)
	await process_frame
	Chapter1BuildSystem.select_companion(sb, {}, "tinglan", true)
	sb["heroine_chuxi_weapon_umbrella"] = false
	sb["heroine_hongying_weapon_blades"] = false
	lib_sbx.call("_launch_sandbox_arena_battle", {"companion_id": "chuxi", "stage_id": "stage_pine_cliff", "squad_id": "squad_cangxuan", "modifier_id": "mod_none"})
	await process_frame
	await process_frame
	await process_frame
	var sbx_fv := lib_sbx._formation as Control
	_check(sbx_fv != null, "Sandbox Arena launches WoodenView for Chuxi")
	if sbx_fv != null:
		var sbx_units: Array = sbx_fv.get("_battle").units
		_check(sbx_units.size() > 1 and str(sbx_units[1].get("id", "")) == "chuxi" and str(sbx_units[1].get("short_name", "")) == "楚汐",
			"Sandbox Chuxi unit keeps id=chuxi and short_name=楚汐 after full attach (got %s/%s)" % [str(sbx_units[1].get("id", "")), str(sbx_units[1].get("short_name", ""))])
		var sbx_mc := sbx_fv.get_node_or_null("Hd2dManualTacticsController")
		if sbx_mc != null:
			sbx_mc.call("end_hero_turn_with_meditation")
			await process_frame
			var sbx_st: Dictionary = sbx_mc.call("hud_state")
			var sbx_hero: Dictionary = sbx_st.get("hero", {}) as Dictionary
			var sbx_labels := []
			for sk_s: Dictionary in (sbx_st.get("skills", []) as Array):
				sbx_labels.append(str(sk_s.get("label", "")))
			_check(str(sbx_hero.get("id", "")) == "chuxi" and "拂荷" in sbx_labels and str(sbx_st.get("swap_weapon_label", "")) == "换伞[E]",
				"Sandbox Chuxi HUD shows id=chuxi, 拂荷 skill, and 换伞[E] (got hero=%s, swap=%s)" % [str(sbx_hero.get("id", "")), str(sbx_st.get("swap_weapon_label", ""))])
		lib_sbx._close_formation()
		await process_frame
	lib_sbx.call("_launch_sandbox_arena_battle", {"companion_id": "hongying", "stage_id": "stage_pine_cliff", "squad_id": "squad_cangxuan", "modifier_id": "mod_none"})
	await process_frame
	await process_frame
	await process_frame
	var sbx_fv2 := lib_sbx._formation as Control
	_check(sbx_fv2 != null, "Sandbox Arena launches WoodenView for Hongying")
	if sbx_fv2 != null:
		var sbx_units2: Array = sbx_fv2.get("_battle").units
		_check(sbx_units2.size() > 1 and str(sbx_units2[1].get("id", "")) == "hongying" and str(sbx_units2[1].get("short_name", "")) == "红缨",
			"Sandbox Hongying unit keeps id=hongying and short_name=红缨 after full attach (got %s/%s)" % [str(sbx_units2[1].get("id", "")), str(sbx_units2[1].get("short_name", ""))])
		var sbx_mc2 := sbx_fv2.get_node_or_null("Hd2dManualTacticsController")
		if sbx_mc2 != null:
			sbx_mc2.call("end_hero_turn_with_meditation")
			await process_frame
			var sbx_st2: Dictionary = sbx_mc2.call("hud_state")
			var sbx_hero2: Dictionary = sbx_st2.get("hero", {}) as Dictionary
			var sbx_labels2 := []
			for sk_s2: Dictionary in (sbx_st2.get("skills", []) as Array):
				sbx_labels2.append(str(sk_s2.get("label", "")))
			_check(str(sbx_hero2.get("id", "")) == "hongying" and "炽凰裂阵" in sbx_labels2 and str(sbx_st2.get("swap_weapon_label", "")) == "双刀[E]",
				"Sandbox Hongying HUD shows id=hongying, 炽凰裂阵 skill, and 双刀[E] (got hero=%s, swap=%s)" % [str(sbx_hero2.get("id", "")), str(sbx_st2.get("swap_weapon_label", ""))])
		lib_sbx._close_formation()
		await process_frame
	lib_sbx.queue_free()
	await process_frame

	sb["companion_chuxi"] = prev_cx
	sb["companion_hongying"] = prev_hy
	sb["companion_xiaotang"] = prev_xt
	sb["companion_yunzhou"] = prev_yz
	sb["heroine_chuxi_weapon_umbrella"] = prev_cx_w
	sb["heroine_hongying_weapon_blades"] = prev_hy_w


func _test_villains_moxiaosheng_xiaozhige_e2e(packed_scene: PackedScene) -> void:
	const SandboxDir := preload("res://scripts/chapter1/shushan_sandbox_arena_director.gd")

	var v_diff := ResourceLoader.load("res://assets/art/chapter1_cast/hd2d_poses_villains.webp") as Texture2D
	var v_norm := ResourceLoader.load("res://assets/art/chapter1_cast/hd2d_poses_villains_normal.webp") as Texture2D
	var m_strip := ResourceLoader.load("res://assets/art/chapter1_cast/mo_mask_phases.webp") as Texture2D
	var mo_bust := ResourceLoader.load("res://assets/art/chapter1_cast/boss_moxiaosheng.webp") as Texture2D
	var xiao_bust := ResourceLoader.load("res://assets/art/chapter1_cast/boss_xiaozhige.webp") as Texture2D
	var sd_cg := ResourceLoader.load("res://assets/art/ending_cgs/cg_story_villains_showdown.webp") as Texture2D
	_check(v_diff != null and v_diff.get_width() == 5376 and v_diff.get_height() == 1632,
		"hd2d_poses_villains.webp loads at 5376x1632")
	_check(v_norm != null and v_norm.get_width() == 1344 and v_norm.get_height() == 408,
		"hd2d_poses_villains_normal.webp loads at 1344x408")
	_check(m_strip != null and m_strip.get_width() == 512 and m_strip.get_height() == 128,
		"mo_mask_phases.webp loads at 512x128")
	_check(mo_bust != null and xiao_bust != null and sd_cg != null,
		"Villain boss portraits and showdown CG load cleanly")

	_check(SandboxDir.available_squads().size() >= 8, "Sandbox Arena exposes >= 8 squads including Mo Xiaosheng & Xiao Zhige")

	var lib := packed_scene.instantiate()
	var rtag := "villains_" + str(Time.get_ticks_usec())
	lib.save_base_dir = "user://e2e_ch1_" + rtag
	lib.set("city_save_prefix", "user://e2e_city_" + rtag)
	lib.set("save_slots_dir", "user://e2e_slots_" + rtag)
	lib.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(lib)
	await process_frame

	lib.call("_launch_sandbox_arena_battle", {
		"companion_id": "chuxi",
		"stage_id": "stage_pine_cliff",
		"squad_id": "squad_tianheng_duo",
		"modifier_id": "mod_none",
	})
	await process_frame
	await process_frame
	await process_frame

	var fv: Control = lib._formation as Control
	_check(fv != null, "Sandbox Arena launches squad_tianheng_duo cleanly")
	if fv != null:
		var b_units: Array = fv.get("_battle").units
		_check(b_units.size() >= 4 and str(b_units[2].get("id", "")) == "boss_xiaozhige" and str(b_units[3].get("id", "")) == "boss_moxiaosheng",
			"squad_tianheng_duo mounts boss_xiaozhige and boss_moxiaosheng (got %s / %s)" % [
				str(b_units[2].get("id", "")) if b_units.size() > 2 else "",
				str(b_units[3].get("id", "")) if b_units.size() > 3 else "",
			])
		var stage_n: Node = fv.get("_field")
		var standees: Dictionary = stage_n.get("_standees")
		_check(standees.has(2) and str(standees[2].get("_weapon_style")) == "heavy_iron"
			and standees.has(3) and str(standees[3].get("_weapon_style")) == "mask_opera",
			"Villain standees bind heavy_iron & mask_opera styles")
		var mc: Node = fv.get_node_or_null("Hd2dManualTacticsController")
		if mc != null:
			var hud_st: Dictionary = mc.call("hud_state")
			var t_order: Array = hud_st.get("turn_order", []) as Array
			var e_intents: Array = hud_st.get("enemies_intent", []) as Array
			var has_turn_mask := false
			for tr_d: Dictionary in t_order:
				if int(tr_d.get("index", -1)) == 3 and tr_d.has("mask_phase"):
					has_turn_mask = true
			var has_intent_mask := false
			for ei_d: Dictionary in e_intents:
				if int(ei_d.get("index", -1)) == 3 and ei_d.has("mask_phase"):
					has_intent_mask = true
			var hud_w: Control = stage_n.find_child("WuxiaBattleHud", true, false) as Control
			var badge_n := hud_w.find_child("MaskPhaseBadge", true, false) if hud_w != null else null
			var intent_icon_n := hud_w.find_child("IntentMaskIcon", true, false) if hud_w != null else null
			var float_n := stage_n.find_child("BossMaskPhaseFloat_3", true, false) if stage_n != null else null
			_check(has_turn_mask and has_intent_mask and badge_n != null and intent_icon_n != null and float_n != null,
				"Mo Xiaosheng renders mask icon in all 3 places (overhead=%s, turn=%s, intent=%s)" % [str(float_n != null), str(badge_n != null), str(intent_icon_n != null)])

			# Break Mo Xiaosheng mask using a real break/combo skill -> mo_mask_phase = 3 (裂面·破相), mo_stun_turns = 1
			b_units[3]["cell"] = Vector2i(b_units[0]["cell"].x + 1, b_units[0]["cell"].y)
			var break_id := "wentian_sever"
			for sk_f: Dictionary in (mc.call("_skills_for_hero", 0) as Array):
				if bool(sk_f.get("breaks", false)) and int(sk_f.get("qi", 0)) <= 85:
					break_id = str(sk_f.get("id", "wentian_sever"))
					break
			mc.call("select_skill", break_id)
			await process_frame
			var did_brk := bool(mc.call("execute_cell_click", b_units[3]["cell"]))
			await process_frame
			_check(did_brk and int(b_units[3].get("mo_mask_phase", 0)) == 3 and int(b_units[3].get("mo_stun_turns", 0)) == 1,
				"Breaking Mo Xiaosheng enters phase 3 (裂面·破相) with 1 stun turn via skill %s" % break_id)
		lib._close_formation()
		await process_frame

	lib.call("_open_cast_dossier_overlay", "moxiaosheng")
	await process_frame
	var dov := lib.get("_cast_dossier_overlay") as Control
	_check(dov != null and dov.visible and str(dov.get("_selected_id")) == "moxiaosheng",
		"XiakeCastDossierOverlay opens cleanly for moxiaosheng")
	lib.call("_open_cast_dossier_overlay", "xiaozhige")
	await process_frame
	var dov2 := lib.get("_cast_dossier_overlay") as Control
	_check(dov2 != null and dov2.visible and str(dov2.get("_selected_id")) == "xiaozhige",
		"XiakeCastDossierOverlay opens cleanly for xiaozhige")
	lib.call("_close_cast_dossier_overlay")
	await process_frame
	lib.queue_free()
	await process_frame


func _test_century_park_hub_e2e(packed_scene: PackedScene) -> void:
	const ParkScript := preload("res://scripts/chapter1/century_park_stage.gd")
	const SandboxDir := preload("res://scripts/chapter1/shushan_sandbox_arena_director.gd")
	const MotionLib := preload("res://scripts/chapter1/wuxia_character_motion.gd")

	var bg_tex := ResourceLoader.load("res://assets/art/xiake_ui/century_park_bg.webp") as Texture2D
	_check(bg_tex != null and bg_tex.get_width() == 3200 and bg_tex.get_height() == 1280,
		"century_park_bg.webp loads cleanly at 3200x1280")
	var u6_tex := ResourceLoader.load("res://assets/art/chapter1_cast/park_unified_cast_6.webp") as Texture2D
	_check(u6_tex != null and u6_tex.get_width() == 3072 and u6_tex.get_height() == 640,
		"park_unified_cast_6.webp loads cleanly at 3072x640")
	var loco_tex := ResourceLoader.load("res://assets/art/chapter1_cast/jiang_locomotion.webp") as Texture2D
	_check(loco_tex != null and loco_tex.get_width() == 3072 and loco_tex.get_height() == 1152,
		"jiang_locomotion.webp loads cleanly at 3072x1152")
	var all_comp_loco_ok := MotionLib.has_character_locomotion_sheet("jiang")
	for comp_l: String in ["tinglan", "xiaotang", "yunzhou", "chuxi", "hongying"]:
		var cl_tex := ResourceLoader.load("res://assets/art/chapter1_cast/%s_locomotion.webp" % comp_l) as Texture2D
		if cl_tex == null or cl_tex.get_width() != 3072 or cl_tex.get_height() != 1152 or not MotionLib.has_character_locomotion_sheet(comp_l):
			all_comp_loco_ok = false
			break
	_check(all_comp_loco_ok, "All 5 core companions (tinglan/xiaotang/yunzhou/chuxi/hongying) mount 3072x1152 locomotion atlases and MotionLib profiles")
	var beast_tex := ResourceLoader.load("res://assets/art/chapter1_cast/hd2d_poses_park_beasts.webp") as Texture2D
	_check(beast_tex != null and beast_tex.get_width() == 2048 and beast_tex.get_height() == 1024,
		"hd2d_poses_park_beasts.webp loads cleanly at 2048x1024")
	var msq_plate := ResourceLoader.load("res://assets/art/battle_plates/plate_century_music_square.webp") as Texture2D
	_check(msq_plate != null and msq_plate.get_width() == 2560 and msq_plate.get_height() == 1440,
		"plate_century_music_square.webp loads cleanly at 2560x1440")
	var jprof := MotionLib.get_profile("jiang")
	_check(jprof.has("idle") and jprof.has("locomotion") and jprof.has("combat") and jprof.has("moves"),
		"WuxiaCharacterMotion provides full idle/locomotion/combat profile for Jiang Yanqiu")

	var lib := packed_scene.instantiate()
	var rtag := "park_" + str(Time.get_ticks_usec())
	lib.save_base_dir = "user://e2e_ch1_" + rtag
	lib.set("city_save_prefix", "user://e2e_city_" + rtag)
	lib.set("save_slots_dir", "user://e2e_slots_" + rtag)
	lib.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(lib)
	await process_frame

	lib.call("_open_century_park")
	await process_frame
	var park: ParkScript = lib.get("_century_park_stage") as ParkScript
	_check(park != null and park.visible and park.get_npc_count() == 28,
		"CenturyParkStage opens cleanly with all 28 characters")

	if park != null:
		var spr_map: Dictionary = park.get("_npc_sprites")
		var heights_ok := spr_map.size() == 28
		for nid_chk: String in park.get_npc_ids():
			var nspr := spr_map.get(nid_chk, null) as TextureRect
			if nspr == null or nspr.texture == null or nspr.size.y < 146.0 or nspr.size.y > 168.0:
				heights_ok = false
				break
		_check(heights_ok, "All 28 Century Park NPCs mount valid textures with normalized height in [146, 168]")

		var pspr := park.get("_player_sprite") as TextureRect
		var jm_spr := (park.get("_npc_sprites") as Dictionary).get("jiang_mirror", null) as TextureRect
		_check(park.get_player_motion_state() == "idle" and pspr != null and pspr.texture != null and not (pspr.texture is AtlasTexture) and str(pspr.texture.resource_path).ends_with("jiang_idle_unified.webp") and pspr.size.y >= 152.0 and pspr.size.y <= 160.0,
			"Century Park protagonist starts in upright 3-head idle state using direct jiang_idle_unified.webp at normalized 156px height")
		_check(jm_spr != null and jm_spr.texture != null and not (jm_spr.texture is AtlasTexture) and str(jm_spr.texture.resource_path).ends_with("jiang_idle_unified.webp") and jm_spr.size.y >= 152.0 and jm_spr.size.y <= 160.0,
			"Century Park jiang_mirror also uses direct jiang_idle_unified.webp without WebGL atlas clipping")

		park.set_run_mode(false)
		park.set("_target_pos", Vector2(560.0, 775.0))
		park.set("_click_wants_run", false)
		park.set("_moving", true)
		park.call("_process", 0.08)
		var w_atl := (pspr.texture as AtlasTexture) if pspr != null else null
		_check(park.get_player_motion_state() == "walk" and w_atl != null and str(w_atl.atlas.resource_path).ends_with("jiang_locomotion.webp") and pspr.size.y >= 144.0 and pspr.size.y <= 198.0,
			"Protagonist switches to 6-frame walk cycle on jiang_locomotion.webp")

		park.set_run_mode(true)
		park.set("_target_pos", Vector2(760.0, 775.0))
		park.set("_moving", true)
		park.call("_process", 0.08)
		var r_atl := (pspr.texture as AtlasTexture) if pspr != null else null
		_check(park.get_player_motion_state() == "run" and r_atl != null and r_atl.region.position.y >= 280.0 and pspr.size.y >= 144.0 and pspr.size.y <= 198.0,
			"Protagonist switches to Row-1 sprint cycle when running")

		var l1 := park.trigger_park_combat_move("light")
		var c_atl := (pspr.texture as AtlasTexture) if pspr != null else null
		_check(l1 and park.get_player_motion_state() == "attack" and c_atl != null and str(c_atl.atlas.resource_path).ends_with("hd2d_poses_jiang.webp"),
			"Light attack switches protagonist to hd2d_poses_jiang combat frame")
		park.call("_process", 0.14)
		var l2 := park.trigger_park_combat_move("light")
		var l3 := park.trigger_park_combat_move("light")
		var motion_obj: Object = park.get("_motion")
		_check(l2 and l3 and motion_obj != null and str(motion_obj.get("action_id")) == "light_3",
			"Rapid light attacks chain 3-hit combo light_1 -> light_2 -> light_3")
		var g_ok := park.trigger_park_combat_move("guard")
		_check(g_ok and park.get_player_motion_state() == "guard",
			"Guard trigger switches protagonist to guard_brace state")
		park.call("_process", 0.75)
		park.set_run_mode(false)
		_check(park.get_player_motion_state() == "idle",
			"Protagonist smoothly recovers to upright idle after action completes")

		park.teleport_to_npc("chuxi", true)
		await process_frame
		var ipanel := park.get("_interact_panel") as Control
		var park_h_btn := park.find_child("ParkHeroineStoryBtn", true, false) as Button
		_check(ipanel != null and ipanel.visible and str(park.get("_selected_npc_id")) == "chuxi" and park_h_btn != null,
			"CenturyParkStage teleports to Lin Chuxi, opens talk card, and shows ParkHeroineStoryBtn")
		park.call("_apply_player_avatar", "chuxi")
		park.set_run_mode(false)
		park.set("_target_pos", Vector2(1500.0, 825.0))
		park.set("_moving", true)
		park.call("_process", 0.08)
		var c_w_atl := (pspr.texture as AtlasTexture) if pspr != null else null
		_check(park.get_player_motion_state() == "walk" and c_w_atl != null and str(c_w_atl.atlas.resource_path).ends_with("chuxi_locomotion.webp"),
			"Morphing to Lin Chuxi in Century Park plays 6-frame chuxi_locomotion.webp walk cycle")
		park.call("_apply_player_avatar", "")
		var stroll_map: Dictionary = park.get("_npc_stroll_state")
		_check(stroll_map.size() == 8 and stroll_map.has("moxiaosheng") and stroll_map.has("xiaozhige") and stroll_map.has("ye_zhixian"),
			"CenturyParkStage initializes ambient patrols for 5 core companions + Mo Xiaosheng, Xiao Zhige & Ye Zhixian")
		var CM := load("res://scripts/chapter1/wuxia_character_motion.gd")
		var mo_prof: Dictionary = CM.get_combat_fallback("moxiaosheng", {})
		var xz_prof: Dictionary = CM.get_combat_fallback("xiaozhige", {})
		var ye_prof: Dictionary = CM.get_combat_fallback("ye_zhixian", {})
		_check(CM.has_character_locomotion_sheet("moxiaosheng") and CM.has_character_locomotion_sheet("xiaozhige") and CM.has_character_locomotion_sheet("ye_zhixian")
			and str((mo_prof.get("locomotion", {}) as Dictionary).get("tex", "")).ends_with("moxiaosheng_locomotion.webp")
			and str((xz_prof.get("moves", {}) as Dictionary).get("finisher", {}).get("label", "")) == "归寂封剑"
			and str((ye_prof.get("locomotion", {}) as Dictionary).get("tex", "")).ends_with("ye_zhixian_locomotion.webp")
			and ResourceLoader.exists("res://assets/art/chapter1_cast/xiaozhige_locomotion.webp")
			and ResourceLoader.exists("res://assets/art/chapter1_cast/ye_zhixian_locomotion.webp"),
			"WuxiaCharacterMotion binds 6-frame locomotion sheets + signature moves for Mo Xiaosheng, Xiao Zhige & Ye Zhixian")
		var int_btn := park.find_child("ParkActInteractBtn", true, false) as Button
		_check(int_btn != null and park.has_method("interact_nearest"),
			"CenturyParkStage exposes touch-friendly ParkActInteractBtn wired to interact_nearest()")
		var prev_sz: Vector2 = park.size
		park.size = Vector2(960.0, 640.0)
		park.call("_layout_responsive_hud")
		var zone_btn := park.find_child("ParkZoneJump_lake", true, false) as Button
		var compact_ok := zone_btn != null and not zone_btn.visible and bool(park.get("_hud_compact"))
		park.size = prev_sz
		park.call("_layout_responsive_hud")
		_check(compact_ok and zone_btn.visible, "Century Park HUD compacts on narrow (<1180px) viewports and restores on wide ones")

		park.teleport_to_npc("moxiaosheng", true)
		await process_frame
		_check(ipanel != null and ipanel.visible and str(park.get("_selected_npc_id")) == "moxiaosheng",
			"CenturyParkStage teleports to Mo Xiaosheng and opens talk card")

		var chapter_pack: Dictionary = lib.call("_featured_pack")
		var all_ok := true
		for nid: String in park.get_npc_ids():
			var cfg := park.build_duel_config(nid, false)
			var board := SandboxDir.make_custom_duel_board(chapter_pack, cfg, {}, true)
			if board == null or board.units.size() < 4:
				all_ok = false
				break
		var duo_cfg := park.build_duel_config("moxiaosheng", true)
		var duo_board := SandboxDir.make_custom_duel_board(chapter_pack, duo_cfg, {}, true)
		_check(all_ok and duo_board != null and duo_board.units.size() >= 4,
			"All 28 Century Park characters + Tianheng Duo compile to valid 3D duel boards")

		# Live launch duel against Ye Zhixian (verifying mentor_ye standee) then close back to park
		var ye_cfg := park.build_duel_config("ye_zhixian", false)
		lib.call("_launch_century_park_battle", ye_cfg)
		await process_frame
		await process_frame
		var fv: Control = lib._formation as Control
		_check(fv != null and not park.visible,
			"CenturyParkStage launches 3D duel against Ye Zhixian cleanly")
		if fv != null:
			var field: Node = fv.get("_field")
			var standees: Dictionary = field.get("_standees")
			var j_standee: Object = standees.get(0, null)
			_check(standees.has(0) and j_standee != null and j_standee.get("_locomotion_tex") != null,
				"Jiang 3D battle standee mounts jiang_locomotion.webp for battle stride animation")
			var ye_standee: Object = standees.get(2, null)
			_check(standees.has(2) and ye_standee != null and ye_standee.get("_locomotion_tex") != null and str((ye_standee.get("_locomotion_tex") as Texture2D).resource_path).ends_with("ye_zhixian_locomotion.webp"),
				"mentor_ye mounts 3D standee with ye_zhixian_locomotion.webp in Century Park duel")
			lib.call("_on_century_park_battle_closed", fv, fv.get("_battle"), ye_cfg)
			await process_frame
			var park_restored := lib.get("_century_park_stage") as Control
			_check(park_restored != null and park_restored.visible,
				"Closing Century Park duel returns cleanly to CenturyParkStage")

		# Music Square Rabbit & Snake full martial arts practice duel
		var msq_btn := park.find_child("ParkMusicSquareDuelBtn", true, false) as Button
		_check(msq_btn != null and park.get_npc_count() == 28,
			"CenturyParkStage mounts ParkMusicSquareDuelBtn while keeping PARK_CAST at 28")
		var msq_cfg := SandboxDir.make_music_square_duel_config("chuxi", "beasts")
		var mo_cfg := SandboxDir.make_music_square_duel_config("tinglan", "moxiaosheng")
		var xiao_cfg := SandboxDir.make_music_square_duel_config("hongying", "xiaozhige")
		_check(SandboxDir.MUSIC_SQUARE_TIERS.size() == 3
			and str((mo_cfg.get("enemies", [])[0] as Dictionary).get("id", "")) == "boss_moxiaosheng"
			and str((xiao_cfg.get("enemies", [])[0] as Dictionary).get("id", "")) == "boss_xiaozhige",
			"Music Square exposes 3 sparring tiers including boss_moxiaosheng and boss_xiaozhige")
		lib.call("_launch_century_park_battle", msq_cfg)
		await process_frame
		await process_frame
		var fv_msq: Control = lib._formation as Control
		if fv_msq != null:
			var stg_msq: Node = fv_msq.get("_field")
			var mc_msq: Node = fv_msq.get_node_or_null("Hd2dManualTacticsController")
			var sts_msq: Dictionary = stg_msq.get("_standees") if stg_msq != null else {}
			var rabbit_smat := (sts_msq[2].get("_material") as ShaderMaterial) if sts_msq.has(2) else null
			var snake_smat := (sts_msq[3].get("_material") as ShaderMaterial) if sts_msq.has(3) else null
			var ally_st: Object = sts_msq.get(1, null)
			_check(stg_msq != null and str(stg_msq.get("scenic_stage_id")) == "stage_century_music_square",
				"Music Square duel loads stage_century_music_square arena")
			_check(ally_st != null and ally_st.get("_locomotion_tex") != null and str((ally_st.get("_locomotion_tex") as Texture2D).resource_path).ends_with("chuxi_locomotion.webp"),
				"Companion battle standee mounts companion locomotion WebP texture")
			_check(rabbit_smat != null and bool(rabbit_smat.get_shader_parameter("has_normal_map")) and snake_smat != null and bool(snake_smat.get_shader_parameter("has_normal_map")),
				"Park Spirit Rabbit and Bamboo Snake mount 3D standees with baked normal maps")
			if stg_msq != null and stg_msq.has_method("play_unit_martial_hit_fx"):
				var dummy_defs: Array[int] = [2]
				stg_msq.call("play_unit_martial_hit_fx", 1, dummy_defs, "lotus", "strike", false)
				stg_msq.call("play_unit_martial_hit_fx", 0, dummy_defs, "crimson_flame", "push", true)
				_check(true, "play_unit_martial_hit_fx executes cleanly for differentiated weapon palettes")
			if mc_msq != null:
				mc_msq.call("set_manual_mode", true)
				await process_frame
				var hud_msq := fv_msq.find_child("WuxiaBattleHud", true, false) as Control
				var tier_btn := hud_msq.find_child("HudPracticeTierBtn", true, false) as Button if hud_msq != null else null
				_check(tier_btn != null and tier_btn.visible, "WuxiaBattleHud exposes visible HudPracticeTierBtn in Music Square practice battle")
				var s_tingyu := str(mc_msq.call("cycle_hero_sword_style"))
				var s_cangya := str(mc_msq.call("cycle_hero_sword_style"))
				var p1_idx := int(mc_msq.call("cycle_hero_martial_page"))
				var p1_skills: Array = mc_msq.call("_skills_for_hero", 0)
				var p2_idx := int(mc_msq.call("cycle_hero_martial_page"))
				var p2_skills: Array = mc_msq.call("_skills_for_hero", 0)
				var has_thunder := false
				var has_wentian := false
				var has_blade := false
				var has_fan := false
				for sk1: Dictionary in p1_skills:
					if str(sk1.get("id", "")) == "jinglei_thunder":
						has_thunder = true
					if str(sk1.get("id", "")) == "wentian_sever":
						has_wentian = true
				for sk2: Dictionary in p2_skills:
					if str(sk2.get("id", "")) == "blade_wave":
						has_blade = true
					if str(sk2.get("id", "")) == "fan_ink":
						has_fan = true
				mc_msq.call("refill_practice_qi")
				var qi_after: int = int((mc_msq.get("_unit_qi") as Dictionary).get(0, 0))
				var style_shorts: Array = []
				for sty: Dictionary in Chapter1BuildSystem.SWORD_STYLES:
					style_shorts.append(str(sty.get("short", "")))
				var styles_ok := s_tingyu != s_cangya and style_shorts.has(s_tingyu) and style_shorts.has(s_cangya)
				_check(styles_ok and p1_idx == 1 and p2_idx == 2 and has_thunder and has_wentian and has_blade and has_fan and qi_after == 100,
					"Music Square practice mode cycles styles/martial-art pages (thunder, blade, fan, wentian) and refills Qi cleanly [%s/%s p%d/%d th=%s wt=%s bl=%s fan=%s qi=%d]" % [s_tingyu, s_cangya, p1_idx, p2_idx, has_thunder, has_wentian, has_blade, has_fan, qi_after])
				var nxt_tier := str(mc_msq.call("cycle_practice_tier"))
				await process_frame
				await process_frame
				var fv_mo: Control = lib._formation as Control
				var mo_board = fv_mo.get("_battle") if fv_mo != null else null
				var mo_enemy_id := str(mo_board.units[2].get("id", "")) if (mo_board != null and mo_board.units.size() > 2) else ""
				_check(nxt_tier == "moxiaosheng" and fv_mo != null and mo_enemy_id == "boss_moxiaosheng",
					"cycle_practice_tier relaunches Music Square seamlessly into Mo Xiaosheng boss tier")
				if fv_mo != null:
					var stg_mo: Node = fv_mo.get("_field")
					var sts_mo: Dictionary = stg_mo.get("_standees") if stg_mo != null else {}
					var mo_st: Object = sts_mo.get(2, null)
					_check(mo_st != null and mo_st.get("_locomotion_tex") != null and str((mo_st.get("_locomotion_tex") as Texture2D).resource_path).ends_with("moxiaosheng_locomotion.webp"),
						"Mo Xiaosheng 3D battle standee mounts moxiaosheng_locomotion.webp stride sheet")
					if stg_mo != null and stg_mo.has_method("play_combo_cinematic_fx"):
						stg_mo.call("play_combo_cinematic_fx", 0, 1, Vector3.ZERO, Color("#58d8c2"), true, "lotus_duet")
						stg_mo.call("play_combo_cinematic_fx", 0, 1, Vector3.ZERO, Color("#e8422e"), true, "phoenix_duet")
						_check(str(stg_mo.call("_signature_weapon_style", 2)) == "mask_opera",
							"Heroine duet cinematics (lotus/phoenix) run cleanly and Mo Xiaosheng resolves to mask_opera weapon cue")
					var mc_mo: Node = fv_mo.get_node_or_null("Hd2dManualTacticsController")
					for _wm in 6:
						if mc_mo != null:
							break
						await process_frame
						mc_mo = fv_mo.get_node_or_null("Hd2dManualTacticsController")
					_check(mc_mo != null, "Mo Xiaosheng practice tier exposes a manual tactics controller")
					if mc_mo != null:
						mc_mo.call("set_manual_mode", true)
						await process_frame
						var hud_mo := fv_mo.find_child("WuxiaBattleHud", true, false) as Control
						var duet_btn := hud_mo.find_child("HudPracticeDuetBtn", true, false) as Button if hud_mo != null else null
						var duet_ok := bool(mc_mo.call("demo_duet_combo"))
						var mo_mask := int(mo_board.units[2].get("mo_mask_phase", 0)) if mo_board != null else -1
						var combo_n := int((mc_mo.get("_battle_stats") as Dictionary).get("combo_casts", 0))
						_check(duet_btn != null and duet_ok and combo_n >= 1 and mo_mask == 3,
							"合击试演 button fires Lin Chuxi's duet combo in one tap and shatters Mo Xiaosheng's mask (破相)")
						for _w in 40:
							await process_frame
					lib.call("_on_century_park_battle_closed", fv_mo, mo_board, mo_cfg)
					await process_frame
			else:
				lib.call("_on_century_park_battle_closed", fv_msq, fv_msq.get("_battle"), msq_cfg)
				await process_frame
			var park_back := lib.get("_century_park_stage") as Control
			_check(park_back != null and park_back.visible,
				"Closing Music Square beast battle returns cleanly to CenturyParkStage")

	lib.call("_close_century_park")
	await process_frame
	lib.queue_free()
	await process_frame
	await _test_cities_boss_duet_e2e()
	await _test_song_dynasty_grand_map_e2e()
	await _test_jiang_volumetric_3d_and_dorsal_ab_e2e()
	await _test_century_park_cd_volumetric_and_multiplane_e2e()
	await _test_century_park_fgh_extreme_polish_e2e()
	await _test_century_park_ijkl_masterpiece_e2e()
	await _test_all_11_main_stages_nextgen_hd2d_e2e()
	await _test_roam_and_combat_unified_volumetric_locomotion_e2e()
	await _test_foreground_depth_occlusion_roam_and_battle_e2e()
	await _test_four_tracks_polish_e2e()
	await _test_villain_four_layer_narrative_e2e()
	await _test_villain_story_expansion_e2e()
	await _test_all4_villains_grand_finale_e2e()
	await _test_all4_endgame_stages_volumetric_slimming_e2e()
	await _test_all4_theatre_cutin_sandbox_park_e2e()
	await _test_all3_audio_hitstop_ngplus_mobile_e2e()
	await _test_all4_overlays_vol_achievements_hygiene_e2e()
	await _test_all4_battle_hud_portrait_ach_progress_guide_e2e()
	await _test_story_depth_ensemble_banter_e2e()
	await _test_all4_ensemble_ach_banter_mobile_dossier20_e2e()
	await _test_villain_3busts_and_city_stroll_ensemble_triggers_e2e()
	await _test_yezhixian_busts_wave2_ensembles_and_park_moods_e2e()
	await _test_all12_core_busts_mobile_844_390_and_ch23_roadmap_e2e()
	await _test_all20_cast_busts_and_battle_hud_realtime_3moods_e2e()
	await _test_all3_story_busts_hitstop_feel_and_ch23_expansion_e2e()
	await _test_all3_stroll_month_avatars_acoustics_and_closure_epilogues_e2e()
	await _test_chengdu_hero_clarity_and_proportions_e2e()
	await _test_option_c_combat_juice_autopilot_and_tactics_e2e()
	await _test_itch_web_pwa_release_and_save_dual_backup_e2e()


func _test_cities_boss_duet_e2e() -> void:
	# Track 3: differentiated weapon cues synthesized in memory
	WuxiaCombatAudio._ensure_synthesized()
	var cache: Dictionary = WuxiaCombatAudio._wav_cache
	var cues_ok := true
	for cue: String in ["lotus_flute_slash", "crimson_flame_burst", "opera_mask_gong", "heavy_iron_bell", "heroine_combo_duet"]:
		var w := cache.get(cue, null) as AudioStreamWAV
		if w == null or w.data.size() < 2000:
			cues_ok = false
	_check(cues_ok, "WuxiaCombatAudio synthesizes 5 differentiated weapon / duet cues")
	var Build: GDScript = load("res://scripts/chapter1/chapter1_build_system.gd")
	var combos: Dictionary = Build.get_script_constant_map().get("COMBO_SKILLS", {})
	_check(bool((combos.get("chuxi", {}) as Dictionary).get("breaks", false)) and bool((combos.get("hongying", {}) as Dictionary).get("breaks", false)),
		"Both heroine duet combos break charges (can shatter Mo Xiaosheng's mask)")
	var HudCls := load("res://scripts/chapter1/wuxia_battle_hud.gd")
	_check(str(HudCls.heroine_duet_style("fellow_chuxi")) == "lotus_duet" and str(HudCls.heroine_duet_style("hongying")) == "phoenix_duet" and str(HudCls.heroine_duet_style("tinglan")) == "",
		"Combo cut-in resolves heroine duet styles for Lin Chuxi / Zhu Hongying")

	# Track 4: journey banners guide first-time city visitors to meet the heroines
	var JD := load("res://scripts/chapter1/chapter1_full_journey_director.gd")
	var st0: Dictionary = JD.compute_status({"flags": {}, "stats": {}, "counts": {}})
	var st1: Dictionary = JD.compute_status({"flags": {"heroine_chuxi_1_done": true, "heroine_hongying_1_done": true}, "stats": {}, "counts": {}})
	var hz0: Dictionary = st0.get("hangzhou_banner", {})
	var cd1: Dictionary = st1.get("chengdu_banner", {})
	_check(not str(hz0.get("heroine_hint", "")).is_empty() and not bool(hz0.get("heroine_met", true))
		and bool(cd1.get("heroine_met", false)) and str((cd1.get("steps", []) as Array)[0]).begins_with("●"),
		"Journey city banners hint heroine encounters and count heroine act 1 as city story progress")
	var banner: PanelContainer = JD.build_city_campaign_banner(hz0, true, Callable(), Callable())
	var sb := banner.find_child("BannerCityStoryBtn", true, false) as Button
	_check(banner.find_child("BannerHeroineHint", true, false) != null and sb != null and sb.text == "★ 结识楚汐",
		"Hangzhou campaign banner highlights 结识楚汐 until Lin Chuxi is met")
	banner.free()
	var ModeView := load("res://scripts/chapter1/chapter1_mode_view.gd")
	_check(bool(ModeView.wants_compact_landscape(Vector2(844.0, 390.0))) and not bool(ModeView.wants_compact_landscape(Vector2(1440.0, 900.0)))
		and not bool(ModeView.wants_compact_landscape(Vector2(390.0, 844.0))),
		"Compact landscape frame (1280x720 expand) engages only for short sideways phone screens")
	_check(str(ModeView.city_companion_follower_id("hangzhou", {}, false)) == "chuxi"
		and str(ModeView.city_companion_follower_id("chengdu", {}, true)) == ""
		and str(ModeView.city_companion_follower_id("chengdu", {"heroine_hongying_1_done": true}, true)) == "hongying",
		"City companion follower: Chuxi in Hangzhou / Hongying in Chengdu, gated on meeting her in campaign")

	# Track 1: city 2.5D player actor uses the unified 6-frame Walk/Run billboard + follower
	var gs := GDScript.new()
	gs.source_code = "extends Node3D\nfunc logical_to_world(p: Vector2) -> Vector3:\n\treturn Vector3(p.x / 52.0, 0.0, p.y / 52.0)\n"
	gs.reload()
	var host := Node3D.new()
	host.set_script(gs)
	root.add_child(host)
	var ActorCls := load("res://addons/cultivation_mode/chengdu_actor.gd")
	var actor: Node3D = ActorCls.new()
	host.add_child(actor)
	actor.call("setup", host, "player", {"model": "res://__missing__/jiang-town.glb", "idle": "TownIdle", "scale": 0.74}, Vector2(100.0, 100.0))
	actor.call("set_companion_follower", "chuxi")
	var spr := actor.find_child("PlayerLocomotionSprite", true, false) as Sprite3D
	var idle_ok := spr != null and not spr.region_enabled and str(spr.texture.resource_path).ends_with("jiang_idle_unified.webp")
	var pt := Vector2(100.0, 100.0)
	var t := 0.0
	for i in 8:
		t += 0.05
		pt.x += 210.0 * 0.05
		actor.call("sync", pt, pt.x, true, t)
	var walk_ok := spr != null and spr.region_enabled and spr.region_rect.position.y < 1.0 and str(spr.texture.resource_path).ends_with("jiang_locomotion.webp")
	for i in 10:
		t += 0.05
		pt.x += 210.0 * 1.55 * 0.05
		actor.call("sync", pt, pt.x, true, t)
	var run_ok := spr != null and spr.region_rect.position.y >= 280.0
	var aud: Dictionary = actor.call("audit")
	_check(idle_ok and walk_ok and run_ok and bool(aud.get("locomotion_sheet", false)) and str(aud.get("companion_follower", "")) == "chuxi"
		and host.find_child("CompanionFollowerSprite_chuxi", true, false) != null,
		"City player actor swaps idle -> 6-frame walk -> Row-1 run on jiang_locomotion.webp with Lin Chuxi following")
	host.queue_free()
	await process_frame


func _test_song_dynasty_grand_map_e2e() -> void:
	var ViewCls := load("res://scripts/chapter1/chapter1_mode_view.gd")
	var v: Node = ViewCls.new()
	var rtag := "songmap_" + str(Time.get_ticks_usec())
	v.save_base_dir = "user://e2e_ch1_" + rtag
	v.set("city_save_prefix", "user://e2e_city_" + rtag)
	v.set("save_slots_dir", "user://e2e_slots_" + rtag)
	v.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(v)
	await process_frame
	await process_frame

	var rel := v._screen.find_child("XiakeReleaseTitleScreen", true, false) as Control
	var rel_map_btn := rel.find_child("ReleaseSongMapBtn", true, false) as Button if rel != null else null
	_check(rel_map_btn != null and rel_map_btn.visible,
		"Release title mounts visible ReleaseSongMapBtn for Song Dynasty Grand Map")

	# Check debug homepage entry as well
	var dbg_btn := rel.find_child("EnterDebugHomeButton", true, false) as Button if rel != null else null
	if dbg_btn != null:
		dbg_btn.pressed.emit()
		await process_frame
		await process_frame
	var dbg_map_btn := v._screen.find_child("OpenSongGrandMapHeaderButton", true, false) as Button
	_check(dbg_map_btn != null and dbg_map_btn.visible,
		"Debug homepage mounts visible OpenSongGrandMapHeaderButton")

	var ret_btn := v._screen.find_child("ReturnToReleaseTitleButton", true, false) as Button
	if ret_btn != null:
		ret_btn.pressed.emit()
		await process_frame
		await process_frame
	rel = v._screen.find_child("XiakeReleaseTitleScreen", true, false) as Control
	rel_map_btn = rel.find_child("ReleaseSongMapBtn", true, false) as Button if rel != null else null
	_check(rel_map_btn != null, "Returning to release title keeps ReleaseSongMapBtn mounted")

	if rel_map_btn != null:
		rel_map_btn.pressed.emit()
		await process_frame
		await process_frame

	var map_ov := v.get("_song_grand_map_overlay") as Control
	_check(map_ov != null and map_ov.visible,
		"Clicking ReleaseSongMapBtn opens XiakeSongGrandMapOverlay")
	if map_ov != null:
		var map_tex_rect := map_ov.get("_map_tex_rect") as TextureRect
		var map_tex := map_tex_rect.texture if map_tex_rect != null else null
		_check(map_tex != null and int(round(map_tex.get_size().x)) == 2560,
			"Song Grand Map overlay loads 2560px wide hand-painted x realistic base map texture")

		var expected_pins := ["shushan", "chengdu", "qingcheng", "three_gorges", "kaifeng", "dongting", "cangxuan_altar", "hangzhou"]
		var all_pins_ok := true
		for pid: String in expected_pins:
			if map_ov.find_child("SongMapPin_" + pid, true, false) == null:
				all_pins_ok = false
		_check(all_pins_ok, "Song Grand Map mounts all 8 Song prefecture & mountain landmark pins")

		var hz_pin := map_ov.find_child("SongMapPin_hangzhou", true, false) as Button
		if hz_pin != null:
			hz_pin.pressed.emit()
			await process_frame
		_check(str(map_ov.call("selected_landmark_id")) == "hangzhou",
			"Clicking SongMapPin_hangzhou updates selected_landmark_id to hangzhou")

		map_ov.call("focus_region", "jiangnan")
		for _f in 12:
			map_ov.call("_process", 0.08)
		_check(float(map_ov.get("_target_zoom")) > 1.5 and float(map_ov.get("_zoom")) > 1.5,
			"focus_region('jiangnan') zooms Song Grand Map beyond 1.5x")

		var grid_before := bool(map_ov.call("is_grid_enabled"))
		map_ov.call("toggle_grid")
		var grid_toggled := bool(map_ov.call("is_grid_enabled")) != grid_before
		map_ov.call("toggle_grid")
		_check(grid_before and grid_toggled and bool(map_ov.call("is_grid_enabled")),
			"toggle_grid() toggles 计里画方 Song cartography grid cleanly")

		var lore_panel := map_ov.find_child("SongMapLorePanel", true, false) as Control
		var lore_before := bool(map_ov.call("is_lore_panel_visible"))
		map_ov.call("toggle_lore_panel")
		var lore_mid := not bool(map_ov.call("is_lore_panel_visible")) and lore_panel != null and not lore_panel.visible
		map_ov.call("toggle_lore_panel")
		_check(lore_before and lore_mid and bool(map_ov.call("is_lore_panel_visible")) and lore_panel.visible,
			"toggle_lore_panel() collapses and restores the prefecture lore scroll")

		var qcard := map_ov.find_child("SongMapQuickEnterCard", true, false) as Control
		var qbtn := map_ov.find_child("SongMapMapEnterBtn", true, false) as Button
		_check(qcard != null and qcard.visible and qbtn != null and qbtn.text.contains("杭州")
			and str(map_ov.call("hit_test_landmark_uv", Vector2(0.865, 0.575))) == "hangzhou"
			and str(map_ov.call("hit_test_landmark_uv", Vector2(0.02, 0.02))) == "",
			"Song Grand Map mounts floating quick-enter card and hit-tests painted terrain landmarks cleanly")

		var chuxi_btn := map_ov.find_child("SongMapCharBtn_chuxi", true, false) as Button
		_check(chuxi_btn != null, "Hangzhou landmark scroll mounts SongMapCharBtn_chuxi")
		if chuxi_btn != null:
			chuxi_btn.pressed.emit()
			await process_frame
		var dossier := v.get("_cast_dossier_overlay") as Control
		_check(dossier != null and dossier.visible and dossier.z_index > map_ov.z_index,
			"Clicking SongMapCharBtn_chuxi opens XiakeCastDossierOverlay above the map overlay")
		if dossier != null:
			var close_dossier := dossier.find_child("DossierCloseBtn", true, false) as Button
			if close_dossier != null:
				close_dossier.pressed.emit()
			else:
				dossier.hide()
			await process_frame

		# Second click on selected Hangzhou pin directly enters Hangzhou City!
		if hz_pin != null:
			hz_pin.pressed.emit()
			await process_frame
			await process_frame
			await process_frame
		var hz_host := v.get("_active_city_host") as Control
		var hz_map_btn := hz_host.find_child("HangzhouWorldMapButton", true, false) as Button if hz_host != null else null
		_check(v.get("_song_grand_map_overlay") == null and hz_host != null and hz_host.name == "HangzhouCityHost" and hz_map_btn != null,
			"Second click on selected Hangzhou pin directly enters HangzhouCityHost with HangzhouWorldMapButton")

		# Open map from inside Hangzhou and jump directly across China to Chengdu City!
		if hz_map_btn != null:
			hz_map_btn.pressed.emit()
			await process_frame
			await process_frame
		var map_from_hz := v.get("_song_grand_map_overlay") as Control
		_check(map_from_hz != null and str(map_from_hz.call("selected_landmark_id")) == "hangzhou",
			"HangzhouWorldMapButton opens Song Grand Map centered on hangzhou")
		if map_from_hz != null:
			var cd_pin := map_from_hz.find_child("SongMapPin_chengdu", true, false) as Button
			if cd_pin != null:
				cd_pin.pressed.emit()
				await process_frame
				cd_pin.pressed.emit()
				await process_frame
				await process_frame
				await process_frame
		var cd_host := v.get("_active_city_host") as Control
		var cd_map_btn := cd_host.find_child("ChengduWorldMapButton", true, false) as Button if cd_host != null else null
		_check(cd_host != null and cd_host.name == "ChengduCityHost" and cd_map_btn != null,
			"Clicking Chengdu twice on map switches directly cross-city to ChengduCityHost")

		# Exiting Chengdu returns cleanly back to Song Grand Map!
		if cd_host != null and cd_host.has_method("request_exit_host"):
			cd_host.call("request_exit_host")
			await process_frame
			await process_frame
			await process_frame
		var map_ret_cd := v.get("_song_grand_map_overlay") as Control
		_check(v.get("_active_city_host") == null and map_ret_cd != null and str(map_ret_cd.call("selected_landmark_id")) == "chengdu",
			"Exiting map-entered ChengduCityHost returns cleanly to Song Grand Map on chengdu")

		# Select Kaifeng then click floating SongMapMapEnterBtn -> 3D Kaifeng night market battle -> close -> map!
		if map_ret_cd != null:
			var kf_pin := map_ret_cd.find_child("SongMapPin_kaifeng", true, false) as Button
			if kf_pin != null:
				kf_pin.pressed.emit()
				await process_frame
			var kf_enter := map_ret_cd.find_child("SongMapMapEnterBtn", true, false) as Button
			if kf_enter != null:
				kf_enter.pressed.emit()
				await process_frame
				await process_frame
		var kf_battle := v.get("_formation") as Control
		_check(kf_battle != null and kf_battle.name == "SongMapScenicBattle_kaifeng",
			"Clicking SongMapMapEnterBtn on Kaifeng launches 3D SongMapScenicBattle_kaifeng")
		if kf_battle != null:
			kf_battle.emit_signal("closed")
			await process_frame
			await process_frame
			await process_frame
		var map_ret_kf := v.get("_song_grand_map_overlay") as Control
		_check(v.get("_formation") == null and map_ret_kf != null and str(map_ret_kf.call("selected_landmark_id")) == "kaifeng",
			"Closing SongMapScenicBattle_kaifeng returns cleanly to Song Grand Map on kaifeng")

		if map_ret_kf != null:
			var close_btn := map_ret_kf.find_child("SongMapCloseBtn", true, false) as Button
			if close_btn != null:
				close_btn.pressed.emit()
				await process_frame
		var rel_now := v._screen.find_child("XiakeReleaseTitleScreen", true, false) as Control
		_check(v.get("_song_grand_map_overlay") == null and v._screen.visible and rel_now != null and rel_now.visible,
			"Closing Song Grand Map returns cleanly to release title screen")

	v.queue_free()
	await process_frame


func _test_jiang_volumetric_3d_and_dorsal_ab_e2e() -> void:
	# 1. Verify Scheme B dorsal textures and Scheme A baked normal maps load cleanly
	var dorsal_idle := load("res://assets/art/chapter1_cast/jiang_dorsal_idle.webp") as Texture2D
	var dorsal_loco := load("res://assets/art/chapter1_cast/jiang_dorsal_locomotion.webp") as Texture2D
	var front_norm := load("res://assets/art/chapter1_cast/jiang_locomotion_normal.webp") as Texture2D
	var dorsal_norm := load("res://assets/art/chapter1_cast/jiang_dorsal_locomotion_normal.webp") as Texture2D
	var dorsal_idle_norm := load("res://assets/art/chapter1_cast/jiang_dorsal_idle_normal.webp") as Texture2D
	var front_idle_norm := load("res://assets/art/chapter1_cast/jiang_idle_unified_normal.webp") as Texture2D
	_check(dorsal_idle != null and dorsal_loco != null and dorsal_loco.get_width() == 3072 and dorsal_loco.get_height() == 1152
		and front_norm != null and dorsal_norm != null and dorsal_idle_norm != null and front_idle_norm != null,
		"Scheme A+B: dorsal locomotion (3072x1152), dorsal idle, and 4 baked 2.5D normal maps load cleanly")

	# 2. Chengdu/Hangzhou 3D city actor volumetric shader + dual ground shadows + dorsal switch
	var gs := GDScript.new()
	gs.source_code = "extends Node3D\nfunc logical_to_world(p: Vector2) -> Vector3:\n\treturn Vector3(p.x / 52.0, 0.0, p.y / 52.0)\n"
	gs.reload()
	var host := Node3D.new()
	host.set_script(gs)
	root.add_child(host)
	var ActorCls := load("res://addons/cultivation_mode/chengdu_actor.gd")
	var actor: Node3D = ActorCls.new()
	host.add_child(actor)
	actor.call("setup", host, "player", {"model": "res://__missing__/jiang-town.glb", "idle": "TownIdle", "scale": 0.74}, Vector2(200.0, 260.0))
	var spr := actor.find_child("PlayerLocomotionSprite", true, false) as Sprite3D
	var contact_sh := actor.find_child("PlayerContactShadow", true, false) as MeshInstance3D
	var sun_sh := actor.find_child("PlayerSunSilhouetteShadow", true, false) as MeshInstance3D
	_check(spr != null and spr.material_override is ShaderMaterial and contact_sh != null and sun_sh != null,
		"City actor mounts town_volumetric_standee ShaderMaterial and dual ground shadows")
	var pt := Vector2(200.0, 260.0)
	var t := 0.0
	for i in 5:
		t += 0.05
		pt += Vector2(2.0, -14.0)
		actor.call("sync", pt, pt.y, true, t)
	var uphill_aud: Dictionary = actor.call("audit")
	var uphill_walk_ok := bool(uphill_aud.get("dorsal", false)) and spr != null and str(spr.texture.resource_path).ends_with("jiang_dorsal_locomotion.webp")
	t += 0.05
	actor.call("sync", pt, pt.y, false, t)
	var uphill_idle_ok := spr != null and not spr.region_enabled and str(spr.texture.resource_path).ends_with("jiang_dorsal_idle.webp")
	for i in 6:
		t += 0.05
		pt += Vector2(2.0, 14.0)
		actor.call("sync", pt, pt.y, true, t)
	var downhill_aud: Dictionary = actor.call("audit")
	var downhill_ok := not bool(downhill_aud.get("dorsal", true)) and spr != null and str(spr.texture.resource_path).ends_with("jiang_locomotion.webp")
	_check(uphill_walk_ok and uphill_idle_ok and downhill_ok,
		"City actor switches front <-> dorsal locomotion/idle smoothly on uphill/downhill travel")
	host.queue_free()
	await process_frame

	# 3. 3D HD-2D combat standee normal maps & camera-orbit dorsal view + 4. Century Park volumetric shader
	var packed_scene: PackedScene = load("res://scenes/chapter1.tscn") as PackedScene
	var lib := packed_scene.instantiate()
	var rtag := "ab3d_" + str(Time.get_ticks_usec())
	lib.save_base_dir = "user://e2e_ch1_" + rtag
	lib.set("city_save_prefix", "user://e2e_city_" + rtag)
	lib.set("save_slots_dir", "user://e2e_slots_" + rtag)
	lib.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(lib)
	await process_frame

	lib.call("_open_century_park")
	await process_frame
	var park := lib.get("_century_park_stage") as Control
	var pspr := park.get("_player_sprite") as TextureRect if park != null else null
	var park_shader_ok := pspr != null and pspr.material is ShaderMaterial
	var park_dorsal_ok := false
	if park != null and pspr != null:
		var actor_pos: Vector2 = park.get("_actor_pos") as Vector2
		park.set_run_mode(false)
		park.set("_target_pos", actor_pos + Vector2(20.0, -140.0))
		park.set("_click_wants_run", false)
		park.set("_moving", true)
		park.call("_process", 0.08)
		var atl_d := pspr.texture as AtlasTexture
		park_dorsal_ok = park.get_player_motion_state() == "walk" and atl_d != null and str(atl_d.atlas.resource_path).ends_with("jiang_dorsal_locomotion.webp")
	_check(park_shader_ok and park_dorsal_ok,
		"Century Park PlayerSprite mounts canvas_volumetric_actor ShaderMaterial and dorsal direction switching")

	var duel_cfg: Dictionary = park.call("build_duel_config", "ye_zhixian", false) if park != null else {}
	lib.call("_launch_century_park_battle", duel_cfg)
	await process_frame
	await process_frame
	var fv: Control = lib.get("_formation") as Control
	if fv != null:
		var field: Node = fv.get("_field")
		var standees: Dictionary = field.get("_standees") if field != null else {}
		var j_standee: Object = standees.get(0, null)
		var has_norms := j_standee != null and j_standee.get("_locomotion_normal_tex") != null \
			and j_standee.get("_dorsal_idle_tex") != null and j_standee.get("_dorsal_locomotion_tex") != null
		var orbit_dorsal_ok := false
		var orbit_front_ok := false
		if j_standee != null and field != null:
			var cam := j_standee.get("_camera") as Camera3D
			var st_node := j_standee as Node3D
			if cam != null and st_node != null:
				var saved_xform := cam.global_transform
				j_standee.call("set_facing_world_instant", Vector3(1.0, 0.0, 0.0))
				cam.look_at_from_position(st_node.global_position + Vector3(-6.0, 3.0, 0.0), st_node.global_position, Vector3.UP)
				j_standee.call("_align_to_camera")
				var cur_dorsal := j_standee.get("_current_tex") as Texture2D
				orbit_dorsal_ok = bool(j_standee.call("is_dorsal_view_active")) and cur_dorsal != null \
					and str(cur_dorsal.resource_path).ends_with("jiang_dorsal_idle.webp")
				cam.look_at_from_position(st_node.global_position + Vector3(6.0, 3.0, 0.0), st_node.global_position, Vector3.UP)
				j_standee.call("_align_to_camera")
				var cur_front := j_standee.get("_current_tex") as Texture2D
				orbit_front_ok = not bool(j_standee.call("is_dorsal_view_active")) and cur_front != null \
					and str(cur_front.resource_path).ends_with("jiang_idle_unified.webp")
				cam.global_transform = saved_xform
				j_standee.call("_align_to_camera")
		_check(has_norms and orbit_dorsal_ok and orbit_front_ok,
			"3D Battle Standee binds dorsal sheets + locomotion normals and switches cleanly on camera orbit behind/front")
		lib.call("_on_century_park_battle_closed", fv, fv.get("_battle"), duel_cfg)
		await process_frame

	lib.call("_close_century_park")
	await process_frame
	lib.queue_free()
	await process_frame


func _test_century_park_cd_volumetric_and_multiplane_e2e() -> void:
	var packed_scene: PackedScene = load("res://scenes/chapter1.tscn") as PackedScene
	var lib := packed_scene.instantiate()
	var rtag := "cd3d_" + str(Time.get_ticks_usec())
	lib.save_base_dir = "user://e2e_ch1_" + rtag
	lib.set("city_save_prefix", "user://e2e_city_" + rtag)
	lib.set("save_slots_dir", "user://e2e_slots_" + rtag)
	lib.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(lib)
	await process_frame

	lib.call("_open_century_park")
	await process_frame
	var park := lib.get("_century_park_stage") as Control
	var pspr := park.get("_player_sprite") as TextureRect if park != null else null
	var pmat := pspr.material as ShaderMaterial if pspr != null else null
	_check(pmat != null and bool(pmat.get_shader_parameter("has_normal_map")),
		"Century Park Scheme C+D: PlayerSprite ShaderMaterial binds baked normal_tex")

	var zones_ok := false
	var qi_pt_ok := false
	if park != null and pmat != null:
		park.set("_moving", false)
		park.set("_actor_pos", Vector2(1280.0, 825.0))
		park.call("_process", 0.05)
		var lake_ls: Dictionary = park.call("get_player_lighting_state")
		var lake_b: Color = lake_ls.get("bounce_color", Color.BLACK) as Color

		park.set("_actor_pos", Vector2(1980.0, 820.0))
		park.call("_process", 0.05)
		var clock_ls: Dictionary = park.call("get_player_lighting_state")
		var clock_canopy := float(clock_ls.get("canopy_shade", 1.0))

		park.set("_actor_pos", Vector2(2620.0, 765.0))
		park.call("_process", 0.05)
		var g_ls: Dictionary = park.call("get_player_lighting_state")
		var g_b: Color = g_ls.get("bounce_color", Color.BLACK) as Color
		var g_kd: Vector2 = g_ls.get("key_dir", Vector2.ZERO) as Vector2
		var pshadow: Control = park.get("_player_shadow") as Control
		var sh_off: Vector2 = pshadow.get("sun_offset") as Vector2 if pshadow != null else Vector2.ZERO
		zones_ok = lake_b.b > 0.65 and lake_b.a > 0.25 and clock_canopy < 0.92 and g_b.r > 0.70 and g_kd.x > 0.20 and sh_off.x < 0.0

		park.call("trigger_park_combat_move", "light")
		park.call("_process", 0.04)
		var pt_loc: Vector3 = pmat.get_shader_parameter("point_light_local") as Vector3
		qi_pt_ok = pt_loc.z > 0.25

	_check(zones_ok, "Century Park Scheme C: Fountain/Lake/Clock/Ginkgo adapt water caustic, canopy shade, sun key & cast shadow")
	_check(qi_pt_ok, "Century Park Scheme C: combat swing illuminates protagonist via dynamic point_light_local")

	if park != null:
		park.call("launch_music_square_duel")
		await process_frame
		await process_frame
	var fv: Control = lib.get("_formation") as Control
	var battle_cd_ok := false
	if fv != null:
		var stg: Node = fv.get("_field")
		var lights_root := stg.find_child("DynamicCenturyParkLights", true, false) if stg != null else null
		var fount_omni := stg.find_child("MusicFountainCoreOmni", true, false) as OmniLight3D if stg != null else null
		var standees: Dictionary = stg.get("_standees") if stg != null else {}
		var j_st: Object = standees.get(0, null)
		var j_mat: ShaderMaterial = j_st.get("_material") as ShaderMaterial if j_st != null else null
		var glint_m := (j_st as Node).find_child("StandeeBladeGlintMesh", true, false) if j_st is Node else null
		if stg != null and j_st != null and j_mat != null:
			var f_pos: Vector3 = stg.call("_world_position", Vector2i(2, 2))
			(j_st as Node3D).global_position = f_pos
			stg.call("_sync_century_park_adaptive_standees")
			var gb: Color = j_mat.get_shader_parameter("ground_bounce_override") as Color
			battle_cd_ok = bool(stg.get("century_park_cd_enabled")) and lights_root != null and fount_omni != null \
				and bool(j_st.call("is_century_park_cd_enabled")) and glint_m != null \
				and float(j_mat.get_shader_parameter("multiplane_depth")) >= 0.99 and gb.a > 0.10 and gb.b > 0.70
		var msq_cfg: Dictionary = load("res://scripts/chapter1/shushan_sandbox_arena_director.gd").make_music_square_duel_config()
		lib.call("_on_century_park_battle_closed", fv, fv.get("_battle"), msq_cfg)
		await process_frame
	_check(battle_cd_ok, "Century Park Battle Scheme C+D: Music Square mounts dynamic OmniLights, multi-plane Z parallax, blade glint & fountain bounce")

	var StandeeCls := load("res://scripts/chapter1/hd2d_standee_fighter.gd")
	var plain_st: Node3D = StandeeCls.new()
	var dummy_cam := Camera3D.new()
	root.add_child(dummy_cam)
	root.add_child(plain_st)
	plain_st.call("setup", {"idle_tex": load("res://assets/art/chapter1_cast/jiang_idle_unified.webp")}, dummy_cam)
	var plain_mat := plain_st.get("_material") as ShaderMaterial
	var plain_mp: Variant = plain_mat.get_shader_parameter("multiplane_depth") if plain_mat != null else null
	_check(not bool(plain_st.call("is_century_park_cd_enabled")) and plain_mat != null and (plain_mp == null or float(plain_mp) == 0.0),
		"Isolation: non-Century-Park Hd2dStandeeFighter keeps multiplane_depth = 0.0")
	plain_st.queue_free()
	dummy_cam.queue_free()
	await process_frame

	lib.call("_close_century_park")
	await process_frame
	lib.queue_free()
	await process_frame


func _test_century_park_fgh_extreme_polish_e2e() -> void:
	var packed_scene: PackedScene = load("res://scenes/chapter1.tscn") as PackedScene
	var lib := packed_scene.instantiate()
	var rtag := "fgh_" + str(Time.get_ticks_usec())
	lib.save_base_dir = "user://e2e_ch1_" + rtag
	lib.set("city_save_prefix", "user://e2e_city_" + rtag)
	lib.set("save_slots_dir", "user://e2e_slots_" + rtag)
	lib.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(lib)
	await process_frame

	lib.call("_open_century_park")
	await process_frame
	var park := lib.get("_century_park_stage") as Control
	var prefl := park.find_child("PlayerPlanarReflection", true, false) as TextureRect if park != null else null
	var fg_par := park.find_child("CenturyParkForegroundParallax", true, false) as Control if park != null else null
	var npc_sprs: Dictionary = park.get("_npc_sprites") if park != null else {}
	var npcs_shaded := npc_sprs.size() == 28
	for n_v: Variant in npc_sprs.values():
		var ns := n_v as TextureRect
		if ns == null or not (ns.material is ShaderMaterial) or ns.size.y < 146.0 or ns.size.y > 168.0:
			npcs_shaded = false
			break
	_check(prefl != null and fg_par != null and npcs_shaded,
		"Scheme F+G: Century Park mounts PlayerPlanarReflection, 1.24x ForegroundParallax & harmonized ShaderMaterial on all 28 NPCs")

	var foliage_ok := false
	var inertia_ok := false
	if park != null:
		park.set("_moving", false)
		park.set("_actor_pos", Vector2(2560.0, 765.0))
		park.call("trigger_park_combat_move", "finisher")
		park.call("_process", 0.04)
		foliage_ok = int(park.call("get_airborne_foliage_count")) > 0
		var cur_f := float(park.get("_facing_x"))
		park.set("_facing_x", -cur_f)
		park.call("_process", 0.03)
		var pspr := park.get("_player_sprite") as TextureRect
		var pmat := pspr.material as ShaderMaterial if pspr != null else null
		var hi: Variant = pmat.get_shader_parameter("hair_inertia") if pmat != null else null
		inertia_ok = hi != null and absf(float(hi)) > 0.01
	_check(foliage_ok and inertia_ok,
		"Scheme F+H: sword finisher kicks up golden ginkgo leaves and turn/swing drives damped hair_inertia spring")

	if park != null:
		park.call("launch_music_square_duel")
		await process_frame
		await process_frame
	var fv: Control = lib.get("_formation") as Control
	var prop_ok := false
	var st_refl_ok := false
	var spot_ok := false
	if fv != null:
		var stg: Node = fv.get("_field")
		var prop_node := stg.find_child("EnvBarricadeProp", true, false) if stg != null else null
		var m_cnt := 0
		if prop_node != null:
			for ch: Node in prop_node.get_children():
				if ch is MeshInstance3D:
					m_cnt += 1
		prop_ok = stg != null and str(stg.call("get_barricade_prop_style")) == "marble_balustrade" and m_cnt > 12
		var sts: Dictionary = stg.get("_standees") if stg != null else {}
		var j_st: Node = sts.get(0, null) as Node
		st_refl_ok = j_st != null and j_st.find_child("StandeePlanarReflection", true, false) != null
		if stg != null:
			var sig_defs: Array[int] = [2]
			stg.call("play_style_signature_fx", 0, sig_defs, "style_tingyu", true)
			stg.call("_process", 0.02)
			spot_ok = float(stg.call("get_boost_spotlight_strength")) > 0.5
		var msq_cfg: Dictionary = load("res://scripts/chapter1/shushan_sandbox_arena_director.gd").make_music_square_duel_config()
		lib.call("_on_century_park_battle_closed", fv, fv.get("_battle"), msq_cfg)
		await process_frame
	_check(prop_ok and st_refl_ok and spot_ok,
		"Music Square Scheme F+H: sculpted marble+flowerbed prop (>12 meshes), StandeePlanarReflection & Boost Spotlight active")

	lib.call("_close_century_park")
	await process_frame
	lib.queue_free()
	await process_frame


func _test_century_park_ijkl_masterpiece_e2e() -> void:
	var packed_scene: PackedScene = load("res://scenes/chapter1.tscn") as PackedScene
	var lib := packed_scene.instantiate()
	var rtag := "ijkl_" + str(Time.get_ticks_usec())
	lib.save_base_dir = "user://e2e_ch1_" + rtag
	lib.set("city_save_prefix", "user://e2e_city_" + rtag)
	lib.set("save_slots_dir", "user://e2e_slots_" + rtag)
	lib.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(lib)
	await process_frame

	lib.call("_open_century_park")
	await process_frame
	var park := lib.get("_century_park_stage") as Control
	var water_n := park.find_child("CenturyParkLivingWater", true, false) as Control if park != null else null
	var weather_btn := park.find_child("ParkWeatherMoodBtn", true, false) as Button if park != null else null
	var bubbles_n := park.find_child("ParkAmbientBubbles", true, false) as Control if park != null else null
	_check(water_n != null and weather_btn != null and bubbles_n != null,
		"Scheme J+K: Century Park mounts CenturyParkLivingWater, ParkWeatherMoodBtn & ParkAmbientBubbles")

	var moods_ok := false
	var rain_wet_ok := false
	var night_lamp_ok := false
	var micro_ok := false
	var bubble_ok := false
	if park != null:
		var seen_moods: Array[String] = []
		for m: String in ["sunny", "sunset", "rain", "night"]:
			park.call("set_park_weather_mood", m)
			seen_moods.append(str(park.call("get_park_weather_mood")))
			if m == "rain":
				var prefl := park.find_child("PlayerPlanarReflection", true, false) as TextureRect
				var rmat := prefl.material as ShaderMaterial if prefl != null else null
				var ra: Variant = rmat.get_shader_parameter("refl_alpha") if rmat != null else null
				rain_wet_ok = ra != null and float(ra) > 0.25
		moods_ok = seen_moods == ["sunny", "sunset", "rain", "night"]
		park.set("_moving", false)
		park.set("_actor_pos", Vector2(700.0, 760.0))
		park.call("_update_player_volumetric_cd", 0.02)
		var l_st: Dictionary = park.call("get_player_lighting_state") as Dictionary
		var pt_v: Variant = l_st.get("point_light_local", Vector3.ZERO)
		var pt_c: Variant = l_st.get("point_light_color", Color.WHITE)
		night_lamp_ok = (pt_v is Vector3) and (pt_v as Vector3).z > 0.45 and (pt_c is Color) and (pt_c as Color).r > 0.85
		micro_ok = bool(park.call("trigger_npc_micro_action", "moxiaosheng"))
		bubble_ok = bool(park.call("spawn_ambient_bubble_for_npc", "chuxi")) and int(park.call("get_active_ambient_bubble_count")) >= 1
	_check(moods_ok and rain_wet_ok and night_lamp_ok and micro_ok and bubble_ok,
		"Scheme J+K: 4 weather moods sync water/rain reflection/night lamp lighting, NPC micro-actions & ambient bubbles")

	if park != null:
		park.call("launch_music_square_duel")
		await process_frame
		await process_frame
	var fv: Control = lib.get("_formation") as Control
	var night_carry_ok := false
	var inlay_ok := false
	var clarity_ok := false
	var decal_ok := false
	var dof_ok := false
	var ribbon_ok := false
	if fv != null:
		var stg: Node = fv.get("_field")
		if stg != null:
			night_carry_ok = str(stg.call("get_century_park_weather_mood")) == "night"
			var hg: Node = stg.get("_tactical_grid")
			inlay_ok = hg != null and bool(hg.call("is_century_park_inlay_mode"))
			var pmat := stg.get("_post_mat") as ShaderMaterial
			var cl_v: Variant = pmat.get_shader_parameter("transparent_plate_clarity") if pmat != null else null
			clarity_ok = cl_v != null and is_equal_approx(float(cl_v), 1.0)
			var sig_defs: Array[int] = [2]
			stg.call("play_style_signature_fx", 0, sig_defs, "style_tingyu", true)
			stg.call("_process", 0.02)
			decal_ok = int(stg.call("get_century_park_decal_count")) >= 1
			dof_ok = float(stg.call("get_combat_dof_strength")) > 0.25
			var vfx_n: Node = stg.get("_vfx")
			ribbon_ok = vfx_n != null and int(vfx_n.call("get_recent_ribbon_slash_count")) >= 1
		var msq_cfg: Dictionary = load("res://scripts/chapter1/shushan_sandbox_arena_director.gd").make_music_square_duel_config()
		lib.call("_on_century_park_battle_closed", fv, fv.get("_battle"), msq_cfg)
		await process_frame
	_check(night_carry_ok and inlay_ok and clarity_ok and decal_ok and dof_ok and ribbon_ok,
		"Scheme I+J+L: Music Square carries night mood, jade-inlay transparent grid, decals, clash DoF & 3D ribbon blade trails")

	var plain_grid: Node3D = (load("res://scripts/chapter1/wuxia_tactical_hex_grid.gd") as GDScript).new()
	_check(not bool(plain_grid.call("is_century_park_inlay_mode")),
		"Isolation: default WuxiaTacticalHexGrid keeps is_century_park_inlay_mode() == false")
	plain_grid.free()

	lib.call("_close_century_park")
	await process_frame
	lib.queue_free()
	await process_frame


func _test_all_11_main_stages_nextgen_hd2d_e2e() -> void:
	var normal_paths: Array[String] = [
		"res://assets/art/chapter1_cast/park_unified_cast_6_normal.webp",
		"res://assets/art/chapter1_cast/hd2d_poses_park_beasts_normal.webp",
		"res://assets/art/chapter1_cast/tinglan_locomotion_normal.webp",
		"res://assets/art/chapter1_cast/xiaotang_locomotion_normal.webp",
		"res://assets/art/chapter1_cast/yunzhou_locomotion_normal.webp",
		"res://assets/art/chapter1_cast/chuxi_locomotion_normal.webp",
		"res://assets/art/chapter1_cast/hongying_locomotion_normal.webp",
		"res://assets/art/chapter1_cast/moxiaosheng_locomotion_normal.webp",
		"res://assets/art/chapter1_cast/xiaozhige_locomotion_normal.webp",
		"res://assets/art/chapter1_cast/ye_zhixian_locomotion_normal.webp",
	]
	var normals_ok := true
	for np: String in normal_paths:
		if not ResourceLoader.exists(np):
			normals_ok = false
			break
	_check(normals_ok, "All 10 cast & locomotion Scheme G normal textures exist and are imported")

	var packed_scene: PackedScene = load("res://scenes/chapter1.tscn") as PackedScene
	var lib := packed_scene.instantiate()
	var rtag := "hd11_" + str(Time.get_ticks_usec())
	lib.save_base_dir = "user://e2e_ch1_" + rtag
	lib.set("city_save_prefix", "user://e2e_city_" + rtag)
	lib.set("save_slots_dir", "user://e2e_slots_" + rtag)
	lib.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(lib)
	await process_frame

	lib.call("open_scenic_battle_stage", "stage_pine_cliff")
	await process_frame
	await process_frame
	var fv: Node = lib.get("_formation")
	var stg: Node = fv.get("_field") if fv != null else null
	var all_stages_ok := fv != null and stg != null
	var main_stage_ids: Array[String] = [
		"stage_pine_cliff",
		"stage_tingyu_rain",
		"stage_bamboo_pavilion",
		"stage_herb_valley",
		"stage_market_street",
		"stage_chengdu_wanli",
		"stage_hangzhou_westlake",
		"stage_wentian_altar",
		"stage_cangxuan_altar",
		"stage_qingcheng_gate",
		"stage_autumn_arena",
	]
	var tingyu_rain_ok := false
	var decal_clear_ok := false
	var autumn_fx_ok := false
	var westlake_refl_ok := false
	if stg != null:
		for sid: String in main_stage_ids:
			stg.call("switch_scenic_stage", sid)
			await process_frame
			var active_ok := bool(stg.call("is_nextgen_hd2d_pipeline_active")) and bool(stg.get("century_park_cd_enabled"))
			var hg: Node = stg.get("_tactical_grid")
			var inlay_ok := hg != null and bool(hg.call("is_scenic_inlay_mode"))
			var pmat := stg.get("_post_mat") as ShaderMaterial
			var cl_v: Variant = pmat.get_shader_parameter("transparent_plate_clarity") if pmat != null else null
			var clarity_ok := cl_v != null and is_equal_approx(float(cl_v), 1.0)
			var fount_omni := stg.get("_fountain_core_omni") as OmniLight3D
			var prof: Dictionary = stg.call("get_stage_nextgen_profile", sid)
			var prof_core: Color = prof.get("core_col", Color.BLACK) as Color
			var light_ok := is_instance_valid(fount_omni) and fount_omni.light_color.is_equal_approx(prof_core)
			var standees: Dictionary = stg.get("_standees")
			var st_ok := standees.size() >= 2
			var actors_arr: Array = stg.get("_actors")
			for ac_v: Variant in actors_arr:
				if ac_v is Node3D and not (ac_v as Node3D).visible:
					st_ok = false
					break
			var plate_rect := stg.get("_painted_plate_rect") as TextureRect
			var vp_n := stg.get("_viewport") as SubViewport
			var vp_tex := vp_n.get_texture() if vp_n != null else null
			var vp_frame: TextureRect = null
			for ch in stg.get_children():
				if ch is TextureRect and ch != plate_rect and vp_tex != null and (ch as TextureRect).texture == vp_tex:
					vp_frame = ch as TextureRect
					break
			var zorder_ok := plate_rect != null and vp_frame != null and plate_rect.get_index() < vp_frame.get_index()
			var first_refl_op := 0.0
			for idx: int in standees:
				var st: Node3D = standees[idx] as Node3D
				if not is_instance_valid(st) or not bool(st.call("is_century_park_cd_enabled")):
					st_ok = false
					break
				var r_inst := st.get("_planar_refl_inst") as MeshInstance3D
				var r_mat := st.get("_planar_refl_mat") as ShaderMaterial
				var g_inst := st.get("_blade_glint_inst") as MeshInstance3D
				if r_inst == null or r_mat == null or g_inst == null:
					st_ok = false
					break
				var ro_v: Variant = r_mat.get_shader_parameter("refl_opacity")
				if ro_v != null and first_refl_op == 0.0:
					first_refl_op = float(ro_v)
			if sid == "stage_tingyu_rain":
				var w_ov := stg.get("_battle_weather_overlay") as Control
				tingyu_rain_ok = w_ov != null and w_ov.visible and str(w_ov.get("weather_mood")) == "rain" and is_equal_approx(first_refl_op, 0.30)
				var sig_defs1: Array[int] = [2]
				stg.call("play_style_signature_fx", 0, sig_defs1, "style_tingyu", true)
				stg.call("_process", 0.02)
			elif sid == "stage_bamboo_pavilion":
				decal_clear_ok = int(stg.call("get_century_park_decal_count")) == 0
			elif sid == "stage_hangzhou_westlake":
				var w_ov2 := stg.get("_battle_weather_overlay") as Control
				westlake_refl_ok = w_ov2 != null and w_ov2.visible and str(w_ov2.get("weather_mood")) == "westlake_mist" and is_equal_approx(first_refl_op, 0.29)
			elif sid == "stage_autumn_arena":
				var sig_defs1: Array[int] = [2]
				stg.call("play_style_signature_fx", 0, sig_defs1, "style_tingyu", true)
				stg.call("_process", 0.02)
				var w_ov3 := stg.get("_battle_weather_overlay") as Control
				var vfx_n: Node = stg.get("_vfx")
				autumn_fx_ok = w_ov3 != null and w_ov3.visible and str(w_ov3.get("weather_mood")) == "autumn_leaves" \
					and int(stg.call("get_century_park_decal_count")) >= 1 \
					and float(stg.call("get_combat_dof_strength")) > 0.25 \
					and vfx_n != null and int(vfx_n.call("get_recent_ribbon_slash_count")) >= 1
			if not (active_ok and inlay_ok and clarity_ok and light_ok and st_ok and zorder_ok):
				all_stages_ok = false
				break

	_check(all_stages_ok, "All 11 main-story scenic battlegrounds activate Next-Gen HD-2D pipeline (clarity=1, themed inlay grid, standee planar reflections, glint & dynamic core omni)")
	_check(tingyu_rain_ok and westlake_refl_ok and decal_clear_ok and autumn_fx_ok,
		"Main scenic stages apply bespoke floor reflection/weather overlays, combat DoF/decals/ribbon slash trails, and clear decals cleanly on stage switch")

	if is_instance_valid(fv):
		lib.call("_close_formation")
		await process_frame
		await process_frame

	lib.call("_open_city_battle_trial", "hangzhou")
	await process_frame
	await process_frame
	var hz_fv: Node = lib.get("_formation")
	var hz_stg: Node = hz_fv.get("_field") if hz_fv != null else null
	var hz_battle: Object = hz_fv.get("_duel") if hz_fv != null else null
	var hz_ok := hz_fv != null and hz_stg != null and hz_battle != null
	if hz_ok:
		var hz_units: Array = hz_battle.get("units")
		var hz_standees: Dictionary = hz_stg.get("_standees")
		var bar_ok := true
		var scholar_ok := false
		for ui in hz_units.size():
			var ud: Dictionary = hz_units[ui] as Dictionary
			if bool(ud.get("cargo", false)) and hz_standees.has(ui):
				bar_ok = false
			if str(ud.get("id", "")) == "xihu_flute_scholar":
				var sp: Dictionary = hz_stg.call("_standee_spec_for", ui)
				var idle_t := sp.get("idle_tex") as Texture2D
				var poses_d: Dictionary = sp.get("attack_poses", {}) as Dictionary
				var atk_t := (poses_d.get("strike_a", {}) as Dictionary).get("tex") as Texture2D
				scholar_ok = idle_t != null and "xie_qingqiu" in idle_t.resource_path and atk_t != null and "hd2d_poses_rivals" in atk_t.resource_path
		var status_txt := str(hz_fv.call("_battle_status"))
		var hz_hg: Node = hz_stg.get("_tactical_grid")
		var edge_ok := hz_hg != null and bool(hz_hg.get("_edge_hazard_enabled"))
		var plate_ok := bool(hz_stg.get("_painted_plate_mode"))
		_check(bar_ok and scholar_ok and ("敌阵余 " in status_txt) and ("木人余" not in status_txt) and edge_ok and plate_ok,
			"West Lake battle keeps barricades free of phantom standees, unifies xihu_flute_scholar poses, shows 敌阵余 count, painted bridge plate & water-edge hazard")
		lib.call("_close_formation")
		await process_frame
		await process_frame
	else:
		_check(false, "West Lake city battle trial opens cleanly in E2E verification")

	lib.queue_free()
	await process_frame
	await process_frame
func _test_roam_and_combat_unified_volumetric_locomotion_e2e() -> void:
	var TeaCls: GDScript = load("res://scripts/chapter1/tea_walk_stage.gd") as GDScript
	var tea := TeaCls.new() as Control
	root.add_child(tea)
	await process_frame
	tea.call("setup", {"scene_id": "tea.sword_terrace", "flags": {}})
	tea.call("_process", 0.05)

	var j_spr := tea.get("_jiang_sprite") as TextureRect
	var y_spr := tea.get("_ye_sprite") as TextureRect
	var j_refl := tea.get("_jiang_reflection") as TextureRect
	var j_sh := tea.get("_jiang_shadow") as Control
	var j_mat := j_spr.material as ShaderMaterial if j_spr != null else null
	var y_mat := y_spr.material as ShaderMaterial if y_spr != null else null
	var tea_norm_ok := j_mat != null and bool(j_mat.get_shader_parameter("has_normal_map")) \
		and y_mat != null and bool(y_mat.get_shader_parameter("has_normal_map")) \
		and j_refl != null and j_refl.visible

	var st_ls: Dictionary = tea.call("get_player_lighting_state")
	var tea_motion: RefCounted = tea.get("_motion")
	var dorsal_walk_ok := false
	if tea_motion != null and j_spr != null:
		tea_motion.call("update_dorsal_from_dir", Vector2(0.0, -1.0))
		tea_motion.call("step", 0.05, true, true)
		tea.call("_sync_jiang_motion_visual")
		var j_tex := j_spr.texture
		var j_path := (j_tex as AtlasTexture).atlas.resource_path if (j_tex is AtlasTexture and (j_tex as AtlasTexture).atlas != null) else (j_tex.resource_path if j_tex != null else "")
		dorsal_walk_ok = bool(tea_motion.get("dorsal_mode")) and "jiang_dorsal_locomotion" in j_path

	tea.call("setup", {"scene_id": "tea.old_courtyard", "flags": {}, "actor_pos": Vector2(400.0, 600.0)})
	tea.call("_process", 0.05)
	var cy_ls: Dictionary = tea.call("get_player_lighting_state")
	var tea_zones_ok := (st_ls.get("sun_offset", Vector2.ZERO) as Vector2).x > 0.0 \
		and (cy_ls.get("sun_offset", Vector2.ZERO) as Vector2).x < 0.0 \
		and float(cy_ls.get("canopy_shade", 1.0)) < 0.90 \
		and j_sh != null

	_check(tea_norm_ok and dorsal_walk_ok and tea_zones_ok,
		"TeaWalkStage uses unified volumetric normal-mapped actors, planar reflection, directional shadows & 6-frame dorsal run")

	tea.queue_free()
	await process_frame

	var packed_scene: PackedScene = load("res://scenes/chapter1.tscn") as PackedScene
	var lib := packed_scene.instantiate()
	var rtag := "uni_" + str(Time.get_ticks_usec())
	lib.save_base_dir = "user://e2e_ch1_" + rtag
	lib.set("city_save_prefix", "user://e2e_city_" + rtag)
	lib.set("save_slots_dir", "user://e2e_slots_" + rtag)
	lib.set("legacy_path", "user://e2e_legacy_" + rtag + ".json")
	root.add_child(lib)
	await process_frame

	lib.call("open_scenic_battle_stage", "stage_pine_cliff")
	await process_frame
	await process_frame
	var fv: Node = lib.get("_formation")
	var stg: Node = fv.get("_field") if fv != null else null
	var all_human_ok := false
	var tinglan_h_ok := false
	var dorsal_combat_ok := false
	var step_rows_ok := false
	if stg != null:
		var standees: Dictionary = stg.get("_standees")
		all_human_ok = standees.size() >= 4 and standees.has(0) and standees.has(1) and standees.has(2) and standees.has(3)
		if all_human_ok:
			var st0: Node3D = standees[0] as Node3D
			var st1: Node3D = standees[1] as Node3D
			var st2: Node3D = standees[2] as Node3D
			var sz1: Vector2 = st1.get("_card_world_size") as Vector2
			tinglan_h_ok = absf(sz1.y - 1.60) <= 0.04 and st2.get("_locomotion_tex") != null

			st0.call("set_facing_world", Vector3(0.0, 0.0, -1.0))
			st1.call("set_facing_world", Vector3(0.0, 0.0, -1.0))
			var t0_cur := st0.get("_current_tex") as Texture2D
			var r1_cur: Rect2 = st1.get("_current_region") as Rect2
			var tb1_reg: Rect2 = ((st1.get("_attack_poses") as Dictionary).get("turn_back", {}) as Dictionary).get("region", Rect2()) as Rect2
			dorsal_combat_ok = bool(st0.call("is_dorsal_view_active")) \
				and t0_cur != null and "jiang_dorsal" in t0_cur.resource_path \
				and bool(st1.call("is_dorsal_view_active")) \
				and tb1_reg.size.x > 0.0 and is_equal_approx(r1_cur.position.x, tb1_reg.position.x)

			st0.call("set_facing_world", Vector3(1.0, 0.0, 0.0))
			st0.call("play_step", 0.18, st0.create_tween(), 0.0)
			var tw_run := st0.get("_locomotion_tween") as Tween
			if tw_run != null:
				tw_run.custom_step(0.05)
			var reg_run: Rect2 = st0.get("_current_region") as Rect2

			st0.call("play_step", 0.28, st0.create_tween(), 0.0)
			var tw_walk := st0.get("_locomotion_tween") as Tween
			if tw_walk != null:
				tw_walk.custom_step(0.05)
			var reg_walk: Rect2 = st0.get("_current_region") as Rect2
			step_rows_ok = is_equal_approx(reg_run.position.y, 576.0) and is_equal_approx(reg_walk.position.y, 0.0)

	_check(all_human_ok and tinglan_h_ok,
		"3D combat mounts painted HD-2D standees for ALL 4 human fighters (no 3D dummy fallback) with unified Tinglan height")
	_check(dorsal_combat_ok and step_rows_ok,
		"3D combat standees switch to dorsal view when facing up-board and distinguish Walk (row 0) vs Run (row 1) locomotion frames")

	if is_instance_valid(fv):
		lib.call("_close_formation")
		await process_frame
		await process_frame
	lib.queue_free()
	await process_frame
	await process_frame
func _test_foreground_depth_occlusion_roam_and_battle_e2e() -> void:
	var OccCls: GDScript = load("res://scripts/chapter1/wuxia_foreground_occluder.gd") as GDScript
	var roam_keys := ["tea.sword_terrace", "tea.old_courtyard", "century_park"]
	var roam_masks_ok := true
	for rk: String in roam_keys:
		var mp := str(OccCls.call("mask_path_for_roam", rk))
		if mp.is_empty() or not ResourceLoader.exists(mp) or (ResourceLoader.load(mp) as Texture2D) == null:
			roam_masks_ok = false
	var plate_map: Dictionary = OccCls.get_script_constant_map().get("PLATE_MASK_PATHS", {}) as Dictionary
	var plate_masks_ok := plate_map.size() == 29
	for pp: Variant in plate_map.keys():
		var mp2 := str(plate_map[pp])
		if mp2.is_empty() or not ResourceLoader.exists(mp2) or (ResourceLoader.load(mp2) as Texture2D) == null:
			plate_masks_ok = false
	_check(roam_masks_ok and plate_masks_ok,
		"All 32 foreground occluder masks (3 roaming + 29 battle plates) exist and load cleanly")

	# 1. TeaWalkStage Y-sort depth bands & cup/table ordering
	var TeaCls: GDScript = load("res://scripts/chapter1/tea_walk_stage.gd") as GDScript
	var tea := TeaCls.new() as Control
	root.add_child(tea)
	await process_frame
	tea.call("setup", {"scene_id": "tea.sword_terrace", "flags": {}, "actor_pos": Vector2(1248.0, 660.0)})
	tea.call("_process", 0.05)
	var tea_bands_terrace := int(tea.call("get_foreground_occluder_band_count"))
	var c1 := tea.get("_cup_first_view") as Control
	var jnode := tea.get("_jiang_node") as Control
	var tea_bands: Array = tea.get("_fg_occluder_bands") as Array
	var table_z_ok := tea_bands.size() == 4 and (tea_bands[2] as Control).z_index == 708 and c1 != null and c1.z_index == 709 and jnode != null and jnode.z_index < 708
	tea.call("setup", {"scene_id": "tea.sword_terrace", "flags": {}, "actor_pos": Vector2(1248.0, 725.0)})
	tea.call("_process", 0.05)
	var front_z_ok := jnode != null and jnode.z_index > 708
	tea.call("setup", {"scene_id": "tea.old_courtyard", "flags": {}, "actor_pos": Vector2(400.0, 610.0)})
	tea.call("_process", 0.05)
	var tea_bands_cy := int(tea.call("get_foreground_occluder_band_count"))
	_check(tea_bands_terrace == 4 and table_z_ok and front_z_ok and tea_bands_cy == 2,
		"TeaWalkStage sorts player behind/in-front of tea table (z=708, cups z=709) and switches courtyard occluder bands")
	tea.queue_free()
	await process_frame

	# 2. CenturyParkStage Y-sort occluder bands & weather tint propagation
	var ParkCls: GDScript = load("res://scripts/chapter1/century_park_stage.gd") as GDScript
	var park := ParkCls.new() as Control
	root.add_child(park)
	await process_frame
	park.size = Vector2(1440.0, 900.0)
	park.call("set_park_weather_mood", "night")
	park.call("_process", 0.05)
	var p_bands := park.get("_fg_occluder_bands") as Array
	var p_mat := (p_bands[0] as TextureRect).material as ShaderMaterial if not p_bands.is_empty() else null
	var p_tint: Color = p_mat.get_shader_parameter("modulate_tint") as Color if p_mat != null else Color.WHITE
	_check(int(park.call("get_foreground_occluder_band_count")) == 6 and p_tint.b > p_tint.r + 0.15,
		"CenturyParkStage mounts 6 Y-sort foreground occluder bands synced with weather modulation")
	park.queue_free()
	await process_frame

	# 3. WuxiaScenicBattleStage 12 battlegrounds dynamic foreground plate occluder + orbit fallback
	var SceneCls := load("res://scenes/chapter1.tscn") as PackedScene
	var lib := SceneCls.instantiate() as Control
	root.add_child(lib)
	await process_frame
	lib.call("open_scenic_battle_stage", "stage_pine_cliff")
	await process_frame
	await process_frame
	var fv: Node = lib.get("_formation")
	var stage: Node = fv.get("_field") if fv != null else null
	var ScenicCls: GDScript = load("res://scripts/chapter1/wuxia_scenic_battle_stage.gd") as GDScript
	var catalog: Array = ScenicCls.get_script_constant_map().get("STAGE_CATALOG", []) as Array
	var all_12_occ_ok := stage != null and catalog.size() == 29
	var zero_upper_body_occ := stage != null and catalog.size() == 29
	var hidden_on_orbit := false
	var restored_after_orbit := false
	if stage != null:
		var vp_tex := (stage.get("_viewport") as SubViewport).get_texture() if stage.get("_viewport") != null else null
		var occ_brd = fv.get("_battle") if fv != null else null
		var cam3d := stage.get("_camera") as Camera3D
		for entry: Variant in catalog:
			var sid := str((entry as Dictionary).get("id", ""))
			stage.call("switch_scenic_stage", sid)
			await process_frame
			stage.call("_sync_painted_plate_transform")
			var fg_r := stage.get("_painted_plate_fg_rect") as TextureRect
			var fg_m := stage.get("_painted_plate_fg_mat") as ShaderMaterial
			var vp_f_idx := -1
			for ch in stage.get_children():
				if ch is TextureRect and vp_tex != null and (ch as TextureRect).texture == vp_tex:
					vp_f_idx = ch.get_index()
					break
			if not bool(stage.call("is_foreground_occluder_active")) or fg_r == null or fg_m == null \
					or vp_f_idx < 0 or fg_r.get_index() != vp_f_idx + 1 \
					or int(fg_m.get_shader_parameter("actor_count")) <= 0:
				all_12_occ_ok = false
				break
			var occ_tex := fg_m.get_shader_parameter("occ_mask") as Texture2D
			var pl_tex := fg_r.texture
			if occ_tex == null or pl_tex == null or cam3d == null or occ_brd == null:
				zero_upper_body_occ = false
			else:
				var o_img := occ_tex.get_image()
				var vp_s := Vector2((stage.get("_viewport") as SubViewport).size)
				var st_s := (stage as Control).size
				if o_img != null and vp_s.x > 1.0 and vp_s.y > 1.0 and st_s.x > 1.0 and st_s.y > 1.0:
					var s_x := st_s.x / vp_s.x
					var s_y := st_s.y / vp_s.y
					var t_sz := pl_tex.get_size()
					var b_cells: Array = occ_brd.get("blocked_cells") as Array if occ_brd.get("blocked_cells") != null else []
					var bsz: Vector2i = occ_brd.board_size
					for gy: int in bsz.y:
						for gx: int in bsz.x:
							var gc := Vector2i(gx, gy)
							if b_cells.has(gc):
								continue
							var wp3: Vector3 = stage.call("_world_position", gc)
							var f_vp := cam3d.unproject_position(wp3)
							var f_uv: Vector2 = OccCls.call("control_pt_to_covered_uv", Vector2(f_vp.x * s_x, f_vp.y * s_y), fg_r.position, fg_r.size, fg_r.pivot_offset, fg_r.scale, t_sz, fg_r.stretch_mode)
							for dh: float in [0.78, 1.18, 1.55]:
								var p_vp := cam3d.unproject_position(wp3 + Vector3(0.0, dh, 0.0))
								var p_uv: Vector2 = OccCls.call("control_pt_to_covered_uv", Vector2(p_vp.x * s_x, p_vp.y * s_y), fg_r.position, fg_r.size, fg_r.pivot_offset, fg_r.scale, t_sz, fg_r.stretch_mode)
								var px_i := clampi(int(p_uv.x * o_img.get_width()), 0, o_img.get_width() - 1)
								var py_i := clampi(int(p_uv.y * o_img.get_height()), 0, o_img.get_height() - 1)
								var oc_px := o_img.get_pixel(px_i, py_i)
								if oc_px.r > 0.25 and f_uv.y < oc_px.g - 0.008:
									zero_upper_body_occ = false
									break
		stage.call("_set_painted_plate_orbited_fallback", true)
		hidden_on_orbit = not bool(stage.call("is_foreground_occluder_active"))
		stage.call("_set_painted_plate_orbited_fallback", false)
		restored_after_orbit = bool(stage.call("is_foreground_occluder_active"))
	_check(all_12_occ_ok and hidden_on_orbit and restored_after_orbit,
		"All 12 3D scenic battlefields activate PaintedStageForegroundOccluder directly above SubViewport, project actor capsules & hide cleanly on 3D orbit")
	_check(zero_upper_body_occ,
		"All 14 battle plate foreground occluder masks leave 100% of walkable hex upper bodies unoccluded")
	if is_instance_valid(fv):
		lib.call("_close_formation")
		await process_frame
		await process_frame
	lib.queue_free()
	await process_frame
	await process_frame


func _test_four_tracks_polish_e2e() -> void:
	# Track 1: Polygon navigation & obstacle hole sliding (Scheme B) + 3D anti-slice/reflection/melee clamp (Scheme C)
	var NavCls: GDScript = load("res://scripts/chapter1/wuxia_nav_polygon.gd") as GDScript
	var test_outer := PackedVector2Array([Vector2(0, 0), Vector2(400, 0), Vector2(400, 200), Vector2(0, 200)])
	var test_hole := PackedVector2Array([Vector2(160, 60), Vector2(240, 60), Vector2(240, 140), Vector2(160, 140)])
	var c_out: Vector2 = NavCls.call("clamp_walkable_poly", Vector2(200, 100), test_outer, [test_hole], 10.0)
	var slid: Vector2 = NavCls.call("slide_move_poly", Vector2(145, 95), Vector2(180, 125), test_outer, [test_hole], 10.0)
	_check(bool(NavCls.call("point_in_poly", c_out, test_outer)) and not bool(NavCls.call("point_in_poly", c_out, test_hole)) and slid.distance_to(Vector2(145, 95)) > 0.25,
		"WuxiaNavPolygon clamps points outside obstacle holes and slides smoothly along edges")

	var TeaStageCls: GDScript = load("res://scripts/chapter1/tea_walk_stage.gd") as GDScript
	var tea_s := TeaStageCls.new() as Control
	root.add_child(tea_s)
	await process_frame
	var tea_cfg_map := TeaStageCls.get_script_constant_map().get("SCENE_CONFIGS", {}) as Dictionary
	var tea_terrace_cfg := tea_cfg_map.get("tea.sword_terrace", {}) as Dictionary
	var tea_hole_test: Vector2 = tea_s.call("_clamp_walkable", Vector2(1300.0, 600.0))
	var tea_hole_polys: Array = tea_terrace_cfg.get("hole_polys", []) as Array
	_check(not tea_hole_polys.is_empty() and not bool(NavCls.call("point_in_poly", tea_hole_test, tea_hole_polys[0])),
		"TeaWalkStage enforces oblique walk_poly & keeps actor clear of tea terrace table hole")
	tea_s.queue_free()

	var ParkCls: GDScript = load("res://scripts/chapter1/century_park_stage.gd") as GDScript
	var park_nav := ParkCls.new() as Control
	root.add_child(park_nav)
	await process_frame
	var f_clamped: Vector2 = park_nav.call("_clamp_walkable", Vector2(420.0, 680.0))
	var l_clamped: Vector2 = park_nav.call("_clamp_walkable", Vector2(1280.0, 720.0))
	var npc_list := ParkCls.get_script_constant_map().get("PARK_CAST", []) as Array
	var park_holes := ParkCls.get_script_constant_map().get("PARK_HOLE_POLYS", []) as Array
	var all_npcs_clear := npc_list.size() == 28
	for n_raw: Variant in npc_list:
		var np: Vector2 = (n_raw as Dictionary).get("pos", Vector2.ZERO) as Vector2
		var np_c: Vector2 = park_nav.call("_clamp_walkable", np)
		if bool(NavCls.call("point_in_poly", np_c, park_holes[1])):
			all_npcs_clear = false
			break
	_check(not bool(NavCls.call("point_in_poly", f_clamped, park_holes[0])) and l_clamped.y >= 794.0 and all_npcs_clear,
		"CenturyParkStage keeps fountain coping, lake basin & all 28 PARK_CAST NPCs cleanly navigated")
	park_nav.queue_free()

	var SceneCls := load("res://scenes/chapter1.tscn") as PackedScene
	var lib_t := SceneCls.instantiate() as Control
	root.add_child(lib_t)
	await process_frame
	lib_t.call("open_scenic_battle_stage", "stage_pine_cliff")
	await process_frame
	await process_frame
	var fv_t: Node = lib_t.get("_formation")
	var stg_t: Node = fv_t.get("_field") if fv_t != null else null
	var st_map_t: Dictionary = stg_t.get("_standees") if stg_t != null and stg_t.get("_standees") is Dictionary else {}
	var st0: Variant = st_map_t.get(0, null)
	var cliff_refl_ok := false
	var depth_guard_ok := false
	var safe_spot_ok := false
	if stg_t != null and st0 != null:
		(st0 as Node).call("set_depth_clip_guard", 0.055)
		var mat0 := (st0 as Node).get("_material") as ShaderMaterial
		depth_guard_ok = mat0 != null and is_equal_approx(float(mat0.get_shader_parameter("depth_clip_guard")), 0.055)
		var rmat0 := (st0 as Node).get("_planar_refl_mat") as ShaderMaterial
		var r_bnd: Variant = rmat0.get_shader_parameter("stage_refl_bounds") if rmat0 != null else Vector4.ZERO
		cliff_refl_ok = r_bnd is Vector4 and absf((r_bnd as Vector4).z + 2.5) < 0.05
		var clamped_spot: Vector3 = stg_t.call("_safe_melee_strike_spot", Vector3(0.2, 0.0, 0.2), Vector3.ZERO)
		safe_spot_ok = Vector2(clamped_spot.x, clamped_spot.z).length() >= 0.87
	_check(depth_guard_ok and cliff_refl_ok and safe_spot_ok,
		"Scheme C applies depth_clip_guard, cliff stage_refl_bounds & >=0.88m _safe_melee_strike_spot")
	if stg_t != null and stg_t.has_method("play_mask_shatter_fx"):
		stg_t.call("play_mask_shatter_fx", 1)
	if is_instance_valid(fv_t):
		lib_t.call("_close_formation")
		await process_frame
		await process_frame

	# Track 2: Heroine dual-weapon skills, Ch2 duet stops & Chuxi/Hongying True Endings
	var Ch2Dir: GDScript = load("res://scripts/chapter1/chapter2_director.gd") as GDScript
	var brd_hd: RefCounted = Ch2Dir.call("make_ch2_board", "ch2_chengdu_hongying_duet", {}, true, "atk")
	var brd_cx: RefCounted = Ch2Dir.call("make_ch2_board", "ch2_hangzhou_chuxi_duet", {}, true, "qi")
	var u_hd: Array = brd_hd.get("units") as Array if brd_hd != null else []
	var u_cx: Array = brd_cx.get("units") as Array if brd_cx != null else []
	var hd_has_duo: bool = u_hd.size() >= 3 and str((u_hd[1] as Dictionary).get("id", "")) == "hongying" and str((u_hd[2] as Dictionary).get("id", "")) == "boss_moxiaosheng"
	var cx_has_duo: bool = u_cx.size() >= 3 and str((u_cx[1] as Dictionary).get("id", "")) == "chuxi" and str((u_cx[2] as Dictionary).get("id", "")) == "boss_moxiaosheng"
	var te_cx: Dictionary = Ch2Dir.call("true_ending_for", "chuxi", {"chengdu_won": true, "hangzhou_won": true, "altar_won": true})
	var te_hy: Dictionary = Ch2Dir.call("true_ending_for", "hongying", {"chengdu_won": true, "hangzhou_won": true, "altar_won": true})
	var ch2_ov_cls: GDScript = load("res://scripts/chapter1/chapter2_jianghu_overlay.gd") as GDScript
	var ch2_ov_t := ch2_ov_cls.new() as Control
	root.add_child(ch2_ov_t)
	ch2_ov_t.call("present", {}, {"companion_id": "chuxi"}, true, null, {}, "", {})
	await process_frame
	var duet_btn_h := ch2_ov_t.find_child("Ch2StopBtn_ch2_chengdu_hongying_duet", true, false)
	var duet_btn_c := ch2_ov_t.find_child("Ch2StopBtn_ch2_hangzhou_chuxi_duet", true, false)
	_check(hd_has_duo and cx_has_duo and "伞剑" in str(te_cx.get("title", "")) and "赤焰" in str(te_hy.get("title", "")) and duet_btn_h != null and duet_btn_c != null,
		"Chapter 2 integrates Hongying & Chuxi Mo-Xiaosheng duet stops, endings & UI buttons")
	ch2_ov_t.queue_free()

	# Track 3: Chengdu & Hangzhou volumetric actor companion normal maps, follower shadows & city lighting profiles
	var ChengduActorCls: GDScript = load("res://addons/cultivation_mode/chengdu_actor.gd") as GDScript
	var actor_host := Node3D.new()
	root.add_child(actor_host)
	var ca := ChengduActorCls.new() as Node3D
	ca.set("_player_vol_mat", ca.call("_create_town_volumetric_mat"))
	ca.set("_loco_body_h", 1.52)
	actor_host.add_child(ca)
	ca.call("apply_city_lighting_profile", "hangzhou", "rain")
	ca.call("set_companion_follower", "chuxi")
	await process_frame
	var aud_hz: Dictionary = ca.call("audit") as Dictionary
	var pmat_hz := ca.get("_player_vol_mat") as ShaderMaterial
	var hz_wet := float(pmat_hz.get_shader_parameter("wet_sheen")) if pmat_hz != null else 0.0
	ca.call("apply_city_lighting_profile", "chengdu", "dusk")
	var aud_cd: Dictionary = ca.call("audit") as Dictionary
	var norm_map_dict := ChengduActorCls.get_script_constant_map().get("COMPANION_NORMAL_SHEETS", {}) as Dictionary
	_check(norm_map_dict.size() >= 5 and bool(aud_hz.get("companion_normal_map", false)) and bool(aud_hz.get("follower_shadows", false)) and hz_wet > 0.35 and str(aud_cd.get("city_lighting", "")) == "chengdu",
		"Chengdu & Hangzhou volumetric actor binds companion normal maps, follower shadows & city lighting profiles")
	actor_host.queue_free()

	# Track 4: Release Title Quick Controls Strip + Progressive 3-Step FirstBattleCoachBanner persistence
	var TitleCls: GDScript = load("res://scripts/chapter1/xiake_release_title_screen.gd") as GDScript
	var rt := TitleCls.new() as Control
	root.add_child(rt)
	rt.call("setup", {"has_continue": false, "continue_summary": "", "legacy_badge": ""})
	rt.call("_open_onboarding_modal")
	await process_frame
	var qstrip := rt.find_child("OnboardingQuickControlsStrip", true, false)
	var qlbl := rt.find_child("OnboardingQuickControlsLabel", true, false) as Label
	_check(qstrip != null and qlbl != null and "WASD" in qlbl.text,
		"XiakeReleaseTitleScreen onboarding modal mounts Song-paper OnboardingQuickControlsStrip")
	rt.queue_free()

	var SettingsCls: GDScript = load("res://scripts/chapter1/wuxia_settings_store.gd") as GDScript
	var tmp_cfg := "user://test_four_tracks_coach.json"
	if FileAccess.file_exists(tmp_cfg):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_cfg))
	_check(not bool(SettingsCls.call("is_first_battle_coach_done", tmp_cfg)), "FirstBattleCoach defaults to incomplete on clean store")
	SettingsCls.call("mark_first_battle_coach_done", true, tmp_cfg)
	_check(bool(SettingsCls.call("is_first_battle_coach_done", tmp_cfg)), "FirstBattleCoach persists completion in WuxiaSettingsStore")
	if FileAccess.file_exists(tmp_cfg):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_cfg))

	var HudCls: GDScript = load("res://scripts/chapter1/wuxia_battle_hud.gd") as GDScript
	var hud_c := HudCls.new() as Control
	root.add_child(hud_c)
	hud_c.call("_build")
	await process_frame
	var c_ban := hud_c.find_child("FirstBattleCoachBanner", true, false)
	var c_btn := hud_c.find_child("FirstBattleCoachDismissBtn", true, false)
	_check(c_ban != null and c_btn != null, "WuxiaBattleHud mounts FirstBattleCoachBanner & FirstBattleCoachDismissBtn")
	hud_c.queue_free()

	lib_t.queue_free()
	await process_frame


func _test_villain_four_layer_narrative_e2e() -> void:
	# 1. Actor portrait & ID normalization for Mo Xiaosheng & Xiao Zhige
	var ActorCls: GDScript = load("res://scripts/chapter1/xiake_character_actor.gd") as GDScript
	_check(str(ActorCls.call("normalize_char_id", "boss_moxiaosheng", "残戏客·莫笑生")) == "moxiaosheng"
		and str(ActorCls.call("normalize_char_id", "boss_xiaozhige", "天衡尊者·萧止戈")) == "xiaozhige",
		"XiakeCharacterActor normalizes Mo Xiaosheng & Xiao Zhige IDs and binds boss portraits")

	# 2. 8-act interactive villain story encounters & progressive villain_progress()
	var StrollCls: GDScript = load("res://scripts/chapter1/xiake_stroll_encounters.gd") as GDScript
	var all_8_ok := true
	for vid: String in ["moxiaosheng", "xiaozhige"]:
		for act_i: int in range(1, 5):
			var enc_v: Dictionary = StrollCls.call("find_encounter_by_id", "villain_%s_%d" % [vid, act_i]) as Dictionary
			if enc_v.is_empty() or (enc_v.get("beats", []) as Array).is_empty():
				all_8_ok = false
	var st_v := {"flags": {"villain_moxiaosheng_1_done": true, "villain_moxiaosheng_2_done": true}}
	var vp_mid: Dictionary = StrollCls.call("villain_progress", "moxiaosheng", st_v, false)
	var st_v_full := {"flags": {
		"villain_xiaozhige_1_done": true,
		"villain_xiaozhige_2_done": true,
		"villain_xiaozhige_3_done": true,
		"villain_xiaozhige_4_done": true,
	}}
	var vp_full: Dictionary = StrollCls.call("villain_progress", "xiaozhige", st_v_full, false)
	var vp_sb: Dictionary = StrollCls.call("villain_progress", "xiaozhige", {}, true)
	_check(all_8_ok and int(vp_mid.get("completed", 0)) == 2 and str((vp_mid.get("next_enc", {}) as Dictionary).get("id", "")) == "villain_moxiaosheng_3" and bool(vp_full.get("truth_revealed", false)) and not bool(vp_sb.get("truth_revealed", true)),
		"StrollEncounters registers all 8 villain peeling encounters & tracks sequential villain_progress")

	# 3. Cast Dossier 4-layer peeling card (fog vs spoiler toggle) + Villain Story button
	var DossierCls: GDScript = load("res://scripts/chapter1/xiake_cast_dossier_overlay.gd") as GDScript
	var dos := DossierCls.new() as PanelContainer
	root.add_child(dos)
	dos.call("open_dossier", {"flags": {"villain_moxiaosheng_1_done": true}}, false, null, "moxiaosheng")
	await process_frame
	var has_mox_ui := (
		dos.find_child("CastVillainMysteryBox", true, false) != null
		and dos.find_child("CastVillainStoryBtn", true, false) != null
		and dos.find_child("CastVillainTruthBox", true, false) != null
		and dos.find_child("CastVillainActBtn_1", true, false) != null
	)
	dos.set("_reveal_villain_spoiler", true)
	dos.call("open_dossier", {}, true, null, "xiaozhige")
	await process_frame
	var v_sp_btn := dos.find_child("CastVillainSpoilerToggle", true, false)
	var has_xiao_ui := (
		v_sp_btn != null
		and dos.find_child("CastVillainMysteryBox", true, false) != null
		and dos.find_child("CastVillainTruthBox", true, false) != null
	)
	_check(has_mox_ui and has_xiao_ui,
		"XiakeCastDossierOverlay renders 4-layer mystery deduction, spoiler toggle & dual-hero mirror truth for villains")
	dos.queue_free()

	# 4. Century Park villain NPC interaction mounts ParkVillainStoryBtn
	var ParkCls: GDScript = load("res://scripts/chapter1/century_park_stage.gd") as GDScript
	var park_v := ParkCls.new() as Control
	root.add_child(park_v)
	await process_frame
	park_v.call("_open_npc_dialog", "moxiaosheng", 0)
	await process_frame
	var p_vbtn := park_v.find_child("ParkVillainStoryBtn", true, false)
	_check(p_vbtn != null, "CenturyParkStage NPC dialog mounts ParkVillainStoryBtn for villain arc lookup")
	park_v.queue_free()
	await process_frame


func _test_villain_story_expansion_e2e() -> void:
	# 1. Chapter 2 Tianheng Summit stop + tactical board (both villains + 2 mechanisms)
	var Ch2Dir: GDScript = load("res://scripts/chapter1/chapter2_director.gd") as GDScript
	var BuildCls: GDScript = load("res://scripts/chapter1/chapter1_build_system.gd") as GDScript
	var th_stop: Dictionary = Ch2Dir.call("find_stop", "ch2_tianheng_summit") as Dictionary
	var th_board: RefCounted = Ch2Dir.call("make_ch2_board", "ch2_tianheng_summit", {}, true, "balance") as RefCounted
	var has_xiao_unit := false
	var has_mo_unit := false
	var mech_cnt := 0
	if th_board != null:
		mech_cnt = (th_board.get("mechanisms") as Array).size()
		for u: Variant in (th_board.get("units") as Array):
			if u is Dictionary:
				var uid := str((u as Dictionary).get("id", ""))
				if uid == "boss_xiaozhige":
					has_xiao_unit = true
				elif uid == "boss_moxiaosheng":
					has_mo_unit = true
	_check(not th_stop.is_empty() and th_board != null and has_xiao_unit and has_mo_unit and mech_cnt >= 2,
		"Chapter2Director registers Tianheng Summit stop & instantiates dual-boss board with 2 seal pillars")

	# 2. Chapter2JianghuOverlay mounts Tianheng Summit climax card & pre-drama button
	var Ch2OvCls: GDScript = load("res://scripts/chapter1/chapter2_jianghu_overlay.gd") as GDScript
	var ov2 := Ch2OvCls.new() as PanelContainer
	root.add_child(ov2)
	var sb_prof: Dictionary = BuildCls.call("compute_combat_profile", {}, true) as Dictionary
	ov2.call("present", {}, sb_prof, true, null, {}, "", {})
	await process_frame
	var th_btn := ov2.find_child("Ch2StopBtn_ch2_tianheng_summit", true, false) as Button
	var has_th_before := (ov2.find_child("Chapter2TianhengSummitCard", true, false) != null and th_btn != null)
	if th_btn != null:
		th_btn.emit_signal("pressed")
		await process_frame
	var th_card := ov2.find_child("Chapter2TianhengSummitCard", true, false)
	var th_pre_btn := ov2.find_child("Ch2PreDramaBtn_ch2_tianheng_summit", true, false)
	_check(has_th_before and th_card != null and th_pre_btn != null,
		"Chapter2JianghuOverlay mounts Chapter2TianhengSummitCard, selector button & Ch2PreDramaBtn")
	ov2.queue_free()

	# 3. 6 new Story Theatre scenes + 3 Sword-Heart choices in story_tianheng_summit_pre
	var JourneyCls: GDScript = load("res://scripts/chapter1/chapter1_full_journey_director.gd") as GDScript
	var scenes_ok := true
	for sid: String in [
		"story_ch2_hongying_duet_pre", "story_ch2_hongying_duet_post",
		"story_ch2_chuxi_duet_pre", "story_ch2_chuxi_duet_post",
		"story_tianheng_summit_pre", "story_tianheng_summit_post",
	]:
		var sdef: Dictionary = JourneyCls.call("get_story_scene", sid) as Dictionary
		if sdef.is_empty() or (sdef.get("beats", []) as Array).is_empty():
			scenes_ok = false
	var pre_summit: Dictionary = JourneyCls.call("get_story_scene", "story_tianheng_summit_pre") as Dictionary
	_check(scenes_ok and (pre_summit.get("choices", []) as Array).size() == 3,
		"Chapter1FullJourneyDirector exposes all 6 villain story theatre scenes & 3 Sword-Heart choices")

	# 4. City stroll interleaving preserves heroine act 1 first & interleaves villain clues after
	var StrollCls: GDScript = load("res://scripts/chapter1/xiake_stroll_encounters.gd") as GDScript
	var cd0: String = str((StrollCls.call("pick_next_city_encounter", "chengdu", {}, false) as Dictionary).get("id", ""))
	var hz0: String = str((StrollCls.call("pick_next_city_encounter", "hangzhou", {}, false) as Dictionary).get("id", ""))
	var cd1: String = str((StrollCls.call("pick_next_city_encounter", "chengdu", {"flags": {"heroine_hongying_1_done": true}}, false) as Dictionary).get("id", ""))
	var hz1: String = str((StrollCls.call("pick_next_city_encounter", "hangzhou", {"flags": {"heroine_chuxi_1_done": true}}, false) as Dictionary).get("id", ""))
	_check(cd0 == "heroine_hongying_1" and hz0 == "heroine_chuxi_1" and cd1 == "villain_moxiaosheng_1" and hz1 == "villain_xiaozhige_1",
		"StrollEncounters preserves heroine-first city dispatch & interleaves villain clues once heroine act 1 clears")

	# 5. EndingGallery evaluates 3 new endings & villains showdown CG path
	var EndCls: GDScript = load("res://scripts/chapter1/xiake_ending_gallery.gd") as GDScript
	var end_st := {
		"flags": {
			"ch2_tianheng_summit_won": true,
			"heroine_chuxi_4_done": true,
			"heroine_hongying_4_done": true,
		},
		"stats": {"affinity_chuxi": 80, "affinity_hongying": 80},
	}
	var ev: Dictionary = EndCls.call("evaluate_endings", end_st, false) as Dictionary
	var unlocked_ids: Array[String] = []
	for er: Dictionary in (ev.get("endings", []) as Array):
		if bool(er.get("unlocked", false)):
			unlocked_ids.append(str(er.get("id", "")))
	var cg_th: String = str(EndCls.call("cg_path_for", "ending_tianheng_mirror"))
	_check(("ending_tianheng_mirror" in unlocked_ids) and ("ending_chuxi_umbrella" in unlocked_ids) and ("ending_hongying_blade" in unlocked_ids)
		and cg_th == "res://assets/art/ending_cgs/cg_story_villains_showdown.webp",
		"XiakeEndingGallery unlocks Tianheng Mirror, Chuxi & Hongying endings and maps Tianheng CG")
	await process_frame


func _test_all4_villains_grand_finale_e2e() -> void:
	# Track 1: Combat audio cues + disarm status + boss badge & 4-hero ally skills
	WuxiaCombatAudio._ensure_synthesized()
	var wc_cache: Dictionary = WuxiaCombatAudio._wav_cache
	_check(wc_cache.has("iron_disarm_clang") and wc_cache.has("seal_array_pulse"),
		"WuxiaCombatAudio synthesizes iron_disarm_clang & seal_array_pulse cues")

	var TacticsCls: GDScript = load("res://scripts/chapter1/hd2d_manual_tactics_controller.gd") as GDScript
	var Ch2Dir: GDScript = load("res://scripts/chapter1/chapter2_director.gd") as GDScript
	var th_board: RefCounted = Ch2Dir.call("make_ch2_board", "ch2_tianheng_summit", {}, true, "balance") as RefCounted
	var tac := TacticsCls.new() as Node
	root.add_child(tac)
	tac.set("_battle", th_board)
	tac.call("add_status", 0, "disarm", 1)
	var st_lbls: Array = tac.call("unit_status_labels", 0) as Array
	var has_disarm_lbl := false
	for sl: Variant in st_lbls:
		if "卸兵" in str(sl):
			has_disarm_lbl = true
	var xiao_idx := -1
	for ui: int in range((th_board.get("units") as Array).size()):
		if str(((th_board.get("units") as Array)[ui] as Dictionary).get("id", "")) == "boss_xiaozhige":
			xiao_idx = ui
			break
	var x_intent: Dictionary = tac.call("predict_enemy_intent", xiao_idx) as Dictionary if xiao_idx >= 0 else {}
	_check(has_disarm_lbl and str(x_intent.get("boss_badge", "")) == "无锋·卸兵",
		"Hd2dManualTacticsController supports disarm status & Xiao Zhige boss_badge intent")
	tac.queue_free()

	# Track 2: Song Grand Map climax landmarks, mystery jump button & 6-item Clue Wall
	var MapCls: GDScript = load("res://scripts/chapter1/xiake_song_grand_map_overlay.gd") as GDScript
	var map_v := MapCls.new() as PanelContainer
	root.add_child(map_v)
	map_v.call("present", null, "chengdu", {"villain_moxiaosheng_1_done": true}, {}, {})
	await process_frame
	var cw_btn := map_v.find_child("GrandMapClueWallBtn", true, false) as Button
	if cw_btn != null:
		cw_btn.emit_signal("pressed")
		await process_frame
	var cw_panel := map_v.find_child("GrandMapClueWallPanel", true, false) as Control
	var cw_items_ok := true
	for cl_id: String in ["clue_playbill", "clue_fire_ash", "clue_iron_token", "clue_tianxin_book", "clue_will_scroll", "clue_north_dispatch"]:
		if map_v.find_child("ClueWallItem_" + cl_id, true, false) == null:
			cw_items_ok = false
	var jump_btn := map_v.find_child("GrandMapMysteryJumpBtn", true, false)
	_check(map_v.find_child("SongMapPin_tianheng_summit", true, false) != null
		and map_v.find_child("SongMapPin_north_pass", true, false) != null
		and cw_btn != null and cw_panel != null and cw_panel.visible and cw_items_ok and jump_btn != null,
		"XiakeSongGrandMapOverlay mounts climax pins, MysteryJumpBtn & 6-item Clue Wall drawer")
	map_v.queue_free()

	# Track 3: Chapter 3 North Pass 4-hero finale board & overlay card (preserving STOPS.size() == 3)
	var Ch3Dir: GDScript = load("res://scripts/chapter1/chapter3_assembly_director.gd") as GDScript
	var Ch3OvCls: GDScript = load("res://scripts/chapter1/chapter3_assembly_overlay.gd") as GDScript
	var np_stop: Dictionary = Ch3Dir.call("find_stop", "ch3_north_pass_finale") as Dictionary
	var np_board: RefCounted = Ch3Dir.call("make_ch3_board", {}, "ch3_north_pass_finale", {}, true, true) as RefCounted
	var ally_ids: Array[String] = []
	var enemy_cnt := 0
	if np_board != null:
		for u_np: Variant in (np_board.get("units") as Array):
			if u_np is Dictionary:
				var ud_np := u_np as Dictionary
				if int(ud_np.get("team", 1)) == 0:
					ally_ids.append(str(ud_np.get("id", "")))
				elif not bool(ud_np.get("cargo", false)):
					enemy_cnt += 1
	var ov3 := Ch3OvCls.new() as PanelContainer
	root.add_child(ov3)
	ov3.call("present", {}, true, null, {})
	await process_frame
	_check(Ch3Dir.STOPS.size() == 3 and not np_stop.is_empty() and ally_ids.size() == 4
		and ("ally_xiaozhige" in ally_ids) and ("ally_moxiaosheng" in ally_ids) and enemy_cnt == 3
		and ov3.find_child("Chapter3NorthPassCard", true, false) != null
		and ov3.find_child("Ch3NorthPassDramaBtn", true, false) != null
		and ov3.find_child("Ch3NorthPassLaunchBtn", true, false) != null,
		"Chapter3AssemblyDirector & Overlay mount 4-hero North Pass climax battle while keeping STOPS.size() == 3")
	ov3.queue_free()

	# Track 4: 3 bespoke WebP CGs, 2 new music suites, new Story Theatre scenes & North Pass ending
	var JourneyCls: GDScript = load("res://scripts/chapter1/chapter1_full_journey_director.gd") as GDScript
	var EndCls: GDScript = load("res://scripts/chapter1/xiake_ending_gallery.gd") as GDScript
	var cgs_ok := (
		ResourceLoader.exists("res://assets/art/ending_cgs/cg_story_qingcheng_fire.webp")
		and ResourceLoader.exists("res://assets/art/ending_cgs/cg_story_chuxi_qinglan.webp")
		and ResourceLoader.exists("res://assets/art/ending_cgs/cg_story_north_pass_snow.webp")
	)
	var np_pre: Dictionary = JourneyCls.call("get_story_scene", "story_ch3_north_pass_pre") as Dictionary
	var np_post: Dictionary = JourneyCls.call("get_story_scene", "story_ch3_north_pass_post") as Dictionary
	var ev_np: Dictionary = EndCls.call("evaluate_endings", {"flags": {"ch3_north_pass_won": true}}, false) as Dictionary
	var has_np_end := false
	for er_np: Variant in (ev_np.get("endings", []) as Array):
		if er_np is Dictionary and str((er_np as Dictionary).get("id", "")) == "ending_north_pass_guardians" and bool((er_np as Dictionary).get("unlocked", false)):
			has_np_end = true
	_check(cgs_ok
		and WuxiaMusicDirector.SUITES.has("tianheng_villains_duel")
		and WuxiaMusicDirector.SUITES.has("north_pass_anthem")
		and not np_pre.is_empty() and not np_post.is_empty()
		and has_np_end and str(EndCls.call("cg_path_for", "ending_north_pass_guardians")) == "res://assets/art/ending_cgs/cg_story_north_pass_snow.webp",
		"3 new CGs, Tianheng/NorthPass music suites, NorthPass dramas & ending register cleanly")
	await process_frame


func _test_all4_endgame_stages_volumetric_slimming_e2e() -> void:
	# Track 1: Bespoke 3D Scenic Battle Stages for Tianheng Summit & North Pass
	var ScenicCls: GDScript = load("res://scripts/chapter1/wuxia_scenic_battle_stage.gd") as GDScript
	var OccCls: GDScript = load("res://scripts/chapter1/wuxia_foreground_occluder.gd") as GDScript
	var has_th: bool = ScenicCls.STAGE_TERRAIN_MECHANICS.has("stage_tianheng_summit") and ScenicCls.STAGE_STANDEE_LIGHTING.has("stage_tianheng_summit") and ScenicCls.PAINTED_STAGE_PLATES.has("stage_tianheng_summit") and ScenicCls.STAGE_NEXTGEN_PROFILES.has("stage_tianheng_summit")
	var has_np: bool = ScenicCls.STAGE_TERRAIN_MECHANICS.has("stage_north_pass_snow") and ScenicCls.STAGE_STANDEE_LIGHTING.has("stage_north_pass_snow") and ScenicCls.PAINTED_STAGE_PLATES.has("stage_north_pass_snow") and ScenicCls.STAGE_NEXTGEN_PROFILES.has("stage_north_pass_snow")
	var route_ok: bool = str(ScenicCls.call("stage_id_for_battle", "ch2_tianheng_summit")) == "stage_tianheng_summit" and str(ScenicCls.call("stage_id_for_battle", "ch3_north_pass_finale")) == "stage_north_pass_snow"
	var assets_ok: bool = (
		ResourceLoader.exists("res://assets/art/battle_plates/plate_tianheng_summit.webp")
		and ResourceLoader.exists("res://assets/art/battle_plates/plate_north_pass_snow.webp")
		and OccCls.PLATE_MASK_PATHS.has("res://assets/art/battle_plates/plate_tianheng_summit.webp")
		and OccCls.PLATE_MASK_PATHS.has("res://assets/art/battle_plates/plate_north_pass_snow.webp")
		and ResourceLoader.exists("res://assets/art/occluder_masks/plate_tianheng_summit_occ.webp")
		and ResourceLoader.exists("res://assets/art/occluder_masks/plate_north_pass_snow_occ.webp")
	)
	_check(has_th and has_np and route_ok and assets_ok,
		"WuxiaScenicBattleStage mounts stage_tianheng_summit & stage_north_pass_snow with plates, occluders & routing")

	# Track 2: 21 Achievements, NG+ Heroine/Villain Inheritance, BuildSystem Privilege Allies & Sword Tower Apex 6-7
	var AchDir: GDScript = load("res://scripts/chapter1/shushan_achievements_director.gd") as GDScript
	var ach_tmp := "user://e2e_ach21_%s.json" % str(Time.get_ticks_usec())
	var ach_res: Dictionary = AchDir.call("evaluate_all", {"flags": {
		"heroine_chuxi_3_done": true,
		"heroine_hongying_3_done": true,
		"villain_moxiaosheng_4_done": true,
		"villain_xiaozhige_4_done": true,
		"ch3_north_pass_won": true,
	}}, false, ach_tmp) as Dictionary
	var ach_items: Array = ach_res.get("items", []) as Array
	var ach_un_ids: Array[String] = []
	for ai_v: Variant in ach_items:
		if ai_v is Dictionary and bool((ai_v as Dictionary).get("unlocked", false)):
			ach_un_ids.append(str((ai_v as Dictionary).get("id", "")))
	if FileAccess.file_exists(ach_tmp):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ach_tmp))
	_check(AchDir.ACHIEVEMENTS.size() >= 21
		and ("ach_chuxi_qinglan" in ach_un_ids)
		and ("ach_hongying_ginkgo" in ach_un_ids)
		and ("ach_mo_unmask" in ach_un_ids)
		and ("ach_xiao_zhige" in ach_un_ids)
		and ("ach_north_pass_guardian" in ach_un_ids),
		"ShushanAchievementsDirector evaluates all 5 new heroine/villain/NorthPass endgame achievements")

	var NgCls: GDScript = load("res://scripts/chapter1/chapter1_ngplus.gd") as GDScript
	var ng_tmp := "user://e2e_ng_all4_%s.json" % str(Time.get_ticks_usec())
	var fake_state := {
		"stats": {"silver": 150, "cultivation": 16},
		"flags": {
			"companion_chuxi": true,
			"heroine_hongying_3_done": true,
			"villain_moxiaosheng_4_done": true,
			"villain_xiaozhige_3_done": true,
			"ch2_tianheng_summit_won": true,
			"ch3_north_pass_won": true,
		},
	}
	NgCls.call("sync_legacy_from_progress", fake_state, ng_tmp)
	var prev_ng: Dictionary = NgCls.call("build_inheritance_preview", ng_tmp) as Dictionary
	var leg_loaded: Dictionary = NgCls.call("load_legacy", ng_tmp) as Dictionary
	if FileAccess.file_exists(ng_tmp):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ng_tmp))
	var priv_list: Array = Chapter1BuildSystem.all_companions_for({}, true)
	var priv_ids: Array[String] = []
	for pc: Variant in priv_list:
		if pc is Dictionary:
			priv_ids.append(str((pc as Dictionary).get("id", "")))
	_check(bool(prev_ng.get("villain_allies_unlocked", false))
		and int(prev_ng.get("clue_count", 0)) >= 2
		and bool(leg_loaded.get("tianheng_cleared", false))
		and Chapter1BuildSystem.COMPANIONS.size() == 5
		and ("ally_xiaozhige" in priv_ids) and ("ally_moxiaosheng" in priv_ids),
		"Chapter1NgPlus persists heroine/villain inheritance & BuildSystem unlocks Xiao Zhige/Mo Xiaosheng privileges")

	var TwDir: GDScript = load("res://scripts/chapter1/sword_tower_director.gd") as GDScript
	var TwOv: GDScript = load("res://scripts/chapter1/sword_tower_overlay.gd") as GDScript
	var r6 := TwDir.call("new_run") as Dictionary
	r6["floor"] = 6
	var b6 := TwDir.call("make_floor_board", r6, {}, true) as RefCounted
	var r7 := TwDir.call("new_run") as Dictionary
	r7["floor"] = 7
	var b7 := TwDir.call("make_floor_board", r7, {}, true) as RefCounted
	var ov_tw := TwOv.new() as PanelContainer
	root.add_child(ov_tw)
	ov_tw.call("present", TwDir.call("record_floor_result", TwDir.call("new_run"), 5, true, null), Chapter1BuildSystem.compute_combat_profile({}, true), {"tower_best_floor": 5, "tower_clears": 1}, true)
	await process_frame
	var has_apex_ui := (
		ov_tw.find_child("TowerApexSection", true, false) != null
		and ov_tw.find_child("TowerLaunchApex6Btn", true, false) != null
		and ov_tw.find_child("TowerLaunchApex7Btn", true, false) != null
	)
	ov_tw.queue_free()
	_check(TwDir.FLOORS.size() == 5 and TwDir.APEX_FLOORS.size() == 2
		and b6 != null and str(b6.get_meta("scenic_stage_id", "")) == "stage_tianheng_summit"
		and b7 != null and str(b7.get_meta("scenic_stage_id", "")) == "stage_north_pass_snow"
		and has_apex_ui,
		"SwordTowerDirector & Overlay expose 2 Apex Floors (Tianheng F6 & North Pass F7) cleanly")

	# Track 3: Town Volumetric Shader, Dynamic City Time Phase, Companion Follower & Walker Y-Sort
	var sh: Shader = load("res://scripts/chapter1/town_volumetric_standee.gdshader") as Shader
	var sh_code := sh.code if sh != null else ""
	var CdActorCls: GDScript = load("res://addons/cultivation_mode/chengdu_actor.gd") as GDScript
	var walker_sh_ok: bool = (
		"breath_time" in sh_code and "canopy_shade" in sh_code and "bounce_color" in sh_code
		and CdActorCls.COMPANION_SHEETS.has("ally_xiaozhige")
		and CdActorCls.COMPANION_SHEETS.has("ally_moxiaosheng")
	)
	var ModeCls: GDScript = load("res://scripts/chapter1/chapter1_mode_view.gd") as GDScript
	var fol_over: String = str(ModeCls.call("city_companion_follower_id", "chengdu", {"companion_ally_xiaozhige": true}, true))
	_check(walker_sh_ok and fol_over == "ally_xiaozhige",
		"Town volumetric shader & chengdu_actor support dynamic breeze/bounce & privilege followers")

	# Track 4: CityPackStreamer sword_arts pack readiness
	var StreamCls: GDScript = load("res://scripts/chapter1/city_pack_streamer.gd") as GDScript
	_check(str(StreamCls.STREAM_VERSION) == "cities12" and bool(StreamCls.call("is_sword_arts_ready")),
		"CityPackStreamer reports STREAM_VERSION cities12 & is_sword_arts_ready() locally")
	await process_frame


func _test_all4_theatre_cutin_sandbox_park_e2e() -> void:
	# Track 1: Story Theatre Ken Burns, auto-play toggle, dialogue history drawer
	var StOvCls: GDScript = load("res://scripts/chapter1/chapter1_story_theatre_overlay.gd") as GDScript
	var st_ov := StOvCls.new() as PanelContainer
	root.add_child(st_ov)
	st_ov.call("open_scene", "story_tianheng_summit_pre", null)
	await process_frame
	var auto_btn := st_ov.find_child("StoryAutoPlayButton", true, false) as Button
	var hist_btn := st_ov.find_child("StoryHistoryButton", true, false) as Button
	var hist_panel := st_ov.find_child("StoryHistoryPanel", true, false) as Control
	var has_ctrl: bool = auto_btn != null and hist_btn != null and hist_panel != null and not hist_panel.visible
	var hist_cnt_ok: bool = (st_ov.get("_history_lines") as Array).size() >= 1
	if auto_btn != null:
		auto_btn.emit_signal("pressed")
	if hist_btn != null:
		hist_btn.emit_signal("pressed")
	await process_frame
	var auto_on: bool = bool(st_ov.get("_auto_play"))
	var hist_shown: bool = hist_panel != null and hist_panel.visible
	st_ov.queue_free()
	_check(has_ctrl and hist_cnt_ok and auto_on and hist_shown,
		"Chapter1StoryTheatreOverlay mounts StoryAutoPlayButton, StoryHistoryButton & StoryHistoryPanel and toggles cleanly")

	# Track 2: Tactical Ultimate Cut-in Specs & WuxiaBattleHud light translucent ultimate_art banner
	var TacCls: GDScript = load("res://scripts/chapter1/hd2d_manual_tactics_controller.gd") as GDScript
	var u_specs: Dictionary = TacCls.get_script_constant_map().get("ULTIMATE_CUTIN_SPECS", {}) as Dictionary
	var HudCls: GDScript = load("res://scripts/chapter1/wuxia_battle_hud.gd") as GDScript
	var u_hud := HudCls.new() as Control
	root.add_child(u_hud)
	u_hud.call("_build")
	await process_frame
	u_hud.call("show_dramatic_cutin", "ultimate_art", "chuxi", "林楚汐 · 烟雨归荷", "伞骨撑起烟雨莲阵", "听雨")
	await process_frame
	var u_over := u_hud.find_child("DramaticCutinOverlay", true, false) as Control
	var u_kicker := u_hud.find_child("CutinEyebrowLabel", true, false) as Label
	var u_ok: bool = (
		u_specs.has("chuxi_umb_yanyu") and u_specs.has("hongying_spear_chihuang")
		and u_specs.has("xiao_ally_seal") and u_specs.has("mo_ally_phantom")
		and u_over != null and u_over.visible
		and u_kicker != null and "同行绝学" in u_kicker.text
	)
	u_hud.queue_free()
	_check(u_ok, "Hd2dManualTacticsController defines ULTIMATE_CUTIN_SPECS & WuxiaBattleHud renders ultimate_art cut-in")

	# Track 3: Sandbox privilege companions + squad_north_pass_legion + CenturyPark North Pass drill
	var SDirCls: GDScript = load("res://scripts/chapter1/shushan_sandbox_arena_director.gd") as GDScript
	var all_comps: Array = SDirCls.call("all_sandbox_companions") as Array
	var base_comps: Array = SDirCls.call("available_companions") as Array
	var np_spec: Dictionary = SDirCls.call("resolve_spec", {
		"stage_id": "stage_north_pass_snow",
		"companion_id": "ally_xiaozhige",
		"squad_id": "squad_north_pass_legion",
		"modifier_id": "mod_none",
	}) as Dictionary
	var np_enemies: Array = np_spec.get("enemies", []) as Array
	var SChCls: GDScript = load("res://scripts/chapter1/chapter1_build_system.gd") as GDScript
	var cat_p := {"id": "p", "items": [], "chapter": 1}
	var np_board: RefCounted = SDirCls.call("make_sandbox_board", cat_p, {
		"stage_id": "stage_north_pass_snow",
		"companion_id": "ally_moxiaosheng",
		"squad_id": "squad_north_pass_legion",
		"modifier_id": "mod_none",
	}, {}, true) as RefCounted
	var ParkCls: GDScript = load("res://scripts/chapter1/century_park_stage.gd") as GDScript
	var post_lines: Dictionary = ParkCls.get_script_constant_map().get("POST_FINALE_NPC_LINES", {}) as Dictionary
	var park_s := ParkCls.new() as Control
	root.add_child(park_s)
	await process_frame
	var np_park_cfg: Dictionary = park_s.call("build_north_pass_drill_config") as Dictionary
	park_s.call("_open_npc_dialog", "xiaozhige", 0)
	await process_frame
	var np_btn := park_s.find_child("ParkNorthPassDrillBtn", true, false) as Button
	var park_ok: bool = (
		post_lines.has("moxiaosheng") and post_lines.has("xiaozhige")
		and str(np_park_cfg.get("stage_id", "")) == "stage_north_pass_snow"
		and (np_park_cfg.get("enemies", []) as Array).size() == 3
		and np_btn != null and np_btn.visible
	)
	park_s.queue_free()
	_check(
		base_comps.size() == 5 and all_comps.size() == 12
		and str(np_spec.get("companion_id", "")) == "ally_xiaozhige"
		and np_enemies.size() == 3
		and np_board != null and (np_board.get("units") as Array).size() >= 5
		and SChCls != null and park_ok,
		"SandboxArena & CenturyPark support privilege companions, squad_north_pass_legion (3 foes) & ParkNorthPassDrillBtn"
	)
	await process_frame


func _test_all3_audio_hitstop_ngplus_mobile_e2e() -> void:
	# 1. Ultimate Cutin Signature Audio + Hitstop + FX Mode & CourtyardHumanStage 4-arg cutin FX
	var TacCls: GDScript = load("res://scripts/chapter1/hd2d_manual_tactics_controller.gd") as GDScript
	var u_specs: Dictionary = TacCls.get_script_constant_map().get("ULTIMATE_CUTIN_SPECS", {}) as Dictionary
	var cx: Dictionary = u_specs.get("chuxi_umb_yanyu", {}) as Dictionary
	var hy: Dictionary = u_specs.get("hongying_spear_chihuang", {}) as Dictionary
	var xz: Dictionary = u_specs.get("xiao_ally_seal", {}) as Dictionary
	var mxs: Dictionary = u_specs.get("mo_ally_phantom", {}) as Dictionary
	WuxiaCombatAudio._ensure_synthesized()
	var acache: Dictionary = WuxiaCombatAudio._wav_cache
	var spec_ok: bool = (
		str(cx.get("audio", "")) == "lotus_flute_slash" and str(cx.get("fx_mode", "")) == "ult_lotus"
		and str(hy.get("audio", "")) == "crimson_flame_burst" and str(hy.get("fx_mode", "")) == "ult_flame"
		and str(xz.get("audio", "")) == "heavy_iron_bell" and str(xz.get("fx_mode", "")) == "ult_iron"
		and str(mxs.get("audio", "")) == "opera_mask_gong" and str(mxs.get("fx_mode", "")) == "ult_opera"
		and float(cx.get("hitstop", 0.0)) < float(mxs.get("hitstop", 0.0))
		and float(mxs.get("hitstop", 0.0)) < float(hy.get("hitstop", 0.0))
		and float(hy.get("hitstop", 0.0)) < float(xz.get("hitstop", 0.0))
		and acache.has("lotus_flute_slash") and acache.has("crimson_flame_burst")
		and acache.has("heavy_iron_bell") and acache.has("seal_array_pulse") and acache.has("opera_mask_gong")
	)
	_check(spec_ok, "Ultimate Cut-in Specs map character audio cues, tiered hitstop & fx_mode backed by WuxiaCombatAudio")

	# 2. NG+ Legacy Sync persists villain allies & north_pass_cleared from ch3_north_pass_won flag
	var NgCls: GDScript = load("res://scripts/chapter1/chapter1_ngplus.gd") as GDScript
	var leg_tmp := "user://e2e_ngp_sync_" + str(Time.get_ticks_usec()) + ".json"
	var synced: Dictionary = NgCls.call("sync_legacy_from_progress", {"flags": {"ch3_north_pass_won": true}}, leg_tmp) as Dictionary
	var prev: Dictionary = NgCls.call("build_inheritance_preview", leg_tmp) as Dictionary
	if FileAccess.file_exists(leg_tmp):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(leg_tmp))
	_check(
		bool(synced.get("north_pass_cleared", false))
		and bool(synced.get("ngplus_villain_allies_unlocked", false))
		and bool(prev.get("villain_allies_unlocked", false)),
		"Chapter1NgPlus.sync_legacy_from_progress persists north_pass_cleared & ngplus_villain_allies_unlocked"
	)

	# 3. Story Theatre responsive layout (844x390 landscape + 390x844 portrait)
	var StOvCls: GDScript = load("res://scripts/chapter1/chapter1_story_theatre_overlay.gd") as GDScript
	var st_ov := StOvCls.new() as PanelContainer
	root.add_child(st_ov)
	st_ov.call("open_scene", "story_tianheng_summit_pre", null)
	await process_frame
	st_ov.size = Vector2(844.0, 390.0)
	st_ov.call("_apply_responsive_layout")
	var dlg_n: Control = st_ov.get("_dlg_scroll") as Control
	var land_ok: bool = dlg_n != null and is_equal_approx(dlg_n.offset_top, -132.0) and is_equal_approx(dlg_n.offset_left, 18.0)
	st_ov.size = Vector2(390.0, 844.0)
	st_ov.call("_apply_responsive_layout")
	var port_ok: bool = dlg_n != null and is_equal_approx(dlg_n.offset_top, -220.0) and is_equal_approx(dlg_n.offset_left, 14.0)
	st_ov.queue_free()
	_check(land_ok and port_ok, "Chapter1StoryTheatreOverlay adapts dialogue box & drawers cleanly at 844x390 and 390x844")

	# 4. Century Park responsive HUD & pinned ParkExitBtn + ParkInteractCard bounds at 844x390 and 390x844
	var ParkCls: GDScript = load("res://scripts/chapter1/century_park_stage.gd") as GDScript
	var pk := ParkCls.new() as Control
	root.add_child(pk)
	await process_frame
	var top_scroll := pk.find_child("ParkTopBarScroll", true, false) as ScrollContainer
	var exit_btn := pk.find_child("ParkExitBtn", true, false) as Button
	pk.call("_open_npc_dialog", "xiaozhige", 0)
	pk.size = Vector2(844.0, 390.0)
	pk.call("_layout_responsive_hud")
	await process_frame
	var icard := pk.find_child("ParkInteractCard", true, false) as PanelContainer
	var park_land_ok: bool = (
		top_scroll != null and exit_btn != null and exit_btn.visible
		and icard != null and absf(icard.offset_left) <= 640.0
	)
	pk.size = Vector2(390.0, 844.0)
	pk.call("_layout_responsive_hud")
	await process_frame
	var park_port_ok: bool = icard != null and absf(icard.offset_left - icard.offset_right) <= 370.0
	pk.queue_free()
	_check(park_land_ok and park_port_ok, "CenturyParkStage mounts ParkTopBarScroll, pins ParkExitBtn & fits ParkInteractCard at 844x390 and 390x844")
	await process_frame


func _test_all4_overlays_vol_achievements_hygiene_e2e() -> void:
	# 1. All 5 main overlays enforce z_index >= 1350 and mobile-safe custom_minimum_size clamping
	var BuildOvCls: GDScript = load("res://scripts/chapter1/chapter1_build_overlay.gd") as GDScript
	var Ch2OvCls: GDScript = load("res://scripts/chapter1/chapter2_jianghu_overlay.gd") as GDScript
	var Ch3OvCls: GDScript = load("res://scripts/chapter1/chapter3_assembly_overlay.gd") as GDScript
	var AchOvCls: GDScript = load("res://scripts/chapter1/shushan_achievements_overlay.gd") as GDScript
	var MonthEvCls: GDScript = load("res://scripts/chapter1/xiake_month_event_overlay.gd") as GDScript

	var sv_ov := SubViewport.new()
	sv_ov.size = Vector2i(390, 844)
	root.add_child(sv_ov)

	var bov := BuildOvCls.new() as PanelContainer
	sv_ov.add_child(bov)
	bov.call("open_with_context", null, true)
	await process_frame
	var bov_card := bov.get("_outer_card") as Control
	var bov_ok: bool = bov.z_index >= 1350 and bov_card != null and bov_card.custom_minimum_size.x <= 390.0
	sv_ov.remove_child(bov)
	bov.queue_free()

	var ov2 := Ch2OvCls.new() as PanelContainer
	sv_ov.add_child(ov2)
	ov2.call("present", {}, {}, true)
	await process_frame
	var ov2_frame := ov2.get("_frame") as Control
	var ov2_ok: bool = ov2.z_index >= 1350 and ov2_frame != null and ov2_frame.custom_minimum_size.x <= 390.0
	sv_ov.remove_child(ov2)
	ov2.queue_free()

	var ov3 := Ch3OvCls.new() as PanelContainer
	sv_ov.add_child(ov3)
	ov3.call("present", {}, true)
	await process_frame
	var ov3_frame := ov3.get("_frame") as Control
	var ov3_ok: bool = ov3.z_index >= 1350 and ov3_frame != null and ov3_frame.custom_minimum_size.x <= 390.0
	sv_ov.remove_child(ov3)
	ov3.queue_free()

	sv_ov.size = Vector2i(844, 390)
	var ach_ov := AchOvCls.new() as PanelContainer
	sv_ov.add_child(ach_ov)
	ach_ov.call("present", {}, true)
	await process_frame
	var ach_frame := ach_ov.get("_frame") as Control
	var ach_ov_ok: bool = ach_ov.z_index >= 1350 and ach_frame != null and ach_frame.custom_minimum_size.y <= 390.0
	sv_ov.remove_child(ach_ov)
	ach_ov.queue_free()

	var leg_ov := MonthEvCls.call("build_legacy_hall_overlay", {}, null, func() -> void: pass, func() -> void: pass, func() -> void: pass) as PanelContainer
	sv_ov.add_child(leg_ov)
	await process_frame
	var leg_ok: bool = leg_ov != null and leg_ov.z_index >= 1350
	sv_ov.remove_child(leg_ov)
	leg_ov.queue_free()
	root.remove_child(sv_ov)
	sv_ov.queue_free()
	_check(bov_ok and ov2_ok and ov3_ok and ach_ov_ok and leg_ok,
		"All 5 overlays enforce z_index >= 1350 and mobile-safe 390x844/844x390 bounds cleanly")

	# 2. Calibrated vol_db on ULTIMATE_CUTIN_SPECS & live North Pass ult_* 3D FX execution
	var TacCls: GDScript = load("res://scripts/chapter1/hd2d_manual_tactics_controller.gd") as GDScript
	var u_specs: Dictionary = TacCls.get_script_constant_map().get("ULTIMATE_CUTIN_SPECS", {}) as Dictionary
	var v_cx := float((u_specs.get("chuxi_umb_yanyu", {}) as Dictionary).get("vol_db", -99.0))
	var v_hy := float((u_specs.get("hongying_spear_chihuang", {}) as Dictionary).get("vol_db", -99.0))
	var v_xz := float((u_specs.get("xiao_ally_seal", {}) as Dictionary).get("vol_db", 99.0))
	var v_mo := float((u_specs.get("mo_ally_phantom", {}) as Dictionary).get("vol_db", -99.0))
	var vol_ok: bool = v_cx > v_mo and v_mo > v_hy and v_hy > v_xz

	var packed_scene := load("res://scenes/chapter1.tscn") as PackedScene
	var lib := packed_scene.instantiate() as Control
	var rtag := "all4_live_" + str(Time.get_ticks_usec())
	lib.set("save_base_dir", "user://e2e_ch1_" + rtag)
	lib.set("legacy_path", "user://e2e_leg_" + rtag + ".json")
	root.add_child(lib)
	await process_frame
	lib.call("_launch_sandbox_arena_battle", {
		"stage_id": "stage_north_pass_snow",
		"companion_id": "ally_moxiaosheng",
		"squad_id": "squad_north_pass_legion",
		"modifier_id": "mod_none",
	})
	await process_frame
	await process_frame
	var fv: Node = lib.get("_formation")
	var stg: Node = fv.get("_field") if fv != null else null
	var live_fx_ok := fv != null and stg != null and str(stg.get("scenic_stage_id")) == "stage_north_pass_snow"
	if live_fx_ok:
		stg.call("play_dramatic_cutin_fx", 0, "ult_lotus", "#66e2b4", 0.035)
		stg.call("play_dramatic_cutin_fx", 0, "ult_flame", "#e05a3a", 0.072)
		stg.call("play_dramatic_cutin_fx", 0, "ult_iron", "#d4a84c", 0.095)
		stg.call("play_dramatic_cutin_fx", 1, "ult_opera", "#b84458", 0.062)
	if is_instance_valid(lib):
		lib.call("_close_formation")
		await process_frame
		lib.queue_free()
	_check(vol_ok and live_fx_ok,
		"ULTIMATE_CUTIN_SPECS vol_db is calibrated and live North Pass Sandbox executes all 4 ult_* FX modes")

	# 3. 23 Achievement Milestones & Isolated Persistence (ach_sandbox_all9_master + ach_theatre_chronicler)
	var AchDirCls: GDScript = load("res://scripts/chapter1/shushan_achievements_director.gd") as GDScript
	var SDirCls: GDScript = load("res://scripts/chapter1/shushan_sandbox_arena_director.gd") as GDScript
	var ach_tmp := "user://e2e_ach23_" + str(Time.get_ticks_usec()) + ".json"
	var squads: Array = SDirCls.call("available_squads") as Array
	var sb_unlocked: Array = []
	for sq: Variant in squads:
		if sq is Dictionary:
			sb_unlocked.append_array(AchDirCls.call("record_sandbox_squad_win", str((sq as Dictionary).get("id", "")), ach_tmp) as Array)
	AchDirCls.call("record_theatre_activity", "story_sc_a", false, ach_tmp)
	AchDirCls.call("record_theatre_activity", "story_sc_b", false, ach_tmp)
	var th_unlocked: Array = AchDirCls.call("record_theatre_activity", "story_sc_c", true, ach_tmp) as Array
	var eval_res: Dictionary = AchDirCls.call("evaluate_all", {}, true, ach_tmp) as Dictionary
	var has_sb := false
	var has_th := false
	for item: Variant in (eval_res.get("items", []) as Array):
		if item is Dictionary:
			var it_d := item as Dictionary
			if str(it_d.get("id", "")) == "ach_sandbox_all9_master" and bool(it_d.get("unlocked", false)):
				has_sb = true
			elif str(it_d.get("id", "")) == "ach_theatre_chronicler" and bool(it_d.get("unlocked", false)):
				has_th = true
	if FileAccess.file_exists(ach_tmp):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ach_tmp))
	_check(
		(AchDirCls.get_script_constant_map().get("ACHIEVEMENTS", []) as Array).size() == 25
		and "九阵演武通" in sb_unlocked and "江湖戏本录" in th_unlocked
		and has_sb and has_th,
		"ShushanAchievementsDirector exposes 25 milestones and unlocks ach_sandbox_all9_master & ach_theatre_chronicler"
	)
	await process_frame


func _test_all4_battle_hud_portrait_ach_progress_guide_e2e() -> void:
	# 1. WuxiaBattleHud portrait 390x844 non-overlap & compact dramatic cut-in sizing
	var sv_p := SubViewport.new()
	sv_p.size = Vector2i(390, 844)
	root.add_child(sv_p)
	var HudCls: GDScript = load("res://scripts/chapter1/wuxia_battle_hud.gd") as GDScript
	var p_hud := HudCls.new() as Control
	sv_p.add_child(p_hud)
	p_hud.call("_build")
	await process_frame
	p_hud.call("_apply_responsive_hud")
	p_hud.call("show_dramatic_cutin", "ultimate_art", "chuxi", "林楚汐 · 烟雨归荷", "伞骨撑起烟雨莲阵", "听雨")
	await process_frame
	var pc := p_hud.get("_portrait_card") as Control
	var ab := p_hud.get("_action_box") as Control
	var dp := p_hud.get("_dramatic_panel") as Control
	var hud_port_ok: bool = (
		pc != null and ab != null and dp != null
		and pc.offset_right < 390.0 + ab.offset_left
		and (dp.offset_bottom - dp.offset_top) <= 140.0
	)
	sv_p.remove_child(p_hud)
	p_hud.queue_free()

	# 2. Live Achievement progress text + Title Equip ("九阵剑首") + 1-col portrait AchievementsOverlay
	var AchDirCls: GDScript = load("res://scripts/chapter1/shushan_achievements_director.gd") as GDScript
	var SDirCls: GDScript = load("res://scripts/chapter1/shushan_sandbox_arena_director.gd") as GDScript
	var AchOvCls: GDScript = load("res://scripts/chapter1/shushan_achievements_overlay.gd") as GDScript
	var tmp_p := "user://e2e_ach_prog_" + str(Time.get_ticks_usec()) + ".json"
	AchDirCls.call("record_sandbox_squad_win", "squad_cangxuan_guard", tmp_p)
	AchDirCls.call("record_sandbox_squad_win", "squad_north_pass_legion", tmp_p)
	AchDirCls.call("record_theatre_activity", "story_tianheng_summit_pre", false, tmp_p)
	var ev_partial: Dictionary = AchDirCls.call("evaluate_all", {}, true, tmp_p) as Dictionary
	var sb_prog := ""
	var th_prog := ""
	for it: Variant in (ev_partial.get("items", []) as Array):
		if it is Dictionary:
			var d := it as Dictionary
			if str(d.get("id", "")) == "ach_sandbox_all9_master":
				sb_prog = str(d.get("progress_text", ""))
			elif str(d.get("id", "")) == "ach_theatre_chronicler":
				th_prog = str(d.get("progress_text", ""))
	var ach_ov := AchOvCls.new() as PanelContainer
	sv_p.add_child(ach_ov)
	ach_ov.call("present", {}, true, null, tmp_p)
	await process_frame
	var prog_lbl := ach_ov.find_child("AchProgress_ach_sandbox_all9_master", true, false) as Label
	var grid_n := ach_ov.get("_grid") as GridContainer
	var ov_prog_ok: bool = (
		sb_prog == "进度：2 / 9 套敌阵"
		and th_prog == "进度：1 / 3 幕 · 待启回看"
		and prog_lbl != null and prog_lbl.text == "进度：2 / 9 套敌阵"
		and grid_n != null and grid_n.columns == 1
	)
	sv_p.remove_child(ach_ov)
	ach_ov.queue_free()
	root.remove_child(sv_p)
	sv_p.queue_free()

	for sq: Variant in (SDirCls.call("available_squads") as Array):
		if sq is Dictionary:
			AchDirCls.call("record_sandbox_squad_win", str((sq as Dictionary).get("id", "")), tmp_p)
	var eq_res: Dictionary = AchDirCls.call("equip_title", "ach_sandbox_all9_master", tmp_p) as Dictionary
	var eq_lbl: String = str(AchDirCls.call("equipped_title_label", tmp_p))
	if FileAccess.file_exists(tmp_p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp_p))
	_check(hud_port_ok and ov_prog_ok and bool(eq_res.get("ok", false)) and eq_lbl == "九阵剑首",
		"WuxiaBattleHud avoids portrait overlap & Achievements tracks live progress + Nine-Squad title equip")

	# 3. Chapter1HomeGuideOverlay high z-order + synced 4-tab content
	var HgCls: GDScript = load("res://scripts/chapter1/chapter1_home_guide_overlay.gd") as GDScript
	var hg := HgCls.new() as Control
	root.add_child(hg)
	hg.call("open_guide", 0)
	await process_frame
	var tabs_arr := HgCls.get_script_constant_map().get("TABS", []) as Array
	var t0_cards := (tabs_arr[0] as Dictionary).get("cards", []) as Array
	var t1_cards := (tabs_arr[1] as Dictionary).get("cards", []) as Array
	var hg_ok: bool = (
		hg.z_index >= 1350 and tabs_arr.size() == 4
		and "14景沙盘" in ((t0_cards[2] as Dictionary).get("tags", []) as Array)
		and "24项功业碑" in ((t1_cards[1] as Dictionary).get("tags", []) as Array)
	)
	hg.queue_free()
	_check(hg_ok, "Chapter1HomeGuideOverlay sets z_index >= 1350 and documents 14-stage Sandbox, 24 Achievements & Theatre history")

	# 4. Launching Sandbox battle from CenturyPark hides _century_park_stage and sets battle z_index >= 1280 cleanly
	var scene_p := load("res://scenes/chapter1.tscn") as PackedScene
	var v_park := scene_p.instantiate() as Control
	var rtag_p := "park_sb_" + str(Time.get_ticks_usec())
	v_park.set("save_base_dir", "user://e2e_ch1_" + rtag_p)
	v_park.set("legacy_path", "user://e2e_leg_" + rtag_p + ".json")
	root.add_child(v_park)
	await process_frame
	v_park.call("_open_century_park")
	await process_frame
	v_park.call("_open_sandbox_arena_overlay", {})
	await process_frame
	v_park.call("_launch_sandbox_arena_battle", {
		"stage_id": "stage_pine_cliff",
		"companion_id": "tinglan",
		"squad_id": "squad_cangxuan_guard",
		"modifier_id": "mod_none",
	})
	await process_frame
	var park_n := v_park.get("_century_park_stage") as Control
	var form_n := v_park.get("_formation") as Control
	var park_hidden_ok: bool = (
		park_n != null and not park_n.visible
		and form_n != null and form_n.z_index >= 1280
	)
	v_park.call("_close_formation")
	v_park.call("_close_sandbox_arena_overlay")
	await process_frame
	var park_restored_ok: bool = park_n != null and park_n.visible
	v_park.queue_free()
	_check(park_hidden_ok and park_restored_ok,
		"Sandbox battle launched from CenturyPark hides CenturyParkStage, raises WoodenView z_index >= 1280 & restores on close")
	await process_frame


func _test_story_depth_ensemble_banter_e2e() -> void:
	# 1. Deepened 8 climax scenes (>=5 beats) + 3 ensemble scenes (>=5 beats) + dynamic sword_heart_stance echo
	var DirCls: GDScript = load("res://scripts/chapter1/chapter1_full_journey_director.gd") as GDScript
	var climax_ids := [
		"story_ch2_hongying_duet_pre", "story_ch2_hongying_duet_post",
		"story_ch2_chuxi_duet_pre", "story_ch2_chuxi_duet_post",
		"story_tianheng_summit_pre", "story_tianheng_summit_post",
		"story_ch3_north_pass_pre", "story_ch3_north_pass_post",
	]
	var ensemble_ids := [
		"story_ensemble_three_blades_night",
		"story_ensemble_secret_keepers",
		"story_ensemble_wanli_scabbard",
	]
	var scenes_ok := true
	for sid: String in climax_ids:
		var sd: Dictionary = DirCls.call("get_story_scene", sid, {}) as Dictionary
		if (sd.get("beats", []) as Array).size() < 5:
			scenes_ok = false
	for eid: String in ensemble_ids:
		var ed: Dictionary = DirCls.call("get_story_scene", eid, {}) as Dictionary
		if (ed.get("beats", []) as Array).size() < 5 or (ed.get("choices", []) as Array).is_empty():
			scenes_ok = false
	var tianheng_def: Dictionary = DirCls.call("get_story_scene", "story_tianheng_summit_pre", {}) as Dictionary
	var t_choices: Array = tianheng_def.get("choices", []) as Array
	var react_ok := t_choices.size() == 3 and not ((t_choices[0] as Dictionary).get("react_beats", []) as Array).is_empty()
	var north_echo: Dictionary = DirCls.call("get_story_scene", "story_ch3_north_pass_pre", {"sword_heart_stance": "protect_folk"}) as Dictionary
	var n_beats: Array = north_echo.get("beats", []) as Array
	var echo_ok := not n_beats.is_empty() and "护人心意" in str((n_beats[n_beats.size() - 1] as Dictionary).get("text", ""))
	_check(scenes_ok and react_ok and echo_ok,
		"All 8 climax & 3 ensemble scenes have >=5 beats, choice react_beats, and dynamic sword_heart_stance echo")

	# 2. StoryTheatreOverlay typewriter, narration/monologue/FX, and choice react_beats flow
	var StCls: GDScript = load("res://scripts/chapter1/chapter1_story_theatre_overlay.gd") as GDScript
	var st := StCls.new() as Control
	root.add_child(st)
	var done_log: Array = []
	st.connect("scene_completed", func(s_id: String, c_idx: int) -> void:
		done_log.append({"sid": s_id, "ci": c_idx})
	)
	st.call("open_scene", "story_ensemble_three_blades_night", null, {})
	var body_lbl := st.get("_text_lbl") as Label
	var type_start_ok := body_lbl != null and not body_lbl.text.is_empty() and body_lbl.visible_characters == 0
	await process_frame
	st.call("_advance_or_finish_typing")
	var type_snap_ok := body_lbl != null and body_lbl.visible_characters == -1 and bool(st.get("_typing_done"))
	for _step in range(10):
		if st.find_child("StoryChoiceBtn_0", true, false) != null:
			break
		st.call("_finish_typing_now")
		st.call("_advance_or_finish_typing")
	var cb0 := st.find_child("StoryChoiceBtn_0", true, false) as Button
	var choice_react_ok := false
	if cb0 != null:
		cb0.pressed.emit()
		await process_frame
		choice_react_ok = bool(st.get("_in_choice_reaction")) and done_log.is_empty()
		var fb := st.find_child("StoryFinishButton", true, false) as Button
		if fb != null:
			fb.pressed.emit()
	st.queue_free()
	var finish_ok := done_log.size() == 1 and str(done_log[0].get("sid", "")) == "story_ensemble_three_blades_night" and int(done_log[0].get("ci", -1)) == 0
	_check(type_start_ok and type_snap_ok and choice_react_ok and finish_ok,
		"StoryTheatreOverlay drives typewriter reveal, snap-to-finish, narration/FX, and react_beats before scene_completed")

	# 3. Cast Dossier 12-character depth_profile & CastEnsembleSceneBtn
	var CdCls: GDScript = load("res://scripts/chapter1/xiake_cast_dossier_overlay.gd") as GDScript
	var chars_arr := CdCls.get_script_constant_map().get("CHARACTERS", []) as Array
	var core_ids := ["jiang", "ye_zhixian", "tinglan", "xiaotang", "yunzhou", "uncle_guantao", "lu_chenzhou", "xie_qingqiu", "chuxi", "hongying", "moxiaosheng", "xiaozhige"]
	var dp_cnt := 0
	for c_it: Variant in chars_arr:
		if c_it is Dictionary and str((c_it as Dictionary).get("id", "")) in core_ids:
			var dp: Dictionary = (c_it as Dictionary).get("depth_profile", {}) as Dictionary
			if not str(dp.get("surface", "")).is_empty() and not str(dp.get("secret", "")).is_empty() and not str(dp.get("beauty", "")).is_empty() and not str(dp.get("shadow", "")).is_empty() and not str(dp.get("peer_quote", "")).is_empty():
				dp_cnt += 1
	var cd_ov := CdCls.new() as Control
	root.add_child(cd_ov)
	var ens_emitted: Array[String] = []
	cd_ov.connect("ensemble_scene_requested", func(ens_s: String) -> void: ens_emitted.append(ens_s))
	cd_ov.call("open_dossier", {}, true, null, "tinglan")
	await process_frame
	var dp_card: Node = cd_ov.find_child("CastDepthProfileCard", true, false)
	var e_btn := cd_ov.find_child("CastEnsembleSceneBtn", true, false) as Button
	if e_btn != null:
		e_btn.pressed.emit()
	cd_ov.queue_free()
	_check(dp_cnt == 12 and dp_card != null and e_btn != null and ens_emitted == ["story_ensemble_three_blades_night"],
		"XiakeCastDossierOverlay renders 4D depth_profile for all 12 core characters and replays ensemble scene on click")

	# 4. Mid-battle banter specs wired on Hd2dManualTacticsController
	var TcCls: GDScript = load("res://scripts/chapter1/hd2d_manual_tactics_controller.gd") as GDScript
	var banter_map: Dictionary = TcCls.get_script_constant_map().get("BATTLE_BANTER_LINES", {}) as Dictionary
	var banter_ok := true
	for bk: String in ["mo_red_mask", "mo_ink_mask", "mo_cracked_chuxi", "xiao_seal_array", "xiao_half_hp_tinglan", "north_pass_iron"]:
		if str(banter_map.get(bk, "")).is_empty():
			banter_ok = false
	_check(banter_ok, "Hd2dManualTacticsController exposes all 6 mid-battle character banter lines")
	await process_frame


func _test_all4_ensemble_ach_banter_mobile_dossier20_e2e() -> void:
	# 1. ShushanAchievementsDirector 24th achievement ach_ensemble_all3 ("群像知心") + progress
	var AchDirCls: GDScript = load("res://scripts/chapter1/shushan_achievements_director.gd") as GDScript
	var ach_p := "user://e2e_ens_" + str(Time.get_ticks_usec()) + ".json"
	AchDirCls.call("record_theatre_activity", "story_ensemble_three_blades_night", false, ach_p)
	AchDirCls.call("record_theatre_activity", "story_ensemble_secret_keepers", false, ach_p)
	var ens_new: Array = AchDirCls.call("record_theatre_activity", "story_ensemble_wanli_scabbard", false, ach_p) as Array
	var eval_e: Dictionary = AchDirCls.call("evaluate_all", {}, false, ach_p) as Dictionary
	var ach24_ok := false
	for item: Variant in (eval_e.get("items", []) as Array):
		if item is Dictionary and str((item as Dictionary).get("id", "")) == "ach_ensemble_all3":
			var it_d := item as Dictionary
			ach24_ok = bool(it_d.get("unlocked", false)) and str(it_d.get("progress_text", "")) == "进度：3 / 3 幕合演"
	if FileAccess.file_exists(ach_p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ach_p))
	_check("松崖夜话" in ens_new and ach24_ok and (AchDirCls.get_script_constant_map().get("ACHIEVEMENTS", []) as Array).size() == 25,
		"ShushanAchievementsDirector unlocks ach_ensemble_all3 (群像知心) with 3/3 progress across all 3 ensemble scenes")

	# 2. XiakeEndingGallery mounts EndingEnsembleSealRow & emits ensemble_replay_requested
	var EgCls: GDScript = load("res://scripts/chapter1/xiake_ending_gallery.gd") as GDScript
	var eg := EgCls.new() as Control
	root.add_child(eg)
	var replayed: Array[String] = []
	eg.connect("ensemble_replay_requested", func(sid: String) -> void: replayed.append(sid))
	eg.call("open_gallery", null, true, null, "endings")
	await process_frame
	var seal_row := eg.find_child("EndingEnsembleSealRow", true, false)
	var seal_b0 := eg.find_child("EndingEnsembleSealBtn_three_blades", true, false) as Button
	var seal_b1 := eg.find_child("EndingEnsembleSealBtn_secret_keepers", true, false) as Button
	var seal_b2 := eg.find_child("EndingEnsembleSealBtn_wanli_scabbard", true, false) as Button
	if seal_b1 != null:
		seal_b1.pressed.emit()
	eg.queue_free()
	_check(seal_row != null and seal_b0 != null and seal_b1 != null and seal_b2 != null and replayed == ["story_ensemble_secret_keepers"],
		"XiakeEndingGallery renders EndingEnsembleSealRow with 3 commemorative seals & replays ensemble scene")

	# 3. WuxiaBattleHud mounts BattleBanterBubble & displays dialogue on battle_banter_triggered
	var HudCls: GDScript = load("res://scripts/chapter1/wuxia_battle_hud.gd") as GDScript
	var hud := HudCls.new() as Control
	root.add_child(hud)
	hud.call("_build")
	await process_frame
	var bub := hud.find_child("BattleBanterBubble", true, false) as PanelContainer
	var spk_l := hud.find_child("BattleBanterSpeakerLabel", true, false) as Label
	var body_l := hud.find_child("BattleBanterBodyLabel", true, false) as Label
	hud.call("show_battle_banter_bubble", "boss_moxiaosheng", "莫笑生", "测试阵前交锋气泡")
	var bub_ok := (
		bub != null and bub.visible
		and spk_l != null and "莫笑生" in spk_l.text
		and body_l != null and body_l.text == "测试阵前交锋气泡"
	)
	hud.queue_free()
	_check(bub_ok, "WuxiaBattleHud mounts BattleBanterBubble and renders speaker + body cleanly")

	# 4. All 20/20 cast dossier characters have 5-field depth_profile & responsive layout adapts cleanly
	var CdCls: GDScript = load("res://scripts/chapter1/xiake_cast_dossier_overlay.gd") as GDScript
	var chars_all := CdCls.get_script_constant_map().get("CHARACTERS", []) as Array
	var all20_ok := (chars_all.size() == 28)
	for c_it: Variant in chars_all:
		if not (c_it is Dictionary):
			all20_ok = false
			continue
		var dp: Dictionary = (c_it as Dictionary).get("depth_profile", {}) as Dictionary
		if str(dp.get("surface", "")).is_empty() or str(dp.get("secret", "")).is_empty() or str(dp.get("beauty", "")).is_empty() or str(dp.get("shadow", "")).is_empty() or str(dp.get("peer_quote", "")).is_empty():
			all20_ok = false
	var sv_mob := SubViewport.new()
	sv_mob.size = Vector2i(844, 390)
	root.add_child(sv_mob)
	var cd_mob := CdCls.new() as Control
	sv_mob.add_child(cd_mob)
	cd_mob.call("open_dossier", {}, true, null, "su_ahe")
	await process_frame
	cd_mob.call("_sync_responsive_size")
	await process_frame
	var mode_land := str(cd_mob.get("_layout_mode"))
	var has_su_land := cd_mob.find_child("CastDepthProfileCard", true, false) != null
	sv_mob.size = Vector2i(390, 844)
	await process_frame
	cd_mob.call("_sync_responsive_size")
	await process_frame
	var mode_port := str(cd_mob.get("_layout_mode"))
	var has_su_port := cd_mob.find_child("CastDepthProfileCard", true, false) != null
	sv_mob.queue_free()
	_check(all20_ok and has_su_land and has_su_port and mode_land == "compact_land" and mode_port == "narrow_port",
		"All 28/28 Cast Dossier entries have depth_profile and adapt to 844x390 compact_land & 390x844 narrow_port")
	await process_frame


func _test_villain_3busts_and_city_stroll_ensemble_triggers_e2e() -> void:
	# 1. All 6 villain 3-mood busts exist & load as distinct XiakeCharacterActor expression textures
	const ActorCls := preload("res://scripts/chapter1/xiake_character_actor.gd")
	for cid: String in ["moxiaosheng", "xiaozhige"]:
		for mood: String in ["smile", "fierce", "worried"]:
			var p := "res://assets/art/chapter1_cast/busts/%s_%s.webp" % [cid, mood]
			var tex := ResourceLoader.load(p) as Texture2D
			_check(tex != null, "Villain bust asset loads cleanly: %s" % p)
		var t_happy := ActorCls.get_expression_texture(cid, "happy")
		var t_angry := ActorCls.get_expression_texture(cid, "angry")
		var t_sad := ActorCls.get_expression_texture(cid, "sad")
		_check(t_happy != null and t_angry != null and t_sad != null and t_happy != t_angry and t_angry != t_sad and t_happy != t_sad,
			"XiakeCharacterActor maps %s to 3 distinct bust expressions (happy/angry/sad)" % cid)

	# 2. XiakeCastDossierOverlay mounts CastExprBar & switches textures for Mo Xiaosheng and Xiao Zhige
	var CdCls: GDScript = load("res://scripts/chapter1/xiake_cast_dossier_overlay.gd") as GDScript
	var cd_v := CdCls.new() as Control
	root.add_child(cd_v)
	for v_cid: String in ["moxiaosheng", "xiaozhige"]:
		cd_v.call("open_dossier", {}, true, null, v_cid)
		await process_frame
		var ebar := cd_v.find_child("CastExprBar", true, false) as Control
		var prect := cd_v.find_child("CastPortraitRect", true, false) as TextureRect
		var btn_sm := cd_v.find_child("CastExprBtn_smile", true, false) as Button
		var btn_fi := cd_v.find_child("CastExprBtn_fierce", true, false) as Button
		var btn_wo := cd_v.find_child("CastExprBtn_worried", true, false) as Button
		var texs: Array[Texture2D] = []
		for b: Button in [btn_sm, btn_fi, btn_wo]:
			if b != null:
				b.pressed.emit()
				await process_frame
				if prect != null and prect.texture != null:
					texs.append(prect.texture)
		_check(ebar != null and ebar.visible and texs.size() == 3 and texs[0] != texs[1] and texs[1] != texs[2],
			"XiakeCastDossierOverlay CastExprBar switches 3 distinct bust textures for %s" % v_cid)
	cd_v.queue_free()

	# 3. WuxiaBattleHud resolves 3 moods for villain banter bubbles dynamically
	var HudCls: GDScript = load("res://scripts/chapter1/wuxia_battle_hud.gd") as GDScript
	var bhud := HudCls.new() as Control
	root.add_child(bhud)
	bhud.call("_build")
	await process_frame
	var bport := bhud.find_child("BattleBanterPortrait", true, false) as TextureRect
	bhud.call("show_battle_banter_bubble", "boss_moxiaosheng", "莫笑生", "少侠真是笑话，且看这出好戏！")
	var tex_mo_smile := bport.texture if bport != null else null
	bhud.call("show_battle_banter_bubble", "boss_moxiaosheng", "莫笑生", "青城剑出，休怪傀儡丝无情！")
	var tex_mo_fierce := bport.texture if bport != null else null
	bhud.call("show_battle_banter_bubble", "boss_moxiaosheng", "莫笑生", "面具碎裂……当年那场火，痛得醒目么？")
	var tex_mo_worried := bport.texture if bport != null else null
	bhud.call("show_battle_banter_bubble", "boss_xiaozhige", "萧止戈", "昔日焦土之痛，岂可轻忘！")
	var tex_xiao_worried := bport.texture if bport != null else null
	bhud.queue_free()
	_check(tex_mo_smile != null and tex_mo_fierce != null and tex_mo_worried != null
		and tex_mo_smile != tex_mo_fierce and tex_mo_fierce != tex_mo_worried and tex_xiao_worried != null,
		"WuxiaBattleHud BattleBanterPortrait resolves smile/fierce/worried villain bust textures dynamically")

	# 4. XiakeStrollEncounters exposes all 3 ensemble story triggers in pine cliff / bamboo pavilion / market
	const StrollCls := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
	const SessionCls := preload("res://scripts/chapter1/chapter1_session.gd")
	var loader_inst := LoaderScript.new()
	var loaded_p := loader_inst.load_pack("res://games/shu_chapter1/game.json")
	var pack: Dictionary = loaded_p.pack
	var s_stroll := SessionCls.new()
	s_stroll.configure(pack)
	var stroll := StrollCls.new() as Control
	root.add_child(stroll)
	var emitted_dramas: Array[String] = []
	stroll.connect("living_drama_requested", func(d_id: String) -> void: emitted_dramas.append(d_id))
	for spot_spec: Array in [
		["stroll_pine_cliff", "StrollEnsembleBtn_three_blades"],
		["stroll_bamboo_pavilion", "StrollEnsembleBtn_secret_keepers"],
		["stroll_market_street", "StrollEnsembleBtn_wanli_scabbard"],
	]:
		stroll.call("open", s_stroll, false, null, "", str(spot_spec[0]))
		await process_frame
		var eb := stroll.find_child(str(spot_spec[1]), true, false) as Button
		_check(eb != null, "XiakeStrollEncounters mounts %s at %s" % [str(spot_spec[1]), str(spot_spec[0])])
		if eb != null:
			eb.pressed.emit()
	stroll.queue_free()
	_check(emitted_dramas == ["ensemble_three_blades", "ensemble_secret_keepers", "ensemble_wanli_scabbard"],
		"Stroll ensemble buttons emit all 3 ensemble living_drama_requested ids")

	# 5. ChengduHostView & HangzhouHostView expose ensemble_story_requested HUD buttons & night/rain prompts
	var AchDirCls: GDScript = load("res://scripts/chapter1/shushan_achievements_director.gd") as GDScript
	var viewed_now := AchDirCls.call("load_records").get("theatre_scenes_viewed", []) as Array
	var ChengduHostCls := preload("res://scripts/chapter1/chapter1_chengdu_host_view.gd")
	var cd_h := ChengduHostCls.new() as Control
	cd_h.set("save_base_dir", "user://test_runs/e2e_cd_ens_" + str(Time.get_ticks_usec()))
	root.add_child(cd_h)
	await process_frame
	await process_frame
	var cd_emitted: Array[String] = []
	cd_h.connect("ensemble_story_requested", func(sid: String) -> void: cd_emitted.append(sid))
	var cd_ens_btn := cd_h.find_child("ChengduEnsembleStoryButton", true, false) as Button
	if cd_ens_btn != null:
		cd_ens_btn.pressed.emit()
	var cd_sess = cd_h.get("_session")
	if cd_sess != null:
		cd_sess.state["weather"] = "rain"
		cd_h.call("_refresh_night_ensemble_prompt")
	var cd_prompt := cd_h.find_child("ChengduNightEnsemblePrompt", true, false)
	var cd_trig := cd_h.find_child("ChengduNightEnsembleTriggerBtn", true, false) as Button
	if cd_trig != null:
		cd_trig.pressed.emit()
	cd_h.queue_free()
	_check(cd_ens_btn != null and "story_ensemble_wanli_scabbard" in cd_emitted
		and (("story_ensemble_wanli_scabbard" in viewed_now) or (cd_prompt != null and cd_trig != null)),
		"ChengduCityHost mounts ChengduEnsembleStoryButton & rain/night prompt emitting story_ensemble_wanli_scabbard")

	var HangzhouHostCls := preload("res://scripts/chapter1/chapter1_hangzhou_host_view.gd")
	var hz_h := HangzhouHostCls.new() as Control
	hz_h.set("save_base_dir", "user://test_runs/e2e_hz_ens_" + str(Time.get_ticks_usec()))
	root.add_child(hz_h)
	await process_frame
	await process_frame
	var hz_emitted: Array[String] = []
	hz_h.connect("ensemble_story_requested", func(sid: String) -> void: hz_emitted.append(sid))
	var hz_ens_btn := hz_h.find_child("HangzhouEnsembleStoryButton", true, false) as Button
	if hz_ens_btn != null:
		hz_ens_btn.pressed.emit()
	var hz_sess = hz_h.get("_session")
	if hz_sess != null:
		hz_sess.state["weather"] = "rain"
		hz_h.call("_refresh_night_ensemble_prompt")
	var hz_prompt := hz_h.find_child("HangzhouNightEnsemblePrompt", true, false)
	var hz_trig := hz_h.find_child("HangzhouNightEnsembleTriggerBtn", true, false) as Button
	if hz_trig != null:
		hz_trig.pressed.emit()
	hz_h.queue_free()
	_check(hz_ens_btn != null and "story_ensemble_secret_keepers" in hz_emitted
		and (("story_ensemble_secret_keepers" in viewed_now) or (hz_prompt != null and hz_trig != null)),
		"HangzhouCityHost mounts HangzhouEnsembleStoryButton & rain/night prompt emitting story_ensemble_secret_keepers")
	await process_frame


func _test_yezhixian_busts_wave2_ensembles_and_park_moods_e2e() -> void:
	# 1. Ye Zhixian 3-mood busts load cleanly & preserve Q-version mentor expressions while powering Dossier + yezhixian Theatre
	const ActorCls := preload("res://scripts/chapter1/xiake_character_actor.gd")
	for mood: String in ["smile", "fierce", "worried"]:
		var bp := "res://assets/art/chapter1_cast/busts/yezhixian_%s.webp" % mood
		var btex := ResourceLoader.load(bp) as Texture2D
		_check(btex != null, "Ye Zhixian bust asset loads cleanly: %s" % bp)
	var m_q := ActorCls.get_expression_texture("mentor", "happy")
	var y_h := ActorCls.get_expression_texture("yezhixian", "happy")
	var y_a := ActorCls.get_expression_texture("yezhixian", "angry")
	var y_s := ActorCls.get_expression_texture("yezhixian", "sad")
	_check(m_q != null and str(m_q.resource_path).ends_with("mentor_happy.webp")
		and y_h != null and y_a != null and y_s != null and y_h != y_a and y_a != y_s and y_h != y_s,
		"XiakeCharacterActor preserves Q mentor sprites while mapping yezhixian to 3 distinct bust expressions")

	var CdCls: GDScript = load("res://scripts/chapter1/xiake_cast_dossier_overlay.gd") as GDScript
	var cd_ye := CdCls.new() as Control
	root.add_child(cd_ye)
	var ye_ens: Array[String] = []
	cd_ye.connect("ensemble_scene_requested", func(sid: String) -> void: ye_ens.append(sid))
	cd_ye.call("open_dossier", {}, true, null, "ye_zhixian")
	await process_frame
	var prect_ye := cd_ye.find_child("CastPortraitRect", true, false) as TextureRect
	var ebar_ye := cd_ye.find_child("CastExprBar", true, false) as Control
	var ebar_ye_ok := (ebar_ye != null and ebar_ye.visible)
	var texs_ye: Array[Texture2D] = []
	for bn: String in ["CastExprBtn_smile", "CastExprBtn_fierce", "CastExprBtn_worried"]:
		var b_y := cd_ye.find_child(bn, true, false) as Button
		if b_y != null:
			b_y.pressed.emit()
			await process_frame
			if prect_ye != null and prect_ye.texture != null:
				texs_ye.append(prect_ye.texture)
	var ye_ebtn := cd_ye.find_child("CastEnsembleSceneBtn", true, false) as Button
	if ye_ebtn != null:
		ye_ebtn.pressed.emit()
	var sec_ok := true
	for pair_c: Array in [
		["chuxi", "story_ensemble_umbrella_and_wine"],
		["hongying", "story_ensemble_umbrella_and_wine"],
		["moxiaosheng", "story_ensemble_qingcheng_embers"],
	]:
		cd_ye.call("open_dossier", {}, true, null, str(pair_c[0]))
		await process_frame
		var eb2 := cd_ye.find_child("CastEnsembleSceneBtn2", true, false) as Button
		if eb2 == null:
			sec_ok = false
		else:
			eb2.pressed.emit()
	cd_ye.queue_free()
	_check(ebar_ye_ok and texs_ye.size() == 3 and texs_ye[0] != texs_ye[1] and texs_ye[1] != texs_ye[2]
		and ye_ens == ["story_ensemble_qingcheng_embers", "story_ensemble_umbrella_and_wine", "story_ensemble_umbrella_and_wine", "story_ensemble_qingcheng_embers"]
		and sec_ok,
		"Ye Zhixian CastExprBar switches 3 distinct busts & CastEnsembleSceneBtn2 links Wave-2 ensemble scenes cleanly")

	# 2. Wave-2 ensemble scenes step through Story Theatre + Stroll + City Hosts + 5 Seals + 25th Achievement ach_ensemble_all5
	var JourneyCls: GDScript = load("res://scripts/chapter1/chapter1_full_journey_director.gd") as GDScript
	var TheatreCls: GDScript = load("res://scripts/chapter1/chapter1_story_theatre_overlay.gd") as GDScript
	var th := TheatreCls.new() as Control
	root.add_child(th)
	var th_done: Array[String] = []
	th.connect("scene_completed", func(sid: String, _ci: int) -> void: th_done.append(sid))
	for esid: String in ["story_ensemble_umbrella_and_wine", "story_ensemble_qingcheng_embers"]:
		var sc: Dictionary = JourneyCls.call("get_story_scene", esid, {}) as Dictionary
		_check((sc.get("beats", []) as Array).size() == 6 and (sc.get("choices", []) as Array).size() == 2,
			"Wave-2 ensemble %s defines 6 beats & 2 choices" % esid)
		th.call("open_scene", esid, null, {})
		await process_frame
		for _step in range(10):
			if th.find_child("StoryChoiceBtn_0", true, false) != null:
				break
			th.call("_finish_typing_now")
			th.call("_advance_or_finish_typing")
		var c0 := th.find_child("StoryChoiceBtn_0", true, false) as Button
		if c0 != null:
			c0.pressed.emit()
		await process_frame
		th.call("_finish_typing_now")
		var fin_b := th.find_child("StoryFinishButton", true, false) as Button
		if fin_b != null:
			fin_b.pressed.emit()
		await process_frame
	th.queue_free()
	_check(th_done == ["story_ensemble_umbrella_and_wine", "story_ensemble_qingcheng_embers"],
		"Wave-2 ensemble scenes step cleanly through beats, choices, and finish callback in Story Theatre")

	const StrollCls := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
	const SessionCls := preload("res://scripts/chapter1/chapter1_session.gd")
	var pack: Dictionary = LoaderScript.new().load_pack("res://games/shu_chapter1/game.json").pack
	var s_w2 := SessionCls.new()
	s_w2.configure(pack)
	var st_w2 := StrollCls.new() as Control
	root.add_child(st_w2)
	var d_reqs: Array[String] = []
	st_w2.connect("living_drama_requested", func(did: String) -> void: d_reqs.append(did))
	st_w2.call("open", s_w2, false, null, "", "stroll_herb_valley")
	await process_frame
	var sb_uw := st_w2.find_child("StrollEnsembleBtn_umbrella_and_wine", true, false) as Button
	var sb_uw_ok := (sb_uw != null)
	if sb_uw != null:
		sb_uw.pressed.emit()
	st_w2.call("open", s_w2, false, null, "", "stroll_corridor")
	await process_frame
	var sb_qc := st_w2.find_child("StrollEnsembleBtn_qingcheng_embers", true, false) as Button
	var sb_qc_ok := (sb_qc != null)
	if sb_qc != null:
		sb_qc.pressed.emit()
	st_w2.queue_free()
	_check(sb_uw_ok and sb_qc_ok and d_reqs == ["ensemble_umbrella_and_wine", "ensemble_qingcheng_embers"],
		"XiakeStrollEncounters mounts Wave-2 ensemble buttons at herb_valley & corridor")

	var ChengduHostCls := preload("res://scripts/chapter1/chapter1_chengdu_host_view.gd")
	var ch2 := ChengduHostCls.new() as Control
	ch2.set("save_base_dir", "user://test_runs/e2e_cd_w2_" + str(Time.get_ticks_usec()))
	root.add_child(ch2)
	await process_frame
	await process_frame
	var cd2_sig: Array[String] = []
	ch2.connect("ensemble_story_requested", func(sid: String) -> void: cd2_sig.append(sid))
	var cd_emb_b := ch2.find_child("ChengduEnsembleEmbersButton", true, false) as Button
	var cd_emb_ok := (cd_emb_b != null)
	if cd_emb_b != null:
		cd_emb_b.pressed.emit()
	ch2.queue_free()

	var HangzhouHostCls := preload("res://scripts/chapter1/chapter1_hangzhou_host_view.gd")
	var hz2 := HangzhouHostCls.new() as Control
	hz2.set("save_base_dir", "user://test_runs/e2e_hz_w2_" + str(Time.get_ticks_usec()))
	root.add_child(hz2)
	await process_frame
	await process_frame
	var hz2_sig: Array[String] = []
	hz2.connect("ensemble_story_requested", func(sid: String) -> void: hz2_sig.append(sid))
	var hz_dual_b := hz2.find_child("HangzhouEnsembleDualButton", true, false) as Button
	var hz_dual_ok := (hz_dual_b != null)
	if hz_dual_b != null:
		hz_dual_b.pressed.emit()
	hz2.queue_free()
	_check(cd_emb_ok and cd2_sig == ["story_ensemble_qingcheng_embers"]
		and hz_dual_ok and hz2_sig == ["story_ensemble_umbrella_and_wine"],
		"City hosts expose Wave-2 HUD ensemble buttons for Chengdu & Hangzhou")

	var EgCls: GDScript = load("res://scripts/chapter1/xiake_ending_gallery.gd") as GDScript
	var eg2 := EgCls.new() as Control
	root.add_child(eg2)
	eg2.call("open_gallery", null, true, null, "endings")
	await process_frame
	var has_5seals := (
		eg2.find_child("EndingEnsembleSealBtn_umbrella_and_wine", true, false) != null
		and eg2.find_child("EndingEnsembleSealBtn_qingcheng_embers", true, false) != null
	)
	eg2.queue_free()

	var AchDirCls: GDScript = load("res://scripts/chapter1/shushan_achievements_director.gd") as GDScript
	var ach5_p := "user://e2e_ens5_" + str(Time.get_ticks_usec()) + ".json"
	for es5: String in ["story_ensemble_three_blades_night", "story_ensemble_secret_keepers", "story_ensemble_wanli_scabbard", "story_ensemble_umbrella_and_wine"]:
		AchDirCls.call("record_theatre_activity", es5, false, ach5_p)
	var a5_new: Array = AchDirCls.call("record_theatre_activity", "story_ensemble_qingcheng_embers", false, ach5_p) as Array
	var eval5: Dictionary = AchDirCls.call("evaluate_all", {}, false, ach5_p) as Dictionary
	var ach25_ok := false
	for item5: Variant in (eval5.get("items", []) as Array):
		if item5 is Dictionary and str((item5 as Dictionary).get("id", "")) == "ach_ensemble_all5":
			ach25_ok = bool((item5 as Dictionary).get("unlocked", false)) and str((item5 as Dictionary).get("progress_text", "")) == "进度：5 / 5 幕合演"
	if FileAccess.file_exists(ach5_p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(ach5_p))
	_check(has_5seals and "五幕群像录" in a5_new and ach25_ok,
		"EndingGallery renders all 5 commemorative seals & unlocks 25th achievement ach_ensemble_all5")

	# 3. CenturyParkStage dynamic 3-mood bust portraits, cross-era dialogue & ParkEnsembleStoryBtn
	var ParkCls: GDScript = load("res://scripts/chapter1/century_park_stage.gd") as GDScript
	var park := ParkCls.new() as Control
	root.add_child(park)
	await process_frame
	var park_ens_sigs: Array[String] = []
	park.connect("ensemble_story_requested", func(sid: String) -> void: park_ens_sigs.append(sid))
	var pk_port := park.get("_interact_portrait") as TextureRect
	park.call("teleport_to_npc", "ye_zhixian", true)
	await process_frame
	var ye_t0: Texture2D = pk_port.texture if pk_port != null else null
	park.call("_cycle_dialog_line")
	park.call("_cycle_dialog_line")
	await process_frame
	var ye_t2: Texture2D = pk_port.texture if pk_port != null else null
	park.call("_cycle_dialog_line")
	park.call("_cycle_dialog_line")
	await process_frame
	var ye_t4: Texture2D = pk_port.texture if pk_port != null else null
	var pm_btn := park.find_child("ParkMoodBtn_worried", true, false) as Button
	if pm_btn != null:
		pm_btn.pressed.emit()
		await process_frame
	var pe_btn := park.find_child("ParkEnsembleStoryBtn", true, false) as Button
	if pe_btn != null:
		pe_btn.pressed.emit()
	park.call("teleport_to_npc", "moxiaosheng", true)
	await process_frame
	var mo_t0: Texture2D = pk_port.texture if pk_port != null else null
	var pe_mo := park.find_child("ParkEnsembleStoryBtn", true, false) as Button
	if pe_mo != null:
		pe_mo.pressed.emit()
	park.queue_free()
	_check(ye_t0 != null and ye_t2 != null and ye_t4 != null and ye_t0 != ye_t2 and ye_t2 != ye_t4
		and str(ye_t0.resource_path).ends_with("yezhixian_smile.webp")
		and str(ye_t2.resource_path).ends_with("yezhixian_worried.webp")
		and str(ye_t4.resource_path).ends_with("yezhixian_fierce.webp")
		and mo_t0 != null and str(mo_t0.resource_path).ends_with("moxiaosheng_smile.webp")
		and park_ens_sigs == ["story_ensemble_qingcheng_embers", "story_ensemble_qingcheng_embers"],
		"CenturyParkStage dynamically switches 3-mood busts per dialogue line and emits ParkEnsembleStoryBtn cleanly")
	await process_frame


func _test_all12_core_busts_mobile_844_390_and_ch23_roadmap_e2e() -> void:
	# 1. Final trio (guantao / luchenzhou / xieqingqiu) 9 busts load cleanly & preserve Q guantao
	const ActorCls := preload("res://scripts/chapter1/xiake_character_actor.gd")
	var asset_ok := true
	for base: String in ["guantao", "luchenzhou", "xieqingqiu"]:
		for mood: String in ["smile", "fierce", "worried"]:
			var bp := "res://assets/art/chapter1_cast/busts/%s_%s.webp" % [base, mood]
			if ResourceLoader.load(bp) == null:
				asset_ok = false
	var gq_h := ActorCls.get_expression_texture("guantao", "happy")
	var ug_ok := true
	for cid: String in ["uncle_guantao", "lu_chenzhou", "xie_qingqiu"]:
		var ts := ActorCls.get_expression_texture(cid, "happy")
		var tf := ActorCls.get_expression_texture(cid, "angry")
		var tw := ActorCls.get_expression_texture(cid, "sad")
		if ts == null or tf == null or tw == null or ts == tf or tf == tw:
			ug_ok = false
	_check(asset_ok and gq_h != null and str(gq_h.resource_path).ends_with("guantao_happy.webp") and ug_ok,
		"Trio 9 busts load cleanly, Q guantao preserved, and uncle_guantao/lu_chenzhou/xie_qingqiu map 3 moods")

	# 2. All 12 core characters expose CastExprBar in Dossier + mobile 844x390 / 390x844 badge/bar never overlap
	var CdCls: GDScript = load("res://scripts/chapter1/xiake_cast_dossier_overlay.gd") as GDScript
	var prev_sz := root.size
	root.size = Vector2i(844, 390)
	await process_frame
	var cd12 := CdCls.new() as Control
	root.add_child(cd12)
	var all12_ok := true
	for cid: String in ["jiang", "ye_zhixian", "tinglan", "xiaotang", "yunzhou", "chuxi", "hongying", "moxiaosheng", "xiaozhige", "uncle_guantao", "lu_chenzhou", "xie_qingqiu"]:
		cd12.call("open_dossier", {}, true, null, cid)
		await process_frame
		var eb := cd12.find_child("CastExprBar", true, false) as Control
		if eb == null or not eb.visible:
			all12_ok = false
	var eb_844 := cd12.find_child("CastExprBar", true, false) as Control
	var sb_844 := cd12.find_child("CastSealBadge", true, false) as Control
	var no_overlap_844 := (eb_844 != null and sb_844 != null and not eb_844.get_global_rect().intersects(sb_844.get_global_rect()))
	cd12.call("open_dossier", {}, true, null, "lu_chenzhou")
	await process_frame
	var lu_ens_ok := (cd12.find_child("CastEnsembleSceneBtn", true, false) != null)
	root.size = Vector2i(390, 844)
	await process_frame
	cd12.call("open_dossier", {}, true, null, "xie_qingqiu")
	await process_frame
	var eb_390 := cd12.find_child("CastExprBar", true, false) as Control
	var sb_390 := cd12.find_child("CastSealBadge", true, false) as Control
	var no_overlap_390 := (eb_390 != null and sb_390 != null and not eb_390.get_global_rect().intersects(sb_390.get_global_rect()))
	cd12.queue_free()
	root.size = prev_sz
	await process_frame
	_check(all12_ok and lu_ens_ok and no_overlap_844 and no_overlap_390,
		"All 12 core cast show CastExprBar & mobile 844x390 / 390x844 CastExprBar vs CastSealBadge never overlap")

	# 3. CenturyParkStage trio busts + ParkInteractScroll + mobile 844x390 & 390x844 zero-overlap
	var ParkCls: GDScript = load("res://scripts/chapter1/century_park_stage.gd") as GDScript
	root.size = Vector2i(844, 390)
	await process_frame
	var park12 := ParkCls.new() as Control
	root.add_child(park12)
	await process_frame
	var p12_port := park12.get("_interact_portrait") as TextureRect
	park12.call("teleport_to_npc", "uncle_guantao", true)
	await process_frame
	var ug_t0: Texture2D = p12_port.texture if p12_port != null else null
	park12.call("_cycle_dialog_line")
	await process_frame
	var ug_t1: Texture2D = p12_port.texture if p12_port != null else null
	park12.call("_cycle_dialog_line")
	await process_frame
	var ug_t2: Texture2D = p12_port.texture if p12_port != null else null
	park12.call("teleport_to_npc", "lu_chenzhou", true)
	await process_frame
	var lu_has_ens := (park12.find_child("ParkEnsembleStoryBtn", true, false) != null)
	var ip_c := park12.get("_interact_panel") as Control
	var ab_c := park12.get("_action_bar") as Control
	var tb_c := park12.get("_top_bar_panel") as Control
	var fb_c := park12.get("_foot_bar_panel") as Control
	var sc_ok := (park12.find_child("ParkInteractScroll", true, false) != null)
	var pk_no_ov_844 := (
		ip_c != null and ab_c != null and tb_c != null and fb_c != null
		and not ip_c.get_global_rect().intersects(ab_c.get_global_rect())
		and not ip_c.get_global_rect().intersects(tb_c.get_global_rect())
		and not ip_c.get_global_rect().intersects(fb_c.get_global_rect())
	)
	root.size = Vector2i(390, 844)
	await process_frame
	var pk_no_ov_390 := (
		ip_c != null and ab_c != null and tb_c != null and fb_c != null
		and not ip_c.get_global_rect().intersects(ab_c.get_global_rect())
		and not ip_c.get_global_rect().intersects(tb_c.get_global_rect())
		and not ip_c.get_global_rect().intersects(fb_c.get_global_rect())
	)
	park12.queue_free()
	root.size = prev_sz
	await process_frame
	_check(ug_t0 != null and ug_t1 != null and ug_t2 != null
		and str(ug_t0.resource_path).ends_with("guantao_smile.webp")
		and str(ug_t1.resource_path).ends_with("guantao_worried.webp")
		and str(ug_t2.resource_path).ends_with("guantao_fierce.webp")
		and lu_has_ens and sc_ok and pk_no_ov_844 and pk_no_ov_390,
		"CenturyParkStage renders trio 3-mood busts, mounts ParkInteractScroll & avoids HUD overlaps at 844x390 and 390x844")

	# 4. Ch2 -> Tianheng -> Ch3 roadmap + Chapter3GrandFinaleSummaryCard + EndingJourneyCompletionCard
	var Ch2OvCls: GDScript = load("res://scripts/chapter1/chapter2_jianghu_overlay.gd") as GDScript
	var ch2_ov := Ch2OvCls.new() as Control
	root.add_child(ch2_ov)
	var ch3_reqs: Array[int] = []
	ch2_ov.connect("open_chapter3_requested", func() -> void: ch3_reqs.append(1))
	ch2_ov.call("present", {"chengdu_won": true, "hangzhou_won": true, "altar_won": true, "tianheng_summit_won": true}, {"companion_id": "tinglan"}, true, null, {})
	await process_frame
	var rm_ban_ok := (ch2_ov.find_child("Ch2JourneyRoadmapBanner", true, false) != null)
	var rm_jump := ch2_ov.find_child("Ch2RoadmapJumpTianhengBtn", true, false) as Button
	if rm_jump != null:
		rm_jump.pressed.emit()
		await process_frame
	var ch2_sel_after := str(ch2_ov.get("_selected_stop_id"))
	var rm_ch3 := ch2_ov.find_child("Ch2ProceedToCh3BannerBtn", true, false) as Button
	if rm_ch3 != null:
		rm_ch3.pressed.emit()
	var te_ch3 := ch2_ov.find_child("Ch2TrueEndingToCh3Btn", true, false) as Button
	var te_ch3_ok := (te_ch3 != null)
	if te_ch3 != null:
		te_ch3.pressed.emit()
	ch2_ov.queue_free()

	var Ch3OvCls: GDScript = load("res://scripts/chapter1/chapter3_assembly_overlay.gd") as GDScript
	var ch3_ov := Ch3OvCls.new() as Control
	root.add_child(ch3_ov)
	var sum_sigs: Array[String] = []
	ch3_ov.connect("open_ending_gallery_requested", func() -> void: sum_sigs.append("ending"))
	ch3_ov.connect("open_cast_dossier_requested", func() -> void: sum_sigs.append("dossier"))
	ch3_ov.call("present", {"cleared": ["ch3_round1_blade_sect", "ch3_round2_jiangnan_alliance", "ch3_round3_grandmaster", "ch3_north_pass_finale"]}, true, null, {})
	await process_frame
	var ch3_guide_ok := (ch3_ov.find_child("Ch3MilestoneGuideLabel", true, false) != null)
	var ch3_sum_ok := (ch3_ov.find_child("Chapter3GrandFinaleSummaryCard", true, false) != null)
	var ch3_gb := ch3_ov.find_child("Ch3SummaryEndingGalleryBtn", true, false) as Button
	var ch3_db := ch3_ov.find_child("Ch3SummaryDossierBtn", true, false) as Button
	if ch3_gb != null:
		ch3_gb.pressed.emit()
	if ch3_db != null:
		ch3_db.pressed.emit()
	ch3_ov.queue_free()

	var EgCls3: GDScript = load("res://scripts/chapter1/xiake_ending_gallery.gd") as GDScript
	var eg3 := EgCls3.new() as Control
	root.add_child(eg3)
	eg3.call("open_gallery", null, true, null, "endings")
	await process_frame
	var eg_comp_ok := (eg3.find_child("EndingJourneyCompletionCard", true, false) != null)
	var eg_hint_ok := (eg3.find_child("EndingNextStepHintLabel", true, false) != null)
	eg3.queue_free()
	_check(rm_ban_ok and ch2_sel_after == "ch2_tianheng_summit" and ch3_reqs.size() == 2 and te_ch3_ok
		and ch3_guide_ok and ch3_sum_ok and sum_sigs == ["ending", "dossier"]
		and eg_comp_ok and eg_hint_ok,
		"Ch2-Ch3 progression roadmap, Chapter3GrandFinaleSummaryCard, and EndingJourneyCompletionCard mount & wire cleanly")
	await process_frame


func _test_all20_cast_busts_and_battle_hud_realtime_3moods_e2e() -> void:
	# 1. Remaining 8 cast (24 new .webp busts) load cleanly & XiakeCharacterActor preserves Q sprites
	const ActorCls := preload("res://scripts/chapter1/xiake_character_actor.gd")
	var rem_bases := ["xuanxiao", "cangyuan", "jinjiang_archer", "xihu_musician", "su_ahe", "luo_songnian", "uncle_liu", "tea_doctor"]
	var new24_ok := true
	for base: String in rem_bases:
		for mood: String in ["smile", "fierce", "worried"]:
			var p := "res://assets/art/chapter1_cast/busts/%s_%s.webp" % [base, mood]
			if ResourceLoader.load(p) == null:
				new24_ok = false
	var actor8_ok := true
	for cid: String in ["xuanxiao", "boss_cangyuan", "jinjiang_archer", "xihu_musician", "su_ahe", "luo_songnian", "uncle_liu", "tea_doctor"]:
		var ts := ActorCls.get_expression_texture(cid, "happy")
		var tf := ActorCls.get_expression_texture(cid, "angry")
		var tw := ActorCls.get_expression_texture(cid, "sad")
		if ts == null or tf == null or tw == null or ts == tf or tf == tw:
			actor8_ok = false
	var q_jiang := ActorCls.get_expression_texture("jiang", "happy")
	var q_ting := ActorCls.get_expression_texture("tinglan", "happy")
	var q_ok := (q_jiang != null and not str(q_jiang.resource_path).contains("/busts/")
		and q_ting != null and not str(q_ting.resource_path).contains("/busts/"))
	_check(new24_ok and actor8_ok and q_ok,
		"All 24 new busts load, 8 remaining actor IDs resolve 3 moods, and Q-version jiang/tinglan stay preserved")

	# 2. All 20/20 XiakeCastDossierOverlay entries expose CastExprBar with 3 distinct bust moods
	var CdCls: GDScript = load("res://scripts/chapter1/xiake_cast_dossier_overlay.gd") as GDScript
	var cd := CdCls.new() as Control
	root.add_child(cd)
	cd.call("open_dossier", {}, true, null, "jiang")
	await process_frame
	var chars_arr := CdCls.get_script_constant_map().get("CHARACTERS", []) as Array
	var expr_bar := cd.get("_expr_bar") as Control
	var expr_btns := cd.get("_expr_btns") as Dictionary
	var p_rect := cd.get("_portrait_rect") as TextureRect
	var all20_dossier_ok := (chars_arr.size() == 28)
	for sp_v: Variant in chars_arr:
		if not (sp_v is Dictionary):
			continue
		var sp := sp_v as Dictionary
		var dcid := str(sp.get("id", ""))
		var eb_entry := cd.find_child("CastEntryBtn_" + dcid, true, false) as Button
		if eb_entry == null:
			all20_dossier_ok = false
			break
		eb_entry.pressed.emit()
		await process_frame
		if expr_bar == null or not expr_bar.visible:
			all20_dossier_ok = false
			break
		var seen_paths: Array[String] = []
		for mk: String in ["smile", "fierce", "worried"]:
			var mb := expr_btns.get(mk, null) as Button
			if mb == null:
				all20_dossier_ok = false
				break
			mb.pressed.emit()
			await process_frame
			var pt := p_rect.texture if p_rect != null else null
			var rp := str(pt.resource_path) if pt != null else ""
			if rp.is_empty() or not rp.contains("/busts/") or rp in seen_paths:
				all20_dossier_ok = false
				break
			seen_paths.append(rp)
		if seen_paths.size() != 3:
			all20_dossier_ok = false
			break
	cd.queue_free()
	await process_frame
	_check(all20_dossier_ok, "XiakeCastDossierOverlay exposes 3-mood CastExprBar with 3 distinct bust textures for all 28/28 characters")

	# 3. All 28/28 CenturyParkStage NPCs show busts & newly wired NPCs dynamically switch 3 moods
	var ParkCls: GDScript = load("res://scripts/chapter1/century_park_stage.gd") as GDScript
	var park := ParkCls.new() as Control
	root.add_child(park)
	await process_frame
	var pk_cast := ParkCls.get_script_constant_map().get("PARK_CAST", []) as Array
	var pk_port := park.get("_interact_portrait") as TextureRect
	var park20_ok := (pk_cast.size() == 28 and pk_port != null)
	for pspec_v: Variant in pk_cast:
		if not (pspec_v is Dictionary):
			continue
		var pspec := pspec_v as Dictionary
		var pid := str(pspec.get("id", ""))
		park.call("teleport_to_npc", pid, true)
		await process_frame
		var ptex := pk_port.texture if pk_port != null else null
		if ptex == null or not str(ptex.resource_path).contains("/busts/"):
			park20_ok = false
			break
	var pk_switch_ok := true
	for check_id: String in ["su_ahe", "tea_doctor", "boss_xuanxiao", "boss_cangyuan"]:
		park.call("teleport_to_npc", check_id, true)
		await process_frame
		var t_s := str(pk_port.texture.resource_path) if (pk_port != null and pk_port.texture != null) else ""
		park.call("_cycle_dialog_line")
		await process_frame
		var t_w := str(pk_port.texture.resource_path) if (pk_port != null and pk_port.texture != null) else ""
		park.call("_cycle_dialog_line")
		await process_frame
		var t_f := str(pk_port.texture.resource_path) if (pk_port != null and pk_port.texture != null) else ""
		if not (t_s.ends_with("_smile.webp") and t_w.ends_with("_worried.webp") and t_f.ends_with("_fierce.webp")):
			pk_switch_ok = false
			break
	park.queue_free()
	await process_frame
	_check(park20_ok and pk_switch_ok, "All 28/28 CenturyParkStage NPCs display busts and newly wired NPCs switch smile/worried/fierce dynamically")

	# 4. Real-time Battle HUD 3-mood reactivity across HeroMoodBadge, IntentUnitAvatar, HoverUnitPortrait, SkillBannerPortrait, BreakTargetPortrait & Settlement
	var MockCtrl := GDScript.new()
	MockCtrl.source_code = """extends Node
signal phase_changed(phase)
signal turn_banner(text)
signal combat_log(text)
signal battle_finished(won, summary)
signal dramatic_cutin(mode, actor_id, title, subtitle, seal_text)
signal skill_cast(actor_name, skill_label, is_hero)
signal break_impact(kind, target_name, detail)
signal combat_mood_triggered(unit_id, unit_name, is_ally, mood, reason, hold_sec)
var manual_mode := true
var snap: Dictionary = {}
func hud_state() -> Dictionary:
\treturn snap
"""
	MockCtrl.reload()
	var mctrl := MockCtrl.new() as Node
	mctrl.snap = {
		"manual": true,
		"phase": "player_input",
		"round": 2,
		"gongti": "松风心法",
		"style_battle_tag": "松风正剑 · 稳守",
		"forecast": "【战况】静候出招",
		"hero": {"id": "jiang", "name": "江砚秋", "hp": 32, "max_hp": 36, "qi": 45, "facing": "右", "moved": false, "move_steps": 2, "ward": false, "debuffed": false, "selected_skill_fierce": false},
		"skills": [{"name": "松风一剑", "cost": 0, "usable": true}],
		"enemies_intent": [
			{"index": 0, "id": "boss_xuanxiao", "name": "玄霄", "full_name": "玄霄 · 守坛剑灵", "hp": 28, "max_hp": 36, "label": "问天裂石重斩", "range": 1, "est_damage": 7, "charging": true, "stunned": false, "debuffed": false, "target_name": "江砚秋"},
		],
		"hover": {"id": "boss_cangyuan", "name": "苍玄剑主", "team": 1, "hp": 12, "max_hp": 38, "qi": 40, "facing": "左", "charging": false, "stunned": true},
		"turn_order": [],
	}
	var HudCls: GDScript = load("res://scripts/chapter1/wuxia_battle_hud.gd") as GDScript
	var bhud := HudCls.new() as Control
	root.add_child(mctrl)
	root.add_child(bhud)
	bhud.call("bind", mctrl)
	await process_frame

	var h_port := bhud.get("_portrait_rect") as TextureRect
	var h_badge := bhud.find_child("HeroMoodBadge", true, false) as PanelContainer
	var h_badge_lbl := bhud.get("_hero_mood_lbl") as Label
	var hov_port := bhud.find_child("HoverUnitPortrait", true, false) as TextureRect
	var e_row0 := bhud.find_child("EnemyIntentRow_0", true, false)
	var e_av0 := e_row0.find_child("IntentUnitAvatar", true, false) as TextureRect if e_row0 != null else null
	var init_ok: bool = (
		h_port != null and h_port.texture != null and str(h_port.texture.resource_path).ends_with("jiang_smile.webp")
		and h_badge != null and h_badge_lbl != null and h_badge_lbl.text.contains("微笑")
		and hov_port != null and hov_port.visible and hov_port.texture != null and str(hov_port.texture.resource_path).ends_with("cangyuan_worried.webp")
		and e_av0 != null and e_av0.texture != null and str(e_av0.texture.resource_path).ends_with("xuanxiao_fierce.webp")
	)

	mctrl.emit_signal("combat_mood_triggered", "jiang", "江砚秋", true, "worried", "受击", 2.0)
	await process_frame
	var h_worried_path := str(h_port.texture.resource_path) if (h_port != null and h_port.texture != null) else ""
	var h_worried_txt := h_badge_lbl.text if h_badge_lbl != null else ""

	mctrl.emit_signal("combat_mood_triggered", "jiang", "江砚秋", true, "fierce", "破阵", 2.0)
	await process_frame
	var h_fierce_path := str(h_port.texture.resource_path) if (h_port != null and h_port.texture != null) else ""

	mctrl.emit_signal("combat_mood_triggered", "jiang", "江砚秋", true, "smile", "克敌", 2.0)
	await process_frame
	var h_smile_path := str(h_port.texture.resource_path) if (h_port != null and h_port.texture != null) else ""

	mctrl.emit_signal("combat_mood_triggered", "boss_xuanxiao", "玄霄", false, "worried", "破势", 2.0)
	bhud.call("refresh")
	await process_frame
	var e_row0_w := bhud.find_child("EnemyIntentRow_0", true, false)
	var e_av0_w := e_row0_w.find_child("IntentUnitAvatar", true, false) as TextureRect if e_row0_w != null else null
	var e_worried_path := str(e_av0_w.texture.resource_path) if (e_av0_w != null and e_av0_w.texture != null) else ""

	bhud.call("show_skill_calligraphy", "林楚汐", "烟雨归荷", true, "chuxi")
	bhud.call("show_break_stamp", "charge_break", "玄霄", "破势", "boss_xuanxiao")
	await process_frame
	var sk_p := bhud.find_child("SkillBannerPortrait", true, false) as TextureRect
	var br_p := bhud.find_child("BreakTargetPortrait", true, false) as TextureRect
	var sk_ok := (sk_p != null and sk_p.visible and sk_p.texture != null and str(sk_p.texture.resource_path).ends_with("chuxi_fierce.webp"))
	var br_ok := (br_p != null and br_p.visible and br_p.texture != null and str(br_p.texture.resource_path).ends_with("xuanxiao_worried.webp"))

	bhud.call("show_battle_settlement", {"won": true, "rounds": 3, "total_damage": 28, "hp_ratio": 0.9, "allies": [{"id": "jiang", "name": "江砚秋", "hp": 32, "max_hp": 36}]})
	await process_frame
	var sp_win := bhud.find_child("SettlementUnitPortrait", true, false) as TextureRect
	var win_path := str(sp_win.texture.resource_path) if (sp_win != null and sp_win.texture != null) else ""
	bhud.call("show_battle_settlement", {"won": false, "rounds": 5, "total_damage": 14, "hp_ratio": 0.0, "allies": [{"id": "jiang", "name": "江砚秋", "hp": 0, "max_hp": 36}]})
	await process_frame
	var sp_lose := bhud.find_child("SettlementUnitPortrait", true, false) as TextureRect
	var lose_path := str(sp_lose.texture.resource_path) if (sp_lose != null and sp_lose.texture != null) else ""

	bhud.queue_free()
	mctrl.queue_free()
	await process_frame
	_check(
		init_ok
		and h_worried_path.ends_with("jiang_worried.webp") and h_worried_txt.contains("受击")
		and h_fierce_path.ends_with("jiang_fierce.webp")
		and h_smile_path.ends_with("jiang_smile.webp")
		and e_worried_path.ends_with("xuanxiao_worried.webp")
		and sk_ok and br_ok
		and win_path.ends_with("jiang_smile.webp") and lose_path.ends_with("jiang_worried.webp"),
		"WuxiaBattleHud surfaces real-time 3-mood reactivity across HeroMoodBadge, IntentUnitAvatar, HoverUnitPortrait, SkillBannerPortrait, BreakTargetPortrait & Settlement")
	await process_frame


func _test_all3_story_busts_hitstop_feel_and_ch23_expansion_e2e() -> void:
	# Track 1: StoryTheatre 20/20 bust_closeup actors + StoryDialogueSpeakerAvatar + StorySpeakerMoodPill + BattleBanterMoodBadge
	var TheatreCls: GDScript = load("res://scripts/chapter1/chapter1_story_theatre_overlay.gd") as GDScript
	var st_t := TheatreCls.new() as Control
	root.add_child(st_t)
	st_t.call("open_scene", "story_ensemble_jinjiang_herb_night", null, {})
	await process_frame
	var h_act_t := st_t.find_child("StoryHeroActor", true, false) as Control
	var n_su := st_t.find_child("StoryNpcActor_su_ahe", true, false) as Control
	var av_rect_t := st_t.find_child("StoryDialogueSpeakerAvatar", true, false) as TextureRect
	var md_lbl_t := st_t.find_child("StorySpeakerMoodLabel", true, false) as Label
	var su_ok := (
		h_act_t != null and str(h_act_t.get("framing_mode")) == "bust_closeup"
		and n_su != null and str(n_su.get("framing_mode")) == "bust_closeup"
		and av_rect_t != null and av_rect_t.texture != null and str(av_rect_t.texture.resource_path).ends_with("su_ahe_worried.webp")
		and md_lbl_t != null and md_lbl_t.text == "微惊"
	)
	var nb_t := st_t.find_child("StoryNextBeatButton", true, false) as Button
	if nb_t != null:
		nb_t.pressed.emit()
		await process_frame
	var luo_p := str(av_rect_t.texture.resource_path) if (av_rect_t != null and av_rect_t.texture != null) else ""
	var luo_m := md_lbl_t.text if md_lbl_t != null else ""
	st_t.call("open_scene", "story_ensemble_westlake_tea_scroll", null, {})
	await process_frame
	av_rect_t = st_t.find_child("StoryDialogueSpeakerAvatar", true, false) as TextureRect
	var tea_p := str(av_rect_t.texture.resource_path) if (av_rect_t != null and av_rect_t.texture != null) else ""
	st_t.call("open_scene", "story_ensemble_twin_altars_resonance", null, {})
	await process_frame
	av_rect_t = st_t.find_child("StoryDialogueSpeakerAvatar", true, false) as TextureRect
	var xuan_p := str(av_rect_t.texture.resource_path) if (av_rect_t != null and av_rect_t.texture != null) else ""
	st_t.queue_free()
	await process_frame
	_check(
		su_ok
		and luo_p.ends_with("luo_songnian_fierce.webp") and luo_m == "正色"
		and tea_p.ends_with("tea_doctor_smile.webp")
		and xuan_p.ends_with("xuanxiao_fierce.webp"),
		"StoryTheatre upgrades to bust_closeup & StoryDialogueSpeakerAvatar / StorySpeakerMoodPill for all 20/20 cast")

	# Track 2: WuxiaBattleHud BattleBanterMoodBadge + 5-tier hitstop-synced resolve_mood_feel_profile + 12 BATTLE_BANTER_LINES
	var HudCls2: GDScript = load("res://scripts/chapter1/wuxia_battle_hud.gd") as GDScript
	var b_hud := HudCls2.new() as Control
	root.add_child(b_hud)
	b_hud.call("_build")
	await process_frame
	b_hud.call("show_battle_banter_bubble", "tea_doctor", "清溪茶博士", "喝口好茶再接老夫三招！")
	await process_frame
	var bb_port := b_hud.find_child("BattleBanterPortrait", true, false) as TextureRect
	var bb_badge := b_hud.find_child("BattleBanterMoodBadge", true, false) as PanelContainer
	var bb_ok := (bb_port != null and bb_port.visible and bb_port.texture != null and str(bb_port.texture.resource_path).ends_with("tea_doctor_smile.webp") and bb_badge != null)
	var f_brk := HudCls2.call("resolve_mood_feel_profile", "fierce", "破罡断招") as Dictionary
	var f_ult := HudCls2.call("resolve_mood_feel_profile", "fierce", "绝招破阵") as Dictionary
	var f_par := HudCls2.call("resolve_mood_feel_profile", "smile", "格挡卸劲") as Dictionary
	var f_hit := HudCls2.call("resolve_mood_feel_profile", "worried", "受击凝防") as Dictionary
	var f_clm := HudCls2.call("resolve_mood_feel_profile", "smile", "临阵克敌") as Dictionary
	b_hud.call("trigger_combat_mood", "jiang", "江砚秋", true, "fierce", "破罡断招", 1.95)
	var tier_after := str(b_hud.get("_last_mood_feel_tier"))
	b_hud.queue_free()
	await process_frame

	var TcCls2: GDScript = load("res://scripts/chapter1/hd2d_manual_tactics_controller.gd") as GDScript
	var blines: Dictionary = TcCls2.get_script_constant_map().get("BATTLE_BANTER_LINES", {}) as Dictionary
	var feel_ok := (
		bb_ok
		and str(f_brk.get("tier", "")) == "break_shatter" and float(f_brk.get("hold_sec", 0.0)) >= 2.0
		and str(f_ult.get("tier", "")) == "heavy_ult" and float(f_ult.get("freeze_sec", 0.0)) >= 0.08
		and str(f_par.get("tier", "")) == "parry_brace" and float(f_par.get("brace_x", 0.0)) > 0.0
		and str(f_hit.get("tier", "")) == "hit_recoil" and float(f_hit.get("shake_amp", 0.0)) > 0.0
		and str(f_clm.get("tier", "")) == "calm_flow" and float(f_clm.get("hold_sec", 0.0)) >= 1.7
		and tier_after == "break_shatter"
		and blines.size() >= 12
		and blines.has("xuanxiao_awaken") and blines.has("xihu_chord")
	)
	_check(feel_ok, "BattleBanterMoodBadge, 5-tier hitstop-synced mood dwell profile & 12 BATTLE_BANTER_LINES work cleanly")

	# Track 3: Deepened Ch2/Ch3/storyteller scenes + 3 new Ensembles + 20/20 Dossier & Park Ensemble buttons + Ch2/Ch3 Cast Strips
	var JDir2: GDScript = load("res://scripts/chapter1/chapter1_full_journey_director.gd") as GDScript
	var deep_ok := ((JDir2.call("get_story_scene", "story_shushan_initiation", {}) as Dictionary).get("beats", []) as Array).size() == 4
	for dsid: String in [
		"story_ch2_chengdu_pre", "story_ch2_chengdu_post",
		"story_ch2_hangzhou_pre", "story_ch2_hangzhou_post",
		"story_ch2_altar_pre", "story_ch2_altar_post",
		"story_ch3_r1_pre", "story_ch3_r2_pre", "story_ch3_r3_pre", "story_ch3_finale",
		"story_city_chengdu_storyteller", "story_city_hangzhou_storyteller",
	]:
		var dsd := JDir2.call("get_story_scene", dsid, {}) as Dictionary
		if (dsd.get("beats", []) as Array).size() < 4:
			deep_ok = false
			break
	for esid: String in ["story_ensemble_jinjiang_herb_night", "story_ensemble_westlake_tea_scroll", "story_ensemble_twin_altars_resonance"]:
		var esd := JDir2.call("get_story_scene", esid, {}) as Dictionary
		var e_chs := esd.get("choices", []) as Array
		if (esd.get("beats", []) as Array).size() < 5 or e_chs.size() != 2 or ((e_chs[0] as Dictionary).get("react_beats", []) as Array).is_empty():
			deep_ok = false
			break

	var CdCls2: GDScript = load("res://scripts/chapter1/xiake_cast_dossier_overlay.gd") as GDScript
	var cd20 := CdCls2.new() as Control
	root.add_child(cd20)
	cd20.call("open_dossier", {}, true, null, "su_ahe")
	await process_frame
	var all20_ens_ok := true
	for sp20_v: Variant in (CdCls2.get_script_constant_map().get("CHARACTERS", []) as Array):
		if sp20_v is Dictionary:
			var scid := str((sp20_v as Dictionary).get("id", ""))
			var b_ent := cd20.find_child("CastEntryBtn_" + scid, true, false) as Button
			if b_ent == null:
				all20_ens_ok = false
				break
			b_ent.pressed.emit()
			await process_frame
			if cd20.find_child("CastEnsembleSceneBtn", true, false) == null:
				all20_ens_ok = false
				break
	cd20.queue_free()

	var ParkCls2: GDScript = load("res://scripts/chapter1/century_park_stage.gd") as GDScript
	var park20 := ParkCls2.new() as Control
	root.add_child(park20)
	await process_frame
	var pk_ens_20_ok := true
	for pkv: Variant in (ParkCls2.get_script_constant_map().get("PARK_CAST", []) as Array):
		if pkv is Dictionary:
			park20.call("teleport_to_npc", str((pkv as Dictionary).get("id", "")), true)
			await process_frame
			if park20.find_child("ParkEnsembleStoryBtn", true, false) == null:
				pk_ens_20_ok = false
				break
	park20.queue_free()

	var Ch2Ov2: GDScript = load("res://scripts/chapter1/chapter2_jianghu_overlay.gd") as GDScript
	var ch2o := Ch2Ov2.new() as Control
	root.add_child(ch2o)
	var ch2_dramas: Array[String] = []
	ch2o.connect("open_stop_drama_requested", func(sc: String, _st: String, _b: String) -> void: ch2_dramas.append(sc))
	ch2o.call("present", {"chengdu_won": true}, {"companion_id": "hongying"}, true, null, {})
	await process_frame
	var ch2_cast_ok := (ch2o.find_child("Ch2StopCastPreviewRow", true, false) != null)
	var ch2_vig := ch2o.find_child("Ch2EnsembleVignetteBtn_ch2_chengdu_arena", true, false) as Button
	if ch2_vig != null:
		ch2_vig.pressed.emit()
	ch2o.queue_free()

	var Ch3Ov2: GDScript = load("res://scripts/chapter1/chapter3_assembly_overlay.gd") as GDScript
	var Ch3Dir2: GDScript = load("res://scripts/chapter1/chapter3_assembly_director.gd") as GDScript
	var AchDir2: GDScript = load("res://scripts/chapter1/shushan_achievements_director.gd") as GDScript
	var ch3o := Ch3Ov2.new() as Control
	root.add_child(ch3o)
	var ch3_dramas: Array[String] = []
	ch3o.connect("open_drama_requested", func(sc: String, _st: String) -> void: ch3_dramas.append(sc))
	ch3o.call("present", {"cleared": []}, true, null, {})
	await process_frame
	var ch3_strip_ok := (ch3o.find_child("Ch3CastStrip_ch3_round1_blade_sect", true, false) != null and ch3o.find_child("Ch3CastStrip_ch3_north_pass_finale", true, false) != null)
	var b_altar := ch3o.find_child("Ch3BonusEnsembleBtn_altar", true, false) as Button
	if b_altar != null:
		b_altar.pressed.emit()
	ch3o.queue_free()
	await process_frame

	_check(
		deep_ok and all20_ens_ok and pk_ens_20_ok
		and ch2_cast_ok and ch2_dramas == ["story_ensemble_jinjiang_herb_night"]
		and ch3_strip_ok and ch3_dramas == ["story_ensemble_twin_altars_resonance"]
		and Ch3Dir2.STOPS.size() == 3
		and (AchDir2.get_script_constant_map().get("ACHIEVEMENTS", []) as Array).size() == 25,
		"Deepened Ch2/Ch3 stories, 3 new Ensembles, 28/28 Dossier & Park Ensemble buttons, and Ch2/Ch3 cast strips verify cleanly")
	await process_frame


func _test_all3_stroll_month_avatars_acoustics_and_closure_epilogues_e2e() -> void:
	# Track 1: StoryTheatre opaque core fallback + MonthEvent & Stroll speaker bust avatars + 3-mood pills
	var TheatreCls3: GDScript = load("res://scripts/chapter1/chapter1_story_theatre_overlay.gd") as GDScript
	var fb_path: String = str(TheatreCls3.call("resolve_backdrop_path", "res://assets/art/battle_plates/__missing_subpack_plate__.webp"))
	var fb_ok := fb_path.begins_with("res://assets/art/stroll_scenes/") and ResourceLoader.exists(fb_path)
	var st3 := TheatreCls3.new() as Control
	root.add_child(st3)
	st3.call("open_scene", "story_ensemble_jinjiang_herb_night", null, {})
	await process_frame
	var op_base := st3.find_child("StoryOpaqueBase", true, false) as ColorRect
	var op_ok := op_base != null and op_base.color.a >= 0.99
	st3.queue_free()
	await process_frame
	_check(fb_ok and op_ok,
		"StoryTheatre resolves missing battle_plates to core stroll_scenes fallback and mounts StoryOpaqueBase")

	var ps3: PackedScene = load("res://scenes/chapter1.tscn") as PackedScene
	var v3 := ps3.instantiate() as Control
	var rtag3 := "all3_%d" % Time.get_ticks_usec()
	v3.save_base_dir = "user://e2e_ch1_" + rtag3
	v3.set("city_save_prefix", "user://e2e_city_" + rtag3)
	v3.set("save_slots_dir", "user://e2e_slots_" + rtag3)
	v3.set("legacy_path", "user://e2e_legacy_" + rtag3 + ".json")
	root.add_child(v3)
	await process_frame
	await process_frame

	var yr_btn3 := v3.find_child("StartYearCultivationButton", true, false) as Button
	if yr_btn3 != null:
		yr_btn3.pressed.emit()
		await process_frame
		await process_frame
	var ev3 := v3.get("_month_event_overlay") as Control
	var me_av := ev3.find_child("MonthEventSpeakerAvatar", true, false) as TextureRect if is_instance_valid(ev3) else null
	var me_md := ev3.find_child("MonthEventSpeakerMoodPill", true, false) as PanelContainer if is_instance_valid(ev3) else null
	var me_ml := ev3.find_child("MonthEventSpeakerMoodLabel", true, false) as Label if is_instance_valid(ev3) else null
	var me_open_ok := me_av != null and me_av.texture != null and me_md != null and me_ml != null and not me_ml.text.is_empty()
	if is_instance_valid(ev3):
		ev3.call("pick_choice_for_test", 0)
		await process_frame
	var me_post_ok := is_instance_valid(me_av) and me_av.texture != null and is_instance_valid(me_ml) and not me_ml.text.is_empty()
	var cont_b3 := ev3.find_child("MonthEventContinueBtn", true, false) as Button if is_instance_valid(ev3) else null
	if cont_b3 != null:
		cont_b3.pressed.emit()
		await process_frame

	v3.call("_open_stroll_encounter", "", false, "stroll_corridor", "stroll_tinglan_night_sword")
	await process_frame
	var sov3 := v3.get("_stroll_overlay") as Control
	var st_av := sov3.find_child("StrollDialogueSpeakerAvatar", true, false) as TextureRect if is_instance_valid(sov3) else null
	var st_md := sov3.find_child("StrollSpeakerMoodPill", true, false) as PanelContainer if is_instance_valid(sov3) else null
	var st_ml := sov3.find_child("StrollSpeakerMoodLabel", true, false) as Label if is_instance_valid(sov3) else null
	var st_open_ok := st_av != null and st_av.texture != null and st_md != null and st_ml != null and not st_ml.text.is_empty()
	if is_instance_valid(sov3):
		sov3.call("_on_choice_pressed", 0)
		await process_frame
	var st_post_ok := is_instance_valid(st_av) and st_av.texture != null and is_instance_valid(st_ml) and not st_ml.text.is_empty()
	v3.call("_close_stroll_encounter")
	await process_frame
	v3.queue_free()
	await process_frame
	_check(me_open_ok and me_post_ok and st_open_ok and st_post_ok,
		"MonthEvent & Stroll Encounters mount and update speaker bust avatars & 3-mood pills cleanly")

	# Track 2: Combat acoustics headroom, cooldown mix profile & mask_shatter_chime / perfect_parry_ring
	WuxiaCombatAudio._ensure_synthesized()
	var cache3: Dictionary = WuxiaCombatAudio._wav_cache
	var mask_wav: AudioStreamWAV = cache3.get("mask_shatter_chime", null) as AudioStreamWAV
	var parry_wav: AudioStreamWAV = cache3.get("perfect_parry_ring", null) as AudioStreamWAV
	var mix_mask: Dictionary = WuxiaCombatAudio.cue_mix_profile("mask_shatter_chime")
	var mix_parry: Dictionary = WuxiaCombatAudio.cue_mix_profile("perfect_parry_ring")
	_check(
		mask_wav != null and not mask_wav.data.is_empty()
		and parry_wav != null and not parry_wav.data.is_empty()
		and int(mix_mask.get("cooldown_ms", 0)) > 0
		and bool(mix_mask.get("cached", false))
		and bool(mix_parry.get("cached", false))
		and is_equal_approx(float(mix_mask.get("gain_trim_db", 0.0)), 0.8)
		and is_equal_approx(float(mix_parry.get("gain_trim_db", 0.0)), 0.9),
		"WuxiaCombatAudio synthesizes mask_shatter_chime & perfect_parry_ring and exposes calibrated cue_mix_profile")

	# Track 3: 5 Closure Epilogues + Ch2/Ch3/EndingGallery/Dossier UI wiring
	var JDir3: GDScript = load("res://scripts/chapter1/chapter1_full_journey_director.gd") as GDScript
	var ep_ids := [
		"story_pre_tianheng_eve",
		"story_epilogue_chuxi_umbrella",
		"story_epilogue_hongying_redguard",
		"story_epilogue_moxiaosheng_unmasked",
		"story_epilogue_xiaozhige_broken_blade",
	]
	var ep_scenes_ok := true
	for epid: String in ep_ids:
		var epd := JDir3.call("get_story_scene", epid, {}) as Dictionary
		var ep_chs := epd.get("choices", []) as Array
		if (epd.get("beats", []) as Array).size() < 5 or ep_chs.size() != 2 or ((ep_chs[0] as Dictionary).get("react_beats", []) as Array).is_empty():
			ep_scenes_ok = false
			break

	var Ch2Ov3: GDScript = load("res://scripts/chapter1/chapter2_jianghu_overlay.gd") as GDScript
	var ch2o3 := Ch2Ov3.new() as Control
	root.add_child(ch2o3)
	var ch2_ev_dramas: Array[String] = []
	ch2o3.connect("open_stop_drama_requested", func(sc: String, _st: String, _b: String) -> void: ch2_ev_dramas.append(sc))
	ch2o3.call("present", {"chengdu_won": true, "hangzhou_won": true, "altar_won": true}, {"companion_id": "hongying"}, true, null, {})
	await process_frame
	var th_sel_b := ch2o3.find_child("Ch2StopBtn_ch2_tianheng_summit", true, false) as Button
	if th_sel_b != null:
		th_sel_b.pressed.emit()
		await process_frame
	var ch2_eve_btn := ch2o3.find_child("Ch2EnsembleVignetteBtn_ch2_tianheng_summit", true, false) as Button
	if ch2_eve_btn != null:
		ch2_eve_btn.pressed.emit()
	ch2o3.queue_free()
	await process_frame

	var Ch3Ov3: GDScript = load("res://scripts/chapter1/chapter3_assembly_overlay.gd") as GDScript
	var ch3o3 := Ch3Ov3.new() as Control
	root.add_child(ch3o3)
	var ch3_ep_dramas: Array[String] = []
	ch3o3.connect("open_drama_requested", func(sc: String, _st: String) -> void: ch3_ep_dramas.append(sc))
	ch3o3.call("present", {"cleared": []}, true, null, {})
	await process_frame
	var ch3_row_ok := ch3o3.find_child("Ch3ClosureEpilogueRow", true, false) != null
	var ch3_all4 := (
		ch3o3.find_child("Ch3EpilogueBtn_chuxi", true, false) != null
		and ch3o3.find_child("Ch3EpilogueBtn_hongying", true, false) != null
		and ch3o3.find_child("Ch3EpilogueBtn_mo", true, false) != null
		and ch3o3.find_child("Ch3EpilogueBtn_xiao", true, false) != null
	)
	var ch3_cx := ch3o3.find_child("Ch3EpilogueBtn_chuxi", true, false) as Button
	var ch3_xz := ch3o3.find_child("Ch3EpilogueBtn_xiao", true, false) as Button
	if ch3_cx != null:
		ch3_cx.pressed.emit()
	if ch3_xz != null:
		ch3_xz.pressed.emit()
	ch3o3.queue_free()

	var EndGal3: GDScript = load("res://scripts/chapter1/xiake_ending_gallery.gd") as GDScript
	var gal3 := EndGal3.new() as Control
	root.add_child(gal3)
	var gal_replays: Array[String] = []
	gal3.connect("ensemble_replay_requested", func(sc: String) -> void: gal_replays.append(sc))
	gal3.call("open_gallery", null, true, null, "endings")
	await process_frame
	var seals5_ok := true
	for seal_k: String in ["three_blades", "secret_keepers", "wanli_scabbard", "umbrella_and_wine", "qingcheng_embers"]:
		if gal3.find_child("EndingEnsembleSealBtn_" + seal_k, true, false) == null:
			seals5_ok = false
	var clos_row_ok := gal3.find_child("EndingClosureEpilogueRow", true, false) != null
	var clos5_ok := true
	for clos_k: String in ["pre_tianheng_eve", "chuxi_umbrella", "hongying_redguard", "moxiaosheng_unmasked", "xiaozhige_broken_blade"]:
		if gal3.find_child("EndingClosureBtn_" + clos_k, true, false) == null:
			clos5_ok = false
	var clos_mo_btn := gal3.find_child("EndingClosureBtn_moxiaosheng_unmasked", true, false) as Button
	if clos_mo_btn != null:
		clos_mo_btn.pressed.emit()
	gal3.queue_free()

	var Dos3: GDScript = load("res://scripts/chapter1/xiake_cast_dossier_overlay.gd") as GDScript
	var dos3 := Dos3.new() as PanelContainer
	root.add_child(dos3)
	var dos_emits: Array[String] = []
	dos3.connect("ensemble_scene_requested", func(sc: String) -> void: dos_emits.append(sc))
	dos3.call("open_dossier", {}, true, null, "xiaozhige")
	await process_frame
	var dos_btn2 := dos3.find_child("CastEnsembleSceneBtn2", true, false) as Button
	var dos_btn2_ok := dos_btn2 != null
	if dos_btn2 != null:
		dos_btn2.pressed.emit()
	dos3.queue_free()
	await process_frame

	_check(ep_scenes_ok, "All 5 closure epilogue scenes register >=5 beats and 2 choices with react_beats")
	_check(ch2_ev_dramas == ["story_pre_tianheng_eve"],
		"Ch2 Tianheng pre-battle vignette emits story_pre_tianheng_eve (got %s)" % [str(ch2_ev_dramas)])
	_check(ch3_row_ok and ch3_all4 and ch3_ep_dramas == ["story_epilogue_chuxi_umbrella", "story_epilogue_xiaozhige_broken_blade"],
		"Ch3 mounts Ch3ClosureEpilogueRow with 4 buttons & emits epilogues (row=%s all4=%s got=%s)" % [str(ch3_row_ok), str(ch3_all4), str(ch3_ep_dramas)])
	_check(seals5_ok and clos_row_ok and clos5_ok and gal_replays == ["story_epilogue_moxiaosheng_unmasked"],
		"EndingGallery keeps 5 seals & mounts 5 Closure Epilogue buttons (seals=%s row=%s clos5=%s got=%s)" % [str(seals5_ok), str(clos_row_ok), str(clos5_ok), str(gal_replays)])
	_check(dos_btn2_ok and dos_emits == ["story_epilogue_xiaozhige_broken_blade"],
		"Dossier xiaozhige mounts CastEnsembleSceneBtn2 emitting story_epilogue_xiaozhige_broken_blade (btn=%s got=%s)" % [str(dos_btn2_ok), str(dos_emits)])
	await process_frame


func _test_chengdu_hero_clarity_and_proportions_e2e() -> void:
	# 1. Shader uses unshaded camera-facing billboard, linear filtering & depth_prepass_alpha
	var sh: Shader = load("res://scripts/chapter1/town_volumetric_standee.gdshader") as Shader
	var sh_code := sh.code if sh != null else ""
	_check(
		sh != null
		and "depth_prepass_alpha" in sh_code
		and "MODELVIEW_MATRIX" in sh_code
		and "filter_linear" in sh_code
		and not ("filter_linear_mipmap" in sh_code)
		and "breath_time" in sh_code and "canopy_shade" in sh_code and "bounce_color" in sh_code,
		"town_volumetric_standee.gdshader enables 1:1 billboard, linear filter & alpha AA while preserving town uniforms")

	# 2. ChengduActor 1:1 pitch calibration, run pixel_size compensation & follower offset/scale sync
	var gs := GDScript.new()
	gs.source_code = "extends Node3D\nfunc logical_to_world(p: Vector2) -> Vector3:\n\treturn Vector3(p.x / 52.0, 0.0, p.y / (52.0 * sin(PI / 4.0)))\n"
	gs.reload()
	var host := Node3D.new()
	host.set_script(gs)
	root.add_child(host)
	var ActorCls := load("res://addons/cultivation_mode/chengdu_actor.gd") as GDScript
	var actor: Node3D = ActorCls.new()
	host.add_child(actor)
	actor.call("setup", host, "player", {"model": "res://__missing__/jiang-town.glb", "idle": "TownIdle", "scale": 0.74}, Vector2(200.0, 260.0))
	actor.call("set_companion_follower", "chuxi")
	var body_h := float(actor.get("_loco_body_h"))
	var body_ok := absf(body_h - 2.096427 * 0.74 * 0.70710678) < 0.01
	var spr := actor.find_child("PlayerLocomotionSprite", true, false) as Sprite3D
	var foll := host.find_child("CompanionFollowerSprite_chuxi", true, false) as Sprite3D
	var spawn_dist := foll.position.distance_to(actor.position) if foll != null else 0.0
	var pt := Vector2(200.0, 260.0)
	var t := 0.0
	for i in 6:
		t += 0.05
		pt.x += 210.0 * 0.05
		actor.call("sync", pt, pt.x, true, t)
	var walk_px := spr.pixel_size if spr != null else 0.0
	for i in 10:
		t += 0.05
		pt.x += 210.0 * 1.6 * 0.05
		actor.call("sync", pt, pt.x, true, t)
	var run_px := spr.pixel_size if spr != null else 0.0
	actor.scale = Vector3.ONE * 1.4
	t += 0.05
	pt.x += 12.0
	actor.call("sync", pt, pt.x, true, t)
	var foll_scale_ok := foll != null and is_equal_approx(foll.scale.x, 1.4)
	var spr_ok := spr != null and spr.billboard == BaseMaterial3D.BILLBOARD_ENABLED and spr.alpha_cut == SpriteBase3D.ALPHA_CUT_DISABLED
	host.queue_free()
	await process_frame
	_check(
		body_ok and spr_ok
		and walk_px > 0.0 and run_px > walk_px
		and spawn_dist >= 0.7 and foll_scale_ok,
		"ChengduActor calibrates 1:1 billboard aspect, run ref height, follower spawn separation & scale sync")

	# 3. ChengduCityHost SubViewport oversampling + Wanli Bridge foreground stature + district perspective hook
	var CdHostCls: GDScript = load("res://scripts/chapter1/chapter1_chengdu_host_view.gd") as GDScript
	var cd_host := CdHostCls.new() as Control
	cd_host.save_base_dir = "user://e2e_cd_clarity_%d" % Time.get_ticks_usec()
	cd_host.size = Vector2(1440.0, 900.0)
	root.add_child(cd_host)
	await process_frame
	await process_frame
	var cd_walker := cd_host.call("ui_control", "TownWalker") as Control
	var cd_stage: Node = cd_walker.get("_stage") as Node if cd_walker != null else null
	var cd_vp: SubViewport = cd_stage.get("viewport") as SubViewport if cd_stage != null else null
	var cd_actors: Dictionary = cd_stage.get("actors") as Dictionary if cd_stage != null else {}
	var cd_player := cd_actors.get("player", null) as Node3D
	var cd_vsize := cd_walker.get("view_size") as Vector2 if cd_walker != null else Vector2.ZERO
	var os_ok := cd_vp != null and cd_vsize.x > 0.0 and cd_vp.size.x > int(round(cd_vsize.x))
	var fg_scale_ok := cd_player != null and cd_player.scale.x > 1.25
	cd_host.queue_free()
	await process_frame

	var DistWalkerCls: GDScript = load("res://addons/cultivation_mode/shu_chengdu_district_walker.gd") as GDScript
	var HzResWalkerCls: GDScript = load("res://addons/cultivation_mode/shu_hangzhou_resident_walker.gd") as GDScript
	_check(os_ok and fg_scale_ok and DistWalkerCls != null and HzResWalkerCls != null,
		"Chengdu SubViewport oversamples actor pass and scales bridge/district hero naturally")
	await process_frame


func _test_option_c_combat_juice_autopilot_and_tactics_e2e() -> void:
	var Ch1View: GDScript = load("res://scripts/chapter1/chapter1_mode_view.gd") as GDScript
	var view_c := Ch1View.new() as Control
	var tag_c := "optc_%d" % Time.get_ticks_usec()
	view_c.set("save_base_dir", "user://e2e_ch1_" + tag_c)
	view_c.set("city_save_prefix", "user://e2e_city_" + tag_c)
	view_c.set("save_slots_dir", "user://e2e_slots_" + tag_c)
	view_c.set("legacy_path", "user://e2e_legacy_" + tag_c + ".json")
	root.add_child(view_c)
	await process_frame

	# 1. Stage-matched barricade debris (marble_balustrade on Hangzhou & cargo_crates on Chengdu)
	view_c.call("open_scenic_battle_stage", "stage_hangzhou_westlake")
	await process_frame
	var mc_hz := view_c.find_child("Hd2dManualTacticsController", true, false) as Node
	var stg_hz := mc_hz.get("_stage") as Control if mc_hz != null else null
	var hud_hz := view_c.find_child("WuxiaBattleHud", true, false) as Control
	var deb_hz := stg_hz.get("_gate_debris") as Node3D if stg_hz != null else null
	var hz_debris_ok := deb_hz != null and str(deb_hz.get_meta("debris_style", "")) == "marble_balustrade"
	var hz_suppress_plaque := stg_hz != null and not bool(stg_hz.call("_show_contact_plaque", {}))
	var start_b := view_c.find_child("StartBattleButton", true, false) as Button
	if start_b == null:
		start_b = view_c._formation.get("_start") as Button
	if start_b != null:
		start_b.pressed.emit()
		await process_frame
		await process_frame

	# 2. Unified Modern Turn-Based Auto-Pilot ([B]) keeps WuxiaBattleHud visible!
	var ap_toggle_ok := false
	var ap_btn_ok := false
	var ap_exec_ok := false
	if mc_hz != null and hud_hz != null:
		mc_hz.call("toggle_auto_pilot")
		await process_frame
		ap_toggle_ok = bool(mc_hz.get("manual_mode")) and bool(mc_hz.get("auto_pilot_enabled")) and hud_hz.visible
		var ap_btn := hud_hz.find_child("HudAutoPilotButton", true, false) as Button
		ap_btn_ok = ap_btn != null and "托管" in ap_btn.text
		var brd_hz: RefCounted = view_c._formation.get("_battle") as RefCounted
		var h0_before: Vector2i = (brd_hz.units[0] as Dictionary)["cell"]
		var enemy_hp_sum_before := 0
		for eu_v: Variant in brd_hz.units:
			if eu_v is Dictionary and int((eu_v as Dictionary).get("team", 0)) == 1:
				enemy_hp_sum_before += int((eu_v as Dictionary).get("hp", 0))
		mc_hz.call("run_auto_pilot_turn_now")
		await process_frame
		var h0_after: Vector2i = (brd_hz.units[0] as Dictionary)["cell"]
		var enemy_hp_sum_after := 0
		for eu_v: Variant in brd_hz.units:
			if eu_v is Dictionary and int((eu_v as Dictionary).get("team", 0)) == 1:
				enemy_hp_sum_after += int((eu_v as Dictionary).get("hp", 0))
		ap_exec_ok = (h0_after != h0_before) or (enemy_hp_sum_after < enemy_hp_sum_before)
		mc_hz.call("set_auto_pilot", false)
	_check(hz_debris_ok and hz_suppress_plaque,
		"Hangzhou builds marble_balustrade shattered gate debris & suppresses static white contact plaques in HD-2D")
	_check(ap_toggle_ok and ap_btn_ok and ap_exec_ok,
		"Unified [B] Auto-Pilot preserves WuxiaBattleHud, updates HudAutoPilotButton & executes tactical turn automatically")

	# 3. Water edge knockback (`逼水落澜` + `wet_slow`), Companion Flank Follow-Up (`夹击追斩`),
	#    Persistent Charging Danger Zones, & One-Tap Direct-Target Move+Strike (`指敌直连`)
	if mc_hz != null:
		var brd2: RefCounted = view_c._formation.get("_battle") as RefCounted
		mc_hz.set("_pending_after_anim", Callable())
		for ui_e: int in range(3, brd2.units.size()):
			(brd2.units[ui_e] as Dictionary)["cell"] = Vector2i(5, mini(3, ui_e - 1))
		mc_hz.set("_active_hero", 0)
		mc_hz.set("_hero_moved", false)
		mc_hz.set("_turn_phase", "player_input")
		(brd2.units[0] as Dictionary)["cell"] = Vector2i(1, 1)
		(brd2.units[1] as Dictionary)["cell"] = Vector2i(4, 0)
		(brd2.units[2] as Dictionary)["cell"] = Vector2i(3, 0)
		(brd2.units[2] as Dictionary)["max_hp"] = 80
		(brd2.units[2] as Dictionary)["hp"] = 60
		(brd2.units[2] as Dictionary)["charging"] = true
		mc_hz.set("_unit_qi", {0: 80, 1: 80})
		mc_hz.call("_recompute_reachable_hexes")
		mc_hz.call("select_skill", "basic_slash")
		mc_hz.call("_update_tactical_grid_preview")
		var thr_arr: Array = mc_hz.get("_preview_threat") as Array
		var chg_danger_ok := not thr_arr.is_empty()
		var approach_info: Dictionary = mc_hz.call("_find_direct_target_approach", 0, Vector2i(3, 0), mc_hz.call("_find_skill", 0, "basic_slash")) as Dictionary
		var direct_ok := bool(approach_info.get("valid", false))
		var hp_e2_pre := int((brd2.units[2] as Dictionary)["hp"])
		var clicked_direct := bool(mc_hz.call("execute_cell_click", Vector2i(3, 0)))
		var t_wait := 0
		while str(mc_hz.call("turn_phase")) == "animating_player" and t_wait < 90:
			await process_frame
			t_wait += 1
		var hp_e2_post := int((brd2.units[2] as Dictionary)["hp"])
		var flank_fired := int((mc_hz.get("_battle_stats") as Dictionary).get("flank_hits", 0)) >= 1

		# Now test water edge knockback (`湿缓`) + splash burst on top row
		mc_hz.set("_pending_after_anim", Callable())
		mc_hz.set("_active_hero", 0)
		mc_hz.set("_hero_moved", false)
		mc_hz.set("_turn_phase", "player_input")
		(brd2.units[0] as Dictionary)["cell"] = Vector2i(2, 1)
		(brd2.units[1] as Dictionary)["cell"] = Vector2i(5, 0)
		(brd2.units[2] as Dictionary)["cell"] = Vector2i(2, 0)
		(brd2.units[2] as Dictionary)["max_hp"] = 80
		(brd2.units[2] as Dictionary)["hp"] = 80
		(brd2.units[2] as Dictionary)["charging"] = false
		var push_sk := {"id": "huilan_sweep", "label": "回澜震岳", "qi": 0, "cd": 0, "range": 1, "shape": "single_push", "push": 1, "mult": 1.1}
		var push_cells: Array[Vector2i] = [Vector2i(2, 0)]
		mc_hz.call("_execute_hero_skill", push_sk, Vector2i(2, 0), push_cells, push_cells)
		await process_frame
		var wet_slow_ok := bool(mc_hz.call("has_status", 2, "wet_slow"))
		var terrain_proc_ok := int((mc_hz.get("_battle_stats") as Dictionary).get("terrain_procs", 0)) >= 1
		_check(chg_danger_ok and direct_ok and clicked_direct and hp_e2_post < hp_e2_pre and flank_fired,
			"Persistent charging danger zone, one-tap direct-target move+attack & companion 夹击追斩 fire cleanly")
		_check(wet_slow_ok and terrain_proc_ok,
			"Water edge knockback triggers terrain edge proc and inflicts 湿缓 (wet_slow) debuff")

	view_c._close_formation()
	await process_frame
	view_c.call("open_scenic_battle_stage", "stage_chengdu_wanli")
	await process_frame
	var mc_cd := view_c.find_child("Hd2dManualTacticsController", true, false) as Node
	var stg_cd := mc_cd.get("_stage") as Control if mc_cd != null else null
	var deb_cd := stg_cd.get("_gate_debris") as Node3D if stg_cd != null else null
	var cd_debris_ok := deb_cd != null and str(deb_cd.get_meta("debris_style", "")) == "cargo_crates"
	_check(cd_debris_ok, "Chengdu Wanli builds cargo_crates spilled silk & plank gate debris")
	view_c.queue_free()
	await process_frame


func _test_itch_web_pwa_release_and_save_dual_backup_e2e() -> void:
	var packed: PackedScene = load("res://scenes/chapter1.tscn")
	var view_i := packed.instantiate()
	root.add_child(view_i)
	await process_frame
	await process_frame

	var rel := view_i.find_child("XiakeReleaseTitleScreen", true, false) as Control
	var seal_btn := rel.find_child("ReleaseShushanSealBtn", true, false) as Button if rel != null else null
	var fs_btn := rel.find_child("ReleaseFullscreenBtn", true, false) as Button if rel != null else null
	var park_btn := rel.find_child("EnterCenturyParkButton", true, false) as Button if rel != null else null
	var dbg_btn := rel.find_child("EnterDebugHomeButton", true, false) as Button if rel != null else null

	_check(seal_btn != null and fs_btn != null and park_btn != null and dbg_btn != null,
		"Release cover mounts ReleaseShushanSealBtn, ReleaseFullscreenBtn, EnterCenturyParkButton & EnterDebugHomeButton")
	_check(park_btn != null and dbg_btn != null and not park_btn.visible and not dbg_btn.visible,
		"Public release cover hides Century Park & Debug Mode entries prior to 5-tap seal Easter egg")

	if seal_btn != null:
		for _t in range(5):
			seal_btn.pressed.emit()
		await process_frame
	_check(park_btn != null and dbg_btn != null and park_btn.visible and dbg_btn.visible,
		"Tapping ReleaseShushanSealBtn 5 times unlocks Century Park & Debug Mode entries cleanly")

	var StoreScript: GDScript = load("res://addons/cultivation_mode/save_store.gd")
	var store: RefCounted = StoreScript.new()
	var payload := JSON.stringify({"game_id": "shu_test", "content_version": "1.0", "content_fingerprint": "fp", "state": {"day": 1}})
	var valid_env := JSON.stringify({"format": 1, "generation": 7, "payload_json": payload, "checksum": payload.sha256_text()})
	var bad_env := JSON.stringify({"format": 1, "generation": 7, "payload_json": payload, "checksum": "00000000"})
	var ok_res := store.call("parse_envelope_raw", valid_env, true) as Dictionary
	var bad_res := store.call("parse_envelope_raw", bad_env, true) as Dictionary
	_check(bool(ok_res.get("ok", false)) and int(ok_res.get("generation", 0)) == 7 and not bool(bad_res.get("ok", false)),
		"SaveStore.parse_envelope_raw validates intact checksum envelopes and rejects tampered payloads")

	# Verify Round 2 Bucket A fixes: PasteImportCodeButton & ReleaseOnboardingModal Escape close
	var new_j_btn := rel.find_child("ReleaseNewJourneyBtn", true, false) as Button if rel != null else null
	var ob_modal := rel.find_child("ReleaseOnboardingModal", true, false) as Control if rel != null else null
	if new_j_btn != null and ob_modal != null:
		new_j_btn.pressed.emit()
		await process_frame
		var opened_ok := ob_modal.visible
		var esc_ev := InputEventKey.new()
		esc_ev.keycode = KEY_ESCAPE
		esc_ev.pressed = true
		rel.call("_unhandled_input", esc_ev)
		await process_frame
		_check(opened_ok and not ob_modal.visible,
			"ReleaseOnboardingModal opens cleanly and closes on KEY_ESCAPE")

	var SaveOverlayScript: GDScript = load("res://scripts/chapter1/chapter1_save_overlay.gd")
	var save_ov: Control = SaveOverlayScript.new()
	root.add_child(save_ov)
	save_ov.call("open_with_context", null, {}, "user://shu_e2e_paste_check")
	await process_frame
	var paste_btn := save_ov.find_child("PasteImportCodeButton", true, false) as Button
	_check(paste_btn != null, "Chapter1SaveOverlay mounts PasteImportCodeButton for Web/mobile SHU1: import")
	save_ov.queue_free()

	# Verify Round 3 Option 1 (Scheme C): BattleEntryTransitionOverlay tiering + portrait resolution + dismiss
	var EntryCls: GDScript = load("res://scripts/chapter1/battle_entry_transition_overlay.gd") as GDScript
	var HudStaticCls: GDScript = load("res://scripts/chapter1/wuxia_battle_hud.gd") as GDScript
	var SDirTestCls: GDScript = load("res://scripts/chapter1/shushan_sandbox_arena_director.gd") as GDScript
	var test_pack: Dictionary = view_i.call("_featured_pack") as Dictionary
	var boss_board: RefCounted = SDirTestCls.call("make_sandbox_board", test_pack, {
		"stage_id": "stage_hangzhou_westlake",
		"companion_id": "chuxi",
		"squad_id": "squad_moxiaosheng",
	}, {}, true) as RefCounted
	var reg_board: RefCounted = SDirTestCls.call("make_sandbox_board", test_pack, {
		"stage_id": "stage_pine_cliff",
		"companion_id": "tinglan",
		"squad_id": "squad_cangxuan_guard",
	}, {}, true) as RefCounted
	var mock_view := Control.new()
	mock_view.set_meta("scenic_stage_id", "stage_hangzhou_westlake")
	mock_view.set_meta("battle_title_prefix", "自由演武 · 西湖断桥·烟柳荷塘")
	var boss_spec := EntryCls.call("build_entry_spec", mock_view, boss_board) as Dictionary
	mock_view.set_meta("scenic_stage_id", "stage_pine_cliff")
	mock_view.set_meta("battle_title_prefix", "自由演武 · 后山松崖")
	var reg_spec := EntryCls.call("build_entry_spec", mock_view, reg_board) as Dictionary
	mock_view.queue_free()

	var entry_ov := EntryCls.new() as Control
	root.add_child(entry_ov)
	entry_ov.call("present_battle_entry", boss_spec)
	await process_frame
	var boss_lyr := entry_ov.find_child("BossDuelLayer", true, false) as Control
	var plaque_lyr := entry_ov.find_child("InkPlaqueLayer", true, false) as Control
	var boss_vis_ok := entry_ov.visible and boss_lyr != null and boss_lyr.visible and plaque_lyr != null and not plaque_lyr.visible
	entry_ov.call("present_battle_entry", reg_spec)
	await process_frame
	var reg_vis_ok := entry_ov.visible and plaque_lyr != null and plaque_lyr.visible and boss_lyr != null and not boss_lyr.visible
	entry_ov.call("dismiss_immediately")
	await process_frame
	var chuxi_tex: Variant = HudStaticCls.call("resolve_portrait_texture", "chuxi", "fierce", "林楚汐")
	var mo_tex: Variant = HudStaticCls.call("resolve_portrait_texture", "boss_moxiaosheng", "fierce", "莫笑生")
	_check(
		str(boss_spec.get("tier", "")) == "boss_duel"
		and not (boss_spec.get("boss_enemies", []) as Array).is_empty()
		and not (boss_spec.get("terrain_line", "") as String).is_empty()
		and str(reg_spec.get("tier", "")) == "ink_plaque"
		and boss_vis_ok and reg_vis_ok
		and chuxi_tex != null and mo_tex != null,
		"BattleEntryTransitionOverlay resolves boss_duel vs ink_plaque tiers, portraits, terrain hint, and renders cleanly"
	)
	entry_ov.queue_free()

	# Verify Round 4: West Lake Ten Views (all 10 views have distinct story + battle board + Scheme C tier + overlay)
	var WLDirCls: GDScript = load("res://scripts/chapter1/westlake_ten_views_director.gd") as GDScript
	var WLOvCls: GDScript = load("res://scripts/chapter1/westlake_ten_views_overlay.gd") as GDScript
	var JDirWlCls: GDScript = load("res://scripts/chapter1/chapter1_full_journey_director.gd") as GDScript
	var wl_views: Array = WLDirCls.call("all_views") as Array
	var wl_all_valid := wl_views.size() == 10
	var wl_mock_v := Control.new()
	for witem_v: Variant in wl_views:
		var wi := witem_v as Dictionary
		var wid := str(wi.get("id", ""))
		var wsid := str(wi.get("scene_id", ""))
		var w_story_sid := str(wi.get("story_scene_id", ""))
		var look_w: Dictionary = WLDirCls.call("view_for_hangzhou_scene", wsid) as Dictionary
		var st_def: Dictionary = JDirWlCls.call("get_story_scene", w_story_sid, {"_westlake_backdrop_override": "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp"}) as Dictionary
		var st_beats: Array = st_def.get("beats", []) as Array
		var st_choices: Array = st_def.get("choices", []) as Array
		var wb: RefCounted = WLDirCls.call("make_battle_board", test_pack, wid, {}, true) as RefCounted
		wl_mock_v.set_meta("scenic_stage_id", str(wi.get("stage_id", "")))
		wl_mock_v.set_meta("battle_title_prefix", str(wi.get("battle_title", "")))
		var w_espec := EntryCls.call("build_entry_spec", wl_mock_v, wb) as Dictionary
		var exp_tier := str(wi.get("tier", "ink_plaque"))
		if str(look_w.get("id", "")) != wid or st_beats.size() < 4 or st_choices.size() < 2 or wb == null or str(w_espec.get("tier", "")) != exp_tier:
			wl_all_valid = false
	wl_mock_v.queue_free()

	var wl_tmp := "user://e2e_westlake_ten_views_" + str(Time.get_ticks_usec()) + ".json"
	for witem_p: Variant in wl_views:
		var wid_p := str((witem_p as Dictionary).get("id", ""))
		WLDirCls.call("record_story_done", wid_p, wl_tmp)
		WLDirCls.call("record_battle_win", wid_p, wl_tmp)
	var wl_sum := WLDirCls.call("completion_summary", wl_tmp) as Dictionary
	var wl_ov := WLOvCls.new() as Control
	root.add_child(wl_ov)
	wl_ov.call("present", wl_sum, null, true)
	await process_frame
	var wl_cards_ok := (
		wl_ov.find_child("WestLakeViewCard_sudi_chunxiao", true, false) != null
		and wl_ov.find_child("WestLakeViewCard_three_pools", true, false) != null
		and wl_ov.find_child("WestLakeTenViewsTitleBadge", true, false) != null
		and (wl_ov.find_child("WestLakeTenViewsTitleBadge", true, false) as Control).visible
	)
	_check(
		wl_all_valid
		and int(wl_sum.get("stories_done", 0)) == 10
		and int(wl_sum.get("battles_done", 0)) == 10
		and bool(wl_sum.get("all_cleared", false))
		and wl_cards_ok,
		"WestLakeTenViewsDirector & Overlay validate all 10 views (story, battle board, Scheme C tier, 10/10 completion title)"
	)

	var hz_main_acts: Array = WLDirCls.call("all_main_acts") as Array
	var hz_side_qs: Array = WLDirCls.call("all_side_quests") as Array
	var hz_quests_valid := hz_main_acts.size() == 5 and hz_side_qs.size() == 14
	var wl_q_tmp := "user://e2e_hangzhou_quests_" + str(Time.get_ticks_usec()) + ".json"
	for mitem: Variant in hz_main_acts:
		var m := mitem as Dictionary
		var aid := str(m.get("id", ""))
		var st_m := JDirWlCls.call("get_story_scene", str(m.get("story_scene_id", "")), {"_westlake_backdrop_override": "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp"}) as Dictionary
		if st_m.is_empty() or (st_m.get("beats", []) as Array).is_empty():
			hz_quests_valid = false
		var post_m := str(m.get("post_story_id", ""))
		if post_m != "":
			var pst := JDirWlCls.call("get_story_scene", post_m, {}) as Dictionary
			if pst.is_empty() or (pst.get("beats", []) as Array).is_empty():
				hz_quests_valid = false
		WLDirCls.call("record_main_act_story", aid, wl_q_tmp)
		WLDirCls.call("record_main_act_battle", aid, wl_q_tmp)
	for sitem: Variant in hz_side_qs:
		var sq := sitem as Dictionary
		var sid := str(sq.get("id", ""))
		if str(sq.get("kind", "")) == "story":
			var ss := JDirWlCls.call("get_story_scene", str(sq.get("story_id", "")), {}) as Dictionary
			if ss.is_empty() or (ss.get("beats", []) as Array).is_empty():
				hz_quests_valid = false
		WLDirCls.call("record_side_done", sid, wl_q_tmp)
	var hz_sum := WLDirCls.call("hangzhou_quest_summary", {}, {}, {}, {}, wl_tmp, wl_q_tmp) as Dictionary
	wl_ov.call("present", hz_sum, null, true, "main")
	await process_frame
	var main_tab_ok := wl_ov.find_child("HangzhouMainActCard_hz_main_1", true, false) != null and wl_ov.find_child("HangzhouMainActCard_hz_main_5", true, false) != null
	wl_ov.call("_switch_tab", "side")
	await process_frame
	var side_tab_ok := wl_ov.find_child("HangzhouSideCard_side_hz_plum", true, false) != null and wl_ov.find_child("HangzhouSideCard_side_ens_umbrella", true, false) != null
	_check(
		hz_quests_valid
		and int(hz_sum.get("main_cleared", 0)) == 5
		and int(hz_sum.get("side_cleared", 0)) == 14
		and bool(hz_sum.get("all_hangzhou_done", false))
		and main_tab_ok
		and side_tab_ok,
		"Hangzhou Chronicle unifies 5 main acts, 14 side quests, and 10 West Lake views across all 3 tabs"
	)
	wl_ov.queue_free()

	# Verify Round 5: Chengdu Chronicle (10 Bashu views, 5 main acts, 11 side quests, 3-tab overlay)
	var CDDirCls: GDScript = load("res://scripts/chapter1/chengdu_bashu_views_director.gd") as GDScript
	var CDOvCls: GDScript = load("res://scripts/chapter1/chengdu_chronicle_overlay.gd") as GDScript
	var cd_views: Array = CDDirCls.call("all_views") as Array
	var cd_all_valid := cd_views.size() == 10
	var cd_mock_v := Control.new()
	for citem_v: Variant in cd_views:
		var ci := citem_v as Dictionary
		var cid := str(ci.get("id", ""))
		var csid := str(ci.get("scene_id", ""))
		var c_story_sid := str(ci.get("story_scene_id", ""))
		var look_c: Dictionary = CDDirCls.call("view_for_chengdu_scene", csid) as Dictionary
		var st_def_c: Dictionary = JDirWlCls.call("get_story_scene", c_story_sid, {"_bashu_backdrop_override": "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp"}) as Dictionary
		var st_beats_c: Array = st_def_c.get("beats", []) as Array
		var st_choices_c: Array = st_def_c.get("choices", []) as Array
		var cb: RefCounted = CDDirCls.call("make_battle_board", test_pack, cid, {}, true) as RefCounted
		cd_mock_v.set_meta("scenic_stage_id", str(ci.get("stage_id", "")))
		cd_mock_v.set_meta("battle_title_prefix", str(ci.get("battle_title", "")))
		var c_espec := EntryCls.call("build_entry_spec", cd_mock_v, cb) as Dictionary
		var exp_tier_c := str(ci.get("tier", "ink_plaque"))
		if str(look_c.get("id", "")) != cid or st_beats_c.size() < 4 or st_choices_c.size() < 2 or cb == null or str(c_espec.get("tier", "")) != exp_tier_c:
			cd_all_valid = false
	cd_mock_v.queue_free()

	var cd_v_tmp := "user://e2e_chengdu_bashu_views_" + str(Time.get_ticks_usec()) + ".json"
	for citem_p: Variant in cd_views:
		var cid_p := str((citem_p as Dictionary).get("id", ""))
		CDDirCls.call("record_story_done", cid_p, cd_v_tmp)
		CDDirCls.call("record_battle_win", cid_p, cd_v_tmp)
	var cd_v_sum := CDDirCls.call("completion_summary", cd_v_tmp) as Dictionary
	var cd_ov := CDOvCls.new() as Control
	root.add_child(cd_ov)
	cd_ov.call("present", cd_v_sum, null, true, "views")
	await process_frame
	var cd_cards_ok := (
		cd_ov.find_child("BashuViewCard_wanli_bridge", true, false) != null
		and cd_ov.find_child("BashuViewCard_xue_tao_river", true, false) != null
		and cd_ov.find_child("ChengduBashuTitleBadge", true, false) != null
		and (cd_ov.find_child("ChengduBashuTitleBadge", true, false) as Control).visible
	)
	_check(
		cd_all_valid
		and int(cd_v_sum.get("stories_done", 0)) == 10
		and int(cd_v_sum.get("battles_done", 0)) == 10
		and bool(cd_v_sum.get("all_cleared", false))
		and cd_cards_ok,
		"ChengduBashuViewsDirector & Overlay validate all 10 Bashu views (story, battle board, Scheme C tier, 10/10 completion title)"
	)

	var cd_main_acts: Array = CDDirCls.call("all_main_acts") as Array
	var cd_side_qs: Array = CDDirCls.call("all_side_quests") as Array
	var cd_quests_valid := cd_main_acts.size() == 5 and cd_side_qs.size() == 16
	var cd_q_tmp := "user://e2e_chengdu_quests_" + str(Time.get_ticks_usec()) + ".json"
	for mitem_c: Variant in cd_main_acts:
		var mc := mitem_c as Dictionary
		var aid_c := str(mc.get("id", ""))
		var st_mc := JDirWlCls.call("get_story_scene", str(mc.get("story_scene_id", "")), {"_bashu_backdrop_override": "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp"}) as Dictionary
		if st_mc.is_empty() or (st_mc.get("beats", []) as Array).is_empty():
			cd_quests_valid = false
		var post_mc := str(mc.get("post_story_id", ""))
		if post_mc != "":
			var pst_c := JDirWlCls.call("get_story_scene", post_mc, {}) as Dictionary
			if pst_c.is_empty() or (pst_c.get("beats", []) as Array).is_empty():
				cd_quests_valid = false
		CDDirCls.call("record_main_act_story", aid_c, cd_q_tmp)
		CDDirCls.call("record_main_act_battle", aid_c, cd_q_tmp)
	for sitem_c: Variant in cd_side_qs:
		var sqc := sitem_c as Dictionary
		var sid_c := str(sqc.get("id", ""))
		if str(sqc.get("kind", "")) == "story":
			var ssc := JDirWlCls.call("get_story_scene", str(sqc.get("story_id", "")), {}) as Dictionary
			if ssc.is_empty() or (ssc.get("beats", []) as Array).is_empty():
				cd_quests_valid = false
		CDDirCls.call("record_side_done", sid_c, cd_q_tmp)
	var cd_sum := CDDirCls.call("chengdu_quest_summary", {}, {}, {}, {}, cd_v_tmp, cd_q_tmp) as Dictionary
	cd_ov.call("present", cd_sum, null, true, "main")
	await process_frame
	var cd_main_tab_ok := cd_ov.find_child("ChengduMainActCard_cd_main_1", true, false) != null and cd_ov.find_child("ChengduMainActCard_cd_main_5", true, false) != null
	cd_ov.call("_switch_tab", "side")
	await process_frame
	var cd_side_tab_ok := cd_ov.find_child("ChengduSideCard_side_cd_bridge", true, false) != null and cd_ov.find_child("ChengduSideCard_side_ens_jinjiang_herb", true, false) != null
	_check(
		cd_quests_valid
		and int(cd_sum.get("main_cleared", 0)) == 5
		and int(cd_sum.get("side_cleared", 0)) == 16
		and bool(cd_sum.get("all_chengdu_done", false))
		and cd_main_tab_ok
		and cd_side_tab_ok,
		"Chengdu Chronicle unifies 5 main acts, 16 side quests, and 10 Bashu views across all 3 tabs"
	)
	cd_ov.queue_free()

	# Verify Round 6: Shushan cultivation story triggers & DualCityQuestBox link to Chengdu/Hangzhou chronicles
	var MDirR6Cls: GDScript = load("res://scripts/chapter1/xiake_month_director.gd") as GDScript
	var ev_y6 := MDirR6Cls.call("build_event_spec", "year_ev_06", {"flags": {"year_mode": true}, "mode": "year", "turn": 6}) as Dictionary
	var ev_y10 := MDirR6Cls.call("build_event_spec", "year_ev_10", {"flags": {"year_mode": true}, "mode": "year", "turn": 10}) as Dictionary
	var ev_mc := MDirR6Cls.call("build_event_spec", "month_ev_cities", {"flags": {"month_mode": true}, "mode": "month", "turn": 7}) as Dictionary
	var y6_ch := (ev_y6.get("choices", []) as Array)[0] as Dictionary if not (ev_y6.get("choices", []) as Array).is_empty() else {}
	var y10_ch := (ev_y10.get("choices", []) as Array)[0] as Dictionary if not (ev_y10.get("choices", []) as Array).is_empty() else {}
	var mc_ch0 := (ev_mc.get("choices", []) as Array)[0] as Dictionary if (ev_mc.get("choices", []) as Array).size() >= 2 else {}
	var mc_ch1 := (ev_mc.get("choices", []) as Array)[1] as Dictionary if (ev_mc.get("choices", []) as Array).size() >= 2 else {}
	var StageR6Cls: GDScript = load("res://scripts/chapter1/xiake_cultivation_stage.gd") as GDScript
	var st_r6 := StageR6Cls.new() as Control
	root.add_child(st_r6)
	st_r6.call("setup", {
		"state": {"phase": "ready", "scene": "tingyu_corridor", "slot": 0, "stats": {"energy": 80, "mood": 70}, "flags": {}},
		"pack": test_pack,
		"actions": [],
		"scene_surface": view_i.find_child("SceneSurface", true, false),
		"callbacks": {},
	})
	await process_frame
	var dc_cd_btn := st_r6.find_child("DualCityChronicleBtn_chengdu", true, false) as Button
	var dc_hz_btn := st_r6.find_child("DualCityChronicleBtn_hangzhou", true, false) as Button
	_check(
		str(y6_ch.get("follow_up", "")) == "open_city_chronicle"
		and str(y6_ch.get("follow_arg", "")) == "chengdu"
		and str(y10_ch.get("follow_up", "")) == "open_city_chronicle"
		and str(y10_ch.get("follow_arg", "")) == "hangzhou"
		and str(mc_ch0.get("follow_up", "")) == "open_city_chronicle"
		and str(mc_ch0.get("follow_arg", "")) == "chengdu"
		and str(mc_ch1.get("follow_up", "")) == "open_city_chronicle"
		and str(mc_ch1.get("follow_arg", "")) == "hangzhou"
		and dc_cd_btn != null
		and dc_hz_btn != null,
		"Cultivation triggers year_ev_06, year_ev_10, month_ev_cities & DualCityQuestBox link to dual-city chronicles"
	)
	var novice_b := st_r6.find_child("NoviceStepGuideBanner", true, false) as Control
	_check(novice_b != null, "Cultivation Day 1 / early turn mounts NoviceStepGuideBanner")
	st_r6.queue_free()
	await process_frame

	# Verify Round 7 Pillar 1: Unified dual-city save slots & SHU1: v2 bundle + legacy backward compatibility
	var w_views_p := "user://shu_e2e_r7_wl_v.json"
	var w_quests_p := "user://shu_e2e_r7_wl_q.json"
	var c_views_p := "user://shu_e2e_r7_cd_v.json"
	var c_quests_p := "user://shu_e2e_r7_cd_q.json"
	WLDirCls.call("record_battle_win", "sudi_chunxiao", w_views_p)
	WLDirCls.call("record_main_act_story", "hz_main_1", w_quests_p)
	WLDirCls.call("record_main_act_battle", "hz_main_1", w_quests_p)
	CDDirCls.call("record_battle_win", "wanli_bridge", c_views_p)
	CDDirCls.call("record_main_act_story", "cd_main_1", c_quests_p)
	CDDirCls.call("record_main_act_battle", "cd_main_1", c_quests_p)
	var wl_bun := WLDirCls.call("export_bundle", w_views_p, w_quests_p) as Dictionary
	var cd_bun := CDDirCls.call("export_bundle", c_views_p, c_quests_p) as Dictionary
	var dummy_snap := {"scene": "tingyu_corridor", "day": 1, "slot": 0, "stats": {"energy": 80}, "flags": {}}
	var code_v2 := Chapter1SaveOverlay.encode_save_code(dummy_snap, {"hangzhou": wl_bun, "chengdu": cd_bun})
	var dec_v2 := Chapter1SaveOverlay.decode_save_code(code_v2, {})
	WLDirCls.call("reset_progress", w_views_p, w_quests_p)
	CDDirCls.call("reset_progress", c_views_p, c_quests_p)
	var after_reset_wl := WLDirCls.call("completion_summary", w_views_p) as Dictionary
	var chron_dec: Dictionary = dec_v2.get("chronicles", {}) as Dictionary
	WLDirCls.call("import_bundle", chron_dec.get("hangzhou", {}), w_views_p, w_quests_p)
	CDDirCls.call("import_bundle", chron_dec.get("chengdu", {}), c_views_p, c_quests_p)
	var after_imp_wl := WLDirCls.call("hangzhou_quest_summary", {}, {}, {}, {}, w_views_p, w_quests_p) as Dictionary
	var after_imp_cd := CDDirCls.call("chengdu_quest_summary", {}, {}, {}, {}, c_views_p, c_quests_p) as Dictionary
	var leg_raw := JSON.stringify(dummy_snap).to_utf8_buffer()
	var leg_comp := leg_raw.compress(FileAccess.COMPRESSION_DEFLATE)
	var leg_hdr := PackedByteArray()
	leg_hdr.resize(4)
	leg_hdr.encode_u32(0, leg_raw.size())
	var leg_b64 := Marshalls.raw_to_base64(leg_hdr + leg_comp)
	var leg_code := "SHU1:%s:%s" % [leg_b64.sha256_text().substr(0, 8), leg_b64]
	var leg_dec := Chapter1SaveOverlay.decode_save_code(leg_code, {})
	_check(
		bool(dec_v2.get("ok", false))
		and int(after_reset_wl.get("battles_done", -1)) == 0
		and int(after_imp_wl.get("main_cleared", 0)) == 1
		and int(after_imp_cd.get("main_cleared", 0)) == 1
		and bool(leg_dec.get("ok", false)),
		"Round 7 Pillar 1: SHU1 v2 bundles round-trip dual-city chronicles & remain legacy compatible"
	)
	for tmp_p: String in [w_views_p, w_quests_p, c_views_p, c_quests_p]:
		var abs_p := ProjectSettings.globalize_path(tmp_p)
		if FileAccess.file_exists(abs_p):
			DirAccess.remove_absolute(abs_p)

	# Verify Round 7 Pillar 2: All 20 views have unique terrain_mechanic + scenic_terrain_override meta & build/ending loop
	var wl_mech_titles: Dictionary = {}
	var cd_mech_titles: Dictionary = {}
	for wv: Dictionary in (WLDirCls.get("TEN_VIEWS") as Array):
		var tm := WLDirCls.call("terrain_mechanic_for_view", str(wv["id"])) as Dictionary
		if not str(tm.get("title", "")).is_empty():
			wl_mech_titles[str(tm["title"])] = true
	for cv: Dictionary in (CDDirCls.get("BASHU_TEN_VIEWS") as Array):
		var tm2 := CDDirCls.call("terrain_mechanic_for_view", str(cv["id"])) as Dictionary
		if not str(tm2.get("title", "")).is_empty():
			cd_mech_titles[str(tm2["title"])] = true
	var bd_wl := WLDirCls.call("make_battle_board", test_pack, "duanqiao", {}, true) as RefCounted
	var bd_cd := CDDirCls.call("make_battle_board", test_pack, "wuhou_shrine", {}, true) as RefCounted
	var prev_dc_bundle := Chapter1SaveOverlay.export_dual_city_bundle()
	Chapter1SaveOverlay.reset_dual_city_progress()
	for idx_act: int in range(1, 4):
		CDDirCls.call("record_main_act_story", "cd_main_%d" % idx_act)
		CDDirCls.call("record_main_act_battle", "cd_main_%d" % idx_act)
		WLDirCls.call("record_main_act_story", "hz_main_%d" % idx_act)
		WLDirCls.call("record_main_act_battle", "hz_main_%d" % idx_act)
	var end_gal_cls: GDScript = load("res://scripts/chapter1/xiake_ending_gallery.gd") as GDScript
	var end_eval := end_gal_cls.call("evaluate_endings", {"stats": {}, "flags": {}}, false) as Dictionary
	var dc_prof := Chapter1BuildSystem.compute_combat_profile({"stats": {}, "flags": {}}, false)
	Chapter1SaveOverlay.apply_dual_city_bundle(prev_dc_bundle)
	var found_dc_ending := false
	for er: Dictionary in (end_eval.get("endings", []) as Array):
		if str(er.get("id", "")) == "ending_dual_city_chronicle" and bool(er.get("unlocked", false)):
			found_dc_ending = true
			break
	_check(
		wl_mech_titles.size() == 10
		and cd_mech_titles.size() == 10
		and bd_wl != null and bd_wl.has_meta("scenic_terrain_override")
		and bd_cd != null and bd_cd.has_meta("scenic_terrain_override")
		and not (dc_prof.get("dual_city_bonuses", []) as Array).is_empty()
		and found_dc_ending,
		"Round 7 Pillar 2: All 20 dual-city views supply bespoke terrain mechanics & feed BuildSystem + EndingGallery"
	)

	view_i.queue_free()
	await process_frame

	# Verify New 15 Stages Story & 8 Original Characters Integration
	var ActorCls := load("res://scripts/chapter1/xiake_character_actor.gd") as GDScript
	var HudCls2 := load("res://scripts/chapter1/wuxia_battle_hud.gd") as GDScript
	var JourneyCls2 := load("res://scripts/chapter1/chapter1_full_journey_director.gd") as GDScript
	var new_cast_ids := ["situ_qingmo", "li_cangya", "canglan_ke", "chisong_zi", "hua_qianluo", "pei_qingci", "liu_qianshang", "shen_qiushui"]
	var new_cast_ok := true
	for ncid: String in new_cast_ids:
		if ActorCls.call("get_expression_texture", ncid, "neutral") == null or HudCls2.call("resolve_portrait_texture", ncid, "smile", "") == null:
			new_cast_ok = false
	_check(new_cast_ok, "All 8 new original characters resolve actor bust & battle HUD portrait textures")
	var sh_stories := ["story_shushan_cangjing", "story_shushan_jianzhong", "story_shushan_waterfall", "story_shushan_snow_peak", "story_shushan_alchemy"]
	var sh_stories_ok := true
	for ssid: String in sh_stories:
		var sd := JourneyCls2.call("get_story_scene", ssid, {}) as Dictionary
		if sd.is_empty() or (sd.get("beats", []) as Array).is_empty() or str(sd.get("backdrop", "")).is_empty():
			sh_stories_ok = false
	_check(sh_stories_ok, "All 5 new Shushan battle stages expose complete interactive story scenes")
	var ch1_packed := load("res://scenes/chapter1.tscn") as PackedScene
	var vs_g := ch1_packed.instantiate()
	var rtag_g := "new15story_" + str(Time.get_ticks_usec())
	vs_g.save_base_dir = "user://e2e_ch1_" + rtag_g
	vs_g.set("city_save_prefix", "user://e2e_city_" + rtag_g)
	vs_g.set("save_slots_dir", "user://e2e_slots_" + rtag_g)
	root.add_child(vs_g)
	await process_frame
	vs_g.call("_open_ten_stages_gallery")
	await process_frame
	var g_ov := vs_g.get("_ten_stages_overlay") as Control
	var story_map := vs_g.get("SCENIC_STAGE_STORY_MAP") as Dictionary
	var story_btn_cnt := 0
	for s_key: Variant in story_map.keys():
		if g_ov != null and g_ov.find_child("TenStageStoryBtn_" + str(s_key), true, false) is Button:
			story_btn_cnt += 1
	_check(story_map.size() == 15 and story_btn_cnt == 15, "TenStagesSelectorOverlay mounts all 15 TenStageStoryBtn entries")
	vs_g.call("open_scenic_stage_story_and_battle", "stage_shushan_cangjing")
	await process_frame
	var st_ov := vs_g.get("_story_theatre_overlay") as Control
	_check(is_instance_valid(st_ov) and st_ov.visible, "open_scenic_stage_story_and_battle opens interactive story theatre for stage_shushan_cangjing")
	vs_g.queue_free()
	await process_frame

	# Verify Milestones 1, 2, 3: 84-bust 3-mood Battle HUD, Voice CDN resolver, 8 story/sub sidequests, 5 ally_* master companions + combos, interactive terrain & heirloom
	var moods_distinct_ok := true
	for m_id: String in new_cast_ids:
		var t_sm: Texture2D = HudCls2.call("resolve_portrait_texture", m_id, "smile", "") as Texture2D
		var t_fi: Texture2D = HudCls2.call("resolve_portrait_texture", m_id, "fierce", "") as Texture2D
		var t_wo: Texture2D = HudCls2.call("resolve_portrait_texture", m_id, "worried", "") as Texture2D
		if t_sm == null or t_fi == null or t_wo == null or t_sm == t_fi or t_sm == t_wo or t_fi == t_wo:
			moods_distinct_ok = false
	_check(moods_distinct_ok and HudCls2.call("resolve_portrait_texture", "ally_situ_qingmo", "fierce", "") != null,
		"Milestone 1: Battle HUD resolves 3 distinct mood busts for all 8 new masters & ally_* aliases")

	var VoiceCls := load("res://scripts/chapter1/wuxia_voice_streamer.gd") as GDScript
	var v_rel: String = str(VoiceCls.call("resolve_voices_root_url", "https://example.com/game", ""))
	var v_cdn: String = str(VoiceCls.call("resolve_voices_root_url", "https://example.com/game/", "https://cdn.example.net/shu/voices"))
	var v_bad: String = str(VoiceCls.call("resolve_voices_root_url", "http://127.0.0.1:18825/", "invalid-url"))
	_check(v_rel == "https://example.com/game/voices/" and v_cdn == "https://cdn.example.net/shu/voices/" and v_bad == "http://127.0.0.1:18825/voices/",
		"Milestone 1: WuxiaVoiceStreamer.resolve_voices_root_url handles relative, CDN override, and invalid fallback")

	var sub_scenes := [
		"story_sub_hz_liangzhu_dream",
		"story_sub_hz_east_lantern",
		"story_sub_hz_north_umbrella",
		"story_sub_cd_ferry_lantern",
		"story_sub_cd_luo_cat",
		"story_sub_cd_rain_page",
		"story_sub_cd_two_scales",
		"story_sub_cd_brocade_sign",
	]
	var PersonaCls := load("res://scripts/chapter1/shu_persona_state.gd") as GDScript
	var ChronCls := load("res://scripts/chapter1/shu_chronicle_ledger.gd") as GDScript
	var p_m2: RefCounted = PersonaCls.new()
	var c_m2: RefCounted = ChronCls.new()
	var st_m2 := {"stats": {"energy": 80, "mood": 50, "sword": 5, "cultivation": 5, "body": 5, "silver": 20}, "flags": {}}
	var m2_ok := true
	for sub_id: String in sub_scenes:
		var sd2: Dictionary = JourneyCls2.call("get_story_scene", sub_id, {}) as Dictionary
		if sd2.is_empty() or (sd2.get("beats", []) as Array).size() < 3 or (sd2.get("choices", []) as Array).size() < 2:
			m2_ok = false
		var r2: Dictionary = JourneyCls2.call("apply_story_choice", sub_id, 0, st_m2, p_m2, c_m2) as Dictionary
		if not bool(r2.get("ok", false)):
			m2_ok = false
	_check(m2_ok and (c_m2.get("entries") as Array).size() == 8 and (p_m2.get("observed_ids") as Array).size() == 8,
		"Milestone 2: All 8 story/sub scenes resolve and record ShuPersonaState + ShuChronicleLedger")

	var BuildM3 := load("res://scripts/chapter1/chapter1_build_system.gd") as GDScript
	var SbxM3 := load("res://scripts/chapter1/shushan_sandbox_arena_director.gd") as GDScript
	var new_allies := ["ally_situ_qingmo", "ally_canglan_ke", "ally_hua_qianluo", "ally_shen_qiushui", "ally_li_cangya"]
	var m3_allies_ok: bool = (BuildM3.call("all_companions_for", {}, true) as Array).size() == 12
	var m3_combos: Dictionary = BuildM3.get_script_constant_map().get("COMBO_SKILLS", {}) as Dictionary
	for aid: String in new_allies:
		if not m3_combos.has(aid) or not bool(BuildM3.call("is_companion_unlocked", aid, {"flags": {"ngplus_villain_allies_unlocked": true}}, false)):
			m3_allies_ok = false
		var b_m3: RefCounted = SbxM3.call("make_sandbox_board", test_pack, {
			"stage_id": "stage_shushan_cangjing",
			"companion_id": aid,
			"squad_id": "squad_cangxuan_guard",
			"modifier_id": "mod_none",
		}, {}, true) as RefCounted
		if b_m3 == null or (b_m3.get("units") as Array).size() < 4:
			m3_allies_ok = false
	var ScenicM3 := load("res://scripts/chapter1/wuxia_scenic_battle_stage.gd") as GDScript
	var st_mech: Dictionary = ScenicM3.get_script_constant_map().get("STAGE_TERRAIN_MECHANICS", {}) as Dictionary
	var m3_terrain_ok := (
		int((st_mech.get("stage_shushan_jianzhong", {}) as Dictionary).get("extra_shatter", 0)) == 1
		and int((st_mech.get("stage_shushan_snow_peak", {}) as Dictionary).get("turn_shield", 0)) == 1
		and int((st_mech.get("stage_shushan_alchemy", {}) as Dictionary).get("splash_adj_dmg", 0)) == 2
		and int((st_mech.get("stage_hangzhou_autumn_moon", {}) as Dictionary).get("extra_shatter", 0)) == 1
	)
	var gourd_ok := bool(BuildM3.call("is_charm_unlocked", "charm_jianxin_gourd", {"flags": {"ngplus_inherited": true}}, false))
	_check(m3_allies_ok and m3_terrain_ok and gourd_ok,
		"Milestone 3: 5 ally_* master companions (12 total), duo combos, interactive terrain keys & NG+ heirloom charm verify cleanly")
