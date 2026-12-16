extends Control
## Stage props follow their map anchors. Only the opening takes a closer view.
const Screen := preload("res://addons/cultivation_mode/shu_opera_screen.gd")
const CHILD := preload("res://assets/art/town_npc_painted/child.png")
const SILK := preload("res://assets/art/town_npc_painted/silk.png")
const COOK := preload("res://assets/art/town_npc_painted/cook.png")
const SCHOLAR := preload("res://assets/art/town_npc_painted/scholar.png")
const FLOWER := preload("res://assets/art/town_npc_painted/flower.png")

signal cue_reached(cue: StringName)

var walker: Control
var flags: Dictionary
var beat: String
var motion := true
var _elapsed := 0.0
var _clock: Dictionary
var _opening := ""
var _screen: Node2D
var _audience: Node2D
var _dialogue_panel: Control
var _court_art_size := Vector2.ZERO
var _cue_pending := false


# Each role has one continuous lamp and puppet clock up to the closing line.
static func performance_beat(node: String) -> String:
	match node:
		"stage_shadow", "stage_lesson":
			return "blades"
		"kitchen_shadow", "kitchen_lesson":
			return "hands"
	return node.trim_suffix("_end")


func setup(host: Control, state: Dictionary, city: Control, moving: bool, clock: Dictionary) -> void:
	walker = city
	flags = state.flags
	var event: Dictionary = state.get("event", {})
	beat = str(event.get("node", ""))
	_clock = clock
	_elapsed = float(clock.get("ambient_elapsed", 0.0))
	var lesson := beat in ["kitchen_lesson", "stage_lesson", "recall_shadow_lesson"] and bool(flags.get("shadow_form_insight", false))
	if event.get("id", "") in ["yard_show", "wharf_visit", "bench_visit"]:
		var part := performance_beat(beat)
		if part in ["first", "hands", "blades"]:
			_opening = part
			_cue_pending = beat == part
	if beat == "recall_shadow_lesson" and lesson:
		_opening = "lesson"
	motion = moving
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	host.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if walker != null:
		if _opening.is_empty():
			host.move_child(self, walker._actors.get_index())
	else:
		host.move_child(self, host.get_node("SceneNameCard").get_index())
		var art := host.get_node("SceneBackground") as TextureRect
		_court_art_size = art.texture.get_size()
	if lesson:
		var seal := Label.new()
		seal.name = "InsightSeal"
		seal.text = "悟得 · 分影析形"
		seal.add_theme_font_size_override("font_size", 29)
		seal.add_theme_color_override("font_color", Color("#fbebca"))
		var ink := StyleBoxFlat.new()
		ink.bg_color = Color("#843f34ed")
		ink.content_margin_left = 14
		ink.content_margin_right = 14
		ink.content_margin_top = 5
		ink.content_margin_bottom = 5
		seal.add_theme_stylebox_override("normal", ink)
		add_child(seal)
		seal.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		seal.offset_left = -107
		seal.offset_top = 78
		seal.rotation = -.025
		var stamp := create_tween()
		seal.modulate.a = 0
		stamp.tween_property(seal, "modulate:a", 1.0, .12)
		stamp.tween_interval(.92)
		stamp.tween_property(seal, "modulate:a", 0.0, .27)
	if (_cue_pending or _opening == "lesson") and not motion and is_zero_approx(float(_clock.get("elapsed", 0.0))):
		# Static opens directly on the legible pose. An existing shot freezes in place.
		_clock["elapsed"] = Screen.HOLD_TIME
	elif not _cue_pending and _opening not in ["", "lesson"]:
		_clock["elapsed"] = maxf(float(_clock.get("elapsed", 0.0)), Screen.HOLD_TIME)
	if not _opening.is_empty() or (walker == null and not flags.get("opera_returned", false)):
		_screen = Screen.new()
		_screen.name = "OperaLinenScreen"
		add_child(_screen)
		if walker == null:
			_audience = Node2D.new()
			_audience.draw.connect(_draw_audience)
			add_child(_audience)
		resized.connect(_present_screen)
		_present_screen()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if is_instance_valid(walker):
		motion = walker.dynamic
		self_modulate = walker._street_atmosphere.paper_tint() if _opening.is_empty() else Color.WHITE
	if motion:
		_elapsed += delta
		_clock["ambient_elapsed"] = _elapsed
		if not _opening.is_empty():
			_clock["elapsed"] = float(_clock.get("elapsed", 0.0)) + delta
		_present_screen()
	if _cue_pending and float(_clock.get("elapsed", 0.0)) >= Screen.GONG_TIME:
		_cue_pending = false
		cue_reached.emit(&"opening_gong")
	if motion or is_instance_valid(walker):
		queue_redraw()


func set_dialogue_panel(panel: Control) -> void:
	_dialogue_panel = panel
	_present_screen()
	queue_redraw()


func _span() -> float:
	return 247.0 if flags.get("opera_screen", false) else 185.0


func _court_transform() -> Transform2D:
	if walker != null:
		var visible_height := size.y * .70
		if is_instance_valid(_dialogue_panel):
			var to_stage := get_global_transform_with_canvas().affine_inverse()
			var panel_top := (to_stage * _dialogue_panel.get_global_transform_with_canvas().origin).y
			if panel_top > 0.0:
				visible_height = minf(size.y, panel_top)
		var unit := minf(size.x / 445.0, visible_height / 164.0)
		var center := Vector2(size.x * .50, visible_height * .94)
		return Transform2D(0.0, Vector2.ONE * unit, 0.0, center)
	# SceneBackground uses centered cover. Anchor both posts to that same painting.
	var cover := maxf(size.x / _court_art_size.x, size.y / _court_art_size.y)
	var art := _court_art_size * cover
	var center := (size - art) * .5 + art * Vector2(.326, .79)
	return Transform2D(0.0, Vector2.ONE * (art.x / 847.0), 0.0, center)


func _present_screen() -> void:
	if not is_instance_valid(_screen):
		return
	var site := _court_transform()
	_screen.position = site.origin
	_screen.scale = Vector2.ONE * site.x.length()
	_screen.present(_span(), flags.get("opera_prepared", false) or not _opening.is_empty(),
		_opening, float(_clock.get("elapsed", 0.0)) if not _opening.is_empty() else _elapsed)
	if is_instance_valid(_audience):
		_audience.transform = site
		_audience.queue_redraw()


func _draw() -> void:
	if size.x < 5.0:
		return
	var shown := bool(flags.get("opera_shown", false)) or beat == "first"
	var cleared := bool(flags.get("opera_returned", false))
	var prepared := bool(flags.get("opera_prepared", false))
	if walker != null and not _opening.is_empty():
		var shade := .55
		draw_rect(Rect2(Vector2.ZERO, size), Color(.18, .14, .17, shade))
	if walker == null and prepared and not cleared:
		draw_rect(Rect2(Vector2.ZERO, size), Color(.20, .23, .24, .07))
		for i in 52:
			var layer := float(i % 3) / 2.0
			var y := fposmod(i * 61.0 + _elapsed * lerpf(90., 147., layer), size.y)
			var x := fposmod(i * 141.0 - y * .18, size.x)
			draw_line(Vector2(x, y), Vector2(x - 2.5 - layer, y + 8. + 4.*layer), Color(.89, .91, .87, .18 + .10*layer), 1.2, true)
	if walker == null or not _opening.is_empty():
		draw_set_transform_matrix(_court_transform())
		_draw_court(prepared, cleared)
		return
	for key: String in ["opera_door", "opera_goods", "opera_bench"]:
		var at: Array = walker.definition.interactions[key].position
		var origin: Vector2 = walker.logical_to_local(Vector2(at[0], at[1]) + Vector2(47, -18))
		var unit: float = walker._map_scale() * .55
		draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE * unit, 0.0, origin))
		match key:
			"opera_bench":
				_bench(Vector2.ZERO, beat in ["names", "list"])
				if flags.get("opera_fold", false) and not cleared and not walker.release_exploration:
					_figure(CHILD, Vector2(35, 1), 51, 2)
				if cleared:
					_flower(Vector2(18, -18))
			"opera_goods":
				if prepared:
					_draw_world_site(shown and (flags.get("opera_bridge", false) or flags.get("opera_split", false)), cleared)
			"opera_door":
				_draw_world_site(shown and flags.get("opera_yard", false), cleared)


func _draw_world_site(lit: bool, cleared: bool) -> void:
	var half := _span() * .38
	for x: float in [-half, half]:
		draw_line(Vector2(x, -115), Vector2(x + 1, 0), Color("#705039"), 3, true)
	if not cleared and not lit:
		# The linen stays furled on its bamboo rail until this site actually performs.
		var cord := Color("#744a36")
		draw_line(Vector2(-half - 4, -110), Vector2(half + 4, -112), cord, 3, true)
		draw_line(Vector2(-half + 2, -106), Vector2(half - 2, -108), Color("#c5ad81"), 5, true)
		for knot in [-.65, .65]:
			var x := half * float(knot)
			draw_line(Vector2(x, -112), Vector2(x - 1, -101), cord, 2, true)
			draw_line(Vector2(x - 1, -101), Vector2(x + 3, -98), cord, 1, true)
	elif not cleared:
		draw_line(Vector2(-half, -110), Vector2(half, -112), Color("#90705c"), 1.8, true)
		var drop := sin(_elapsed * 1.4) * 1.8
		var height := 71.0 if flags.get("opera_prepared", false) else 47.0
		var linen := Color("#dfbd85") if lit else Color("#b9a488")
		var corners := PackedVector2Array([Vector2(-half, -110), Vector2(half, -111),
			Vector2(half + drop, -111 + height), Vector2(-half + drop, -108 + height)])
		draw_colored_polygon(corners, linen)
		corners.append(corners[0])
		draw_polyline(corners, Color("#9b7a58"), 1, true)
	if cleared:
		_flower(Vector2(38, -6))


func _draw_court(prepared: bool, cleared: bool) -> void:
	var half := _span() * .5
	for side in [-1, 1]:
		var foot := Vector2(side * (half + 6.0), 0.0)
		_ground_shadow(foot, Vector2(19.0, 3.2))
		if cleared:
			draw_line(foot, foot + Vector2(-side * 3.0, -131), Color("#684b36"), 3, true)
	if cleared:
		_bench(Vector2(21, 13), false)
		_flower(Vector2(37, -6))
		return
	if walker != null:
		return
	if prepared:
		_bench(Vector2(half * .37, 20), false)
		_bench(Vector2(-half * .59, 32), false)


func _draw_audience() -> void:
	var half := _span() * .5
	_figure(SILK, Vector2(-half - 20.0, 4), 87.0, 3, _audience)
	if _opening.is_empty():
		_figure(CHILD, Vector2(half * .87, 18), 58.0, 2, _audience)
	elif flags.get("opera_role_cook", false):
		_figure(COOK, Vector2(-half * .91, 32), 70.0, 1, _audience)
	else:
		_figure(FLOWER, Vector2(-half * .91, 32), 68.0, 1, _audience)
	if not _opening.is_empty():
		_figure(SCHOLAR, Vector2(half * .88, 32), 67.0, 1, _audience)


func _figure(tex: Texture2D, feet: Vector2, h: float, facing: int, painter: CanvasItem = null) -> void:
	if painter == null:
		painter = self
	_ground_shadow(feet, Vector2(h * .16, h * .037), painter)
	var extent := Vector2(h * 2.0 / 3.0, h)
	painter.draw_texture_rect_region(tex, Rect2(feet - extent * Vector2(.5, .958), extent),
		Rect2(256 * facing, 0, 256, 384), Color("#fff2d9"))


func _ground_shadow(at: Vector2, radii: Vector2, painter: CanvasItem = null) -> void:
	if painter == null:
		painter = self
	for layer in [1.0, .66]:
		var points := PackedVector2Array()
		for i in 16:
			points.append(at + Vector2.from_angle(i * TAU / 16.0) * radii * layer)
		painter.draw_colored_polygon(points, Color(.24, .18, .13, .14))


func _bench(at: Vector2, overturned: bool) -> void:
	var top := at - Vector2(0, 18)
	_ground_shadow(at + Vector2(3, 1), Vector2(34, 4))
	for x in [-24, 27]:
		draw_line(top + Vector2(x, 0), at + Vector2(x - 2, 1), Color("#5c422f"), 3.3, true)
	draw_colored_polygon(PackedVector2Array([top + Vector2(-36, -4), top + Vector2(28, -7),
		top + Vector2(38, -2), top + Vector2(-30, 2)]), Color("#a98561"))
	draw_line(top + Vector2(-30, 2), top + Vector2(38, -2), Color("#624330"), 3, true)
	draw_line(top + Vector2(-31, -2), top + Vector2(27, -5), Color("#c29c72"), 1, true)
	draw_line(top + Vector2(23, -5), top + Vector2(26, 2), Color("#903d32"), 2, true)
	if overturned:
		for i in 8:
			draw_line(top + Vector2(-24 + i * 5, -3), top + Vector2(-22 + i * 5, 0), Color("#362f28"), 1.3, true)


func _flower(at: Vector2) -> void:
	draw_line(at, at + Vector2(-12, -4), Color("#626a49"), 1.6, true)
	draw_circle(at + Vector2(-13, -5), 2.7, Color("#bf6855"), true, -1, true)
