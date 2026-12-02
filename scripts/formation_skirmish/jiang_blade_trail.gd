extends MeshInstance3D

const STYLES := {
	"pierce": {"ink": Color("#b6e9ff"), "start": 0.63, "memory": 0.094},
	"push": {"ink": Color("#b9f3d5"), "start": 0.22, "memory": 0.135},
	"sweep": {"ink": Color("#dec4f7"), "start": 0.11, "memory": 0.17},
	"saber": {"ink": Color("#d6eced"), "start": 0.29, "memory": 0.13},
}
const FIRST_SAMPLE := 0.060
const LAST_SAMPLE := 0.24
const FADE_END := 0.34
const MIN_SAMPLE_INTERVAL := 0.008

var _ribbon := ImmediateMesh.new()
var _style: Dictionary
var _times := PackedFloat32Array()
var _guards := PackedVector3Array()
var _tips := PackedVector3Array()
var _last_phase := 0.0


func _ready() -> void:
	mesh = _ribbon
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	var ink := StandardMaterial3D.new()
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	ink.vertex_color_use_as_albedo = true
	material_override = ink


func start(effect: String) -> void:
	clear()
	_style = STYLES.get(effect, {})


func clear() -> void:
	_style = {}
	_times.clear()
	_guards.clear()
	_tips.clear()
	_last_phase = 0.0
	_ribbon.clear_surfaces()


func is_active() -> bool:
	return not _style.is_empty()


func sample(phase: float, guard: Vector3, tip: Vector3, at_contact := false) -> void:
	if phase < FIRST_SAMPLE:
		return
	var memory: float = _style.memory
	if phase - _last_phase < MIN_SAMPLE_INTERVAL and not at_contact:
		return
	_last_phase = phase
	if phase <= LAST_SAMPLE:
		if not _times.is_empty() and is_equal_approx(phase, _times[-1]):
			_guards[-1] = guard
			_tips[-1] = tip
		else:
			_times.append(phase)
			_guards.append(guard)
			_tips.append(tip)
	while _times.size() > 1 and _times[1] <= phase - memory:
		_times.remove_at(0)
		_guards.remove_at(0)
		_tips.remove_at(0)
	_ribbon.clear_surfaces()
	if _times.size() < 2 or phase >= FADE_END:
		return
	var ink: Color = _style.ink
	var intensity := 1.0 - smoothstep(LAST_SAMPLE, FADE_END, phase)
	_ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for index in _times.size():
		var life := intensity * (1.0 - smoothstep(0.0, memory, phase - _times[index]))
		_ribbon.surface_set_color(Color(ink, 0.04 * life))
		_ribbon.surface_add_vertex(_guards[index].lerp(_tips[index], float(_style.start)))
		_ribbon.surface_set_color(Color(ink.lightened(0.34), 0.83 * life))
		_ribbon.surface_add_vertex(_tips[index])
	_ribbon.surface_end()
