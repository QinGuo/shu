extends "res://addons/cultivation_mode/morning_lesson_pack_loader.gd"

const RIVER_MANIFEST := "res://games/shu_river_tag/game.json"


func load_pack(manifest_path: String) -> Dictionary:
	if manifest_path != RIVER_MANIFEST:
		return super.load_pack(manifest_path)
	var raw := FileAccess.get_file_as_string(manifest_path)
	var chapter: Variant = JSON.parse_string(raw)
	if not chapter is Dictionary or chapter.get("base_manifest") != MANIFEST \
			or not chapter.get("river_tag") is Dictionary or not chapter.get("walk_followups") is Dictionary:
		return {"ok": false, "errors": ["河畔遗签资料无效。"]}
	var loaded := super.load_pack(MANIFEST)
	if not loaded.ok:
		return loaded
	var pack: Dictionary = loaded.pack
	var window: Dictionary = chapter.river_tag
	if not _integer(window.get("first_slot")) or not _integer(window.get("last_slot")) \
			or int(window.first_slot) < 0 or int(window.last_slot) < int(window.first_slot) \
			or int(window.last_slot) >= pack.rules.clock.slots.size() \
			or not window.get("early_zhou") is String or not window.get("late_zhou") is String:
		return {"ok": false, "errors": ["河畔遗签缺少北巷收件时辰。"]}
	var interactions: Dictionary = pack.walks.scenes.shanxia_town.interactions
	for id: String in chapter.walk_followups:
		var actions: Variant = chapter.walk_followups[id]
		if not interactions.has(id) or not actions is Array:
			return {"ok": false, "errors": ["河畔遗签的街坊入口无效。"]}
		interactions[id]["followup_actions"] = interactions[id].get("followup_actions", []) + actions
	pack["river_tag"] = window
	return _add_chapter(loaded, chapter, raw, manifest_path)
