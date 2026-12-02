extends "res://addons/cultivation_mode/river_tag_pack_loader.gd"

const HANDOFF_MANIFEST := "res://games/shu_companion_handoff/game.json"
const INTRODUCTIONS := ["covered", "swapped", "delivered", "withdrawn", "failed", "unrecorded_close"]


func load_pack(manifest_path: String) -> Dictionary:
	if manifest_path != HANDOFF_MANIFEST:
		return super.load_pack(manifest_path)
	var raw := FileAccess.get_file_as_string(manifest_path)
	var chapter: Variant = JSON.parse_string(raw)
	if not chapter is Dictionary or chapter.get("base_manifest") != RIVER_MANIFEST \
			or not chapter.get("companion_handoff") is Dictionary:
		return {"ok": false, "errors": ["剑坪换手的篇章资料无效。"]}
	var lines: Variant = chapter.companion_handoff.get("introductions")
	if not lines is Dictionary or not lines.has_all(INTRODUCTIONS) \
			or not lines.values().all(func(line): return line is String and not line.is_empty()):
		return {"ok": false, "errors": ["剑坪换手缺少对应的石桥回话。"]}
	var loaded := super.load_pack(RIVER_MANIFEST)
	if loaded.ok:
		loaded.pack["companion_handoff"] = chapter.companion_handoff
	return _add_chapter(loaded, chapter, raw, manifest_path)
