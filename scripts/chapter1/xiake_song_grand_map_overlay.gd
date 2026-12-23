extends PanelContainer
class_name XiakeSongGrandMapOverlay

## 宋代山河大地图（《山河舆图 · 宋境九州》）：
##  - 融合《禹迹图》计里画方古舆图与《千里江山图》青绿设色 × 写实地形底图
##  - 支持滚轮/按钮缩放（1.0x~2.0x）、拖拽漫览、四路分域聚焦、动态江舟水路驿道
##  - 收录 8 处宋代州府/山门地标与风物考据，支持驻留人物志直达与一键启程跳转

signal closed()
signal travel_requested(action_id: String)
signal open_cast_character_requested(char_id: String)

const MAP_TEX_PATH := "res://assets/art/xiake_ui/song_dynasty_grand_map.webp"
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")

const PAPER := Color(0.969, 0.945, 0.890, 0.96)
const PAPER_CARD := Color(0.980, 0.960, 0.914, 0.92)
const INK := Color("#231c16")
const MUTED := Color("#5a5248")
const JADE := Color("#1f5a47")
const JADE_LIGHT := Color("#2d7860")
const CRIMSON := Color("#8c2d20")
const GOLD := Color("#c69745")

const REGIONS: Array[Dictionary] = [
	{"id": "all", "label": "全境总览", "center": Vector2(0.50, 0.50), "zoom": 1.00},
	{"id": "shu", "label": "川峡蜀中", "center": Vector2(0.22, 0.52), "zoom": 1.75},
	{"id": "jinghu", "label": "江汉三峡", "center": Vector2(0.52, 0.46), "zoom": 1.65},
	{"id": "jiangnan", "label": "吴越江南", "center": Vector2(0.79, 0.57), "zoom": 1.85},
]

const LANDMARKS: Array[Dictionary] = [
	{
		"id": "shushan",
		"name": "蜀山 · 问天峰",
		"short": "蜀山山门",
		"seal": "蜀山",
		"prefecture": "川峡 · 蜀山剑派",
		"region": "shu",
		"uv": Vector2(0.135, 0.435),
		"accent": Color("#2d6355"),
		"terrain_note": "雪岭松崖 · 高程两千四百丈",
		"lore": "背靠川西雪岭、远望平川的清修古观。山门听雨廊终年云雾轻绕，松风阵与问天剑台分立南北，正是江砚秋拜入师门、四季习武的根本之地。",
		"chars": [
			{"id": "jiang", "name": "江砚秋"},
			{"id": "ye_zhixian", "name": "叶知闲"},
			{"id": "tinglan", "name": "沈听岚"},
			{"id": "xiaotang", "name": "唐小棠"},
			{"id": "yunzhou", "name": "顾云舟"},
		],
		"map_enter_label": "▶ 进入蜀山山门",
		"map_alt_label": "问天剑坛战",
		"primary": {"id": "enter_shushan", "label": "★ 启程 · 进入蜀山四季山门"},
		"secondary": {"id": "battle_shushan", "label": "问天剑坛 3D 宗师试剑"},
	},
	{
		"id": "chengdu",
		"name": "成都府 · 锦官城",
		"short": "成都府",
		"seal": "益州",
		"prefecture": "成都府路首府 · 天府锦里",
		"region": "shu",
		"uv": Vector2(0.185, 0.525),
		"accent": Color("#8c2d20"),
		"terrain_note": "川西平川 · 锦水环郭五十四坊",
		"lore": "两宋西南第一大都会，城垣方整、市井兴盛。锦里醉仙居灯火通明，蜀锦与茶马行商云集；万里桥头夜泊蜀舟，亦是祝红缨与西川刀主陆沉舟立足所在。",
		"chars": [
			{"id": "hongying", "name": "祝红缨"},
			{"id": "lu_chenzhou", "name": "陆沉舟"},
			{"id": "su_ahe", "name": "苏阿禾"},
			{"id": "luo_songnian", "name": "罗松年"},
		],
		"map_enter_label": "▶ 进入成都城",
		"map_alt_label": "万里桥试剑",
		"primary": {"id": "city_chengdu", "label": "★ 入城 · 漫游成都五十四坊与巴蜀风物"},
		"secondary": {"id": "open_chengdu_chronicle", "label": "★ 成都总志 · 巴蜀风物（十景剧情×试剑）"},
	},
	{
		"id": "qingcheng",
		"name": "青城山 · 论剑塔",
		"short": "青城论剑塔",
		"seal": "青城",
		"prefecture": "成都府路 · 永康青城山",
		"region": "shu",
		"uv": Vector2(0.155, 0.605),
		"accent": Color("#6e4c2a"),
		"terrain_note": "青城三十六峰 · 幽林古观",
		"lore": "素以「青城天下幽」闻名，松竹交翠间立有九层古论剑塔，为巴蜀道门与川中剑客较技试心之所；近年戏台诡客莫笑生亦常隐踪于此间古道。",
		"chars": [
			{"id": "moxiaosheng", "name": "莫笑生"},
			{"id": "uncle_guantao", "name": "余观涛"},
		],
		"map_enter_label": "▶ 进入青城山门",
		"map_alt_label": "论剑九层塔",
		"primary": {"id": "battle_qingcheng", "label": "★ 试锋 · 青城山门 3D 对决"},
		"secondary": {"id": "open_tower", "label": "登临青城论剑九层塔"},
	},
	{
		"id": "three_gorges",
		"name": "三峡 · 出蜀水道",
		"short": "三峡水道",
		"seal": "三峡",
		"prefecture": "峡江要道 · 大江东去",
		"region": "jinghu",
		"uv": Vector2(0.425, 0.485),
		"accent": Color("#3c5c6e"),
		"terrain_note": "绝壁束江 · 东出巴蜀第一门户",
		"lore": "蜀江破绝壁东下，江流迅急、云岚锁谷，自古为出蜀入楚必经天险。过此峡口，便由川蜀盆地直入江汉江湖，开启出蜀名宿之战。",
		"chars": [
			{"id": "jinjiang_archer", "name": "锦江神射手"},
		],
		"map_enter_label": "▶ 进入三峡栈道",
		"map_alt_label": "出蜀江湖卷",
		"primary": {"id": "battle_three_gorges", "label": "★ 闯关 · 峡江绝壁 3D 试锋"},
		"secondary": {"id": "open_ch2", "label": "展开出蜀入江湖长卷"},
	},
	{
		"id": "kaifeng",
		"name": "东京 · 开封府",
		"short": "东京开封",
		"seal": "东京",
		"prefecture": "京城古路 · 大河都会",
		"region": "jinghu",
		"uv": Vector2(0.625, 0.250),
		"accent": Color("#996d28"),
		"terrain_note": "中原大川 · 运河舟船总汇",
		"lore": "北宋旧京所在，水路商船四通八达，州桥夜市与相国寺名震天下。虽南北风云多变，朝野秘档与天衡阁诸多武林掌故仍溯源于此，可于人物志中详览因果。",
		"chars": [
			{"id": "xiaozhige", "name": "萧止戈"},
			{"id": "boss_xuanxiao", "name": "玄霄"},
		],
		"map_enter_label": "▶ 进入东京街市",
		"map_alt_label": "世纪公园",
		"primary": {"id": "battle_kaifeng", "label": "★ 试锋 · 东京州桥 3D 夜市战"},
		"secondary": {"id": "open_park", "label": "漫游世纪公园全角色彩蛋"},
	},
	{
		"id": "dongting",
		"name": "洞庭 · 江汉水渡",
		"short": "洞庭水渡",
		"seal": "江汉",
		"prefecture": "江汉北路 · 八百里洞庭",
		"region": "jinghu",
		"uv": Vector2(0.545, 0.640),
		"accent": Color("#2a6868"),
		"terrain_note": "江汉大泽 · 渔舟帆影千里",
		"lore": "汇聚大江百川的开阔水渡，茶肆商船南来北往。各路游侠过此多在茶楼悬帖比剑，可随时揭取今日「每日蜀山试剑帖」一较高下。",
		"chars": [
			{"id": "tea_doctor", "name": "清溪茶博士"},
		],
		"map_enter_label": "▶ 进入洞庭水阁",
		"map_alt_label": "每日试剑帖",
		"primary": {"id": "battle_dongting", "label": "★ 试剑 · 洞庭烟雨 3D 水阁战"},
		"secondary": {"id": "open_daily_trial", "label": "揭榜今日江湖试剑帖"},
	},
	{
		"id": "cangxuan_altar",
		"name": "江南 · 苍玄古坛",
		"short": "苍玄古坛",
		"seal": "古坛",
		"prefecture": "江南东路 · 云海青石坛",
		"region": "jiangnan",
		"uv": Vector2(0.715, 0.620),
		"accent": Color("#463866"),
		"terrain_note": "江南群峰 · 古剑篆石台",
		"lore": "隐于江南东南深山云海中的前朝剑坛遗址，青石方台刻有古剑阵纹，为苍玄剑主与天衡尊者萧止戈决战试锋之境。可在自由沙盘随时自选敌阵开战。",
		"chars": [
			{"id": "xiaozhige", "name": "萧止戈"},
			{"id": "boss_cangyuan", "name": "苍玄剑主"},
		],
		"map_enter_label": "▶ 进入苍玄古坛",
		"map_alt_label": "自由沙盘阵",
		"primary": {"id": "battle_cangxuan", "label": "★ 决战 · 苍玄古坛 3D 云海战"},
		"secondary": {"id": "open_sandbox_altar", "label": "自由演武沙盘自选敌阵"},
	},
	{
		"id": "hangzhou",
		"name": "临安府 · 杭州西湖",
		"short": "临安杭州",
		"seal": "临安",
		"prefecture": "吴越西路首府 · 钱塘西湖",
		"region": "jiangnan",
		"uv": Vector2(0.865, 0.575),
		"accent": Color("#1d5a48"),
		"terrain_note": "钱塘江口 · 三面云山一面城",
		"lore": "太湖以南、钱塘江潮涌之处，西湖断桥烟柳与涌金门书坊茶肆诗画相映。孤山梅林藏有旧书秘卷，正是林楚汐执伞听雨、听剑楼主谢清秋约战之地。",
		"chars": [
			{"id": "chuxi", "name": "林楚汐"},
			{"id": "xie_qingqiu", "name": "谢清秋"},
			{"id": "xihu_musician", "name": "西湖琴剑客"},
			{"id": "uncle_liu", "name": "柳叔"},
		],
		"map_enter_label": "▶ 进入杭州城",
		"map_alt_label": "断桥烟雨战",
		"primary": {"id": "city_hangzhou", "label": "★ 入城 · 漫游杭州城与西湖十景"},
		"secondary": {"id": "open_westlake_ten_views", "label": "★ 西湖十景 · 游剑志（十景剧情×试剑）"},
	},
	{
		"id": "tianheng_summit",
		"name": "天衡绝顶 · 归寂封剑台",
		"short": "天衡绝顶",
		"seal": "天衡",
		"prefecture": "川北云顶 · 归寂封剑台",
		"region": "shu",
		"uv": Vector2(0.285, 0.375),
		"accent": Color("#6e5329"),
		"terrain_note": "云雾绝壁 · 封剑双碑残阵",
		"lore": "天衡盟最高处，玄铁重剑与青城幻相在此正面对撞。破除归寂封剑大阵后，莫笑生裂瓷卸面、萧止戈读完北境急报方悟人间脊梁所在。",
		"chars": [
			{"id": "xiaozhige", "name": "萧止戈"},
			{"id": "moxiaosheng", "name": "莫笑生"},
			{"id": "ye_zhixian", "name": "叶知闲"},
		],
		"map_enter_label": "▶ 决战天衡绝顶",
		"map_alt_label": "终局演剧",
		"primary": {"id": "launch_tianheng_summit", "label": "★ 登顶 · 决战天衡归寂封剑台"},
		"secondary": {"id": "drama_tianheng_summit", "label": "观看天衡双煞剑心终问演剧"},
	},
	{
		"id": "north_pass",
		"name": "雁门北关 · 风雪边塞",
		"short": "雁门北关",
		"seal": "北关",
		"prefecture": "北境边关 · 铁兵风雪石城",
		"region": "jinghu",
		"uv": Vector2(0.515, 0.175),
		"accent": Color("#3b4f6e"),
		"terrain_note": "雪岭大关 · 边陲石墙战烟",
		"lore": "朝堂权贵坐大、塞外铁兵陈兵压境之最后防线。萧止戈负无锋重剑独护关门，莫笑生撕碎密函暗助奇袭，江砚秋携红缨楚汐共赴北境终章合战。",
		"chars": [
			{"id": "xiaozhige", "name": "萧止戈"},
			{"id": "moxiaosheng", "name": "莫笑生"},
			{"id": "hongying", "name": "祝红缨"},
			{"id": "chuxi", "name": "林楚汐"},
		],
		"map_enter_label": "▶ 赴援雁门北关",
		"map_alt_label": "北境演剧",
		"primary": {"id": "launch_north_pass", "label": "★ 赴援 · 雁门北关终章合战"},
		"secondary": {"id": "drama_north_pass", "label": "观看北境风雪并肩演剧"},
	},
]

const ROUTES: Array[Array] = [
	["shushan", "chengdu"],
	["shushan", "qingcheng"],
	["shushan", "tianheng_summit"],
	["qingcheng", "chengdu"],
	["chengdu", "tianheng_summit"],
	["chengdu", "three_gorges"],
	["three_gorges", "dongting"],
	["dongting", "cangxuan_altar"],
	["cangxuan_altar", "hangzhou"],
	["dongting", "kaifeng"],
	["kaifeng", "north_pass"],
	["kaifeng", "hangzhou"],
]

const CLUE_WALL_ITEMS: Array[Dictionary] = [
	{"id": "clue_playbill", "flag": "villain_moxiaosheng_1_done", "title": "绯红署名戏本", "source": "成都 · 锦里古戏台", "excerpt": "莫笑生提前寄到江砚秋手中的杂剧戏本，字字直指名门私藏抚济银旧账。"},
	{"id": "clue_fire_ash", "flag": "villain_moxiaosheng_2_done", "title": "清规堂残灰录", "source": "青城 · 听雨来讯", "excerpt": "叶知闲听闻「残戏客」三字沉吟叹息：松风快手融进变脸，皆起于那场清规堂旧火。"},
	{"id": "clue_iron_token", "flag": "heroine_hongying_2_done", "title": "古蜀青铜玄铁令", "source": "成都 · 祝红缨", "excerpt": "市井泼辣女掌柜腰间隐现前朝「赤卫军」军令，暗中抚养上千边关阵亡遗孤。"},
	{"id": "clue_tianxin_book", "flag": "heroine_chuxi_3_done", "title": "伞骨《天心剑谱》", "source": "杭州 · 听雨阁", "excerpt": "刻在青荷油纸伞骨与记忆里的末代剑卷，遇敌危难时首度抽出「清澜」古剑。"},
	{"id": "clue_will_scroll", "flag": "villain_xiaozhige_4_done", "title": "功成自废绝笔书", "source": "天衡绝顶", "excerpt": "萧止戈早已立好遗书：归寂大阵功成之日便自废武功伏法领责，独背骂名换无兵戈。"},
	{"id": "clue_north_dispatch", "flag": "ch2_tianheng_summit_won", "title": "北境加急军报", "source": "雁门北关急使", "excerpt": "失却江湖侠气制衡后朝堂权贵坐大、塞外铁兵陈兵关下，唯有重聚双城群侠共守山河。"},
]

const MAIN_BOAT_PATH := ["chengdu", "three_gorges", "dongting", "cangxuan_altar", "hangzhou"]

var _selected_id: String = "chengdu"
var _active_region_id: String = "all"
var _show_grid: bool = true
var _lore_visible: bool = true
var _zoom: float = 1.0
var _target_zoom: float = 1.0
var _focus_uv: Vector2 = Vector2(0.50, 0.50)
var _target_focus_uv: Vector2 = Vector2(0.50, 0.50)
var _dragging: bool = false
var _drag_moved: bool = false
var _last_pin_click_ms: int = 0
var _last_pin_click_id: String = ""
var _elapsed: float = 0.0
var _flags: Dictionary = {}
var _ch2_prog: Dictionary = {}
var _ch3_prog: Dictionary = {}
var _clue_wall_open: bool = false

var _map_tex: Texture2D
var _viewport_clip: Control
var _map_stage: Control
var _map_tex_rect: TextureRect
var _drawer: _MapCanvasDrawer
var _pin_btns: Dictionary = {}
var _region_btns: Dictionary = {}
var _grid_btn: Button
var _toggle_lore_btn: Button
var _clue_wall_btn: Button
var _clue_wall_panel: PanelContainer
var _zoom_lbl: Label
var _lore_panel: PanelContainer
var _lore_scroll_box: VBoxContainer
var _quick_enter_card: PanelContainer
var _quick_enter_btn: Button
var _quick_alt_btn: Button


func _init() -> void:
	name = "XiakeSongGrandMapOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_as_relative = false
	z_index = 1380
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.11, 0.10, 0.08, 0.88)
	add_theme_stylebox_override("panel", bg)


func _ready() -> void:
	set_process(true)
	if not resized.is_connected(_relayout_map_stage):
		resized.connect(_relayout_map_stage)


func selected_landmark_id() -> String:
	return _selected_id


func is_grid_enabled() -> bool:
	return _show_grid


func is_lore_panel_visible() -> bool:
	return _lore_visible


func present(theme_res: Theme = null, initial_landmark := "chengdu", state_flags: Dictionary = {}, ch2_prog: Dictionary = {}, ch3_prog: Dictionary = {}) -> void:
	_flags = state_flags.duplicate(true)
	_ch2_prog = ch2_prog.duplicate(true)
	_ch3_prog = ch3_prog.duplicate(true)
	if theme_res != null:
		theme = theme_res
	if not initial_landmark.is_empty() and not _landmark_by_id(initial_landmark).is_empty():
		_selected_id = initial_landmark
	if ResourceLoader.exists(MAP_TEX_PATH):
		_map_tex = load(MAP_TEX_PATH) as Texture2D
	_build_ui()
	_select_landmark(_selected_id, false)
	call_deferred("_relayout_map_stage")


func _clue_collected_count() -> int:
	var n := 0
	for item: Dictionary in CLUE_WALL_ITEMS:
		var flg := str(item.get("flag", ""))
		if not flg.is_empty() and (bool(_flags.get(flg, false)) or (flg == "ch2_tianheng_summit_won" and bool(_ch2_prog.get("tianheng_summit_won", false)))):
			n += 1
	return n


func _mystery_badge_for(landmark_id: String) -> Dictionary:
	match landmark_id:
		"chengdu":
			if not bool(_flags.get("villain_moxiaosheng_1_done", false)):
				return {"text": "戏本未破", "urgent": true, "action_id": "villain_arc_chengdu", "action_label": "★ 追查成都戏本暗线 ▶"}
			if not bool(_flags.get("villain_xiaozhige_3_done", false)):
				return {"text": "焦土暗线", "urgent": true, "action_id": "villain_arc_chengdu", "action_label": "★ 继续追查成都双煞线索 ▶"}
			return {"text": "戏局已明", "urgent": false, "action_id": "", "action_label": ""}
		"hangzhou":
			if not bool(_flags.get("villain_xiaozhige_1_done", false)):
				return {"text": "密令风声", "urgent": true, "action_id": "villain_arc_hangzhou", "action_label": "★ 追查杭州天衡密探 ▶"}
			if not bool(_flags.get("villain_moxiaosheng_3_done", false)):
				return {"text": "瓦舍二选", "urgent": true, "action_id": "villain_arc_hangzhou", "action_label": "★ 赴断桥瓦舍破局 ▶"}
			return {"text": "雨雾初散", "urgent": false, "action_id": "", "action_label": ""}
		"qingcheng":
			return {
				"text": "清规旧灰" if not bool(_flags.get("villain_moxiaosheng_4_done", false)) else "幻相既破",
				"urgent": not bool(_flags.get("villain_moxiaosheng_4_done", false)),
				"action_id": "battle_qingcheng",
				"action_label": "★ 赴青城山门破「残戏客」 ▶",
			}
		"tianheng_summit":
			var th_won := bool(_flags.get("ch2_tianheng_summit_won", false)) or bool(_ch2_prog.get("tianheng_summit_won", false))
			return {
				"text": "封剑已破" if th_won else "双煞终战",
				"urgent": not th_won,
				"action_id": "drama_tianheng_summit",
				"action_label": "★ 登顶演剧 · 破除归寂封剑台 ▶" if not th_won else "★ 重温天衡终战演剧 ▶",
			}
		"north_pass":
			var np_won := bool(_flags.get("ch3_north_pass_won", false)) or ("ch3_north_pass_finale" in (_ch3_prog.get("cleared", []) as Array))
			return {
				"text": "北境既安" if np_won else "边关告急",
				"urgent": not np_won,
				"action_id": "drama_north_pass",
				"action_label": "★ 启程赴援雁门北关 ▶" if not np_won else "★ 重温雁门并肩演剧 ▶",
			}
	return {}


func toggle_clue_wall() -> void:
	_clue_wall_open = not _clue_wall_open
	if is_instance_valid(_clue_wall_panel):
		_clue_wall_panel.visible = _clue_wall_open
	if is_instance_valid(_clue_wall_btn):
		var c_cnt := _clue_collected_count()
		_clue_wall_btn.text = ("收起线索墙 (%d/6)" if _clue_wall_open else "江湖线索墙 (%d/6)") % c_cnt


func focus_region(region_id: String) -> void:
	for r: Dictionary in REGIONS:
		if str(r.get("id", "")) == region_id:
			_active_region_id = region_id
			_target_focus_uv = r.get("center", Vector2(0.50, 0.50)) as Vector2
			_target_zoom = float(r.get("zoom", 1.0))
			_refresh_region_buttons()
			return


func toggle_grid() -> void:
	_show_grid = not _show_grid
	if is_instance_valid(_grid_btn):
		_grid_btn.text = "计里画方：开" if _show_grid else "计里画方：关"
	if is_instance_valid(_drawer):
		_drawer.show_grid = _show_grid
		_drawer.queue_redraw()


func toggle_lore_panel() -> void:
	_lore_visible = not _lore_visible
	if is_instance_valid(_lore_panel):
		_lore_panel.visible = _lore_visible
	if is_instance_valid(_toggle_lore_btn):
		_toggle_lore_btn.text = "收起图经" if _lore_visible else "展开图经"
	call_deferred("_relayout_map_stage")


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var ek := event as InputEventKey
		if ek.pressed and not ek.echo and ek.keycode in [KEY_ESCAPE, KEY_M]:
			closed.emit()
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible:
		return
	_elapsed += delta
	var changed := false
	if absf(_zoom - _target_zoom) > 0.002 or _focus_uv.distance_to(_target_focus_uv) > 0.0005:
		var k := minf(1.0, delta * 10.0)
		_zoom = lerpf(_zoom, _target_zoom, k)
		_focus_uv = _focus_uv.lerp(_target_focus_uv, k)
		changed = true
	if changed:
		_relayout_map_stage()
	if is_instance_valid(_drawer):
		_drawer.anim_time = _elapsed
		_drawer.queue_redraw()


func _style(bg: Color, border: Color, bw := 1, rad := 8, pad_h := 12, pad_v := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	s.content_margin_left = float(pad_h)
	s.content_margin_right = float(pad_h)
	s.content_margin_top = float(pad_v)
	s.content_margin_bottom = float(pad_v)
	return s


func _lbl(txt: String, fs: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _btn(txt: String, nm: String, cb: Callable, accent := false, fs := 13, h_px := 32) -> Button:
	var b := Button.new()
	b.name = nm
	b.text = txt
	b.custom_minimum_size.y = float(h_px)
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", fs)
	var bg := CRIMSON if accent else PAPER_CARD
	var hov := CRIMSON.lightened(0.12) if accent else Color("#eae2cf")
	var brd := Color("#ffe29a") if accent else GOLD
	var fcol := Color("#fff8e8") if accent else INK
	b.add_theme_stylebox_override("normal", _style(bg, brd, 1, 6, 10, 4))
	b.add_theme_stylebox_override("hover", _style(hov, Color("#ffe596") if accent else CRIMSON, 1, 6, 10, 4))
	b.add_theme_stylebox_override("pressed", _style(hov, CRIMSON, 2, 6, 10, 4))
	for cn: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(cn, fcol)
	b.pressed.connect(cb)
	return b


func _build_ui() -> void:
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()
	_pin_btns.clear()
	_region_btns.clear()

	var outer_m := MarginContainer.new()
	outer_m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		outer_m.add_theme_constant_override(side, 14)
	add_child(outer_m)

	var frame := PanelContainer.new()
	frame.name = "SongMapOuterFrame"
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	frame.add_theme_stylebox_override("panel", _style(PAPER, GOLD, 2, 12, 12, 10))
	outer_m.add_child(frame)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 8)
	frame.add_child(root_v)

	# 1. Header Row: Song Map Seal, Title, 4 Region Tabs, Grid Toggle, Collapse Lore, Close
	var hdr := HBoxContainer.new()
	hdr.name = "SongMapHeaderRow"
	hdr.add_theme_constant_override("separation", 8)
	root_v.add_child(hdr)

	var seal := PanelContainer.new()
	seal.add_theme_stylebox_override("panel", _style(CRIMSON, Color("#e4c37b"), 1, 4, 8, 3))
	seal.add_child(_lbl("宋图", 15, Color("#fff7e4")))
	hdr.add_child(seal)

	hdr.add_child(_lbl("山河舆图 · 宋境九州", 20, INK))
	hdr.add_child(_lbl("青绿手绘 × 写实地形", 14, MUTED))

	for r: Dictionary in REGIONS:
		var rid := str(r.get("id", ""))
		var rb := _btn(str(r.get("label", "")), "SongMapRegionBtn_" + rid, func() -> void:
			WuxiaUiSfx.play(self, "page_turn", -6.0)
			focus_region(rid)
		, false, 12, 30)
		hdr.add_child(rb)
		_region_btns[rid] = rb

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(sp)

	_grid_btn = _btn("计里画方：开" if _show_grid else "计里画方：关", "SongMapGridBtn", func() -> void:
		WuxiaUiSfx.play(self, "ui_tick", -7.0)
		toggle_grid()
	, false, 12, 30)
	hdr.add_child(_grid_btn)

	_clue_wall_btn = _btn("江湖线索墙 (%d/6)" % _clue_collected_count(), "GrandMapClueWallBtn", func() -> void:
		WuxiaUiSfx.play(self, "page_turn", -6.0)
		toggle_clue_wall()
	, false, 12, 30)
	hdr.add_child(_clue_wall_btn)

	_toggle_lore_btn = _btn("收起图经" if _lore_visible else "展开图经", "SongMapToggleLoreBtn", func() -> void:
		WuxiaUiSfx.play(self, "page_turn", -6.0)
		toggle_lore_panel()
	, false, 12, 30)
	hdr.add_child(_toggle_lore_btn)

	hdr.add_child(_btn("合上舆图 [Esc/M]", "SongMapCloseBtn", func() -> void:
		WuxiaUiSfx.play(self, "ui_tick", -6.0)
		closed.emit()
	, true, 12, 30))

	# 2. Body Split: Interactive Map Canvas (Left) + Lore & Travel Scroll (Right)
	var body_h := HBoxContainer.new()
	body_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_h.add_theme_constant_override("separation", 10)
	root_v.add_child(body_h)

	var map_border := PanelContainer.new()
	map_border.name = "SongMapCanvasFrame"
	map_border.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_border.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_border.add_theme_stylebox_override("panel", _style(Color("#252019"), GOLD, 2, 8, 2, 2))
	body_h.add_child(map_border)

	_viewport_clip = Control.new()
	_viewport_clip.name = "SongMapViewportClip"
	_viewport_clip.clip_contents = true
	_viewport_clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_viewport_clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_viewport_clip.mouse_filter = Control.MOUSE_FILTER_STOP
	_viewport_clip.mouse_default_cursor_shape = Control.CURSOR_DRAG
	_viewport_clip.gui_input.connect(_on_map_gui_input)
	_viewport_clip.resized.connect(_relayout_map_stage)
	map_border.add_child(_viewport_clip)

	_map_stage = Control.new()
	_map_stage.name = "SongMapStage"
	_map_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_viewport_clip.add_child(_map_stage)

	_map_tex_rect = TextureRect.new()
	_map_tex_rect.name = "SongMapBackdrop"
	_map_tex_rect.texture = _map_tex
	_map_tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_map_tex_rect.stretch_mode = TextureRect.STRETCH_SCALE
	_map_tex_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_map_tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map_stage.add_child(_map_tex_rect)

	_drawer = _MapCanvasDrawer.new()
	_drawer.name = "SongMapVectorOverlay"
	_drawer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_drawer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_drawer.landmarks = LANDMARKS
	_drawer.routes = ROUTES
	_drawer.boat_path = MAIN_BOAT_PATH
	_drawer.selected_id = _selected_id
	_drawer.show_grid = _show_grid
	_drawer.draw_font = get_theme_default_font()
	_map_stage.add_child(_drawer)

	for lm: Dictionary in LANDMARKS:
		var lid := str(lm.get("id", ""))
		var pbtn := _make_pin_button(lm)
		_map_stage.add_child(pbtn)
		_pin_btns[lid] = pbtn

	_quick_enter_card = PanelContainer.new()
	_quick_enter_card.name = "SongMapQuickEnterCard"
	_quick_enter_card.z_index = 11
	_quick_enter_card.add_theme_stylebox_override("panel", _style(Color(0.98, 0.95, 0.89, 0.96), GOLD, 2, 8, 6, 4))
	_map_stage.add_child(_quick_enter_card)

	var qe_row := HBoxContainer.new()
	qe_row.add_theme_constant_override("separation", 5)
	_quick_enter_card.add_child(qe_row)
	_quick_enter_btn = _btn("▶ 进入场景", "SongMapMapEnterBtn", func() -> void:
		activate_landmark(_selected_id, false)
	, true, 12, 26)
	qe_row.add_child(_quick_enter_btn)
	_quick_alt_btn = _btn("", "SongMapMapAltBtn", func() -> void:
		activate_landmark(_selected_id, true)
	, false, 11, 26)
	qe_row.add_child(_quick_alt_btn)

	# Map Bottom Controls Strip
	var map_ctrl_bar := PanelContainer.new()
	map_ctrl_bar.name = "SongMapControlsBar"
	map_ctrl_bar.anchor_left = 0.0
	map_ctrl_bar.anchor_right = 0.0
	map_ctrl_bar.anchor_top = 1.0
	map_ctrl_bar.anchor_bottom = 1.0
	map_ctrl_bar.offset_left = 10.0
	map_ctrl_bar.offset_right = 640.0
	map_ctrl_bar.offset_top = -42.0
	map_ctrl_bar.offset_bottom = -8.0
	map_ctrl_bar.add_theme_stylebox_override("panel", _style(Color(0.97, 0.94, 0.88, 0.90), GOLD, 1, 8, 8, 3))
	_viewport_clip.add_child(map_ctrl_bar)

	var mc_row := HBoxContainer.new()
	mc_row.add_theme_constant_override("separation", 6)
	map_ctrl_bar.add_child(mc_row)
	mc_row.add_child(_lbl("点击地标选定 · 再点或按「进入」直达场景 · 拖动漫览", 13, INK))
	mc_row.add_child(_btn("放大 +", "SongMapZoomInBtn", func() -> void: _adjust_zoom(0.25), false, 11, 24))
	mc_row.add_child(_btn("缩小 -", "SongMapZoomOutBtn", func() -> void: _adjust_zoom(-0.25), false, 11, 24))
	mc_row.add_child(_btn("复位全图", "SongMapResetViewBtn", func() -> void: focus_region("all"), false, 11, 24))
	_zoom_lbl = _lbl("1.0x", 13, CRIMSON)
	mc_row.add_child(_zoom_lbl)

	# Clue Wall Drawer ("江湖密卷 · 戏本与北境急报")
	_clue_wall_panel = PanelContainer.new()
	_clue_wall_panel.name = "GrandMapClueWallPanel"
	_clue_wall_panel.visible = _clue_wall_open
	_clue_wall_panel.z_index = 25
	_clue_wall_panel.anchor_left = 0.0
	_clue_wall_panel.anchor_top = 0.0
	_clue_wall_panel.offset_left = 14.0
	_clue_wall_panel.offset_top = 14.0
	_clue_wall_panel.offset_right = 430.0
	_clue_wall_panel.offset_bottom = 390.0
	_clue_wall_panel.add_theme_stylebox_override("panel", _style(Color(0.975, 0.952, 0.902, 0.97), CRIMSON, 2, 10, 12, 10))
	_viewport_clip.add_child(_clue_wall_panel)
	var cw_v := VBoxContainer.new()
	cw_v.add_theme_constant_override("separation", 6)
	_clue_wall_panel.add_child(cw_v)
	var cw_hdr := HBoxContainer.new()
	cw_v.add_child(cw_hdr)
	var cw_t := _lbl("◆ 江湖密卷 · 戏本与北境急报 (%d/6)" % _clue_collected_count(), 16, CRIMSON)
	cw_t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cw_hdr.add_child(cw_t)
	cw_hdr.add_child(_btn("收起", "GrandMapClueWallCloseBtn", func() -> void: toggle_clue_wall(), false, 11, 24))
	var cw_scroll := ScrollContainer.new()
	cw_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cw_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cw_v.add_child(cw_scroll)
	var cw_list := VBoxContainer.new()
	cw_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cw_list.add_theme_constant_override("separation", 6)
	cw_scroll.add_child(cw_list)
	for item: Dictionary in CLUE_WALL_ITEMS:
		var flg := str(item.get("flag", ""))
		var got := not flg.is_empty() and (bool(_flags.get(flg, false)) or (flg == "ch2_tianheng_summit_won" and bool(_ch2_prog.get("tianheng_summit_won", false))))
		var cp := PanelContainer.new()
		cp.name = "ClueWallItem_" + str(item.get("id", ""))
		cp.add_theme_stylebox_override("panel", _style(Color("#ebf3ec") if got else PAPER_CARD, JADE if got else Color("#c2b293"), 1, 6, 8, 6))
		var cp_v := VBoxContainer.new()
		cp_v.add_theme_constant_override("separation", 2)
		cp.add_child(cp_v)
		cp_v.add_child(_lbl("%s %s · %s" % ["[已获]" if got else "[未破]", str(item.get("title", "")), str(item.get("source", ""))], 14, JADE if got else CRIMSON))
		cp_v.add_child(_lbl(str(item.get("excerpt", "")) if got else "随双城暗线、红颜解密与天衡终战推进自动收录此物。", 13, INK if got else MUTED, true))
		cw_list.add_child(cp)

	# 3. Right Side Lore & Travel Scroll Card
	_lore_panel = PanelContainer.new()
	_lore_panel.name = "SongMapLorePanel"
	_lore_panel.custom_minimum_size = Vector2(364.0, 0.0)
	_lore_panel.visible = _lore_visible
	_lore_panel.add_theme_stylebox_override("panel", _style(PAPER_CARD, Color("#9a8462"), 1, 8, 12, 10))
	body_h.add_child(_lore_panel)

	var lore_scroll := ScrollContainer.new()
	lore_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lore_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lore_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_lore_panel.add_child(lore_scroll)

	_lore_scroll_box = VBoxContainer.new()
	_lore_scroll_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lore_scroll_box.add_theme_constant_override("separation", 9)
	lore_scroll.add_child(_lore_scroll_box)

	_refresh_region_buttons()


func _make_pin_button(lm: Dictionary) -> Button:
	var lid := str(lm.get("id", ""))
	var accent: Color = lm.get("accent", JADE) as Color
	var b := Button.new()
	b.name = "SongMapPin_" + lid
	b.text = "● " + str(lm.get("short", lm.get("name", "")))
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size", 14)
	b.add_theme_stylebox_override("normal", _style(Color(0.97, 0.94, 0.87, 0.94), accent, 2, 10, 8, 3))
	b.add_theme_stylebox_override("hover", _style(Color("#fff2d4"), CRIMSON, 2, 10, 8, 3))
	for cn: String in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(cn, INK)
	b.pressed.connect(func() -> void:
		_on_landmark_clicked(lid)
	)
	return b


func activate_landmark(lid: String = "", use_secondary := false) -> void:
	var target_id := lid if not lid.is_empty() else _selected_id
	var lm := _landmark_by_id(target_id)
	if lm.is_empty():
		return
	var act: Dictionary = lm.get("secondary" if use_secondary else "primary", {}) as Dictionary
	var aid := str(act.get("id", ""))
	if not aid.is_empty():
		WuxiaUiSfx.play(self, "ui_tick", -4.0)
		travel_requested.emit(aid)


func _on_landmark_clicked(lid: String) -> void:
	if lid.is_empty():
		return
	var already_selected := (lid == _selected_id)
	_last_pin_click_id = lid
	_last_pin_click_ms = Time.get_ticks_msec()
	if not already_selected:
		WuxiaUiSfx.play(self, "ui_tick", -6.0)
		_select_landmark(lid, false)
	else:
		activate_landmark(lid, false)


func _select_landmark(lid: String, zoom_into: bool) -> void:
	var lm := _landmark_by_id(lid)
	if lm.is_empty():
		return
	_selected_id = lid
	if is_instance_valid(_drawer):
		_drawer.selected_id = lid
		_drawer.queue_redraw()
	for k: Variant in _pin_btns.keys():
		var kid := str(k)
		var pb := _pin_btns[k] as Button
		if not is_instance_valid(pb):
			continue
		var klm := _landmark_by_id(kid)
		var short_name := str(klm.get("short", klm.get("name", "")))
		var mbadge := _mystery_badge_for(kid)
		var m_suf := (" [%s]" % str(mbadge.get("text", ""))) if (bool(mbadge.get("urgent", false)) and not str(mbadge.get("text", "")).is_empty()) else ""
		var acc: Color = klm.get("accent", JADE) as Color
		var sel := (kid == lid)
		pb.text = ("● %s ▶ 进入" % short_name) if sel else ("● " + short_name + m_suf)
		pb.z_index = 12 if sel else 2
		pb.add_theme_stylebox_override("normal", _style(CRIMSON if sel else Color(0.97, 0.94, 0.87, 0.94), Color("#ffe29a") if sel else acc, 2, 10, 8, 3))
		pb.add_theme_stylebox_override("hover", _style(CRIMSON.lightened(0.10) if sel else Color("#fff2d4"), Color("#ffe596") if sel else CRIMSON, 2, 10, 8, 3))
		for cn: String in ["font_color", "font_hover_color", "font_pressed_color"]:
			pb.add_theme_color_override(cn, Color("#fff8e4") if sel else INK)
	if is_instance_valid(_quick_enter_btn):
		_quick_enter_btn.text = str(lm.get("map_enter_label", "▶ 进入场景"))
	if is_instance_valid(_quick_alt_btn):
		var alt_txt := str(lm.get("map_alt_label", ""))
		_quick_alt_btn.text = alt_txt
		_quick_alt_btn.visible = not alt_txt.is_empty()
	if zoom_into:
		_target_focus_uv = lm.get("uv", Vector2(0.5, 0.5)) as Vector2
		_target_zoom = maxf(_target_zoom, 1.75)
		_active_region_id = str(lm.get("region", _active_region_id))
		_refresh_region_buttons()
	_rebuild_lore_card(lm)
	_relayout_map_stage()


func _rebuild_lore_card(lm: Dictionary) -> void:
	if not is_instance_valid(_lore_scroll_box):
		return
	for ch: Node in _lore_scroll_box.get_children():
		_lore_scroll_box.remove_child(ch)
		ch.queue_free()

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	_lore_scroll_box.add_child(top_row)

	var seal := PanelContainer.new()
	var acc: Color = lm.get("accent", JADE) as Color
	seal.add_theme_stylebox_override("panel", _style(acc, Color("#e4c37b"), 1, 5, 9, 4))
	seal.add_child(_lbl(str(lm.get("seal", "宋")), 16, Color("#fff8e4")))
	top_row.add_child(seal)

	var title_v := VBoxContainer.new()
	title_v.add_theme_constant_override("separation", 2)
	title_v.add_child(_lbl(str(lm.get("name", "")), 20, INK))
	title_v.add_child(_lbl(str(lm.get("prefecture", "")), 14, CRIMSON))
	top_row.add_child(title_v)

	var terrain_pill := PanelContainer.new()
	terrain_pill.add_theme_stylebox_override("panel", _style(Color(0.93, 0.90, 0.82, 0.92), Color("#b49a6d"), 1, 6, 8, 4))
	terrain_pill.add_child(_lbl("◆ 形胜：" + str(lm.get("terrain_note", "")), 14, INK, true))
	_lore_scroll_box.add_child(terrain_pill)

	var lore_box := PanelContainer.new()
	lore_box.add_theme_stylebox_override("panel", _style(Color(0.99, 0.98, 0.95, 0.95), Color("#cbb994"), 1, 7, 10, 8))
	lore_box.add_child(_lbl(str(lm.get("lore", "")), 15, INK, true))
	_lore_scroll_box.add_child(lore_box)

	var lid_cur := str(lm.get("id", ""))
	var m_info := _mystery_badge_for(lid_cur)
	if not m_info.is_empty() and not str(m_info.get("action_id", "")).is_empty():
		var m_act_id := str(m_info.get("action_id", ""))
		var m_btn := _btn(str(m_info.get("action_label", "★ 追查暗线 ▶")), "GrandMapMysteryJumpBtn", func() -> void:
			WuxiaUiSfx.play(self, "seal_stamp", -5.0)
			travel_requested.emit(m_act_id)
		, bool(m_info.get("urgent", false)), 13, 34)
		m_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_lore_scroll_box.add_child(m_btn)

	var chars: Array = lm.get("chars", []) as Array
	if not chars.is_empty():
		_lore_scroll_box.add_child(_lbl("◆ 驻留人物（点击查看人物志）", 14, MUTED))
		var char_flow := HFlowContainer.new()
		char_flow.add_theme_constant_override("h_separation", 6)
		char_flow.add_theme_constant_override("v_separation", 6)
		_lore_scroll_box.add_child(char_flow)
		for ch_d: Variant in chars:
			if not (ch_d is Dictionary):
				continue
			var cid := str((ch_d as Dictionary).get("id", ""))
			var cname := str((ch_d as Dictionary).get("name", ""))
			var cb := _btn(cname, "SongMapCharBtn_" + cid, func() -> void:
				WuxiaUiSfx.play(self, "page_turn", -6.0)
				open_cast_character_requested.emit(cid)
			, false, 12, 28)
			char_flow.add_child(cb)

	var sp_v := Control.new()
	sp_v.custom_minimum_size.y = 4
	_lore_scroll_box.add_child(sp_v)

	var pri: Dictionary = lm.get("primary", {}) as Dictionary
	if not pri.is_empty():
		var p_id := str(pri.get("id", ""))
		var pb := _btn(str(pri.get("label", "启程前往")), "SongMapPrimaryActionBtn", func() -> void:
			WuxiaUiSfx.play(self, "ui_tick", -4.0)
			travel_requested.emit(p_id)
		, true, 14, 40)
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_lore_scroll_box.add_child(pb)

	var sec: Dictionary = lm.get("secondary", {}) as Dictionary
	if not sec.is_empty():
		var s_id := str(sec.get("id", ""))
		var sb := _btn(str(sec.get("label", "")), "SongMapSecondaryActionBtn", func() -> void:
			WuxiaUiSfx.play(self, "ui_tick", -5.0)
			travel_requested.emit(s_id)
		, false, 13, 34)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_lore_scroll_box.add_child(sb)

	var quick_list_lbl := _lbl("◆ 宋境九州地标速览", 14, MUTED)
	_lore_scroll_box.add_child(quick_list_lbl)
	var ql_grid := GridContainer.new()
	ql_grid.columns = 2
	ql_grid.add_theme_constant_override("h_separation", 6)
	ql_grid.add_theme_constant_override("v_separation", 6)
	_lore_scroll_box.add_child(ql_grid)
	for qlm: Dictionary in LANDMARKS:
		var qlid := str(qlm.get("id", ""))
		var qb := _btn(str(qlm.get("short", "")), "SongMapListBtn_" + qlid, func() -> void:
			WuxiaUiSfx.play(self, "ui_tick", -6.0)
			_select_landmark(qlid, true)
		, qlid == _selected_id, 12, 28)
		qb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ql_grid.add_child(qb)


func _refresh_region_buttons() -> void:
	for k: Variant in _region_btns.keys():
		var rid := str(k)
		var b := _region_btns[k] as Button
		if not is_instance_valid(b):
			continue
		var active := (rid == _active_region_id)
		b.add_theme_stylebox_override("normal", _style(JADE if active else PAPER_CARD, GOLD, 1, 6, 10, 4))
		b.add_theme_stylebox_override("hover", _style(JADE_LIGHT if active else Color("#eae2cf"), GOLD if active else CRIMSON, 1, 6, 10, 4))
		for cn: String in ["font_color", "font_hover_color", "font_pressed_color"]:
			b.add_theme_color_override(cn, Color("#fff8e4") if active else INK)


func _adjust_zoom(delta_z: float) -> void:
	_target_zoom = clampf(_target_zoom + delta_z, 1.0, 2.2)
	if is_equal_approx(_target_zoom, 1.0):
		_target_focus_uv = Vector2(0.5, 0.5)
		_active_region_id = "all"
		_refresh_region_buttons()


func hit_test_landmark_uv(uv_pt: Vector2, max_px_radius := 48.0) -> String:
	var st_sz := _map_stage.size if (is_instance_valid(_map_stage) and _map_stage.size.x >= 40.0) else Vector2(1600.0, 900.0)
	var click_px := Vector2(uv_pt.x * st_sz.x, uv_pt.y * st_sz.y)
	var best_id := ""
	var best_d := max_px_radius
	for lm: Dictionary in LANDMARKS:
		var uv: Vector2 = lm.get("uv", Vector2.ZERO) as Vector2
		var dot_px := Vector2(uv.x * st_sz.x, uv.y * st_sz.y)
		var pill_px := Vector2(uv.x * st_sz.x, uv.y * st_sz.y - 20.0)
		var d := minf(click_px.distance_to(dot_px), click_px.distance_to(pill_px))
		if d <= best_d:
			best_d = d
			best_id = str(lm.get("id", ""))
	return best_id


func _on_map_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_adjust_zoom(0.18)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_adjust_zoom(-0.18)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dragging = true
				_drag_moved = false
			else:
				var was_click := _dragging and not _drag_moved
				_dragging = false
				if was_click and is_instance_valid(_map_stage) and _map_stage.size.x > 10.0 and _map_stage.size.y > 10.0:
					var local_pt := mb.position - _map_stage.position
					var uv_pt := Vector2(local_pt.x / _map_stage.size.x, local_pt.y / _map_stage.size.y)
					var hit_id := hit_test_landmark_uv(uv_pt, 48.0)
					if not hit_id.is_empty():
						_on_landmark_clicked(hit_id)
			accept_event()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		if mm.relative.length_squared() > 1.0:
			_drag_moved = true
		if is_instance_valid(_map_stage) and _map_stage.size.x > 10.0 and _map_stage.size.y > 10.0:
			_target_focus_uv.x = clampf(_target_focus_uv.x - mm.relative.x / _map_stage.size.x, 0.08, 0.92)
			_target_focus_uv.y = clampf(_target_focus_uv.y - mm.relative.y / _map_stage.size.y, 0.08, 0.92)
			_focus_uv = _target_focus_uv
			_relayout_map_stage()
		accept_event()
	elif event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if is_instance_valid(_map_stage) and _map_stage.size.x > 10.0 and _map_stage.size.y > 10.0:
			_target_focus_uv.x = clampf(_target_focus_uv.x - sd.relative.x / _map_stage.size.x, 0.08, 0.92)
			_target_focus_uv.y = clampf(_target_focus_uv.y - sd.relative.y / _map_stage.size.y, 0.08, 0.92)
			_focus_uv = _target_focus_uv
			_relayout_map_stage()
		accept_event()


func _relayout_map_stage() -> void:
	if not is_instance_valid(_viewport_clip) or not is_instance_valid(_map_stage):
		return
	var vp := _viewport_clip.size
	if vp.x < 40.0 or vp.y < 40.0:
		return
	# Fit full 16:9 territory at 1.0x so western Shu & eastern Hangzhou both remain visible
	# inside the mounted silk frame even when the lore scroll is open; zoomed views fill edge-to-edge.
	var base_scale := minf(vp.x / 1600.0, vp.y / 900.0)
	var mw := 1600.0 * base_scale * _zoom
	var mh := 900.0 * base_scale * _zoom
	_map_stage.size = Vector2(mw, mh)
	var px := (vp.x - mw) * 0.5 if mw <= vp.x else clampf(vp.x * 0.5 - _focus_uv.x * mw, vp.x - mw, 0.0)
	var py := (vp.y - mh) * 0.5 if mh <= vp.y else clampf(vp.y * 0.5 - _focus_uv.y * mh, vp.y - mh, 0.0)
	_map_stage.position = Vector2(px, py)
	if is_instance_valid(_zoom_lbl):
		_zoom_lbl.text = "%.1fx" % _zoom
	for k: Variant in _pin_btns.keys():
		var lid := str(k)
		var pb := _pin_btns[k] as Button
		var lm := _landmark_by_id(lid)
		if is_instance_valid(pb) and not lm.is_empty():
			var uv: Vector2 = lm.get("uv", Vector2.ZERO) as Vector2
			pb.reset_size()
			var bsz := pb.get_combined_minimum_size()
			pb.size = bsz
			pb.position = Vector2(uv.x * mw - bsz.x * 0.5, uv.y * mh - bsz.y - 8.0)
	var sel_lm := _landmark_by_id(_selected_id)
	if is_instance_valid(_quick_enter_card) and not sel_lm.is_empty():
		var suv: Vector2 = sel_lm.get("uv", Vector2(0.5, 0.5)) as Vector2
		_quick_enter_card.reset_size()
		var csz := _quick_enter_card.get_combined_minimum_size()
		_quick_enter_card.size = csz
		var max_cx := maxf(8.0, mw - csz.x - 8.0)
		var max_cy := maxf(8.0, mh - csz.y - 46.0)
		var dot_p := Vector2(suv.x * mw, suv.y * mh)
		var candidates: Array[Vector2] = [
			Vector2(dot_p.x - csz.x * 0.5, dot_p.y + 10.0),
			Vector2(dot_p.x + 26.0, dot_p.y - 2.0),
			Vector2(dot_p.x - csz.x * 0.5, dot_p.y - csz.y - 44.0),
			Vector2(dot_p.x - csz.x - 26.0, dot_p.y - 2.0),
			Vector2(dot_p.x - csz.x * 0.5, dot_p.y + 44.0),
			Vector2(dot_p.x - csz.x * 0.5, dot_p.y - csz.y - 78.0),
			Vector2(dot_p.x + 48.0, dot_p.y + 24.0),
			Vector2(dot_p.x - csz.x - 42.0, dot_p.y + 24.0),
		]
		var chosen := Vector2(clampf(candidates[0].x, 8.0, max_cx), clampf(candidates[0].y, 8.0, max_cy))
		var best_overlap := INF
		for raw_c: Vector2 in candidates:
			var clamped_c := Vector2(clampf(raw_c.x, 8.0, max_cx), clampf(raw_c.y, 8.0, max_cy))
			var cand_rect := Rect2(clamped_c, csz).grow(3.0)
			var overlap_area := 0.0
			for k2: Variant in _pin_btns.keys():
				var pb2 := _pin_btns[k2] as Button
				if is_instance_valid(pb2):
					var isect := cand_rect.intersection(Rect2(pb2.position, pb2.size))
					if isect.size.x > 0.0 and isect.size.y > 0.0:
						overlap_area += isect.size.x * isect.size.y
			if overlap_area < best_overlap:
				best_overlap = overlap_area
				chosen = clamped_c
			if overlap_area <= 0.0:
				break
		_quick_enter_card.position = chosen


func _landmark_by_id(lid: String) -> Dictionary:
	for lm: Dictionary in LANDMARKS:
		if str(lm.get("id", "")) == lid:
			return lm
	return {}


## 矢量叠加层：计里画方细格、水陆驿道虚线、动态江舟、地标高亮与子午罗盘。
class _MapCanvasDrawer extends Control:
	var landmarks: Array[Dictionary] = []
	var routes: Array[Array] = []
	var boat_path: Array = []
	var selected_id: String = "chengdu"
	var show_grid: bool = true
	var anim_time: float = 0.0
	var draw_font: Font

	func _font_or_fallback() -> Font:
		return draw_font if draw_font != null else ThemeDB.fallback_font

	func _uv_pt(uv: Vector2) -> Vector2:
		return Vector2(uv.x * size.x, uv.y * size.y)

	func _lm_uv(lid: String) -> Vector2:
		for lm: Dictionary in landmarks:
			if str(lm.get("id", "")) == lid:
				return lm.get("uv", Vector2.ZERO) as Vector2
		return Vector2.ZERO

	func _draw() -> void:
		if size.x < 40.0 or size.y < 40.0:
			return
		# 1. 「计里画方」百里网格线与宋制百里比例尺
		if show_grid:
			var grid_col := Color(0.24, 0.19, 0.14, 0.19)
			var cols := 16
			var rows := 9
			for cx in range(1, cols):
				var x := size.x * float(cx) / float(cols)
				draw_line(Vector2(x, 0.0), Vector2(x, size.y), grid_col, 1.0, false)
			for ry in range(1, rows):
				var y := size.y * float(ry) / float(rows)
				draw_line(Vector2(0.0, y), Vector2(size.x, y), grid_col, 1.0, false)
			var bar_p := Vector2(26.0, size.y - 68.0)
			var cell_w := size.x / float(cols)
			draw_rect(Rect2(bar_p - Vector2(6.0, 18.0), Vector2(cell_w * 2.0 + 18.0, 28.0)), Color(0.96, 0.93, 0.86, 0.78))
			draw_line(bar_p, bar_p + Vector2(cell_w * 2.0, 0.0), Color("#3a2a1e"), 2.5)
			draw_line(bar_p, bar_p + Vector2(0.0, -7.0), Color("#3a2a1e"), 2.0)
			draw_line(bar_p + Vector2(cell_w, 0.0), bar_p + Vector2(cell_w, -6.0), Color("#3a2a1e"), 2.0)
			draw_line(bar_p + Vector2(cell_w * 2.0, 0.0), bar_p + Vector2(cell_w * 2.0, -7.0), Color("#3a2a1e"), 2.0)
			draw_string(_font_or_fallback(), bar_p + Vector2(4.0, -7.0), "宋制百里尺  ·  一格百里", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#2b1f16"))

		# 2. 水陆驿道航线（分段虚线）
		var route_col := Color(0.62, 0.22, 0.15, 0.62)
		for seg: Array in routes:
			if seg.size() < 2:
				continue
			var a := _uv_pt(_lm_uv(str(seg[0])))
			var b := _uv_pt(_lm_uv(str(seg[1])))
			var dist := a.distance_to(b)
			var steps := maxi(4, int(dist / 14.0))
			for s_i in steps:
				if s_i % 2 == 1:
					continue
				var t0 := float(s_i) / float(steps)
				var t1 := minf(1.0, float(s_i + 1) / float(steps))
				draw_line(a.lerp(b, t0), a.lerp(b, t1), route_col, 2.2, true)

		# 3. 动态江舟：沿大江水道航行
		if boat_path.size() >= 2:
			var total_segs := boat_path.size() - 1
			var u := fmod(anim_time * 0.06, 1.0)
			var f_seg := u * float(total_segs)
			var idx := mini(total_segs - 1, int(floor(f_seg)))
			var local_t := f_seg - float(idx)
			var p0 := _uv_pt(_lm_uv(str(boat_path[idx])))
			var p1 := _uv_pt(_lm_uv(str(boat_path[idx + 1])))
			var bp := p0.lerp(p1, local_t)
			draw_circle(bp, 5.5, Color(0.98, 0.94, 0.80, 0.88))
			draw_arc(bp, 7.5 + sin(anim_time * 3.0) * 1.5, 0.0, TAU, 16, Color("#8c2d20"), 1.6)

		# 4. 地标锚点与选中光圈
		for lm: Dictionary in landmarks:
			var lid := str(lm.get("id", ""))
			var p := _uv_pt(lm.get("uv", Vector2.ZERO) as Vector2)
			var acc: Color = lm.get("accent", Color("#1f5a47")) as Color
			var sel := (lid == selected_id)
			if sel:
				var pulse := 13.0 + sin(anim_time * 4.0) * 3.0
				draw_arc(p, pulse, 0.0, TAU, 24, Color("#ffe29a"), 2.4, true)
				draw_arc(p, pulse + 4.0, 0.0, TAU, 24, Color(0.55, 0.18, 0.13, 0.65), 1.6, true)
			draw_circle(p, 5.0 if sel else 3.5, Color("#8c2d20") if sel else acc)
			draw_arc(p, 6.0 if sel else 4.5, 0.0, TAU, 16, Color("#fff8e4"), 1.5, true)

		# 5. 右上角古铜「子午罗盘」纹样
		var comp_c := Vector2(size.x - 52.0, 52.0)
		draw_circle(comp_c, 28.0, Color(0.96, 0.93, 0.86, 0.84))
		draw_arc(comp_c, 28.0, 0.0, TAU, 32, Color("#9a7232"), 2.0, true)
		draw_arc(comp_c, 21.0, 0.0, TAU, 28, Color("#5a4426"), 1.0, true)
		draw_line(comp_c + Vector2(0.0, -22.0), comp_c + Vector2(0.0, 22.0), Color("#8c2d20"), 2.0)
		draw_line(comp_c + Vector2(-22.0, 0.0), comp_c + Vector2(22.0, 0.0), Color("#5a4426"), 1.2)
		draw_string(_font_or_fallback(), comp_c + Vector2(-5.0, -29.0), "北", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#8c2d20"))
