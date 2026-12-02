extends "res://scripts/formation_skirmish/trial_formation_view.gd"

signal original_basket_review_requested(moment: Vector2i)

var original: Dictionary
var _original_card: Button
var _rehearsal_card: Button
var _moments: Array[Vector2i] = []


func _ready() -> void:
	practice_mode = true
	super._ready()
	_advance_or_reset()


func _title() -> String:
	return "竹径换令 · 免费演练"


func _leave_label() -> String:
	return "回原收场"


func _after_result() -> void:
	closed.emit()


func _show_result() -> void:
	super._show_result()
	_start.text = _leave_label()
	var trial := _duel as TrialRules
	var cargo := trial.units.find(trial.basket)
	var histories: Array = [original.rows, _review_rows]
	var difference := _first_basket_difference(histories, cargo)
	var comparison := HBoxContainer.new()
	comparison.add_theme_constant_override("separation", 8)
	_battle_footer.add_child(comparison)
	_battle_footer.move_child(comparison, _hint.get_index())
	var orders: Array[bool] = [original.guard, trial.basket_guard]
	for index in histories.size():
		var rows: Array = histories[index]
		var hp: int = rows.back().after[cargo].hp
		var beat := rows.size() - 1 if difference < 0 else mini(difference, rows.size() - 1)
		var row: Dictionary = rows[beat]
		var event := -1
		if beat == difference:
			for slot in row.events.size():
				var action: Dictionary = row.events[slot]
				if action.target == cargo and (action.type == "repair" or (action.type == "hit" and action.damage > 0)):
					event = slot
		_moments.append(Vector2i(beat, event))
		var caption := "%s · %s %d/%d" % ["看原战" if index == 0 else "看演练",
			BASKET_ORDERS[int(orders[index])], hp, trial.basket.max_hp]
		var card := _button(caption, "TrialCompareBattle_%d" % index, _view_battle.bind(index))
		var ink := Color("#e5bd8b") if index == 0 else JADE
		var paper := Color("#493a2b") if index == 0 else Color("#345348")
		card.add_theme_stylebox_override("normal", _paper(paper, ink, 1))
		card.add_theme_color_override("font_color", ink)
		card.add_theme_font_size_override("font_size", 21)
		card.tooltip_text = "第 %d 拍末" % row.beat if event < 0 else "第 %d 拍 · %s" % [row.beat, Review.frames(row)[event].title]
		comparison.add_child(card)
		if index == 0:
			_original_card = card
		else:
			_rehearsal_card = card
	if difference >= 0:
		var original_cargo: Dictionary = histories[0][mini(difference, histories[0].size() - 1)].after[cargo]
		var rehearsal_cargo: Dictionary = histories[1][mini(difference, histories[1].size() - 1)].after[cargo]
		_set_hint("第 %d 拍耐久首次不同 · 原战 %d/%d · 演练 %d/%d" % [difference + 1,
			original_cargo.hp, trial.basket.max_hp, rehearsal_cargo.hp, trial.basket.max_hp])
	else:
		_set_hint("两场各拍的药篓耐久相同。")
	_hint.show()


func _first_basket_difference(histories: Array, cargo: int) -> int:
	for beat in maxi(histories[0].size(), histories[1].size()):
		var previous: Array = histories[0][mini(beat, histories[0].size() - 1)].after
		var alternate: Array = histories[1][mini(beat, histories[1].size() - 1)].after
		if previous[cargo].hp != alternate[cargo].hp:
			return beat
	return -1


func _view_battle(index: int) -> void:
	if index == 0:
		original_basket_review_requested.emit(_moments[0])
	else:
		open_trial_result_review(_moments[1], _rehearsal_card)


func resume_comparison(audio_enabled: bool) -> void:
	resume_trial_rehearsal_source(audio_enabled)
	_original_card.grab_focus()
