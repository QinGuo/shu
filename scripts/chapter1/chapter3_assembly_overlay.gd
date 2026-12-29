extends PanelContainer
class_name Chapter3AssemblyOverlay

## 第三章「中原武林大会 · 名宿三阵」交互界面：
## 支持按「听岚 -> 云舟 -> 小棠」轮番助阵或使用自选同伴，附 3 幕战前演剧与终章庆典演剧。

signal launch_round_requested(stop_id: String, use_rec_comp: bool)
signal open_drama_requested(scene_id: String, auto_launch_stop: String)
signal open_build_requested
signal open_ending_gallery_requested
signal open_cast_dossier_requested
signal closed

const Director := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
const CityMilestones := preload("res://scripts/chapter1/city_exploration_milestones.gd")
const Ch2Dir := preload("res://scripts/chapter1/chapter2_director.gd")
const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
const ActorCls := preload("res://scripts/chapter1/xiake_character_actor.gd")

const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const PAPER_CARD := Color(0.98, 0.96, 0.92, 0.80)
const PAPER_DONE := Color(0.89, 0.95, 0.91, 0.84)
const INK := Color("#1e2521")
const MUTED := Color("#546058")
const JADE := Color("#1d5a48")
const CRIMSON := Color("#943023")
const GOLD := Color("#c49746")

var _progress: Dictionary = {}
var _free_practice: bool = true
var _use_rec_comp: bool = true
var _state_dict: Dictionary = {}
var _frame: PanelContainer = null
var achievements_save_path: String = AchDir.SAVE_PATH


func _init() -> void:
	name = "Chapter3AssemblyOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1350
	var bd := StyleBoxFlat.new()
	bd.bg_color = Color(0.16, 0.19, 0.17, 0.36)
	add_theme_stylebox_override("panel", bd)


func _ready() -> void:
	if not resized.is_connected(_sync_responsive_size):
		resized.connect(_sync_responsive_size)


func _sync_responsive_size() -> void:
	if not is_instance_valid(_frame):
		return
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = size if (size.x > 0.0 and size.y > 0.0) else Vector2(1440.0, 900.0)
	_frame.custom_minimum_size = Vector2(minf(1080.0, maxf(320.0, vp.x - 16.0)), minf(760.0, maxf(300.0, vp.y - 16.0)))


func present(progress: Dictionary, free_practice: bool, theme_res: Theme = null, state_dict: Dictionary = {}) -> void:
	_progress = progress.duplicate(true)
	_free_practice = free_practice
	_state_dict = state_dict.duplicate(true)
	if theme_res != null:
		theme = theme_res
	_rebuild()


func _style_box(bg: Color, border: Color, bw := 1, rad := 7, pad := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	s.set_content_margin_all(pad)
	return s


func _lbl(txt: String, fs: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _btn(txt: String, nm: String, cb: Callable, primary := false, dis := false) -> Button:
	var b := Button.new()
	b.name = nm
	b.text = txt
	b.disabled = dis
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", 15)
	var bg := JADE if primary else PAPER_CARD
	var br := GOLD if primary else Color("#9e8a66")
	b.add_theme_stylebox_override("normal", _style_box(bg, br, 1, 5, 7))
	b.add_theme_stylebox_override("hover", _style_box(bg.lightened(0.08), GOLD, 2, 5, 7))
	b.add_theme_stylebox_override("disabled", _style_box(Color("#d9d1c0"), Color("#b2a896"), 1, 5, 7))
	b.add_theme_color_override("font_color", Color("#fff9ea") if primary else INK)
	b.add_theme_color_override("font_hover_color", Color("#fff9ea") if primary else INK)
	b.pressed.connect(cb)
	return b


func _rebuild() -> void:
	for ch: Node in get_children():
		ch.queue_free()

	var ach_rec := AchDir.load_records(achievements_save_path)
	var star_map: Dictionary = ach_rec.get("battle_stars", {}) as Dictionary
	var total_3star := int(ach_rec.get("three_star_battles", 0))

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.name = "Chapter3Frame"
	_frame = frame
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = size if (size.x > 0.0 and size.y > 0.0) else Vector2(1440.0, 900.0)
	var narrow := (vp.x > 0.0 and vp.x < 720.0)
	var compact_h := (vp.y > 0.0 and vp.y < 520.0)
	frame.custom_minimum_size = Vector2(minf(1080.0, maxf(320.0, vp.x - 16.0)), minf(760.0, maxf(320.0, vp.y - 16.0)))
	frame.add_theme_stylebox_override("panel", _style_box(PAPER, GOLD, 2, 10, 10 if (narrow or compact_h) else 18))
	center.add_child(frame)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6 if (narrow or compact_h) else 10)
	frame.add_child(root)

	var hdr: Container = VBoxContainer.new() if narrow else HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8 if narrow else 10)
	root.add_child(hdr)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", 2)
	tv.add_child(_lbl("第三章 · 中原武林大会", 20 if narrow else 25, INK))
	var cleared_n := Director.cleared_count(_progress)
	var plbl := _lbl("已破中原大会 %d / %d 阵 · 侠道满星 %d 阵 ｜ 接过三山十派车轮挑剑，问鼎当代剑首！" % [cleared_n, Director.STOPS.size(), total_3star], 12 if narrow else 13, JADE, true)
	plbl.name = "Chapter3ProgressLabel"
	tv.add_child(plbl)
	var ch2_prog := Ch2Dir.load_progress()
	var ch2_cl := Ch2Dir.cleared_count(ch2_prog)
	var th_won_3 := Ch2Dir.is_stop_won("ch2_tianheng_summit", ch2_prog)
	var np_won_3 := Director.is_stop_won(str(Director.NORTH_PASS_FINALE_STOP["id"]), _progress)
	var ms_lbl := _lbl("主线衔接：二章 %d/3 关 · 天衡绝顶 %s · 中原大会 %d/%d 阵 · 雁门北关 %s" % [
		ch2_cl,
		"已破阵" if th_won_3 else "未破",
		cleared_n,
		Director.STOPS.size(),
		"已守住" if np_won_3 else "待赴援",
	], 11, MUTED, true)
	ms_lbl.name = "Ch3MilestoneGuideLabel"
	tv.add_child(ms_lbl)
	hdr.add_child(tv)
	var hdr_actions := HFlowContainer.new()
	hdr_actions.add_theme_constant_override("h_separation", 6)
	hdr_actions.add_theme_constant_override("v_separation", 4)
	hdr.add_child(hdr_actions)
	hdr_actions.add_child(_btn("剑心行囊 [K]", "Ch3BuildButton", func() -> void: open_build_requested.emit(), false))
	hdr_actions.add_child(_btn("合上 [Esc]", "Ch3CloseButton", func() -> void: closed.emit(), false))

	var opt_row: Container = VBoxContainer.new() if narrow else HBoxContainer.new()
	opt_row.add_theme_constant_override("separation", 8 if narrow else 10)
	root.add_child(opt_row)
	var rec_btn := _btn(
		("★ 三同门轮番助阵：已开（听岚 → 云舟 → 小棠）" if _use_rec_comp else "使用当前剑心行囊自选同伴"),
		"Ch3RecCompanionToggle",
		func() -> void:
			_use_rec_comp = not _use_rec_comp
			_rebuild(),
		_use_rec_comp
	)
	rec_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt_row.add_child(rec_btn)
	var finale_open := _free_practice or cleared_n >= Director.STOPS.size()
	var finale_btn := _btn("★ 观看中原登顶终章演剧", "Ch3FinaleDramaBtn", func() -> void:
		open_drama_requested.emit("story_ch3_finale", ""), finale_open, not finale_open)
	opt_row.add_child(finale_btn)

	var yc3 := Director.year_bond_cheer_for(_state_dict, "")
	if bool(yc3.get("active", false)):
		var cheer_card := PanelContainer.new()
		cheer_card.name = "Ch3CompanionCheerCard"
		cheer_card.add_theme_stylebox_override("panel", _style_box(Color("#e7efe8"), GOLD, 1, 7, 9))
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 3)
		cheer_card.add_child(cv)
		cv.add_child(_lbl("%s  ｜  %s" % [str(yc3.get("title", "")), str(yc3.get("bonus_desc", ""))], 14, JADE, true))
		cv.add_child(_lbl(str(yc3.get("cheer_line", "")), 15, Color("#493927"), true))
		root.add_child(cheer_card)

	var dcity := CityMilestones.dual_city_tournament_bonus()
	if bool(dcity.get("active", false)):
		var dc_lbl := _lbl(str(dcity.get("desc", "")), 14, Color("#243f54"), true)
		dc_lbl.name = "Ch3DualCityBonusLabel"
		root.add_child(dc_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)

	for st: Dictionary in Director.STOPS:
		var sid := str(st["id"])
		var won := Director.is_stop_won(sid, _progress)
		var unlocked := Director.is_stop_unlocked(sid, _progress, _free_practice)
		var card := PanelContainer.new()
		card.name = "Ch3Card_" + sid
		card.add_theme_stylebox_override("panel", _style_box(PAPER_DONE if won else PAPER_CARD, JADE if won else GOLD, 1, 8, 12))
		list.add_child(card)

		var row: Container = VBoxContainer.new() if narrow else HBoxContainer.new()
		row.add_theme_constant_override("separation", 8 if narrow else 12)
		card.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_theme_constant_override("separation", 3)
		row.add_child(info)

		var r_stars := AchDir.best_stars_from_map(star_map, [sid])
		var badge := ("%s 已胜 · " % AchDir.star_badge_text(r_stars) if r_stars > 0 else "★ 已胜 · ") if won else (("未解锁 · " if not unlocked else (AchDir.star_badge_text(r_stars) + " · " if r_stars > 0 else "")))
		info.add_child(_lbl("%s%s ｜ %s" % [badge, str(st["title"]), str(st["place"])], 15 if narrow else 16, JADE if won else INK, true))
		info.add_child(_lbl("对阵名宿：%s ｜ 首选助阵：%s ｜ 赏格：%d 钱文 + 称号「%s」" % [
			str(st["boss"]), str(st["recommended_label"]), int(st["reward_silver"]), str(st["title_award"]),
		], 12 if narrow else 13, CRIMSON, true))
		var t_rule := str(st.get("terrain_rule", ""))
		if not t_rule.is_empty():
			info.add_child(_lbl(t_rule, 13, JADE, true))
		var r_disp := str(st.get("ringside_dispatch", ""))
		if not r_disp.is_empty():
			info.add_child(_lbl(r_disp, 13, Color("#514334"), true))
		info.add_child(_lbl("破阵要诀：%s" % str(st["hint"]), 14, MUTED, true))
		var cids: Array = st.get("cast_ids", []) as Array
		if not cids.is_empty():
			var strip := HFlowContainer.new()
			strip.name = "Ch3CastStrip_" + sid
			strip.add_theme_constant_override("h_separation", 6)
			strip.add_theme_constant_override("v_separation", 4)
			for cid_v: Variant in cids:
				var tr := TextureRect.new()
				tr.custom_minimum_size = Vector2(34, 34)
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.texture = ActorCls.get_bust_expression_texture(str(cid_v), "fierce" if ("lu_" in str(cid_v) or "cangyuan" in str(cid_v) or "xuanxiao" in str(cid_v)) else "smile")
				strip.add_child(tr)
			info.add_child(strip)

		var act_col: Container = HFlowContainer.new() if narrow else VBoxContainer.new()
		act_col.add_theme_constant_override("separation" if not narrow else "h_separation", 6)
		row.add_child(act_col)

		var pre_sc := str(st["pre_scene"])
		var d_btn := _btn("★ 战前演剧（演毕开战）", "Ch3PreDramaBtn_" + sid, func() -> void:
			open_drama_requested.emit(pre_sc, sid), false, not unlocked)
		d_btn.custom_minimum_size = Vector2(150 if narrow else 180, 32)
		act_col.add_child(d_btn)

		var l_btn := _btn("再战此阵" if won else "直接登台", "Ch3LaunchBtn_" + sid, func() -> void:
			launch_round_requested.emit(sid, _use_rec_comp), unlocked and not won, not unlocked)
		l_btn.custom_minimum_size = Vector2(130 if narrow else 180, 32)
		act_col.add_child(l_btn)

	# Climax Finale Card: 雁门北关驰援 · 四人并肩终章合战
	var np_st: Dictionary = Director.NORTH_PASS_FINALE_STOP
	var np_id := str(np_st["id"])
	var np_won := Director.is_stop_won(np_id, _progress)
	var np_open := Director.is_stop_unlocked(np_id, _progress, _free_practice)
	var np_card := PanelContainer.new()
	np_card.name = "Chapter3NorthPassCard"
	np_card.add_theme_stylebox_override("panel", _style_box(PAPER_DONE if np_won else Color("#f8eee2"), JADE if np_won else CRIMSON, 2, 8, 12))
	list.add_child(np_card)
	var np_row: Container = VBoxContainer.new() if narrow else HBoxContainer.new()
	np_row.add_theme_constant_override("separation", 8 if narrow else 12)
	np_card.add_child(np_row)
	var np_info := VBoxContainer.new()
	np_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	np_info.add_theme_constant_override("separation", 3)
	np_row.add_child(np_info)
	var np_stars := AchDir.best_stars_from_map(star_map, [np_id])
	var np_badge := "★ 已护北关 · " if np_won else ("须先胜第三阵或破天衡绝顶 · " if not np_open else "★ 终章合战 · ")
	if np_stars > 0:
		np_badge = AchDir.star_badge_text(np_stars) + " " + np_badge
	np_info.add_child(_lbl("%s%s ｜ %s" % [np_badge, str(np_st["title"]), str(np_st["place"])], 15 if narrow else 16, JADE if np_won else CRIMSON, true))
	np_info.add_child(_lbl("对阵大敌：%s ｜ 并肩阵容：%s ｜ 赏格：%d 钱文 + 称号「%s」" % [
		str(np_st["boss"]), str(np_st["recommended_label"]), int(np_st["reward_silver"]), str(np_st["title_award"]),
	], 12 if narrow else 13, INK, true))
	var np_tr := str(np_st.get("terrain_rule", ""))
	if not np_tr.is_empty():
		np_info.add_child(_lbl(np_tr, 13, JADE, true))
	np_info.add_child(_lbl("合战要诀：%s" % str(np_st["hint"]), 14, MUTED, true))
	var np_cids: Array = np_st.get("cast_ids", []) as Array
	if not np_cids.is_empty():
		var np_strip := HFlowContainer.new()
		np_strip.name = "Ch3CastStrip_" + np_id
		np_strip.add_theme_constant_override("h_separation", 6)
		np_strip.add_theme_constant_override("v_separation", 4)
		for ncid_v: Variant in np_cids:
			var ntr := TextureRect.new()
			ntr.custom_minimum_size = Vector2(36, 36)
			ntr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ntr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ntr.texture = ActorCls.get_bust_expression_texture(str(ncid_v), "fierce")
			np_strip.add_child(ntr)
		np_info.add_child(np_strip)
	var np_col: Container = HFlowContainer.new() if narrow else VBoxContainer.new()
	np_col.add_theme_constant_override("separation" if not narrow else "h_separation", 6)
	np_row.add_child(np_col)
	var np_db := _btn("★ 战前演剧（演毕赴援）", "Ch3NorthPassDramaBtn", func() -> void:
		open_drama_requested.emit(str(np_st["pre_scene"]), np_id), false, not np_open)
	np_db.custom_minimum_size = Vector2(150 if narrow else 180, 32)
	np_col.add_child(np_db)
	var np_lb := _btn("再战北关合战" if np_won else "★ 四人赴援北关", "Ch3NorthPassLaunchBtn", func() -> void:
		launch_round_requested.emit(np_id, _use_rec_comp), np_open and not np_won, not np_open)
	np_lb.custom_minimum_size = Vector2(130 if narrow else 180, 32)
	np_col.add_child(np_lb)

	# Grand Finale Cross-Chapter Summary Card
	var ach_eval := AchDir.evaluate_all(_state_dict, _free_practice, achievements_save_path)
	var theatre_n := (ach_rec.get("theatre_scenes_viewed", []) as Array).size()
	var sum_card := PanelContainer.new()
	sum_card.name = "Chapter3GrandFinaleSummaryCard"
	sum_card.add_theme_stylebox_override("panel", _style_box(Color("#e8efe8") if np_won else Color("#f4ede0"), GOLD, 2, 8, 12))
	list.add_child(sum_card)
	var sum_v := VBoxContainer.new()
	sum_v.add_theme_constant_override("separation", 6)
	sum_card.add_child(sum_v)
	sum_v.add_child(_lbl("★ 蜀山江湖全篇总览 · 双城至北关" if np_won else "◆ 蜀山江湖主线历程总览", 17, CRIMSON if not np_won else JADE))
	sum_v.add_child(_lbl("二章江湖三关：%d/3 ｜ 天衡绝顶：%s ｜ 中原三阵：%d/%d ｜ 雁门北关：%s ｜ 成就：%d/%d ｜ 已观群像幕：%d 幕" % [
		ch2_cl,
		"已破阵" if th_won_3 else "待决战",
		cleared_n,
		Director.STOPS.size(),
		"已守住" if np_won else "待赴援",
		int(ach_eval.get("unlocked_count", 0)),
		int(ach_eval.get("total", 0)),
		theatre_n,
	], 12, INK, true))
	var sum_btns := HFlowContainer.new()
	sum_btns.add_theme_constant_override("h_separation", 8)
	sum_btns.add_theme_constant_override("v_separation", 6)
	sum_v.add_child(sum_btns)
	var b_gal := _btn("★ 查阅八大结局画卷 →", "Ch3SummaryEndingGalleryBtn", func() -> void:
		open_ending_gallery_requested.emit()
	, true, false)
	b_gal.custom_minimum_size = Vector2(180, 32)
	sum_btns.add_child(b_gal)
	var b_dos := _btn("★ 翻阅全员图鉴档案 →", "Ch3SummaryDossierBtn", func() -> void:
		open_cast_dossier_requested.emit()
	, false, false)
	b_dos.custom_minimum_size = Vector2(180, 32)
	sum_btns.add_child(b_dos)
	for b_ens: Array in [
		["Ch3BonusEnsembleBtn_herb", "▶ 合演《锦江夜验百草箱》", "story_ensemble_jinjiang_herb_night"],
		["Ch3BonusEnsembleBtn_tea", "▶ 合演《断桥茶烟护残卷》", "story_ensemble_westlake_tea_scroll"],
		["Ch3BonusEnsembleBtn_altar", "▶ 合演《双坛剑魄共鸣》", "story_ensemble_twin_altars_resonance"],
	]:
		var ens_key := str(b_ens[2])
		var eb := _btn(str(b_ens[1]), str(b_ens[0]), func() -> void:
			open_drama_requested.emit(ens_key, "")
		, false, false)
		eb.custom_minimum_size = Vector2(180, 32)
		sum_btns.add_child(eb)

	var ep_row := HFlowContainer.new()
	ep_row.name = "Ch3ClosureEpilogueRow"
	ep_row.add_theme_constant_override("h_separation", 8)
	ep_row.add_theme_constant_override("v_separation", 6)
	sum_btns.get_parent().add_child(ep_row)
	for ep_item: Array in [
		["Ch3EpilogueBtn_chuxi", "◆ 收束《共执青荷伞》", "story_epilogue_chuxi_umbrella"],
		["Ch3EpilogueBtn_hongying", "◆ 收束《赤卫归乡簿》", "story_epilogue_hongying_redguard"],
		["Ch3EpilogueBtn_mo", "◆ 收束《青城雪卸面》", "story_epilogue_moxiaosheng_unmasked"],
		["Ch3EpilogueBtn_xiao", "◆ 收束《无锋守北碑》", "story_epilogue_xiaozhige_broken_blade"],
	]:
		var ep_sid := str(ep_item[2])
		var ep_b := _btn(str(ep_item[1]), str(ep_item[0]), func() -> void:
			open_drama_requested.emit(ep_sid, "")
		, false, false)
		ep_b.custom_minimum_size = Vector2(174, 30)
		ep_row.add_child(ep_b)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		accept_event()
		closed.emit()
