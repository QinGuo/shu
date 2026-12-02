extends RefCounted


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
			sweep_label = str(event.form)
		var before: Array[Dictionary] = units.duplicate(true)
		_advance_moment(units, event)
		var target: int = event.target
		var title := describe(event, before, before[target].hp, units[target].hp, sweep_label)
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
		if not unit.get("cargo", false) and unit.team != 0:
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
			target.hp -= event.damage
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
	return str(event.get("form", event.get("basic_attack", {}).get("label", "出手")))


static func describe(event: Dictionary, units: Array[Dictionary], previous: int, remaining: int, sweep_label := "", include_push := true) -> String:
	var actor := str(units[event.index].short_name)
	var target := str(units[event.target].short_name)
	match str(event.type):
		"move":
			return "%s · 向%s移步" % [actor, target]
		"hold":
			return "%s · %s" % [actor, event.get("label", "留守篓旁" if event.adjacent else "回护受阻")]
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
	elif event.has("guarded"):
		line += " · %s挡 %d" % [event.get("guard_label", "调息"), event.guarded]
	if include_push and event.has("push"):
		if event.push.steps > 0:
			line += " · 击退 %d 格" % event.push.steps
		if not str(event.push.blocker).is_empty():
			line += " · " + str(event.push.blocker)
	if event.get("interrupted", false) and not event.has("push"):
		line += " · 来势已断"
	if event.has("follow_step"):
		line += " · 熟招跟步"
	if remaining == 0:
		match str(units[event.target].get("id", "")):
			"pine_gate": line += " · 破栅"
			"basket": line += " · 失守"
			_: line += " · 退阵"
	return line
