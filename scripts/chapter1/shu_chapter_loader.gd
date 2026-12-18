extends RefCounted
class_name ShuChapterLoader

## 外置主线章节剧本加载器：
## 从 res://trunk/chapters/*.json 按需加载并缓存章节演出数据，支持出身文本变体与「4 出身 × 3 破围 = 6 命格」映射。

const RomanceStateCls := preload("res://scripts/chapter1/shu_romance_state.gd")

const CH00_PATH := "res://trunk/chapters/ch00_teahouse_rain.json"
const CH01_PATH := "res://trunk/chapters/ch01_shushan_initiation.json"
const CH02_PATH := "res://trunk/chapters/ch02_shushan_trial.json"
const CH03_PATH := "res://trunk/chapters/ch03_wentian_departure.json"
const CH04_PATH := "res://trunk/chapters/ch04_chengdu_journey.json"
const CH05_PATH := "res://trunk/chapters/ch05_hangzhou_sword.json"
const CH06_PATH := "res://trunk/chapters/ch06_cangxuan_altar.json"
const CH07_PATH := "res://trunk/chapters/ch07_tianheng_summit.json"
const CH08_PATH := "res://trunk/chapters/ch08_yanmen_pass.json"
const CH09_PATH := "res://trunk/chapters/ch09_jianxin_return.json"

const CHAPTER_PATHS: Dictionary = {
	"ch00": CH00_PATH,
	"ch01": CH01_PATH,
	"ch02": CH02_PATH,
	"ch03": CH03_PATH,
	"ch04": CH04_PATH,
	"ch05": CH05_PATH,
	"ch06": CH06_PATH,
	"ch07": CH07_PATH,
	"ch08": CH08_PATH,
	"ch09": CH09_PATH,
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
	for i: int in range(10):
		var prefix := "story_ch%d_" % i
		if scene_id.begins_with(prefix):
			return "ch%02d" % i
	return ""


static func _pick_beat_variant(b: Dictionary, dict_key: String, candidates: Array) -> void:
	if not (b.get(dict_key) is Dictionary):
		return
	var vmap: Dictionary = b.get(dict_key) as Dictionary
	for cand: Variant in candidates:
		var ck := str(cand)
		if not ck.is_empty() and vmap.has(ck):
			b["text"] = str(vmap[ck])
			break
	b.erase(dict_key)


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
	var rs_ev: Dictionary = {}
	var oath_key := ""
	if not flags.is_empty():
		var rs: RefCounted = RomanceStateCls.from_flags(flags)
		if rs != null:
			rs_ev = rs.call("evaluate") as Dictionary
			oath_key = str(rs.get("prologue_oath"))
	var p_target := str(rs_ev.get("promise_target", "none"))
	var h_post: Dictionary = rs_ev.get("harm_state", {}) as Dictionary
	var promise_key := p_target if p_target in ["L", "H", "C"] else "solo"
	if promise_key in ["L", "H", "C"] and str(h_post.get(promise_key, "none")) == "patched":
		promise_key += "_patched"
	var holder_key := str(rs_ev.get("spare_key_holder", "Hongying"))
	var stance_key := str(rs_ev.get("sword_heart_stance", ""))
	var dh: Dictionary = rs_ev.get("dark_high", {}) as Dictionary
	var dh_keys: Array[String] = []
	for hero_c: String in ["L", "H", "C"]:
		dh_keys.append(hero_c + ("_high" if bool(dh.get(hero_c, false)) else "_std"))
	var p_letters: Array[String] = []
	var p_axes_v: Variant = flags.get("_persona_axes", {})
	if p_axes_v is Dictionary:
		var p_axes := p_axes_v as Dictionary
		for ax_k: Variant in p_axes.keys():
			var ax_v: Variant = p_axes[ax_k]
			if ax_v is Dictionary:
				var ltr := str((ax_v as Dictionary).get("letter", ""))
				if not ltr.is_empty() and ltr != "X":
					p_letters.append(ltr)
	var raw_beats: Array = sc.get("beats", []) as Array
	var resolved_beats: Array = []
	for raw_b: Variant in raw_beats:
		if not (raw_b is Dictionary):
			continue
		var b: Dictionary = (raw_b as Dictionary).duplicate(true)
		_pick_beat_variant(b, "origin_variants", [origin_id])
		_pick_beat_variant(b, "stance_variants", [stance_key])
		_pick_beat_variant(b, "oath_variants", [oath_key])
		_pick_beat_variant(b, "dark_high_variants", dh_keys)
		_pick_beat_variant(b, "promise_variants", [promise_key, p_target])
		_pick_beat_variant(b, "key_variants", [holder_key])
		_pick_beat_variant(b, "persona_variants", p_letters)
		resolved_beats.append(b)
	sc["beats"] = resolved_beats
	return sc
