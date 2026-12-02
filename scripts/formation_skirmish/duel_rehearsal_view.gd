extends "res://scripts/formation_skirmish/duel_formation_view.gd"

signal formal_requested(plan: Dictionary)

var formal_caption := ""
var _guard_review: Button
var _guard_event := Vector2i(-1, -1)
var _opened_guard_review := false


func _init() -> void:
	practice_mode = true
	practice_lane_switch = false


func _ready() -> void:
	super._ready()
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	_battle_footer.add_child(actions)
	_battle_footer.move_child(actions, _start.get_parent().get_index())
	_guard_review = _button("", "FirstDuelRehearsalGuardReview", _open_guard_review)
	_guard_review.hide()
	actions.add_child(_guard_review)
	actions.add_spacer(false)
	actions.add_child(_button(formal_caption, "FirstDuelRehearsalAdopt", _request_formal))
	actions.hide()


func _title() -> String:
	return "松风试招 · 免费"


func _leave_label() -> String:
	return "返练剑回报"


func _show_result() -> void:
	super._show_result()
	_guard_review.get_parent().show()
	if _duel.chosen != Duel.PINE_FORM:
		return
	_guard_event = Review.first_stance_block(_review_rows)
	if _guard_event != Stage.NO_CELL:
		var row: Dictionary = _review_rows[_guard_event.x]
		var event: Dictionary = row.events[_guard_event.y]
		_guard_review.text = "松风挡 %d · 回看第 %d 拍" % [event.guarded, row.beat]
		_guard_review.show()


func _open_guard_review() -> void:
	_opened_guard_review = true
	_open_review()
	_select_review_event(_guard_event.x, _guard_event.y)


func _close_review() -> void:
	super._close_review()
	if _opened_guard_review:
		_opened_guard_review = false
		_guard_review.grab_focus()


func _request_formal() -> void:
	if not _running and not _duel.outcome.is_empty() and not _deploy_cells.is_empty():
		formal_requested.emit({"cell": _deploy_cells[0], "form": _duel.chosen, "hold": _duel.opening_hold})
