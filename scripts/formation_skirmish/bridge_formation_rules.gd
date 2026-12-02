extends "res://scripts/formation_skirmish/formation_skirmish.gd"

const BASKET := 4
const JIANG := 0
const TINGLAN := 1
const RAIDER := 2
const HOLD_BEATS := 6
const SHORT_NAMES := {"jiang": "砚秋", "tinglan": "听岚", "ram": "拦桥", "sweep": "侧路"}
const IDS := ["jiang", "tinglan", "ram", "sweep"]

var briefing := ""
var title := ""
var win_text := ""
var loss_text := ""
var guarded_damage := 0
var pierce_uses := 0
var basket_guard := false
var returning_tide_selected := false
var returning_tide_hit: Dictionary
var opening_cells: Array[Vector2i] = []
var _returning_tide: Dictionary
var _definition: Dictionary
var _cover_actor := ""
var _cover_absorbed := 0
var _abandoned := false
var _basic_attacks: Array[Dictionary] = []


func configure(definition: Dictionary) -> Dictionary:
	_definition = definition
	board_size = Vector2i(int(definition.width), int(definition.height))
	_deployment_columns = 4
	briefing = str(definition.presentation.open_log)
	title = str(definition.presentation.title)
	win_text = str(definition.presentation.win)
	loss_text = str(definition.presentation.loss)
	for position: Array in definition.obstacles:
		obstacles.append(_cell(position))
	var piece_by_id := {}
	var skills := {}
	for member: Dictionary in definition.units:
		piece_by_id[member.id] = member
	for skill: Dictionary in definition.skills:
		skills[skill.id] = skill
	for id: String in IDS:
		var piece: Dictionary = piece_by_id.get(id, {})
		if piece.is_empty():
			return {"ok": false, "reason": "石桥布阵缺少出场人物。"}
		var ally: bool = piece.team == "player"
		var attack: Dictionary = skills.strike if ally else piece.attack
		_basic_attacks.append({"label": str(attack.get("label", "出手")), "effect": str(attack.get("effect", "strike"))})
		var long_sword: bool = ally and "pierce" in piece.skills
		units.append({"id": id, "name": piece.name, "short_name": SHORT_NAMES[id], "team": 0 if ally else 1,
			"cell": _cell(piece.pos), "hp": int(piece.hp), "max_hp": int(piece.max_hp),
			"power": int(attack.damage), "reach": 2 if long_sword else int(attack.range), "pierce": long_sword,
			"cover": ally and "cover" in piece.skills,
			"opening_guard": bool(piece.get("opening_guard", false))})
	units[RAIDER]["cargo_target"] = BASKET
	if "push" in piece_by_id.jiang.skills:
		_returning_tide = skills.get("push", {})
	var cargo: Dictionary = definition.objective
	units.append({"id": "basket", "name": cargo.name, "short_name": cargo.name, "team": 0, "cargo": true,
		"cell": _cell(cargo.pos), "hp": int(cargo.hp), "max_hp": int(cargo.max_hp)})
	return {"ok": true}


func trial_copy(positions: Array[Vector2i]) -> RefCounted:
	var trial: RefCounted = get_script().new()
	trial.configure(_definition)
	trial.set_basket_guard(basket_guard)
	trial.choose_returning_tide(returning_tide_selected)
	for index in positions.size():
		trial.deploy(index, positions[index])
	return trial


func deploy_lineup(positions: Array[Vector2i]) -> bool:
	if tick != 0 or not outcome.is_empty() or positions.size() != deploy_count:
		return false
	var occupied := {}
	for cell: Vector2i in positions:
		if occupied.has(cell) or not can_deploy(cell):
			return false
		occupied[cell] = true
	for index in positions.size():
		deploy(index, positions[index])
	return true


func set_basket_guard(enabled: bool) -> bool:
	if tick != 0 or not outcome.is_empty():
		return false
	basket_guard = enabled
	return true


func knows_returning_tide() -> bool:
	return not _returning_tide.is_empty()


func choose_returning_tide(enabled: bool) -> bool:
	if tick != 0 or not outcome.is_empty() or (enabled and not knows_returning_tide()):
		return false
	returning_tide_selected = enabled
	return true


func compare_openings() -> Array[Dictionary]:
	if tick != 0 or not outcome.is_empty() or not knows_returning_tide():
		return []
	var positions: Array[Vector2i] = [units[JIANG].cell, units[TINGLAN].cell]
	var results: Array[Dictionary] = []
	for returning_tide: bool in [false, true]:
		var trial := trial_copy(positions)
		trial.choose_returning_tide(returning_tide)
		while trial.outcome.is_empty():
			trial.advance()
		var cargo: Dictionary = trial.units[BASKET]
		results.append({"won": trial.outcome == "胜", "hp": cargo.hp, "max_hp": cargo.max_hp})
	return results


func suggest_redeployment(original_hp: int, original_retreats: Array, originally_won: bool) -> Dictionary:
	if tick != 0 or not outcome.is_empty():
		return {}
	if originally_won and original_hp == units[BASKET].max_hp and original_retreats.is_empty():
		return {}
	var positions: Array[Vector2i] = [units[JIANG].cell, units[TINGLAN].cell]
	var best := {}
	var best_score := -1
	var distance_weight := board_size.x + board_size.y + 1
	var reserve_weight := int(units[BASKET].max_hp) + 1
	for index in positions.size():
		for row in board_size.y:
			for column in _deployment_columns:
				var cell := Vector2i(column, row)
				if cell in positions or not can_deploy(cell):
					continue
				var trial := trial_copy(positions)
				trial.deploy(index, cell)
				while trial.outcome.is_empty():
					trial.advance()
				var hp: int = trial.units[BASKET].hp
				var retreats: Array[String] = trial.allied_retreats()
				if trial.outcome != "胜" or hp < original_hp:
					continue
				if retreats.any(func(member: String) -> bool: return member not in original_retreats):
					continue
				var saved := original_retreats.size() - retreats.size()
				if originally_won and hp == original_hp and saved == 0:
					continue
				var score := (saved * reserve_weight + hp + 1) * distance_weight - distance(positions[index], cell)
				if score > best_score:
					best_score = score
					best = {"index": index, "from": positions[index], "cell": cell, "hp": hp, "retreats": retreats}
	return best


func compare_guard_orders(include_board := false) -> Array[Dictionary]:
	if tick != 0 or not outcome.is_empty():
		return []
	var positions: Array[Vector2i] = [units[JIANG].cell, units[TINGLAN].cell]
	var results: Array[Dictionary] = []
	for guard: bool in [false, true]:
		var trial := trial_copy(positions)
		trial.set_basket_guard(guard)
		var durability := PackedInt32Array([trial.units[BASKET].hp])
		var first_hit := {}
		var raider_retreat := {}
		var raider_health: int = trial.units[RAIDER].hp
		var ally_health := PackedInt32Array([trial.units[JIANG].hp, trial.units[TINGLAN].hp])
		var retreats := {}
		var board: Array[Dictionary] = []
		while trial.outcome.is_empty():
			var events: Array[Dictionary] = trial.advance()
			var remaining: int = durability[-1]
			var basket_hits: Array[Dictionary] = []
			for event: Dictionary in events:
				if event.type != "hit":
					continue
				if event.target == BASKET:
					if include_board and event.damage > 0:
						basket_hits.append(event)
					if first_hit.is_empty():
						first_hit = {"beat": trial.tick, "before": remaining, "after": remaining - event.damage,
							"cover": event.get("cover", {})}
					remaining -= event.damage
				elif event.target == RAIDER:
					raider_health -= event.damage
					if raider_health == 0:
						raider_retreat = {"beat": trial.tick, "actor": trial.units[event.index].short_name}
				elif event.target < trial.deploy_count:
					ally_health[event.target] -= event.damage
					if event.damage > 0 and ally_health[event.target] == 0:
						retreats[event.target] = {"beat": trial.tick, "hit": event}
			durability.append(remaining)
			if include_board:
				var tinglan: Dictionary = trial.units[TINGLAN]
				board.append({"cell": tinglan.cell, "retreated": tinglan.hp == 0, "hits": basket_hits})
		var order := {"won": trial.outcome == "胜", "durability": durability, "first_hit": first_hit,
			"raider_retreat": raider_retreat, "retreats": retreats}
		if include_board:
			order["board"] = board
		results.append(order)
	return results


func returning_tide_report() -> String:
	if returning_tide_hit.is_empty():
		return ""
	var parts := PackedStringArray(["回澜剑命中 %d 点" % returning_tide_hit.damage])
	var shove: Dictionary = returning_tide_hit.get("push", {})
	if int(shove.get("steps", 0)) > 0:
		parts.append("击退 %d 格" % shove.steps)
	if not str(shove.get("blocker", "")).is_empty():
		parts.append(str(shove.blocker))
	return "，".join(parts) + "。"


func opening_forecast() -> Array[Dictionary]:
	if units.size() <= BASKET or tick != 0 or not outcome.is_empty():
		return []
	var positions: Array[Vector2i] = [units[0].cell, units[1].cell]
	var trial := trial_copy(positions)
	var allies := PackedInt32Array()
	if returning_tide_selected:
		allies.append(JIANG)
	if basket_guard:
		allies.append(TINGLAN)
	return _forecast_beats(trial, trial.units[BASKET], allies)


func forecast_first_contact(index: int) -> Dictionary:
	if tick != 0 or not outcome.is_empty() or index < RAIDER or index > BASKET:
		return {}
	var positions: Array[Vector2i] = [units[JIANG].cell, units[TINGLAN].cell]
	var trial := trial_copy(positions)
	var steps: Array[Dictionary] = []
	while trial.outcome.is_empty():
		var before: Array[Dictionary] = trial.units.duplicate(true)
		var events: Array[Dictionary] = trial.advance()
		for ordinal in events.size():
			var event := events[ordinal]
			if event.type == "move" and (event.index == index or (index == BASKET and event.target == BASKET)):
				steps.append(event)
			if event.type == "hit" and (event.target == index or event.index == index):
				return {"steps": steps, "ordinal": ordinal, "beat": trial.tick, "before": before, "events": events}
	return {"steps": steps, "ordinal": -1, "beat": trial.tick}


func update_perks_text() -> String:
	var notes := PackedStringArray()
	if units[0].opening_guard:
		notes.append("调息 · 首拍受击减 3")
	if units[0].pierce:
		notes.append("穿云剑 · 直线两格")
	if units[0].cover or units[1].cover:
		notes.append("护篓 · 贴邻可挡一次")
	return "   ".join(notes)


func advance() -> Array[Dictionary]:
	if tick == 0 and outcome.is_empty():
		opening_cells.assign([units[JIANG].cell, units[TINGLAN].cell])
	var events := super.advance()
	if outcome.is_empty() and tick == HOLD_BEATS:
		outcome = "胜"
	return events


func abandon() -> void:
	if outcome.is_empty():
		_abandoned = true
		outcome = "败"


func allied_retreats() -> Array[String]:
	var retreated: Array[String] = []
	for index in deploy_count:
		if units[index].hp == 0:
			retreated.append(units[index].id)
	return retreated


func settlement() -> Dictionary:
	var cargo := units[BASKET]
	var phase := "player"
	var reason := ""
	if not outcome.is_empty():
		phase = "won" if outcome == "胜" else "lost"
		reason = "abandoned" if _abandoned else ("victory" if outcome == "胜" else "defeat")
	var casts := {} if _cover_actor.is_empty() else {_cover_actor: {"cover": 1}}
	if not returning_tide_hit.is_empty():
		var jiang: Dictionary = casts.get_or_add("jiang", {})
		jiang["push"] = 1
	return {"phase": phase, "outcome": reason, "round": tick, "objective": cargo.duplicate(),
		"units": units.slice(0, BASKET).duplicate(true),
		"guarded_damage": guarded_damage, "pierce_uses": pierce_uses,
		"teamwork": {"cover_uses": int(not _cover_actor.is_empty()), "absorbed": _cover_absorbed, "swaps": 0},
		"skill_uses": casts}


func _outcome() -> String:
	return "败" if units[BASKET].hp <= 0 else super._outcome()


func _take_turn(index: int, events: Array[Dictionary]) -> void:
	if index == TINGLAN and basket_guard:
		_take_basket_guard_turn(index, BASKET, events)
	else:
		super._take_turn(index, events)


func _in_reach(actor: Dictionary, from: Vector2i, target: Vector2i) -> bool:
	var interval := distance(from, target)
	if _tide_queued(actor):
		return interval <= int(_returning_tide.range)
	if interval != 2 or not actor.get("pierce", false):
		return super._in_reach(actor, from, target)
	return _two_hex_line_open(from, target)


func _resolve_hit(index: int, target: Dictionary, events: Array[Dictionary]) -> void:
	var previous_guard := guarded_damage
	var previous_cover := _cover_actor
	var previous_pierce := pierce_uses
	var uses_tide := _tide_queued(units[index])
	super._resolve_hit(index, target, events)
	var hit: Dictionary = events.back()
	hit["basic_attack"] = _basic_attacks[index]
	if guarded_damage > previous_guard:
		hit["guarded"] = guarded_damage - previous_guard
	if _cover_actor != previous_cover and _cover_absorbed > 0:
		hit["cover"] = {"name": SHORT_NAMES[_cover_actor], "amount": _cover_absorbed}
	if pierce_uses > previous_pierce:
		hit["form"] = "穿云剑"
		hit["effect"] = "pierce"
	if uses_tide:
		hit["form"] = _returning_tide.label
		hit["effect"] = _returning_tide.effect
		if target.hp > 0:
			hit["push"] = _push(hit.from, target, int(_returning_tide.push_distance), "石栏挡路")
			if hit.push.steps > 0:
				target["interrupted_beat"] = tick
		returning_tide_hit = hit


func _tide_queued(actor: Dictionary) -> bool:
	return actor.id == "jiang" and returning_tide_selected and returning_tide_hit.is_empty()


func _strike_damage(actor: Dictionary, target: Dictionary) -> int:
	var damage: int = actor.power
	if _tide_queued(actor):
		damage = int(_returning_tide.damage)
	elif actor.get("pierce", false) and distance(actor.cell, target.cell) == 2:
		damage = 4
		pierce_uses += 1
	if tick == 1 and target.get("opening_guard", false):
		guarded_damage += mini(target.hp, damage) - mini(target.hp, maxi(0, damage - 3))
		damage = maxi(0, damage - 3)
	if target.get("cargo", false) and _cover_actor.is_empty():
		for index in range(2):
			var defender: Dictionary = units[index]
			if defender.cover and defender.hp > 0 and distance(defender.cell, target.cell) == 1:
				_cover_actor = defender.id
				_cover_absorbed = mini(target.hp, damage) - mini(target.hp, maxi(0, damage - 3))
				return maxi(0, damage - 3)
	return damage


func _cell(value: Array) -> Vector2i:
	return Vector2i(int(value[0]), int(value[1]))
