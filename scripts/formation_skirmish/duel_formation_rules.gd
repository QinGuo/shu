extends "res://scripts/formation_skirmish/formation_skirmish.gd"

const BASIC := "strike"
const PINE_FORM := "pine_wind_strike"
const AXIAL_NEIGHBORS := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 1),
	Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, -1)]

var title := ""
var win_text := ""
var loss_text := ""
var briefing := ""
var beat_limit := 4
var learned_forms: Array[Dictionary] = []
var chosen := BASIC
var first_form_used := ""
var first_form_damage := 0
var pushed_hexes := 0
var push_blocker := ""
var guard_absorbed := 0
var interrupted := false
var stride_used := false
var opening_hold := false
var held_opening := false
var first_cell := Vector2i(-1, -1)
var first_wound: Dictionary = {}
var record_duel_review := false
var recorded_duel_review: Array[Dictionary] = []
var _abandoned := false
var _basic_attacks: Array[Dictionary] = []
var _opening_definition: Dictionary


func configure(definition: Dictionary) -> Dictionary:
	var opening: Dictionary = definition.units[0]
	for skill: Dictionary in definition.skills:
		if skill.id in opening.skills and skill.id != "guard":
			learned_forms.append(skill.duplicate())
	var basic := form(BASIC)
	if basic.is_empty():
		return {"ok": false, "reason": "剑坪缺少基础剑式。"}
	_opening_definition = definition
	deploy_count = 1
	_deployment_columns = 4
	board_size = Vector2i(int(definition.width), int(definition.height))
	for pos: Array in definition.obstacles:
		obstacles.append(_cell(pos))
	var copy: Dictionary = definition.presentation
	title = str(copy.title)
	win_text = str(copy.win)
	loss_text = str(copy.loss)
	briefing = str(copy.open_log)
	beat_limit = int(definition.round_limit)
	for member: Dictionary in definition.units:
		var ally: bool = member.team == "player"
		var attack: Dictionary = basic if ally else member.attack
		_basic_attacks.append({"label": str(attack.get("label", "出手")), "effect": str(attack.get("effect", "strike"))})
		units.append({"id": member.id, "name": member.name,
			"short_name": {"jiang": "砚秋", "tinglan": "听岚"}.get(member.id, member.name),
			"team": 0 if ally else 1, "cell": _cell(member.pos), "hp": int(member.hp),
			"max_hp": int(member.get("max_hp", member.hp)), "power": int(attack.damage), "reach": int(attack.range),
			"guard_beat": int(member.get("opening_guard", false)) if ally else -1,
			"opening_steps": int(member.get("opening_steps", 0)), "familiar_forms": member.get("familiar_forms", [])})
	return {"ok": true}


func form(id: String) -> Dictionary:
	for skill: Dictionary in learned_forms:
		if skill.id == id:
			return skill
	return {}


func choose_form(id: String) -> bool:
	if tick != 0 or not outcome.is_empty() or form(id).is_empty():
		return false
	chosen = id
	return true


func set_opening_hold(hold: bool) -> bool:
	if tick != 0 or not outcome.is_empty():
		return false
	opening_hold = hold
	return true


func opening_reaches() -> bool:
	return _in_reach(units[0], units[0].cell, units[1].cell)


func rival_reaches() -> bool:
	return _in_reach(units[1], units[1].cell, units[0].cell)


func opening_pierce_obstacle() -> Vector2i:
	var skill := _queued_form(units[0], units[1].cell)
	if skill.get("effect", "") != "pierce" or distance(units[0].cell, units[1].cell) != 2:
		return Vector2i(-1, -1)
	var midpoint := _two_hex_midpoint(units[0].cell, units[1].cell)
	return midpoint if midpoint in obstacles else Vector2i(-1, -1)


func opening_forecast() -> Array[Dictionary]:
	if _opening_definition.is_empty() or tick != 0 or not outcome.is_empty():
		return []
	return _forecast_opening_rows(_copy_opening())


func preview_duel_exchange(form_id: String) -> Dictionary:
	if _opening_definition.is_empty() or tick != 0 or not outcome.is_empty() or form(form_id).is_empty():
		return {}
	var trial := _copy_opening()
	trial.choose_form(form_id)
	var rows := _forecast_opening_rows(trial)
	var health := [trial.units[0].hp, trial.units[1].hp]
	for row: Dictionary in rows:
		for event: Dictionary in row.actions:
			if event.type == "hit" and event.index == 0 and event.damage > 0:
				return {"health": health, "first_hit": event.merged({"beat": row.beat})}
	return {"health": health, "first_hit": {}}


func preview_opening_order(hold: bool) -> Dictionary:
	if _opening_definition.is_empty() or tick != 0 or not outcome.is_empty():
		return {}
	var trial := _copy_opening()
	trial.set_opening_hold(hold)
	var rows := _forecast_opening_rows(trial)
	var health := Vector2i(trial.units[0].hp, trial.units[1].hp)
	while trial.outcome.is_empty():
		trial.advance()
	return {"rows": rows, "health": health, "outcome": trial.outcome}


func apply_duel_setup(setup: Dictionary) -> bool:
	if tick != 0 or not outcome.is_empty() or form(setup.form).is_empty() or not deploy(0, setup.cell):
		return false
	return choose_form(setup.form) and set_opening_hold(setup.hold)


func retry_summary(suggestion: Dictionary) -> String:
	match suggestion.get("change", ""):
		"order":
			return "原站位、原剑式 · 首拍改%s · 预计胜" % ("守位" if suggestion.hold else "进身")
		"cell":
			return "移到标记青格 · 预计胜"
		"form":
			return "原站位、原指令 · 换%s · 预计胜" % form(suggestion.form).label
		_:
			return ""


func preview_first_beat_landings() -> Dictionary[Vector2i, Dictionary]:
	var landings: Dictionary[Vector2i, Dictionary] = {}
	if _opening_definition.is_empty() or tick != 0 or not outcome.is_empty():
		return landings
	for row in board_size.y:
		for column in _deployment_columns:
			var cell := Vector2i(column, row)
			if not can_deploy(cell):
				continue
			var trial := _copy_opening()
			trial.deploy(0, cell)
			var before: int = trial.units[0].hp
			trial.advance()
			landings[cell] = {"damage": before - int(trial.units[0].hp), "guarded": trial.guard_absorbed}
	return landings


func retry_suggestion(start: Vector2i, allow_order_change: bool) -> Dictionary:
	if outcome != "败" or _abandoned or _opening_definition.is_empty():
		return {}
	var alternatives: Array[Dictionary] = []
	if allow_order_change:
		alternatives.append({"change": "order", "cell": start, "form": chosen, "hold": not opening_hold})
	for direction: Vector2i in AXIAL_NEIGHBORS:
		var cell := _offset(_axial(start) + direction)
		alternatives.append({"change": "cell", "cell": cell, "form": chosen, "hold": opening_hold})
	for skill: Dictionary in learned_forms:
		if skill.id != chosen:
			alternatives.append({"change": "form", "cell": start, "form": skill.id, "hold": opening_hold})
	for alternative: Dictionary in alternatives:
		var trial: RefCounted = get_script().new()
		trial.configure(_opening_definition)
		if not trial.apply_duel_setup(alternative):
			continue
		while trial.outcome.is_empty():
			trial.advance()
		if trial.outcome == "胜":
			return alternative
	return {}


func _forecast_opening_rows(trial: RefCounted) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for _beat in _opening_beat_count():
		var health: Array[int] = []
		for actor: Dictionary in trial.units:
			health.append(actor.hp)
		var actions: Array[Dictionary] = trial.advance()
		var stopped := PackedStringArray()
		for actor: Dictionary in trial.units:
			if actor.hp > 0 and actor.get("interrupted_beat", -1) == trial.tick:
				stopped.append(actor.short_name)
		rows.append({"beat": trial.tick, "health": health, "actions": actions, "stopped": stopped})
		if not trial.outcome.is_empty():
			break
	return rows


func _opening_beat_count() -> int:
	return OPENING_BEATS


func _copy_opening() -> RefCounted:
	var trial: RefCounted = get_script().new()
	trial.configure(_opening_definition)
	for index in deploy_count:
		trial.units[index].cell = units[index].cell
	trial.choose_form(chosen)
	trial.set_opening_hold(opening_hold)
	return trial


func _take_turn(index: int, events: Array[Dictionary]) -> void:
	if index == 0 and tick == 1 and opening_hold:
		var actor := units[index]
		var target := _nearest_enemy(actor)
		if not target.is_empty() and not _in_reach(actor, actor.cell, target.cell):
			events.append({"type": "hold", "index": index, "target": units.find(target),
				"from": actor.cell, "to": actor.cell, "label": "守位", "adjacent": false})
			held_opening = true
			return
	super._take_turn(index, events)


func advance() -> Array[Dictionary]:
	if tick == 0 and not units.is_empty():
		first_cell = units[0].cell
	var before: Array[Dictionary] = []
	if record_duel_review and outcome.is_empty():
		before = units.duplicate(true)
	var events := super.advance()
	if outcome.is_empty() and tick >= beat_limit:
		outcome = "和"
	if not before.is_empty():
		recorded_duel_review.append({"beat": tick, "before": before,
			"after": units.duplicate(true), "events": events.duplicate(true)})
	return events


func duel_review_digest() -> String:
	return JSON.stringify(recorded_duel_review).sha256_text()


func abandon() -> void:
	if outcome.is_empty():
		_abandoned = true
		outcome = "败"


func settlement() -> Dictionary:
	var phase := "player"
	var reason := ""
	if not outcome.is_empty():
		phase = "won" if outcome == "胜" else "lost"
		reason = "abandoned" if _abandoned else ("victory" if outcome == "胜" else ("timeout" if outcome == "和" else "defeat"))
	return {"phase": phase, "outcome": reason, "round": tick, "units": units.duplicate(true)}


func performed_form_text() -> String:
	if first_form_used.is_empty():
		return ""
	var details := PackedStringArray(["%s命中 %d 点" % [form(first_form_used).label, first_form_damage]])
	if pushed_hexes > 0:
		details.append("击退 %d 格，对手本拍收势" % pushed_hexes)
	if not push_blocker.is_empty():
		details.append(push_blocker)
	if interrupted:
		details.append("打断本拍来势")
	return "，".join(details) + "。"


func _queued_form(actor: Dictionary, _target: Vector2i) -> Dictionary:
	if actor.id == "jiang" and chosen != BASIC and first_form_used.is_empty():
		return form(chosen)
	return {}


func _in_reach(actor: Dictionary, from: Vector2i, target: Vector2i) -> bool:
	var skill := _queued_form(actor, target)
	var reach := int(skill.get("range", actor.reach))
	var interval := distance(from, target)
	return interval <= reach and (interval != 2 or _two_hex_line_open(from, target))


func _strike_damage(actor: Dictionary, target: Dictionary) -> int:
	var damage := int(_queued_form(actor, target.cell).get("damage", actor.power))
	if tick == int(target.guard_beat):
		var reduced := maxi(0, damage - 3)
		guard_absorbed += mini(damage, int(target.hp)) - mini(reduced, int(target.hp))
		return reduced
	return damage


func _resolve_hit(index: int, target: Dictionary, events: Array[Dictionary]) -> void:
	var actor := units[index]
	var skill := _queued_form(actor, target.cell)
	var previous_guard := guard_absorbed
	super._resolve_hit(index, target, events)
	var hit: Dictionary = events.back()
	hit["basic_attack"] = _basic_attacks[index]
	if guard_absorbed > previous_guard:
		hit["guarded"] = guard_absorbed - previous_guard
		hit["guard_label"] = "守势"
	if first_wound.is_empty() and hit.target == 0 and hit.damage > 0:
		var attack: String = hit.basic_attack.label if skill.is_empty() else skill.label
		first_wound = {"beat": tick, "attack": attack, "before": target.hp + hit.damage, "after": target.hp}
	if skill.is_empty():
		return
	_label_form(hit, skill)
	if skill.effect == "sweep":
		hit["sweep_cells"] = [hit.to]
	first_form_used = str(skill.id)
	first_form_damage = int(hit.damage)
	if target.hp == 0:
		return
	if skill.get("guard_after", false):
		actor.guard_beat = tick
		hit["guard_after"] = true
	match str(skill.effect):
		"push":
			var shove := _push(actor.cell, target, int(skill.push_distance))
			hit["push"] = shove
			pushed_hexes = int(shove.steps)
			push_blocker = str(shove.blocker)
			if pushed_hexes > 0:
				target["interrupted_beat"] = tick
		"interrupt":
			target["interrupted_beat"] = tick
			hit["interrupted"] = true
			interrupted = true
	# A practiced opening can spring forward after a thrust or knockback.
	if skill.id in actor.familiar_forms and not _in_reach(actor, actor.cell, target.cell):
		var step := _next_step(actor, target.cell)
		if step != actor.cell:
			actor.cell = step
			actor["familiar_used"] = true
			hit["follow_step"] = step


func _label_form(hit: Dictionary, skill: Dictionary) -> void:
	hit["form"] = skill.label
	hit["effect"] = skill.effect


func _label_sweep(events: Array[Dictionary], first: int, skill: Dictionary) -> void:
	var cells: Array[Vector2i] = []
	for index in range(first, events.size()):
		var hit := events[index]
		cells.append(hit.to)
		if index > first:
			hit["sweep_followup"] = true
	var primary := events[first]
	_label_form(primary, skill)
	primary["sweep_cells"] = cells


func _move_toward(actor: Dictionary, target: Vector2i) -> Vector2i:
	var original: Vector2i = actor.cell
	var step := super._move_toward(actor, target)
	if tick != 1 or int(actor.get("opening_steps", 0)) == 0 or step == original or _in_reach(actor, step, target):
		return step
	actor.cell = step
	var extra := _next_step(actor, target)
	actor.cell = original
	stride_used = stride_used or extra != step
	return extra


func _cell(value: Array) -> Vector2i:
	return Vector2i(int(value[0]), int(value[1]))


func _sweep_wings(from: Vector2i, target: Vector2i) -> Array[Dictionary]:
	var wings: Array[Dictionary] = []
	var center := _axial(target)
	var direction := AXIAL_NEIGHBORS.find(center - _axial(from))
	if direction < 0:
		return wings
	for wing: int in [-1, 1]:
		var cell := _offset(center + AXIAL_NEIGHBORS[posmod(direction + wing, AXIAL_NEIGHBORS.size())])
		var index := unit_at(cell)
		if index >= deploy_count and not units[index].get("cargo", false):
			wings.append(units[index])
	return wings
