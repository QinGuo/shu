extends Control
## Close views belong to the current performance beat. The Session settles its notes.

signal shadow_finished

const ShadowScreen := preload("res://addons/cultivation_mode/shu_opera_screen.gd")
const STORYTELLER := preload("res://assets/art/hangzhou_beiwa/storyteller.webp")
const GONG := preload("res://assets/audio/street_opera/gong.wav")
const SHADOW_DURATION := 5.6

var _beat: String
var _clock: Dictionary
var _portrait: TextureRect
var _shadow: Node2D
var _gong: AudioStreamPlayer


func setup(beat: String, clock: Dictionary) -> void:
	_beat = beat
	_clock = clock
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if beat.begins_with("story_"):
		_portrait = TextureRect.new()
		_portrait.texture = STORYTELLER
		_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_portrait)
	else:
		_shadow = ShadowScreen.new()
		add_child(_shadow)
		_gong = AudioStreamPlayer.new()
		_gong.stream = GONG
		_gong.volume_db = -13.0
		add_child(_gong)
	resized.connect(_place_show)
	_place_show()
	set_process(beat == "shadow_a" and not shadow_done())


func shadow_done() -> bool:
	return float(_clock.get("shadow_elapsed", 0.0)) >= SHADOW_DURATION


func _place_show() -> void:
	if is_instance_valid(_portrait):
		var extent := Vector2(minf(size.x * 0.64, size.y * 0.86), size.y * 0.61)
		_portrait.position = Vector2((size.x - extent.x) * 0.5, size.y * 0.066)
		_portrait.size = extent
	else:
		var unit := maxf(0.001, minf(size.x / 487.0, size.y * 0.59 / 149.0))
		_shadow.position = Vector2(size.x * 0.5, size.y * 0.664)
		_shadow.scale = Vector2.ONE * unit
		_present_shadow()
	queue_redraw()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	var before := float(_clock.get("shadow_elapsed", 0.0))
	_clock.shadow_elapsed = minf(before + delta, SHADOW_DURATION)
	if before < 0.40 and _clock.shadow_elapsed >= 0.40:
		_gong.play()
	_present_shadow()
	if shadow_done():
		set_process(false)
		shadow_finished.emit()


func _present_shadow() -> void:
	var playhead := float(_clock.get("shadow_elapsed", 0.0)) if _beat == "shadow_a" else SHADOW_DURATION
	_shadow.present(246.0, true, "beiwa_bird", playhead * (3.35 / SHADOW_DURATION))


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.16, 0.12, 0.11, 0.62))
	if is_instance_valid(_portrait):
		var opening := Rect2(_portrait.position, _portrait.size)
		draw_rect(opening.grow(7.0), Color("#4c3425"))
		draw_rect(opening.grow(3.5), Color("#bd9261"), false, 1.5)
	else:
		var unit := _shadow.scale.x
		var frame := Rect2(_shadow.position - Vector2(135, 141) * unit, Vector2(270, 132) * unit)
		draw_rect(frame.grow(5.0), Color("#432e24"))
		draw_rect(frame.grow(2.0), Color("#a27652"), false, 2.0)
