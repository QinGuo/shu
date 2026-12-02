extends "res://addons/cultivation_mode/tray_mark_pack_loader.gd"

const PARTNER_MANIFEST := "res://games/shu_partner_opening/game.json"


func load_pack(manifest_path: String) -> Dictionary:
	if manifest_path != PARTNER_MANIFEST:
		return super.load_pack(manifest_path)
	var raw := FileAccess.get_file_as_string(manifest_path)
	var chapter: Variant = JSON.parse_string(raw)
	if not chapter is Dictionary or chapter.get("base_manifest") != TRAY_MARK_MANIFEST:
		return {"ok": false, "errors": ["同门先手的篇章资料无效。"]}
	var lines: Variant = chapter.get("partner_opening")
	if not lines is Dictionary or not lines.has_all(["root", "stride"]) \
			or not lines.values().all(func(line): return line is String and not line.is_empty()):
		return {"ok": false, "errors": ["同门先手缺少定桩与活步的开场。"]}
	var loaded := super.load_pack(TRAY_MARK_MANIFEST)
	if loaded.ok:
		loaded.pack["partner_opening"] = lines
	return _add_chapter(loaded, chapter, raw, manifest_path)
