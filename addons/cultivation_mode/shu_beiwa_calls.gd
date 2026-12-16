extends AudioStreamPlayer
## Announcements belong to walking past their stalls, outside the performance.

const CALLS := {
	"dock": preload("res://assets/audio/hangzhou_beiwa/dock.wav"),
	"show": preload("res://assets/audio/hangzhou_beiwa/show.wav")
}

var _zone := ""


func update(street_active: bool, listening: bool, foot_x: float, cues: Array) -> void:
	if not street_active:
		_zone = ""
	if not street_active or not listening:
		if playing:
			stop()
		return
	var next := ""
	for cue: Dictionary in cues:
		var distance := absf(foot_x - float(cue.x))
		if distance < float(cue.radius):
			next = str(cue.id)
			volume_db = lerpf(-8.0, -18.0, distance / float(cue.radius))
			break
	if next == _zone:
		return
	_zone = next
	if next.is_empty():
		stop()
	else:
		stream = CALLS[next]
		play()
