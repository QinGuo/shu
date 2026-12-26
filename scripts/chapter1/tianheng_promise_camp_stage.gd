extends Control
class_name TianhengPromiseCampStage
## Interactive 30-second Chapter 7 Snow-Step Camp slice: 【承诺场·绝顶雪阶下】
## Only launches on the righteous route; dark routes never trigger this camp.

signal promise_completed(result: Dictionary)
signal preview_closed()

const RomanceCls := preload("res://scripts/chapter1/shu_romance_state.gd")
const MotionCls := preload("res://scripts/chapter1/wuxia_character_motion.gd")
const WuxiaVoiceStreamer := preload("res://scripts/chapter1/wuxia_voice_streamer.gd")

const TEX_BACKDROP := "res://assets/art/battle_plates/plate_tianheng_summit.webp"
const TEX_PORTRAITS := {
	"jiang": "res://assets/art/chapter1_cast/busts/jiang_smile.webp",
	"L_warm": "res://assets/art/chapter1_cast/busts/tinglan_smile.webp",
	"L_cool": "res://assets/art/chapter1_cast/busts/tinglan_worried.webp",
	"H_warm": "res://assets/art/chapter1_cast/busts/hongying_smile.webp",
	"H_cool": "res://assets/art/chapter1_cast/busts/hongying_fierce.webp",
	"C_warm": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp",
	"C_cool": "res://assets/art/chapter1_cast/busts/chuxi_worried.webp",
}
const HEROINE_MOTION_IDS := {
	"L": "tinglan",
	"H": "hongying",
	"C": "chuxi",
}
const HEROINE_LOCO_PATHS := {
	"L": "res://assets/art/chapter1_cast/tinglan_locomotion.webp",
	"H": "res://assets/art/chapter1_cast/hongying_locomotion.webp",
	"C": "res://assets/art/chapter1_cast/chuxi_locomotion.webp",
}

const CAMP_DURATION_SEC := 30.0
const WALK_BOUNDS := Rect2(0.08, 0.24, 0.84, 0.64)
const PLAYER_SPEED_NORM := 0.34
const INTERACT_RADIUS_NORM := 0.125

const CORNER_SPECS := {
	"L": {
		"name": "沈听岚",
		"spot": "西廊油灯下",
		"pos": Vector2(0.17, 0.38),
		"facing": 1.0,
		"accent": Color("#86C5DA"),
	},
	"H": {
		"name": "祝红缨",
		"spot": "东角马柱前",
		"pos": Vector2(0.83, 0.38),
		"facing": -1.0,
		"accent": Color("#E07A5F"),
	},
	"C": {
		"name": "林楚汐",
		"spot": "南檐廊柱边",
		"pos": Vector2(0.50, 0.78),
		"facing": -1.0,
		"accent": Color("#7BC4A4"),
	},
}
const SOLO_POS := Vector2(0.50, 0.26)

var _romance: RefCounted = RomanceCls.new()
var _eval: Dictionary = {}
var _sandbox_mode: bool = false
var _finished: bool = false
var _time_left: float = CAMP_DURATION_SEC
var _dialogue_open_corner: String = ""
var _selected_result_promise: String = ""

var _player_pos: Vector2 = Vector2(0.50, 0.50)
var _walk_target: Vector2 = Vector2(-1.0, -1.0)
var _player_facing: float = 1.0
var _player_motion: RefCounted = MotionCls.new()
var _npc_motions: Dictionary = {}
var _tex_cache: Dictionary = {}

# UI nodes
var _backdrop_rect: TextureRect
var _arena_layer: Control
var _snow_overlay: Control
var _timer_lbl: Label
var _timer_bar: ProgressBar
var _relic_lbl: Label
var _hint_lbl: Label
var _preview_btn: Button
var _sandbox_bar: HBoxContainer

var _player_sprite: TextureRect
var _player_shadow: Panel
var _corner_nodes: Dictionary = {}
var _solo_btn: Button

var _dialog_panel: PanelContainer
var _dialog_bust: TextureRect
var _dialog_title: Label
var _dialog_status: Label
var _dialog_body: RichTextLabel
var _dialog_accept_btn: Button
var _dialog_decline_btn: Button
var _dialog_replay_btn: Button
var _active_voice_clip_id: String = ""

var _epilogue_panel: PanelContainer
var _epilogue_title: Label
var _epilogue_body: Label
var _epilogue_finish_btn: Button

var _snowflakes: Array[Dictionary] = []


class SnowDrawControl extends Control:
	var owner_stage: Node

	func _draw() -> void:
		if owner_stage == null:
			return
		var sz := size
		if sz.x < 10.0 or sz.y < 10.0:
			return
		# Draw warm lantern ground halos at 3 corners
		var spots: Dictionary = owner_stage.get("CORNER_SPECS") as Dictionary
		for cid: String in ["L", "H", "C"]:
			var spec: Dictionary = spots[cid] as Dictionary
			var npos: Vector2 = spec["pos"] as Vector2
			var center := Vector2(npos.x * sz.x, npos.y * sz.y)
			var col: Color = spec["accent"] as Color
			draw_circle(center, 58.0, Color(col.r, col.g, col.b, 0.12))
			draw_circle(center, 30.0, Color(col.r, col.g, col.b, 0.18))
		# Draw target marker when click-walking
		var tgt: Vector2 = owner_stage.get("_walk_target") as Vector2
		if tgt.x >= 0.0:
			var t_px := Vector2(tgt.x * sz.x, tgt.y * sz.y)
			draw_arc(t_px, 16.0, 0.0, TAU, 24, Color(0.95, 0.87, 0.62, 0.72), 2.0)
		# Draw drifting snowflakes
		var flakes: Array = owner_stage.get("_snowflakes") as Array
		for f_v: Variant in flakes:
			var f: Dictionary = f_v as Dictionary
			var p := Vector2(float(f.get("x", 0.5)) * sz.x, float(f.get("y", 0.5)) * sz.y)
			draw_circle(p, float(f.get("r", 2.0)), Color(0.94, 0.97, 1.0, float(f.get("a", 0.55))))


func _init() -> void:
	name = "TianhengPromiseCampStage"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 1320
	_player_motion.call("set_character", "jiang")
	for cid: String in ["L", "H", "C"]:
		var nm := str(HEROINE_MOTION_IDS[cid])
		var m := MotionCls.new()
		m.call("set_character", nm, {
			"tex": str(HEROINE_LOCO_PATHS[cid]),
			"region": Rect2(0.0, 0.0, 256.0, 288.0),
			"body_ref_h": 236.0,
		})
		_npc_motions[cid] = m
	_seed_snowflakes()
	_build_ui()


func present(source_data: Dictionary = {}, sandbox_mode: bool = false, theme_res: Theme = null) -> void:
	## Initialize the Chapter 7 camp stage from either session flags or explicit choices.
	if theme_res != null:
		theme = theme_res
	_sandbox_mode = sandbox_mode
	_finished = false
	_time_left = CAMP_DURATION_SEC
	_dialogue_open_corner = ""
	_selected_result_promise = ""
	_player_pos = Vector2(0.50, 0.50)
	_walk_target = Vector2(-1.0, -1.0)
	_player_facing = 1.0

	if source_data.has("choices") or source_data.has("origin") or source_data.has("l2_choice"):
		_romance = RomanceCls.from_dict(source_data)
	elif source_data.get("flags") is Dictionary:
		_romance = RomanceCls.from_flags(source_data["flags"] as Dictionary)
	elif not source_data.is_empty():
		_romance = RomanceCls.from_flags(source_data)
	else:
		_romance = RomanceCls.new({"active": true})

	_eval = _romance.call("evaluate") as Dictionary
	if is_instance_valid(_sandbox_bar):
		_sandbox_bar.visible = _sandbox_mode
	if is_instance_valid(_preview_btn):
		_preview_btn.visible = _sandbox_mode
	_dialog_panel.visible = false
	_epilogue_panel.visible = false
	visible = true
	_refresh_hud_and_corners()
	_sync_positions(0.0)


func _ready() -> void:
	set_process(true)
	set_process_input(true)
	_sync_positions(0.0)


func _process(delta: float) -> void:
	if not visible:
		return
	step_simulation(delta)


func step_simulation(delta: float) -> void:
	## Advance camp countdown, player free-walk kinematics, snow particles, and proximity prompt.
	_animate_snow(delta)
	var is_walking := false
	var want_run := Input.is_key_pressed(KEY_SHIFT)

	if not _finished and _dialogue_open_corner.is_empty() and not _epilogue_panel.visible:
		# Countdown runs strictly during camp movement/exploration
		_time_left = maxf(0.0, _time_left - delta)
		if _time_left <= 0.0:
			_trigger_timeout_auto_depart()
			return

		var input_vec := _read_keyboard_move_vector()
		if input_vec.length_squared() > 0.001:
			_walk_target = Vector2(-1.0, -1.0)
			var spd := PLAYER_SPEED_NORM * (1.35 if want_run else 1.0)
			_player_pos += input_vec.normalized() * spd * delta
			_player_facing = 1.0 if input_vec.x >= 0.0 else -1.0
			is_walking = true
		elif _walk_target.x >= 0.0:
			var diff := _walk_target - _player_pos
			var dist := diff.length()
			if dist <= 0.012:
				_player_pos = _walk_target
				_walk_target = Vector2(-1.0, -1.0)
			else:
				var step_d := minf(dist, PLAYER_SPEED_NORM * 1.12 * delta)
				_player_pos += diff.normalized() * step_d
				if absf(diff.x) > 0.005:
					_player_facing = 1.0 if diff.x >= 0.0 else -1.0
				is_walking = true

		_player_pos.x = clampf(_player_pos.x, WALK_BOUNDS.position.x, WALK_BOUNDS.end.x)
		_player_pos.y = clampf(_player_pos.y, WALK_BOUNDS.position.y, WALK_BOUNDS.end.y)

	_player_motion.call("step", delta, is_walking, want_run)
	for cid: String in ["L", "H", "C"]:
		(_npc_motions[cid] as RefCounted).call("step", delta, false, false)

	_refresh_hud_and_corners()
	_sync_positions(delta)
	if is_instance_valid(_snow_overlay):
		_snow_overlay.queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey:
		var k := event as InputEventKey
		if k.pressed and not k.echo:
			if k.keycode == KEY_ESCAPE and not _dialogue_open_corner.is_empty():
				_close_corner_dialogue()
				get_viewport().set_input_as_handled()
			elif (k.keycode == KEY_E or k.keycode == KEY_SPACE or k.keycode == KEY_ENTER) and _dialogue_open_corner.is_empty() and not _finished:
				var near := nearest_interactable_id()
				if near == "solo":
					confirm_solo()
					get_viewport().set_input_as_handled()
				elif near == "L" or near == "H" or near == "C":
					open_corner_dialogue(near)
					get_viewport().set_input_as_handled()


func move_to_corner(target_id: String) -> void:
	## Walk directly to a corner station ("L" | "H" | "C" | "solo") for automated/click navigation.
	if CORNER_SPECS.has(target_id):
		var pos: Vector2 = (CORNER_SPECS[target_id] as Dictionary)["pos"] as Vector2
		_player_pos = pos + Vector2(-0.04 if pos.x > 0.5 else 0.04, 0.03)
		_walk_target = Vector2(-1.0, -1.0)
	elif target_id == "solo":
		_player_pos = SOLO_POS + Vector2(0.0, 0.04)
		_walk_target = Vector2(-1.0, -1.0)
	_sync_positions(0.0)
	_refresh_hud_and_corners()


func nearest_interactable_id() -> String:
	var best_id := ""
	var best_d := INTERACT_RADIUS_NORM
	for cid: String in ["L", "H", "C"]:
		var d := _player_pos.distance_to((CORNER_SPECS[cid] as Dictionary)["pos"] as Vector2)
		if d <= best_d:
			best_d = d
			best_id = cid
	if _player_pos.distance_to(SOLO_POS) <= best_d:
		best_id = "solo"
	return best_id


func open_corner_dialogue(corner_id: String) -> void:
	## Move up to the chosen heroine corner and populate dynamic branch options.
	if _finished or not CORNER_SPECS.has(corner_id):
		return
	move_to_corner(corner_id)
	_dialogue_open_corner = corner_id

	var spec: Dictionary = CORNER_SPECS[corner_id] as Dictionary
	var h_name := str(spec["name"])
	var spot := str(spec["spot"])
	var elig := bool((_eval.get("eligible", {}) as Dictionary).get(corner_id, false))
	var harm_s := str((_eval.get("harm_post", {}) as Dictionary).get(corner_id, "none"))
	var c_cause := str(_eval.get("c_harm_cause", "none"))
	var relic := str(_eval.get("relic", "旧粗瓷茶盏"))
	var eff_route := str(_eval.get("effective_route", "righteous"))

	var bust_key := "%s_%s" % [corner_id, "warm" if elig else "cool"]
	var bust_tex := _load_tex(str(TEX_PORTRAITS.get(bust_key, TEX_PORTRAITS["jiang"])))
	if is_instance_valid(_dialog_bust) and bust_tex != null:
		_dialog_bust.texture = bust_tex

	_dialog_title.text = "%s · %s" % [spot, h_name]
	var data := _build_corner_dialogue_data(corner_id, elig, harm_s, c_cause, relic, eff_route)
	_dialog_status.text = str(data["status"])
	_dialog_body.text = str(data["body"])
	_dialog_accept_btn.visible = bool(data["can_commit"])
	_dialog_accept_btn.text = str(data["accept_label"])
	_dialog_decline_btn.text = str(data["decline_label"])
	_active_voice_clip_id = str(data.get("voice_clip_id", ""))
	if is_instance_valid(_dialog_replay_btn):
		_dialog_replay_btn.visible = not _active_voice_clip_id.is_empty()
	if not _active_voice_clip_id.is_empty():
		WuxiaVoiceStreamer.play_clip(self, _active_voice_clip_id)
	_dialog_panel.visible = true
	_refresh_hud_and_corners()


func confirm_handover(heroine_id: String) -> void:
	## Commit unique heirloom handover to eligible heroine L/H/C, or record 'none' if ineligible.
	if _finished:
		return
	var elig := bool((_eval.get("eligible", {}) as Dictionary).get(heroine_id, false))
	if not elig:
		confirm_solo()
		return
	_selected_result_promise = heroine_id
	_romance.call("apply_choices", {"promise_target": heroine_id, "ch7_committed": true, "active": true})
	_eval = _romance.call("evaluate") as Dictionary
	_show_departure_epilogue(heroine_id)


func confirm_solo() -> void:
	## Confirm withholding the heirloom and departing alone north to Yanmen Gate.
	if _finished:
		return
	_selected_result_promise = "none"
	_romance.call("apply_choices", {"promise_target": "none", "ch7_committed": true, "active": true})
	_eval = _romance.call("evaluate") as Dictionary
	_show_departure_epilogue("none")


func force_timeout_for_test() -> void:
	## Deterministic helper for tests: expires the 30s camp timer without waiting real wall time.
	_time_left = 0.0
	_trigger_timeout_auto_depart()


func finish_and_emit() -> void:
	## Finalize the Chapter 7 camp stage and emit the committed romance evaluation.
	if _finished:
		return
	_finished = true
	WuxiaVoiceStreamer.stop_on(self)
	var p := _selected_result_promise if not _selected_result_promise.is_empty() else str(_eval.get("promise_target", "none"))
	var out := {
		"promise_target": p,
		"patch_l": bool(_romance.get("patch_l")),
		"patch_h": bool(_romance.get("patch_h")),
		"patch_c": bool(_romance.get("patch_c")),
		"patch_c_confess": bool(_romance.get("patch_c_confess")),
		"romance_eval": _eval.duplicate(true),
		"romance_dict": _romance.call("to_dict") as Dictionary,
	}
	visible = false
	promise_completed.emit(out)


func get_camp_snapshot() -> Dictionary:
	return {
		"time_left": _time_left,
		"player_pos": _player_pos,
		"dialogue_open": _dialogue_open_corner,
		"epilogue_open": _epilogue_panel.visible,
		"promise_target": str(_eval.get("promise_target", "none")),
		"eligible": (_eval.get("eligible", {}) as Dictionary).duplicate(),
		"harm_post": (_eval.get("harm_post", {}) as Dictionary).duplicate(),
		"relic": str(_eval.get("relic", "")),
		"accept_visible": _dialog_accept_btn.visible if is_instance_valid(_dialog_accept_btn) else false,
	}


func _build_corner_dialogue_data(
	cid: String,
	elig: bool,
	harm_s: String,
	c_cause: String,
	relic: String,
	eff_route: String
) -> Dictionary:
	if eff_route != "righteous":
		return {
			"voice_clip_id": "camp_dark_locked",
			"status": "暗线已定 · 【承诺场】不可交托情物",
			"can_commit": false,
			"accept_label": "",
			"decline_label": "抱拳离步 · 返回查看",
			"body": "此刻你已走上岔路，绝顶雪阶不曾停下问过彼此心思；诸人只按军令各自赴北。",
		}

	if cid == "L":
		if elig and harm_s == "patched":
			return {
				"voice_clip_id": "camp_L_patched",
				"status": "可定情 · 带疤立约（R7-B 补救相守）",
				"can_commit": true,
				"accept_label": "交出「%s」 · 立下带疤之约 ▶" % relic,
				"decline_label": "收回指尖 · 转身赴别处",
				"body": "西廊油灯微摇。沈听岚摸过青松剑鞘旧凹痕，笑意微凉却稳：\n「古坛那天你先抢了我的信，这账我记着。先把直话说在前面——打完雁门若能活着回去，重开一堂问话规矩，别再替我作主。」\n话未尽，却把左手边半寸台阶让给你挡风。",
			}
		if elig:
			return {
				"voice_clip_id": "camp_L_elig",
				"status": "可定情 · 正线专属（《霜剑同心》）",
				"can_commit": true,
				"accept_label": "交出「%s」 · 定情许约 ▶" % relic,
				"decline_label": "暂作同道诀别 · 前往别处",
				"body": "沈听岚拎着两盏油纸灯在西廊下等你。她把青松剑往石栏一靠：\n「别人都上马先去了，我留着等你问一句明白话。这件旧物若留给我，打完雁门回山，左手茶碗与头一课规矩，咱俩一起守。」",
			}
		if harm_s == "unhealed":
			return {
				"voice_clip_id": "camp_L_unhealed",
				"status": "未愈裂痕 · 仅存同门礼敬",
				"can_commit": false,
				"accept_label": "",
				"decline_label": "止步抱拳 · 前往别处",
				"body": "沈听岚隔着三尺油灯光抱拳一礼，眉眼清冷：\n「师弟，前方雁门军情十万火急，先各司其职。其余旧话，等山河安稳再议不迟。」",
			}
		return {
			"voice_clip_id": "camp_L_peer",
			"status": "生死师姐弟 · 情义未达恋人门坎",
			"can_commit": false,
			"accept_label": "",
			"decline_label": "接过行食 · 抱拳前行",
			"body": "沈听岚利落将两只水囊抛进你怀里，拍了拍你肩甲：\n「少废话，左边左翼我替你看着。雁门城头莫叫师门丢人！」",
		}

	if cid == "H":
		if elig and harm_s == "patched":
			return {
				"voice_clip_id": "camp_H_patched",
				"status": "可定情 · 带疤立约（R7-B 补救相守）",
				"can_commit": true,
				"accept_label": "交出「%s」 · 立下三年规矩之约 ▶" % relic,
				"decline_label": "留着旧物 · 转身赴别处",
				"body": "祝红缨靠在马柱旁把长枪擦得雪亮，腰间仍扣着那把库房备用铜匙：\n「万里桥那笔账我暂且先留自己腰上，看你三年规矩再议！不过你这家伙后来真扛住了——说吧，这「%s」放不放我行囊里？」" % relic,
			}
		if elig:
			return {
				"voice_clip_id": "camp_H_elig",
				"status": "可定情 · 正线专属（《赤卫归乡》）",
				"can_commit": true,
				"accept_label": "交出「%s」 · 定情许约 ▶" % relic,
				"decline_label": "暂且不交 · 转往别处",
				"body": "祝红缨正给赤红战马紧马带，一回头见你走来，眉梢立刻扬起：\n「别人都说我不爱说软话——行啊，我直说：把你那「%s」放进我行囊里，往后醉仙居九盏灯、三十二间商栈，都算你半个东家！」" % relic,
			}
		if harm_s == "unhealed":
			return {
				"voice_clip_id": "camp_H_unhealed",
				"status": "未愈裂痕 · 封埠旧伤未补",
				"can_commit": false,
				"accept_label": "",
				"decline_label": "收步告辞 · 走向别处",
				"body": "祝红缨重重勒紧马背革绳，侧身连眼尾都未往你袖口落：\n「赤卫商栈的船路我自己开，不劳江大侠多问。前锋马上启程，路上当心。」",
			}
		return {
			"voice_clip_id": "camp_H_peer",
			"status": "江湖同袍 · 并肩杀敌之情",
			"can_commit": false,
			"accept_label": "",
			"decline_label": "接过糖块 · 击掌上马",
			"body": "祝红缨随手抛过来两包冻糖，放声大笑：\n「算你路上够义气！雁门关前缺米缺药只管喊祝家旗号，少废话，上阵再碰酒！」",
		}

	# Corner C: Lin Chuxi
	if elig and harm_s == "patched":
		var cause_line := (
			"临安那张贴出去的地址单子，你刚才当众划破一剑护下了后半条命——城西柳巷那扇门框与竹篱井的三支香，等回来咱俩亲自去烧完。"
			if c_cause == "ledger"
			else "古坛里你替我担煞那半步险些把我压跨，如今你肯先开口问一句『替你扶着靶子』，我倒真敢把伞并过来半寸。"
		)
		return {
			"voice_clip_id": "camp_C_patched_ledger" if c_cause == "ledger" else "camp_C_patched_miasma",
			"status": "可定情 · 带疤立约（%s 补救相守）" % ("贴址单补救" if c_cause == "ledger" else "饮煞补坦白"),
			"can_commit": true,
			"accept_label": "交出「%s」 · 约定断桥再逢 ▶" % relic,
			"decline_label": "收妥旧物 · 转赴别处",
			"body": "南檐雪落无声，林楚汐慢慢收起碧荷油纸伞，目光停在你手心：\n「%s\n这件「%s」，若要交我替你收着，往后可不准再一个人压进心里。」" % [cause_line, relic],
		}
	if elig:
		return {
			"voice_clip_id": "camp_C_elig",
			"status": "可定情 · 正线专属（《断桥共伞》）",
			"can_commit": true,
			"accept_label": "交出「%s」 · 定情许约 ▶" % relic,
			"decline_label": "只作知音别 · 前往别处",
			"body": "林楚汐立在南檐廊柱旁，指尖顺着伞骨轻敲了一记旧韵：\n「听雨阁里的雨停了一半，剩下的半场雪，去雁门接着落。你手里那件「%s」愿不愿寄放我这把碧荷伞边，等春天临安断桥微雨一并还你？」" % relic,
		}
	if harm_s == "unhealed":
		var unhealed_note := (
			"临安长街帖与古坛双错已成不可挽回之伤。"
			if c_cause == "both"
			else "前尘裂痕尚未言明补全。"
		)
		return {
			"voice_clip_id": "camp_C_unhealed",
			"status": "未愈裂痕 · %s" % unhealed_note,
			"can_commit": false,
			"accept_label": "",
			"decline_label": "退后五步 · 抱拳前行",
			"body": "林楚汐静静合起碧荷伞退后五步，嗓音轻而清冷：\n「江少侠保重。名册与证词之事我必查到底，只是私下不再相问。北关见。」",
		}
	return {
		"voice_clip_id": "camp_C_peer",
		"status": "清友知音 · 同行不逾礼",
		"can_commit": false,
		"accept_label": "",
		"decline_label": "收下伞签 · 抱拳告辞",
		"body": "林楚汐递来一枚抄妥七户姓名缩写的青纸签，淡笑点头：\n「此番同赴雁门，愿诸事顺利。临安残书还缺半卷，来年春日若路过孤山，记得来讨一碗热茶。」",
	}


func _show_departure_epilogue(chosen: String) -> void:
	_dialogue_open_corner = ""
	_dialog_panel.visible = false
	var relic := str(_eval.get("relic", "旧粗瓷茶盏"))
	var ending_d: Dictionary = _eval.get("ending", {}) as Dictionary
	var end_title := str(ending_d.get("short_title", ending_d.get("title", "")))
	if chosen == "L" or chosen == "H" or chosen == "C":
		var who := str(RomanceCls.HEROINE_NAMES.get(chosen, ""))
		var other_names: Array[String] = []
		for oid: String in ["L", "H", "C"]:
			if oid != chosen:
				other_names.append(str(RomanceCls.HEROINE_NAMES[oid]))
		_epilogue_title.text = "信物既托 · 唯约 %s（%s）" % [who, end_title]
		_epilogue_body.text = "江砚秋把随身旧物「%s」亲手交入 %s 掌心。\n雪阶尽头鼓声三通，%s 各自利落翻身上马、牵马整备，向此处远远抱拳一笑——全无一丝争风失态，只约雁门城头并肩破关！" % [
			relic, who, " 与 ".join(other_names)
		]
	else:
		_epilogue_title.text = "收回旧物 · 独行北上（%s）" % end_title
		_epilogue_body.text = "雪钟催促声中，江砚秋终究把随身旧物「%s」贴身收妥。\n不强求、不误人，三人各自整装上马迎向太行雪幕，雁门北关之战仍全员齐聚、并肩无缺！" % relic
	_epilogue_panel.visible = true
	var ep_clip := ("camp_ep_%s" % chosen) if chosen in ["L", "H", "C"] else "camp_ep_solo"
	WuxiaVoiceStreamer.play_clip(self, ep_clip)
	_refresh_hud_and_corners()


func _trigger_timeout_auto_depart() -> void:
	if _finished or _epilogue_panel.visible:
		return
	confirm_solo()


func _close_corner_dialogue() -> void:
	WuxiaVoiceStreamer.stop_on(self)
	_dialogue_open_corner = ""
	_active_voice_clip_id = ""
	_dialog_panel.visible = false
	_refresh_hud_and_corners()


func _exit_tree() -> void:
	WuxiaVoiceStreamer.stop_on(self)


func _read_keyboard_move_vector() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		v.y += 1.0
	return v


func _on_arena_gui_input(event: InputEvent) -> void:
	if _finished or not _dialogue_open_corner.is_empty() or _epilogue_panel.visible:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			var sz := _arena_layer.size
			if sz.x > 10.0 and sz.y > 10.0:
				_walk_target = Vector2(
					clampf(mb.position.x / sz.x, WALK_BOUNDS.position.x, WALK_BOUNDS.end.x),
					clampf(mb.position.y / sz.y, WALK_BOUNDS.position.y, WALK_BOUNDS.end.y)
				)
				if _snow_overlay != null:
					_snow_overlay.queue_redraw()


func _refresh_hud_and_corners() -> void:
	if is_instance_valid(_timer_lbl):
		var paused_tag := "  （谈话暂缓读秒）" if not _dialogue_open_corner.is_empty() else ""
		_timer_lbl.text = "半支香军令 · 剩余 %.1f 秒%s" % [_time_left, paused_tag]
	if is_instance_valid(_timer_bar):
		_timer_bar.max_value = CAMP_DURATION_SEC
		_timer_bar.value = _time_left
	if is_instance_valid(_relic_lbl):
		var relic := str(_eval.get("relic", "旧粗瓷茶盏"))
		var p := str(_eval.get("promise_target", "none"))
		var sh := int(_eval.get("shadow_heart", 0))
		_relic_lbl.text = "随身旧物：「%s」  ｜  蒙尘 %d  ｜  当前定约：%s" % [
			relic,
			sh,
			str(RomanceCls.HEROINE_NAMES.get(p, "未立约 · 可择一人或独行")),
		]

	var near := nearest_interactable_id()
	if is_instance_valid(_hint_lbl):
		if not _dialogue_open_corner.is_empty():
			_hint_lbl.text = "正听取雪阶处言语 · 可选择交出随身旧物定情或收回指尖前往别处"
		elif near == "solo":
			_hint_lbl.text = "[E / 点击] 收回随身旧物 · 提前独行北上（不立情约）"
		elif CORNER_SPECS.has(near):
			_hint_lbl.text = "[E / 点击] 走近 %s · %s 交谈" % [
				str((CORNER_SPECS[near] as Dictionary)["spot"]),
				str((CORNER_SPECS[near] as Dictionary)["name"]),
			]
		else:
			_hint_lbl.text = "WASD / 方向键 或 点击雪地自由走动 · 前往西廊 / 东角 / 南檐三位同伴处"

	for cid: String in ["L", "H", "C"]:
		var node_d: Dictionary = _corner_nodes.get(cid, {}) as Dictionary
		var badge: Label = node_d.get("badge") as Label
		if is_instance_valid(badge):
			var elig := bool((_eval.get("eligible", {}) as Dictionary).get(cid, false))
			var hs := str((_eval.get("harm_post", {}) as Dictionary).get(cid, "none"))
			if elig and hs == "patched":
				badge.text = "带疤可约"
				badge.add_theme_color_override("font_color", Color("#FCE6A8"))
			elif elig:
				badge.text = "可托旧物"
				badge.add_theme_color_override("font_color", Color("#A6F0C6"))
			elif hs == "unhealed":
				badge.text = "裂痕未愈"
				badge.add_theme_color_override("font_color", Color("#E89B93"))
			else:
				badge.text = "并肩同道"
				badge.add_theme_color_override("font_color", Color("#CBD5E1"))


func _sync_positions(_delta: float) -> void:
	if not is_instance_valid(_arena_layer):
		return
	var sz := _arena_layer.size
	if sz.x < 10.0 or sz.y < 10.0:
		sz = Vector2(1280.0, 720.0)

	# Sync player sprite
	if is_instance_valid(_player_sprite):
		var fr: Dictionary = _player_motion.call("sample_frame", _load_tex_callable()) as Dictionary
		var tex := fr.get("tex") as Texture2D
		if tex != null:
			_player_sprite.texture = tex
		var ssz := fr.get("size", Vector2(96, 148)) as Vector2
		var nat_f := float(fr.get("natural_facing", 1.0))
		_player_sprite.flip_h = (_player_facing * nat_f) < 0.0
		_player_sprite.size = ssz * 0.88
		var px := Vector2(_player_pos.x * sz.x, _player_pos.y * sz.y)
		_player_sprite.position = Vector2(px.x - _player_sprite.size.x * 0.5, px.y - _player_sprite.size.y * 0.88)
		if is_instance_valid(_player_shadow):
			_player_shadow.position = Vector2(px.x - 32.0, px.y - 8.0)

	# Sync heroine corner sprites + station containers
	for cid: String in ["L", "H", "C"]:
		var spec: Dictionary = CORNER_SPECS[cid] as Dictionary
		var cpos: Vector2 = spec["pos"] as Vector2
		var px_c := Vector2(cpos.x * sz.x, cpos.y * sz.y)
		var nd: Dictionary = _corner_nodes.get(cid, {}) as Dictionary
		var spr: TextureRect = nd.get("sprite") as TextureRect
		var btn: Button = nd.get("btn") as Button
		if is_instance_valid(spr):
			var fr_h: Dictionary = (_npc_motions[cid] as RefCounted).call("sample_frame", _load_tex_callable()) as Dictionary
			var tex_h := fr_h.get("tex") as Texture2D
			if tex_h == null:
				tex_h = _load_tex(str(TEX_PORTRAITS.get("%s_warm" % cid, "")))
			if tex_h != null:
				spr.texture = tex_h
			var hsz := fr_h.get("size", Vector2(128.0, 168.0)) as Vector2
			if hsz.x < 16.0 or hsz.y < 16.0:
				hsz = Vector2(128.0, 168.0)
			spr.size = hsz * 0.90
			spr.flip_h = (float(spec["facing"]) * float(fr_h.get("natural_facing", 1.0))) < 0.0
			spr.position = Vector2(px_c.x - spr.size.x * 0.5, px_c.y - spr.size.y * 0.88)
		if is_instance_valid(btn):
			btn.position = Vector2(px_c.x - 86.0, px_c.y + 8.0)

	if is_instance_valid(_solo_btn):
		var spx := Vector2(SOLO_POS.x * sz.x, SOLO_POS.y * sz.y)
		_solo_btn.position = Vector2(spx.x - 115.0, spx.y - 22.0)


func _build_ui() -> void:
	var root_bg := ColorRect.new()
	root_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_bg.color = Color("#0D1520")
	add_child(root_bg)

	_backdrop_rect = TextureRect.new()
	_backdrop_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_backdrop_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_backdrop_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_backdrop_rect.modulate = Color(0.54, 0.62, 0.72, 0.92)
	var btex := _load_tex(TEX_BACKDROP)
	if btex != null:
		_backdrop_rect.texture = btex
	add_child(_backdrop_rect)

	var night_veil := ColorRect.new()
	night_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	night_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	night_veil.color = Color(0.05, 0.09, 0.16, 0.44)
	add_child(night_veil)

	_arena_layer = Control.new()
	_arena_layer.name = "CampArenaLayer"
	_arena_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_arena_layer.mouse_filter = Control.MOUSE_FILTER_PASS
	_arena_layer.gui_input.connect(_on_arena_gui_input)
	add_child(_arena_layer)

	var snow := SnowDrawControl.new()
	snow.name = "SnowAndHalos"
	snow.owner_stage = self
	snow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	snow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arena_layer.add_child(snow)
	_snow_overlay = snow

	_player_shadow = Panel.new()
	_player_shadow.size = Vector2(64, 16)
	_player_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh_sb := StyleBoxFlat.new()
	sh_sb.bg_color = Color(0.02, 0.04, 0.08, 0.55)
	sh_sb.set_corner_radius_all(8)
	_player_shadow.add_theme_stylebox_override("panel", sh_sb)
	_arena_layer.add_child(_player_shadow)

	for cid: String in ["L", "H", "C"]:
		var spec: Dictionary = CORNER_SPECS[cid] as Dictionary
		var spr := TextureRect.new()
		spr.name = "CampHeroineSprite_%s" % cid
		spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_arena_layer.add_child(spr)

		var btn := Button.new()
		btn.name = "CampCornerBtn_%s" % cid
		btn.custom_minimum_size = Vector2(172, 46)
		btn.text = "%s · %s" % [str(spec["spot"]), str(spec["name"])]
		var b_sb := StyleBoxFlat.new()
		b_sb.bg_color = Color(0.08, 0.12, 0.19, 0.88)
		b_sb.border_color = spec["accent"] as Color
		b_sb.set_border_width_all(2)
		b_sb.set_corner_radius_all(8)
		btn.add_theme_stylebox_override("normal", b_sb)
		btn.add_theme_color_override("font_color", Color("#F4EFE6"))
		btn.add_theme_font_size_override("font_size", 16)
		btn.pressed.connect(open_corner_dialogue.bind(cid))
		_arena_layer.add_child(btn)

		var badge := Label.new()
		badge.name = "CampCornerBadge_%s" % cid
		badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge.add_theme_font_size_override("font_size", 14)
		badge.position = Vector2(0, -22)
		badge.custom_minimum_size = Vector2(172, 20)
		btn.add_child(badge)

		_corner_nodes[cid] = {"sprite": spr, "btn": btn, "badge": badge}

	_player_sprite = TextureRect.new()
	_player_sprite.name = "CampPlayerJiangSprite"
	_player_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_player_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_player_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arena_layer.add_child(_player_sprite)

	_solo_btn = Button.new()
	_solo_btn.name = "CampSoloDepartBtn"
	_solo_btn.custom_minimum_size = Vector2(230, 40)
	_solo_btn.text = "收回旧物 · 独行北上（不立约）"
	var solo_sb := StyleBoxFlat.new()
	solo_sb.bg_color = Color(0.12, 0.16, 0.22, 0.90)
	solo_sb.border_color = Color("#8D99AE")
	solo_sb.set_border_width_all(1)
	solo_sb.set_corner_radius_all(8)
	_solo_btn.add_theme_stylebox_override("normal", solo_sb)
	_solo_btn.add_theme_color_override("font_color", Color("#E2E8F0"))
	_solo_btn.add_theme_font_size_override("font_size", 15)
	_solo_btn.pressed.connect(confirm_solo)
	_arena_layer.add_child(_solo_btn)

	# Top HUD Panel
	var top_bar := PanelContainer.new()
	top_bar.anchor_left = 0.04
	top_bar.anchor_right = 0.96
	top_bar.anchor_top = 0.02
	top_bar.anchor_bottom = 0.175
	var top_sb := StyleBoxFlat.new()
	top_sb.bg_color = Color(0.06, 0.09, 0.15, 0.88)
	top_sb.border_color = Color("#9FB1C8")
	top_sb.set_border_width_all(1)
	top_sb.set_corner_radius_all(10)
	top_sb.set_content_margin_all(12)
	top_bar.add_theme_stylebox_override("panel", top_sb)
	add_child(top_bar)

	var top_vb := VBoxContainer.new()
	top_vb.add_theme_constant_override("separation", 4)
	top_bar.add_child(top_vb)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 14)
	top_vb.add_child(hdr_row)

	var title_lbl := Label.new()
	title_lbl.text = "第七章正线终幕 · 【承诺场 · 绝顶雪阶下】"
	title_lbl.add_theme_font_size_override("font_size", 20)
	title_lbl.add_theme_color_override("font_color", Color("#F5E9C9"))
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr_row.add_child(title_lbl)

	_timer_lbl = Label.new()
	_timer_lbl.name = "CampTimerLbl"
	_timer_lbl.add_theme_font_size_override("font_size", 18)
	_timer_lbl.add_theme_color_override("font_color", Color("#FFD166"))
	hdr_row.add_child(_timer_lbl)

	_preview_btn = Button.new()
	_preview_btn.name = "CampPreviewCloseBtn"
	_preview_btn.text = "暂离演武"
	_preview_btn.visible = false
	_preview_btn.pressed.connect(func() -> void:
		if _sandbox_mode:
			WuxiaVoiceStreamer.stop_on(self)
			visible = false
			preview_closed.emit()
	)
	hdr_row.add_child(_preview_btn)

	_timer_bar = ProgressBar.new()
	_timer_bar.custom_minimum_size = Vector2(0, 8)
	_timer_bar.show_percentage = false
	top_vb.add_child(_timer_bar)

	_relic_lbl = Label.new()
	_relic_lbl.add_theme_font_size_override("font_size", 15)
	_relic_lbl.add_theme_color_override("font_color", Color("#CBD5E1"))
	top_vb.add_child(_relic_lbl)

	# Sandbox preset bar (only visible in Sandbox/Gallery test preview)
	_sandbox_bar = HBoxContainer.new()
	_sandbox_bar.name = "CampSandboxPresets"
	_sandbox_bar.visible = false
	_sandbox_bar.add_theme_constant_override("separation", 8)
	top_vb.add_child(_sandbox_bar)
	var pre_lbl := Label.new()
	pre_lbl.text = "分支预设测试："
	pre_lbl.add_theme_font_size_override("font_size", 14)
	pre_lbl.add_theme_color_override("font_color", Color("#94A3B8"))
	_sandbox_bar.add_child(pre_lbl)
	var presets: Array[Dictionary] = [
		{"label": "全线齐备", "patch": {"origin": "tea", "l2_choice": "B", "l4_reply": "private", "l5_choice": "B", "h2_choice": "A", "h4_choice": "release", "h5_reply": "private", "c2_choice": "B", "c4_choice": "mask", "c5_choice": "share"}},
		{"label": "听岚带疤(R7-B)", "patch": {"origin": "escort", "l2_choice": "B", "l4_reply": "private", "l5_choice": "A", "patch_l": true}},
		{"label": "楚汐饮煞补白", "patch": {"origin": "scribe", "c2_choice": "B", "c4_choice": "mask", "c5_choice": "swallow", "patch_c": true, "patch_c_confess": true}},
		{"label": "三线双错/未愈", "patch": {"origin": "herb", "l5_choice": "A", "h4_choice": "seal", "c4_choice": "post", "c5_choice": "swallow", "patch_c": true}},
	]
	for pr: Dictionary in presets:
		var pb := Button.new()
		pb.text = str(pr["label"])
		pb.add_theme_font_size_override("font_size", 14)
		var pt: Dictionary = (pr["patch"] as Dictionary).duplicate()
		pt["active"] = true
		pb.pressed.connect(func() -> void: present(pt, true))
		_sandbox_bar.add_child(pb)

	# Bottom hint strip
	var bot_bar := PanelContainer.new()
	bot_bar.anchor_left = 0.08
	bot_bar.anchor_right = 0.92
	bot_bar.anchor_top = 0.91
	bot_bar.anchor_bottom = 0.98
	var bot_sb := StyleBoxFlat.new()
	bot_sb.bg_color = Color(0.05, 0.08, 0.14, 0.86)
	bot_sb.set_corner_radius_all(8)
	bot_sb.set_content_margin_all(8)
	bot_bar.add_theme_stylebox_override("panel", bot_sb)
	add_child(bot_bar)

	_hint_lbl = Label.new()
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint_lbl.add_theme_font_size_override("font_size", 16)
	_hint_lbl.add_theme_color_override("font_color", Color("#E2E8F0"))
	bot_bar.add_child(_hint_lbl)

	# Heroine Corner Dialogue Modal
	_dialog_panel = PanelContainer.new()
	_dialog_panel.name = "CampDialoguePanel"
	_dialog_panel.visible = false
	_dialog_panel.anchor_left = 0.16
	_dialog_panel.anchor_right = 0.84
	_dialog_panel.anchor_top = 0.22
	_dialog_panel.anchor_bottom = 0.86
	var d_sb := StyleBoxFlat.new()
	d_sb.bg_color = Color(0.08, 0.11, 0.17, 0.96)
	d_sb.border_color = Color("#D4B475")
	d_sb.set_border_width_all(2)
	d_sb.set_corner_radius_all(12)
	d_sb.set_content_margin_all(18)
	_dialog_panel.add_theme_stylebox_override("panel", d_sb)
	add_child(_dialog_panel)

	var d_hb := HBoxContainer.new()
	d_hb.add_theme_constant_override("separation", 18)
	_dialog_panel.add_child(d_hb)

	_dialog_bust = TextureRect.new()
	_dialog_bust.custom_minimum_size = Vector2(210, 280)
	_dialog_bust.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_dialog_bust.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	d_hb.add_child(_dialog_bust)

	var d_right := VBoxContainer.new()
	d_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d_right.add_theme_constant_override("separation", 10)
	d_hb.add_child(d_right)

	_dialog_title = Label.new()
	_dialog_title.add_theme_font_size_override("font_size", 20)
	_dialog_title.add_theme_color_override("font_color", Color("#F5E9C9"))
	d_right.add_child(_dialog_title)

	_dialog_status = Label.new()
	_dialog_status.add_theme_font_size_override("font_size", 16)
	_dialog_status.add_theme_color_override("font_color", Color("#93C5FD"))
	d_right.add_child(_dialog_status)

	_dialog_body = RichTextLabel.new()
	_dialog_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_dialog_body.fit_content = false
	_dialog_body.add_theme_font_size_override("normal_font_size", 15)
	_dialog_body.add_theme_color_override("default_color", Color("#E8EDF5"))
	d_right.add_child(_dialog_body)

	var d_btns := HBoxContainer.new()
	d_btns.add_theme_constant_override("separation", 12)
	d_right.add_child(d_btns)

	_dialog_accept_btn = Button.new()
	_dialog_accept_btn.name = "PromiseConfirmBtn"
	_dialog_accept_btn.custom_minimum_size = Vector2(220, 44)
	_dialog_accept_btn.add_theme_font_size_override("font_size", 17)
	_dialog_accept_btn.pressed.connect(func() -> void: confirm_handover(_dialogue_open_corner))
	d_btns.add_child(_dialog_accept_btn)

	_dialog_decline_btn = Button.new()
	_dialog_decline_btn.name = "PromiseDeclineBtn"
	_dialog_decline_btn.custom_minimum_size = Vector2(180, 44)
	_dialog_decline_btn.add_theme_font_size_override("font_size", 16)
	_dialog_decline_btn.pressed.connect(_close_corner_dialogue)
	d_btns.add_child(_dialog_decline_btn)

	_dialog_replay_btn = Button.new()
	_dialog_replay_btn.name = "PromiseReplayVoiceBtn"
	_dialog_replay_btn.text = "重听"
	_dialog_replay_btn.custom_minimum_size = Vector2(76, 44)
	_dialog_replay_btn.add_theme_font_size_override("font_size", 15)
	_dialog_replay_btn.pressed.connect(func() -> void:
		if not _active_voice_clip_id.is_empty():
			WuxiaVoiceStreamer.play_clip(self, _active_voice_clip_id)
	)
	d_btns.add_child(_dialog_replay_btn)

	# Departure Epilogue Modal
	_epilogue_panel = PanelContainer.new()
	_epilogue_panel.name = "CampEpiloguePanel"
	_epilogue_panel.visible = false
	_epilogue_panel.anchor_left = 0.22
	_epilogue_panel.anchor_right = 0.78
	_epilogue_panel.anchor_top = 0.28
	_epilogue_panel.anchor_bottom = 0.74
	_epilogue_panel.add_theme_stylebox_override("panel", d_sb)
	add_child(_epilogue_panel)

	var ep_vb := VBoxContainer.new()
	ep_vb.add_theme_constant_override("separation", 14)
	_epilogue_panel.add_child(ep_vb)

	_epilogue_title = Label.new()
	_epilogue_title.add_theme_font_size_override("font_size", 20)
	_epilogue_title.add_theme_color_override("font_color", Color("#FCE6A8"))
	_epilogue_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ep_vb.add_child(_epilogue_title)

	_epilogue_body = Label.new()
	_epilogue_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_epilogue_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_epilogue_body.add_theme_font_size_override("font_size", 17)
	_epilogue_body.add_theme_color_override("font_color", Color("#E8EDF5"))
	ep_vb.add_child(_epilogue_body)

	_epilogue_finish_btn = Button.new()
	_epilogue_finish_btn.name = "CampFinishBtn"
	_epilogue_finish_btn.custom_minimum_size = Vector2(240, 44)
	_epilogue_finish_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_epilogue_finish_btn.text = "踏雪北行 · 记入画卷 ▶"
	_epilogue_finish_btn.pressed.connect(finish_and_emit)
	ep_vb.add_child(_epilogue_finish_btn)


func _seed_snowflakes() -> void:
	_snowflakes.clear()
	for idx: int in range(36):
		_snowflakes.append({
			"x": fposmod(float(idx) * 0.29 + 0.07, 1.0),
			"y": fposmod(float(idx) * 0.17 + 0.11, 1.0),
			"sp": 0.08 + float(idx % 5) * 0.025,
			"drift": (float((idx % 3) - 1)) * 0.03,
			"r": 1.6 + float(idx % 3) * 0.8,
			"a": 0.35 + float(idx % 4) * 0.12,
		})


func _animate_snow(delta: float) -> void:
	for idx: int in range(_snowflakes.size()):
		var f: Dictionary = _snowflakes[idx]
		var nx := float(f["x"]) + float(f["drift"]) * delta
		var ny := float(f["y"]) + float(f["sp"]) * delta
		if ny > 1.0:
			ny = 0.0
		if nx < 0.0:
			nx += 1.0
		elif nx > 1.0:
			nx -= 1.0
		f["x"] = nx
		f["y"] = ny


func _load_tex_callable() -> Callable:
	return func(p: String) -> Texture2D: return _load_tex(p)


func _load_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if ResourceLoader.exists(path):
		var t := load(path) as Texture2D
		_tex_cache[path] = t
		return t
	return null
