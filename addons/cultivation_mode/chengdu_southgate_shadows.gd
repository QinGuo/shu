extends Node2D
## Pose shadows in source-image space; the camera transform is applied once.
const SHADER = preload("res://addons/cultivation_mode/chengdu_southgate_shadow.gdshader")
const MASK = preload("res://assets/masks/chengdu_southgate/ground.png")
const SOURCE = "res://assets/masks/chengdu_southgate/source.json"
const PARTS = "res://assets/data/dock-corner-shadows.json"
var parts: Array = JSON.parse_string(FileAccess.get_file_as_string(PARTS)).parts
var patches: Dictionary = {}

func present(stage: Node) -> void:
	var ray: Vector3 = -stage.sun.transform.basis.z
	for id: String in stage.actors:
		var actor: Node3D = stage.actors[id]
		if not actor.available:
			continue
		if not patches.has(id):
			var patch := ColorRect.new()
			patch.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var material := ShaderMaterial.new()
			material.shader = SHADER
			material.set_shader_parameter("ground_mask",MASK)
			patch.material = material
			add_child(patch)
			patches[id] = patch
		var segments := PackedVector4Array()
		var radii := PackedFloat32Array()
		var bounds := Rect2(actor.ground,Vector2.ONE)
		for part: Array in parts:
			var pair: Array[Vector2] = []
			for bone_name: String in [str(part[0]),str(part[1])]:
				var bone: int = actor.skeleton.find_bone(bone_name)
				var point: Vector3 = actor.transform*actor._bone_position(bone)
				if bone_name=="head": point.y += 0.12
				var at := point-ray*(maxf(point.y,0.0)/minf(ray.y,-0.12))
				var p := Vector2(at.x*stage.PIXELS,at.z*sin(PI/4)*stage.PIXELS)
				p = actor.ground+(p-actor.ground).limit_length(68.0)
				pair.append(p)
				bounds = bounds.expand(p)
			segments.append(Vector4(pair[0].x,pair[0].y,pair[1].x,pair[1].y))
			radii.append(float(part[2])*stage.PIXELS/80.0)
		var count := segments.size()
		segments.resize(16)
		radii.resize(16)
		bounds = bounds.grow(9.0)
		var patch: ColorRect = patches[id]
		patch.position = bounds.position
		patch.size = bounds.size
		patch.visible = actor.visible
		patch.material.set_shader_parameter("origin",bounds.position)
		patch.material.set_shader_parameter("extent",bounds.size)
		patch.material.set_shader_parameter("segments",segments)
		patch.material.set_shader_parameter("radii",radii)
		patch.material.set_shader_parameter("count",count)
