extends PanelContainer

## 「技艺」三式微玩法（每局约 15 秒，致敬《武林群侠传》生活/技艺小游戏）：
##   - 辨药：按药方卡从九味药中挑出正确三味（限时 15 秒），全对 → art_herb_won（每战回春草露 +1）
##   - 点茶：候汤指针往复摆动，三次点击落在「候汤」区间内 ≥2 次 → art_tea_won（心情 +20、清心养气露 +1）
##   - 拆招：五道敌招题，选出克制应对，≥4 题答对 → art_sword_won（理解 +5、周天感悟 +1）
## 每局开始耗精力 15；获胜赏 30 钱文。正篇中三式各限一次，自由试炼不限次。

signal finished(kind: String, won: bool, message: String)
signal closed

const BuildSystem := preload("res://scripts/chapter1/chapter1_build_system.gd")
const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")

const INK := Color("#2c2924")
const MUTED := Color("#6b6256")
const PAPER := Color("#f6efe1")
const JADE := Color("#2f6356")
const CRIMSON := Color("#8a392c")
const GOLD := Color("#c89b42")

const ART_BY_KIND := {
	"herb": "res://assets/art/stroll_scenes/stroll_herb_valley.webp",
	"tea": "res://assets/art/xiake_easel/easel_stroll_tea.webp",
	"sword": "res://assets/art/xiake_easel/easel_sword_practice.webp",
	"forge": "res://assets/art/xiake_easel/easel_forge_arts.webp",
	"fishing": "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp",
	"calligraphy": "res://assets/art/stroll_scenes/stroll_corridor.webp",
}
const SUBTITLE_BY_KIND := {
	"herb": "药谷识百草 · 配伍分寸不容半钱之差",
	"tea": "松风茶烟起 · 候汤点茶全凭一念定静",
	"sword": "问剑演武坪 · 观势拆招胜负只在一息",
	"forge": "铁炉千锤响 · 百炼寒锋出鞘自有清鸣",
	"fishing": "青溪垂金鲤 · 收放随浪静候风波平息",
	"calligraphy": "廊下悬笔墨 · 一笔一势皆藏蜀山剑意",
}

const ENERGY_COST := 15
const SILVER_REWARD := 30
const MASTER_SILVER_REWARD := 50
const HERB_POOL := ["苍术", "干姜", "陈皮", "人参", "白术", "三七", "薄荷", "防风", "当归"]
const HERB_RECIPES := [
	{"name": "除湿 · 温中", "herbs": ["苍术", "干姜", "陈皮"], "hint": "雨季山居湿重，腹中受寒。"},
	{"name": "补气 · 止血", "herbs": ["人参", "白术", "三七"], "hint": "剑伤出血后气虚乏力。"},
	{"name": "疏风 · 养血", "herbs": ["薄荷", "当归", "防风"], "hint": "风热上头兼血虚面白。"},
	{"name": "归心 · 安神", "herbs": ["人参", "当归", "陈皮"], "hint": "夜深练剑乏力，心浮难息。"},
]
const SWORD_QUESTIONS := [
	{"q": "敌方「聚气」蓄势重招，下一拍便要轰落。", "opts": ["以破招剑式打断", "正面硬接", "原地调息"], "a": 0},
	{"q": "棍客摆开扇面横扫，前方三格皆在劲风之中。", "opts": ["绕到侧背出剑", "站在正前方", "贴着石栏不动"], "a": 0},
	{"q": "弓手退在三格之外点射冷箭。", "opts": ["瞬步近身压制", "原地对射", "背身调息"], "a": 0},
	{"q": "敌手结了护体剑罡，寻常剑招难以伤他。", "opts": ["破罡剑式震碎剑罡", "连点轻刺", "转身离开"], "a": 0},
	{"q": "两名敌人一左一右夹击而来。", "opts": ["与同伴换位护住后背", "面朝一人硬拼", "原地调息"], "a": 0},
	{"q": "你气血已不足一半，敌手仍在逼近。", "opts": ["先服回春草露再战", "继续强攻", "把后背露给敌人"], "a": 0},
]
const CALLIGRAPHY_PROMPTS := [
	{"q": "上联：「青松立崖千尺雪」，请择最契剑意之下联：", "opts": ["寒水照影一溪星", "瓦罐煮粥半炉灰", "竹篮打水两手空"], "a": 0},
	{"q": "古剑碑文：「欲问苍玄剑意处，____。」", "opts": ["且听蜀山松风鸣", "须向酒肆买酒歇", "莫问归程几多里"], "a": 0},
	{"q": "临帖「游丝连断」法：起笔当藏锋，转折应当如____。", "opts": ["青藤蓄势而含劲", "枯柴落地散无形", "乱石崩云失章法"], "a": 0},
	{"q": "蜀山题扇诀：「墨沉如铁势如虹，收笔恰似____。」", "opts": ["剑归入鞘静无声", "急雨打叶散西东", "残灯风前影摇红"], "a": 0},
]

var kind := "herb"
var _tier := 1
var _session: RefCounted
var _free := false
var _body: VBoxContainer
var _status_lbl: Label
var _combo_badge: PanelContainer
var _combo_lbl: Label
var _vfx_layer: _MinigameVfxLayer
var _streak := 0
var _fish_milestone := 0
var _time_left := 0.0
var _running := false
var _done := false

# herb
var _recipe: Dictionary = {}
var _picked: Array[String] = []
var _herb_buttons: Dictionary = {}
# tea / forge gauge
var _tea_pos := 0.0
var _tea_dir := 1.0
var _tea_hits := 0
var _tea_tries := 0
var _tea_bar: Control
# sword / calligraphy
var _questions: Array = []
var _q_index := 0
var _q_correct := 0
# fishing physics
var _fish_progress := 0.25
var _fish_tension := 0.22
var _fish_thrashing := false
var _fish_thrash_timer := 1.4
var _fish_reeling := false
var _fish_snapped := false
var _fish_canvas: Control
var _fish_reel_sfx_cd := 0.0


func _init() -> void:
	name = "Chapter1MinigameOverlay"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 55
	var bd := StyleBoxFlat.new()
	bd.bg_color = Color(0.16, 0.19, 0.17, 0.36)
	add_theme_stylebox_override("panel", bd)


static func _flags_of(session_ref: RefCounted, free_practice: bool) -> Dictionary:
	if free_practice or session_ref == null:
		return BuildSystem.get_sandbox_flags()
	var st: Variant = session_ref.get("state")
	return (st as Dictionary).get("flags", {}) if st is Dictionary else BuildSystem.get_sandbox_flags()


static func _state_of(session_ref: RefCounted, free_practice: bool) -> Dictionary:
	if free_practice or session_ref == null:
		return {}
	var st: Variant = session_ref.get("state")
	return st as Dictionary if st is Dictionary else {}


static func current_tier(kind_id: String, session_ref: RefCounted, free_practice: bool) -> int:
	var flags := _flags_of(session_ref, free_practice)
	if bool(flags.get("art_%s_master" % kind_id, false)):
		return 1 if free_practice else 0
	if bool(flags.get("art_%s_won" % kind_id, false)):
		return 2
	if not free_practice and bool(flags.get("art_%s_done" % kind_id, false)):
		return 0
	return 1


static func can_play(kind_id: String, session_ref: RefCounted, free_practice: bool) -> Dictionary:
	var tier := current_tier(kind_id, session_ref, free_practice)
	if tier <= 0:
		return {"ok": false, "message": "此项技艺本章已经试过了。"}
	var energy := BuildSystem.get_stat(_state_of(session_ref, free_practice), "energy", free_practice)
	if energy < ENERGY_COST:
		return {"ok": false, "message": "精力不足 %d，先歇息片刻再来。" % ENERGY_COST}
	return {"ok": true, "tier": tier, "message": ""}


static func score_herb(selected: Array, recipe: Dictionary) -> bool:
	var need: Array = recipe.get("herbs", [])
	if selected.size() != need.size():
		return false
	for h: Variant in need:
		if not selected.has(h):
			return false
	return true


static func score_tea(hits: int, tier := 1) -> bool:
	return hits >= (3 if tier >= 2 else 2)


static func score_sword(correct: int, tier := 1) -> bool:
	return correct >= (5 if tier >= 2 else 4)


static func score_forge(hits: int, tier := 1) -> bool:
	return hits >= (3 if tier >= 2 else 2)


static func score_calligraphy(correct: int, tier := 1) -> bool:
	return correct >= (3 if tier >= 2 else 2)


static func score_fishing(progress: float, snapped: bool, _tier := 1) -> bool:
	return (not snapped) and progress >= 1.0


## Applies done/won/master flags & rewards; returns a feedback message.
static func apply_result(kind_id: String, won: bool, session_ref: RefCounted, free_practice: bool, tier := 1) -> String:
	var flags := _flags_of(session_ref, free_practice)
	var state := _state_of(session_ref, free_practice)
	if tier >= 2:
		if not won:
			return "精进考验差了一步，待调顺气息再试。"
		flags["art_%s_master" % kind_id] = true
		BuildSystem.add_stat(state, "silver", MASTER_SILVER_REWARD, free_practice)
		match kind_id:
			"herb":
				BuildSystem.add_stat(state, "cultivation", 4, free_practice)
				return "辨药精通！修为 +4，每战再多携 1 份「回春草露」，赏 %d 钱文！" % MASTER_SILVER_REWARD
			"tea":
				BuildSystem.add_stat(state, "mood", 25, free_practice)
				flags["gift_longjing_owned"] = true
				flags["craft_tea_gift_owned"] = true
				return "点茶精通，云脚浮瓯！心情 +25、获赠「雨前龙井」与「蜀山手焙茶」，赏 %d 钱文！" % MASTER_SILVER_REWARD
			"sword":
				BuildSystem.add_stat(state, "sword", 5, free_practice)
				return "拆招精通！剑术 +5、周天感悟再 +1，赏 %d 钱文！" % MASTER_SILVER_REWARD
			"forge":
				BuildSystem.add_stat(state, "sword", 4, free_practice)
				return "神兵初成！剑术 +4、百炼剑再锋 +1 攻击，赏 %d 钱文！" % MASTER_SILVER_REWARD
			"calligraphy":
				BuildSystem.add_stat(state, "mood", 15, free_practice)
				return "剑意入墨！侧背袭伤害 +10%%、心情 +15、周天感悟 +1，赏 %d 钱文！" % MASTER_SILVER_REWARD
			"fishing":
				BuildSystem.add_stat(state, "mood", 20, free_practice)
				BuildSystem.add_stat(state, "silver", 5, free_practice)
				flags["craft_carp_owned"] = true
				return "金鲤登岸！气血上限累计 +12、心情 +20，再获「青溪金鲤」，赏 55 钱文！"
		return "技艺精通！"
	if not free_practice:
		flags["art_%s_done" % kind_id] = true
	if not won:
		return {
			"herb": "药方未能配齐，苏阿禾摇头笑道下回再来。",
			"tea": "汤候未到，茶汤散了。",
			"sword": "拆招尚欠火候，师父让你再想想。",
			"forge": "炉温散去，铁刃尚须重新回炉。",
			"calligraphy": "墨笔微沉，添墨重写一帖便好。",
			"fishing": "鱼线绷断或惊走锦鲤，下回再守溪畔吧。",
		}.get(kind_id, "未能成功。")
	flags["art_%s_won" % kind_id] = true
	BuildSystem.add_stat(state, "silver", SILVER_REWARD, free_practice)
	match kind_id:
		"herb":
			flags["craft_herb_elixir_owned"] = true
			return "药方配得一丝不差！「百草灵露」入囊（回春露/破障散各 +1），赏 %d 钱文！" % SILVER_REWARD
		"tea":
			BuildSystem.add_stat(state, "mood", 20, free_practice)
			flags["craft_tea_gift_owned"] = true
			return "一盏好茶！心情 +20、「蜀山手焙茶」入囊（可赠同门或茶市售 50 文），赏 %d 钱文！" % SILVER_REWARD
		"sword":
			BuildSystem.add_stat(state, "understanding", 5, free_practice)
			flags["craft_manual_owned"] = true
			return "拆招如见其形！「拆招手谱」入囊（初真气 +10）、理解 +5、感悟 +1，赏 %d 钱文！" % SILVER_REWARD
		"forge":
			BuildSystem.add_stat(state, "sword", 2, free_practice)
			return "剑刃开锋！亲炼名剑「青松百炼剑」已入剑心行囊 [K] 可装备、剑术 +2，赏 %d 钱文！" % SILVER_REWARD
		"calligraphy":
			BuildSystem.add_stat(state, "understanding", 3, free_practice)
			return "笔走龙形！自题信物「青松剑意笺」已入剑心行囊 [K] 可佩带、理解 +3，赏 %d 钱文！" % SILVER_REWARD
		"fishing":
			BuildSystem.add_stat(state, "mood", 15, free_practice)
			BuildSystem.add_stat(state, "silver", 5, free_practice)
			flags["craft_carp_owned"] = true
			return "收获「青溪金鲤」入囊（茶市可售 70 文或邀同门设鱼席）！气血 +6、心情 +15，赏 35 钱文！"
	return "技艺有成。"


func open(kind_id: String, session_ref: RefCounted, free_practice: bool, theme_res: Theme = null) -> void:
	kind = kind_id
	_session = session_ref
	_free = free_practice
	if theme_res != null:
		theme = theme_res
	var chk := can_play(kind, _session, _free)
	_tier = maxi(1, int(chk.get("tier", 1)))
	_build_frame()
	if not bool(chk.get("ok", false)):
		_status_lbl.text = str(chk.get("message", ""))
		_add_close_button()
		return
	BuildSystem.add_stat(_state_of(_session, _free), "energy", -ENERGY_COST, _free)
	match kind:
		"herb":
			_start_herb()
		"tea":
			_start_tea()
		"forge":
			_start_forge()
		"calligraphy":
			_start_calligraphy()
		"fishing":
			_start_fishing()
		_:
			_start_sword()


func _box_style(bg: Color, brd: Color, bw := 1, rad := 6, pad := 8) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = brd
	s.set_border_width_all(bw)
	s.set_corner_radius_all(rad)
	s.set_content_margin_all(pad)
	return s


func _style_button(b: Button, primary := false) -> void:
	var bg := Color(0.86, 0.94, 0.90, 0.88) if primary else Color(0.97, 0.95, 0.91, 0.82)
	var br := Color(0.38, 0.59, 0.51, 0.76) if primary else Color(0.58, 0.66, 0.62, 0.62)
	var fg := Color("#143d30") if primary else INK
	b.add_theme_stylebox_override("normal", _box_style(bg, br, 1, 8, 8))
	b.add_theme_stylebox_override("hover", _box_style(Color(0.80, 0.91, 0.86, 0.95) if primary else Color(0.91, 0.96, 0.93, 0.90), GOLD, 1, 8, 8))
	b.add_theme_stylebox_override("pressed", _box_style(Color(0.76, 0.89, 0.83, 0.96) if primary else Color(0.88, 0.94, 0.90, 0.94), GOLD, 2, 8, 8))
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)


func _build_frame() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.name = "MinigameCard"
	card.custom_minimum_size = Vector2(740, 520)
	var cs := StyleBoxFlat.new()
	cs.bg_color = PAPER
	cs.border_color = Color("#8b754f")
	cs.set_border_width_all(2)
	cs.set_corner_radius_all(9)
	cs.set_content_margin_all(20)
	card.add_theme_stylebox_override("panel", cs)
	center.add_child(card)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 10)
	card.add_child(_body)
	var title: String = str({"herb": "技艺 · 辨药配方", "tea": "技艺 · 候汤点茶", "sword": "技艺 · 观招拆解", "forge": "技艺 · 炉火炼剑", "calligraphy": "技艺 · 临帖书画", "fishing": "技艺 · 溪畔捕鲤"}.get(kind, "技艺")) + ("（二阶精进）" if _tier >= 2 else "")
	_body.add_child(_lbl(title, 24, INK))

	var banner := PanelContainer.new()
	banner.name = "MinigameArtBanner"
	banner.custom_minimum_size = Vector2(0, 88)
	banner.clip_contents = true
	banner.add_theme_stylebox_override("panel", _box_style(Color("#221b14"), GOLD, 2, 7, 0))
	_body.add_child(banner)

	var b_holder := Control.new()
	b_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b_holder.clip_contents = true
	banner.add_child(b_holder)

	var art_rect := TextureRect.new()
	art_rect.name = "MinigameBannerArt"
	art_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var art_path := str(ART_BY_KIND.get(kind, ART_BY_KIND["herb"]))
	art_rect.texture = load(art_path) as Texture2D
	b_holder.add_child(art_rect)

	var veil := ColorRect.new()
	veil.color = Color(0.08, 0.06, 0.04, 0.44)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b_holder.add_child(veil)

	var bm := MarginContainer.new()
	bm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bm.add_theme_constant_override("margin_left", 14)
	bm.add_theme_constant_override("margin_right", 14)
	bm.add_theme_constant_override("margin_top", 8)
	bm.add_theme_constant_override("margin_bottom", 8)
	b_holder.add_child(bm)

	var brow := HBoxContainer.new()
	brow.alignment = BoxContainer.ALIGNMENT_CENTER
	brow.add_theme_constant_override("separation", 10)
	bm.add_child(brow)

	var sub_l := _lbl(str(SUBTITLE_BY_KIND.get(kind, "蜀山六艺 · 潜心修习")), 16, Color("#fff6dc"))
	sub_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brow.add_child(sub_l)

	_combo_badge = PanelContainer.new()
	_combo_badge.name = "MinigameComboBadge"
	_combo_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_combo_badge.add_theme_stylebox_override("panel", _box_style(Color("#25453b"), GOLD, 1, 5, 6))
	brow.add_child(_combo_badge)

	_combo_lbl = _lbl("初试身手", 15, Color("#fff7dc"))
	_combo_badge.add_child(_combo_lbl)

	_status_lbl = _lbl("", 17, JADE)
	_status_lbl.name = "MinigameStatus"
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_child(_status_lbl)

	_vfx_layer = _MinigameVfxLayer.new()
	_vfx_layer.name = "MinigameVfxLayer"
	card.add_child(_vfx_layer)


func _record_step_feedback(is_good: bool, stamp_text: String, accent: Color) -> void:
	_streak = (_streak + 1) if is_good else 0
	if is_instance_valid(_combo_lbl) and is_instance_valid(_combo_badge):
		if _streak >= 3:
			_combo_lbl.text = "★ 心手相应 x%d" % _streak
			_combo_badge.add_theme_stylebox_override("panel", _box_style(Color("#7c281c"), Color("#ffe082"), 2, 5, 6))
		elif _streak >= 1:
			_combo_lbl.text = "连中 x%d" % _streak
			_combo_badge.add_theme_stylebox_override("panel", _box_style(JADE, GOLD, 1, 5, 6))
		else:
			_combo_lbl.text = "稳心再试"
			_combo_badge.add_theme_stylebox_override("panel", _box_style(Color("#3a3228"), Color("#9e8a66"), 1, 5, 6))
	if is_instance_valid(_vfx_layer):
		_vfx_layer.burst(stamp_text, accent, is_good)


func _lbl(t: String, fs: int, c: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", c)
	return l


func _btn(t: String, nm: String, cb: Callable, primary := false) -> Button:
	var b := Button.new()
	b.name = nm
	b.text = t
	b.custom_minimum_size = Vector2(110, 40)
	b.add_theme_font_size_override("font_size", 18)
	_style_button(b, primary)
	b.pressed.connect(cb)
	return b


# ---------------- herb ----------------
func _start_herb() -> void:
	_recipe = HERB_RECIPES[randi() % HERB_RECIPES.size()]
	_picked.clear()
	_time_left = 11.0 if _tier >= 2 else 15.0
	_running = true
	_body.add_child(_lbl("药方：「%s」 —— %s" % [str(_recipe["name"]), str(_recipe["hint"])], 19, CRIMSON))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	_body.add_child(grid)
	for h: String in HERB_POOL:
		var b := _btn(h, "Herb_" + h, _toggle_herb.bind(h))
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(180, 44)
		grid.add_child(b)
		_herb_buttons[h] = b
	_body.add_child(_btn("配好了 · 交方", "HerbSubmit", _submit_herb, true))
	_update_herb_status()


func _toggle_herb(h: String) -> void:
	if not _running:
		return
	WuxiaUiSfx.play(self, "seal_stamp", -9.0)
	var added_now := false
	if _picked.has(h):
		_picked.erase(h)
	elif _picked.size() < 3:
		_picked.append(h)
		added_now = true
	for k: String in _herb_buttons:
		var hb := _herb_buttons[k] as Button
		var sel_h := _picked.has(k)
		hb.set_pressed_no_signal(sel_h)
		_style_button(hb, sel_h)
	if added_now:
		var need_list: Array = _recipe.get("herbs", []) as Array
		if need_list.has(h):
			_record_step_feedback(true, "正药!", JADE)
		else:
			_record_step_feedback(false, "非方", CRIMSON)
	_update_herb_status()


func _update_herb_status() -> void:
	_status_lbl.text = "已选 %d/3：%s  ·  余 %d 秒" % [_picked.size(), "、".join(_picked), ceili(_time_left)]


func _submit_herb() -> void:
	if not _running:
		return
	_finish(score_herb(_picked, _recipe))


# ---------------- tea ----------------
func _start_tea() -> void:
	_tea_pos = 0.0
	_tea_dir = 1.0
	_tea_hits = 0
	_tea_tries = 0
	_running = true
	WuxiaUiSfx.play(self, "water_splash", -7.0)
	_body.add_child(_lbl(("精进要求：指针须三次全中金区窄带！" if _tier >= 2 else "观察茶汤「初开→鱼目→汤花」，看准指针落进中间金区时点茶（空格/点击），三次中两次即成！"), 17, MUTED))
	_tea_bar = _TeaBowlCanvas.new()
	_tea_bar.name = "TeaGauge"
	_tea_bar.custom_minimum_size = Vector2(640, 150)
	_tea_bar.set("zone_lo", 0.43 if _tier >= 2 else 0.40)
	_tea_bar.set("zone_hi", 0.57 if _tier >= 2 else 0.60)
	_body.add_child(_tea_bar)
	_body.add_child(_btn("点茶！", "TeaStrike", _strike_tea, true))
	_status_lbl.text = "候汤中……（0/3）"


func _strike_tea() -> void:
	if not _running:
		return
	_tea_tries += 1
	var lo := 0.43 if _tier >= 2 else 0.40
	var hi := 0.57 if _tier >= 2 else 0.60
	var ok := _tea_pos >= lo and _tea_pos <= hi
	if ok:
		_tea_hits += 1
	WuxiaUiSfx.play(self, "water_splash" if ok else "seal_stamp", -6.0)
	if is_instance_valid(_tea_bar):
		_tea_bar.set("hits_done", _tea_hits)
		_tea_bar.set("splash_t", 1.0)
	_record_step_feedback(ok, "汤花正!" if ok else "火候偏", GOLD if ok else CRIMSON)
	_status_lbl.text = "第 %d 次：%s（命中 %d/3）" % [_tea_tries, ("汤花正好！" if ok else "火候偏了"), _tea_hits]
	if _tea_tries >= 3:
		_finish(score_tea(_tea_hits, _tier))


# ---------------- sword ----------------
func _start_sword() -> void:
	_questions = SWORD_QUESTIONS.duplicate(true)
	_questions.shuffle()
	_questions = _questions.slice(0, 5)
	_q_index = 0
	_q_correct = 0
	_running = true
	_show_question()


func _show_question() -> void:
	var old := _body.get_node_or_null("SwordQuestionBox")
	if old != null:
		old.queue_free()
		_body.remove_child(old)
	if _q_index >= _questions.size():
		_finish(score_sword(_q_correct, _tier))
		return
	var q: Dictionary = _questions[_q_index]
	var box := VBoxContainer.new()
	box.name = "SwordQuestionBox"
	box.add_theme_constant_override("separation", 8)
	_body.add_child(box)
	var ql := _lbl("第 %d/5 题  %s" % [_q_index + 1, str(q["q"])], 20, INK)
	ql.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(ql)
	var order := [0, 1, 2]
	order.shuffle()
	for oi: int in order:
		var ob := _btn(str((q["opts"] as Array)[oi]), "SwordOpt_%d" % oi, _answer.bind(oi))
		ob.custom_minimum_size = Vector2(600, 40)
		box.add_child(ob)
	_status_lbl.text = "已答对 %d 题" % _q_correct


func _answer(opt: int) -> void:
	if not _running:
		return
	var ok := opt == int((_questions[_q_index] as Dictionary)["a"])
	if ok:
		_q_correct += 1
	_record_step_feedback(ok, "破招!" if ok else "失机", JADE if ok else CRIMSON)
	WuxiaUiSfx.play(self, "seal_stamp", -7.0 if ok else -10.0)
	_q_index += 1
	_show_question()


# ---------------- forge ----------------
func _start_forge() -> void:
	_tea_pos = 0.0
	_tea_dir = 1.0
	_tea_hits = 0
	_tea_tries = 0
	_running = true
	_body.add_child(_lbl(("精进要求：三锤须全中火候窄区！" if _tier >= 2 else "趁游标落入中央金黄区间时「落锤打铁」（空格/点击），火花四溅三锤中两锤即成！"), 17, MUTED))
	_tea_bar = _ForgeAnvilCanvas.new()
	_tea_bar.name = "ForgeGauge"
	_tea_bar.custom_minimum_size = Vector2(640, 160)
	_tea_bar.set("zone_lo", 0.43 if _tier >= 2 else 0.39)
	_tea_bar.set("zone_hi", 0.57 if _tier >= 2 else 0.61)
	_body.add_child(_tea_bar)
	_body.add_child(_btn("落锤打铁！", "ForgeStrikeButton", _strike_forge, true))
	_status_lbl.text = "炉火正盛……（0/3）"


func _strike_forge() -> void:
	if not _running:
		return
	_tea_tries += 1
	var lo := 0.43 if _tier >= 2 else 0.39
	var hi := 0.57 if _tier >= 2 else 0.61
	var ok := _tea_pos >= lo and _tea_pos <= hi
	if ok:
		_tea_hits += 1
	WuxiaUiSfx.play(self, "anvil_clang" if ok else "seal_stamp", -5.0 if ok else -8.0)
	if is_instance_valid(_tea_bar):
		_tea_bar.set("sparks_t", 1.0)
		_tea_bar.set("heat_hits", _tea_hits)
	_record_step_feedback(ok, "正中!" if ok else "偏寸", GOLD if ok else CRIMSON)
	_status_lbl.text = "第 %d 锤：%s（正中 %d/3）" % [_tea_tries, ("金花四溅，力道极准！" if ok else "略偏半寸"), _tea_hits]
	if _tea_tries >= 3:
		_finish(score_forge(_tea_hits, _tier))


# ---------------- fishing (物理拉力收线) ----------------
func _start_fishing() -> void:
	_fish_progress = 0.25
	_fish_tension = 0.22
	_fish_thrashing = false
	_fish_thrash_timer = 1.6
	_fish_reeling = false
	_fish_snapped = false
	_fish_reel_sfx_cd = 0.0
	_time_left = 16.0 if _tier >= 2 else 18.0
	_running = true
	WuxiaUiSfx.play(self, "water_splash", -7.0)
	_body.add_child(_lbl("长按「收线牵鲤」或按住【空格】拉近金色锦鲤！注意顶栏鱼线拉力：大鱼翻浪发力时请松手泄力。", 16, MUTED))
	_fish_canvas = _FishingStreamCanvas.new()
	_fish_canvas.name = "FishingStreamCanvas"
	_fish_canvas.custom_minimum_size = Vector2(640, 195)
	_body.add_child(_fish_canvas)
	var reel_b := Button.new()
	reel_b.name = "FishingReelButton"
	reel_b.text = "按住收线牵鲤（空格 / 长按左键）"
	reel_b.custom_minimum_size = Vector2(320, 42)
	reel_b.add_theme_font_size_override("font_size", 17)
	_style_button(reel_b, true)
	reel_b.button_down.connect(func() -> void: _fish_reeling = true)
	reel_b.button_up.connect(func() -> void: _fish_reeling = false)
	reel_b.mouse_exited.connect(func() -> void: _fish_reeling = false)
	_body.add_child(reel_b)
	_status_lbl.text = "鱼汛初动 · 长按收线！余 %d 秒" % ceili(_time_left)


# ---------------- calligraphy ----------------
func _start_calligraphy() -> void:
	_questions = CALLIGRAPHY_PROMPTS.duplicate(true)
	_questions.shuffle()
	_questions = _questions.slice(0, 3)
	_q_index = 0
	_q_correct = 0
	_time_left = 13.0 if _tier >= 2 else 18.0
	_running = true
	_show_calligraphy_prompt()


func _show_calligraphy_prompt() -> void:
	var old := _body.get_node_or_null("CalligraphyQuestionBox")
	if old != null:
		old.queue_free()
		_body.remove_child(old)
	if _q_index >= _questions.size():
		_finish(score_calligraphy(_q_correct, _tier))
		return
	var q: Dictionary = _questions[_q_index]
	var box := VBoxContainer.new()
	box.name = "CalligraphyQuestionBox"
	box.add_theme_constant_override("separation", 8)
	_body.add_child(box)
	var ql := _lbl("第 %d/3 帖  %s" % [_q_index + 1, str(q["q"])], 20, INK)
	ql.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(ql)
	var order := [0, 1, 2]
	order.shuffle()
	for oi: int in order:
		var ob := _btn(str((q["opts"] as Array)[oi]), "CalligraphyOpt_%d" % oi, _answer_calligraphy.bind(oi))
		ob.custom_minimum_size = Vector2(600, 40)
		box.add_child(ob)
	_status_lbl.text = "已题成 %d/3 帖 · 余 %d 秒" % [_q_correct, ceili(_time_left)]


func _answer_calligraphy(opt: int) -> void:
	if not _running:
		return
	var ok := opt == int((_questions[_q_index] as Dictionary)["a"])
	if ok:
		_q_correct += 1
	_record_step_feedback(ok, "好帖!" if ok else "微偏", JADE if ok else CRIMSON)
	WuxiaUiSfx.play(self, "seal_stamp", -7.0 if ok else -10.0)
	_q_index += 1
	_show_calligraphy_prompt()


# ---------------- common ----------------
func _process(delta: float) -> void:
	if not _running:
		return
	if kind == "herb":
		_time_left -= delta
		_update_herb_status()
		if _time_left <= 0.0:
			_finish(score_herb(_picked, _recipe))
	elif kind == "calligraphy":
		_time_left -= delta
		_status_lbl.text = "已题成 %d/3 帖 · 余 %d 秒" % [_q_correct, ceili(maxf(0.0, _time_left))]
		if _time_left <= 0.0:
			_finish(score_calligraphy(_q_correct, _tier))
	elif kind == "fishing":
		_time_left -= delta
		_fish_thrash_timer -= delta
		if _fish_thrash_timer <= 0.0:
			_fish_thrashing = not _fish_thrashing
			_fish_thrash_timer = (1.15 if _fish_thrashing else 1.85) if _tier >= 2 else (0.95 if _fish_thrashing else 2.25)
			if _fish_thrashing:
				WuxiaUiSfx.play(self, "water_splash", -8.0)
		var space_held := Input.is_key_pressed(KEY_SPACE)
		var pulling := _fish_reeling or space_held
		if pulling:
			var t_rate := (0.68 if _fish_thrashing else 0.28) if _tier >= 2 else (0.56 if _fish_thrashing else 0.22)
			_fish_tension = minf(1.05, _fish_tension + delta * t_rate)
			_fish_progress = minf(1.0, _fish_progress + delta * (0.14 if _fish_thrashing else 0.29))
			_fish_reel_sfx_cd -= delta
			if _fish_reel_sfx_cd <= 0.0:
				_fish_reel_sfx_cd = 0.19
				WuxiaUiSfx.play(self, "reel_click", -10.0, 0.08)
		else:
			_fish_tension = maxf(0.06, _fish_tension - delta * 0.44)
			_fish_progress = maxf(0.0, _fish_progress - delta * (0.09 if _fish_thrashing else 0.04))
		if is_instance_valid(_fish_canvas):
			_fish_canvas.set("progress", _fish_progress)
			_fish_canvas.set("tension", _fish_tension)
			_fish_canvas.set("thrashing", _fish_thrashing)
			_fish_canvas.set("pulling", pulling)
			_fish_canvas.set("t", float(_fish_canvas.get("t")) + delta)
			_fish_canvas.queue_redraw()
		_status_lbl.text = "%s · 进岸 %d%% · 拉力 %d%% · 余 %d 秒" % [
			("大鱼急冲！快松手泄力！" if _fish_thrashing else "溪水静流 · 按住收线"),
			int(round(_fish_progress * 100.0)),
			int(round(_fish_tension * 100.0)),
			ceili(maxf(0.0, _time_left)),
		]
		if _fish_progress >= 0.55 and _fish_milestone < 1:
			_fish_milestone = 1
			_record_step_feedback(true, "引鱼!", JADE)
		elif _fish_progress >= 0.85 and _fish_milestone < 2:
			_fish_milestone = 2
			_record_step_feedback(true, "近岸!", GOLD)
		if _fish_tension >= 0.99:
			_fish_snapped = true
			WuxiaUiSfx.play(self, "seal_stamp", -4.0)
			_finish(false)
			return
		if _fish_progress >= 1.0:
			WuxiaUiSfx.play(self, "water_splash", -4.0)
			_finish(score_fishing(_fish_progress, _fish_snapped, _tier))
			return
		if _time_left <= 0.0:
			_finish(false)
	elif kind in ["tea", "forge"] and is_instance_valid(_tea_bar):
		var base_spd := 1.28 if kind == "forge" else 1.15
		var spd := (base_spd + 0.48) if _tier >= 2 else base_spd
		_tea_pos += _tea_dir * delta * spd
		if _tea_pos >= 1.0:
			_tea_pos = 1.0
			_tea_dir = -1.0
		elif _tea_pos <= 0.0:
			_tea_pos = 0.0
			_tea_dir = 1.0
		_tea_bar.set("pos", _tea_pos)
		_tea_bar.set("t", float(_tea_bar.get("t")) + delta)
		if kind == "forge":
			_tea_bar.set("sparks_t", maxf(0.0, float(_tea_bar.get("sparks_t")) - delta * 2.2))
		else:
			_tea_bar.set("splash_t", maxf(0.0, float(_tea_bar.get("splash_t")) - delta * 2.4))
		_tea_bar.queue_redraw()


func _finish(won: bool) -> void:
	if _done:
		return
	_done = true
	_running = false
	_record_step_feedback(won, "大成!" if won else "未成", GOLD if won else CRIMSON)
	var msg := apply_result(kind, won, _session, _free, _tier)
	_status_lbl.text = ("◆ 成！" if won else "◇ 未成。") + msg
	_status_lbl.add_theme_color_override("font_color", JADE if won else CRIMSON)
	_add_close_button()
	finished.emit(kind, won, msg)


func _add_close_button() -> void:
	var c := _btn("合上 [Esc]", "MinigameClose", func() -> void: closed.emit(), true)
	_body.add_child(c)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		var ke := event as InputEventKey
		if ke.keycode == KEY_ESCAPE:
			accept_event()
			if _running:
				_finish(false)
			closed.emit()
		elif ke.keycode == KEY_SPACE and kind in ["tea", "forge"] and _running:
			accept_event()
			if kind == "forge":
				_strike_forge()
			else:
				_strike_tea()


class _TeaBowlCanvas extends Control:
	var pos := 0.0
	var zone_lo := 0.40
	var zone_hi := 0.60
	var hits_done := 0
	var splash_t := 0.0
	var t := 0.0

	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(0, 0, w, h), Color("#ece2cd"))
		draw_rect(Rect2(0, 0, w, h), Color("#8b754f"), false, 1.5)
		# Song celadon bowl top-down view
		var bc := Vector2(w * 0.5, h * 0.40)
		draw_circle(bc, 48.0, Color("#4c6c61"))
		draw_circle(bc, 42.0, Color("#739789"))
		draw_circle(bc, 35.0, Color("#3a694e"))
		# Boiling tea froth rings
		for ri: int in (2 + hits_done):
			var rr := 10.0 + ri * 7.5 + sin(t * 4.0 + ri) * 2.0
			draw_arc(bc, rr, 0, TAU, 24, Color(0.94, 0.96, 0.88, 0.55), 2.0)
		if splash_t > 0.01:
			draw_arc(bc, 22.0 + (1.0 - splash_t) * 26.0, 0, TAU, 24, Color(1.0, 0.95, 0.72, splash_t), 3.0)
		# Steam wisps
		for si: int in 3:
			var sy := bc.y - 12.0 - fmod(t * 28.0 + si * 16.0, 42.0)
			draw_arc(Vector2(bc.x - 16.0 + si * 16.0 + sin(t * 3.0 + si) * 4.0, sy), 6.0, 0.2, PI - 0.2, 8, Color(1, 1, 1, 0.45), 1.8)
		# Timing bar at bottom
		var bar := Rect2(20, h - 38, w - 40, 26)
		draw_rect(bar, Color("#dcd0b6"))
		draw_rect(Rect2(bar.position.x + bar.size.x * zone_lo, bar.position.y, bar.size.x * (zone_hi - zone_lo), bar.size.y), Color("#e0b85c"))
		draw_rect(bar, Color("#8b754f"), false, 2.0)
		var x := bar.position.x + bar.size.x * pos
		draw_line(Vector2(x, bar.position.y - 4), Vector2(x, bar.position.y + bar.size.y + 4), Color("#2f6356"), 4.0)


class _ForgeAnvilCanvas extends Control:
	var pos := 0.0
	var zone_lo := 0.39
	var zone_hi := 0.61
	var sparks_t := 0.0
	var heat_hits := 0
	var t := 0.0

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var shake_x := sin(t * 42.0) * sparks_t * 5.0
		draw_rect(Rect2(0, 0, w, h), Color("#2c221b"))
		draw_rect(Rect2(0, 0, w, h), Color("#9d7942"), false, 2.0)
		# Furnace dome on left
		var fc := Vector2(w * 0.26 + shake_x, h * 0.46)
		draw_circle(fc, 42.0, Color("#56483e"))
		draw_circle(fc + Vector2(0, 10), 24.0, Color(0.98, 0.56 + 0.22 * sin(t * 7.0), 0.16))
		# Iron anvil & glowing blade on right
		var ac := Vector2(w * 0.62 + shake_x, h * 0.54)
		draw_rect(Rect2(ac.x - 42, ac.y - 8, 84, 18), Color("#4e5358"))
		draw_rect(Rect2(ac.x - 22, ac.y + 10, 44, 24), Color("#3a3e42"))
		var blade_col := Color("#f5a638").lerp(Color("#fff2ad"), clampf(float(heat_hits) * 0.35 + sparks_t * 0.5, 0.0, 1.0))
		draw_line(ac + Vector2(-46, -12), ac + Vector2(48, -12), blade_col, 7.0)
		# Hammer swinging
		var swing := -0.65 + sparks_t * 0.85
		var hpivot := ac + Vector2(36, -54)
		draw_line(hpivot, hpivot + Vector2(cos(swing + PI * 0.72) * 34.0, sin(swing + PI * 0.72) * 34.0), Color("#7a5230"), 4.0)
		draw_rect(Rect2(ac.x - 10, ac.y - 38 + (1.0 - sparks_t) * -12.0, 22, 14), Color("#6d7278"))
		# Spark particles on strike
		if sparks_t > 0.02:
			for si: int in 12:
				var ang := float(si) * TAU / 12.0 + t * 2.0
				var dist := (1.0 - sparks_t) * 68.0 + 12.0
				var sp := ac + Vector2(0, -14) + Vector2(cos(ang), sin(ang)) * dist
				draw_circle(sp, 3.0 * sparks_t, Color("#ffd86b"))
		# Gauge bar at bottom
		var bar := Rect2(20, h - 36, w - 40, 24)
		draw_rect(bar, Color("#4a3a2d"))
		draw_rect(Rect2(bar.position.x + bar.size.x * zone_lo, bar.position.y, bar.size.x * (zone_hi - zone_lo), bar.size.y), Color("#e69c38"))
		draw_rect(bar, Color("#c89b42"), false, 1.8)
		var x := bar.position.x + bar.size.x * pos
		draw_line(Vector2(x, bar.position.y - 4), Vector2(x, bar.position.y + bar.size.y + 4), Color("#fff8dc"), 4.0)


class _FishingStreamCanvas extends Control:
	var progress := 0.25
	var tension := 0.22
	var thrashing := false
	var pulling := false
	var t := 0.0

	func _draw() -> void:
		var w := size.x
		var h := size.y
		# Mountain bank + teal Shu stream
		draw_rect(Rect2(0, 0, w, h), Color("#dce6df"))
		draw_rect(Rect2(0, h * 0.34, w, h * 0.66), Color("#598c84"))
		draw_rect(Rect2(0, h * 0.34, 88, h * 0.66), Color("#7b6d54")) # Stone bank on left
		draw_rect(Rect2(0, 0, w, h), Color("#8b754f"), false, 2.0)

		# Animated ripples
		for ri: int in 6:
			var rx := fmod(120.0 + ri * 95.0 - t * 28.0, w - 120.0) + 100.0
			var ry := h * (0.48 + (ri % 3) * 0.14)
			draw_line(Vector2(rx, ry), Vector2(rx + 28.0, ry), Color(0.86, 0.94, 0.92, 0.35), 2.0)

		# Fishing rod & taut line from stone bank to swimming carp
		var rod_tip := Vector2(118.0, h * 0.24 + (8.0 if pulling else 0.0))
		draw_line(Vector2(28.0, h * 0.60), rod_tip, Color("#5b3e22"), 4.0)
		var fish_x := lerpf(w - 58.0, 128.0, clampf(progress, 0.0, 1.0))
		var fish_y := h * 0.66 + (sin(t * 28.0) * 12.0 if thrashing else sin(t * 4.0) * 4.0)
		draw_line(rod_tip, Vector2(fish_x, fish_y), Color("#fff5dc") if tension < 0.78 else Color("#ff5b4d"), 1.5 + tension * 1.5)

		# Splash rings around fish
		if thrashing or pulling:
			draw_arc(Vector2(fish_x, fish_y), 18.0 + sin(t * 14.0) * 6.0, 0, TAU, 20, Color(0.95, 0.98, 1.0, 0.55), 2.0)

		# Golden carp silhouette
		draw_circle(Vector2(fish_x, fish_y), 13.0, Color("#e89a38"))
		draw_colored_polygon(PackedVector2Array([
			Vector2(fish_x + 10.0, fish_y), Vector2(fish_x + 24.0, fish_y - 9.0), Vector2(fish_x + 24.0, fish_y + 9.0),
		]), Color("#cf7224"))

		# Top HUD: Shore progress & Line tension bars
		var font := get_theme_default_font()
		draw_string(font, Vector2(16, 22), "牵鲤上岸", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#2c2924"))
		draw_rect(Rect2(84, 10, 210, 14), Color("#c6ccb8"))
		draw_rect(Rect2(84, 10, 210.0 * clampf(progress, 0.0, 1.0), 14), Color("#2f6356"))
		draw_rect(Rect2(84, 10, 210, 14), Color("#2c2924"), false, 1.2)

		draw_string(font, Vector2(320, 22), "鱼线拉力", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#8a392c") if thrashing else Color("#2c2924"))
		draw_rect(Rect2(388, 10, 228, 14), Color("#e5dcc8"))
		draw_rect(Rect2(388 + 228 * 0.78, 10, 228 * 0.22, 14), Color(0.85, 0.28, 0.24, 0.35))
		var t_col := Color("#c63327") if tension >= 0.78 else Color("#d99c38")
		draw_rect(Rect2(388, 10, 228.0 * clampf(tension, 0.0, 1.0), 14), t_col)
		draw_rect(Rect2(388, 10, 228, 14), Color("#2c2924"), false, 1.2)


class _MinigameVfxLayer extends Control:
	var _particles: Array[Dictionary] = []
	var _stamps: Array[Dictionary] = []

	func _init() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 4

	func burst(stamp_text: String, accent: Color, is_good: bool) -> void:
		var orig := Vector2(size.x * 0.5, size.y * 0.44) if size.x > 10.0 else Vector2(360.0, 220.0)
		_stamps.append({"text": stamp_text, "pos": orig, "col": accent, "life": 0.72, "max_life": 0.72})
		var p_cnt := 14 if is_good else 7
		for pi: int in p_cnt:
			var ang := float(pi) * TAU / float(p_cnt) + randf_range(-0.2, 0.2)
			var spd := randf_range(75.0, 185.0) if is_good else randf_range(40.0, 95.0)
			_particles.append({
				"pos": orig + Vector2(randf_range(-16.0, 16.0), randf_range(-10.0, 10.0)),
				"vel": Vector2(cos(ang), sin(ang)) * spd,
				"col": accent.lightened(0.25) if is_good else accent,
				"rad": randf_range(2.6, 5.2) if is_good else randf_range(2.0, 3.4),
				"life": 0.58,
				"max_life": 0.58,
			})
		queue_redraw()

	func _process(delta: float) -> void:
		if _particles.is_empty() and _stamps.is_empty():
			return
		for i in range(_particles.size() - 1, -1, -1):
			var p: Dictionary = _particles[i]
			var life := float(p["life"]) - delta
			if life <= 0.0:
				_particles.remove_at(i)
			else:
				p["life"] = life
				p["pos"] = (p["pos"] as Vector2) + (p["vel"] as Vector2) * delta
				p["vel"] = (p["vel"] as Vector2) * (1.0 - minf(0.9, delta * 3.2))
		for j in range(_stamps.size() - 1, -1, -1):
			var s: Dictionary = _stamps[j]
			var sl := float(s["life"]) - delta
			if sl <= 0.0:
				_stamps.remove_at(j)
			else:
				s["life"] = sl
				s["pos"] = (s["pos"] as Vector2) + Vector2(0.0, -34.0 * delta)
		queue_redraw()

	func _draw() -> void:
		for p: Dictionary in _particles:
			var a := clampf(float(p["life"]) / float(p["max_life"]), 0.0, 1.0)
			var c: Color = p["col"] as Color
			draw_circle(p["pos"] as Vector2, float(p["rad"]) * (0.4 + 0.6 * a), Color(c.r, c.g, c.b, a))
		var font := get_theme_default_font()
		for s: Dictionary in _stamps:
			var sa := clampf(float(s["life"]) / float(s["max_life"]), 0.0, 1.0)
			var sc: Color = s["col"] as Color
			var spos: Vector2 = s["pos"] as Vector2
			draw_string(font, spos + Vector2(-34.0, 2.0), str(s["text"]), HORIZONTAL_ALIGNMENT_CENTER, 88, 22, Color(0.05, 0.04, 0.03, sa * 0.7))
			draw_string(font, spos + Vector2(-36.0, 0.0), str(s["text"]), HORIZONTAL_ALIGNMENT_CENTER, 88, 22, Color(sc.r, sc.g, sc.b, sa))
