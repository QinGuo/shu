extends "res://scripts/chapter1/wuxia_scenic_battle_stage.gd"
class_name WentianBossHd2dStage

## Climax Blender 5.3 3D HD-2D Stage for `问天剑坛 · 守坛剑灵玄霄 / 苍玄剑主`:
##   - Uses Blender 5.3 `stage_wentian_altar.glb` (stepped concentric circular altar,
##     8 giant slanted ancient bronze/granite relic blades, inlaid Taiji sword-rune medallion,
##     corner ember braziers, drifting cloud sea)
##   - Preserves 2 Interactive Rune Pillars (`共鸣剑石`), Boss Xuanxiao/Cangyuan sprites,
##     Phase 2 Golden Sword-Qi Shield Ring, Charge Warning Ring & `问天归真剑` showcase!

const TEX_XUANXIAO := preload("res://assets/art/chapter1_cast/boss_xuanxiao.webp")
const TEX_XUANXIAO_NORM := preload("res://assets/art/chapter1_cast/boss_xuanxiao_normal.webp")
const TEX_CANGYUAN := preload("res://assets/art/chapter1_cast/boss_cangyuan.webp")
const TEX_CANGYUAN_NORM := preload("res://assets/art/chapter1_cast/boss_cangyuan_normal.webp")
const TEX_WENTIAN_GUARD := preload("res://assets/art/chapter1_cast/enemy_wentian_guardian.webp")
const TEX_WENTIAN_GUARD_NORM := preload("res://assets/art/chapter1_cast/enemy_wentian_guardian_normal.webp")

var _monolith_nodes: Dictionary = {}
var _boss_shield_ring: MeshInstance3D
var _boss_charge_ring: MeshInstance3D
var _sanctum_time: float = 0.0
var _banner_panel: PanelContainer
var _banner_label: Label
var _banner_timer: float = 0.0
var _before_awakening := ""


func _default_scenic_stage_id() -> String:
	return "stage_wentian_altar"


func _ready() -> void:
	super._ready()
	_build_wentian_sanctum_mechanisms()
	_build_sanctum_banner_ui()
	_connect_boss_signals()


func _build_sanctum_banner_ui() -> void:
	_banner_panel = PanelContainer.new()
	_banner_panel.name = "WentianSanctumBanner"
	_banner_panel.visible = false
	_banner_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_panel.anchor_left = 0.5
	_banner_panel.anchor_right = 0.5
	_banner_panel.offset_left = -260.0
	_banner_panel.offset_right = 260.0
	_banner_panel.offset_top = 14.0
	_banner_panel.offset_bottom = 52.0
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.14, 0.09, 0.06, 0.90)
	box.border_color = Color("#ffd56b")
	box.set_border_width_all(2)
	box.set_corner_radius_all(6)
	box.set_content_margin_all(6)
	_banner_panel.add_theme_stylebox_override("panel", box)
	_banner_label = Label.new()
	_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_label.add_theme_font_size_override("font_size", 20)
	_banner_label.add_theme_color_override("font_color", Color("#fff2c6"))
	_banner_panel.add_child(_banner_label)
	add_child(_banner_panel)


func _connect_boss_signals() -> void:
	if _battle == null:
		return
	if _battle.has_signal("boss_phase_awakened"):
		_battle.connect("boss_phase_awakened", _on_boss_phase_awakened)
	if _battle.has_signal("boss_charging_started"):
		_battle.connect("boss_charging_started", _on_boss_charging_started)
	if _battle.has_signal("mechanism_triggered"):
		_battle.connect("mechanism_triggered", _on_mechanism_triggered)
	if _battle.has_signal("wentian_snapshot_restored"):
		_battle.connect("wentian_snapshot_restored", _on_snapshot_restored)


func _standee_spec_for(index: int) -> Dictionary:
	var unit: Dictionary = _battle.units[index]
	var uid := str(unit.get("id", ""))
	if uid == "ch2_cangyuan_boss":
		return {
			"idle_tex": TEX_CANGYUAN,
			"idle_normal_tex": TEX_CANGYUAN_NORM,
			"weapon_style": "blade",
			"ink_contrast": 1.14,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_BOSSES, TEX_POSES_BOSSES_NORM, 1),
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.96,
		}
	if uid == "boss_xuanxiao":
		return {
			"idle_tex": TEX_XUANXIAO,
			"idle_normal_tex": TEX_XUANXIAO_NORM,
			"weapon_style": "blade",
			"ink_contrast": 1.14,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_BOSSES, TEX_POSES_BOSSES_NORM, 0),
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.94,
		}
	if uid == "sword_phantom":
		return {
			"idle_tex": TEX_WENTIAN_GUARD,
			"idle_normal_tex": TEX_WENTIAN_GUARD_NORM,
			"weapon_style": "sword",
			"ink_contrast": 1.10,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(TEX_POSES_RIVALS, TEX_POSES_RIVALS_NORM, 2),
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.68,
		}
	return super._standee_spec_for(index)


func play_showcase_move(move_id: String, reset_first := true) -> void:
	if move_id == "wentian_sever_illusion":
		super.play_showcase_move("nine_heavens_thunder", reset_first)
		if _vfx != null and _figures.size() > 2:
			var bp := (_figures[2] as Node3D).position + Vector3(0.0, 0.9, 0.0)
			_vfx.spawn_3d_slash_arc(bp, 1.0, Color("#ffe484"), -35.0, 1.65, 0.95, 0.30)
			_vfx.spawn_3d_slash_arc(bp, 1.0, Color("#7ef4ff"), 35.0, 1.55, 0.85, 0.28)
		_show_sanctum_banner("问天归真剑 · 万载剑意贯霄破罡！")
		return
	super.play_showcase_move(move_id, reset_first)


func _build_wentian_sanctum_mechanisms() -> void:
	if _world == null or _realism == null:
		return
	var mats := _realism.get_shared_materials()
	var sanctum := Node3D.new()
	sanctum.name = "WentianSanctumMonoliths"
	_world.add_child(sanctum)

	# Interactive Arena Sword-Monoliths (`共鸣剑石` at `mechanisms` cells `[2, 1]` and `[3, 3]`)
	_monolith_nodes.clear()
	var mech_list: Array = _battle.get("mechanisms") if _battle.get("mechanisms") != null else []
	for m: Dictionary in mech_list:
		var cell: Vector2i = m["cell"]
		var wp := _world_position(cell)
		var m_root := Node3D.new()
		m_root.name = "RuneMonolith_%d_%d" % [cell.x, cell.y]
		m_root.position = wp + Vector3(0.0, 0.0, -0.26)
		sanctum.add_child(m_root)

		var plinth := MeshInstance3D.new()
		var pl_mesh := CylinderMesh.new()
		pl_mesh.top_radius = 0.20
		pl_mesh.bottom_radius = 0.25
		pl_mesh.height = 0.18
		pl_mesh.radial_segments = 8
		plinth.mesh = pl_mesh
		plinth.material_override = mats["granite"]
		plinth.position = Vector3(0.0, 0.09, 0.0)
		m_root.add_child(plinth)

		var pillar_m := CylinderMesh.new()
		pillar_m.top_radius = 0.11
		pillar_m.bottom_radius = 0.16
		pillar_m.height = 1.12
		pillar_m.radial_segments = 6
		var p_inst := MeshInstance3D.new()
		p_inst.mesh = pillar_m
		p_inst.material_override = mats["granite"]
		p_inst.position = Vector3(0.0, 0.68, 0.0)
		m_root.add_child(p_inst)

		var cap_m := CylinderMesh.new()
		cap_m.top_radius = 0.01
		cap_m.bottom_radius = 0.12
		cap_m.height = 0.26
		cap_m.radial_segments = 6
		var c_inst := MeshInstance3D.new()
		c_inst.mesh = cap_m
		c_inst.material_override = mats["gilt"]
		c_inst.position = Vector3(0.0, 1.36, 0.0)
		m_root.add_child(c_inst)

		var rune_mat := StandardMaterial3D.new()
		rune_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rune_mat.albedo_color = Color(0.42, 0.94, 0.98, 0.85)
		rune_mat.emission_enabled = true
		rune_mat.emission = Color("#5ef2ff")
		rune_mat.emission_energy_multiplier = 1.65

		var torus := TorusMesh.new()
		torus.inner_radius = 0.28
		torus.outer_radius = 0.34
		var ring := MeshInstance3D.new()
		ring.mesh = torus
		ring.material_override = rune_mat
		ring.position = Vector3(0.0, 0.72, 0.0)
		ring.scale = Vector3(1.0, 0.25, 1.0)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m_root.add_child(ring)

		var omni := OmniLight3D.new()
		omni.light_color = Color("#5ef2ff")
		omni.light_energy = 0.95
		omni.omni_range = 2.6
		omni.position = Vector3(0.0, 0.85, 0.0)
		m_root.add_child(omni)

		_monolith_nodes[cell] = {"root": m_root, "ring": ring, "mat": rune_mat, "light": omni, "activated": false}

	# Boss Golden Sword-Shield & Crimson Charge-Up Rings
	if _figures.size() > 2:
		var boss_fig := _figures[2] as Node3D
		var sh_mat := StandardMaterial3D.new()
		sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sh_mat.albedo_color = Color(1.0, 0.84, 0.36, 0.72)
		sh_mat.emission_enabled = true
		sh_mat.emission = Color("#ffd56b")
		sh_mat.emission_energy_multiplier = 1.8
		var sh_torus := TorusMesh.new()
		sh_torus.inner_radius = 0.48
		sh_torus.outer_radius = 0.56
		_boss_shield_ring = MeshInstance3D.new()
		_boss_shield_ring.name = "BossSwordShieldRing"
		_boss_shield_ring.mesh = sh_torus
		_boss_shield_ring.material_override = sh_mat
		_boss_shield_ring.position = Vector3(0.0, 0.78, 0.0)
		_boss_shield_ring.scale = Vector3(1.0, 0.25, 1.0)
		_boss_shield_ring.visible = false
		_boss_shield_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		boss_fig.add_child(_boss_shield_ring)

		var ch_mat := StandardMaterial3D.new()
		ch_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ch_mat.albedo_color = Color(1.0, 0.26, 0.22, 0.78)
		ch_mat.emission_enabled = true
		ch_mat.emission = Color("#ff3b30")
		ch_mat.emission_energy_multiplier = 2.1
		var ch_torus := TorusMesh.new()
		ch_torus.inner_radius = 0.56
		ch_torus.outer_radius = 0.66
		_boss_charge_ring = MeshInstance3D.new()
		_boss_charge_ring.name = "BossChargeWarningRing"
		_boss_charge_ring.mesh = ch_torus
		_boss_charge_ring.material_override = ch_mat
		_boss_charge_ring.position = Vector3(0.0, 0.05, 0.0)
		_boss_charge_ring.scale = Vector3(1.0, 0.20, 1.0)
		_boss_charge_ring.visible = false
		_boss_charge_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		boss_fig.add_child(_boss_charge_ring)


func _process(delta: float) -> void:
	super._process(delta)
	_sanctum_time += delta
	if _banner_timer > 0.0:
		_banner_timer = maxf(0.0, _banner_timer - delta)
		if is_instance_valid(_banner_panel):
			_banner_panel.modulate.a = clampf(_banner_timer * 1.4, 0.0, 1.0)
			if _banner_timer <= 0.0:
				_banner_panel.visible = false

	for cell_v: Variant in _monolith_nodes:
		var info: Dictionary = _monolith_nodes[cell_v]
		var ring := info["ring"] as MeshInstance3D
		if is_instance_valid(ring):
			ring.rotation.y = _sanctum_time * 1.8
			ring.position.y = 0.72 + sin(_sanctum_time * 2.4) * 0.06

	if _battle != null and _battle.units.size() > 2:
		var bu: Dictionary = _battle.units[2] if _review_frame.is_empty() else _review_frame.units[2]
		var alive := int(bu.get("hp", 0)) > 0
		if is_instance_valid(_boss_shield_ring):
			_boss_shield_ring.visible = alive and int(bu.get("sword_shield", 0)) > 0
			_boss_shield_ring.rotation.y = -_sanctum_time * 2.6
			_boss_shield_ring.rotation.z = sin(_sanctum_time * 1.9) * 0.18
		if is_instance_valid(_boss_charge_ring):
			_boss_charge_ring.visible = alive and bool(bu.get("charging", false))
			var sc := 1.0 + 0.10 * sin(_sanctum_time * 7.5)
			_boss_charge_ring.scale = Vector3(sc, 0.20, sc)


func _on_boss_phase_awakened(_phase_num: int, _title: String) -> void:
	if _realism != null:
		_before_awakening = _realism.current_weather_preset()
	set_courtyard_weather("sunset_glow")
	var is_cangyuan := _battle != null and _battle.units.size() > 2 and str(_battle.units[2].get("id", "")) == "ch2_cangyuan_boss"
	if _figures.size() > 2 and _vfx != null:
		var bp := (_figures[2] as Node3D).position + Vector3(0.0, 0.9, 0.0)
		_vfx.spawn_impact_flash_and_sparks_3d(bp, Vector3.UP, Color("#ffd56b"), 1.35, true)
		_vfx.spawn_3d_slash_arc(bp, 1.0, Color("#ffb84d"), 0.0, 1.75, 0.95, 0.32)
		_vfx.spawn_qi_shockwave_ring((_figures[2] as Node3D).position, Color("#7ef4ff") if is_cangyuan else Color("#ffd56b"), 2.2, 0.45)
		_vfx.spawn_sky_pillar((_figures[2] as Node3D).position, Color("#7ef4ff") if is_cangyuan else Color("#ffb84d"), true, 0.55)
	if is_cangyuan:
		_show_sanctum_banner("【苍玄剑灵觉醒】「以青松剑骨接我古坛万剑！」")
	else:
		_show_sanctum_banner("【玄霄剑罡觉醒】「既见归茶剑纹，且接我问天一剑！」")


func _on_boss_charging_started(skill_label: String) -> void:
	_show_sanctum_banner("【玄霄蓄势】" + skill_label)


func _on_snapshot_restored() -> void:
	for cell: Vector2i in _monolith_nodes:
		_set_stone_lit(cell, cell in _battle.get("activated_cells"))
	if int(_battle.get("boss_phase")) == 1 and not _before_awakening.is_empty():
		set_courtyard_weather(_before_awakening)
		_before_awakening = ""
	_banner_timer = 0.0
	_banner_panel.hide()


func _set_stone_lit(cell: Vector2i, lit: bool) -> void:
	if not _monolith_nodes.has(cell):
		return
	var info: Dictionary = _monolith_nodes[cell]
	info.activated = lit
	var mat := info.mat as StandardMaterial3D
	var omni := info.light as OmniLight3D
	mat.albedo_color = Color(1.0, 0.86, 0.38, 0.92) if lit else Color(0.42, 0.94, 0.98, 0.85)
	mat.emission = Color("#ffe074") if lit else Color("#5ef2ff")
	omni.light_color = Color("#ffd56b") if lit else Color("#5ef2ff")
	omni.light_energy = 1.45 if lit else 0.95


func _on_mechanism_triggered(cell: Vector2i, label: String) -> void:
	_set_stone_lit(cell, true)
	if _figures.size() > 2 and _vfx != null:
		var bp := (_figures[2] as Node3D).position + Vector3(0.0, 0.95, 0.0)
		_vfx.spawn_impact_flash_and_sparks_3d(bp, Vector3.DOWN, Color("#ffe074"), 1.4, true)
	if _battle.units[2].get("id") == "boss_xuanxiao":
		_show_sanctum_banner("%s · 破罡，全队气血最多 +3" % label)
	else:
		_show_sanctum_banner("%s · 剑石共鸣" % label)


func _show_sanctum_banner(txt: String) -> void:
	# The manual altar already reports the new phase / remaining stones in its HUD.
	if _battle != null and bool(_battle.get("sanctum_active")):
		return
	_banner_timer = 3.2
	if is_instance_valid(_banner_panel) and is_instance_valid(_banner_label):
		_banner_label.text = txt
		_banner_panel.modulate.a = 1.0
		_banner_panel.visible = true
