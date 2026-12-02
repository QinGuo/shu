extends "res://scripts/formation_skirmish/south_terrace_courtyard_stage.gd"

const CONTACT_FONT_SIZE := 20
const CONTACT_HEIGHT := 28.0
const CONTACT_MARGIN := 12.0

var _contacts: Array[Dictionary] = []


func _land_staged_attack(attack: Array[Dictionary]) -> void:
	_contacts.clear()
	super._land_staged_attack(attack)


func _record_contact(event: Dictionary, previous := 0, remaining := 0, sweep_label := "") -> void:
	super._record_contact(event, previous, remaining, sweep_label)
	if event.type != "hit" or not (_live_battle or is_replaying_review()) or not _show_contact_plaque(event):
		return
	var target: Dictionary = _battle.units[event.target]
	if target.get("cargo", false) and remaining == 0:
		return

	var parts := PackedStringArray()
	var guarded: int = event.get("guarded", 0)
	var covered: int = event.get("cover", {}).get("amount", 0)
	var lost := previous - remaining
	if guarded > 0:
		parts.append("挡 %d" % guarded)
	if covered > 0:
		parts.append("接应挡 %d" % covered)
	if lost > 0:
		parts.append("−%d" % lost)
	if remaining == 0 and lost > 0:
		parts.append("退阵")
	if parts.is_empty():
		return

	var ink := Color("#ffdf9a") if target.team == 1 else Color("#ffc2a9")
	if remaining == 0:
		ink = Color("#f4a281")
	elif guarded > 0 or covered > 0:
		ink = Color("#b8e7cb")
	_contacts.append({"event": event, "text": " · ".join(parts), "ink": ink})


func _show_contact_plaque(_event: Dictionary) -> bool:
	return true


func _draw_damage_number(canvas: Control, contact: Vector2, elapsed: float, damage: int, ink: Color) -> void:
	if not (_live_battle or is_replaying_review()):
		super._draw_damage_number(canvas, contact, elapsed, damage, ink)


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	if not (_live_battle or is_replaying_review()) or not _attack_landed or _mark_time <= 0.0 \
			or _strike_marks.is_empty() or _contacts.is_empty():
		return
	var occupied: Array[Rect2] = []
	for tag in _tags:
		if tag.visible:
			occupied.append(Rect2(tag.position, tag.size).grow(4.0))
	for index in _actors.size():
		if _actors[index].visible:
			var center := _camera.unproject_position(_actors[index].position + Vector3.UP * 0.58)
			occupied.append(Rect2(center - Vector2(17, 30), Vector2(34, 60)))
	var opacity := minf(_mark_time / 0.24, 1.0)
	var font := get_theme_default_font()
	for contact: Dictionary in _contacts:
		var event: Dictionary = contact.event
		var anchor := _project_cell(event.to, 0.10)
		var from := _project_cell(event.from, 0.10)
		var ink := Color(contact.ink, opacity)
		var wide := font.get_string_size(contact.text, HORIZONTAL_ALIGNMENT_LEFT, -1, CONTACT_FONT_SIZE).x + 22.0
		var badge := _contact_rect(canvas.size, anchor, wide, anchor.x >= from.x, occupied)
		occupied.append(badge.grow(4.0))
		var edge := anchor.clamp(badge.position, badge.end)
		if edge.distance_to(anchor) > 4.0:
			canvas.draw_line(anchor, edge, Color("#28352e", opacity), 4.0, true)
			canvas.draw_line(anchor, edge, ink, 1.5, true)
			canvas.draw_circle(anchor, 2.8, ink, true, -1.0, true)
		_draw_field_caption(canvas, badge.position + Vector2(11, 21), contact.text, ink)


func _contact_rect(bounds: Vector2, anchor: Vector2, wide: float, right: bool, occupied: Array[Rect2]) -> Rect2:
	var top := _caption_top_inset() + CONTACT_MARGIN
	var bottom := maxf(top, bounds.y - CONTACT_HEIGHT - (84.0 if _live_battle else CONTACT_MARGIN))
	var x_limit := maxf(CONTACT_MARGIN, bounds.x - wide - CONTACT_MARGIN)
	var beside_right := anchor.x + 24.0
	var beside_left := anchor.x - wide - 24.0
	var best := Rect2()
	var score := INF
	for y: float in [anchor.y - 20.0, anchor.y + 16.0, anchor.y - 55.0, anchor.y + 49.0]:
		for x: float in ([beside_right, beside_left] if right else [beside_left, beside_right]):
			var corner := Vector2(clampf(x, CONTACT_MARGIN, x_limit), clampf(y, top, bottom))
			var candidate := Rect2(corner, Vector2(wide, CONTACT_HEIGHT))
			var overlap := 0.0
			for used in occupied:
				overlap += candidate.intersection(used).get_area()
			if overlap == 0.0:
				return candidate
			if overlap < score:
				score = overlap
				best = candidate
	return best
