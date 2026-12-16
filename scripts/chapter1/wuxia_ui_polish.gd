extends RefCounted
class_name WuxiaUiPolish

## Song-Ink & Xuan-Paper Scroll UI Polish + Live Breathing Dialogue Portrait Card:
## - Upgrades Header, Title Cards, Side Panels, and Dialogue Panels with antique gilt-jade scroll craft
## - Injects an animated breathing + warm-sheen Character Portrait Frame into `PhasePanel` during `event` dialogues

static func scroll_panel_style(bg: Color, border: Color, radius: int = 7, border_w: int = 1, pad: int = 12, elevated: bool = true) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(border_w)
	st.border_width_top = maxi(border_w, 2)
	st.set_corner_radius_all(radius)
	st.set_content_margin_all(pad)
	if elevated:
		st.shadow_color = Color(0.14, 0.11, 0.07, 0.15)
		st.shadow_size = 6
		st.shadow_offset = Vector2(0.0, 2.0)
	return st


static func decorate_screen(screen: Control, pack: Dictionary, session: RefCounted) -> void:
	if not is_instance_valid(screen):
		return

	var bg_rect := screen.find_child("PaperBackground", true, false) as ColorRect
	if bg_rect != null:
		bg_rect.color = Color("#eae0cb")

	var header := screen.find_child("HeaderPanel", true, false) as PanelContainer
	if header != null:
		header.add_theme_stylebox_override("panel", scroll_panel_style(Color("#f7f1e3"), Color("#8e7b56"), 8, 1, 13, true))
		_attach_corner_ornament(header, Color(0.26, 0.42, 0.37, 0.45))

	for pname: String in ["LibraryIntro", "StatsPanel", "GoalsPanel", "JournalPanel", "ActionsPanel", "LocalSavePanel", "TownHelpPanel", "QuestProgressPanel", "QuestReceiptPanel"]:
		var p := screen.find_child(pname, true, false) as PanelContainer
		if p != null:
			p.add_theme_stylebox_override("panel", scroll_panel_style(Color("#f6efe1"), Color("#ad9a76"), 7, 1, 12, true))
			_attach_corner_ornament(p, Color(0.55, 0.46, 0.30, 0.35))

	for idx in 4:
		var card := screen.find_child("PackCard_%d" % idx, true, false) as PanelContainer
		if card != null:
			card.add_theme_stylebox_override("panel", scroll_panel_style(Color("#f8f2e5"), Color("#3e665c"), 9, 2, 14, true))
			_attach_corner_ornament(card, Color(0.24, 0.40, 0.36, 0.48))

	var phase_panel := screen.find_child("PhasePanel", true, false) as PanelContainer
	if phase_panel != null:
		phase_panel.add_theme_stylebox_override("panel", scroll_panel_style(Color("#f9f3e6"), Color("#8a734b"), 8, 1, 12, true))
		_attach_corner_ornament(phase_panel, Color(0.60, 0.32, 0.24, 0.42))
		if session != null and screen.find_child("XiakeCultivationStage", true, false) == null:
			_inject_live_dialogue_portrait(phase_panel, pack, session)


static func _attach_corner_ornament(panel: Control, tint: Color) -> void:
	if panel.get_node_or_null("SongScrollOrnament") != null:
		return
	var orn := _ScrollCornerOrnament.new()
	orn.name = "SongScrollOrnament"
	orn.line_color = tint
	orn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	orn.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(orn)


static func _inject_live_dialogue_portrait(phase_panel: PanelContainer, pack: Dictionary, session: RefCounted) -> void:
	var state: Dictionary = session.call("snapshot")
	if str(state.get("phase", "")) != "event":
		return
	var ev_val: Variant = session.call("event_view")
	if not (ev_val is Dictionary):
		return
	var ev: Dictionary = ev_val
	var speaker_id := str(ev.get("speaker", ""))
	var speaker_name := str(ev.get("speaker_name", ""))
	var chars: Dictionary = pack.get("characters", {})

	if speaker_id.is_empty() and not speaker_name.is_empty():
		for cid: String in chars:
			if str((chars[cid] as Dictionary).get("name", "")) == speaker_name:
				speaker_id = cid
				break
	if speaker_id.is_empty():
		speaker_id = "player_yanqiu"

	var char_dict: Dictionary = chars.get(speaker_id, {})
	var portrait_path := str(char_dict.get("portrait", ""))
	if portrait_path.is_empty():
		return
	var tex := load(portrait_path) as Texture2D
	if tex == null:
		return

	var old_content := phase_panel.get_node_or_null("PhaseContent") as VBoxContainer
	if old_content == null or phase_panel.get_node_or_null("DialogueWithPortraitRow") != null:
		return

	phase_panel.remove_child(old_content)
	var row := HBoxContainer.new()
	row.name = "DialogueWithPortraitRow"
	row.add_theme_constant_override("separation", 14)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	phase_panel.add_child(row)

	var pcard := _LivePortraitCard.new()
	pcard.name = "LiveDialoguePortraitCard"
	pcard.setup_portrait(tex, str(char_dict.get("name", speaker_name)), str(char_dict.get("role", "")))
	row.add_child(pcard)

	old_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(old_content)


class _ScrollCornerOrnament extends Control:
	var line_color := Color(0.45, 0.38, 0.25, 0.35)

	func _draw() -> void:
		if size.x < 36.0 or size.y < 36.0:
			return
		var m := 5.0
		var arm := 11.0
		var corners := [
			[Vector2(m, m + arm), Vector2(m, m), Vector2(m + arm, m)],
			[Vector2(size.x - m - arm, m), Vector2(size.x - m, m), Vector2(size.x - m, m + arm)],
			[Vector2(m, size.y - m - arm), Vector2(m, size.y - m), Vector2(m + arm, size.y - m)],
			[Vector2(size.x - m - arm, size.y - m), Vector2(size.x - m, size.y - m), Vector2(size.x - m, size.y - m - arm)],
		]
		for pts: Array in corners:
			draw_polyline(PackedVector2Array(pts), line_color, 1.2, true)


class _LivePortraitCard extends PanelContainer:
	var _tex_rect: TextureRect
	var _sheen: ColorRect
	var _time: float = 0.0

	func setup_portrait(tex: Texture2D, char_name: String, role_str: String) -> void:
		custom_minimum_size = Vector2(114.0, 134.0)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var st := StyleBoxFlat.new()
		st.bg_color = Color("#21322c")
		st.border_color = Color("#cfa962")
		st.set_border_width_all(2)
		st.set_corner_radius_all(6)
		st.set_content_margin_all(4)
		add_theme_stylebox_override("panel", st)

		var clip := Control.new()
		clip.clip_contents = true
		clip.custom_minimum_size = Vector2(104.0, 124.0)
		clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(clip)

		_tex_rect = TextureRect.new()
		_tex_rect.texture = tex
		_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_tex_rect.position = Vector2(-4.0, -2.0)
		_tex_rect.size = Vector2(112.0, 148.0)
		_tex_rect.pivot_offset = Vector2(56.0, 130.0)
		_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip.add_child(_tex_rect)

		_sheen = ColorRect.new()
		_sheen.color = Color(1.0, 0.94, 0.78, 0.06)
		_sheen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip.add_child(_sheen)

		if not char_name.is_empty():
			var badge := PanelContainer.new()
			badge.anchor_top = 1.0
			badge.anchor_bottom = 1.0
			badge.anchor_right = 1.0
			badge.offset_top = -24.0
			var bst := StyleBoxFlat.new()
			bst.bg_color = Color(0.08, 0.13, 0.11, 0.88)
			bst.border_color = Color(0.84, 0.68, 0.38, 0.65)
			bst.border_width_top = 1
			bst.set_content_margin_all(2)
			badge.add_theme_stylebox_override("panel", bst)
			var lbl := Label.new()
			lbl.text = char_name
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.add_theme_font_size_override("font_size", 13)
			lbl.add_theme_color_override("font_color", Color("#f8ecc8"))
			badge.add_child(lbl)
			clip.add_child(badge)
			tooltip_text = char_name if role_str.is_empty() else ("%s · %s" % [char_name, role_str])

	func _process(delta: float) -> void:
		if not is_visible_in_tree():
			return
		_time += delta
		if is_instance_valid(_tex_rect):
			var breath := sin(_time * 2.2)
			_tex_rect.scale = Vector2(1.0 + breath * 0.010, 1.0 + breath * 0.016)
			_tex_rect.position.y = -2.0 - breath * 1.4
		if is_instance_valid(_sheen):
			_sheen.color.a = 0.04 + 0.04 * (0.5 + 0.5 * sin(_time * 1.4))
