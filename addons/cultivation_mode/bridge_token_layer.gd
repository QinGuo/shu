extends Control

const SOURCE := "res://assets/art/shanxia_stone_bridge/token-source.json"
const DARK := Color("#21352f")
const PAPER := Color("#f4e9ce")
const JADE := Color("#81c8a5")
const RUST := Color("#dda89a")
const GOLD := Color("#f1cc76")
const THREAT := Color("#a84638")

var _tiles: Dictionary = {}
var _textures: Dictionary[String, AtlasTexture] = {}
var _anchors: Dictionary = {}
var _occupants: Array[Dictionary] = []
var _danger: Array = []
var _incoming: Dictionary = {}
var _statuses: Dictionary = {}


func setup(tiles: Dictionary, overrides: Dictionary = {}) -> void:
	_tiles = tiles
	var configuration: Variant = JSON.parse_string(FileAccess.get_file_as_string(SOURCE))
	if not configuration is Dictionary:
		return
	var sprites: Dictionary = configuration.get("sprites", {}).duplicate()
	sprites.merge(overrides, true)
	for id: String in sprites:
		var entry: Dictionary = sprites[id]
		var texture := load(str(entry.asset)) as Texture2D
		if texture == null:
			continue
		var region: Array = entry.region
		var sprite := AtlasTexture.new()
		sprite.atlas = texture
		sprite.region = Rect2(region[0], region[1], region[2], region[3])
		sprite.filter_clip = true
		_textures[id] = sprite
		_anchors[id] = float(entry.get("anchor_x", 0.5))


func present(state: Dictionary) -> Array[Dictionary]:
	_occupants = []
	_danger = []
	for member: Dictionary in state.units:
		if int(member.hp) > 0 and _textures.has(member.id):
			_occupants.append(member)
	var basket: Dictionary = state.objective
	if not basket.is_empty() and _textures.has("objective"):
		var token := basket.duplicate()
		token["id"] = "objective"
		token["team"] = "objective"
		_occupants.append(token)
	for barricade: Dictionary in state.barricades:
		if int(barricade.hp) > 0 and _textures.has(barricade.id):
			var obstacle := barricade.duplicate()
			obstacle["team"] = "terrain"
			_occupants.append(obstacle)
	if state.phase == "player":
		for plan: Dictionary in state.plans:
			if not plan.interrupted:
				_danger.append_array(plan.cells)
	queue_redraw()
	return _occupants


func show_incoming(state: Dictionary, forecast: Dictionary) -> void:
	_incoming.clear()
	queue_redraw()
	if state.phase != "player":
		return
	var damage: Dictionary = forecast.get("damage", {})
	for occupant: Dictionary in _occupants:
		if occupant.team not in ["player", "objective"] or int(damage.get(occupant.id, 0)) <= 0:
			continue
		var pos: Array = occupant.pos
		for event: Dictionary in forecast.get("action_events", []):
			if event.type == "move" and event.unit_id == occupant.id:
				pos = event.to
		_incoming[occupant.id] = {"cell": pos, "amount": int(damage[occupant.id])}


func audit() -> Dictionary:
	var visible := {}
	for occupant: Dictionary in _occupants:
		visible[occupant.id] = {"cell": occupant.pos, "hp": int(occupant.hp), "threatened": occupant.pos in _danger}
	return visible.duplicate(true)


func show_statuses(statuses: Dictionary) -> void:
	_statuses = statuses
	queue_redraw()


func _draw() -> void:
	for member: Dictionary in _occupants:
		var tile: Button = _tiles.get("%d,%d" % member.pos)
		if tile == null:
			continue
		var area := tile.get_global_rect()
		area.position -= global_position
		_draw_token(self, member, area, member.pos in _danger)
		if _statuses.has(member.id):
			var label: String = _statuses[member.id]
			var label_width := get_theme_default_font().get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			var badge := Rect2(area.position + Vector2(5, 5), Vector2(label_width + 12, 23))
			draw_rect(badge, DARK)
			draw_rect(badge, JADE, false, 1.0)
			draw_string(get_theme_default_font(), badge.position + Vector2(6, 17),
				label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, PAPER)
	for warning: Dictionary in _incoming.values():
		var tile: Button = _tiles.get("%d,%d" % warning.cell)
		if tile == null:
			continue
		var top_right := Vector2(tile.get_global_rect().end.x, tile.get_global_rect().position.y) - global_position
		var badge := Rect2(top_right + Vector2(-40.0, 5.0), Vector2(34.0, 22.0))
		draw_rect(badge, Color("#773e33"))
		draw_rect(badge, Color("#e4bd85"), false, 1.0)
		draw_string(get_theme_default_font(), badge.position + Vector2(0.0, 16.0), "−%d" % warning.amount,
			HORIZONTAL_ALIGNMENT_CENTER, badge.size.x, 16, PAPER)


func draw_moving_token(canvas: Control, member: Dictionary, center: Vector2) -> bool:
	if not _textures.has(str(member.get("id", ""))) or _tiles.is_empty():
		return false
	var tile: Button = _tiles.values().front()
	_draw_token(canvas, member, Rect2(center - tile.size * 0.5, tile.size), false)
	return true


func _draw_token(canvas: Control, member: Dictionary, area: Rect2, threatened: bool) -> void:
	var texture: AtlasTexture = _textures[member.id]
	var basket: bool = member.id == "objective"
	var color := GOLD if basket or member.team == "terrain" else JADE if member.team == "player" else RUST
	var end := area.end
	var middle := area.get_center().x
	var foot := Vector2(middle, end.y - 31.0)
	var allotted_height := maxf(10.0, area.size.y - 37.0) * (0.68 if basket else 1.0)
	var anchor: float = _anchors[member.id]
	var width_at_anchor := texture.get_width() * 2.0 * maxf(anchor, 1.0 - anchor)
	var scale_factor := minf(allotted_height / texture.get_height(), (area.size.x - 14.0) / width_at_anchor)
	var drawing := texture.get_size() * scale_factor
	var rect := Rect2(foot - Vector2(drawing.x * anchor, drawing.y), drawing)
	canvas.draw_set_transform(foot, 0, Vector2(1.0, 0.26))
	canvas.draw_circle(Vector2.ZERO, drawing.x * 0.40, Color(0.12, 0.16, 0.13, 0.45), true, -1.0, true)
	if member.has("cover"):
		canvas.draw_circle(Vector2.ZERO, drawing.x * 0.49, JADE, false, 3.0, true)
	canvas.draw_set_transform(Vector2.ZERO)
	canvas.draw_texture_rect(texture, rect, false, Color.WHITE if int(member.hp) > 0 else Color("#989186b0"))
	var width := minf(120.0, area.size.x - 12.0)
	var plate := Rect2(middle - width * 0.5, end.y - 28.0, width, 23.0)
	canvas.draw_rect(plate, Color(DARK, 0.95))
	canvas.draw_rect(plate, color, false, 1.0)
	var font := canvas.get_theme_default_font()
	var label := "%s %d/%d" % [member.name, int(member.hp), int(member.max_hp)]
	var font_size := 16
	var text_width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	canvas.draw_string(font, Vector2(middle - text_width * 0.5, plate.position.y + 16.0),
		label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, PAPER)
	var amount := clampf(float(member.hp) / float(member.max_hp), 0.0, 1.0)
	canvas.draw_rect(Rect2(plate.position.x, plate.end.y - 3.0, width * amount, 3.0), color)
	if threatened:
		var edge := area.grow(-3.0)
		canvas.draw_rect(edge, THREAT, false, 3.0)
		canvas.draw_line(edge.position, edge.position + Vector2(18.0, 0.0), GOLD, 3.0, true)
