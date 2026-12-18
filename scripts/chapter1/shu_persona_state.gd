extends RefCounted
class_name ShuPersonaState

## 隐性江湖人格系统（四维独立状态机）：
## - E / I（群行与独往）：EI > 0 为 E，EI < 0 为 I
## - S / N（察物与悟势）：SN > 0 为 S，SN < 0 为 N
## - T / F（权衡与体察）：TF > 0 为 T，TF < 0 为 F
## - J / P（守章与应变）：JP > 0 为 J，JP < 0 为 P
## 游戏过程中隐藏维度标签与分值，按 obs_id 去重并记录三阶段快照（p1/p2/p3）。

const DEFAULT_SAVE_DIR := "user://shu_narrative"

const PERSONA_TITLES: Dictionary = {
	"INTJ": "弈局剑客",
	"INTP": "问道散人",
	"ENTJ": "执剑盟主",
	"ENTP": "破局奇侠",
	"INFJ": "观心剑隐",
	"INFP": "听雨游侠",
	"ENFJ": "聚义剑首",
	"ENFP": "乘风浪客",
	"ISTJ": "守诺剑客",
	"ISFJ": "护灯行者",
	"ESTJ": "铁尺大侠",
	"ESFJ": "万家侠客",
	"ISTP": "无锋独客",
	"ISFP": "烟雨剑客",
	"ESTP": "惊雷快剑",
	"ESFP": "醉歌少侠",
}

const MIXED_TITLE := "云水游侠"
const UNDETERMINED_TITLE := "初入江湖客"

var version: int = 1
var axes: Dictionary = {"EI": 0, "SN": 0, "TF": 0, "JP": 0}
var counts: Dictionary = {"EI": 0, "SN": 0, "TF": 0, "JP": 0}
var observed_ids: Array[String] = []
var phases: Dictionary = {"p1": {}, "p2": {}, "p3": {}}


func reset() -> void:
	version = 1
	axes = {"EI": 0, "SN": 0, "TF": 0, "JP": 0}
	counts = {"EI": 0, "SN": 0, "TF": 0, "JP": 0}
	observed_ids.clear()
	phases = {"p1": {}, "p2": {}, "p3": {}}


func observe(obs_id: String, deltas: Dictionary, phase: String = "p1") -> bool:
	var oid := obs_id.strip_edges()
	if oid.is_empty() or (oid in observed_ids):
		return false
	observed_ids.append(oid)
	for axis_k: String in ["EI", "SN", "TF", "JP"]:
		if deltas.has(axis_k):
			var d_val := clampi(int(deltas.get(axis_k, 0)), -2, 2)
			if d_val != 0:
				axes[axis_k] = int(axes.get(axis_k, 0)) + d_val
				counts[axis_k] = int(counts.get(axis_k, 0)) + 1
	var ph := phase if phase in ["p1", "p2", "p3"] else "p1"
	phases[ph] = {
		"axes": axes.duplicate(true),
		"counts": counts.duplicate(true),
		"obs_count": observed_ids.size(),
	}
	return true


func axis_summary(axis_key: String) -> Dictionary:
	var score := int(axes.get(axis_key, 0))
	var obs_c := int(counts.get(axis_key, 0))
	var pos_l := axis_key.substr(0, 1) if axis_key.length() == 2 else "X"
	var neg_l := axis_key.substr(1, 1) if axis_key.length() == 2 else "X"
	var letter := "X"
	var conf := "undetermined"
	if obs_c < 2:
		conf = "undetermined"
	elif score == 0:
		conf = "mixed"
	else:
		letter = pos_l if score > 0 else neg_l
		conf = "clear" if absi(score) >= 2 else "mild"
	return {
		"axis": axis_key,
		"letter": letter,
		"confidence": conf,
		"score": score,
		"obs_count": obs_c,
	}


func evaluate() -> Dictionary:
	var axis_map: Dictionary = {}
	var code := ""
	var has_undetermined := false
	var has_mixed := false
	for axis_k: String in ["EI", "SN", "TF", "JP"]:
		var s := axis_summary(axis_k)
		axis_map[axis_k] = s
		var c := str(s.get("confidence", "undetermined"))
		if c == "undetermined":
			has_undetermined = true
			code += "X"
		elif c == "mixed":
			has_mixed = true
			code += "X"
		else:
			code += str(s.get("letter", "X"))
	var title := MIXED_TITLE
	if PERSONA_TITLES.has(code):
		title = str(PERSONA_TITLES[code])
	elif has_undetermined and not has_mixed and observed_ids.size() < 4:
		title = UNDETERMINED_TITLE
	return {
		"code": code,
		"title": title,
		"is_mixed": has_mixed,
		"is_undetermined": has_undetermined,
		"axes": axis_map,
		"observed_count": observed_ids.size(),
		"phases": phases.duplicate(true),
	}


func to_dict() -> Dictionary:
	return {
		"version": version,
		"axes": axes.duplicate(true),
		"counts": counts.duplicate(true),
		"observed_ids": observed_ids.duplicate(),
		"phases": phases.duplicate(true),
	}


static func _new_inst() -> RefCounted:
	var scr: GDScript = load("res://scripts/chapter1/shu_persona_state.gd") as GDScript
	return scr.new() if scr != null else null


static func from_dict(d: Dictionary) -> RefCounted:
	var inst: Variant = _new_inst()
	if d.is_empty() or inst == null:
		return inst
	inst.version = maxi(1, int(d.get("version", 1)))
	if d.get("axes") is Dictionary:
		var a_in: Dictionary = d.get("axes") as Dictionary
		for ak: String in ["EI", "SN", "TF", "JP"]:
			inst.axes[ak] = int(a_in.get(ak, 0))
	if d.get("counts") is Dictionary:
		var c_in: Dictionary = d.get("counts") as Dictionary
		for ck: String in ["EI", "SN", "TF", "JP"]:
			inst.counts[ck] = int(c_in.get(ck, 0))
	if d.get("observed_ids") is Array:
		for raw_id: Variant in (d.get("observed_ids") as Array):
			var s_id := str(raw_id).strip_edges()
			if not s_id.is_empty() and not (s_id in inst.observed_ids):
				inst.observed_ids.append(s_id)
	if d.get("phases") is Dictionary:
		var p_in: Dictionary = d.get("phases") as Dictionary
		for pk: String in ["p1", "p2", "p3"]:
			if p_in.get(pk) is Dictionary:
				inst.phases[pk] = (p_in.get(pk) as Dictionary).duplicate(true)
	return inst


static func _sidecar_path(run_id: String, base_dir := DEFAULT_SAVE_DIR) -> String:
	var safe_id := run_id.strip_edges().replace("/", "_").replace("\\", "_").replace(":", "_")
	if safe_id.is_empty():
		safe_id = "default"
	return "%s/persona_%s.json" % [base_dir, safe_id]


static func save_for_run(run_id: String, inst: RefCounted, base_dir := DEFAULT_SAVE_DIR) -> void:
	if inst == null:
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base_dir))
	var f := FileAccess.open(_sidecar_path(run_id, base_dir), FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(inst.call("to_dict")))
	f.close()


static func load_for_run(run_id: String, base_dir := DEFAULT_SAVE_DIR) -> RefCounted:
	var p := _sidecar_path(run_id, base_dir)
	if not FileAccess.file_exists(p):
		return _new_inst()
	var f := FileAccess.open(p, FileAccess.READ)
	if f == null:
		return _new_inst()
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		return from_dict(parsed as Dictionary)
	return _new_inst()
