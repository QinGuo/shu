extends "res://scripts/formation_skirmish/duel_formation_view.gd"

var return_button_id := ""


func start_review() -> void:
	_review_rows.assign(_duel.recorded_duel_review)
	_field.present(_duel, false, -1)
	_open_review()
	var back := _review_footer.find_child("CloseFormationReview", true, false) as Button
	back.text = "返回"
	var header := _status.get_parent()
	for control: Control in header.get_children():
		if control not in [_title_label, _status, _audio_toggle]:
			control.hide()
	var first := Review.first_hit(_review_rows)
	var guard := Review.first_stance_block(_review_rows)
	if first != Stage.NO_CELL:
		header.add_child(_button("首次交手", "DuelArchiveFirstHit", _select_review_event.bind(first.x, first.y)))
	if guard == Stage.NO_CELL:
		if first != Stage.NO_CELL:
			_select_review_event(first.x, first.y)
	else:
		var event: Dictionary = _review_rows[guard.x].events[guard.y]
		var caption := "挡下 %d · 回刺" % event.guarded
		header.add_child(_button(caption, "DuelArchiveStanceBlock", _select_review_event.bind(guard.x, guard.y)))
		_select_review_event(guard.x, guard.y)


func _title() -> String:
	return "剑坪首胜战报"


func _close_review() -> void:
	closed.emit()
