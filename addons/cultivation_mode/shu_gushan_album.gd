extends PanelContainer
## A bound album leaf previews an authored frame and gains a seal after settlement.

const SHEET := preload("res://assets/art/hangzhou_gushan/plum-album.webp")
const REGIONS := {
	"plum": Rect2(0, 0, 1536, 504),
	"bridge": Rect2(0, 520, 1536, 504)
}

var frame := "plum"
var _ink := TextureRect.new()


func setup(font: Font, stamped: bool) -> void:
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("#eee0c9")
	paper.border_color = Color("#bbab8f")
	paper.set_border_width_all(1)
	paper.set_corner_radius_all(4)
	paper.set_content_margin_all(5)
	add_theme_stylebox_override("panel", paper)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var image_frame := AspectRatioContainer.new()
	image_frame.ratio = 1536.0 / 504.0
	image_frame.custom_minimum_size.y = 138.0
	image_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(image_frame)
	_ink.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ink.stretch_mode = TextureRect.STRETCH_SCALE
	_ink.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image_frame.add_child(_ink)
	show_frame(frame)
	if stamped:
		var seal := Label.new()
		seal.text = "砚\n秋"
		seal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		seal.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		seal.add_theme_font_override("font", font)
		seal.add_theme_font_size_override("font_size", 12)
		seal.add_theme_constant_override("line_spacing", 0)
		seal.add_theme_color_override("font_color", Color("#fdf0d9"))
		var ink := StyleBoxFlat.new()
		ink.bg_color = Color("#983e2c")
		ink.border_color = Color("#ae5d45")
		ink.set_border_width_all(1)
		seal.add_theme_stylebox_override("normal", ink)
		_ink.add_child(seal)
		seal.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		seal.offset_left = -30
		seal.offset_top = -45
		seal.offset_right = -11
		seal.offset_bottom = -12


func show_frame(id: String) -> void:
	frame = id
	var crop := AtlasTexture.new()
	crop.atlas = SHEET
	var r: Rect2 = REGIONS[id]
	var ts := SHEET.get_size()
	var sx := ts.x / 1536.0
	var sy := ts.y / 1024.0
	crop.region = Rect2(r.position.x * sx, r.position.y * sy, r.size.x * sx, r.size.y * sy)
	crop.filter_clip = true
	_ink.texture = crop
