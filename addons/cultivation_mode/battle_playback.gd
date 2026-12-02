extends Control
## Display the rules' ordered results on a transient board. No session reference.

signal frame_changed(state: Dictionary, moving: Array[String], caption: String)
signal finished

const INK := Color("#20342e")
const PAPER := Color("#f3e5c8")
const JADE := Color("#5f8676")
const RUST := Color("#a75242")
const GOLD := Color("#dfb36c")
const DURATIONS := {
	"move": 0.27, "push": 0.30, "swap": 0.32, "attack": 0.23,
	"damage": 0.31, "barricade_damage": 0.31, "guard": 0.29, "interrupt": 0.29,
	"cover": 0.29,
	"repair": 0.34, "check_step": 0.31, "familiar_step": 0.32,
}

var tiles: Dictionary = {}
var skills: Dictionary = {}
var token_renderer: Callable
var visual_state: Dictionary = {}
var current_event: Dictionary = {}
var _tween: Tween
var _progress := 0.0


func is_playing() -> bool:
	return _tween != null


func play(before: Dictionary, events: Array) -> bool:
	var cues := events.filter(func(event: Dictionary) -> bool: return DURATIONS.has(event.type))
	if cues.is_empty() or is_playing():
		return false
	visual_state = before.duplicate(true)
	show()
	_tween = create_tween()
	for event: Dictionary in cues:
		_tween.tween_callback(_start_cue.bind(event))
		_tween.tween_method(_set_progress, 0.0, 1.0, DURATIONS[event.type])
		_tween.tween_callback(_finish_cue.bind(event))
	_tween.finished.connect(_complete)
	return true


func skip() -> void:
	if not is_playing():
		return
	_tween.kill()
	_complete()


func _start_cue(event: Dictionary) -> void:
	current_event = event
	_progress = 0.0
	var moving: Array[String] = []
	var attacker := _unit(str(event.unit_id))
	var target := _target(str(event.get("target_id", "")))
	var caption := ""
	match event.type:
		"move":
			moving.append(event.unit_id)
			caption = "%s · 移步" % attacker.name
		"push":
			moving.append(event.target_id)
			caption = "%s · 被击退" % target.name if int(event.amount) > 0 else "%s · 退路受阻" % target.name
		"swap":
			moving.assign([event.unit_id, event.target_id])
			caption = "%s与%s · 换位" % [attacker.name, target.name]
		"attack":
			var skill: Dictionary = skills.get(event.get("skill_id", ""), {})
			var label := str(skill.get("label", "出招"))
			if skill.is_empty():
				for plan: Dictionary in visual_state.plans:
					if plan.unit_id == event.unit_id:
						label = plan.label
						break
			caption = "%s · %s" % [attacker.name, label]
		"damage", "barricade_damage":
			target.hp = maxi(0, int(target.hp) - int(event.amount))
			caption = "%s · 受击 %d" % [target.name, event.amount]
			if event.has("absorbed"):
				target.erase("cover")
				caption += " · 护篓挡下 %d" % event.absorbed
		"guard":
			caption = "%s · 贯通守势" % target.name if event.get("source") == "varied_forms" else "%s · 守势" % target.name
		"familiar_step":
			caption = "%s · 熟招再移一步" % attacker.name
		"cover":
			target["cover"] = event.amount
			caption = "%s · 护篓" % attacker.name
		"repair":
			target.hp = mini(int(target.max_hp), int(target.hp) + int(event.amount))
			caption = "%s · 恢复 %d" % [target.name, event.amount]
		"interrupt":
			caption = "%s · 来势被截断" % target.name
		"check_step":
			caption = "%s · 停在原地出招" % target.name
	frame_changed.emit(visual_state, moving, caption)
	queue_redraw()


func _finish_cue(event: Dictionary) -> void:
	match event.type:
		"move":
			var actor := _unit(event.unit_id)
			actor.pos = event.to
		"push":
			var target := _unit(event.target_id)
			target.pos = event.to
		"swap":
			var actor := _unit(event.unit_id)
			var target := _unit(event.target_id)
			actor.pos = event.to
			target.pos = event.from


func _complete() -> void:
	if not is_playing():
		return
	_tween = null
	current_event = {}
	visual_state = {}
	hide()
	finished.emit()


func _set_progress(progress: float) -> void:
	_progress = progress
	queue_redraw()


func _draw() -> void:
	if current_event.is_empty():
		return
	var cue := current_event
	match cue.type:
		"move":
			_draw_token(_unit(cue.unit_id), _point_on_path(cue.path))
		"push":
			_draw_token(_unit(cue.target_id), _point_on_path([cue.from, cue.to]))
		"swap":
			_draw_token(_unit(cue.unit_id), _point_on_path([cue.from, cue.to]) + Vector2(0, -18 * sin(_progress * PI)))
			_draw_token(_unit(cue.target_id), _point_on_path([cue.to, cue.from]) + Vector2(0, 18 * sin(_progress * PI)))
		"attack":
			_draw_strike(cue)
		"damage", "barricade_damage":
			var target := _target(cue.target_id)
			var message := "−%d" % cue.amount if int(cue.amount) > 0 else "挡下"
			_draw_stamp(target.pos, message, RUST)
		"guard":
			_draw_stamp(_target(cue.target_id).pos, "守势", JADE)
		"familiar_step":
			_draw_stamp(_unit(cue.unit_id).pos, "再移一步", JADE)
		"cover":
			_draw_stamp(_target(cue.target_id).pos, "护篓", JADE)
		"repair":
			_draw_stamp(_target(cue.target_id).pos, "+%d" % cue.amount, JADE)
		"interrupt":
			_draw_stamp(_target(cue.target_id).pos, "截势", RUST)
		"check_step":
			_draw_stamp(_target(cue.target_id).pos, "停步", JADE)


func _draw_strike(event: Dictionary) -> void:
	var alpha := 1.0 - _progress * 0.72
	var from := _cell_rect(event.from).get_center()
	var color := Color(GOLD, alpha)
	if event.cells.is_empty():
		draw_arc(from, 30.0 + _progress * 13, -0.4, PI * 0.94, 20, color, 3.0, true)
		return
	for cell: Array in event.cells:
		var rect := _cell_rect(cell).grow(-4.0)
		draw_rect(rect, Color(RUST, 0.22 * alpha))
		draw_rect(rect, Color(RUST, alpha), false, 3.0, true)
	var dest := _cell_rect(event.get("effect_to", event.to)).get_center()
	var edge := from.lerp(dest, ease(_progress, 0.45))
	draw_line(from, edge, Color(RUST, alpha), 7.0, true)
	draw_line(from, edge, color, 3.0, true)


func _draw_stamp(cell: Array, message: String, ink: Color) -> void:
	var rect := _cell_rect(cell)
	var center := rect.get_center() + Vector2(0, -23 - 22 * _progress)
	var alpha := 1.0 - maxf(0.0, _progress - 0.60)
	draw_arc(rect.get_center(), 21.0 + 25 * _progress, -0.1, TAU - 0.1, 26, Color(ink, alpha * 0.72), 3.0, true)
	var body := Rect2(center - Vector2(30, 14), Vector2(60, 28))
	draw_rect(body, Color(INK, alpha))
	draw_rect(body, Color(ink, alpha), false, 2.0)
	_draw_line(center + Vector2(0, 6), message, 17, Color(PAPER, alpha))


func _draw_token(member: Dictionary, center: Vector2) -> void:
	if token_renderer.is_valid() and token_renderer.call(self, member, center):
		return
	var rect := Rect2(center - Vector2(54, 26), Vector2(108, 52))
	draw_rect(Rect2(rect.position + Vector2(2, 5), rect.size), Color(INK, 0.35))
	draw_rect(rect, JADE.darkened(0.35) if member.team == "player" else RUST.darkened(0.35))
	draw_rect(rect, GOLD, false, 2.0)
	_draw_line(center + Vector2(0, -2), member.name, 17, PAPER)
	_draw_line(center + Vector2(0, 18), "%d/%d" % [member.hp, member.max_hp], 14, PAPER)


func _draw_line(center: Vector2, message: String, font_size: int, color: Color) -> void:
	var font := get_theme_default_font()
	var width := font.get_string_size(message, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, center - Vector2(width * 0.5, 0), message, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _point_on_path(path: Array) -> Vector2:
	var last := path.size() - 1
	var step := _progress * last
	var index := mini(floori(step), last - 1)
	return _cell_rect(path[index]).get_center().lerp(_cell_rect(path[index + 1]).get_center(), step - index)


func _cell_rect(cell: Array) -> Rect2:
	var tile: Control = tiles["%d,%d" % cell]
	var rect := tile.get_global_rect()
	rect.position -= global_position
	return rect


func _unit(id: String) -> Dictionary:
	for member: Dictionary in visual_state.units:
		if member.id == id:
			return member
	return {}


func _target(id: String) -> Dictionary:
	if id == "objective":
		return visual_state.objective
	for barricade: Dictionary in visual_state.barricades:
		if barricade.id == id:
			return barricade
	return _unit(id)
