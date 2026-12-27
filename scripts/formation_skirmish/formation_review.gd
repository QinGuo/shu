extends RefCounted


# Only exported facts cross the settlement boundary. Selection stays local to this battle.
const LESSON_PRIORITY := ["friendly_fire", "dodge", "guard", "flank", "together", "gate", "neutral"]


static func mentor_fact(row: Dictionary, action_index: int) -> Dictionary:
	var events: Array = row.get("events", [])
	var units: Array = row.get("before", [])
	if action_index < 0 or action_index >= events.size():
		return {}
	var ev: Dictionary = events[action_index]
	var kind := str(ev.get("lesson", "neutral"))
	if ev.get("type") != "hit" and kind != "dodge":
		return {}
	var actor := int(ev.get("index", -1))
	var target := int(ev.get("target", -1))
	var partner := int(ev.get("partner_index", -1))
	if actor < 0 or actor >= units.size() or target < 0 or target >= units.size():
		return {}
	if kind == "guard":
		# The attack event belongs to the opponent. Credit the ally who intervened.
		var attacker := actor
		actor = partner
		partner = attacker
		if actor < 0 or actor >= units.size():
			return {}
	elif kind == "dodge":
		target = int(ev.get("locked_target", -1))
	elif kind == "neutral" and units[target].get("id") == "wooden_gate" and int(units[target].hp) > 0 and int(ev.get("damage", 0)) >= int(units[target].hp):
		kind = "gate"
	return {
		"kind": kind, "beat": int(row.beat),
		"actor": str(units[actor].short_name),
		"target": str(units[target].short_name) if target >= 0 and target < units.size() else "",
		"partner": str(units[partner].short_name) if partner >= 0 and partner < units.size() else "",
		"damage": int(ev.get("damage", 0)),
	}


static func lesson_moment(rows: Array[Dictionary]) -> Vector2i:
	var best := Vector2i(-1, -1)
	var priority := LESSON_PRIORITY.size()
	for i in rows.size():
		for j in rows[i].events.size():
			var fact := mentor_fact(rows[i], j)
			if fact.is_empty():
				continue
			var rank := LESSON_PRIORITY.find(fact.kind)
			if rank >= 0 and rank < priority:
				priority = rank
				best = Vector2i(i, j)
	return best


# Only a resolved cast (or an actual stone strike) can become a memory.
# Rebuild it from the surviving rows after each undo. Prefer the most recent counter.
const WENTIAN_RANK := {"dodge": 0, "guard": 0, "break": 0, "stone_break": 0, "friendly_fire": 0, "hit": 1, "stone": 2}


static func wentian_fact(row: Dictionary, index: int) -> Dictionary:
	var events: Array = row.get("events", [])
	if index < 0 or index >= events.size():
		return {}
	var ev: Dictionary = events[index]
	var kind := str(ev.get("wentian", ""))
	if not WENTIAN_RANK.has(kind):
		return {}
	var units: Array = row.get("before", [])
	var actor := int(ev.get("index", -1))
	var target := int(ev.get("target", -1))
	if kind == "guard":
		actor = int(ev.get("partner_index", -1))
	elif kind == "dodge":
		target = actor
		actor = int(ev.get("locked_target", -1))
	if actor < 0 or target < 0 or actor >= units.size() or target >= units.size():
		return {}
	return {"kind": kind, "beat": int(row.beat), "actor": str(units[actor].short_name),
		"target": str(units[target].short_name), "damage": int(ev.get("damage", 0))}


static func wentian_moment(rows: Array[Dictionary]) -> Vector2i:
	var best := Vector2i(-1, -1)
	var rank := 3
	for i in rows.size():
		for j in rows[i].events.size():
			var fact := wentian_fact(rows[i], j)
			if not fact.is_empty() and int(WENTIAN_RANK[fact.kind]) <= rank:
				best = Vector2i(i, j)
				rank = int(WENTIAN_RANK[fact.kind])
	return best


static func qi_receipt(event: Dictionary, units: Array) -> String:
	if not event.has("qi_before"):
		return ""
	var cost := int(event.qi_cost)
	var shared := int(event.qi_together)
	var other := int(event.qi_after) - int(event.qi_before) + cost - shared
	var line := "%s真气 %d→%d" % [units[event.index].short_name, event.qi_before, event.qi_after]
	if cost > 0:
		line += " · 耗%d" % cost
	elif cost < 0:
		line += " · 回%d" % -cost
	if shared > 0:
		line += " · 并肩+%d" % shared
	if other != 0:
		line += " · 其他%+d" % other
	return line


static func first_hit(rows: Array[Dictionary]) -> Vector2i:
	for beat in rows.size():
		var index: int = rows[beat].events.find_custom(func(event: Dictionary) -> bool: return event.type == "hit")
		if index >= 0:
			return Vector2i(beat, index)
	return Vector2i(-1, -1)


static func first_stance_block(rows: Array[Dictionary]) -> Vector2i:
	for beat in rows.size():
		var events: Array = rows[beat].events
		var guard_started := false
		for index in events.size():
			var event: Dictionary = events[index]
			if event.type != "hit":
				continue
			if event.index == 0 and event.get("guard_after", false):
				guard_started = true
			elif guard_started and event.target == 0 and int(event.get("guarded", 0)) > 0:
				return Vector2i(beat, index)
	return Vector2i(-1, -1)


static func frames(row: Dictionary) -> Array[Dictionary]:
	var units: Array[Dictionary] = row.before.duplicate(true)
	var entries: Array[Dictionary] = []
	var sweep_label := ""
	for event: Dictionary in row.events:
		if event.has("sweep_cells"):
			sweep_label = attack_name(event)
		var before: Array[Dictionary] = units.duplicate(true)
		_advance_moment(units, event)
		var target: int = event.target
		var title := describe(event, before, before[target].hp, units[target].hp, sweep_label)
		var qi := qi_receipt(event, before)
		if not qi.is_empty():
			title += "   ｜   " + qi
		entries.append({"units": before, "action": event, "title": title})
	return entries


static func attack_replay(frames_for_beat: Array[Dictionary], selected: int) -> Dictionary:
	if selected < 0 or selected >= frames_for_beat.size() or frames_for_beat[selected].action.type != "hit":
		return {}
	var first := selected
	while first > 0 and frames_for_beat[first].action.get("sweep_followup", false):
		first -= 1
	var frame := frames_for_beat[first]
	var attack: Array[Dictionary] = [frame.action]
	for index in range(first + 1, frames_for_beat.size()):
		var event: Dictionary = frames_for_beat[index].action
		if not event.get("sweep_followup", false):
			break
		attack.append(event)
	return {"frame": frame, "attack": attack}


static func totals(row: Dictionary) -> String:
	var parts := PackedStringArray()
	for index in row.before.size():
		var unit: Dictionary = row.before[index]
		if not unit.get("cargo", false) and unit.team != 0 and unit.get("id") != "boss_xuanxiao":
			continue
		parts.append("%s %d→%d" % [unit.short_name, unit.hp, row.after[index].hp])
	return "   ·   ".join(parts)


static func key_actions(row: Dictionary, limit: int) -> PackedStringArray:
	var moments := frames(row)
	var scores: Array[int] = []
	for moment: Dictionary in moments:
		var event: Dictionary = moment.action
		var target: Dictionary = moment.units[event.target]
		var score := 0
		if event.has("charge"):
			score = 4
		elif event.type == "repair" or event.has("cover") or (event.type == "hit" and target.get("cargo", false)):
			score = 3
		elif event.type == "hit" or event.type == "check_step":
			score = 2
		elif event.type != "move":
			score = 1
		scores.append(score)
	var selected: Array[int] = []
	for slot in mini(limit, scores.size()):
		var best := scores.find(scores.max())
		selected.append(best)
		scores[best] = -1
	selected.sort()
	var labels := PackedStringArray()
	for index in selected:
		labels.append(moments[index].title)
	return labels


static func _advance_moment(units: Array[Dictionary], event: Dictionary) -> void:
	var actor := units[event.index]
	match str(event.type):
		"move":
			actor.cell = event.to
		"hit":
			var target := units[event.target]
			target.hp = maxi(0, int(target.hp) - int(event.damage))
			for healed: int in event.get("heals", {}):
				units[healed].hp += int(event.heals[healed])
			if event.has("push"):
				target.cell = event.push.landing
			if event.has("follow_step"):
				actor.cell = event.follow_step
		"repair":
			units[event.target].hp += event.amount
		"swap":
			actor.cell = event.to
			units[event.target].cell = event.from


static func attack_name(event: Dictionary) -> String:
	var label := str(event.get("form_label", "")).strip_edges()
	if not label.is_empty():
		return label
	var form := str(event.get("form", ""))
	if form.is_empty() or "_" in form or form == "strike":
		var basic := str(event.get("basic_attack", {}).get("label", ""))
		if not basic.is_empty():
			return basic
		return "快攻" if form == "strike_a_fast" else "普通攻击"
	return form


static func describe(event: Dictionary, units: Array[Dictionary], previous: int, remaining: int, sweep_label := "", include_push := true) -> String:
	var actor := str(units[event.index].short_name)
	var target := str(units[event.target].short_name)
	if event.get("wentian") == "dodge":
		return "%s · %s让开红格，重剑落空" % [actor, units[event.locked_target].short_name]
	match str(event.type):
		"move":
			return "%s · 向%s移步" % [actor, target]
		"hold":
			return "%s · %s" % [actor, event.get("label", "留守篓旁" if event.get("adjacent", false) else "回护受阻")]
		"wait":
			return "%s · %s" % [actor, attack_name(event)]
		"route_block":
			return "%s · %s" % [actor, event.label]
		"repair":
			return "%s · 紧结 · %s %d→%d" % [actor, target, previous, remaining]
		"swap":
			return "%s与%s · 换位" % [actor, target]
		"check_step":
			return "%s · 识势 · %s停步" % [actor, target]
	var label := attack_name(event)
	if event.get("sweep_followup", false):
		label = sweep_label
	var line := "%s · %s · %s %d→%d" % [actor, label, target, previous, remaining]
	if event.has("cover"):
		line += " · %s%s挡 %d" % [event.cover.name, event.cover.get("label", "护篓"), event.cover.amount]
	elif event.has("guarded") and event.get("wentian") != "guard":
		line += " · %s挡 %d" % [event.get("guard_label", "调息"), event.guarded]
	if include_push and event.has("push"):
		if event.push.steps > 0:
			line += " · 击退 %d 格" % event.push.steps
		if not str(event.push.get("blocker", "")).is_empty():
			line += " · " + str(event.push.blocker)
	if event.get("interrupted", false) and not event.has("push"):
		line += " · 来势已断"
	if event.has("follow_step"):
		line += " · 熟招跟步"
	for healed: int in event.get("heals", {}):
		line += " · %s气血+%d" % [units[healed].short_name, event.heals[healed]]
	if event.get("wentian") == "guard":
		line += " · %s并肩减4" % units[event.partner_index].short_name
	if remaining == 0:
		match str(units[event.target].get("id", "")):
			"pine_gate", "wooden_gate": line += " · 破石台" if "石台" in str(units[event.target].get("name", "")) else " · 破栅"
			"basket": line += " · 失守"
			_: line += " · 退阵"
	return line
