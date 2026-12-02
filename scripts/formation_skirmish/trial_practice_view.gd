extends "res://scripts/formation_skirmish/trial_formation_view.gd"

signal trial_practice_requested(preset: String, plan: Dictionary)

var preset := "upper"


func _ready() -> void:
	practice_mode = true
	practice_lane_switch = false
	super._ready()
	if is_corridor_study():
		return
	var controls := HBoxContainer.new()
	controls.add_theme_constant_override("separation", 8)
	_add_battle_controls(controls)
	var upper := _button("摆右上位", "TrialPracticeUpper", _pick_preset.bind("upper"))
	upper.tooltip_text = "让听岚在药篓右上相邻格，砚秋用基础剑式。"
	controls.add_child(upper)
	var lower := _button("摆左下位", "TrialPracticeLower", _pick_preset.bind("lower"))
	lower.tooltip_text = "让听岚在药篓左下相邻格，砚秋借用回澜剑。"
	controls.add_child(lower)


func _title() -> String:
	return "竹径试剑 · 同阵复演" if is_corridor_study() else "竹径守篓 · 免费"


func _leave_label() -> String:
	return "回听雨廊" if is_corridor_study() else super._leave_label()


func is_corridor_study() -> bool:
	return preset in ["study", "return_study"]


func _pick_preset(id: String) -> void:
	if not _running and _duel.tick == 0:
		trial_practice_requested.emit(id, {})


func _after_result() -> void:
	trial_practice_requested.emit(preset, {"cells": _deploy_cells.duplicate(),
		"form": _duel.chosen, "guard": (_duel as TrialRules).basket_guard})
