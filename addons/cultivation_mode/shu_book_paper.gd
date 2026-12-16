extends RefCounted

const BOOKMARK := preload("res://assets/ui/shu_song/bookmark.svg")
const SCROLL := preload("res://assets/ui/shu_song/scroll.svg")

static func paper(texture: Texture2D, tint := Color.WHITE) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.modulate_color = tint
	for edge in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		var horizontal: bool = edge == SIDE_LEFT or edge == SIDE_RIGHT
		style.set_texture_margin(edge, 12 if horizontal else 7)
		style.set_content_margin(edge, 14 if horizontal else 7)
	style.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	return style

static func bind_slip(button: Button) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var tint := Color.WHITE
		if state == "hover": tint = Color("#fff7dc")
		if state == "pressed": tint = Color("#e2d4b9")
		button.add_theme_stylebox_override(state, paper(BOOKMARK, tint))
		var key: String = "font_color" if state == "normal" else "font_" + state + "_color"
		button.add_theme_color_override(key, Color("#706a59") if state == "disabled" else Color("#363f37"))
	button.add_theme_color_override("font_hover_pressed_color", Color("#363f37"))
	button.add_theme_color_override("font_focus_color", Color("#643e31"))

static func tea_level(value: int, stats: Array) -> Control:
	var cup := Control.new()
	cup.custom_minimum_size = Vector2(26, 20)
	cup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var level := 0.0
	for stat: Dictionary in stats:
		if stat.id == "energy":
			level = clampf(inverse_lerp(float(stat.min), float(stat.max), value), 0., 1.)
			break
	cup.draw.connect(func() -> void:
		var y := roundf(cup.size.y * .5) - 8.
		cup.draw_set_transform(Vector2(0, y))
		cup.draw_colored_polygon(PackedVector2Array([Vector2(1,2), Vector2(24,2), Vector2(18,15), Vector2(8,15)]), Color("#394b46"))
		if level > 0.:
			var surface := lerpf(13., 4., level)
			var inset := lerpf(8., 4., level)
			cup.draw_colored_polygon(PackedVector2Array([Vector2(inset,surface),Vector2(25.-inset,surface),Vector2(17,13.5),Vector2(9,13.5)]), Color("#bd9c60"))
		cup.draw_line(Vector2(1,2), Vector2(24,2), Color("#93a69c"), 1.3, true)
		cup.draw_line(Vector2(9,16), Vector2(18,16), Color("#43483c"), 2., true)
	)
	return cup
