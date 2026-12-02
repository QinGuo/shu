extends "res://scripts/formation_skirmish/courtyard_portrayal_stage.gd"

var _replayed_miss: Dictionary = {}


func _contact_effect(hit: Dictionary, form: String, remaining: int) -> Dictionary:
	var contact := super._contact_effect(hit, form, remaining)
	if not contact.is_empty() and hit.get("charge") == "release":
		contact.charge_dust = true
	return contact


func _land_missed_charge(event: Dictionary) -> void:
	super._land_missed_charge(event)
	if is_replaying_review():
		_replayed_miss = event
	if _contact_effects != null:
		var origin := _world_position(event.to)
		var direction := (_world_position(event.to) - _world_position(event.from)).normalized()
		_contact_effects.play([{"origin": origin, "direction": direction,
			"charge_dust": true, "charge_miss": true}])


func can_replay_support(event: Dictionary) -> bool:
	return (event.get("charge") == "miss" and _has_wheeled_charge(event)) or super.can_replay_support(event)


func show_review(frame: Dictionary) -> void:
	_replayed_miss = {}
	super.show_review(frame)


func _show_contact_plaque(event: Dictionary) -> bool:
	return event.get("charge") != "release"


func _draw_strikes(canvas: Control) -> void:
	super._draw_strikes(canvas)
	if not is_replaying_review():
		return
	if not _replayed_miss.is_empty():
		_draw_charge_tile(canvas, _replayed_miss)
	elif _attack_landed and _mark_time > 0.0 and not _strike_marks.is_empty():
		if _strike_marks[0].get("charge") == "release":
			_draw_charge_tile(canvas, _strike_marks[0])


func _draw_charge_tile(canvas: Control, cue: Dictionary, occupant: int = -1) -> void:
	if cue.charge not in ["release", "miss"] or (not _review_frame.is_empty() and not is_replaying_review()):
		super._draw_charge_tile(canvas, cue, occupant)
		return
	var landed: bool = cue.charge == "release"
	var damage := int(cue.get("damage", 0))
	var ink := HIT_INK if damage > 0 else (GUARD_INK if landed else OBSTRUCTION_INK)
	_draw_cell_corners(canvas, cue.to, ink)
	var copy := "冲空"
	if landed:
		var name_text := str(_battle.units[cue.target].short_name)
		var absorbed := _absorbed_damage(cue)
		copy = "%s  −%d" % [name_text, damage] if damage > 0 else name_text
		if absorbed > 0:
			copy += " · 挡 %d" % absorbed
	_draw_tile_caption(canvas, cue.to, copy, ink)
