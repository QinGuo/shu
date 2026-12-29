extends Control
class_name XiakeCharacterActor

## 《侠客风云传》风高表现力角色立绘演员组件：
## 1. 根据情境自动切换多表情/动作立绘（neutral / happy / surprised / serious / sweat / shy / angry / tired / proud）
## 2. 自带底部锚点呼吸缩放、表情切换弹跳、受惊微颤、剑意前倾、害羞轻摇与说话节拍律动
## 3. 纯矢量手绘漫画情绪特效（红心、汗滴、叹号、问号、怒筋、星芒、音符、Zzz、剑气环、思索点）

const WuxiaUiSfx := preload("res://scripts/chapter1/wuxia_ui_sfx.gd")
const SettingsStore := preload("res://scripts/chapter1/wuxia_settings_store.gd")

const BASE_TEXTURES := {
	"jiang": "res://assets/art/chapter1_cast/jiang_standing.webp",
	"tinglan": "res://assets/art/tinglan/back-mountain.webp",
	"xiaotang": "res://assets/art/chapter1_cast/disciple_xiaotang.webp",
	"yunzhou": "res://assets/art/chapter1_cast/disciple_yunzhou.webp",
	"chuxi": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp",
	"hongying": "res://assets/art/chapter1_cast/busts/hongying_smile.webp",
	"guantao": "res://assets/art/chapter1_cast/uncle_guantao.webp",
	"uncle_guantao": "res://assets/art/chapter1_cast/busts/guantao_smile.webp",
	"mentor": "res://assets/art/v2/ye-zhixian-v2.png",
	"lu_chenzhou": "res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp",
	"xie_qingqiu": "res://assets/art/chapter1_cast/busts/xieqingqiu_smile.webp",
	"cangyuan": "res://assets/art/chapter1_cast/boss_cangyuan.webp",
	"moxiaosheng": "res://assets/art/chapter1_cast/busts/moxiaosheng_smile.webp",
	"xiaozhige": "res://assets/art/chapter1_cast/busts/xiaozhige_fierce.webp",
	"yezhixian": "res://assets/art/chapter1_cast/busts/yezhixian_smile.webp",
	"xuanxiao": "res://assets/art/chapter1_cast/busts/xuanxiao_fierce.webp",
	"boss_cangyuan": "res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp",
	"jinjiang_archer": "res://assets/art/chapter1_cast/busts/jinjiang_archer_fierce.webp",
	"xihu_musician": "res://assets/art/chapter1_cast/busts/xihu_musician_smile.webp",
	"su_ahe": "res://assets/art/chapter1_cast/busts/su_ahe_smile.webp",
	"luo_songnian": "res://assets/art/chapter1_cast/busts/luo_songnian_smile.webp",
	"uncle_liu": "res://assets/art/chapter1_cast/busts/uncle_liu_smile.webp",
	"tea_doctor": "res://assets/art/chapter1_cast/busts/tea_doctor_smile.webp",
	"situ_qingmo": "res://assets/art/chapter1_cast/busts/situ_qingmo_smile.webp",
	"li_cangya": "res://assets/art/chapter1_cast/busts/li_cangya_fierce.webp",
	"canglan_ke": "res://assets/art/chapter1_cast/busts/canglan_ke_smile.webp",
	"chisong_zi": "res://assets/art/chapter1_cast/busts/chisong_zi_fierce.webp",
	"hua_qianluo": "res://assets/art/chapter1_cast/busts/hua_qianluo_fierce.webp",
	"pei_qingci": "res://assets/art/chapter1_cast/busts/pei_qingci_smile.webp",
	"liu_qianshang": "res://assets/art/chapter1_cast/busts/liu_qianshang_smile.webp",
	"shen_qiushui": "res://assets/art/chapter1_cast/busts/shen_qiushui_smile.webp",
}

const BUST_EXPR_PATHS := {
	"jiang_smile": "res://assets/art/chapter1_cast/busts/jiang_smile.webp",
	"jiang_fierce": "res://assets/art/chapter1_cast/busts/jiang_fierce.webp",
	"jiang_worried": "res://assets/art/chapter1_cast/busts/jiang_worried.webp",
	"tinglan_smile": "res://assets/art/chapter1_cast/busts/tinglan_smile.webp",
	"tinglan_fierce": "res://assets/art/chapter1_cast/busts/tinglan_fierce.webp",
	"tinglan_worried": "res://assets/art/chapter1_cast/busts/tinglan_worried.webp",
	"xiaotang_smile": "res://assets/art/chapter1_cast/busts/xiaotang_smile.webp",
	"xiaotang_fierce": "res://assets/art/chapter1_cast/busts/xiaotang_fierce.webp",
	"xiaotang_worried": "res://assets/art/chapter1_cast/busts/xiaotang_worried.webp",
	"yunzhou_smile": "res://assets/art/chapter1_cast/busts/yunzhou_smile.webp",
	"yunzhou_fierce": "res://assets/art/chapter1_cast/busts/yunzhou_fierce.webp",
	"yunzhou_worried": "res://assets/art/chapter1_cast/busts/yunzhou_worried.webp",
	"chuxi_smile": "res://assets/art/chapter1_cast/busts/chuxi_smile.webp",
	"chuxi_fierce": "res://assets/art/chapter1_cast/busts/chuxi_fierce.webp",
	"chuxi_worried": "res://assets/art/chapter1_cast/busts/chuxi_worried.webp",
	"hongying_smile": "res://assets/art/chapter1_cast/busts/hongying_smile.webp",
	"hongying_fierce": "res://assets/art/chapter1_cast/busts/hongying_fierce.webp",
	"hongying_worried": "res://assets/art/chapter1_cast/busts/hongying_worried.webp",
	"moxiaosheng_smile": "res://assets/art/chapter1_cast/busts/moxiaosheng_smile.webp",
	"moxiaosheng_fierce": "res://assets/art/chapter1_cast/busts/moxiaosheng_fierce.webp",
	"moxiaosheng_worried": "res://assets/art/chapter1_cast/busts/moxiaosheng_worried.webp",
	"xiaozhige_smile": "res://assets/art/chapter1_cast/busts/xiaozhige_smile.webp",
	"xiaozhige_fierce": "res://assets/art/chapter1_cast/busts/xiaozhige_fierce.webp",
	"xiaozhige_worried": "res://assets/art/chapter1_cast/busts/xiaozhige_worried.webp",
	"yezhixian_smile": "res://assets/art/chapter1_cast/busts/yezhixian_smile.webp",
	"yezhixian_fierce": "res://assets/art/chapter1_cast/busts/yezhixian_fierce.webp",
	"yezhixian_worried": "res://assets/art/chapter1_cast/busts/yezhixian_worried.webp",
	"mentor_smile": "res://assets/art/chapter1_cast/busts/yezhixian_smile.webp",
	"mentor_fierce": "res://assets/art/chapter1_cast/busts/yezhixian_fierce.webp",
	"mentor_worried": "res://assets/art/chapter1_cast/busts/yezhixian_worried.webp",
	"uncle_guantao_smile": "res://assets/art/chapter1_cast/busts/guantao_smile.webp",
	"uncle_guantao_fierce": "res://assets/art/chapter1_cast/busts/guantao_fierce.webp",
	"uncle_guantao_worried": "res://assets/art/chapter1_cast/busts/guantao_worried.webp",
	"lu_chenzhou_smile": "res://assets/art/chapter1_cast/busts/luchenzhou_smile.webp",
	"lu_chenzhou_fierce": "res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp",
	"lu_chenzhou_worried": "res://assets/art/chapter1_cast/busts/luchenzhou_worried.webp",
	"xie_qingqiu_smile": "res://assets/art/chapter1_cast/busts/xieqingqiu_smile.webp",
	"xie_qingqiu_fierce": "res://assets/art/chapter1_cast/busts/xieqingqiu_fierce.webp",
	"xie_qingqiu_worried": "res://assets/art/chapter1_cast/busts/xieqingqiu_worried.webp",
	"xuanxiao_smile": "res://assets/art/chapter1_cast/busts/xuanxiao_smile.webp",
	"xuanxiao_fierce": "res://assets/art/chapter1_cast/busts/xuanxiao_fierce.webp",
	"xuanxiao_worried": "res://assets/art/chapter1_cast/busts/xuanxiao_worried.webp",
	"cangyuan_smile": "res://assets/art/chapter1_cast/busts/cangyuan_smile.webp",
	"cangyuan_fierce": "res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp",
	"cangyuan_worried": "res://assets/art/chapter1_cast/busts/cangyuan_worried.webp",
	"boss_cangyuan_smile": "res://assets/art/chapter1_cast/busts/cangyuan_smile.webp",
	"boss_cangyuan_fierce": "res://assets/art/chapter1_cast/busts/cangyuan_fierce.webp",
	"boss_cangyuan_worried": "res://assets/art/chapter1_cast/busts/cangyuan_worried.webp",
	"jinjiang_archer_smile": "res://assets/art/chapter1_cast/busts/jinjiang_archer_smile.webp",
	"jinjiang_archer_fierce": "res://assets/art/chapter1_cast/busts/jinjiang_archer_fierce.webp",
	"jinjiang_archer_worried": "res://assets/art/chapter1_cast/busts/jinjiang_archer_worried.webp",
	"xihu_musician_smile": "res://assets/art/chapter1_cast/busts/xihu_musician_smile.webp",
	"xihu_musician_fierce": "res://assets/art/chapter1_cast/busts/xihu_musician_fierce.webp",
	"xihu_musician_worried": "res://assets/art/chapter1_cast/busts/xihu_musician_worried.webp",
	"su_ahe_smile": "res://assets/art/chapter1_cast/busts/su_ahe_smile.webp",
	"su_ahe_fierce": "res://assets/art/chapter1_cast/busts/su_ahe_fierce.webp",
	"su_ahe_worried": "res://assets/art/chapter1_cast/busts/su_ahe_worried.webp",
	"luo_songnian_smile": "res://assets/art/chapter1_cast/busts/luo_songnian_smile.webp",
	"luo_songnian_fierce": "res://assets/art/chapter1_cast/busts/luo_songnian_fierce.webp",
	"luo_songnian_worried": "res://assets/art/chapter1_cast/busts/luo_songnian_worried.webp",
	"uncle_liu_smile": "res://assets/art/chapter1_cast/busts/uncle_liu_smile.webp",
	"uncle_liu_fierce": "res://assets/art/chapter1_cast/busts/uncle_liu_fierce.webp",
	"uncle_liu_worried": "res://assets/art/chapter1_cast/busts/uncle_liu_worried.webp",
	"tea_doctor_smile": "res://assets/art/chapter1_cast/busts/tea_doctor_smile.webp",
	"tea_doctor_fierce": "res://assets/art/chapter1_cast/busts/tea_doctor_fierce.webp",
	"tea_doctor_worried": "res://assets/art/chapter1_cast/busts/tea_doctor_worried.webp",
	"guantao_smile": "res://assets/art/chapter1_cast/busts/guantao_smile.webp",
	"guantao_fierce": "res://assets/art/chapter1_cast/busts/guantao_fierce.webp",
	"guantao_worried": "res://assets/art/chapter1_cast/busts/guantao_worried.webp",
	"ye_zhixian_smile": "res://assets/art/chapter1_cast/busts/yezhixian_smile.webp",
	"ye_zhixian_fierce": "res://assets/art/chapter1_cast/busts/yezhixian_fierce.webp",
	"ye_zhixian_worried": "res://assets/art/chapter1_cast/busts/yezhixian_worried.webp",
	"lu_smile": "res://assets/art/chapter1_cast/busts/luchenzhou_smile.webp",
	"lu_fierce": "res://assets/art/chapter1_cast/busts/luchenzhou_fierce.webp",
	"lu_worried": "res://assets/art/chapter1_cast/busts/luchenzhou_worried.webp",
	"xie_smile": "res://assets/art/chapter1_cast/busts/xieqingqiu_smile.webp",
	"xie_fierce": "res://assets/art/chapter1_cast/busts/xieqingqiu_fierce.webp",
	"xie_worried": "res://assets/art/chapter1_cast/busts/xieqingqiu_worried.webp",
	"boss_xuanxiao_smile": "res://assets/art/chapter1_cast/busts/xuanxiao_smile.webp",
	"boss_xuanxiao_fierce": "res://assets/art/chapter1_cast/busts/xuanxiao_fierce.webp",
	"boss_xuanxiao_worried": "res://assets/art/chapter1_cast/busts/xuanxiao_worried.webp",
	"xihu_flute_scholar_smile": "res://assets/art/chapter1_cast/busts/xihu_musician_smile.webp",
	"xihu_flute_scholar_fierce": "res://assets/art/chapter1_cast/busts/xihu_musician_fierce.webp",
	"xihu_flute_scholar_worried": "res://assets/art/chapter1_cast/busts/xihu_musician_worried.webp",
	"situ_qingmo_smile": "res://assets/art/chapter1_cast/busts/situ_qingmo_smile.webp",
	"situ_qingmo_fierce": "res://assets/art/chapter1_cast/busts/situ_qingmo_fierce.webp",
	"situ_qingmo_worried": "res://assets/art/chapter1_cast/busts/situ_qingmo_worried.webp",
	"li_cangya_smile": "res://assets/art/chapter1_cast/busts/li_cangya_smile.webp",
	"li_cangya_fierce": "res://assets/art/chapter1_cast/busts/li_cangya_fierce.webp",
	"li_cangya_worried": "res://assets/art/chapter1_cast/busts/li_cangya_worried.webp",
	"canglan_ke_smile": "res://assets/art/chapter1_cast/busts/canglan_ke_smile.webp",
	"canglan_ke_fierce": "res://assets/art/chapter1_cast/busts/canglan_ke_fierce.webp",
	"canglan_ke_worried": "res://assets/art/chapter1_cast/busts/canglan_ke_worried.webp",
	"chisong_zi_smile": "res://assets/art/chapter1_cast/busts/chisong_zi_smile.webp",
	"chisong_zi_fierce": "res://assets/art/chapter1_cast/busts/chisong_zi_fierce.webp",
	"chisong_zi_worried": "res://assets/art/chapter1_cast/busts/chisong_zi_worried.webp",
	"hua_qianluo_smile": "res://assets/art/chapter1_cast/busts/hua_qianluo_smile.webp",
	"hua_qianluo_fierce": "res://assets/art/chapter1_cast/busts/hua_qianluo_fierce.webp",
	"hua_qianluo_worried": "res://assets/art/chapter1_cast/busts/hua_qianluo_worried.webp",
	"pei_qingci_smile": "res://assets/art/chapter1_cast/busts/pei_qingci_smile.webp",
	"pei_qingci_fierce": "res://assets/art/chapter1_cast/busts/pei_qingci_fierce.webp",
	"pei_qingci_worried": "res://assets/art/chapter1_cast/busts/pei_qingci_worried.webp",
	"liu_qianshang_smile": "res://assets/art/chapter1_cast/busts/liu_qianshang_smile.webp",
	"liu_qianshang_fierce": "res://assets/art/chapter1_cast/busts/liu_qianshang_fierce.webp",
	"liu_qianshang_worried": "res://assets/art/chapter1_cast/busts/liu_qianshang_worried.webp",
	"shen_qiushui_smile": "res://assets/art/chapter1_cast/busts/shen_qiushui_smile.webp",
	"shen_qiushui_fierce": "res://assets/art/chapter1_cast/busts/shen_qiushui_fierce.webp",
	"shen_qiushui_worried": "res://assets/art/chapter1_cast/busts/shen_qiushui_worried.webp",
}

const EXPR_FALLBACKS := {
	"proud": ["proud", "happy", "neutral"],
	"happy": ["happy", "proud", "neutral"],
	"laugh": ["happy", "proud", "neutral"],
	"surprised": ["surprised", "angry", "neutral"],
	"surprise": ["surprised", "angry", "neutral"],
	"serious": ["serious", "angry", "neutral"],
	"determined": ["serious", "angry", "neutral"],
	"thinking": ["serious", "sweat", "neutral"],
	"shy": ["shy", "happy", "neutral"],
	"sweat": ["sweat", "tired", "surprised", "neutral"],
	"tired": ["tired", "sweat", "neutral"],
	"angry": ["angry", "serious", "neutral"],
	"calm": ["neutral"],
	"neutral": ["neutral"],
}

## ART-SPEC-042 听雨廊四季光影与人物/书案叠色规范
const VERANDA_SEASON_SPECS := {
	"blossom": {
		"env_light": Color("#E6F2EC"),
		"actor_light": Color("#D4EAE2"),
		"shadow": Color("#4B6663"),
		"desk_tint": Color("#5A5346"),
	},
	"firefly": {
		"env_light": Color("#DFF5E8"),
		"actor_light": Color("#BFE6D6"),
		"shadow": Color("#2E5258"),
		"desk_tint": Color("#3F4B43"),
	},
	"rain": {
		"env_light": Color("#DFF5E8"),
		"actor_light": Color("#BFE6D6"),
		"shadow": Color("#2E5258"),
		"desk_tint": Color("#3F4B43"),
	},
	"maple": {
		"env_light": Color("#FCE4BE"),
		"actor_light": Color("#F4C78D"),
		"shadow": Color("#6A443B"),
		"desk_tint": Color("#5C3C2E"),
	},
	"frost": {
		"env_light": Color("#E6EFF7"),
		"actor_light": Color("#C9DCEC"),
		"shadow": Color("#3D4E63"),
		"desk_tint": Color("#414852"),
	},
}


static func veranda_season_spec(weather_id: String) -> Dictionary:
	var key := weather_id.strip_edges().to_lower()
	return VERANDA_SEASON_SPECS.get(key, VERANDA_SEASON_SPECS["blossom"]) as Dictionary

static var _tex_cache: Dictionary = {}

## 人物视觉比例配置：按角色原生构图（全身/半身）统一头身比例与脚底基线
const CHAR_VISUAL_PROFILE := {
	"guantao": {"height_ratio": 0.87, "foot_offset": 0.0, "is_bust": false},
	"uncle_guantao": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"lu": {"height_ratio": 0.86, "foot_offset": 0.0, "is_bust": false},
	"lu_chenzhou": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"xie_qingqiu": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"cangyuan": {"height_ratio": 0.88, "foot_offset": 0.0, "is_bust": false},
	"tinglan": {"height_ratio": 0.85, "foot_offset": 0.0, "is_bust": false},
	"yunzhou": {"height_ratio": 0.83, "foot_offset": 0.0, "is_bust": false},
	"jiang": {"height_ratio": 0.81, "foot_offset": 0.0, "is_bust": false},
	"xiaotang": {"height_ratio": 0.76, "foot_offset": 0.0, "is_bust": false},
	"chuxi": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"hongying": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"moxiaosheng": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"xiaozhige": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"yezhixian": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"mentor": {"height_ratio": 0.66, "foot_offset": 20.0, "is_bust": true},
	"xuanxiao": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"boss_cangyuan": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"jinjiang_archer": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"xihu_musician": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"su_ahe": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"luo_songnian": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"uncle_liu": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"tea_doctor": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"situ_qingmo": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"li_cangya": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"canglan_ke": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"chisong_zi": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"hua_qianluo": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"pei_qingci": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"liu_qianshang": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
	"shen_qiushui": {"height_ratio": 0.78, "foot_offset": 12.0, "is_bust": true},
}

const SCENE_TINT_TABLE := {
	"stroll_corridor": Color(0.89, 0.93, 0.92),
	"stroll_pine_cliff": Color(0.93, 0.95, 0.98),
	"back_mountain": Color(0.93, 0.95, 0.98),
	"stroll_bamboo_pavilion": Color(0.90, 0.95, 0.91),
	"stroll_herb_valley": Color(0.96, 0.97, 0.92),
	"stroll_market": Color(0.99, 0.96, 0.90),
	"stroll_market_street": Color(0.99, 0.95, 0.89),
	"shanxia_town": Color(0.98, 0.95, 0.90),
	"chengdu": Color(0.98, 0.95, 0.90),
	"hangzhou": Color(0.88, 0.94, 0.95),
	"mountain_gate": Color(0.99, 0.96, 0.90),
	"tingyu_corridor": Color(0.95, 0.96, 0.95),
}

const TOD_TINT_TABLE := {
	"noon": Color(1.0, 0.99, 0.96),
	"dusk": Color(1.0, 0.91, 0.83),
	"night": Color(0.86, 0.89, 0.96),
	"morning": Color(0.97, 0.99, 1.0),
}

const ENV_ACTOR_SHADER_CODE := """shader_type canvas_item;

uniform vec3 ambient_tint : source_color = vec3(0.97, 0.96, 0.94);
uniform float sat_mult = 0.90;
uniform vec2 light_dir = vec2(-0.82, -0.52);
uniform float flip_sign = 1.0;
uniform float key_shade = 0.14;
uniform vec3 shadow_tint : source_color = vec3(0.82, 0.86, 0.93);
uniform vec3 rim_color : source_color = vec3(1.0, 0.90, 0.72);
uniform float rim_strength = 0.34;
uniform float rim_px = 4.5;
uniform vec3 bounce_color : source_color = vec3(0.84, 0.82, 0.76);
uniform float bounce_strength = 0.18;
uniform float foot_ao = 0.24;
uniform vec3 mist_color : source_color = vec3(0.84, 0.87, 0.89);
uniform float mist_strength = 0.12;
uniform vec3 black_lift_color : source_color = vec3(0.11, 0.13, 0.12);
uniform float black_lift_strength = 0.26;
uniform float wrap_strength = 0.30;
uniform float paper_grain = 0.032;
uniform float bottom_fade = 0.0;
uniform float wind_amp = 0.0;
uniform float wind_speed = 1.8;
uniform float phase_offset = 0.0;
uniform float listener_focus : hint_range(0.0, 1.0) = 1.0;
uniform float voice_energy : hint_range(0.0, 1.0) = 0.0;
uniform float blink_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float sway_mask = pow(max(0.0, 1.0 - UV.y), 1.65);
	float sway_wave = sin(TIME * wind_speed + UV.y * 5.2 + phase_offset);
	vec2 sample_uv = UV + vec2(sway_wave * wind_amp * sway_mask * flip_sign, 0.0);
	float speech_mask = smoothstep(0.22, 0.42, UV.y) * (1.0 - smoothstep(0.68, 0.92, UV.y)) * (1.0 - smoothstep(0.10, 0.34, abs(UV.x - 0.5)));
	sample_uv.y -= voice_energy * 0.0024 * speech_mask;
	if (sample_uv.x < 0.0 || sample_uv.x > 1.0 || sample_uv.y < 0.0 || sample_uv.y > 1.0) {
		COLOR = vec4(0.0);
	} else {
		vec4 tex = texture(TEXTURE, sample_uv);
		if (listener_focus < 0.98 && tex.a > 0.01) {
			vec2 d_off = TEXTURE_PIXEL_SIZE * (1.45 * (1.0 - listener_focus));
			vec4 d0 = texture(TEXTURE, clamp(sample_uv + vec2(d_off.x, 0.0), vec2(0.001), vec2(0.999)));
			vec4 d1 = texture(TEXTURE, clamp(sample_uv - vec2(d_off.x, 0.0), vec2(0.001), vec2(0.999)));
			vec4 d2 = texture(TEXTURE, clamp(sample_uv + vec2(0.0, d_off.y), vec2(0.001), vec2(0.999)));
			vec4 d3 = texture(TEXTURE, clamp(sample_uv - vec2(0.0, d_off.y), vec2(0.001), vec2(0.999)));
			tex = tex * 0.44 + (d0 + d1 + d2 + d3) * 0.14;
		}
		if (tex.a < 0.01) {
			COLOR = vec4(0.0);
		} else {
			// Watercolor saturation harmonization + ambient color temperature
			float luma = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
			float eff_sat = sat_mult * mix(0.84, 1.0, listener_focus);
			vec3 col = mix(vec3(luma), tex.rgb, eff_sat) * ambient_tint;

			// Lift pure digital black ink outlines toward scene shadow hue so character lines blend into Song ink paintings
			float dark_w = pow(clamp(1.0 - luma, 0.0, 1.0), 2.2);
			col = mix(col, max(col, black_lift_color), dark_w * black_lift_strength);

			// World-space directional key shading (consistent across flip_h / scale.x)
			float screen_u = (flip_sign < 0.0) ? (1.0 - sample_uv.x) : sample_uv.x;
			float side_bias = clamp((0.5 - screen_u) * (-light_dir.x) + (0.45 - sample_uv.y) * (-light_dir.y) * 0.35, -0.65, 0.65);
			col *= (1.0 + max(0.0, side_bias) * key_shade);
			col *= mix(vec3(1.0), shadow_tint, clamp(max(0.0, -side_bias) * key_shade * 1.45, 0.0, 0.45));

			// Alpha-edge directional silhouette rim light + Light Wrap contour softening (inline TEXTURE taps for Godot 4 WebGL2)
			vec2 uv_to_light = vec2(light_dir.x * flip_sign, light_dir.y);
			vec2 p1 = sample_uv + uv_to_light * TEXTURE_PIXEL_SIZE * rim_px;
			vec2 p2 = sample_uv + uv_to_light * TEXTURE_PIXEL_SIZE * (rim_px * 2.1);
			vec2 p3 = sample_uv - uv_to_light * TEXTURE_PIXEL_SIZE * rim_px;
			float a1 = (p1.x >= 0.0 && p1.x <= 1.0 && p1.y >= 0.0 && p1.y <= 1.0) ? texture(TEXTURE, p1).a : 0.0;
			float a2 = (p2.x >= 0.0 && p2.x <= 1.0 && p2.y >= 0.0 && p2.y <= 1.0) ? texture(TEXTURE, p2).a : 0.0;
			float a3 = (p3.x >= 0.0 && p3.x <= 1.0 && p3.y >= 0.0 && p3.y <= 1.0) ? texture(TEXTURE, p3).a : 0.0;
			float edge = clamp(1.0 - (a1 * 0.65 + a2 * 0.35), 0.0, 1.0) * smoothstep(0.15, 0.68, tex.a);
			edge *= (1.0 - smoothstep(0.90, 1.0, sample_uv.y) * 0.80);
			float spk_rim_mul = 1.0 + 0.32 * max(0.0, (listener_focus - 0.5) * 2.0) + voice_energy * 0.18;
			col += rim_color * (edge * rim_strength * 0.72 * spk_rim_mul);

			float wrap_edge = clamp(1.0 - min(a1, a3), 0.0, 1.0) * smoothstep(0.10, 0.72, tex.a);
			col = mix(col, ambient_tint * 0.62 + rim_color * 0.42, clamp(wrap_edge * wrap_strength, 0.0, 0.55));

			// Bottom-up ground bounce light
			float bounce_mask = smoothstep(0.55, 0.96, sample_uv.y) * (1.0 - smoothstep(0.96, 1.0, sample_uv.y) * 0.5);
			col = mix(col, col * 0.88 + bounce_color * 0.36, clamp(bounce_mask * bounce_strength, 0.0, 0.45));

			// Sole contact ambient occlusion
			float ao = smoothstep(0.90, 0.995, sample_uv.y) * foot_ao;
			col *= (1.0 - clamp(ao, 0.0, 0.55));

			// Subtle natural upper-face warm lash shadow during blink micro-beat
			if (blink_amount > 0.01) {
				float eye_band = smoothstep(0.16, 0.22, sample_uv.y) * (1.0 - smoothstep(0.27, 0.32, sample_uv.y)) * (1.0 - smoothstep(0.14, 0.32, abs(sample_uv.x - 0.5)));
				col *= (1.0 - 0.045 * blink_amount * eye_band);
			}

			// Atmospheric depth & ankle mist veil + subtle listener recession veil
			float mist_mask = (0.32 + 0.68 * smoothstep(0.60, 0.99, sample_uv.y)) * mist_strength + 0.07 * (1.0 - listener_focus);
			col = mix(col, mist_color, clamp(mist_mask, 0.0, 0.48));

			// Subtle shared Song-paper micro-grain anchored in texture space so grain never slides across ink lines
			vec2 tex_px = floor(sample_uv / max(TEXTURE_PIXEL_SIZE, vec2(0.0001)) * 0.5);
			float gn = fract(sin(dot(tex_px, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
			col += vec3(gn * paper_grain);

			float out_a = tex.a * COLOR.a;
			if (bottom_fade > 0.001) {
				float hem_keep = 1.0 - smoothstep(1.0 - bottom_fade, 0.995, sample_uv.y);
				out_a *= mix(0.24, 1.0, hem_keep);
			}

			COLOR = vec4(clamp(col * COLOR.rgb, vec3(0.0), vec3(1.15)), out_a);
		}
	}
}
"""

const THEATER_DOF_SHADER_CODE := """shader_type canvas_item;

uniform sampler2D SCREEN_TEXTURE : hint_screen_texture, filter_linear;
uniform float blur_px = 2.6;
uniform float vignette_strength = 0.30;
uniform vec3 tint_color : source_color = vec3(0.10, 0.13, 0.12);
uniform float tint_mix = 0.14;

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * blur_px;
	vec3 acc = texture(SCREEN_TEXTURE, SCREEN_UV).rgb * 0.24;
	acc += texture(SCREEN_TEXTURE, SCREEN_UV + vec2(px.x, 0.0)).rgb * 0.11;
	acc += texture(SCREEN_TEXTURE, SCREEN_UV - vec2(px.x, 0.0)).rgb * 0.11;
	acc += texture(SCREEN_TEXTURE, SCREEN_UV + vec2(0.0, px.y)).rgb * 0.11;
	acc += texture(SCREEN_TEXTURE, SCREEN_UV - vec2(0.0, px.y)).rgb * 0.11;
	acc += texture(SCREEN_TEXTURE, SCREEN_UV + vec2(px.x, px.y) * 0.72).rgb * 0.08;
	acc += texture(SCREEN_TEXTURE, SCREEN_UV + vec2(-px.x, px.y) * 0.72).rgb * 0.08;
	acc += texture(SCREEN_TEXTURE, SCREEN_UV + vec2(px.x, -px.y) * 0.72).rgb * 0.08;
	acc += texture(SCREEN_TEXTURE, SCREEN_UV + vec2(-px.x, -px.y) * 0.72).rgb * 0.08;

	vec2 d = UV - vec2(0.5, 0.46);
	float vig = smoothstep(0.30, 0.86, dot(d, d) * 1.45) * vignette_strength;
	vec3 col = mix(acc, tint_color, tint_mix);
	col = mix(col, tint_color * 0.55, vig);
	COLOR = vec4(col, 1.0);
}
"""

const UNIFIED_PAPER_GLAZE_CODE := """shader_type canvas_item;

uniform vec3 glaze_color : source_color = vec3(0.95, 0.93, 0.88);
uniform float grain_strength = 0.024;
uniform float edge_vignette = 0.14;

void fragment() {
	vec2 fc = FRAGCOORD.xy;
	// Song woven silk warp/weft micro-threads + Xuan-paper horizontal laid bamboo lines (`帘纹`)
	float silk_weave = sin(fc.x * 1.5707963) * sin(fc.y * 1.5707963) * 0.5;
	float laid_lines = sin(fc.y * 0.7853981) * 0.35;
	// Soft multi-octave organic fiber mottling
	vec2 m_uv = UV * 16.0;
	float mottle = sin(m_uv.x * 1.7 + sin(m_uv.y * 2.1)) * cos(m_uv.y * 1.9 + m_uv.x * 0.8) * 0.45
		+ sin(m_uv.x * 4.3 - m_uv.y * 3.7) * 0.25;
	float tex_val = (silk_weave * 0.45 + laid_lines * 0.35 + mottle * 0.55);
	// Warm sunlit top-left wash & restrained mineral-ink corner framing
	float sun_tl = (1.0 - smoothstep(0.0, 0.72, distance(UV, vec2(0.08, 0.05)))) * 0.036;
	vec2 d = UV - vec2(0.5, 0.5);
	float vig = smoothstep(0.30, 0.88, dot(d, d) * 1.38) * edge_vignette;
	float shade = clamp(abs(tex_val) * grain_strength + vig + sun_tl, 0.0, 0.22);
	vec3 warm_glaze = glaze_color * vec3(1.04, 1.01, 0.93);
	vec3 col = mix(glaze_color * 0.26, warm_glaze, smoothstep(-0.35, 0.55, tex_val + sun_tl * 8.0));
	col = mix(col, vec3(0.11, 0.10, 0.08), clamp(vig * 1.65, 0.0, 0.85));
	COLOR = vec4(col, shade);
}
"""

static var _env_shader: Shader = null
static var _dof_shader: Shader = null
static var _glaze_shader: Shader = null

var char_id: String = "jiang"
var custom_fallback_tex: Texture2D
var facing_right: bool = true
var expression_id: String = "neutral"
var emote_id: String = "none"
var is_speaking: bool = true
var is_talking: bool = false
var mirror_horizontal: bool = false
var framing_mode: String = "grounded"
var env_tint: Color = Color.WHITE
var env_shadow_col: Color = Color(0.08, 0.07, 0.06, 1.0)

var _t: float = 0.0
var _pop_t: float = 1.0
var _emote_t: float = 0.0
var _speak_blend: float = 1.0
var _active_tex: Texture2D
var _env_scene_id: String = "tingyu_corridor"
var _env_tod_id: String = "morning"
var _env_weather_id: String = ""
var _env_profile: Dictionary = {}
var _env_material: ShaderMaterial = null
var _sprite_rect: TextureRect = null
var _emote_layer: _ActorEmoteLayer = null
var _pose_draw_w: float = 0.0
var _pose_draw_h: float = 0.0
var _pose_foot: Vector2 = Vector2.ZERO
var _pose_rot_rad: float = 0.0
var _pose_off_y: float = 0.0
var _pose_foot_offset: float = 0.0
var _pose_is_bust: bool = false
var _using_bust_art: bool = false
var _voice_energy: float = 0.0
var _blink_cooldown: float = 2.8
var _blink_phase: float = 0.0
var _blink_amount: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_render_layers()
	if _env_profile.is_empty():
		_env_profile = environment_profile(_env_scene_id, _env_tod_id, _env_weather_id)
		env_tint = _env_profile.get("ambient_tint", Color.WHITE) as Color
		env_shadow_col = _env_profile.get("shadow_color", Color(0.08, 0.07, 0.06, 1.0)) as Color
	_refresh_texture()
	_sync_render_layers()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_inside_tree():
		_sync_render_layers()


func configure(p_char_id: String, p_fallback_tex: Texture2D = null, p_facing_right: bool = true) -> void:
	char_id = normalize_char_id(p_char_id)
	custom_fallback_tex = p_fallback_tex
	facing_right = p_facing_right
	_ensure_render_layers()
	if _env_profile.is_empty():
		_env_profile = environment_profile(_env_scene_id, _env_tod_id, _env_weather_id)
		env_tint = _env_profile.get("ambient_tint", Color.WHITE) as Color
		env_shadow_col = _env_profile.get("shadow_color", Color(0.08, 0.07, 0.06, 1.0)) as Color
	_refresh_texture()
	_sync_render_layers()
	queue_redraw()


func set_expression(p_expr: String, p_emote: String = "none", trigger_pop: bool = true, play_sfx: bool = false) -> void:
	var norm_expr := _normalize_expr(p_expr)
	var changed := (norm_expr != expression_id or p_emote != emote_id)
	expression_id = norm_expr
	emote_id = p_emote if not p_emote.is_empty() else "none"
	_ensure_render_layers()
	_refresh_texture()
	if trigger_pop or changed:
		_pop_t = 0.0
		_emote_t = 0.0
	if play_sfx and not emote_id.is_empty() and emote_id != "none":
		WuxiaUiSfx.play_for_emote(self, emote_id)
	_sync_render_layers()
	queue_redraw()


func trigger_burst(p_expr: String, p_emote: String, play_sfx: bool = true) -> void:
	set_expression(p_expr, p_emote, true, play_sfx)


func set_speaking(speaking: bool) -> void:
	is_speaking = speaking
	_sync_render_layers()
	queue_redraw()


func set_talking(talking: bool) -> void:
	is_talking = talking


func set_voice_energy(val: float) -> void:
	_voice_energy = clampf(val, 0.0, 1.0)


static func visual_profile(p_char_id: String) -> Dictionary:
	var cid := normalize_char_id(p_char_id)
	return CHAR_VISUAL_PROFILE.get(cid, {"height_ratio": 0.82, "foot_offset": 0.0, "is_bust": false}) as Dictionary


static func _get_env_shader() -> Shader:
	if _env_shader == null:
		_env_shader = Shader.new()
		_env_shader.code = ENV_ACTOR_SHADER_CODE
	return _env_shader


static func environment_profile(scene_id: String, tod_id: String = "morning", weather_id: String = "") -> Dictionary:
	var sid := scene_id.strip_edges().to_lower()
	var tid := tod_id.strip_edges().to_lower()
	if tid.is_empty():
		tid = "morning"
	var wid := weather_id.strip_edges().to_lower()

	var ambient := Color(0.95, 0.94, 0.91)
	var sat_mult := 0.91
	var light_dir := Vector2(-0.78, -0.60)
	var key_shade := 0.14
	var shadow_tint := Color(0.84, 0.86, 0.91)
	var rim_color := Color("#ffefc8")
	var rim_strength := 0.34
	var rim_px := 4.5
	var bounce_color := Color(0.80, 0.75, 0.66)
	var bounce_strength := 0.18
	var foot_ao := 0.25
	var mist_color := Color(0.86, 0.86, 0.84)
	var mist_strength := 0.11
	var wind_amp := 0.0020
	var wind_speed := 1.8
	var shadow_col := Color(0.11, 0.09, 0.07, 1.0)
	var shadow_dir_x := 0.28
	var shadow_len := 1.05
	var wet_reflection := 0.0
	var wet_tint := Color(0.68, 0.78, 0.86, 1.0)
	var black_lift_color := Color(0.12, 0.13, 0.12)
	var black_lift_strength := 0.26
	var wrap_strength := 0.30

	if "corridor" in sid or "tingyu" in sid:
		ambient = Color(0.89, 0.93, 0.95)
		sat_mult = 0.88
		light_dir = Vector2(-0.92, -0.34)
		key_shade = 0.17
		shadow_tint = Color(0.75, 0.82, 0.92)
		rim_color = Color("#ffcf80")
		rim_strength = 0.42
		bounce_color = Color(0.56, 0.65, 0.74)
		bounce_strength = 0.22
		foot_ao = 0.27
		mist_color = Color(0.76, 0.82, 0.87)
		mist_strength = 0.16
		wind_amp = 0.0020
		wind_speed = 1.7
		shadow_col = Color(0.06, 0.09, 0.12, 1.0)
		shadow_dir_x = 0.34
		shadow_len = 1.12
		wet_reflection = 0.28
		wet_tint = Color(0.62, 0.74, 0.84, 1.0)
		black_lift_color = Color(0.11, 0.13, 0.13)
		black_lift_strength = 0.28
		wrap_strength = 0.32
	elif "pine" in sid or "cliff" in sid or "back_mountain" in sid or "sword_terrace" in sid or "wentian" in sid:
		ambient = Color(0.91, 0.95, 0.98)
		sat_mult = 0.87
		light_dir = Vector2(-0.78, -0.58)
		key_shade = 0.18
		shadow_tint = Color(0.76, 0.83, 0.94)
		rim_color = Color("#fff2d4")
		rim_strength = 0.44
		rim_px = 5.0
		bounce_color = Color(0.78, 0.83, 0.86)
		bounce_strength = 0.22
		foot_ao = 0.22
		mist_color = Color(0.84, 0.89, 0.93)
		mist_strength = 0.22
		wind_amp = 0.0046
		wind_speed = 2.6
		shadow_col = Color(0.06, 0.09, 0.12, 1.0)
		shadow_dir_x = 0.38
		shadow_len = 1.18
		black_lift_color = Color(0.14, 0.17, 0.20)
		black_lift_strength = 0.29
		wrap_strength = 0.36
	elif "bamboo" in sid:
		ambient = Color(0.89, 0.95, 0.90)
		sat_mult = 0.89
		light_dir = Vector2(0.70, -0.68)
		key_shade = 0.15
		shadow_tint = Color(0.76, 0.86, 0.80)
		rim_color = Color("#d8f0c0")
		rim_strength = 0.33
		bounce_color = Color(0.58, 0.69, 0.54)
		bounce_strength = 0.24
		foot_ao = 0.26
		mist_color = Color(0.78, 0.86, 0.80)
		mist_strength = 0.14
		wind_amp = 0.0028
		wind_speed = 2.0
		shadow_col = Color(0.06, 0.10, 0.08, 1.0)
		shadow_dir_x = -0.26
		shadow_len = 0.96
		black_lift_color = Color(0.09, 0.15, 0.12)
		black_lift_strength = 0.27
		wrap_strength = 0.32
	elif "herb" in sid:
		ambient = Color(0.95, 0.97, 0.91)
		sat_mult = 0.92
		light_dir = Vector2(-0.72, -0.65)
		key_shade = 0.14
		shadow_tint = Color(0.82, 0.87, 0.84)
		rim_color = Color("#ffefc6")
		rim_strength = 0.36
		bounce_color = Color(0.72, 0.74, 0.58)
		bounce_strength = 0.20
		mist_color = Color(0.86, 0.89, 0.82)
		mist_strength = 0.14
		wind_amp = 0.0024
		wind_speed = 1.9
		wet_reflection = 0.08
		black_lift_color = Color(0.14, 0.15, 0.11)
		black_lift_strength = 0.25
		wrap_strength = 0.30
	elif "market" in sid or "town" in sid or "mountain_gate" in sid or "chengdu" in sid:
		ambient = Color(0.97, 0.94, 0.87)
		sat_mult = 0.92
		light_dir = Vector2(-0.80, -0.52)
		key_shade = 0.15
		shadow_tint = Color(0.86, 0.81, 0.77)
		rim_color = Color("#ffd594")
		rim_strength = 0.38
		bounce_color = Color(0.80, 0.70, 0.56)
		bounce_strength = 0.21
		mist_color = Color(0.88, 0.84, 0.76)
		mist_strength = 0.11
		wind_amp = 0.0018
		shadow_col = Color(0.12, 0.09, 0.06, 1.0)
		shadow_dir_x = 0.30
		shadow_len = 1.05
		black_lift_color = Color(0.17, 0.13, 0.10)
		black_lift_strength = 0.25
		wrap_strength = 0.32
	elif "hangzhou" in sid or "westlake" in sid:
		ambient = Color(0.88, 0.94, 0.95)
		sat_mult = 0.89
		light_dir = Vector2(0.74, -0.60)
		key_shade = 0.15
		shadow_tint = Color(0.76, 0.85, 0.90)
		rim_color = Color("#e2f5f2")
		rim_strength = 0.36
		bounce_color = Color(0.60, 0.73, 0.75)
		bounce_strength = 0.26
		mist_color = Color(0.80, 0.88, 0.90)
		mist_strength = 0.18
		wind_amp = 0.0026
		wind_speed = 2.0
		shadow_col = Color(0.06, 0.09, 0.11, 1.0)
		shadow_dir_x = -0.28
		shadow_len = 1.02
		wet_reflection = 0.24
		wet_tint = Color(0.62, 0.78, 0.84, 1.0)
		black_lift_color = Color(0.10, 0.16, 0.18)
		black_lift_strength = 0.28
		wrap_strength = 0.36

	# Time-of-day modulation
	var is_lantern_scene := ("corridor" in sid or "tingyu" in sid or "market" in sid or "town" in sid or "chengdu" in sid)
	match tid:
		"morning":
			ambient = ambient * Color(0.98, 0.99, 1.0)
			mist_strength += 0.03
		"noon":
			ambient = Color(minf(ambient.r * 1.04, 1.0), minf(ambient.g * 1.03, 1.0), minf(ambient.b * 1.0, 1.0))
			light_dir = Vector2(light_dir.x * 0.55, -0.88).normalized()
			shadow_len *= 0.72
			mist_strength = maxf(0.06, mist_strength - 0.03)
		"dusk":
			ambient = ambient.lerp(Color(0.96, 0.82, 0.69), 0.38)
			sat_mult *= 0.92
			light_dir = Vector2(-0.94 if light_dir.x <= 0.0 else 0.94, -0.28).normalized()
			key_shade += 0.05
			shadow_tint = shadow_tint.lerp(Color(0.58, 0.56, 0.76), 0.45)
			rim_color = rim_color.lerp(Color("#ff9c4a"), 0.65)
			rim_strength += 0.14
			bounce_color = bounce_color.lerp(Color(0.85, 0.62, 0.44), 0.45)
			mist_color = mist_color.lerp(Color(0.82, 0.69, 0.62), 0.48)
			shadow_dir_x *= 1.35
			shadow_len *= 1.38
			black_lift_color = black_lift_color.lerp(Color(0.20, 0.12, 0.11), 0.55)
			wrap_strength += 0.06
		"night":
			ambient = ambient * Color(0.74, 0.79, 0.92)
			sat_mult *= 0.84
			shadow_tint = Color(0.56, 0.62, 0.78)
			mist_color = Color(0.24, 0.30, 0.42)
			mist_strength += 0.05
			foot_ao += 0.04
			shadow_col = Color(0.04, 0.06, 0.11, 1.0)
			shadow_len *= 1.15
			black_lift_color = Color(0.08, 0.10, 0.17)
			black_lift_strength += 0.06
			wrap_strength += 0.05
			if is_lantern_scene:
				rim_color = Color("#ffbe62")
				rim_strength = 0.48
				bounce_color = Color(0.68, 0.56, 0.42)
			else:
				rim_color = Color("#b8d4ff")
				rim_strength = 0.40

	# Weather modulation (aligned with ART-SPEC-042 4-Season Lighting & Shading Table)
	var desk_tint := Color("#5A5346")
	var sspec: Dictionary = veranda_season_spec(wid)
	var s_env: Color = sspec.get("env_light", Color("#E6F2EC")) as Color
	var s_actor: Color = sspec.get("actor_light", Color("#D4EAE2")) as Color
	var s_shadow: Color = sspec.get("shadow", Color("#4B6663")) as Color
	desk_tint = sspec.get("desk_tint", Color("#5A5346")) as Color
	match wid:
		"blossom":
			ambient = ambient.lerp(s_actor, 0.32)
			shadow_tint = shadow_tint.lerp(s_shadow.lightened(0.45), 0.35)
			bounce_color = bounce_color.lerp(desk_tint.lightened(0.28), 0.34)
			mist_color = mist_color.lerp(s_env, 0.45)
			black_lift_color = black_lift_color.lerp(s_shadow * 0.30, 0.42)
			wind_amp += 0.0008
			wind_speed += 0.3
		"firefly", "rain":
			wet_reflection = maxf(wet_reflection, 0.24)
			ambient = ambient.lerp(s_actor, 0.34)
			sat_mult *= 0.94
			shadow_tint = shadow_tint.lerp(s_shadow.lightened(0.42), 0.38)
			bounce_color = bounce_color.lerp(desk_tint.lightened(0.30), 0.36)
			mist_color = mist_color.lerp(s_env, 0.44)
			mist_strength += 0.05
			black_lift_color = black_lift_color.lerp(s_shadow * 0.30, 0.45)
			wind_amp += 0.0010
			wind_speed += 0.4
		"maple":
			ambient = ambient.lerp(s_actor, 0.28)
			shadow_tint = shadow_tint.lerp(s_shadow.lightened(0.36), 0.35)
			rim_color = rim_color.lerp(Color("#ffb86b"), 0.42)
			bounce_color = bounce_color.lerp(desk_tint.lightened(0.26), 0.38)
			mist_color = mist_color.lerp(s_env, 0.36)
			black_lift_color = black_lift_color.lerp(s_shadow * 0.30, 0.42)
			wind_amp += 0.0014
			wind_speed += 0.5
		"frost":
			ambient = ambient.lerp(s_actor, 0.34)
			sat_mult *= 0.92
			shadow_tint = shadow_tint.lerp(s_shadow.lightened(0.40), 0.40)
			if not (is_lantern_scene and tid == "night"):
				rim_color = rim_color.lerp(Color("#d8e8ff"), 0.42)
			bounce_color = bounce_color.lerp(desk_tint.lightened(0.28), 0.34)
			mist_color = mist_color.lerp(s_env, 0.48)
			mist_strength += 0.04
			black_lift_color = black_lift_color.lerp(s_shadow * 0.30, 0.42)

	return {
		"ambient_tint": ambient,
		"desk_tint": desk_tint,
		"sat_mult": clampf(sat_mult, 0.72, 1.0),
		"light_dir": light_dir,
		"key_shade": clampf(key_shade, 0.06, 0.28),
		"shadow_tint": shadow_tint,
		"rim_color": rim_color,
		"rim_strength": clampf(rim_strength, 0.16, 0.60),
		"rim_px": rim_px,
		"bounce_color": bounce_color,
		"bounce_strength": clampf(bounce_strength, 0.08, 0.35),
		"foot_ao": clampf(foot_ao, 0.10, 0.38),
		"mist_color": mist_color,
		"mist_strength": clampf(mist_strength, 0.06, 0.34),
		"wind_amp": clampf(wind_amp, 0.0, 0.0075),
		"wind_speed": wind_speed,
		"shadow_color": shadow_col,
		"shadow_dir_x": shadow_dir_x,
		"shadow_len": clampf(shadow_len, 0.65, 1.65),
		"wet_reflection": clampf(wet_reflection, 0.0, 0.40),
		"wet_tint": wet_tint,
		"black_lift_color": black_lift_color,
		"black_lift_strength": clampf(black_lift_strength, 0.0, 0.45),
		"wrap_strength": clampf(wrap_strength, 0.0, 0.55),
	}


static func create_env_material(profile: Dictionary, flip_sign: float = 1.0, phase_offset: float = 0.0, is_bust: bool = false, bottom_fade: float = 0.0) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = _get_env_shader()
	apply_env_material_params(mat, profile, flip_sign, phase_offset, is_bust, bottom_fade)
	return mat


static func apply_env_material_params(mat: ShaderMaterial, profile: Dictionary, flip_sign: float = 1.0, phase_offset: float = 0.0, is_bust: bool = false, bottom_fade: float = 0.0) -> void:
	if mat == null:
		return
	if mat.shader == null:
		mat.shader = _get_env_shader()
	mat.set_shader_parameter("ambient_tint", profile.get("ambient_tint", Color(0.95, 0.94, 0.91)))
	mat.set_shader_parameter("sat_mult", float(profile.get("sat_mult", 0.90)))
	mat.set_shader_parameter("light_dir", profile.get("light_dir", Vector2(-0.80, -0.55)))
	mat.set_shader_parameter("flip_sign", flip_sign)
	mat.set_shader_parameter("key_shade", float(profile.get("key_shade", 0.14)))
	mat.set_shader_parameter("shadow_tint", profile.get("shadow_tint", Color(0.82, 0.86, 0.92)))
	mat.set_shader_parameter("rim_color", profile.get("rim_color", Color("#ffefc8")))
	mat.set_shader_parameter("rim_strength", float(profile.get("rim_strength", 0.34)))
	mat.set_shader_parameter("rim_px", float(profile.get("rim_px", 4.5)))
	mat.set_shader_parameter("bounce_color", profile.get("bounce_color", Color(0.80, 0.75, 0.66)))
	mat.set_shader_parameter("bounce_strength", 0.06 if is_bust else float(profile.get("bounce_strength", 0.18)))
	mat.set_shader_parameter("foot_ao", 0.0 if is_bust else float(profile.get("foot_ao", 0.25)))
	mat.set_shader_parameter("mist_color", profile.get("mist_color", Color(0.86, 0.86, 0.84)))
	mat.set_shader_parameter("mist_strength", float(profile.get("mist_strength", 0.12)))
	mat.set_shader_parameter("black_lift_color", profile.get("black_lift_color", Color(0.12, 0.13, 0.12)))
	mat.set_shader_parameter("black_lift_strength", float(profile.get("black_lift_strength", 0.26)))
	mat.set_shader_parameter("wrap_strength", float(profile.get("wrap_strength", 0.30)))
	mat.set_shader_parameter("paper_grain", 0.032)
	mat.set_shader_parameter("bottom_fade", bottom_fade)
	mat.set_shader_parameter("wind_amp", 0.0)
	mat.set_shader_parameter("wind_speed", float(profile.get("wind_speed", 1.8)))
	mat.set_shader_parameter("phase_offset", phase_offset)


static func create_theater_dof_backdrop(scene_id: String, tod_id: String = "morning", weather_id: String = "") -> ColorRect:
	if _dof_shader == null:
		_dof_shader = Shader.new()
		_dof_shader.code = THEATER_DOF_SHADER_CODE
	var prof := environment_profile(scene_id, tod_id, weather_id)
	var shadow_c := prof.get("shadow_color", Color(0.08, 0.10, 0.11, 1.0)) as Color
	var mist_c := prof.get("mist_color", Color(0.76, 0.82, 0.87)) as Color
	var tint_c := Color(lerpf(shadow_c.r, mist_c.r, 0.32), lerpf(shadow_c.g, mist_c.g, 0.32), lerpf(shadow_c.b, mist_c.b, 0.32), 1.0)
	var mat := ShaderMaterial.new()
	mat.shader = _dof_shader
	mat.set_shader_parameter("blur_px", 2.5)
	mat.set_shader_parameter("vignette_strength", 0.34 if tod_id == "night" else 0.28)
	mat.set_shader_parameter("tint_color", tint_c)
	mat.set_shader_parameter("tint_mix", 0.20 if tod_id == "night" else 0.12)
	var rect := ColorRect.new()
	rect.name = "TheaterDepthOfField"
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = mat
	return rect


static func create_smooth_mist_veil(mist_col: Color, max_alpha: float = 0.28, node_name: String = "SmoothMistVeil") -> TextureRect:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([
		Color(mist_col.r, mist_col.g, mist_col.b, 0.0),
		Color(mist_col.r, mist_col.g, mist_col.b, max_alpha * 0.42),
		Color(mist_col.r, mist_col.g, mist_col.b, max_alpha),
	])
	grad.offsets = PackedFloat32Array([0.0, 0.56, 1.0])
	var gtex := GradientTexture2D.new()
	gtex.gradient = grad
	gtex.width = 16
	gtex.height = 128
	gtex.fill_from = Vector2(0.5, 0.0)
	gtex.fill_to = Vector2(0.5, 1.0)
	var veil := TextureRect.new()
	veil.name = node_name
	veil.texture = gtex
	veil.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	veil.stretch_mode = TextureRect.STRETCH_SCALE
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return veil


static func create_unified_paper_glaze(scene_id: String, tod_id: String = "morning", weather_id: String = "") -> ColorRect:
	if _glaze_shader == null:
		_glaze_shader = Shader.new()
		_glaze_shader.code = UNIFIED_PAPER_GLAZE_CODE
	var prof := environment_profile(scene_id, tod_id, weather_id)
	var glaze := prof.get("ambient_tint", Color(0.95, 0.94, 0.90)) as Color
	if not weather_id.strip_edges().is_empty():
		var sspec := veranda_season_spec(weather_id)
		glaze = glaze.lerp(sspec.get("env_light", glaze) as Color, 0.40)
	var mat := ShaderMaterial.new()
	mat.shader = _glaze_shader
	mat.set_shader_parameter("glaze_color", glaze)
	mat.set_shader_parameter("grain_strength", 0.024)
	mat.set_shader_parameter("edge_vignette", 0.16 if tod_id == "night" else 0.12)
	var rect := ColorRect.new()
	rect.name = "UnifiedPaperGlaze"
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = mat
	return rect


static func scene_ambient_tint(scene_id: String, tod_id: String = "morning") -> Color:
	var prof := environment_profile(scene_id, tod_id, "")
	return prof.get("ambient_tint", Color(0.95, 0.96, 0.95)) as Color


static func scene_shadow_color(scene_id: String, tod_id: String = "morning") -> Color:
	var prof := environment_profile(scene_id, tod_id, "")
	return prof.get("shadow_color", Color(0.11, 0.08, 0.05, 1.0)) as Color


func set_environment_lighting(scene_id: String, tod_id: String = "morning", weather_id: String = "") -> void:
	_env_scene_id = scene_id
	_env_tod_id = tod_id
	_env_weather_id = weather_id
	_env_profile = environment_profile(scene_id, tod_id, weather_id)
	env_tint = _env_profile.get("ambient_tint", Color.WHITE) as Color
	env_shadow_col = _env_profile.get("shadow_color", Color(0.08, 0.07, 0.06, 1.0)) as Color
	_ensure_render_layers()
	_sync_render_layers()
	queue_redraw()


func set_framing_mode(mode: String) -> void:
	framing_mode = "bust_closeup" if mode == "bust_closeup" else "grounded"
	clip_contents = (framing_mode == "bust_closeup")
	_refresh_texture()
	if _env_material != null:
		var is_cu := (framing_mode == "bust_closeup")
		_env_material.set_shader_parameter("bottom_fade", 0.14 if is_cu else 0.0)
		if is_cu:
			_env_material.set_shader_parameter("foot_ao", 0.0)
			_env_material.set_shader_parameter("bounce_strength", 0.06)
	_sync_render_layers()
	queue_redraw()


func get_environment_profile() -> Dictionary:
	if _env_profile.is_empty():
		_env_profile = environment_profile(_env_scene_id, _env_tod_id, _env_weather_id)
	return _env_profile.duplicate()


func get_sprite_material() -> ShaderMaterial:
	_ensure_render_layers()
	return _env_material


func _ensure_render_layers() -> void:
	if _env_material == null:
		var prof := get_environment_profile()
		var vis_p := visual_profile(char_id)
		_env_material = create_env_material(
			prof,
			-1.0 if mirror_horizontal else 1.0,
			fmod(float(abs(char_id.hash())) * 0.37, 6.28),
			bool(vis_p.get("is_bust", false)) or (framing_mode == "bust_closeup"),
			0.14 if framing_mode == "bust_closeup" else 0.0
		)
	if _sprite_rect == null or not is_instance_valid(_sprite_rect):
		_sprite_rect = get_node_or_null("ActorSpriteRect") as TextureRect
		if _sprite_rect == null:
			_sprite_rect = TextureRect.new()
			_sprite_rect.name = "ActorSpriteRect"
			_sprite_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_sprite_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			_sprite_rect.stretch_mode = TextureRect.STRETCH_SCALE
			add_child(_sprite_rect)
	_sprite_rect.material = _env_material
	if _emote_layer == null or not is_instance_valid(_emote_layer):
		_emote_layer = get_node_or_null("ActorEmoteLayer") as _ActorEmoteLayer
		if _emote_layer == null:
			_emote_layer = _ActorEmoteLayer.new()
			_emote_layer.name = "ActorEmoteLayer"
			_emote_layer.owner_actor = self
			_emote_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_emote_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			add_child(_emote_layer)
	if _emote_layer.get_index() < _sprite_rect.get_index():
		move_child(_emote_layer, _sprite_rect.get_index())


func _refresh_texture() -> void:
	if framing_mode == "bust_closeup":
		var bust_tex := get_bust_expression_texture(char_id, expression_id)
		if bust_tex != null:
			_active_tex = bust_tex
			_using_bust_art = true
			return
	_using_bust_art = false
	_active_tex = get_expression_texture(char_id, expression_id, custom_fallback_tex)


static func _normalize_expr(expr_id: String) -> String:
	var e := expr_id.strip_edges().to_lower()
	match e:
		"surprise":
			return "surprised"
		"determined":
			return "serious"
		"question":
			return "surprised"
		"laugh":
			return "happy"
		"calm", "":
			return "neutral"
	return e


static func normalize_char_id(raw_id: String, speaker_name: String = "") -> String:
	var s := (raw_id + "|" + speaker_name).to_lower()
	if "jiang" in s or "yanqiu" in s or "江砚秋" in s:
		return "jiang"
	if "tinglan" in s or "听岚" in s:
		return "tinglan"
	if "xiaotang" in s or "小棠" in s:
		return "xiaotang"
	if "yunzhou" in s or "云舟" in s:
		return "yunzhou"
	if "chuxi" in s or "楚汐" in s:
		return "chuxi"
	if "hongying" in s or "红缨" in s:
		return "hongying"
	if raw_id.strip_edges().to_lower() == "uncle_guantao":
		return "uncle_guantao"
	if "guantao" in s or "观涛" in s:
		return "guantao"
	if raw_id.strip_edges().to_lower() == "yezhixian":
		return "yezhixian"
	if "mentor" in s or "zhixian" in s or "叶知闲" in s or "师父" in s:
		return "mentor"
	if "chenzhou" in s or "lu_chenzhou" in s or "陆沉舟" in s:
		return "lu_chenzhou"
	if "qingqiu" in s or "xie_qingqiu" in s or "谢清秋" in s:
		return "xie_qingqiu"
	if raw_id.strip_edges().to_lower() == "boss_cangyuan":
		return "boss_cangyuan"
	if "cangyuan" in s or "苍玄" in s or "剑灵" in s:
		return "cangyuan"
	if "xuanxiao" in s or "玄霄" in s:
		return "xuanxiao"
	if "jinjiang_archer" in s or "锦江神射手" in s:
		return "jinjiang_archer"
	if "xihu_musician" in s or "琴剑客" in s:
		return "xihu_musician"
	if "su_ahe" in s or "苏阿禾" in s:
		return "su_ahe"
	if "luo_songnian" in s or "罗松年" in s:
		return "luo_songnian"
	if "uncle_liu" in s or "柳叔" in s or "刘伯" in s:
		return "uncle_liu"
	if "tea_doctor" in s or "茶博士" in s:
		return "tea_doctor"
	if "moxiaosheng" in s or "莫笑生" in s or "残戏客" in s:
		return "moxiaosheng"
	if "xiaozhige" in s or "萧止戈" in s or "天衡尊者" in s:
		return "xiaozhige"
	if "situ_qingmo" in s or "司徒清墨" in s:
		return "situ_qingmo"
	if "li_cangya" in s or "厉苍崖" in s:
		return "li_cangya"
	if "canglan_ke" in s or "苍澜客" in s:
		return "canglan_ke"
	if "chisong_zi" in s or "赤松子" in s:
		return "chisong_zi"
	if "hua_qianluo" in s or "花千络" in s:
		return "hua_qianluo"
	if "pei_qingci" in s or "裴清辞" in s:
		return "pei_qingci"
	if "liu_qianshang" in s or "柳千盏" in s:
		return "liu_qianshang"
	if "shen_qiushui" in s or "沈秋水" in s:
		return "shen_qiushui"
	return raw_id.strip_edges()


static func _load_cached(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path) and _tex_cache[path] != null:
		return _tex_cache[path] as Texture2D
	if not ResourceLoader.exists(path):
		return null
	var res := load(path)
	if res is Texture2D:
		_tex_cache[path] = res
		return res as Texture2D
	return null


static func get_bust_expression_texture(p_char_id: String, expr_id: String) -> Texture2D:
	var cid := normalize_char_id(p_char_id)
	var e := _normalize_expr(expr_id)
	var bust_key := "smile"
	if e in ["serious", "angry", "determined", "fierce"]:
		bust_key = "fierce"
	elif e in ["sweat", "tired", "shy", "surprised", "sad", "worried"]:
		bust_key = "worried"
	var key := "%s_%s" % [cid, bust_key]
	if BUST_EXPR_PATHS.has(key):
		var hit := _load_cached(str(BUST_EXPR_PATHS[key]))
		if hit != null:
			return hit
	for alt_key: String in ["smile", "fierce", "worried"]:
		var ak := "%s_%s" % [cid, alt_key]
		if BUST_EXPR_PATHS.has(ak):
			var alt_tex := _load_cached(str(BUST_EXPR_PATHS[ak]))
			if alt_tex != null:
				return alt_tex
	return null


static func get_expression_texture(p_char_id: String, expr_id: String, fallback_tex: Texture2D = null) -> Texture2D:
	var cid := normalize_char_id(p_char_id)
	var e := _normalize_expr(expr_id)
	if cid in ["chuxi", "hongying", "moxiaosheng", "xiaozhige", "yezhixian", "uncle_guantao", "lu_chenzhou", "xie_qingqiu", "xuanxiao", "boss_cangyuan", "jinjiang_archer", "xihu_musician", "su_ahe", "luo_songnian", "uncle_liu", "tea_doctor", "situ_qingmo", "li_cangya", "canglan_ke", "chisong_zi", "hua_qianluo", "pei_qingci", "liu_qianshang", "shen_qiushui"]:
		var bust_tex := get_bust_expression_texture(cid, expr_id)
		if bust_tex != null:
			return bust_tex
	var chain: Array = EXPR_FALLBACKS.get(e, [e, "neutral"]) as Array
	for candidate: String in chain:
		if candidate == "neutral":
			var base_path := str(BASE_TEXTURES.get(cid, ""))
			var btex := _load_cached(base_path)
			if btex != null:
				return btex
		else:
			var exp_path := "res://assets/art/chapter1_cast/expressions/%s_%s.webp" % [cid, candidate]
			var etex := _load_cached(exp_path)
			if etex != null:
				return etex
	if fallback_tex != null:
		return fallback_tex
	return _load_cached(str(BASE_TEXTURES.get(cid, "")))


static func infer_hero_cultivation_mood(stats: Dictionary, _flags: Dictionary = {}, last_action_id: String = "") -> Dictionary:
	var energy := int(stats.get("energy", 80))
	var mood := int(stats.get("mood", 60))
	if energy <= 25:
		return {"expr": "tired", "emote": "zzz", "label": "微有乏累"}
	if "sword" in last_action_id or "pine_wind" in last_action_id or "duel" in last_action_id or "spar" in last_action_id:
		return {"expr": "serious", "emote": "qi", "label": "剑意凝神"}
	if mood >= 78:
		return {"expr": "proud", "emote": "sparkle", "label": "意气风发"}
	if mood >= 64:
		return {"expr": "happy", "emote": "music", "label": "神采欢快"}
	if mood <= 30:
		return {"expr": "sweat", "emote": "sweat", "label": "心绪微沉"}
	return {"expr": "neutral", "emote": "none", "label": "心境平和"}


static func _analyze_text_mood(txt: String) -> Array[String]:
	if "！!" in txt or "竟" in txt or "快看" in txt or "怎么会" in txt or "休" in txt or "莫非" in txt:
		return ["surprised", "exclaim"]
	if "怒" in txt or "假药" in txt or "欺人" in txt or "喝" in txt or "胡说" in txt or "坏账" in txt:
		return ["angry", "anger"]
	if "！" in txt and ("剑" in txt or "敌" in txt or "阵" in txt):
		return ["serious", "exclaim"]
	if "？" in txt or "何事" in txt or "莫非" in txt or "如何" in txt or "怎么" in txt:
		return ["surprised", "question"]
	if "红脸" in txt or "微红" in txt or "心意" in txt or "相约" in txt or "情义" in txt or "好看" in txt or "花灯" in txt or "同门尽欢" in txt:
		return ["shy", "heart"]
	if "汗" in txt or "累" in txt or "乏" in txt or "苦笑" in txt or "不足" in txt or "难" in txt or "咳" in txt:
		return ["sweat", "sweat"]
	if "笑" in txt or "哈哈" in txt or "好极" in txt or "欢" in txt or "高兴" in txt or "赏" in txt or "茶香" in txt:
		return ["happy", "sparkle"]
	if "剑" in txt or "试剑" in txt or "凝神" in txt or "守势" in txt or "招" in txt or "气机" in txt or "碑" in txt:
		return ["serious", "qi"]
	return ["neutral", "none"]


static func infer_dialogue_expressions(speaker_id: String, speaker_name: String, text: String, jiang_speaking: bool) -> Dictionary:
	var pair := _analyze_text_mood(text)
	var sp_expr := pair[0]
	var sp_emote := pair[1]
	var listener_expr := "neutral"
	var listener_emote := "none"
	if sp_expr == "happy":
		listener_expr = "happy"
	elif sp_expr == "surprised":
		listener_expr = "surprised"
	elif sp_expr == "angry":
		listener_expr = "serious"
	elif sp_expr == "shy":
		listener_expr = "shy" if "心意" in text else "happy"

	if jiang_speaking:
		return {
			"hero_expr": sp_expr if sp_expr != "neutral" else "happy",
			"hero_emote": sp_emote,
			"npc_expr": listener_expr,
			"npc_emote": listener_emote,
		}
	return {
		"hero_expr": listener_expr,
		"hero_emote": listener_emote,
		"npc_expr": sp_expr if sp_expr != "neutral" else "happy",
		"npc_emote": sp_emote,
	}


static func infer_stroll_opening(enc: Dictionary, state: Dictionary, free_practice: bool) -> Dictionary:
	var st_stats := (state.get("stats", {}) as Dictionary) if not state.is_empty() else {}
	var energy := int(st_stats.get("energy", 80)) if not free_practice else 80
	var mood := int(st_stats.get("mood", 65)) if not free_practice else 65
	var hero_expr := str(enc.get("hero_expr", ""))
	var hero_emote := str(enc.get("hero_emote", ""))
	var npc_expr := str(enc.get("npc_expr", ""))
	var npc_emote := str(enc.get("npc_emote", ""))

	var txt := str(enc.get("line", "")) + " " + str(enc.get("speaker", ""))
	var analyzed := _analyze_text_mood(txt)
	if npc_expr.is_empty():
		if bool(enc.get("bond_tier", false)):
			npc_expr = "shy" if str(enc.get("companion", "")) in ["tinglan", "xiaotang"] else "happy"
		elif not str(enc.get("quest_id", "")).is_empty():
			npc_expr = analyzed[0] if analyzed[0] != "neutral" else "serious"
		elif analyzed[0] != "neutral":
			npc_expr = analyzed[0]
		else:
			npc_expr = "happy"
	if npc_emote.is_empty():
		if bool(enc.get("bond_tier", false)):
			npc_emote = "heart"
		elif analyzed[1] != "none":
			npc_emote = analyzed[1]
		elif npc_expr == "happy":
			npc_emote = "music"
		elif npc_expr == "serious":
			npc_emote = "qi"
		else:
			npc_emote = "none"

	if hero_expr.is_empty():
		if energy <= 25:
			hero_expr = "tired"
		elif npc_expr == "angry":
			hero_expr = "surprised"
		elif npc_expr == "surprised":
			hero_expr = "surprised"
		elif npc_expr == "shy":
			hero_expr = "shy"
		elif npc_expr == "serious":
			hero_expr = "serious"
		elif mood >= 78:
			hero_expr = "proud"
		else:
			hero_expr = "happy"
	if hero_emote.is_empty():
		if hero_expr == "tired":
			hero_emote = "zzz"
		elif hero_expr == "shy" and npc_emote != "heart":
			hero_emote = "heart"
		elif hero_expr == "surprised" and npc_emote != "exclaim":
			hero_emote = "question"
		else:
			hero_emote = "none"

	return {
		"hero_expr": hero_expr,
		"hero_emote": hero_emote,
		"npc_expr": npc_expr,
		"npc_emote": npc_emote,
	}


static func infer_choice_hover(choice_dict: Dictionary) -> Dictionary:
	var lbl := str(choice_dict.get("label", ""))
	var eff: Dictionary = choice_dict.get("effects", {}) as Dictionary
	var scost := int(choice_dict.get("silver_cost", 0))
	if scost > 0 and not eff.has("sword"):
		return {"hero_expr": "sweat", "hero_emote": "dots"}
	if int(eff.get("sword", 0)) > 0 or "剑" in lbl or "切磋" in lbl or "追" in lbl or "破" in lbl:
		return {"hero_expr": "serious", "hero_emote": "qi"}
	if int(eff.get("affinity_tinglan", 0)) > 0 or int(eff.get("affinity_xiaotang", 0)) > 0 or int(eff.get("affinity_yunzhou", 0)) > 0:
		return {"hero_expr": "happy", "hero_emote": "heart"}
	if int(eff.get("understanding", 0)) > 0 or "问" in lbl or "查" in lbl or "棋" in lbl:
		return {"hero_expr": "serious", "hero_emote": "question"}
	if int(eff.get("silver", 0)) > 0 or int(eff.get("mood", 0)) >= 8:
		return {"hero_expr": "happy", "hero_emote": "sparkle"}
	return {"hero_expr": "happy", "hero_emote": "none"}


static func infer_choice_outcome(_enc: Dictionary, choice_dict: Dictionary, res_dict: Dictionary) -> Dictionary:
	if not bool(res_dict.get("ok", true)):
		return {"hero_expr": "sweat", "hero_emote": "sweat", "npc_expr": "surprised", "npc_emote": "question"}
	var eff: Dictionary = choice_dict.get("effects", {}) as Dictionary
	var has_aff := int(eff.get("affinity_tinglan", 0)) > 0 or int(eff.get("affinity_xiaotang", 0)) > 0 or int(eff.get("affinity_yunzhou", 0)) > 0 or bool(res_dict.get("bond_unlocked", false))
	var has_sword := int(eff.get("sword", 0)) > 0 or int(eff.get("cultivation", 0)) >= 2
	var has_money_mood := int(eff.get("silver", 0)) > 0 or int(eff.get("mood", 0)) >= 8
	var reply := str(res_dict.get("message", ""))

	if has_aff:
		return {"hero_expr": "happy", "hero_emote": "sparkle", "npc_expr": "shy", "npc_emote": "heart"}
	if has_sword:
		return {"hero_expr": "proud", "hero_emote": "qi", "npc_expr": "happy", "npc_emote": "sparkle"}
	if "破" in reply or "惊" in reply or "竟" in reply:
		return {"hero_expr": "surprised", "hero_emote": "exclaim", "npc_expr": "serious", "npc_emote": "exclaim"}
	if has_money_mood:
		return {"hero_expr": "happy", "hero_emote": "music", "npc_expr": "happy", "npc_emote": "sparkle"}
	return {"hero_expr": "happy", "hero_emote": "sparkle", "npc_expr": "happy", "npc_emote": "none"}


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_t += delta
	_emote_t += delta
	if _pop_t < 1.0:
		_pop_t = minf(1.0, _pop_t + delta * 4.5)
	if _blink_phase > 0.0:
		_blink_phase += delta / 0.13
		if _blink_phase >= 1.0:
			_blink_phase = 0.0
			_blink_amount = 0.0
			_blink_cooldown = 3.4 + fmod(float(abs(char_id.hash())) * 0.73 + _t * 0.91, 2.2)
		else:
			_blink_amount = sin(_blink_phase * PI)
	else:
		_blink_cooldown -= delta
		if _blink_cooldown <= 0.0:
			_blink_phase = 0.001
			_blink_amount = 0.0
	var target_blend := 1.0 if is_speaking else 0.0
	_speak_blend = lerpf(_speak_blend, target_blend, minf(1.0, delta * 9.0))
	if absf(_speak_blend - target_blend) < 0.004:
		_speak_blend = target_blend
	_sync_render_layers()
	queue_redraw()


func _compute_pose_metrics() -> Dictionary:
	var w := size.x
	var h := size.y
	if _active_tex == null or w < 12.0 or h < 12.0:
		return {"valid": false}
	var ts := _active_tex.get_size()
	if ts.x <= 1.0 or ts.y <= 1.0:
		return {"valid": false}

	# Base scale anchored at bottom-center (steady when settled; one-shot pop on expression/line change)
	var speak_scale := lerpf(0.93, 1.03, _speak_blend)
	var pop := (sin(_pop_t * PI) * (1.0 - _pop_t * 0.35)) if _pop_t < 1.0 else 0.0
	var sy := 1.0 + pop * 0.024 + _voice_energy * 0.0055
	var sx := 1.0 - pop * 0.010
	var off_x := 0.0
	var off_y := -_voice_energy * 1.8 + _blink_amount * 1.4
	var rot_rad := 0.0

	match expression_id:
		"happy", "proud":
			off_y += -pop * 14.0
		"surprised":
			var shake_decay := maxf(0.0, 1.0 - _pop_t * 1.15)
			off_x = sin(_t * 44.0) * 5.0 * shake_decay
			off_y += -pop * 18.0
			sy *= 1.0 + pop * 0.03
		"serious":
			var lean_dir := 1.0 if facing_right else -1.0
			off_x = lean_dir * (10.0 * _speak_blend + pop * 10.0)
			off_y += -pop * 6.0
			rot_rad = lean_dir * 0.018
		"shy":
			rot_rad = (-0.018 if facing_right else 0.018) * pop
			off_y += -pop * 7.0
		"angry":
			var ag_decay := maxf(0.0, 1.0 - _pop_t * 1.15)
			off_x = sin(_t * 36.0) * 3.5 * ag_decay
			off_y += -pop * 9.0
		"sweat", "tired":
			off_y += 5.0 + pop * 5.0
			rot_rad = -0.018 if facing_right else 0.018
		_:
			off_y += -pop * 7.0

	var prof := visual_profile(char_id)
	var is_closeup := (framing_mode == "bust_closeup")
	var is_char_bust := bool(prof.get("is_bust", false)) or _using_bust_art
	var base_ratio := float(prof.get("height_ratio", 0.82))
	var target_h := h * base_ratio * speak_scale
	var max_w_ratio := 1.65 if is_closeup else 1.48
	var foot_offset := float(prof.get("foot_offset", 0.0))
	if is_closeup:
		off_x += (-14.0 if facing_right else 14.0) * (1.0 - _speak_blend)
		target_h = h * ((0.90 if _using_bust_art else 0.84) if is_char_bust else base_ratio * 1.24) * speak_scale
	var fit_scale := target_h / ts.y
	if ts.x * fit_scale > w * max_w_ratio:
		fit_scale = (w * max_w_ratio) / ts.x
	var draw_w := ts.x * fit_scale * sx
	var draw_h := ts.y * fit_scale * sy
	var foot_y := (h + (14.0 if _using_bust_art else (16.0 if is_char_bust else draw_h * 0.25)) + off_y) if is_closeup else (h - 6.0 + foot_offset + off_y)
	var foot := Vector2(w * 0.5 + off_x, foot_y)
	return {
		"valid": true,
		"draw_w": draw_w,
		"draw_h": draw_h,
		"foot": foot,
		"off_y": off_y,
		"rot_rad": rot_rad,
		"foot_offset": foot_offset,
		"is_bust": is_char_bust or is_closeup,
	}


func _sync_render_layers() -> void:
	_ensure_render_layers()
	var m := _compute_pose_metrics()
	if not bool(m.get("valid", false)):
		if _sprite_rect != null:
			_sprite_rect.texture = _active_tex
		return
	var draw_w := float(m.get("draw_w", 0.0))
	var draw_h := float(m.get("draw_h", 0.0))
	var foot := m.get("foot", Vector2.ZERO) as Vector2
	var rot_rad := float(m.get("rot_rad", 0.0))
	var off_y := float(m.get("off_y", 0.0))
	var foot_offset := float(m.get("foot_offset", 0.0))
	var is_bust := bool(m.get("is_bust", false))

	_pose_draw_w = draw_w
	_pose_draw_h = draw_h
	_pose_foot = foot
	_pose_rot_rad = rot_rad
	_pose_off_y = off_y
	_pose_foot_offset = foot_offset
	_pose_is_bust = is_bust

	var prof := get_environment_profile()
	var flip_sign := -1.0 if mirror_horizontal else 1.0
	var phase := fmod(float(abs(char_id.hash())) * 0.37, 6.28)
	var sid_l := _env_scene_id.to_lower()
	if _env_tod_id in ["dusk", "night"] and ("corridor" in sid_l or "market" in sid_l or "town" in sid_l or "chengdu" in sid_l):
		var flicker := sin(_t * 3.1 + phase) * 0.055 + sin(_t * 7.3) * 0.022
		prof["rim_strength"] = clampf(float(prof.get("rim_strength", 0.38)) + flicker, 0.16, 0.65)
	var b_fade := 0.14 if framing_mode == "bust_closeup" else 0.0
	apply_env_material_params(_env_material, prof, flip_sign, phase, is_bust, b_fade)
	if _env_material != null:
		_env_material.set_shader_parameter("listener_focus", _speak_blend)
		_env_material.set_shader_parameter("voice_energy", _voice_energy)
		_env_material.set_shader_parameter("blink_amount", _blink_amount)

	if _sprite_rect != null and is_instance_valid(_sprite_rect):
		_sprite_rect.texture = _active_tex
		_sprite_rect.flip_h = mirror_horizontal
		_sprite_rect.size = Vector2(draw_w, draw_h)
		_sprite_rect.position = Vector2(foot.x - draw_w * 0.5, foot.y - draw_h)
		_sprite_rect.pivot_offset = Vector2(draw_w * 0.5, draw_h)
		_sprite_rect.rotation = rot_rad
		# Speaker clarity vs optical listener recession (keep hue clear; shader handles soft defocus + rim)
		var dim_r := 0.90 if framing_mode == "bust_closeup" else 0.88
		var dim_g := 0.91 if framing_mode == "bust_closeup" else 0.89
		var dim_b := 0.94 if framing_mode == "bust_closeup" else 0.92
		_sprite_rect.modulate = Color(
			lerpf(dim_r, 1.0, _speak_blend),
			lerpf(dim_g, 1.0, _speak_blend),
			lerpf(dim_b, 1.0, _speak_blend),
			lerpf(0.95, 1.0, _speak_blend)
		)
	if _emote_layer != null and is_instance_valid(_emote_layer):
		_emote_layer.queue_redraw()


static func draw_grounded_shadow_and_reflection(
	ci: CanvasItem,
	tex: Texture2D,
	draw_w: float,
	draw_h: float,
	foot_x: float,
	ground_y: float,
	off_y: float,
	mirror_h: bool,
	profile: Dictionary,
	alpha_mult: float = 1.0
) -> void:
	if ci == null or draw_w <= 4.0 or draw_h <= 4.0:
		return
	var wet_refl := float(profile.get("wet_reflection", 0.0))
	var jump_scale := clampf(1.0 - absf(off_y) / 95.0, 0.55, 1.0)
	if wet_refl > 0.01 and tex != null:
		var refl_h := clampf(draw_h * 0.16, 36.0, 74.0)
		var refl_w := draw_w * 0.94
		var wet_col := profile.get("wet_tint", Color(0.62, 0.74, 0.84, 1.0)) as Color
		var refl_alpha := wet_refl * clampf(1.0 - absf(off_y) / 42.0, 0.25, 1.0) * alpha_mult
		ci.draw_set_transform(Vector2(foot_x, ground_y + refl_h - 4.0), 0.0, Vector2(-1.0 if mirror_h else 1.0, -1.0))
		ci.draw_texture_rect(
			tex,
			Rect2(-refl_w * 0.5, 0.0, refl_w, refl_h),
			false,
			Color(wet_col.r, wet_col.g, wet_col.b, refl_alpha * 0.58)
		)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		var rim_col := profile.get("rim_color", Color("#ffcf80")) as Color
		for ri: int in 3:
			var ry := ground_y + 7.0 + float(ri) * 11.0
			var rw := clampf(draw_w * (0.28 - float(ri) * 0.05), 18.0, 72.0)
			ci.draw_line(
				Vector2(foot_x - rw, ry),
				Vector2(foot_x + rw * 0.85, ry),
				Color(rim_col.r, rim_col.g, rim_col.b, refl_alpha * (0.28 - float(ri) * 0.06)),
				1.6,
				true
			)

	var sh_base := profile.get("shadow_color", Color(0.08, 0.07, 0.06, 1.0)) as Color
	var sh_dir_x := float(profile.get("shadow_dir_x", 0.28))
	var sh_len := float(profile.get("shadow_len", 1.05))
	var sh_w := clampf(draw_w * 0.42 * sh_len * jump_scale, 44.0, 152.0)
	var sh_cx := foot_x + sh_dir_x * draw_w * 0.28 * sh_len

	# Projected silhouette cast shadow along scene light vector
	if tex != null:
		var shear_x := sh_dir_x * 0.38 * sh_len
		var squash_y := clampf(0.19 * sh_len, 0.14, 0.28)
		var proj_xform := Transform2D(
			Vector2(-1.0 if mirror_h else 1.0, 0.0),
			Vector2(-shear_x, squash_y),
			Vector2(foot_x + shear_x * draw_h, ground_y - squash_y * draw_h + 2.0)
		)
		ci.draw_set_transform_matrix(proj_xform)
		ci.draw_texture_rect(
			tex,
			Rect2(-draw_w * 0.5, 0.0, draw_w, draw_h),
			false,
			Color(sh_base.r * 0.22, sh_base.g * 0.22, sh_base.b * 0.24, 0.26 * jump_scale * alpha_mult)
		)
		ci.draw_set_transform_matrix(Transform2D.IDENTITY)

	# Cast directional penumbra + umbra skewed along light direction
	ci.draw_set_transform(Vector2(sh_cx, ground_y + 1.5), 0.0, Vector2(1.0, 0.21))
	ci.draw_circle(Vector2.ZERO, sh_w * 1.16, Color(sh_base.r, sh_base.g, sh_base.b, 0.12 * jump_scale * alpha_mult))
	ci.draw_circle(Vector2.ZERO, sh_w * 0.78, Color(sh_base.r, sh_base.g, sh_base.b, 0.18 * jump_scale * alpha_mult))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Tight sole-contact anchor directly beneath sandals
	var sole_rx := clampf(draw_w * 0.26 * jump_scale, 28.0, 86.0)
	ci.draw_set_transform(Vector2(foot_x, ground_y - 0.5), 0.0, Vector2(1.0, 0.18))
	ci.draw_circle(Vector2.ZERO, sole_rx, Color(sh_base.r, sh_base.g, sh_base.b, 0.38 * jump_scale * alpha_mult))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw() -> void:
	if _active_tex == null or _pose_draw_w <= 4.0 or _pose_draw_h <= 4.0:
		var m := _compute_pose_metrics()
		if not bool(m.get("valid", false)):
			return
		_pose_draw_w = float(m.get("draw_w", 0.0))
		_pose_draw_h = float(m.get("draw_h", 0.0))
		_pose_foot = m.get("foot", Vector2.ZERO) as Vector2
		_pose_rot_rad = float(m.get("rot_rad", 0.0))
		_pose_off_y = float(m.get("off_y", 0.0))
		_pose_foot_offset = float(m.get("foot_offset", 0.0))
		_pose_is_bust = bool(m.get("is_bust", false))

	var draw_w := _pose_draw_w
	var draw_h := _pose_draw_h
	var foot := _pose_foot
	var h := size.y

	# Wet-stone puddle reflection + directional cast shadow + sole contact shadow (skip for waist-up busts)
	if not _pose_is_bust:
		var sh_y := h - 8.0 + _pose_foot_offset
		draw_grounded_shadow_and_reflection(
			self,
			_active_tex,
			draw_w,
			draw_h,
			foot.x,
			sh_y,
			_pose_off_y,
			mirror_horizontal,
			get_environment_profile(),
			lerpf(0.93, 1.0, _speak_blend)
		)

	# Aura behind character for intense or bashful states
	var head_anchor := Vector2(foot.x, foot.y - draw_h * 0.80)
	if is_speaking and expression_id == "serious":
		draw_circle(Vector2(foot.x, foot.y - draw_h * 0.48), minf(draw_w, draw_h) * 0.38, Color(0.24, 0.64, 0.58, 0.14 + 0.06 * sin(_t * 4.0)))
	elif expression_id == "shy":
		draw_circle(head_anchor + Vector2(0, 18), minf(draw_w, draw_h) * 0.28, Color(0.95, 0.50, 0.58, 0.14 + 0.05 * sin(_t * 3.0)))
	elif is_speaking and expression_id == "angry":
		draw_circle(Vector2(foot.x, foot.y - draw_h * 0.50), minf(draw_w, draw_h) * 0.36, Color(0.88, 0.24, 0.20, 0.14 + 0.06 * sin(_t * 6.0)))


class _ActorEmoteLayer extends Control:
	var owner_actor: XiakeCharacterActor

	func _draw() -> void:
		if owner_actor == null or not is_instance_valid(owner_actor):
			return
		if owner_actor._pose_draw_w <= 4.0 or owner_actor._pose_draw_h <= 4.0:
			return
		var foot := owner_actor._pose_foot
		var draw_w := owner_actor._pose_draw_w
		var draw_h := owner_actor._pose_draw_h

		# Frost / night visible exhale breath puff when graphics quality allows
		if not owner_actor._pose_is_bust and (owner_actor._env_weather_id == "frost" or owner_actor._env_tod_id == "night"):
			var gfx := SettingsStore.graphics_profile()
			if bool(gfx.get("enable_breath", true)):
				var pseed := fmod(float(abs(owner_actor.char_id.hash())) * 0.41, 1.0)
				var cyc := fmod(owner_actor._t * 0.29 + pseed, 1.0)
				if cyc < 0.48:
					var bp := cyc / 0.48
					var dir_x := 1.0 if owner_actor.facing_right else -1.0
					var mx := foot.x + dir_x * (12.0 + bp * 18.0)
					var my := foot.y - draw_h * 0.67 - bp * 16.0
					var br_a := sin(bp * PI) * 0.24 * owner_actor._speak_blend + 0.06 * sin(bp * PI)
					draw_set_transform(Vector2(mx, my), dir_x * 0.25, Vector2(1.4, 0.72))
					draw_circle(Vector2.ZERO, 6.0 + bp * 9.0, Color(0.92, 0.96, 1.0, br_a))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		var em := owner_actor.emote_id
		if em == "none" or em.is_empty():
			return
		var emote_origin := Vector2(
			foot.x + (draw_w * 0.32 if owner_actor.facing_right else -draw_w * 0.32),
			maxf(28.0, foot.y - draw_h * 0.82)
		)
		XiakeCharacterActor.draw_emote_vfx(self, em, emote_origin, owner_actor._emote_t, 1.0)


## 100% vector-drawn *Tale of Wuxia* comic emote bubbles & particle VFX (zero font glyph gaps)
static func draw_emote_vfx(ci: CanvasItem, p_emote: String, origin: Vector2, t: float, scl: float = 1.0) -> void:
	match p_emote:
		"sparkle":
			for i: int in 3:
				var phase := t * 2.6 + i * 2.1
				var pt := origin + Vector2(cos(phase) * 18.0 * scl, -absf(sin(phase * 0.8)) * 18.0 * scl - i * 8.0 * scl)
				var r := (6.5 + 2.5 * sin(t * 6.0 + i)) * scl
				_draw_four_point_star(ci, pt, r, Color("#ffd859"), Color("#fffbe2"))
		"heart":
			for i: int in 3:
				var cycle := fmod(t * 0.65 + i * 0.33, 1.0)
				var alpha := sin(cycle * PI)
				var hx := origin.x + sin(t * 3.4 + i * 1.9) * 10.0 * scl + (i - 1) * 11.0 * scl
				var hy := origin.y - cycle * 38.0 * scl
				_draw_heart(ci, Vector2(hx, hy), (7.5 + i * 1.2) * scl, Color(0.94, 0.30, 0.42, clampf(alpha * 1.25, 0.0, 1.0)))
		"sweat":
			var drop_c := fmod(t * 0.9, 1.0)
			var dy := origin.y + drop_c * 24.0 * scl
			var alpha := 1.0 - pow(drop_c, 2.2)
			_draw_sweat_drop(ci, Vector2(origin.x, dy), 11.0 * scl, alpha)
		"exclaim":
			var pop_s := (1.0 + 0.12 * absf(sin(t * 6.5))) * scl
			var center := origin + Vector2(0, -10.0 * scl)
			ci.draw_circle(center, 15.0 * pop_s, Color("#fff5d8"))
			ci.draw_arc(center, 15.0 * pop_s, 0.0, TAU, 20, Color("#b62c22"), 2.4 * scl, true)
			# Exclamation bar + dot
			var bar := PackedVector2Array([
				center + Vector2(-2.6 * pop_s, -9.0 * pop_s),
				center + Vector2(2.6 * pop_s, -9.0 * pop_s),
				center + Vector2(1.5 * pop_s, 2.8 * pop_s),
				center + Vector2(-1.5 * pop_s, 2.8 * pop_s),
			])
			ci.draw_colored_polygon(bar, Color("#b62c22"))
			ci.draw_circle(center + Vector2(0, 7.6 * pop_s), 2.3 * pop_s, Color("#b62c22"))
		"question":
			var bob := sin(t * 5.0) * 3.5 * scl
			var center := origin + Vector2(0, -10.0 * scl + bob)
			ci.draw_circle(center, 15.0 * scl, Color("#fff8e8"))
			ci.draw_arc(center, 15.0 * scl, 0.0, TAU, 20, Color("#245f53"), 2.2 * scl, true)
			var qpts := PackedVector2Array([
				center + Vector2(-4.2 * scl, -4.5 * scl),
				center + Vector2(-1.2 * scl, -7.8 * scl),
				center + Vector2(3.6 * scl, -7.2 * scl),
				center + Vector2(4.6 * scl, -3.4 * scl),
				center + Vector2(0.0, 0.2 * scl),
				center + Vector2(0.0, 3.2 * scl),
			])
			ci.draw_polyline(qpts, Color("#245f53"), 2.6 * scl, true)
			ci.draw_circle(center + Vector2(0, 7.4 * scl), 2.1 * scl, Color("#245f53"))
		"anger":
			var pulse := (0.92 + 0.16 * absf(sin(t * 7.5))) * scl
			var ac := origin + Vector2(0, -6.0 * scl)
			var col := Color("#c62c24")
			for dir: Array in [[1, 1], [-1, 1], [1, -1], [-1, -1]]:
				var dx := float(dir[0])
				var dy := float(dir[1])
				var pts := PackedVector2Array([
					ac + Vector2(dx * 9.0 * pulse, dy * 2.5 * pulse),
					ac + Vector2(dx * 3.2 * pulse, dy * 3.2 * pulse),
					ac + Vector2(dx * 2.5 * pulse, dy * 9.0 * pulse),
				])
				ci.draw_polyline(pts, col, 2.6 * scl, true)
		"music":
			for i: int in 2:
				var cyc := fmod(t * 0.55 + i * 0.5, 1.0)
				var alpha := sin(cyc * PI)
				var np := origin + Vector2((i * 16.0 - 8.0 + sin(t * 3.5 + i) * 5.0) * scl, -cyc * 34.0 * scl)
				var col := Color(0.18, 0.45, 0.39, clampf(alpha * 1.2, 0.0, 1.0))
				ci.draw_circle(np, 3.8 * scl, col)
				ci.draw_line(np + Vector2(3.0 * scl, 0), np + Vector2(3.0 * scl, -12.0 * scl), col, 2.2 * scl)
				ci.draw_line(np + Vector2(3.0 * scl, -12.0 * scl), np + Vector2(9.0 * scl, -9.0 * scl), col, 2.4 * scl)
		"zzz":
			for i: int in 3:
				var cyc := fmod(t * 0.45 + i * 0.33, 1.0)
				var alpha := sin(cyc * PI)
				var zp := origin + Vector2((i * 8.0 + sin(t * 2.0 + i) * 3.0) * scl, -cyc * 38.0 * scl)
				var zs := (5.0 + cyc * 4.0) * scl
				var col := Color(0.24, 0.34, 0.56, clampf(alpha * 1.15, 0.0, 1.0))
				ci.draw_polyline(PackedVector2Array([
					zp + Vector2(-zs, -zs),
					zp + Vector2(zs, -zs),
					zp + Vector2(-zs, zs),
					zp + Vector2(zs, zs),
				]), col, 2.1 * scl, true)
		"qi":
			var ring_r := (12.0 + fmod(t * 22.0, 18.0)) * scl
			var alpha := clampf(1.0 - fmod(t * 22.0, 18.0) / 18.0, 0.15, 0.85)
			ci.draw_arc(origin, ring_r, 0.0, TAU, 24, Color(0.26, 0.72, 0.64, alpha), 2.2 * scl, true)
			_draw_four_point_star(ci, origin, 7.0 * scl, Color("#8ce4d2"), Color("#fffbe2"))
		"dots":
			var center := origin + Vector2(0, -10.0 * scl)
			ci.draw_rect(Rect2(center.x - 18.0 * scl, center.y - 10.0 * scl, 36.0 * scl, 20.0 * scl), Color("#fbf4e4"))
			ci.draw_rect(Rect2(center.x - 18.0 * scl, center.y - 10.0 * scl, 36.0 * scl, 20.0 * scl), Color("#463526"), false, 1.8 * scl)
			var active_idx := int(floor(t * 3.0)) % 3
			for i: int in 3:
				var r := (3.1 if i == active_idx else 2.2) * scl
				ci.draw_circle(center + Vector2((i - 1) * 9.0 * scl, 0), r, Color("#2d2219"))


static func _draw_four_point_star(ci: CanvasItem, center: Vector2, r: float, outer_col: Color, inner_col: Color) -> void:
	var pts := PackedVector2Array([
		center + Vector2(0, -r),
		center + Vector2(r * 0.28, -r * 0.28),
		center + Vector2(r, 0),
		center + Vector2(r * 0.28, r * 0.28),
		center + Vector2(0, r),
		center + Vector2(-r * 0.28, r * 0.28),
		center + Vector2(-r, 0),
		center + Vector2(-r * 0.28, -r * 0.28),
	])
	ci.draw_colored_polygon(pts, outer_col)
	ci.draw_circle(center, r * 0.25, inner_col)


static func _draw_heart(ci: CanvasItem, center: Vector2, s: float, col: Color) -> void:
	var pts := PackedVector2Array([
		center + Vector2(0, s * 0.85),
		center + Vector2(-s * 0.95, -s * 0.05),
		center + Vector2(-s * 0.55, -s * 0.72),
		center + Vector2(0, -s * 0.28),
		center + Vector2(s * 0.55, -s * 0.72),
		center + Vector2(s * 0.95, -s * 0.05),
	])
	ci.draw_colored_polygon(pts, col)


static func _draw_sweat_drop(ci: CanvasItem, center: Vector2, s: float, alpha: float) -> void:
	var pts := PackedVector2Array([
		center + Vector2(0, -s),
		center + Vector2(s * 0.58, s * 0.18),
		center + Vector2(s * 0.36, s * 0.72),
		center + Vector2(0, s * 0.88),
		center + Vector2(-s * 0.36, s * 0.72),
		center + Vector2(-s * 0.58, s * 0.18),
	])
	ci.draw_colored_polygon(pts, Color(0.45, 0.78, 0.96, alpha))
	ci.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.18, 0.36, 0.54, alpha), 1.6, true)
	ci.draw_circle(center + Vector2(-s * 0.18, s * 0.28), s * 0.16, Color(1.0, 1.0, 1.0, alpha * 0.85))


## Attach live breathing, expression portrait swap, hover bounce, whisper, environmental shader lighting & directional cast shadow + wet reflection to main stage ActorPortrait_* nodes
static func attach_stage_animator(
	portrait_rect: TextureRect,
	p_char_id: String,
	expr: String,
	emote: String,
	hover_btn: Button = null,
	hover_whisper: String = "",
	scene_id: String = "tingyu_corridor",
	tod_id: String = "morning",
	weather_id: String = ""
) -> Node:
	if portrait_rect == null or not is_instance_valid(portrait_rect):
		return null
	var cid := normalize_char_id(p_char_id)
	var etex := get_expression_texture(cid, expr, portrait_rect.texture)
	if etex != null:
		portrait_rect.texture = etex
	var prof := visual_profile(cid)
	var is_bust := bool(prof.get("is_bust", false))
	var env_prof := environment_profile(scene_id, tod_id, weather_id)
	var shadow_col := env_prof.get("shadow_color", Color(0.08, 0.07, 0.06, 1.0)) as Color
	var is_flipped := portrait_rect.flip_h != (portrait_rect.scale.x < 0.0)
	var phase := fmod(float(abs(cid.hash())) * 0.37, 6.28)
	var stage_mat := create_env_material(env_prof, -1.0 if is_flipped else 1.0, phase, is_bust)
	portrait_rect.material = stage_mat
	portrait_rect.self_modulate = Color.WHITE

	var old_anim := portrait_rect.get_node_or_null("XiakeStageActorAnim_" + cid)
	if old_anim != null:
		old_anim.queue_free()

	var shadow_ctrl: _StageGroundShadow = null
	var parent_surf := portrait_rect.get_parent()
	if parent_surf != null:
		var sh_name := "StageGroundShadow_" + cid
		var old_sh := parent_surf.get_node_or_null(sh_name)
		if old_sh != null:
			old_sh.queue_free()
		if not is_bust:
			shadow_ctrl = _StageGroundShadow.new()
			shadow_ctrl.name = sh_name
			shadow_ctrl.shadow_col = shadow_col
			shadow_ctrl.env_profile = env_prof
			shadow_ctrl.refl_tex = portrait_rect.texture
			shadow_ctrl.refl_flip_h = is_flipped
			shadow_ctrl.actor_size = portrait_rect.size
			shadow_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			parent_surf.add_child(shadow_ctrl)
			parent_surf.move_child(shadow_ctrl, maxi(0, portrait_rect.get_index()))

	var anim := _StagePortraitAnimator.new()
	anim.name = "XiakeStageActorAnim_" + cid
	anim.target_rect = portrait_rect
	anim.shadow_ctrl = shadow_ctrl
	anim.char_id = cid
	anim.base_expr = _normalize_expr(expr)
	anim.base_emote = emote
	anim.hover_btn = hover_btn
	anim.hover_whisper = hover_whisper
	anim.env_profile = env_prof
	anim.env_material = stage_mat
	portrait_rect.add_child(anim)
	return anim


static func attach_hero_poke_hotspot(portrait_rect: TextureRect, anim: Node, stats: Dictionary, tod_id: String = "morning") -> Button:
	if portrait_rect == null or not is_instance_valid(portrait_rect) or anim == null:
		return null
	var surface := portrait_rect.get_parent()
	if surface == null:
		return null
	var old := surface.get_node_or_null("StageHeroPokeButton")
	if old != null:
		old.queue_free()
	var btn := Button.new()
	btn.name = "StageHeroPokeButton"
	btn.flat = true
	btn.tooltip_text = "点一点江砚秋（切换神情与心情独白）"
	var tr := StyleBoxFlat.new()
	tr.bg_color = Color(0, 0, 0, 0)
	var hv := StyleBoxFlat.new()
	hv.bg_color = Color(0.96, 0.90, 0.72, 0.14)
	hv.set_corner_radius_all(8)
	btn.add_theme_stylebox_override("normal", tr)
	btn.add_theme_stylebox_override("hover", hv)
	btn.add_theme_stylebox_override("pressed", tr)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	surface.add_child(btn)
	if anim.has_method("bind_poke_button"):
		anim.call("bind_poke_button", btn)

	var energy := int(stats.get("energy", 80))
	var mood := int(stats.get("mood", 60))
	var pool: Array[Array] = []
	if energy <= 28:
		pool.append(["再歇片刻便能精神百倍……", "tired", "zzz"])
	if mood >= 78:
		pool.append(["今日剑风轻快，心情真好！", "proud", "sparkle"])
	if tod_id == "dusk" or tod_id == "night":
		pool.append(["灯火渐暖，逛一逛山门也别有滋味。", "happy", "music"])
	else:
		pool.append(["晨露清凉，正好再多练几式松风剑。", "serious", "qi"])
	pool.append(["听说山脚茶市今日又上了上好茶点！", "happy", "sparkle"])
	pool.append(["师父总说练剑急不得，可我真想快些独当一面！", "serious", "exclaim"])

	btn.set_meta("poke_idx", 0)
	btn.pressed.connect(func() -> void:
		var idx := int(btn.get_meta("poke_idx", 0)) % pool.size()
		btn.set_meta("poke_idx", idx + 1)
		var pick: Array = pool[idx]
		if is_instance_valid(anim) and anim.has_method("poke"):
			anim.call("poke", str(pick[0]), str(pick[1]), str(pick[2]))
	)
	return btn


class _StageGroundShadow extends Control:
	var shadow_col: Color = Color(0.08, 0.07, 0.05, 1.0)
	var env_profile: Dictionary = {}
	var refl_tex: Texture2D = null
	var refl_flip_h: bool = false
	var actor_size: Vector2 = Vector2.ZERO

	func _draw() -> void:
		if size.x < 16.0 or size.y < 8.0:
			return
		var dw := actor_size.x if actor_size.x > 16.0 else size.x
		var dh := actor_size.y if actor_size.y > 16.0 else size.x * 1.8
		var prof := env_profile if not env_profile.is_empty() else {"shadow_color": shadow_col, "shadow_dir_x": 0.28, "shadow_len": 1.05, "wet_reflection": 0.0}
		XiakeCharacterActor.draw_grounded_shadow_and_reflection(
			self,
			refl_tex,
			dw,
			dh,
			size.x * 0.5,
			size.y * 0.5,
			0.0,
			refl_flip_h,
			prof,
			1.0
		)


class _StagePortraitAnimator extends Control:
	var target_rect: TextureRect
	var shadow_ctrl: _StageGroundShadow
	var char_id: String = "jiang"
	var base_expr: String = "neutral"
	var base_emote: String = "none"
	var hover_btn: Button
	var hover_whisper: String = ""
	var current_whisper: String = ""
	var env_profile: Dictionary = {}
	var env_material: ShaderMaterial = null
	var _poke_btn: Button
	var _t: float = 0.0
	var _burst_t: float = 1.0
	var _hovered: bool = false
	var _poke_expr: String = ""
	var _poke_emote: String = ""
	var _poke_timer: float = 0.0
	var _base_captured: bool = false
	var _base_center_x: float = 0.0
	var _base_bottom_y: float = 0.0
	var _base_height: float = 0.0
	var _last_synced_tex: Texture2D

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_t = fmod(float(abs(char_id.hash())) * 0.37, 4.0)
		if hover_btn != null and is_instance_valid(hover_btn):
			hover_btn.mouse_entered.connect(_on_hover_enter)
			hover_btn.mouse_exited.connect(_on_hover_exit)

	func bind_poke_button(b: Button) -> void:
		_poke_btn = b
		_sync_poke_rect()

	func _sync_poke_rect() -> void:
		if _poke_btn != null and is_instance_valid(_poke_btn) and target_rect != null and is_instance_valid(target_rect):
			_poke_btn.position = target_rect.position
			_poke_btn.size = target_rect.size

	func _sync_aspect_preserving_bottom() -> void:
		if target_rect == null or not is_instance_valid(target_rect):
			return
		var sz := target_rect.size
		if sz.y <= 4.0:
			return
		if not _base_captured or absf(sz.y - _base_height) > 2.0:
			_base_height = sz.y
			_base_center_x = target_rect.position.x + sz.x * 0.5
			_base_bottom_y = target_rect.position.y + sz.y
			_base_captured = true
			_last_synced_tex = null
		var cur_tex := target_rect.texture
		if cur_tex != null and cur_tex != _last_synced_tex:
			_last_synced_tex = cur_tex
			var tsz := cur_tex.get_size()
			if tsz.y > 1.0:
				var ar := clampf(tsz.x / tsz.y, 0.35, 1.35)
				var new_w := _base_height * ar
				target_rect.size = Vector2(new_w, _base_height)
				target_rect.position = Vector2(_base_center_x - new_w * 0.5, _base_bottom_y - _base_height)
				if hover_btn != null and is_instance_valid(hover_btn):
					hover_btn.position = target_rect.position
					hover_btn.size = target_rect.size
		if shadow_ctrl != null and is_instance_valid(shadow_ctrl):
			var sh_w := maxf(120.0, target_rect.size.x * 0.92)
			shadow_ctrl.size = Vector2(sh_w, 48.0)
			shadow_ctrl.position = Vector2(_base_center_x - sh_w * 0.5, _base_bottom_y - 28.0)
			var is_flipped := target_rect.flip_h != (target_rect.scale.x < 0.0)
			shadow_ctrl.refl_tex = cur_tex
			shadow_ctrl.refl_flip_h = is_flipped
			shadow_ctrl.actor_size = target_rect.size
			if env_material != null:
				env_material.set_shader_parameter("flip_sign", -1.0 if is_flipped else 1.0)
			shadow_ctrl.queue_redraw()

	func poke(whisper: String, p_expr: String, p_emote: String) -> void:
		_poke_expr = p_expr
		_poke_emote = p_emote
		current_whisper = whisper
		_poke_timer = 3.6
		_burst_t = 0.0
		var ptex := XiakeCharacterActor.get_expression_texture(char_id, p_expr, target_rect.texture if target_rect != null else null)
		if target_rect != null and is_instance_valid(target_rect) and ptex != null:
			target_rect.texture = ptex
			_sync_aspect_preserving_bottom()
		WuxiaUiSfx.play_for_emote(self, p_emote)
		queue_redraw()

	func _on_hover_enter() -> void:
		_hovered = true
		_burst_t = 0.0
		var hover_expr := "shy" if char_id == "tinglan" else "happy"
		if not hover_whisper.is_empty():
			current_whisper = hover_whisper
			_poke_timer = 2.6
		var htex := XiakeCharacterActor.get_expression_texture(char_id, hover_expr, target_rect.texture if target_rect != null else null)
		if target_rect != null and is_instance_valid(target_rect) and htex != null:
			target_rect.texture = htex
			_sync_aspect_preserving_bottom()
		WuxiaUiSfx.play_for_emote(self, "heart" if char_id == "tinglan" else "sparkle", -10.5)

	func _on_hover_exit() -> void:
		_hovered = false
		if _poke_timer <= 0.0 or _poke_expr.is_empty():
			var btex := XiakeCharacterActor.get_expression_texture(char_id, base_expr, target_rect.texture if target_rect != null else null)
			if target_rect != null and is_instance_valid(target_rect) and btex != null:
				target_rect.texture = btex
				_sync_aspect_preserving_bottom()

	func _process(delta: float) -> void:
		if not is_visible_in_tree() or target_rect == null or not is_instance_valid(target_rect):
			return
		_t += delta
		if _burst_t < 1.0:
			_burst_t = minf(1.0, _burst_t + delta * 3.8)
		if _poke_timer > 0.0:
			_poke_timer = maxf(0.0, _poke_timer - delta)
			if _poke_timer == 0.0:
				_poke_expr = ""
				_poke_emote = ""
				current_whisper = ""
				if not _hovered:
					var btex := XiakeCharacterActor.get_expression_texture(char_id, base_expr, target_rect.texture)
					if btex != null:
						target_rect.texture = btex
		_sync_aspect_preserving_bottom()
		_sync_poke_rect()
		var ts := target_rect.size
		if ts.x > 4.0 and ts.y > 4.0 and char_id != "jiang":
			var sign_x := -1.0 if target_rect.scale.x < 0.0 else 1.0
			target_rect.pivot_offset = Vector2(ts.x * 0.5, ts.y)
			var pop := sin(_burst_t * PI) * 0.042 if _burst_t < 1.0 else 0.0
			target_rect.scale = Vector2(sign_x * (1.0 + pop * 0.4), 1.0 + pop)
			target_rect.rotation = 0.0
		queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		if w < 20.0 or h < 20.0:
			return
		var active_emote := _poke_emote if (_poke_timer > 0.0 and not _poke_emote.is_empty()) else ("sparkle" if _hovered else base_emote)
		if not active_emote.is_empty() and active_emote != "none":
			XiakeCharacterActor.draw_emote_vfx(self, active_emote, Vector2(w * 0.74, maxf(18.0, h * 0.16)), _t, 0.92)
		if _poke_timer > 0.0 and not current_whisper.is_empty():
			var alpha := clampf(minf(1.0, _poke_timer * 2.2), 0.0, 1.0)
			var font := get_theme_default_font()
			if font == null:
				return
			var txt := current_whisper
			var tsz := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
			var bw := clampf(tsz.x + 24.0, 96.0, 306.0)
			var bh := 32.0
			var bx := roundf(clampf(w * 0.5 - bw * 0.5, -60.0, maxf(0.0, w - bw + 60.0)))
			var by := -36.0
			var pill := Rect2(bx, by, bw, bh)
			draw_rect(Rect2(pill.position + Vector2(2, 2), pill.size), Color(0.08, 0.06, 0.04, 0.25 * alpha))
			draw_rect(pill, Color(0.99, 0.96, 0.90, 0.96 * alpha))
			draw_rect(pill, Color(0.22, 0.17, 0.13, alpha), false, 1.8)
			draw_colored_polygon(PackedVector2Array([
				Vector2(w * 0.5 - 6.0, by + bh),
				Vector2(w * 0.5 + 6.0, by + bh),
				Vector2(w * 0.5, by + bh + 8.0),
			]), Color(0.99, 0.96, 0.90, 0.96 * alpha))
			draw_string(font, Vector2(bx + 12.0, by + 22.0), txt, HORIZONTAL_ALIGNMENT_LEFT, int(bw - 20.0), 14, Color(0.12, 0.09, 0.07, alpha))
