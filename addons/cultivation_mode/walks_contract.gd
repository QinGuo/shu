extends RefCounted
## Optional spatial content and save boundary. Persistent values belong to Session.

const NavigationScript = preload("res://addons/cultivation_mode/town_navigation.gd")
enum WindowPosition { BEFORE, OPEN, AFTER }
const MAX_MAPS := 64
const MAX_INTERACTIONS := 32

func maps(pack: Dictionary) -> Dictionary:
	return _dict(_dict(pack.get("walks")).get("scenes"))

func enabled(pack: Dictionary) -> bool:
	return not maps(pack).is_empty()

func event_action_ids(pack: Dictionary) -> Dictionary:
	var ids: Dictionary = {}
	var actions := _dict(pack.get("actions"))
	for definition: Variant in maps(pack).values():
		for item: Variant in _dict(_dict(definition).get("interactions")).values():
			var interaction := _dict(item)
			for key: String in ["action", "repeat_action"]:
				var owned_id: Variant = interaction.get(key)
				if owned_id is String and not str(_dict(actions.get(owned_id)).get("event", "")).is_empty():
					ids[owned_id] = true
			var action_id: Variant = _event_entry(interaction).get("action")
			if action_id is String and not action_id.is_empty():
				ids[action_id] = true
			var after: Variant = interaction.get("after_window_action")
			if after is String and not after.is_empty():
				ids[after] = true
			for followup: Variant in _array(interaction.get("followup_actions")):
				if followup is String and not str(_dict(actions.get(followup)).get("event", "")).is_empty():
					ids[followup] = true
	return ids

func validate(pack: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var value: Variant = pack.get("walks", {})
	if not value is Dictionary:
		return ["walks: 需要对象"]
	var walks: Dictionary = value
	if walks.is_empty():
		for aid: Variant in _dict(pack.get("actions")):
			if _dict(_dict(pack.get("actions"))[aid]).has("target_entry"):
				errors.append("actions." + str(aid) + ".target_entry: 需要目标可走地图")
		return errors
	if not _keys(walks, ["schema_version", "scenes"]) or not _integer(walks.get("schema_version")) or int(walks.get("schema_version", 0)) != 1:
		errors.append("walks: 仅支持 schema_version 1 与 scenes")
	var definitions: Dictionary = maps(pack)
	if not walks.get("scenes") is Dictionary or definitions.is_empty() or definitions.size() > MAX_MAPS:
		errors.append("walks.scenes: 需要1至%d张地图" % MAX_MAPS)
	var registered_scenes: Dictionary = _dict(pack.get("scenes"))
	var actions: Dictionary = _dict(pack.get("actions"))
	var initial_flags: Dictionary = _dict(pack.get("initial_flags"))
	var slot_count: int = _array(_dict(_dict(pack.get("rules")).get("clock")).get("slots")).size()
	var interaction_ids: Dictionary = {}
	var action_ids: Dictionary = {}
	for sid: Variant in definitions:
		var where: String = "walks.scenes." + str(sid)
		var definition: Dictionary = _dict(definitions[sid])
		if not sid is String or not registered_scenes.has(sid) or definition.is_empty():
			errors.append(where + ": 场景未注册或地图无效")
			continue
		if not _vector(definition.get("size")) or float(definition.get("size", [0, 0])[0]) <= 0 or float(definition.get("size", [0, 0])[1]) <= 0:
			errors.append(where + ".size: 需要正整数宽高")
		if not _rect(definition.get("floor")):
			errors.append(where + ".floor: 需要整数矩形")
		if not _vector(definition.get("spawn")):
			errors.append(where + ".spawn: 需要整数坐标")
		for key: String in ["actor_radius", "cell_size"]:
			if not _integer(definition.get(key)) or int(definition.get(key, 0)) < 1 or int(definition.get(key, 0)) > 100:
				errors.append(where + "." + key + ": 需要1至100的整数")
		if _integer(definition.get("cell_size")) and int(definition.get("cell_size", 0)) % 2 != 0:
			errors.append(where + ".cell_size: 整数脚点需要偶数格距")
		var obstacles: Variant = definition.get("obstacles")
		if not obstacles is Array or (obstacles is Array and obstacles.size() > 1024):
			errors.append(where + ".obstacles: 需要至多1024个矩形")
		else:
			for obstacle: Variant in obstacles:
				if not _rect(obstacle): errors.append(where + ".obstacles: 矩形无效")
		if not errors.is_empty():
			continue
		var size: Vector2 = _point(definition.size)
		var floor_rect: Rect2 = Rect2(_point(definition.floor.slice(0, 2)), _point(definition.floor.slice(2, 4)))
		if not Rect2(Vector2.ZERO, size).encloses(floor_rect):
			errors.append(where + ".floor: 超出地图")
		var nav = NavigationScript.new()
		nav.configure(definition, false)
		if nav.blocked(_point(definition.spawn)):
			errors.append(where + ".spawn: 不能位于障碍或边界外")
		if definition.has("entries"):
			if not definition.entries is Dictionary:
				errors.append(where + ".entries: 需要入口坐标表")
			else:
				for entry_id: Variant in definition.entries:
					var position: Variant = definition.entries[entry_id]
					if not _id(entry_id) or not _vector(position):
						errors.append(where + ".entries: 需要有效入口标识与整数坐标")
					elif nav.blocked(_point(position)):
						errors.append(where + ".entries." + str(entry_id) + ": 不能位于障碍或边界外")
		var interactions: Dictionary = _dict(definition.get("interactions"))
		if not definition.get("interactions") is Dictionary or interactions.is_empty() or interactions.size() > MAX_INTERACTIONS:
			errors.append(where + ".interactions: 需要1至%d个互动点" % MAX_INTERACTIONS)
		for iid: Variant in interactions:
			var here: String = where + ".interactions." + str(iid)
			var item: Dictionary = _dict(interactions[iid])
			if not _id(iid) or interaction_ids.has(iid): errors.append(here + ": 标识无效或重复")
			interaction_ids[iid] = true
			if not item.get("label") is String or str(item.get("label", "")).is_empty(): errors.append(here + ".label: 缺少名称")
			if not _vector(item.get("position")) or (_vector(item.get("position")) and not floor_rect.has_point(_point(item.position))): errors.append(here + ".position: 需要地图内整数坐标")
			elif nav.blocked(_point(item.position)): errors.append(here + ".position: 互动锚点必须位于可走空地")
			if not _integer(item.get("radius")) or int(item.get("radius", 0)) < 16 or int(item.get("radius", 0)) > 160: errors.append(here + ".radius: 需要16至160的整数")
			var owned: Array = [item.get("action", "")]
			if item.has("repeat_action"):
				owned.append(item.repeat_action)
				var seen: Variant = item.get("seen_flag")
				if not _id(seen) or not _dict(pack.get("initial_flags")).has(seen): errors.append(here + ".seen_flag: 旗标未登记")
			elif item.has("seen_flag"):
				errors.append(here + ".seen_flag: 需要重复回应行动")
			for aid: Variant in owned:
				var action: Dictionary = _dict(actions.get(aid))
				if not _id(aid) or action.is_empty() or action.get("menu", true) != false or _array(action.get("scenes")) != [sid] or action.has("presentation"):
					errors.append(here + ".action: 需要属于本场景的非菜单行动或交谈")
				if action_ids.has(aid): errors.append(here + ".action: 互动行动不能重复绑定")
				action_ids[aid] = true
			if item.has("repeat_action") and _dict(_dict(actions.get(item.get("action", ""))).get("set_flags")).get(item.get("seen_flag"), false) != true:
				errors.append(here + ".seen_flag: 初次互动必须登记重访旗标")
			if item.has("event_window") or item.has("event_offer"):
				var timed := item.has("event_window")
				var field := ".event_window" if timed else ".event_offer"
				var entry := _event_entry(item)
				var aid: Variant = entry.get("action")
				var resolved_flag: Variant = entry.get("resolved_flag")
				if timed:
					var first: Variant = entry.get("first_slot")
					var last: Variant = entry.get("last_slot")
					var day: Variant = entry.get("day")
					if (item.has("event_offer") or not _keys(entry, ["action", "day", "first_slot", "last_slot", "resolved_flag"])
							or not _integer(day) or int(day) < 1 or not _integer(first) or not _integer(last)
							or first < 0 or last < first or last >= slot_count):
						errors.append(here + field + ": 日期、时辰或事件入口冲突")
				elif not _keys(entry, ["action", "resolved_flag"]):
					errors.append(here + field + ": 需要 action 与 resolved_flag")
				if not _id(resolved_flag) or initial_flags.get(resolved_flag) != false:
					errors.append(here + field + ".resolved_flag: 需要初值为假的旗标")
				if not _id(aid) or not _valid_event_action(_dict(actions.get(aid)), str(sid)):
					errors.append(here + field + ".action: 需要同场景、免费且不切地的非菜单事件入口")
				if action_ids.has(aid): errors.append(here + field + ".action: 互动行动不能重复绑定")
				action_ids[aid] = true
			if item.has("followup_actions"):
				_validate_followups(item.followup_actions, str(sid), here, actions, initial_flags, action_ids, errors)
			if item.has("after_window_action"):
				var field := here + ".after_window_action"
				var aid: Variant = item.after_window_action
				if not item.has("event_window") or not _valid_event_action(_dict(actions.get(aid)), str(sid)):
					errors.append(field + ": 需要收簿窗口与同场景的免费事件入口")
				_validate_followup(aid, str(sid), field, actions, initial_flags, action_ids, errors)
	for aid: Variant in actions:
		var action: Dictionary = _dict(actions[aid])
		if action.has("target_entry"):
			var arrival: Dictionary = arrival_position(pack, action)
			if not arrival.ok:
				errors.append("actions." + str(aid) + ".target_entry: " + str(arrival.reason))
	# Contextual spatial actions cannot be called through an event choice.
	for event: Variant in _dict(pack.get("events")).values():
		for node: Variant in _dict(_dict(event).get("nodes")).values():
			for option: Variant in _array(_dict(node).get("options")):
				if action_ids.has(_dict(option).get("action", "")): errors.append("walks: 互动行动不能由对话选项绕过距离门禁")
	return errors

func arrival_position(pack: Dictionary, action: Dictionary) -> Dictionary:
	var target: Variant = action.get("target_scene", "")
	var definition: Dictionary = _dict(maps(pack).get(target)) if target is String else {}
	if definition.is_empty():
		return {"ok": not action.has("target_entry"), "position": [], "reason": "入口需要目标可走地图"}
	var position: Variant = definition.get("spawn")
	if action.has("target_entry"):
		var entry: Variant = action.target_entry
		var entries: Dictionary = _dict(definition.get("entries"))
		if not _id(entry) or not entries.has(entry):
			return {"ok": false, "reason": "目标入口未登记"}
		position = entries[entry]
	if not _vector(position):
		return {"ok": false, "reason": "目标入口需要整数坐标"}
	var nav = NavigationScript.new()
	nav.configure(definition, false)
	if nav.blocked(_point(position)):
		return {"ok": false, "reason": "目标入口位于障碍或边界外"}
	return {"ok": true, "position": [int(position[0]), int(position[1])], "reason": ""}

func initial_state(pack: Dictionary) -> Dictionary:
	var positions: Dictionary = {}
	for sid: Variant in maps(pack):
		var spawn: Array = _dict(maps(pack)[sid]).get("spawn", [])
		positions[sid] = [int(spawn[0]), int(spawn[1])]
	return {"schema_version": 1, "positions": positions}

func snapshot_error(pack: Dictionary, candidate: Dictionary) -> String:
	if not enabled(pack):
		return "存档包含未声明的探索状态" if candidate.has("exploration") else ""
	var value: Variant = candidate.get("exploration")
	if not value is Dictionary or not _keys(value, ["schema_version", "positions"]):
		return "存档探索字段无效"
	if not _integer(value.get("schema_version")) or int(value.get("schema_version", 0)) != 1:
		return "存档探索版本不兼容"
	var positions: Variant = value.get("positions")
	var definitions: Dictionary = maps(pack)
	if not positions is Dictionary or not _keys(positions, definitions.keys()):
		return "存档探索地点不匹配"
	for sid: Variant in definitions:
		if not _vector(positions.get(sid)):
			return "存档探索位置无效"
		var nav = NavigationScript.new()
		nav.configure(definitions[sid], false)
		if nav.blocked(_point(positions[sid])):
			return "存档探索位置位于障碍或边界外"
	return ""

func interaction(pack: Dictionary, interaction_id: String) -> Dictionary:
	for sid: Variant in maps(pack):
		var items: Dictionary = _dict(_dict(maps(pack)[sid]).get("interactions"))
		if items.has(interaction_id):
			var item: Dictionary = _dict(items[interaction_id]).duplicate(true)
			item["scene_id"] = sid
			return item
	return {}

func action_for(pack: Dictionary, snapshot: Dictionary, item: Dictionary) -> String:
	var entry := _event_entry(item)
	var flags := _dict(snapshot.get("flags"))
	if not entry.is_empty() and not bool(flags.get(entry.resolved_flag, false)):
		if _entry_is_open(snapshot, item, entry):
			return str(entry.action)
		var after := str(item.get("after_window_action", ""))
		if not after.is_empty() and window_position(snapshot, entry) == WindowPosition.AFTER and _followup_available(pack, after, flags):
			return after
	for followup: String in _array(item.get("followup_actions")):
		if _followup_available(pack, followup, flags):
			return followup
	var seen: String = str(item.get("seen_flag", ""))
	if not seen.is_empty() and bool(flags.get(seen, false)):
		return str(item.get("repeat_action", ""))
	return str(item.get("action", ""))

func valid_receipt(pack: Dictionary, action_id: String, interaction_id: String, before: Dictionary = {}) -> bool:
	var item: Dictionary = interaction(pack, interaction_id)
	if action_id.is_empty() or item.is_empty():
		return false
	var entry := _event_entry(item)
	if not entry.is_empty() and action_id == entry.action:
		return true if before.is_empty() else _entry_is_open(before, item, entry)
	if item.has("after_window_action") and action_id == item.after_window_action:
		return true if before.is_empty() else window_position(before, entry) == WindowPosition.AFTER
	return action_id in [item.get("action", ""), item.get("repeat_action", "")] or action_id in _array(item.get("followup_actions"))

func has_action(pack: Dictionary, action_id: String) -> bool:
	if action_id.is_empty():
		return false
	for definition: Variant in maps(pack).values():
		for item: Variant in _dict(_dict(definition).get("interactions")).values():
			if action_id in [_dict(item).get("action", ""), _dict(item).get("repeat_action", "")]:
				return true
	return false

func _followup_available(pack: Dictionary, id: String, flags: Dictionary) -> bool:
	var action := _dict(_dict(pack.get("actions")).get(id))
	var required := _dict(_dict(action.get("conditions")).get("flags"))
	return not required.is_empty() and required.keys().all(func(flag: String) -> bool: return flags.get(flag) == required[flag])

func window_position(position: Dictionary, window: Dictionary) -> WindowPosition:
	var day: int = int(position.get("day", -1))
	var window_day: int = int(window.day)
	var slot: int = int(position.get("slot", -1))
	if day < window_day or (day == window_day and slot < int(window.first_slot)):
		return WindowPosition.BEFORE
	if day > window_day or slot > int(window.last_slot):
		return WindowPosition.AFTER
	return WindowPosition.OPEN

func _event_entry(item: Dictionary) -> Dictionary:
	return _dict(item.get("event_window", item.get("event_offer")))

func _entry_is_open(position: Dictionary, item: Dictionary, entry: Dictionary) -> bool:
	return not item.has("event_window") or window_position(position, entry) == WindowPosition.OPEN

func _valid_event_action(action: Dictionary, scene_id: String) -> bool:
	return action.get("event", "") != "" and _valid_free_walk_action(action, scene_id)

func _valid_free_walk_action(action: Dictionary, scene_id: String) -> bool:
	return (
		action.get("menu", true) == false and _array(action.get("scenes")) == [scene_id]
		and not action.has("presentation") and action.get("target_scene", "") == ""
		and action.get("duration", -1) == 0 and _dict(action.get("costs")).is_empty()
		and _dict(action.get("gains")).is_empty() and _dict(action.get("set_flags")).is_empty()
		and _array(action.get("bonuses")).is_empty() and action.get("once_key", "") == ""
	)

func _validate_followups(value: Variant, scene_id: String, here: String, actions: Dictionary,
		initial_flags: Dictionary, owned: Dictionary, errors: Array[String]) -> void:
	var field := here + ".followup_actions"
	if not value is Array or value.is_empty() or value.size() > 8:
		errors.append(field + ": 需要1至8个重访行动")
		return
	for aid: Variant in value:
		_validate_followup(aid, scene_id, field, actions, initial_flags, owned, errors)

func _validate_followup(aid: Variant, scene_id: String, field: String, actions: Dictionary,
		initial_flags: Dictionary, owned: Dictionary, errors: Array[String]) -> void:
	if not _id(aid):
		errors.append(field + ": 行动标识无效")
		return
	var action := _dict(actions.get(aid))
	var conditions := _dict(action.get("conditions"))
	var flags := _dict(conditions.get("flags"))
	var free_action := action
	var once: String = str(action.get("once_key", ""))
	if action.get("event", "") == "" and _id(once) and flags.get(once) == false:
		free_action = action.duplicate()
		free_action.once_key = ""
	if (not _valid_free_walk_action(free_action, scene_id) or not _dict(conditions.get("stats_gte")).is_empty()
			or flags.is_empty() or not flags.keys().all(func(flag: Variant) -> bool:
				return initial_flags.has(flag) and flags[flag] is bool)):
		errors.append(field + ": 重访行动须免费、留在原场景，并由已登记的旗标限定")
	if owned.has(aid):
		errors.append(field + ": 互动行动不能重复绑定")
	owned[aid] = true

func _dict(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}

func _array(value: Variant) -> Array:
	return value if value is Array else []

func _integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and floor(float(value)) == float(value)

func _vector(value: Variant) -> bool:
	return value is Array and value.size() == 2 and _integer(value[0]) and _integer(value[1]) and abs(float(value[0])) <= 16384 and abs(float(value[1])) <= 16384

func _point(value: Array) -> Vector2:
	return Vector2(float(value[0]), float(value[1]))

func _rect(value: Variant) -> bool:
	return value is Array and value.size() == 4 and _integer(value[0]) and _integer(value[1]) and _integer(value[2]) and _integer(value[3]) and float(value[2]) > 0 and float(value[3]) > 0 and value.all(func(n: Variant) -> bool: return abs(float(n)) <= 16384)

func _id(value: Variant) -> bool:
	return value is String and value.length() <= 48 and RegEx.create_from_string("^[a-z][a-z0-9_]*$").search(value) != null

func _keys(value: Dictionary, expected: Array) -> bool:
	if value.size() != expected.size(): return false
	for key: Variant in value:
		if not expected.has(key): return false
	return true
