extends "res://addons/cultivation_mode/river_tag_walker.gd"


func _shop_captions(pack: Dictionary, state: Dictionary) -> Dictionary:
	var captions := super._shop_captions(pack, state)
	match session.mark_progress():
		"offer", "board", "ask_ahe", "decision":
			captions["luo_songnian"] = "旧匾待认"
		"held":
			captions["luo_songnian"] = "留匾待认"
		"explained":
			captions["su_ahe"] = "旧匾已归"
	return captions
