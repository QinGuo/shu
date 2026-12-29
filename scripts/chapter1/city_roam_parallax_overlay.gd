extends Control
class_name CityRoamParallaxOverlay

## 成都/杭州双城漫游 1.18× 前景虚焦檐影视差层（纯矢量绘制，0 KB 贴图增量）：
## - 杭州：西湖垂柳虚焦枝叶、雾气微粒、飞燕/萤火/细雨
## - 成都：锦官翠竹银杏虚焦檐影、暖灯浮尘/萤火/细雨
## - 仅点缀极左上/右上檐角安全带（避开顶栏按钮），lite 档或弹层打开时自动隐藏。

const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")

var city_kind: String = "chengdu"
var time_phase: String = "day"
var host_view: Control = null

var _t: float = 0.0
var _parallax_off: Vector2 = Vector2.ZERO


func _init() -> void:
	name = "CityRoamParallaxOverlay"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 6


func configure(p_city_kind: String, p_phase: String, p_host: Control) -> void:
	city_kind = "hangzhou" if p_city_kind == "hangzhou" else "chengdu"
	time_phase = p_phase if p_phase in ["day", "dusk", "night", "rain"] else "day"
	host_view = p_host
	queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var taps := int(SettingsStore.graphics_profile().get("shadow_taps", 12))
	if taps <= 4:
		return
	_t += delta
	var cam_vec := _sample_host_camera()
	var target := Vector2(-fmod(cam_vec.x * 0.18, 96.0), -fmod(cam_vec.y * 0.08, 24.0))
	_parallax_off = _parallax_off.lerp(target, clampf(delta * 6.0, 0.0, 1.0))
	queue_redraw()


func _sample_host_camera() -> Vector2:
	if host_view == null or not is_instance_valid(host_view):
		return Vector2.ZERO
	var walker: Variant = host_view.get("_town_walker")
	if walker != null and is_instance_valid(walker):
		var ctl: Variant = (walker as Object).get("camera_top_left")
		if ctl is Vector2:
			return ctl as Vector2
	var chart: Variant = host_view.get("_chart")
	if chart != null and is_instance_valid(chart):
		var pan_v: Variant = (chart as Object).get("_pan")
		if pan_v is Vector2:
			return -(pan_v as Vector2)
	var cd_view: Variant = host_view.get("_city_view")
	if cd_view != null and is_instance_valid(cd_view):
		var cd_chart: Node = (cd_view as Node).find_child("ChengduGeographicChart", true, false)
		if cd_chart != null:
			var cp_v: Variant = cd_chart.get("_pan")
			if cp_v is Vector2:
				return -(cp_v as Vector2)
	return Vector2.ZERO


func _is_covered_by_modal() -> bool:
	if host_view == null or not is_instance_valid(host_view):
		return false
	var sheet_v: Variant = host_view.get("_sheet")
	if sheet_v is String and not (sheet_v as String).is_empty():
		return true
	var pop_v: Variant = host_view.get("_more_tools_popover")
	if pop_v is CanvasItem and is_instance_valid(pop_v) and (pop_v as CanvasItem).visible:
		return true
	var cd_view: Variant = host_view.get("_city_view")
	if cd_view != null and is_instance_valid(cd_view):
		var cds: Variant = (cd_view as Object).get("_sheet")
		if cds is String and not (cds as String).is_empty():
			return true
	return false


func _draw() -> void:
	if size.x < 120.0 or size.y < 120.0:
		return
	if int(SettingsStore.graphics_profile().get("shadow_taps", 12)) <= 4:
		return
	if _is_covered_by_modal():
		return
	var w := size.x
	var h := size.y
	var top_anchor_y := 58.0
	var px := _parallax_off.x
	var py := _parallax_off.y
	var on_atlas := false
	if host_view != null and is_instance_valid(host_view) and host_view.has_method("_on_atlas"):
		on_atlas = bool(host_view.call("_on_atlas"))

	if not on_atlas:
		if city_kind == "hangzhou":
			# Soft out-of-focus weeping willow fronds at extreme left & right eaves margins (roam scenes only)
			var willow_col := Color(0.18, 0.34, 0.28, 0.18 if time_phase != "night" else 0.24)
			var leaf_col := Color(0.28, 0.48, 0.36, 0.16 if time_phase != "night" else 0.20)
			for side: float in [-1.0, 1.0]:
				var base_x: float = (14.0 if side < 0.0 else w - 14.0) + px * 0.35
				for fi in 4:
					var sx: float = base_x + side * float(fi) * 26.0 * (-1.0)
					var sway: float = sin(_t * 1.15 + float(fi) * 0.9 + (0.0 if side < 0.0 else 1.7)) * (7.0 + float(fi) * 2.5)
					var len_y: float = 64.0 + float(fi % 2) * 22.0 + (12.0 if fi == 0 else 0.0)
					var p0 := Vector2(sx, top_anchor_y + py * 0.2)
					var p1 := Vector2(sx + sway * 0.5, top_anchor_y + len_y * 0.5 + py * 0.2)
					var p2 := Vector2(sx + sway * 1.25, top_anchor_y + len_y + py * 0.2)
					draw_line(p0, p1, willow_col, 2.0, true)
					draw_line(p1, p2, willow_col, 1.3, true)
					for li in 3:
						var lt: float = 0.28 + float(li) * 0.28
						var lp: Vector2 = p0.lerp(p2, lt)
						var ldir := Vector2(-side * 7.0 + sway * 0.15, 11.0)
						draw_line(lp, lp + ldir, leaf_col, 2.6, true)
		else:
			# Chengdu brocade-city bamboo & golden ginkgo eaves twigs at extreme upper corners (roam scenes only)
			var bamb_col := Color(0.16, 0.30, 0.22, 0.18 if time_phase != "night" else 0.24)
			var ginkgo_col := Color(0.86, 0.64, 0.22, 0.20 if time_phase != "night" else 0.18)
			for side: float in [-1.0, 1.0]:
				var sx0: float = (6.0 if side < 0.0 else w - 6.0) + px * 0.35
				for bi in 3:
					var sway: float = sin(_t * 1.35 + float(bi) * 1.2 + (0.0 if side < 0.0 else 2.1)) * 6.0
					var bx1: float = sx0 - side * (46.0 + float(bi) * 28.0) + sway
					var by1: float = top_anchor_y + 26.0 + float(bi) * 22.0 + py * 0.2
					draw_line(Vector2(sx0, top_anchor_y + float(bi) * 10.0), Vector2(bx1, by1), bamb_col, 2.0, true)
					for li in 3:
						var lp := Vector2(sx0, top_anchor_y + float(bi) * 10.0).lerp(Vector2(bx1, by1), 0.42 + float(li) * 0.26)
						var ld := Vector2(-side * (12.0 + float(li) * 3.0), 8.0 + float(li) * 4.0)
						draw_line(lp, lp + ld, ginkgo_col if (li == 2 and bi != 0) else bamb_col, 2.8, true)

	# Time-phase micro-atmosphere
	if time_phase == "rain":
		for i in 14:
			var rx := fposmod(float(i) * 179.0 - _t * 175.0 + px * 0.8, w + 80.0) - 40.0
			var ry := fposmod(float(i) * 103.0 + _t * 560.0, h + 80.0) - 40.0
			draw_line(Vector2(rx, ry), Vector2(rx - 10.0, ry + 32.0), Color(0.84, 0.93, 1.0, 0.18), 1.15, true)
	elif time_phase == "night":
		for i in 8:
			var fx := fposmod(float(i) * 211.0 + sin(_t * 0.8 + float(i)) * 32.0 + px * 0.5, w * 0.86) + w * 0.07
			var fy := h * (0.24 + float(i % 4) * 0.14) + cos(_t * 1.1 + float(i)) * 18.0
			var fa := 0.24 + 0.52 * (0.5 + 0.5 * sin(_t * 2.4 + float(i) * 1.7))
			draw_circle(Vector2(fx, fy), 5.6, Color(1.0, 0.82, 0.38, fa * 0.20))
			draw_circle(Vector2(fx, fy), 2.0, Color(1.0, 0.94, 0.66, fa * 0.72))
	elif time_phase == "dusk":
		for i in 8:
			var mx := fposmod(float(i) * 199.0 + _t * 22.0 + px * 0.4, w)
			var my := fposmod(float(i) * 127.0 + sin(_t * 0.9 + float(i)) * 22.0, h * 0.78)
			draw_circle(Vector2(mx, my), 4.2, Color(1.0, 0.82, 0.44, 0.14))
			draw_circle(Vector2(mx, my), 1.7, Color(1.0, 0.90, 0.58, 0.34))
	else:
		# Subtle sunlit floating pollen / swallows along upper band
		for i in 2:
			var bx := fposmod(float(i) * 480.0 + _t * (28.0 + float(i) * 9.0) + px * 0.6, w + 140.0) - 70.0
			var by := 98.0 + float(i) * 28.0 + sin(_t * 0.75 + float(i) * 2.1) * 10.0
			var flap := sin(_t * 5.2 + float(i) * 1.8) * 3.8
			var bc := Color(0.18, 0.22, 0.24, 0.38)
			draw_line(Vector2(bx - 6.0, by - flap), Vector2(bx, by), bc, 1.4, true)
			draw_line(Vector2(bx, by), Vector2(bx + 6.0, by - flap), bc, 1.4, true)
