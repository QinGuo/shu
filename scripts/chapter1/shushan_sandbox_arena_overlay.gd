extends PanelContainer
class_name ShushanSandboxArenaOverlay

## 自由演武沙盘弹窗：
##   - 11 处名景战场 × 3 位同门助阵 × 5 套敌阵首领 × 词条规则自由搭配
##   - 支持桌面宽屏与手机竖/横屏自适应，一键随机布阵或立即出剑入阵

signal launch_sandbox_requested(cfg: Dictionary)
signal closed

const Director := preload("res://scripts/chapter1/shushan_sandbox_arena_director.gd")
const ScenicStage := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
const AchDir := preload("res://scripts/chapter1/shushan_achievements_director.gd")

const PAPER := Color("#f5eee0")
const PAPER_CARD := Color("#ebe1cc")
const INK := Color("#2e2923")
const MUTED := Color("#6b6256")
const JADE := Color("#2d6355")
const CRIMSON := Color("#8a392c")
const GOLD := Color("#b88e42")

var _cfg: Dictionary = {}
var _win: PanelContainer
var achievements_save_path: String = AchDir.SAVE_PATH


func _init() -> void:
	name = "ShushanSandboxArenaOverlay"
	z_as_relative = false
	z_index = 1350
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cfg = Director.default_config()


func _ready() -> void:
	if not resized.is_connected(_sync_responsive_size):
		resized.connect(_sync_responsive_size)


func present(cfg: Dictionary = {}, theme_res: Theme = null) -> void:
	_cfg = Director.sanitize_config(cfg if not cfg.is_empty() else _cfg)
	if theme_res != null:
		theme = theme_res
	_rebuild()


func _sync_responsive_size() -> void:
	if not is_instance_valid(_win):
		return
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = size if (size.x > 0.0 and size.y > 0.0) else Vector2(1440.0, 900.0)
	_win.custom_minimum_size = Vector2(
		minf(980.0, maxf(320.0, vp.x - 16.0)),
		minf(780.0, maxf(340.0, vp.y - 24.0))
	)


func _style_box(bg: Color, border: Color, bw := 1, rad := 8, pad := 12) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(bw)
	st.set_corner_radius_all(rad)
	st.content_margin_left = pad
	st.content_margin_right = pad
	st.content_margin_top = pad
	st.content_margin_bottom = pad
	return st


func _lbl(txt: String, sz: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = txt
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	return l


func _btn(txt: String, node_name: String, cb: Callable, primary := false) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = txt
	b.custom_minimum_size = Vector2(0, 36)
	b.add_theme_font_size_override("font_size", 15)
	if primary:
		b.add_theme_stylebox_override("normal", _style_box(CRIMSON, GOLD, 2, 7, 9))
		b.add_theme_color_override("font_color", Color("#fff6de"))
	else:
		b.add_theme_stylebox_override("normal", _style_box(Color("#dfd3ba"), GOLD, 1, 7, 9))
		b.add_theme_color_override("font_color", INK)
	b.pressed.connect(cb)
	return b


func _sel_btn(txt: String, node_name: String, selected: bool, cb: Callable) -> Button:
	var b := Button.new()
	b.name = node_name
	b.text = ("★ " + txt) if selected else txt
	b.custom_minimum_size = Vector2(0, 32)
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_stylebox_override("normal", _style_box(JADE if selected else PAPER_CARD, GOLD if selected else Color("#b6a481"), 2 if selected else 1, 6, 8))
	b.add_theme_color_override("font_color", Color("#fff6de") if selected else INK)
	b.pressed.connect(cb)
	return b


func _rebuild() -> void:
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()

	var ach_rec := AchDir.load_records(achievements_save_path)
	var star_map: Dictionary = ach_rec.get("battle_stars", {}) as Dictionary
	var total_3star := int(ach_rec.get("three_star_battles", 0))

	add_theme_stylebox_override("panel", _style_box(Color(0.05, 0.05, 0.04, 0.72), Color(0, 0, 0, 0), 0, 0, 0))

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_win = PanelContainer.new()
	_win.name = "SandboxArenaWindow"
	_win.add_theme_stylebox_override("panel", _style_box(PAPER, GOLD, 2, 12, 16))
	center.add_child(_win)
	_sync_responsive_size()

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	_win.add_child(root)

	var spec := Director.resolve_spec(_cfg)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root.add_child(hdr)
	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.add_theme_constant_override("separation", 2)
	var h_lbl := _lbl("自由演武沙盘 · 自选布阵开战", 24, INK, true)
	h_lbl.name = "SandboxArenaTitle"
	title_v.add_child(h_lbl)
	title_v.add_child(_lbl("任择名景战场、同门搭档、敌手阵型与挑战词条，随时入阵试锋。 ｜ 侠道满星 %d 阵" % total_3star, 14, JADE, true))
	hdr.add_child(title_v)
	hdr.add_child(_btn("合上 [Esc]", "CloseSandboxArenaButton", func() -> void: closed.emit(), false))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 9)
	scroll.add_child(body)

	# 1. Stage selector
	var st_card := PanelContainer.new()
	st_card.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 8, 10))
	body.add_child(st_card)
	var st_v := VBoxContainer.new()
	st_v.add_theme_constant_override("separation", 6)
	st_card.add_child(st_v)
	st_v.add_child(_lbl("一、名景战场（%d 处地形玄机任选）" % Director.available_stages().size(), 17, INK))
	var st_flow := HFlowContainer.new()
	st_flow.add_theme_constant_override("h_separation", 6)
	st_flow.add_theme_constant_override("v_separation", 5)
	st_v.add_child(st_flow)
	var cur_stage_id := str(_cfg.get("stage_id", "stage_pine_cliff"))
	for st_meta: Dictionary in Director.available_stages():
		var sid := str(st_meta.get("id", ""))
		var snm := str(st_meta.get("name", ""))
		st_flow.add_child(_sel_btn(snm, "SandboxStageBtn_" + sid, sid == cur_stage_id, func() -> void:
			_cfg["stage_id"] = sid
			_rebuild()
		))
	var terrain := ScenicStage.STAGE_TERRAIN_MECHANICS.get(cur_stage_id, {}) as Dictionary
	var prev_st := _lbl("当前战场：%s · %s（%s）｜ 地形「%s」：%s" % [
		str(spec.get("stage_name", "")),
		str(spec.get("hour", "")),
		str(spec.get("weather_tag", "")),
		str(terrain.get("title", "平阵")),
		str(terrain.get("short_rule", "步履稳行")),
	], 12, JADE, true)
	prev_st.name = "SandboxStagePreview"
	st_v.add_child(prev_st)

	# 2. Companion selector
	var cp_card := PanelContainer.new()
	cp_card.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 8, 10))
	body.add_child(cp_card)
	var cp_v := VBoxContainer.new()
	cp_v.add_theme_constant_override("separation", 6)
	cp_card.add_child(cp_v)
	cp_v.add_child(_lbl("二、同行同门（合击协战）", 17, INK))
	var cp_flow := HFlowContainer.new()
	cp_flow.add_theme_constant_override("h_separation", 6)
	cp_flow.add_theme_constant_override("v_separation", 5)
	cp_v.add_child(cp_flow)
	var cur_comp := str(_cfg.get("companion_id", "tinglan"))
	for c_meta: Dictionary in Director.all_sandbox_companions():
		var cid := str(c_meta.get("id", ""))
		cp_flow.add_child(_sel_btn("%s（%s）" % [str(c_meta.get("name", "")), str(c_meta.get("desc", ""))], "SandboxCompBtn_" + cid, cid == cur_comp, func() -> void:
			_cfg["companion_id"] = cid
			_rebuild()
		))

	# 3. Enemy squad selector
	var sq_card := PanelContainer.new()
	sq_card.add_theme_stylebox_override("panel", _style_box(Color("#efe5d0"), CRIMSON, 1, 8, 10))
	body.add_child(sq_card)
	var sq_v := VBoxContainer.new()
	sq_v.add_theme_constant_override("separation", 6)
	sq_card.add_child(sq_v)
	sq_v.add_child(_lbl("三、对阵敌众（%d 套守阵首领）" % Director.available_squads().size(), 17, CRIMSON))
	var sq_flow := HFlowContainer.new()
	sq_flow.add_theme_constant_override("h_separation", 6)
	sq_flow.add_theme_constant_override("v_separation", 5)
	sq_v.add_child(sq_flow)
	var cur_sq := str(_cfg.get("squad_id", "squad_cangxuan_guard"))
	for sq_meta: Dictionary in Director.available_squads():
		var sqid := str(sq_meta.get("id", ""))
		var sq_stars := AchDir.best_stars_matching_from_map(star_map, "sandbox_", "_" + sqid)
		var sq_lbl := ("%s %s" % [str(sq_meta.get("title", "")), AchDir.star_badge_text(sq_stars)]) if sq_stars > 0 else str(sq_meta.get("title", ""))
		sq_flow.add_child(_sel_btn(sq_lbl, "SandboxSquadBtn_" + sqid, sqid == cur_sq, func() -> void:
			_cfg["squad_id"] = sqid
			_rebuild()
		))
	var pair_stars := AchDir.best_stars_from_map(star_map, ["sandbox_%s_%s" % [cur_stage_id, cur_sq]])
	var sq_prev := _lbl("当前敌阵：%s ｜ 限 %d 回合决胜%s" % [
		str(spec.get("squad_desc", "")),
		int(spec.get("round_limit", 5)),
		(" ｜ 本景本阵最高 %s" % AchDir.star_badge_text(pair_stars)) if pair_stars > 0 else "",
	], 12, INK, true)
	sq_prev.name = "SandboxSquadPreview"
	sq_v.add_child(sq_prev)

	# 4. Modifier selector
	var md_card := PanelContainer.new()
	md_card.add_theme_stylebox_override("panel", _style_box(PAPER_CARD, GOLD, 1, 8, 10))
	body.add_child(md_card)
	var md_v := VBoxContainer.new()
	md_v.add_theme_constant_override("separation", 6)
	md_card.add_child(md_v)
	md_v.add_child(_lbl("四、试剑词条（规则变数）", 17, INK))
	var md_flow := HFlowContainer.new()
	md_flow.add_theme_constant_override("h_separation", 6)
	md_flow.add_theme_constant_override("v_separation", 5)
	md_v.add_child(md_flow)
	var cur_mod := str(_cfg.get("modifier_id", "mod_none"))
	for m_meta: Dictionary in Director.available_modifiers():
		var mid := str(m_meta.get("id", ""))
		md_flow.add_child(_sel_btn(str(m_meta.get("title", "")), "SandboxModBtn_" + mid, mid == cur_mod, func() -> void:
			_cfg["modifier_id"] = mid
			_rebuild()
		))
	var cur_m_dict := spec.get("modifier", {}) as Dictionary
	var md_prev := _lbl("词条效果：%s（开局 %d 真气）" % [
		str(cur_m_dict.get("desc", "")),
		int(spec.get("start_qi", 85)),
	], 12, MUTED, true)
	md_prev.name = "SandboxModPreview"
	md_v.add_child(md_prev)

	var footer := HFlowContainer.new()
	footer.add_theme_constant_override("h_separation", 10)
	footer.add_theme_constant_override("v_separation", 6)
	root.add_child(footer)
	footer.add_child(_btn("随机配阵", "SandboxRandomBtn", func() -> void:
		_cfg = Director.random_config()
		_rebuild()
	, false))
	footer.add_child(_btn("★ 立启沙盘演武（%d景×%d敌阵即时开战）" % [Director.available_stages().size(), Director.available_squads().size()], "SandboxArenaLaunchBtn", func() -> void:
		launch_sandbox_requested.emit(_cfg.duplicate(true))
	, true))
	footer.add_child(_btn("合上 [Esc]", "CloseSandboxArenaFooterBtn", func() -> void: closed.emit(), false))


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ek := event as InputEventKey
		if ek.pressed and not ek.echo and ek.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			closed.emit()
