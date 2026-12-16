extends "res://scripts/chapter1/wuxia_scenic_battle_stage.gd"
class_name HangzhouWestLakeHd2dStage

## Bespoke Blender 5.3 3D HD-2D Tactical Stage for `断桥烟柳 · 西湖试剑` (Hangzhou):
##   - Uses Blender 5.3 `stage_hangzhou_westlake.glb` (Hanbaiyu white-marble Broken Bridge
##     balustrades, animated jade West Lake water, 3D lotus pads & pink blossoms, lakeside
##     octagonal pavilion, weeping willows & distant 5-tier Leifeng Pagoda silhouette).

var _banner_panel: PanelContainer
var _banner_label: Label
var _banner_timer: float = 0.0


func _default_scenic_stage_id() -> String:
	return "stage_hangzhou_westlake"


func _ready() -> void:
	super._ready()
	if _world != null and _world.get_node_or_null("WestLakeBridgeScenery") == null:
		var marker := Node3D.new()
		marker.name = "WestLakeBridgeScenery"
		_world.add_child(marker)
	_build_banner()
	_show_banner("断桥烟柳 · 西湖试剑 —— 留神江南快剑绕背，巧用地形卡位破招！")


func _build_banner() -> void:
	_banner_panel = PanelContainer.new()
	_banner_panel.name = "WestLakeCityBanner"
	_banner_panel.visible = false
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.anchor_left = 0.5
	_banner_panel.anchor_right = 0.5
	_banner_panel.offset_left = -280.0
	_banner_panel.offset_right = 280.0
	_banner_panel.offset_top = 14.0
	_banner_panel.offset_bottom = 50.0
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.08, 0.14, 0.16, 0.90)
	box.border_color = Color("#7ce8d0")
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.set_content_margin_all(6)
	_banner_panel.add_theme_stylebox_override("panel", box)
	_banner_label = Label.new()
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.add_theme_font_size_override("font_size", 16)
	_banner_label.add_theme_color_override("font_color", Color("#e6fff9"))
	_banner_panel.add_child(_banner_label)
	add_child(_banner_panel)


func _show_banner(txt: String) -> void:
	_banner_timer = 3.2
	if is_instance_valid(_banner_panel) and is_instance_valid(_banner_label):
		_banner_label.text = txt
		_banner_panel.modulate.a = 1.0
		_banner_panel.visible = true


func _process(delta: float) -> void:
	super._process(delta)
	if _banner_timer > 0.0:
		_banner_timer = maxf(0.0, _banner_timer - delta)
		if is_instance_valid(_banner_panel):
			_banner_panel.modulate.a = clampf(_banner_timer * 1.4, 0.0, 1.0)
			if _banner_timer <= 0.0:
				_banner_panel.visible = false
