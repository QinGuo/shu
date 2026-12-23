extends RefCounted
class_name WuxiaVisualWidgets

## 宋韵宣纸与墨金视觉图形组件库：
## 使用原生 2D 矢量绘制与现有小图标，将密集文字转化为路线图、键位板、六角战棋示意、寻宝图谱与数值仪表条。

const INK := Color("#2a221b")
const MUTED := Color("#6b6256")
const PAPER := Color("#f7f1e3")
const CARD_BG := Color("#efe5cf")
const GOLD := Color("#b88e42")
const GOLD_BRIGHT := Color("#ffd678")
const JADE := Color("#2f6356")
const JADE_LIGHT := Color("#4fa38b")
const CRIMSON := Color("#8a3529")
const SLATE := Color("#243f54")

static var _tex_cache: Dictionary = {}


static func load_icon_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if not ResourceLoader.exists(path):
		return null
	var tex := ResourceLoader.load(path) as Texture2D
	_tex_cache[path] = tex
	return tex


static func resolve_font(ctrl: Control) -> Font:
	if ctrl != null:
		var f := ctrl.get_theme_font("font", "Label")
		if f != null:
			return f
		if ctrl.theme != null and ctrl.theme.default_font != null:
			return ctrl.theme.default_font
	return ThemeDB.fallback_font


static func make_panel_style(bg: Color, brd: Color, radius: int = 7, bw: int = 1, pad: int = 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = brd
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	return s


static func make_thumb_badge(tex_path: String, seal_kind: String, brd_col: Color, lit: bool = true, sz: int = 44) -> Control:
	var tex := load_icon_tex(tex_path)
	if tex != null:
		var fr := PanelContainer.new()
		fr.custom_minimum_size = Vector2(sz, sz)
		fr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bg := Color("#1c2421") if lit else Color("#d9cfb9")
		fr.add_theme_stylebox_override("panel", make_panel_style(bg, brd_col if lit else Color("#a89a7e"), 7, 2 if lit else 1, 2))
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(sz - 6, sz - 6)
		tr.modulate = Color.WHITE if lit else Color(0.55, 0.55, 0.55, 0.72)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fr.add_child(tr)
		return fr
	return VectorSealIcon.new(seal_kind, brd_col, lit, sz)


static func build_combat_gauges(profile: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "BuildVisualStatGauges"
	row.add_theme_constant_override("separation", 8)

	var hp_v := int(profile.get("bonus_hp", 0))
	var pow_v := int(profile.get("bonus_power", 0))
	var dr_v := int(profile.get("damage_reduction", 0))
	var qi_v := int(profile.get("start_qi", 0))
	var mv_v := int(profile.get("move_range", 2))
	var bk_v := int(round((0.35 + float(profile.get("backstab_bonus_pct", 0.0))) * 100.0))

	var specs := [
		["气血", "+%d" % hp_v, clampf(float(hp_v) / 60.0, 0.08, 1.0), Color("#2f6356")],
		["攻势", "+%d" % pow_v, clampf(float(pow_v) / 18.0, 0.08, 1.0), Color("#8a3529")],
		["减伤", "%d" % dr_v, clampf(float(dr_v) / 10.0, 0.05, 1.0), Color("#243f54")],
		["初气", "%d" % qi_v, clampf(float(qi_v) / 45.0, 0.05, 1.0), Color("#7c4f1d")],
		["步距", "%d格" % mv_v, clampf(float(mv_v) / 5.0, 0.2, 1.0), Color("#386655")],
		["背袭", "+%d%%" % bk_v, clampf(float(bk_v) / 70.0, 0.2, 1.0), Color("#6e365c")],
	]
	for sp: Array in specs:
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", make_panel_style(Color("#fbf7ee"), Color("#c7b593"), 5, 1, 5))
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 3)
		card.add_child(vb)
		var top := HBoxContainer.new()
		top.add_theme_constant_override("separation", 4)
		vb.add_child(top)
		var icon_paths := {
			"气血": "res://assets/art/xiake_ui/build_stat_hp.webp",
			"攻势": "res://assets/art/xiake_ui/build_stat_atk.webp",
			"减伤": "res://assets/art/xiake_ui/build_stat_def.webp",
			"初气": "res://assets/art/xiake_ui/build_stat_qi.webp",
			"步距": "res://assets/art/xiake_ui/build_stat_move.webp",
			"背袭": "res://assets/art/xiake_ui/build_stat_backstab.webp",
		}
		var st_tex := load_icon_tex(str(icon_paths.get(str(sp[0]), "")))
		if st_tex != null:
			var ir := TextureRect.new()
			ir.texture = st_tex
			ir.custom_minimum_size = Vector2(15, 15)
			ir.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ir.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ir.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			ir.mouse_filter = Control.MOUSE_FILTER_IGNORE
			top.add_child(ir)
		var k_lbl := Label.new()
		k_lbl.text = str(sp[0])
		k_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		k_lbl.add_theme_font_size_override("font_size", 13)
		k_lbl.add_theme_color_override("font_color", MUTED)
		top.add_child(k_lbl)
		var v_lbl := Label.new()
		v_lbl.text = str(sp[1])
		v_lbl.add_theme_font_size_override("font_size", 14)
		v_lbl.add_theme_color_override("font_color", sp[3] as Color)
		top.add_child(v_lbl)
		var mr := _MeterRect.new(float(sp[2]), sp[3] as Color)
		mr.custom_minimum_size = Vector2(0, 7)
		vb.add_child(mr)
		row.add_child(card)
	return row


class VectorSealIcon extends Control:
	var kind: String = "sword"
	var seal_color: Color = Color("#b88e42")
	var lit: bool = true

	func _init(p_kind: String = "sword", p_color: Color = Color("#b88e42"), p_lit: bool = true, p_sz: int = 44) -> void:
		kind = p_kind
		seal_color = p_color
		lit = p_lit
		custom_minimum_size = Vector2(p_sz, p_sz)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.44
		var bg := Color("#233b33") if lit else Color("#dfd5bf")
		var rim := seal_color if lit else Color("#9e9179")
		var fg := Color("#fff3cf") if lit else Color("#766c5c")
		draw_circle(c, r, bg)
		draw_arc(c, r, 0.0, TAU, 32, rim, 2.2)
		draw_arc(c, r - 3.5, 0.0, TAU, 28, Color(rim.r, rim.g, rim.b, 0.45), 1.0)
		var k := r * 0.54
		match kind:
			"sword":
				draw_line(c + Vector2(-k, k), c + Vector2(k, -k), fg, 2.4)
				draw_line(c + Vector2(-k * 0.45, k * 0.05), c + Vector2(-k * 0.05, k * 0.45), rim, 2.4)
			"armor":
				var pts := PackedVector2Array([
					c + Vector2(-k * 0.75, -k * 0.7),
					c + Vector2(k * 0.75, -k * 0.7),
					c + Vector2(k * 0.65, k * 0.2),
					c + Vector2(0.0, k * 0.9),
					c + Vector2(-k * 0.65, k * 0.2),
				])
				draw_colored_polygon(pts, Color(fg.r, fg.g, fg.b, 0.25))
				draw_polyline(pts + PackedVector2Array([pts[0]]), fg, 2.0)
			"charm":
				draw_arc(c + Vector2(0, 1.5), k * 0.68, 0.0, TAU, 24, fg, 2.2)
				draw_circle(c + Vector2(0, 1.5), k * 0.22, bg)
				draw_line(c + Vector2(0, -k), c + Vector2(0, -k * 0.68), rim, 2.0)
			"set":
				draw_arc(c + Vector2(-k * 0.28, 0), k * 0.52, 0.0, TAU, 20, fg, 2.0)
				draw_arc(c + Vector2(k * 0.28, 0), k * 0.52, 0.0, TAU, 20, rim, 2.0)
			"battle":
				draw_line(c + Vector2(-k * 0.7, -k * 0.7), c + Vector2(k * 0.7, k * 0.7), fg, 2.2)
				draw_line(c + Vector2(k * 0.7, -k * 0.7), c + Vector2(-k * 0.7, k * 0.7), rim, 2.2)
			"place":
				var roof := PackedVector2Array([c + Vector2(-k, 0), c + Vector2(0, -k * 0.75), c + Vector2(k, 0)])
				draw_polyline(roof, fg, 2.2)
				draw_rect(Rect2(c + Vector2(-k * 0.65, 0), Vector2(k * 1.3, k * 0.72)), Color(fg.r, fg.g, fg.b, 0.25))
				draw_line(c + Vector2(-k * 0.85, k * 0.75), c + Vector2(k * 0.85, k * 0.75), rim, 2.0)
			"scroll":
				draw_rect(Rect2(c + Vector2(-k * 0.7, -k * 0.55), Vector2(k * 1.4, k * 1.1)), Color(fg.r, fg.g, fg.b, 0.22))
				draw_rect(Rect2(c + Vector2(-k * 0.7, -k * 0.55), Vector2(k * 1.4, k * 1.1)), fg, false, 1.6)
				draw_line(c + Vector2(-k * 0.4, -k * 0.15), c + Vector2(k * 0.4, -k * 0.15), rim, 1.6)
				draw_line(c + Vector2(-k * 0.4, k * 0.2), c + Vector2(k * 0.25, k * 0.2), fg, 1.6)
			_:
				draw_circle(c + Vector2(0, -k * 0.28), k * 0.34, fg)
				draw_arc(c + Vector2(0, k * 0.72), k * 0.62, PI, TAU, 18, fg, 2.2)


class JourneyRouteDiagram extends Control:
	func _init() -> void:
		name = "GuideVisualDiagram"
		custom_minimum_size = Vector2(0, 176)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL

	func _fnt() -> Font:
		var f := get_theme_font("font", "Label")
		if f != null:
			return f
		if theme != null and theme.default_font != null:
			return theme.default_font
		return ThemeDB.fallback_font

	func _draw() -> void:
		var w := maxf(360.0, size.x)
		var h := maxf(140.0, size.y)
		var fnt := _fnt()

		draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color("#ebe2ce"))
		draw_rect(Rect2(Vector2(2, 2), Vector2(w - 4, h - 4)), GOLD, false, 1.5)

		var mt_col := Color(0.18, 0.30, 0.26, 0.14)
		draw_colored_polygon(PackedVector2Array([
			Vector2(0, h), Vector2(0, h * 0.56), Vector2(w * 0.13, h * 0.30), Vector2(w * 0.29, h * 0.54),
			Vector2(w * 0.42, h * 0.36), Vector2(w * 0.55, h * 0.62), Vector2(w * 0.55, h)
		]), mt_col)
		draw_rect(Rect2(Vector2(w * 0.40, h * 0.68), Vector2(w * 0.40, h * 0.28)), Color(0.16, 0.31, 0.38, 0.10))

		var regions := [
			[0.03, 0.38, "蜀山山门", Color("#255849")],
			[0.40, 0.69, "川蜀 · 江南双城", Color("#243f54")],
			[0.71, 0.97, "苍玄古坛 · 终局", Color("#74281f")],
		]
		for reg: Array in regions:
			var rx1 := w * float(reg[0])
			var rx2 := w * float(reg[1])
			var rcol: Color = reg[3] as Color
			draw_rect(Rect2(Vector2(rx1, 10), Vector2(rx2 - rx1, 22)), Color(rcol.r, rcol.g, rcol.b, 0.88))
			draw_string(fnt, Vector2(rx1 + 8, 26), str(reg[2]), HORIZONTAL_ALIGNMENT_LEFT, rx2 - rx1 - 12, 12, Color("#fff8e4"))

		var nodes := [
			["一", "拜师立志", 0.08, 0.54, Color("#2f6356")],
			["二", "松院试锋", 0.21, 0.46, Color("#2f6356")],
			["三", "问天出山", 0.34, 0.56, Color("#3a6950")],
			["四", "成都行旅", 0.48, 0.47, Color("#243f54")],
			["五", "杭州西湖", 0.62, 0.56, Color("#243f54")],
			["六", "苍玄终战", 0.78, 0.45, Color("#8a3529")],
			["七", "围炉归真", 0.91, 0.54, Color("#b88e42")],
		]
		var pts: Array[Vector2] = []
		for nd: Array in nodes:
			pts.append(Vector2(w * float(nd[2]), h * float(nd[3])))

		for i: int in range(pts.size() - 1):
			draw_line(pts[i], pts[i + 1], Color("#8b6d38"), 3.2)
			draw_line(pts[i], pts[i + 1], Color("#ffd97d"), 1.2)

		for i: int in range(nodes.size()):
			var nd: Array = nodes[i]
			var p: Vector2 = pts[i]
			var col: Color = nd[4] as Color
			draw_circle(p, 19.0, Color("#f7f1e3"))
			draw_circle(p, 16.0, col)
			draw_arc(p, 19.0, 0.0, TAU, 28, GOLD_BRIGHT, 2.0)
			draw_string(fnt, p + Vector2(-9, 5), str(nd[0]), HORIZONTAL_ALIGNMENT_CENTER, 18, 14, Color("#fff8e4"))
			draw_string(fnt, p + Vector2(-36, 36), str(nd[1]), HORIZONTAL_ALIGNMENT_CENTER, 72, 12, INK)


class KeycapBoardDiagram extends Control:
	func _init() -> void:
		name = "GuideVisualDiagram"
		custom_minimum_size = Vector2(0, 176)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL

	func _fnt() -> Font:
		var f := get_theme_font("font", "Label")
		if f != null:
			return f
		if theme != null and theme.default_font != null:
			return theme.default_font
		return ThemeDB.fallback_font

	func _draw_keycap(rect: Rect2, label: String, sub: String, fill: Color, text_col: Color, fnt: Font) -> void:
		draw_rect(Rect2(rect.position + Vector2(0, 4), rect.size), Color("#3c3024"))
		draw_rect(rect, fill)
		draw_rect(rect, Color("#d4b16a"), false, 1.8)
		draw_string(fnt, rect.position + Vector2(4, rect.size.y * 0.62), label, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x - 8, 15, text_col)
		if not sub.is_empty():
			draw_string(fnt, Vector2(rect.position.x - 10, rect.position.y + rect.size.y + 18), sub, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x + 20, 11, INK)

	func _draw() -> void:
		var w := maxf(360.0, size.x)
		var h := maxf(140.0, size.y)
		var fnt := _fnt()

		draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color("#ebe2ce"))
		draw_rect(Rect2(Vector2(2, 2), Vector2(w - 4, h - 4)), GOLD, false, 1.5)

		var c1 := Rect2(14, 12, w * 0.40, h - 24)
		var c2 := Rect2(w * 0.43, 12, w * 0.25, h - 24)
		var c3 := Rect2(w * 0.70, 12, w * 0.28, h - 24)
		for bx: Rect2 in [c1, c2, c3]:
			draw_rect(bx, Color("#f7f1e3"))
			draw_rect(bx, Color("#c7b593"), false, 1.2)

		draw_string(fnt, c1.position + Vector2(10, 22), "面板快捷键", HORIZONTAL_ALIGNMENT_LEFT, c1.size.x - 20, 13, CRIMSON)
		draw_string(fnt, c2.position + Vector2(10, 22), "对白与弹窗", HORIZONTAL_ALIGNMENT_LEFT, c2.size.x - 20, 13, JADE)
		draw_string(fnt, c3.position + Vector2(10, 22), "双城长卷漫步", HORIZONTAL_ALIGNMENT_LEFT, c3.size.x - 20, 13, SLATE)

		var k_specs := [
			["K", "剑心行囊", Color("#255849")],
			["J", "风物志", Color("#243f54")],
			["F5", "存档簿", Color("#5c4424")],
			["H", "新手引导", Color("#74281f")],
		]
		var kw := minf(68.0, (c1.size.x - 42.0) / 4.0)
		var gap := (c1.size.x - kw * 4.0) / 5.0
		for i: int in range(4):
			var ks: Array = k_specs[i]
			var kx := c1.position.x + gap + i * (kw + gap)
			_draw_keycap(Rect2(kx, c1.position.y + 44, kw, 52), str(ks[0]), str(ks[1]), ks[2] as Color, Color("#fff8e4"), fnt)

		var bw := minf(116.0, c2.size.x - 28.0)
		var bx0 := c2.position.x + (c2.size.x - bw) * 0.5
		_draw_keycap(Rect2(bx0, c2.position.y + 38, bw, 38), "空格 / 回车", "下一句 / 确认", Color("#2f6356"), Color("#fff8e4"), fnt)
		_draw_keycap(Rect2(bx0 + 18, c2.position.y + 98, bw - 36, 30), "Esc", "收起 / 跳过", Color("#4a3b2a"), Color("#fff8e4"), fnt)

		var wx := c3.position.x + 22.0
		var wy := c3.position.y + 42.0
		var wk := 28.0
		_draw_keycap(Rect2(wx + wk + 4, wy, wk, wk), "W", "", Color("#324c5c"), Color("#fff8e4"), fnt)
		_draw_keycap(Rect2(wx, wy + wk + 6, wk, wk), "A", "", Color("#324c5c"), Color("#fff8e4"), fnt)
		_draw_keycap(Rect2(wx + wk + 4, wy + wk + 6, wk, wk), "S", "", Color("#324c5c"), Color("#fff8e4"), fnt)
		_draw_keycap(Rect2(wx + (wk + 4) * 2, wy + wk + 6, wk, wk), "D", "", Color("#324c5c"), Color("#fff8e4"), fnt)
		draw_string(fnt, Vector2(wx, wy + wk * 2 + 28), "走动", HORIZONTAL_ALIGNMENT_CENTER, wk * 3 + 8, 11, INK)

		var mx := c3.position.x + c3.size.x - 66.0
		var my := c3.position.y + 42.0
		var mr := Rect2(mx, my, 42, 62)
		draw_rect(mr, Color("#2a221b"))
		draw_rect(Rect2(mx + 2, my + 2, 18, 26), Color("#4fa38b"))
		draw_rect(Rect2(mx + 22, my + 2, 18, 26), Color("#475550"))
		draw_rect(mr, Color("#d4b16a"), false, 1.6)
		draw_string(fnt, Vector2(mx - 12, my + 84), "点击漫步", HORIZONTAL_ALIGNMENT_CENTER, 66, 11, INK)


class HexTacticsDiagram extends Control:
	func _init() -> void:
		name = "GuideVisualDiagram"
		custom_minimum_size = Vector2(0, 184)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL

	func _fnt() -> Font:
		var f := get_theme_font("font", "Label")
		if f != null:
			return f
		if theme != null and theme.default_font != null:
			return theme.default_font
		return ThemeDB.fallback_font

	func _draw_hex(center: Vector2, rad: float, fill: Color, brd: Color) -> void:
		var pts := PackedVector2Array()
		for i: int in range(6):
			var ang := deg_to_rad(60.0 * i - 30.0)
			pts.append(center + Vector2(cos(ang), sin(ang)) * rad)
		draw_colored_polygon(pts, fill)
		draw_polyline(pts + PackedVector2Array([pts[0]]), brd, 1.4)

	func _draw() -> void:
		var w := maxf(360.0, size.x)
		var h := maxf(150.0, size.y)
		var fnt := _fnt()

		draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color("#ebe2ce"))
		draw_rect(Rect2(Vector2(2, 2), Vector2(w - 4, h - 4)), GOLD, false, 1.5)

		var pw := (w - 36.0) / 3.0
		for pi: int in range(3):
			var px := 12.0 + pi * (pw + 6.0)
			var pr := Rect2(px, 10, pw, h - 20)
			draw_rect(pr, Color("#182521"))
			draw_rect(pr, GOLD, false, 1.4)
			var hdr_titles := ["1 · 高地绕背", "2 · 剑石破罡", "3 · 合击 · 草露"]
			draw_string(fnt, pr.position + Vector2(10, 22), hdr_titles[pi], HORIZONTAL_ALIGNMENT_LEFT, pw - 20, 13, GOLD_BRIGHT)
			var mid := Vector2(pr.position.x + pw * 0.5, pr.position.y + pr.size.y * 0.55)

			if pi == 0:
				var hx_l := mid + Vector2(-46, 8)
				var hx_t := mid + Vector2(0, -24)
				var hx_r := mid + Vector2(46, 8)
				_draw_hex(hx_l, 22, Color("#24443a"), Color("#6bb39a"))
				_draw_hex(hx_t, 22, Color("#2b4f42"), GOLD_BRIGHT)
				_draw_hex(hx_r, 22, Color("#492520"), Color("#e07c6b"))
				draw_circle(hx_l, 10, Color("#4fa38b"))
				draw_circle(hx_r, 11, Color("#b84335"))
				draw_polyline(PackedVector2Array([hx_l + Vector2(8, -14), hx_t, hx_r + Vector2(8, -16)]), GOLD_BRIGHT, 2.4)
				draw_string(fnt, Vector2(pr.position.x, pr.end.y - 14), "侧面 / 背后攻击增伤破防", HORIZONTAL_ALIGNMENT_CENTER, pw, 11, Color("#cde5d8"))
			elif pi == 1:
				var hx_s := mid + Vector2(-52, 10)
				var hx_b := mid + Vector2(42, 4)
				_draw_hex(hx_s, 22, Color("#1f4d43"), Color("#79e0ba"))
				_draw_hex(hx_b, 26, Color("#4d201c"), Color("#ffbe5c"))
				draw_colored_polygon(PackedVector2Array([
					hx_s + Vector2(0, -13), hx_s + Vector2(10, 4), hx_s + Vector2(-10, 4)
				]), Color("#79e0ba"))
				draw_circle(hx_b, 12, Color("#8a3529"))
				draw_arc(hx_b, 20, -PI * 0.85, -PI * 0.15, 16, GOLD_BRIGHT, 3.0)
				draw_arc(hx_b, 20, PI * 0.2, PI * 0.8, 16, GOLD_BRIGHT, 3.0)
				draw_line(hx_s + Vector2(12, -4), hx_b + Vector2(-20, -4), Color("#ffe985"), 2.8)
				draw_string(fnt, Vector2(pr.position.x, pr.end.y - 14), "剑石 + 重招震碎护体剑罡", HORIZONTAL_ALIGNMENT_CENTER, pw, 11, Color("#ffe8b5"))
			else:
				var hx_a1 := mid + Vector2(-48, 0)
				var hx_a2 := mid + Vector2(0, -18)
				var hx_g := mid + Vector2(54, 12)
				_draw_hex(hx_a1, 20, Color("#24443a"), Color("#6bb39a"))
				_draw_hex(hx_a2, 20, Color("#2a4d5c"), Color("#8ecae6"))
				draw_circle(hx_a1, 9, Color("#4fa38b"))
				draw_circle(hx_a2, 9, Color("#73b9d7"))
				draw_line(hx_a1 + Vector2(9, -4), hx_a2 + Vector2(-9, 4), GOLD_BRIGHT, 2.2)
				draw_circle(hx_g + Vector2(0, -8), 8, Color("#b88e42"))
				draw_circle(hx_g + Vector2(0, 6), 12, Color("#8f6224"))
				draw_arc(hx_g + Vector2(0, 6), 15, 0.0, TAU, 20, Color("#6bd49c"), 1.5)
				draw_string(fnt, Vector2(pr.position.x, pr.end.y - 14), "同门邻接合击 · 危急饮草露", HORIZONTAL_ALIGNMENT_CENTER, pw, 11, Color("#cde5d8"))


class TreasureMapDiagram extends Control:
	var _thumbs: Array[Texture2D] = []

	func _init() -> void:
		name = "GuideVisualDiagram"
		custom_minimum_size = Vector2(0, 184)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for p: String in [
			"res://assets/art/stroll_scenes/stroll_pine_cliff.webp",
			"res://assets/art/stroll_scenes/stroll_market_street.webp",
			"res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp",
			"res://assets/art/battlefield_cover/sword-court.webp",
		]:
			if ResourceLoader.exists(p):
				_thumbs.append(ResourceLoader.load(p) as Texture2D)
			else:
				_thumbs.append(null)

	func _fnt() -> Font:
		var f := get_theme_font("font", "Label")
		if f != null:
			return f
		if theme != null and theme.default_font != null:
			return theme.default_font
		return ThemeDB.fallback_font

	func _draw() -> void:
		var w := maxf(360.0, size.x)
		var h := maxf(150.0, size.y)
		var fnt := _fnt()

		draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color("#ebe2ce"))
		draw_rect(Rect2(Vector2(2, 2), Vector2(w - 4, h - 4)), GOLD, false, 1.5)

		var spots := [
			["蜀山五景", "山门武器 · 传书饰物", 0.13, 0.45, Color("#2f6356")],
			["成都五十四坊", "万里桥 · 断水斩浪刀", 0.38, 0.50, Color("#26434a")],
			["杭州西湖", "龙井茶佩 · 墨竹点穴扇", 0.63, 0.45, Color("#243f54")],
			["苍玄古剑坛", "神兵合流 · 二阶段终战", 0.87, 0.50, Color("#74281f")],
		]
		var anchors: Array[Vector2] = []
		for sp: Array in spots:
			anchors.append(Vector2(w * float(sp[2]), h * float(sp[3])))

		for i: int in range(anchors.size() - 1):
			draw_dashed_line(anchors[i], anchors[i + 1], Color("#8a3529"), 2.4, 6.0)

		var thumb_sz := Vector2(minf(124.0, w * 0.18), 72.0)
		for i: int in range(spots.size()):
			var sp: Array = spots[i]
			var c: Vector2 = anchors[i]
			var col: Color = sp[4] as Color
			var r := Rect2(c - thumb_sz * 0.5 - Vector2(0, 14), thumb_sz)
			draw_rect(r, col)
			if i < _thumbs.size() and _thumbs[i] != null:
				draw_texture_rect(_thumbs[i], Rect2(r.position + Vector2(3, 3), r.size - Vector2(6, 6)), false)
			draw_rect(r, GOLD_BRIGHT, false, 2.0)
			var tag_r := Rect2(c.x - 66, r.end.y + 6, 132, 22)
			draw_rect(tag_r, col)
			draw_string(fnt, tag_r.position + Vector2(4, 15), str(sp[0]), HORIZONTAL_ALIGNMENT_CENTER, 124, 12, Color("#fff8e4"))
			draw_string(fnt, Vector2(c.x - 82, tag_r.end.y + 16), str(sp[1]), HORIZONTAL_ALIGNMENT_CENTER, 164, 11, INK)


class JourneyMiniStepper extends Control:
	var chapters: Array = []

	func _init(p_chapters: Array = []) -> void:
		name = "JourneyMiniStepper"
		chapters = p_chapters.duplicate(true)
		custom_minimum_size = Vector2(286, 38)
		size_flags_horizontal = Control.SIZE_EXPAND_FILL

	func _fnt() -> Font:
		var f := get_theme_font("font", "Label")
		if f != null:
			return f
		if theme != null and theme.default_font != null:
			return theme.default_font
		return ThemeDB.fallback_font

	func _draw() -> void:
		var count := chapters.size()
		if count <= 0:
			return
		var w := maxf(260.0, size.x)
		var h := maxf(34.0, size.y)
		var fnt := _fnt()
		var cy := h * 0.5
		var is_ten := count >= 9
		var pad_x := 14.0 if is_ten else 18.0
		var span := maxf(40.0, w - pad_x * 2.0)
		var step := span / float(maxi(1, count - 1))
		var r := 10.5 if is_ten else 12.5
		var glow_r := 13.0 if is_ten else 15.5
		var fnt_sz := 10 if is_ten else 11
		var str_w := r * 2.0

		draw_line(Vector2(pad_x, cy), Vector2(pad_x + span, cy), Color("#4c4030"), 3.0)
		for i: int in range(count - 1):
			var c_row: Dictionary = chapters[i] as Dictionary
			if bool(c_row.get("done", false)):
				draw_line(Vector2(pad_x + i * step, cy), Vector2(pad_x + (i + 1) * step, cy), JADE_LIGHT, 3.2)

		for i: int in range(count):
			var cr: Dictionary = chapters[i] as Dictionary
			var pt := Vector2(pad_x + i * step, cy)
			var is_done := bool(cr.get("done", false))
			var is_act := bool(cr.get("active", false))
			var fill := JADE if is_done else (CRIMSON if is_act else Color("#24201b"))
			var brd := GOLD_BRIGHT if is_act else (Color("#78c9a8") if is_done else Color("#6e5d42"))
			if is_act:
				draw_circle(pt, glow_r, Color(1.0, 0.84, 0.45, 0.25))
			draw_circle(pt, r, fill)
			draw_arc(pt, r, 0.0, TAU, 24, brd, 2.0 if is_act else 1.4)
			draw_string(fnt, pt + Vector2(-str_w * 0.5, 4), str(cr.get("num", "")), HORIZONTAL_ALIGNMENT_CENTER, str_w, fnt_sz, Color("#fff8e4"))


class CollectionProgressBar extends PanelContainer:
	func _init(label_t: String = "", lit_count: int = 0, total_count: int = 1, accent: Color = Color("#2f6356")) -> void:
		name = "CodexProgressStrip"
		custom_minimum_size.y = 32
		var ps := StyleBoxFlat.new()
		ps.bg_color = CARD_BG
		ps.border_color = GOLD
		ps.set_border_width_all(1)
		ps.set_corner_radius_all(6)
		ps.set_content_margin_all(6)
		add_theme_stylebox_override("panel", ps)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 10)
		add_child(hb)

		var lbl := Label.new()
		lbl.text = label_t
		lbl.add_theme_font_size_override("font_size", 15)
		lbl.add_theme_color_override("font_color", INK)
		hb.add_child(lbl)

		var ratio := clampf(float(lit_count) / float(maxi(1, total_count)), 0.0, 1.0)
		var bar := _MeterRect.new(ratio, accent)
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size = Vector2(140, 14)
		hb.add_child(bar)

		var pct := int(round(ratio * 100.0))
		var cnt_l := Label.new()
		cnt_l.text = "%d / %d (%d%%)" % [lit_count, total_count, pct]
		cnt_l.add_theme_font_size_override("font_size", 15)
		cnt_l.add_theme_color_override("font_color", accent)
		hb.add_child(cnt_l)


class _MeterRect extends Control:
	var ratio: float = 0.0
	var fill_col: Color = Color("#2f6356")

	func _init(p_ratio: float = 0.0, p_col: Color = Color("#2f6356")) -> void:
		ratio = clampf(p_ratio, 0.0, 1.0)
		fill_col = p_col
		size_flags_vertical = Control.SIZE_SHRINK_CENTER

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color("#d8cdb6"))
		if ratio > 0.0:
			draw_rect(Rect2(Vector2(1, 1), Vector2(maxf(4.0, (size.x - 2.0) * ratio), maxf(2.0, size.y - 2.0))), fill_col)
		draw_rect(r, Color("#8f7a54"), false, 1.0)
