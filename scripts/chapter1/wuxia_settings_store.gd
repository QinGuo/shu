extends RefCounted
class_name WuxiaSettingsStore

## 全局「系统设置」配置与持久化：清音配乐音量、音效音量、默认演武倍速、三档难度、触控点按查看与小屏精简 HUD。

const SAVE_PATH := "user://shu_settings_v1.json"

const DIFFICULTIES := {
	"story": {
		"id": "story",
		"label": "轻松游历",
		"desc": "敌手气血 -20%、攻击 -1，我方侠客气血 +15%",
		"enemy_hp_mult": 0.80,
		"enemy_dmg_delta": -1,
		"hero_hp_mult": 1.15,
		"silver_mult": 1.0,
	},
	"normal": {
		"id": "normal",
		"label": "江湖标准",
		"desc": "正统江湖标准攻防与赏格",
		"enemy_hp_mult": 1.0,
		"enemy_dmg_delta": 0,
		"hero_hp_mult": 1.0,
		"silver_mult": 1.0,
	},
	"master": {
		"id": "master",
		"label": "宗师试剑",
		"desc": "敌手气血 +25%、攻击 +1，胜出赏银 +35%",
		"enemy_hp_mult": 1.25,
		"enemy_dmg_delta": 1,
		"enemy_start_ward": 0,
		"hero_hp_mult": 1.0,
		"silver_mult": 1.35,
	},
	"grandmaster": {
		"id": "grandmaster",
		"label": "无双剑宗",
		"desc": "敌手气血 +50%、攻击 +2、开场护体盾，胜出赏银 +60%",
		"enemy_hp_mult": 1.50,
		"enemy_dmg_delta": 2,
		"enemy_start_ward": 1,
		"hero_hp_mult": 1.0,
		"silver_mult": 1.60,
	},
}

const GRAPHICS_PRESETS := {
	"high": {
		"id": "high",
		"label": "全效高配",
		"desc": "完整环境光影、前景视差、微雾与足迹特效",
		"particle_scale": 1.0,
		"enable_parallax": true,
		"enable_mist": true,
		"enable_breath": true,
	},
	"balanced": {
		"id": "balanced",
		"label": "均衡顺滑",
		"desc": "保留环境光影与微雾，精简粒子密度",
		"particle_scale": 0.55,
		"enable_parallax": true,
		"enable_mist": true,
		"enable_breath": false,
	},
	"lite": {
		"id": "lite",
		"label": "省电轻盈",
		"desc": "关闭前景视差与多余粒子，低配手机更稳帧",
		"particle_scale": 0.25,
		"enable_parallax": false,
		"enable_mist": false,
		"enable_breath": false,
	},
}

static var _cache: Dictionary = {}


static func defaults() -> Dictionary:
	return {
		"music_volume": 0.85,
		"sfx_volume": 0.85,
		"ambient_volume": 0.75,
		"default_speed": 0.5,
		"speed_schema": 2,
		"difficulty": "normal",
		"touch_inspect": true,
		"touch_confirm_tap": false,
		"compact_hud": false,
		"graphics_quality": "high",
		"first_battle_coach_done": false,
	}


static func load_settings(path := SAVE_PATH) -> Dictionary:
	if path == SAVE_PATH and not _cache.is_empty():
		return _cache.duplicate(true)
	var out := defaults()
	if FileAccess.file_exists(path):
		var f := FileAccess.open(path, FileAccess.READ)
		if f != null:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				var pdict := parsed as Dictionary
				for k: Variant in pdict.keys():
					out[k] = pdict[k]
				if int(pdict.get("speed_schema", 1)) < 2:
					if absf(float(out.get("default_speed", 1.0)) - 1.0) < 0.05:
						out["default_speed"] = 0.5
					out["speed_schema"] = 2
	if path == SAVE_PATH:
		_cache = out.duplicate(true)
	return out


static func save_settings(data: Dictionary, path := SAVE_PATH) -> Dictionary:
	var merged := defaults()
	for k: Variant in data.keys():
		merged[k] = data[k]
	merged["music_volume"] = clampf(float(merged.get("music_volume", 0.85)), 0.0, 1.0)
	merged["sfx_volume"] = clampf(float(merged.get("sfx_volume", 0.85)), 0.0, 1.0)
	merged["ambient_volume"] = clampf(float(merged.get("ambient_volume", 0.75)), 0.0, 1.0)
	var raw_spd := float(merged.get("default_speed", 0.5))
	merged["default_speed"] = 3.0 if raw_spd >= 2.5 else (2.0 if raw_spd >= 1.5 else (1.0 if raw_spd >= 0.75 else 0.5))
	merged["speed_schema"] = 2
	if not DIFFICULTIES.has(str(merged.get("difficulty", "normal"))):
		merged["difficulty"] = "normal"
	merged["touch_inspect"] = bool(merged.get("touch_inspect", true))
	merged["touch_confirm_tap"] = bool(merged.get("touch_confirm_tap", false))
	merged["compact_hud"] = bool(merged.get("compact_hud", false))
	merged["first_battle_coach_done"] = bool(merged.get("first_battle_coach_done", false))
	if not GRAPHICS_PRESETS.has(str(merged.get("graphics_quality", "high"))):
		merged["graphics_quality"] = "high"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(merged, "\t"))
		f.close()
	if path == SAVE_PATH:
		_cache = merged.duplicate(true)
	return merged


static func get_val(key: String, fallback: Variant = null) -> Variant:
	var st := load_settings()
	return st.get(key, fallback)


static func set_val(key: String, val: Variant, path := SAVE_PATH) -> Dictionary:
	var st := load_settings(path)
	st[key] = val
	return save_settings(st, path)


static func is_music_muted(path := SAVE_PATH) -> bool:
	return float(load_settings(path).get("music_volume", 0.85)) <= 0.01


static func is_sfx_muted(path := SAVE_PATH) -> bool:
	return float(load_settings(path).get("sfx_volume", 0.85)) <= 0.01


static func is_ambient_muted(path := SAVE_PATH) -> bool:
	return float(load_settings(path).get("ambient_volume", 0.75)) <= 0.01


static func ambient_db_offset(path := SAVE_PATH) -> float:
	var v := clampf(float(load_settings(path).get("ambient_volume", 0.75)), 0.0, 1.0)
	if v <= 0.01:
		return -80.0
	return linear_to_db(v)


static func music_db_offset(path := SAVE_PATH) -> float:
	var v := clampf(float(load_settings(path).get("music_volume", 0.85)), 0.0, 1.0)
	if v <= 0.01:
		return -80.0
	return linear_to_db(v)


static func sfx_db_offset(path := SAVE_PATH) -> float:
	var v := clampf(float(load_settings(path).get("sfx_volume", 0.85)), 0.0, 1.0)
	if v <= 0.01:
		return -80.0
	return linear_to_db(v)


static func difficulty_meta(diff_id := "", path := SAVE_PATH) -> Dictionary:
	var key := diff_id if not diff_id.is_empty() else str(load_settings(path).get("difficulty", "normal"))
	return (DIFFICULTIES.get(key, DIFFICULTIES["normal"]) as Dictionary).duplicate(true)


static func graphics_profile(quality_id := "", path := SAVE_PATH) -> Dictionary:
	var key := quality_id if not quality_id.is_empty() else str(load_settings(path).get("graphics_quality", "high"))
	return (GRAPHICS_PRESETS.get(key, GRAPHICS_PRESETS["high"]) as Dictionary).duplicate(true)


static func is_first_battle_coach_done(path := SAVE_PATH) -> bool:
	return bool(load_settings(path).get("first_battle_coach_done", false))


static func mark_first_battle_coach_done(done := true, path := SAVE_PATH) -> Dictionary:
	return set_val("first_battle_coach_done", done, path)
