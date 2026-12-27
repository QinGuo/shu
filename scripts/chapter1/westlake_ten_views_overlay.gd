extends Control
class_name WestLakeTenViewsOverlay

## 杭州城 · 主线剧情 / 支线奇遇 / 西湖十景 统一总览浮窗

signal visit_requested(view_id: String)
signal story_requested(view_id: String)
signal battle_requested(view_id: String)
signal main_act_story_requested(act_id: String)
signal main_act_battle_requested(act_id: String)
signal side_encounter_requested(sq_id: String, enc_id: String, scene_id: String, comp_id: String)
signal side_story_requested(sq_id: String, story_id: String)
signal closed()

const Director := preload("res://scripts/chapter1/westlake_ten_views_director.gd")

const PAPER := Color("#f5edd8")
const CARD := Color("#fbf6ea")
const CARD_DONE := Color("#eef5ee")
const INK := Color("#231c15")
const MUTED := Color("#5e5143")
const GOLD := Color("#c69b49")
const JADE := Color("#2d6355")
const CRIMSON := Color("#8c2d23")
const INDIGO := Color("#2c4a6b")

var _scrim: ColorRect
var _win: PanelContainer
var _title_lbl: Label
var _close_btn: Button
var _subtitle: Label
var _progress_lbl: Label
var _title_badge: PanelContainer
var _tab_row: HBoxContainer
var _tab_btns: Dictionary = {}
var _grid: GridContainer
var _scroll: ScrollContainer
var _theme_res: Theme
var _summary: Dictionary = {}
var _can_visit := true
var _active_tab := "views"
var _last_narrow := false


func _init() -> void:
	name = "WestLakeTenViewsOverlay"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1340


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_sync_responsive_size()
	get_viewport().size_changed.connect(_sync_responsive_size)


static func _box(bg: Color, border: Color, radius := 8, bw := 1, px := 12, py := 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = px
	sb.content_margin_right = px
	sb.content_margin_top = py
	sb.content_margin_bottom = py
	return sb


static func _lbl(txt: String, sz: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _btn(txt: String, node_name: String, bg: Color, border: Color, col: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = txt
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", col)
	b.add_theme_stylebox_override("normal", _box(bg, border, 6, 1, 10, 5))
	b.add_theme_stylebox_override("hover", _box(bg.lightened(0.08), border, 6, 1, 10, 5))
	b.add_theme_stylebox_override("pressed", _box(bg.darkened(0.08), border, 6, 1, 10, 5))
	b.pressed.connect(cb)
	return b


func _build() -> void:
	_scrim = ColorRect.new()
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.color = Color(0.05, 0.04, 0.03, 0.72)
	add_child(_scrim)

	_win = PanelContainer.new()
	_win.name = "WestLakeTenViewsWindow"
	_win.set_anchors_preset(Control.PRESET_CENTER)
	_win.add_theme_stylebox_override("panel", _box(PAPER, GOLD, 12, 2, 18, 16))
	add_child(_win)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	_win.add_child(root)

	var narrow := get_viewport().get_visible_rect().size.x < 680.0 if get_viewport() != null else false
	_last_narrow = narrow
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 6 if narrow else 10)
	root.add_child(head)

	var titles := VBoxContainer.new()
	titles.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	titles.add_theme_constant_override("separation", 2)
	head.add_child(titles)
	_title_lbl = _lbl("临安杭州总志" if narrow else "临安杭州总志 · 主线 / 支线 / 西湖十景", 16 if narrow else 21, INK)
	_title_lbl.clip_text = narrow
	titles.add_child(_title_lbl)
	_subtitle = _lbl("五幕江南主线、十一卷市井红颜支线与西湖十景实战画卷皆可于此直达。", 11 if narrow else 13, MUTED, true)
	titles.add_child(_subtitle)

	_title_badge = PanelContainer.new()
	_title_badge.name = "WestLakeTenViewsTitleBadge"
	_title_badge.visible = false
	_title_badge.add_theme_stylebox_override("panel", _box(Color("#f7ebd0"), GOLD, 6, 1, 10, 4))
	_title_badge.add_child(_lbl("称号：十景听雨客", 15, CRIMSON))
	head.add_child(_title_badge)

	_progress_lbl = _lbl("主线 0/5 · 支线 0/11 · 十景 0/10", 12 if narrow else 14, JADE)
	_progress_lbl.visible = not narrow
	head.add_child(_progress_lbl)

	_close_btn = _btn("合上" if narrow else "关闭 (Esc)", "WestLakeCloseBtn", Color("#ebe0cb"), GOLD.darkened(0.15), INK, func() -> void:
		closed.emit()
		queue_free()
	)
	_close_btn.custom_minimum_size.y = 38 if narrow else 34
	head.add_child(_close_btn)

	_tab_row = HBoxContainer.new()
	_tab_row.name = "HangzhouChronicleTabRow"
	_tab_row.add_theme_constant_override("separation", 5 if narrow else 8)
	root.add_child(_tab_row)
	for tab_spec: Array in [
		["main", "TabBtn_main", "主线" if narrow else "主线剧情与决战"],
		["views", "TabBtn_views", "西湖十景" if narrow else "西湖十景志"],
		["side", "TabBtn_side", "支线红颜" if narrow else "支线奇遇与红颜"],
	]:
		var tid := str(tab_spec[0])
		var bname := str(tab_spec[1])
		var label_txt := str(tab_spec[2])
		var tb := _btn(label_txt, bname, CARD, GOLD.darkened(0.2), INK, func() -> void:
			_switch_tab(tid)
		)
		tb.custom_minimum_size.y = 38 if narrow else 34
		if narrow:
			tb.add_theme_font_size_override("font_size", 14)
		_tab_row.add_child(tb)
		_tab_btns[tid] = tb

	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(_scroll)

	_grid = GridContainer.new()
	_grid.name = "WestLakeTenViewsGrid"
	_grid.columns = 2
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 10)
	_scroll.add_child(_grid)


func _sync_responsive_size() -> void:
	if _win == null or get_viewport() == null:
		return
	var vp := get_viewport().get_visible_rect().size
	var narrow := vp.x < 680.0
	var w := minf(1080.0, maxf(300.0, vp.x - (16.0 if narrow else 72.0)))
	var h := minf(720.0, maxf(300.0, vp.y - (16.0 if vp.y < 520.0 else 68.0)))
	_win.custom_minimum_size = Vector2.ZERO
	_win.add_theme_stylebox_override("panel", _box(PAPER, GOLD, 12, 2, 10 if narrow else 18, 10 if narrow else 16))
	_win.offset_left = -w * 0.5
	_win.offset_top = -h * 0.5
	_win.offset_right = w * 0.5
	_win.offset_bottom = h * 0.5
	if is_instance_valid(_title_lbl):
		_title_lbl.text = "临安杭州总志" if narrow else "临安杭州总志 · 主线 / 支线 / 西湖十景"
		_title_lbl.add_theme_font_size_override("font_size", 18 if narrow else 21)
		_title_lbl.clip_text = narrow
	if is_instance_valid(_progress_lbl):
		_progress_lbl.visible = not narrow
	if is_instance_valid(_close_btn):
		_close_btn.text = "合上" if narrow else "关闭 (Esc)"
		_close_btn.custom_minimum_size.y = 38 if narrow else 34
	if is_instance_valid(_subtitle):
		_subtitle.add_theme_font_size_override("font_size", 13 if narrow else 15)
	if _grid != null:
		if _active_tab == "main":
			_grid.columns = 1
		else:
			_grid.columns = 1 if w < 740.0 else 2
	if narrow != _last_narrow:
		_last_narrow = narrow
		if not _summary.is_empty():
			_render_active_tab()


func present(progress_summary: Dictionary = {}, theme_res: Theme = null, can_visit := true, initial_tab := "views") -> void:
	_theme_res = theme_res
	if _theme_res != null and _win != null:
		_win.theme = _theme_res
	_can_visit = can_visit
	_summary = progress_summary.duplicate(true) if not progress_summary.is_empty() else Director.hangzhou_quest_summary()
	_active_tab = initial_tab if initial_tab in ["main", "views", "side"] else "views"
	_render_active_tab()


func _switch_tab(tab_id: String) -> void:
	if tab_id in ["main", "views", "side"]:
		_active_tab = tab_id
		_render_active_tab()


func _render_active_tab() -> void:
	if _grid == null:
		return
	for ch in _grid.get_children():
		ch.queue_free()

	var m_done := int(_summary.get("main_cleared", 0))
	var m_tot := int(_summary.get("main_total", Director.HANGZHOU_MAIN_ACTS.size()))
	var s_done := int(_summary.get("side_cleared", 0))
	var s_tot := int(_summary.get("side_total", Director.HANGZHOU_SIDE_QUESTS.size()))
	var v_stories := int(_summary.get("stories_done", 0))
	var v_battles := int(_summary.get("battles_done", 0))
	var v_tot := int(_summary.get("total", 10))
	var all_ok := bool(_summary.get("all_cleared", false))
	_title_badge.visible = all_ok
	_progress_lbl.text = "主线 %d/%d · 支线 %d/%d · 十景战 %d/%d" % [m_done, m_tot, s_done, s_tot, v_battles, v_tot]

	var narrow_tabs := get_viewport().get_visible_rect().size.x < 680.0 if get_viewport() != null else false
	var tab_labels := {
		"main": ("主线 (%d/%d)" if narrow_tabs else "主线剧情与决战 (%d/%d)") % [m_done, m_tot],
		"views": ("十景 (%d/%d)" if narrow_tabs else "西湖十景志 (剧 %d/%d · 战 %d/%d)") % ([v_battles, v_tot] if narrow_tabs else [v_stories, v_tot, v_battles, v_tot]),
		"side": ("支线 (%d/%d)" if narrow_tabs else "支线奇遇与红颜 (%d/%d)") % [s_done, s_tot],
	}
	for tid: String in _tab_btns.keys():
		var tb := _tab_btns[tid] as Button
		if tb == null:
			continue
		tb.text = str(tab_labels.get(tid, tid))
		var active := tid == _active_tab
		var bg := CRIMSON if active else CARD
		var border := GOLD if active else GOLD.darkened(0.2)
		var fg := PAPER if active else INK
		tb.add_theme_font_size_override("font_size", 13 if narrow_tabs else 15)
		tb.add_theme_color_override("font_color", fg)
		tb.add_theme_stylebox_override("normal", _box(bg, border, 6, 1, 8 if narrow_tabs else 12, 4 if narrow_tabs else 6))
		tb.add_theme_stylebox_override("hover", _box(bg.lightened(0.08), border, 6, 1, 8 if narrow_tabs else 12, 4 if narrow_tabs else 6))

	_sync_responsive_size()
	if _active_tab == "main":
		_subtitle.text = "杭州城五幕核心主线：顺幕推进可直入过场剧情、水月镜阵与钱塘决战，完成后可重复重温。"
		_populate_main_acts()
	elif _active_tab == "side":
		_subtitle.text = "临安十四卷支线：涵盖林楚汐四幕红颜线、孤山虎跑奇遇、茶肆说书、群像夜话与良渚水泽市井篇。"
		_populate_side_quests()
	else:
		_subtitle.text = "每景皆含专属过场剧情与独设 3D 战棋阵眼；已抵达杭州时亦可直赴实景。"
		_populate_ten_views(all_ok, v_stories, v_battles, v_tot)


func _populate_main_acts() -> void:
	var act_states: Dictionary = _summary.get("main_acts", {})
	var next_id := str(_summary.get("next_main_act_id", ""))
	for act: Dictionary in Director.all_main_acts():
		var aid := str(act.get("id", ""))
		var st: Dictionary = act_states.get(aid, {})
		var s_ok := bool(st.get("story_done", false))
		var b_ok := bool(st.get("battle_done", false))
		var done := bool(st.get("done", false))
		var is_next := (aid == next_id)

		var card := PanelContainer.new()
		card.name = "HangzhouMainActCard_" + aid
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bg := CARD_DONE if done else (Color("#fff9eb") if is_next else CARD)
		var bd := JADE if done else (CRIMSON if is_next else GOLD.darkened(0.15))
		card.add_theme_stylebox_override("panel", _box(bg, bd, 9, 2 if is_next else 1, 14, 11))
		_grid.add_child(card)

		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 5)
		card.add_child(v)

		var narrow_card := get_viewport().get_visible_rect().size.x < 680.0 if get_viewport() != null else false
		var top: Control = VBoxContainer.new() if narrow_card else HBoxContainer.new()
		top.add_theme_constant_override("separation", 3 if narrow_card else 8)
		v.add_child(top)
		var t_lbl := _lbl(str(act.get("title", aid)), 15 if narrow_card else 16, INK, narrow_card)
		t_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(t_lbl)
		var status_txt := "已圆满" if done else ("当前建议推进" if is_next else "待开启")
		var status_col := JADE if done else (CRIMSON if is_next else MUTED)
		top.add_child(_lbl("%s · %s" % [str(act.get("place", "")), status_txt], 11 if narrow_card else 12, status_col, narrow_card))

		v.add_child(_lbl("%s — %s" % [str(act.get("subtitle", "")), str(act.get("summary", ""))], 12 if narrow_card else 13, MUTED, true))
		v.add_child(_lbl("奖赏与节点：%s" % str(act.get("reward", "")), 11 if narrow_card else 12, INDIGO, true))

		var b_kind := str(act.get("battle_kind", "story_only"))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		v.add_child(row)

		var s_btn := _btn(
			"重温剧情" if s_ok else ("演义与出战" if b_kind != "story_only" else "观演终章"),
			"MainStory_" + aid,
			CRIMSON if (is_next and not s_ok) else Color("#efe5cf"),
			GOLD,
			PAPER if (is_next and not s_ok) else INK,
			func() -> void:
				main_act_story_requested.emit(aid)
				closed.emit()
				queue_free()
		)
		row.add_child(s_btn)

		if b_kind != "story_only":
			var b_lbl_txt := ("再战" if b_ok else "直入战局") if narrow_card else (("再战 · " if b_ok else "直入战局 · ") + str(act.get("battle_label", "决战")))
			var b_btn := _btn(
				b_lbl_txt,
				"MainBattle_" + aid,
				JADE if not b_ok else Color("#e4efe9"),
				JADE.darkened(0.2),
				PAPER if not b_ok else JADE.darkened(0.25),
				func() -> void:
					main_act_battle_requested.emit(aid)
					closed.emit()
					queue_free()
			)
			row.add_child(b_btn)


func _populate_ten_views(all_ok: bool, stories_done: int, battles_won: int, total_views: int) -> void:
	var stories_map: Dictionary = _summary.get("stories", {})
	var battles_map: Dictionary = _summary.get("battles", {})
	if all_ok:
		_subtitle.text = "十景风云已尽数平息！十处画卷剧情与战棋皆已圆满，得名「十景听雨客」。"
	else:
		_subtitle.text = "已历十景：剧情 %d/%d · 胜场 %d/%d（十景全清可获「十景听雨客」）。" % [stories_done, total_views, battles_won, total_views]

	for view: Dictionary in Director.all_views():
		var vid := str(view.get("id", ""))
		var s_ok := bool(stories_map.get(vid, false))
		var b_ok := bool(battles_map.get(vid, false))
		var both_ok := s_ok and b_ok

		var card := PanelContainer.new()
		card.name = "WestLakeViewCard_" + vid
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _box(CARD_DONE if both_ok else CARD, JADE if both_ok else GOLD.darkened(0.2), 8, 1, 12, 10))
		_grid.add_child(card)

		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 5)
		card.add_child(v)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 6)
		v.add_child(top)
		var name_lbl := _lbl("第%s景 · %s" % [str(view.get("numeral", "")), str(view.get("name", vid))], 18, INK)
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(name_lbl)
		var tier_txt := "首领级" if str(view.get("tier", "")) == "boss_duel" else "水墨战"
		top.add_child(_lbl("%s · 同行：%s" % [tier_txt, str(view.get("companion_name", "林楚汐"))], 14, CRIMSON if tier_txt == "首领级" else JADE))

		v.add_child(_lbl("%s · 对手：%s" % [str(view.get("subtitle", "")), str(view.get("opponent_summary", ""))], 14, MUTED, true))
		v.add_child(_lbl("剧情：%s   |   战棋：%s" % ["已观" if s_ok else "未观", "已胜" if b_ok else "未胜"], 14, JADE if both_ok else MUTED))

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		v.add_child(row)

		var visit_btn := _btn("前往景点" if _can_visit else "进入杭州游玩", "Visit_" + vid, Color("#efe5cf"), GOLD, INK, func() -> void:
			visit_requested.emit(vid)
			closed.emit()
			queue_free()
		)
		row.add_child(visit_btn)

		var story_btn := _btn("重温剧情" if s_ok else "赏景剧情", "Story_" + vid, Color("#f2e6d3"), GOLD.darkened(0.15), INK, func() -> void:
			story_requested.emit(vid)
			closed.emit()
			queue_free()
		)
		row.add_child(story_btn)

		var battle_btn := _btn("再战" if b_ok else "开战", "Battle_" + vid, JADE if not b_ok else Color("#e4efe9"), JADE.darkened(0.2), PAPER if not b_ok else JADE.darkened(0.25), func() -> void:
			battle_requested.emit(vid)
			closed.emit()
			queue_free()
		)
		row.add_child(battle_btn)


func _populate_side_quests() -> void:
	var side_states: Dictionary = _summary.get("side_quests", {})
	for sq: Dictionary in Director.all_side_quests():
		var sid := str(sq.get("id", ""))
		var st: Dictionary = side_states.get(sid, {})
		var done := bool(st.get("done", false))
		var skind := str(sq.get("kind", "story"))

		var card := PanelContainer.new()
		card.name = "HangzhouSideCard_" + sid
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _box(CARD_DONE if done else CARD, JADE if done else GOLD.darkened(0.18), 8, 1, 12, 10))
		_grid.add_child(card)

		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 5)
		card.add_child(v)

		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 6)
		v.add_child(top)
		var title_lbl := _lbl(str(sq.get("title", sid)), 17, INK)
		title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(title_lbl)
		top.add_child(_lbl("[%s · %s]" % [str(sq.get("category", "支线")), "已竟" if done else "待探"], 14, JADE if done else CRIMSON))

		v.add_child(_lbl("%s · 同行：%s" % [str(sq.get("place", "")), str(sq.get("companion", ""))], 14, INDIGO))
		v.add_child(_lbl(str(sq.get("summary", "")), 14, MUTED, true))

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		v.add_child(row)

		var btn_txt := ("重访此遇" if done else "前往偶遇") if skind == "encounter" else ("重温此卷" if done else "展开剧幕")
		var go_btn := _btn(
			btn_txt,
			"SideGo_" + sid,
			Color("#e7f0ea") if done else Color("#efe4cf"),
			JADE if done else GOLD,
			INK,
			func() -> void:
				if skind == "encounter":
					side_encounter_requested.emit(
						sid,
						str(sq.get("enc_id", "")),
						str(sq.get("scene_id", "")),
						str(sq.get("companion_id", ""))
					)
				else:
					side_story_requested.emit(sid, str(sq.get("story_id", "")))
				closed.emit()
				queue_free()
		)
		row.add_child(go_btn)


func _input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			closed.emit()
			queue_free()
