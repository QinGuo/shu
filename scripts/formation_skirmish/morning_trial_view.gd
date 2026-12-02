extends "res://scripts/formation_skirmish/trial_formation_view.gd"

signal sample_requested(lesson: String, stand: String, focus_id: String)

var lesson := ""
var stand := ""
var focus_id := ""


func _ready() -> void:
	_selected = 0
	super._ready()
	_phase_controls.hide()
	_start.get_parent().hide()
	if _audio_toggle != null:
		_audio_toggle.hide()
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	_battle_footer.add_child(tabs)
	_battle_footer.move_child(tabs, _hint.get_index())
	_add_tab(tabs, "定桩", "MorningRootSample", "learn_morning_root", stand)
	_add_tab(tabs, "活步", "MorningStrideSample", "learn_morning_stride", stand)
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs.add_child(gap)
	_add_tab(tabs, "靠前应招", "MorningNearSample", lesson, "near")
	_add_tab(tabs, "退一格起步", "MorningFarSample", lesson, "far")
	_show_morning_beat()


func _add_tab(parent: Control, copy: String, id: String, next_lesson: String, next_stand: String) -> void:
	var button := _button(copy, id, func() -> void:
		sample_requested.emit(next_lesson, next_stand, id))
	button.toggle_mode = true
	button.set_pressed_no_signal(next_lesson == lesson and next_stand == stand)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(button)
	if id == focus_id:
		button.grab_focus.call_deferred()


func _show_morning_beat() -> void:
	var trial := _duel._copy_opening() as TrialRules
	var start: Vector2i = trial.units[0].cell
	var hp: int = trial.units[0].hp
	var basket_before: int = trial.basket.hp
	var actions: Array[Dictionary] = trial.advance()
	_field.show_opening({"beat": 1, "before": basket_before, "after": trial.basket.hp,
		"actions": actions, "stopped": PackedStringArray()})
	_status.text = "首拍预演"
	var steps := trial.distance(start, trial.units[0].cell)
	var summary := "砚秋 · 移 %d 格 · 气血 %d→%d" % [steps, hp, trial.units[0].hp]
	if trial.guard_absorbed > 0:
		summary += " · 守势挡 %d" % trial.guard_absorbed
	_set_hint(summary)


func _title() -> String:
	return "晨课试步"


func _leave_label() -> String:
	return "回听雨廊"


func _board_click(_cell: Vector2i) -> void:
	pass
