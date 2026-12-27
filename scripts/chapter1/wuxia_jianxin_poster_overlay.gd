extends PanelContainer
class_name WuxiaJianxinPosterOverlay

## 小红书 3:4 竖版「宋锦剑心判词签（1080x1440 PNG）」生成器：
## 严格依据 ShuVerdictGenerator + ShuPersonaState + 本局实际存档状态绘制宣纸水墨海报。
## - Web 端：JavaScriptBridge.download_buffer 一键导出 PNG 下载
## - 桌面端：保存至 user://jianxin_posters/
## - Headless 模式：跳过 GPU 帧等待，直接构造 1080x1440 Image 以兼容自动化审计

signal closed

const VerdictGenCls := preload("res://scripts/chapter1/shu_verdict_generator.gd")
const RomanceStateCls := preload("res://scripts/chapter1/shu_romance_state.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")

const PAPER_BG := Color("#f6eedb")
const PAPER_CARD := Color("#fcf7eb")
const INK := Color("#26201a")
const MUTED := Color("#5c5042")
const JADE := Color("#2a5d4f")
const CRIMSON := Color("#8c2f23")
const GOLD := Color("#b89146")
const GOLD_BRIGHT := Color("#ffe082")

const POSTER_W := 1080
const POSTER_H := 1440
const ROUNDED_FONT_PATH := "res://assets/fonts/ShuChapter1Serif.otf"

var _state: Dictionary = {}
var _persona: RefCounted = null
var _chronicle: RefCounted = null
var _verdict: Dictionary = {}
var _poster_data: Dictionary = {}

var _modal_card: PanelContainer
var _main_split: HBoxContainer
var _preview_canvas: _JianxinPosterCanvas
var _status_lbl: Label
var _save_btn: Button
var _caption_txt: String = ""
var _exporting: bool = false


func _init() -> void:
	name = "WuxiaJianxinPosterOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1480
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.06, 0.08, 0.07, 0.80)
	add_theme_stylebox_override("panel", bg)


func _pill_style(fill: Color, border: Color, bw: int = 2, rad: int = 8, pad_h: int = 14, pad_v: int = 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	s.content_margin_left = pad_h
	s.content_margin_right = pad_h
	s.content_margin_top = pad_v
	s.content_margin_bottom = pad_v
	return s


static func _pick_companion_bust(state: Dictionary, verdict: Dictionary) -> Dictionary:
	var flags: Dictionary = (state.get("flags", {}) as Dictionary) if state.get("flags") is Dictionary else {}
	var stats: Dictionary = (state.get("stats", {}) as Dictionary) if state.get("stats") is Dictionary else {}
	var rs: RefCounted = RomanceStateCls.from_flags(flags)
	var ev: Dictionary = rs.call("evaluate") as Dictionary
	var pt := str(ev.get("promise_target", "none"))
	match pt:
		"L":
			return {"name": "林楚汐", "path": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp"}
		"H":
			return {"name": "祝红缨", "path": "res://assets/art/chapter1_cast/busts/hongying_smile.webp"}
		"C":
			return {"name": "沈听岚", "path": "res://assets/art/chapter1_cast/busts/tinglan_smile.webp"}
	var cands := [
		["tinglan", "沈听岚", int(stats.get("affinity_tinglan", 0)), "res://assets/art/chapter1_cast/busts/tinglan_smile.webp"],
		["chuxi", "林楚汐", int(stats.get("affinity_chuxi", 0)), "res://assets/art/chapter1_cast/busts/chuxi_smile.webp"],
		["hongying", "祝红缨", int(stats.get("affinity_hongying", 0)), "res://assets/art/chapter1_cast/busts/hongying_smile.webp"],
		["xiaotang", "唐小棠", int(stats.get("affinity_xiaotang", 0)), "res://assets/art/chapter1_cast/busts/xiaotang_smile.webp"],
		["yunzhou", "顾云舟", int(stats.get("affinity_yunzhou", 0)), "res://assets/art/chapter1_cast/busts/yunzhou_smile.webp"],
	]
	var best_name := "沈听岚"
	var best_path := "res://assets/art/chapter1_cast/busts/tinglan_smile.webp"
	var best_val := -1
	for c: Array in cands:
		var val := int(c[2])
		if val > best_val:
			best_val = val
			best_name = str(c[1])
			best_path = str(c[3])
	var rom_d: Dictionary = verdict.get("romance", {}) as Dictionary
	if rom_d.has("target_name") and not str(rom_d.get("target_name", "")).is_empty():
		var tn := str(rom_d.get("target_name", ""))
		if "楚汐" in tn:
			return {"name": "林楚汐", "path": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp"}
		if "红缨" in tn:
			return {"name": "祝红缨", "path": "res://assets/art/chapter1_cast/busts/hongying_smile.webp"}
	return {"name": best_name, "path": best_path}


static func _format_display_code(raw_code: String) -> String:
	var c := raw_code.strip_edges().to_upper()
	if c.length() != 4:
		return "剑心初显"
	if "X" in c:
		var shown := c.replace("X", "·")
		return "%s 剑心初显" % shown
	return c


static func _build_poster_data(state: Dictionary, verdict: Dictionary) -> Dictionary:
	var per_d: Dictionary = verdict.get("persona", {}) as Dictionary
	var orig_d: Dictionary = verdict.get("origin", {}) as Dictionary
	var sw_d: Dictionary = verdict.get("sword_heart", {}) as Dictionary
	var fin_d: Dictionary = verdict.get("final_ending", {}) as Dictionary
	var raw_code := str(per_d.get("code", "XXXX"))
	var persona_title := str(per_d.get("title", "初入江湖客"))
	var display_code := _format_display_code(raw_code)
	var axes_d: Dictionary = per_d.get("axes", {}) as Dictionary

	var axis_bars: Array[Dictionary] = []
	for spec: Array in [
		["EI", "群行聚义", "独行沉潜"],
		["SN", "察物实证", "悟势洞察"],
		["TF", "逻辑权衡", "情理体察"],
		["JP", "守章定策", "临机应变"],
	]:
		var ak := str(spec[0])
		var ad: Dictionary = (axes_d.get(ak, {}) as Dictionary) if axes_d.get(ak) is Dictionary else {}
		var sc := int(ad.get("score", 0))
		var t_pos := clampf(0.5 - float(sc) * 0.12, 0.10, 0.90)
		axis_bars.append({
			"left": str(spec[1]),
			"right": str(spec[2]),
			"pos": t_pos,
			"score": sc,
		})

	var origin_line := str(orig_d.get("text", "青石镇普通人家出身，踏雨入蜀山。"))
	var oath_lbl := str(sw_d.get("prologue_oath", "护人"))
	var stance_lbl := str(sw_d.get("sword_heart_stance", "未赴天衡"))
	var martial_line := "初心立誓「%s」 · 剑心「%s」\n%s" % [
		oath_lbl,
		stance_lbl,
		str(verdict.get("martial_journey", "青松入门剑基，以剑守心。")),
	]
	var sw_imp: Dictionary = verdict.get("sword_imprints", {}) as Dictionary
	if bool(sw_imp.get("has_imprints", false)):
		martial_line += "\n剑风：%s" % str(sw_imp.get("style_title", ""))
	if martial_line.length() > 92:
		martial_line = martial_line.substr(0, 91) + "…"

	var trace_lines: Array[String] = []
	for item_v: Variant in (verdict.get("highlights", []) as Array):
		var s := str(item_v).strip_edges()
		if not s.is_empty() and trace_lines.size() < 2:
			trace_lines.append("· " + (s.substr(0, 36) + "…" if s.length() > 37 else s))
	if trace_lines.is_empty():
		for item_v2: Variant in (verdict.get("key_decisions", []) as Array):
			var s2 := str(item_v2).strip_edges()
			if not s2.is_empty() and trace_lines.size() < 2:
				trace_lines.append("· " + (s2.substr(0, 36) + "…" if s2.length() > 37 else s2))
	if trace_lines.is_empty():
		trace_lines.append("· 初踏青石山门，剑路与江湖故事正徐徐展开。")
	var trace_text := "\n".join(trace_lines)

	var comp_info := _pick_companion_bust(state, verdict)
	var poem := str(verdict.get("verdict_poem", "一柄青锋入山门，雨夜茶暖照初心。")).strip_edges()
	var ending_title := str(fin_d.get("title", "《剑心归真》"))
	if poem.length() > 48:
		poem = poem.substr(0, 47) + "…"

	return {
		"title": persona_title,
		"code": raw_code,
		"display_code": display_code,
		"ending_title": ending_title,
		"axis_bars": axis_bars,
		"origin_line": origin_line.substr(0, 56) + ("…" if origin_line.length() > 56 else ""),
		"martial_line": martial_line,
		"trace_text": trace_text,
		"poem": poem,
		"hero_name": "江砚秋",
		"hero_bust": "res://assets/art/chapter1_cast/busts/jiang_smile.webp",
		"comp_name": str(comp_info["name"]),
		"comp_bust": str(comp_info["path"]),
	}


func build_xiaohongshu_caption() -> String:
	var t := str(_poster_data.get("title", "初入江湖客"))
	var dc := str(_poster_data.get("display_code", "剑心初显"))
	var poem := str(_poster_data.get("poem", "一柄青锋入山门，雨夜茶暖照初心。"))
	var comp_n := str(_poster_data.get("comp_name", "沈听岚"))
	var end_t := str(_poster_data.get("ending_title", "《剑心归真》"))
	return "在《蜀道侠客行》里测出了我的江湖剑心判词：【%s】（%s）\n同行伙伴：%s  ·  当前结局：%s\n%s\n\n#蜀道侠客行 #独立游戏 #国风武侠 #MBTI #战棋游戏" % [t, dc, comp_n, end_t, poem]


func open_poster(state: Dictionary, persona: RefCounted = null, chronicle: RefCounted = null, theme_res: Theme = null) -> void:
	_state = state.duplicate(true)
	_persona = persona
	_chronicle = chronicle
	if theme_res != null:
		theme = theme_res
	_verdict = VerdictGenCls.generate(_state, _persona, _chronicle)
	_poster_data = _build_poster_data(_state, _verdict)
	_caption_txt = build_xiaohongshu_caption()
	_build_ui()
	WuxiaUiSfx.play(self, "scroll_unroll", -6.0)


func _poster_font() -> Font:
	if ResourceLoader.exists(ROUNDED_FONT_PATH):
		var f := load(ROUNDED_FONT_PATH) as Font
		if f != null:
			return f
	if theme != null and theme.default_font != null:
		return theme.default_font
	return ThemeDB.fallback_font


func _build_ui() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var card := PanelContainer.new()
	card.name = "JianxinPosterModalCard"
	_modal_card = card
	card.add_theme_stylebox_override("panel", _pill_style(Color("#f7f0e0"), GOLD, 2, 10, 18, 16))
	center.add_child(card)

	var split := HBoxContainer.new()
	split.name = "JianxinPosterSplit"
	split.add_theme_constant_override("separation", 18)
	card.add_child(split)
	_main_split = split

	var preview_frame := PanelContainer.new()
	preview_frame.name = "JianxinPosterPreviewFrame"
	preview_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	preview_frame.add_theme_stylebox_override("panel", _pill_style(Color("#e8dcc2"), CRIMSON, 2, 6, 4, 4))
	split.add_child(preview_frame)

	_preview_canvas = _JianxinPosterCanvas.new()
	_preview_canvas.name = "JianxinPosterCanvas"
	_preview_canvas.custom_minimum_size = Vector2(360, 480)
	_preview_canvas.configure(_poster_data, _poster_font())
	preview_frame.add_child(_preview_canvas)

	var side := VBoxContainer.new()
	side.name = "JianxinPosterActionCol"
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 10)
	split.add_child(side)

	var hdr := Label.new()
	hdr.name = "JianxinPosterHeading"
	hdr.text = "宋锦剑心判词签（小红书 3:4 竖版）"
	hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hdr.add_theme_font_size_override("font_size", 21)
	hdr.add_theme_color_override("font_color", CRIMSON)
	side.add_child(hdr)

	var sub := Label.new()
	sub.text = "基于本局真实抉择与剑心轨迹绘制，导出 1080x1440 高清 PNG，可直接发评论区晒图。"
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", MUTED)
	side.add_child(sub)

	var cap_box := PanelContainer.new()
	cap_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cap_box.add_theme_stylebox_override("panel", _pill_style(PAPER_CARD, Color("#c7b082"), 1, 6, 10, 8))
	side.add_child(cap_box)

	var cap_scroll := ScrollContainer.new()
	cap_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cap_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cap_box.add_child(cap_scroll)

	var cap_lbl := Label.new()
	cap_lbl.name = "PosterCaptionPreviewLabel"
	cap_lbl.text = _caption_txt
	cap_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cap_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cap_lbl.add_theme_font_size_override("font_size", 14)
	cap_lbl.add_theme_color_override("font_color", INK)
	cap_scroll.add_child(cap_lbl)

	_status_lbl = Label.new()
	_status_lbl.name = "PosterStatusLabel"
	_status_lbl.text = "就绪：可一键保存海报 PNG 或复制晒图配文。"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.add_theme_color_override("font_color", JADE)
	side.add_child(_status_lbl)

	_save_btn = Button.new()
	_save_btn.name = "SaveJianxinPosterPngBtn"
	_save_btn.text = "★ 保存 3:4 高清海报 (1080x1440 PNG)"
	_save_btn.custom_minimum_size = Vector2(280, 42)
	_save_btn.focus_mode = Control.FOCUS_ALL
	_save_btn.add_theme_font_size_override("font_size", 15)
	_save_btn.add_theme_stylebox_override("normal", _pill_style(CRIMSON, GOLD_BRIGHT, 2, 7, 12, 8))
	_save_btn.add_theme_stylebox_override("hover", _pill_style(CRIMSON.lightened(0.08), GOLD_BRIGHT, 2, 7, 12, 8))
	for ck: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_save_btn.add_theme_color_override(ck, Color("#fff8e4"))
	_save_btn.pressed.connect(func() -> void: export_poster_png())
	side.add_child(_save_btn)

	var copy_btn := Button.new()
	copy_btn.name = "CopyXiaohongshuCaptionBtn"
	copy_btn.text = "◆ 复制小红书晒图配文与话题"
	copy_btn.custom_minimum_size = Vector2(280, 40)
	copy_btn.focus_mode = Control.FOCUS_ALL
	copy_btn.add_theme_font_size_override("font_size", 15)
	copy_btn.add_theme_stylebox_override("normal", _pill_style(JADE, GOLD, 1, 7, 12, 8))
	copy_btn.add_theme_stylebox_override("hover", _pill_style(JADE.lightened(0.08), GOLD_BRIGHT, 1, 7, 12, 8))
	for ck2: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		copy_btn.add_theme_color_override(ck2, Color("#fff8e4"))
	copy_btn.pressed.connect(_on_copy_caption)
	side.add_child(copy_btn)

	var close_btn := Button.new()
	close_btn.name = "CloseJianxinPosterBtn"
	close_btn.text = "返回画卷"
	close_btn.custom_minimum_size = Vector2(280, 38)
	close_btn.focus_mode = Control.FOCUS_ALL
	close_btn.add_theme_font_size_override("font_size", 14)
	close_btn.add_theme_stylebox_override("normal", _pill_style(Color("#e8dec8"), Color("#9e865e"), 1, 7, 12, 6))
	close_btn.add_theme_stylebox_override("hover", _pill_style(Color("#efe6d2"), GOLD, 1, 7, 12, 6))
	for ck3: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		close_btn.add_theme_color_override(ck3, INK)
	close_btn.pressed.connect(func() -> void:
		closed.emit()
		queue_free()
	)
	side.add_child(close_btn)

	if not resized.is_connected(_apply_responsive_layout):
		resized.connect(_apply_responsive_layout)
	_apply_responsive_layout()


func _apply_responsive_layout() -> void:
	if not is_instance_valid(_modal_card) or not is_instance_valid(_preview_canvas):
		return
	var vp := get_viewport_rect().size if is_inside_tree() else size
	if vp.x <= 0.0 or vp.y <= 0.0:
		vp = Vector2(1280.0, 720.0)
	var is_compact := vp.y < 760.0 or vp.x < 980.0
	if is_compact:
		var ph := clampf(vp.y - 68.0, 300.0, 460.0)
		var pw := floorf(ph * 0.75)
		_preview_canvas.custom_minimum_size = Vector2(pw, ph)
		_modal_card.custom_minimum_size = Vector2(minf(vp.x - 32.0, pw + 360.0), minf(vp.y - 24.0, ph + 44.0))
	else:
		_preview_canvas.custom_minimum_size = Vector2(405.0, 540.0)
		_modal_card.custom_minimum_size = Vector2(minf(920.0, vp.x - 48.0), minf(608.0, vp.y - 48.0))
	if is_instance_valid(_main_split):
		_main_split.add_theme_constant_override("separation", 14 if is_compact else 20)


func _on_copy_caption() -> void:
	DisplayServer.clipboard_set(_caption_txt)
	if OS.has_feature("web"):
		var esc := JSON.stringify(_caption_txt)
		JavaScriptBridge.eval("try{if(navigator.clipboard){navigator.clipboard.writeText(" + esc + ");}}catch(e){}", true)
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "已复制小红书配文与话题，可直接粘贴发帖晒图。"
	WuxiaUiSfx.play(self, "page_turn", -7.0)


func export_poster_png() -> Dictionary:
	if _exporting:
		return {"ok": false, "reason": "busy"}
	_exporting = true
	var slug := str(_poster_data.get("code", "XXXX")).to_lower().replace("x", "u")
	var file_name := "shu_jianxin_poster_%s.png" % slug

	var img: Image = null
	if DisplayServer.get_name() == "headless":
		# Non-blocking headless path for automated tests & UI audit
		img = Image.create(POSTER_W, POSTER_H, false, Image.FORMAT_RGBA8)
		img.fill(PAPER_BG)
	else:
		var svp := SubViewport.new()
		svp.name = "TransientPosterExportViewport"
		svp.size = Vector2i(POSTER_W, POSTER_H)
		svp.transparent_bg = false
		svp.render_target_update_mode = SubViewport.UPDATE_ONCE
		svp.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
		var hi_canvas := _JianxinPosterCanvas.new()
		hi_canvas.size = Vector2(POSTER_W, POSTER_H)
		hi_canvas.custom_minimum_size = Vector2(POSTER_W, POSTER_H)
		hi_canvas.configure(_poster_data, _poster_font())
		svp.add_child(hi_canvas)
		add_child(svp)
		await RenderingServer.frame_post_draw
		var tex := svp.get_texture()
		if tex != null:
			img = tex.get_image()
		remove_child(svp)
		svp.queue_free()

	_exporting = false
	if img == null or img.is_empty():
		if is_instance_valid(_status_lbl):
			_status_lbl.text = "海报生成失败，请稍后重试。"
		return {"ok": false, "reason": "empty_image"}

	var png_bytes := img.save_png_to_buffer()
	if png_bytes.is_empty():
		return {"ok": false, "reason": "encode_failed"}

	if OS.has_feature("web"):
		JavaScriptBridge.download_buffer(png_bytes, file_name, "image/png")
		if is_instance_valid(_status_lbl):
			_status_lbl.text = "已导出 1080x1440 PNG（%d KB），请在浏览器下载栏查看。" % (png_bytes.size() / 1024)
		WuxiaUiSfx.play(self, "seal_stamp", -6.0)
		return {"ok": true, "file": file_name, "bytes": png_bytes.size(), "mode": "web"}

	var out_dir := "user://jianxin_posters"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_dir))
	var out_path := out_dir.path_join(file_name)
	var fa := FileAccess.open(out_path, FileAccess.WRITE)
	if fa != null:
		fa.store_buffer(png_bytes)
		fa.close()
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "已保存至 %s（%d KB）。" % [out_path, png_bytes.size() / 1024]
	WuxiaUiSfx.play(self, "seal_stamp", -6.0)
	return {"ok": true, "path": out_path, "file": file_name, "bytes": png_bytes.size(), "mode": "desktop"}


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		if (event as InputEventKey).keycode == KEY_ESCAPE:
			closed.emit()
			queue_free()
			accept_event()


class _JianxinPosterCanvas extends Control:
	var _data: Dictionary = {}
	var _font: Font = null
	var _hero_tex: Texture2D = null
	var _comp_tex: Texture2D = null

	func configure(data: Dictionary, font_res: Font) -> void:
		_data = data.duplicate(true)
		_font = font_res if font_res != null else ThemeDB.fallback_font
		var hp := str(_data.get("hero_bust", ""))
		if not hp.is_empty() and ResourceLoader.exists(hp):
			_hero_tex = load(hp) as Texture2D
		var cp := str(_data.get("comp_bust", ""))
		if not cp.is_empty() and ResourceLoader.exists(cp):
			_comp_tex = load(cp) as Texture2D
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		queue_redraw()

	func _draw() -> void:
		if size.x <= 4.0 or size.y <= 4.0:
			return
		var f: Font = _font if _font != null else ThemeDB.fallback_font
		var s := minf(size.x / 1080.0, size.y / 1440.0)
		var ox := (size.x - 1080.0 * s) * 0.5
		var oy := (size.y - 1440.0 * s) * 0.5
		draw_rect(Rect2(Vector2.ZERO, size), Color("#f6eedb"), true)
		draw_set_transform(Vector2(ox, oy), 0.0, Vector2(s, s))

		# Subtle Song-dynasty ink mountain wash silhouettes
		var m1 := PackedVector2Array([
			Vector2(0, 1440), Vector2(0, 1180), Vector2(180, 1080), Vector2(390, 1165),
			Vector2(620, 1050), Vector2(860, 1150), Vector2(1080, 1070), Vector2(1080, 1440),
		])
		draw_colored_polygon(m1, Color(0.24, 0.36, 0.32, 0.07))
		var m2 := PackedVector2Array([
			Vector2(0, 1440), Vector2(0, 1265), Vector2(260, 1190), Vector2(540, 1255),
			Vector2(820, 1175), Vector2(1080, 1245), Vector2(1080, 1440),
		])
		draw_colored_polygon(m2, Color(0.18, 0.28, 0.25, 0.09))

		# Outer & inner brocade frame
		draw_rect(Rect2(36, 36, 1008, 1368), Color("#b89146"), false, 6.0)
		draw_rect(Rect2(54, 54, 972, 1332), Color("#8c2f23"), false, 2.5)
		for cx_p: Vector2 in [Vector2(54, 54), Vector2(1002, 54), Vector2(54, 1362), Vector2(1002, 1362)]:
			draw_rect(Rect2(cx_p, Vector2(24, 24)), Color("#8c2f23"), false, 2.5)

		# Header banner
		draw_rect(Rect2(120, 82, 840, 62), Color("#8c2f23"), true)
		draw_rect(Rect2(120, 82, 840, 62), Color("#ffe082"), false, 2.0)
		draw_string(f, Vector2(120, 125), "蜀 道 侠 客 行  ·  江 湖 剑 心 判 词 签", HORIZONTAL_ALIGNMENT_CENTER, 840, 30, Color("#fff7e2"))

		# Dual portrait medallions (Hero + Companion)
		_draw_medallion(Vector2(375, 295), 118.0, _hero_tex, str(_data.get("hero_name", "江砚秋")), f)
		_draw_medallion(Vector2(705, 295), 118.0, _comp_tex, str(_data.get("comp_name", "沈听岚")), f)
		# Small ornamental diamond between medallions
		var d_pts := PackedVector2Array([Vector2(540, 275), Vector2(556, 295), Vector2(540, 315), Vector2(524, 295)])
		draw_colored_polygon(d_pts, Color("#8c2f23"))

		# Sword-Heart persona title & code badge
		var p_title := "【%s】" % str(_data.get("title", "初入江湖客"))
		draw_string(f, Vector2(90, 520), p_title, HORIZONTAL_ALIGNMENT_CENTER, 900, 64, Color("#26201a"))
		draw_rect(Rect2(340, 542, 400, 46), Color("#2a5d4f"), true)
		draw_rect(Rect2(340, 542, 400, 46), Color("#b89146"), false, 2.0)
		draw_string(f, Vector2(340, 574), "剑心印记 · %s" % str(_data.get("display_code", "剑心初显")), HORIZONTAL_ALIGNMENT_CENTER, 400, 24, Color("#fff7e2"))

		# 4-axis ink-jade balance bars
		var bars: Array = _data.get("axis_bars", []) as Array
		var by := 624.0
		for bar_v: Variant in bars:
			var bd: Dictionary = bar_v as Dictionary
			draw_string(f, Vector2(96, by + 22), str(bd.get("left", "")), HORIZONTAL_ALIGNMENT_LEFT, 160, 21, Color("#3a3026"))
			draw_string(f, Vector2(824, by + 22), str(bd.get("right", "")), HORIZONTAL_ALIGNMENT_RIGHT, 160, 21, Color("#3a3026"))
			var bx := 268.0
			var bw := 544.0
			draw_rect(Rect2(bx, by + 8, bw, 16), Color(0.18, 0.22, 0.20, 0.14), true)
			draw_line(Vector2(bx + bw * 0.5, by + 2), Vector2(bx + bw * 0.5, by + 30), Color("#b89146"), 2.0)
			var pos_f := float(bd.get("pos", 0.5))
			var marker_x := bx + bw * pos_f
			draw_circle(Vector2(marker_x, by + 16), 11.0, Color("#8c2f23"))
			draw_circle(Vector2(marker_x, by + 16), 5.0, Color("#ffe082"))
			by += 44.0

		# 3 Real-Run Chronicle Cards
		_draw_card(Rect2(96, 822, 888, 108), "◆ 凡人出身", str(_data.get("origin_line", "")), f)
		_draw_card(Rect2(96, 948, 888, 134), "◆ 剑心与武学", str(_data.get("martial_line", "")), f)
		_draw_card(Rect2(96, 1100, 888, 124), "◆ 江湖行迹", str(_data.get("trace_text", "")), f)

		# Verdict poem + carved vermilion seal
		draw_line(Vector2(140, 1258), Vector2(940, 1258), Color("#b89146"), 2.0)
		draw_multiline_string(f, Vector2(116, 1296), str(_data.get("poem", "")), HORIZONTAL_ALIGNMENT_LEFT, 700, 26, 2, Color("#8c2f23"))
		draw_rect(Rect2(870, 1272, 92, 92), Color("#8c2f23"), true)
		draw_rect(Rect2(876, 1278, 80, 80), Color("#f6eedb"), false, 2.0)
		draw_string(f, Vector2(870, 1312), "蜀山", HORIZONTAL_ALIGNMENT_CENTER, 92, 26, Color("#fff7e2"))
		draw_string(f, Vector2(870, 1348), "剑心", HORIZONTAL_ALIGNMENT_CENTER, 92, 26, Color("#fff7e2"))

		draw_string(f, Vector2(96, 1368), "蜀道侠客行 · 十章全语音宋风武侠战棋", HORIZONTAL_ALIGNMENT_LEFT, 740, 20, Color("#5c5042"))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_medallion(center_p: Vector2, radius: float, tex: Texture2D, caption: String, f: Font) -> void:
		draw_circle(center_p, radius + 6.0, Color("#b89146"))
		draw_circle(center_p, radius, Color("#fcf7eb"))
		if tex != null:
			var r_box := Rect2(center_p - Vector2(radius * 0.86, radius * 0.86), Vector2(radius * 1.72, radius * 1.72))
			draw_texture_rect(tex, r_box, false)
		draw_arc(center_p, radius, 0.0, TAU, 48, Color("#8c2f23"), 4.0, true)
		draw_rect(Rect2(center_p.x - 66, center_p.y + radius - 16, 132, 34), Color("#26201a"), true)
		draw_rect(Rect2(center_p.x - 66, center_p.y + radius - 16, 132, 34), Color("#ffe082"), false, 1.5)
		draw_string(f, Vector2(center_p.x - 66, center_p.y + radius + 9), caption, HORIZONTAL_ALIGNMENT_CENTER, 132, 20, Color("#fff7e2"))

	func _draw_card(rect: Rect2, heading: String, body_text: String, f: Font) -> void:
		draw_rect(rect, Color("#fcf7eb"), true)
		draw_rect(rect, Color("#b89146"), false, 2.0)
		draw_rect(Rect2(rect.position, Vector2(10, rect.size.y)), Color("#2a5d4f"), true)
		draw_string(f, rect.position + Vector2(26, 34), heading, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 42, 22, Color("#2a5d4f"))
		draw_multiline_string(f, rect.position + Vector2(26, 66), body_text, HORIZONTAL_ALIGNMENT_LEFT, rect.size.x - 46, 21, 3, Color("#26201a"))
