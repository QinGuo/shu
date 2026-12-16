extends Control
class_name XiakeScenicLivingLayer

## 养成模式通用「水墨活景氛围层」（纯 Control._draw 矢量绘制，100% WebGL2 / 无头安全）：
##   - 根据 scene_id / season_id / tod_id 精准贴合手绘场景地标，绘制：
##     1. 蜀山主廊台 (`cultivation_veranda`)：四季晨昏光束、山间流云带、案头铜炉袅袅青烟、青瓷茶烟、木案暖边反光
##     2. 蜀山五景闲逛 / 剧情剧场 (`stroll_*`)：廊檐灯晕雨涟、松崖云海石灯剑芒、药圃丹鼎蒸汽与飞瀑池漪、竹亭丁达尔光束、茶市六盏灯笼暖晕
##     3. 触发交互风物时在地标原位绽放的联动水墨灵光涟漪

var scene_id: String = "cultivation_veranda"
var season_id: String = "blossom"
var tod_id: String = "morning"
var dock_h: float = 118.0

var _t: float = 0.0
var _burst_timer: float = 0.0
var _burst_norm: Vector2 = Vector2(0.5, 0.5)
var _burst_kind: String = "amber"


func _init() -> void:
	name = "XiakeScenicLivingLayer"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


static func landmark_norm_for(p_scene_id: String) -> Vector2:
	var sid := p_scene_id.to_lower()
	if sid == "cultivation_veranda":
		return Vector2(0.568, 0.725)
	if "corridor" in sid or "tingyu" in sid:
		return Vector2(0.268, 0.275)
	if "pine" in sid or "cliff" in sid or "back_mountain" in sid:
		return Vector2(0.890, 0.600)
	if "herb" in sid:
		return Vector2(0.768, 0.530)
	if "bamboo" in sid:
		return Vector2(0.645, 0.610)
	if "market" in sid or "town" in sid or "street" in sid:
		return Vector2(0.052, 0.430)
	return Vector2(0.50, 0.45)


func configure(p_scene_id: String, p_season_id: String = "blossom", p_tod_id: String = "morning", p_dock_h: float = 118.0) -> void:
	scene_id = p_scene_id if not p_scene_id.is_empty() else "cultivation_veranda"
	season_id = p_season_id if p_season_id in ["blossom", "firefly", "maple", "frost", "rain"] else "blossom"
	tod_id = p_tod_id if p_tod_id in ["morning", "dusk", "night"] else "morning"
	dock_h = maxf(0.0, p_dock_h)
	queue_redraw()


func trigger_burst(norm_pos: Vector2, kind: String = "amber") -> void:
	_burst_norm = Vector2(clampf(norm_pos.x, 0.02, 0.98), clampf(norm_pos.y, 0.02, 0.98))
	_burst_kind = kind
	_burst_timer = 1.45
	queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var dt := minf(delta, 0.1)
	_t += dt
	if _burst_timer > 0.0:
		_burst_timer = maxf(0.0, _burst_timer - dt)
	queue_redraw()


func _beam_color() -> Color:
	if tod_id == "night" or season_id == "frost":
		return Color(0.72, 0.84, 0.98, 1.0)
	if tod_id == "dusk" or season_id == "maple":
		return Color(0.98, 0.70, 0.36, 1.0)
	if season_id == "firefly":
		return Color(0.78, 0.94, 0.70, 1.0)
	if season_id == "rain":
		return Color(0.78, 0.88, 0.92, 1.0)
	return Color(1.0, 0.88, 0.78, 1.0)


func _draw_steam_plume(origin: Vector2, wisps: int, max_h: float, col: Color, seed_offset: float) -> void:
	for wi: int in wisps:
		var phase := fmod(_t * (0.28 + float(wi) * 0.06) + float(wi) / float(maxi(1, wisps)) + seed_offset, 1.0)
		var y_base := origin.y - phase * max_h
		var drift_x := sin(_t * 1.4 + phase * TAU + float(wi) * 1.7) * (5.0 + phase * 11.0)
		var prev := Vector2(origin.x + drift_x * 0.3, y_base + 14.0)
		var segs := 5
		for si: int in range(1, segs + 1):
			var sf := float(si) / float(segs)
			var sy := y_base + 14.0 - sf * 26.0
			var sx := origin.x + drift_x * (0.4 + sf * 0.8) + sin(_t * 2.1 + sf * 3.0 + float(wi)) * (2.5 + sf * 4.0)
			var a := col.a * sin(phase * PI) * (1.0 - sf * 0.45)
			var cur := Vector2(sx, sy)
			draw_line(prev, cur, Color(col.r, col.g, col.b, a), 2.4 - sf * 0.9, true)
			prev = cur


func _draw_lantern_halo(pos: Vector2, base_r: float, col: Color, boost: float) -> void:
	var pulse := 0.88 + 0.12 * sin(_t * 2.3 + pos.x * 0.02)
	var a_mul := clampf(boost, 0.4, 2.2)
	draw_circle(pos, base_r * 2.15 * pulse, Color(col.r, col.g, col.b, 0.055 * a_mul))
	draw_circle(pos, base_r * 1.20 * pulse, Color(col.r, col.g, col.b, 0.115 * a_mul))
	draw_circle(pos, base_r * 0.52 * pulse, Color(1.0, 0.92, 0.72, 0.20 * a_mul))


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 60.0 or h < 60.0:
		return
	var floor_y := maxf(80.0, h - dock_h * 0.85)
	var sid := scene_id.to_lower()
	var night_or_dusk := tod_id in ["dusk", "night"]
	var light_boost := 1.45 if tod_id == "night" else (1.28 if tod_id == "dusk" else 0.85)

	if sid == "cultivation_veranda":
		# 1. Volumetric seasonal + time-of-day light shafts pouring through corridor eaves
		var bc := _beam_color()
		var b_alpha := 0.068 if tod_id == "morning" else (0.075 if tod_id == "dusk" else 0.048)
		var shafts := [
			[0.14, 0.25, 0.36, 0.50, 1.0],
			[0.27, 0.37, 0.50, 0.64, 0.82],
			[0.39, 0.46, 0.63, 0.75, 0.55],
		]
		for sh: Array in shafts:
			var sway := sin(_t * 0.35 + float(sh[0]) * 4.0) * w * 0.008
			var pts := PackedVector2Array([
				Vector2(w * float(sh[0]) + sway, 0.0),
				Vector2(w * float(sh[1]) + sway, 0.0),
				Vector2(w * float(sh[3]) + sway * 1.4, floor_y),
				Vector2(w * float(sh[2]) + sway * 1.4, floor_y),
			])
			draw_colored_polygon(pts, Color(bc.r, bc.g, bc.b, b_alpha * float(sh[4])))

		# 2. Slow-drifting mountain mist ribbons across distant valley peaks behind balustrade
		for mi: int in 4:
			var mf := float(mi) / 3.0
			var mx := fmod(0.18 + mf * 0.26 + _t * (0.009 + mf * 0.003), 1.36) * w - w * 0.18
			var my := h * (0.25 + mf * 0.075) + sin(_t * 0.45 + float(mi) * 1.6) * 8.0
			draw_set_transform(Vector2(mx, my), 0.0, Vector2(3.6, 0.42))
			draw_circle(Vector2.ZERO, minf(w, h) * 0.11, Color(0.92, 0.95, 0.96, 0.065 + mf * 0.015))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# 3. Hand-calibrated desk bronze censer incense smoke + warm ember core
		var censer_pt := Vector2(w * 0.568, h * 0.725)
		_draw_steam_plume(censer_pt, 3, 94.0, Color(0.92, 0.93, 0.95, 0.32), 0.13)
		var ember_a := 0.38 + 0.18 * sin(_t * 2.8)
		draw_circle(censer_pt + Vector2(0.0, 2.0), 4.5, Color(0.98, 0.54, 0.22, ember_a * 0.42))
		draw_circle(censer_pt + Vector2(0.0, 2.0), 1.8, Color(1.0, 0.82, 0.48, ember_a))

		# 4. Celadon teacup delicate rising tea steam
		var cup_pt := Vector2(w * 0.658, h * 0.752)
		_draw_steam_plume(cup_pt, 2, 48.0, Color(0.96, 0.98, 0.96, 0.24), 0.57)

		# 5. Subtle warm amber rim specular along carved veranda desk edge
		var rim_col := Color(0.98, 0.76, 0.42) if not (tod_id == "night") else Color(0.76, 0.86, 1.0)
		var rim_a := 0.08 if tod_id == "morning" else 0.13
		draw_rect(Rect2(w * 0.10, h * 0.772, w * 0.80, 3.0), Color(rim_col.r, rim_col.g, rim_col.b, rim_a))

	elif "corridor" in sid or "tingyu" in sid:
		# Painted eaves hanging lantern halo
		_draw_lantern_halo(Vector2(w * 0.268, h * 0.275), minf(w, h) * 0.062, Color(1.0, 0.66, 0.26), light_boost)
		# Wet-slate courtyard rain ripples on right stone terrace
		for ri: int in 5:
			var rph := fmod(_t * 0.55 + float(ri) * 0.21, 1.0)
			var rx := w * (0.55 + float(ri) * 0.082)
			var ry := h * (0.76 + float(ri % 3) * 0.048)
			var rrad := 5.0 + rph * 22.0
			draw_set_transform(Vector2(rx, ry), 0.0, Vector2(1.4, 0.42))
			draw_arc(Vector2.ZERO, rrad, 0.0, TAU, 24, Color(0.84, 0.94, 0.96, (1.0 - rph) * 0.28), 1.3, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Drifting valley mist across right mountain gap
		for vi: int in 3:
			var vx := fmod(0.62 + float(vi) * 0.16 + _t * 0.012, 1.18) * w
			var vy := h * (0.31 + float(vi) * 0.08) + sin(_t * 0.5 + float(vi)) * 6.0
			draw_set_transform(Vector2(vx, vy), 0.0, Vector2(2.8, 0.45))
			draw_circle(Vector2.ZERO, minf(w, h) * 0.09, Color(0.92, 0.96, 0.96, 0.075))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	elif "pine" in sid or "cliff" in sid or "back_mountain" in sid:
		# Slow-rolling cloud sea beneath precipice
		for ci: int in 5:
			var cf := float(ci) / 4.0
			var cx := fmod(0.06 + cf * 0.22 + _t * (0.011 + cf * 0.004), 1.25) * w - w * 0.12
			var cy := h * (0.54 + cf * 0.075) + sin(_t * 0.4 + float(ci) * 1.4) * 9.0
			draw_set_transform(Vector2(cx, cy), 0.0, Vector2(3.4, 0.48))
			draw_circle(Vector2.ZERO, minf(w, h) * 0.11, Color(0.96, 0.95, 0.92, 0.09))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Stone lantern warm flame glow on right cliff
		_draw_lantern_halo(Vector2(w * 0.915, h * 0.635), minf(w, h) * 0.045, Color(1.0, 0.68, 0.28), light_boost * 1.1)
		# Subtle jade-gold sword-intent shimmer motes along ancient stone stele
		for si: int in 6:
			var sph := fmod(_t * 0.26 + float(si) * 0.17, 1.0)
			var sx := w * (0.835 + float(si % 3) * 0.018) + sin(_t * 1.8 + float(si)) * 4.0
			var sy := h * 0.66 - sph * h * 0.22
			var sa := sin(sph * PI) * 0.42
			draw_circle(Vector2(sx, sy), 2.4, Color(0.72, 0.94, 0.88, sa))

	elif "herb" in sid:
		# Two diagonal sunlight shafts washing across terraced herb fields
		var hb_col := _beam_color()
		for bi: int in 2:
			var sway_h := sin(_t * 0.4 + float(bi)) * 10.0
			var x0 := w * (0.06 + float(bi) * 0.22) + sway_h
			var pts := PackedVector2Array([
				Vector2(x0, 0.0),
				Vector2(x0 + w * 0.13, 0.0),
				Vector2(x0 + w * 0.34, floor_y),
				Vector2(x0 + w * 0.16, floor_y),
			])
			draw_colored_polygon(pts, Color(hb_col.r, hb_col.g, hb_col.b, 0.055 if night_or_dusk else 0.068))
		# Bronze alchemy cauldron rising herbal steam plume
		_draw_steam_plume(Vector2(w * 0.768, h * 0.510), 4, 110.0, Color(0.95, 0.98, 0.94, 0.34), 0.27)
		# Emerald pool & waterfall ripples
		for wi: int in 4:
			var wph := fmod(_t * 0.62 + float(wi) * 0.25, 1.0)
			var wx := w * (0.81 + float(wi % 2) * 0.07)
			var wy := h * (0.76 + float(wi) * 0.025)
			draw_set_transform(Vector2(wx, wy), 0.0, Vector2(1.5, 0.44))
			draw_arc(Vector2.ZERO, 6.0 + wph * 26.0, 0.0, TAU, 24, Color(0.76, 0.96, 0.92, (1.0 - wph) * 0.32), 1.4, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	elif "bamboo" in sid:
		# 3 angled Tyndall sunbeams pouring through bamboo canopy onto Go pavilion
		var bcol := _beam_color()
		for bi: int in 3:
			var sway_b := sin(_t * 0.38 + float(bi) * 1.1) * 12.0
			var bx0 := w * (0.20 + float(bi) * 0.11) + sway_b
			var pts := PackedVector2Array([
				Vector2(bx0, 0.0),
				Vector2(bx0 + w * 0.09, 0.0),
				Vector2(bx0 + w * 0.32, floor_y),
				Vector2(bx0 + w * 0.19, floor_y),
			])
			draw_colored_polygon(pts, Color(bcol.r, bcol.g, bcol.b, 0.062))
		# Floating sunlit dust motes inside bamboo sunbeams
		for di: int in 12:
			var du := 0.34 + float(di % 4) * 0.085 + sin(_t * 0.65 + float(di)) * 0.015
			var dv := 0.22 + float(di / 4) * 0.18 + cos(_t * 0.55 + float(di) * 1.3) * 0.025
			var da := 0.24 + 0.22 * sin(_t * 2.0 + float(di) * 0.9)
			draw_circle(Vector2(du * w, dv * h), 2.1, Color(1.0, 0.94, 0.72, da))

	elif "market" in sid or "town" in sid or "street" in sid:
		# 6 eaves lanterns synced warm breathing halos
		var lanterns := [
			Vector2(0.052, 0.430),
			Vector2(0.237, 0.480),
			Vector2(0.038, 0.080),
			Vector2(0.962, 0.410),
			Vector2(0.735, 0.480),
			Vector2(0.953, 0.060),
		]
		for lp: Vector2 in lanterns:
			_draw_lantern_halo(Vector2(w * lp.x, h * lp.y), minf(w, h) * 0.048, Color(1.0, 0.66, 0.24), light_boost)
		# Subtle tea-stall warm steam on left street shop
		_draw_steam_plume(Vector2(w * 0.135, h * 0.560), 2, 56.0, Color(0.98, 0.94, 0.86, 0.24), 0.41)

	# 7. Interactive landmark activation burst ring
	if _burst_timer > 0.0:
		var prog := 1.0 - (_burst_timer / 1.45)
		var alpha := sin(prog * PI)
		var b_center := Vector2(_burst_norm.x * w, _burst_norm.y * h)
		var pcol := Color("#ffd97d")
		if _burst_kind == "jade" or _burst_kind == "steam" or _burst_kind == "bamboo":
			pcol = Color("#8eeec0")
		elif _burst_kind == "stele" or _burst_kind == "ripple":
			pcol = Color("#7ae2ff")
		draw_arc(b_center, 12.0 + prog * 68.0, 0.0, TAU, 32, Color(pcol.r, pcol.g, pcol.b, alpha * 0.75), 2.4, true)
		draw_arc(b_center, 6.0 + prog * 38.0, 0.0, TAU, 24, Color(1.0, 0.98, 0.90, alpha * 0.62), 1.6, true)
		for si: int in 6:
			var ang := float(si) * (TAU / 6.0) + prog * 1.5
			var s_pt := b_center + Vector2(cos(ang), sin(ang) * 0.72) * (12.0 + prog * 52.0)
			draw_circle(s_pt, 3.4 * (1.0 - prog * 0.45), Color(pcol.r, pcol.g, pcol.b, alpha * 0.88))
