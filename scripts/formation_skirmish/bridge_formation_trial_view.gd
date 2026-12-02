extends "res://scripts/formation_skirmish/bridge_formation_view.gd"

signal encounter_requested(encounter: String)
signal relay_lineup_remembered(placement: Array[Vector2i])
signal dispatch_requested(placement: Array[Vector2i], guard: bool, tide: bool)
signal packing_comparison_requested(board: Escort)

const PACKING_SITES := ["桥心", "近岸"]

var allow_relay_lineup := false
var return_to_title := false
var dispatch_rehearsal := false
var report_rehearsal := false
var report_launcher := "BridgeReportStudy"
var packing_comparison_only := false
var packing_near_bank := false
var packing_other: Escort
var remembered_lineup: Array[Vector2i] = []
var _own: Escort
var _loan: Escort
var _using_loan := false
var _other_encounter := ""
var _other_label := ""
var _fee := ""
var _compare: Label
var _borrow_button: Button
var _encounter_button: Button
var _remember_button: Button
var _dispatch_button: Button
var _packing_button: Button
var _packing_summary: Label


func setup_trial(own: Escort, loan: Escort, positions: Array[Vector2i], fee: String,
		other_encounter: String, other_label: String) -> void:
	_own = own
	_loan = loan
	_fee = fee
	_other_encounter = other_encounter
	_other_label = other_label
	setup(_own.trial_copy(positions))


func _ready() -> void:
	super._ready()
	if _loan == null and _other_encounter.is_empty() and not allow_relay_lineup and not dispatch_rehearsal:
		return
	var footer := _hint.get_parent() as VBoxContainer
	var choices := HBoxContainer.new()
	choices.add_theme_constant_override("separation", 10)
	footer.add_child(choices)
	footer.move_child(choices, _hint.get_index() + 1)
	if dispatch_rehearsal:
		_dispatch_button = _button("按此阵出发 · 1 时辰", "BridgeDispatchAccept", _request_dispatch)
		_dispatch_button.tooltip_text = "将试阵的站位、起手和守篓命令带到正篇，交割或撤回时结算。"
		choices.add_child(_dispatch_button)
		if packing_other != null:
			_packing_button = _button("对照" + PACKING_SITES[int(not packing_near_bank)], "BridgeDispatchPacking", _request_packing_comparison)
			choices.add_child(_packing_button)
			_packing_summary = _label("", 17, JADE)
			_packing_summary.name = "BridgeDispatchPackingSummary"
			_packing_summary.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			choices.add_child(_packing_summary)
			_refresh_packing_comparison()
		_sync_comparison()
		return
	if not _other_encounter.is_empty():
		_encounter_button = _button(_other_label, "TrialOtherEncounter", _request_encounter)
		choices.add_child(_encounter_button)
	if allow_relay_lineup:
		_remember_button = _button("记作补运布阵", "TrialRememberRelay", _remember_relay)
		_remember_button.tooltip_text = "记下本局的两人站位，补运时可选用。"
		choices.add_child(_remember_button)
	if _loan != null:
		_borrow_button = _button("借护篓演练", "TrialBorrowCover", _flip_loan)
		choices.add_child(_borrow_button)
		_compare = _label("", 17, JADE)
		_compare.name = "TrialComparison"
		_compare.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		choices.add_child(_compare)
	_sync_comparison()


func positions() -> Array[Vector2i]:
	if _battle.tick > 0:
		return _deploy_cells.duplicate()
	return [_battle.units[0].cell, _battle.units[1].cell]


func preview_report_redeployment(index: int, cell: Vector2i) -> void:
	_select_unit(index)
	_toggle_placement_trial()
	_board_click(cell)
	_placement_accept.grab_focus()


func _reset() -> void:
	var template := _loan if _using_loan else _own
	var guard := _escort.basket_guard
	var tide := _escort.returning_tide_selected
	setup(template.trial_copy(positions()))
	_escort.set_basket_guard(guard)
	_escort.choose_returning_tide(tide)
	_title_label.text = _title()
	_leave.text = _leave_label()
	_show_deployment()
	_refresh_lineup()
	for button: Button in _beat_buttons:
		button.visible = _preview_picker == null
	if _order_button != null:
		_order_button.show()
		_refresh_guard_order()
	_refresh_escort_opening()
	_refresh_preview()


func _title() -> String:
	if report_rehearsal:
		return _escort.title + " · 原阵复演"
	if packing_comparison_only:
		return "石桥 · %s对照" % PACKING_SITES[int(packing_near_bank)]
	return _escort.title + (" · 借招" if _using_loan else " · 试阵")


func _leave_label() -> String:
	if report_rehearsal:
		return "回到复命回报"
	if packing_comparison_only:
		return "回本趟布阵"
	if dispatch_rehearsal:
		return "回交运木牌"
	return "返回封面" if return_to_title else "回听雨廊"


func _start_label() -> String:
	return "开始演练"


func _deployment_hint(index: int) -> String:
	var hint := super._deployment_hint(index)
	return "演练借用回澜剑。 " + hint if return_to_title else hint


func _refresh_preview() -> void:
	super._refresh_preview()
	_sync_comparison()


func _advance_or_reset() -> void:
	super._advance_or_reset()
	_refresh_packing_comparison()
	_sync_comparison()


func _after_result() -> void:
	_reset()


func _show_result() -> void:
	super._show_result()
	if report_rehearsal:
		_status.text = ("演练守住" if _escort.outcome == "胜" else "演练失利") + "   ·   " + _battle_status()
	_start.text = "重新布阵"
	_leave.text = _leave_label()
	_refresh_packing_comparison()
	_sync_comparison()


func _closing_court_line() -> String:
	if report_rehearsal:
		return str(court_dialogue.get("endings", {}).get("report_rehearsal", ""))
	return super._closing_court_line()


func _request_encounter() -> void:
	if not _running:
		encounter_requested.emit(_other_encounter)


func _request_dispatch() -> void:
	if not _running:
		dispatch_requested.emit(positions(), _escort.basket_guard, _escort.returning_tide_selected)


func _request_packing_comparison() -> void:
	if _running or _trying_placement or _packing_button == null or _packing_button.disabled:
		return
	var other := _packing_candidate()
	if other != null:
		packing_comparison_requested.emit(other)


func _packing_candidate() -> Escort:
	var other := packing_other.trial_copy([]) as Escort
	if not other.deploy_lineup(positions()) or not other.choose_returning_tide(_escort.returning_tide_selected):
		return null
	other.set_basket_guard(_escort.basket_guard)
	return other


func _refresh_packing_comparison() -> void:
	if _packing_button == null:
		return
	_packing_button.disabled = _running or _trying_placement
	if _packing_button.disabled:
		_packing_summary.text = "先确认落位，或取消试摆。" if _trying_placement else ""
		return
	var here: String = PACKING_SITES[int(packing_near_bank)]
	var there: String = PACKING_SITES[int(not packing_near_bank)]
	var current := _preview_summary(_own, positions())
	var other := _packing_candidate()
	_packing_button.disabled = other == null
	var detail := "有站位被药篓或地形占用" if other == null else _preview_summary(other, positions())
	_packing_summary.text = "本趟%s · %s    同阵对照%s · %s" % [here, current, there, detail]


func _show_preview() -> void:
	super._show_preview()
	_refresh_packing_comparison()


func restore_packing_launcher(audio_enabled: bool) -> void:
	battle_audio_enabled = audio_enabled
	_field.set_battle_audio_enabled(audio_enabled)
	if _audio_toggle != null:
		_refresh_audio_toggle()
	_packing_button.grab_focus()


func _flip_loan() -> void:
	if not _running:
		_using_loan = not _using_loan
		_reset()


func _remember_relay() -> void:
	if not _running and (not report_rehearsal or _escort.outcome == "胜"):
		remembered_lineup = positions()
		relay_lineup_remembered.emit(remembered_lineup)
		_sync_comparison()


func _sync_comparison() -> void:
	if _dispatch_button != null:
		_dispatch_button.disabled = _running
	if _encounter_button != null:
		_encounter_button.disabled = _running
	if _remember_button != null:
		_remember_button.visible = not report_rehearsal or (not _running and _escort.outcome == "胜")
		var recorded := remembered_lineup == positions()
		_remember_button.text = "已记下站位" if recorded else "记作补运布阵"
		_remember_button.disabled = _running or recorded
	if _compare == null:
		return
	_borrow_button.disabled = _running
	_borrow_button.text = "按所学演练" if _using_loan else "借护篓演练"
	if _running:
		return
	var placed := positions()
	_compare.text = "按所学 %s   ·   借招 %s   ·   合练 %s" % [
		_preview_summary(_own, placed), _preview_summary(_loan, placed), _fee]


func _preview_summary(template: Escort, placed: Array[Vector2i]) -> String:
	var trial := template.trial_copy(placed) as Escort
	trial.set_basket_guard(_escort.basket_guard)
	trial.choose_returning_tide(_escort.returning_tide_selected)
	while trial.outcome.is_empty():
		trial.advance()
	var cargo: Dictionary = trial.units[Escort.BASKET]
	return "%s %d/%d" % ["守住" if trial.outcome == "胜" else "失守", cargo.hp, cargo.max_hp]
