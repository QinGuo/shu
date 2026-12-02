extends "res://addons/cultivation_mode/pack_loader.gd"

const MANIFEST := "res://games/shu_morning_lesson/game.json"
const BASE_MANIFEST := "res://games/shu_bridge_reflection/game.json"


func load_pack(manifest_path: String) -> Dictionary:
	if manifest_path != MANIFEST:
		return super.load_pack(manifest_path)
	var raw := FileAccess.get_file_as_string(manifest_path)
	var chapter: Variant = JSON.parse_string(raw)
	if not chapter is Dictionary or chapter.get("base_manifest") != BASE_MANIFEST:
		return {"ok": false, "errors": ["晨课章节资料无效。"]}
	if not chapter.get("morning_lesson") is Dictionary or not chapter.morning_lesson.get("introductions") is Dictionary:
		return {"ok": false, "errors": ["晨课章节缺少记行开场。"]}
	var loaded := super.load_pack(BASE_MANIFEST)
	if loaded.ok:
		loaded.pack["morning_lesson"] = chapter.morning_lesson
	return _add_chapter(loaded, chapter, raw, manifest_path)


func _add_chapter(loaded: Dictionary, chapter: Dictionary, raw: String, manifest_path: String) -> Dictionary:
	if not loaded.ok:
		return loaded
	var pack: Dictionary = loaded.pack
	for key: String in ["initial_flags", "actions", "events"]:
		var additions: Variant = chapter.get(key)
		if not additions is Dictionary:
			return {"ok": false, "errors": ["扩展篇章缺少 " + key]}
		for id: Variant in additions:
			if pack[key].has(id):
				return {"ok": false, "errors": ["扩展篇章不能覆盖原有内容：" + str(id)]}
		pack[key].merge(additions)
	for key: String in ["id", "version", "title", "subtitle", "description"]:
		pack[key] = chapter.get(key)
	var issues := validate(pack)
	if not issues.is_empty():
		return {"ok": false, "errors": issues}
	pack["_fingerprint"] = (str(pack._fingerprint) + "\n" + raw).sha256_text()
	pack["_manifest_path"] = manifest_path
	return loaded
