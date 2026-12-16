extends "res://scripts/formation_skirmish/duel_formation_rules.gd"

const ChargeReview := preload("res://scripts/formation_skirmish/formation_review.gd")
const BEATS_PER_ROUND := 2
const ROUTE_PREVIEW_BEATS := 3
const CONTACT_FORECAST_BEATS := 4
const GATE_PASSAGE := "破开松木栅。"
const SOUTH_PASSAGE := "从南路入阵。"
const SWEEP_REPORT := "斜影剑出手 "
const COVER_LIMIT := 3
const SWEEP_FORM := "swift_swallow_sweep"

var gate: Dictionary
var broken_by := ""
var south_crossings := PackedStringArray()
var gate_broken_beat := 0
var south_crossing_beats: Dictionary[String, int] = {}
var sweep_targets: Dictionary = {}
var sweep_damage := 0
var sweep_strikes := 0
var opening_target := ""
var opening_hit: Dictionary
var rehearsal_layout := "standard"
var cover_available := false
var cover_order := false
var cover_beat := 0
var cover_amount := 0
var record_opening := false
var record_south_blocks := false
var record_review := false
var recorded_review: Array[Dictionary] = []
var first_charge: Dictionary
var _opening_at_start: Dictionary
var _south_route: Array[bool] = [false, true]


func configure(definition: Dictionary) -> Dictionary:
	var prepared := super.configure(definition)
	if not prepared.ok:
		return prepared
	deploy_count = 2
	_deployment_columns = 3
	beat_limit *= BEATS_PER_ROUND
	for index in units.size():
		if definition.units[index].get("advances", false):
			units[index]["advances"] = true
			if definition.get("windup_mobile_charge", false):
				units[index]["windup_charge"] = true
	var source: Dictionary = definition.barricades[0]
	gate = {"id": source.id, "name": source.name, "short_name": source.name, "team": 1,
		"cargo": true, "cell": _cell(source.pos), "hp": int(source.hp), "max_hp": int(source.max_hp), "guard_beat": -1}
	units.append(gate)
	return prepared


func is_south_route(index: int) -> bool:
	return index >= 0 and index < _south_route.size() and _south_route[index]


func _is_actor_south_route(actor: Dictionary) -> bool:
	var uidx := units.find(actor)
	return uidx >= 0 and uidx < _south_route.size() and _south_route[uidx]


func set_south_route(index: int, via_south: bool) -> bool:
	if tick != 0 or not outcome.is_empty() or index < 0 or index >= mini(deploy_count, _south_route.size()):
		return false
	_south_route[index] = via_south
	return true


func set_split_routes(jiang_south: bool) -> bool:
	if tick != 0 or not outcome.is_empty() or deploy_count != 2:
		return false
	_south_route.assign([jiang_south, not jiang_south])
	return true


func choose_opening_target(id: String) -> bool:
	if tick != 0 or not outcome.is_empty():
		return false
	if not id.is_empty() and not units.any(func(unit: Dictionary) -> bool:
		return unit.id == id and unit.team == 1 and unit.hp > 0 and not unit.get("cargo", false)):
		return false
	opening_target = id
	return true


func opening_target_unit() -> Dictionary:
	if not opening_target.is_empty():
		for unit: Dictionary in units:
			if unit.id == opening_target:
				return unit
	return {}


func choose_cover(enabled: bool) -> bool:
	if tick != 0 or not outcome.is_empty() or (enabled and not cover_available):
		return false
	cover_order = enabled
	return true


func _cover_pending() -> bool:
	return cover_order and cover_beat == 0 and opening_hit.is_empty() and units[0].hp > 0


func cover_summary() -> String:
	return "" if cover_beat == 0 else "第 %d 拍，听岚接应挡下 %d 点伤害。" % [cover_beat, cover_amount]


func opening_plan() -> Dictionary:
	var cells: Array[Vector2i] = []
	for index in deploy_count:
		cells.append(units[index].cell)
	return {"cells": cells, "routes": _south_route.duplicate(), "form": chosen,
		"target": opening_target, "cover": cover_order, "layout": rehearsal_layout}


func apply_opening_plan(plan: Dictionary) -> bool:
	if tick != 0 or not outcome.is_empty() or not plan.has_all(["cells", "routes", "form", "target", "cover"]):
		return false
	var cells: Array = plan.cells
	if cells.size() != deploy_count or plan.routes.size() != deploy_count or cells[0] == cells[1]:
		return false
	for cell: Vector2i in cells:
		if not can_deploy(cell):
			return false
	if not choose_opening_target(plan.target):
		return false
	for index in deploy_count:
		units[index].cell = cells[index]
	_south_route.assign(plan.routes)
	choose_form(BASIC if form(plan.form).is_empty() else plan.form)
	choose_cover(cover_available and plan.cover)
	return true


func _copy_opening() -> RefCounted:
	var trial := super._copy_opening()
	trial._south_route.assign(_south_route)
	trial.opening_target = opening_target
	trial.rehearsal_layout = rehearsal_layout
	trial.cover_available = cover_available
	trial.cover_order = cover_order
	return trial


func propose_south_step(index: int, blocked_beat: int) -> Dictionary:
	if tick != 0 or index < 0 or index >= deploy_count or not is_south_route(index) or blocked_beat <= 1:
		return {}
	var origin: Vector2i = units[index].cell
	var name: String = units[index].short_name
	var best := {}
	for row in board_size.y:
		for column in _deployment_columns:
			var cell := Vector2i(column, row)
			if cell == origin or unit_at(cell) >= 0 or not can_deploy(cell):
				continue
			var trial := _copy_opening()
			trial.deploy(index, cell)
			while trial.outcome.is_empty():
				trial.advance()
			var crossed: int = trial.south_crossing_beats.get(name, 0)
			if trial.outcome != "胜" or crossed == 0 or crossed >= blocked_beat:
				continue
			var survivors: int = trial._remaining(0)
			var distance_from_origin := distance(origin, cell)
			if not best.is_empty() and (survivors < best.survivors or (survivors == best.survivors \
					and (crossed > best.crossed or (crossed == best.crossed and distance_from_origin >= best.distance)))):
				continue
			best = {"index": index, "name": name, "from": origin, "to": cell, "crossed": crossed,
				"beat": trial.tick, "survivors": survivors, "distance": distance_from_origin,
				"hp": [trial.units[0].hp, trial.units[1].hp]}
	return best


func preview_form_outcomes(candidate: String) -> Array[Dictionary]:
	if tick != 0 or not outcome.is_empty() or candidate == BASIC or form(candidate).is_empty():
		return []
	var results: Array[Dictionary] = []
	for id: String in [BASIC, candidate]:
		var trial := _copy_opening()
		trial.choose_form(id)
		while trial.outcome.is_empty():
			trial.advance()
		results.append({"form": id, "outcome": trial.outcome, "beats": trial.tick,
			"remaining": trial._remaining(1), "first_hit": trial.opening_hit.duplicate(),
			"hp": [trial.units[0].hp, trial.units[1].hp]})
	return results


func advance() -> Array[Dictionary]:
	if tick == 0 and outcome.is_empty():
		if record_opening or record_review:
			_opening_at_start = opening_plan()
		if record_review:
			recorded_review.clear()
	if not record_review or not outcome.is_empty():
		return super.advance()
	var before := units.duplicate(true)
	var events := super.advance()
	recorded_review.append({"beat": tick, "before": before,
		"after": units.duplicate(true), "events": events.duplicate(true)})
	return events


func recorded_opening() -> Dictionary:
	return _opening_at_start.duplicate(true)


func review_digest() -> String:
	return JSON.stringify(recorded_review).sha256_text()


func sweep_remedy() -> Dictionary:
	if _opening_at_start.is_empty() or chosen == SWEEP_FORM or outcome not in ["败", "和"] or _abandoned:
		return {}
	var trial := copy_recorded_opening(SWEEP_FORM)
	if trial == null:
		return {}
	while trial.outcome.is_empty():
		trial.advance()
	if trial.outcome != "胜" or trial.sweep_targets.size() < 2:
		return {}
	return {"remaining": _remaining(1), "targets": trial.sweep_targets.size(), "opening": _opening_at_start}


func copy_recorded_opening(borrowed_form: String) -> RefCounted:
	if _opening_at_start.is_empty():
		return null
	var definition := _opening_definition.duplicate(true)
	if borrowed_form not in definition.units[0].skills:
		definition.units[0].skills.append(borrowed_form)
	var trial: RefCounted = get_script().new()
	trial.rehearsal_layout = _opening_at_start.layout
	trial.cover_available = cover_available
	if not trial.configure(definition).ok:
		return null
	return trial if trial.apply_opening_plan(_opening_at_start) and trial.choose_form(borrowed_form) else null


func _opening_beat_count() -> int:
	return 4 if _opening_definition.get("windup_mobile_charge", false) else super._opening_beat_count()


func preview_first_charge(jiang_south: bool, include_departure := false) -> Dictionary:
	if tick != 0 or not outcome.is_empty() or not _opening_definition.get("windup_mobile_charge", false):
		return {}
	var trial := _copy_opening()
	trial.set_split_routes(jiang_south)
	var lock := {}
	while trial.outcome.is_empty():
		var before: Array[Dictionary] = []
		if include_departure:
			before = trial.units.duplicate(true)
		var events: Array[Dictionary] = trial.advance()
		for index in events.size():
			var action := events[index]
			var phase: String = action.get("charge", "")
			if lock.is_empty() and phase == "prepare":
				lock = action.merged({"beat": trial.tick})
			elif phase in ["release", "miss", "cancel"] and not lock.is_empty() \
					and action.index == lock.index and action.to == lock.to:
				var forecast := {"lock": lock, "resolution": action.merged({"beat": trial.tick})}
				if include_departure and phase == "miss":
					var moments := ChargeReview.frames({"before": before, "events": events})
					var target: Dictionary = moments[index].units[lock.target]
					if target.hp > 0 and target.cell != lock.to:
						forecast.departure = {"cell": target.cell, "name": target.short_name}
				return forecast
	return {"lock": lock, "resolution": {}}


func preview_first_ally_damage(index := -1, placement := Vector2i(-1, -1)) -> Dictionary:
	if tick != 0 or not outcome.is_empty():
		return {}
	var trial := _copy_opening()
	if index >= 0 and not trial.deploy(index, placement):
		return {}
	for _beat in CONTACT_FORECAST_BEATS:
		var health: Array[int] = [trial.units[0].hp, trial.units[1].hp]
		var events: Array[Dictionary] = trial.advance()
		var first := first_ally_damage_index(events, deploy_count)
		if first >= 0:
			var event := events[first]
			var before: int = health[event.target]
			return event.merged({"beat": trial.tick, "before_hp": before, "after_hp": before - int(event.damage)})
		if not trial.outcome.is_empty():
			break
	return {}


static func first_ally_damage_index(events: Array, allied_count: int) -> int:
	return events.find_custom(func(event: Dictionary) -> bool:
		return event.type == "hit" and event.target >= 0 and event.target < allied_count and event.damage > 0)


func preview_opening_hit() -> Dictionary:
	return preview_opening_trace().get("hit", {})


func preview_opening_trace(alternate_jiang_route := false, split_jiang_south := -1) -> Dictionary:
	if tick != 0 or not outcome.is_empty():
		return {}
	var trial := _copy_opening()
	if split_jiang_south >= 0:
		trial.set_split_routes(split_jiang_south == 1)
	elif alternate_jiang_route:
		trial.set_south_route(0, not is_south_route(0))
	var actions: Array[Dictionary] = []
	var first_received: Dictionary = {}
	var damage_before := 0
	var covered: Dictionary = {}
	var cover_steps: Array[Dictionary] = []
	var gate_index := units.find(gate)
	while trial.outcome.is_empty() and trial.opening_hit.is_empty():
		for action: Dictionary in trial.advance():
			if action.index == 0:
				actions.append(action)
				if action.type == "hit" and action.target != gate_index:
					break
			elif action.get("cover_step", false):
				cover_steps.append(action)
			elif action.type == "hit" and action.target == 0:
				if action.has("cover"):
					covered = action.duplicate()
					covered["beat"] = trial.tick
				damage_before += int(action.damage)
				if action.damage > 0 and first_received.is_empty():
					first_received = action.duplicate()
					first_received["beat"] = trial.tick
	return {"actions": actions, "hit": trial.opening_hit, "first_received": first_received,
		"damage_before": damage_before, "gate_index": gate_index, "covered": covered, "cover_steps": cover_steps}


func preview_entry_routes(split_jiang_south := -1) -> Array[Dictionary]:
	if tick != 0 or not outcome.is_empty() or gate.is_empty():
		return []
	var trial := _copy_opening()
	if split_jiang_south >= 0:
		trial.set_split_routes(split_jiang_south == 1)
	var gate_index := units.find(gate)
	var routes: Array[Dictionary] = []
	for index in deploy_count:
		routes.append({"steps": [], "landmark": "", "beat": 0})
	for beat in range(1, ROUTE_PREVIEW_BEATS + 1):
		for action: Dictionary in trial.advance():
			if action.index >= deploy_count:
				continue
			var route := routes[action.index]
			if not route.landmark.is_empty():
				continue
			if action.type == "move":
				route.steps.append(action)
				if action.to.x > gate.cell.x and action.from.x <= gate.cell.x:
					route.landmark = "south" if trial.is_south_route(action.index) and not action.get("cover_step", false) else "entry"
			elif action.type == "hit" and action.target == gate_index:
				route.steps.append(action)
				route.landmark = "gate"
			if not route.landmark.is_empty():
				route.beat = beat
		if not trial.outcome.is_empty() or routes.all(func(route: Dictionary) -> bool: return route.beat > 0):
			break
	return routes


func preview_dummy_reach(id: String) -> Dictionary:
	if tick != 0 or not outcome.is_empty():
		return {}
	var index := units.find_custom(func(unit: Dictionary) -> bool:
		return unit.id == id and unit.team == 1 and unit.hp > 0 and not unit.get("cargo", false))
	if index < 0:
		return {}
	var dummy := units[index]
	var origin: Vector2i = dummy.cell
	var reachable: Array[Vector2i] = []
	var blocked: Dictionary[Vector2i, Dictionary] = {}
	for row in board_size.y:
		for column in board_size.x:
			var target := Vector2i(column, row)
			var interval := distance(origin, target)
			if interval == 0 or interval > int(dummy.reach):
				continue
			if interval == 2:
				var midpoint := _two_hex_midpoint(origin, target)
				if midpoint.x < 0:
					continue
				var obstruction := _reach_blocker(midpoint, false)
				if not obstruction.is_empty():
					blocked[target] = {"cell": midpoint, "name": obstruction}
					continue
			var ending := _reach_blocker(target, true)
			if not ending.is_empty():
				blocked[target] = {"cell": target, "name": ending}
			elif _in_reach(dummy, origin, target):
				reachable.append(target)
	return {"id": id, "origin": origin, "name": dummy.short_name, "attack": _basic_attacks[index].label,
		"reach": dummy.reach, "power": dummy.power, "advances": dummy.get("advances", false),
		"reachable": reachable, "blocked": blocked}


func _reach_blocker(cell: Vector2i, allow_target: bool) -> String:
	if cell in obstacles:
		return "矮墙"
	var index := unit_at(cell)
	if index >= 0 and (not allow_target or units[index].team == 1):
		return units[index].short_name
	return ""


func route_summary(include_beats: bool = false) -> String:
	var notes := PackedStringArray()
	if not broken_by.is_empty():
		var prefix := "第 %d 拍，" % gate_broken_beat if include_beats else ""
		notes.append(prefix + broken_by + GATE_PASSAGE)
	for name: String in south_crossings:
		var prefix := "第 %d 拍，" % south_crossing_beats[name] if include_beats else ""
		notes.append(prefix + name + SOUTH_PASSAGE)
	return "".join(notes)


func performed_form_text() -> String:
	if sweep_strikes > 0:
		return SWEEP_REPORT + "%d 次，扫中 %d 具木人，共削去 %d 点耐久。" % [sweep_strikes, sweep_targets.size(), sweep_damage]
	return super.performed_form_text()


func _heads_south(actor: Dictionary) -> bool:
	return actor.team == 0 and _is_actor_south_route(actor) and actor.cell.x < gate.cell.x + 1


func _queued_form(actor: Dictionary, target: Vector2i) -> Dictionary:
	if target == gate.cell and gate.hp > 0:
		return {}
	if _can_sweep(actor) and sweep_strikes == 1 and distance(actor.cell, target) == 1 and not _sweep_wings(actor.cell, target).is_empty():
		return form(chosen)
	return super._queued_form(actor, target)


func _in_reach(actor: Dictionary, from: Vector2i, target: Vector2i) -> bool:
	if _heads_south(actor) and from.x <= gate.cell.x:
		return false
	return super._in_reach(actor, from, target)


func _next_step(actor: Dictionary, target: Vector2i) -> Vector2i:
	if _heads_south(actor):
		return _step_to(actor.cell, _is_past_south_exit, gate.cell)
	return super._next_step(actor, target)


func _is_past_south_exit(cell: Vector2i) -> bool:
	return cell.x > gate.cell.x


func _move_toward(actor: Dictionary, target: Vector2i) -> Vector2i:
	var south := _heads_south(actor)
	var step := super._move_toward(actor, target)
	if south and step.x > gate.cell.x:
		south_crossings.append(actor.short_name)
		south_crossing_beats[actor.short_name] = tick
	return step


func _nearest_enemy(actor: Dictionary) -> Dictionary:
	if actor.team == 1:
		var target := _wooden_target(actor)
		return super._nearest_enemy(actor) if target.is_empty() and actor.get("advances", false) else target
	if _heads_south(actor):
		return super._nearest_enemy(actor)
	if gate.hp > 0 and not _is_actor_south_route(actor):
		return gate
	if actor.id == "jiang" and opening_hit.is_empty():
		var order := opening_target_unit()
		if order.get("hp", 0) > 0 and (_in_reach(actor, actor.cell, order.cell)
				or _next_step(actor, order.cell) != actor.cell):
			return order
	var nearest := super._nearest_enemy(actor)
	if nearest.is_empty() or not _can_sweep(actor) or distance(actor.cell, nearest.cell) != 1:
		return nearest
	var best := nearest
	var most := _sweep_wings(actor.cell, nearest.cell).size()
	for rival: Dictionary in units:
		if rival.team != 1 or rival.hp <= 0 or rival.get("cargo", false) or distance(actor.cell, rival.cell) != 1:
			continue
		var hits := _sweep_wings(actor.cell, rival.cell).size()
		if hits > most:
			most = hits
			best = rival
	return best


func _wooden_target(actor: Dictionary) -> Dictionary:
	if actor.get("interrupted_beat", -1) == tick:
		return {}
	var target: Dictionary = {}
	var closest := int(actor.reach) + 1
	for index in deploy_count:
		var ally := units[index]
		var interval := distance(actor.cell, ally.cell)
		if ally.hp > 0 and interval < closest and _in_reach(actor, actor.cell, ally.cell):
			target = ally
			closest = interval
	return target


func _take_turn(index: int, events: Array[Dictionary]) -> void:
	if units[index].get("windup_charge", false) and _try_charge(index, events):
		return
	if index != 1 or not _cover_pending():
		var actor := units[index]
		var check_south := record_south_blocks and _heads_south(actor)
		var first := events.size()
		super._take_turn(index, events)
		if check_south and events.size() == first:
			_record_south_block(index, events)
		return
	var ally := units[index]
	var home: Vector2i = units[0].cell
	var adjacent := distance(ally.cell, home) == 1
	if not adjacent:
		var step := _step_to(ally.cell, func(cell: Vector2i) -> bool: return distance(cell, home) == 1)
		if step != ally.cell:
			events.append({"type": "move", "index": index, "target": 0, "from": ally.cell, "to": step, "cover_step": true})
			ally.cell = step
			return
	var rival := super._nearest_enemy(ally)
	if adjacent and not rival.is_empty() and super._in_reach(ally, ally.cell, rival.cell):
		_resolve_hit(index, rival, events)
		return
	events.append({"type": "hold", "index": index, "target": 0, "from": ally.cell, "to": home,
		"adjacent": adjacent, "label": "贴身接应" if adjacent else "接应受阻"})


func _record_south_block(index: int, events: Array[Dictionary]) -> void:
	var start: Vector2i = units[index].cell
	var clear := _step_to(start, _is_past_south_exit, gate.cell, func(_occupant: int) -> bool: return true)
	if clear == start:
		return
	var cells: Array[Vector2i] = []
	var names := PackedStringArray()
	# Mark occupants that would still prevent passage on their own.
	for blocker_index in units.size():
		var blocker := units[blocker_index]
		if blocker_index == index or blocker.hp <= 0 or blocker.get("cargo", false):
			continue
		var first := _step_to(start, _is_past_south_exit, gate.cell,
			func(occupant: int) -> bool: return occupant != blocker_index)
		if first == start:
			cells.append(blocker.cell)
			names.append(blocker.short_name)
	var label := "南路暂时不通" if names.is_empty() else "南路受阻 · %s占道" % "、".join(names)
	events.append({"type": "route_block", "index": index, "target": index, "from": start,
		"to": start if cells.is_empty() else cells[0], "blocked_cells": cells, "label": label})


func _try_charge(index: int, events: Array[Dictionary]) -> bool:
	var actor := units[index]
	if actor.has("charge_cell"):
		var cell: Vector2i = actor.charge_cell
		actor.erase("charge_cell")
		var target_index := unit_at(cell)
		if actor.get("interrupted_beat", -1) == tick:
			events.append(_charge_cue(index, cell, "cancel", "冲势被截"))
		elif target_index < 0 or units[target_index].team != 0:
			events.append(_charge_cue(index, cell, "miss", "冲向空格"))
		else:
			_resolve_hit(index, units[target_index], events)
			events.back()["charge"] = "release"
		if first_charge.is_empty():
			first_charge = events.back().merged({"beat": tick})
		return true
	var target := _wooden_target(actor)
	if target.is_empty():
		return false
	actor["charge_cell"] = target.cell
	events.append(_charge_cue(index, target.cell, "prepare", "蓄势 · 第 %d 拍冲此格" % (tick + 1), units.find(target)))
	return true


func _charge_cue(index: int, cell: Vector2i, state: String, label: String, target := -1) -> Dictionary:
	return {"type": "hold", "index": index, "target": index if target < 0 else target,
		"from": units[index].cell, "to": cell, "adjacent": false, "charge": state, "label": label}


func _strike_damage(actor: Dictionary, target: Dictionary) -> int:
	var damage := super._strike_damage(actor, target)
	if actor.team == 1 and target == units[0] and _cover_pending() and units[1].hp > 0 \
			and distance(units[1].cell, target.cell) == 1:
		var reduced := maxi(0, damage - COVER_LIMIT)
		cover_amount = mini(target.hp, damage) - mini(target.hp, reduced)
		if cover_amount > 0:
			cover_beat = tick
			return reduced
	return damage


func _resolve_hit(index: int, target: Dictionary, events: Array[Dictionary]) -> void:
	var actor := units[index]
	var skill := _queued_form(actor, target.cell)
	var wings: Array[Dictionary] = []
	if skill.get("effect") == "sweep":
		wings = _sweep_wings(actor.cell, target.cell)
	var first := events.size()
	var previous_cover := cover_beat
	if not wings.is_empty() and sweep_strikes > 0:
		_apply_hit(index, target, int(skill.damage), events)
	else:
		super._resolve_hit(index, target, events)
	if cover_beat != previous_cover:
		events[first]["cover"] = {"name": units[1].short_name, "label": "接应",
			"amount": cover_amount, "cell": units[1].cell}
	if target == gate and gate.hp == 0:
		broken_by = actor.short_name
		gate_broken_beat = tick
	elif index == 0 and target != gate and opening_hit.is_empty():
		opening_hit = {"id": target.id, "name": target.short_name, "beat": tick, "damage": int(events[first].damage)}
	if skill.get("effect") == "sweep":
		sweep_strikes += 1
		sweep_targets[target.id] = true
		sweep_damage += int(events.back().damage)
		for rival: Dictionary in wings:
			_apply_hit(index, rival, int(skill.damage), events)
			sweep_targets[rival.id] = true
			sweep_damage += int(events.back().damage)
		_label_sweep(events, first, skill)


func _can_sweep(actor: Dictionary) -> bool:
	return actor.id == "jiang" and form(chosen).get("effect") == "sweep" and sweep_strikes < 2
