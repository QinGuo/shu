extends RefCounted
class_name ChengduBashuViewsDirector

## 锦官成都总志：五幕主线剧情与决战 · 十一卷支线奇遇与红颜 · 巴蜀风物十景（景景有剧、景景有战）
## 所有成都坊市实景图于运行时从 chengdu.pck 宿主按 scene_id 动态解析，不在核心包写入 chengdu 资源字面量。

const ShushanSandboxArenaDirector := preload("res://scripts/chapter1/shushan_sandbox_arena_director.gd")
const CourtyardHumanRules := preload("res://scripts/chapter1/courtyard_human_rules.gd")

const PROGRESS_PATH := "user://shu_chengdu_bashu_views.json"
const CHENGDU_QUEST_PATH := "user://shu_chengdu_quests.json"
const FALLBACK_BACKDROP := "res://assets/art/stroll_scenes/stroll_bamboo_pavilion.webp"
const ALL_CLEARED_TITLE := "锦官寻芳客"

const BASHU_TEN_VIEWS: Array[Dictionary] = [
	{
		"id": "wanli_bridge",
		"order": 1,
		"numeral": "一",
		"name": "万里桥烟波",
		"subtitle": "锦江晚渡 · 护船起剑",
		"scene_id": "chengdu_wanli",
		"alias_scenes": [],
		"story_scene_id": "story_bashu_wanli_bridge",
		"battle_title": "万里桥烟波 · 护舟试剑",
		"stage_id": "stage_chengdu_wanli",
		"hour": "申时",
		"weather": "clear",
		"music_suite": "chengdu_jinjiang_breeze",
		"companion_id": "hongying",
		"companion_name": "祝红缨",
		"tier": "ink_plaque",
		"opponent_summary": "锦江浪客 × 暗哨弓手",
		"open_log": "【巴蜀十景 · 万里桥烟波】偕祝红缨立定万里桥石栏，截住借货船混入城内的江畔伏兵！",
		"enemies": [
			{
				"id": "blade_disciple",
				"name": "锦江浪客",
				"short_name": "浪客",
				"team": "enemy",
				"pos": [4, 2],
				"facing": Vector2i(-1, 0),
				"hp": 22,
				"max_hp": 22,
				"charging": false,
				"attack": {"label": "急流快斩", "effect": "strike", "range": 1, "damage": 4},
			},
			{
				"id": "jinjiang_archer",
				"name": "暗哨弓手",
				"short_name": "弓手",
				"team": "enemy",
				"pos": [5, 3],
				"facing": Vector2i(-1, 0),
				"hp": 18,
				"max_hp": 18,
				"charging": false,
				"attack": {"label": "桥栏点射", "effect": "strike", "range": 2, "damage": 3},
			},
		],
		"story": {
			"chapter": "巴蜀十景 · 其一",
			"title": "万里桥烟波 · 护舟起剑",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "hongying",
					"hero_expr": "neutral",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "万里桥石栏外锦江水声正急，醉仙居夜货才刚靠岸，桥头暗影里却陡然晃动数道刀光。",
				},
				{
					"speaker": "祝红缨",
					"npc_id": "hongying",
					"hero_expr": "thoughtful",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "祝红缨顺手拎起双刀笑出声来：「哟，水路货刚卸船就有人眼红？砚秋弟，咱俩在桥头替老船工清清场！」",
				},
				{
					"speaker": "江砚秋",
					"npc_id": "hongying",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "江砚秋按住剑柄望定桥中石栏：「借桥身窄道卡住左右两翼，莫教弓手站稳高处放冷箭！」",
				},
				{
					"speaker": "祝红缨",
					"npc_id": "hongying",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "红绸缠上刀柄一抖：「说得好——蜀山剑配上我这对双刃，今夜正好叫他们瞧瞧万里桥的规矩！」",
				},
			],
			"choices": [
				{
					"label": "先抢万里桥中段石栏，借双人合击截断来路",
					"react_beats": [
						{
							"speaker": "祝红缨",
							"npc_id": "hongying",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "祝红缨大笑应声：「够痛快！左侧交给我，右侧剑眼归你！」",
						},
					],
				},
				{
					"label": "沉心聚气循桥阶斜切，直扑后排暗哨弓手",
					"react_beats": [
						{
							"speaker": "江砚秋",
							"npc_id": "hongying",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "江风阵阵作响，青锋出鞘划破江雾，两人一齐跃入战阵！",
						},
					],
				},
			],
		},
	},
	{
		"id": "brocade_guild",
		"order": 2,
		"numeral": "二",
		"name": "蜀锦织坊云霞",
		"subtitle": "朱霞染巷 · 绣刃夺丝",
		"scene_id": "chengdu_brocade",
		"alias_scenes": [],
		"story_scene_id": "story_bashu_brocade_guild",
		"battle_title": "蜀锦织坊 · 绣刃争锋",
		"stage_id": "stage_chengdu_brocade",
		"hour": "巳时",
		"weather": "clear",
		"music_suite": "chengdu_jinjiang_breeze",
		"companion_id": "tinglan",
		"companion_name": "沈听岚",
		"tier": "boss_duel",
		"opponent_summary": "锦官绣刃 · 花千络 × 金梭快刀手",
		"open_log": "【巴蜀十景 · 蜀锦织坊云霞】携手沈听岚护住北境冬甲天蚕丝，在朱霞垂锦间迎战金梭堂主花千络！",
		"enemies": [
			{
				"id": "hua_qianluo",
				"name": "花千络",
				"short_name": "花千络",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"is_boss": true,
				"advances": true,
				"pos": [4, 2],
				"facing": Vector2i(-1, 0),
				"hp": 28,
				"max_hp": 28,
				"shield": 1,
				"charging": true,
				"attack": {"label": "金梭穿霞", "effect": "strike", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "hua_shuttle", "label": "金梭穿霞", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
					{"id": "hua_silk", "label": "飞锦夺丝", "effect": "flurry", "range": 1, "damage": 4, "followup_damage": 3, "cooldown": 2},
				],
			},
			{
				"id": "blade_disciple",
				"name": "金梭快刀手",
				"short_name": "快刀手",
				"team": "enemy",
				"pos": [5, 1],
				"facing": Vector2i(-1, 0),
				"hp": 19,
				"max_hp": 19,
				"charging": false,
				"attack": {"label": "斜掠分纱", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "巴蜀十景 · 其二",
			"title": "蜀锦织坊云霞 · 绣刃保丝",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "hua_qianluo",
					"hero_expr": "neutral",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "朱霞染布垂成锦巷，数匹天蚕金丝正晾在架上。高马尾朱衣女侠自高墙翻落，指间赤金飞梭轻旋。",
				},
				{
					"speaker": "花千络",
					"npc_id": "hua_qianluo",
					"hero_expr": "thoughtful",
					"npc_expr": "angry",
					"npc_emote": "sparkle",
					"text": "花千络扬眉冷笑：「锦官织坊的头批金丝，我盐帮金梭堂出了三倍价钱！蜀山小剑侠何必挡我财路？」",
				},
				{
					"speaker": "沈听岚",
					"npc_id": "tinglan",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "沈听岚横剑挡在锦架前：「这批金丝是送往北关缝冬甲内衬的军需，怎容你们拿去黑市取利——砚秋，借织锦护罡卡住巷道！」",
				},
				{
					"speaker": "花千络",
					"npc_id": "hua_qianluo",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "exclaim",
					"text": "朱红丝线陡然绷紧：「好啊！那就瞧瞧是你的寒霜剑稳，还是我花千络的金梭快！」",
				},
			],
			"choices": [
				{
					"label": "依织锦护罡阵眼稳守，以寒霜剑气封住飞梭",
					"react_beats": [
						{
							"speaker": "沈听岚",
							"npc_id": "tinglan",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "沈听岚清目微正：「稳妥！护体回气双收，莫伤满架云锦！」",
						},
					],
				},
				{
					"label": "斜掠垂锦窄巷抢先近身，断她后排快刀协应",
					"react_beats": [
						{
							"speaker": "花千络",
							"npc_id": "hua_qianluo",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "风卷朱霞，飞梭金光与青锋骤然相撞！",
						},
					],
				},
			],
		},
	},
	{
		"id": "wuhou_shrine",
		"order": 3,
		"numeral": "三",
		"name": "武侯祠古柏",
		"subtitle": "八阵石阶 · 刀剑论道",
		"scene_id": "chengdu_wuhou",
		"alias_scenes": [],
		"story_scene_id": "story_bashu_wuhou_shrine",
		"battle_title": "武侯祠古柏 · 西川论刀",
		"stage_id": "stage_chengdu_wuhou",
		"hour": "申时",
		"weather": "clear",
		"music_suite": "boss_storm_duel",
		"companion_id": "hongying",
		"companion_name": "祝红缨",
		"tier": "boss_duel",
		"opponent_summary": "西川刀主 · 陆沉舟 × 八阵执旗刀卫",
		"open_log": "【巴蜀十景 · 武侯祠古柏】红墙古柏八阵石坪前，西川刀主陆沉舟横刀邀试蜀山剑骨分量！",
		"enemies": [
			{
				"id": "ch2_lu_chenzhou",
				"name": "陆沉舟",
				"short_name": "陆沉舟",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"pos": [4, 2],
				"facing": Vector2i(-1, 0),
				"hp": 36,
				"max_hp": 36,
				"shield": 2,
				"is_boss": true,
				"charging": true,
				"attack": {"label": "西川断潮刀", "effect": "heavy", "range": 1, "damage": 6},
				"arsenal": [
					{"id": "lu_wuhou_cleave", "label": "西川断潮", "effect": "uppercut", "range": 1, "damage": 7, "break_guard": true, "cooldown": 2},
					{"id": "lu_cypress_chop", "label": "古柏沉劈", "effect": "push", "range": 1, "damage": 6, "push_distance": 1, "cooldown": 2},
				],
			},
			{
				"id": "blade_disciple",
				"name": "八阵执旗刀卫",
				"short_name": "刀卫",
				"team": "enemy",
				"pos": [5, 1],
				"facing": Vector2i(-1, 0),
				"hp": 21,
				"max_hp": 21,
				"charging": false,
				"attack": {"label": "平劈护阵", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "巴蜀十景 · 其三",
			"title": "武侯祠古柏 · 西川论刀",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "lu_chenzhou",
					"hero_expr": "neutral",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "红墙古柏映照武侯八阵青石坪，西川刀主陆沉舟收起玄铁长刀拱手望向碑石，神情沉稳如山。",
				},
				{
					"speaker": "陆沉舟",
					"npc_id": "lu_chenzhou",
					"hero_expr": "thoughtful",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "陆沉舟沉声道：「武侯当年守蜀，靠的不是一味凭力，而是心怀家国与寸步不让的定力。蜀山小子，你们可敢在八阵眼上接我全力三刀？」",
				},
				{
					"speaker": "祝红缨",
					"npc_id": "hongying",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "祝红缨双刃一振朗声应道：「陆将军说话从不藏弯！砚秋弟，借古柏八阵格抢占攻击与护体，咱们堂堂正正应这一场！」",
				},
				{
					"speaker": "陆沉舟",
					"npc_id": "lu_chenzhou",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "刀风席卷落叶：「好气魄！莫留退路，放手出招！」",
				},
			],
			"choices": [
				{
					"label": "抢占武侯八阵阵眼，以护体剑势化开重刀初锋",
					"react_beats": [
						{
							"speaker": "祝红缨",
							"npc_id": "hongying",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "红缨扬刀护定前阶：「稳住阵心，他蓄刀时便是破绽！」",
						},
					],
				},
				{
					"label": "双锋抢先压步合击，以快制沉破其执旗侧翼",
					"react_beats": [
						{
							"speaker": "陆沉舟",
							"npc_id": "lu_chenzhou",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "柏影微晃，清锋与红缨双刃一齐迎上西川沉刀！",
						},
					],
				},
			],
		},
	},
	{
		"id": "dufu_caotang",
		"order": 4,
		"numeral": "四",
		"name": "杜甫草堂修竹",
		"subtitle": "茅檐竹影 · 诗剑论心",
		"scene_id": "chengdu_caotang",
		"alias_scenes": [],
		"story_scene_id": "story_bashu_dufu_caotang",
		"battle_title": "杜甫草堂 · 诗剑清试",
		"stage_id": "stage_chengdu_caotang",
		"hour": "卯时",
		"weather": "clear",
		"music_suite": "chengdu_jinjiang_breeze",
		"companion_id": "yunzhou",
		"companion_name": "顾云舟",
		"tier": "boss_duel",
		"opponent_summary": "浣花诗剑 · 裴清辞 × 草堂问诗剑生",
		"open_log": "【巴蜀十景 · 杜甫草堂修竹】与顾云舟于茅檐竹径拜会隐士裴清辞，以诗论剑、点到为止！",
		"enemies": [
			{
				"id": "pei_qingci",
				"name": "裴清辞",
				"short_name": "裴清辞",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"is_boss": true,
				"advances": true,
				"pos": [4, 2],
				"facing": Vector2i(-1, 0),
				"hp": 27,
				"max_hp": 27,
				"shield": 1,
				"charging": false,
				"attack": {"label": "细雨润竹刺", "effect": "strike", "range": 1, "damage": 4},
				"arsenal": [
					{"id": "pei_autumn_wind", "label": "秋风破茅剑", "effect": "lunge", "range": 2, "damage": 5, "cooldown": 2},
					{"id": "pei_bamboo_rain", "label": "细雨润竹刺", "effect": "pierce", "range": 2, "damage": 4, "cooldown": 2},
				],
			},
			{
				"id": "jiangnan_duelist",
				"name": "草堂问诗剑生",
				"short_name": "问诗生",
				"team": "enemy",
				"pos": [5, 2],
				"facing": Vector2i(-1, 0),
				"hp": 19,
				"max_hp": 19,
				"charging": false,
				"attack": {"label": "清风掠步", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "巴蜀十景 · 其四",
			"title": "杜甫草堂修竹 · 诗剑清试",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "pei_qingci",
					"hero_expr": "neutral",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "晨光斜落草堂茅檐，修竹滴露微凉。竹青长衫的隐士裴清辞合上杜工部诗卷，起身拂袖微笑。",
				},
				{
					"speaker": "裴清辞",
					"npc_id": "pei_qingci",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "裴清辞轻按素玉剑柄：「『安得广屋千万间』——工部诗有大仁，江湖剑亦当如此。久闻蜀山剑清，今日不伤一竹一叶，以剑代诗请教几招！」",
				},
				{
					"speaker": "顾云舟",
					"npc_id": "yunzhou",
					"hero_expr": "thoughtful",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "顾云舟摇扇叹笑：「裴兄这套细雨润竹刺最重回气续势，咱们正好借『草堂竹韵』棋眼格回血回气，陪他清雅论剑！」",
				},
				{
					"speaker": "裴清辞",
					"npc_id": "pei_qingci",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "竹风拂面，青锋细剑悄然出鞘半寸：「且看谁先落尽半片竹叶——请！」",
				},
			],
			"choices": [
				{
					"label": "占据草堂竹韵格稳气应手，不惊茅檐修竹",
					"react_beats": [
						{
							"speaker": "裴清辞",
							"npc_id": "pei_qingci",
							"hero_expr": "happy",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "裴清辞抚掌微笑：「好定力！此招清雅，正是草堂风骨！」",
						},
					],
				},
				{
					"label": "沿竹径滑步换位，与顾云舟默契合击破招",
					"react_beats": [
						{
							"speaker": "顾云舟",
							"npc_id": "yunzhou",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "两人步法合拍，竹影间剑光清澈如水！",
						},
					],
				},
			],
		},
	},
	{
		"id": "qingyang_palace",
		"order": 5,
		"numeral": "五",
		"name": "青羊宫道阶",
		"subtitle": "八卦石坛 · 青城剑影",
		"scene_id": "chengdu_qingyang_palace",
		"alias_scenes": ["chengdu_qingyang"],
		"story_scene_id": "story_bashu_qingyang_palace",
		"battle_title": "青羊宫道阶 · 八卦问剑",
		"stage_id": "stage_chengdu_qingyang",
		"hour": "申时",
		"weather": "clear",
		"music_suite": "cangyuan_altar_duel",
		"companion_id": "tinglan",
		"companion_name": "沈听岚",
		"tier": "boss_duel",
		"opponent_summary": "青城掌律 · 玄霄 × 青羊护坛道人",
		"open_log": "【巴蜀十景 · 青羊宫道阶】双铜羊香火正静，青城掌律玄霄立于八卦青石坛，亲自勘验蜀山后辈剑心！",
		"enemies": [
			{
				"id": "boss_xuanxiao",
				"name": "玄霄",
				"short_name": "玄霄",
				"team": "enemy",
				"role": "commander",
				"weapon": "sword",
				"pos": [4, 2],
				"facing": Vector2i(-1, 0),
				"hp": 35,
				"max_hp": 35,
				"shield": 2,
				"is_boss": true,
				"charging": true,
				"attack": {"label": "青城清规剑", "effect": "heavy", "range": 1, "damage": 5},
				"arsenal": [
					{"id": "xx_qinggui", "label": "青城清规剑", "effect": "uppercut", "range": 2, "damage": 6, "cooldown": 2},
					{"id": "xx_taiqing", "label": "太清镇坛", "effect": "push", "range": 1, "damage": 5, "push_distance": 1, "cooldown": 2},
				],
			},
			{
				"id": "wentian_guardian",
				"name": "青羊护坛道人",
				"short_name": "护坛道人",
				"team": "enemy",
				"pos": [5, 3],
				"facing": Vector2i(-1, 0),
				"hp": 21,
				"max_hp": 21,
				"charging": false,
				"attack": {"label": "归元刺", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "巴蜀十景 · 其五",
			"title": "青羊宫道阶 · 八卦问剑",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "xuanxiao",
					"hero_expr": "neutral",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "青羊宫八卦青石坛前香烟轻绕，玄霄负手立于双铜羊炉之间，剑匣微震如闻风雷。",
				},
				{
					"speaker": "玄霄",
					"npc_id": "xuanxiao",
					"hero_expr": "thoughtful",
					"npc_expr": "serious",
					"npc_emote": "qi",
					"text": "玄霄眸光如霜：「昔年青城清规堂大火，叶知闲保住旧人也担下非议。我今天在此，只问蜀山弟子一句：剑心是否还如当年一样澄明？」",
				},
				{
					"speaker": "沈听岚",
					"npc_id": "tinglan",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "沈听岚冷峻拱手：「道门讲究清气自持，蜀山弟子亦敢正面印证！砚秋，借道鼎清气格回气加攻，接玄霄前辈青城清规剑！」",
				},
				{
					"speaker": "玄霄",
					"npc_id": "xuanxiao",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "玄霄并指亮出星铁长锋：「好！道台八卦为凭，让我看看你们究竟能破几重罡气！」",
				},
			],
			"choices": [
				{
					"label": "抢占道鼎清气八卦格，正面化解玄霄重压",
					"react_beats": [
						{
							"speaker": "沈听岚",
							"npc_id": "tinglan",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "沈听岚点首示意：「好！双剑同心，请玄霄前辈指教！」",
						},
					],
				},
				{
					"label": "顺风廊侧身切入，先清护坛道人再合围",
					"react_beats": [
						{
							"speaker": "玄霄",
							"npc_id": "xuanxiao",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "长袖微动，双剑寒芒破开道观清烟！",
						},
					],
				},
			],
		},
	},
	{
		"id": "huanhua_creek",
		"order": 6,
		"numeral": "六",
		"name": "浣花溪清汀",
		"subtitle": "浅水松针 · 药草护溪",
		"scene_id": "chengdu_huanhua",
		"alias_scenes": ["chengdu_baihua"],
		"story_scene_id": "story_bashu_huanhua_creek",
		"battle_title": "浣花溪清汀 · 溪汀护草",
		"stage_id": "stage_herb_valley",
		"hour": "辰时",
		"weather": "clear",
		"music_suite": "chengdu_jinjiang_breeze",
		"companion_id": "xiaotang",
		"companion_name": "唐小棠",
		"tier": "ink_plaque",
		"opponent_summary": "溪畔劫药徒 × 暗桩弓手",
		"open_log": "【巴蜀十景 · 浣花溪清汀】偕唐小棠沿溪汀采收晨露药草，惊动潜伏芦苇里的夜间劫药徒！",
		"enemies": [
			{
				"id": "jinjiang_archer",
				"name": "芦苇暗弓",
				"short_name": "暗弓",
				"team": "enemy",
				"pos": [5, 2],
				"facing": Vector2i(-1, 0),
				"hp": 19,
				"max_hp": 19,
				"charging": false,
				"attack": {"label": "芦影毒箭", "effect": "strike", "range": 2, "damage": 4},
			},
			{
				"id": "ch2_altar_guard",
				"name": "劫药铁卫",
				"short_name": "劫卫",
				"team": "enemy",
				"pos": [4, 1],
				"facing": Vector2i(-1, 0),
				"hp": 22,
				"max_hp": 22,
				"charging": false,
				"attack": {"label": "重木短刃", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "巴蜀十景 · 其六",
			"title": "浣花溪清汀 · 溪畔采灵",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "xiaotang",
					"hero_expr": "neutral",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "浣花溪浅水推着松针绕石而过，汀岸新长几丛七叶清心草，水草背后却暗伏了劫药之人。",
				},
				{
					"speaker": "唐小棠",
					"npc_id": "xiaotang",
					"hero_expr": "surprised",
					"npc_expr": "angry",
					"npc_emote": "exclaim",
					"text": "唐小棠皱起鼻尖哼了一声：「连药王谷刚种出的新草也想连根拔走？师兄，咱们教教他们先来后到！」",
				},
				{
					"speaker": "江砚秋",
					"npc_id": "xiaotang",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "「溪水浅而芦苇密，小棠只需用暗器压住弓手，近战交给我打发。」",
				},
				{
					"speaker": "唐小棠",
					"npc_id": "xiaotang",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "三枚银杏针夹入指缝：「遵命！一个都不放走！」",
				},
			],
			"choices": [
				{
					"label": "踏浅水越溪近身，护下药汀再合击弓手",
					"react_beats": [
						{
							"speaker": "唐小棠",
							"npc_id": "xiaotang",
							"hero_expr": "happy",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "小棠笑眯眯地补了一手银针：「师兄好身手，看我截断那贼人后退草路！」",
						},
					],
				},
				{
					"label": "由小棠暗器先行打乱站位，借石径切入",
					"react_beats": [
						{
							"speaker": "江砚秋",
							"npc_id": "xiaotang",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "寒针与青锋前后交响，水花溅起时已踏入阵中！",
						},
					],
				},
			],
		},
	},
	{
		"id": "qin_terrace",
		"order": 7,
		"numeral": "七",
		"name": "琴台旧巷弦音",
		"subtitle": "檐下抚琴 · 音律试锋",
		"scene_id": "chengdu_qin_terrace",
		"alias_scenes": [],
		"story_scene_id": "story_bashu_qin_terrace",
		"battle_title": "琴台旧巷 · 弦歌试剑",
		"stage_id": "stage_tingyu_rain",
		"hour": "酉时",
		"weather": "rain",
		"music_suite": "chengdu_jinjiang_breeze",
		"companion_id": "chuxi",
		"companion_name": "林楚汐",
		"tier": "ink_plaque",
		"opponent_summary": "抚琴刺客 × 青衣剑客",
		"open_log": "【巴蜀十景 · 琴台旧巷弦音】陪林楚汐在琴台旧巷避雨听琴，檐下乐师拨弦之间忽然藏针发难！",
		"enemies": [
			{
				"id": "xihu_flute_scholar",
				"name": "琴台乐师",
				"short_name": "乐师",
				"team": "enemy",
				"pos": [4, 2],
				"facing": Vector2i(-1, 0),
				"hp": 21,
				"max_hp": 21,
				"charging": false,
				"attack": {"label": "弦风暗波", "effect": "strike", "range": 2, "damage": 4},
			},
			{
				"id": "jiangnan_duelist",
				"name": "檐影剑客",
				"short_name": "剑客",
				"team": "enemy",
				"pos": [5, 1],
				"facing": Vector2i(-1, 0),
				"hp": 20,
				"max_hp": 20,
				"charging": false,
				"attack": {"label": "巷角快刺", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "巴蜀十景 · 其七",
			"title": "琴台旧巷弦音 · 雨夜听弦",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "chuxi",
					"hero_expr": "neutral",
					"npc_expr": "shy",
					"npc_emote": "music",
					"text": "雨滴敲在琴台旧巷瓦檐，琴案上本是一曲安神凤求凰，拨至第三段宫商处弦音却忽然转急。",
				},
				{
					"speaker": "林楚汐",
					"npc_id": "chuxi",
					"hero_expr": "surprised",
					"npc_expr": "serious",
					"npc_emote": "sparkle",
					"text": "林楚汐指尖微顿，反手撑起清澜青伞护在你身前：「……砚秋留心！有人借琴弦震动藏了内家劲气！」",
				},
				{
					"speaker": "江砚秋",
					"npc_id": "chuxi",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "「难怪古巷静得反常！伞开三寸，跟我从左檐破阵！」",
				},
				{
					"speaker": "林楚汐",
					"npc_id": "chuxi",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "heart",
					"text": "伞面水珠震落如珠帘：「……我在临安听惯西湖雨，到了成都，有你陪着听弦便不怕。」",
				},
			],
			"choices": [
				{
					"label": "随楚汐伞影破开弦音气墙，近身断曲",
					"react_beats": [
						{
							"speaker": "林楚汐",
							"npc_id": "chuxi",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "清澜出鞘半寸映出一道水蓝弧光，双身影同步跃进琴院！",
						},
					],
				},
				{
					"label": "听声辨位先行点破暗伏剑客",
					"react_beats": [
						{
							"speaker": "江砚秋",
							"npc_id": "chuxi",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "雨水随剑势劈开两半，直指檐影里潜藏的身影！",
						},
					],
				},
			],
		},
	},
	{
		"id": "jiaozi_stall",
		"order": 8,
		"numeral": "八",
		"name": "交子坊市千灯",
		"subtitle": "百货商街 · 市井安坊",
		"scene_id": "chengdu_jiaozi_stall",
		"alias_scenes": ["chengdu_market"],
		"story_scene_id": "story_bashu_jiaozi_stall",
		"battle_title": "交子坊市 · 安坊捉贼",
		"stage_id": "stage_market_street",
		"hour": "酉时",
		"weather": "clear",
		"music_suite": "chengdu_jinjiang_breeze",
		"companion_id": "xiaotang",
		"companion_name": "唐小棠",
		"tier": "ink_plaque",
		"opponent_summary": "市井泼皮 × 黑市强人",
		"open_log": "【巴蜀十景 · 交子坊市千灯】锦官千灯夜市热闹，交子铺前有人公然行劫商客账匣！",
		"enemies": [
			{
				"id": "ch2_altar_guard",
				"name": "劫匣恶徒",
				"short_name": "恶徒",
				"team": "enemy",
				"pos": [4, 2],
				"facing": Vector2i(-1, 0),
				"hp": 22,
				"max_hp": 22,
				"charging": false,
				"attack": {"label": "铜锤横扫", "effect": "strike", "range": 1, "damage": 4},
			},
			{
				"id": "blade_disciple",
				"name": "巷尾放风",
				"short_name": "放风",
				"team": "enemy",
				"pos": [5, 2],
				"facing": Vector2i(-1, 0),
				"hp": 19,
				"max_hp": 19,
				"charging": false,
				"attack": {"label": "短刀刺腰", "effect": "strike", "range": 1, "damage": 3},
			},
		],
		"story": {
			"chapter": "巴蜀十景 · 其八",
			"title": "交子坊市千灯 · 捉拿贼人",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "xiaotang",
					"hero_expr": "neutral",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "北门交子坊市灯火通明，刚还热闹买卖的街角忽响起铜锣惊呼，两名壮汉抱起茶商钱匣便往巷尾急走！",
				},
				{
					"speaker": "唐小棠",
					"npc_id": "xiaotang",
					"hero_expr": "surprised",
					"npc_expr": "angry",
					"npc_emote": "exclaim",
					"text": "唐小棠把冰糖果子往袖里一收，甩手就是两枚透骨小钉拦住巷口：「光天化日抢交子？问过我唐家机关没有！」",
				},
				{
					"speaker": "江砚秋",
					"npc_id": "xiaotang",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "「街上百姓多，记住别挥大范围剑气惊动摊贩，贴身三招拿下便好！」",
				},
				{
					"speaker": "唐小棠",
					"npc_id": "xiaotang",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "「看谁先把钱匣追回来，慢一步的人待会儿请喝桂花甜酒！」",
				},
			],
			"choices": [
				{
					"label": "抢步挡住主街出口，配合暗器合围",
					"react_beats": [
						{
							"speaker": "唐小棠",
							"npc_id": "xiaotang",
							"hero_expr": "happy",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "小棠雀跃拍手：「正该如此，甜酒赢定了！」",
						},
					],
				},
				{
					"label": "飞身绕入窄巷端尾，断其退路",
					"react_beats": [
						{
							"speaker": "江砚秋",
							"npc_id": "xiaotang",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "青衣穿灯海而过，未落片叶便封住了贼人前方！",
						},
					],
				},
			],
		},
	},
	{
		"id": "zhaojue_temple",
		"order": 9,
		"numeral": "九",
		"name": "昭觉寺松风",
		"subtitle": "古寺青松 · 重剑逢敌",
		"scene_id": "chengdu_zhaojue",
		"alias_scenes": [],
		"story_scene_id": "story_bashu_zhaojue_temple",
		"battle_title": "昭觉寺松风 · 古寺遇锋",
		"stage_id": "stage_pine_cliff",
		"hour": "申时",
		"weather": "clear",
		"music_suite": "boss_storm_duel",
		"companion_id": "yunzhou",
		"companion_name": "顾云舟",
		"tier": "boss_duel",
		"opponent_summary": "天衡萧止戈 × 禅林护卫",
		"open_log": "【巴蜀十景 · 昭觉寺松风】北郊古寺松阴下，萧止戈独自候石沉思，竟允诺以八分力演练重剑破法！",
		"enemies": [
			{
				"id": "boss_xiaozhige",
				"name": "萧止戈",
				"short_name": "萧止戈",
				"team": "enemy",
				"pos": [4, 2],
				"facing": Vector2i(-1, 0),
				"hp": 36,
				"max_hp": 36,
				"is_boss": true,
				"charging": false,
				"attack": {"label": "玄铁重崩", "effect": "heavy", "range": 1, "damage": 6},
			},
			{
				"id": "ch2_altar_guard",
				"name": "天衡护卫",
				"short_name": "护卫",
				"team": "enemy",
				"pos": [5, 3],
				"facing": Vector2i(-1, 0),
				"hp": 20,
				"max_hp": 20,
				"charging": false,
				"attack": {"label": "玄盾撞", "effect": "strike", "range": 1, "damage": 4},
			},
		],
		"story": {
			"chapter": "巴蜀十景 · 其九",
			"title": "昭觉寺松风 · 玄铁论禅",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "yunzhou",
					"hero_expr": "neutral",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "昭觉寺山门外松影满阶，那柄百斤玄铁重剑斜倚候客石旁，萧止戈正听禅钟散后风声。",
				},
				{
					"speaker": "顾云舟",
					"npc_id": "yunzhou",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "sparkle",
					"text": "顾云舟压低折扇轻道：「此人虽属天衡，平生最重家国军信与实剑交手，从不背地算计人。」",
				},
				{
					"speaker": "江砚秋",
					"npc_id": "yunzhou",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "none",
					"text": "「正好借寺外宽松坪，试一试蜀山轻剑能否绕过这百斤玄铁重剑！」",
				},
				{
					"speaker": "顾云舟",
					"npc_id": "yunzhou",
					"hero_expr": "happy",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "「且记住：切莫硬架他正前那格蓄力重崩，多用侧移破绽！」",
				},
			],
			"choices": [
				{
					"label": "以游走破绽为主，绕避正面玄铁重压",
					"react_beats": [
						{
							"speaker": "顾云舟",
							"npc_id": "yunzhou",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "云舟展开折扇轻笑：「以灵制重，正合松风步理！」",
						},
					],
				},
				{
					"label": "双人轮番稳阵换招，先清其随行护卫",
					"react_beats": [
						{
							"speaker": "江砚秋",
							"npc_id": "yunzhou",
							"hero_expr": "serious",
							"npc_expr": "serious",
							"npc_emote": "none",
							"text": "松针被重剑掀起的罡风震落数片，这一战一触即发！",
						},
					],
				},
			],
		},
	},
	{
		"id": "xue_tao_river",
		"order": 10,
		"numeral": "十",
		"name": "薛涛竹汀红笺",
		"subtitle": "夜雨红笺 · 残戏压轴",
		"scene_id": "chengdu_xue_river",
		"alias_scenes": [],
		"story_scene_id": "story_bashu_xue_tao_river",
		"battle_title": "薛涛竹汀 · 残戏压轴战",
		"stage_id": "stage_chengdu_xuetao",
		"hour": "酉时",
		"weather": "rain",
		"music_suite": "boss_storm_duel",
		"companion_id": "hongying",
		"companion_name": "祝红缨",
		"tier": "boss_duel",
		"opponent_summary": "残戏客 · 莫笑生 × 红笺弦音卫",
		"open_log": "【巴蜀十景 · 薛涛竹汀红笺】锦江夜雨竹影摇红笺，残戏客莫笑生持傀儡丝拦岸压轴现身！",
		"enemies": [
			{
				"id": "boss_moxiaosheng",
				"name": "莫笑生",
				"short_name": "莫笑生",
				"team": "enemy",
				"role": "commander",
				"weapon": "blade",
				"pos": [4, 2],
				"facing": Vector2i(-1, 0),
				"hp": 36,
				"max_hp": 36,
				"shield": 2,
				"is_boss": true,
				"charging": true,
				"attack": {"label": "红笺傀丝", "effect": "heavy", "range": 1, "damage": 6},
				"arsenal": [
					{"id": "mo_red_cleave", "label": "赤面·怒目快刃", "effect": "push", "range": 1, "damage": 6, "cooldown": 2},
					{"id": "mo_ink_puppet", "label": "墨面·悬丝反绞", "effect": "flurry", "range": 1, "damage": 5, "followup_damage": 2, "cooldown": 2},
				],
			},
			{
				"id": "xihu_flute_scholar",
				"name": "红笺弦音卫",
				"short_name": "弦音卫",
				"team": "enemy",
				"pos": [5, 1],
				"facing": Vector2i(-1, 0),
				"hp": 20,
				"max_hp": 20,
				"charging": false,
				"attack": {"label": "隔竹寒弦", "effect": "pierce", "range": 2, "damage": 4},
			},
		],
		"story": {
			"chapter": "巴蜀十景 · 其十",
			"title": "薛涛竹汀红笺 · 锦江收官",
			"allow_skip": true,
			"beats": [
				{
					"kind": "narration",
					"speaker": "【旁白】",
					"npc_id": "moxiaosheng",
					"hero_expr": "neutral",
					"npc_expr": "happy",
					"npc_emote": "none",
					"text": "锦江夜雨敲打竹汀石案，案上铺满绯红薛涛诗笺。紫墨戏袍的莫笑生轻拈一张无字红笺，指尖绯丝若隐若现。",
				},
				{
					"speaker": "莫笑生",
					"npc_id": "moxiaosheng",
					"hero_expr": "serious",
					"npc_expr": "happy",
					"npc_emote": "sparkle",
					"text": "莫笑生低笑一声：「薛涛女史写了一辈子相思，到头来还不都是一张湿透的纸？江湖上那些忠义诺言，撕开看全是台上的假戏词！」",
				},
				{
					"speaker": "祝红缨",
					"npc_id": "hongying",
					"hero_expr": "serious",
					"npc_expr": "angry",
					"npc_emote": "exclaim",
					"text": "祝红缨拍案拔双刃直指汀头：「胡扯！真情假意轮不到你个藏头露尾的疯戏子评说！砚秋，借红笺疾步连环破开他假面！」",
				},
				{
					"speaker": "莫笑生",
					"npc_id": "moxiaosheng",
					"hero_expr": "serious",
					"npc_expr": "serious",
					"npc_emote": "sparkle",
					"text": "白瓷戏面翻出一抹冷冽赤红：「好啊，锦江夜雨作锣，且看两位能不能唱赢我这出压轴大戏！」",
				},
			],
			"choices": [
				{
					"label": "贴竹汀近身合击，连环破开莫笑生假面",
					"react_beats": [
						{
							"speaker": "祝红缨",
							"npc_id": "hongying",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "sparkle",
							"text": "双刃绯影卷起落笺，一齐直扑残戏客！",
						},
					],
				},
				{
					"label": "先清后排弦音卫，再与红缨合围拆招",
					"react_beats": [
						{
							"speaker": "莫笑生",
							"npc_id": "moxiaosheng",
							"hero_expr": "serious",
							"npc_expr": "happy",
							"npc_emote": "none",
							"text": "江风阵阵，红笺散落满汀，压轴一战正式开锣！",
						},
					],
				},
			],
		},
	},
]

const CHENGDU_MAIN_ACTS: Array[Dictionary] = [
	{
		"id": "cd_main_1",
		"order": 1,
		"title": "第一幕 · 初入锦官万里桥",
		"subtitle": "初下蜀山 · 护船试锋定川西",
		"place": "成都 · 南门万里桥",
		"story_scene_id": "story_arrive_chengdu",
		"flag": "ch1_chengdu_arrived",
		"battle_kind": "city_chengdu",
		"battle_label": "万里桥 · 护船试锋战",
		"summary": "初入西南第一都会锦官城，护住万里桥夜泊货舟并击退江畔暗桩。",
		"reward": "立稳成都五十四坊 · 声望 +25",
	},
	{
		"id": "cd_main_2",
		"order": 2,
		"title": "第二幕 · 烈火红缨双刃破阵",
		"subtitle": "锦里夜战 · 并肩携手破强敌",
		"place": "成都 · 锦里醉仙居",
		"story_scene_id": "story_ch2_hongying_duet_pre",
		"post_story_id": "story_ch2_hongying_duet_post",
		"ch2_stop_id": "ch2_chengdu_hongying_duet",
		"battle_kind": "ch2_stop",
		"battle_label": "锦里夜战 · 红缨合战",
		"summary": "助祝红缨撕破围攻醉仙居的鹰犬刀阵，初探赤卫玄铁令之秘。",
		"reward": "祝红缨并肩入队 · 红缨好感 +25",
	},
	{
		"id": "cd_main_3",
		"order": 3,
		"title": "第三幕 · 武侯古柏论刀试锋",
		"subtitle": "柏影石阶 · 领教西川刀主",
		"place": "成都 · 武侯祠古柏",
		"story_scene_id": "story_bashu_wuhou_shrine",
		"view_id": "wuhou_shrine",
		"battle_kind": "bashu_view",
		"battle_label": "武侯祠 · 西川论刀战",
		"summary": "于武侯祠参拜古柏之下正面迎战西川刀主陆沉舟，印证蜀山剑骨。",
		"reward": "巴蜀风物进度推进 · 剑术与定力长进",
	},
	{
		"id": "cd_main_4",
		"order": 4,
		"title": "第四幕 · 锦官试台主线决战",
		"subtitle": "巴蜀定鼎 · 正面荡清西川风波",
		"place": "成都 · 锦官城试场",
		"story_scene_id": "story_ch2_chengdu_pre",
		"post_story_id": "story_ch2_chengdu_post",
		"ch2_stop_id": "ch2_chengdu_arena",
		"battle_kind": "ch2_stop",
		"battle_label": "锦官试台 · 主线决战",
		"summary": "与同门诸侠会师锦官试台正面对决强敌，彻底平清西川棋局暗线。",
		"reward": "平定锦官城 · 声望 +60",
	},
	{
		"id": "cd_main_5",
		"order": 5,
		"title": "第五幕 · 蜀南赤卫烈火同归",
		"subtitle": "终章尾声 · 长明九灯护山河",
		"place": "成都 · 醉仙居密堂",
		"story_scene_id": "story_epilogue_hongying_redguard",
		"battle_kind": "story_only",
		"battle_label": "",
		"summary": "与祝红缨同点赤卫九灯，铭记古蜀边军忠义誓言并携手看遍蜀川烟霞。",
		"reward": "巴蜀主线圆满 · 获得称号「锦官定鼎客」",
	},
]

const CHENGDU_SIDE_QUESTS: Array[Dictionary] = [
	{
		"id": "side_cd_bridge",
		"category": "奇遇",
		"title": "万里桥夜话 · 断流名剑",
		"place": "万里桥畔",
		"companion": "余观涛",
		"companion_id": "guantao",
		"kind": "encounter",
		"enc_id": "city_story_cd_bridge",
		"scene_id": "city_chengdu_bridge",
		"flag": "city_story_cd_bridge_done",
		"summary": "同余观涛看透锦江三转水线，劈浪赢取前辈名剑「锦江断流剑」。",
	},
	{
		"id": "side_cd_brocade",
		"category": "奇遇",
		"title": "蜀锦古织坊 · 云织宝袍",
		"place": "锦官织坊",
		"companion": "沈听岚",
		"companion_id": "tinglan",
		"kind": "encounter",
		"enc_id": "city_story_cd_brocade",
		"scene_id": "city_chengdu_brocade",
		"flag": "city_story_cd_brocade_done",
		"summary": "与沈听岚以稳固内息助老绣师收梭，受赠名器「蜀锦云织袍」。",
	},
	{
		"id": "side_hongying_1",
		"category": "红颜",
		"title": "祝红缨 · 初识 · 痛饮狂歌",
		"place": "锦里醉仙居",
		"companion": "祝红缨",
		"companion_id": "hongying",
		"kind": "encounter",
		"enc_id": "heroine_hongying_1",
		"scene_id": "city_chengdu_bridge",
		"flag": "heroine_hongying_1_done",
		"summary": "醉仙居辣酒火锅结缘，看破她腰间青铜令背后的江湖敬畏。",
	},
	{
		"id": "side_hongying_2",
		"category": "红颜",
		"title": "祝红缨 · 渐知 · 烈火微寒",
		"place": "月夜断石桥",
		"companion": "祝红缨",
		"companion_id": "hongying",
		"kind": "encounter",
		"enc_id": "heroine_hongying_2",
		"scene_id": "city_chengdu_brocade",
		"flag": "heroine_hongying_2_done",
		"summary": "石桥银杏树下撞破她独裹重伤，受托信物「赤卫玄铁令」。",
	},
	{
		"id": "side_hongying_3",
		"category": "红颜",
		"title": "祝红缨 · 相恋 · 同生共死",
		"place": "银杏血战",
		"companion": "祝红缨",
		"companion_id": "hongying",
		"kind": "encounter",
		"enc_id": "heroine_hongying_3",
		"scene_id": "city_chengdu_bridge",
		"flag": "heroine_hongying_3_done",
		"summary": "漫天金杏叶中双剑双刀撕开重围，获赠定情名刃「双股斩风短刀」。",
	},
	{
		"id": "side_hongying_4",
		"category": "红颜",
		"title": "祝红缨 · 终局 · 烈火见真金",
		"place": "蜀南赤卫密堂",
		"companion": "祝红缨",
		"companion_id": "hongying",
		"kind": "encounter",
		"enc_id": "heroine_hongying_4",
		"scene_id": "city_chengdu_brocade",
		"flag": "heroine_hongying_4_done",
		"summary": "点亮醉仙居密室九盏铜灯，揭晓赤卫统领遗孤身世并许白首重约。",
	},
	{
		"id": "side_cd_forge",
		"category": "风物",
		"title": "风物志 · 锦城百炼试剑坊",
		"place": "南门铁坊",
		"companion": "陆沉舟",
		"companion_id": "lu_chenzhou",
		"kind": "story",
		"story_id": "story_city_chengdu_forge",
		"flag": "",
		"summary": "观摩蜀地铁铺炼火打铁之道，体悟西川重刀与蜀山青锋同源之理。",
	},
	{
		"id": "side_cd_storyteller",
		"category": "市井",
		"title": "市井奇谈 · 锦里说书夜话",
		"place": "锦里茶坊",
		"companion": "沈听岚",
		"companion_id": "tinglan",
		"kind": "story",
		"story_id": "story_city_chengdu_storyteller",
		"flag": "",
		"summary": "在锦官茶坊听老说书人拆解巴蜀江湖掌故，暗记几处城外古迹暗记。",
	},
	{
		"id": "side_ens_wanli",
		"category": "群像",
		"title": "群像剧 · 万里桥典鞘换酒",
		"place": "醉仙居雪夜",
		"companion": "同门群侠",
		"companion_id": "hongying",
		"kind": "story",
		"story_id": "story_ensemble_wanli_scabbard",
		"flag": "",
		"summary": "醉仙居老灶围炉夜话，典鞘换酒间同门各自吐露少年入蜀初心。",
	},
	{
		"id": "side_ens_qingcheng",
		"category": "群像",
		"title": "群像剧 · 青城残火夜",
		"place": "城西旧院",
		"companion": "同门群侠",
		"companion_id": "tinglan",
		"kind": "story",
		"story_id": "story_ensemble_qingcheng_embers",
		"flag": "",
		"summary": "雨夜翻看青城与蜀山往年卷宗，解开几桩尘封已久的巴蜀门派误会。",
	},
	{
		"id": "side_ens_jinjiang_herb",
		"category": "群像",
		"title": "群像剧 · 锦江采药夜谈",
		"place": "锦江百草滩",
		"companion": "同门群侠",
		"companion_id": "xiaotang",
		"kind": "story",
		"story_id": "story_ensemble_jinjiang_herb_night",
		"flag": "",
		"summary": "夜访锦江百草坪煎药守炉，众人分工采药备战，默契渐成。",
	},
	{
		"id": "side_sub_cd_ferry_lantern",
		"category": "市井",
		"title": "支线十二 · 合江夜渡（给晚船留盏灯）",
		"place": "合江亭渡口 · 石埠木桩",
		"companion": "裴清辞",
		"companion_id": "pei_qingci",
		"kind": "story",
		"story_id": "story_sub_cd_ferry_lantern",
		"flag": "sub_cd_ferry_lantern_done",
		"roam_flag": "ferry_light_closed",
		"summary": "偕裴清辞助白汶鱼与点灯人晁青核对路签，为合江末班渡船留好一盏风灯。",
	},
	{
		"id": "side_sub_cd_luo_cat",
		"category": "市井",
		"title": "支线十三 · 罗城檐影（橘猫巡街）",
		"place": "罗城首街 · 面摊屋檐",
		"companion": "唐小棠",
		"companion_id": "xiaotang",
		"kind": "story",
		"story_id": "story_sub_cd_luo_cat",
		"flag": "sub_cd_luo_cat_done",
		"summary": "偕唐小棠在罗城首街面摊与熟客闲坐片刻，看护粮橘猫如何熟门熟路巡街。",
	},
	{
		"id": "side_sub_cd_rain_page",
		"category": "市井",
		"title": "支线十四 · 青羊石阶（一页雨痕）",
		"place": "青羊宫外 · 廊檐抄书案",
		"companion": "顾云舟",
		"companion_id": "yunzhou",
		"kind": "story",
		"story_id": "story_sub_cd_rain_page",
		"flag": "sub_cd_rain_page_done",
		"roam_flag": "rain_page_closed",
		"summary": "偕顾云舟与大西门石工邵砾护住被雨打湿的修门记，保住青羊老匠工笔迹。",
	},
	{
		"id": "side_sub_cd_two_scales",
		"category": "市井",
		"title": "支线十五 · 大慈药市（秤上两枚星）",
		"place": "大慈寺街 · 竹秤药摊",
		"companion": "赤松子",
		"companion_id": "chisong_zi",
		"kind": "story",
		"story_id": "story_sub_cd_two_scales",
		"flag": "sub_cd_two_scales_done",
		"roam_flag": "scale_note_closed",
		"summary": "偕赤松子助竹秤匠夏松与木匠郑槐复核两枚秤星与药匣交接单。",
	},
	{
		"id": "side_sub_cd_brocade_sign",
		"category": "市井",
		"title": "支线十六 · 柳岸花机（一匹锦的落款）",
		"place": "锦官织坊 · 柳岸晒锦架",
		"companion": "花千络",
		"companion_id": "hua_qianluo",
		"kind": "story",
		"story_id": "story_sub_cd_brocade_sign",
		"flag": "sub_cd_brocade_sign_done",
		"roam_flag": "brocade_note_closed",
		"summary": "偕花千络与祝红缨帮学徒丁素弦核对柳岸船户孟潮收簿，补回织工红线落款。",
	},
]


static func all_views() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for item: Dictionary in BASHU_TEN_VIEWS:
		out.append(item.duplicate(true))
	return out


static func view_by_id(view_id: String) -> Dictionary:
	for item: Dictionary in BASHU_TEN_VIEWS:
		if str(item.get("id", "")) == view_id:
			return item.duplicate(true)
	return {}


static func view_for_story_scene(story_scene_id: String) -> Dictionary:
	for item: Dictionary in BASHU_TEN_VIEWS:
		if str(item.get("story_scene_id", "")) == story_scene_id:
			return item.duplicate(true)
	return {}


static func view_for_chengdu_scene(scene_id: String) -> Dictionary:
	if scene_id.is_empty():
		return {}
	for item: Dictionary in BASHU_TEN_VIEWS:
		if str(item.get("scene_id", "")) == scene_id:
			return item.duplicate(true)
		var aliases: Array = item.get("alias_scenes", []) as Array
		if scene_id in aliases:
			return item.duplicate(true)
	return {}


static func get_story_scene(story_scene_id: String, backdrop_override: String = "", _flags: Dictionary = {}) -> Dictionary:
	var item := view_for_story_scene(story_scene_id)
	if item.is_empty():
		return {}
	var story := (item.get("story", {}) as Dictionary).duplicate(true)
	var bd := backdrop_override.strip_edges()
	if bd.is_empty():
		var sid := str(item.get("stage_id", ""))
		var plate_map := {
			"stage_chengdu_brocade": "res://assets/art/battle_plates/plate_chengdu_brocade.webp",
			"stage_chengdu_wuhou": "res://assets/art/battle_plates/plate_chengdu_wuhou.webp",
			"stage_chengdu_caotang": "res://assets/art/battle_plates/plate_chengdu_caotang.webp",
			"stage_chengdu_qingyang": "res://assets/art/battle_plates/plate_chengdu_qingyang.webp",
			"stage_chengdu_xuetao": "res://assets/art/battle_plates/plate_chengdu_xuetao.webp",
		}
		var cand := str(plate_map.get(sid, ""))
		if not cand.is_empty() and ResourceLoader.exists(cand):
			bd = cand
		else:
			bd = FALLBACK_BACKDROP
	story["backdrop"] = bd
	story["finish_label"] = "★ 拔剑入阵 · %s ▶" % str(item.get("battle_title", item.get("name", "巴蜀试剑")))
	return story


static func terrain_mechanic_for_view(view_id: String) -> Dictionary:
	match view_id:
		"wanli_bridge":
			return {
				"id": "cd_wanli_fireboat",
				"title": "锦江火舟",
				"short_rule": "震退入江触发逼水+6伤 / 桥心+2首击",
				"color": "#ff9b6e",
				"cells": [Vector2i(2, 2), Vector2i(3, 2)],
				"edge_push_dmg": 6,
				"flat_atk_bonus": 2,
			}
		"brocade_guild":
			return {
				"id": "cd_brocade_ward",
				"title": "织锦护罡",
				"short_rule": "云锦阵眼格获护体并回气+12",
				"color": "#f6a6c4",
				"cells": [Vector2i(2, 1), Vector2i(3, 3)],
				"turn_ward": true,
				"turn_qi": 12,
			}
		"wuhou_shrine":
			return {
				"id": "cd_wuhou_eight",
				"title": "武侯八阵",
				"short_rule": "古柏八阵格攻击+25%、护体且破绽",
				"color": "#ffd25a",
				"cells": [Vector2i(2, 1), Vector2i(2, 3), Vector2i(3, 2)],
				"atk_bonus_pct": 0.25,
				"turn_ward": true,
				"inflict_flaw": true,
			}
		"dufu_caotang":
			return {
				"id": "cd_caotang_bamboo",
				"title": "草堂竹韵",
				"short_rule": "修竹棋眼格回血+3并回气+10",
				"color": "#86eba4",
				"cells": [Vector2i(1, 2), Vector2i(4, 2)],
				"turn_heal": 3,
				"turn_qi": 10,
			}
		"qingyang_palace":
			return {
				"id": "cd_qingyang_cauldron",
				"title": "道鼎清气",
				"short_rule": "道台八卦格回气+18且攻击+15%",
				"color": "#7ee8ff",
				"cells": [Vector2i(2, 2), Vector2i(3, 1)],
				"turn_qi": 18,
				"atk_bonus_pct": 0.15,
			}
		"huanhua_creek":
			return {
				"id": "cd_huanhua_mist",
				"title": "浣花湿石",
				"short_rule": "溪石泉眼格清异常、回血+3、震退+1",
				"color": "#6ff2c4",
				"cells": [Vector2i(1, 3), Vector2i(3, 1)],
				"turn_heal": 3,
				"cleanse": true,
				"wet_push_extra": 1,
			}
		"qin_terrace":
			return {
				"id": "cd_qin_echo",
				"title": "琴台弦音",
				"short_rule": "焦尾琴台格侧背袭+25%且移步+1",
				"color": "#9ed0ff",
				"cells": [Vector2i(2, 0), Vector2i(3, 4)],
				"flank_bonus_pct": 0.25,
				"move_bonus": 1,
			}
		"jiaozi_stall":
			return {
				"id": "cd_jiaozi_lantern",
				"title": "灯市巧步",
				"short_rule": "千灯长街格移步+1且侧背袭+20%",
				"color": "#ffbe68",
				"cells": [Vector2i(1, 1), Vector2i(4, 3)],
				"move_bonus": 1,
				"flank_bonus_pct": 0.20,
			}
		"zhaojue_temple":
			return {
				"id": "cd_zhaojue_zen",
				"title": "禅院明心",
				"short_rule": "古松钟台格全队+20%攻并护体",
				"color": "#6de8c8",
				"cells": [Vector2i(2, 2), Vector2i(3, 3)],
				"team_drum_atk_pct": 0.20,
				"turn_ward": true,
			}
		"xue_tao_river":
			return {
				"id": "cd_xuetao_paper",
				"title": "望江剑风",
				"short_rule": "诗汀江栏格攻击+20% / 逼水+5伤",
				"color": "#f4c266",
				"cells": [Vector2i(1, 2), Vector2i(4, 2)],
				"atk_bonus_pct": 0.20,
				"edge_push_dmg": 5,
			}
		_:
			return {
				"id": "cd_default_river",
				"title": "锦官江涛",
				"short_rule": "临江护栏震退逼水+5伤",
				"color": "#64d2ff",
				"cells": [Vector2i(2, 2), Vector2i(3, 2)],
				"edge_push_dmg": 5,
			}


static func obstacles_for_view(view_id: String) -> Array:
	match view_id:
		"wanli_bridge", "xue_tao_river":
			return [[2, 0], [3, 4]]
		"brocade_guild", "jiaozi_stall":
			return [[1, 4], [4, 0]]
		"wuhou_shrine", "qingyang_palace":
			return [[1, 0], [4, 4]]
		"dufu_caotang", "zhaojue_temple":
			return [[2, 4], [3, 0]]
		"huanhua_creek", "qin_terrace":
			return [[2, 1], [3, 3]]
		_:
			return [[2, 0], [3, 4]]


static func make_battle_board(chapter: Dictionary, view_id: String, state: Dictionary = {}, free_practice := true) -> CourtyardHumanRules:
	var item := view_by_id(view_id)
	if item.is_empty():
		return null
	var spec := {
		"board_id": "bashu_" + view_id,
		"stage_id": str(item.get("stage_id", "stage_chengdu_wanli")),
		"stage_name": str(item.get("name", "巴蜀风物")),
		"hour": str(item.get("hour", "申时")),
		"companion_id": str(item.get("companion_id", "hongying")),
		"companion_name": str(item.get("companion_name", "祝红缨")),
		"squad_id": "bashu_" + view_id,
		"title": str(item.get("battle_title", str(item.get("name", "")) + " · 巴蜀试剑")),
		"round_limit": 6 if str(item.get("tier", "")) == "boss_duel" else 5,
		"start_qi": 85,
		"hero_pos": [1, 2],
		"hero_hp": 40,
		"hero_max_hp": 40,
		"ally_pos": [1, 1],
		"ally_hp": 28,
		"ally_max_hp": 28,
		"obstacles": obstacles_for_view(view_id),
		"enemies": (item.get("enemies", []) as Array).duplicate(true),
		"open_log": str(item.get("open_log", "")),
	}
	var board := ShushanSandboxArenaDirector._build_configured_board(chapter, spec, state, free_practice)
	if board != null:
		board.set_meta("bashu_view_id", view_id)
		board.set_meta("scenic_stage_id", str(item.get("stage_id", "stage_chengdu_wanli")))
		board.set_meta("scenic_terrain_override", terrain_mechanic_for_view(view_id))
	return board


static func _web_kv_get(key: String) -> String:
	if not OS.has_feature("web"):
		return ""
	return str(JavaScriptBridge.eval("try{window.localStorage.getItem(%s)||'';}catch(e){'';}" % JSON.stringify(key), true))


static func _web_kv_set(key: String, raw: String) -> void:
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval("try{window.localStorage.setItem(%s,%s);}catch(e){}" % [JSON.stringify(key), JSON.stringify(raw)], true)


static func load_progress(path: String = PROGRESS_PATH) -> Dictionary:
	var data := {"stories": {}, "battles": {}, "grand_reward_claimed": false}
	var raw_txt := ""
	if FileAccess.file_exists(path):
		raw_txt = FileAccess.get_file_as_string(path)
	elif path == PROGRESS_PATH:
		raw_txt = _web_kv_get("shu_cd_views_v1")
	if not raw_txt.is_empty():
		var parsed: Variant = JSON.parse_string(raw_txt)
		if parsed is Dictionary:
			var p := parsed as Dictionary
			if p.get("stories") is Dictionary:
				data["stories"] = (p.get("stories") as Dictionary).duplicate(true)
			if p.get("battles") is Dictionary:
				data["battles"] = (p.get("battles") as Dictionary).duplicate(true)
			data["grand_reward_claimed"] = bool(p.get("grand_reward_claimed", false))
	return data


static func save_progress(data: Dictionary, path: String = PROGRESS_PATH) -> void:
	var raw_txt := JSON.stringify(data, "\t")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(raw_txt)
		f.close()
	if path == PROGRESS_PATH:
		_web_kv_set("shu_cd_views_v1", raw_txt)


static func record_story_done(view_id: String, path: String = PROGRESS_PATH) -> Dictionary:
	if view_by_id(view_id).is_empty():
		return {"first_time": false, "grand_unlocked": false, "summary": completion_summary(path)}
	var data := load_progress(path)
	var stories: Dictionary = data.get("stories", {})
	var first_time := not bool(stories.get(view_id, false))
	stories[view_id] = true
	data["stories"] = stories
	var prev_grand := bool(data.get("grand_reward_claimed", false))
	var summary := _summarize(data)
	var grand_unlocked := false
	if bool(summary.get("all_cleared", false)) and not prev_grand:
		data["grand_reward_claimed"] = true
		grand_unlocked = true
	save_progress(data, path)
	return {
		"first_time": first_time,
		"grand_unlocked": grand_unlocked,
		"summary": _summarize(data),
	}


static func record_battle_win(view_id: String, path: String = PROGRESS_PATH) -> Dictionary:
	if view_by_id(view_id).is_empty():
		return {"first_time": false, "grand_unlocked": false, "summary": completion_summary(path)}
	var data := load_progress(path)
	var battles: Dictionary = data.get("battles", {})
	var first_time := not bool(battles.get(view_id, false))
	battles[view_id] = true
	data["battles"] = battles
	var prev_grand := bool(data.get("grand_reward_claimed", false))
	var summary := _summarize(data)
	var grand_unlocked := false
	if bool(summary.get("all_cleared", false)) and not prev_grand:
		data["grand_reward_claimed"] = true
		grand_unlocked = true
	save_progress(data, path)
	return {
		"first_time": first_time,
		"grand_unlocked": grand_unlocked,
		"summary": _summarize(data),
	}


static func _summarize(data: Dictionary) -> Dictionary:
	var stories: Dictionary = data.get("stories", {}) as Dictionary
	var battles: Dictionary = data.get("battles", {}) as Dictionary
	var s_cnt := 0
	var b_cnt := 0
	var both_cnt := 0
	for item: Dictionary in BASHU_TEN_VIEWS:
		var vid := str(item.get("id", ""))
		var sd := bool(stories.get(vid, false))
		var bd := bool(battles.get(vid, false))
		if sd:
			s_cnt += 1
		if bd:
			b_cnt += 1
		if sd and bd:
			both_cnt += 1
	return {
		"stories_done": s_cnt,
		"battles_done": b_cnt,
		"both_done": both_cnt,
		"total": BASHU_TEN_VIEWS.size(),
		"all_cleared": s_cnt == BASHU_TEN_VIEWS.size() and b_cnt == BASHU_TEN_VIEWS.size(),
		"title": ALL_CLEARED_TITLE,
		"stories": stories,
		"battles": battles,
	}


static func completion_summary(path: String = PROGRESS_PATH) -> Dictionary:
	return _summarize(load_progress(path))


static func all_main_acts() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for act in CHENGDU_MAIN_ACTS:
		out.append(act.duplicate(true))
	return out


static func main_act_by_id(act_id: String) -> Dictionary:
	for act in CHENGDU_MAIN_ACTS:
		if str(act.get("id", "")) == act_id:
			return act.duplicate(true)
	return {}


static func all_side_quests() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for sq in CHENGDU_SIDE_QUESTS:
		out.append(sq.duplicate(true))
	return out


static func side_quest_by_id(sq_id: String) -> Dictionary:
	for sq in CHENGDU_SIDE_QUESTS:
		if str(sq.get("id", "")) == sq_id:
			return sq.duplicate(true)
	return {}


static func load_chengdu_quest_data(path: String = CHENGDU_QUEST_PATH) -> Dictionary:
	var data: Dictionary = {"main_stories": {}, "main_battles": {}, "side_done": {}, "main_reward_claimed": false}
	var raw_txt := ""
	if FileAccess.file_exists(path):
		raw_txt = FileAccess.get_file_as_string(path)
	elif path == CHENGDU_QUEST_PATH:
		raw_txt = _web_kv_get("shu_cd_quests_v1")
	if raw_txt.is_empty():
		return data
	var parsed: Variant = JSON.parse_string(raw_txt)
	if parsed is Dictionary:
		for k in ["main_stories", "main_battles", "side_done"]:
			if parsed.get(k) is Dictionary:
				data[k] = (parsed.get(k) as Dictionary).duplicate()
		data["main_reward_claimed"] = bool(parsed.get("main_reward_claimed", false))
	return data


static func save_chengdu_quest_data(data: Dictionary, path: String = CHENGDU_QUEST_PATH) -> void:
	var raw_txt := JSON.stringify(data, "\t")
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f != null:
		f.store_string(raw_txt)
		f.close()
	if path == CHENGDU_QUEST_PATH:
		_web_kv_set("shu_cd_quests_v1", raw_txt)


static func export_bundle(views_path: String = PROGRESS_PATH, quests_path: String = CHENGDU_QUEST_PATH) -> Dictionary:
	return {
		"views": load_progress(views_path),
		"quests": load_chengdu_quest_data(quests_path),
	}


static func import_bundle(bundle: Dictionary, views_path: String = PROGRESS_PATH, quests_path: String = CHENGDU_QUEST_PATH) -> void:
	var raw_v: Dictionary = bundle.get("views", {}) as Dictionary if bundle.get("views") is Dictionary else {}
	var v_clean := {
		"stories": (raw_v.get("stories", {}) as Dictionary).duplicate(true) if raw_v.get("stories") is Dictionary else {},
		"battles": (raw_v.get("battles", {}) as Dictionary).duplicate(true) if raw_v.get("battles") is Dictionary else {},
		"grand_reward_claimed": bool(raw_v.get("grand_reward_claimed", false)),
	}
	save_progress(v_clean, views_path)
	var raw_q: Dictionary = bundle.get("quests", {}) as Dictionary if bundle.get("quests") is Dictionary else {}
	var q_clean := {
		"main_stories": (raw_q.get("main_stories", {}) as Dictionary).duplicate(true) if raw_q.get("main_stories") is Dictionary else {},
		"main_battles": (raw_q.get("main_battles", {}) as Dictionary).duplicate(true) if raw_q.get("main_battles") is Dictionary else {},
		"side_done": (raw_q.get("side_done", {}) as Dictionary).duplicate(true) if raw_q.get("side_done") is Dictionary else {},
		"main_reward_claimed": bool(raw_q.get("main_reward_claimed", false)),
	}
	save_chengdu_quest_data(q_clean, quests_path)


static func reset_progress(views_path: String = PROGRESS_PATH, quests_path: String = CHENGDU_QUEST_PATH) -> void:
	import_bundle({}, views_path, quests_path)


static func record_main_act_story(act_id: String, path: String = CHENGDU_QUEST_PATH) -> Dictionary:
	var act := main_act_by_id(act_id)
	if act.is_empty():
		return load_chengdu_quest_data(path)
	var data := load_chengdu_quest_data(path)
	var stories: Dictionary = data.get("main_stories", {})
	stories[act_id] = true
	data["main_stories"] = stories
	save_chengdu_quest_data(data, path)
	return data


static func record_main_act_battle(act_id: String, path: String = CHENGDU_QUEST_PATH) -> Dictionary:
	var act := main_act_by_id(act_id)
	if act.is_empty():
		return load_chengdu_quest_data(path)
	var data := load_chengdu_quest_data(path)
	var battles: Dictionary = data.get("main_battles", {})
	battles[act_id] = true
	data["main_battles"] = battles
	save_chengdu_quest_data(data, path)
	return data


static func record_side_done(sq_id: String, path: String = CHENGDU_QUEST_PATH) -> Dictionary:
	var sq := side_quest_by_id(sq_id)
	if sq.is_empty():
		return load_chengdu_quest_data(path)
	var data := load_chengdu_quest_data(path)
	var done: Dictionary = data.get("side_done", {})
	done[sq_id] = true
	data["side_done"] = done
	save_chengdu_quest_data(data, path)
	return data


static func chengdu_quest_summary(
	state_flags: Dictionary = {},
	ch2_progress: Dictionary = {},
	viewed_theatre: Dictionary = {},
	city_battles_won: Dictionary = {},
	views_path: String = PROGRESS_PATH,
	quests_path: String = CHENGDU_QUEST_PATH
) -> Dictionary:
	var views_sum := completion_summary(views_path)
	var qdata := load_chengdu_quest_data(quests_path)
	var m_stories: Dictionary = qdata.get("main_stories", {})
	var m_battles: Dictionary = qdata.get("main_battles", {})
	var s_done: Dictionary = qdata.get("side_done", {})
	var ch2_cleared: Dictionary = ch2_progress.get("cleared_stops", {}) if ch2_progress.get("cleared_stops") is Dictionary else {}
	var bs_stories: Dictionary = views_sum.get("stories", {}) if views_sum.get("stories") is Dictionary else {}
	var bs_battles: Dictionary = views_sum.get("battles", {}) if views_sum.get("battles") is Dictionary else {}

	var main_states := {}
	var main_cleared := 0
	var next_main_act_id := ""
	for act in CHENGDU_MAIN_ACTS:
		var aid := str(act.get("id", ""))
		var story_id := str(act.get("story_scene_id", ""))
		var post_id := str(act.get("post_story_id", ""))
		var s_ok := bool(m_stories.get(aid, false)) or bool(viewed_theatre.get(story_id, false)) or (post_id != "" and bool(viewed_theatre.get(post_id, false)))
		var b_kind := str(act.get("battle_kind", "story_only"))
		var b_ok := bool(m_battles.get(aid, false))
		if b_kind == "city_chengdu":
			b_ok = b_ok or bool(state_flags.get("chengdu_escort_won", false)) or bool(city_battles_won.get("chengdu", false))
		elif b_kind == "ch2_stop":
			var stop_id := str(act.get("ch2_stop_id", ""))
			b_ok = b_ok or bool(ch2_cleared.get(stop_id, false))
		elif b_kind == "bashu_view":
			var vid := str(act.get("view_id", ""))
			b_ok = b_ok or bool(bs_battles.get(vid, false))
			s_ok = s_ok or bool(bs_stories.get(vid, false))
		elif b_kind == "story_only":
			b_ok = s_ok
		var fkey := str(act.get("flag", ""))
		if fkey != "" and bool(state_flags.get(fkey, false)) and not s_ok:
			s_ok = true
		var done := s_ok and b_ok
		if done:
			main_cleared += 1
		elif next_main_act_id == "":
			next_main_act_id = aid
		main_states[aid] = {
			"story_done": s_ok,
			"battle_done": b_ok,
			"done": done,
		}

	var side_states := {}
	var side_cleared := 0
	for sq in CHENGDU_SIDE_QUESTS:
		var sid := str(sq.get("id", ""))
		var ok := bool(s_done.get(sid, false))
		var fkey := str(sq.get("flag", ""))
		if fkey != "":
			ok = ok or bool(state_flags.get(fkey, false))
		var rkey := str(sq.get("roam_flag", ""))
		if rkey != "":
			ok = ok or bool(state_flags.get(rkey, false))
		var st_id := str(sq.get("story_id", ""))
		if st_id != "":
			ok = ok or bool(viewed_theatre.get(st_id, false))
		if ok:
			side_cleared += 1
		side_states[sid] = {"done": ok}

	var merged := views_sum.duplicate(true)
	merged["main_acts"] = main_states
	merged["main_cleared"] = main_cleared
	merged["main_total"] = CHENGDU_MAIN_ACTS.size()
	merged["next_main_act_id"] = next_main_act_id
	merged["side_quests"] = side_states
	merged["side_cleared"] = side_cleared
	merged["side_total"] = CHENGDU_SIDE_QUESTS.size()
	merged["all_chengdu_done"] = (main_cleared >= CHENGDU_MAIN_ACTS.size()) and (side_cleared >= CHENGDU_SIDE_QUESTS.size()) and bool(views_sum.get("all_cleared", false))
	return merged
