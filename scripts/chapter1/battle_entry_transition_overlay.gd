extends Control
class_name BattleEntryTransitionOverlay

## Graded Song-ink scene-to-battle transition ("方案 C"):
## - "ink_plaque": brisk ~0.72s calligraphic ink plaque + terrain rule + sword-slash curtain reveal
## - "boss_duel": ~1.05s dual/boss portrait confrontation + vermilion seal stamp + sword-slash curtain reveal
## Covers frame-0 3D unit spawn so battle scenes reveal cleanly with zero empty-bar pop-in.

const WuxiaScenicBattleStage := preload("res://scripts/chapter1/wuxia_scenic_battle_stage.gd")
const WuxiaBattleHud := preload("res://scripts/chapter1/wuxia_battle_hud.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")

const BOSS_UNIT_IDS := [
	"moxiaosheng", "boss_moxiaosheng", "xiaozhige", "boss_xiaozhige",
	"xuanxiao", "boss_xuanxiao", "boss_cangyuan",
	"ch2_guantao_master", "north_iron_general", "court_corrupt_envoy",
	"lu_chenzhou", "ch2_xie_qingqiu", "xie_qingqiu",
	"fellow_tinglan", "fellow_yunzhou", "fellow_chuxi", "fellow_hongying",
	"fellow_guantao", "fellow_lu", "fellow_xie",
	"ye_zhixian", "ch2_lu_chenzhou",
	"situ_qingmo", "li_cangya", "canglan_ke", "chisong_zi",
	"hua_qianluo", "pei_qingci", "liu_qianshang", "shen_qiushui",
]
const BOSS_NAME_KEYWORDS := ["莫笑生", "萧止戈", "玄霄", "苍玄宗", "观涛", "陆沉舟", "谢清秋", "残戏客", "尊者", "宗师"]
const BOSS_TITLE_KEYWORDS := ["尊者", "双煞", "残戏客", "宗师", "决战", "问天"]

enum TransitionPhase {
	PHASE_NONE,
	PHASE_ENTER,
	PHASE_HOLD,
	PHASE_SLASH,
	PHASE_OPEN,
	PHASE_DISMISS,
}

var _built := false
var _phase: int = TransitionPhase.PHASE_NONE
var _phase_elapsed: float = 0.0
var _hold_sec: float = 0.42
var _is_boss_tier: bool = false
var _shown_ms: int = -100000
var _active_tier := "ink_plaque"

var _top_curtain: PanelContainer
var _bot_curtain: PanelContainer
var _slash_beam: ColorRect
var _card_layer: CenterContainer
var _boss_layer: Control
var _plaque_layer: Control

var _ally_port_rects: Array = []
var _enemy_port_rects: Array = []
var _boss_seal_box: PanelContainer
var _boss_seal_lbl: Label
var _boss_eyebrow_lbl: Label
var _boss_title_lbl: Label
var _boss_rule: ColorRect
var _boss_versus_lbl: Label
var _boss_terrain_pill: PanelContainer
var _boss_terrain_lbl: Label

var _plaque_seal_box: PanelContainer
var _plaque_seal_lbl: Label
var _plaque_top_rule: ColorRect
var _plaque_title_lbl: Label
var _plaque_bot_rule: ColorRect
var _plaque_terrain_lbl: Label
var _skip_lbl: Label


static func _is_boss_or_named_enemy(u: Dictionary) -> bool:
	if bool(u.get("is_boss", false)):
		return true
	var uid := str(u.get("id", "")).strip_edges().to_lower()
	if uid.begins_with("boss_") or uid in BOSS_UNIT_IDS:
		return true
	var uname := str(u.get("name", ""))
	for kw: String in BOSS_NAME_KEYWORDS:
		if kw in uname:
			return true
	return false


static func build_entry_spec(view: Control, board: RefCounted) -> Dictionary:
	var allies: Array = []
	var enemies: Array = []
	var boss_enemies: Array = []
	if board != null:
		var raw_units: Variant = board.get("units")
		if raw_units is Array:
			for u_var: Variant in (raw_units as Array):
				if not (u_var is Dictionary):
					continue
				var u := u_var as Dictionary
				var item := {
					"id": str(u.get("id", "")),
					"name": str(u.get("name", u.get("short_name", ""))),
				}
				if int(u.get("team", 0)) == 0:
					allies.append(item)
				else:
					enemies.append(item)
					if _is_boss_or_named_enemy(u):
						boss_enemies.append(item)

	var stage_id := ""
	if is_instance_valid(view):
		stage_id = str(view.get_meta("scenic_stage_id", ""))
		if stage_id.is_empty():
			var fld: Variant = view.get("_field")
			if fld != null and is_instance_valid(fld):
				stage_id = str((fld as Object).get("scenic_stage_id"))
	if stage_id.is_empty():
		stage_id = "stage_pine_cliff"

	var stage_entry := WuxiaScenicBattleStage.catalog_entry(stage_id)
	var terrain := WuxiaScenicBattleStage.terrain_spec(stage_id)
	if board != null and (board as Object).has_meta("scenic_terrain_override"):
		var ov: Variant = (board as Object).get_meta("scenic_terrain_override")
		if ov is Dictionary and not (ov as Dictionary).is_empty():
			terrain = (ov as Dictionary).duplicate(true)
	var title := str(view.get_meta("battle_title_prefix", "")) if is_instance_valid(view) else ""
	if title.is_empty() and board != null:
		title = str(board.get("title"))
	if title.is_empty():
		title = str(stage_entry.get("name", "问剑入阵"))

	var view_name := str(view.name) if is_instance_valid(view) else ""
	var has_dual_meta := board != null and (board as Object).has_meta("dual_boss_spec")
	var has_spar_meta := board != null and (board as Object).has_meta("fellow_spar_target")
	var title_has_boss := false
	for kw: String in BOSS_TITLE_KEYWORDS:
		if kw in title:
			title_has_boss = true
			break

	var is_boss_duel := (
		not boss_enemies.is_empty()
		or has_dual_meta
		or has_spar_meta
		or view_name in ["WentianBossSkirmish", "Chapter2Battle", "Chapter3AssemblyBattle"]
		or title_has_boss
	)
	var tier := "boss_duel" if is_boss_duel else "ink_plaque"

	var picked_allies: Array = allies.slice(0, mini(2, allies.size()))
	if picked_allies.is_empty():
		picked_allies = [{"id": "jiang", "name": "江砚秋"}]
	var picked_enemies: Array = boss_enemies.slice(0, mini(2, boss_enemies.size()))
	if picked_enemies.is_empty() and not enemies.is_empty():
		picked_enemies = enemies.slice(0, mini(1, enemies.size()))
	if picked_enemies.is_empty():
		picked_enemies = [{"id": "shushan_rival", "name": "守阵强敌"}]

	var seal := "问剑"
	if is_boss_duel:
		if picked_enemies.size() >= 2 or has_dual_meta:
			seal = "双煞"
		elif has_spar_meta or ("切磋" in title):
			seal = "切磋"
		else:
			seal = "决战"
	elif board != null and (board as Object).has_meta("puzzle_spec"):
		seal = "破局"
	elif board != null and (board as Object).has_meta("sandbox_spec"):
		seal = "演武"

	var t_title := str(terrain.get("title", ""))
	var t_rule := str(terrain.get("short_rule", ""))
	var terrain_line := ("◆ %s：%s" % [t_title, t_rule]) if (not t_title.is_empty() and not t_rule.is_empty()) else ""

	var ally_names: Array[String] = []
	for a: Dictionary in picked_allies:
		var an := str(a.get("name", "")).strip_edges()
		if not an.is_empty():
			ally_names.append(an)
	var enemy_names: Array[String] = []
	for e: Dictionary in picked_enemies:
		var en := str(e.get("name", "")).strip_edges()
		if not en.is_empty():
			enemy_names.append(en)
	var extra_cnt := maxi(0, enemies.size() - picked_enemies.size())
	var enemy_str := " × ".join(enemy_names)
	if extra_cnt > 0 and not enemy_str.is_empty():
		enemy_str += " 等%d敌" % enemies.size()
	var versus_line := "%s  对阵  %s" % [" × ".join(ally_names), enemy_str] if (not ally_names.is_empty() and not enemy_str.is_empty()) else ""

	return {
		"tier": tier,
		"title": title,
		"seal": seal,
		"terrain_line": terrain_line,
		"allies": picked_allies,
		"boss_enemies": picked_enemies,
		"versus_line": versus_line,
	}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	z_as_relative = false
	z_index = 1420
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	set_process(false)
	_build()


static func _make_box_style(bg: Color, border: Color, radius := 10, bw := 2, pad_x := 14, pad_y := 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	return sb


static func _make_lbl(txt: String, sz: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	return l


func _build() -> void:
	if _built:
		return
	_built = true

	var curtain_top_sb := StyleBoxFlat.new()
	curtain_top_sb.bg_color = Color(0.05, 0.08, 0.07, 0.98)
	curtain_top_sb.border_color = Color("#d8b668")
	curtain_top_sb.border_width_bottom = 2
	_top_curtain = PanelContainer.new()
	_top_curtain.name = "TopInkCurtain"
	_top_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_top_curtain.anchor_left = 0.0
	_top_curtain.anchor_right = 1.0
	_top_curtain.anchor_top = 0.0
	_top_curtain.anchor_bottom = 0.5
	_top_curtain.add_theme_stylebox_override("panel", curtain_top_sb)
	add_child(_top_curtain)

	var curtain_bot_sb := StyleBoxFlat.new()
	curtain_bot_sb.bg_color = Color(0.05, 0.08, 0.07, 0.98)
	curtain_bot_sb.border_color = Color("#d8b668")
	curtain_bot_sb.border_width_top = 2
	_bot_curtain = PanelContainer.new()
	_bot_curtain.name = "BottomInkCurtain"
	_bot_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bot_curtain.anchor_left = 0.0
	_bot_curtain.anchor_right = 1.0
	_bot_curtain.anchor_top = 0.5
	_bot_curtain.anchor_bottom = 1.0
	_bot_curtain.add_theme_stylebox_override("panel", curtain_bot_sb)
	add_child(_bot_curtain)

	_card_layer = CenterContainer.new()
	_card_layer.name = "EntryCardLayer"
	_card_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_card_layer)

	# 1. Boss Duel Layer (allies left vs boss/rival right)
	var boss_panel := PanelContainer.new()
	boss_panel.name = "BossDuelLayer"
	boss_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_panel.add_theme_stylebox_override("panel", _make_box_style(Color(0.07, 0.10, 0.09, 0.92), Color("#d8b668"), 14, 2, 26, 18))
	_card_layer.add_child(boss_panel)
	_boss_layer = boss_panel

	var brow := HBoxContainer.new()
	brow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 22)
	boss_panel.add_child(brow)

	var ally_box := HBoxContainer.new()
	ally_box.name = "BossDuelAllyBox"
	ally_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ally_box.add_theme_constant_override("separation", 8)
	brow.add_child(ally_box)
	for i: int in 2:
		var ar := TextureRect.new()
		ar.name = "EntryAllyPortrait%d" % i
		ar.custom_minimum_size = Vector2(118, 148)
		ar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ally_box.add_child(ar)
		_ally_port_rects.append(ar)

	var bmid := VBoxContainer.new()
	bmid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bmid.alignment = BoxContainer.ALIGNMENT_CENTER
	bmid.add_theme_constant_override("separation", 8)
	brow.add_child(bmid)

	var seal_wrap := CenterContainer.new()
	seal_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bmid.add_child(seal_wrap)
	_boss_seal_box = PanelContainer.new()
	_boss_seal_box.name = "EntryBossSealFrame"
	_boss_seal_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_seal_box.custom_minimum_size = Vector2(56, 56)
	_boss_seal_box.rotation_degrees = -6.0
	_boss_seal_box.add_theme_stylebox_override("panel", _make_box_style(Color("#9e241b"), Color("#ffe18c"), 8, 2, 6, 4))
	_boss_seal_lbl = _make_lbl("决战", 20, Color("#fff5d6"))
	_boss_seal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_seal_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_boss_seal_box.add_child(_boss_seal_lbl)
	seal_wrap.add_child(_boss_seal_box)

	_boss_eyebrow_lbl = _make_lbl("【强敌对阵 · 拔剑入阵】", 13, Color("#c7d8c9"))
	_boss_eyebrow_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bmid.add_child(_boss_eyebrow_lbl)

	_boss_title_lbl = _make_lbl("", 30, Color("#fff2bd"))
	_boss_title_lbl.name = "EntryBossTitleLabel"
	_boss_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_title_lbl.add_theme_color_override("font_shadow_color", Color(0.02, 0.02, 0.02, 0.90))
	_boss_title_lbl.add_theme_constant_override("shadow_offset_x", 2)
	_boss_title_lbl.add_theme_constant_override("shadow_offset_y", 2)
	bmid.add_child(_boss_title_lbl)

	_boss_rule = ColorRect.new()
	_boss_rule.custom_minimum_size = Vector2(320, 2)
	_boss_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_boss_rule.color = Color("#ffe38a")
	_boss_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bmid.add_child(_boss_rule)

	_boss_versus_lbl = _make_lbl("", 16, Color("#ffd8c8"))
	_boss_versus_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bmid.add_child(_boss_versus_lbl)

	_boss_terrain_pill = PanelContainer.new()
	_boss_terrain_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_terrain_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_boss_terrain_pill.add_theme_stylebox_override("panel", _make_box_style(Color(0.09, 0.17, 0.14, 0.90), Color("#6fa88d"), 8, 1, 12, 5))
	_boss_terrain_lbl = _make_lbl("", 13, Color("#d9f2e4"))
	_boss_terrain_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_terrain_pill.add_child(_boss_terrain_lbl)
	bmid.add_child(_boss_terrain_pill)

	var enemy_box := HBoxContainer.new()
	enemy_box.name = "BossDuelEnemyBox"
	enemy_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_box.add_theme_constant_override("separation", 8)
	brow.add_child(enemy_box)
	for j: int in 2:
		var er := TextureRect.new()
		er.name = "EntryEnemyPortrait%d" % j
		er.custom_minimum_size = Vector2(118, 148)
		er.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		er.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		er.mouse_filter = Control.MOUSE_FILTER_IGNORE
		enemy_box.add_child(er)
		_enemy_port_rects.append(er)

	# 2. Ink Plaque Layer (fast clean skirmish entry)
	var plaque := PanelContainer.new()
	plaque.name = "InkPlaqueLayer"
	plaque.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plaque.add_theme_stylebox_override("panel", _make_box_style(Color(0.07, 0.10, 0.09, 0.92), Color("#d8b668"), 12, 2, 34, 20))
	_card_layer.add_child(plaque)
	_plaque_layer = plaque

	var pv := VBoxContainer.new()
	pv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pv.alignment = BoxContainer.ALIGNMENT_CENTER
	pv.add_theme_constant_override("separation", 10)
	plaque.add_child(pv)

	var phdr := HBoxContainer.new()
	phdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	phdr.alignment = BoxContainer.ALIGNMENT_CENTER
	phdr.add_theme_constant_override("separation", 14)
	pv.add_child(phdr)

	_plaque_seal_box = PanelContainer.new()
	_plaque_seal_box.name = "EntryPlaqueSealFrame"
	_plaque_seal_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plaque_seal_box.custom_minimum_size = Vector2(46, 46)
	_plaque_seal_box.rotation_degrees = -6.0
	_plaque_seal_box.add_theme_stylebox_override("panel", _make_box_style(Color("#9e241b"), Color("#ffe18c"), 8, 2, 6, 4))
	_plaque_seal_lbl = _make_lbl("问剑", 17, Color("#fff5d6"))
	_plaque_seal_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_plaque_seal_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_plaque_seal_box.add_child(_plaque_seal_lbl)
	phdr.add_child(_plaque_seal_box)

	var pcol := VBoxContainer.new()
	pcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pcol.alignment = BoxContainer.ALIGNMENT_CENTER
	pcol.add_theme_constant_override("separation", 6)
	phdr.add_child(pcol)

	_plaque_top_rule = ColorRect.new()
	_plaque_top_rule.custom_minimum_size = Vector2(280, 2)
	_plaque_top_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_plaque_top_rule.color = Color("#ffe38a")
	_plaque_top_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pcol.add_child(_plaque_top_rule)

	_plaque_title_lbl = _make_lbl("", 28, Color("#fff5d8"))
	_plaque_title_lbl.name = "EntryPlaqueTitleLabel"
	_plaque_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pcol.add_child(_plaque_title_lbl)

	_plaque_bot_rule = ColorRect.new()
	_plaque_bot_rule.custom_minimum_size = Vector2(280, 2)
	_plaque_bot_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_plaque_bot_rule.color = Color("#ffe38a")
	_plaque_bot_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pcol.add_child(_plaque_bot_rule)

	_plaque_terrain_lbl = _make_lbl("", 14, Color("#c9e6d6"))
	_plaque_terrain_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pv.add_child(_plaque_terrain_lbl)

	_slash_beam = ColorRect.new()
	_slash_beam.name = "SwordSlashBeam"
	_slash_beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slash_beam.visible = false
	_slash_beam.anchor_left = 0.0
	_slash_beam.anchor_right = 1.0
	_slash_beam.anchor_top = 0.5
	_slash_beam.anchor_bottom = 0.5
	_slash_beam.offset_top = -3
	_slash_beam.offset_bottom = 3
	_slash_beam.color = Color("#fff4c8")
	add_child(_slash_beam)

	_skip_lbl = _make_lbl("点击或按空格跳过", 12, Color("#b8b09a"))
	_skip_lbl.name = "EntrySkipHintLabel"
	_skip_lbl.anchor_left = 1.0
	_skip_lbl.anchor_right = 1.0
	_skip_lbl.anchor_top = 1.0
	_skip_lbl.anchor_bottom = 1.0
	_skip_lbl.offset_left = -168
	_skip_lbl.offset_right = -20
	_skip_lbl.offset_top = -34
	_skip_lbl.offset_bottom = -12
	_skip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(_skip_lbl)


func _apply_responsive_layout() -> void:
	var vp := get_viewport_rect().size
	if vp.x <= 1.0 or vp.y <= 1.0:
		return
	var portrait := vp.y > vp.x * 1.05
	var narrow := vp.x < 980.0
	var port_sz := Vector2(68, 88) if portrait else (Vector2(88, 112) if narrow else Vector2(118, 148))
	for r_var: Variant in _ally_port_rects:
		if r_var is TextureRect:
			(r_var as TextureRect).custom_minimum_size = port_sz
	for r_var: Variant in _enemy_port_rects:
		if r_var is TextureRect:
			(r_var as TextureRect).custom_minimum_size = port_sz
	if is_instance_valid(_boss_title_lbl):
		_boss_title_lbl.add_theme_font_size_override("font_size", 20 if portrait else (24 if narrow else 30))
	if is_instance_valid(_boss_versus_lbl):
		_boss_versus_lbl.add_theme_font_size_override("font_size", 14 if portrait else (16 if narrow else 18))
	if is_instance_valid(_boss_terrain_lbl):
		_boss_terrain_lbl.add_theme_font_size_override("font_size", 13 if portrait else 15)
	if is_instance_valid(_boss_rule):
		_boss_rule.custom_minimum_size = Vector2(180, 2) if portrait else (Vector2(240, 2) if narrow else Vector2(320, 2))
	if is_instance_valid(_plaque_title_lbl):
		_plaque_title_lbl.add_theme_font_size_override("font_size", 20 if portrait else (24 if narrow else 28))
	if is_instance_valid(_plaque_top_rule):
		_plaque_top_rule.custom_minimum_size = Vector2(180, 2) if portrait else Vector2(280, 2)
	if is_instance_valid(_plaque_bot_rule):
		_plaque_bot_rule.custom_minimum_size = Vector2(180, 2) if portrait else Vector2(280, 2)


func _reset_curtains() -> void:
	for c: Control in [_top_curtain, _bot_curtain]:
		if is_instance_valid(c):
			c.offset_top = 0
			c.offset_bottom = 0
			c.modulate = Color(1, 1, 1, 1)


func present_battle_entry(spec: Dictionary) -> void:
	_build()
	_apply_responsive_layout()
	_reset_curtains()

	var tier := str(spec.get("tier", "ink_plaque"))
	_active_tier = tier
	var is_boss := (tier == "boss_duel")
	_is_boss_tier = is_boss
	_hold_sec = 0.62 if is_boss else 0.42
	var title := str(spec.get("title", "问剑入阵"))
	var seal := str(spec.get("seal", "决战" if is_boss else "问剑"))
	var terrain_line := str(spec.get("terrain_line", ""))
	var versus_line := str(spec.get("versus_line", ""))

	_boss_layer.visible = is_boss
	_plaque_layer.visible = not is_boss
	_card_layer.modulate = Color(1, 1, 1, 1)
	_slash_beam.visible = false
	_slash_beam.modulate = Color(1, 1, 1, 1)

	if is_boss:
		_boss_seal_lbl.text = seal
		_boss_title_lbl.text = title
		_boss_versus_lbl.text = versus_line
		_boss_versus_lbl.visible = not versus_line.is_empty()
		_boss_terrain_lbl.text = terrain_line
		_boss_terrain_pill.visible = not terrain_line.is_empty()

		var allies: Array = spec.get("allies", []) as Array
		for i: int in _ally_port_rects.size():
			var ar := _ally_port_rects[i] as TextureRect
			if i < allies.size() and (allies[i] is Dictionary):
				var ad := allies[i] as Dictionary
				var tex := WuxiaBattleHud.resolve_portrait_texture(str(ad.get("id", "jiang")), "fierce", str(ad.get("name", "")))
				ar.texture = tex
				ar.visible = (tex != null)
			else:
				ar.texture = null
				ar.visible = false

		var enemies: Array = spec.get("boss_enemies", []) as Array
		for j: int in _enemy_port_rects.size():
			var er := _enemy_port_rects[j] as TextureRect
			if j < enemies.size() and (enemies[j] is Dictionary):
				var ed := enemies[j] as Dictionary
				var etex := WuxiaBattleHud.resolve_portrait_texture(str(ed.get("id", "")), "fierce", str(ed.get("name", "")))
				er.texture = etex
				er.visible = (etex != null)
			else:
				er.texture = null
				er.visible = false
	else:
		_plaque_seal_lbl.text = seal
		_plaque_title_lbl.text = title
		_plaque_terrain_lbl.text = terrain_line
		_plaque_terrain_lbl.visible = not terrain_line.is_empty()

	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_shown_ms = Time.get_ticks_msec()
	WuxiaUiSfx.play(self, "combo_gong" if is_boss else "wood_sword_clack", -4.5 if is_boss else -5.5)

	var active_seal: Control = _boss_seal_box if is_boss else _plaque_seal_box
	var active_rule: Control = _boss_rule if is_boss else _plaque_top_rule
	active_seal.pivot_offset = active_seal.size * 0.5
	active_seal.scale = Vector2(1.65, 1.65)
	active_rule.pivot_offset = Vector2(active_rule.custom_minimum_size.x * 0.5, 1.0)
	active_rule.scale = Vector2(0.06, 1.0)
	if not is_boss and is_instance_valid(_plaque_bot_rule):
		_plaque_bot_rule.pivot_offset = Vector2(_plaque_bot_rule.custom_minimum_size.x * 0.5, 1.0)
		_plaque_bot_rule.scale = Vector2(0.06, 1.0)

	_phase = TransitionPhase.PHASE_ENTER
	_phase_elapsed = 0.0
	set_process(true)


func _process(delta: float) -> void:
	if _phase == TransitionPhase.PHASE_NONE or not visible:
		set_process(false)
		return
	# Clamp frame delta so synchronous 3D battle load spikes never swallow the intro card on frame 1.
	var dt := clampf(delta, 0.0, 0.05)
	_phase_elapsed += dt
	var active_seal: Control = _boss_seal_box if _is_boss_tier else _plaque_seal_box
	var active_rule: Control = _boss_rule if _is_boss_tier else _plaque_top_rule

	if _phase == TransitionPhase.PHASE_ENTER:
		var t := clampf(_phase_elapsed / 0.18, 0.0, 1.0)
		var ease_t := 1.0 - pow(1.0 - t, 3.0)
		var sc := lerpf(1.65, 1.0, ease_t)
		active_seal.scale = Vector2(sc, sc)
		var rx := lerpf(0.06, 1.0, ease_t)
		active_rule.scale = Vector2(rx, 1.0)
		if not _is_boss_tier and is_instance_valid(_plaque_bot_rule):
			_plaque_bot_rule.scale = Vector2(rx, 1.0)
		if _phase_elapsed >= 0.18:
			active_seal.scale = Vector2.ONE
			active_rule.scale = Vector2.ONE
			if not _is_boss_tier and is_instance_valid(_plaque_bot_rule):
				_plaque_bot_rule.scale = Vector2.ONE
			_phase = TransitionPhase.PHASE_HOLD
			_phase_elapsed = 0.0
	elif _phase == TransitionPhase.PHASE_HOLD:
		if _phase_elapsed >= _hold_sec:
			_slash_beam.visible = true
			_slash_beam.pivot_offset = Vector2(maxf(200.0, get_viewport_rect().size.x * 0.5), 3.0)
			_slash_beam.scale = Vector2(0.02, 1.0)
			_slash_beam.modulate = Color(1, 1, 1, 1)
			_phase = TransitionPhase.PHASE_SLASH
			_phase_elapsed = 0.0
	elif _phase == TransitionPhase.PHASE_SLASH:
		var st := clampf(_phase_elapsed / 0.09, 0.0, 1.0)
		_slash_beam.scale = Vector2(lerpf(0.02, 1.0, st), 1.0)
		if _phase_elapsed >= 0.09:
			_slash_beam.scale = Vector2.ONE
			_phase = TransitionPhase.PHASE_OPEN
			_phase_elapsed = 0.0
	elif _phase == TransitionPhase.PHASE_OPEN:
		var ot := clampf(_phase_elapsed / 0.26, 0.0, 1.0)
		var open_ease := ot * ot * (3.0 - 2.0 * ot)
		var vp_h := maxf(400.0, get_viewport_rect().size.y)
		var slide := vp_h * 0.54 * open_ease
		_top_curtain.offset_top = -slide
		_top_curtain.offset_bottom = -slide
		_bot_curtain.offset_top = slide
		_bot_curtain.offset_bottom = slide
		_card_layer.modulate.a = clampf(1.0 - ot / 0.65, 0.0, 1.0)
		_slash_beam.modulate.a = clampf(1.0 - ot / 0.72, 0.0, 1.0)
		if _phase_elapsed >= 0.26:
			_finish_transition()
	elif _phase == TransitionPhase.PHASE_DISMISS:
		var dt_n := clampf(_phase_elapsed / 0.10, 0.0, 1.0)
		var a := 1.0 - dt_n
		_card_layer.modulate.a = a
		_top_curtain.modulate.a = a
		_bot_curtain.modulate.a = a
		_slash_beam.modulate.a = a
		if _phase_elapsed >= 0.10:
			_finish_transition()


func _finish_transition() -> void:
	_phase = TransitionPhase.PHASE_NONE
	_phase_elapsed = 0.0
	set_process(false)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slash_beam.visible = false
	_reset_curtains()


func refresh_title_if_set(view: Control) -> void:
	if not visible or not is_instance_valid(view):
		return
	var title := str(view.get_meta("battle_title_prefix", ""))
	if title.is_empty():
		return
	if is_instance_valid(_boss_title_lbl) and _boss_layer.visible:
		_boss_title_lbl.text = title
	if is_instance_valid(_plaque_title_lbl) and _plaque_layer.visible:
		_plaque_title_lbl.text = title


func dismiss_immediately() -> void:
	if not visible:
		_finish_transition()
		return
	if not is_inside_tree():
		_finish_transition()
		return
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_phase = TransitionPhase.PHASE_DISMISS
	_phase_elapsed = 0.0
	set_process(true)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if Time.get_ticks_msec() - _shown_ms < 160:
		return
	var should_skip := false
	if event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		should_skip = true
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var kc := (event as InputEventKey).keycode
		if kc in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
			should_skip = true
	if should_skip:
		dismiss_immediately()
		var vp := get_viewport()
		if vp != null:
			vp.set_input_as_handled()
