extends RefCounted
class_name ShuChronicleLedger

## 《江湖判词》事实溯源账本：
## 仅记录玩家在本局中实际触发的事件（按 event_id 去重），严禁凭空编造未发生之事。

const DEFAULT_SAVE_DIR := "user://shu_narrative"

var version: int = 1
var entries: Array[Dictionary] = []


func reset() -> void:
	version = 1
	entries.clear()


func record(event_id: String, chapter: int, tag: String, summary: String, args: Dictionary = {}) -> bool:
	var eid := event_id.strip_edges()
	if eid.is_empty():
		return false
	if not eid.ends_with("_repeat") and has_event(eid):
		return false
	entries.append({
		"event_id": eid,
		"chapter": chapter,
		"tag": tag,
		"summary": summary,
		"args": args.duplicate(true),
	})
	return true


func has_event(event_id: String) -> bool:
	var eid := event_id.strip_edges()
	for e: Dictionary in entries:
		if str(e.get("event_id", "")) == eid:
			return true
	return false


func events_by_chapter(ch: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e: Dictionary in entries:
		if int(e.get("chapter", -1)) == ch:
			out.append(e.duplicate(true))
	return out


func to_dict() -> Dictionary:
	var out_entries: Array[Dictionary] = []
	for e: Dictionary in entries:
		out_entries.append(e.duplicate(true))
	return {
		"version": version,
		"entries": out_entries,
	}


static func _new_inst() -> RefCounted:
	var scr: GDScript = load("res://scripts/chapter1/shu_chronicle_ledger.gd") as GDScript
	return scr.new() if scr != null else null


static func from_dict(d: Dictionary) -> RefCounted:
	var inst: Variant = _new_inst()
	if d.is_empty() or inst == null:
		return inst
	inst.version = maxi(1, int(d.get("version", 1)))
	if d.get("entries") is Array:
		for raw_e: Variant in (d.get("entries") as Array):
			if raw_e is Dictionary:
				var ed: Dictionary = raw_e as Dictionary
				var eid := str(ed.get("event_id", "")).strip_edges()
				if not eid.is_empty():
					inst.entries.append({
						"event_id": eid,
						"chapter": int(ed.get("chapter", 0)),
						"tag": str(ed.get("tag", "")),
						"summary": str(ed.get("summary", "")),
						"args": (ed.get("args", {}) as Dictionary).duplicate(true) if ed.get("args") is Dictionary else {},
					})
	return inst


static func _sidecar_path(run_id: String, base_dir := DEFAULT_SAVE_DIR) -> String:
	var safe_id := run_id.strip_edges().replace("/", "_").replace("\\", "_").replace(":", "_")
	if safe_id.is_empty():
		safe_id = "default"
	return "%s/chronicle_%s.json" % [base_dir, safe_id]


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
