extends "res://scripts/formation_skirmish/trial_formation_view.gd"

var return_button_id := ""


func start_review(rows: Array[Dictionary]) -> void:
	_review_rows.assign(rows)
	_field.present(_battle, false, -1)
	open_trial_result_review(_first_support_moment())
	var close := _review_footer.find_child("CloseFormationReview", true, false) as Button
	close.text = "返回"
	for control: Control in _status.get_parent().get_children():
		if control not in [_title_label, _status, _audio_toggle]:
			control.hide()


func _first_support_moment() -> Vector2i:
	var basket_hit := Vector2i(0, -1)
	var cargo: int = _battle.units.find((_battle as TrialRules).basket)
	for beat in _review_rows.size():
		var events: Array = _review_rows[beat].events
		for index in events.size():
			var event: Dictionary = events[index]
			if event.target != cargo:
				continue
			if event.type == "repair":
				return Vector2i(beat, index)
			if event.type == "hit" and basket_hit.y < 0:
				basket_hit = Vector2i(beat, index)
	return basket_hit


func _title() -> String:
	return "竹径守篓战报"


func _close_review() -> void:
	closed.emit()
