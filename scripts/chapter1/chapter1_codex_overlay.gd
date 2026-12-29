extends PanelContainer
class_name Chapter1CodexOverlay

## 2D 宋韵宣纸「风物志」全篇总览图鉴：
##  - 分页一：人物志（山门同门、集镇故旧与双城江湖名士）
##  - 分页二：名剑武学录（五柄名剑、四件信物、三大助战同门及战前剑匣八式）
##  - 分页三：山川双城志（蜀山三境、山下集镇、成都 54 坊市 / 杭州 54 处舆图与八场 3D 战棋印章）

signal closed()
signal open_cast_dossier_requested(char_id: String)

const Chapter2Director := preload("res://scripts/chapter1/chapter2_director.gd")
const Chapter1NgPlus := preload("res://scripts/chapter1/chapter1_ngplus.gd")
const CityExplorationMilestones := preload("res://scripts/chapter1/city_exploration_milestones.gd")
const VisualWidgets := preload("res://scripts/chapter1/wuxia_visual_widgets.gd")
const EndingGallery := preload("res://scripts/chapter1/xiake_ending_gallery.gd")
const MonthDirector := preload("res://scripts/chapter1/xiake_month_director.gd")

const INK := Color("#1e2521")
const MUTED := Color("#546058")
const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const CARD_BG := Color(0.98, 0.96, 0.92, 0.78)
const CARD_LIT := Color(0.89, 0.95, 0.91, 0.84)
const BORDER := Color(0.60, 0.67, 0.63, 0.62)
const JADE := Color("#1d5a48")
const JADE_LIGHT := Color("#2a755f")

var _state: Dictionary = {}
var _sandbox: bool = false
var _active_tab: String = "cast"

var _tab_buttons: Dictionary = {}
var _body_vbox: VBoxContainer
var _lightbox: Control = null


func _init() -> void:
	name = "Chapter1CodexOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1370
	var backdrop := StyleBoxFlat.new()
	backdrop.bg_color = Color(0.16, 0.19, 0.17, 0.36)
	add_theme_stylebox_override("panel", backdrop)


func open_with_state(state_dict: Dictionary, is_sandbox: bool, theme_res: Theme = null) -> void:
	_state = state_dict.duplicate(true)
	_sandbox = is_sandbox
	if theme_res != null:
		theme = theme_res
	_rebuild_ui()


func select_tab(tab_id: String) -> void:
	_active_tab = tab_id
	_refresh_tab_buttons()
	_populate_body()


func _effective_flags() -> Dictionary:
	if _sandbox or _state.is_empty():
		return Chapter1BuildSystem.get_sandbox_flags()
	return _state.get("flags", {}) as Dictionary


func _rebuild_ui() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_tab_buttons.clear()

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.name = "CodexScrollCard"
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2.ZERO
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = size if (size.x > 0.0 and size.y > 0.0) else Vector2.ZERO
	if vp.x > 0.0 and vp.y > 0.0:
		card.custom_minimum_size = Vector2(minf(1060.0, maxf(320.0, vp.x - 16.0)), minf(680.0, maxf(340.0, vp.y - 16.0)))
	else:
		card.custom_minimum_size = Vector2(1060.0, 680.0)
	var style := WuxiaUiPolish.scroll_panel_style(PAPER, Color(0.66, 0.63, 0.52, 0.72), 12, 1, 20, true)
	card.add_theme_stylebox_override("panel", style)
	center.add_child(card)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	card.add_child(root_v)

	# Header
	var narrow_hdr := (vp.x > 0.0 and vp.x < 920.0)
	var hdr: Container = VBoxContainer.new() if narrow_hdr else HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	root_v.add_child(hdr)

	var title := Label.new()
	title.text = "蜀山行旅 · 风物志"
	title.add_theme_font_size_override("font_size", 24 if narrow_hdr else 26)
	title.add_theme_color_override("font_color", INK)
	hdr.add_child(title)

	var tabs_row: Container = HFlowContainer.new() if narrow_hdr else HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation" if not narrow_hdr else "h_separation", 6)
	if narrow_hdr:
		tabs_row.add_theme_constant_override("v_separation", 4)
	hdr.add_child(tabs_row)

	var tabs := [
		["cast", "人物志"],
		["arsenal", "名剑武学录"],
		["geography", "山川双城志"],
		["endings", "结局画卷"],
		["seasons", "四季纪事"],
	]
	for pair: Array in tabs:
		var tid := str(pair[0])
		var tb := Button.new()
		tb.name = "CodexTab_" + tid
		tb.text = str(pair[1])
		tb.custom_minimum_size = Vector2(96.0, 34.0)
		tb.pressed.connect(func() -> void: select_tab(tid))
		tabs_row.add_child(tb)
		_tab_buttons[tid] = tb

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)

	var mode_lbl := Label.new()
	if _sandbox or _state.is_empty():
		mode_lbl.text = "当前收录：自由试炼全览"
	elif MonthDirector.is_year_mode(_state):
		mode_lbl.text = "当前收录：蜀山一年 · 第 %d / 12 月" % MonthDirector.current_turn(_state)
	else:
		mode_lbl.text = "当前收录：第 %d 日正篇见闻" % int(_state.get("day", 1))
	mode_lbl.add_theme_font_size_override("font_size", 15)
	mode_lbl.add_theme_color_override("font_color", MUTED)
	mode_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(mode_lbl)

	var close_btn := Button.new()
	close_btn.name = "CloseCodexOverlayButton"
	close_btn.text = "合上 [Esc/J]"
	close_btn.custom_minimum_size = Vector2(106.0, 34.0)
	_style_btn(close_btn, false)
	close_btn.pressed.connect(func() -> void: closed.emit())
	hdr.add_child(close_btn)

	root_v.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_v.add_child(scroll)

	_body_vbox = VBoxContainer.new()
	_body_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(_body_vbox)

	_refresh_tab_buttons()
	_populate_body()


func _refresh_tab_buttons() -> void:
	for tid: Variant in _tab_buttons.keys():
		var b := _tab_buttons[tid] as Button
		if is_instance_valid(b):
			_style_btn(b, str(tid) == _active_tab)


func _populate_body() -> void:
	for ch: Node in _body_vbox.get_children():
		_body_vbox.remove_child(ch)
		ch.queue_free()

	var flags := _effective_flags()
	match _active_tab:
		"cast":
			_populate_cast(flags)
		"arsenal":
			_populate_arsenal(flags)
		"endings":
			_populate_endings(flags)
		"seasons":
			_populate_seasons(flags)
		_:
			_populate_geography(flags)


func _add_progress_strip(title_t: String, entries: Array, accent: Color) -> void:
	var lit_c := 0
	for it: Array in entries:
		if bool(it[2]):
			lit_c += 1
	_body_vbox.add_child(VisualWidgets.CollectionProgressBar.new(title_t, lit_c, entries.size(), accent))


func _populate_cast(flags: Dictionary) -> void:
	var open_cast_btn := Button.new()
	open_cast_btn.name = "CodexOpenFullCastBtn"
	open_cast_btn.text = "★ 展开高清立绘与生平列传 · 蜀山人物志 [P] ▶"
	open_cast_btn.custom_minimum_size = Vector2(0, 36)
	_style_btn(open_cast_btn, true)
	open_cast_btn.pressed.connect(func() -> void: open_cast_dossier_requested.emit(""))
	_body_vbox.add_child(open_cast_btn)
	var t_sc_n := (1 if bool(flags.get("stroll_tinglan_night_sword_done", false)) else 0) + (1 if bool(flags.get("stroll_tinglan_cliff_vow_done", false)) else 0)
	var x_sc_n := (1 if bool(flags.get("stroll_xiaotang_alchemy_done", false)) else 0) + (1 if bool(flags.get("stroll_xiaotang_tea_herb_done", false)) else 0)
	var y_sc_n := (1 if bool(flags.get("stroll_yunzhou_go_rain_done", false)) else 0) + (1 if bool(flags.get("stroll_yunzhou_fan_moon_done", false)) else 0)
	var roster := [
		["师父（听雨廊恩师）", "蜀山听雨廊授业师长，晨传活步与定桩要诀，看重平心守势与问天归真之道。", bool(flags.get("morning_lesson_done", false)) or not _state.is_empty(), {"tex": "res://assets/art/v2/ye-zhixian-v2.png", "seal": "cast", "col": JADE}],
		["沈听岚", "同行师姐，寒霜剑意清寒，精于近身护剑挡伤与「寒江映雪剑」群攻压阵。\n山门限定机缘（%d/2）：完成可启战前赠气与护体助阵。" % t_sc_n, true, {"tex": "res://assets/art/tinglan/back-mountain.webp", "seal": "cast", "col": JADE}],
		["唐小棠", "山门百草药师，精于「山草辨潮」识药辨微；亦可入阵二格银针牵制、青囊回春。\n山门限定机缘（%d/2）：完成可启战前赠气与护体助阵。" % x_sc_n, Chapter1BuildSystem.is_companion_unlocked("xiaotang", _state, _sandbox), {"tex": "res://assets/art/chapter1_cast/disciple_xiaotang.webp", "seal": "cast", "col": JADE}],
		["顾云舟", "山门对册书生，精于「对册辨微」查核旧簿；入阵可携判笔二格点穴破招、墨阵封门。\n山门限定机缘（%d/2）：完成可启战前赠气与护体助阵。" % y_sc_n, Chapter1BuildSystem.is_companion_unlocked("yunzhou", _state, _sandbox), {"tex": "res://assets/art/chapter1_cast/disciple_yunzhou.webp", "seal": "cast", "col": JADE}],
		["余观涛师叔", "第二日于山门庭院现身的长辈剑客，论道问「守规矩」或「察人心」，传下深一层悟剑之机。", bool(flags.get("uncle_guantao_met", false)), {"tex": "res://assets/art/chapter1_cast/uncle_guantao.webp", "seal": "cast", "col": Color("#b88e42")}],
		["苏阿禾（安和药铺）", "山下集镇药铺掌柜，经手干姜成色核验与二日渡口药单交接。", bool(flags.get("herb_delivery_done", false)) or bool(flags.get("escort_delivered", false)), {"seal": "cast", "col": Color("#386655")}],
		["罗松年", "集镇药材老手，辨得湿潮药包根由，渡口风波之中举足轻重。", bool(flags.get("ferry_clue_herbs", false)) or bool(flags.get("empty_tray_returned", false)), {"seal": "cast", "col": Color("#5c4a32")}],
		["柳叔（柳记书铺）", "集镇书铺主人，藏有旧簿手迹与书铺残卷旧笺。", bool(flags.get("bookstall_studied", false)), {"seal": "scroll", "col": Color("#5c4a32")}],
		["清溪茶博士", "石桥畔茶摊老茶客，知悉江面风声与成都、杭州舟期。", bool(flags.get("town_tea_greeted", false)), {"seal": "place", "col": Color("#2f6356")}],
		["成都锦江货栈东家", "万里桥头往来商旅，夜雨护船一战得解围后相赠名剑「锦江断流剑」。", bool(flags.get("chengdu_escort_won", false)) or bool(flags.get("chengdu_visited", false)), {"seal": "place", "col": Color("#26434a")}],
		["西湖断桥江湖剑客", "临安湖畔好武游侠客，于烟柳断桥约剑较技，以「龙井茶佩」相赠有缘人。", bool(flags.get("hangzhou_trial_won", false)) or bool(flags.get("hangzhou_visited", false)), {"seal": "sword", "col": Color("#243f54")}],
		["玄霄 · 守坛剑灵", "镇守问天剑坛的古剑灵魄，二阶段觉醒「万剑剑罡」，考验「问天归真剑」真传。", bool(flags.get("wentian_boss_won", false)) or bool(flags.get("wentian_boss_tried", false)), {"tex": "res://assets/art/chapter1_cast/boss_xuanxiao.webp", "seal": "battle", "col": Color("#8a3529")}],
		["西川刀主 · 陆沉舟", "成都万里桥比武台守关名宿，沉稳重刀配锦江神射手，胜之可解「断水斩浪刀」。", bool(flags.get("ch2_chengdu_won", false)) or bool((Chapter2Director.load_progress()).get("chengdu_won", false)), {"tex": "res://assets/art/chapter1_cast/enemy_lu_chenzhou.webp", "seal": "battle", "col": Color("#8a3529")}],
		["听剑楼主 · 谢清秋", "临安断桥听剑楼主，以十招约战印证蜀山与江南快剑，胜之可解「墨竹点穴扇」。", bool(flags.get("ch2_hangzhou_won", false)) or bool((Chapter2Director.load_progress()).get("hangzhou_won", false)), {"tex": "res://assets/art/chapter1_cast/enemy_xie_qingqiu.webp", "seal": "battle", "col": Color("#243f54")}],
		["苍玄剑主 · 剑灵", "江南古剑坛终局剑灵，需引动共鸣剑石破其护罡，证道出蜀真结局。", bool(flags.get("ch2_altar_won", false)) or bool((Chapter2Director.load_progress()).get("altar_won", false)), {"tex": "res://assets/art/chapter1_cast/boss_cangyuan.webp", "seal": "battle", "col": Color("#8a3529")}],
		["残戏客 · 莫笑生", "青城弃徒创《青城幻相》，游走锦里戏台与杭州瓦舍揭穿伪善；战中一袖换面流转三相，合击可打入「破相」。", _sandbox or bool(flags.get("ch2_chengdu_won", false)) or bool(flags.get("villain_moxiaosheng_1_done", false)) or bool(flags.get("ch2_altar_won", false)), {"tex": "res://assets/art/chapter1_cast/boss_moxiaosheng.webp", "seal": "battle", "col": Color("#8e252e")}],
		["天衡尊者 · 萧止戈", "执磨平双刃之玄铁无锋重剑，以「止戈为武」誓欲封尽天下兵戈；半血觉醒《归寂封剑》凝剑罡护体。", _sandbox or bool(flags.get("ch2_altar_won", false)) or bool(flags.get("villain_xiaozhige_1_done", false)) or bool(flags.get("wentian_boss_won", false)), {"tex": "res://assets/art/chapter1_cast/boss_xiaozhige.webp", "seal": "battle", "col": Color("#6e5329")}],
	]
	_add_progress_strip("人物志收录进度", roster, JADE)
	_add_card_grid(roster, 2)


func _populate_arsenal(flags: Dictionary) -> void:
	var eq_items: Array = []
	for sw: Dictionary in Chapter1BuildSystem.SWORDS:
		var ok := Chapter1BuildSystem.is_sword_unlocked(str(sw["id"]), _state, _sandbox)
		var rar := Chapter1BuildSystem.rarity_meta(str(sw.get("rarity", "common")))
		var sm := Chapter1BuildSystem.set_meta_by_id(str(sw.get("set_id", "")))
		eq_items.append(["[%s] %s · %s" % [str(rar["label"]), str(sw["name"]), str(sw["tag"])], "%s\n套装：%s ｜ 来源：%s" % [str(sw["effect_desc"]), str(sm.get("name", "散件")), str(sw["unlock_desc"])], ok, {"seal": "sword", "col": rar.get("border", JADE) as Color}])
	for ar: Dictionary in Chapter1BuildSystem.ARMORS:
		var ok_a := Chapter1BuildSystem.is_armor_unlocked(str(ar["id"]), _state, _sandbox)
		var rar_a := Chapter1BuildSystem.rarity_meta(str(ar.get("rarity", "common")))
		var sm_a := Chapter1BuildSystem.set_meta_by_id(str(ar.get("set_id", "")))
		eq_items.append(["[%s] %s · 护甲" % [str(rar_a["label"]), str(ar["name"])], "%s\n套装：%s ｜ 来源：%s" % [str(ar["effect_desc"]), str(sm_a.get("name", "散件")), str(ar["unlock_desc"])], ok_a, {"seal": "armor", "col": rar_a.get("border", JADE) as Color}])
	for chm: Dictionary in Chapter1BuildSystem.CHARMS:
		var ok2 := Chapter1BuildSystem.is_charm_unlocked(str(chm["id"]), _state, _sandbox)
		var rar_c := Chapter1BuildSystem.rarity_meta(str(chm.get("rarity", "common")))
		var sm_c := Chapter1BuildSystem.set_meta_by_id(str(chm.get("set_id", "")))
		eq_items.append(["[%s] %s · 信物" % [str(rar_c["label"]), str(chm["name"])], "%s\n套装：%s ｜ 来源：%s" % [str(chm["effect_desc"]), str(sm_c.get("name", "散件")), str(chm["unlock_desc"])], ok2, {"seal": "charm", "col": rar_c.get("border", JADE) as Color}])

	_add_progress_strip("名剑 · 护甲 · 信物收集进度", eq_items, Color("#8a3529"))
	_add_header("一、随身名剑、护甲道袍与信物收录")
	_add_card_grid(eq_items, 2)

	_add_header("二、装备套装共鸣录（穿戴同流派 2 / 3 件即可触发）")
	var set_items: Array = []
	var prof_now := Chapter1BuildSystem.compute_combat_profile(_state, _sandbox)
	var cur_sets: Dictionary = {}
	for aset_v: Variant in (prof_now.get("active_sets", []) as Array):
		if aset_v is Dictionary:
			cur_sets[str((aset_v as Dictionary).get("id", ""))] = int((aset_v as Dictionary).get("active_tier", 0))
	for sdef: Dictionary in Chapter1BuildSystem.EQUIPMENT_SETS:
		var sid := str(sdef["id"])
		var act_tier := int(cur_sets.get(sid, 0))
		set_items.append(["套装 · %s" % str(sdef["name"]), str(sdef["summary"]), act_tier >= 2 or _sandbox, {"seal": "set", "col": Color("#b88e42")}])
	_add_card_grid(set_items, 2)

	_add_header("三、同门助战、专属传兵与战前剑匣招式")
	var ab_items: Array = []
	for cmp: Dictionary in Chapter1BuildSystem.COMPANIONS:
		var cid_c := str(cmp["id"])
		var ok3 := Chapter1BuildSystem.is_companion_unlocked(cid_c, _state, _sandbox)
		var crel_c: Dictionary = (Chapter1BuildSystem.COMPANION_RELICS.get(cid_c, {}) as Dictionary)
		var crel_ok := Chapter1BuildSystem.is_companion_relic_unlocked(cid_c, _state, _sandbox)
		var rel_line := ""
		if not crel_c.is_empty():
			rel_line = "\n专属传兵「%s」[%s]：%s" % [str(crel_c.get("name", "")), ("已佩" if crel_ok else "未启"), str(crel_c.get("effect_desc", ""))]
		ab_items.append([str(cmp["name"]), str(cmp["effect_desc"]) + rel_line + "\n解锁：" + str(cmp["unlock_desc"]), ok3, {"seal": "cast", "col": JADE}])
	for ms: Dictionary in Chapter1BuildSystem.MARTIAL_SLOTS:
		var ok4 := Chapter1BuildSystem.is_martial_slot_unlocked(str(ms["id"]), _state, _sandbox)
		ab_items.append(["剑式 · " + str(ms["label"]), str(ms["desc"]) + "\n解锁：" + str(ms["unlock_desc"]), ok4, {"seal": "scroll", "col": Color("#243f54")}])
	ab_items.append([
		"传承绝学 · 问天归真剑",
		"50真气 · 射程 3 格天剑十字轰落，直接震碎护体剑罡并打断蓄势！",
		_sandbox or bool(flags.get("wentian_sword_inherited", false)),
		{"seal": "sword", "col": Color("#8a3529")},
	])
	_add_card_grid(ab_items, 2)


func _populate_geography(flags: Dictionary) -> void:
	_add_header("一、二维山居与双城长卷行迹")
	var places := [
		["听雨廊（蜀山）", "弟子起居晨课与师父授业之处，可调天色晴雨与听雨清音。", true, {"tex": "res://assets/art/stroll_scenes/stroll_corridor.webp", "seal": "place", "col": JADE}],
		["蜀山山门", "同门汇聚与迎客之所，可遇唐小棠、顾云舟及余观涛师叔。", bool(flags.get("mountain_gate_visited", false)) or _sandbox, {"tex": "res://assets/art/stroll_scenes/stroll_pine_cliff.webp", "seal": "place", "col": JADE}],
		["后山剑坪与问天剑坛", "日常练剑、松院真人交锋与问天剑灵终局试炼所在。", not _state.is_empty() or _sandbox, {"tex": "res://assets/art/battlefield_cover/sword-court.webp", "seal": "place", "col": Color("#8a3529")}],
		["山下清溪集镇", "水墨长卷市井，设茶摊、药铺、书铺及东岸「远行舟渡」双城渡口。", bool(flags.get("town_visited", false)) or _sandbox, {"tex": "res://assets/art/battlefield_cover/stone-bridge.webp", "seal": "place", "col": Color("#386655")}],
		["成都城 · 锦官 54 坊市", "含南门万里桥街、五十四坊地理舆图、百零五位街坊及二十四段市井故事。", bool(flags.get("chengdu_visited", false)) or _sandbox, {"tex": "res://assets/art/stroll_scenes/stroll_market_street.webp", "seal": "place", "col": Color("#26434a")}],
		["杭州城 · 临安 54 处舆图", "含西湖十景、孤山、苏堤、涌金门、九溪虎跑及百位临安街坊见闻。", bool(flags.get("hangzhou_visited", false)) or _sandbox, {"tex": "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp", "seal": "place", "col": Color("#243f54")}],
	]
	var xc_status := "未启案：入成都点「城中偶遇」启程"
	if bool(flags.get("cross_city_seal_earned", false)):
		xc_status = "已破案获永久「双城合璧印」（攻+2 · 血+8 · 初真气+15）"
	elif bool(flags.get("cross_city_case_2_done", false)):
		xc_status = "进行中（2/3）：携杭州对印回函返成都万里桥结案"
	elif bool(flags.get("cross_city_case_1_done", false)):
		xc_status = "进行中（1/3）：已得成都蜀锦残角，赴杭州孤山对印"
	var xc_row := ["跨城悬案 · 《双城锦书案》", "贯通成都蜀锦古织坊、杭州孤山与万里桥的三步连环悬案。\n进度：" + xc_status, bool(flags.get("cross_city_seal_earned", false)) or _sandbox, {"seal": "charm", "col": Color("#b88e42")}]
	places.append(xc_row)

	var ch2_prog := Chapter2Director.load_progress()
	var ng_leg := Chapter1NgPlus.load_legacy()
	var tower_best := int(ng_leg.get("tower_best_floor", 0))
	var tower_clears := int(ng_leg.get("tower_clears", 0))
	var tower_oath_clears := int(ng_leg.get("tower_oath_clears", 0))
	var titles: Array[String] = Chapter2Director.earned_honor_titles(ch2_prog, ng_leg)
	var battles := [
		["松院真人交锋（江砚秋 2v2）", "青崖棍客 × 松门刀客，支持背袭破防与自由运镜。", bool(flags.get("courtyard_human_won", false)) or _sandbox, {"tex": "res://assets/art/battlefield_cover/pine-courtyard.webp", "seal": "battle", "col": JADE}],
		["成都 · 万里桥头夜雨护船", "锦江弓手放冷箭退步 + 火器机关师引信蓄势破招。", bool(flags.get("chengdu_escort_won", false)) or _sandbox, {"seal": "battle", "col": Color("#26434a")}],
		["杭州 · 断桥烟柳西湖试剑", "江南快剑客穿身突进 + 西湖琴剑客远距牵制。", bool(flags.get("hangzhou_trial_won", false)) or _sandbox, {"seal": "battle", "col": Color("#243f54")}],
		["问天剑坛 · 守坛剑灵玄霄", "二阶段万剑剑罡觉醒、北辰/南明共鸣剑石与问天归真剑。", bool(flags.get("wentian_boss_won", false)) or _sandbox, {"seal": "battle", "col": Color("#8a3529")}],
		["第二章 · 川蜀武林会", "对阵西川刀主陆沉舟与锦江神射手，破关解锁「断水斩浪刀」。", bool(ch2_prog.get("chengdu_won", false)) or bool(flags.get("ch2_chengdu_won", false)), {"seal": "battle", "col": Color("#8a3529")}],
		["第二章 · 听剑楼十招", "对阵听剑楼主谢清秋与西湖琴剑客，破关解锁「墨竹点穴扇」。", bool(ch2_prog.get("hangzhou_won", false)) or bool(flags.get("ch2_hangzhou_won", false)), {"seal": "battle", "col": Color("#243f54")}],
		["第二章 · 苍玄古剑坛", "共鸣剑石破除苍玄剑灵二阶段剑罡，解锁四线出蜀真结局。", bool(ch2_prog.get("altar_won", false)) or bool(flags.get("ch2_altar_won", false)), {"seal": "battle", "col": Color("#8a3529")}],
		["隐世切磋 · 余观涛试剑", "二周目 / 破关彩蛋，师叔余观涛亲考青松古剑真味。", bool(ch2_prog.get("guantao_won", false)) or bool(flags.get("ch2_guantao_won", false)), {"seal": "sword", "col": Color("#b88e42")}],
		["青城论剑塔 · 五层连战", "连破成都至苍玄古坛五层名宿，最高第 %d / 5 层 · 已登顶 %d 次 · 立约登顶 %d 次。" % [tower_best, tower_clears, tower_oath_clears], tower_best > 0, {"seal": "battle", "col": Color("#8a3529")}],
		["江湖名号录", "已立名号：" + (" · ".join(titles) if not titles.is_empty() else "初出蜀山·待立清名"), not titles.is_empty(), {"seal": "scroll", "col": Color("#b88e42")}],
	]
	_add_progress_strip("山川游历与战棋胜迹总览", places + battles, Color("#243f54"))
	_add_card_grid(places, 2)
	var ms_hdr := Label.new()
	ms_hdr.name = "CityMilestonesSection"
	ms_hdr.text = "二、成都与杭州双城探索里程碑（已解锁 %d / %d）" % [CityExplorationMilestones.unlocked_count(CityExplorationMilestones.load_progress()), CityExplorationMilestones.MILESTONES.size()]
	ms_hdr.add_theme_font_size_override("font_size", 18)
	ms_hdr.add_theme_color_override("font_color", INK)
	_body_vbox.add_child(ms_hdr)
	var ms_prog := CityExplorationMilestones.load_progress()
	var ms_unlocked: Dictionary = ms_prog.get("unlocked", {}) as Dictionary
	var ms_cards: Array = []
	for md: Dictionary in CityExplorationMilestones.MILESTONES:
		var mid := str(md.get("id", ""))
		var done_m := bool(ms_unlocked.get(mid, false))
		var city_cn := "成都" if str(md.get("city", "")) == "chengdu" else "杭州"
		ms_cards.append([
			"[%s] %s" % [city_cn, str(md.get("title", ""))],
			"条件：%s\n赏格：%s" % [str(md.get("req_text", "")), str(md.get("reward_text", ""))],
			done_m,
			{"seal": "place", "col": Color("#b88e42") if done_m else Color("#26434a")},
		])
	_add_card_grid(ms_cards, 2)
	_add_header("三、3D HD-2D 战棋印章与胜迹")
	_add_card_grid(battles, 2)


func _add_header(txt: String) -> void:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", INK)
	_body_vbox.add_child(l)


func _add_card_grid(entries: Array, cols: int) -> void:
	var vp := get_viewport_rect().size if is_inside_tree() else size
	var grid := GridContainer.new()
	grid.columns = 1 if (vp.x > 0.0 and vp.x < 720.0) else cols
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	_body_vbox.add_child(grid)

	for item: Array in entries:
		var title_t := str(item[0])
		var desc_t := str(item[1])
		var lit := bool(item[2])
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var st := StyleBoxFlat.new()
		st.bg_color = CARD_LIT if lit else CARD_BG
		st.border_color = JADE if lit else BORDER
		st.set_border_width_all(1)
		st.set_corner_radius_all(6)
		st.set_content_margin_all(10)
		panel.add_theme_stylebox_override("panel", st)
		grid.add_child(panel)

		var row_wrap := HBoxContainer.new()
		row_wrap.add_theme_constant_override("separation", 10)
		panel.add_child(row_wrap)

		var vs: Dictionary = (item[3] as Dictionary) if (item.size() > 3 and item[3] is Dictionary) else {"seal": "scroll", "col": JADE}
		row_wrap.add_child(VisualWidgets.make_thumb_badge(str(vs.get("tex", "")), str(vs.get("seal", "scroll")), vs.get("col", JADE) as Color, lit, 46))

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 4)
		row_wrap.add_child(vb)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		vb.add_child(row)
		var tl := Label.new()
		tl.text = title_t
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tl.add_theme_font_size_override("font_size", 17)
		tl.add_theme_color_override("font_color", JADE if lit else INK)
		row.add_child(tl)

		var badge_p := PanelContainer.new()
		badge_p.add_theme_stylebox_override("panel", VisualWidgets.make_panel_style(JADE if lit else Color("#ded2bc"), JADE if lit else BORDER, 4, 1, 3))
		var badge := Label.new()
		badge.text = "已见闻" if lit else "未涉足"
		badge.add_theme_font_size_override("font_size", 13)
		badge.add_theme_color_override("font_color", Color("#fff8e4") if lit else MUTED)
		badge_p.add_child(badge)
		row.add_child(badge_p)

		var dl := Label.new()
		dl.text = desc_t
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_size_override("font_size", 15)
		dl.add_theme_color_override("font_color", INK if lit else MUTED)
		vb.add_child(dl)


func _style_btn(btn: Button, primary: bool) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.86, 0.94, 0.90, 0.88) if primary else Color(0.97, 0.95, 0.91, 0.80)
	s.border_color = Color(0.38, 0.59, 0.51, 0.76) if primary else Color(0.58, 0.66, 0.62, 0.62)
	s.set_border_width_all(1)
	s.set_corner_radius_all(8)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 4
	s.content_margin_bottom = 4
	btn.add_theme_stylebox_override("normal", s)
	var h := s.duplicate() as StyleBoxFlat
	h.bg_color = Color(0.80, 0.91, 0.86, 0.95) if primary else Color(0.91, 0.96, 0.93, 0.90)
	btn.add_theme_stylebox_override("hover", h)
	btn.add_theme_stylebox_override("pressed", h)
	var fg := Color("#143d30") if primary else INK
	btn.add_theme_color_override("font_color", fg)
	btn.add_theme_color_override("font_hover_color", fg)
	btn.add_theme_color_override("font_pressed_color", fg)


func _populate_endings(flags: Dictionary) -> void:
	var ev := EndingGallery.evaluate_endings(_sandbox_safe_state(flags), _sandbox)
	var rows: Array = ev.get("endings", []) as Array
	var un_n := int(ev.get("unlocked_count", 0))
	_body_vbox.add_child(VisualWidgets.CollectionProgressBar.new("江湖结局画卷收录进度", un_n, rows.size(), Color("#9a3529")))

	var vp := get_viewport_rect().size if is_inside_tree() else size
	var grid := GridContainer.new()
	grid.columns = 1 if (vp.x > 0.0 and vp.x < 820.0) else 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_body_vbox.add_child(grid)

	for row_d: Dictionary in rows:
		var eid := str(row_d.get("id", ""))
		var unlocked := bool(row_d.get("unlocked", false))
		var card := PanelContainer.new()
		card.name = "CodexEndingCard_" + eid
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var st := StyleBoxFlat.new()
		st.bg_color = CARD_LIT if unlocked else CARD_BG
		st.border_color = Color("#c69a47") if unlocked else BORDER
		st.set_border_width_all(2 if unlocked else 1)
		st.set_corner_radius_all(7)
		st.set_content_margin_all(10)
		card.add_theme_stylebox_override("panel", st)
		grid.add_child(card)

		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		card.add_child(hbox)

		var thumb_frame := PanelContainer.new()
		thumb_frame.custom_minimum_size = Vector2(160, 90)
		thumb_frame.clip_contents = true
		var t_st := StyleBoxFlat.new()
		t_st.bg_color = Color("#241b13")
		t_st.border_color = Color("#c69a47")
		t_st.set_border_width_all(1)
		t_st.set_corner_radius_all(4)
		thumb_frame.add_theme_stylebox_override("panel", t_st)
		hbox.add_child(thumb_frame)

		var holder := Control.new()
		holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		thumb_frame.add_child(holder)

		var tex_r := TextureRect.new()
		tex_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tex_r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tex_r.texture = load(EndingGallery.cg_path_for(eid)) as Texture2D
		holder.add_child(tex_r)

		if not unlocked:
			var lock_veil := ColorRect.new()
			lock_veil.color = Color(0.14, 0.11, 0.08, 0.56)
			lock_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			holder.add_child(lock_veil)

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 4)
		hbox.add_child(vb)

		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 6)
		vb.add_child(top_r)

		var tl := Label.new()
		tl.text = "【%s】%s" % [str(row_d.get("seal", "蜀山")), str(row_d.get("title", ""))]
		tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tl.add_theme_font_size_override("font_size", 16)
		tl.add_theme_color_override("font_color", JADE if unlocked else INK)
		top_r.add_child(tl)

		var insp_btn := Button.new()
		insp_btn.name = "CodexInspectCgBtn_" + eid
		insp_btn.text = "大图细赏"
		insp_btn.custom_minimum_size = Vector2(78, 28)
		_style_btn(insp_btn, unlocked)
		var captured_row := row_d.duplicate(true)
		insp_btn.pressed.connect(func() -> void: _open_cg_lightbox(captured_row))
		top_r.add_child(insp_btn)

		var sub_txt := "%s\n%s" % [str(row_d.get("poem", "")), str(row_d.get("epilogue", ""))] if unlocked else ("未解锁条件：" + str(row_d.get("req_desc", "")))
		var dl := Label.new()
		dl.text = sub_txt
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.add_theme_font_size_override("font_size", 14)
		dl.add_theme_color_override("font_color", INK if unlocked else MUTED)
		vb.add_child(dl)


func _sandbox_safe_state(flags: Dictionary) -> Dictionary:
	if _sandbox or _state.is_empty():
		return {"flags": flags, "stats": {}}
	return _state


func _open_cg_lightbox(row_d: Dictionary) -> void:
	_close_cg_lightbox()
	var lb := PanelContainer.new()
	lb.name = "CodexCgLightbox"
	lb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lb.mouse_filter = Control.MOUSE_FILTER_STOP
	lb.z_index = 65
	var bd := StyleBoxFlat.new()
	bd.bg_color = Color(0.14, 0.16, 0.15, 0.56)
	lb.add_theme_stylebox_override("panel", bd)
	add_child(lb)
	_lightbox = lb

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lb.add_child(center)

	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", WuxiaUiPolish.scroll_panel_style(PAPER, Color("#c49746"), 12, 1, 18, true))
	center.add_child(frame)

	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 10)
	frame.add_child(fv)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	fv.add_child(hdr)

	var unlocked := bool(row_d.get("unlocked", false))
	var tl := Label.new()
	tl.text = "结局画卷 · 【%s】%s%s" % [str(row_d.get("seal", "蜀山")), str(row_d.get("title", "")), ("" if unlocked else "（未解锁预览）")]
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.add_theme_font_size_override("font_size", 20)
	tl.add_theme_color_override("font_color", INK)
	hdr.add_child(tl)

	var cb := Button.new()
	cb.name = "CodexCloseLightboxBtn"
	cb.text = "合上大图 [Esc]"
	cb.custom_minimum_size = Vector2(126, 32)
	_style_btn(cb, true)
	cb.pressed.connect(_close_cg_lightbox)
	hdr.add_child(cb)

	var art_box := PanelContainer.new()
	var vp := get_viewport_rect().size if is_inside_tree() else Vector2(1440.0, 900.0)
	var aw := minf(760.0, maxf(300.0, vp.x - 80.0))
	var ah := aw * 9.0 / 16.0
	art_box.custom_minimum_size = Vector2(aw, ah)
	art_box.clip_contents = true
	art_box.add_theme_stylebox_override("panel", VisualWidgets.make_panel_style(Color("#241b13"), Color("#c69a47"), 6, 2, 2))
	fv.add_child(art_box)

	var art := TextureRect.new()
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.texture = load(EndingGallery.cg_path_for(str(row_d.get("id", "")))) as Texture2D
	art_box.add_child(art)

	var cap := Label.new()
	cap.text = "%s\n%s" % [str(row_d.get("poem", "")), str(row_d.get("epilogue", "")) if unlocked else ("解锁条件：" + str(row_d.get("req_desc", "")))]
	cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cap.add_theme_font_size_override("font_size", 16)
	cap.add_theme_color_override("font_color", INK)
	fv.add_child(cap)


func _close_cg_lightbox() -> void:
	if is_instance_valid(_lightbox):
		remove_child(_lightbox)
		_lightbox.queue_free()
	_lightbox = null


func _populate_seasons(flags: Dictionary) -> void:
	var st_use := _sandbox_safe_state(flags)
	var chron := MonthDirector.build_year_chronicle(st_use)
	var bond_entries: Array = []
	for yb: Dictionary in MonthDirector.YEAR_COMPANION_BONDS:
		var done_b := bool(flags.get(str(yb.get("flag", "")), false)) or _sandbox
		var spk := str(yb.get("speaker", "同门"))
		var b_badge := str(yb.get("badge", "四季心事"))
		var b_title := str(yb.get("title", ""))
		var b_line := str(yb.get("line", "")) if done_b else "于一年养成对应季节中造访同门即可开启这段四季往事。"
		bond_entries.append([
			"%s · %s" % [spk, b_title],
			"%s\n%s" % [b_badge, b_line],
			done_b,
			{"seal": "scroll", "col": JADE if done_b else BORDER},
		])
	_add_progress_strip("同门四季情义纪事", bond_entries, JADE)
	_add_header("一、蜀山一年 · 四时风物纪事")
	var s_cards: Array = []
	for sc: Dictionary in (chron.get("seasons", []) as Array):
		var ev_n := int(sc.get("events_done", 0))
		s_cards.append([
			str(sc.get("name", "")),
			"已历节气大事：%d 幕\n%s" % [ev_n, str(sc.get("summary", "山中静修待启"))],
			ev_n > 0 or _sandbox,
			{"seal": "place", "col": Color("#b88e42") if ev_n > 0 else JADE},
		])
	_add_card_grid(s_cards, 2)
	_add_header("二、同门四季情义回忆（共 12 幕）")
	_add_card_grid(bond_entries, 3)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode in [KEY_ESCAPE, KEY_J]:
			accept_event()
			if is_instance_valid(_lightbox):
				_close_cg_lightbox()
			else:
				closed.emit()
		elif ke.keycode in [KEY_TAB, KEY_E, KEY_Q]:
			if is_instance_valid(_lightbox):
				return
			var order := ["cast", "arsenal", "geography", "endings", "seasons"]
			var cur_i := maxi(0, order.find(_active_tab))
			var step := -1 if (ke.keycode == KEY_Q or (ke.keycode == KEY_TAB and ke.shift_pressed)) else 1
			select_tab(order[(cur_i + step + order.size()) % order.size()])
			accept_event()
