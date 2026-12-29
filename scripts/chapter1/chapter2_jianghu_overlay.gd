extends PanelContainer

## 第二章《出蜀入江湖》交互长卷地图：
##   - 3 个完整可玩关卡（成都川蜀武林会 / 杭州听剑楼 / 江南古剑坛终局）
##   - 每关含 2 选 1 战前剧情与增益，点击即入 3D HD-2D 实战
##   - 破关全部 3 处后展示「出蜀真结局 · 江湖录」

signal launch_ch2_battle(stop_id: String, boon_id: String)
signal open_stop_drama_requested(scene_id: String, auto_launch_stop: String, boon_id: String)
signal open_build_requested
signal companion_selected(comp_id: String)
signal stop_selected(stop_id: String)
signal open_tower_requested
signal open_puzzles_requested
signal open_daily_trial_requested
signal open_chapter3_requested
signal open_scenic_stage_requested(stage_id: String)
signal closed

const Director := preload("res://scripts/chapter1/chapter2_director.gd")
const Chapter3Dir := preload("res://scripts/chapter1/chapter3_assembly_director.gd")
const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")
const Chapter1NgPlus := preload("res://scripts/chapter1/chapter1_ngplus.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const ActorCls := preload("res://scripts/chapter1/xiake_character_actor.gd")

const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const PAPER_CARD := Color(0.98, 0.96, 0.92, 0.80)
const PAPER_DONE := Color(0.89, 0.95, 0.91, 0.84)
const INK := Color("#1e2521")
const MUTED := Color("#546058")
const JADE := Color("#1d5a48")
const CRIMSON := Color("#943023")
const GOLD := Color("#c49746")

const TEX_LU := preload("res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp")
const TEX_XIE := preload("res://assets/art/chapter1_cast/busts/xieqingqiu_smile.webp")
const TEX_CANGYUAN := preload("res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp")
const TEX_GUANTAO := preload("res://assets/art/chapter1_cast/busts/guantao_smile.webp")

var _progress: Dictionary = {}
var _profile: Dictionary = {}
var _flags: Dictionary = {}
var _state: Dictionary = {}
var _last_won_stop: String = ""
var achievements_save_path: String = AchDir.SAVE_PATH
var _free_practice: bool = true
var _selected_stop_id: String = ""
var _detail_box: VBoxContainer
var _cards_row: BoxContainer
var _frame: PanelContainer
var _status_lbl: Label
var _progress_lbl: Label


func selected_stop_id() -> String:
	return _selected_stop_id


func _init() -> void:
	name = "Chapter2JianghuOverlay"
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
	var narrow := (vp.x > 0.0 and vp.x < 720.0)
	var compact_h := (vp.y > 0.0 and vp.y < 780.0)
	var want_scroll := narrow or compact_h
	var has_scroll := (_frame.find_child("Chapter2MobileScroll", true, false) != null)
	if want_scroll != has_scroll:
		_rebuild()
		return
	_frame.custom_minimum_size = Vector2(minf(1180.0, maxf(320.0, vp.x - 16.0)), minf(640.0 if compact_h else 840.0, maxf(300.0, vp.y - (80.0 if compact_h else 16.0))))


func present(progress: Dictionary, profile: Dictionary, free_practice: bool, theme_res: Theme = null, flags: Dictionary = {}, last_won_stop := "", state_dict: Dictionary = {}) -> void:
	_progress = progress.duplicate(true)
	_profile = profile.duplicate(true)
	_flags = flags.duplicate(true)
	_state = state_dict.duplicate(true)
	_last_won_stop = last_won_stop
	_free_practice = free_practice
	if theme_res != null:
		theme = theme_res
	if _selected_stop_id.is_empty():
		_selected_stop_id = "ch2_chengdu_arena"
	_rebuild()


func _style_box(bg: Color, border: Color, bw := 1, rad := 7, pad := 12) -> StyleBoxFlat:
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
	b.add_theme_font_size_override("font_size", 16)
	var bg := JADE if primary else PAPER_CARD
	var br := GOLD if primary else Color("#9e8a66")
	b.add_theme_stylebox_override("normal", _style_box(bg, br, 1, 5, 8))
	b.add_theme_stylebox_override("hover", _style_box(bg.lightened(0.08), GOLD, 2, 5, 8))
	b.add_theme_stylebox_override("disabled", _style_box(Color("#d9d1c0"), Color("#b2a896"), 1, 5, 8))
	b.add_theme_color_override("font_color", Color("#fff9ea") if primary else INK)
	b.add_theme_color_override("font_hover_color", Color("#fff9ea") if primary else INK)
	b.pressed.connect(cb)
	return b


func _rebuild() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	var ach_rec := AchDir.load_records(achievements_save_path)
	var star_map: Dictionary = ach_rec.get("battle_stars", {}) as Dictionary
	var total_3star := int(ach_rec.get("three_star_battles", 0))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.name = "Chapter2Frame"
	_frame = frame
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = size if (size.x > 0.0 and size.y > 0.0) else Vector2(1440.0, 900.0)
	var narrow := (vp.x > 0.0 and vp.x < 720.0)
	var compact_h := (vp.y > 0.0 and vp.y < 780.0)
	frame.custom_minimum_size = Vector2(minf(1180.0, maxf(320.0, vp.x - 16.0)), minf(640.0 if compact_h else 840.0, maxf(340.0, vp.y - (80.0 if compact_h else 16.0))))
	frame.add_theme_stylebox_override("panel", _style_box(PAPER, GOLD, 2, 10, 12 if (narrow or compact_h) else 16))
	center.add_child(frame)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 7)
	frame.add_child(root)

	# Header
	var hdr: Container = VBoxContainer.new() if narrow else HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8 if narrow else 10)
	root.add_child(hdr)
	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.add_theme_constant_override("separation", 2)
	title_v.add_child(_lbl("第二章 · 出蜀入江湖", 21 if narrow else 26, INK, true))
	var cleared := Director.cleared_count(_progress)
	_progress_lbl = _lbl("同行同门「%s」 · 执剑「%s」 · 已破江湖三关 %d / 3 · 侠道满星 %d 阵" % [
		str(_profile.get("companion_name", "沈听岚")),
		str(_profile.get("sword_name", "青松木剑")),
		cleared,
		total_3star,
	], 12 if narrow else 13, JADE, true)
	title_v.add_child(_progress_lbl)
	hdr.add_child(title_v)
	var hdr_btns: Container = HFlowContainer.new() if narrow else HBoxContainer.new()
	hdr_btns.name = "Chapter2HeaderButtons"
	hdr_btns.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if narrow:
		hdr_btns.add_theme_constant_override("h_separation", 6)
		hdr_btns.add_theme_constant_override("v_separation", 4)
	else:
		hdr_btns.add_theme_constant_override("separation", 6)
	var b_tower := _btn("青城论剑塔", "Ch2OpenTowerButton", func() -> void: open_tower_requested.emit(), true)
	var b_puzzle := _btn("蜀山残局谱", "Ch2OpenPuzzleButton", func() -> void: open_puzzles_requested.emit(), false)
	var b_daily := _btn("每日试剑", "Ch2OpenDailyTrialButton", func() -> void: open_daily_trial_requested.emit(), false)
	var b_ch3 := _btn("三章·大会", "Ch2OpenChapter3Button", func() -> void: open_chapter3_requested.emit(), false)
	var b_build := _btn("剑心行囊 [K]", "Ch2BuildButton", func() -> void: open_build_requested.emit(), false)
	var b_close := _btn("合上 [Esc]", "Ch2CloseButton", func() -> void: closed.emit(), false)
	for hb: Button in [b_tower, b_puzzle, b_daily, b_ch3, b_build, b_close]:
		hb.custom_minimum_size.y = 32
		hdr_btns.add_child(hb)
	hdr.add_child(hdr_btns)

	_status_lbl = _lbl("择一处江湖地标启程试剑；连破三关即可解锁出蜀真结局。", 15, MUTED, true)
	root.add_child(_status_lbl)

	var mobile_scroll := narrow or compact_h
	var body: VBoxContainer = root
	if mobile_scroll:
		var outer_scroll := ScrollContainer.new()
		outer_scroll.name = "Chapter2MobileScroll"
		outer_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		outer_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		root.add_child(outer_scroll)
		body = VBoxContainer.new()
		body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_theme_constant_override("separation", 7)
		outer_scroll.add_child(body)

	var ch3_prog := Chapter3Dir.load_progress()
	var ch3_cleared := Chapter3Dir.cleared_count(ch3_prog)
	var th_won_top := Director.is_stop_won("ch2_tianheng_summit", _progress)
	var np_won_top := Chapter3Dir.is_stop_won(str(Chapter3Dir.NORTH_PASS_FINALE_STOP["id"]), ch3_prog)
	var roadmap_banner := PanelContainer.new()
	roadmap_banner.name = "Ch2JourneyRoadmapBanner"
	roadmap_banner.add_theme_stylebox_override("panel", _style_box(Color("#efe7d4"), GOLD, 1, 7, 8))
	var rm_v := VBoxContainer.new()
	rm_v.add_theme_constant_override("separation", 4)
	roadmap_banner.add_child(rm_v)
	var rm_row := HFlowContainer.new()
	rm_row.add_theme_constant_override("h_separation", 8)
	rm_row.add_theme_constant_override("v_separation", 4)
	rm_v.add_child(rm_row)
	var rm_stages := [
		["一、江湖三关 (%d/3)" % cleared, cleared >= 3],
		["二、天衡绝顶 (%s)" % ("已破阵" if th_won_top else "待决战"), th_won_top],
		["三、中原大会 (%d/%d)" % [ch3_cleared, Chapter3Dir.STOPS.size()], ch3_cleared >= Chapter3Dir.STOPS.size()],
		["四、雁门北关 (%s)" % ("已护关" if np_won_top else "终章合战"), np_won_top],
	]
	for rms: Array in rm_stages:
		var stage_done := bool(rms[1])
		var chip_r := PanelContainer.new()
		chip_r.add_theme_stylebox_override("panel", _style_box(Color("#274d40") if stage_done else PAPER_CARD, GOLD if stage_done else Color("#b6a481"), 1, 5, 4))
		chip_r.add_child(_lbl(("★ " if stage_done else "◆ ") + str(rms[0]), 13, Color("#fff7dc") if stage_done else INK))
		rm_row.add_child(chip_r)
	var b_rm_th := _btn("定位天衡绝顶", "Ch2RoadmapJumpTianhengBtn", func() -> void:
		_selected_stop_id = "ch2_tianheng_summit"
		_rebuild()
		stop_selected.emit("ch2_tianheng_summit")
	, false, false)
	b_rm_th.custom_minimum_size.y = 26
	b_rm_th.add_theme_font_size_override("font_size", 13)
	rm_row.add_child(b_rm_th)
	var b_rm_ch3 := _btn("前往第三章 →", "Ch2ProceedToCh3BannerBtn", func() -> void:
		open_chapter3_requested.emit()
	, cleared >= 3 or th_won_top, false)
	b_rm_ch3.custom_minimum_size.y = 26
	b_rm_ch3.add_theme_font_size_override("font_size", 13)
	rm_row.add_child(b_rm_ch3)
	var next_obj := "当前建议："
	if cleared < 3:
		next_obj += "先依次挑战成都、杭州与江南古剑坛（%d/3），积累跨派名器与周天感悟。" % cleared
	elif not th_won_top:
		next_obj += "江湖三关已破！点击下方「天衡绝顶 · 归寂封剑」迎战萧止戈与莫笑生，解锁第三章终线！"
	elif ch3_cleared < Chapter3Dir.STOPS.size():
		next_obj += "天衡封剑大阵已破！点击右上「前往第三章 →」迎战中原大会三阵名宿。"
	elif not np_won_top:
		next_obj += "三阵既胜，即赴第三章末尾「雁门北关赴援」四人并肩护守山河！"
	else:
		next_obj += "全线主线皆已通关！可回看群像演剧、登青城论剑塔或挑战全胜彩蛋。"
	var next_obj_lbl := _lbl(next_obj, 13, JADE if th_won_top else CRIMSON, true)
	next_obj_lbl.name = "Ch2NextObjectiveLabel"
	rm_v.add_child(next_obj_lbl)
	body.add_child(roadmap_banner)

	var leg_top := Chapter1NgPlus.load_legacy()
	var honor_list := Director.earned_honor_titles(_progress, leg_top)
	var title_rib := HFlowContainer.new()
	title_rib.name = "Chapter2TitleRibbon"
	title_rib.add_theme_constant_override("h_separation", 6)
	title_rib.add_theme_constant_override("v_separation", 4)
	if honor_list.is_empty():
		var chip0 := PanelContainer.new()
		chip0.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, Color("#b6a481"), 1, 5, 4))
		chip0.add_child(_lbl("江湖名号：初出蜀山 · 待立清名", 13, MUTED))
		title_rib.add_child(chip0)
	else:
		var lbl_h := _lbl("已立名号：", 14, INK)
		title_rib.add_child(lbl_h)
		for ht: String in honor_list:
			var hchip := PanelContainer.new()
			hchip.add_theme_stylebox_override("panel", _style_box(Color("#2d5a4c"), GOLD, 1, 5, 4))
			hchip.add_child(_lbl("★ " + ht, 13, Color("#fff7dc")))
			title_rib.add_child(hchip)
	body.add_child(title_rib)

	var active_comp := str(_profile.get("companion_id", "tinglan"))
	var yc := Director.year_carryover_summary(_state)
	if bool(yc.get("active", false)):
		var yc_banner := PanelContainer.new()
		yc_banner.name = "Ch2YearCarryoverBanner"
		yc_banner.add_theme_stylebox_override("panel", _style_box(Color("#e8f0e7"), GOLD, 1, 6, 8))
		var yc_v := VBoxContainer.new()
		yc_v.add_theme_constant_override("separation", 2)
		yc_banner.add_child(yc_v)
		yc_v.add_child(_lbl("%s  ｜  %s" % [str(yc.get("headline", "")), str(yc.get("bonus_desc", ""))], 14, JADE, true))
		var b_map := yc.get("banter", {}) as Dictionary
		var b_lbl := _lbl(str(b_map.get(active_comp, b_map.get("tinglan", ""))), 14, Color("#493927"), true)
		b_lbl.name = "Ch2YearBanterLabel"
		yc_v.add_child(b_lbl)
		body.add_child(yc_banner)

	# Inline战前点将 (Companion selector)
	var comp_bar := HFlowContainer.new()
	comp_bar.name = "Chapter2CompanionBar"
	comp_bar.add_theme_constant_override("h_separation", 8)
	comp_bar.add_theme_constant_override("v_separation", 4)
	body.add_child(comp_bar)
	var comp_lbl := _lbl("战前点将：", 15, INK)
	comp_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	comp_bar.add_child(comp_lbl)
	for cmp: Dictionary in Chapter1BuildSystem.COMPANIONS:
		var cid := str(cmp["id"])
		var cname := str(cmp["name"])
		var unlocked_c := Chapter1BuildSystem.is_companion_unlocked(cid, _state, _free_practice)
		var is_sel := (cid == active_comp)
		var cb_lbl := ("★ " + cname) if is_sel else (cname if unlocked_c else cname + "（未结识）")
		var cb := _btn(cb_lbl, "Ch2CompBtn_" + cid, func() -> void: companion_selected.emit(cid), is_sel, not unlocked_c)
		cb.custom_minimum_size.y = 32
		cb.add_theme_font_size_override("font_size", 15)
		comp_bar.add_child(cb)

	# Interactive Ink-Wash World Map (蜀山 -> 成都 -> 杭州 -> 江南古剑坛 + 青城论剑塔)
	var guantao_open := Director.is_guantao_duel_unlocked(_progress)
	var world_map := _JianghuInkWorldMap.new()
	world_map.name = "Chapter2InkWorldMap"
	world_map.custom_minimum_size = Vector2(0, 148 if (narrow or (vp.y > 0.0 and vp.y < 520.0)) else 198)
	world_map.setup({
		"progress": _progress,
		"free_practice": _free_practice,
		"selected_stop_id": _selected_stop_id,
		"guantao_open": guantao_open,
		"stops": Director.STOPS,
		"textures": {
			"ch2_chengdu_arena": TEX_LU,
			"ch2_hangzhou_pavilion": TEX_XIE,
			"ch2_ancient_altar": TEX_CANGYUAN,
			"ch2_ngplus_guantao": TEX_GUANTAO,
		},
	})
	world_map.map_stop_selected.connect(func(sid: String) -> void:
		WuxiaUiSfx.play(self, "seal_stamp", -6.0)
		_selected_stop_id = sid
		_rebuild()
		stop_selected.emit(sid)
	)
	world_map.map_tower_pressed.connect(func() -> void:
		WuxiaUiSfx.play(self, "page_turn", -6.0)
		open_tower_requested.emit()
	)
	body.add_child(world_map)

	# Three stop cards (compact summary row kept below map for quick glance & E2E)
	_cards_row = VBoxContainer.new() if narrow else HBoxContainer.new()
	_cards_row.name = "Chapter2StopsRow"
	_cards_row.add_theme_constant_override("separation", 8)
	body.add_child(_cards_row)
	for st: Dictionary in Director.STOPS:
		var sid := str(st["id"])
		var won := Director.is_stop_won(sid, _progress)
		var unlocked := Director.is_stop_unlocked(sid, _progress, _free_practice)
		var sel := (_selected_stop_id == sid)
		var p := PanelContainer.new()
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bg := PAPER_DONE if won else (Color("#efe5cf") if sel else PAPER_CARD)
		var brd := GOLD if sel else (JADE if won else Color("#a69370"))
		p.add_theme_stylebox_override("panel", _style_box(bg, brd, 2 if sel else 1, 7, 8))
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 2)
		p.add_child(vb)
		var st_stars := AchDir.best_stars_from_map(star_map, [sid])
		vb.add_child(_lbl(str(st["title"]) + (("  " + AchDir.star_badge_text(st_stars)) if st_stars > 0 else ""), 16, INK, true))
		vb.add_child(_lbl("守关：%s  ·  %s" % [str(st["boss"]), str(st["place"])], 13, CRIMSON, true))
		vb.add_child(_lbl("赏格：%s" % str(st["reward_desc"]), 13, JADE, true))
		var btn_txt := "★ 已破此关（可再战）" if won else ("查看行程与方略" if unlocked else "需先破成都、杭州两关")
		var sb := _btn(btn_txt, "Ch2StopBtn_" + sid, func() -> void:
			_selected_stop_id = sid
			_rebuild()
			stop_selected.emit(sid)
		, sel, not unlocked)
		sb.custom_minimum_size.y = 30
		sb.add_theme_font_size_override("font_size", 14)
		vb.add_child(sb)
		_cards_row.add_child(p)

	# Dual-city Heroine Duet Row (红颜合战 · 破相演武)
	var duet_row: Container = VBoxContainer.new() if narrow else HBoxContainer.new()
	duet_row.name = "Chapter2HeroineDuetsRow"
	duet_row.add_theme_constant_override("separation", 8)
	body.add_child(duet_row)
	for hd: Dictionary in Director.HEROINE_DUET_STOPS:
		var hsid := str(hd["id"])
		var hwon := Director.is_stop_won(hsid, _progress)
		var hsel := (_selected_stop_id == hsid)
		var hp := PanelContainer.new()
		hp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var hbg := PAPER_DONE if hwon else (Color("#f4e2da") if hsel else Color("#faf2ea"))
		var hbrd := GOLD if hsel else (JADE if hwon else CRIMSON)
		hp.add_theme_stylebox_override("panel", _style_box(hbg, hbrd, 2 if hsel else 1, 7, 7))
		var hvb := VBoxContainer.new()
		hvb.add_theme_constant_override("separation", 2)
		hp.add_child(hvb)
		var hd_stars := AchDir.best_stars_from_map(star_map, [hsid])
		hvb.add_child(_lbl(str(hd["title"]) + (("  " + AchDir.star_badge_text(hd_stars)) if hd_stars > 0 else ""), 15, CRIMSON, true))
		hvb.add_child(_lbl("守关：%s  ·  %s" % [str(hd["boss"]), str(hd["reward_desc"])], 13, INK, true))
		var hbtn := _btn("★ 已破相（可再战）" if hwon else "查看红颜合战 · 破相演武", "Ch2StopBtn_" + hsid, func() -> void:
			_selected_stop_id = hsid
			_rebuild()
			stop_selected.emit(hsid)
		, hsel, false)
		hbtn.custom_minimum_size.y = 28
		hbtn.add_theme_font_size_override("font_size", 14)
		hvb.add_child(hbtn)
		duet_row.add_child(hp)

	# Climax Story Battle Banner: 天衡绝顶 · 归寂封剑终战
	var th_won := Director.is_stop_won("ch2_tianheng_summit", _progress)
	var th_sel := (_selected_stop_id == "ch2_tianheng_summit")
	var th_card := PanelContainer.new()
	th_card.name = "Chapter2TianhengSummitCard"
	th_card.add_theme_stylebox_override("panel", _style_box(PAPER_DONE if th_won else (Color("#efe2d4") if th_sel else Color("#f8efe6")), GOLD if th_sel else (JADE if th_won else CRIMSON), 2 if th_sel else 1, 7, 6))
	var th_h: Container = VBoxContainer.new() if narrow else HBoxContainer.new()
	th_h.add_theme_constant_override("separation", 10)
	th_card.add_child(th_h)
	var th_v := VBoxContainer.new()
	th_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	th_v.add_theme_constant_override("separation", 1)
	var th_stars := AchDir.best_stars_from_map(star_map, ["ch2_tianheng_summit"])
	th_v.add_child(_lbl("★ 终局主线 · 天衡绝顶 · 归寂封剑" + ("（已破阵）" if th_won else "") + ((" · " + AchDir.star_badge_text(th_stars)) if th_stars > 0 else ""), 15, CRIMSON, true))
	th_v.add_child(_lbl("天衡尊者·萧止戈 × 残戏客·莫笑生 · 破除封剑大阵并揭开双煞终局真相（260 钱文 + 楚汐/红缨情义 +15）", 13, INK, true))
	th_h.add_child(th_v)
	var th_btn := _btn("★ 已破阵（可再战）" if th_won else "查看终局主线 · 决战天衡", "Ch2StopBtn_ch2_tianheng_summit", func() -> void:
		_selected_stop_id = "ch2_tianheng_summit"
		_rebuild()
		stop_selected.emit("ch2_tianheng_summit")
	, th_sel, false)
	th_btn.custom_minimum_size.y = 30
	th_btn.add_theme_font_size_override("font_size", 14)
	th_h.add_child(th_btn)
	body.add_child(th_card)

	# Selected stop narrative + 2 choices -> launch battle
	if mobile_scroll:
		_detail_box = VBoxContainer.new()
		_detail_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_detail_box.add_theme_constant_override("separation", 8)
		body.add_child(_detail_box)
	else:
		var detail_scroll := ScrollContainer.new()
		detail_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		root.add_child(detail_scroll)
		_detail_box = VBoxContainer.new()
		_detail_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_detail_box.add_theme_constant_override("separation", 8)
		detail_scroll.add_child(_detail_box)

	var sel_stop: Dictionary = Director.find_stop(_selected_stop_id)
	if not sel_stop.is_empty():
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", _style_box(Color("#f1e8d6"), Color("#8e7952"), 1, 8, 14))
		var dv := VBoxContainer.new()
		dv.add_theme_constant_override("separation", 6)
		panel.add_child(dv)
		dv.add_child(_lbl("%s · 战前见闻" % str(sel_stop["title"]), 19, JADE))
		dv.add_child(_lbl(str(sel_stop["intro"]), 16, INK, true))
		for dlg_line: String in sel_stop.get("pre_dialogue", []):
			dv.add_child(_lbl("  " + dlg_line, 15, Color("#4a3b2a"), true))
		dv.add_child(_lbl(Director.companion_dialogue_note(_selected_stop_id, str(_profile.get("companion_id", "tinglan"))), 15, CRIMSON, true))
		var rel_react := Director.relic_reaction(_selected_stop_id, _profile)
		if not rel_react.is_empty():
			var rl := _lbl(rel_react, 15, Color("#7c3812"), true)
			rl.name = "Chapter2RelicReactionLabel"
			dv.add_child(rl)
		var stop_cast_map := {
			"ch2_chengdu_arena": [["lu_chenzhou", "陆沉舟 · 主将", "fierce"], ["jinjiang_archer", "锦江神射手 · 游击", "fierce"], ["su_ahe", "苏阿禾 · 药单线", "worried"]],
			"ch2_hangzhou_pavilion": [["xie_qingqiu", "谢清秋 · 楼主", "smile"], ["xihu_musician", "西湖琴剑客 · 护桥", "fierce"], ["tea_doctor", "清溪茶博士 · 风信", "smile"]],
			"ch2_ancient_altar": [["boss_cangyuan", "苍玄剑主 · 古坛", "fierce"], ["xuanxiao", "玄霄 · 剑灵共鸣", "serious"]],
			"ch2_chengdu_hongying_duet": [["hongying", "祝红缨 · 合战", "fierce"], ["moxiaosheng", "莫笑生 · 破相", "smile"]],
			"ch2_hangzhou_chuxi_duet": [["chuxi", "林楚汐 · 伞剑", "fierce"], ["xiaozhige", "萧止戈 · 重剑", "serious"]],
			"ch2_tianheng_summit": [["xiaozhige", "萧止戈 · 归寂", "serious"], ["moxiaosheng", "莫笑生 · 幻相", "fierce"]],
			"ch2_ngplus_guantao": [["uncle_guantao", "余观涛 · 青松", "smile"]],
		}
		var cast_specs: Array = stop_cast_map.get(_selected_stop_id, []) as Array
		if not cast_specs.is_empty():
			var cast_row := HFlowContainer.new()
			cast_row.name = "Ch2StopCastPreviewRow"
			cast_row.add_theme_constant_override("h_separation", 8)
			cast_row.add_theme_constant_override("v_separation", 6)
			for cs_v: Variant in cast_specs:
				if not (cs_v is Array):
					continue
				var cs := cs_v as Array
				var c_chip := PanelContainer.new()
				c_chip.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, Color("#b9a47d"), 1, 6, 4))
				var ch_b := HBoxContainer.new()
				ch_b.add_theme_constant_override("separation", 6)
				var c_tr := TextureRect.new()
				c_tr.custom_minimum_size = Vector2(36, 36)
				c_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				c_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				c_tr.texture = ActorCls.get_bust_expression_texture(str(cs[0]), str(cs[2]))
				ch_b.add_child(c_tr)
				var c_lb := _lbl(str(cs[1]), 14, INK)
				c_lb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				ch_b.add_child(c_lb)
				c_chip.add_child(ch_b)
				cast_row.add_child(c_chip)
			dv.add_child(cast_row)
		var unlocked_now := Director.is_stop_unlocked(_selected_stop_id, _progress, _free_practice)
		var won_now := Director.is_stop_won(_selected_stop_id, _progress)
		var pre_scene_map := {
			"ch2_chengdu_arena": "story_ch2_chengdu_pre",
			"ch2_hangzhou_pavilion": "story_ch2_hangzhou_pre",
			"ch2_ancient_altar": "story_ch2_altar_pre",
			"ch2_chengdu_hongying_duet": "story_ch2_hongying_duet_pre",
			"ch2_hangzhou_chuxi_duet": "story_ch2_chuxi_duet_pre",
			"ch2_tianheng_summit": "story_tianheng_summit_pre",
		}
		var post_scene_map := {
			"ch2_chengdu_arena": "story_ch2_chengdu_post",
			"ch2_hangzhou_pavilion": "story_ch2_hangzhou_post",
			"ch2_ancient_altar": "story_ch2_altar_post",
			"ch2_chengdu_hongying_duet": "story_ch2_hongying_duet_post",
			"ch2_hangzhou_chuxi_duet": "story_ch2_chuxi_duet_post",
			"ch2_tianheng_summit": "story_tianheng_summit_post",
		}
		var vignette_map := {
			"ch2_chengdu_arena": ["story_ensemble_jinjiang_herb_night", "★ 群像外传 · 锦江夜验百草箱"],
			"ch2_hangzhou_pavilion": ["story_ensemble_westlake_tea_scroll", "★ 群像外传 · 断桥茶烟护残卷"],
			"ch2_ancient_altar": ["story_ensemble_twin_altars_resonance", "★ 群像外传 · 双坛剑魄共鸣"],
			"ch2_tianheng_summit": ["story_pre_tianheng_eve", "★ 决战前夜 · 天衡灯前拭剑"],
		}
		if pre_scene_map.has(_selected_stop_id):
			var drama_bar := HFlowContainer.new()
			drama_bar.add_theme_constant_override("h_separation", 8)
			drama_bar.add_theme_constant_override("v_separation", 6)
			var pre_sid := str(pre_scene_map[_selected_stop_id])
			var drama_b := _btn("★ 战前演剧 · 观看交锋（演毕开战）", "Ch2PreDramaBtn_" + _selected_stop_id, func() -> void:
				open_stop_drama_requested.emit(pre_sid, _selected_stop_id, "atk")
			, true, not unlocked_now)
			drama_b.custom_minimum_size.y = 36
			drama_b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			drama_b.add_theme_stylebox_override("normal", _style_box(CRIMSON, GOLD, 2, 6, 8))
			drama_b.add_theme_stylebox_override("hover", _style_box(CRIMSON.lightened(0.10), GOLD, 2, 6, 8))
			drama_bar.add_child(drama_b)
			if post_scene_map.has(_selected_stop_id):
				var post_sid := str(post_scene_map[_selected_stop_id])
				var post_b := _btn("▶ 战后余韵回看", "Ch2PostDramaBtn_" + _selected_stop_id, func() -> void:
					open_stop_drama_requested.emit(post_sid, "", "")
				, false, not (won_now or _free_practice))
				post_b.custom_minimum_size.y = 36
				drama_bar.add_child(post_b)
			if vignette_map.has(_selected_stop_id):
				var v_spec := vignette_map[_selected_stop_id] as Array
				var vig_sid := str(v_spec[0])
				var vig_b := _btn(str(v_spec[1]), "Ch2EnsembleVignetteBtn_" + _selected_stop_id, func() -> void:
					open_stop_drama_requested.emit(vig_sid, "", "")
				, false, false)
				vig_b.custom_minimum_size.y = 36
				drama_bar.add_child(vig_b)
			dv.add_child(drama_bar)
		var sc_chain: Array = Director.scenic_chain_for_stop(_selected_stop_id)
		if not sc_chain.is_empty():
			var sc_lbl_txt := "★ 关联五境名胜剧情试锋："
			if _selected_stop_id in ["ch2_chengdu_arena", "ch2_chengdu_hongying_duet"]:
				sc_lbl_txt = "★ 成都五境关卡链（点击直入剧情与实战）："
			elif _selected_stop_id in ["ch2_hangzhou_pavilion", "ch2_hangzhou_chuxi_duet"]:
				sc_lbl_txt = "★ 杭州五境关卡链（点击直入剧情与实战）："
			elif _selected_stop_id == "ch2_ngplus_guantao":
				sc_lbl_txt = "★ 蜀山五境秘境链（点击直入剧情与实战）："
			dv.add_child(_lbl(sc_lbl_txt, 14, JADE, true))
			var sc_flow := HFlowContainer.new()
			sc_flow.name = "Ch2ScenicChainRow"
			sc_flow.add_theme_constant_override("h_separation", 6)
			sc_flow.add_theme_constant_override("v_separation", 6)
			for sci: Variant in sc_chain:
				if not (sci is Dictionary):
					continue
				var scd := sci as Dictionary
				var st_id := str(scd.get("stage_id", ""))
				var fk := str(scd.get("flag", ""))
				var done_sc := bool(_flags.get(fk, false))
				var sc_stars := AchDir.best_stars_from_map(star_map, [fk.trim_suffix("_won"), st_id])
				var sc_lead := AchDir.star_badge_text(sc_stars) if sc_stars > 0 else ("●" if done_sc else "◇")
				var s_btn := _btn("%s %s · %s" % [sc_lead, str(scd.get("short", "")), str(scd.get("who", ""))], "Ch2ScenicBtn_" + st_id, func() -> void:
					open_scenic_stage_requested.emit(st_id)
				, false, false)
				s_btn.custom_minimum_size.y = 30
				s_btn.add_theme_font_size_override("font_size", 13)
				sc_flow.add_child(s_btn)
			dv.add_child(sc_flow)
		var ch_row := HBoxContainer.new()
		ch_row.add_theme_constant_override("separation", 10)
		dv.add_child(ch_row)
		for ch_opt: Dictionary in sel_stop.get("choices", []):
			var b := _btn(str(ch_opt["label"]), "Ch2Launch_" + _selected_stop_id + "_" + str(ch_opt["id"]), func() -> void:
				launch_ch2_battle.emit(_selected_stop_id, str(ch_opt["boon"]))
			, true, not unlocked_now)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.custom_minimum_size.y = 40
			ch_row.add_child(b)
		var city_boon := Director.city_item_boon_for(_selected_stop_id, _flags)
		if not city_boon.is_empty():
			if bool(city_boon.get("unlocked", false)):
				var cb := _btn(str(city_boon["label"]), "Ch2LaunchCity_" + _selected_stop_id, func() -> void:
					launch_ch2_battle.emit(_selected_stop_id, str(city_boon["boon"]))
				, true, not unlocked_now)
				cb.custom_minimum_size.y = 38
				dv.add_child(cb)
			else:
				dv.add_child(_lbl("双城风物提示：" + str(city_boon.get("hint", "")), 14, MUTED, true))
		_detail_box.add_child(panel)

	if not _last_won_stop.is_empty():
		var won_stop := Director.find_stop(_last_won_stop)
		var post_lines: Array = won_stop.get("post_dialogue", []) as Array
		if not post_lines.is_empty():
			var post_card := PanelContainer.new()
			post_card.name = "Chapter2PostDialogueCard"
			post_card.add_theme_stylebox_override("panel", _style_box(Color("#f7efd9"), GOLD, 2, 8, 12))
			var pvb := VBoxContainer.new()
			pvb.add_theme_constant_override("separation", 6)
			post_card.add_child(pvb)
			pvb.add_child(_lbl("★ 战果捷报 · %s" % str(won_stop.get("title", "")), 18, CRIMSON))
			var loot_scroll := HBoxContainer.new()
			loot_scroll.name = "Chapter2VictoryLootScroll"
			loot_scroll.add_theme_constant_override("separation", 8)
			pvb.add_child(loot_scroll)
			var sil_amt := 260 if _last_won_stop == "ch2_tianheng_summit" else (180 if _last_won_stop == "ch2_ngplus_guantao" else 150)
			for badge_t: String in [
				"钱文 +%d" % sil_amt,
				"同门情义 +10",
				"周天感悟 +1" if _last_won_stop != "ch2_ngplus_guantao" else "青松印记",
				str(won_stop.get("reward_desc", "")),
			]:
				var chip := PanelContainer.new()
				chip.add_theme_stylebox_override("panel", _style_box(Color("#2f584c"), GOLD, 1, 5, 5))
				chip.add_child(_lbl(badge_t, 14, Color("#fff8e4")))
				loot_scroll.add_child(chip)
			for pl: Variant in post_lines:
				pvb.add_child(_lbl(str(pl), 15, INK, true))
			var post_act_row := HBoxContainer.new()
			post_act_row.add_theme_constant_override("separation", 10)
			pvb.add_child(post_act_row)
			var post_scene_map := {
				"ch2_chengdu_arena": "story_ch2_chengdu_post",
				"ch2_hangzhou_pavilion": "story_ch2_hangzhou_post",
				"ch2_ancient_altar": "story_ch2_altar_post",
				"ch2_chengdu_hongying_duet": "story_ch2_hongying_duet_post",
				"ch2_hangzhou_chuxi_duet": "story_ch2_chuxi_duet_post",
				"ch2_tianheng_summit": "story_tianheng_summit_post",
			}
			if post_scene_map.has(_last_won_stop):
				var p_sid := str(post_scene_map[_last_won_stop])
				var p_dr_btn := _btn("★ 观看战后收官演剧", "Ch2PostDramaBtn", func() -> void:
					open_stop_drama_requested.emit(p_sid, "", "")
				, true)
				p_dr_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				p_dr_btn.custom_minimum_size.y = 34
				p_dr_btn.add_theme_stylebox_override("normal", _style_box(CRIMSON, GOLD, 2, 5, 6))
				post_act_row.add_child(p_dr_btn)
			var b_go := _btn("★ 立即前往剑心行囊配装 [K]", "VictoryOpenBuildButton", func() -> void: open_build_requested.emit(), true)
			b_go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b_go.custom_minimum_size.y = 34
			post_act_row.add_child(b_go)
			_detail_box.add_child(post_card)

	var g_won := Director.is_stop_won("ch2_ngplus_guantao", _progress)
	var g_card := PanelContainer.new()
	g_card.name = "Chapter2GuantaoSecretCard"
	g_card.add_theme_stylebox_override("panel", _style_box(Color("#e8efe8") if guantao_open else Color("#ece5d6"), JADE if guantao_open else Color("#a69370"), 1, 7, 10))
	var gh := HBoxContainer.new()
	gh.add_theme_constant_override("separation", 10)
	g_card.add_child(gh)
	var gv := VBoxContainer.new()
	gv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gv.add_theme_constant_override("separation", 2)
	var g_stars := AchDir.best_stars_from_map(star_map, ["ch2_ngplus_guantao"])
	gv.add_child(_lbl("★ 二周目 / 破关彩蛋 · 余观涛青松试剑" + ("（已胜出）" if g_won else "") + ((" · " + AchDir.star_badge_text(g_stars)) if g_stars > 0 else ""), 17, JADE if guantao_open else MUTED, true))
	gv.add_child(_lbl("通关任意周目或破开江湖任意一关即可解锁与余观涛师叔实战讨教。" if not guantao_open else "余观涛师叔已备好青松剑，随时可点击查看招式与接战。", 14, INK if guantao_open else MUTED, true))
	gh.add_child(gv)
	gh.add_child(_btn("查看切磋" if guantao_open else "尚未解锁", "Ch2StopBtn_ch2_ngplus_guantao", func() -> void:
		_selected_stop_id = "ch2_ngplus_guantao"
		_rebuild()
		stop_selected.emit("ch2_ngplus_guantao")
	, guantao_open and _selected_stop_id == "ch2_ngplus_guantao", not guantao_open))
	_detail_box.add_child(g_card)

	var leg := Chapter1NgPlus.load_legacy()
	var t_card := PanelContainer.new()
	t_card.name = "Chapter2SwordTowerCard"
	t_card.add_theme_stylebox_override("panel", _style_box(Color("#eae7dc"), Color("#7c6a4a"), 1, 7, 10))
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 10)
	t_card.add_child(th)
	var tv := VBoxContainer.new()
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv.add_theme_constant_override("separation", 2)
	tv.add_child(_lbl("◆ 重复挑战玩法 · 青城论剑塔（五层连战）", 17, CRIMSON))
	tv.add_child(_lbl("连战成都、杭州、松院至苍玄古坛五层名宿，每破一层可三选一机缘增益；当前纪录：最高第 %d / 5 层 · 已登顶 %d 次。" % [
		int(leg.get("tower_best_floor", 0)),
		int(leg.get("tower_clears", 0)),
	], 12, INK, true))
	th.add_child(tv)
	th.add_child(_btn("登塔试剑", "Ch2TowerEntryButton", func() -> void: open_tower_requested.emit(), true))
	_detail_box.add_child(t_card)

	if cleared >= 3 or th_won:
		var ep := Director.true_ending_for(str(_profile.get("companion_id", "tinglan")), _progress)
		var ep_card := PanelContainer.new()
		ep_card.name = "Chapter2TrueEndingCard"
		ep_card.add_theme_stylebox_override("panel", _style_box(Color("#e3efe6"), GOLD, 2, 8, 14))
		var evb := VBoxContainer.new()
		evb.add_theme_constant_override("separation", 6)
		ep_card.add_child(evb)
		evb.add_child(_lbl("★ " + str(ep["title"]), 20, CRIMSON))
		evb.add_child(_lbl(str(ep["line"]), 16, INK, true))
		var to_ch3_b := _btn("★ 前往第三章 · 中原大会与雁门北关 →", "Ch2TrueEndingToCh3Btn", func() -> void:
			open_chapter3_requested.emit()
		, true, false)
		to_ch3_b.custom_minimum_size.y = 34
		evb.add_child(to_ch3_b)
		_detail_box.add_child(ep_card)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		accept_event()
		closed.emit()


class _JianghuInkWorldMap extends Control:
	signal map_stop_selected(stop_id: String)
	signal map_tower_pressed

	var _progress: Dictionary = {}
	var _free: bool = true
	var _selected_id: String = "ch2_chengdu_arena"
	var _guantao_open: bool = false
	var _textures: Dictionary = {}

	func setup(cfg: Dictionary) -> void:
		_progress = (cfg.get("progress", {}) as Dictionary).duplicate(true)
		_free = bool(cfg.get("free_practice", true))
		_selected_id = str(cfg.get("selected_stop_id", "ch2_chengdu_arena"))
		_guantao_open = bool(cfg.get("guantao_open", false))
		_textures = cfg.get("textures", {}) as Dictionary
		_rebuild_pins()

	func _rebuild_pins() -> void:
		for ch: Node in get_children():
			ch.queue_free()
		var pins: Array[Dictionary] = [
			{"id": "ch2_chengdu_arena", "name": "MapNode_ch2_chengdu_arena", "title": "一 · 成都万里桥", "u": 0.34, "v": 0.42, "won": bool(_progress.get("chengdu_won", false)), "locked": false},
			{"id": "ch2_hangzhou_pavilion", "name": "MapNode_ch2_hangzhou_pavilion", "title": "二 · 杭州听剑楼", "u": 0.57, "v": 0.56, "won": bool(_progress.get("hangzhou_won", false)), "locked": false},
			{"id": "ch2_ancient_altar", "name": "MapNode_ch2_ancient_altar", "title": "三 · 江南古剑坛", "u": 0.80, "v": 0.36, "won": bool(_progress.get("altar_won", false)), "locked": not _free and not (bool(_progress.get("chengdu_won", false)) and bool(_progress.get("hangzhou_won", false)))},
			{"id": "_tower", "name": "MapNode_tower", "title": "青城论剑塔", "u": 0.15, "v": 0.22, "won": false, "locked": false},
		]
		if _guantao_open:
			pins.append({"id": "ch2_ngplus_guantao", "name": "MapNode_guantao", "title": "★ 师叔试剑", "u": 0.19, "v": 0.78, "won": bool(_progress.get("guantao_won", false)), "locked": false})

		for p: Dictionary in pins:
			var pid := str(p["id"])
			var sel := (pid == _selected_id)
			var won := bool(p["won"])
			var locked := bool(p["locked"])
			var u := float(p["u"])
			var v := float(p["v"])
			var btn := Button.new()
			btn.name = str(p["name"])
			btn.focus_mode = Control.FOCUS_ALL
			btn.disabled = locked
			btn.anchor_left = u
			btn.anchor_right = u
			btn.anchor_top = v
			btn.anchor_bottom = v
			btn.offset_left = -74
			btn.offset_right = 74
			btn.offset_top = -21
			btn.offset_bottom = 21
			var stamp := " [破]" if won else (" [锁]" if locked else "")
			btn.text = str(p["title"]) + stamp
			btn.add_theme_font_size_override("font_size", 14)
			var st := StyleBoxFlat.new()
			st.bg_color = Color("#2f584c") if pid == "_tower" else (Color("#dfece4") if won else (Color("#7c2f24") if sel else Color("#f7eed8")))
			st.border_color = Color("#ffd573") if sel else (Color("#2d6355") if won else Color("#a68449"))
			st.set_border_width_all(2 if sel else 1)
			st.set_corner_radius_all(8)
			st.content_margin_left = 40 if _textures.has(pid) else 10
			st.content_margin_right = 8
			st.content_margin_top = 4
			st.content_margin_bottom = 4
			btn.add_theme_stylebox_override("normal", st)
			var hov := st.duplicate() as StyleBoxFlat
			hov.bg_color = st.bg_color.lightened(0.08)
			hov.border_color = Color("#ffd573")
			btn.add_theme_stylebox_override("hover", hov)
			var fg := Color("#fff8e4") if (pid == "_tower" or (sel and not won)) else Color("#2e2923")
			btn.add_theme_color_override("font_color", fg)
			btn.add_theme_color_override("font_hover_color", fg)
			if _textures.has(pid) and _textures[pid] != null:
				var icon_bg := PanelContainer.new()
				icon_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
				icon_bg.anchor_left = 0.0
				icon_bg.anchor_top = 0.5
				icon_bg.anchor_bottom = 0.5
				icon_bg.offset_left = 5
				icon_bg.offset_right = 37
				icon_bg.offset_top = -16
				icon_bg.offset_bottom = 16
				var ib := StyleBoxFlat.new()
				ib.bg_color = Color("#ebe1cc")
				ib.border_color = Color("#c69a47")
				ib.set_border_width_all(1)
				ib.set_corner_radius_all(16)
				icon_bg.add_theme_stylebox_override("panel", ib)
				var tr := TextureRect.new()
				tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tr.texture = _textures[pid] as Texture2D
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				icon_bg.add_child(tr)
				btn.add_child(icon_bg)
			btn.pressed.connect(func() -> void:
				if pid == "_tower":
					map_tower_pressed.emit()
				else:
					map_stop_selected.emit(pid)
			)
			add_child(btn)

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 100 or h < 60:
			return
		# Xuan-paper scroll canvas + 青绿山水 layered Shu-to-Jiangnan landscape
		draw_rect(Rect2(0, 0, w, h), Color("#eadec4"))
		draw_rect(Rect2(0, 0, w, h), Color("#9d8048"), false, 2.0)

		# Distant indigo-jade peaks (Shu mountains -> Jiangnan hills)
		draw_colored_polygon(PackedVector2Array([
			Vector2(0, h), Vector2(0, h * 0.28), Vector2(w * 0.09, h * 0.14),
			Vector2(w * 0.21, h * 0.36), Vector2(w * 0.34, h * 0.22),
			Vector2(w * 0.48, h * 0.44), Vector2(w * 0.66, h * 0.30),
			Vector2(w * 0.82, h * 0.18), Vector2(w, h * 0.34), Vector2(w, h),
		]), Color(0.24, 0.41, 0.37, 0.24))

		draw_colored_polygon(PackedVector2Array([
			Vector2(0, h), Vector2(0, h * 0.56), Vector2(w * 0.16, h * 0.42),
			Vector2(w * 0.36, h * 0.64), Vector2(w * 0.58, h * 0.50),
			Vector2(w * 0.78, h * 0.62), Vector2(w, h * 0.48), Vector2(w, h),
		]), Color(0.32, 0.52, 0.43, 0.20))

		# Winding Yangtze / West Lake turquoise waterway
		var river := PackedVector2Array([
			Vector2(w * 0.02, h * 0.82), Vector2(w * 0.22, h * 0.72),
			Vector2(w * 0.44, h * 0.78), Vector2(w * 0.65, h * 0.66),
			Vector2(w * 0.88, h * 0.74), Vector2(w * 0.99, h * 0.60),
		])
		draw_polyline(river, Color(0.24, 0.55, 0.58, 0.38), 16.0, true)
		draw_polyline(river, Color(0.45, 0.75, 0.76, 0.30), 6.0, true)

		# Courier Post Trail: Shushan -> Chengdu -> Hangzhou -> Ancient Altar
		var pts: Array[Vector2] = [
			Vector2(w * 0.06, h * 0.50),
			Vector2(w * 0.34, h * 0.42),
			Vector2(w * 0.57, h * 0.56),
			Vector2(w * 0.80, h * 0.36),
		]
		for i: int in pts.size() - 1:
			draw_dashed_line(pts[i], pts[i + 1], Color("#8e3929"), 2.5, 8.0)
		draw_dashed_line(pts[0], Vector2(w * 0.15, h * 0.22), Color("#2d6355"), 2.0, 6.0)
		if _guantao_open:
			draw_dashed_line(pts[0], Vector2(w * 0.19, h * 0.78), Color("#b88e42"), 2.0, 5.0)

		# Starting landmark seal: 蜀山山门
		var font := get_theme_default_font()
		draw_circle(pts[0], 11.0, Color("#2d6355"))
		draw_circle(pts[0], 11.0, Color("#f7eed8"), false, 1.5)
		draw_string(font, Vector2(maxf(8.0, pts[0].x - 24.0), pts[0].y + 25.0), "蜀山山门", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#2e2923"))
		draw_string(font, Vector2(w - 132.0, 22.0), "蜀道出川万里舆图", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#7c623d"))
