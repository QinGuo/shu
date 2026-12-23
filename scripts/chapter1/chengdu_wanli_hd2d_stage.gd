extends "res://scripts/chapter1/wuxia_scenic_battle_stage.gd"
class_name ChengduWanliHd2dStage

## Bespoke Blender 5.3 3D HD-2D Tactical Stage for `万里桥头 · 夜雨护船` (Chengdu):
##   - Uses Blender 5.3 `stage_chengdu_wanli.glb` (carved granite Wanli Bridge & balustrades,
##     Jinjiang river water shader, moored wooden riverboat with curved awning, riverside teahouse)
##   - Keeps Fire Artificer charge warning ring & live break-charge combat banner!

var _wanli_time: float = 0.0
var _artificer_charge_ring: MeshInstance3D
var _banner_panel: PanelContainer
var _banner_label: Label
var _banner_timer: float = 0.0


func _default_scenic_stage_id() -> String:
	return "stage_chengdu_wanli"


func _ready() -> void:
	super._ready()
	if _world != null and _world.get_node_or_null("WanliBridgeScenery") == null:
		var marker := Node3D.new()
		marker.name = "WanliBridgeScenery"
		_world.add_child(marker)
	_setup_artificer_charge_ring()
	_build_banner()
	if _battle != null:
		if _battle.has_signal("unit_charging_started"):
			_battle.connect("unit_charging_started", func(_idx: int, lbl: String) -> void:
				_show_banner("【火器机关师蓄势】%s —— 请用破招剑式或背袭打断！" % lbl)
			)
		if _battle.has_signal("unit_charge_broken"):
			_battle.connect("unit_charge_broken", func(_idx: int) -> void:
				_show_banner("【破招断势】成功斩断机关师火雷引信！")
			)
	_show_banner("万里桥头 · 夜雨护船 —— 留神锦江弓手冷箭与火器蓄势！")


func _setup_artificer_charge_ring() -> void:
	if _figures.size() > 3:
		var ch_mat := StandardMaterial3D.new()
		ch_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ch_mat.albedo_color = Color(1.0, 0.34, 0.22, 0.80)
		ch_mat.emission_enabled = true
		ch_mat.emission = Color("#ff4c2e")
		ch_mat.emission_energy_multiplier = 2.0
		var ch_torus := TorusMesh.new()
		ch_torus.inner_radius = 0.50
		ch_torus.outer_radius = 0.60
		_artificer_charge_ring = MeshInstance3D.new()
		_artificer_charge_ring.mesh = ch_torus
		_artificer_charge_ring.material_override = ch_mat
		_artificer_charge_ring.position = Vector3(0.0, 0.06, 0.0)
		_artificer_charge_ring.scale = Vector3(1.0, 0.20, 1.0)
		_artificer_charge_ring.visible = false
		_artificer_charge_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		(_figures[3] as Node3D).add_child(_artificer_charge_ring)


func _build_banner() -> void:
	_banner_panel = PanelContainer.new()
	_banner_panel.name = "WanliCityBanner"
	_banner_panel.visible = false
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.anchor_left = 0.5
	_banner_panel.anchor_right = 0.5
	_banner_panel.offset_left = -280.0
	_banner_panel.offset_right = 280.0
	_banner_panel.offset_top = 14.0
	_banner_panel.offset_bottom = 50.0
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.16, 0.11, 0.08, 0.90)
	box.border_color = Color("#ff9d5c")
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.set_content_margin_all(6)
	_banner_panel.add_theme_stylebox_override("panel", box)
	_banner_label = Label.new()
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.add_theme_font_size_override("font_size", 18)
	_banner_label.add_theme_color_override("font_color", Color("#fff2dc"))
	_banner_panel.add_child(_banner_label)
	add_child(_banner_panel)


func _show_banner(txt: String) -> void:
	_banner_timer = 3.2
	if is_instance_valid(_banner_panel) and is_instance_valid(_banner_label):
		_banner_label.text = txt
		_banner_panel.modulate.a = 1.0
		_banner_panel.visible = true


func on_unit_charge_broken(_idx: int) -> void:
	_show_banner("【破招断势】成功斩断机关师火雷引信！")


func _process(delta: float) -> void:
	super._process(delta)
	_wanli_time += delta
	if is_instance_valid(_artificer_charge_ring) and _battle != null and _battle.units.size() > 3:
		var au: Dictionary = _battle.units[3]
		_artificer_charge_ring.visible = int(au.get("hp", 0)) > 0 and bool(au.get("charging", false))
		var sc := 1.0 + 0.12 * sin(_wanli_time * 7.2)
		_artificer_charge_ring.scale = Vector3(sc, 0.20, sc)
	if _banner_timer > 0.0:
		_banner_timer = maxf(0.0, _banner_timer - delta)
		if is_instance_valid(_banner_panel):
			_banner_panel.modulate.a = clampf(_banner_timer * 1.4, 0.0, 1.0)
			if _banner_timer <= 0.0:
				_banner_panel.visible = false
