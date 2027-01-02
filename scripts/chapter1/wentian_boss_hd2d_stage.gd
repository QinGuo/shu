extends "res://scripts/chapter1/wuxia_scenic_battle_stage.gd"
class_name WentianBossHd2dStage

## Climax Blender 5.3 3D HD-2D Stage for `问天剑坛 · 守坛剑灵玄霄 / 苍玄剑主`:
##   - Uses Blender 5.3 `stage_wentian_altar.glb` (stepped concentric circular altar,
##     8 giant slanted ancient bronze/granite relic blades, inlaid Taiji sword-rune medallion,
##     corner ember braziers, drifting cloud sea)
##   - Preserves 2 Interactive Rune Pillars (`共鸣剑石`), Boss Xuanxiao/Cangyuan sprites,
##     Phase 2 Golden Sword-Qi Shield Ring, Charge Warning Ring & `问天归真剑` showcase!

var _monolith_nodes: Dictionary = {}
var _boss_shield_ring: MeshInstance3D
var _boss_shield_outer_ring: MeshInstance3D
var _boss_charge_ring: MeshInstance3D
var _boss_charge_sigil: MeshInstance3D
var _sanctum_time: float = 0.0
static var _rune_ground_shader: Shader
static var _monolith_ring_shader: Shader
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
			"idle_tex": _cast_tex("boss_cangyuan.webp"),
			"idle_normal_tex": _cast_tex("boss_cangyuan_normal.webp"),
			"weapon_style": "blade",
			"ink_contrast": 1.14,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(_cast_tex("hd2d_poses_bosses.webp"), _cast_tex("hd2d_poses_bosses_normal.webp"), 1),
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.96,
		}
	if uid == "boss_xuanxiao":
		return {
			"idle_tex": _cast_tex("boss_xuanxiao.webp"),
			"idle_normal_tex": _cast_tex("boss_xuanxiao_normal.webp"),
			"weapon_style": "blade",
			"ink_contrast": 1.14,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(_cast_tex("hd2d_poses_bosses.webp"), _cast_tex("hd2d_poses_bosses_normal.webp"), 0),
			"natural_facing": -1.0,
			"initial_facing": -1.0,
			"height": 1.94,
		}
	if uid == "sword_phantom":
		return {
			"idle_tex": _cast_tex("enemy_wentian_guardian.webp"),
			"idle_normal_tex": _cast_tex("enemy_wentian_guardian_normal.webp"),
			"weapon_style": "sword",
			"ink_contrast": 1.10,
			"tint": Color.WHITE,
			"attack_poses": _make_7pose_row(_cast_tex("hd2d_poses_rivals.webp"), _cast_tex("hd2d_poses_rivals_normal.webp"), 2),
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
			if _vfx.has_method("spawn_xuan_ink_bloom"):
				_vfx.call("spawn_xuan_ink_bloom", (_figures[2] as Node3D).position, Color("#ffd56b"), 2.15, 0.65, 8)
		_show_sanctum_banner("问天归真剑 · 万载剑意贯霄破罡！")
		return
	super.play_showcase_move(move_id, reset_first)


static func _ensure_sanctum_shaders() -> void:
	if _rune_ground_shader == null:
		_rune_ground_shader = Shader.new()
		_rune_ground_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 rune_col : source_color = vec4(0.32, 0.92, 0.98, 1.0);
uniform float pulse : hint_range(0.0, 1.0) = 0.5;
uniform float lit_mode : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 p = (UV - vec2(0.5)) * 2.0;
	float r = length(p);
	if (r > 1.0) { discard; }
	float ang = atan(p.y, p.x);
	float contact = exp(-r * r * 6.5) * 0.58;
	float outer_ring = smoothstep(0.048, 0.0, abs(r - 0.82)) * 0.72;
	float inner_ring = smoothstep(0.032, 0.0, abs(r - 0.54)) * 0.58;
	float trigrams = smoothstep(0.055, 0.0, abs(r - 0.68)) * step(0.18, sin(ang * 8.0 + TIME * mix(0.6, 1.6, lit_mode))) * 0.65;
	float ink_pool = exp(-r * 2.8) * 0.34;
	float mask = clamp(contact + outer_ring + inner_ring + trigrams, 0.0, 1.0);
	float glow_k = clamp(outer_ring + inner_ring + trigrams, 0.0, 1.0) * (0.68 + 0.32 * pulse);
	vec3 ink_base = vec3(0.06, 0.08, 0.11);
	vec3 col = mix(ink_base, rune_col.rgb * 1.18, glow_k);
	col = mix(col, vec3(1.0, 0.98, 0.92), smoothstep(0.75, 0.98, trigrams + outer_ring) * 0.55);
	float a = clamp(max(ink_pool, mask * 0.78), 0.0, 0.82);
	if (a < 0.015) { discard; }
	ALBEDO = col;
	ALPHA = a;
}
"""
	if _monolith_ring_shader == null:
		_monolith_ring_shader = Shader.new()
		_monolith_ring_shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_mix;
uniform vec4 band_col : source_color = vec4(0.38, 0.94, 1.0, 1.0);
uniform float speed = 1.6;
void fragment() {
	float dash = smoothstep(0.15, 0.55, sin(UV.x * 37.699 + TIME * speed)) * 0.75 + 0.25;
	float edge = sin(UV.y * 3.14159265);
	float a = clamp(edge * dash * 0.88, 0.0, 0.92);
	if (a < 0.02) { discard; }
	ALBEDO = mix(band_col.rgb, vec3(1.0, 0.99, 0.94), pow(edge, 2.2) * 0.65);
	ALPHA = a;
}
"""


func _build_wentian_sanctum_mechanisms() -> void:
	if _world == null or _realism == null:
		return
	_ensure_sanctum_shaders()
	var mats := _realism.get_shared_materials()
	var sanctum := Node3D.new()
	sanctum.name = "WentianSanctumMonoliths"
	_world.add_child(sanctum)

	# Rich weathered bronze-stone material so monoliths match the Song-ink painted altar instead of plastic gray cones
	var stele_mat := StandardMaterial3D.new()
	stele_mat.albedo_color = Color("#4d5558")
	stele_mat.roughness = 0.78
	stele_mat.metallic = 0.14
	var bronze_trim_mat := StandardMaterial3D.new()
	bronze_trim_mat.albedo_color = Color("#b89552")
	bronze_trim_mat.roughness = 0.36
	bronze_trim_mat.metallic = 0.72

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

		# Grounded ink-pool + etched compass rune seal anchoring the stele directly onto the painted altar stone
		var g_mat := ShaderMaterial.new()
		g_mat.shader = _rune_ground_shader
		g_mat.render_priority = -1
		g_mat.set_shader_parameter("rune_col", Color("#5ef2ff"))
		g_mat.set_shader_parameter("pulse", 0.5)
		g_mat.set_shader_parameter("lit_mode", 0.0)
		var g_plane := PlaneMesh.new()
		g_plane.size = Vector2(1.18, 1.18)
		var g_decal := MeshInstance3D.new()
		g_decal.mesh = g_plane
		g_decal.material_override = g_mat
		g_decal.position = Vector3(0.0, 0.024, 0.0)
		g_decal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m_root.add_child(g_decal)

		# Two-stepped carved octagonal granite plinth + bronze rim collar
		var plinth_base := MeshInstance3D.new()
		var pb_mesh := CylinderMesh.new()
		pb_mesh.top_radius = 0.25
		pb_mesh.bottom_radius = 0.30
		pb_mesh.height = 0.11
		pb_mesh.radial_segments = 8
		plinth_base.mesh = pb_mesh
		plinth_base.material_override = mats["granite"]
		plinth_base.position = Vector3(0.0, 0.055, 0.0)
		m_root.add_child(plinth_base)

		var plinth := MeshInstance3D.new()
		var pl_mesh := CylinderMesh.new()
		pl_mesh.top_radius = 0.19
		pl_mesh.bottom_radius = 0.23
		pl_mesh.height = 0.12
		pl_mesh.radial_segments = 8
		plinth.mesh = pl_mesh
		plinth.material_override = stele_mat
		plinth.position = Vector3(0.0, 0.17, 0.0)
		m_root.add_child(plinth)

		var collar_low := MeshInstance3D.new()
		var cl_mesh := CylinderMesh.new()
		cl_mesh.top_radius = 0.198
		cl_mesh.bottom_radius = 0.205
		cl_mesh.height = 0.045
		cl_mesh.radial_segments = 8
		collar_low.mesh = cl_mesh
		collar_low.material_override = bronze_trim_mat
		collar_low.position = Vector3(0.0, 0.24, 0.0)
		m_root.add_child(collar_low)

		# Flattened ancient sword-tablet stele body (carved obelisk instead of round pencil!)
		var stele_mesh := BoxMesh.new()
		stele_mesh.size = Vector3(0.24, 0.96, 0.15)
		var p_inst := MeshInstance3D.new()
		p_inst.mesh = stele_mesh
		p_inst.material_override = stele_mat
		p_inst.position = Vector3(0.0, 0.72, 0.0)
		m_root.add_child(p_inst)

		var rune_mat := StandardMaterial3D.new()
		rune_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		rune_mat.albedo_color = Color(0.42, 0.94, 0.98, 0.90)
		rune_mat.emission_enabled = true
		rune_mat.emission = Color("#5ef2ff")
		rune_mat.emission_energy_multiplier = 1.65

		# Incised glowing vertical rune core veins front & back
		var slit_mesh := BoxMesh.new()
		slit_mesh.size = Vector3(0.036, 0.68, 0.165)
		var slit_inst := MeshInstance3D.new()
		slit_inst.mesh = slit_mesh
		slit_inst.material_override = rune_mat
		slit_inst.position = Vector3(0.0, 0.72, 0.0)
		slit_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m_root.add_child(slit_inst)

		# Bronze shoulder belt + carved sword-tip crest finial
		var collar_top := MeshInstance3D.new()
		var ct_mesh := BoxMesh.new()
		ct_mesh.size = Vector3(0.28, 0.055, 0.19)
		collar_top.mesh = ct_mesh
		collar_top.material_override = bronze_trim_mat
		collar_top.position = Vector3(0.0, 1.20, 0.0)
		m_root.add_child(collar_top)

		var cap_m := CylinderMesh.new()
		cap_m.top_radius = 0.012
		cap_m.bottom_radius = 0.115
		cap_m.height = 0.28
		cap_m.radial_segments = 4
		var c_inst := MeshInstance3D.new()
		c_inst.mesh = cap_m
		c_inst.material_override = bronze_trim_mat
		c_inst.position = Vector3(0.0, 1.36, 0.0)
		c_inst.rotation.y = PI * 0.25
		c_inst.scale = Vector3(1.15, 1.0, 0.65)
		m_root.add_child(c_inst)

		# Dual counter-rotating inclined talismanic energy rings (dash-etched shader instead of solid white hoop!)
		var ring_shader_mat := ShaderMaterial.new()
		ring_shader_mat.shader = _monolith_ring_shader
		ring_shader_mat.set_shader_parameter("band_col", Color("#5ef2ff"))
		ring_shader_mat.set_shader_parameter("speed", 1.8)
		var torus := TorusMesh.new()
		torus.inner_radius = 0.30
		torus.outer_radius = 0.335
		var ring := MeshInstance3D.new()
		ring.mesh = torus
		ring.material_override = ring_shader_mat
		ring.position = Vector3(0.0, 0.78, 0.0)
		ring.rotation = Vector3(0.28, 0.0, 0.22)
		ring.scale = Vector3(1.0, 0.28, 1.0)
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m_root.add_child(ring)

		var torus_b := TorusMesh.new()
		torus_b.inner_radius = 0.37
		torus_b.outer_radius = 0.392
		var ring_b := MeshInstance3D.new()
		ring_b.mesh = torus_b
		ring_b.material_override = ring_shader_mat
		ring_b.position = Vector3(0.0, 0.84, 0.0)
		ring_b.rotation = Vector3(-0.34, 0.6, -0.24)
		ring_b.scale = Vector3(1.0, 0.22, 1.0)
		ring_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m_root.add_child(ring_b)

		var omni := OmniLight3D.new()
		omni.light_color = Color("#5ef2ff")
		omni.light_energy = 1.05
		omni.omni_range = 3.0
		omni.position = Vector3(0.0, 0.88, 0.12)
		m_root.add_child(omni)

		_monolith_nodes[cell] = {
			"root": m_root,
			"ring": ring,
			"ring_b": ring_b,
			"ring_mat": ring_shader_mat,
			"ground_mat": g_mat,
			"mat": rune_mat,
			"light": omni,
			"activated": false,
		}

	# Boss Dual-Layered Golden Sword-Shield & Crimson Charge-Up Sigil
	if _figures.size() > 2:
		var boss_fig := _figures[2] as Node3D
		var sh_mat := ShaderMaterial.new()
		sh_mat.shader = _monolith_ring_shader
		sh_mat.set_shader_parameter("band_col", Color("#ffd56b"))
		sh_mat.set_shader_parameter("speed", -2.4)
		var sh_torus := TorusMesh.new()
		sh_torus.inner_radius = 0.48
		sh_torus.outer_radius = 0.54
		_boss_shield_ring = MeshInstance3D.new()
		_boss_shield_ring.name = "BossSwordShieldRing"
		_boss_shield_ring.mesh = sh_torus
		_boss_shield_ring.material_override = sh_mat
		_boss_shield_ring.position = Vector3(0.0, 0.78, 0.0)
		_boss_shield_ring.scale = Vector3(1.0, 0.25, 1.0)
		_boss_shield_ring.visible = false
		_boss_shield_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		boss_fig.add_child(_boss_shield_ring)

		var sh_outer_t := TorusMesh.new()
		sh_outer_t.inner_radius = 0.62
		sh_outer_t.outer_radius = 0.655
		_boss_shield_outer_ring = MeshInstance3D.new()
		_boss_shield_outer_ring.name = "BossSwordShieldOuterRing"
		_boss_shield_outer_ring.mesh = sh_outer_t
		_boss_shield_outer_ring.material_override = sh_mat
		_boss_shield_outer_ring.position = Vector3(0.0, 0.90, 0.0)
		_boss_shield_outer_ring.rotation = Vector3(0.32, 0.0, -0.22)
		_boss_shield_outer_ring.scale = Vector3(1.0, 0.22, 1.0)
		_boss_shield_outer_ring.visible = false
		_boss_shield_outer_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		boss_fig.add_child(_boss_shield_outer_ring)

		var ch_mat := StandardMaterial3D.new()
		ch_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		ch_mat.albedo_color = Color(1.0, 0.26, 0.22, 0.80)
		ch_mat.emission_enabled = true
		ch_mat.emission = Color("#ff3b30")
		ch_mat.emission_energy_multiplier = 2.0
		var ch_torus := TorusMesh.new()
		ch_torus.inner_radius = 0.56
		ch_torus.outer_radius = 0.64
		_boss_charge_ring = MeshInstance3D.new()
		_boss_charge_ring.name = "BossChargeWarningRing"
		_boss_charge_ring.mesh = ch_torus
		_boss_charge_ring.material_override = ch_mat
		_boss_charge_ring.position = Vector3(0.0, 0.05, 0.0)
		_boss_charge_ring.scale = Vector3(1.0, 0.20, 1.0)
		_boss_charge_ring.visible = false
		_boss_charge_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		boss_fig.add_child(_boss_charge_ring)

		var sig_mat := ShaderMaterial.new()
		sig_mat.shader = _rune_ground_shader
		sig_mat.render_priority = -1
		sig_mat.set_shader_parameter("rune_col", Color("#ff4c3b"))
		sig_mat.set_shader_parameter("lit_mode", 1.0)
		sig_mat.set_shader_parameter("pulse", 0.85)
		var sig_plane := PlaneMesh.new()
		sig_plane.size = Vector2(1.85, 1.85)
		_boss_charge_sigil = MeshInstance3D.new()
		_boss_charge_sigil.name = "BossChargeCalligraphySigil"
		_boss_charge_sigil.mesh = sig_plane
		_boss_charge_sigil.material_override = sig_mat
		_boss_charge_sigil.position = Vector3(0.0, 0.032, 0.0)
		_boss_charge_sigil.visible = false
		_boss_charge_sigil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		boss_fig.add_child(_boss_charge_sigil)


func _process(delta: float) -> void:
	super._process(delta)
	_sanctum_time += delta
	if _banner_timer > 0.0:
		_banner_timer = maxf(0.0, _banner_timer - delta)
		if is_instance_valid(_banner_panel):
			_banner_panel.modulate.a = clampf(_banner_timer * 1.4, 0.0, 1.0)
			if _banner_timer <= 0.0:
				_banner_panel.visible = false

	var pulse := 0.5 + 0.5 * sin(_sanctum_time * 3.1)
	for cell_v: Variant in _monolith_nodes:
		var info: Dictionary = _monolith_nodes[cell_v]
		var ring := info["ring"] as MeshInstance3D
		if is_instance_valid(ring):
			ring.rotation.y = _sanctum_time * 1.6
			ring.position.y = 0.78 + sin(_sanctum_time * 2.4) * 0.055
		var ring_b := info.get("ring_b") as MeshInstance3D
		if is_instance_valid(ring_b):
			ring_b.rotation.y = -_sanctum_time * 1.25
			ring_b.position.y = 0.86 + cos(_sanctum_time * 2.0) * 0.045
		var g_mat := info.get("ground_mat") as ShaderMaterial
		if g_mat != null:
			g_mat.set_shader_parameter("pulse", pulse)

	if _battle != null and _battle.units.size() > 2:
		var bu: Dictionary = _battle.units[2] if _review_frame.is_empty() else _review_frame.units[2]
		var alive := int(bu.get("hp", 0)) > 0
		var show_sh := alive and int(bu.get("sword_shield", 0)) > 0
		if is_instance_valid(_boss_shield_ring):
			_boss_shield_ring.visible = show_sh
			_boss_shield_ring.rotation.y = -_sanctum_time * 2.6
			_boss_shield_ring.rotation.z = sin(_sanctum_time * 1.9) * 0.18
		if is_instance_valid(_boss_shield_outer_ring):
			_boss_shield_outer_ring.visible = show_sh
			_boss_shield_outer_ring.rotation.y = _sanctum_time * 1.85
		var show_ch := alive and bool(bu.get("charging", false))
		if is_instance_valid(_boss_charge_ring):
			_boss_charge_ring.visible = show_ch
			var sc := 1.0 + 0.10 * sin(_sanctum_time * 7.5)
			_boss_charge_ring.scale = Vector3(sc, 0.20, sc)
		if is_instance_valid(_boss_charge_sigil):
			_boss_charge_sigil.visible = show_ch
			_boss_charge_sigil.rotation.y = _sanctum_time * 1.15


func _on_boss_phase_awakened(_phase_num: int, _title: String) -> void:
	if _realism != null:
		_before_awakening = _realism.current_weather_preset()
	set_courtyard_weather("sunset_glow")
	var is_cangyuan := _battle != null and _battle.units.size() > 2 and str(_battle.units[2].get("id", "")) == "ch2_cangyuan_boss"
	if _figures.size() > 2 and _vfx != null:
		var accent := Color("#7ef4ff") if is_cangyuan else Color("#ffd56b")
		var bp := (_figures[2] as Node3D).position + Vector3(0.0, 0.9, 0.0)
		_vfx.spawn_impact_flash_and_sparks_3d(bp, Vector3.UP, Color("#ffd56b"), 1.35, true)
		_vfx.spawn_3d_slash_arc(bp, 1.0, Color("#ffb84d"), 0.0, 1.75, 0.95, 0.32)
		_vfx.spawn_qi_shockwave_ring((_figures[2] as Node3D).position, accent, 2.2, 0.45)
		if _vfx.has_method("spawn_xuan_ink_bloom"):
			_vfx.call("spawn_xuan_ink_bloom", (_figures[2] as Node3D).position, accent, 2.45, 0.85, 10)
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
	var ring_mat := info.get("ring_mat") as ShaderMaterial
	var ground_mat := info.get("ground_mat") as ShaderMaterial
	var col := Color("#ffe074") if lit else Color("#5ef2ff")
	mat.albedo_color = Color(1.0, 0.86, 0.38, 0.94) if lit else Color(0.42, 0.94, 0.98, 0.90)
	mat.emission = col
	if ring_mat != null:
		ring_mat.set_shader_parameter("band_col", col)
		ring_mat.set_shader_parameter("speed", 3.0 if lit else 1.8)
	if ground_mat != null:
		ground_mat.set_shader_parameter("rune_col", col)
		ground_mat.set_shader_parameter("lit_mode", 1.0 if lit else 0.0)
	omni.light_color = Color("#ffd56b") if lit else Color("#5ef2ff")
	omni.light_energy = 1.65 if lit else 1.05


func _on_mechanism_triggered(cell: Vector2i, label: String) -> void:
	_set_stone_lit(cell, true)
	if _figures.size() > 2 and _vfx != null:
		var bp := (_figures[2] as Node3D).position + Vector3(0.0, 0.95, 0.0)
		_vfx.spawn_impact_flash_and_sparks_3d(bp, Vector3.DOWN, Color("#ffe074"), 1.4, true)
		if _vfx.has_method("spawn_xuan_ink_bloom"):
			_vfx.call("spawn_xuan_ink_bloom", _world_position(cell), Color("#ffe074"), 1.75, 0.68, 8)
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
