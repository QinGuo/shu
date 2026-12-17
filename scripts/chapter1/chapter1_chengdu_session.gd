extends "res://addons/cultivation_mode/session.gd"

## Lightweight Chengdu City ("成都行旅 · 54坊市") EngineSession.
## Inherits directly from EngineSession (keeping user://shu_chengdu_city cleanly
## decoupled from legacy ambush_session while supporting all 54 walkable districts,
## 99 street links, 105 residents, 24 stories, fast travel & dye_court shadow play).

const CityTravel := preload("res://addons/cultivation_mode/shu_chengdu_travel.gd")
const Districts := preload("res://addons/cultivation_mode/shu_chengdu_districts.gd")

const CITY_SHOW_ACTIONS := [
	"play_cook_chengdu_southgate", "play_sword_chengdu_southgate", "duty_sword_chengdu_southgate",
	"play_cook_dye_court", "play_sword_dye_court", "duty_sword_dye_court",
]
const CITY_SETTLEMENT_ACTIONS := [
	"go_to_town", "visit_chengdu", "opera_route", "opera_screen", "opera_morning",
	"city_ink_eye", "opera_learn_shadow", "opera_late_ferry", "opera_late_ferry_recall",
]
const CITY_CLUES := {
	"city_ink_observed": "纸上半枝",
	"opera_screen": "整幅幕",
	"opera_route": "晚货线",
	"opera_seat": "末排视线",
	"opera_shop": "药铺通道",
	"opera_load": "货口转弯",
	"shadow_form_insight": "分影析形",
	"city_late_ferry_seen": "桥脚晚渡",
}

var _city_stops: Dictionary = {}
var southgate_resident_foot: Callable
var district_resident_foot: Callable


func configure(data: Dictionary) -> Dictionary:
	var effective := data.duplicate(true)
	if str(effective.get("id", "")) == "shu_first_journey":
		effective["initial_scene"] = CityTravel.SCENE
	var result := super.configure(effective)
	_city_stops = CityTravel.stops(pack) if bool(result.get("ok", false)) else {}
	return result


func enter_chengdu_if_outside() -> Dictionary:
	var scene_id := str(state.get("scene", ""))
	if scene_id == CityTravel.SCENE or Districts.contains(scene_id) or scene_id == "dye_court":
		return {"ok": true, "scene": scene_id}
	if scene_id == "shanxia_town":
		var res := select_action("visit_chengdu")
		if str(state.get("phase", "")) == PHASE_RESULT:
			acknowledge_result()
		return res
	return {"ok": false, "scene": scene_id}


func exploration_summary() -> Dictionary:
	var visited_count := 0
	var closed_stories := 0
	var flags: Dictionary = state.get("flags", {})
	for k: Variant in flags.keys():
		var ks := str(k)
		if bool(flags[k]):
			if ks.begins_with(CityTravel.VISITED_PREFIX):
				visited_count += 1
			if ks.ends_with("_closed") or ks in ["brocade_note_closed", "scale_note_closed", "ferry_light_closed", "rain_page_closed", "beat_note_closed", "stone_note_closed", "yard_door_closed", "lamp_shadow_closed", "garden_bench_closed", "out_drain_closed", "out_letter_closed", "out_poem_closed", "opera_returned"]:
				closed_stories += 1
	return {
		"city": "chengdu",
		"scene": str(state.get("scene", "")),
		"visited_stops": visited_count,
		"stories_closed": closed_stories,
		"journal_entries": _array_or_empty(state.get("journal", [])).size(),
	}


func _known_flag_ids() -> Dictionary:
	var flags := super._known_flag_ids()
	for id: String in _city_stops:
		flags[CityTravel.visit_key(id)] = true
	return flags


func _walk_interaction_target(id: String, item: Dictionary) -> Vector2:
	if str(item.get("scene_id", "")) == CityTravel.SCENE and southgate_resident_foot.is_valid():
		var live: Variant = southgate_resident_foot.call(id)
		if live is Vector2 and (live as Vector2).is_finite():
			return live as Vector2
	if district_resident_foot.is_valid():
		var live_d: Variant = district_resident_foot.call(str(item.get("scene_id", "")), id)
		if live_d is Vector2 and (live_d as Vector2).is_finite():
			return live_d as Vector2
	return super._walk_interaction_target(id, item)


func available_actions(include_forecast: bool = false) -> Array[Dictionary]:
	return super.available_actions(include_forecast)


func commit_walk_position(scene_id: String, position: Array, run: String, revision: int) -> Dictionary:
	var result := super.commit_walk_position(scene_id, position, run, revision)
	if not bool(result.get("ok", false)) or scene_id != CityTravel.SCENE or _city_stops.is_empty():
		return result
	var at := CityTravel.point(position)
	var discovered: Array[String] = []
	for id: String in _city_stops:
		var key := CityTravel.visit_key(id)
		if not bool(state.flags.get(key, false)) and CityTravel.nearby(at, _city_stops[id], _walk_navigation[scene_id]):
			state.flags[key] = true
			discovered.append(id)
			if int(state.revision) == revision:
				state.revision += 1
	result["revision"] = state.revision
	result["discovered"] = discovered
	return result


func chengdu_chart_stops() -> Dictionary:
	if str(state.get("scene", "")) != CityTravel.SCENE or _city_stops.is_empty():
		return {}
	var destinations := _city_stops.duplicate(true)
	var visited := CityTravel.visited(state, destinations, _walk_navigation[CityTravel.SCENE])
	for id: String in destinations:
		destinations[id]["visited"] = visited.has(id)
	return destinations


func chengdu_fast_travel(id: String, path: Array[Vector2], run: String, revision: int) -> Dictionary:
	if str(state.get("run_id", "")) != run or int(state.get("revision", -1)) != revision:
		return _failure("当前位置已变，请重新选择去处。", "stale_request")
	if str(state.get("scene", "")) != CityTravel.SCENE or str(state.get("phase", "")) != PHASE_READY:
		return _failure("请回到首街再打开舆图。", "wrong_context")
	var stop: Dictionary = chengdu_chart_stops().get(id, {})
	if stop.is_empty() or not bool(stop.get("visited", false)):
		return _failure("走到附近后，才可从舆图直达此处。", "unvisited")
	var destination := CityTravel.point(stop.point)
	if path.is_empty() or path.back() != destination:
		return _failure("这里暂时走不到。", "unreachable")
	var at := CityTravel.point(state.exploration.positions[CityTravel.SCENE])
	var navigation: RefCounted = _walk_navigation[CityTravel.SCENE]
	for point: Vector2 in path:
		if point != point.round() or not navigation.clear_segment(at, point):
			return _failure("这段路被挡住了。", "blocked_path")
		at = point
	state.exploration.positions[CityTravel.SCENE] = [int(at.x), int(at.y)]
	state.flags[CityTravel.visit_key(id)] = true
	state.revision += 1
	last_error = ""
	return {"ok": true, "revision": state.revision}


func city_growth_hud() -> Dictionary:
	var clues: Array[Dictionary] = []
	for flag: String in CITY_CLUES:
		if bool(state.flags.get(flag, false)):
			clues.append({"id": flag, "label": CITY_CLUES[flag]})
	var receipt: Dictionary = {}
	var cost_receipt: Dictionary = {}
	var journal_list: Array = state.get("journal", [])
	for index in range(journal_list.size() - 1, -1, -1):
		var entry: Dictionary = journal_list[index]
		var action := str(entry.get("action_id", ""))
		if action in CITY_SETTLEMENT_ACTIONS or action in CITY_SHOW_ACTIONS:
			if receipt.is_empty():
				receipt = entry.duplicate(true)
			if int(entry.get("delta", {}).get("slots", 0)) > 0 or not _dict_or_empty(entry.get("delta", {}).get("stats", {})).is_empty():
				cost_receipt = entry.duplicate(true)
				break
	return {"receipt": receipt, "cost_receipt": cost_receipt, "clues": clues}


func event_view() -> Dictionary:
	var line := super.event_view()
	var flags: Dictionary = state.get("flags", {})
	var node := str(line.get("node_id", ""))
	var event := str(line.get("event_id", ""))
	if event == "wharf_visit" and node == "ask" and bool(flags.get("opera_started", false)) and not bool(flags.get("opera_prepared", false)):
		line["text"] = str(line.get("text", "")) + " 程守安和绣娘同一时辰等你。陪他走，院里就只剩半幅幕。"
		if int(state.stats.energy) < int(pack.actions.opera_route.costs.energy):
			line["text"] = str(line.get("text", "")) + " 你眼下没有足够精力搬篓试路。"
	if event == "yard_prep" and node == "ask" and int(state.stats.energy) < int(pack.actions.opera_screen.costs.energy):
		line["text"] = str(line.get("text", "")) + " 你眼下没有足够精力扶布架。"
	if event == "select_venue" and node == "choose":
		line["text"] = str(line.get("text", "")) + " " + ("整幅布撑得住院子；桥边得等最后一篓过去。" if bool(flags.get("opera_screen", false)) else "桥面试好了；院里的半幅幕只够演近处。")
		line["text"] = str(line.get("text", "")) + " " + _boat_line(false)
	if event == "wharf_visit" and node == "goods" and bool(flags.get("opera_cart", false)):
		line["text"] = str(line.get("text", "")) + " 杜大川已经把昨晚试过的内弯让了出来。末船这队由他亲自带，不必再留人领路。"
	if event == "bench_visit" and node == "ask" and bool(flags.get("opera_started", false)):
		line["text"] = "最里边那条长凳的红绳一直系着。阿圆在替约好的人留座。"
	if node == "call" and event in ["yard_show", "wharf_visit"]:
		var until_dusk := _slots_until_city_show()
		line["text"] = ("等到酉时才开锣，要用%d时辰。 " % until_dusk if until_dusk > 0 else "眼下正是酉时，可以开锣。 ") + str(line.get("text", ""))
		line["text"] = str(line.get("text", "")) + " " + _boat_line(true)
	if event == "wharf_visit" and node == "late_landing":
		line["text"] = str(line.get("text", "")) + " " + _late_ferry_line()
	if event == "bench_visit" and node == "ask" and bool(flags.get("opera_returned", false)) and not bool(flags.get("opera_seen", false)):
		var overnight := _slots_until_morning()
		for option: Dictionary in line.get("options", []):
			if str(option.get("id", "")) == "morning":
				option["label"] = "留宿到次晨 · %d时辰" % overnight if overnight > 0 else "看看次晨的凳子"
	if event == "bench_visit" and node in ["morning", "remember"]:
		var venue := "院墙的粉线" if bool(flags.get("opera_yard", false)) else ("摊头桥脚各一截的红绳" if bool(flags.get("opera_split", false)) else "桥上给货篓留的缺口")
		var watcher := "围裙在前排搭了一晚。罗师傅说，鸟落树的那一刻，他连眼都没眨。" if bool(flags.get("opera_bowls", false)) or bool(flags.get("opera_role_cook", false)) else "头一折罗师傅正忙着捞面。阿圆把手伸到灶灯前，给他一个人补了开头。"
		line["text"] = str(line.get("text", "")) + " " + venue + "还在。" + watcher + _boat_line(true)
	return line


func _boat_line(frozen: bool) -> String:
	var f: Dictionary = state.get("flags", {})
	if bool(f.get("show_shared" if frozen else "seal_shared", false)):
		return "两岸已对过班次，卸货的人能坐下看开场。"
	if bool(f.get("show_duty_due" if frozen else "seal_carry", false)):
		return "桥脚还缺一个值班的人。江砚秋登台前，得先请程守安接班。"
	if bool(f.get("show_local" if frozen else "seal_local", false)):
		return "下湾自排船班，迟来的脚夫正赶得上沿街的下折。"
	return "茶商还在望水。末船没个准点，货口得一直留着。"


func _late_ferry_line() -> String:
	var flags: Dictionary = state.get("flags", {})
	if bool(flags.get("show_shared", false)):
		return "船班事先对过，缆一落石，另一岸就有人来接。"
	if bool(flags.get("show_duty_due", false)):
		return "值桥的程守安朝船头应了一声，才放最后一队过。"
	if bool(flags.get("show_local", false)):
		return "下湾那只晚船刚靠，后到的脚夫还在学阿圆谢幕。"
	return "这一班没有准点。幸好戏台从头到尾给货篓留着道。"


func _prepare_action(id: String, action: Dictionary, operation: String, kind: String, source: Dictionary) -> Dictionary:
	var effective := action
	if id in ["book_yard", "book_bridge", "book_split"]:
		effective = action.duplicate(true)
		var seal_flags := {"show_shared": "seal_shared", "show_duty_due": "seal_carry", "show_local": "seal_local"}
		for seal: String in seal_flags:
			effective.set_flags[seal] = bool(state.flags.get(seal_flags[seal], false))
	if id in CITY_SHOW_ACTIONS or id == "opera_morning":
		effective = action.duplicate(true)
		effective.duration = _slots_until_morning() if id == "opera_morning" else _slots_until_city_show()
	return super._prepare_action(id, effective, operation, kind, source)


func _slots_until_city_show() -> int:
	return maxi(0, pack.rules.clock.slots.size() - 1 - int(state.slot))


func _slots_until_morning() -> int:
	for entry: Dictionary in state.get("journal", []):
		if str(entry.get("action_id", "")) == "opera_return" and int(entry.get("after", {}).get("day", -1)) == int(state.day):
			return pack.rules.clock.slots.size() - int(state.slot)
	return 0


func restore_checkpoint(candidate: Dictionary, content_version: String) -> Dictionary:
	if str(pack.get("version", "")) != "0.7.17" or not _dict_or_empty(pack.get("previous_checkpoints")).has(content_version):
		return restore(candidate)
	candidate = candidate.duplicate(true)
	var version_step := int(content_version.get_slice(".", 2))
	if candidate.get("flags") is Dictionary:
		for flag: String in pack.initial_flags:
			var added := flag.begins_with("city_loops_")
			added = added or (version_step < 16 and flag.begins_with("south_water_"))
			added = added or (version_step < 15 and flag.begins_with("north_trade_"))
			added = added or (version_step < 14 and flag.begins_with("banks_"))
			added = added or (version_step < 13 and (flag.begins_with("out_drain_") or flag.begins_with("out_letter_") or flag.begins_with("out_poem_")))
			added = added or (version_step < 12 and (flag.begins_with("yard_door_") or flag.begins_with("lamp_shadow_") or flag.begins_with("garden_bench_")))
			added = added or (version_step < 11 and (flag.begins_with("beat_note_") or flag.begins_with("stone_note_")))
			added = added or (version_step < 10 and flag.begins_with("rain_page_"))
			added = added or (version_step < 9 and flag.begins_with("ferry_light_"))
			added = added or (version_step < 8 and flag.begins_with("scale_note_"))
			added = added or (version_step < 7 and flag.begins_with("brocade_note_"))
			if added and not candidate.flags.has(flag):
				candidate.flags[flag] = pack.initial_flags[flag]
	var exploration: Variant = candidate.get("exploration")
	if exploration is Dictionary and exploration.get("positions") is Dictionary:
		var positions: Dictionary = exploration.positions
		if positions.has("shanxia_town") and positions.has(Districts.SOUTHGATE):
			_add_legacy_footpoints(positions, Districts.layout().districts.keys())
	return restore(candidate)


func _add_legacy_footpoints(positions: Dictionary, districts: Array) -> void:
	for district: String in districts:
		if not positions.has(district) and pack.walks.scenes.has(district):
			positions[district] = pack.walks.scenes[district].spawn.duplicate()


func jump_to_district(scene_id: String) -> Dictionary:
	if not Districts.contains(scene_id):
		return _failure("未知坊市。", "unknown_scene")
	state["scene"] = scene_id
	state["phase"] = PHASE_READY
	var exploration: Dictionary = state.get("exploration", {})
	var positions: Dictionary = exploration.get("positions", {})
	if not positions.has(scene_id):
		if pack.has("walks") and pack.walks.scenes.has(scene_id):
			positions[scene_id] = pack.walks.scenes[scene_id].spawn.duplicate()
		else:
			positions[scene_id] = [400, 340]
	state["revision"] = int(state.get("revision", 0)) + 1
	return {"ok": true, "scene": scene_id}
