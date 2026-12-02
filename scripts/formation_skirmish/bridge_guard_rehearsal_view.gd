extends "res://scripts/formation_skirmish/bridge_formation_view.gd"

signal original_review_requested(moment: Vector2i)

var original: Dictionary
var _comparison_cards: Array[Button] = []
var _comparison_moments: Array[Vector2i] = []


func _ready() -> void:
	super._ready()
	_advance_or_reset()


func _title() -> String:
	return "石桥换令 · 免费演练"


func _leave_label() -> String:
	return "回原收场"


func _show_result() -> void:
	super._show_result()
	var cargo: Dictionary = _escort.units[Escort.BASKET]
	var won := _escort.outcome == "胜"
	_status.text = "演练%s   ·   %s" % [_outcome_word(won, cargo.hp), _battle_status()]
	_hint.name = "BridgeGuardRehearsalSummary"
	_hint.text = "同阵对照  ·  原战 %s  ·  演练 %s" % [
		_outcome(original.guard, original.won, original.hp, original.max_hp),
		_outcome(_escort.basket_guard, won, cargo.hp, cargo.max_hp),
	]
	_start.text = _leave_label()
	_leave.text = _leave_label()
	if show_actual_guard_comparison and not original.get("rows", []).is_empty() and not _review_rows.is_empty():
		_build_actual_comparison()


func _build_actual_comparison() -> void:
	_hint.hide()
	var comparison := VBoxContainer.new()
	comparison.name = "BridgeActualComparison"
	_battle_footer.add_child(comparison)
	_battle_footer.move_child(comparison, _hint.get_index())
	var topics := HBoxContainer.new()
	comparison.add_child(topics)
	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 8)
	comparison.add_child(cards)
	var histories := [original.rows, _review_rows]
	var outcomes := [original, {"guard": _escort.basket_guard, "won": _escort.outcome == "胜",
		"hp": _escort.units[Escort.BASKET].hp, "max_hp": _escort.units[Escort.BASKET].max_hp}]
	for index in histories.size():
		var units: Array = histories[index][-1].after
		var order: Dictionary = outcomes[index]
		var retreats := {}
		for fighter: int in [Escort.JIANG, Escort.TINGLAN]:
			if units[fighter].hp == 0:
				retreats[fighter] = true
		var caption := "%s · %s · %s" % ["原战" if index == 0 else "试阵",
			_outcome(order.guard, order.won, order.hp, order.max_hp), _retreat_summary(retreats)]
		var card := _button(caption, "BridgeComparisonBattle_%d" % index, _review_comparison_battle.bind(index))
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cards.add_child(card)
		_comparison_cards.append(card)
	var cargo := _first_difference(histories, [Escort.BASKET])
	var retreat := _first_difference(histories, [Escort.JIANG, Escort.TINGLAN])
	var group := ButtonGroup.new()
	var first := cargo if retreat.x < 0 or (cargo.x >= 0 and cargo.x <= retreat.x) else retreat
	for target: Vector2i in [cargo, retreat]:
		if target.x < 0:
			continue
		var is_cargo := target.y == Escort.BASKET
		var topic := "药篓" if is_cargo else "退阵"
		var option := _button("%s · 第 %d 拍" % [topic, target.x + 1], "BridgeComparison" + ("Cargo" if is_cargo else "Retreat"),
			_select_comparison_moment.bind(target))
		option.toggle_mode = true
		option.button_group = group
		option.set_pressed_no_signal(target == first)
		topics.add_child(option)
	if first.x < 0:
		topics.add_child(_label("查看两场战报", 17, JADE))
	_select_comparison_moment(first)


func _first_difference(histories: Array, targets: Array[int]) -> Vector2i:
	for beat in maxi(histories[0].size(), histories[1].size()):
		var first: Array = histories[0][mini(beat, histories[0].size() - 1)].after
		var alternate: Array = histories[1][mini(beat, histories[1].size() - 1)].after
		for target: int in targets:
			var prior: int = first[target].hp
			var trial: int = alternate[target].hp
			if (prior != trial if target == Escort.BASKET else (prior == 0) != (trial == 0)):
				return Vector2i(beat, target)
	return Vector2i(-1, -1)


func _select_comparison_moment(moment: Vector2i) -> void:
	_comparison_moments.clear()
	var histories := [original.rows, _review_rows]
	for index in histories.size():
		var rows: Array = histories[index]
		var beat := rows.size() - 1 if moment.x < 0 else mini(moment.x, rows.size() - 1)
		var action := -1
		var details := "看第 %d 拍末" % rows[beat].beat
		if beat == moment.x:
			var frames := Review.frames(rows[beat])
			for frame: int in frames.size():
				var event: Dictionary = frames[frame].action
				if event.target != moment.y:
					continue
				var lethal: bool = event.type == "hit" and event.damage == frames[frame].units[event.target].hp and event.damage > 0
				if lethal or (moment.y == Escort.BASKET and (event.type == "repair" or (event.type == "hit" and event.damage > 0))):
					action = frame
					details = "第 %d 拍 · %s" % [rows[beat].beat, frames[frame].title]
		_comparison_moments.append(Vector2i(beat, action))
		_comparison_cards[index].tooltip_text = details
		_comparison_cards[index].accessibility_name = _comparison_cards[index].text + " · " + details


func _review_comparison_battle(index: int) -> void:
	if index == 0:
		original_review_requested.emit(_comparison_moments[index])
		return
	_highlight_launcher = _comparison_cards[index]
	_open_guard_review_moment(_comparison_moments[index])


func restore_comparison(audio_enabled: bool) -> void:
	_resume_guard_screen(audio_enabled)
	_comparison_cards[0].grab_focus()


func _outcome(guard: bool, won: bool, hp: int, max_hp: int) -> String:
	return "%s %s %d/%d" % [GUARD_ORDERS[int(guard)], _outcome_word(won, hp), hp, max_hp]


func _outcome_word(won: bool, hp: int) -> String:
	return "守住" if won else ("失守" if hp == 0 else "撤回")
