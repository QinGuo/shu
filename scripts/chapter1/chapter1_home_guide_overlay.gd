extends Control
class_name Chapter1HomeGuideOverlay

## 《蜀道侠客行》首页交互新手引导与玩法指南弹层：
## 分四卷说明「游玩路线 / 核心操作 / 战棋心法 / 双城神兵」，并支持一键直达各核心模式。

signal closed
signal launch_requested(mode_id: String)

const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const WuxiaUiPolish := preload("res://scripts/chapter1/wuxia_ui_polish.gd")
const VisualWidgets := preload("res://scripts/chapter1/wuxia_visual_widgets.gd")
const JourneyDirector := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")

const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const CARD_BG := Color(0.98, 0.96, 0.92, 0.80)
const INK := Color("#1e2521")
const SUB_INK := Color("#46524b")
const TEAL := Color("#1d5a48")
const CRIMSON := Color("#943023")
const GOLD := Color("#c49746")
const GOLD_BRIGHT := Color("#b88d3a")

const TABS: Array[Dictionary] = [
	{
		"title": "一 · 游玩路线",
		"summary": "十章看全程，七章从拜师直入山门",
		"cards": [
			{
				"badge": "新手首推",
				"accent": Color("#74281f"),
				"icon": "res://assets/art/xiake_ui/icon_martial.webp",
				"thumb": "res://assets/art/stroll_scenes/stroll_corridor.webp",
				"seal": "sword",
				"title": "完整江湖 · 十章主线",
				"tags": ["溪畔夜雨", "天衡绝顶", "雁门北关"],
				"body": "雨夜与师父相逢，拜师习剑，再赴双城追查旧案。",
			},
			{
				"badge": "多周目经营",
				"accent": Color("#7c3e18"),
				"icon": "res://assets/art/xiake_ui/icon_journal.webp",
				"thumb": "res://assets/art/stroll_scenes/stroll_pine_cliff.webp",
				"seal": "scroll",
				"title": "蜀山一月 · 九旬历法",
				"tags": ["五景闲逛", "八大支线", "功业传承"],
				"body": "自由修剑交游 · 结算八大结局",
			},
			{
				"badge": "自由直达",
				"accent": Color("#26434a"),
				"icon": "res://assets/art/xiake_ui/icon_travel.webp",
				"thumb": "res://assets/art/stroll_scenes/stroll_market_street.webp",
				"seal": "place",
				"title": "双城漫游与演武沙盘",
				"tags": ["14景沙盘", "7位同门", "9套敌阵"],
				"body": "自由配阵试武 · 萧止戈莫笑生助阵",
			},
		],
	},
	{
		"title": "二 · 核心操作",
		"summary": "快捷键图解与双城交互",
		"cards": [
			{
				"badge": "战前整备",
				"accent": Color("#255849"),
				"icon": "res://assets/art/xiake_ui/icon_build.webp",
				"thumb": "res://assets/art/battlefield_cover/stone-bridge.webp",
				"seal": "sword",
				"title": "[K] 剑心 · 经脉行囊",
				"tags": ["点亮经脉", "换剑披甲", "切四系武学"],
				"body": "按 [K] 随时调整配装与药散",
			},
			{
				"badge": "收录与存档",
				"accent": Color("#243f54"),
				"icon": "res://assets/art/xiake_ui/icon_arts.webp",
				"thumb": "res://assets/art/stroll_scenes/stroll_herb_valley.webp",
				"seal": "scroll",
				"title": "[J] 功业碑与剧场回看",
				"tags": ["24项功业碑", "自动演剧", "对白回看"],
				"body": "剧场支持自动演剧回看 · 功业碑启二周目",
			},
			{
				"badge": "长卷漫步",
				"accent": Color("#74281f"),
				"icon": "res://assets/art/xiake_ui/icon_stroll.webp",
				"thumb": "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp",
				"seal": "place",
				"title": "WASD / 点击双城漫步",
				"tags": ["空格推对白", "城中偶遇", "Esc收起"],
				"body": "逛街接支线 · 右上启双城偶遇",
			},
		],
	},
	{
		"title": "三 · 战棋心法",
		"summary": "3D 六角格破盾致胜图解",
		"cards": [
			{
				"badge": "地形走位",
				"accent": Color("#255849"),
				"icon": "res://assets/art/xiake_ui/sub_qinggong.webp",
				"thumb": "res://assets/art/battlefield_cover/pine-courtyard.webp",
				"seal": "battle",
				"title": "占高地 · 绕侧背破防",
				"tags": ["高低差加成", "侧背穿防", "卡位包抄"],
				"body": "避开正面硬拼 · 优先绕至侧后",
			},
			{
				"badge": "首领破盾",
				"accent": Color("#74281f"),
				"icon": "res://assets/art/xiake_ui/sub_sword.webp",
				"thumb": "res://assets/art/battlefield_cover/sword-court.webp",
				"seal": "sword",
				"title": "借剑石 · 重招碎剑罡",
				"tags": ["北辰南明石", "破绽重招", "破后集火"],
				"body": "先击碎首领护体剑罡再全力出招",
			},
			{
				"badge": "同门协作",
				"accent": Color("#7c3e18"),
				"icon": "res://assets/art/xiake_ui/sub_herb.webp",
				"thumb": "res://assets/art/battlefield_cover/bamboo-path.webp",
				"seal": "charm",
				"title": "合击阵型 · 绝学水墨特写",
				"tags": ["绝学特写", "合击追击", "药露回血"],
				"body": "同门邻近触发合击 · 绝学水墨齐鸣",
			},
		],
	},
	{
		"title": "四 · 双城神兵",
		"summary": "山门 · 成都 · 杭州名器分布图",
		"cards": [
			{
				"badge": "蜀山山门",
				"accent": Color("#255849"),
				"icon": "res://assets/art/xiake_ui/sub_forge.webp",
				"thumb": "res://assets/art/stroll_scenes/stroll_herb_valley.webp",
				"seal": "sword",
				"title": "五景闲逛 · 江湖传书",
				"tags": ["松崖药谷", "八大支线", "山门宝器"],
				"body": "逛五景回传书获早期名剑饰物",
			},
			{
				"badge": "川蜀成都",
				"accent": Color("#26434a"),
				"icon": "res://assets/art/xiake_ui/icon_travel.webp",
				"thumb": "res://assets/art/stroll_scenes/stroll_market_street.webp",
				"seal": "battle",
				"title": "万里桥护船 · 战陆沉舟",
				"tags": ["断水斩浪刀", "五十四坊", "双城锦书案"],
				"body": "破护船与武林会解川蜀名刀",
			},
			{
				"badge": "江南杭州",
				"accent": Color("#243f54"),
				"icon": "res://assets/art/xiake_ui/sub_tea.webp",
				"thumb": "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp",
				"seal": "charm",
				"title": "西湖十景 · 听剑楼十招",
				"tags": ["龙井茶佩", "墨竹点穴扇", "双城合璧印"],
				"body": "孤山断桥收神兵后再战苍玄坛",
			},
		],
	},
]

var _current_tab: int = 0
var _tab_buttons: Array[Button] = []
var _content_box: VBoxContainer
var _subtitle_lbl: Label


func _init() -> void:
	name = "Chapter1HomeGuideOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1350


func open_guide(initial_tab: int = 0, theme_res: Theme = null) -> void:
	if theme_res != null:
		theme = theme_res
	_current_tab = clampi(initial_tab, 0, TABS.size() - 1)
	_build_ui()
	select_tab(_current_tab)
	WuxiaUiSfx.play(self, "scroll_unroll", -6.0)


func select_tab(tab_idx: int) -> void:
	_current_tab = clampi(tab_idx, 0, TABS.size() - 1)
	var tab_def: Dictionary = TABS[_current_tab]
	if is_instance_valid(_subtitle_lbl):
		_subtitle_lbl.text = "%s  ·  [1]-[4] 切换页签" % str(tab_def.get("summary", ""))

	for idx: int in range(_tab_buttons.size()):
		var tb := _tab_buttons[idx]
		if not is_instance_valid(tb):
			continue
		var active := (idx == _current_tab)
		tb.add_theme_stylebox_override("normal", _box_style(CRIMSON if active else CARD_BG, GOLD_BRIGHT if active else GOLD, 6, 2 if active else 1, 8))
		tb.add_theme_stylebox_override("hover", _box_style(CRIMSON.lightened(0.08) if active else Color("#f8f1df"), GOLD_BRIGHT, 6, 2, 8))
		var fg := Color("#fff8e4") if active else INK
		for cname: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			tb.add_theme_color_override(cname, fg)

	if not is_instance_valid(_content_box):
		return
	for ch: Node in _content_box.get_children():
		_content_box.remove_child(ch)
		ch.queue_free()

	# Zone 1: Custom Hero Infographic Diagram
	var diag: Control
	match _current_tab:
		0:
			diag = _route_overview()
		1:
			diag = VisualWidgets.KeycapBoardDiagram.new()
		2:
			diag = VisualWidgets.HexTacticsDiagram.new()
		_:
			diag = VisualWidgets.TreasureMapDiagram.new()
	_content_box.add_child(diag)

	# Zone 2: 3-Column Visual Illustrated Cards
	var cards_row := GridContainer.new()
	cards_row.name = "GuideCardsGrid"
	cards_row.columns = 1 if _narrow else 3
	cards_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_row.add_theme_constant_override("h_separation", 10)
	cards_row.add_theme_constant_override("v_separation", 10)
	_content_box.add_child(cards_row)

	var cards: Array = tab_def.get("cards", []) as Array
	for ci: int in range(cards.size()):
		var cd: Dictionary = cards[ci] as Dictionary
		var card := _build_info_card(cd, ci)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cards_row.add_child(card)


func _route_overview() -> Control:
	var overview := PanelContainer.new()
	overview.name = "GuideVisualDiagram"
	overview.add_theme_stylebox_override("panel", _box_style(Color("#efe7d6"), GOLD, 6, 1, 12))
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	overview.add_child(rows)
	var chapters := GridContainer.new()
	chapters.name = "GuideTenChapters"
	chapters.columns = 2 if _narrow else 5
	chapters.add_theme_constant_override("h_separation", 6)
	chapters.add_theme_constant_override("v_separation", 6)
	rows.add_child(chapters)
	for chapter: Dictionary in JourneyDirector.TEN_CHAPTERS:
		var label := Label.new()
		label.text = "%s · %s" % [chapter.num, chapter.title]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.add_theme_font_size_override("font_size", 15)
		label.add_theme_color_override("font_color", Color("#fff8e4"))
		var accent := CRIMSON if chapter == JourneyDirector.TEN_CHAPTERS.front() else TEAL
		label.add_theme_stylebox_override("normal", _box_style(accent, GOLD, 4, 1, 6))
		chapters.add_child(label)
	var short_route := Label.new()
	short_route.name = "GuideSevenChapters"
	short_route.text = "七章速通 · 跳过序章，由蜀山拜师起步。苍玄古坛后围炉收卷，不再前往天衡和雁门。"
	short_route.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	short_route.add_theme_font_size_override("font_size", 15)
	short_route.add_theme_color_override("font_color", INK)
	rows.add_child(short_route)
	return overview


func _box_style(bg: Color, brd: Color, radius: int, bw: int, pad: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = brd
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	return s


var _narrow := false


func _build_ui() -> void:
	_narrow = is_inside_tree() and get_viewport_rect().size.x < 1000
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_tab_buttons.clear()
	_content_box = null
	_subtitle_lbl = null

	var backdrop := ColorRect.new()
	backdrop.name = "HomeGuideBackdrop"
	backdrop.color = Color(0.16, 0.19, 0.17, 0.36)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	backdrop.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_close()
	)
	add_child(backdrop)

	var modal := PanelContainer.new()
	modal.name = "HomeGuideModal"
	modal.anchor_left = 0.02 if _narrow else 0.12
	modal.anchor_right = 1.0 - modal.anchor_left
	modal.anchor_top = 0.08
	modal.anchor_bottom = 0.92
	modal.mouse_filter = Control.MOUSE_FILTER_STOP
	modal.add_theme_stylebox_override("panel", WuxiaUiPolish.scroll_panel_style(PAPER, GOLD, 10, 2, 18, true))
	add_child(modal)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	modal.add_child(root_v)

	# Header Row
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root_v.add_child(hdr)

	var title_v := VBoxContainer.new()
	title_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_v.add_theme_constant_override("separation", 3)
	hdr.add_child(title_v)

	var title_l := Label.new()
	title_l.name = "HomeGuideTitleLabel"
	title_l.text = "◆ 新手指南" if _narrow else "◆ 初入蜀山 · 新手江湖引导与玩法指南"
	title_l.add_theme_font_size_override("font_size", 22)
	title_l.add_theme_color_override("font_color", CRIMSON)
	title_v.add_child(title_l)

	_subtitle_lbl = Label.new()
	_subtitle_lbl.name = "HomeGuideSubtitleLabel"
	_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_lbl.add_theme_font_size_override("font_size", 15)
	_subtitle_lbl.add_theme_color_override("font_color", TEAL)
	title_v.add_child(_subtitle_lbl)

	var close_btn := Button.new()
	close_btn.name = "CloseHomeGuideButton"
	close_btn.text = "收起 [Esc]"
	close_btn.custom_minimum_size = Vector2(116, 36)
	close_btn.focus_mode = Control.FOCUS_ALL
	close_btn.add_theme_font_size_override("font_size", 16)
	close_btn.add_theme_stylebox_override("normal", _box_style(Color(0.97, 0.95, 0.91, 0.84), Color(0.58, 0.66, 0.62, 0.62), 8, 1, 6))
	close_btn.add_theme_stylebox_override("hover", _box_style(Color(0.87, 0.94, 0.90, 0.92), Color(0.40, 0.60, 0.52, 0.74), 8, 1, 6))
	for cname: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		close_btn.add_theme_color_override(cname, INK)
	close_btn.pressed.connect(_close)
	hdr.add_child(close_btn)

	# 4 Interactive Tab Buttons
	var tab_row := GridContainer.new()
	tab_row.columns = 2 if _narrow else 4
	tab_row.name = "HomeGuideTabRow"
	tab_row.add_theme_constant_override("h_separation", 8)
	root_v.add_child(tab_row)

	for ti: int in range(TABS.size()):
		var td: Dictionary = TABS[ti]
		var tb := Button.new()
		tb.name = "GuideTab_%d" % ti
		tb.text = str(td.get("title", ""))
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.custom_minimum_size.y = 38
		tb.focus_mode = Control.FOCUS_ALL
		tb.add_theme_font_size_override("font_size", 16)
		var cap_ti := ti
		tb.pressed.connect(func() -> void:
			WuxiaUiSfx.play(self, "page_turn", -8.0)
			select_tab(cap_ti)
		)
		tab_row.add_child(tb)
		_tab_buttons.append(tb)

	# Scrollable / Expanding Content Area
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_v.add_child(scroll)

	_content_box = VBoxContainer.new()
	_content_box.name = "GuideTabContentBox"
	_content_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_box.add_theme_constant_override("separation", 10)
	scroll.add_child(_content_box)

	# Footer Quick-Launch Bar
	var footer := PanelContainer.new()
	footer.add_theme_stylebox_override("panel", _box_style(CARD_BG, GOLD, 8, 1, 10))
	root_v.add_child(footer)

	var f_row := GridContainer.new()
	f_row.columns = 2 if _narrow else 4
	f_row.add_theme_constant_override("h_separation", 8)
	f_row.add_theme_constant_override("v_separation", 8)
	footer.add_child(f_row)

	var j_btn := Button.new()
	j_btn.name = "GuideQuickStartJourneyButton"
	j_btn.text = "首推 · 十章" if _narrow else "★ 首推 · 十章完整江湖"
	j_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	j_btn.custom_minimum_size.y = 40
	j_btn.focus_mode = Control.FOCUS_ALL
	j_btn.add_theme_font_size_override("font_size", 17)
	j_btn.add_theme_stylebox_override("normal", _box_style(CRIMSON, GOLD_BRIGHT, 6, 2, 7))
	j_btn.add_theme_stylebox_override("hover", _box_style(CRIMSON.lightened(0.1), Color("#fff1b5"), 6, 2, 7))
	for cname_j: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		j_btn.add_theme_color_override(cname_j, Color("#fff8e4"))
	j_btn.pressed.connect(func() -> void: launch_requested.emit("prologue_slice"))
	f_row.add_child(j_btn)

	var seven_btn := Button.new()
	seven_btn.name = "GuideQuickStartSevenButton"
	seven_btn.text = "七章速通" if _narrow else "七章速通 · 直入山门"
	seven_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	seven_btn.custom_minimum_size.y = 40
	seven_btn.add_theme_font_size_override("font_size", 16)
	seven_btn.add_theme_stylebox_override("normal", _box_style(TEAL, GOLD, 6, 2, 7))
	seven_btn.add_theme_stylebox_override("hover", _box_style(TEAL.lightened(0.1), GOLD_BRIGHT, 6, 2, 7))
	for key: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		seven_btn.add_theme_color_override(key, Color("#fff8e4"))
	seven_btn.pressed.connect(func() -> void: launch_requested.emit("journey"))
	f_row.add_child(seven_btn)

	var m_btn := Button.new()
	m_btn.name = "GuideQuickStartMonthButton"
	m_btn.text = "蜀山一月养成"
	m_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	m_btn.custom_minimum_size.y = 40
	m_btn.focus_mode = Control.FOCUS_ALL
	m_btn.add_theme_font_size_override("font_size", 16)
	m_btn.add_theme_stylebox_override("normal", _box_style(Color("#7c3e18"), GOLD, 6, 2, 7))
	m_btn.add_theme_stylebox_override("hover", _box_style(Color("#994d20"), GOLD_BRIGHT, 6, 2, 7))
	for cname_m: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		m_btn.add_theme_color_override(cname_m, Color("#fff8e4"))
	m_btn.pressed.connect(func() -> void: launch_requested.emit("month"))
	f_row.add_child(m_btn)

	var c_btn := Button.new()
	c_btn.name = "GuideQuickStartChengduButton"
	c_btn.text = "先逛成都城"
	c_btn.custom_minimum_size = Vector2(108, 40)
	c_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c_btn.focus_mode = Control.FOCUS_ALL
	c_btn.add_theme_font_size_override("font_size", 16)
	c_btn.add_theme_stylebox_override("normal", _box_style(Color("#26434a"), Color("#94d2bd"), 6, 2, 7))
	c_btn.add_theme_stylebox_override("hover", _box_style(Color("#325861"), GOLD_BRIGHT, 6, 2, 7))
	for cname_c: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		c_btn.add_theme_color_override(cname_c, Color("#fff8e4"))
	c_btn.pressed.connect(func() -> void: launch_requested.emit("chengdu"))
	f_row.add_child(c_btn)


func _build_info_card(cd: Dictionary, idx: int) -> PanelContainer:
	var accent: Color = cd.get("accent", TEAL) as Color
	var card := PanelContainer.new()
	card.name = "GuideInfoCard_%d" % idx
	card.add_theme_stylebox_override("panel", _box_style(Color("#fbf7ee"), GOLD, 8, 1, 10))

	var hb := VBoxContainer.new()
	hb.add_theme_constant_override("separation", 7)
	card.add_child(hb)

	# Visual Scene / Emblem Banner
	var thumb_path := str(cd.get("thumb", ""))
	var thumb_tex := VisualWidgets.load_icon_tex(thumb_path)
	if thumb_tex != null:
		var ban_frame := PanelContainer.new()
		ban_frame.custom_minimum_size.y = 74
		ban_frame.add_theme_stylebox_override("panel", _box_style(Color("#1e2924"), accent, 6, 1, 2))
		var tr := TextureRect.new()
		tr.texture = thumb_tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size.y = 70
		ban_frame.add_child(tr)
		hb.add_child(ban_frame)

	# Painted Seal + Badge + Title Header
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	hb.add_child(top)
	top.add_child(VisualWidgets.make_thumb_badge(str(cd.get("icon", "")), str(cd.get("seal", "sword")), accent, true, 36))

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 2)
	top.add_child(title_col)

	var pill := PanelContainer.new()
	pill.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	pill.add_theme_stylebox_override("panel", _box_style(accent, GOLD_BRIGHT, 4, 1, 3))
	var b_lbl := Label.new()
	b_lbl.text = str(cd.get("badge", ""))
	b_lbl.add_theme_font_size_override("font_size", 13)
	b_lbl.add_theme_color_override("font_color", Color("#fff8e4"))
	pill.add_child(b_lbl)
	title_col.add_child(pill)

	var t_lbl := Label.new()
	t_lbl.text = str(cd.get("title", ""))
	t_lbl.add_theme_font_size_override("font_size", 17)
	t_lbl.add_theme_color_override("font_color", INK)
	title_col.add_child(t_lbl)

	# Short Scannable Keyword Pills
	var tags: Array = cd.get("tags", []) as Array
	if not tags.is_empty():
		var t_row := HBoxContainer.new()
		t_row.add_theme_constant_override("separation", 5)
		hb.add_child(t_row)
		for tg: Variant in tags:
			var tp := PanelContainer.new()
			tp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tp.add_theme_stylebox_override("panel", _box_style(Color("#efe5cf"), Color("#b89c64"), 4, 1, 3))
			var tl := Label.new()
			tl.text = str(tg)
			tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tl.add_theme_font_size_override("font_size", 13)
			tl.add_theme_color_override("font_color", INK)
			tp.add_child(tl)
			t_row.add_child(tp)

	var body_l := Label.new()
	body_l.text = str(cd.get("body", ""))
	body_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_l.add_theme_font_size_override("font_size", 14)
	body_l.add_theme_color_override("font_color", SUB_INK)
	hb.add_child(body_l)
	return card


func _close() -> void:
	WuxiaUiSfx.play(self, "page_turn", -6.0)
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var kc := (event as InputEventKey).keycode
	if kc == KEY_ESCAPE:
		_close()
		accept_event()
	elif kc == KEY_1:
		select_tab(0)
		accept_event()
	elif kc == KEY_2:
		select_tab(1)
		accept_event()
	elif kc == KEY_3:
		select_tab(2)
		accept_event()
	elif kc == KEY_4:
		select_tab(3)
		accept_event()
