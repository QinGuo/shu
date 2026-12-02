extends RefCounted

const SIZE := Vector2i(6, 4)
const LIMIT := 18
const OPENING_BEATS := 2
const EVEN_STEPS := [Vector2i.RIGHT, Vector2i(0, 1), Vector2i(-1, 1), Vector2i(0, -1), Vector2i(-1, -1), Vector2i.LEFT]
const ODD_STEPS := [Vector2i.RIGHT, Vector2i(1, 1), Vector2i(0, 1), Vector2i(1, -1), Vector2i(0, -1), Vector2i.LEFT]
const ROSTER := [
	{"name": "江砚秋", "team": 0, "cell": Vector2i(0, 2), "hp": 12, "power": 6, "reach": 1},
	{"name": "护阵木人", "team": 0, "cell": Vector2i(1, 1), "hp": 20, "power": 2, "reach": 1},
	{"name": "冲阵木人", "team": 1, "cell": Vector2i(4, 1), "hp": 14, "power": 4, "reach": 1},
	{"name": "截路木人", "team": 1, "cell": Vector2i(5, 2), "hp": 10, "power": 3, "reach": 2},
]

var units: Array[Dictionary] = []
var tick := 0
var outcome := ""
var defeats: Array[String] = []
var board_size := SIZE
var obstacles: Array[Vector2i] = []
var deploy_count := 2
var _deployment_columns := 2


func reset() -> void:
	units.assign(ROSTER.duplicate(true))
	for unit: Dictionary in units:
		unit["max_hp"] = unit.hp
	tick = 0
	outcome = ""
	defeats.clear()


func deploy(index: int, cell: Vector2i) -> bool:
	if tick > 0 or index < 0 or index >= deploy_count or not can_deploy(cell):
		return false
	var occupant := unit_at(cell)
	if occupant >= 0 and occupant != index:
		units[occupant].cell = units[index].cell
	units[index].cell = cell
	return true


func can_deploy(cell: Vector2i) -> bool:
	if not Rect2i(0, 0, _deployment_columns, board_size.y).has_point(cell) or cell in obstacles:
		return false
	var occupant := unit_at(cell)
	return occupant < 0 or occupant < deploy_count


func unit_at(cell: Vector2i) -> int:
	for index in units.size():
		var unit: Dictionary = units[index]
		if unit.hp > 0 and unit.cell == cell:
			return index
	return -1


func opening_forecast() -> Array[Dictionary]:
	return []


func _forecast_beats(trial: RefCounted, subject: Dictionary, allies := PackedInt32Array()) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for _beat in OPENING_BEATS:
		var before: int = subject.hp
		var moves: Array[Dictionary] = trial.advance()
		var shown := moves.filter(func(event: Dictionary) -> bool:
			return trial.units[event.index].team == 1 or event.index in allies)
		var stopped := PackedStringArray()
		for actor: Dictionary in trial.units:
			if actor.team == 1 and actor.get("interrupted_beat", -1) == trial.tick:
				stopped.append(actor.short_name)
		rows.append({"beat": trial.tick, "before": before, "after": subject.hp,
			"actions": shown, "stopped": stopped})
		if not trial.outcome.is_empty():
			break
	return rows


func advance() -> Array[Dictionary]:
	var events: Array[Dictionary] = []
	if not outcome.is_empty():
		return events
	tick += 1
	for index in units.size():
		var actor: Dictionary = units[index]
		if actor.hp <= 0 or actor.get("cargo", false):
			continue
		_take_turn(index, events)
		outcome = _outcome()
		if not outcome.is_empty():
			break
	if outcome.is_empty() and tick >= LIMIT:
		outcome = "和"
	return events


func _take_turn(index: int, events: Array[Dictionary]) -> void:
	var actor := units[index]
	var target := _nearest_enemy(actor)
	if target.is_empty():
		return
	if _in_reach(actor, actor.cell, target.cell):
		_resolve_hit(index, target, events)
	else:
		var next := _move_toward(actor, target.cell)
		if next != actor.cell:
			events.append({"type": "move", "index": index, "from": actor.cell, "to": next,
				"target": units.find(target)})
			actor.cell = next


func _take_basket_guard_turn(index: int, basket_index: int, events: Array[Dictionary]) -> void:
	var actor := units[index]
	var home: Vector2i = units[basket_index].cell
	var adjacent := distance(actor.cell, home) == 1
	if not adjacent:
		var step := _step_to(actor.cell, func(cell: Vector2i) -> bool: return distance(cell, home) == 1)
		if step != actor.cell:
			events.append({"type": "move", "index": index, "target": basket_index,
				"from": actor.cell, "to": step, "approach_basket": true})
			actor.cell = step
			return
	var target := _nearest_enemy(actor)
	if not target.is_empty() and _in_reach(actor, actor.cell, target.cell):
		_resolve_hit(index, target, events)
	else:
		events.append({"type": "hold", "index": index, "target": basket_index,
			"from": actor.cell, "to": home, "adjacent": adjacent})


func _resolve_hit(index: int, target: Dictionary, events: Array[Dictionary]) -> void:
	_apply_hit(index, target, _strike_damage(units[index], target), events)


func _apply_hit(index: int, target: Dictionary, amount: int, events: Array[Dictionary]) -> void:
	var actor := units[index]
	var damage := mini(target.hp, amount)
	target.hp -= damage
	events.append({"type": "hit", "index": index, "target": units.find(target), "damage": damage,
		"from": actor.cell, "to": target.cell})
	if target.hp == 0:
		defeats.append(target.name)


func _in_reach(actor: Dictionary, from: Vector2i, target: Vector2i) -> bool:
	return distance(from, target) <= actor.reach


func _strike_damage(actor: Dictionary, _target: Dictionary) -> int:
	return int(actor.power)


func _outcome() -> String:
	if _remaining(1) == 0:
		return "胜"
	return "败" if _remaining(0) == 0 else ""


func distance(first: Vector2i, second: Vector2i) -> int:
	var delta := _axial(second) - _axial(first)
	return maxi(maxi(absi(delta.x), absi(delta.y)), absi(delta.x + delta.y))


func _axial(cell: Vector2i) -> Vector2i:
	return Vector2i(cell.x - (cell.y >> 1), cell.y)


func _offset(axial: Vector2i) -> Vector2i:
	return Vector2i(axial.x + (axial.y >> 1), axial.y)


func _two_hex_line_open(from: Vector2i, target: Vector2i) -> bool:
	var midpoint := _two_hex_midpoint(from, target)
	return midpoint.x >= 0 and midpoint not in obstacles and unit_at(midpoint) < 0


func _two_hex_midpoint(from: Vector2i, target: Vector2i) -> Vector2i:
	var delta := _axial(target) - _axial(from)
	if delta.x != 0 and delta.y != 0 and delta.x + delta.y != 0:
		return Vector2i(-1, -1)
	return _offset(_axial(from) + Vector2i(delta.x >> 1, delta.y >> 1))


func _remaining(team: int) -> int:
	var standing := 0
	for unit: Dictionary in units:
		if unit.team == team and unit.hp > 0 and not unit.get("cargo", false):
			standing += 1
	return standing


func _nearest_enemy(actor: Dictionary) -> Dictionary:
	if actor.get("interrupted_beat", -1) == tick:
		return {}
	var cargo_index := int(actor.get("cargo_target", -1))
	if cargo_index >= 0:
		return units[cargo_index]
	var closest: Dictionary = {}
	var best := board_size.x + board_size.y
	for unit: Dictionary in units:
		if unit.team == actor.team or unit.hp <= 0 or unit.get("cargo", false):
			continue
		var interval := distance(actor.cell, unit.cell)
		if interval < best:
			closest = unit
			best = interval
	return closest


func _push(from: Vector2i, target: Dictionary, limit: int, obstacle_label := "山石挡路") -> Dictionary:
	var origin: Vector2i = target.cell
	var direction := _axial(origin) - _axial(from)
	var bounds := Rect2i(Vector2i.ZERO, board_size)
	var result := {"landing": origin, "steps": 0, "blocker": ""}
	for _step in limit:
		var next := _offset(_axial(target.cell) + direction)
		if not bounds.has_point(next):
			result.blocker = "场边挡路"
		elif next in obstacles:
			result.blocker = obstacle_label
		elif unit_at(next) >= 0:
			result.blocker = "退路被占"
		if not str(result.blocker).is_empty():
			result["blocked_cell"] = next
			break
		target.cell = next
		result.landing = next
		result.steps += 1
	return result


func _next_step(actor: Dictionary, target: Vector2i) -> Vector2i:
	return _step_to(actor.cell, func(cell: Vector2i) -> bool: return _in_reach(actor, cell, target))


func _step_to(start: Vector2i, accepts: Callable, avoid: Vector2i = Vector2i(-1, -1),
		can_pass_occupant := Callable()) -> Vector2i:
	var frontier: Array[Vector2i] = [start]
	var first_steps := {start: start}
	var bounds := Rect2i(Vector2i.ZERO, board_size)
	while not frontier.is_empty():
		var cell: Vector2i = frontier.pop_front()
		var steps := EVEN_STEPS if cell.y % 2 == 0 else ODD_STEPS
		for direction: Vector2i in steps:
			var next := cell + direction
			if not bounds.has_point(next) or first_steps.has(next) or next in obstacles or next == avoid:
				continue
			var occupant := unit_at(next)
			if occupant >= 0 and (not can_pass_occupant.is_valid() or not can_pass_occupant.call(occupant)):
				continue
			var first: Vector2i = next if cell == start else first_steps[cell]
			if accepts.call(next):
				return first
			first_steps[next] = first
			frontier.append(next)
	return start


func _move_toward(actor: Dictionary, target: Vector2i) -> Vector2i:
	return _next_step(actor, target)
