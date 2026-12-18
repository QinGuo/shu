extends RefCounted
class_name ShuChapterLoader

## 外置主线章节剧本加载器：
## 从 res://trunk/chapters/*.json 按需加载并缓存章节演出数据，支持出身文本变体与「4 出身 × 3 破围 = 6 命格」映射。

const CH00_PATH := "res://trunk/chapters/ch00_teahouse_rain.json"
const CH01_PATH := "res://trunk/chapters/ch01_shushan_initiation.json"

const CHAPTER_PATHS: Dictionary = {
	"ch00": CH00_PATH,
	"ch01": CH01_PATH,
}

const ORIGIN_BREAKOUT_TALENT_MAP: Dictionary = {
	"tea": {
		"block": "talent_jixia",
		"evade": "talent_fengliu",
		"wit": "talent_qiaoshou",
	},
	"escort": {
		"block": "talent_boji",
		"evade": "talent_qinggong",
		"wit": "talent_jixia",
	},
	"scribe": {
		"block": "talent_wuxue",
		"evade": "talent_fengliu",
		"wit": "talent_wuxue",
	},
	"herb": {
		"block": "talent_boji",
		"evade": "talent_qinggong",
		"wit": "talent_qiaoshou",
	},
}

static var _cache: Dictionary = {}


static func clear_cache() -> void:
	_cache.clear()


static func load_chapter(ch_id: String) -> Dictionary:
	if _cache.has(ch_id):
		return (_cache[ch_id] as Dictionary).duplicate(true)
	var path := str(CHAPTER_PATHS.get(ch_id, ""))
	if path.is_empty() or not FileAccess.file_exists(path):
		return {}
	var txt := FileAccess.get_file_as_string(path)
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return {}
	var data: Dictionary = parsed as Dictionary
	_cache[ch_id] = data
	return data.duplicate(true)


static func origin_from_flags(flags: Dictionary) -> String:
	if bool(flags.get("rm_origin_escort", false)):
		return "escort"
	if bool(flags.get("rm_origin_scribe", false)):
		return "scribe"
	if bool(flags.get("rm_origin_herb", false)):
		return "herb"
	return "tea"


static func breakout_from_flags(flags: Dictionary) -> String:
	if bool(flags.get("rm_break_evade", false)):
		return "evade"
	if bool(flags.get("rm_break_wit", false)):
		return "wit"
	return "block"


static func resolve_origin_breakout_talent(origin_id: String, breakout_id: String) -> String:
	var row: Dictionary = ORIGIN_BREAKOUT_TALENT_MAP.get(origin_id, ORIGIN_BREAKOUT_TALENT_MAP["tea"]) as Dictionary
	return str(row.get(breakout_id, "talent_jixia"))


static func _chapter_for_scene(scene_id: String) -> String:
	if scene_id.begins_with("story_ch0_"):
		return "ch00"
	if scene_id.begins_with("story_ch1_"):
		return "ch01"
	return ""


static func get_scene(scene_id: String, flags: Dictionary = {}) -> Dictionary:
	var ch_id := _chapter_for_scene(scene_id)
	if ch_id.is_empty():
		return {}
	var ch_data := load_chapter(ch_id)
	var scenes: Dictionary = ch_data.get("scenes", {}) as Dictionary
	if not scenes.has(scene_id) or not (scenes[scene_id] is Dictionary):
		return {}
	var sc := (scenes[scene_id] as Dictionary).duplicate(true)
	sc["scene_id"] = scene_id
	var origin_id := origin_from_flags(flags)
	var raw_beats: Array = sc.get("beats", []) as Array
	var resolved_beats: Array = []
	for raw_b: Variant in raw_beats:
		if not (raw_b is Dictionary):
			continue
		var b: Dictionary = (raw_b as Dictionary).duplicate(true)
		if b.get("origin_variants") is Dictionary:
			var vars: Dictionary = b.get("origin_variants") as Dictionary
			if vars.has(origin_id):
				b["text"] = str(vars[origin_id])
			b.erase("origin_variants")
		resolved_beats.append(b)
	sc["beats"] = resolved_beats
	return sc
