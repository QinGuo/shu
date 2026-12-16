extends Node2D
## Read-only inspection of the very rectangles used by the live walker.
const MASK_SHADER = preload("res://addons/cultivation_mode/chengdu_first_street_navigation_overlay.gdshader")
var walker: Control
var review: Dictionary
var raw_mask: Image
var foot_mask: Image
var foot_texture: ImageTexture
var font: Font
var probe_result: Dictionary = {}

func setup(owner_walker: Control, state: Dictionary, ui_font: Font) -> void:
	walker = owner_walker
	review = state
	font = ui_font
	z_index = 100
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	visible = bool(review.enabled)
	# Allocate/upload once, lazily when this review mode is first opened.
	if visible:
		_prepare_masks()

func set_enabled(enabled: bool) -> void:
	review.enabled = enabled
	visible = enabled
	if enabled:
		_prepare_masks()
	queue_redraw()

func _erase_closed(image: Image, box: Rect2) -> void:
	var first := Vector2i(ceili(box.position.x), ceili(box.position.y))
	var last := Vector2i(floori(box.end.x), floori(box.end.y))
	var bounds := Rect2i(Vector2i.ZERO, image.get_size())
	var pixels := Rect2i(first, last-first+Vector2i.ONE).intersection(bounds)
	if pixels.has_area():
		image.fill_rect(pixels, Color.BLACK)

func _prepare_masks() -> void:
	if foot_texture != null:
		return
	var world := Vector2i(walker._world_size())
	raw_mask = Image.create(world.x, world.y, false, Image.FORMAT_L8)
	raw_mask.fill(Color.BLACK)
	var floor_box: Rect2 = walker.navigation.floor_rect
	var first := Vector2i(ceili(floor_box.position.x), ceili(floor_box.position.y))
	var end := Vector2i(ceili(floor_box.end.x), ceili(floor_box.end.y))
	raw_mask.fill_rect(Rect2i(first, end-first), Color.WHITE)
	foot_mask = raw_mask.duplicate()
	for record: Array in walker.definition.obstacles:
		_erase_closed(raw_mask, Rect2(record[0], record[1], record[2], record[3]))
	for box: Rect2 in walker.navigation.buildings:
		_erase_closed(foot_mask, box)
	foot_texture = ImageTexture.create_from_image(foot_mask)
	var mask_material := ShaderMaterial.new()
	mask_material.shader = MASK_SHADER
	mask_material.set_shader_parameter("raw_mask", ImageTexture.create_from_image(raw_mask))
	material = mask_material
	# Only the texture uses this material. Text/lines render through a child.
	var annotations := Node2D.new()
	annotations.name = "Annotations"
	annotations.use_parent_material = false
	annotations.draw.connect(_draw_annotations.bind(annotations))
	add_child(annotations)

func probe(point: Vector2) -> Dictionary:
	_prepare_masks()
	var at := point.round()
	var pixel := Vector2i(at)
	var in_image := Rect2i(Vector2i.ZERO, raw_mask.get_size()).has_point(pixel)
	var raw_allowed := in_image and raw_mask.get_pixelv(pixel).r > 0.5
	var allowed: bool = not walker.navigation.blocked(at)
	var path: Array = walker.navigation.route(walker.player_position, at) if allowed else []
	var reason := "阻挡或未标注地面"
	if raw_allowed and not allowed:
		reason = "地面已标注，人物宽度余量挡住"
	elif allowed:
		reason = "脚点允许，从当前位置可达" if not path.is_empty() else "脚点允许，但当前没有连通路线"
	probe_result = {"point": at, "raw_allowed": raw_allowed, "allowed": allowed,
		"reachable": not path.is_empty(), "reason": reason}
	review.probe = probe_result.duplicate()
	queue_redraw()
	return probe_result

func refresh() -> void:
	if not visible:
		return
	queue_redraw()
	if has_node("Annotations"):
		get_node("Annotations").queue_redraw()

func _draw() -> void:
	if foot_texture == null:
		return
	draw_set_transform(walker._map_offset(), 0.0, Vector2.ONE*walker._map_scale())
	# Pixel centres represent the integer foot points persisted by EngineSession.
	draw_texture_rect(foot_texture, Rect2(Vector2(-0.5,-0.5),Vector2(foot_mask.get_size())), false)

func _draw_annotations(canvas: Node2D) -> void:
	var scale_value: float = walker._map_scale()
	canvas.draw_set_transform(walker._map_offset(), 0.0, Vector2.ONE*scale_value)
	var points := PackedVector2Array([walker.player_position])
	points.append_array(PackedVector2Array(walker.route))
	if points.size()>1:
		canvas.draw_polyline(points, Color("#84eaff"), 2.0/scale_value, true)
	var margin: float = walker.navigation.actor_radius
	canvas.draw_rect(Rect2(walker.player_position-Vector2.ONE*margin,Vector2.ONE*margin*2.0),Color.WHITE,false,1.5/scale_value)
	canvas.draw_circle(walker.player_position, 2.0/scale_value, Color.WHITE)
	var details: Dictionary = review.get("probe", {})
	if not details.is_empty():
		var at: Vector2 = details.point
		canvas.draw_line(at-Vector2(8,0), at+Vector2(8,0), Color.WHITE, 2.0/scale_value)
		canvas.draw_line(at-Vector2(0,8), at+Vector2(0,8), Color.WHITE, 2.0/scale_value)
	canvas.draw_set_transform(Vector2.ZERO)
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color(0.10,0.14,0.13,0.92)
	paper.set_corner_radius_all(4)
	canvas.draw_style_box(paper, Rect2(12,12,410,62))
	var title := "右键取点查看原因 · 左键与键盘照常行走"
	var detail := "白框：人物余量 8 · 浅蓝线：当前路线"
	if not details.is_empty():
		title = "取点坐标：%d, %d" % [details.point.x,details.point.y]
		detail = str(details.reason)
	canvas.draw_string(font, Vector2(24,36), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
	canvas.draw_string(font, Vector2(24,60), detail, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#e9dfc6"))
