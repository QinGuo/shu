extends PanelContainer
class_name SwordTowerOverlay

## 「青城论剑塔」五层连战与奇遇三选一界面

signal launch_floor_requested(floor_num: int)
signal boon_picked(boon_id: String)
signal oath_toggled(oath_id: String)
signal companion_selected(comp_id: String)
signal reset_run_requested
signal open_build_requested
signal closed

const Director := preload("res://scripts/chapter1/sword_tower_director.gd")
const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")

const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const PAPER_CARD := Color(0.98, 0.96, 0.92, 0.80)
const PAPER_DONE := Color(0.89, 0.95, 0.91, 0.84)
const INK := Color("#1e2521")
const MUTED := Color("#546058")
const JADE := Color("#1d5a48")
const CRIMSON := Color("#943023")
const GOLD := Color("#c49746")

var _run: Dictionary = {}
var _profile: Dictionary = {}
var _legacy: Dictionary = {}
var _state: Dictionary = {}
var _free_practice: bool = true
var achievements_save_path: String = AchDir.SAVE_PATH


func _init() -> void:
	name = "SwordTowerOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1355
	var bd := StyleBoxFlat.new()
	bd.bg_color = Color(0.16, 0.19, 0.17, 0.36)
	add_theme_stylebox_override("panel", bd)


func present(run: Dictionary, profile: Dictionary, legacy: Dictionary, free_practice: bool, theme_res: Theme = null, state_dict: Dictionary = {}) -> void:
	_run = run.duplicate(true)
	_profile = profile.duplicate(true)
	_legacy = legacy.duplicate(true)
	_free_practice = free_practice
	_state = state_dict.duplicate(true)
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
		ch.queue_free()

	var ach_rec := AchDir.load_records(achievements_save_path)
	var star_map: Dictionary = ach_rec.get("battle_stars", {}) as Dictionary
	var total_3star := int(ach_rec.get("three_star_battles", 0))

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var frame := PanelContainer.new()
	frame.name = "SwordTowerFrame"
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2(1440.0, 900.0)
	frame.custom_minimum_size = Vector2(minf(1140.0, maxf(760.0, vp.x - 40.0)), minf(760.0, maxf(520.0, vp.y - 40.0)))
	frame.add_theme_stylebox_override("panel", _style_box(PAPER, GOLD, 2, 10, 18))
	center.add_child(frame)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 10)
	frame.add_child(root)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	root.add_child(hdr)
	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.add_theme_constant_override("separation", 2)
	title_v.add_child(_lbl("青城论剑塔 · 五层连战（含极境六·七层）", 24, INK))
	title_v.add_child(_lbl("最高第 %d / %d 层 · 已登顶 %d 次 · 满星 %d 阵 · 执剑「%s」%s" % [
		int(_legacy.get("tower_best_floor", 0)),
		Director.total_floor_count(),
		int(_legacy.get("tower_clears", 0)),
		total_3star,
		str(_profile.get("sword_name", "青松木剑")),
		" ｜ ★ 登顶青城 · 蜀山剑首" if int(_legacy.get("tower_clears", 0)) > 0 else "",
	], 13, JADE, true))
	hdr.add_child(title_v)
	hdr.add_child(_btn("剑心行囊 [K]", "TowerBuildButton", func() -> void: open_build_requested.emit(), false))
	hdr.add_child(_btn("重置塔局", "TowerResetButton", func() -> void: reset_run_requested.emit(), false))
	hdr.add_child(_btn("合上 [Esc]", "TowerCloseButton", func() -> void: closed.emit(), false))

	# Companion Bar
	var comp_bar := HFlowContainer.new()
	comp_bar.name = "TowerCompanionBar"
	comp_bar.add_theme_constant_override("h_separation", 6)
	comp_bar.add_theme_constant_override("v_separation", 5)
	root.add_child(comp_bar)
	var cl := _lbl("战前点将：", 15, INK)
	cl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	comp_bar.add_child(cl)
	var active_comp := str(_profile.get("companion_id", "tinglan"))
	for cmp: Dictionary in Chapter1BuildSystem.all_companions_for(_state, _free_practice):
		var cid := str(cmp["id"])
		var cname := str(cmp["name"])
		var unlocked_c := Chapter1BuildSystem.is_companion_unlocked(cid, _state, _free_practice)
		var is_sel := (cid == active_comp)
		var cb_lbl := ("★ " + cname) if is_sel else (cname if unlocked_c else cname + "（未结识）")
		var cb := _btn(cb_lbl, "TowerCompBtn_" + cid, func() -> void: companion_selected.emit(cid), is_sel, not unlocked_c)
		cb.custom_minimum_size.y = 32
		cb.add_theme_font_size_override("font_size", 15)
		comp_bar.add_child(cb)

	# Challenge Oaths Bar (toggleable before clearing floor 1)
	var oaths_active: Array = _run.get("oaths", []) as Array
	var cur_cleared := int(_run.get("cleared_floors", 0))
	var oaths_locked := cur_cleared > 0 or bool(_run.get("completed", false))
	var oath_bar := HFlowContainer.new()
	oath_bar.name = "TowerOathBar"
	oath_bar.add_theme_constant_override("h_separation", 6)
	oath_bar.add_theme_constant_override("v_separation", 5)
	root.add_child(oath_bar)
	var olbl := _lbl("试剑之约：", 15, CRIMSON)
	olbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	oath_bar.add_child(olbl)
	for odef: Dictionary in Director.OATHS:
		var oid := str(odef["id"])
		var oon := oid in oaths_active
		var ob := _btn(("★ " if oon else "") + str(odef["name"]), "TowerOathBtn_" + oid, func() -> void: oath_toggled.emit(oid), oon, oaths_locked)
		ob.custom_minimum_size.y = 30
		ob.add_theme_font_size_override("font_size", 14)
		ob.tooltip_text = str(odef.get("desc", "")) + ("（战中不可改约）" if oaths_locked else "（登塔前可点选立约或解约）")
		oath_bar.add_child(ob)
	var mul := Director.silver_bonus_multiplier(_run)
	if mul > 1.01:
		var mlbl := _lbl("赏钱×%.2f" % mul, 15, JADE)
		mlbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		oath_bar.add_child(mlbl)

	# 5 Floor Cards
	var floors_row := HBoxContainer.new()
	floors_row.name = "TowerFloorsRow"
	floors_row.add_theme_constant_override("separation", 8)
	root.add_child(floors_row)
	var cur_floor := clampi(int(_run.get("floor", 1)), 1, Director.FLOORS.size())
	var cleared_n := int(_run.get("cleared_floors", 0))
	var completed := bool(_run.get("completed", false))
	var defeated := bool(_run.get("defeated", false))
	var pending_boon := bool(_run.get("pending_boon_pick", false))

	for fdef: Dictionary in Director.FLOORS:
		var fn := int(fdef["floor"])
		var is_done := fn <= cleared_n
		var is_cur := (fn == cur_floor) and not completed
		var bg := PAPER_DONE if is_done else (Color("#efe5cf") if is_cur else PAPER_CARD)
		var brd := GOLD if is_cur else (JADE if is_done else Color("#a69370"))
		var fp := PanelContainer.new()
		fp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fp.add_theme_stylebox_override("panel", _style_box(bg, brd, 2 if is_cur else 1, 7, 10))
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		fp.add_child(vb)
		vb.add_child(_lbl(str(fdef["title"]), 17, INK, true))
		vb.add_child(_lbl(str(fdef["place"]), 14, MUTED, true))
		vb.add_child(_lbl("守关：" + str(fdef["enemies_desc"]), 14, CRIMSON, true))
		var f_stars := AchDir.best_stars_from_map(star_map, ["tower_floor_%d" % fn])
		var st_txt := ""
		if f_stars > 0:
			st_txt = "%s %s" % [AchDir.star_badge_text(f_stars), "已破" if is_done else ("当前" if is_cur else "留星")]
		else:
			st_txt = "★ 已破此层" if is_done else ("▶ 当前层" if is_cur else "待挑战")
		vb.add_child(_lbl("%s · 赏 %d 钱" % [st_txt, int(fdef["silver"])], 14, JADE if (is_done or is_cur or f_stars > 0) else MUTED, true))
		floors_row.add_child(fp)

	# Status + HP + active boons bar
	var hero_pct := int(round(clampf(float(_run.get("hero_hp_ratio", 1.0)), 0.0, 1.0) * 100.0))
	var ally_pct := int(round(clampf(float(_run.get("ally_hp_ratio", 1.0)), 0.0, 1.0) * 100.0))
	var boons: Array = _run.get("boons", []) as Array
	var boon_names: Array[String] = []
	for raw_b: Variant in boons:
		var bd := Director.boon_def(str(raw_b))
		if not bd.is_empty():
			boon_names.append(str(bd["name"]))
	var boon_summary := "无" if boon_names.is_empty() else " · ".join(boon_names)
	var status_panel := PanelContainer.new()
	status_panel.add_theme_stylebox_override("panel", _style_box(Color("#f1e8d6"), Color("#8e7952"), 1, 7, 10))
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 4)
	status_panel.add_child(sv)
	sv.add_child(_lbl("当前承继气血：江砚秋 %d%% · %s %d%%    ｜    本局机缘（%d）：%s" % [
		hero_pct, str(_profile.get("companion_unit_name", "沈听岚")), ally_pct, boons.size(), boon_summary
	], 13, INK, true))
	sv.add_child(_lbl(str(_run.get("last_note", "")), 15, JADE, true))
	root.add_child(status_panel)

	# Action area
	var act_scroll := ScrollContainer.new()
	act_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(act_scroll)
	var act_box := VBoxContainer.new()
	act_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	act_box.add_theme_constant_override("separation", 10)
	act_scroll.add_child(act_box)

	if pending_boon:
		act_box.add_child(_lbl("江湖机缘 · 择一增益（本局可叠加生效）", 19, CRIMSON))
		var brow := HBoxContainer.new()
		brow.name = "TowerBoonChoicesRow"
		brow.add_theme_constant_override("separation", 10)
		act_box.add_child(brow)
		for raw_id: Variant in (_run.get("offered_boons", []) as Array):
			var bid := str(raw_id)
			var bdef := Director.boon_def(bid)
			if bdef.is_empty():
				continue
			var bp := PanelContainer.new()
			bp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			bp.add_theme_stylebox_override("panel", _style_box(Color("#f7efd9"), GOLD, 2, 8, 12))
			var bvb := VBoxContainer.new()
			bvb.add_theme_constant_override("separation", 6)
			bp.add_child(bvb)
			bvb.add_child(_lbl("◆ " + str(bdef["name"]), 18, INK))
			bvb.add_child(_lbl(str(bdef["desc"]), 15, MUTED, true))
			bvb.add_child(_btn("选定此机缘", "TowerBoonBtn_" + bid, func() -> void: boon_picked.emit(bid), true))
			brow.add_child(bp)
	elif completed:
		var scard := PanelContainer.new()
		scard.name = "TowerSummitCard"
		scard.add_theme_stylebox_override("panel", _style_box(PAPER_DONE, GOLD, 2, 8, 14))
		var svb := VBoxContainer.new()
		svb.add_theme_constant_override("separation", 8)
		scard.add_child(svb)
		svb.add_child(_lbl("★ 登顶青城论剑塔！", 20, CRIMSON))
		svb.add_child(_lbl("五层名宿与苍玄古剑灵尽数退避，你的江湖剑名已刻入《风物志》与二周目传录！", 16, INK, true))
		if not (_run.get("oaths", []) as Array).is_empty():
			svb.add_child(_lbl("★ 立约登顶 · 获「青城破境剑」名号！", 16, JADE, true))
		svb.add_child(_btn("开启新一轮登塔挑战", "TowerNewClimbButton", func() -> void: reset_run_requested.emit(), true))
		act_box.add_child(scard)
	elif defeated:
		var dcard := PanelContainer.new()
		dcard.name = "TowerDefeatCard"
		dcard.add_theme_stylebox_override("panel", _style_box(Color("#f2e4e0"), CRIMSON, 2, 8, 14))
		var dvb := VBoxContainer.new()
		dvb.add_theme_constant_override("separation", 8)
		dcard.add_child(dvb)
		dvb.add_child(_lbl("止步第 %d 层 · 一时得失无妨，重整再上" % cur_floor, 20, CRIMSON))
		dvb.add_child(_lbl("可在「剑心行囊 [K]」调整经脉与名剑、点将替换同门后重新登塔。", 16, INK, true))
		dvb.add_child(_btn("重新登塔", "TowerRetryButton", func() -> void: reset_run_requested.emit(), true))
		act_box.add_child(dcard)
	else:
		var fcur := Director.floor_def(cur_floor)
		var lcard := PanelContainer.new()
		lcard.add_theme_stylebox_override("panel", _style_box(Color("#f1e8d6"), JADE, 1, 8, 14))
		var lvb := VBoxContainer.new()
		lvb.add_theme_constant_override("separation", 8)
		lcard.add_child(lvb)
		lvb.add_child(_lbl("下一战：%s · %s" % [str(fcur["title"]), str(fcur["place"])], 20, JADE))
		var fq := str(fcur.get("quote", ""))
		if not fq.is_empty():
			var qcard := PanelContainer.new()
			qcard.name = "TowerRivalQuoteCard"
			qcard.add_theme_stylebox_override("panel", _style_box(Color("#f7efd9"), GOLD, 1, 6, 8))
			qcard.add_child(_lbl("◆ 守关战书 · " + fq, 15, CRIMSON, true))
			lvb.add_child(qcard)
		lvb.add_child(_lbl("对手阵势：%s    ｜    胜出赏格：%d 钱文 + 江湖机缘三选一" % [str(fcur["enemies_desc"]), int(fcur["silver"])], 16, INK, true))
		var lbtn := _btn("迎战第 %d 层 · %s" % [cur_floor, str(fcur["title"])], "TowerLaunchFloorButton", func() -> void: launch_floor_requested.emit(cur_floor), true)
		lbtn.custom_minimum_size.y = 44
		lvb.add_child(lbtn)
		act_box.add_child(lcard)

	# Apex Floors 6-7 Section (unlocked on Floor 5 clear or in free-practice)
	var apex_unlocked := _free_practice or completed or int(_legacy.get("tower_best_floor", 0)) >= Director.FLOORS.size() or cleared_n >= Director.FLOORS.size()
	var apex_card := PanelContainer.new()
	apex_card.name = "TowerApexSection"
	apex_card.add_theme_stylebox_override("panel", _style_box(Color("#f7eee3") if apex_unlocked else Color("#ede7da"), CRIMSON if apex_unlocked else Color("#a69370"), 2, 8, 12))
	var avb := VBoxContainer.new()
	avb.add_theme_constant_override("separation", 6)
	apex_card.add_child(avb)
	avb.add_child(_lbl("★ 论剑极境 · 六至七层绝顶试锋（天衡封剑 × 雁门北关）" if apex_unlocked else "◇ 论剑极境 · 第 6–7 层（破开第 5 层苍玄剑极后解锁，自由试武已开）", 17, CRIMSON if apex_unlocked else MUTED, true))
	var apex_row := HBoxContainer.new()
	apex_row.add_theme_constant_override("separation", 10)
	avb.add_child(apex_row)
	for afdef: Dictionary in Director.APEX_FLOORS:
		var afn := int(afdef["floor"])
		var a_done := int(_legacy.get("tower_best_floor", 0)) >= afn or cleared_n >= afn
		var ab_panel := PanelContainer.new()
		ab_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ab_panel.add_theme_stylebox_override("panel", _style_box(PAPER_DONE if a_done else PAPER_CARD, GOLD if apex_unlocked else Color("#a69370"), 1, 6, 10))
		var ab_vb := VBoxContainer.new()
		ab_vb.add_theme_constant_override("separation", 3)
		ab_panel.add_child(ab_vb)
		var af_stars := AchDir.best_stars_from_map(star_map, ["tower_floor_%d" % afn, "tower_f7" if afn == 7 else ""])
		var af_prefix := ("%s 已破 · " % AchDir.star_badge_text(af_stars)) if (a_done and af_stars > 0) else (("★ 已破 · " if a_done else (AchDir.star_badge_text(af_stars) + " · " if af_stars > 0 else "")))
		ab_vb.add_child(_lbl("%s%s · %s" % [af_prefix, str(afdef["title"]), str(afdef["place"])], 16, JADE if (a_done or af_stars > 0) else INK, true))
		ab_vb.add_child(_lbl("对阵：%s · 赏格 %d 钱" % [str(afdef["enemies_desc"]), int(afdef["silver"])], 14, MUTED, true))
		var ab_btn := _btn("再战第 %d 层" % afn if a_done else "迎战第 %d 层" % afn, "TowerLaunchApex%dBtn" % afn, func() -> void: launch_floor_requested.emit(afn), apex_unlocked and not a_done, not apex_unlocked)
		ab_btn.custom_minimum_size.y = 32
		ab_vb.add_child(ab_btn)
		apex_row.add_child(ab_panel)
	act_box.add_child(apex_card)

	# Persistent Hall of Fame Leaderboard
	var hall_records: Array[Dictionary] = Director.load_hall_records()
	var hcard := PanelContainer.new()
	hcard.name = "TowerHallOfFamePanel"
	hcard.add_theme_stylebox_override("panel", _style_box(Color("#ebe1cb"), Color("#8e7952"), 1, 7, 10))
	var hvb := VBoxContainer.new()
	hvb.add_theme_constant_override("separation", 4)
	hcard.add_child(hvb)
	hvb.add_child(_lbl("◆ 青城论剑榜（历次登塔高分名录）", 16, INK))
	if hall_records.is_empty():
		hvb.add_child(_lbl("暂未留名。破开任意一层即可载入本榜；立约登顶 5 层可冲刺宗师高分！", 14, MUTED, true))
	else:
		for ri: int in range(hall_records.size()):
			var rec: Dictionary = hall_records[ri]
			var rec_fl := int(rec.get("floors", 0))
			var status_t := "极境 %d/%d 层" % [rec_fl, Director.total_floor_count()] if rec_fl > Director.FLOORS.size() else ("登顶 5/5 层" if bool(rec.get("completed", false)) else "止步 %d/5 层" % rec_fl)
			hvb.add_child(_lbl("#%d  %s · 评分 %d · 立约 %d 项 · %s · %s" % [
				ri + 1,
				status_t,
				int(rec.get("score", 0)),
				int(rec.get("oaths_count", 0)),
				str(rec.get("sword", "青松木剑")),
				str(rec.get("companion", "沈听岚")),
			], 12, JADE if ri == 0 else INK, true))
	act_box.add_child(hcard)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		accept_event()
		closed.emit()
