extends RefCounted
class_name Chapter1SliceDirector

## 「蜀道侠客行 · 完整可玩切片」四幕闭环流程编导与通关结卷画卷：
## 将 2D 山居养成、2D 集镇/山门见闻、剑心行囊构筑、3D 松院 2v2 战棋与 3D 问天剑坛首领战
## 串联为节奏紧凑、一气呵成的 15 分钟四幕完整体验。

const INK := Color("#2c2924")
const MUTED := Color("#675d51")
const PAPER := Color("#f6efe1")
const PAPER_DEEP := Color("#ebe1cc")
const BORDER := Color("#ad9a76")
const JADE := Color("#2e6254")
const GOLD := Color("#c6983e")
const CRIMSON := Color("#88372a")


static func is_act1_done(state: Dictionary) -> bool:
	var flags: Dictionary = state.get("flags", {})
	var counts: Dictionary = state.get("counts", {})
	var drills := int(counts.get("pine_wind", 0)) + int(counts.get("listening_rain", 0)) + int(counts.get("returning_tide", 0)) + int(counts.get("rising_peak", 0)) + int(counts.get("swift_swallow", 0))
	return bool(flags.get("mentor_practice_finished", false)) or drills >= 1 or int(state.get("stats", {}).get("sword", 0)) >= 2


static func is_act2_done(state: Dictionary) -> bool:
	var flags: Dictionary = state.get("flags", {})
	return (
		bool(flags.get("herb_delivery_done", false))
		or bool(flags.get("bookstall_studied", false))
		or bool(flags.get("town_tea_greeted", false))
		or bool(flags.get("herb_lore_learned", false))
		or bool(flags.get("archive_sense_learned", false))
		or bool(flags.get("xiaotang_met", false))
		or bool(flags.get("yunzhou_met", false))
		or bool(flags.get("uncle_guantao_met", false))
		or bool(flags.get("tea_active", false))
		or bool(flags.get("tea_quest_complete", false))
		or bool(flags.get("chengdu_visited", false))
		or bool(flags.get("hangzhou_visited", false))
	)


static func is_act3_done(state: Dictionary) -> bool:
	var flags: Dictionary = state.get("flags", {})
	return bool(flags.get("courtyard_human_won", false)) or bool(flags.get("formation_cleared", false))


static func is_act4_done(state: Dictionary) -> bool:
	var flags: Dictionary = state.get("flags", {})
	return bool(flags.get("wentian_boss_won", false))


static func compute_slice_status(state: Dictionary) -> Dictionary:
	var a1 := is_act1_done(state)
	var a2 := is_act2_done(state)
	var a3 := is_act3_done(state)
	var a4 := is_act4_done(state)

	var current_act := 1
	if a1 and not a2:
		current_act = 2
	elif a1 and a2 and not a3:
		current_act = 3
	elif a1 and a2 and a3 and not a4:
		current_act = 4
	elif a1 and a2 and a3 and a4:
		current_act = 5

	var scene_id := str(state.get("scene", ""))
	var flags: Dictionary = state.get("flags", {})
	var next_action_id := ""
	var next_action_label := ""
	var hint_text := ""

	match current_act:
		1:
			hint_text = "听叶知闲传授剑理，赴后山习练一式剑法，并按 [K] 点亮周天穴位。"
			if scene_id == "tingyu_corridor":
				if not bool(flags.get("mentor_lesson_heard", false)):
					next_action_id = "talk_mentor"
					next_action_label = "▶ 听师父叶知闲讲剑"
				else:
					next_action_id = "go_to_mountain"
					next_action_label = "▶ 前往后山剑坪练剑"
			elif scene_id == "back_mountain":
				next_action_id = "pine_wind"
				next_action_label = "▶ 习练松风剑式"
		2:
			hint_text = "下山帮药铺验货、访同门或远行成都城/杭州城，解锁信物名剑与行囊感悟。"
			if scene_id == "back_mountain":
				next_action_id = "return_to_corridor"
				next_action_label = "▶ 返听雨廊准备下山或赴山门"
			elif scene_id == "tingyu_corridor":
				next_action_id = "go_to_mountain_gate" if int(state.get("slot", 0)) > 3 else "go_to_town"
				next_action_label = "▶ 赴山门见同门" if next_action_id == "go_to_mountain_gate" else "▶ 下山赴集镇药铺"
			elif scene_id == "mountain_gate":
				next_action_id = "talk_xiaotang"
				next_action_label = "▶ 同唐小棠辨草识药"
			elif scene_id == "shanxia_town":
				hint_text = "在集镇点「苏阿禾」验货，或点「远行舟渡」与右侧按钮游览成都城/杭州城。"
		3:
			hint_text = "剑心初成！返回后山剑坪开启「松院真人交锋」，亲试手操走位与服药。"
			if scene_id == "back_mountain":
				next_action_id = "begin_courtyard_human_duel"
				next_action_label = "★ 开启第三幕 · 松院真人交锋"
			elif scene_id == "tingyu_corridor":
				if not bool(flags.get("mentor_lesson_heard", false)):
					next_action_id = "talk_mentor"
					next_action_label = "▶ 先听师父点拨再赴后山"
				else:
					next_action_id = "go_to_mountain"
					next_action_label = "▶ 直赴后山迎战松院试锋"
			elif scene_id == "mountain_gate":
				next_action_id = "return_corridor_from_gate"
				next_action_label = "▶ 返廊前往后山迎战"
			elif scene_id == "shanxia_town":
				hint_text = "点击右侧「返山回廊 · 1时辰」返回山上，前往后山迎战松院试锋！"
		4:
			hint_text = "终幕已开！先按 [K] 整备名剑与药散，再登「问天剑坛」迎战剑灵玄霄！"
			if scene_id in ["back_mountain", "mountain_gate"]:
				next_action_id = "begin_wentian_boss_trial"
				next_action_label = "★ 开启终幕 · 问天剑坛首领战"
			elif scene_id == "tingyu_corridor":
				next_action_id = "go_to_mountain" if bool(flags.get("mentor_lesson_heard", false)) else "go_to_mountain_gate"
				next_action_label = "▶ 前往剑坛迎战终幕首领"
		5:
			hint_text = "四幕完整可玩切片已圆满通关！可随时重温结卷或继续自由漫游。"
			next_action_id = "_open_slice_finale"
			next_action_label = "◆ 查看《蜀道侠客行》通关结卷"

	var acts: Array[Dictionary] = [
		{"num": "一", "title": "听雨受剑（2D 山居习剑）", "done": a1, "active": current_act == 1},
		{"num": "二", "title": "问药修心（2D 集镇与剑匣）", "done": a2, "active": current_act == 2},
		{"num": "三", "title": "松院试锋（3D 2v2 战棋）", "done": a3, "active": current_act == 3},
		{"num": "四", "title": "问天归真（3D 首领终战）", "done": a4, "active": current_act == 4},
	]

	return {
		"current_act": current_act,
		"all_done": a1 and a2 and a3 and a4,
		"acts": acts,
		"hint": hint_text,
		"next_action_id": next_action_id,
		"next_action_label": next_action_label,
	}


static func build_slice_tracker_card(state: Dictionary, locked: bool, on_step_action: Callable) -> PanelContainer:
	var info := compute_slice_status(state)
	var panel := PanelContainer.new()
	panel.name = "SliceTrackerPanel"
	var st := WuxiaUiPolish.scroll_panel_style(Color("#f7f0e0"), GOLD if bool(info["all_done"]) else JADE, 7, 2, 10, true)
	panel.add_theme_stylebox_override("panel", st)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	panel.add_child(vbox)

	var hdr := HBoxContainer.new()
	vbox.add_child(hdr)
	var title := Label.new()
	title.text = "◆ 可玩切片 · 四幕指引"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", JADE)
	hdr.add_child(title)

	var badge := Label.new()
	badge.text = "已通关" if bool(info["all_done"]) else ("第 %d/4 幕" % mini(4, int(info["current_act"])))
	badge.add_theme_font_size_override("font_size", 12)
	badge.add_theme_color_override("font_color", CRIMSON if not bool(info["all_done"]) else GOLD)
	hdr.add_child(badge)

	for act: Dictionary in info["acts"]:
		var row := Label.new()
		var done := bool(act["done"])
		var active := bool(act["active"])
		var mark := "●" if done else ("▶" if active else "◇")
		row.text = "%s %s·%s" % [mark, str(act["num"]), str(act["title"])]
		row.add_theme_font_size_override("font_size", 12)
		if done:
			row.add_theme_color_override("font_color", JADE)
		elif active:
			row.add_theme_color_override("font_color", CRIMSON)
		else:
			row.add_theme_color_override("font_color", MUTED)
		vbox.add_child(row)

	var hint_lbl := Label.new()
	hint_lbl.text = str(info["hint"])
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_lbl.add_theme_color_override("font_color", INK)
	vbox.add_child(hint_lbl)

	var act_id := str(info["next_action_id"])
	if not act_id.is_empty():
		var btn := Button.new()
		btn.name = "SliceQuickAdvanceButton"
		btn.text = str(info["next_action_label"])
		btn.disabled = locked
		btn.custom_minimum_size.y = 32
		btn.add_theme_font_size_override("font_size", 13)
		var bs := StyleBoxFlat.new()
		var is_climax := act_id in ["begin_courtyard_human_duel", "begin_wentian_boss_trial"]
		bs.bg_color = CRIMSON if is_climax else JADE
		bs.border_color = Color("#ffd980") if is_climax else JADE
		bs.set_border_width_all(1)
		bs.set_corner_radius_all(5)
		bs.set_content_margin_all(5)
		btn.add_theme_stylebox_override("normal", bs)
		var bh := bs.duplicate() as StyleBoxFlat
		bh.bg_color = bs.bg_color.lightened(0.14)
		btn.add_theme_stylebox_override("hover", bh)
		btn.add_theme_color_override("font_color", Color("#fff7e2"))
		if on_step_action.is_valid():
			btn.pressed.connect(func() -> void: on_step_action.call(act_id))
		vbox.add_child(btn)

	return panel


static func build_finale_overlay(summary: Dictionary, profile: Dictionary, on_stay: Callable, on_return_title: Callable) -> PanelContainer:
	var root := PanelContainer.new()
	root.name = "SliceFinaleOverlay"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.z_index = 49
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.10, 0.12, 0.10, 0.80)
	root.add_theme_stylebox_override("panel", bg)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(820.0, 560.0)
	card.add_theme_stylebox_override("panel", WuxiaUiPolish.scroll_panel_style(PAPER, GOLD, 10, 2, 26, true))
	center.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	card.add_child(vbox)

	var title := Label.new()
	title.text = "《蜀道侠客行》 · 完整可玩切片通关结卷"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", INK)
	vbox.add_child(title)

	var sub := Label.new()
	sub.text = "听雨受剑 · 问药修心 · 松院试锋 · 问天归真 —— 四幕剑道试炼已圆满收官"
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", JADE)
	vbox.add_child(sub)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	scroll.add_child(content)

	var lit_m: Array = profile.get("lit_meridians", [])
	var m_txt := "、".join(lit_m) if not lit_m.is_empty() else "尚未贯通"
	var eq_s: Array = profile.get("equipped_skills", [])
	var sk_names: Array[String] = []
	for s_raw: Variant in eq_s:
		if s_raw is Dictionary:
			sk_names.append(str((s_raw as Dictionary).get("label", "")))

	_add_finale_block(content, "一、剑心与随身行囊成果", [
		"周天经脉：已贯通 %d 处穴位（%s）" % [lit_m.size(), m_txt],
		"随身兵刃与信物：执剑「%s」 · 携带「%s」" % [str(profile.get("sword_name", "")), str(profile.get("charm_name", ""))],
		"入匣剑招：%s · 并已承得终极绝学「★问天归真剑」" % ("、".join(sk_names) if not sk_names.is_empty() else "基础四式"),
	])
	_add_finale_block(content, "二、山门历练与交锋纪实", summary.get("encounters", []))
	_add_finale_block(content, "三、山下集镇烟火见闻", summary.get("town_outcomes", []))
	var ending: Dictionary = summary.get("ending", {})
	if not ending.is_empty():
		_add_finale_block(content, "四、江湖情义 · " + str(ending.get("title", "")), [str(ending.get("line", ""))])
	var ch2_ep := preload("res://scripts/chapter1/chapter1_ngplus.gd").chapter2_epilogue(summary)
	_add_finale_block(content, "五、" + str(ch2_ep.get("title", "第二章预告 · 出蜀入江湖")), ch2_ep.get("routes", []))

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	vbox.add_child(footer)

	var stay_btn := Button.new()
	stay_btn.name = "SliceFinaleStayButton"
	stay_btn.text = "留在蜀山继续自由漫游（探索支线与《两盏茶》）"
	stay_btn.custom_minimum_size.y = 42
	stay_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var s1 := StyleBoxFlat.new()
	s1.bg_color = JADE
	s1.border_color = GOLD
	s1.set_border_width_all(1)
	s1.set_corner_radius_all(6)
	stay_btn.add_theme_stylebox_override("normal", s1)
	stay_btn.add_theme_color_override("font_color", Color("#fff8e6"))
	if on_stay.is_valid():
		stay_btn.pressed.connect(on_stay)
	footer.add_child(stay_btn)

	var title_btn := Button.new()
	title_btn.name = "SliceFinaleReturnTitleButton"
	title_btn.text = "返回初始主界面"
	title_btn.custom_minimum_size = Vector2(200.0, 42.0)
	var s2 := StyleBoxFlat.new()
	s2.bg_color = PAPER_DEEP
	s2.border_color = BORDER
	s2.set_border_width_all(1)
	s2.set_corner_radius_all(6)
	title_btn.add_theme_stylebox_override("normal", s2)
	title_btn.add_theme_color_override("font_color", INK)
	if on_return_title.is_valid():
		title_btn.pressed.connect(on_return_title)
	footer.add_child(title_btn)

	return root


static func _add_finale_block(parent: VBoxContainer, heading: String, lines: Array) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", WuxiaUiPolish.scroll_panel_style(PAPER_DEEP, BORDER, 6, 1, 12, false))
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 4)
	p.add_child(vb)
	var h := Label.new()
	h.text = heading
	h.add_theme_font_size_override("font_size", 16)
	h.add_theme_color_override("font_color", JADE)
	vb.add_child(h)
	for ln: Variant in lines:
		var l := Label.new()
		l.text = "• " + str(ln)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 14)
		l.add_theme_color_override("font_color", INK)
		vb.add_child(l)
	parent.add_child(p)
