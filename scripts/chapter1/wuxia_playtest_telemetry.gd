extends RefCounted
class_name WuxiaPlaytestTelemetry

## 本地匿名试玩遥测与手感分析器（100% 本地存储于 user://playtest_telemetry.json）：
## - 严禁写入 EngineSession 存档快照或影响游戏指纹，零外网请求、隐私安全。
## - 记录核心漏斗与手感摩擦指标：
##     * 章节/界面抵达记录（漏斗）
##     * 战局尝试/胜负/重试次数与星级
##     * 手操 vs [B] 托管回合比例、撤回 [Z] 次数、平均回合思考时长（ms）
##     * 流派绝招 [F] / 双侠合击 [5] / 手柄操作触发次数
## - 可在「系统设置」一键复制结构化 JSON 报告，用于真实玩家盲测复盘。

const TELEMETRY_PATH := "user://playtest_telemetry.json"
const SCHEMA_VERSION := 1

static var _cache: Dictionary = {}
static var _loaded: bool = false
static var _turn_start_ms: int = 0


static func _default_data() -> Dictionary:
	return {
		"schema_version": SCHEMA_VERSION,
		"sessions": 0,
		"gamepad_inputs": 0,
		"screens": {},
		"battles": {},
		"last_screen": "",
		"updated_at": "",
	}


static func load_data() -> Dictionary:
	if _loaded and not _cache.is_empty():
		return _cache
	var out := _default_data()
	if FileAccess.file_exists(TELEMETRY_PATH):
		var raw := FileAccess.get_file_as_string(TELEMETRY_PATH)
		var parsed: Variant = JSON.parse_string(raw)
		if parsed is Dictionary:
			var d: Dictionary = parsed as Dictionary
			for k: String in out.keys():
				if d.has(k):
					out[k] = d[k]
	_cache = out
	_loaded = true
	return _cache


static func _save() -> void:
	if DisplayServer.get_name() == "headless":
		# In headless automated test runs, keep in-memory telemetry live without polluting real user disk unless flushed explicitly
		return
	save_to_disk()


static func save_to_disk() -> void:
	var data := load_data()
	data["updated_at"] = Time.get_datetime_string_from_system()
	var f := FileAccess.open(TELEMETRY_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data, "\t"))
		f.close()


static func clear_telemetry() -> void:
	_cache = _default_data()
	_loaded = true
	_turn_start_ms = 0
	if FileAccess.file_exists(TELEMETRY_PATH) and DisplayServer.get_name() != "headless":
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TELEMETRY_PATH))


static func record_session_start() -> void:
	var d := load_data()
	d["sessions"] = int(d.get("sessions", 0)) + 1
	_save()


static func record_screen_visit(screen_id: String) -> void:
	if screen_id.is_empty():
		return
	var d := load_data()
	var screens: Dictionary = d.get("screens", {}) as Dictionary
	screens[screen_id] = int(screens.get(screen_id, 0)) + 1
	d["screens"] = screens
	d["last_screen"] = screen_id
	_save()


static func _ensure_battle_bucket(battle_id: String, stage_id: String = "") -> Dictionary:
	var bid := battle_id if not battle_id.is_empty() else "skirmish"
	var d := load_data()
	var battles: Dictionary = d.get("battles", {}) as Dictionary
	if not battles.has(bid):
		battles[bid] = {
			"stage": stage_id,
			"attempts": 0,
			"wins": 0,
			"defeats": 0,
			"best_stars": 0,
			"manual_turns": 0,
			"auto_turns": 0,
			"undos": 0,
			"ultimates": 0,
			"duets": 0,
			"total_decision_ms": 0,
			"decision_samples": 0,
			"total_rounds": 0,
		}
	elif not stage_id.is_empty() and str((battles[bid] as Dictionary).get("stage", "")).is_empty():
		(battles[bid] as Dictionary)["stage"] = stage_id
	d["battles"] = battles
	return battles[bid] as Dictionary


static func record_battle_start(battle_id: String, stage_id: String = "") -> void:
	var b := _ensure_battle_bucket(battle_id, stage_id)
	b["attempts"] = int(b.get("attempts", 0)) + 1
	_turn_start_ms = Time.get_ticks_msec()
	_save()


static func mark_turn_input_ready() -> void:
	_turn_start_ms = Time.get_ticks_msec()


static func record_turn_decision(battle_id: String, is_auto: bool, elapsed_ms_override: int = -1) -> void:
	var b := _ensure_battle_bucket(battle_id)
	if is_auto:
		b["auto_turns"] = int(b.get("auto_turns", 0)) + 1
	else:
		b["manual_turns"] = int(b.get("manual_turns", 0)) + 1
		var dt_ms := elapsed_ms_override if elapsed_ms_override >= 0 else (Time.get_ticks_msec() - _turn_start_ms if _turn_start_ms > 0 else 0)
		if dt_ms > 0 and dt_ms < 180000:
			b["total_decision_ms"] = int(b.get("total_decision_ms", 0)) + dt_ms
			b["decision_samples"] = int(b.get("decision_samples", 0)) + 1
	_turn_start_ms = Time.get_ticks_msec()
	_save()


static func record_undo(battle_id: String) -> void:
	var b := _ensure_battle_bucket(battle_id)
	b["undos"] = int(b.get("undos", 0)) + 1
	_save()


static func record_special_cast(battle_id: String, kind: String) -> void:
	var b := _ensure_battle_bucket(battle_id)
	if kind == "duet":
		b["duets"] = int(b.get("duets", 0)) + 1
	else:
		b["ultimates"] = int(b.get("ultimates", 0)) + 1
	_save()


static func record_gamepad_input() -> void:
	var d := load_data()
	d["gamepad_inputs"] = int(d.get("gamepad_inputs", 0)) + 1
	_save()


static func record_battle_end(battle_id: String, won: bool, stars: int, rounds: int) -> void:
	var b := _ensure_battle_bucket(battle_id)
	if won:
		b["wins"] = int(b.get("wins", 0)) + 1
		b["best_stars"] = maxi(int(b.get("best_stars", 0)), stars)
	else:
		b["defeats"] = int(b.get("defeats", 0)) + 1
	b["total_rounds"] = int(b.get("total_rounds", 0)) + maxi(0, rounds)
	_save()


static func build_summary() -> Dictionary:
	var d := load_data()
	var battles: Dictionary = d.get("battles", {}) as Dictionary
	var attempts := 0
	var wins := 0
	var defeats := 0
	var manual_t := 0
	var auto_t := 0
	var undos := 0
	var ults := 0
	var duets := 0
	var dec_ms := 0
	var dec_n := 0
	var retry_peaks: Array[Dictionary] = []
	for bid_v: Variant in battles.keys():
		var bid := str(bid_v)
		var b: Dictionary = battles[bid] as Dictionary
		var att := int(b.get("attempts", 0))
		var w := int(b.get("wins", 0))
		var l := int(b.get("defeats", 0))
		attempts += att
		wins += w
		defeats += l
		manual_t += int(b.get("manual_turns", 0))
		auto_t += int(b.get("auto_turns", 0))
		undos += int(b.get("undos", 0))
		ults += int(b.get("ultimates", 0))
		duets += int(b.get("duets", 0))
		dec_ms += int(b.get("total_decision_ms", 0))
		dec_n += int(b.get("decision_samples", 0))
		if att >= 2 or l >= 1:
			retry_peaks.append({"battle_id": bid, "attempts": att, "defeats": l})
	retry_peaks.sort_custom(func(a: Dictionary, b_d: Dictionary) -> bool:
		return int(a["defeats"]) > int(b_d["defeats"]) if int(a["defeats"]) != int(b_d["defeats"]) else int(a["attempts"]) > int(b_d["attempts"])
	)
	var total_t := manual_t + auto_t
	var manual_pct := roundi(100.0 * float(manual_t) / float(total_t)) if total_t > 0 else 100
	var settled := wins + defeats
	var win_pct := roundi(100.0 * float(wins) / float(settled)) if settled > 0 else 0
	var avg_ms := int(round(float(dec_ms) / float(dec_n))) if dec_n > 0 else 0
	return {
		"sessions": int(d.get("sessions", 0)),
		"attempts": attempts,
		"wins": wins,
		"defeats": defeats,
		"win_rate_pct": win_pct,
		"manual_turns": manual_t,
		"auto_turns": auto_t,
		"manual_ratio_pct": manual_pct,
		"undos": undos,
		"ultimates": ults,
		"duets": duets,
		"avg_decision_ms": avg_ms,
		"gamepad_inputs": int(d.get("gamepad_inputs", 0)),
		"last_screen": str(d.get("last_screen", "")),
		"retry_hotspots": retry_peaks.slice(0, 5),
	}


static func export_report_json() -> String:
	var payload := {
		"game": "shu_sword_scroll",
		"schema_version": SCHEMA_VERSION,
		"summary": build_summary(),
		"raw": load_data(),
	}
	return JSON.stringify(payload, "  ")
