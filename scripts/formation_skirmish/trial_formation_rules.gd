extends "res://scripts/formation_skirmish/duel_formation_rules.gd"

const BEATS_PER_ROUND := 3
const TINGLAN := 1
const SWORD_EFFECTS := ["strike", "pierce", "push", "interrupt", "sweep"]
const SUPPORT_EFFECTS := ["repair", "check_step", "swap"]
const READ_INTENT := "check_step"

var basket: Dictionary
var enable_basket_orders := false
var basket_guard := false
var record_study := false
var study_opening: Dictionary = {}
var record_trial_review := false
var recorded_review: Array[Dictionary] = []
var intercepted_charge := false
var cover_used_by := ""
var support_notes := PackedStringArray()
var knot_repaired := 0
var pine_guarded := 0
var first_pine_guard: Dictionary
var _intercept: Dictionary
var _cover: Dictionary
var _cover_mitigation: Dictionary
var _definition: Dictionary
var _pine_guard_beat := -1


func configure(definition: Dictionary) -> Dictionary:
	var setup := definition.duplicate()
	setup["presentation"] = {"title": "后山试剑", "win": "守篓告成", "loss": "守篓败退",
		"open_log": "让两名弟子落位，挡住撞阵木人。"}
	setup["round_limit"] = int(definition.survive_rounds) * BEATS_PER_ROUND
	setup["skills"] = definition.skills.filter(func(skill: Dictionary) -> bool: return skill.effect in SWORD_EFFECTS)
	var prepared := super.configure(setup)
	if not prepared.ok:
		return prepared
	_definition = definition
	deploy_count = 2
	var cargo: Dictionary = definition.objective
	basket = {"id": "basket", "name": cargo.name, "short_name": cargo.name, "team": 0, "cargo": true,
		"cell": _cell(cargo.pos), "hp": int(cargo.hp), "max_hp": int(cargo.max_hp), "guard_beat": -1}
	for index in units.size():
		var member: Dictionary = definition.units[index]
		if member.get("attack", {}).get("target") == "objective":
			units[index]["cargo_target"] = units.size()
		if member.team == "player":
			units[index]["can_cover"] = "cover" in member.skills
			units[index]["support"] = definition.skills.filter(func(skill: Dictionary) -> bool:
				return skill.id in member.skills and skill.effect in SUPPORT_EFFECTS)
			units[index]["spent_skills"] = []
			units[index]["varied_forms"] = member.get("varied_forms", [])
	for skill: Dictionary in definition.skills:
		match str(skill.effect):
			"cover": _cover = skill
			"interrupt":
				if skill.id in definition.units[1].skills:
					_intercept = skill
	units.append(basket)
	return prepared


func opening_forecast() -> Array[Dictionary]:
	if _definition.is_empty() or tick != 0 or not outcome.is_empty():
		return []
	var trial := _copy_opening()
	var allies := PackedInt32Array([TINGLAN]) if enable_basket_orders else PackedInt32Array()
	return _forecast_beats(trial, trial.basket, allies)


func rock_along_step(action: Dictionary) -> Vector2i:
	if action.get("type") == "move":
		for rock: Vector2i in obstacles:
			if distance(action.from, rock) == 1 and distance(action.to, rock) == 1:
				return rock
	return Vector2i(-1, -1)


func forecast_rock_passes(rock: Vector2i) -> Array[Dictionary]:
	var passes: Array[Dictionary] = []
	if _definition.is_empty() or tick != 0 or not outcome.is_empty() or rock not in obstacles:
		return passes
	var trial := _copy_opening()
	var seen: Array[int] = []
	while trial.outcome.is_empty() and seen.size() < 2:
		for action: Dictionary in trial.advance():
			if trial.rock_along_step(action) != rock:
				continue
			var team: int = trial.units[action.index].team
			if team not in seen:
				seen.append(team)
				passes.append({"beat": trial.tick, "action": action})
	return passes


func forecast_first_strike() -> Dictionary:
	if _definition.is_empty() or tick != 0 or not outcome.is_empty():
		return {}
	var trial := _copy_opening()
	while trial.outcome.is_empty():
		var before: Array[Dictionary] = trial.units.duplicate(true)
		var events: Array[Dictionary] = trial.advance()
		var hit := events.find_custom(func(action: Dictionary) -> bool:
			return action.type == "hit" and action.index == 0 and (chosen == BASIC or action.has("form")))
		if hit < 0:
			continue
		var beat: int = trial.tick
		while trial.outcome.is_empty():
			trial.advance()
		return {"beat": beat, "before": before, "events": events, "hit": hit, "hp": trial.basket.hp}
	return {}


func knows_knot() -> bool:
	return not units.is_empty() and units[0].support.any(func(skill: Dictionary) -> bool: return skill.effect == "repair")


func knows_read_intent() -> bool:
	return not units.is_empty() and units[0].support.any(func(skill: Dictionary) -> bool: return skill.effect == READ_INTENT)


func forecast_read_intent() -> Dictionary:
	if tick != 0 or not outcome.is_empty() or not knows_read_intent():
		return {}
	var learned := _copy_opening()
	var ordinary := _copy_opening()
	ordinary.units[0].support = ordinary.units[0].support.filter(func(skill: Dictionary) -> bool: return skill.effect != READ_INTENT)
	var comparison := {}
	while learned.outcome.is_empty():
		var before: Array[Dictionary] = learned.units.duplicate(true)
		var events: Array[Dictionary] = learned.advance()
		if comparison.is_empty():
			var before_ordinary: Array[Dictionary] = ordinary.units.duplicate(true)
			var other_events: Array[Dictionary] = ordinary.advance()
			if events.any(func(action: Dictionary) -> bool: return action.type == READ_INTENT):
				comparison = {"beat": learned.tick,
					"learned": {"before": before, "events": events},
					"ordinary": {"before": before_ordinary, "events": other_events}}
	if comparison.is_empty():
		return {}
	while ordinary.outcome.is_empty():
		ordinary.advance()
	comparison["learned_hp"] = learned.basket.hp
	comparison["ordinary_hp"] = ordinary.basket.hp
	return comparison


func forecast_knot(compare_without := false) -> Dictionary:
	if tick != 0 or not outcome.is_empty() or not knows_knot():
		return {}
	var trial := _copy_opening()
	var knot := {}
	while trial.outcome.is_empty():
		var before: Array[Dictionary] = trial.units.duplicate(true)
		var events: Array[Dictionary] = trial.advance()
		if knot.is_empty() and events.any(func(event: Dictionary) -> bool: return event.type == "repair"):
			knot = {"beat": trial.tick, "before": before, "events": events}
	var forecast := {"repair": knot, "hp": trial.basket.hp}
	if compare_without:
		var ordinary := _copy_opening()
		ordinary.units[0].support = ordinary.units[0].support.filter(func(skill: Dictionary) -> bool:
			return skill.effect != "repair")
		while ordinary.outcome.is_empty():
			ordinary.advance()
		forecast["ordinary_hp"] = ordinary.basket.hp
	return forecast


func _copy_opening(positions: Array[Vector2i] = []) -> RefCounted:
	var trial: RefCounted = get_script().new()
	trial.configure(_definition)
	if not positions.is_empty() and not positions.all(trial.can_deploy):
		return null
	for index in deploy_count:
		trial.units[index].cell = units[index].cell if positions.is_empty() else positions[index]
	trial.choose_form(chosen)
	trial.enable_basket_orders = enable_basket_orders
	trial.basket_guard = basket_guard
	return trial


func alternate_basket_order(positions: Array[Vector2i]) -> RefCounted:
	if not enable_basket_orders or outcome.is_empty() or positions.size() != deploy_count:
		return null
	if positions[0] == positions[1]:
		return null
	var trial := _copy_opening(positions)
	if trial != null:
		trial.set_basket_guard(not basket_guard)
	return trial


func set_basket_guard(enabled: bool) -> bool:
	if not enable_basket_orders or tick != 0 or not outcome.is_empty():
		return false
	basket_guard = enabled
	return true


func compare_guard_orders(include_beats: bool = false) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	if not enable_basket_orders or _definition.is_empty() or tick != 0 or not outcome.is_empty():
		return results
	for guard: bool in [false, true]:
		var trial := _copy_opening()
		trial.set_basket_guard(guard)
		var durability := PackedInt32Array([trial.basket.hp])
		var beats: Array[Dictionary] = []
		while trial.outcome.is_empty():
			if include_beats:
				var before: Array[Dictionary] = trial.units.duplicate(true)
				var events: Array[Dictionary] = trial.advance()
				beats.append({"beat": trial.tick, "before": before, "events": events})
			else:
				trial.advance()
			durability.append(trial.basket.hp)
		var result := {"won": trial.outcome == "胜", "durability": durability, "health": trial.units[TINGLAN].hp}
		if include_beats:
			result["beats"] = beats
		results.append(result)
	return results


func compare_pine_openings() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	if tick != 0 or not outcome.is_empty() or form(PINE_FORM).is_empty():
		return results
	for id: String in [BASIC, PINE_FORM]:
		var trial := _copy_opening()
		trial.choose_form(id)
		while trial.outcome.is_empty():
			trial.advance()
		results.append({"form": id, "jiang_hp": trial.units[0].hp, "basket_hp": trial.basket.hp,
			"guarded": trial.pine_guarded})
	return results


func advance() -> Array[Dictionary]:
	var record := record_trial_review and outcome.is_empty()
	if (record_study or record) and tick == 0 and outcome.is_empty():
		var cells: Array = []
		for index in deploy_count:
			var cell: Vector2i = units[index].cell
			cells.append([cell.x, cell.y])
		study_opening = {"cells": cells, "form": chosen, "guard": basket_guard}
	var before: Array[Dictionary] = []
	if record:
		before = units.duplicate(true)
	var events := super.advance()
	if outcome == "和":
		outcome = "胜"
	if record:
		recorded_review.append({"beat": tick, "before": before,
			"after": units.duplicate(true), "events": events.duplicate(true)})
	return events


func review_digest() -> String:
	return JSON.stringify(recorded_review).sha256_text()


func first_morning_comparison(row: Dictionary) -> Dictionary:
	if row.get("beat") != 1 or _definition.is_empty():
		return {}
	var jiang: Dictionary = row.before[0]
	var rooted: bool = _definition.units[0].get("opening_guard", false) and jiang.guard_beat == 1
	var stride: bool = int(_definition.units[0].get("opening_steps", 0)) > 0 and jiang.opening_steps > 0
	if not rooted and not stride:
		return {}
	var cells: Array[Vector2i] = [jiang.cell, row.before[TINGLAN].cell]
	var ordinary := _copy_opening(cells) as RefCounted
	if ordinary == null:
		return {}
	if rooted:
		ordinary.units[0].guard_beat = 0
	else:
		ordinary.units[0].opening_steps = 0
	var baseline: Array[Dictionary] = ordinary.advance()
	for index in mini(row.events.size(), baseline.size()):
		var actual: Dictionary = row.events[index]
		var expected := baseline[index]
		if actual == expected:
			continue
		if rooted and actual.type == "hit" and actual.target == 0 and expected.type == "hit" \
				and actual.index == expected.index and actual.to == expected.to and actual.damage < expected.damage:
			return {"index": index, "lesson": "定桩", "blocked": expected.damage - actual.damage,
				"actual_hp": row.after[0].hp, "ordinary_hp": ordinary.units[0].hp}
		if stride and actual.type == "move" and actual.index == 0 and expected.type == "move" \
				and expected.index == 0 and actual.from == expected.from:
			var travelled := distance(actual.from, actual.to)
			var ordinary_steps := distance(expected.from, expected.to)
			if travelled > ordinary_steps:
				return {"index": index, "lesson": "活步", "actual_steps": travelled, "ordinary_steps": ordinary_steps}
		break
	return {}


func settlement() -> Dictionary:
	var result := super.settlement()
	result["objective"] = basket.duplicate()
	result["units"].pop_back()
	var used := {}
	if not first_form_used.is_empty():
		used[first_form_used] = 1
	var recorded := {"jiang": used}
	for index in deploy_count:
		var ally := units[index]
		var casts: Dictionary = recorded.get_or_add(ally.id, {})
		for skill_id: String in ally.spent_skills:
			casts[skill_id] = 1
		if cover_used_by == ally.id:
			casts["cover"] = 1
	result["skill_uses"] = recorded
	return result


func _outcome() -> String:
	return "败" if basket.hp == 0 else super._outcome()


func _queued_form(actor: Dictionary, target: Vector2i) -> Dictionary:
	if actor.id == "tinglan" and not intercepted_charge and not _intercept.is_empty():
		var index := unit_at(target)
		if index >= deploy_count and units[index].get("cargo_target", -1) >= 0:
			if distance(target, basket.cell) <= int(units[index].reach):
				return _intercept
	return super._queued_form(actor, target)


func _resolve_hit(index: int, target: Dictionary, events: Array[Dictionary]) -> void:
	var actor := units[index]
	var skill := _queued_form(actor, target.cell)
	if actor.id == "tinglan" and not skill.is_empty():
		_apply_hit(index, target, _strike_damage(actor, target), events)
		var hit: Dictionary = events.back()
		_label_form(hit, skill)
		intercepted_charge = true
		target["interrupted_beat"] = tick
		hit["interrupted"] = true
		return
	var extra_hits: Array[Dictionary] = []
	if skill.get("effect") == "sweep":
		extra_hits = _sweep_wings(actor.cell, target.cell)
	var first := events.size()
	var previous_cover := cover_used_by
	super._resolve_hit(index, target, events)
	var hit := events[first]
	if target.id == "jiang" and tick == _pine_guard_beat and int(hit.get("guarded", 0)) > 0:
		if first_pine_guard.is_empty():
			first_pine_guard = {"beat": tick, "event": hit.duplicate(true)}
		pine_guarded += int(hit.guarded)
	if skill.get("id") == PINE_FORM and hit.get("guard_after", false):
		_pine_guard_beat = tick
	if previous_cover != cover_used_by and int(_cover_mitigation.amount) > 0:
		events[first]["cover"] = _cover_mitigation
	if not skill.is_empty() and skill.id in actor.get("varied_forms", []):
		actor.guard_beat = tick
		actor["varied_used"] = true
		events[first]["guard_after"] = true
	for rival: Dictionary in extra_hits:
		_apply_hit(index, rival, int(skill.damage), events)
		first_form_damage += int(events.back().damage)
	if skill.get("effect") == "sweep":
		_label_sweep(events, first, skill)


func _strike_damage(actor: Dictionary, target: Dictionary) -> int:
	var damage := super._strike_damage(actor, target)
	if target == basket and cover_used_by.is_empty() and not _cover.is_empty():
		for index in deploy_count:
			var ally := units[index]
			if ally.get("can_cover", false) and ally.hp > 0 and distance(ally.cell, basket.cell) == 1:
				cover_used_by = ally.id
				var remaining := maxi(0, damage - int(_cover.reduction))
				_cover_mitigation = {"name": ally.short_name, "amount": mini(target.hp, damage) - mini(target.hp, remaining)}
				return remaining
	return damage


func _take_turn(index: int, events: Array[Dictionary]) -> void:
	var actor := units[index]
	for skill: Dictionary in actor.get("support", []):
		if skill.id not in actor.spent_skills and _use_support(index, skill, events):
			actor.spent_skills.append(skill.id)
			return
	if index == TINGLAN and basket_guard:
		_take_basket_guard_turn(index, units.find(basket), events)
	else:
		super._take_turn(index, events)


func _use_support(index: int, skill: Dictionary, events: Array[Dictionary]) -> bool:
	var actor := units[index]
	match str(skill.effect):
		"repair":
			if basket.hp < basket.max_hp and distance(actor.cell, basket.cell) == 1:
				var restored := mini(int(skill.recovery), basket.max_hp - basket.hp)
				basket.hp += restored
				knot_repaired += restored
				events.append({"type": "repair", "index": index, "target": units.find(basket),
					"from": actor.cell, "to": basket.cell, "amount": restored})
				support_notes.append("紧结修复药篓 %d 点耐久。" % restored)
				return true
		"check_step":
			for rival: Dictionary in units:
				if (rival.hp > 0 and rival.get("cargo_target", -1) >= 0
						and distance(actor.cell, rival.cell) <= int(skill.range)
						and not _in_reach(rival, rival.cell, basket.cell)
						and _next_step(rival, basket.cell) != rival.cell):
					rival["interrupted_beat"] = tick
					events.append({"type": "check_step", "index": index, "target": units.find(rival),
						"from": actor.cell, "to": rival.cell})
					support_notes.append("识势拦下木人移步。")
					return true
		"swap":
			var partner := units[1 - index]
			if (partner.hp > 0 and partner.hp * 2 <= partner.max_hp and actor.hp > partner.hp
					and distance(actor.cell, partner.cell) == 1
					and distance(partner.cell, basket.cell) < distance(actor.cell, basket.cell)):
				var cell: Vector2i = actor.cell
				actor.cell = partner.cell
				partner.cell = cell
				if actor.id == "jiang":
					actor.guard_beat = tick
				events.append({"type": "swap", "index": index, "target": 1 - index,
					"from": cell, "to": actor.cell})
				support_notes.append("%s换到药篓前护住同门。" % actor.short_name)
				return true
	return false
