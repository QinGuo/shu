extends PanelContainer
class_name Chapter1SaveOverlay

## 2D 宋韵宣纸「存档簿」三槽位管理与跨端存档码导入/导出面板：
##  - 卷一 / 卷二 / 卷三 独立本机持久化存档槽（支持存入、读取、清空）
##  - 确定性校验「SHU1:」存档码：Zlib 压缩 + 校对码检验，并经由 Chapter1Session.restore 实测验真

signal snapshot_restored(snapshot: Dictionary, label: String)
signal closed()

const Chapter1SessionScript := preload("res://scripts/chapter1/chapter1_session.gd")
const MonthDirector := preload("res://scripts/chapter1/xiake_month_director.gd")
const JourneyDirector := preload("res://scripts/chapter1/chapter1_full_journey_director.gd")
const SliceDirector := preload("res://scripts/chapter1/chapter1_slice_director.gd")
const NARROW_WIDTH := 840.0
const WestLakeTenViewsDirector := preload("res://scripts/chapter1/westlake_ten_views_director.gd")
const ChengduBashuViewsDirector := preload("res://scripts/chapter1/chengdu_bashu_views_director.gd")

const INK := Color("#1e2521")
const MUTED := Color("#546058")
const PAPER := Color(0.97, 0.95, 0.91, 0.92)
const CARD_BG := Color(0.98, 0.96, 0.92, 0.78)
const CARD_EMPTY := Color(0.93, 0.92, 0.89, 0.58)
const BORDER := Color(0.60, 0.67, 0.63, 0.62)
const JADE := Color("#1d5a48")
const JADE_LIGHT := Color("#2a755f")
const CRIMSON := Color("#943023")

const SLOT_TITLES := [
	"卷一 · 听雨初程",
	"卷二 · 江湖行旅",
	"卷三 · 问天剑心",
]

var save_slots_dir: String = "user://shu_chapter1_slots"

var _session: RefCounted
var _pack: Dictionary = {}
var _feedback_text: String = "可将当前正篇进度存入任一卷宗（已开启浏览器双重防丢备份），或生成「SHU1:」存档码跨设备接续。"

var _slots_vbox: VBoxContainer
var _code_input: LineEdit
var _feedback_lbl: Label
var _card_panel: PanelContainer
var _narrow := false
var last_restored_chronicles: Dictionary = {}
var has_restored_chronicles: bool = false


static func export_dual_city_bundle(session_ref: RefCounted = null) -> Dictionary:
	var out := {
		"hangzhou": WestLakeTenViewsDirector.export_bundle(),
		"chengdu": ChengduBashuViewsDirector.export_bundle(),
	}
	if session_ref != null and session_ref.has_method("export_narrative_bundle"):
		out["narrative"] = session_ref.call("export_narrative_bundle")
	return out


static func apply_dual_city_bundle(bundle: Dictionary) -> void:
	var hz: Dictionary = bundle.get("hangzhou", {}) as Dictionary if bundle.get("hangzhou") is Dictionary else {}
	var cd: Dictionary = bundle.get("chengdu", {}) as Dictionary if bundle.get("chengdu") is Dictionary else {}
	WestLakeTenViewsDirector.import_bundle(hz)
	ChengduBashuViewsDirector.import_bundle(cd)


static func reset_dual_city_progress() -> void:
	WestLakeTenViewsDirector.reset_progress()
	ChengduBashuViewsDirector.reset_progress()


static func _chronicle_counts_from_bundle(bundle: Dictionary) -> Dictionary:
	var cd: Dictionary = bundle.get("chengdu", {}) as Dictionary if bundle.get("chengdu") is Dictionary else {}
	var cd_q: Dictionary = cd.get("quests", {}) as Dictionary if cd.get("quests") is Dictionary else {}
	var cd_v: Dictionary = cd.get("views", {}) as Dictionary if cd.get("views") is Dictionary else {}
	var cd_mb: Dictionary = cd_q.get("main_battles", {}) as Dictionary if cd_q.get("main_battles") is Dictionary else {}
	var cd_vb: Dictionary = cd_v.get("battles", {}) as Dictionary if cd_v.get("battles") is Dictionary else {}
	var hz: Dictionary = bundle.get("hangzhou", {}) as Dictionary if bundle.get("hangzhou") is Dictionary else {}
	var hz_q: Dictionary = hz.get("quests", {}) as Dictionary if hz.get("quests") is Dictionary else {}
	var hz_v: Dictionary = hz.get("views", {}) as Dictionary if hz.get("views") is Dictionary else {}
	var hz_mb: Dictionary = hz_q.get("main_battles", {}) as Dictionary if hz_q.get("main_battles") is Dictionary else {}
	var hz_vb: Dictionary = hz_v.get("battles", {}) as Dictionary if hz_v.get("battles") is Dictionary else {}
	return {
		"cd_main": cd_mb.size(),
		"cd_views": cd_vb.size(),
		"hz_main": hz_mb.size(),
		"hz_views": hz_vb.size(),
	}


func _init() -> void:
	name = "Chapter1SaveOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1370
	var backdrop := StyleBoxFlat.new()
	backdrop.bg_color = Color(0.16, 0.19, 0.17, 0.36)
	add_theme_stylebox_override("panel", backdrop)


func open_with_context(session_ref: RefCounted, pack_dict: Dictionary, slots_dir: String = "user://shu_chapter1_slots", theme_res: Theme = null) -> void:
	_session = session_ref
	_pack = pack_dict
	if not slots_dir.is_empty():
		save_slots_dir = slots_dir
	if theme_res != null:
		theme = theme_res
	_ensure_slots_dir()
	if is_inside_tree() and get_viewport() != null and not get_viewport().size_changed.is_connected(_sync_card_size):
		get_viewport().size_changed.connect(_sync_card_size)
	_rebuild_ui()


func _sync_card_size() -> void:
	if not is_instance_valid(_card_panel) or not is_inside_tree() or get_viewport() == null:
		return
	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	if _narrow != (vp.x < NARROW_WIDTH):
		var draft := _code_input.text if is_instance_valid(_code_input) else ""
		_rebuild_ui()
		_code_input.text = draft
		return
	_card_panel.custom_minimum_size = Vector2(
		minf(960.0, maxf(320.0, vp.x - 18.0)),
		minf(650.0, maxf(320.0, vp.y - 18.0))
	)


func _ensure_slots_dir() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(save_slots_dir))


func _slot_path(slot_idx: int) -> String:
	return "%s/slot_%d.json" % [save_slots_dir, slot_idx]


func _web_slot_key(slot_idx: int) -> String:
	return "shu_ch1_slot_%d" % slot_idx


func _web_slot_set(slot_idx: int, raw: String) -> bool:
	if not OS.has_feature("web"):
		return false
	return bool(JavaScriptBridge.eval("try{window.localStorage.setItem(%s,%s);true;}catch(e){false;}" % [JSON.stringify(_web_slot_key(slot_idx)), JSON.stringify(raw)], true))


func _web_slot_get(slot_idx: int) -> String:
	if not OS.has_feature("web"):
		return ""
	return str(JavaScriptBridge.eval("try{window.localStorage.getItem(%s)||'';}catch(e){'';}" % JSON.stringify(_web_slot_key(slot_idx)), true))


func _web_slot_remove(slot_idx: int) -> void:
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval("try{window.localStorage.removeItem(%s);}catch(e){}" % JSON.stringify(_web_slot_key(slot_idx)), true)


func read_slot(slot_idx: int) -> Dictionary:
	var p := _slot_path(slot_idx)
	if FileAccess.file_exists(p):
		var txt := FileAccess.get_file_as_string(p)
		var parsed: Variant = JSON.parse_string(txt)
		if parsed is Dictionary:
			return parsed as Dictionary
	if OS.has_feature("web"):
		var ls_txt := _web_slot_get(slot_idx)
		if not ls_txt.is_empty():
			var ls_parsed: Variant = JSON.parse_string(ls_txt)
			if ls_parsed is Dictionary:
				return ls_parsed as Dictionary
	return {}


static func _season_name_for_turn(turn_n: int) -> String:
	if turn_n <= 3:
		return "春·花信"
	if turn_n <= 6:
		return "夏·竹影"
	if turn_n <= 9:
		return "秋·枫林"
	return "冬·霜雪"


func write_slot(slot_idx: int, snapshot: Dictionary, chronicles_override: Dictionary = {}) -> Dictionary:
	if snapshot.is_empty() or not snapshot.has("scene"):
		return {"ok": false, "message": "当前尚无已开启的正篇进度可存入；请先开始《蜀道侠客行》或正篇。"}
	_ensure_slots_dir()
	var prof := Chapter1BuildSystem.compute_combat_profile(snapshot, false)
	var is_yr := MonthDirector.is_year_mode(snapshot)
	var yr_turn := MonthDirector.current_turn(snapshot)
	var chron_bundle: Dictionary = chronicles_override.duplicate(true) if not chronicles_override.is_empty() else export_dual_city_bundle(_session)
	var c_cnt := _chronicle_counts_from_bundle(chron_bundle)
	var rec := {
		"slot": slot_idx,
		"saved_at": Time.get_datetime_string_from_system(false, true),
		"day": int(snapshot.get("day", 1)),
		"slot_time": int(snapshot.get("slot", 0)),
		"scene": str(snapshot.get("scene", "")),
		"slice_mode": bool((snapshot.get("flags", {}) as Dictionary).get("slice_mode", false)),
		"year_mode": is_yr,
		"year_turn": yr_turn,
		"season_name": _season_name_for_turn(yr_turn),
		"style_name": str(prof.get("style_name", "松风正剑")),
		"year_bonds": MonthDirector.completed_year_bond_count(snapshot),
		"sword_name": str(prof.get("sword_name", "青松木剑")),
		"companion_name": str(prof.get("companion_name", prof.get("companion_unit_name", "沈听岚"))),
		"cd_main": int(c_cnt.get("cd_main", 0)),
		"cd_views": int(c_cnt.get("cd_views", 0)),
		"hz_main": int(c_cnt.get("hz_main", 0)),
		"hz_views": int(c_cnt.get("hz_views", 0)),
		"chronicles": chron_bundle,
		"snapshot": snapshot.duplicate(true),
	}
	var raw_rec := JSON.stringify(rec)
	var ls_ok := _web_slot_set(slot_idx, raw_rec)
	var f := FileAccess.open(_slot_path(slot_idx), FileAccess.WRITE)
	if f != null:
		f.store_string(raw_rec)
		f.close()
	elif not ls_ok:
		return {"ok": false, "message": "无法写入本机存档文件。"}
	return {"ok": true, "message": "已将当前进度存入【%s】！" % SLOT_TITLES[slot_idx - 1]}


func clear_slot(slot_idx: int) -> void:
	var p := _slot_path(slot_idx)
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	_web_slot_remove(slot_idx)


static func encode_save_code(snapshot: Dictionary, chronicles_override: Dictionary = {}, session_ref: RefCounted = null) -> String:
	if snapshot.is_empty():
		return ""
	var chron_bundle: Dictionary = chronicles_override.duplicate(true) if not chronicles_override.is_empty() else export_dual_city_bundle(session_ref)
	var envelope := {
		"__shu_bundle_v2": true,
		"snapshot": snapshot,
		"chronicles": chron_bundle,
	}
	var raw_json := JSON.stringify(envelope).to_utf8_buffer()
	var comp := raw_json.compress(FileAccess.COMPRESSION_DEFLATE)
	var header := PackedByteArray()
	header.resize(4)
	header.encode_u32(0, raw_json.size())
	var payload := header + comp
	var b64 := Marshalls.raw_to_base64(payload)
	var chk := b64.sha256_text().substr(0, 8)
	return "SHU1:%s:%s" % [chk, b64]


static func decode_save_code(raw_code: String, pack_dict: Dictionary) -> Dictionary:
	var cleaned := raw_code.strip_edges()
	if not cleaned.begins_with("SHU1:"):
		return {"ok": false, "message": "存档码格式有误：须以 SHU1: 开头。"}
	var parts := cleaned.split(":", false)
	if parts.size() != 3:
		return {"ok": false, "message": "存档码结构不完整。"}
	var chk := parts[1]
	var b64 := parts[2]
	if b64.sha256_text().substr(0, 8) != chk:
		return {"ok": false, "message": "存档码校对失败，可能复制时缺漏了字符。"}
	var payload := Marshalls.base64_to_raw(b64)
	if payload.size() < 5:
		return {"ok": false, "message": "存档码数据受损。"}
	var raw_len := int(payload.decode_u32(0))
	if raw_len <= 0 or raw_len > 4194304:
		return {"ok": false, "message": "存档码解压长度超出合法范围。"}
	var comp := payload.slice(4)
	var raw_bytes := comp.decompress(raw_len, FileAccess.COMPRESSION_DEFLATE)
	if raw_bytes.size() != raw_len:
		return {"ok": false, "message": "存档码解压失败。"}
	var parsed: Variant = JSON.parse_string(raw_bytes.get_string_from_utf8())
	if not (parsed is Dictionary):
		return {"ok": false, "message": "存档码内容不是有效的行旅快照。"}
	var pdict: Dictionary = parsed as Dictionary
	var snap: Dictionary = pdict
	var chron: Dictionary = {}
	if bool(pdict.get("__shu_bundle_v2", false)) and pdict.get("snapshot") is Dictionary:
		snap = pdict.get("snapshot") as Dictionary
		if pdict.get("chronicles") is Dictionary:
			chron = pdict.get("chronicles") as Dictionary
	if not pack_dict.is_empty():
		var verifier := Chapter1SessionScript.new()
		var cfg: Dictionary = verifier.configure(pack_dict)
		if not bool(cfg.get("ok", false)):
			return {"ok": false, "message": "当前篇章配置无法校验该存档。"}
		var r_res: Dictionary = verifier.restore(snap)
		if not bool(r_res.get("ok", false)):
			return {"ok": false, "message": "存档未通过规则校验：" + str(r_res.get("reason", "状态不匹配"))}
	return {"ok": true, "snapshot": snap, "chronicles": chron}


func _can_save_active() -> bool:
	return _session != null and _session.has_method("snapshot") and not bool(_session.call("snapshot").is_empty())


func _scene_label(scene_id: String) -> String:
	var scenes: Dictionary = _pack.get("scenes", {})
	if scenes.has(scene_id) and scenes[scene_id] is Dictionary:
		return str((scenes[scene_id] as Dictionary).get("label", scene_id))
	return scene_id


## Only project the selected volume's saved state. Never start/restore a session to label a slot.
func _slot_summary(rec: Dictionary) -> String:
	if not (rec.get("snapshot") is Dictionary):
		return "空卷 —— 尚未存入任何行旅进度。"
	var snap := (rec.snapshot as Dictionary).duplicate()
	for key: String in ["flags", "stats", "counts"]:
		if not (snap.get(key) is Dictionary):
			snap[key] = {}
	var flags: Dictionary = snap.flags
	var stats: Dictionary = snap.stats
	var scene := _scene_label(str(snap.get("scene", rec.get("scene", ""))))
	var progress := "【正篇三日】第 %d 日" % int(snap.get("day", rec.get("day", 1)))
	var goal := ""
	var details: PackedStringArray = []
	if MonthDirector.is_year_mode(snap) or bool(rec.get("year_mode", false)):
		var turn := int(rec.get("year_turn", MonthDirector.current_turn(snap)))
		var season := str(rec.get("season_name", _season_name_for_turn(turn)))
		progress = "【蜀山一年】第 %d/12 月 · %s" % [turn, season] if turn <= 12 else "【蜀山一年】岁终结业"
		if MonthDirector.is_year_mode(snap):
			goal = MonthDirector.next_milestone_hint(snap)
		details.append("剑路「%s」· 四季情义 %d 幕" % [str(rec.get("style_name", "松风正剑")), int(rec.get("year_bonds", MonthDirector.completed_year_bond_count(snap)))])
	elif MonthDirector.is_month_mode(snap):
		progress = "【蜀山一月】%s" % str(MonthDirector.turn_meta_for_state(snap).full_label)
		goal = MonthDirector.next_milestone_hint(snap)
	elif bool(flags.get("journey_mode", false)) or bool(flags.get("campaign_ten_chapter", false)) or bool(flags.get("ch0_completed", false)):
		var status := JourneyDirector.compute_status(snap)
		var route := "十章主线" if bool(status.get("ten_chapter_mode", false)) else "七章速通"
		var chapter := str(status.chapter_title).replace("第 ", "第").replace(" 章", "章")
		progress = "【%s】%s" % [route, chapter]
		if bool(flags.get("journey_in_chengdu", false)):
			scene = "成都 · 万里桥" if str(status.next_action_id) == "_journey_city_battle_chengdu" else "成都"
		goal = str(status.next_action_label).trim_prefix("★ ").trim_prefix("▶ ")
		goal = goal.trim_prefix(chapter.get_slice(" · ", 0) + " · ")
	elif bool(flags.get("slice_mode", false)) or bool(rec.get("slice_mode", false)):
		var act := SliceDirector.compute_slice_status(snap)
		progress = "【剑心录切片】已通关" if act.all_done else "【剑心录切片】第 %d/4 幕" % int(act.current_act)
		goal = str(act.next_action_label).trim_prefix("▶ ").trim_prefix("★ ").trim_prefix("◆ ")
	if not scene.is_empty():
		progress += " ｜ " + scene
	if stats.has("silver"):
		progress += " · %d 文" % int(stats.silver)
	if not goal.is_empty():
		progress += "\n下一步 · " + goal
	for key: String in ["sword_name", "companion_name"]:
		if not str(rec.get(key, "")).is_empty():
			details.append(str(rec[key]))
	var cd := int(rec.get("cd_main", 0))
	var hz := int(rec.get("hz_main", 0))
	if cd > 0 or hz > 0:
		details.append("成都%d/5 杭州%d/5" % [cd, hz])
	if not str(rec.get("saved_at", "")).is_empty():
		details.append(str(rec.saved_at))
	if not details.is_empty():
		progress += "\n" + " · ".join(details)
	return progress


func _rebuild_ui() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.name = "SaveBookCard"
	_card_panel = card
	var vp_init := get_viewport().get_visible_rect().size if (is_inside_tree() and get_viewport() != null) else Vector2(1280.0, 720.0)
	var is_mobile_narrow := vp_init.x < NARROW_WIDTH
	_narrow = is_mobile_narrow
	var card_style := WuxiaUiPolish.scroll_panel_style(PAPER, Color(0.66, 0.63, 0.52, 0.72), 12, 1, 14 if is_mobile_narrow else 22, true)
	card.add_theme_stylebox_override("panel", card_style)
	center.add_child(card)
	_sync_card_size()

	var outer_vbox := VBoxContainer.new()
	outer_vbox.add_theme_constant_override("separation", 10 if is_mobile_narrow else 12)
	card.add_child(outer_vbox)

	# Header Row
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8 if is_mobile_narrow else 12)
	outer_vbox.add_child(header)

	var title := Label.new()
	title.text = "行旅存档簿" if is_mobile_narrow else "行旅存档簿 · 三卷与存档码"
	title.add_theme_font_size_override("font_size", 20 if is_mobile_narrow else 26)
	title.add_theme_color_override("font_color", INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL if is_mobile_narrow else Control.SIZE_SHRINK_BEGIN
	header.add_child(title)

	if not is_mobile_narrow:
		var sub := Label.new()
		sub.text = "支持多卷本机存读及「SHU1:」存档码跨设备接续"
		sub.add_theme_font_size_override("font_size", 16)
		sub.add_theme_color_override("font_color", MUTED)
		sub.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		header.add_child(sub)
		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header.add_child(spacer)

	var close_btn := Button.new()
	close_btn.name = "CloseSaveOverlayButton"
	close_btn.text = "合上 [Esc]"
	close_btn.custom_minimum_size = Vector2(92.0 if is_mobile_narrow else 106.0, 38.0 if is_mobile_narrow else 34.0)
	_style_btn(close_btn, false)
	close_btn.pressed.connect(func() -> void: closed.emit())
	header.add_child(close_btn)

	outer_vbox.add_child(HSeparator.new())

	var body_scroll := ScrollContainer.new()
	body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer_vbox.add_child(body_scroll)

	var root_vbox := VBoxContainer.new()
	root_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_vbox.add_theme_constant_override("separation", 10 if is_mobile_narrow else 12)
	body_scroll.add_child(root_vbox)

	_slots_vbox = VBoxContainer.new()
	_slots_vbox.add_theme_constant_override("separation", 10)
	root_vbox.add_child(_slots_vbox)
	_populate_slots()

	root_vbox.add_child(HSeparator.new())

	# Save Code Box
	var code_panel := PanelContainer.new()
	var cstyle := StyleBoxFlat.new()
	cstyle.bg_color = CARD_BG
	cstyle.border_color = BORDER
	cstyle.set_border_width_all(1)
	cstyle.set_corner_radius_all(6)
	cstyle.set_content_margin_all(12)
	code_panel.add_theme_stylebox_override("panel", cstyle)
	root_vbox.add_child(code_panel)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 8)
	code_panel.add_child(cv)

	var ctitle := Label.new()
	ctitle.text = "便携存档码（复制后可贴入任意浏览器或新版本续玩）"
	ctitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ctitle.add_theme_font_size_override("font_size", 17)
	ctitle.add_theme_color_override("font_color", INK)
	cv.add_child(ctitle)

	var crow: Control = VBoxContainer.new() if is_mobile_narrow else HBoxContainer.new()
	crow.add_theme_constant_override("separation", 8)
	cv.add_child(crow)

	_code_input = LineEdit.new()
	_code_input.name = "SaveCodeLineEdit"
	_code_input.placeholder_text = "点此粘贴 SHU1: 开头存档码，或生成当前存档码…"
	_code_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_code_input.custom_minimum_size.y = 38 if is_mobile_narrow else 34
	crow.add_child(_code_input)

	var btn_box: Container = HFlowContainer.new() if is_mobile_narrow else (crow as Container)
	if is_mobile_narrow:
		btn_box.add_theme_constant_override("h_separation", 6)
		crow.add_child(btn_box)

	var exp_btn := Button.new()
	exp_btn.name = "ExportCurrentCodeButton"
	exp_btn.text = "生成并复制"
	exp_btn.disabled = not _can_save_active()
	exp_btn.custom_minimum_size = Vector2(104.0 if is_mobile_narrow else 116.0, 38.0 if is_mobile_narrow else 34.0)
	_style_btn(exp_btn, true)
	exp_btn.pressed.connect(_on_export_code_pressed)
	btn_box.add_child(exp_btn)

	var paste_btn := Button.new()
	paste_btn.name = "PasteImportCodeButton"
	paste_btn.text = "粘贴导入"
	paste_btn.custom_minimum_size = Vector2(88.0 if is_mobile_narrow else 96.0, 38.0 if is_mobile_narrow else 34.0)
	_style_btn(paste_btn, true)
	paste_btn.pressed.connect(_on_paste_import_pressed)
	btn_box.add_child(paste_btn)

	var imp_btn := Button.new()
	imp_btn.name = "ImportCodeButton"
	imp_btn.text = "导入存档码"
	imp_btn.custom_minimum_size = Vector2(96.0 if is_mobile_narrow else 116.0, 38.0 if is_mobile_narrow else 34.0)
	_style_btn(imp_btn, false)
	imp_btn.pressed.connect(_on_import_code_pressed)
	btn_box.add_child(imp_btn)

	_feedback_lbl = Label.new()
	_feedback_lbl.name = "SaveOverlayFeedback"
	_feedback_lbl.text = _feedback_text
	_feedback_lbl.add_theme_font_size_override("font_size", 16)
	_feedback_lbl.add_theme_color_override("font_color", JADE)
	_feedback_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root_vbox.add_child(_feedback_lbl)


func _populate_slots() -> void:
	for ch: Node in _slots_vbox.get_children():
		_slots_vbox.remove_child(ch)
		ch.queue_free()

	var is_mobile_narrow := _narrow
	var can_save := _can_save_active()
	for i in range(1, 4):
		var rec := read_slot(i)
		var has_data := not rec.is_empty() and rec.get("snapshot") is Dictionary
		var snap_d: Dictionary = rec.get("snapshot", {}) as Dictionary if has_data else {}
		var is_yr_slot := has_data and (bool(rec.get("year_mode", false)) or (snap_d.get("flags") is Dictionary and MonthDirector.is_year_mode(snap_d)))
		var row_panel := PanelContainer.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#e4efe8") if is_yr_slot else (CARD_BG if has_data else CARD_EMPTY)
		st.border_color = JADE if has_data else BORDER
		st.set_border_width_all(2 if is_yr_slot else 1)
		st.set_corner_radius_all(6)
		st.set_content_margin_all(10 if is_mobile_narrow else 12)
		row_panel.add_theme_stylebox_override("panel", st)
		_slots_vbox.add_child(row_panel)

		var hbox: Control = VBoxContainer.new() if is_mobile_narrow else HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 8 if is_mobile_narrow else 12)
		row_panel.add_child(hbox)

		var info_v := VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 3)
		hbox.add_child(info_v)

		var t_lbl := Label.new()
		t_lbl.text = SLOT_TITLES[i - 1]
		t_lbl.add_theme_font_size_override("font_size", 19)
		t_lbl.add_theme_color_override("font_color", INK)
		info_v.add_child(t_lbl)

		var d_lbl := Label.new()
		d_lbl.name = "SaveSlotSummary_%d" % i
		d_lbl.text = _slot_summary(rec)
		d_lbl.add_theme_color_override("font_color", JADE if is_yr_slot else (INK if has_data else MUTED))
		d_lbl.add_theme_font_size_override("font_size", 15)
		d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info_v.add_child(d_lbl)

		var act_row: Container = HBoxContainer.new() if is_mobile_narrow else (hbox as Container)
		if is_mobile_narrow:
			(act_row as HBoxContainer).add_theme_constant_override("separation", 8)
			hbox.add_child(act_row)

		var save_b := Button.new()
		save_b.name = "SaveSlotBtn_%d" % i
		save_b.text = "存入"
		save_b.disabled = not can_save
		save_b.custom_minimum_size = Vector2(78.0, 38.0 if is_mobile_narrow else 34.0)
		_style_btn(save_b, can_save)
		save_b.pressed.connect(_on_save_slot.bind(i))
		act_row.add_child(save_b)

		var load_b := Button.new()
		load_b.name = "LoadSlotBtn_%d" % i
		load_b.text = "读取"
		load_b.disabled = not has_data
		load_b.custom_minimum_size = Vector2(78.0, 38.0 if is_mobile_narrow else 34.0)
		_style_btn(load_b, has_data)
		load_b.pressed.connect(_on_load_slot.bind(i))
		act_row.add_child(load_b)

		var clr_b := Button.new()
		clr_b.name = "ClearSlotBtn_%d" % i
		clr_b.text = "清空"
		clr_b.disabled = not has_data
		clr_b.custom_minimum_size = Vector2(72.0, 38.0 if is_mobile_narrow else 34.0)
		_style_btn(clr_b, false)
		clr_b.pressed.connect(_on_clear_slot.bind(i))
		act_row.add_child(clr_b)


func _on_save_slot(slot_idx: int) -> void:
	if not _can_save_active():
		return
	var snap: Dictionary = _session.call("snapshot")
	var res := write_slot(slot_idx, snap)
	_feedback_text = str(res.get("message", ""))
	_feedback_lbl.text = _feedback_text
	_feedback_lbl.add_theme_color_override("font_color", JADE if bool(res.get("ok", false)) else CRIMSON)
	_populate_slots()


func _on_load_slot(slot_idx: int) -> void:
	var rec := read_slot(slot_idx)
	if rec.is_empty() or not (rec.get("snapshot") is Dictionary):
		_feedback_lbl.text = "该槽位为空。"
		return
	var snap: Dictionary = rec["snapshot"]
	var v_chk := decode_save_code(encode_save_code(snap), _pack)
	if not bool(v_chk.get("ok", false)):
		_feedback_lbl.text = str(v_chk.get("message", "读取失败"))
		_feedback_lbl.add_theme_color_override("font_color", CRIMSON)
		return
	last_restored_chronicles = (rec.get("chronicles", {}) as Dictionary).duplicate(true) if rec.get("chronicles") is Dictionary else {}
	has_restored_chronicles = true
	snapshot_restored.emit(snap, SLOT_TITLES[slot_idx - 1])


func _on_clear_slot(slot_idx: int) -> void:
	clear_slot(slot_idx)
	_feedback_text = "已清空【%s】。" % SLOT_TITLES[slot_idx - 1]
	_feedback_lbl.text = _feedback_text
	_feedback_lbl.add_theme_color_override("font_color", MUTED)
	_populate_slots()


func _on_export_code_pressed() -> void:
	if not _can_save_active():
		return
	var snap: Dictionary = _session.call("snapshot")
	var code := encode_save_code(snap, {}, _session)
	_code_input.text = code
	if DisplayServer.get_name() != "headless":
		DisplayServer.clipboard_set(code)
	_feedback_text = "已生成当前行旅存档码（长 %d 字符），并已写入系统剪贴板。" % code.length()
	_feedback_lbl.text = _feedback_text
	_feedback_lbl.add_theme_color_override("font_color", JADE)


func _process(_delta: float) -> void:
	if not visible or not OS.has_feature("web") or not is_inside_tree():
		return
	var pending := str(JavaScriptBridge.eval("window.__shuPendingImportCode || ''", true)).strip_edges()
	if pending.is_empty():
		return
	JavaScriptBridge.eval("window.__shuPendingImportCode = '';", true)
	if is_instance_valid(_code_input):
		_code_input.text = pending
	_on_import_code_pressed()


func _on_paste_import_pressed() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("if(window.__shuOpenSaveCodeModal){window.__shuOpenSaveCodeModal();}", true)
		return
	var clip := DisplayServer.clipboard_get().strip_edges() if DisplayServer.get_name() != "headless" else ""
	if clip.is_empty():
		_feedback_text = "剪贴板暂无可导入的存档码，请先复制 SHU1: 存档码。"
		_feedback_lbl.text = _feedback_text
		_feedback_lbl.add_theme_color_override("font_color", CRIMSON)
		return
	if is_instance_valid(_code_input):
		_code_input.text = clip
	_on_import_code_pressed()


func _on_import_code_pressed() -> void:
	var res := decode_save_code(_code_input.text, _pack)
	if not bool(res.get("ok", false)):
		_feedback_text = str(res.get("message", "导入失败"))
		_feedback_lbl.text = _feedback_text
		_feedback_lbl.add_theme_color_override("font_color", CRIMSON)
		return
	last_restored_chronicles = (res.get("chronicles", {}) as Dictionary).duplicate(true) if res.get("chronicles") is Dictionary else {}
	has_restored_chronicles = true
	snapshot_restored.emit(res["snapshot"] as Dictionary, "存档码导入")


func _style_btn(btn: Button, primary: bool) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.86, 0.94, 0.90, 0.88) if primary else Color(0.97, 0.95, 0.91, 0.80)
	s.border_color = Color(0.38, 0.59, 0.51, 0.76) if primary else BORDER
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


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode in [KEY_ESCAPE, KEY_F5]:
			accept_event()
			closed.emit()
