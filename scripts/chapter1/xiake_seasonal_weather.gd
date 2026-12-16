extends Control
class_name XiakeSeasonalWeather

## 三旬时令动态氛围层（纯 Control._draw 矢量绘制，100% WebGL2 / 无头环境安全）：
##   - 上旬 (`rain`)：细雨微澜 + 地面浅漪 + 廊檐水汽
##   - 中旬 (`maple`)：秋枫浮光 + 飘落红枫叶 + 金尘暖斑
##   - 下旬 (`frost`)：霜夜飞絮 + 六瓣冰晶微雪 + 檐角灯笼暖晕

const MonthDirector := preload("res://scripts/chapter1/xiake_month_director.gd")

var season_mode: String = "rain"
var intensity: float = 1.0
var show_lantern_glow: bool = true

var _particles: Array[Dictionary] = []
var _time_acc: float = 0.0
var _seeded_mode: String = ""


func _init() -> void:
	name = "XiakeSeasonalWeather"
	mouse_filter = Control.MOUSE_FILTER_IGNORE


static func season_for_state(state: Dictionary) -> String:
	if state.is_empty():
		return "rain"
	if MonthDirector.is_year_mode(state):
		var ymeta := MonthDirector.turn_meta_for_state(state)
		return str(ymeta.get("weather_id", "blossom"))
	if MonthDirector.is_month_mode(state):
		var cur_t := MonthDirector.current_turn(state)
		var meta := MonthDirector.turn_meta(cur_t)
		var xun_i := int(meta.get("xun_idx", 0))
		if xun_i == 0:
			return "rain"
		if xun_i == 1:
			return "maple"
		return "frost"
	var day_n := int(state.get("day", 1))
	if day_n <= 1:
		return "rain"
	if day_n == 2:
		return "maple"
	return "frost"


static func season_label(mode: String) -> String:
	match mode:
		"blossom":
			return "春 · 落花微风"
		"firefly":
			return "夏 · 微光林间"
		"maple":
			return "秋 · 红枫浮光"
		"frost":
			return "冬 · 霜雪夜影"
		_:
			return "上旬 · 细雨微澜"


func configure(mode: String, p_intensity := 1.0, p_lantern_glow := true) -> void:
	var norm_mode := mode if mode in ["rain", "maple", "frost", "blossom", "firefly"] else "rain"
	intensity = clampf(p_intensity, 0.25, 1.5)
	show_lantern_glow = p_lantern_glow
	if _seeded_mode != norm_mode or _particles.is_empty():
		season_mode = norm_mode
		_seeded_mode = norm_mode
		_seed_particles()
	else:
		season_mode = norm_mode
	queue_redraw()


func _seed_particles() -> void:
	_particles.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = ("xiake_weather_" + season_mode).hash()
	match season_mode:
		"rain":
			for _i in 42:
				_particles.append({
					"kind": "drop",
					"u": rng.randf(),
					"v": rng.randf(),
					"speed": rng.randf_range(0.55, 0.92),
					"len": rng.randf_range(16.0, 30.0),
					"alpha": rng.randf_range(0.14, 0.34),
				})
			for _j in 8:
				_particles.append({
					"kind": "ripple",
					"u": rng.randf_range(0.12, 0.88),
					"v": rng.randf_range(0.70, 0.90),
					"phase": rng.randf(),
					"speed": rng.randf_range(0.45, 0.78),
				})
		"maple":
			var cols := [Color("#c8422c"), Color("#df6d2d"), Color("#e6a23c"), Color("#b53528")]
			for idx_m in 24:
				_particles.append({
					"kind": "leaf",
					"u": rng.randf(),
					"v": rng.randf(),
					"speed": rng.randf_range(0.055, 0.115),
					"sway_a": rng.randf_range(0.015, 0.038),
					"sway_f": rng.randf_range(1.2, 2.5),
					"phase": rng.randf() * TAU,
					"scale": rng.randf_range(5.5, 10.5),
					"rot": rng.randf() * TAU,
					"rot_v": rng.randf_range(-1.8, 1.8),
					"col": cols[idx_m % cols.size()],
				})
			for _k in 14:
				_particles.append({
					"kind": "mote",
					"u": rng.randf(),
					"v": rng.randf_range(0.08, 0.72),
					"phase": rng.randf() * TAU,
					"r": rng.randf_range(1.6, 3.4),
				})
		"frost":
			for _f in 34:
				_particles.append({
					"kind": "flake",
					"u": rng.randf(),
					"v": rng.randf(),
					"speed": rng.randf_range(0.040, 0.088),
					"sway_a": rng.randf_range(0.008, 0.024),
					"phase": rng.randf() * TAU,
					"r": rng.randf_range(2.2, 5.2),
					"alpha": rng.randf_range(0.28, 0.68),
				})
		"blossom":
			var bcols := [Color("#f2b6be"), Color("#f8ced4"), Color("#e89aa8"), Color("#fff0f2")]
			for idx_b in 26:
				_particles.append({
					"kind": "petal",
					"u": rng.randf(),
					"v": rng.randf(),
					"speed": rng.randf_range(0.045, 0.095),
					"sway_a": rng.randf_range(0.015, 0.036),
					"sway_f": rng.randf_range(1.1, 2.2),
					"phase": rng.randf() * TAU,
					"scale": rng.randf_range(4.5, 8.5),
					"rot": rng.randf() * TAU,
					"rot_v": rng.randf_range(-1.6, 1.6),
					"col": bcols[idx_b % bcols.size()],
				})
		"firefly":
			for _ff in 26:
				_particles.append({
					"kind": "firefly",
					"u": rng.randf(),
					"v": rng.randf_range(0.15, 0.88),
					"phase": rng.randf() * TAU,
					"speed": rng.randf_range(0.5, 1.1),
					"r": rng.randf_range(2.2, 4.6),
				})


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time_acc += delta
	for p: Dictionary in _particles:
		var kind := str(p.get("kind", ""))
		match kind:
			"drop":
				var v := float(p["v"]) + float(p["speed"]) * delta
				var u := float(p["u"]) - float(p["speed"]) * 0.16 * delta
				if v > 1.04:
					v = -0.05
				if u < -0.04:
					u += 1.08
				p["v"] = v
				p["u"] = u
			"ripple":
				p["phase"] = fmod(float(p["phase"]) + float(p["speed"]) * delta, 1.0)
			"leaf":
				var vl := float(p["v"]) + float(p["speed"]) * delta
				var ul := float(p["u"]) + float(p["speed"]) * 0.35 * delta
				if vl > 1.06:
					vl = -0.06
				if ul > 1.06:
					ul = -0.06
				p["v"] = vl
				p["u"] = ul
				p["rot"] = float(p["rot"]) + float(p["rot_v"]) * delta
			"flake":
				var vf := float(p["v"]) + float(p["speed"]) * delta
				if vf > 1.05:
					vf = -0.05
				p["v"] = vf
			"petal":
				var vp := float(p["v"]) + float(p["speed"]) * delta
				var up := float(p["u"]) + float(p["speed"]) * 0.28 * delta
				if vp > 1.05:
					vp = -0.05
				if up > 1.05:
					up = -0.05
				p["v"] = vp
				p["u"] = up
				p["rot"] = float(p["rot"]) + float(p["rot_v"]) * delta
			"firefly":
				p["phase"] = float(p["phase"]) + float(p["speed"]) * delta
	queue_redraw()


func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 24.0 or h < 24.0:
		return

	match season_mode:
		"rain":
			draw_rect(Rect2(0.0, 0.0, w, h * 0.34), Color(0.14, 0.24, 0.28, 0.08 * intensity))
			draw_rect(Rect2(0.0, h * 0.68, w, h * 0.32), Color(0.10, 0.18, 0.22, 0.10 * intensity))
			for p: Dictionary in _particles:
				var kind := str(p.get("kind", ""))
				if kind == "drop":
					var px := float(p["u"]) * w
					var py := float(p["v"]) * h
					var dlen := float(p["len"])
					var a := float(p["alpha"]) * intensity
					draw_line(Vector2(px, py), Vector2(px - dlen * 0.22, py + dlen), Color(0.84, 0.92, 0.96, a), 1.3)
				elif kind == "ripple":
					var ph := float(p["phase"])
					var rx := float(p["u"]) * w
					var ry := float(p["v"]) * h
					var rad := 4.0 + ph * 16.0
					var ra := (1.0 - ph) * 0.26 * intensity
					draw_arc(Vector2(rx, ry), rad, 0.0, TAU, 20, Color(0.84, 0.94, 0.96, ra), 1.1, true)
		"maple":
			draw_rect(Rect2(0.0, 0.0, w, h * 0.42), Color(0.96, 0.68, 0.34, 0.07 * intensity))
			for p: Dictionary in _particles:
				var kind_m := str(p.get("kind", ""))
				if kind_m == "mote":
					var mx := (float(p["u"]) + sin(_time_acc * 0.7 + float(p["phase"])) * 0.015) * w
					var my := (float(p["v"]) + cos(_time_acc * 0.5 + float(p["phase"])) * 0.012) * h
					var ma := (0.20 + 0.16 * sin(_time_acc * 1.8 + float(p["phase"]))) * intensity
					draw_circle(Vector2(mx, my), float(p["r"]), Color(1.0, 0.88, 0.58, ma))
				elif kind_m == "leaf":
					var sway := sin(_time_acc * float(p["sway_f"]) + float(p["phase"])) * float(p["sway_a"])
					var lx := (float(p["u"]) + sway) * w
					var ly := float(p["v"]) * h
					var sc := float(p["scale"])
					var rot := float(p["rot"])
					var c: Color = p["col"] as Color
					var lcol := Color(c.r, c.g, c.b, 0.78 * intensity)
					var pts := PackedVector2Array([
						Vector2(0.0, -sc),
						Vector2(sc * 0.72, -sc * 0.18),
						Vector2(0.0, sc * 0.95),
						Vector2(-sc * 0.72, -sc * 0.18),
					])
					draw_set_transform(Vector2(lx, ly), rot, Vector2(1.0, 0.76))
					draw_colored_polygon(pts, lcol)
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"frost":
			draw_rect(Rect2(0.0, 0.0, w, h * 0.40), Color(0.14, 0.22, 0.36, 0.10 * intensity))
			for p: Dictionary in _particles:
				var sway_f := sin(_time_acc * 1.1 + float(p["phase"])) * float(p["sway_a"])
				var fx := (float(p["u"]) + sway_f) * w
				var fy := float(p["v"]) * h
				var fr := float(p["r"])
				var fa := float(p["alpha"]) * intensity
				var fcol := Color(0.88, 0.96, 1.0, fa)
				draw_circle(Vector2(fx, fy), fr * 0.55, Color(0.95, 0.98, 1.0, fa * 0.65))
				if fr >= 3.4:
					for ray in 3:
						var ang := _time_acc * 0.5 + float(ray) * (PI / 3.0)
						var dvec := Vector2(cos(ang), sin(ang)) * fr
						draw_line(Vector2(fx, fy) - dvec, Vector2(fx, fy) + dvec, fcol, 1.0)
		"blossom":
			draw_rect(Rect2(0.0, 0.0, w, h * 0.36), Color(0.96, 0.78, 0.82, 0.06 * intensity))
			for p: Dictionary in _particles:
				var sway_p := sin(_time_acc * float(p["sway_f"]) + float(p["phase"])) * float(p["sway_a"])
				var px := (float(p["u"]) + sway_p) * w
				var py := float(p["v"]) * h
				var sc := float(p["scale"])
				var pc: Color = p["col"] as Color
				draw_set_transform(Vector2(px, py), float(p["rot"]), Vector2(1.0, 0.68))
				draw_circle(Vector2.ZERO, sc * 0.55, Color(pc.r, pc.g, pc.b, 0.78 * intensity))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"firefly":
			draw_rect(Rect2(0.0, 0.0, w, h * 0.38), Color(0.24, 0.42, 0.30, 0.06 * intensity))
			for p: Dictionary in _particles:
				var ph := float(p["phase"])
				var fx := (float(p["u"]) + sin(ph * 0.7) * 0.025) * w
				var fy := (float(p["v"]) + cos(ph * 0.9) * 0.022) * h
				var glow := (0.30 + 0.55 * (0.5 + 0.5 * sin(ph * 2.1))) * intensity
				var r_f := float(p["r"])
				draw_circle(Vector2(fx, fy), r_f * 2.2, Color(0.88, 0.96, 0.46, glow * 0.25))
				draw_circle(Vector2(fx, fy), r_f, Color(0.98, 0.94, 0.52, glow))

	if show_lantern_glow:
		var pulse := 0.85 + 0.15 * sin(_time_acc * 2.4)
		var l_pos := Vector2(w - 56.0, minf(h * 0.30, 130.0))
		draw_circle(l_pos, 96.0 * pulse, Color(0.96, 0.42, 0.18, 0.055 * intensity))
		draw_circle(l_pos, 54.0 * pulse, Color(1.0, 0.62, 0.26, 0.085 * intensity))
		draw_circle(l_pos, 26.0 * pulse, Color(1.0, 0.82, 0.48, 0.115 * intensity))
