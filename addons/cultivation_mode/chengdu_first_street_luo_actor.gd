extends Node
## Native 2D rigs rendered into the existing billboards/depth pass, not new 3D models.
const Pair = preload("res://addons/cultivation_mode/luo_lifestyle_pair.gd")
const SKIN_SHADER = preload("res://addons/cultivation_mode/chengdu_first_street_citizen_gait.gdshader")
var pair: Node2D
var chef_view: SubViewport
var cat_view: SubViewport
var chef_sprite: Sprite3D
var cat_sprite: Sprite3D
var stage: Node
var last_time := -1.0

func setup(host: Node) -> void:
	stage=host
	pair=Pair.new()
	add_child(pair)
	pair.configure("cat")
	chef_view=_view(Vector2i(256,320))
	cat_view=_view(Vector2i(192,176))
	pair.remove_child(pair.chef)
	chef_view.add_child(pair.chef)
	pair.chef.position=Vector2(105,302)
	pair.remove_child(pair.companion)
	cat_view.add_child(pair.companion)
	pair.companion.position=Vector2(88,153)
	var cook: Node3D=stage.painted_citizens.cook
	var pixel_size: float=56.0*float(cook.profile.height)/340.0/stage.PIXELS
	chef_sprite=_sprite(chef_view,Vector2(105,302),pixel_size,cook)
	cat_sprite=_sprite(cat_view,Vector2(88,153),pixel_size,stage.cat)

func _view(dimensions: Vector2i) -> SubViewport:
	var view:=SubViewport.new()
	view.size=dimensions
	view.transparent_bg=true
	view.disable_3d=true
	view.world_2d=World2D.new()
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(view)
	return view

func _sprite(view: SubViewport, foot: Vector2, pixel_size: float, parent: Node3D) -> Sprite3D:
	var sprite:=Sprite3D.new()
	sprite.name="LuoNative2DSprite" if parent!=stage.cat else "CatNative2DSprite"
	sprite.texture=view.get_texture()
	sprite.pixel_size=pixel_size
	sprite.offset=Vector2(view.size.x*.5-foot.x,foot.y-view.size.y*.5)
	sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material:=ShaderMaterial.new()
	material.shader=SKIN_SHADER
	material.set_shader_parameter("art_texture",view.get_texture())
	sprite.material_override=material
	sprite.visible=false
	parent.add_child(sprite)
	return sprite

func present(life: RefCounted) -> void:
	var observer: RefCounted=life.citizens.luo
	var cook: Node3D=stage.painted_citizens.cook
	var show_chef: bool=observer.native_cook()
	var show_cat: bool=observer.native_cat()
	chef_sprite.visible=show_chef
	cat_sprite.visible=show_cat
	cook.sprite.visible=not show_chef
	cook.activity_bounds=Rect2()
	stage.cat.sprite.visible=not show_cat
	if show_chef:
		var scale_factor: float=56.0*float(cook.profile.height)/340.0
		cook.activity_bounds=Rect2(cook.live_point+Vector2(-90,-264.3)*scale_factor,Vector2(225,264.6)*scale_factor).grow(3)
	if not show_chef and not show_cat:return
	var time: float=0.0 if observer.phase in ["greet","attention"] else observer.pose_time
	if not is_equal_approx(last_time,time):
		pair.sample(time)
		last_time=time
		chef_view.render_target_update_mode=SubViewport.UPDATE_ONCE
		cat_view.render_target_update_mode=SubViewport.UPDATE_ONCE
