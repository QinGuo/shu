extends "res://scripts/formation_skirmish/wooden_formation_view.gd"

var return_button_id := ""


func start_review(rows: Array[Dictionary], topic := "") -> void:
	_review_rows.assign(rows)
	_field.present(_battle, false, -1)
	_open_review()
	var close := _review_footer.find_child("CloseFormationReview", true, false) as Button
	close.text = "返回"
	for control: Control in _status.get_parent().get_children():
		if control not in [_title_label, _status, _audio_toggle]:
			control.hide()
	if not topic.is_empty():
		var moment := _mentor_review_moment(topic)
		if moment != Stage.NO_CELL:
			_select_review_event(moment.x, moment.y)


func _mentor_review_moment(topic: String) -> Vector2i:
	var board := _duel as Wooden
	var charge := board.first_charge
	if topic == "team" and not charge.is_empty():
		var beat := int(charge.beat) - 1
		var index: int = _review_rows[beat].events.find_custom(func(event: Dictionary) -> bool:
			return event.get("charge") == charge.charge and event.index == charge.index and event.to == charge.to)
		if index >= 0:
			return Vector2i(beat, index)
	var fallback := Stage.NO_CELL
	var gate_opened := Stage.NO_CELL
	for beat in _review_rows.size():
		var row: Dictionary = _review_rows[beat]
		for index in row.events.size():
			var event: Dictionary = row.events[index]
			if event.type != "hit":
				continue
			if topic == "blade" and event.index == 0 and event.has("form"):
				return Vector2i(beat, index)
			if topic == "blade" and row.beat == board.gate_broken_beat and board.units[event.target].id == "pine_gate":
				gate_opened = Vector2i(beat, index)
			if topic == "team" and int(event.get("cover", {}).get("amount", 0)) > 0:
				return Vector2i(beat, index)
			var relevant: bool = event.index == (0 if topic == "blade" else 1)
			if relevant and fallback == Stage.NO_CELL:
				fallback = Vector2i(beat, index)
	if gate_opened != Stage.NO_CELL:
		return gate_opened
	return Review.first_hit(_review_rows) if fallback == Stage.NO_CELL else fallback


func _title() -> String:
	return "松院首胜战报" if courtyard_hour.is_empty() else "松院首胜战报 · " + courtyard_hour


func _close_review() -> void:
	closed.emit()
