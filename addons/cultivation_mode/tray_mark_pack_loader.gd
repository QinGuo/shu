extends "res://addons/cultivation_mode/companion_handoff_pack_loader.gd"

const TRAY_MARK_MANIFEST := "res://games/shu_tray_mark/game.json"


func load_pack(manifest_path: String) -> Dictionary:
	if manifest_path != TRAY_MARK_MANIFEST:
		return super.load_pack(manifest_path)
	var raw := FileAccess.get_file_as_string(manifest_path)
	var chapter: Variant = JSON.parse_string(raw)
	if not chapter is Dictionary or chapter.get("base_manifest") != HANDOFF_MANIFEST \
			or not chapter.get("tray_mark") is Dictionary or not chapter.tray_mark.get("walk_followups") is Dictionary:
		return {"ok": false, "errors": ["匾脚旧印的篇章资料无效。"]}
	var loaded := super.load_pack(HANDOFF_MANIFEST)
	if not loaded.ok:
		return loaded
	var pack: Dictionary = loaded.pack
	var people: Dictionary = pack.walks.scenes.shanxia_town.interactions
	for id: String in chapter.tray_mark.walk_followups:
		var actions: Variant = chapter.tray_mark.walk_followups[id]
		if not people.has(id) or not actions is Array:
			return {"ok": false, "errors": ["匾脚旧印缺少街坊入口。"]}
		people[id]["followup_actions"] = actions + people[id].get("followup_actions", [])
	pack["tray_mark"] = chapter.tray_mark
	return _add_chapter(loaded, chapter, raw, manifest_path)
