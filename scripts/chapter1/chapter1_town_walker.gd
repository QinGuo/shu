extends "res://addons/cultivation_mode/tray_mark_walker.gd"

const Chapter1Session := preload("res://scripts/chapter1/chapter1_session.gd")


func _shop_captions(pack: Dictionary, state: Dictionary) -> Dictionary:
	var captions := super._shop_captions(pack, state)
	var ch1 := session as Chapter1Session
	if ch1 == null:
		return captions
	var flags: Dictionary = state.get("flags", {})
	if bool(flags.get("ferry_case_resolved", false)):
		captions["he_shouchuan"] = "旧单已清"
		return captions
	if bool(flags.get("ferry_case_missed", false)):
		captions["he_shouchuan"] = "已过午时封单"
		return captions
	if bool(flags.get("ferry_case_opened", false)):
		if ch1.ferry_window_missed():
			captions["he_shouchuan"] = "已过封单"
		else:
			captions["he_shouchuan"] = "待回话" if ch1.ferry_clues_count() > 0 else "渡口旧单"
			if not bool(flags.get("ferry_clue_receipt", false)):
				captions["zhou_xiaoman"] = "看回执"
			if not bool(flags.get("ferry_clue_book", false)):
				captions["liu_zhiheng"] = "核笔迹"
			if not bool(flags.get("ferry_clue_herbs", false)):
				captions["luo_songnian"] = "验药材"
	elif ch1.ferry_window_open():
		captions["he_shouchuan"] = "渡口旧单"
	return captions
