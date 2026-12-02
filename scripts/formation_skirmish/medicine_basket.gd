extends Node3D

const WEAVE := preload("res://scripts/formation_skirmish/basket_weave.gdshader")
const SECTIONS := 24
const BINDING := Color("#635039")
const RIM := Color("#bd9357")
const CLOTH := Color("#3a5958")

var _body: Node3D
var _lid: Node3D
var _contents: Node3D
var _recoil: Node3D


func _ready() -> void:
	_recoil = Node3D.new()
	add_child(_recoil)
	_body = Node3D.new()
	_body.name = "BasketBody"
	_recoil.add_child(_body)
	var weave := ShaderMaterial.new()
	weave.shader = WEAVE
	var profile := PackedVector2Array([Vector2(0.209, 0.05), Vector2(0.260, 0.10),
		Vector2(0.323, 0.22), Vector2(0.331, 0.39), Vector2(0.288, 0.53), Vector2(0.269, 0.57)])
	_part(_body, _basket_shell(profile), weave, Vector3.ZERO)
	_round(_body, 0.246, 0.226, 0.05, 0.067, BINDING)
	_round(_body, 0.265, 0.291, 0.041, 0.548, RIM.darkened(0.17))
	_round(_body, 0.249, 0.237, 0.04, 0.516, Color("#3d3024"))
	_lid = Node3D.new()
	_lid.name = "BasketLid"
	_recoil.add_child(_lid)
	_round(_lid, 0.300, 0.305, 0.046, -0.018, RIM.darkened(0.25))
	_round(_lid, 0.273, 0.299, 0.039, 0.017, RIM)
	_round(_lid, 0.235, 0.273, 0.027, 0.049, RIM.lightened(0.16))
	var handle := TorusMesh.new()
	handle.inner_radius = 0.080
	handle.outer_radius = 0.115
	handle.rings = 16
	handle.ring_segments = 7
	var arch := _part(_lid, handle, _mat(BINDING), Vector3(0, 0.088, 0))
	arch.rotation.x = PI * 0.5
	_box(_lid, Vector3(0.104, 0.012, 0.547), Vector3(0, 0.064, 0), CLOTH)
	for side: float in [-1.0, 1.0]:
		_box(_body, Vector3(0.088, 0.255, 0.024), Vector3(0, 0.286, side * 0.326), CLOTH)
		var strap := _box(_body, Vector3(0.092, 0.204, 0.026), Vector3(0, 0.461, side * 0.298), CLOTH)
		strap.rotation.x = side * -0.33
	_contents = Node3D.new()
	_contents.name = "LoosePackets"
	add_child(_contents)
	for index in 3:
		var point := Vector3(0.31 + index * 0.073, 0.055, -0.10 - index * 0.136)
		var packet := _box(_contents, Vector3(0.145, 0.10, 0.135), point, Color("#bca47b").lightened(index * 0.06))
		packet.rotation.y = -0.43 + index * 0.49
		_box(packet, Vector3(0.034, 0.107, 0.142), Vector3.ZERO, BINDING)
	set_durability(1, 1)


func set_durability(points: int, maximum: int) -> void:
	var lost := 1.0 - clampf(float(points) / maxi(1, maximum), 0.0, 1.0)
	var broken := points <= 0
	_recoil.rotation = Vector3.ZERO
	_body.position = Vector3(-0.15, 0.28, 0.025) if broken else Vector3.ZERO
	_body.rotation.z = 1.20 if broken else lost * 0.12
	_lid.position = Vector3(0.37, 0.063, 0.18) if broken else Vector3(lost * 0.073, 0.579 + lost * 0.045, 0.0)
	_lid.rotation = Vector3(0.18, -0.25, -0.31) if broken else Vector3(0, 0, -lost * 0.37)
	_contents.visible = broken


func react_to_contact(points: int, maximum: int, direction: Vector3, motion: Tween) -> void:
	set_durability(points, maximum)
	var lean := 0.16 if points > 0 else 0.22
	_recoil.rotation = Vector3(direction.z, 0, -direction.x) * lean
	motion.tween_property(_recoil, "rotation", Vector3.ZERO, 0.18).set_trans(Tween.TRANS_SINE)


func _basket_shell(profile: PackedVector2Array) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var order := [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1),
		Vector2i(0, 1), Vector2i(1, 0), Vector2i(1, 1)]
	for band in profile.size() - 1:
		for sector in SECTIONS:
			for corner: Vector2i in order:
				var ring := band + corner.y
				var shape := profile[ring]
				var around := float(sector + corner.x) / SECTIONS
				var radial := Vector3(cos(around * TAU), 0, sin(around * TAU))
				var below := profile[maxi(0, ring - 1)]
				var above := profile[mini(profile.size() - 1, ring + 1)]
				var slope := (above.x - below.x) / (above.y - below.y)
				surface.set_normal((radial - Vector3.UP * slope).normalized())
				surface.set_uv(Vector2(around, (shape.y - profile[0].y) / 0.52))
				surface.add_vertex(radial * shape.x + Vector3.UP * shape.y)
	return surface.commit()


func _round(parent: Node3D, top: float, bottom: float, height: float, y: float, color: Color) -> void:
	var ring := CylinderMesh.new()
	ring.top_radius = top
	ring.bottom_radius = bottom
	ring.height = height
	ring.radial_segments = SECTIONS
	ring.rings = 1
	_part(parent, ring, _mat(color), Vector3.UP * y)


func _box(parent: Node3D, dimensions: Vector3, position_3d: Vector3, color: Color) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = dimensions
	return _part(parent, box, _mat(color), position_3d)


func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material


func _part(parent: Node3D, mesh: Mesh, material: Material, position_3d: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.position = position_3d
	parent.add_child(part)
	return part
