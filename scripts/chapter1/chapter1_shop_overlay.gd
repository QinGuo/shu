extends PanelContainer

## 双城「行商铺面」宋纸浮层：用钱文买下药散续备、剑穗、剑谱残卷与赠礼。
## 正篇读写会话 state（flags + stats.silver），自由试炼读写 Chapter1BuildSystem 沙盒。

signal purchased(item_id: String, message: String)
signal street_duel_requested(spar_id: String)
signal city_curio_event_requested(city_id: String)
signal city_storyteller_requested(city_id: String)
signal city_bounty_requested(city_id: String)
signal closed

const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const StrollEncounters := preload("res://scripts/chapter1/xiake_stroll_encounters.gd")
const SHOPS_PATH := "res://games/shu_chapter1/shops.json"

const SHUSHAN_TOD_CURIOS: Dictionary = {
	"morning": {"id": "curio_morning_tea", "shop": "晨雾好物摊", "name": "晨露银芽（晨雾限定）", "price": 45, "flag": "curio_morning_tea_bought", "stat": "mood", "stat_gain": 15, "effect": "每回合自然回气 +4 · 心情 +15"},
	"noon": {"id": "curio_noon_whetstone", "shop": "晴午铁艺摊", "name": "青城磨锋石（晴午限定）", "price": 65, "flag": "curio_noon_whetstone_bought", "stat": "sword", "stat_gain": 2, "effect": "全剑招攻击永久 +1 · 剑术 +2"},
	"dusk": {"id": "curio_dusk_talisman", "shop": "暮灯好物摊", "name": "星灯剑佩（暮夜限定）", "price": 60, "flag": "curio_dusk_talisman_bought", "stat": "understanding", "stat_gain": 2, "effect": "侧背袭伤害 +10% · 入阵初真气 +10"},
	"night": {"id": "curio_dusk_talisman", "shop": "星夜好物摊", "name": "星灯剑佩（暮夜限定）", "price": 60, "flag": "curio_dusk_talisman_bought", "stat": "understanding", "stat_gain": 2, "effect": "侧背袭伤害 +10% · 入阵初真气 +10"},
}

const INK := Color("#1e2521")
const MUTED := Color("#546058")
const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const CARD := Color(0.98, 0.96, 0.92, 0.78)
const JADE := Color("#1d5a48")
const CRIMSON := Color("#943023")

var city_id := "chengdu"
var _session: RefCounted
var _free := false
var _list: VBoxContainer
var _balance_lbl: Label
var _feedback_lbl: Label
var _card: PanelContainer


func _init() -> void:
	name = "Chapter1ShopOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 56
	var bd := StyleBoxFlat.new()
	bd.bg_color = Color(0.16, 0.19, 0.17, 0.36)
	add_theme_stylebox_override("panel", bd)


static func shop_data() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SHOPS_PATH))
	return parsed as Dictionary if parsed is Dictionary else {}


static func _flags_of(session_ref: RefCounted, free_practice: bool) -> Dictionary:
	if free_practice or session_ref == null:
		return BuildSystem.get_sandbox_flags()
	var st: Variant = session_ref.get("state")
	return (st as Dictionary).get("flags", {}) if st is Dictionary else BuildSystem.get_sandbox_flags()


static func _state_of(session_ref: RefCounted, free_practice: bool) -> Dictionary:
	if free_practice or session_ref == null:
		return {}
	var st: Variant = session_ref.get("state")
	return st as Dictionary if st is Dictionary else {}


static func find_item(item_id: String) -> Dictionary:
	var data := shop_data()
	for cid: Variant in data.keys():
		for it: Variant in (data[cid] as Dictionary).get("items", []):
			if str((it as Dictionary).get("id", "")) == item_id:
				return it as Dictionary
	return {}


static func buy(item_id: String, session_ref: RefCounted, free_practice: bool) -> Dictionary:
	var it := find_item(item_id)
	if it.is_empty():
		return {"ok": false, "message": "没有这件货。"}
	var flags := _flags_of(session_ref, free_practice)
	var state := _state_of(session_ref, free_practice)
	if bool(flags.get(str(it["flag"]), false)):
		return {"ok": false, "message": "「%s」已经买过了。" % str(it["name"])}
	var price := int(it.get("price", 0))
	var silver := BuildSystem.get_stat(state, "silver", free_practice)
	if silver < price:
		return {"ok": false, "message": "钱文不够（需 %d 文，身上 %d 文）。" % [price, silver]}
	BuildSystem.add_stat(state, "silver", -price, free_practice)
	flags[str(it["flag"])] = true
	if it.has("gift_flag"):
		flags[str(it["gift_flag"])] = true
	return {"ok": true, "message": "买得「%s」！%s" % [str(it["name"]), str(it.get("effect", ""))]}


static func sell_craft(kind: String, session_ref: RefCounted, free_practice: bool) -> Dictionary:
	var flags := _flags_of(session_ref, free_practice)
	var state := _state_of(session_ref, free_practice)
	match kind:
		"carp":
			if not bool(flags.get("craft_carp_owned", false)):
				return {"ok": false, "message": "行囊中暂无青溪金鲤可售。"}
			flags["craft_carp_owned"] = false
			BuildSystem.add_stat(state, "silver", 70, free_practice)
			return {"ok": true, "message": "将「青溪金鲤」售给茶市酒家，获 70 钱文！"}
		"tea":
			if not bool(flags.get("craft_tea_gift_owned", false)):
				return {"ok": false, "message": "行囊中暂无蜀山手焙茶可售。"}
			flags["craft_tea_gift_owned"] = false
			BuildSystem.add_stat(state, "silver", 50, free_practice)
			return {"ok": true, "message": "将「蜀山手焙茶」售给竹溪茶肆，获 50 钱文！"}
	return {"ok": false, "message": "未知货品。"}


static func active_tod_curio(session_ref: RefCounted, free_practice: bool) -> Dictionary:
	var state := _state_of(session_ref, free_practice)
	var tod_id := StrollEncounters.active_tod_id(state, free_practice)
	var curio := (SHUSHAN_TOD_CURIOS.get(tod_id, SHUSHAN_TOD_CURIOS["morning"]) as Dictionary).duplicate(true)
	curio["tod_id"] = tod_id
	curio["tod_tag"] = str(StrollEncounters.tod_meta_for(tod_id).get("tag", ""))
	return curio


static func buy_tod_curio(session_ref: RefCounted, free_practice: bool) -> Dictionary:
	var it := active_tod_curio(session_ref, free_practice)
	var flags := _flags_of(session_ref, free_practice)
	var state := _state_of(session_ref, free_practice)
	if bool(flags.get(str(it["flag"]), false)):
		return {"ok": false, "message": "「%s」已经买下了。" % str(it["name"])}
	var price := int(it.get("price", 0))
	var silver := BuildSystem.get_stat(state, "silver", free_practice)
	if silver < price:
		return {"ok": false, "message": "钱文不够（需 %d 文，身上 %d 文）。" % [price, silver]}
	BuildSystem.add_stat(state, "silver", -price, free_practice)
	flags[str(it["flag"])] = true
	var stat_k := str(it.get("stat", ""))
	var stat_g := int(it.get("stat_gain", 0))
	if not stat_k.is_empty() and stat_g != 0:
		BuildSystem.add_stat(state, stat_k, stat_g, free_practice)
	return {"ok": true, "message": "收得时辰好物「%s」！%s" % [str(it["name"]), str(it.get("effect", ""))]}


func open(p_city: String, session_ref: RefCounted, free_practice: bool, theme_res: Theme = null) -> void:
	city_id = p_city
	_session = session_ref
	_free = free_practice
	if theme_res != null:
		theme = theme_res
	_build()


func _build() -> void:
	for c: Node in get_children():
		c.queue_free()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.name = "ShopCard"
	_card = card
	card.custom_minimum_size = Vector2(780, 540)
	if not resized.is_connected(_apply_responsive_card):
		resized.connect(_apply_responsive_card)
	var cs := StyleBoxFlat.new()
	cs.bg_color = PAPER
	cs.border_color = Color("#8b754f")
	cs.set_border_width_all(2)
	cs.set_corner_radius_all(9)
	cs.set_content_margin_all(22)
	card.add_theme_stylebox_override("panel", cs)
	center.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)
	var hdr := HBoxContainer.new()
	v.add_child(hdr)
	var data: Dictionary = shop_data().get(city_id, {})
	var t := _lbl(str(data.get("title", "行商铺面")), 26, INK)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(t)
	_balance_lbl = _lbl("", 19, Color("#8a6a24"))
	_balance_lbl.name = "ShopBalanceLabel"
	hdr.add_child(_balance_lbl)
	if city_id in ["shushan_market", "shushan_fair"]:
		var sw_btn := Button.new()
		sw_btn.name = "ShopSwitchStallButton"
		sw_btn.text = "切至云游宝铺" if city_id == "shushan_market" else "切至山脚茶市"
		sw_btn.custom_minimum_size = Vector2(124, 36)
		sw_btn.pressed.connect(func() -> void:
			city_id = "shushan_fair" if city_id == "shushan_market" else "shushan_market"
			_build()
		)
		hdr.add_child(sw_btn)
	var close := Button.new()
	close.name = "CloseShopButton"
	close.text = "合上 [Esc]"
	close.custom_minimum_size = Vector2(110, 36)
	close.pressed.connect(func() -> void: closed.emit())
	hdr.add_child(close)
	var shop_scroll := ScrollContainer.new()
	shop_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shop_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(shop_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	shop_scroll.add_child(_list)
	_feedback_lbl = _lbl("钱文可在宝匣、技艺与城中试剑中得来。", 16, JADE)
	_feedback_lbl.name = "ShopFeedback"
	_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(_feedback_lbl)
	_populate()
	call_deferred("_apply_responsive_card")


func _apply_responsive_card() -> void:
	if not is_instance_valid(_card):
		return
	var vp := size if (size.x > 0.0 and size.y > 0.0) else (get_viewport_rect().size if is_inside_tree() else Vector2.ZERO)
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	_card.custom_minimum_size = Vector2(minf(780.0, vp.x - 40.0), minf(540.0, vp.y - 40.0))


func _lbl(tx: String, fs: int, c: Color) -> Label:
	var l := Label.new()
	l.text = tx
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", c)
	return l


func _populate() -> void:
	for c: Node in _list.get_children():
		c.queue_free()
	var flags := _flags_of(_session, _free)
	var silver := BuildSystem.get_stat(_state_of(_session, _free), "silver", _free)
	_balance_lbl.text = "身上钱文 %d 文  " % silver
	var data: Dictionary = shop_data().get(city_id, {})
	for it_v: Variant in data.get("items", []):
		var it: Dictionary = it_v
		var row := PanelContainer.new()
		var rs := StyleBoxFlat.new()
		rs.bg_color = CARD
		rs.border_color = Color("#a89370")
		rs.set_border_width_all(1)
		rs.set_corner_radius_all(6)
		rs.set_content_margin_all(10)
		row.add_theme_stylebox_override("panel", rs)
		_list.add_child(row)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		row.add_child(h)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(info)
		info.add_child(_lbl("%s · %s" % [str(it.get("shop", "")), str(it.get("name", ""))], 19, INK))
		info.add_child(_lbl(str(it.get("effect", "")), 15, MUTED))
		var owned := bool(flags.get(str(it["flag"]), false))
		var price := int(it.get("price", 0))
		var b := Button.new()
		b.name = "ShopBuy_" + str(it["id"])
		b.custom_minimum_size = Vector2(130, 40)
		b.text = "已买" if owned else "%d 文 · 买下" % price
		b.disabled = owned or silver < price
		var iid := str(it["id"])
		b.pressed.connect(func() -> void:
			var res := buy(iid, _session, _free)
			_feedback_lbl.text = str(res.get("message", ""))
			_feedback_lbl.add_theme_color_override("font_color", JADE if bool(res.get("ok", false)) else CRIMSON)
			if bool(res.get("ok", false)):
				purchased.emit(iid, str(res.get("message", "")))
			_populate()
		)
		h.add_child(b)
	if city_id in ["shushan_market", "shushan_fair"] and (bool(flags.get("craft_carp_owned", false)) or bool(flags.get("craft_tea_gift_owned", false))):
		var sell_card := PanelContainer.new()
		sell_card.name = "ShushanCraftSellCard"
		var ss := StyleBoxFlat.new()
		ss.bg_color = Color("#e8efe6")
		ss.border_color = Color("#b89548")
		ss.set_border_width_all(1)
		ss.set_corner_radius_all(6)
		ss.set_content_margin_all(10)
		sell_card.add_theme_stylebox_override("panel", ss)
		_list.add_child(sell_card)
		var sv := HBoxContainer.new()
		sv.add_theme_constant_override("separation", 10)
		sell_card.add_child(sv)
		var sl := _lbl("市集收货 · 售出技艺手艺所得：", 16, INK)
		sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sv.add_child(sl)
		for sp: Array in [
			["carp", "craft_carp_owned", "卖青溪金鲤 +70文", "SellCraftCarpButton"],
			["tea", "craft_tea_gift_owned", "卖蜀山手焙茶 +50文", "SellCraftTeaButton"],
		]:
			if bool(flags.get(str(sp[1]), false)):
				var sb := Button.new()
				sb.name = str(sp[3])
				sb.text = str(sp[2])
				sb.custom_minimum_size = Vector2(150, 36)
				var sk := str(sp[0])
				sb.pressed.connect(func() -> void:
					var res := sell_craft(sk, _session, _free)
					_feedback_lbl.text = str(res.get("message", ""))
					_feedback_lbl.add_theme_color_override("font_color", JADE if bool(res.get("ok", false)) else CRIMSON)
					if bool(res.get("ok", false)):
						purchased.emit("sell_" + sk, str(res.get("message", "")))
					_populate()
				)
				sv.add_child(sb)
	if city_id == "shushan_market":
		var curio := active_tod_curio(_session, _free)
		var c_owned := bool(flags.get(str(curio["flag"]), false))
		var c_price := int(curio.get("price", 50))
		var c_card := PanelContainer.new()
		c_card.name = "ShushanTodCurioCard"
		var cs_tod := StyleBoxFlat.new()
		cs_tod.bg_color = Color("#f6ebd2")
		cs_tod.border_color = Color("#c89b42")
		cs_tod.set_border_width_all(2)
		cs_tod.set_corner_radius_all(6)
		cs_tod.set_content_margin_all(10)
		c_card.add_theme_stylebox_override("panel", cs_tod)
		_list.add_child(c_card)
		var ch := HBoxContainer.new()
		ch.add_theme_constant_override("separation", 10)
		c_card.add_child(ch)
		var cinfo := VBoxContainer.new()
		cinfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ch.add_child(cinfo)
		cinfo.add_child(_lbl("【%s限时好物】%s · %s" % [str(curio.get("tod_tag", "")), str(curio.get("shop", "")), str(curio.get("name", ""))], 18, CRIMSON))
		cinfo.add_child(_lbl(str(curio.get("effect", "")) + "（使用「候时切换」可刷不同货摊）", 14, MUTED))
		var cb := Button.new()
		cb.name = "ShopBuyTodCurioButton"
		cb.custom_minimum_size = Vector2(130, 40)
		cb.text = "已买" if c_owned else "%d 文 · 收下" % c_price
		cb.disabled = c_owned or silver < c_price
		cb.pressed.connect(func() -> void:
			var res := buy_tod_curio(_session, _free)
			_feedback_lbl.text = str(res.get("message", ""))
			_feedback_lbl.add_theme_color_override("font_color", JADE if bool(res.get("ok", false)) else CRIMSON)
			if bool(res.get("ok", false)):
				purchased.emit(str(curio["id"]), str(res.get("message", "")))
			_populate()
		)
		ch.add_child(cb)

	# 名匠淬锋 · 兵刃铭文
	var forge_inscs: Array[Dictionary] = []
	for insc: Dictionary in BuildSystem.WEAPON_INSCRIPTIONS:
		if city_id in ["shushan_market", "shushan_fair"] or str(insc.get("city", "")) == city_id:
			forge_inscs.append(insc)
	if not forge_inscs.is_empty():
		var forge_sec := VBoxContainer.new()
		forge_sec.name = "ShopForgeSection"
		forge_sec.add_theme_constant_override("separation", 6)
		_list.add_child(forge_sec)
		forge_sec.add_child(_lbl("◆ 名匠炼锋 · 兵刃剑印（炼成后可于剑心行囊随时切换）", 17, Color("#74281f")))
		var cur_insc := BuildSystem.active_inscription_id(flags)
		for insc: Dictionary in forge_inscs:
			var iid := str(insc.get("id", ""))
			var f_unlocked := BuildSystem.is_inscription_unlocked(iid, flags, _free)
			var f_active := (cur_insc == iid and f_unlocked)
			var f_price := int(insc.get("price", 60))
			var f_card := PanelContainer.new()
			var fs_b := StyleBoxFlat.new()
			fs_b.bg_color = Color("#e8f2eb") if f_active else Color("#efe5d0")
			fs_b.border_color = JADE if f_unlocked else Color("#b89242")
			fs_b.set_border_width_all(1)
			fs_b.set_corner_radius_all(6)
			fs_b.set_content_margin_all(10)
			f_card.add_theme_stylebox_override("panel", fs_b)
			forge_sec.add_child(f_card)
			var fh := HBoxContainer.new()
			fh.add_theme_constant_override("separation", 10)
			f_card.add_child(fh)
			var finfo := VBoxContainer.new()
			finfo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fh.add_child(finfo)
			finfo.add_child(_lbl("%s · 「%s」" % [str(insc.get("city_name", "")), str(insc.get("name", ""))], 18, INK))
			finfo.add_child(_lbl(str(insc.get("effect_desc", "")), 15, MUTED))
			var fb := Button.new()
			fb.name = "ForgeInscBtn_" + iid
			fb.custom_minimum_size = Vector2(138, 38)
			fb.text = "★ 已刻剑印" if f_active else ("佩此印" if f_unlocked else "炼锋 %d 文" % f_price)
			fb.disabled = (not f_unlocked and silver < f_price) or f_active
			fb.pressed.connect(func() -> void:
				var st_f := _state_of(_session, _free)
				var res := BuildSystem.equip_inscription(iid, st_f, _free) if f_unlocked else BuildSystem.forge_inscription(iid, st_f, _free)
				_feedback_lbl.text = str(res.get("message", ""))
				_feedback_lbl.add_theme_color_override("font_color", JADE if bool(res.get("ok", false)) else CRIMSON)
				if bool(res.get("ok", false)):
					purchased.emit(iid, str(res.get("message", "")))
				_populate()
			)
			fh.add_child(fb)

	# 城中比武台与江湖见闻
	if city_id in ["chengdu", "hangzhou"]:
		var ch_sec := PanelContainer.new()
		ch_sec.name = "ShopCityChallengeSection"
		var ch_s := StyleBoxFlat.new()
		ch_s.bg_color = Color("#f4e8d4")
		ch_s.border_color = CRIMSON
		ch_s.set_border_width_all(1)
		ch_s.set_corner_radius_all(6)
		ch_s.set_content_margin_all(10)
		ch_sec.add_theme_stylebox_override("panel", ch_s)
		_list.add_child(ch_sec)
		var ch_v := VBoxContainer.new()
		ch_v.add_theme_constant_override("separation", 6)
		ch_sec.add_child(ch_v)
		ch_v.add_child(_lbl("◆ 城中比武台与江湖见闻", 17, CRIMSON))
		var ch_row := HBoxContainer.new()
		ch_row.add_theme_constant_override("separation", 10)
		ch_v.add_child(ch_row)
		var spar_id := "spar_chengdu_teahouse" if city_id == "chengdu" else "spar_hangzhou_gushan"
		var duel_won := bool(flags.get(spar_id + "_won", false))
		var db := Button.new()
		db.name = "CityStreetDuelBtn_" + city_id
		db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		db.custom_minimum_size.y = 38
		db.text = ("★ 再战 · 锦官茶坊快刀台" if duel_won else "★ 登台比武 · 锦官茶坊快刀台") if city_id == "chengdu" else ("★ 再战 · 西湖孤山琴剑台" if duel_won else "★ 登台比武 · 西湖孤山琴剑台")
		db.pressed.connect(func() -> void: street_duel_requested.emit(spar_id))
		ch_row.add_child(db)
		var curio_done := bool(flags.get("city_curio_%s_done" % city_id, false)) or bool(BuildSystem.get_sandbox_flags().get("city_curio_%s_done" % city_id, false))
		var eb := Button.new()
		eb.name = "CityCurioEventBtn_" + city_id
		eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		eb.custom_minimum_size.y = 38
		eb.text = ("◆ 重温 · 成都万里桥铁坊见闻" if curio_done else "◆ 城中见闻演剧 · 探访万里桥铁坊") if city_id == "chengdu" else ("◆ 重温 · 杭州断桥茶肆见闻" if curio_done else "◆ 城中见闻演剧 · 探访断桥茶肆")
		eb.pressed.connect(func() -> void: city_curio_event_requested.emit(city_id))
		ch_row.add_child(eb)

		var sb_flags := BuildSystem.get_sandbox_flags()
		var ch_row2 := HBoxContainer.new()
		ch_row2.add_theme_constant_override("separation", 10)
		ch_v.add_child(ch_row2)

		var story_done := bool(sb_flags.get("city_storyteller_%s_done" % city_id, false))
		var stb := Button.new()
		stb.name = "CityStorytellerBtn_" + city_id
		stb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stb.custom_minimum_size.y = 38
		stb.text = (("◆ 茶肆说书 · 评书《蜀山剑侠前传》" if city_id == "chengdu" else "◆ 临安评话 · 《西湖秋水剑》") + (" [已听]" if story_done else ""))
		stb.pressed.connect(func() -> void: city_storyteller_requested.emit(city_id))
		ch_row2.add_child(stb)

		var bounty_spar_id := "spar_chengdu_bounty" if city_id == "chengdu" else "spar_hangzhou_bounty"
		var bounty_won := bool(sb_flags.get(bounty_spar_id + "_won", false)) or bool(flags.get(bounty_spar_id + "_won", false))
		var bb := Button.new()
		bb.name = "CityBountyBtn_" + city_id
		bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bb.custom_minimum_size.y = 38
		bb.text = (("★ 成都悬赏 · 万里桥护商试阵" if city_id == "chengdu" else "★ 杭州悬赏 · 白石栏守湖清场") + (" [已胜]" if bounty_won else ""))
		bb.pressed.connect(func() -> void: city_bounty_requested.emit(city_id))
		ch_row2.add_child(bb)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		accept_event()
		closed.emit()
