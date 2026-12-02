extends "res://addons/cultivation_mode/street_hours_walker.gd"

const RiverTag := preload("res://addons/cultivation_mode/river_tag_session.gd")


func add_residents(pack: Dictionary, heights: Dictionary) -> void:
	super.add_residents(pack, heights)
	var runner := {}
	var keeper := {}
	for target: Dictionary in _targets:
		if target.id == "zhou_xiaoman":
			runner = target
		elif target.id == "he_shouchuan":
			keeper = target
	if not runner.is_empty() and not keeper.is_empty():
		var above: Rect2 = runner.nameplate
		var below: Rect2 = keeper.nameplate
		if above.intersects(below):
			above.position.y = below.position.y - above.size.y - 6.0
			runner.nameplate = above


func _shop_captions(pack: Dictionary, state: Dictionary) -> Dictionary:
	var run := session as RiverTag
	var captions := super._shop_captions(pack, state)
	match run.tag_stage():
		"offer":
			captions["tea_seller"] = "拾到木签"
		"carried":
			captions["he_shouchuan"] = "可代收"
			captions["zhou_xiaoman"] = "等木签" if run.tag_counter_open(int(state.slot)) else "暂停点货"
		"returned":
			captions["tea_seller"] = "小满捎话"
			captions["zhou_xiaoman"] = "已收回"
		"inn":
			captions["tea_seller"] = "已托行栈"
			captions["he_shouchuan"] = "代收木签"
	return captions
