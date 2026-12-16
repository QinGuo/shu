extends "res://addons/cultivation_mode/shu_hupao_mode_view.gd"

const JIUXI_LAYOUT := "res://assets/data/hangzhou-jiuxi-layout.json"
const JIUXI_TYPEFACE := preload("res://assets/fonts/ShuJiuxiSerif.ttf")
const JiuxiWalker := preload("res://addons/cultivation_mode/shu_jiuxi_walker.gd")
const JiuxiWater := preload("res://addons/cultivation_mode/shu_jiuxi_water.gd")


func _layout_path() -> String:
	return JIUXI_LAYOUT


func _typeface() -> Font:
	return JIUXI_TYPEFACE


func _journal_actions() -> Array:
	return ["jiuxi_tea", "jiuxi_bridge", "jiuxi_stone", "jiuxi_current"]


func _walk_hint() -> String:
	return "点石路，或用方向键行走。沿茶坡走向瀑布，走近后可点名牌。"


func _create_route_walker() -> Control:
	return JiuxiWalker.new()


func _install_landmark_details(walker: Control, _flags: Dictionary) -> void:
	JiuxiWater.new().install(walker, _route.water, _snapshot())
