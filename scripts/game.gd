extends Node2D

const EnvironmentArt = preload("res://scripts/environment_art.gd")
const CharacterArt = preload("res://scripts/character_art.gd")
const UIArt = preload("res://scripts/ui_art.gd")
const CutsceneArt = preload("res://scripts/cutscene_art.gd")

const CUTSCENES := {
	"intro": [
		"Long ago, the Great Beacon blazed atop the Last Summit, and every valley below slept in its warmth.",
		"Then the First Keeper vanished, and the flame began to fail.",
		"One by one the beacons went dark: the Grove, the Archive, the Forge, the Marsh, and at last the Summit.",
        "But one small Keeper still carries a lantern, and a spark of the old light follows close behind."
	],
	"outro": [
		"The Great Beacon wakes, and its light climbs into the night sky.",
		"It races down the ridge, relighting every beacon the dark had taken.",
		"In the quiet Grove the first flame returns, and a new dawn begins.",
        "The valley will remember the Keeper who carried the light home."
	],
	"cleanse": ["","","",""]
}
const CUTSCENE_PANEL_TIME := 6.0
const CLEANSE_SOUNDS := [
	[[0.5,"groan"],[3.2,"groan"]],
	[[0.3,"tear"],[0.4,"scream"],[2.9,"tear"],[3.0,"scream"]],
	[[0.4,"strain"],[3.1,"strain"]],
	[[0.4,"sigh"],[2.6,"release"]]
]

const PLAYER_SPEED := 250.0
const MAX_LANTERN_ENERGY := 100.0
const MAX_LIVES := 3
const DASH_COST := 6.0
const DASH_SPEED := 640.0
const DASH_TIME := 0.2
const DASH_COOLDOWN := 1.1
const VENT_CYCLE := 3.0
# Boss fight tuning, one entry per Guardian phase (3 seals, 2 seals, 1 seal left).
const BOSS_ROAM_TIME := [3.2,4.2,4.6]
const BOSS_VOLLEY_GAP := [1.4,1.35,1.3]
const BOSS_CHARGE_TIME := [1.2,1.05,0.95]
const BOSS_PULSE_RADIUS := [150.0,170.0,190.0]
const BOSS_STUN_TIME := [2.8,2.4,2.1]
const BOSS_HOME := Vector2(640,330)
const BOSS_ANCHORS := [Vector2(640,330),Vector2(520,420),Vector2(760,420),Vector2(640,500),Vector2(500,260),Vector2(780,260)]
const EMBER_SPOTS := [Vector2(170,200),Vector2(1110,200),Vector2(170,590),Vector2(1110,590)]
const EMBER_INTERVAL := 6.0
const ERUPTION_WARNING := 1.0
const ERUPTION_RADIUS := 52.0
const POOL_TIME := 4.5
const POOL_WARNING := 0.8
const POOL_INTERVAL := 1.1
const POOL_RADIUS := 34.0
const DASH_BUTTON := Vector2(950,625)
const ATTACK_BUTTON := Vector2(980,505)
const ATTACK_TIME := 0.22
const COMBO_WINDOW := 0.4
const ATTACK_RANGE := 78.0
const ENEMY_HP := [2,3,4]
const ENEMY_DAMAGE := [10,15,20]
const HP_REFILL_ON_LIFE_LOST := 60.0
const ROOM_DOOR_Y := 392.0
const ROOM_START := Vector2(95,392)
const ROOM_SLIDE_TIME := 0.35
const ROOM_POTS := [Vector2(92,152),Vector2(92,632),Vector2(1188,152),Vector2(1188,632),Vector2(140,152),Vector2(1140,632)]
const ROOM_TORCHES := [240.0,520.0,760.0,1040.0]
const ROOM_TEMPLATES := [
	{"walls":[Rect2(380,220,60,60),Rect2(380,500,60,60),Rect2(840,220,60,60),Rect2(840,500,60,60)], "spawns":[Vector2(640,250),Vector2(640,540),Vector2(1000,392),Vector2(620,392)]},
	{"walls":[Rect2(520,105,50,190),Rect2(520,490,50,190),Rect2(820,300,50,185)], "spawns":[Vector2(380,250),Vector2(700,560),Vector2(1000,250),Vector2(1000,560)]},
	{"walls":[Rect2(560,300,160,40),Rect2(560,445,160,40),Rect2(300,160,40,140),Rect2(940,485,40,140)], "spawns":[Vector2(640,392),Vector2(450,560),Vector2(850,220),Vector2(1050,450)]},
	{"walls":[Rect2(300,105,45,330),Rect2(560,350,45,330),Rect2(820,105,45,330)], "spawns":[Vector2(440,560),Vector2(700,220),Vector2(960,560),Vector2(1100,250)]}
]
const WORLD_RECT := Rect2(40, 105, 1200, 575)
const SAVE_PATH := "user://lantern_keeper_save.cfg"
const LEVELS := [
	{"name":"THE QUIET GROVE", "subtitle":"The first flame has gone out.", "goal":"Find 3 motes, drop the crate on the plate to open the gate, then relight the beacon.", "player":Vector2(115,585), "beacon":Vector2(1090,170), "motes":[Vector2(340,520),Vector2(625,335),Vector2(950,530)], "walls":[Rect2(270,120,54,300),Rect2(485,390,260,48),Rect2(820,105,50,305),Rect2(870,330,150,30),Rect2(1110,330,130,30)], "hazards":[Vector2(525,560),Vector2(730,245),Vector2(990,420)], "color":Color("#163b45"), "accent":Color("#65d6b0"),
		"tier":0.0, "par":100.0, "crate_plate":true, "seals":[Vector2(620,590)], "gate":Rect2(1020,330,90,30), "crate":Vector2(590,540), "checkpoint":Vector2(620,490), "secret":Vector2(160,460), "speed_pu":Vector2(180,300), "shield_pu":Vector2(700,180), "movers":[], "vents":[], "mud":[], "boss":false},
	{"name":"THE SUNKEN ARCHIVE", "subtitle":"Old memories drift beneath the water.", "goal":"Gather 4 motes, put the crate on the square plate, wake the seal, then relight the beacon.", "player":Vector2(110,170), "beacon":Vector2(1100,570), "motes":[Vector2(330,170),Vector2(590,520),Vector2(850,180),Vector2(1050,360)], "walls":[Rect2(205,280,360,45),Rect2(660,120,48,300),Rect2(850,440,250,45),Rect2(1100,440,140,45),Rect2(850,485,40,60),Rect2(850,645,40,35)], "hazards":[Vector2(500,160),Vector2(780,565),Vector2(350,610),Vector2(1030,260)], "color":Color("#18334f"), "accent":Color("#71c9ee"),
		"tier":1.0, "par":110.0, "crate_plate":true, "seals":[Vector2(1080,390),Vector2(600,210)], "gate":Rect2(850,545,40,100), "crate":Vector2(920,320), "checkpoint":Vector2(600,390), "secret":Vector2(1130,300), "speed_pu":Vector2(1070,250), "shield_pu":Vector2(300,570),
		"movers":[{"center":Vector2(620,560),"amp":Vector2(145,0),"speed":1.25,"size":Vector2(48,48)}], "vents":[], "mud":[], "boss":false},
	{"name":"THE EMBER FORGE", "subtitle":"Old furnaces still breathe in the dark.", "goal":"Gather 4 motes, put the crate on the square plate and wake the seal. Watch the vents.", "player":Vector2(100,590), "beacon":Vector2(1110,170), "motes":[Vector2(330,300),Vector2(560,150),Vector2(330,610),Vector2(960,360)], "walls":[Rect2(230,105,45,300),Rect2(230,500,330,45),Rect2(640,230,45,330),Rect2(780,420,300,45),Rect2(880,105,45,200),Rect2(925,290,100,30),Rect2(1115,290,125,30)], "hazards":[Vector2(420,420),Vector2(590,600),Vector2(760,330),Vector2(990,540),Vector2(1150,420)], "color":Color("#3a2420"), "accent":Color("#ff9a5c"),
		"tier":1.4, "par":120.0, "crate_plate":true, "seals":[Vector2(480,200),Vector2(1000,560)], "gate":Rect2(1025,290,90,30), "crate":Vector2(740,600), "checkpoint":Vector2(700,610), "secret":Vector2(1180,600), "speed_pu":Vector2(150,300), "shield_pu":Vector2(540,400),
		"movers":[{"center":Vector2(455,340),"amp":Vector2(150,0),"speed":1.0,"size":Vector2(48,48)}],
		"vents":[{"pos":Vector2(430,610),"r":34.0,"offset":0.0},{"pos":Vector2(560,610),"r":34.0,"offset":1.5},{"pos":Vector2(880,530),"r":34.0,"offset":0.8},{"pos":Vector2(1000,620),"r":34.0,"offset":2.2},{"pos":Vector2(500,350),"r":30.0,"offset":1.0}],
		"mud":[], "boss":false},
	{"name":"THE WHISPERING MARSH", "subtitle":"Something old is breathing in the reeds.", "goal":"Collect 5 motes, put the crate on the square plate and wake 2 seals. Mud slows you down.", "player":Vector2(1130,590), "beacon":Vector2(140,170), "motes":[Vector2(320,420),Vector2(620,180),Vector2(820,330),Vector2(1140,380),Vector2(600,600)], "walls":[Rect2(340,105,45,185),Rect2(40,290,120,30),Rect2(260,290,125,30),Rect2(500,220,45,300),Rect2(700,105,45,200),Rect2(700,440,340,45),Rect2(930,230,45,140)], "hazards":[Vector2(800,560),Vector2(420,300),Vector2(620,400),Vector2(1000,330),Vector2(320,560),Vector2(860,180)], "color":Color("#2c3a2b"), "accent":Color("#c9e86b"),
		"tier":1.7, "par":140.0, "crate_plate":true, "seals":[Vector2(1150,200),Vector2(840,590),Vector2(400,200)], "gate":Rect2(160,290,100,30), "crate":Vector2(980,600), "checkpoint":Vector2(600,330), "secret":Vector2(1190,640), "speed_pu":Vector2(1100,500), "shield_pu":Vector2(620,500),
		"movers":[], "vents":[], "mud":[Rect2(560,540,260,110),Rect2(1060,250,150,150),Rect2(250,380,200,130)], "boss":false},
	{"name":"THE LAST SUMMIT", "subtitle":"Carry the light to the edge of the world.", "goal":"Put the crate on the square plate, wake the seal, gather 5 motes, then relight the beacon.", "player":Vector2(105,570), "beacon":Vector2(1110,160), "motes":[Vector2(300,560),Vector2(470,180),Vector2(690,500),Vector2(880,580),Vector2(1080,510)], "walls":[Rect2(220,340,250,45),Rect2(555,120,48,300),Rect2(730,380,250,45),Rect2(1000,250,48,160),Rect2(1048,250,192,30)], "hazards":[Vector2(430,600),Vector2(820,480),Vector2(1010,600),Vector2(330,220),Vector2(1170,610)], "color":Color("#302b52"), "accent":Color("#f6c96b"),
		"tier":2.0, "par":190.0, "crate_plate":true, "seals":[Vector2(650,600),Vector2(1150,330)], "gate":Rect2(603,400,127,30), "crate":Vector2(900,500), "checkpoint":Vector2(790,610), "secret":Vector2(150,300), "speed_pu":Vector2(480,610), "shield_pu":Vector2(300,200),
		"movers":[{"center":Vector2(330,455),"amp":Vector2(95,0),"speed":1.1,"size":Vector2(48,48)}],
		"vents":[{"pos":Vector2(400,500),"r":30.0,"offset":0.0},{"pos":Vector2(580,580),"r":32.0,"offset":1.2},{"pos":Vector2(760,520),"r":32.0,"offset":0.6},{"pos":Vector2(960,560),"r":32.0,"offset":1.8}],
		"mud":[], "boss":false},
	# Boss stage: an open arena with four pillars for cover. No motes, seals, gate or crate.
	{"name":"THE BEACON CROWN", "subtitle":"The last Keeper still stands watch.", "goal":"Dodge the pulse, strike while the Guardian is stunned, then relight the Great Beacon.", "player":Vector2(640,615), "beacon":Vector2(640,165), "motes":[], "walls":[Rect2(330,260,70,70),Rect2(880,260,70,70),Rect2(330,470,70,70),Rect2(880,470,70,70)], "hazards":[], "color":Color("#2a1d44"), "accent":Color("#d29bf0"),
		"tier":2.0, "par":200.0, "crate_plate":false, "seals":[], "gate":Rect2(), "speed_pu":Vector2(150,400), "shield_pu":Vector2(1130,400),
		"movers":[], "vents":[], "mud":[], "boss":true}
]
# ---------------------------------------------------------------- story
# Each scene is a list of [speaker, text] lines. Speakers are keys of CAST.
const CAST := {
	"keeper": {"name":"KEEPER", "color":Color("#9fe6c8")},
	"wick": {"name":"WICK", "color":Color("#a9e9f5")},
	"guardian": {"name":"THE GUARDIAN", "color":Color("#c78be8")},
	"narrator": {"name":"", "color":Color("#f4d98b")}
}
const STORY := {
	"r0_intro": [
		["narrator","Long ago, the Great Beacon lit every road in the valley. Then one night it shattered, and its light scattered across the land as tiny motes."],
		["narrator","Without the light, the shadows came. They drift through the world now, hungry for anything that still glows."],
		["wick","Psst! Down here! ...Okay, up here. I'm Wick, the last mote that still remembers how to talk."],
		["keeper","I'm the last Keeper's apprentice. Everyone else left when the lights went out."],
		["wick","Then you're exactly who we need. Gather the motes, wake the seals with E, and relight the beacon. Mind the shadow wisps!"]
	],
	"r0_outro": [
		["wick","Did you feel that? The beacon remembers you!"],
		["keeper","One flame back. It's so small, but it's warm."],
		["wick","Small is how every fire starts. Four more beacons stand between us and the Summit. Come on!"]
	],
	"r1_intro": [
		["narrator","The Sunken Archive. Every Keeper wrote their memories here, and the water has kept them afloat ever since."],
		["wick","Careful. The old guardians still drift through the halls, and the stone blocks slide on their own. Time your steps."],
		["keeper","Why keep guarding it? The Keepers are gone."],
		["wick","Maybe that's what they were made to do, even after everyone forgot."]
	],
	"r1_outro": [
		["keeper","These pages all describe the same night. The Great Beacon didn't just break. Somebody was inside when it did."],
		["wick","...Let's keep moving. The Forge is next."],
		["keeper","Wick, you went quiet."]
	],
	"r2_intro": [
		["narrator","The Ember Forge, where every Keeper's first lantern was made. The furnaces still breathe in the dark."],
		["wick","Vents flash orange before they erupt, so wait for the glow to fade. And press Shift to dash. It burns a little light, but nothing can touch you mid-dash."],
		["keeper","Noted. Don't stand in the fire."],
		["wick","Wise words from a Keeper."]
	],
	"r2_outro": [
		["keeper","My first lantern was forged right here. I remember the smell of warm iron."],
		["wick","Then you remember what the light is for. It was never about fighting the dark. It's about not being alone in it."]
	],
	"r3_intro": [
		["narrator","The Whispering Marsh. The reeds murmur in voices that sound almost familiar."],
		["wick","Don't listen. The mud will slow you down, so choose your path and keep your lantern bright."],
		["keeper","They're saying names. Keepers' names."],
		["wick","Echoes of the ones who never made it home. Keep walking."]
	],
	"r3_outro": [
		["wick","Keeper... I need to tell you something. I'm not just any mote."],
		["keeper","I know. You remember too much."],
		["wick","I was the last spark of the First Keeper's lantern. He sent me to find someone brave enough to relight the Beacon."],
		["keeper","The First Keeper? Where is he?"],
		["wick","At the Summit. Waiting. I'm sorry I didn't tell you sooner."]
	],
	"r4_intro": [
		["narrator","The Last Summit. Above the final ridge, the Great Beacon waits at the edge of the world."],
		["keeper","Wick, is he up there?"],
		["wick","At the very top. Light the Summit beacon first, and the way to him will open."]
	],
	"r4_outro": [
		["narrator","The Summit beacon wakes, and a stair of light climbs to the Beacon Crown."],
		["wick","Rest your lantern a moment. He has been guarding it alone for a very long time. Be gentle."]
	],
	"r5_intro": [
		["guardian","Turn back, little light. If the Beacon burns again, the dark will come to take it."],
		["keeper","The dark is already here. It has been since you stopped believing someone would come."],
		["guardian","...Then show me. Prove your flame can hold."],
		["wick","He pulses before he strikes! Get out of the ring, then press E while he's stunned. The pillars stop his bolts."]
	],
	"boss_low": [
		["guardian","Your light does not flicker. After all this time..."],
		["wick","He's remembering! One more!"]
	],
	"corrupted": [
		["guardian","No... stay back, little light. It has been dark in here for so long..."],
		["narrator","Starved of light, the shadow he held back all these years takes root in him."],
		["wick","That isn't him anymore! Don't step in the darkness he leaves behind. He's still in there, Keeper. Reach him!"]
	],
	"ending": [
		["guardian","I stood here so long I forgot why. Thank you, Keeper. Light it for all of us."],
		["narrator","The Great Beacon wakes. Light pours across the valley, down through the Marsh, the Forge and the Archive, all the way back to the quiet Grove."],
		["wick","Look at the sky. That's dawn."],
		["keeper","We did it. It's so bright."],
		["wick","It's yours now, Keeper. Keep it burning."]
	]
}

var level_index := 0
var player_pos := Vector2.ZERO
var beacon_pos := Vector2.ZERO
var motes: Array[Vector2] = []
var walls: Array[Rect2] = []
var hazards: Array[Vector2] = []
var collected := 0
var total_motes := 0
var lives := 3
var state := "menu"
var touch_vector := Vector2.ZERO
var joystick_touch := -1
var action_touch := -1
var action_mouse := false
var interact_requested := false
var hazard_phase := 0.0
var hazard_invulnerability := 0.0
var message := ""
var message_timer := 0.0
var level_time := 0.0
var total_time := 0.0
var run_score := 0
var last_score := 0
var sound_on := true
var music_on := true
var master_volume := 0.75
var unlocked_level := 0
var best_time := 0.0
var best_score := 0
var lantern_energy := MAX_LANTERN_ENERGY
var checkpoint_pos := Vector2.ZERO
var powerup_timer := 0.0
var shield_timer := 0.0
var speed_timer := 0.0
var powerups: Array[Dictionary] = []
var switch_pos := Vector2.ZERO
var switch_positions: Array[Vector2] = []
var switch_activated: Array[bool] = []
var gate_rect := Rect2()
var gate_open := false
var checkpoint_target := Vector2.ZERO
var checkpoint_reached := false
var secret_mote_pos := Vector2.ZERO
var secret_mote_found := false
var mover_pos: Array[Vector2] = []
var mover_phase := 0.0
var mud_zones: Array[Rect2] = []
var crate_plate := false
var is_boss := false
var dash_timer := 0.0
var dust_timer := 0.0
var dash_cooldown := 0.0
var dash_dir := Vector2.RIGHT
var last_move_dir := Vector2.RIGHT
var dash_requested := false
var run_active := false
var shake_time := 0.0
var shake_power := 0.0
var hit_flash := 0.0
var fade_alpha := 0.0
const WARP_TIME := 2.8
const WARP_HOLD := 1.9
var warp_t := 0.0
var warp_go := false
var warp_stars := 1
var warp_summary := ""
var floaters: Array = []
var rings: Array = []
var dlg_lines: Array = []
var dlg_index := 0
var dlg_chars := 0.0
var dlg_next_state := "playing"
var tut_page := 0
var coach_seen := {}
var cut_kind := "intro"
var cut_panel := 0
var cut_t := 0.0
var cut_chars := 0.0
var saved_level := 0
var saved_score := 0
var saved_time := 0.0
var saved_lives := 3
var saved_room := 0
var saved_energy := MAX_LANTERN_ENERGY
var saved_level_time := 0.0
var room_start_score := 0
var room_start_time := 0.0
var room_start_level_time := 0.0
var room_start_energy := MAX_LANTERN_ENERGY
var save_flash_t := 0.0
var level_start_score := 0
var level_start_time := 0.0
var level_start_lives := 3
var guardian_warning_timer := 0.0
var guardian_vulnerable_timer := 0.0
var guardian_attack_radius := 0.0
var crate_pos := Vector2.ZERO
var crate_active := false
var crate_held := false
var crate_hint_t := 0.0
var level_stars := 0
var font: Font
var mouse_pos := Vector2(-100,-100)
var last_cursor: int = -1
var buttons: Dictionary = {}
var music_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var save_config := ConfigFile.new()
var animation_time := 0.0
var player_moving := false
var particles: Array[Dictionary] = []
var ambient_phase := 0.0
var energy_empty_penalty_applied := false
var guardian_health := 0
var guardian_pos := Vector2.ZERO
var guardian_attack_cooldown := 0.0
var guardian_active := false
var guardian_phase := 0.0
var guardian_bolt_cd := 1.5
var guardian_pattern := 0
var bolts: Array = []
var boss_step := "roam"
var boss_anchor := 0
var eruptions: Array = []
var eruption_cd := 1.5
var embers: Array[Vector2] = []
var ember_cd := 3.0
var ember_next := 0
var boss_corrupted := false
var pools: Array = []
var pool_cd := POOL_INTERVAL
var cut_sound := 0
var voice_player: AudioStreamPlayer
var boss_player: AudioStreamPlayer
var music_kind := ""
var music_cache := {}
var boss_sfx_cache := {}
var hazard_hp: Array[int] = []
var hazard_alive: Array[bool] = []
var hazard_flash: Array[float] = []
var hazard_kb: Array[Vector2] = []
var hazard_stun: Array[float] = []
var attack_requested := false
var attack_queued := false
var attack_timer := 0.0
var combo_timer := 0.0
var attack_combo := 0
var attack_dir := Vector2.RIGHT
var hitstop := 0.0
var room_index := 0
var room_count := 1
var room_cleared := false
var room_data: Dictionary = {}
var room_slide := 0.0
var room_banner_t := 0.0
var pots: Array[Vector2] = []
var player_kb := Vector2.ZERO
var orbs: Array[Dictionary] = []

func _ready() -> void:
	font = UIArt.font()
	_load_save()
	_create_audio()
	_make_buttons()
	_apply_display_settings()
	_play_level_music(0)
	get_viewport().size_changed.connect(_on_viewport_resized)

func _on_viewport_resized() -> void:
	queue_redraw()

func _make_buttons() -> void:
	buttons = {
		"start":Rect2(490,304,300,54), "levels":Rect2(490,366,300,54), "tutorial":Rect2(490,428,300,54), "settings":Rect2(490,490,300,54), "menu_credits":Rect2(490,552,300,54), "cont":Rect2(490,292,300,48),
		"credits":Rect2(490,552,300,54),
		"tut_0":Rect2(204,146,168,38), "tut_1":Rect2(380,146,168,38), "tut_2":Rect2(556,146,168,38), "tut_3":Rect2(732,146,168,38), "tut_4":Rect2(908,146,168,38),
		"back":Rect2(490,590,300,48), "settings_back":Rect2(490,555,300,48), "next":Rect2(490,420,300,54), "retry":Rect2(490,420,300,54), "story_continue":Rect2(490,485,300,54),
		"resume":Rect2(490,350,300,54), "restart":Rect2(490,416,300,54), "main_menu":Rect2(490,490,300,54),
		"sound":Rect2(1138,14,122,40), "pause":Rect2(1018,14,112,40),
		"music_minus":Rect2(450,284,52,48), "music_plus":Rect2(778,284,52,48),
		"sfx_toggle":Rect2(450,365,380,48), "music_toggle":Rect2(450,425,380,48),
		"fullscreen":Rect2(450,485,380,48), "skip_dialogue":Rect2(1056,508,100,32)
	}
	for i in range(LEVELS.size()):
		buttons["level_%d" % i] = Rect2(60.0 + float(i) * 196.0,255,180,250)

func _layout_menu() -> void:
	var keys: Array = ["cont","start","levels","tutorial","settings","menu_credits"] if run_active else ["start","levels","tutorial","settings","menu_credits"]
	var h := 48.0 if run_active else 54.0
	var y0 := 292.0 if run_active else 304.0
	for i in range(keys.size()):
		buttons[keys[i]] = Rect2(490,y0 + float(i) * (h + 8.0),300,h)

# Persistent progress and settings ------------------------------------------------
func _load_save() -> void:
	var err := save_config.load(SAVE_PATH)
	if err != OK:
		unlocked_level = 0
		best_time = 0.0
		best_score = 0
		return
	unlocked_level = clampi(int(save_config.get_value("progress","unlocked_level",0)),0,LEVELS.size()-1)
	best_time = float(save_config.get_value("progress","best_time",0.0))
	best_score = int(save_config.get_value("progress","best_score",0))
	run_active = bool(save_config.get_value("run","active",false))
	saved_level = clampi(int(save_config.get_value("run","level",0)),0,LEVELS.size()-1)
	saved_score = int(save_config.get_value("run","score",0))
	saved_time = float(save_config.get_value("run","time",0.0))
	saved_lives = clampi(int(save_config.get_value("run","lives",MAX_LIVES)),1,MAX_LIVES)
	saved_room = maxi(0,int(save_config.get_value("run","room",0)))
	saved_energy = clampf(float(save_config.get_value("run","energy",MAX_LANTERN_ENERGY)),0.0,MAX_LANTERN_ENERGY)
	saved_level_time = maxf(0.0,float(save_config.get_value("run","level_time",0.0)))
	master_volume = clampf(float(save_config.get_value("settings","volume",0.75)),0.0,1.0)
	sound_on = bool(save_config.get_value("settings","sound_on",true))
	music_on = bool(save_config.get_value("settings","music_on",true))

func _save_game() -> void:
	save_config.set_value("progress","unlocked_level",unlocked_level)
	save_config.set_value("progress","best_time",best_time)
	save_config.set_value("progress","best_score",best_score)
	save_config.set_value("run","active",run_active)
	save_config.set_value("run","level",saved_level)
	save_config.set_value("run","score",saved_score)
	save_config.set_value("run","time",saved_time)
	save_config.set_value("run","lives",saved_lives)
	save_config.set_value("run","room",saved_room)
	save_config.set_value("run","energy",saved_energy)
	save_config.set_value("run","level_time",saved_level_time)
	save_config.set_value("settings","volume",master_volume)
	save_config.set_value("settings","sound_on",sound_on)
	save_config.set_value("settings","music_on",music_on)
	var err := save_config.save(SAVE_PATH)
	if err != OK:
		push_warning("Could not save Lantern Keeper progress: %s" % error_string(err))

# Procedurally generated original audio: no external asset files are required.
func _create_audio() -> void:
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	add_child(music_player)
	sfx_player = AudioStreamPlayer.new()
	sfx_player.bus = "Master"
	add_child(sfx_player)
	voice_player = AudioStreamPlayer.new()
	voice_player.bus = "Master"
	add_child(voice_player)
	boss_player = AudioStreamPlayer.new()
	boss_player.bus = "Master"
	add_child(boss_player)

func _make_tone(frequency: float, duration: float, volume: float = 0.18, wave: int = 0) -> AudioStreamWAV:
	var rate := 22050
	var count := int(rate * duration)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in range(count):
		var t := float(i) / float(rate)
		var envelope := minf(1.0, t * 35.0) * minf(1.0, (duration - t) * 12.0)
		var sample := sin(TAU * frequency * t)
		if wave == 1:
			sample = sin(TAU * frequency * t) * 0.65 + sin(TAU * frequency * 2.01 * t) * 0.25 + sin(TAU * frequency * 0.5 * t) * 0.1
		var value := int(clampf(sample * volume * envelope, -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, value)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = bytes
	return stream

func _make_music() -> AudioStreamWAV:
	var rate := 11025
	var count := rate * 16
	var mix := PackedFloat32Array()
	mix.resize(count)
	var chords := [[220.0,261.63,329.63],[174.61,220.0,261.63],[261.63,329.63,392.0],[196.0,246.94,293.66]]
	var pattern := [0,1,2,1,0,2,1,2]
	for c in range(chords.size()):
		for note in chords[c]:
			_add_note(mix,rate,c * rate * 4,5.0,float(note),0.10,false)
		for k in range(pattern.size()):
			_add_note(mix,rate,c * rate * 4 + k * rate / 2,1.4,float(chords[c][pattern[k]]) * 2.0,0.16,true)
	var stream := _mix_to_stream(mix,rate)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = count
	return stream

func _add_note(mix: PackedFloat32Array,rate: int,start: int,duration: float,frequency: float,volume: float,pluck: bool) -> void:
	var total := mix.size()
	var length := int(duration * rate)
	var step := TAU * frequency / float(rate)
	for i in range(length):
		var left := 1.0 - float(i) / float(length)
		var envelope := minf(1.0,float(i) / 60.0) * left * left * left if pluck else sin(PI * left)
		mix[(start + i) % total] += sin(step * float(i)) * envelope * volume

func _mix_to_stream(mix: PackedFloat32Array,rate: int) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(mix.size() * 2)
	for i in range(mix.size()):
		bytes.encode_s16(i * 2,int(clampf(mix[i],-1.0,1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = rate
	stream.stereo = false
	stream.data = bytes
	return stream

func _make_cry(pitch_from: float,pitch_to: float,duration: float,rough: float) -> AudioStreamWAV:
	var rate := 11025
	var count := int(duration * rate)
	var mix := PackedFloat32Array()
	mix.resize(count)
	var weights := PackedFloat32Array()
	for h in range(1,11):
		var f := (pitch_from + pitch_to) * 0.5 * float(h)
		weights.append(exp(-pow((f - 650.0) / 260.0,2.0)) + 0.6 * exp(-pow((f - 1100.0) / 260.0,2.0)) + 0.25 / float(h))
	var phase := 0.0
	var breath := 0.0
	for i in range(count):
		var x := float(i) / float(count)
		var time := float(i) / float(rate)
		var pitch := lerpf(pitch_from,pitch_to,x) * (1.0 + 0.035 * sin(TAU * 5.5 * time) + 0.015 * rough * sin(TAU * 7.0 * time))
		phase += TAU * pitch / float(rate)
		var sample := 0.0
		for h in range(weights.size()):
			sample += sin(phase * float(h + 1)) * weights[h]
		breath = lerpf(breath,randf_range(-1.0,1.0),0.35)
		var envelope := minf(1.0,x * 8.0) * pow(1.0 - x,0.8)
		var tremble := 1.0 - rough * 0.15 * (0.5 + 0.5 * sin(TAU * 4.0 * time))
		mix[i] = (sample * 0.16 * tremble + breath * (0.05 + rough * 0.1)) * envelope
	return _mix_to_stream(mix,rate)

func _make_roar(pitch_from: float,pitch_to: float,duration: float,grit: float) -> AudioStreamWAV:
	var rate := 11025
	var count := int(duration * rate)
	var mix := PackedFloat32Array()
	mix.resize(count)
	var phase := 0.0
	var lp := 0.0
	var noise := 0.0
	for i in range(count):
		var x := float(i) / float(count)
		var time := float(i) / float(rate)
		var pitch := lerpf(pitch_from,pitch_to,x) * (1.0 + 0.02 * sin(TAU * 3.0 * time))
		phase += pitch / float(rate)
		var saw := 2.0 * fposmod(phase,1.0) - 1.0
		var sub := sin(TAU * phase * 0.5)
		noise = lerpf(noise,randf_range(-1.0,1.0),0.25)
		lp = lerpf(lp,saw * 0.6 + sub * 0.5 + noise * grit,0.18)
		var envelope := minf(1.0,x * 5.0) * pow(1.0 - x,1.1)
		mix[i] = tanh(lp * 2.2) * envelope * 0.45
	return _mix_to_stream(mix,rate)

func _make_tear() -> AudioStreamWAV:
	var rate := 11025
	var mix := PackedFloat32Array()
	mix.resize(rate)
	var noise := 0.0
	for i in range(rate):
		var x := float(i) / float(rate)
		noise = lerpf(noise,randf_range(-1.0,1.0),0.6 - 0.45 * x)
		var crackle := 0.5 + 0.5 * sin(TAU * 31.0 * x * (1.0 - 0.5 * x))
		mix[i] = noise * crackle * minf(1.0,x * 30.0) * pow(1.0 - x,2.0) * 0.7
	return _mix_to_stream(mix,rate)

func _make_release() -> AudioStreamWAV:
	var rate := 11025
	var mix := PackedFloat32Array()
	mix.resize(rate * 4)
	var notes := [261.63,392.0,523.25,659.25,783.99]
	for k in range(notes.size()):
		_add_note(mix,rate,k * rate / 4,2.8,float(notes[k]),0.14,true)
	return _mix_to_stream(mix,rate)

func _play_cry(kind: String) -> void:
	if not sound_on:
		return
	var player := voice_player
	match kind:
		"groan": player.stream = _make_roar(95.0,60.0,2.2,0.35)
		"scream": player.stream = _make_roar(210.0,70.0,2.4,0.6)
		"strain": player.stream = _make_roar(80.0,110.0,2.5,0.5)
		"sigh": player.stream = _make_cry(145.0,84.0,2.2,0.1)
		"tear":
			player = sfx_player
			player.stream = _make_tear()
		"release":
			player = sfx_player
			player.stream = _make_release()
	player.volume_db = linear_to_db(maxf(0.001,master_volume))
	player.play()

func _update_cleanse_sounds() -> void:
	var cues: Array = CLEANSE_SOUNDS[cut_panel]
	while cut_sound < cues.size() and cut_t >= float(cues[cut_sound][0]):
		_play_cry(String(cues[cut_sound][1]))
		cut_sound += 1

func _play_sfx(kind: String) -> void:
	if not sound_on:
		return
	var freq := 620.0
	var dur := 0.12
	var vol := 0.2
	match kind:
		"collect":
			freq = 880.0; dur = 0.16; vol = 0.22
		"damage":
			freq = 145.0; dur = 0.32; vol = 0.25
		"beacon":
			freq = 520.0; dur = 0.65; vol = 0.24
		"click":
			freq = 420.0; dur = 0.07; vol = 0.12
		"victory":
			freq = 740.0; dur = 0.9; vol = 0.22
		"dash":
			freq = 980.0; dur = 0.1; vol = 0.14
		"swing":
			freq = 1250.0; dur = 0.06; vol = 0.1
		"enemy_hit":
			freq = 330.0; dur = 0.09; vol = 0.2
		"enemy_die":
			freq = 200.0; dur = 0.28; vol = 0.22
	sfx_player.stream = _make_tone(freq,dur,vol,1)
	sfx_player.volume_db = linear_to_db(maxf(0.001,master_volume))
	sfx_player.play()

func _play_level_music(index: int) -> void:
	if not is_instance_valid(music_player):
		return
	var roots := [110.0, 130.81, 87.31, 103.83, 98.0, 73.42]
	music_player.stop()
	var boss_level := bool(LEVELS[clampi(index,0,LEVELS.size() - 1)]["boss"])
	_set_music_track("boss" if boss_level else "normal")
	music_player.pitch_scale = 1.0 if boss_level else float(roots[clampi(index,0,roots.size()-1)]) / 110.0
	music_player.volume_db = linear_to_db(maxf(0.001,master_volume * 0.5))
	music_player.stream_paused = not music_on
	if music_on:
		music_player.play()

func _set_music_track(kind: String) -> void:
	if music_kind == kind and music_player.stream != null:
		return
	if not music_cache.has(kind):
		match kind:
			"boss": music_cache[kind] = _make_boss_music(0.5,false)
			"boss2": music_cache[kind] = _make_boss_music(0.4,true)
			_: music_cache[kind] = _make_music()
	music_kind = kind
	music_player.stream = music_cache[kind]

# Boss theme: a driving 16-second loop (kick, bass, hats, minor arpeggio, drone).
# "corrupted" is faster, lower and adds a tritone drone so the last phase feels different.
func _make_boss_music(beat: float,corrupted: bool) -> AudioStreamWAV:
	var rate := 11025
	var count := rate * 16
	var mix := PackedFloat32Array()
	mix.resize(count)
	var roots := [55.0,58.27,55.0,41.2]
	var colors := [[1.0,1.189,1.498,1.782],[1.0,1.189,1.498,1.682],[1.0,1.189,1.498,1.782],[1.0,1.26,1.498,1.587]]
	var beats := int(round(16.0 / beat))
	var per_bar := beats / 4
	for b in range(beats):
		var bar := mini(b / per_bar,3)
		var root: float = roots[bar]
		var at := int(float(b) * beat * float(rate))
		var step := int(beat * float(rate))
		_add_kick(mix,rate,at,0.55 if b % 4 == 0 else 0.4)
		_add_note(mix,rate,at,beat * 0.9,root * 2.0,0.20,true)
		_add_hat(mix,rate,at + step / 2,0.05)
		if b % 4 == 2 or corrupted:
			_add_hat(mix,rate,at,0.03)
		for h in range(2):
			var pick := (b * 2 + h + (bar if corrupted else 0)) % 4
			_add_note(mix,rate,at + h * step / 2,beat * 0.8,root * 4.0 * float(colors[bar][pick]),0.075,true)
	for bar in range(4):
		var root: float = roots[bar]
		_add_note(mix,rate,bar * rate * 4,5.0,root * 2.0,0.08,false)
		if corrupted:
			_add_note(mix,rate,bar * rate * 4,5.0,root * 2.0 * 1.414,0.05,false)
	var stream := _mix_to_stream(mix,rate)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = count
	return stream

func _add_kick(mix: PackedFloat32Array,rate: int,start: int,volume: float) -> void:
	var total := mix.size()
	var length := int(0.22 * float(rate))
	var phase := 0.0
	for i in range(length):
		var x := float(i) / float(length)
		phase += TAU * lerpf(120.0,42.0,minf(1.0,x * 3.0)) / float(rate)
		mix[(start + i) % total] += sin(phase) * pow(1.0 - x,2.0) * volume

func _add_hat(mix: PackedFloat32Array,rate: int,start: int,volume: float) -> void:
	var total := mix.size()
	var length := int(0.05 * float(rate))
	var last := 0.0
	for i in range(length):
		var n := randf_range(-1.0,1.0)
		mix[(start + i) % total] += (n - last) * pow(1.0 - float(i) / float(length),2.0) * volume
		last = n

# Boss-only effects: charge whine, pulse boom, shadow volley, strike crash, corruption rumble.
func _make_boss_sfx(kind: String) -> AudioStreamWAV:
	var rate := 11025
	var dur := 0.6
	match kind:
		"charge": dur = 1.2
		"pulse": dur = 0.9
		"volley": dur = 0.35
		"hit": dur = 0.7
		"rumble": dur = 2.2
		"death": dur = 1.4
	var count := int(dur * float(rate))
	var mix := PackedFloat32Array()
	mix.resize(count)
	var phase := 0.0
	var noise := 0.0
	for i in range(count):
		var x := float(i) / float(count)
		var time := float(i) / float(rate)
		var s := 0.0
		match kind:
			"charge":
				phase += TAU * lerpf(110.0,520.0,x * x) / float(rate)
				s = (sin(phase) + 0.5 * sin(phase * 2.0)) * (0.55 + 0.45 * sin(TAU * (6.0 + 14.0 * x) * time)) * minf(1.0,x * 6.0) * 0.30
			"pulse":
				phase += TAU * lerpf(90.0,28.0,minf(1.0,x * 2.5)) / float(rate)
				noise = lerpf(noise,randf_range(-1.0,1.0),0.4)
				s = (sin(phase) * 0.8 + noise * 0.35 * pow(1.0 - x,3.0)) * pow(1.0 - x,1.6) * 0.75
			"volley":
				phase += TAU * lerpf(980.0,180.0,x) / float(rate)
				s = (sin(phase) + 0.4 * sign(sin(phase * 0.5))) * pow(1.0 - x,1.5) * 0.28
			"hit":
				noise = lerpf(noise,randf_range(-1.0,1.0),0.7)
				s = noise * pow(1.0 - x,6.0) * 0.5
				for f in [660.0,990.0,1320.0,1760.0]:
					s += sin(TAU * f * time) * pow(1.0 - x,2.2) * 0.12
			"rumble":
				phase += TAU * lerpf(70.0,34.0,x) / float(rate)
				noise = lerpf(noise,randf_range(-1.0,1.0),0.15)
				s = (sin(phase) * 0.6 + noise * 0.5 * (0.5 + 0.5 * sin(TAU * 9.0 * time))) * minf(1.0,x * 10.0) * pow(1.0 - x,0.7) * 0.6
			"death":
				phase += TAU * lerpf(520.0,55.0,sqrt(x)) / float(rate)
				noise = lerpf(noise,randf_range(-1.0,1.0),0.5)
				s = (sin(phase) * 0.6 + sin(phase * 1.5) * 0.3 + noise * 0.4 * pow(1.0 - x,4.0)) * pow(1.0 - x,1.2) * 0.6
		mix[i] = s
	return _mix_to_stream(mix,rate)

func _play_boss_sfx(kind: String) -> void:
	if not sound_on or not is_instance_valid(boss_player):
		return
	if not boss_sfx_cache.has(kind):
		boss_sfx_cache[kind] = _make_boss_sfx(kind)
	boss_player.stream = boss_sfx_cache[kind]
	boss_player.volume_db = linear_to_db(maxf(0.001,master_volume))
	boss_player.play()

func _apply_audio_settings() -> void:
	if is_instance_valid(music_player):
		music_player.volume_db = linear_to_db(maxf(0.001,master_volume * 0.5))
		music_player.stream_paused = not music_on
		if music_on and not music_player.playing:
			music_player.play()
		elif not music_on:
			music_player.stop()
	if is_instance_valid(sfx_player):
		sfx_player.volume_db = linear_to_db(maxf(0.001,master_volume))

func _apply_display_settings() -> void:
	# On desktop, open a large 16:9 window (about 88% of the screen). The 1280x720 canvas scales up with it.
	if OS.has_feature("pc") and not OS.has_feature("editor_hint") and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
		var usable := DisplayServer.screen_get_usable_rect()
		var w := minf(float(usable.size.x) * 0.88,float(usable.size.y) * 0.88 * 16.0 / 9.0)
		var size := Vector2i(int(w),int(w * 9.0 / 16.0))
		DisplayServer.window_set_size(size)
		DisplayServer.window_set_position(usable.position + (usable.size - size) / 2)

func _toggle_fullscreen() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		_apply_display_settings()
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

# Game flow -----------------------------------------------------------------------
func _start_game(index: int = 0) -> void:
	lives = 3
	total_time = 0.0
	run_score = 0
	if index == 0:
		coach_seen.clear()
	_load_level(index)
	_begin_dialogue("r%d_intro" % level_index,"playing")

func _load_level(index: int,start_room: int = 0,start_time: float = 0.0,start_energy: float = MAX_LANTERN_ENERGY) -> void:
	level_index = clampi(index,0,LEVELS.size()-1)
	room_count = _room_count_for(level_index)
	room_index = clampi(start_room,0,room_count - 1)
	room_cleared = false
	room_slide = 0.0
	room_data = _build_room(level_index,room_index)
	_apply_room_layout()
	level_time = start_time
	lantern_energy = clampf(start_energy,1.0,MAX_LANTERN_ENERGY)
	shield_timer = 0.0
	speed_timer = 0.0
	room_banner_t = 2.2 if room_count > 1 else 0.0
	level_start_score = run_score
	level_start_time = total_time
	level_start_lives = lives
	_snapshot_room()
	_play_level_music(level_index)

func _room_count_for(index: int) -> int:
	if bool(LEVELS[index]["boss"]):
		return 1
	return 2 if index == 0 else 3

func _build_room(index: int,room: int) -> Dictionary:
	var base: Dictionary = LEVELS[index]
	if room >= room_count - 1:
		return base
	var t: Dictionary = ROOM_TEMPLATES[(index * 2 + room) % ROOM_TEMPLATES.size()]
	var all_spawns: Array = t["spawns"]
	var spawns := []
	for k in range(mini(all_spawns.size(),2 + int(float(base["tier"])))):
		spawns.append(all_spawns[k])
	var d := base.duplicate()
	d["player"] = ROOM_START
	d["beacon"] = Vector2(-500,-500)
	d["motes"] = []
	d["walls"] = t["walls"]
	d["hazards"] = spawns
	d["crate_plate"] = false
	d["seals"] = []
	d["gate"] = Rect2()
	d.erase("crate")
	d.erase("checkpoint")
	d.erase("secret")
	d["speed_pu"] = Vector2(-500,-500)
	d["shield_pu"] = Vector2(-500,-500)
	d["movers"] = []
	d["vents"] = []
	d["mud"] = []
	d["boss"] = false
	d["pots"] = ROOM_POTS
	d["goal"] = "Room %d of %d - defeat every shadow to unlock the door." % [room + 1,room_count]
	return d

func _enter_room(next: int) -> void:
	var keep_energy := lantern_energy
	var keep_time := level_time
	var keep_shield := shield_timer
	var keep_speed := speed_timer
	room_index = next
	room_cleared = false
	room_data = _build_room(level_index,next)
	_apply_room_layout()
	lantern_energy = keep_energy
	level_time = keep_time
	shield_timer = keep_shield
	speed_timer = keep_speed
	_snapshot_room()
	fade_alpha = 0.35
	room_slide = 1280.0
	hitstop = ROOM_SLIDE_TIME
	room_banner_t = 2.2
	for h in hazards:
		_spawn_ring(h,Color("#c9b6ff"),60.0,0.6)
		_spawn_burst(h,Color("#8a6fbd"),12)
	if room_index >= room_count - 1:
		_say(String(room_data["goal"]),3.0)
	else:
		_say("The doors seal behind you. Defeat every shadow!",2.4)

func _update_room() -> void:
	if room_index >= room_count - 1:
		return
	if not room_cleared:
		if not hazard_alive.has(true):
			room_cleared = true
			_say("Room cleared! The door is open.",2.0)
			_spawn_ring(Vector2(1228,ROOM_DOOR_Y),LEVELS[level_index]["accent"],120.0,0.8)
			_play_sfx("beacon")
	elif player_pos.x > 1188.0 and absf(player_pos.y - ROOM_DOOR_Y) < 46.0:
		_enter_room(room_index + 1)

func _apply_room_layout() -> void:
	var data: Dictionary = room_data
	player_pos = data["player"]
	pots.clear()
	for pot in data.get("pots",[]):
		pots.append(pot)
	orbs.clear()
	beacon_pos = data["beacon"]
	motes.clear()
	for value in data["motes"]:
		motes.append(value)
	walls.clear()
	for value in data["walls"]:
		walls.append(value)
	hazards.clear()
	for value in data["hazards"]:
		hazards.append(value)
	hazard_hp.clear()
	hazard_alive.clear()
	hazard_flash.clear()
	hazard_kb.clear()
	hazard_stun.clear()
	for hi in range(hazards.size()):
		hazard_hp.append(int(ENEMY_HP[hi % 3]))
		hazard_alive.append(true)
		hazard_flash.append(0.0)
		hazard_kb.append(Vector2.ZERO)
		hazard_stun.append(0.0)
	total_motes = motes.size()
	collected = 0
	energy_empty_penalty_applied = false
	is_boss = bool(data["boss"])
	guardian_health = 3 if is_boss else 0
	boss_corrupted = false
	guardian_pos = BOSS_HOME
	guardian_attack_cooldown = 0.0
	guardian_active = false
	guardian_phase = 0.0
	guardian_bolt_cd = 1.5
	guardian_pattern = 0
	bolts.clear()
	_reset_boss_attack()
	embers.clear()
	ember_cd = 3.0
	ember_next = 0
	checkpoint_pos = player_pos
	powerup_timer = 0.0
	# Puzzle layout, hazards and gadgets are all described by the level data.
	crate_plate = bool(data["crate_plate"])
	switch_positions.clear()
	for switch_value in data["seals"]:
		switch_positions.append(switch_value)
	switch_pos = Vector2.ZERO if switch_positions.is_empty() else switch_positions[0]
	switch_activated.clear()
	for _switch in switch_positions:
		switch_activated.append(false)
	gate_rect = data["gate"]
	gate_open = switch_positions.is_empty()
	crate_active = data.has("crate")
	crate_held = false
	crate_pos = data.get("crate",Vector2(-500,-500))
	# Stages without a checkpoint or secret mark them as already used, so they are never drawn or triggered.
	checkpoint_target = data.get("checkpoint",Vector2(-500,-500))
	checkpoint_reached = not data.has("checkpoint")
	secret_mote_pos = data.get("secret",Vector2(-500,-500))
	secret_mote_found = not data.has("secret")
	mover_phase = 0.0
	mover_pos.clear()
	for mover in data["movers"]:
		mover_pos.append(mover["center"])
	mud_zones.clear()
	for zone in data["mud"]:
		mud_zones.append(zone)
	guardian_warning_timer = 0.0
	guardian_vulnerable_timer = 0.0
	guardian_attack_radius = 0.0
	powerups.clear()
	powerups.append({"pos": data["speed_pu"], "kind":"speed"})
	powerups.append({"pos": data["shield_pu"], "kind":"shield"})
	hazard_phase = 0.0
	hazard_invulnerability = 0.0
	dash_timer = 0.0
	dash_cooldown = 0.0
	dash_requested = false
	attack_requested = false
	attack_queued = false
	attack_timer = 0.0
	combo_timer = 0.0
	attack_combo = 0
	hitstop = 0.0
	player_kb = Vector2.ZERO
	last_move_dir = Vector2.RIGHT
	touch_vector = Vector2.ZERO
	joystick_touch = -1
	action_touch = -1
	action_mouse = false
	fade_alpha = 1.0
	floaters.clear()
	rings.clear()

# Continue support: the run is snapshotted at the start of every region.
func _snapshot_room() -> void:
	room_start_score = run_score
	room_start_time = total_time
	room_start_level_time = level_time
	room_start_energy = lantern_energy
	if run_active and (level_index < saved_level or (level_index == saved_level and room_index < saved_room)):
		return
	run_active = true
	saved_level = level_index
	saved_room = room_index
	saved_score = run_score
	saved_time = total_time
	saved_lives = lives
	saved_energy = lantern_energy
	saved_level_time = level_time
	save_flash_t = 1.8
	_save_game()

func _continue_run() -> void:
	if not run_active:
		return
	lives = clampi(saved_lives,1,MAX_LIVES)
	run_score = saved_score
	total_time = saved_time
	_load_level(saved_level,saved_room,saved_level_time,saved_energy if saved_energy > 0.0 else MAX_LANTERN_ENERGY)
	if room_index == 0:
		_begin_dialogue("r%d_intro" % level_index,"playing")
	else:
		state = "playing"
		_say("Welcome back! Continuing from Room %d." % (room_index + 1),2.4)

func _restart_level() -> void:
	run_score = room_start_score
	total_time = room_start_time
	lives = MAX_LIVES
	var resume_corrupted := boss_corrupted and state == "game_over"
	_load_level(level_index,room_index,room_start_level_time,maxf(room_start_energy,50.0))
	state = "playing"
	if resume_corrupted:
		_corrupt_guardian()
	_say("The lantern remembers the way.",2.0)

func _advance_level() -> void:
	lives = mini(MAX_LIVES,lives+1)
	_load_level(level_index+1)
	_begin_dialogue("r%d_intro" % level_index,"playing")

func _complete_level() -> void:
	_spawn_burst(beacon_pos, LEVELS[level_index]["accent"], 48)
	_spawn_ring(beacon_pos, LEVELS[level_index]["accent"], 220.0, 0.9)
	_spawn_ring(beacon_pos, Color("#fff1bd"), 140.0, 0.6)
	_shake(6.0,0.5)
	_play_sfx("beacon")
	level_stars = _calculate_stars()
	run_score += collected * 100 + lives * 150 + maxi(0,1000-int(level_time*5.0)) + level_stars * 250
	unlocked_level = mini(LEVELS.size()-1,maxi(unlocked_level,level_index+1))
	_save_game()
	_begin_dialogue("r%d_outro" % level_index,"warp")

func _start_warp() -> void:
	warp_t = 0.0
	warp_go = false
	warp_stars = level_stars
	warp_summary = "%s complete   %s   Score %d" % [String(LEVELS[level_index]["name"]).capitalize(),"*".repeat(level_stars),run_score]
	joystick_touch = -1
	touch_vector = Vector2.ZERO
	dash_timer = 0.0
	state = "warp"
	_play_sfx("beacon")
	_spawn_ring(player_pos,Color("#bfe9ff"),160.0,0.8)

func _calculate_stars() -> int:
	var stars := 1
	if lives >= 2 and lantern_energy >= 25.0:
		stars += 1
	if level_time <= float(LEVELS[level_index]["par"]) + 30.0 * float(room_count - 1):
		stars += 1
	return stars

func _finish_game() -> void:
	_spawn_burst(beacon_pos, LEVELS[level_index]["accent"], 64)
	_play_sfx("victory")
	level_stars = _calculate_stars()
	run_score += collected * 100 + lives * 150 + maxi(0,1000-int(level_time*5.0)) + level_stars * 250
	last_score = run_score
	if best_time <= 0.0 or total_time < best_time:
		best_time = total_time
	best_score = maxi(best_score,last_score)
	run_active = false
	unlocked_level = LEVELS.size()-1
	_save_game()
	_begin_dialogue("ending","outro")

# ---------------------------------------------------------------- dialogue
func _begin_dialogue(key: String,next_state: String) -> void:
	if not STORY.has(key):
		state = next_state
		return
	dlg_lines = STORY[key]
	dlg_index = 0
	dlg_chars = 0.0
	dlg_next_state = next_state
	joystick_touch = -1
	touch_vector = Vector2.ZERO
	state = "dialogue"

func _dlg_text() -> String:
	return String(dlg_lines[dlg_index][1])

func _advance_dialogue() -> void:
	if state != "dialogue":
		return
	var full := _dlg_text().length()
	if int(dlg_chars) < full:
		dlg_chars = float(full)
		return
	_play_sfx("click")
	dlg_index += 1
	dlg_chars = 0.0
	if dlg_index >= dlg_lines.size():
		_end_dialogue()

func _start_cutscene(kind: String) -> void:
	cut_kind = kind
	cut_sound = 0
	if kind == "cleanse":
		music_player.stream_paused = true
	cut_panel = 0
	cut_t = 0.0
	cut_chars = 0.0
	joystick_touch = -1
	touch_vector = Vector2.ZERO
	state = "cutscene"

func _cutscene_text() -> String:
	return String(CUTSCENES[cut_kind][cut_panel])

func _advance_cutscene() -> void:
	if state != "cutscene" or (cut_kind == "cleanse" and cut_t < 1.5):
		return
	var full := _cutscene_text().length()
	if int(cut_chars) < full:
		cut_chars = float(full)
		return
	if cut_kind != "cleanse":
		_play_sfx("click")
	cut_sound = 0
	cut_panel += 1
	cut_t = 0.0
	cut_chars = 0.0
	if cut_panel >= CUTSCENES[cut_kind].size():
		_end_cutscene()

func _end_cutscene() -> void:
	if state != "cutscene":
		return
	if cut_kind == "intro":
		run_active = false
		_start_game(0)
	elif cut_kind == "cleanse":
		state = "playing"
		voice_player.stop()
		_play_level_music(level_index)
		_say("The Guardian is free. Relight the Great Beacon!",3.0)
	else:
		state = "victory"

func _coach(_delta: float) -> void:
	if level_index != 0 or message_timer > 0.0 or state != "playing":
		return
	var hint := ""
	var key := ""
	if not coach_seen.has("move"):
		key = "move"; hint = "Move with WASD or the joystick. Collect the glowing light motes."
	elif collected >= 1 and not coach_seen.has("dash"):
		key = "dash"; hint = "Press SHIFT (or K) to roll. You are untouchable while rolling."
	elif crate_active and not crate_held and player_pos.distance_to(crate_pos) < 120.0 and not coach_seen.has("crate"):
		key = "crate"; hint = "Hold E next to the crate to carry it. Let go over the golden plate to drop it."
	elif not hazards.is_empty() and not coach_seen.has("enemy"):
		for h in hazards:
			if player_pos.distance_to(h) < 190.0:
				key = "enemy"; hint = "Shadow creatures drain your HP. Press J or click to swing - 3 swings in a row is a combo. SHIFT rolls through attacks."
				break
	elif collected >= total_motes and room_index >= room_count - 1 and not coach_seen.has("beacon"):
		key = "beacon"; hint = "All motes found. Wake the seal, then press E at the beacon."
	if key != "":
		coach_seen[key] = true
		_say(hint,4.2)

func _end_dialogue() -> void:
	if state != "dialogue":
		return
	if dlg_next_state == "outro":
		_start_cutscene("outro")
		return
	if dlg_next_state == "warp":
		_start_warp()
		return
	state = dlg_next_state
	if state == "playing" and is_boss:
		hazard_invulnerability = maxf(hazard_invulnerability,1.5)
	if state == "playing" and warp_summary != "":
		_say(warp_summary,3.2)
		warp_summary = ""
	if state == "playing" and message_timer <= 0.0 and level_index != 0:
		_say("The lantern remembers the way.",1.6)

func _process(delta: float) -> void:
	var want: int = DisplayServer.CURSOR_POINTING_HAND if _hover_any() else DisplayServer.CURSOR_ARROW
	if want != last_cursor:
		last_cursor = want
		DisplayServer.cursor_set_shape(want as DisplayServer.CursorShape)
	if message_timer > 0.0:
		message_timer = maxf(0.0,message_timer-delta)
	if hazard_invulnerability > 0.0:
		hazard_invulnerability = maxf(0.0,hazard_invulnerability-delta)
	animation_time += delta
	ambient_phase += delta
	_update_particles(delta)
	_update_juice(delta)
	if state == "warp":
		warp_t += delta
		if not warp_go:
			warp_t = minf(warp_t,WARP_HOLD)
		if warp_t >= WARP_TIME:
			var summary := warp_summary
			_advance_level()
			warp_summary = summary
			fade_alpha = 1.0
	if state == "dialogue":
		dlg_chars += delta * 60.0
	elif state == "cutscene":
		cut_t += delta
		cut_chars += delta * 42.0
		if cut_kind == "cleanse":
			_update_cleanse_sounds()
		if cut_t >= CUTSCENE_PANEL_TIME and int(cut_chars) >= _cutscene_text().length():
			_advance_cutscene()
	if state == "playing" and hitstop > 0.0:
		hitstop = maxf(0.0,hitstop - delta)
	elif state == "playing":
		level_time += delta
		lantern_energy = maxf(0.0, lantern_energy - delta * 1.35)
		powerup_timer = maxf(0.0, powerup_timer - delta)
		shield_timer = maxf(0.0, shield_timer - delta)
		speed_timer = maxf(0.0, speed_timer - delta)
		if lantern_energy <= 0.0 and not energy_empty_penalty_applied:
			energy_empty_penalty_applied = true
			_hit_hazard()
			lantern_energy = HP_REFILL_ON_LIFE_LOST
		elif lantern_energy > 0.0:
			energy_empty_penalty_applied = false
		total_time += delta
		hazard_phase += delta
		var old_player_pos := player_pos
		_update_player(delta)
		player_moving = player_pos.distance_to(old_player_pos) > 0.5
		if player_moving:
			dust_timer -= delta
			if dust_timer <= 0.0:
				dust_timer = 0.16
				particles.append({"pos": player_pos + Vector2(randf_range(-6.0,6.0),22.0), "vel": Vector2(randf_range(-14.0,14.0),randf_range(-16.0,-4.0)), "life": 0.45, "max_life": 0.45, "color": Color(0.85,0.88,0.82,0.5), "size": 4.0})
		_update_hazards(delta)
		_update_guardian(delta)
		_update_bolts(delta)
		_update_movers(delta)
		_update_vents()
		if not secret_mote_found and player_pos.distance_to(secret_mote_pos) < 26.0:
			secret_mote_found = true
			run_score += 300
			_spawn_burst(secret_mote_pos, Color("#f6c96b"), 32)
			_say("Secret memory found! Bonus 300 points.",2.0)
			_play_sfx("collect")
		_check_collectibles()
		_check_powerups()
		_update_orbs(delta)
		_update_room()
		_coach(delta)
		if not checkpoint_reached and player_pos.distance_to(checkpoint_target) < 38.0:
			checkpoint_reached = true
			checkpoint_pos = checkpoint_target
			_spawn_burst(checkpoint_target, Color("#8de4f4"), 24)
			_say("Checkpoint activated! Your lantern is anchored here.",2.0)
		if crate_held:
			if not _use_held():
				_drop_crate()
		elif interact_requested:
			if crate_active and player_pos.distance_to(crate_pos) < 64.0 and not _interact_target_nearby():
				_pick_up_crate()
			else:
				_try_beacon()
		_update_crate_plate()
		if crate_held:
			crate_pos = player_pos + Vector2(0,-52)
		interact_requested = false
	queue_redraw()

func _update_player(delta: float) -> void:
	var direction := Input.get_vector("move_left","move_right","move_up","move_down")
	if joystick_touch >= 0:
		direction = touch_vector
	if direction.length() > 1.0:
		direction = direction.normalized()
	if direction.length() > 0.1:
		last_move_dir = direction.normalized()
	# Dash: a short burst with brief invulnerability, paid for with lantern energy.
	dash_cooldown = maxf(0.0,dash_cooldown - delta)
	if dash_requested and dash_timer <= 0.0 and dash_cooldown <= 0.0 and lantern_energy > DASH_COST:
		dash_dir = last_move_dir
		dash_timer = DASH_TIME
		dash_cooldown = DASH_COOLDOWN
		lantern_energy -= DASH_COST
		_play_sfx("dash")
		_spawn_burst(player_pos, Color("#bfe9ff"), 10)
		_spawn_ring(player_pos, Color("#bfe9ff"), 46.0, 0.3)
	dash_requested = false
	combo_timer = maxf(0.0,combo_timer - delta)
	if attack_requested:
		attack_requested = false
		if crate_held or dash_timer > 0.0:
			pass
		elif attack_timer > 0.0:
			attack_queued = true
		else:
			_start_attack()
	if attack_timer > 0.0:
		attack_timer = maxf(0.0,attack_timer - delta)
		if attack_timer <= 0.0:
			combo_timer = COMBO_WINDOW
			if attack_queued:
				attack_queued = false
				_start_attack()
	var current_speed := PLAYER_SPEED * (1.45 if speed_timer > 0.0 else 1.0)
	if attack_timer > 0.0:
		current_speed *= 0.3
	for zone in mud_zones:
		if zone.has_point(player_pos):
			current_speed *= 0.55
			break
	if crate_held:
		current_speed *= 0.82
	var movement := direction * current_speed * delta + player_kb * delta
	player_kb = player_kb.move_toward(Vector2.ZERO,delta * 1600.0)
	if dash_timer > 0.0:
		dash_timer = maxf(0.0,dash_timer - delta)
		movement = dash_dir * DASH_SPEED * delta
		_spawn_burst(player_pos, Color("#bfe9ff"), 1)
		for ai in range(2):
			particles.append({"pos": player_pos + Vector2(0,float(ai) * 8.0 - 6.0), "vel": -dash_dir * 30.0, "life": 0.32, "max_life": 0.32, "color": Color("#9fdcf5"), "size": 11.0 - float(ai) * 4.0})
	var next_pos := player_pos
	# Resolve each axis independently so the player can slide along walls and closed gates.
	var candidate_x := Vector2(player_pos.x + movement.x, player_pos.y)
	if not _position_blocked(candidate_x, true):
		next_pos.x = candidate_x.x
	var candidate_y := Vector2(next_pos.x, player_pos.y + movement.y)
	if not _position_blocked(candidate_y, true):
		next_pos.y = candidate_y.y
	# Push the crate only when the destination is clear; never push it through a gate or obstacle.
	if crate_active and not crate_held and direction.length() > 0.05:
		var player_rect := Rect2(next_pos-Vector2(15,15),Vector2(30,30))
		var crate_rect := Rect2(crate_pos-Vector2(22,22),Vector2(44,44))
		if player_rect.intersects(crate_rect):
			var push := direction.normalized() * 38.0
			var moved_crate := crate_pos + push
			var blocked := false
			for wall in walls:
				if Rect2(moved_crate-Vector2(22,22),Vector2(44,44)).intersects(wall):
					blocked = true
			if not gate_open and Rect2(moved_crate-Vector2(22,22),Vector2(44,44)).intersects(gate_rect):
				blocked = true
			if _hits_mover(Rect2(moved_crate-Vector2(22,22),Vector2(44,44))):
				blocked = true
			if _crate_traps_enemy(moved_crate):
				blocked = true
			if not blocked and WORLD_RECT.grow(-22.0).has_point(moved_crate):
				crate_pos = moved_crate
			else:
				next_pos = player_pos
	player_pos = next_pos

func _start_attack() -> void:
	attack_combo = (attack_combo + 1) % 3 if combo_timer > 0.0 else 0
	combo_timer = 0.0
	attack_timer = ATTACK_TIME
	attack_dir = last_move_dir
	var lunge := player_pos + attack_dir * (18.0 if attack_combo == 2 else 10.0)
	if not _position_blocked(lunge,true):
		player_pos = lunge
	_play_sfx("swing")
	_resolve_attack()

func _resolve_attack() -> void:
	var finisher := attack_combo == 2
	var damage := 2 if finisher else 1
	var landed := false
	for i in range(hazards.size()):
		if not hazard_alive[i]:
			continue
		var rel: Vector2 = hazards[i] - player_pos
		if rel.length() > ATTACK_RANGE + 15.0:
			continue
		if rel.length() > 26.0 and rel.normalized().dot(attack_dir) < 0.2:
			continue
		landed = true
		hazard_hp[i] -= damage
		hazard_flash[i] = 1.0
		hazard_stun[i] = 0.45
		var push_dir := rel.normalized() if rel.length() > 1.0 else attack_dir
		hazard_kb[i] = push_dir * (460.0 if finisher else 280.0)
		_spawn_burst(hazards[i],Color("#fff1bd"),8)
		_spawn_float(hazards[i] + Vector2(0,-30),str(damage),Color("#fff1bd") if not finisher else Color("#f6c96b"))
		if hazard_hp[i] <= 0:
			_kill_enemy(i)
	for pot_i in range(pots.size() - 1,-1,-1):
		var prel: Vector2 = pots[pot_i] - player_pos
		if prel.length() < ATTACK_RANGE and (prel.length() < 30.0 or prel.normalized().dot(attack_dir) > 0.2):
			landed = true
			_break_pot(pot_i)
	if is_boss and guardian_health > 0:
		var grel := guardian_pos - player_pos
		if grel.length() < 112.0 and (grel.length() < 40.0 or grel.normalized().dot(attack_dir) > 0.0):
			landed = true
			if boss_step == "stunned":
				_strike_guardian()
			else:
				_spawn_burst(guardian_pos,Color("#c78be8"),6)
				_spawn_float(guardian_pos + Vector2(0,-60),"BLOCKED",Color("#c78be8"))
	if landed:
		hitstop = 0.09 if finisher else 0.05
		_shake(5.0 if finisher else 2.5,0.15)
		_play_sfx("enemy_hit")

func _kill_enemy(i: int) -> void:
	var at: Vector2 = hazards[i]
	hazard_alive[i] = false
	_spawn_burst(at,Color("#c9b6ff"),26)
	_spawn_ring(at,Color("#fff1bd"),70.0,0.4)
	_spawn_float(at + Vector2(0,-44),"+50",Color("#f6c96b"))
	run_score += 50
	lantern_energy = minf(MAX_LANTERN_ENERGY,lantern_energy + 8.0)
	hazards[i] = Vector2(-10000,-10000)
	_play_sfx("enemy_die")
	if randf() < 0.35:
		orbs.append({"pos":at,"t":0.0})

func _break_pot(i: int) -> void:
	var at: Vector2 = pots[i]
	pots.remove_at(i)
	for k in range(14):
		var ang := randf() * TAU
		particles.append({"pos": at + Vector2(0,-6), "vel": Vector2(cos(ang),sin(ang) - 0.6) * randf_range(60.0,170.0), "life": 0.55, "max_life": 0.55, "color": Color("#b7764a") if k % 2 == 0 else Color("#7a4a2e"), "size": randf_range(3.0,6.0)})
	_spawn_ring(at,Color("#e8c08a"),40.0,0.3)
	orbs.append({"pos":at,"t":0.0})

func _update_orbs(delta: float) -> void:
	for i in range(orbs.size() - 1,-1,-1):
		var orb: Dictionary = orbs[i]
		orb["t"] = float(orb["t"]) + delta
		var op: Vector2 = orb["pos"]
		var gap := player_pos.distance_to(op)
		if gap < 90.0:
			orb["pos"] = op.move_toward(player_pos,delta * 220.0)
		if gap < 26.0:
			lantern_energy = minf(MAX_LANTERN_ENERGY,lantern_energy + 15.0)
			_spawn_float(player_pos + Vector2(0,-40),"+15 HP",Color("#ff8f8f"))
			_spawn_burst(op,Color("#ff8f8f"),10)
			_play_sfx("collect")
			orbs.remove_at(i)

func _position_blocked(pos: Vector2, include_dynamic: bool) -> bool:
	var body := Rect2(pos-Vector2(15,15),Vector2(30,30))
	if not WORLD_RECT.grow(-20.0).has_point(pos):
		return true
	for wall in walls:
		if body.intersects(wall):
			return true
	if not gate_open and body.intersects(gate_rect):
		return true
	if include_dynamic and _hits_mover(body):
		return true
	for pot in pots:
		if body.intersects(Rect2(pot - Vector2(13,13),Vector2(26,26))):
			return true
	return false

func _mover_rect(i: int) -> Rect2:
	var size: Vector2 = room_data["movers"][i]["size"]
	return Rect2(mover_pos[i] - size * 0.5,size)

func _hits_mover(rect: Rect2) -> bool:
	for i in range(mover_pos.size()):
		if rect.intersects(_mover_rect(i)):
			return true
	return false

func _update_movers(delta: float) -> void:
	var defs: Array = room_data["movers"]
	if defs.is_empty():
		return
	mover_phase += delta
	for i in range(defs.size()):
		var def: Dictionary = defs[i]
		var center: Vector2 = def["center"]
		var amp: Vector2 = def["amp"]
		mover_pos[i] = center + amp * sin(mover_phase * float(def["speed"]) + float(i))
	if hazard_invulnerability <= 0.0 and _hits_mover(Rect2(player_pos-Vector2(15,15),Vector2(30,30))):
		_hit_hazard()

# Shadow vents: safe, then a flashing warning, then an eruption.
func _vent_state(offset: float) -> int:
	var t := fposmod(hazard_phase + offset,VENT_CYCLE)
	if t >= 2.1:
		return 2
	if t >= 1.6:
		return 1
	return 0

func _update_vents() -> void:
	for vent in room_data["vents"]:
		var d: Dictionary = vent
		if _vent_state(float(d["offset"])) == 2:
			var vent_pos: Vector2 = d["pos"]
			if hazard_invulnerability <= 0.0 and player_pos.distance_to(vent_pos) < float(d["r"]) + 8.0:
				_hit_hazard()
				return

func _update_hazards(delta: float) -> void:
	for i in range(hazards.size()):
		if not hazard_alive[i]:
			continue
		hazard_flash[i] = maxf(0.0,hazard_flash[i] - delta * 6.0)
		if hazard_stun[i] > 0.0:
			hazard_stun[i] = maxf(0.0,hazard_stun[i] - delta)
			var kb_step: Vector2 = hazard_kb[i] * delta
			var kb_body := Rect2(hazards[i] + kb_step - Vector2(15,15),Vector2(30,30))
			var kb_blocked := not WORLD_RECT.grow(-20.0).has_point(hazards[i] + kb_step)
			for wall in walls:
				if kb_body.intersects(wall):
					kb_blocked = true
					break
			if not gate_open and kb_body.intersects(gate_rect):
				kb_blocked = true
			if kb_blocked:
				hazard_kb[i] = Vector2.ZERO
			else:
				hazards[i] += kb_step
			hazard_kb[i] = hazard_kb[i].move_toward(Vector2.ZERO,delta * 1400.0)
			continue
		var base: Vector2 = room_data["hazards"][i]
		var kind := i % 3
		var tier: float = float(room_data["tier"])
		var patrol_radius := 38.0 + tier * 7.0
		if kind == 0:
			# Wisps drift in broad, quick loops.
			var wisp_target := base + Vector2(sin(hazard_phase * (1.35 + i * 0.08) + i) * patrol_radius * 1.25, cos(hazard_phase * 1.15 + i) * 34.0)
			hazards[i] = hazards[i].move_toward(wisp_target, delta * 170.0)
		elif kind == 1:
			# Stalkers alternate between a short chase and a retreat to their home patrol point.
			var cycle := fposmod(hazard_phase + float(i), 6.0)
			if cycle < 3.4:
				hazards[i] = hazards[i].move_toward(player_pos, delta * (72.0 + tier * 24.0))
			else:
				hazards[i] = hazards[i].move_toward(base, delta * (88.0 + tier * 18.0))
		else:
			# Guardians hold a fixed territory and return home if lured too far away.
			var patrol := base + Vector2(sin(hazard_phase * 0.72 + i) * patrol_radius * 0.72, cos(hazard_phase * 0.8 + i) * 19.0)
			hazards[i] = hazards[i].move_toward(patrol, delta * 80.0)
		# Enemies cannot clip through walls, the sealed gate, or the movable crate.
		var enemy_body := Rect2(hazards[i]-Vector2(15,15),Vector2(30,30))
		var enemy_blocked := false
		for wall in walls:
			if enemy_body.intersects(wall):
				enemy_blocked = true
				break
		if not gate_open and enemy_body.intersects(gate_rect):
			enemy_blocked = true
		if crate_active and not crate_held and enemy_body.intersects(Rect2(crate_pos-Vector2(22,22),Vector2(44,44))):
			enemy_blocked = true
		if enemy_blocked:
			hazards[i] = hazards[i].move_toward(base, delta * 120.0)
			# If home itself is blocked (crate parked on it), slide out the side instead of freezing.
			if crate_active and not crate_held and Rect2(base-Vector2(15,15),Vector2(30,30)).intersects(Rect2(crate_pos-Vector2(22,22),Vector2(44,44))):
				hazards[i] += (hazards[i] - crate_pos).normalized() * delta * 90.0
		if hazard_invulnerability <= 0.0 and shield_timer <= 0.0 and player_pos.distance_to(hazards[i]) < 34.0:
			var away: Vector2 = (hazards[i] - player_pos).normalized()
			hazard_stun[i] = 0.3
			hazard_kb[i] = away * 220.0
			_damage_player(int(ENEMY_DAMAGE[i % 3]),hazards[i])
			break

func _boss_phase() -> int:
	return clampi(3 - guardian_health + (1 if boss_corrupted else 0),0,2)

func _reset_boss_attack() -> void:
	boss_step = "roam"
	guardian_attack_cooldown = float(BOSS_ROAM_TIME[_boss_phase()])
	guardian_warning_timer = 0.0
	guardian_vulnerable_timer = 0.0
	guardian_attack_radius = 0.0
	guardian_bolt_cd = 1.2
	eruptions.clear()
	eruption_cd = 1.5
	pools.clear()
	pool_cd = POOL_INTERVAL

# The fight is a readable loop: ROAM (attacks) -> CHARGE (stands still) -> STUNNED (strike now).
func _update_guardian(delta: float) -> void:
	if not is_boss or guardian_health <= 0:
		return
	guardian_active = true
	guardian_phase += delta
	var phase := _boss_phase()
	_update_embers(delta)
	_update_eruptions(delta)
	_update_pools(delta)
	if state != "playing":
		return
	match boss_step:
		"roam":
			var target: Vector2 = BOSS_ANCHORS[boss_anchor]
			guardian_pos = guardian_pos.move_toward(target,delta * (90.0 + float(phase) * 30.0))
			if guardian_pos.distance_to(target) < 4.0:
				boss_anchor = (boss_anchor + 1) % BOSS_ANCHORS.size()
			guardian_attack_cooldown -= delta
			guardian_bolt_cd -= delta
			# No new volley right before the charge, so the pulse can be read on its own.
			if guardian_bolt_cd <= 0.0 and guardian_attack_cooldown > 0.5:
				_fire_bolts()
				guardian_bolt_cd = float(BOSS_VOLLEY_GAP[phase]) + (0.4 if boss_corrupted else 0.0)
			if guardian_attack_cooldown <= 0.0:
				boss_step = "charge"
				guardian_warning_timer = float(BOSS_CHARGE_TIME[phase])
				guardian_attack_radius = float(BOSS_PULSE_RADIUS[phase])
				_play_boss_sfx("charge")
				_say("The Guardian is charging a light pulse! Move away!",1.0)
		"charge":
			guardian_warning_timer -= delta
			if guardian_warning_timer <= 0.0:
				guardian_warning_timer = 0.0
				boss_step = "stunned"
				guardian_vulnerable_timer = float(BOSS_STUN_TIME[phase])
				bolts.clear()
				eruptions.clear()
				pools.clear()
				_spawn_ring(guardian_pos,Color("#c78be8"),guardian_attack_radius,0.5)
				_spawn_burst(guardian_pos,Color("#c78be8"),28)
				_shake(5.0,0.3)
				_play_boss_sfx("pulse")
				if player_pos.distance_to(guardian_pos) < guardian_attack_radius:
					_hit_hazard()
		"stunned":
			guardian_vulnerable_timer -= delta
			if guardian_vulnerable_timer <= 0.0:
				_reset_boss_attack()
	# A stunned Guardian is safe to touch.
	if boss_step != "stunned" and hazard_invulnerability <= 0.0 and shield_timer <= 0.0 and player_pos.distance_to(guardian_pos) < 43.0:
		_hit_hazard()

func _strike_guardian() -> void:
	guardian_health -= 1
	run_score += 250
	bolts.clear()
	_reset_boss_attack()
	lantern_energy = minf(MAX_LANTERN_ENERGY,lantern_energy + 35.0)
	dash_cooldown = 0.0
	_spawn_float(player_pos + Vector2(0,-34),"+LIGHT",Color("#fff0b0"))
	_shake(7.0,0.4)
	_spawn_ring(guardian_pos,Color("#f4c96b"),130.0,0.7)
	_spawn_burst(guardian_pos,Color("#f4c96b"),24)
	_play_sfx("beacon")
	_play_boss_sfx("death" if guardian_health <= 0 else "hit")
	if guardian_health <= 0 and not boss_corrupted:
		_corrupt_guardian()
		_play_cry("scream")
		_begin_dialogue("corrupted","playing")
		return
	if guardian_health <= 0:
		guardian_active = false
		embers.clear()
		_spawn_ring(guardian_pos,Color("#f4d98b"),220.0,1.0)
		_shake(10.0,0.8)
		_spawn_burst(guardian_pos,Color("#f4d98b"),60)
		_start_cutscene("cleanse")
		return
	if boss_corrupted:
		_play_cry("groan")
		_say("The corruption cracks! %d left." % guardian_health,1.6)
		return
	_say("Guardian seal broken! %d left." % guardian_health,1.6)
	if guardian_health == 1:
		_begin_dialogue("boss_low","playing")

func _corrupt_guardian() -> void:
	boss_corrupted = true
	guardian_health = 3
	guardian_active = true
	bolts.clear()
	_reset_boss_attack()
	lives = mini(MAX_LIVES,lives + 1)
	lantern_energy = MAX_LANTERN_ENERGY
	hazard_invulnerability = 2.0
	get_tree().create_timer(1.0).timeout.connect(_play_boss_sfx.bind("rumble"))
	music_player.stop()
	_set_music_track("boss2")
	music_player.pitch_scale = 1.0
	if music_on:
		music_player.play()
	_shake(12.0,0.9)
	_spawn_ring(guardian_pos,Color("#e0485f"),260.0,1.0)
	_spawn_burst(guardian_pos,Color("#8a1f3a"),50)

func _update_pools(delta: float) -> void:
	if not boss_corrupted:
		return
	if boss_step == "roam":
		pool_cd -= delta
		if pool_cd <= 0.0:
			pool_cd = POOL_INTERVAL
			pools.append({"pos":guardian_pos + Vector2(0,26),"t":POOL_TIME})
	for i in range(pools.size() - 1,-1,-1):
		var pool: Dictionary = pools[i]
		var pool_pos: Vector2 = pool["pos"]
		pool["t"] = float(pool["t"]) - delta
		if float(pool["t"]) <= 0.0:
			pools.remove_at(i)
		elif float(pool["t"]) < POOL_TIME - POOL_WARNING and hazard_invulnerability <= 0.0 and dash_timer <= 0.0 and player_pos.distance_to(pool_pos) < POOL_RADIUS:
			_hit_hazard()
			return

# Last phase only: the floor erupts where the Keeper is standing, after a short warning.
func _update_eruptions(delta: float) -> void:
	if _boss_phase() == 2 and boss_step == "roam":
		eruption_cd -= delta
		if eruption_cd <= 0.0:
			eruption_cd = 1.5
			eruptions.append({"pos":player_pos,"t":ERUPTION_WARNING})
	for i in range(eruptions.size() - 1,-1,-1):
		var e: Dictionary = eruptions[i]
		e["t"] = float(e["t"]) - delta
		if float(e["t"]) <= 0.0:
			var pos: Vector2 = e["pos"]
			eruptions.remove_at(i)
			_spawn_ring(pos,Color("#ef9df1"),ERUPTION_RADIUS,0.35)
			_spawn_burst(pos,Color("#b07ae0"),18)
			if player_pos.distance_to(pos) < ERUPTION_RADIUS:
				_hit_hazard()
				return

# The arena has no motes, so light embers appear in the corners to refill lantern energy.
func _update_embers(delta: float) -> void:
	ember_cd -= delta
	if ember_cd <= 0.0 and embers.size() < 2:
		ember_cd = EMBER_INTERVAL
		var spot: Vector2 = EMBER_SPOTS[ember_next]
		ember_next = (ember_next + 1) % EMBER_SPOTS.size()
		if not embers.has(spot):
			embers.append(spot)
	for i in range(embers.size() - 1,-1,-1):
		if player_pos.distance_to(embers[i]) < 30.0:
			_spawn_burst(embers[i],Color("#f4f4d5"),16)
			_spawn_float(embers[i] + Vector2(0,-18),"+LIGHT",Color("#fff0b0"))
			embers.remove_at(i)
			lantern_energy = minf(MAX_LANTERN_ENERGY,lantern_energy + 30.0)
			energy_empty_penalty_applied = false
			_play_sfx("collect")

func _fire_bolts() -> void:
	var origin := guardian_pos
	var aim := (player_pos - origin).normalized()
	var phase := _boss_phase()
	guardian_pattern += 1
	_spawn_ring(origin,Color("#7a4fb0"),50.0,0.3)
	if phase == 0:
		if guardian_pattern == 1:
			_say("Shadow bolts! Hide behind a pillar.",2.0)
		for k in range(-1,2):
			bolts.append({"pos": origin, "vel": aim.rotated(float(k) * 0.3) * 220.0, "life": 5.0})
	elif guardian_pattern % 2 == 0:
		for k in range(-2,3):
			bolts.append({"pos": origin, "vel": aim.rotated(float(k) * 0.26) * (235.0 + float(phase) * 20.0), "life": 5.0})
	else:
		var offset := float(guardian_pattern) * 0.4
		for k in range(12):
			bolts.append({"pos": origin, "vel": Vector2.from_angle(offset + TAU * float(k) / 12.0) * 170.0, "life": 6.0})
	_play_boss_sfx("volley")

func _update_bolts(delta: float) -> void:
	for i in range(bolts.size() - 1, -1, -1):
		var b: Dictionary = bolts[i]
		var pos: Vector2 = b["pos"] + Vector2(b["vel"]) * delta
		b["pos"] = pos
		b["life"] = float(b["life"]) - delta
		var dead: bool = float(b["life"]) <= 0.0 or not WORLD_RECT.grow(30.0).has_point(pos)
		var body := Rect2(pos - Vector2(6,6),Vector2(12,12))
		if not dead:
			for wall in walls:
				if body.intersects(wall):
					dead = true
					break
		if not dead and not gate_open and body.intersects(gate_rect):
			dead = true
		if not dead and crate_active and not crate_held and body.intersects(Rect2(crate_pos - Vector2(22,22),Vector2(44,44))):
			dead = true
			_spawn_burst(pos,Color("#c9a875"),6)
		if not dead and state == "playing" and pos.distance_to(player_pos) < 21.0 and hazard_invulnerability <= 0.0 and dash_timer <= 0.0:
			_hit_hazard()
			bolts.clear()
			return
		if dead:
			_spawn_burst(pos,Color("#b07ae0"),5)
			bolts.remove_at(i)
		else:
			bolts[i] = b

func _damage_player(amount: int,from_pos: Vector2) -> void:
	if hazard_invulnerability > 0.0 or state != "playing" or dash_timer > 0.0:
		return
	lantern_energy = maxf(0.0,lantern_energy - float(amount))
	if lantern_energy <= 0.0:
		energy_empty_penalty_applied = true
		_hit_hazard()
		lantern_energy = HP_REFILL_ON_LIFE_LOST
		return
	var push := (player_pos - from_pos).normalized()
	player_kb = push * 420.0
	hazard_invulnerability = 0.9
	hit_flash = 0.5
	_shake(5.0,0.25)
	_spawn_burst(player_pos,Color("#ed7c91"),12)
	_spawn_float(player_pos + Vector2(0,-44),"-%d HP" % amount,Color("#ff6b6b"))
	_play_sfx("damage")

func _hit_hazard() -> void:
	if hazard_invulnerability > 0.0 or state != "playing" or dash_timer > 0.0:
		return
	if shield_timer > 0.0:
		shield_timer = 0.0
		hazard_invulnerability = 0.8
		_spawn_ring(player_pos, Color("#9fdcf5"), 70.0, 0.5)
		_shake(3.0,0.2)
		_say("Your protective light absorbed the shadow!",1.5)
		return
	lives = maxi(0,lives-1)
	_spawn_burst(player_pos, Color("#ed7c91"), 22)
	_spawn_ring(player_pos, Color("#ed7c91"), 80.0, 0.5)
	_shake(8.0,0.35)
	hit_flash = 1.0
	hazard_invulnerability = 1.35
	player_pos = checkpoint_pos
	bolts.clear()
	# Broken seals stay broken; only the current attack restarts.
	if is_boss:
		_reset_boss_attack()
	_spawn_ring(checkpoint_pos, Color("#9fdcf5"), 60.0, 0.6)
	touch_vector = Vector2.ZERO
	_play_sfx("damage")
	_say("A shadow brushed your lantern. Be careful!",2.0)
	if lives <= 0:
		state = "game_over"
		_save_game()

func _check_collectibles() -> void:
	for i in range(motes.size()-1,-1,-1):
		var gap := player_pos.distance_to(motes[i])
		if gap < 85.0 and gap >= 30.0:
			motes[i] = Vector2(motes[i]).move_toward(player_pos,150.0 * get_process_delta_time())
		if gap < 30.0:
			var collected_position: Vector2 = motes[i]
			_spawn_burst(collected_position, Color("#f4f4d5"), 16)
			_spawn_burst(collected_position, LEVELS[level_index]["accent"], 14)
			for sp in range(8):
				var sa := TAU * float(sp) / 8.0
				particles.append({"pos": collected_position, "vel": Vector2(cos(sa),sin(sa) - 0.8) * 150.0, "life": 0.9, "max_life": 0.9, "color": Color("#fff8d8"), "size": 3.2})
			_spawn_ring(collected_position, Color("#f4f4d5"), 56.0, 0.45)
			_spawn_float(collected_position + Vector2(0,-18), "+100", Color("#fff1bd"))
			motes.remove_at(i)
			collected += 1
			lantern_energy = minf(MAX_LANTERN_ENERGY,lantern_energy+18.0)
			if lantern_energy > 0.0: energy_empty_penalty_applied = false
			_play_sfx("collect")
			_say("Light mote collected!  %d / %d" % [collected,total_motes],1.2)

func _use_held() -> bool:
	return Input.is_key_pressed(KEY_E) or Input.is_key_pressed(KEY_SPACE) or action_touch >= 0 or action_mouse

func _interact_target_nearby() -> bool:
	for i in range(switch_positions.size()):
		if crate_plate and i == 0:
			continue
		if not switch_activated[i] and player_pos.distance_to(switch_positions[i]) < 62.0:
			return true
	if player_pos.distance_to(beacon_pos) < 78.0:
		return true
	if is_boss and guardian_health > 0 and player_pos.distance_to(guardian_pos) < 112.0:
		return true
	return false

func _crate_spot_free(pos: Vector2) -> bool:
	var rect := Rect2(pos-Vector2(22,22),Vector2(44,44))
	if not WORLD_RECT.grow(-22.0).has_point(pos):
		return false
	for wall in walls:
		if rect.intersects(wall):
			return false
	if not gate_open and rect.intersects(gate_rect):
		return false
	if _hits_mover(rect):
		return false
	if _crate_traps_enemy(pos):
		return false
	return true

func _crate_traps_enemy(pos: Vector2) -> bool:
	var rect := Rect2(pos-Vector2(26,26),Vector2(52,52))
	for h in hazards:
		if rect.intersects(Rect2(h-Vector2(15,15),Vector2(30,30))):
			return true
	return false

func _pick_up_crate() -> void:
	crate_held = true
	crate_pos = player_pos + Vector2(0,-52)
	_spawn_burst(crate_pos,Color("#c9a875"),8)
	_play_sfx("collect")
	_say("Carrying the crate. Let go of the button to put it down.",1.8)

func _drop_crate() -> void:
	var order: Array[Vector2] = [last_move_dir]
	if crate_plate and not switch_activated[0] and player_pos.distance_to(switch_positions[0]) < 62.0:
		order.push_front(switch_positions[0] - player_pos)
	for k in range(8):
		order.append(Vector2.from_angle(TAU * float(k) / 8.0))
	for d in order:
		var spot := player_pos + d.normalized() * 50.0
		if _crate_spot_free(spot):
			crate_held = false
			crate_pos = spot
			_spawn_burst(spot + Vector2(0,20),Color("#d8c9a8"),8)
			_spawn_ring(spot,Color("#c9a875"),40.0,0.3)
			_play_sfx("collect")
			return
	if message_timer <= 0.0:
		_say("No room to set the crate down here.",1.4)

func _update_crate_plate() -> void:
	if crate_plate and crate_active and not crate_held and not switch_activated.is_empty() and not switch_activated[0] and crate_pos.distance_to(switch_positions[0]) < 48.0:
		switch_activated[0] = true
		gate_open = not switch_activated.has(false)
		_spawn_burst(switch_positions[0], Color("#f4c96b"), 24)
		_spawn_ring(switch_positions[0], Color("#f4c96b"), 90.0, 0.6)
		_play_sfx("beacon")
		_say("Pressure plate engaged by the crate! The gate is open." if gate_open else "Pressure plate engaged! Wake the remaining seals.",2.0)

func _try_beacon() -> void:
	if room_index < room_count - 1:
		return
	_update_crate_plate()
	for i in range(switch_positions.size()):
		# The first Grove seal is a crate-operated pressure plate, not a hand switch.
		if crate_plate and i == 0:
			if not switch_activated[0] and player_pos.distance_to(switch_positions[0]) < 62.0:
				_say("This plate needs the weight of the crate.",1.8)
				return
			continue
		if not switch_activated[i] and player_pos.distance_to(switch_positions[i]) < 62.0:
			switch_activated[i] = true
			_spawn_burst(switch_positions[i], Color("#f4c96b"), 24)
			_spawn_ring(switch_positions[i], Color("#f4c96b"), 90.0, 0.6)
			_spawn_float(switch_positions[i] + Vector2(0,-30), "SEAL AWAKENED", Color("#f4c96b"))
			_play_sfx("beacon")
			var all_active := true
			for active in switch_activated:
				if not active:
					all_active = false
			if all_active:
				gate_open = true
				_say("All seals aligned! The gate is open.",2.0)
			elif crate_plate and not switch_activated[0] and switch_activated.count(false) == 1:
				_say("Seal activated! Now put the crate on the square plate.",1.8)
			else:
				_say("Seal activated! Find the remaining switch.",1.8)
			return
	if is_boss and guardian_health > 0 and player_pos.distance_to(guardian_pos) < 112.0:
		if boss_step == "stunned":
			_strike_guardian()
		else:
			_say("Wait for the Guardian's pulse, then strike while it is stunned!",2.0)
		return
	if player_pos.distance_to(beacon_pos) > 78.0:
		_say("Move closer to the beacon.",1.3)
		return
	if collected < total_motes:
		_say("The beacon needs %d more mote(s)." % (total_motes-collected),1.8)
		return
	if not gate_open:
		_say("Activate every golden seal and plate to open the gate.",1.8)
		return
	if is_boss and guardian_health > 0:
		_say("The Guardian still guards the Great Beacon. Break its three seals!",2.0)
		return
	if level_index < LEVELS.size()-1:
		_complete_level()
	else:
		_finish_game()

func _check_powerups() -> void:
	for i in range(powerups.size()-1,-1,-1):
		var item: Dictionary = powerups[i]
		if player_pos.distance_to(item["pos"]) < 30.0:
			if item["kind"] == "speed":
				speed_timer = 7.0
				_say("Swift light! Speed increased for 7 seconds.",1.8)
			else:
				shield_timer = 8.0
				_say("Protective light! Shadows cannot hurt you for 8 seconds.",1.8)
			powerups.remove_at(i)
			_play_sfx("collect")

func _spawn_burst(origin: Vector2, tint: Color, amount: int = 12) -> void:
	for i in range(amount):
		var angle := TAU * float(i) / float(amount) + randf_range(-0.18, 0.18)
		var speed := randf_range(35.0, 125.0)
		particles.append({"pos": origin, "vel": Vector2(cos(angle), sin(angle)) * speed, "life": randf_range(0.35, 0.8), "max_life": 0.8, "color": tint, "size": randf_range(2.0, 5.0)})

func _update_particles(delta: float) -> void:
	for i in range(particles.size() - 1, -1, -1):
		var particle: Dictionary = particles[i]
		particle["life"] = float(particle["life"]) - delta
		var particle_pos: Vector2 = particle["pos"]
		var particle_velocity: Vector2 = particle["vel"]
		particle["pos"] = particle_pos + particle_velocity * delta
		particle["vel"] = particle_velocity * 0.94
		if float(particle["life"]) <= 0.0:
			particles.remove_at(i)
		else:
			particles[i] = particle

func _say(value: String,duration: float) -> void:
	message = value
	message_timer = duration

# Input ---------------------------------------------------------------------------
func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.device != InputEvent.DEVICE_ID_EMULATION:
		mouse_pos = event.position
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		action_mouse = false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F11 or (event.keycode == KEY_ENTER and event.alt_pressed):
			_toggle_fullscreen()
			return
		if state == "warp":
			_warp_advance()
			return
		if state == "cutscene":
			if event.keycode == KEY_ESCAPE:
				_end_cutscene()
			elif event.keycode == KEY_E or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
				_advance_cutscene()
			return
		if state == "dialogue":
			if event.keycode == KEY_ESCAPE:
				_end_dialogue()
			elif event.keycode == KEY_E or event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
				_advance_dialogue()
			return
		if state == "tutorial" and (event.keycode == KEY_RIGHT or event.keycode == KEY_D):
			tut_page = mini(4,tut_page + 1); return
		if state == "tutorial" and (event.keycode == KEY_LEFT or event.keycode == KEY_A):
			tut_page = maxi(0,tut_page - 1); return
		if event.keycode == KEY_E or event.keycode == KEY_SPACE:
			if state == "playing": interact_requested = true
		elif event.keycode == KEY_SHIFT or event.keycode == KEY_K:
			if state == "playing": dash_requested = true
		elif event.keycode == KEY_J:
			if state == "playing": attack_requested = true
		elif event.keycode == KEY_ESCAPE:
			if state == "playing": state = "paused"
			elif state == "paused": state = "playing"
			elif state == "settings" or state == "levels" or state == "tutorial" or state == "credits": state = "menu"
			elif state == "story": state = "menu"
	if event is InputEventScreenTouch:
		mouse_pos = Vector2(-100,-100)
		if event.pressed:
			if state == "cutscene":
				_advance_cutscene()
				return
			if _handle_ui_click(event.position):
				return
			if state == "playing":
				if event.position.x < 390 and event.position.y > 390 and joystick_touch == -1:
					joystick_touch = event.index
					touch_vector = _touch_direction(event.position)
				elif event.position.distance_to(DASH_BUTTON) < 62.0:
					dash_requested = true
				elif event.position.distance_to(ATTACK_BUTTON) < 52.0:
					attack_requested = true
				elif event.position.x > 820 and event.position.y > 470 and action_touch == -1:
					action_touch = event.index
					interact_requested = true
		else:
			if event.index == joystick_touch:
				joystick_touch = -1
				touch_vector = Vector2.ZERO
			if event.index == action_touch:
				action_touch = -1
	elif event is InputEventScreenDrag:
		if event.index == joystick_touch:
			touch_vector = _touch_direction(event.position)
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if state == "playing": dash_requested = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if state == "cutscene":
			_advance_cutscene()
			return
		if not _handle_ui_click(event.position) and state == "playing":
			if event.position.x > 850 and event.position.y > 500:
				interact_requested = true
				action_mouse = true
			elif event.device != InputEvent.DEVICE_ID_EMULATION:
				attack_requested = true

func _touch_direction(point: Vector2) -> Vector2:
	var center := Vector2(165,575)
	var v := point-center
	if v.length() < 18.0: return Vector2.ZERO
	return v.normalized()

# First press skips the animation to the title card; the card then waits until the player presses again.
func _warp_advance() -> void:
	if warp_t < WARP_HOLD - 0.05:
		warp_t = WARP_HOLD
	elif not warp_go:
		warp_go = true
		warp_t = WARP_TIME - 0.35

func _handle_ui_click(point: Vector2) -> bool:
	if state == "warp":
		_warp_advance()
		return true
	if state == "dialogue":
		if Rect2(buttons["skip_dialogue"]).has_point(point):
			_play_sfx("click"); _end_dialogue()
		else:
			_advance_dialogue()
		return true
	if state == "menu":
		_layout_menu()
		if run_active and buttons.cont.has_point(point):
			_play_sfx("click"); _continue_run(); return true
		if buttons.start.has_point(point):
			_play_sfx("click"); state = "story"; return true
		if buttons.levels.has_point(point):
			_play_sfx("click"); state = "levels"; return true
		if buttons.tutorial.has_point(point):
			_play_sfx("click"); tut_page = 0; state = "tutorial"; return true
		if buttons.settings.has_point(point):
			_play_sfx("click"); state = "settings"; return true
		if buttons.menu_credits.has_point(point):
			_play_sfx("click"); state = "credits"; return true
	elif state == "levels":
		for i in range(LEVELS.size()):
			if buttons["level_%d" % i].has_point(point) and i <= unlocked_level:
				_play_sfx("click"); _start_game(i); return true
		if buttons.back.has_point(point): state = "menu"; return true
	elif state == "tutorial" or state == "credits":
		if state == "tutorial":
			for ti in range(5):
				if buttons["tut_%d" % ti].has_point(point):
					tut_page = ti; _play_sfx("click"); return true
		if buttons.back.has_point(point): state = "menu"; _play_sfx("click"); return true
	elif state == "story":
		if buttons.story_continue.has_point(point): run_active = false; _start_cutscene("intro"); return true
	elif state == "settings":
		if buttons.music_minus.has_point(point):
			master_volume = maxf(0.0,master_volume-0.1); _apply_audio_settings(); _save_game(); return true
		if buttons.music_plus.has_point(point):
			master_volume = minf(1.0,master_volume+0.1); _apply_audio_settings(); _save_game(); return true
		if buttons.sfx_toggle.has_point(point): sound_on = not sound_on; _save_game(); _play_sfx("click"); return true
		if buttons.music_toggle.has_point(point): music_on = not music_on; _apply_audio_settings(); _save_game(); return true
		if buttons.fullscreen.has_point(point):
			var mode := DisplayServer.window_get_mode()
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if mode == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
			return true
		if buttons.settings_back.has_point(point): state = "menu"; _play_sfx("click"); return true
	elif state == "playing":
		if buttons.pause.has_point(point): state = "paused"; _play_sfx("click"); return true
		if buttons.sound.has_point(point): sound_on = not sound_on; _save_game(); return true
	elif state == "paused":
		if buttons.resume.has_point(point): state = "playing"; _play_sfx("click"); return true
		if buttons.restart.has_point(point): _restart_level(); return true
		if buttons.main_menu.has_point(point): state = "menu"; _save_game(); return true
	elif state == "level_complete":
		if buttons.next.has_point(point):
			_advance_level(); return true
		if buttons.main_menu.has_point(point): state = "menu"; return true
	elif state == "game_over":
		if buttons.retry.has_point(point): _restart_level(); return true
		if buttons.main_menu.has_point(point): state = "menu"; return true
	elif state == "victory":
		if buttons.retry.has_point(point): _start_game(0); return true
		if buttons.main_menu.has_point(point): state = "menu"; return true
		if buttons.credits.has_point(point): state = "credits"; return true
	return false

# Drawing -------------------------------------------------------------------------
func _draw() -> void:
	_draw_background()
	match state:
		"menu": _draw_menu()
		"levels": _draw_levels()
		"settings": _draw_settings()
		"tutorial": _draw_tutorial()
		"story": _draw_story()
		"credits": _draw_credits()
		"cutscene": _draw_cutscene()
		_:
			draw_set_transform(_shake_offset() + Vector2(room_slide,0.0),0.0,Vector2.ONE)
			_draw_world()
			EnvironmentArt.draw_lighting(self, WORLD_RECT, player_pos, LEVELS[level_index]["accent"], ambient_phase)
			draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
			_draw_vignette()
			_draw_hud()
			_draw_room_map()
			_draw_save_flash()
			_draw_action_slots()
			_draw_room_banner()
			if state == "dialogue": _draw_dialogue()
			elif state == "paused": _draw_pause()
			elif state == "warp": _draw_warp()
			elif state == "level_complete": _draw_level_complete()
			elif state == "game_over": _draw_game_over()
			elif state == "victory": _draw_victory()
			if message_timer > 0.0 and state == "playing":
				_draw_toast()
	_draw_screen_fx()

func _hover(key: String) -> bool:
	return buttons.has(key) and Rect2(buttons[key]).has_point(mouse_pos)

func _down(key: String) -> bool:
	return _hover(key) and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func _btn(key: String,label: String,primary: bool = false,icon: String = "",size: int = 19) -> void:
	UIArt.button(self,buttons[key],label,_hover(key),_down(key),true,size,primary,icon)

func _visible_button_keys() -> Array:
	match state:
		"menu": return (["cont","start","levels","tutorial","settings","menu_credits"] if run_active else ["start","levels","tutorial","settings","menu_credits"])
		"levels": return ["level_0","level_1","level_2","level_3","level_4","level_5","back"]
		"tutorial": return ["tut_0","tut_1","tut_2","tut_3","tut_4","back"]
		"credits": return ["back"]
		"story": return ["story_continue"]
		"settings": return ["music_minus","music_plus","sfx_toggle","music_toggle","fullscreen","settings_back"]
		"playing": return ["pause","sound"]
		"dialogue": return ["skip_dialogue"]
		"paused": return ["resume","restart","main_menu"]
		"level_complete": return ["next","main_menu"]
		"game_over": return ["retry","main_menu"]
		"victory": return ["retry","main_menu","credits"]
	return []

func _hover_any() -> bool:
	for key in _visible_button_keys():
		if String(key).begins_with("level_") and int(String(key).substr(6)) > unlocked_level:
			continue
		if _hover(String(key)):
			return true
	return false

func _draw_background() -> void:
	draw_rect(Rect2(0,0,1280,720),Color("#090e20"))
	for i in range(90):
		var x := float((i*173)%1280)
		var y := float((i*97)%720)
		var alpha := 0.18+0.12*sin(Time.get_ticks_msec()/900.0+i)
		draw_circle(Vector2(x,y),1.4,Color(0.75,0.84,1.0,alpha))
	draw_circle(Vector2(1080,80),95,Color("#1a2944",0.35))

func _draw_menu() -> void:
	UIArt.glow_title(self,"LANTERN KEEPER",Vector2(640,150),62,UIArt.GOLD,animation_time)
	UIArt.text(self,"A LIGHT IN THE DARK",Vector2(640,186),17,Color("#8db9bd"),1,true)
	UIArt.lantern(self,Vector2(640,250),true,animation_time,2.3)
	_layout_menu()
	if run_active:
		_btn("cont","CONTINUE  -  %s" % ("BOSS FIGHT" if bool(LEVELS[saved_level]["boss"]) else "REGION %d  ROOM %d" % [saved_level+1,saved_room+1]),true)
	_btn("start","NEW JOURNEY" if run_active else "BEGIN JOURNEY",not run_active)
	_btn("levels","SELECT LEVEL")
	_btn("tutorial","HOW TO PLAY")
	_btn("settings","SETTINGS")
	_btn("menu_credits","CREDITS")
	UIArt.text(self,"WASD / Arrows: move     E / Space: interact     Shift: dash     Esc: pause",Vector2(640,640),14,UIArt.MUTED,1)
	var status := "Regions unlocked %d / %d     Best score %d" % [unlocked_level+1,LEVELS.size(),best_score]
	if run_active:
		status = "Saved run: Region %d  Room %d     Score %d     Lives %d" % [saved_level+1,saved_room+1,saved_score,saved_lives]
	UIArt.text(self,status,Vector2(640,668),14,Color("#c4d0d8"),1)

func _draw_level_preview(i: int,pv: Rect2,available: bool) -> void:
	var data: Dictionary = LEVELS[i]
	var accent: Color = data["accent"]
	var tint: Color = data["color"]
	draw_style_box(UIArt.fill_style(tint if available else Color("#111a29")),pv)
	if not available:
		UIArt.lock_icon(self,pv.position+pv.size*0.5+Vector2(0,-6),Color("#4a5a70"))
		return
	var sc := Vector2(pv.size.x/WORLD_RECT.size.x,pv.size.y/WORLD_RECT.size.y)
	for w in data["walls"]:
		var wr: Rect2 = w
		draw_rect(Rect2(pv.position+(wr.position-WORLD_RECT.position)*sc,wr.size*sc),Color(0.03,0.06,0.12,0.9))
	for m in data["motes"]:
		var mp: Vector2 = m
		draw_circle(pv.position+(mp-WORLD_RECT.position)*sc,2.6,Color("#f4f4d5"))
	var bp: Vector2 = data["beacon"]
	var bs := pv.position+(bp-WORLD_RECT.position)*sc
	draw_circle(bs,8,Color(accent,0.30))
	draw_circle(bs,3.5,accent)
	if bool(data["boss"]):
		draw_circle(pv.position+(BOSS_HOME-WORLD_RECT.position)*sc,6.0,Color("#c78be8"))
	var pp: Vector2 = data["player"]
	draw_circle(pv.position+(pp-WORLD_RECT.position)*sc,3.5,Color("#8de4f4"))

func _draw_levels() -> void:
	UIArt.glow_title(self,"CHOOSE YOUR REGION",Vector2(640,170),40,UIArt.GOLD,animation_time)
	UIArt.text(self,"Each beacon you restore opens the next region.",Vector2(640,208),15,UIArt.MUTED,1)
	for i in range(LEVELS.size()):
		var r: Rect2 = buttons["level_%d" % i]
		var available := i <= unlocked_level
		var hover := available and r.has_point(mouse_pos)
		if hover:
			r.position.y -= 6.0
		UIArt.box(self,r,"card_locked" if not available else ("card_hover" if hover else "card"))
		var accent: Color = LEVELS[i]["accent"]
		var pv := Rect2(r.position+Vector2(14,14),Vector2(r.size.x-28,96))
		_draw_level_preview(i,pv,available)
		var col := accent if available else Color("#5b6a7e")
		UIArt.text(self,"BOSS" if bool(LEVELS[i]["boss"]) else "REGION %d" % (i+1),Vector2(r.position.x+16,pv.end.y+28),13,col,0,true,false)
		UIArt.text(self,"READY" if available else "LOCKED",Vector2(r.end.x-16,pv.end.y+28),12,Color("#b9e8d7") if available else Color("#5b6a7e"),2,true,false)
		var nm := String(LEVELS[i]["name"])
		UIArt.text(self,nm,Vector2(r.position.x+16,pv.end.y+56),UIArt.fit_size(nm,r.size.x-32,17,12,true),Color("#f1f5f8") if available else Color("#6b7a8f"),0,true)
		UIArt.wrapped(self,String(LEVELS[i]["subtitle"]),Vector2(r.position.x+16,pv.end.y+80),r.size.x-32,13,UIArt.MUTED if available else Color("#4a586b"),0,3)
	_btn("back","BACK")

func _draw_settings() -> void:
	UIArt.box(self,Rect2(390,110,500,540),"panel")
	UIArt.text(self,"SETTINGS",Vector2(640,180),38,UIArt.GOLD,1,true)
	UIArt.text(self,"AUDIO & DISPLAY",Vector2(640,208),13,Color("#8faec4"),1,true,false)
	UIArt.divider(self,640,226,300)
	UIArt.text(self,"MASTER VOLUME",Vector2(450,268),15,UIArt.TEXT,0,true)
	UIArt.text(self,"%d%%" % int(round(master_volume*100.0)),Vector2(830,268),17,UIArt.GOLD,2,true)
	_btn("music_minus","-",false,"",26)
	UIArt.segment_bar(self,Rect2(518,296,242,24),int(round(master_volume*10.0)),10,UIArt.GOLD_DEEP)
	_btn("music_plus","+",false,"",26)
	UIArt.toggle_row(self,buttons.sfx_toggle,"Sound effects",sound_on,_hover("sfx_toggle"),_down("sfx_toggle"))
	UIArt.toggle_row(self,buttons.music_toggle,"Background music",music_on,_hover("music_toggle"),_down("music_toggle"))
	_btn("fullscreen","TOGGLE FULLSCREEN")
	_btn("settings_back","BACK TO MENU")

const GUIDE_TABS := ["GOAL","CONTROLS","CREATURES","ITEMS","HAZARDS"]

func _key_chip(label: String,pos: Vector2) -> float:
	var w := UIArt.text_width(label,14,true) + 22.0
	UIArt.box(self,Rect2(pos,Vector2(w,30)),"chip")
	UIArt.text(self,label,pos + Vector2(w * 0.5,21),14,UIArt.GOLD,1,true,false)
	return w

func _draw_tutorial() -> void:
	UIArt.box(self,Rect2(170,28,940,636),"panel")
	UIArt.text(self,"HOW TO PLAY",Vector2(640,82),34,UIArt.GOLD,1,true)
	UIArt.text(self,"Click a tab, or use the left / right arrow keys",Vector2(640,110),13,Color("#8faec4"),1)
	for i in range(5):
		var r: Rect2 = buttons["tut_%d" % i]
		UIArt.button(self,r,GUIDE_TABS[i],_hover("tut_%d" % i),_down("tut_%d" % i),true,15,i == tut_page,"")
	UIArt.divider(self,640,200,520)
	match tut_page:
		0: _guide_goal()
		1: _guide_controls()
		2: _guide_creatures()
		3: _guide_items()
		_: _guide_hazards()
	_btn("back","BACK TO MENU")

func _guide_goal() -> void:
	var cards := [
		["1  COLLECT", "Gather every glowing light mote in the region. Each one also refills your lantern energy.", 0],
		["2  WAKE THE SEALS", "Stand near each golden seal and press USE. When all are awake, the red gate opens.", 1],
		["3  RELIGHT THE BEACON", "With every mote collected and the gate open, stand at the beacon and press USE.", 2]
	]
	for i in range(3):
		var r := Rect2(208.0 + float(i) * 292.0,220,276,190)
		UIArt.box(self,r,"chip")
		var c := r.position + Vector2(138,52)
		if i == 0:
			UIArt.mote(self,c,16.0,Color("#f4f4d5"))
		elif i == 1:
			draw_circle(c,24,Color(UIArt.GOLD,0.2)); draw_arc(c,22,0,TAU,32,UIArt.GOLD,3.0); draw_circle(c,10,UIArt.GOLD)
		else:
			draw_circle(c + Vector2(0,-4),34,Color("#65d6b0",0.14)); draw_rect(Rect2(c.x-7,c.y-22,14,44),Color("#e7d9a0")); draw_circle(c + Vector2(0,-24),9,Color("#fff2b0"))
		UIArt.text(self,String(cards[i][0]),Vector2(r.position.x + 138,r.position.y + 106),15,UIArt.GOLD,1,true,false)
		UIArt.wrapped(self,String(cards[i][1]),Vector2(r.position.x + 14,r.position.y + 134),248,13,UIArt.TEXT,1,4)
	UIArt.box(self,Rect2(208,426,860,140),"chip")
	UIArt.text(self,"STAYING ALIVE",Vector2(232,452),15,UIArt.GOLD,0,true,false)
	for i in range(3):
		UIArt.lantern(self,Vector2(246.0 + float(i) * 34.0,486),true,animation_time,1.0,UIArt.HP)
	UIArt.wrapped(self,"You have 3 lantern lives. Creatures drain HP; traps, bolts and empty HP cost a life and send you to your checkpoint.",Vector2(340,472),700,14,UIArt.TEXT,0,2)
	UIArt.bar(self,Rect2(232,512,150,12),0.7,Color("#e04545"))
	UIArt.wrapped(self,"Your red HP bar is lantern energy. It slowly fades. Dashing spends it, motes refill it. Run dry and you lose a life.",Vector2(396,508),660,14,UIArt.TEXT,0,2)
	UIArt.text(self,"Stars: finish with 2+ lives and some energy left, and under the par time, for 3.",Vector2(232,552),13,Color("#b9d7df"),0,false,false)

func _guide_controls() -> void:
	UIArt.text(self,"KEYBOARD",Vector2(208,236),16,UIArt.GOLD,0,true,false)
	var rows := [
		[["W","A","S","D"], "MOVE", "Arrow keys work too."],
		[["J","CLICK"], "ATTACK", "Swing your sword. Press again during a swing to combo - the 3rd hit deals double damage."],
		[["E","SPACE"], "USE", "Wake seals, light beacons, strike the Guardian. Hold to carry a crate."],
		[["SHIFT","K"], "ROLL", "Dodge roll - you can't be hit while rolling. Costs a little energy, short cooldown."],
		[["ESC"], "PAUSE", "Pause, resume or restart the level."],
		[["F11"], "FULLSCREEN", "Toggle fullscreen (Alt+Enter also works)."]
	]
	var y := 252.0
	for row in rows:
		var x := 208.0
		for k in row[0]:
			x += _key_chip(String(k),Vector2(x,y)) + 6.0
		UIArt.text(self,String(row[1]),Vector2(366,y + 21),15,UIArt.TEXT,0,true,false)
		UIArt.wrapped(self,String(row[2]),Vector2(480,y + 14),560,14,Color("#b9d7df"),0,2)
		y += 40.0
	UIArt.divider(self,640,500,520)
	UIArt.text(self,"TOUCH / MOBILE",Vector2(208,526),16,UIArt.GOLD,0,true,false)
	UIArt.wrapped(self,"Left thumb: virtual joystick to move.   Right side: USE button.   HIT button attacks, DASH button rolls.   On desktop, left-click attacks and right-click rolls.",Vector2(208,554),860,14,UIArt.TEXT,0,3)

func _guide_creature_row(kind: int,y: float,name: String,body: String,tip: String) -> void:
	var frame := Rect2(208,y,92,80)
	UIArt.box(self,frame,"chip")
	var c := frame.position + frame.size * 0.5 + Vector2(0,2)
	draw_set_transform(c,0.0,Vector2(0.78,0.78) if kind == 3 else Vector2(1.0,1.0))
	if kind == 3:
		CharacterArt.draw_guardian(self,Vector2(0,2),animation_time,false)
	else:
		var tint := Color("#73c8d6") if kind == 0 else (Color("#a94e75") if kind == 1 else Color("#856fbd"))
		CharacterArt.draw_enemy(self,kind,Vector2.ZERO,animation_time + float(kind),Vector2(sin(animation_time),0.0),false,tint)
	draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
	UIArt.text(self,name,Vector2(318,y + 20),17,UIArt.GOLD,0,true,false)
	UIArt.wrapped(self,body,Vector2(318,y + 44),740,14,UIArt.TEXT,0,2)
	UIArt.wrapped(self,"TIP: " + tip,Vector2(318,y + 66),740,13,Color("#8fd9bf"),0,2)

func _guide_creatures() -> void:
	_guide_creature_row(0,214,"SHADOW WISP","Drifts in wide, lazy loops. It never chases you.","Watch the loop, then slip through the gap, or dash past it.")
	_guide_creature_row(1,300,"STALKER","Hunts you for a few seconds, then retreats to its home spot.","Break line of sight behind a wall, or let it retreat and move on.")
	_guide_creature_row(2,386,"SENTINEL","Guards one patch of ground and returns home if lured away.","Walk around its territory, or lure it off and dash by.")
	_guide_creature_row(3,472,"THE GUARDIAN  (final boss)","Fires bolts, then charges a pulse ring and is stunned. Later, the floor erupts under you.","Leave the ring, dash back in and press USE. Pillars block its bolts.")
	UIArt.text(self,"Wisps take 10 HP, stalkers 15, sentinels 20. Swing your sword (J) to defeat them, and clear every room to unlock its door.",Vector2(640,576),13,Color("#b9d7df"),1,false,false)

func _guide_item_cell(pos: Vector2,icon: String,title: String,body: String) -> void:
	UIArt.box(self,Rect2(pos,Vector2(424,84)),"chip")
	var c := pos + Vector2(44,42)
	match icon:
		"mote": UIArt.mote(self,c,13.0,Color("#f4f4d5"))
		"speed": draw_circle(c,22,Color("#78d9f2",0.22)); draw_circle(c,11,Color("#78d9f2"))
		"shield": draw_circle(c,22,Color("#b99aff",0.22)); draw_circle(c,11,Color("#b99aff")); draw_arc(c,17,0,TAU,24,Color("#e6d8ff",0.8),2.0)
		"crate":
			draw_rect(Rect2(c - Vector2(17,17),Vector2(34,34)),Color("#a98558")); draw_rect(Rect2(c - Vector2(17,17),Vector2(34,34)),Color("#3d2a18"),false,2.0)
			draw_line(c - Vector2(13,13),c + Vector2(13,13),Color("#6a4c2c"),3.0); draw_line(c + Vector2(13,-13),c + Vector2(-13,13),Color("#6a4c2c"),3.0)
		"seal": draw_circle(c,22,Color(UIArt.GOLD,0.2)); draw_arc(c,20,0,TAU,32,UIArt.GOLD,3.0); draw_circle(c,8,UIArt.GOLD)
		"checkpoint": draw_arc(c,19,0,TAU,32,Color("#8de4f4"),3.0); draw_circle(c,19,Color("#8de4f4",0.12))
		"secret": UIArt.mote(self,c,13.0,Color("#f6c96b"))
		"plate": draw_rect(Rect2(c - Vector2(18,12),Vector2(36,24)),Color("#6e5a2e")); draw_rect(Rect2(c - Vector2(18,12),Vector2(36,24)),UIArt.GOLD,false,2.0)
	UIArt.text(self,title,pos + Vector2(88,22),15,UIArt.GOLD,0,true,false)
	UIArt.wrapped(self,body,pos + Vector2(88,42),324,12,UIArt.TEXT,0,3)

func _guide_items() -> void:
	var cells := [
		["mote","LIGHT MOTE","Collect them all to unlock the beacon. Each refills lantern energy. They drift toward you when close."],
		["secret","SECRET MEMORY","A hidden golden mote off the main path. Worth 300 bonus points."],
		["speed","SPEED BOOST (blue)","Move faster for 7 seconds. Great for beating vents and the par time."],
		["shield","SHIELD (purple)","Absorbs the next hit you take, for up to 8 seconds."],
		["crate","CRATE","Push it, or hold USE to carry it and let go to put it down. Slows you a little while carried."],
		["plate","PRESSURE PLATE","A square marker that only the crate can press. Needed to open the gate."],
		["seal","GOLDEN SEAL","Press USE next to it. Wake every seal to open the red gate."],
		["checkpoint","CHECKPOINT","Touch it to save your respawn spot after a hit."]
	]
	for i in range(cells.size()):
		var col := i % 2
		var row := i / 2
		_guide_item_cell(Vector2(208.0 + float(col) * 436.0,214.0 + float(row) * 90.0),String(cells[i][0]),String(cells[i][1]),String(cells[i][2]))

func _guide_hazards() -> void:
	var cells := [
		["vent","SHADOW VENT","Safe, then flashes orange, then erupts. Cross only while it is dark."],
		["mud","MUD","Slows you to about half speed. Go around it when you can."],
		["mover","MOVING BLOCK","Slides back and forth. Touching it costs a life. Time your crossing."],
		["wall","WALLS","Solid stone. You, enemies and boss bolts cannot pass through."],
		["gate","RED GATE","Blocks the way until every seal is awake."],
		["pulse","GUARDIAN PULSE","A purple ring grows around the boss. Get out of it, then strike while it is stunned."]
	]
	for i in range(cells.size()):
		var col := i % 2
		var row := i / 2
		var pos := Vector2(208.0 + float(col) * 436.0,216.0 + float(row) * 96.0)
		UIArt.box(self,Rect2(pos,Vector2(424,86)),"chip")
		var c := pos + Vector2(44,43)
		match String(cells[i][0]):
			"vent":
				draw_circle(c,22,Color("#1a0f10")); draw_arc(c,22,0,TAU,32,Color("#e9904f"),3.0)
				if fmod(animation_time,2.4) > 1.4:
					draw_circle(c,18,Color("#ff9a4a",0.5 + 0.4 * sin(animation_time * 10.0)))
			"mud":
				draw_rect(Rect2(c - Vector2(24,16),Vector2(48,32)),Color(0.20,0.15,0.08,0.9)); draw_rect(Rect2(c - Vector2(24,16),Vector2(48,32)),Color("#6b5530"),false,2.0)
			"mover":
				var mx := sin(animation_time * 2.0) * 8.0
				draw_rect(Rect2(c + Vector2(mx - 16,-16),Vector2(32,32)),Color("#3f8d9a")); draw_rect(Rect2(c + Vector2(mx - 16,-16),Vector2(32,32)),Color("#bfe9ff"),false,2.0)
			"wall":
				draw_rect(Rect2(c - Vector2(24,14),Vector2(48,28)),Color("#5a6f68")); draw_rect(Rect2(c - Vector2(24,14),Vector2(48,3)),Color("#a8c2b8"))
			"gate":
				draw_rect(Rect2(c - Vector2(14,24),Vector2(28,48)),Color("#b66d65")); draw_rect(Rect2(c - Vector2(14,24),Vector2(28,48)),Color("#f4c96b"),false,2.0)
			_:
				draw_arc(c,24,0,TAU,40,Color("#ef9df1",0.9),3.0); draw_circle(c,24,Color("#dc83e8",0.12))
		UIArt.text(self,String(cells[i][1]),pos + Vector2(88,26),15,UIArt.GOLD,0,true,false)
		UIArt.wrapped(self,String(cells[i][2]),pos + Vector2(88,46),324,12,UIArt.TEXT,0,3)
	UIArt.text(self,"TIP: dashing makes you untouchable for a moment, so it can carry you through a danger.",Vector2(640,540),13,Color("#8fd9bf"),1,false,false)

func _draw_story() -> void:
	UIArt.box(self,Rect2(270,125,740,470),"panel")
	UIArt.text(self,"WHEN THE LAST LIGHT FELL",Vector2(640,200),UIArt.fit_size("WHEN THE LAST LIGHT FELL",660,36,24,true),UIArt.GOLD,1,true)
	UIArt.divider(self,640,224,360)
	UIArt.wrapped(self,"The old beacons once connected every living place. When their flames faded, the shadows crossed the land.",Vector2(320,268),640,19,UIArt.TEXT,1)
	UIArt.wrapped(self,"You are the Lantern Keeper. Gather the scattered motes, restore every beacon, and bring dawn back to the world.",Vector2(320,352),640,19,Color("#b9d7df"),1)
	UIArt.text(self,"Every light you recover makes the next path possible.",Vector2(640,446),15,Color("#8faec4"),1)
	_btn("story_continue","BEGIN THE JOURNEY",true)

func _draw_credits() -> void:
	UIArt.box(self,Rect2(330,110,620,550),"panel")
	UIArt.text(self,"CREDITS",Vector2(640,180),42,UIArt.GOLD,1,true)
	UIArt.divider(self,640,204,300)
	UIArt.text(self,"LANTERN KEEPER",Vector2(640,262),26,UIArt.TEXT,1,true)
	UIArt.text(self,"A small adventure about carrying light through the dark.",Vector2(640,304),16,Color("#b9d7df"),1)
	UIArt.text(self,"Design, programming, and game direction",Vector2(640,380),15,Color("#8faec4"),1)
	UIArt.text(self,"Enrique Ray Rodriguez",Vector2(640,410),21,UIArt.GOLD,1,true)
	UIArt.text(self,"Ian Dane Saya-ang",Vector2(640,440),21,UIArt.GOLD,1,true)
	UIArt.text(self,"Thank you for playing.",Vector2(640,492),19,UIArt.TEXT,1)
	UIArt.lantern(self,Vector2(640,540),true,animation_time,1.4)
	_btn("back","BACK TO MENU")

func _draw_world() -> void:
	var data: Dictionary = room_data
	if room_index < room_count - 1:
		_draw_dungeon_floor()
	else:
		EnvironmentArt.draw_environment(self, level_index, WORLD_RECT, data["accent"], ambient_phase)
	for zone in mud_zones:
		draw_style_box(UIArt.fill_style(Color(0.10,0.14,0.07,0.80)),zone)
		draw_rect(zone,Color(data["accent"],0.22),false,2.0)
		for k in range(3):
			var rp := zone.position + Vector2(zone.size.x * (0.2 + 0.3 * float(k)),zone.size.y * (0.35 + 0.25 * float(k % 2)))
			draw_arc(rp,8.0 + sin(animation_time * 1.6 + float(k)) * 4.0,0,TAU,20,Color(data["accent"],0.20),2.0)
	for wall in walls:
		# Raised stone block: drop shadow, dark front face, light top face, bright rim. Clearly solid and unlike the void.
		var wall_col: Color = EnvironmentArt.wall_color(level_index)
		draw_rect(Rect2(wall.position + Vector2(6,8),wall.size),Color(0,0,0,0.38))
		draw_rect(wall,wall_col.darkened(0.45))
		draw_rect(Rect2(wall.position,Vector2(wall.size.x,wall.size.y - 8.0 if wall.size.y > 16.0 else wall.size.y)),wall_col)
		draw_rect(Rect2(wall.position,Vector2(wall.size.x,3)),wall_col.lightened(0.35))
		draw_rect(wall,wall_col.lightened(0.2),false,2.0)
		var step := 36.0
		var bx := wall.position.x + step
		while bx < wall.end.x - 4.0:
			draw_line(Vector2(bx,wall.position.y + 3.0),Vector2(bx,wall.end.y - 3.0),Color(0,0,0,0.18),1.5)
			bx += step
	for mote in motes:
		var mote_pulse := 1.0 + sin(animation_time * 3.0 + mote.x * 0.01) * 0.16
		var mp: Vector2 = mote + Vector2(0,sin(animation_time * 2.4 + mote.x * 0.02) * 4.0)
		draw_circle(mp + Vector2(0,16),6.0,Color(0,0,0.03,0.25))
		draw_circle(mp,20 * mote_pulse,Color(data["accent"],0.12)); draw_circle(mp,10 * mote_pulse,data["accent"])
		draw_colored_polygon(PackedVector2Array([mp+Vector2(0,-15),mp+Vector2(9,0),mp+Vector2(0,15),mp+Vector2(-9,0)]),Color("#f4f4d5"))
		var tw := maxf(0.0,sin(animation_time * 2.0 + mote.y * 0.05))
		if tw > 0.7:
			var tl := (tw - 0.7) * 40.0
			draw_line(mp+Vector2(-tl,0),mp+Vector2(tl,0),Color("#fff8d8",0.8),1.5); draw_line(mp+Vector2(0,-tl),mp+Vector2(0,tl),Color("#fff8d8",0.8),1.5)
	# Puzzle gate and region-specific switches / pressure plate.
	if not gate_rect.has_area():
		pass
	elif not gate_open:
		draw_rect(gate_rect,Color("#b66d65"))
		draw_rect(gate_rect,Color("#f4c96b"),false,2.0)
	else:
		draw_rect(gate_rect,Color(0.4,0.8,0.65,0.12))
	for switch_index in range(switch_positions.size()):
		var seal_color := Color("#65d6b0") if switch_activated[switch_index] else Color("#f4c96b")
		if crate_plate and switch_index == 0:
			var plate_pos := switch_positions[0]
			draw_rect(Rect2(plate_pos - Vector2(28,28),Vector2(56,56)),Color(seal_color,0.20))
			draw_rect(Rect2(plate_pos - Vector2(28,28),Vector2(56,56)),seal_color,false,3.0)
			draw_rect(Rect2(plate_pos - Vector2(14,14),Vector2(28,28)),seal_color,false,2.0)
			continue
		draw_circle(switch_positions[switch_index],25,Color(seal_color,0.20))
		draw_circle(switch_positions[switch_index],12,seal_color)
		draw_arc(switch_positions[switch_index],31,0,TAU,32,seal_color,2.0)
	# Checkpoint marker is placed at a deliberate route location, not at the beacon.
	draw_circle(checkpoint_target,25,Color("#8de4f4",0.12))
	draw_arc(checkpoint_target,19,0,TAU,32,Color("#8de4f4",0.8),2.0)
	_center_text("CHECKPOINT",checkpoint_target+Vector2(0,-30),13,Color("#a9e9f5"))
	if not secret_mote_found:
		var secret_alpha := 0.18 if player_pos.distance_to(secret_mote_pos) > 110.0 else 0.9
		draw_circle(secret_mote_pos,13,Color("#f6c96b",secret_alpha))
		if secret_alpha > 0.5:
			draw_circle(secret_mote_pos,5,Color("#fff0b0"))
	for mover_index in range(mover_pos.size()):
		var mr := _mover_rect(mover_index)
		var mc := mover_pos[mover_index]
		draw_rect(mr,Color("#4c9db5"))
		draw_rect(Rect2(mc-mr.size*0.5+Vector2(6,6),mr.size-Vector2(12,12)),Color("#8de4f4"),false,2.0)
		draw_circle(mc,36,Color("#71c9ee",0.12))
	for vent in data["vents"]:
		var vd: Dictionary = vent
		var vp: Vector2 = vd["pos"]
		var vr: float = float(vd["r"])
		var vs := _vent_state(float(vd["offset"]))
		draw_circle(vp,vr+6.0,Color(0.02,0.01,0.02,0.45))
		draw_arc(vp,vr,0,TAU,32,Color("#6b4637"),3.0)
		if vs == 1:
			var flash := 0.45 + 0.4 * sin(animation_time * 28.0)
			draw_circle(vp,vr,Color("#ff9a5c",0.30 * flash))
			draw_arc(vp,vr,0,TAU,32,Color("#ffb27a",0.9),3.0)
		elif vs == 2:
			draw_circle(vp,vr+12.0,Color("#ff7a3c",0.22))
			draw_circle(vp,vr,Color("#ff9a5c",0.88))
			draw_circle(vp,vr*0.55,Color("#ffe3a8"))
	if room_index < room_count - 1:
		_draw_dungeon_frame()
		_draw_room_doors(data["accent"])
	for pot in pots:
		_draw_pot(pot)
	for orb in orbs:
		var obp: Vector2 = Vector2(orb["pos"]) + Vector2(0,sin(float(orb["t"]) * 5.0) * 3.0 - 6.0)
		draw_circle(obp,13.0,Color("#ff6b6b",0.18))
		_draw_heart(obp,7.0,Color("#ff6b6b"))
	if crate_active:
		_draw_crate()
	for item in powerups:
		var power_color := Color("#78d9f2") if item["kind"] == "speed" else Color("#b99aff")
		draw_circle(item["pos"],19,Color(power_color,0.22))
		draw_circle(item["pos"],10,power_color)
	if is_boss:
		if boss_corrupted and guardian_health > 0:
			draw_rect(WORLD_RECT,Color(0.16,0.0,0.05,0.35))
		var arena_pulse := 0.5 + 0.5 * sin(animation_time * 1.5)
		draw_arc(beacon_pos,150.0,0,TAU,64,Color("#c78be8",0.10 + 0.10 * arena_pulse),3.0)
		draw_arc(beacon_pos,128.0,animation_time * 0.3,animation_time * 0.3 + TAU * 0.75,40,Color("#f6c96b",0.12),2.0)
	for enemy_index in range(hazards.size()):
		if not hazard_alive[enemy_index]:
			continue
		var hazard_ground: Vector2 = hazards[enemy_index]
		var enemy_kind := enemy_index % 3
		var bob_amp := 5.0 if enemy_kind == 0 else (2.5 if enemy_kind == 1 else 1.2)
		var bob := sin(animation_time * (3.0 + float(enemy_kind)) + float(enemy_index) * 1.7) * bob_amp
		var hazard := hazard_ground + Vector2(0,bob)
		var enemy_tint := Color("#73c8d6") if enemy_kind == 0 else (Color("#a94e75") if enemy_kind == 1 else Color("#856fbd"))
		var to_player := player_pos - hazard_ground
		var look := to_player.normalized() * 2.4 if to_player.length() > 1.0 else Vector2.ZERO
		var blink := fmod(animation_time + float(enemy_index) * 1.3,3.4) > 3.25
		# Ground shadow shrinks as the creature floats higher.
		var sh := 1.0 - bob / 40.0
		var shadow := PackedVector2Array()
		for si in range(16):
			var ang := TAU * float(si) / 16.0
			shadow.append(hazard_ground + Vector2(0,22) + Vector2(cos(ang) * 17.0 * sh,sin(ang) * 6.0 * sh))
		draw_colored_polygon(shadow,Color(0.0,0.0,0.03,0.38))
		CharacterArt.draw_enemy(self,enemy_kind,hazard,animation_time + float(enemy_index),look,blink,enemy_tint.lerp(Color.WHITE,hazard_flash[enemy_index]))
		if hazard_flash[enemy_index] > 0.0:
			draw_circle(hazard,22.0,Color(1.0,1.0,1.0,hazard_flash[enemy_index] * 0.6))
		var max_hp := int(ENEMY_HP[enemy_kind])
		if hazard_hp[enemy_index] < max_hp:
			UIArt.bar(self,Rect2(hazard.x - 18.0,hazard.y - 40.0,36,5),float(hazard_hp[enemy_index]) / float(max_hp),Color("#ed7c91"))
	for pool in pools:
		var pool_pos: Vector2 = pool["pos"]
		var grow := clampf((POOL_TIME - float(pool["t"])) / POOL_WARNING,0.0,1.0)
		var pool_alpha := clampf(float(pool["t"]) / 0.6,0.0,1.0)
		draw_circle(pool_pos,POOL_RADIUS * grow,Color(0.07,0.0,0.04,0.85 * pool_alpha))
		draw_arc(pool_pos,POOL_RADIUS,0,TAU,36,Color("#e0485f",0.8 * pool_alpha),2.0)
	for ember in embers:
		UIArt.mote(self,ember + Vector2(0,sin(animation_time * 3.0) * 3.0),11.0,Color("#fff1bd"))
	for e in eruptions:
		var ep: Vector2 = e["pos"]
		var fill := 1.0 - clampf(float(e["t"]) / ERUPTION_WARNING,0.0,1.0)
		draw_circle(ep,ERUPTION_RADIUS * fill,Color("#dc83e8",0.28))
		draw_arc(ep,ERUPTION_RADIUS,0,TAU,40,Color("#ef9df1",0.9),2.0)
	if is_boss and guardian_health > 0:
		CharacterArt.draw_guardian(self,guardian_pos + Vector2(0,sin(animation_time * 2.0) * 3.0),animation_time,guardian_vulnerable_timer > 0.0,1.0 if boss_corrupted else 0.0)
		var gp := guardian_pos + Vector2(0,sin(animation_time * 2.0) * 3.0)
		var bar_y := -74.0 if gp.y > 205.0 else 52.0
		UIArt.bar(self,Rect2(gp.x - 46.0,gp.y + bar_y,92,10),float(guardian_health) / 3.0,Color("#e0485f") if boss_corrupted else Color("#d29bf0"))
		_center_text("CORRUPTED GUARDIAN" if boss_corrupted else "GUARDIAN",gp + Vector2(0,bar_y - 6.0),12,Color("#f5dca2"))
		if guardian_vulnerable_timer > 0.0:
			var near := player_pos.distance_to(guardian_pos) < 112.0
			draw_arc(gp,112.0,0,TAU,48,Color("#f4c96b",0.8 if near else 0.35),3.0)
			_center_text("STRIKE!  attack or USE" if near else "OPEN - get close!",gp + Vector2(0,82 if gp.y <= 205.0 else 64),15,Color("#fff0b0"))
		if guardian_warning_timer > 0.0:
			draw_circle(guardian_pos,guardian_attack_radius,Color("#dc83e8",0.10))
			draw_arc(guardian_pos,guardian_attack_radius,0,TAU,64,Color("#ef9df1",0.9),3.0)
			_center_text("MOVE AWAY!",guardian_pos+Vector2(0,72),16,Color("#ffd0f2"))
		elif guardian_vulnerable_timer > 0.0:
			draw_circle(guardian_pos,58,Color("#f4d98b",0.18))
	elif is_boss and boss_corrupted:
		CharacterArt.draw_guardian(self,beacon_pos + Vector2(-115,20),animation_time,true)
	for bolt in bolts:
		var bp: Vector2 = bolt["pos"]
		var bv: Vector2 = bolt["vel"]
		var tail := bp - bv.normalized() * 16.0
		draw_line(tail,bp,Color("#8a52c8",0.55),7.0)
		draw_circle(bp,11.0,Color("#b07ae0",0.25))
		draw_circle(bp,6.5,Color("#d9b3ff"))
		draw_circle(bp,3.0,Color("#fff0ff"))
	draw_circle(beacon_pos,64,Color(data["accent"],0.10)); draw_circle(beacon_pos,39,Color(data["accent"],0.18))
	draw_arc(beacon_pos,30,0,TAU,48,data["accent"],4.0)
	draw_rect(Rect2(beacon_pos.x-9,beacon_pos.y-30,18,60),Color("#e7d9a0")); draw_circle(beacon_pos+Vector2(0,-27),10,Color("#fff2b0"))
	draw_circle(beacon_pos, 72 + sin(animation_time * 2.5) * 5.0, Color(data["accent"], 0.045))
	if dash_timer > 0.0:
		var spin := (1.0 - dash_timer / DASH_TIME) * TAU * (1.0 if dash_dir.x >= 0.0 else -1.0)
		var shake_now := _shake_offset() + Vector2(room_slide,0.0)
		draw_set_transform(shake_now + player_pos,spin,Vector2(1.0,0.85))
		CharacterArt.draw_player(self, Vector2.ZERO, player_moving, animation_time, false, shield_timer > 0.0)
		draw_set_transform(shake_now,0.0,Vector2.ONE)
	else:
		CharacterArt.draw_player(self, player_pos, player_moving, animation_time, hazard_invulnerability > 0.0, shield_timer > 0.0)
	_draw_swing()
	_draw_particles()
	_draw_juice()
	_draw_mobile_controls()

func _tile_hash(x: int,y: int) -> float:
	return fposmod(sin(float(x) * 12.9898 + float(y) * 78.233 + float(level_index) * 3.1) * 43758.5453,1.0)

func _draw_dungeon_floor() -> void:
	var stone := EnvironmentArt.wall_color(level_index).darkened(0.62)
	draw_rect(WORLD_RECT,stone.darkened(0.35))
	var tile := 48.0
	var cols := int(ceil(WORLD_RECT.size.x / tile))
	var rows := int(ceil(WORLD_RECT.size.y / tile))
	for ty in range(rows):
		var shift := tile * 0.5 if ty % 2 == 1 else 0.0
		for tx in range(-1,cols + 1):
			var r := Rect2(WORLD_RECT.position + Vector2(float(tx) * tile + shift,float(ty) * tile),Vector2(tile,tile)).grow(-1.5).intersection(WORLD_RECT)
			if r.size.x <= 0.0 or r.size.y <= 0.0:
				continue
			var h := _tile_hash(tx,ty)
			draw_rect(r,stone.lightened(h * 0.10) if h > 0.5 else stone.darkened((0.5 - h) * 0.18))
			draw_rect(Rect2(r.position,Vector2(r.size.x,2.0)),Color(1,1,1,0.05))
			if h > 0.88:
				var c := r.get_center()
				draw_polyline(PackedVector2Array([c + Vector2(-12,-8),c + Vector2(-3,-1),c + Vector2(2,-4),c + Vector2(11,7)]),Color(0,0,0,0.35),1.5)
			elif h < 0.07:
				draw_circle(r.position + Vector2(10,r.size.y - 8),7.0,Color("#3f5a2c",0.55))
				draw_circle(r.position + Vector2(18,r.size.y - 5),5.0,Color("#4f6e34",0.45))
	var accent: Color = LEVELS[level_index]["accent"]
	draw_arc(WORLD_RECT.get_center(),70.0,0,TAU,48,Color(accent,0.08),3.0)
	draw_arc(WORLD_RECT.get_center(),52.0,ambient_phase * 0.2,ambient_phase * 0.2 + TAU * 0.6,32,Color(accent,0.06),2.0)

func _draw_dungeon_frame() -> void:
	var stone := EnvironmentArt.wall_color(level_index)
	var band := 20.0
	var top := Rect2(WORLD_RECT.position,Vector2(WORLD_RECT.size.x,band))
	var bottom := Rect2(Vector2(WORLD_RECT.position.x,WORLD_RECT.end.y - band * 0.6),Vector2(WORLD_RECT.size.x,band * 0.6))
	var left := Rect2(WORLD_RECT.position,Vector2(band,WORLD_RECT.size.y))
	var right := Rect2(Vector2(WORLD_RECT.end.x - band,WORLD_RECT.position.y),Vector2(band,WORLD_RECT.size.y))
	for side in [left,right,bottom]:
		draw_rect(side,stone.darkened(0.45))
	draw_rect(top,stone.darkened(0.25))
	var bw := 40.0
	for row in range(2):
		var y := top.position.y + float(row) * 10.0
		var off := bw * 0.5 if row == 1 else 0.0
		var bx := top.position.x - off
		while bx < top.end.x:
			var brick := Rect2(Vector2(bx,y),Vector2(bw,10)).grow(-1.0).intersection(top)
			if brick.size.x > 0.0:
				draw_rect(brick,stone.darkened(0.1) if int(bx / bw) % 3 == 0 else stone.darkened(0.2))
			bx += bw
	draw_rect(Rect2(top.position.x,top.end.y,top.size.x,6),Color(0,0,0,0.35))
	draw_rect(Rect2(left.end.x,top.end.y,6,WORLD_RECT.size.y - band),Color(0,0,0,0.25))
	draw_rect(Rect2(right.position.x - 6.0,top.end.y,6,WORLD_RECT.size.y - band),Color(0,0,0,0.25))
	for tx: float in ROOM_TORCHES:
		var tp := Vector2(tx,top.position.y + 8.0)
		var flick := 1.0 + 0.12 * sin(animation_time * 11.0 + tx) + 0.06 * sin(animation_time * 17.0 + tx * 0.3)
		draw_circle(tp + Vector2(0,22),70.0 * flick,Color(1.0,0.62,0.25,0.06))
		draw_circle(tp + Vector2(0,10),34.0 * flick,Color(1.0,0.7,0.3,0.12))
		draw_rect(Rect2(tp + Vector2(-4,0),Vector2(8,14)),Color("#4a3426"))
		draw_rect(Rect2(tp + Vector2(-7,-2),Vector2(14,4)),Color("#6b4a36"))
		draw_colored_polygon(PackedVector2Array([tp + Vector2(-6,-2),tp + Vector2(0,-14.0 * flick),tp + Vector2(6,-2)]),Color("#ff9a3c"))
		draw_colored_polygon(PackedVector2Array([tp + Vector2(-3,-2),tp + Vector2(0,-8.0 * flick),tp + Vector2(3,-2)]),Color("#ffe49a"))

func _draw_pot(at: Vector2) -> void:
	var shadow := PackedVector2Array()
	for k in range(12):
		var a := TAU * float(k) / 12.0
		shadow.append(at + Vector2(cos(a) * 15.0,10.0 + sin(a) * 5.0))
	draw_colored_polygon(shadow,Color(0,0,0,0.35))
	var body := PackedVector2Array()
	for k in range(16):
		var a := TAU * float(k) / 16.0
		body.append(at + Vector2(cos(a) * 13.0,sin(a) * 12.0))
	draw_colored_polygon(body,Color("#a8653d"))
	draw_polyline(body + PackedVector2Array([body[0]]),Color("#3d2416"),2.0)
	draw_rect(Rect2(at + Vector2(-8,-17),Vector2(16,6)),Color("#8a4f2e"))
	draw_rect(Rect2(at + Vector2(-8,-17),Vector2(16,6)),Color("#3d2416"),false,1.5)
	draw_line(at + Vector2(-11,0),at + Vector2(11,0),Color("#e2b07a",0.6),2.0)
	draw_circle(at + Vector2(-5,-4),3.0,Color(1,1,1,0.25))

func _draw_room_doors(accent: Color) -> void:
	for side: int in [0,1]:
		var x: float = WORLD_RECT.position.x if side == 0 else WORLD_RECT.end.x - 22.0
		var gap := Rect2(x,ROOM_DOOR_Y - 46.0,22,92)
		var stone := EnvironmentArt.wall_color(level_index)
		draw_rect(Rect2(gap.position + Vector2(-6,-14),Vector2(34,14)),stone.lightened(0.15))
		draw_rect(Rect2(gap.position + Vector2(-6,gap.size.y),Vector2(34,14)),stone.darkened(0.2))
		draw_rect(gap,Color(0.01,0.01,0.03,0.92))
		var open: bool = side == 1 and room_cleared
		if open:
			var glow := 0.5 + 0.5 * sin(animation_time * 4.0)
			draw_rect(gap,Color(accent,0.25 + 0.25 * glow))
			for c in range(3):
				var cx := gap.position.x - 34.0 - float(c) * 18.0 + fposmod(animation_time * 30.0,18.0)
				draw_polyline(PackedVector2Array([Vector2(cx,ROOM_DOOR_Y - 10.0),Vector2(cx + 9.0,ROOM_DOOR_Y),Vector2(cx,ROOM_DOOR_Y + 10.0)]),Color(accent,0.5 + 0.4 * glow),3.0)
		else:
			for b in range(4):
				var by := gap.position.y + 10.0 + float(b) * 24.0
				draw_line(Vector2(gap.position.x,by),Vector2(gap.end.x,by),Color("#7a2a3a"),4.0)
			draw_line(gap.position + Vector2(11,0),Vector2(gap.position.x + 11,gap.end.y),Color("#a3404f"),3.0)

func _draw_room_map() -> void:
	if room_count <= 1 or state != "playing" and state != "paused" and state != "dialogue":
		return
	var origin := Vector2(60,124)
	var accent: Color = LEVELS[level_index]["accent"]
	for r in range(room_count):
		var cell := Rect2(origin + Vector2(float(r) * 30.0,0),Vector2(20,14))
		if r > 0:
			draw_line(cell.position + Vector2(-10,7),cell.position + Vector2(0,7),Color(accent,0.5),2.0)
		var col := Color(0.05,0.07,0.12,0.85)
		if r < room_index or (r == room_index and room_cleared):
			col = Color(UIArt.MINT,0.75)
		if r == room_index:
			col = UIArt.GOLD if not room_cleared else UIArt.MINT
		draw_rect(cell,col)
		draw_rect(cell,Color(accent,0.8),false,1.5)
		if r == room_count - 1:
			draw_circle(cell.get_center(),3.0,Color("#fff2b0"))

func _draw_save_flash() -> void:
	if save_flash_t <= 0.0 or state != "playing":
		return
	var a := clampf(save_flash_t / 0.5,0.0,1.0)
	var spin := animation_time * 6.0
	var c := Vector2(1236,128)
	draw_arc(c,8.0,spin,spin + TAU * 0.7,16,Color(UIArt.GOLD,a),2.5)
	UIArt.text(self,"PROGRESS SAVED",c + Vector2(-16,5),12,Color(UIArt.GOLD,a),2,true,false)

func _draw_action_slots() -> void:
	if state != "playing" or DisplayServer.is_touchscreen_available():
		return
	var base := Vector2(56,636)
	var slots := [["J","SWORD",1.0 - attack_timer / ATTACK_TIME if attack_timer > 0.0 else 1.0,Color("#fff1bd")],["SHIFT","ROLL",1.0 - dash_cooldown / DASH_COOLDOWN,Color("#9fdcf5")]]
	for i in range(slots.size()):
		var r := Rect2(base + Vector2(float(i) * 66.0,0),Vector2(58,34))
		UIArt.box(self,r,"chip")
		var ready_k: float = slots[i][2]
		var tint: Color = slots[i][3]
		draw_rect(Rect2(r.position.x + 4.0,r.end.y - 6.0,(r.size.x - 8.0) * ready_k,3.0),Color(tint,0.9))
		UIArt.text(self,String(slots[i][1]),r.position + Vector2(29,15),10,tint,1,true,false)
		UIArt.text(self,String(slots[i][0]),r.position + Vector2(29,27),9,UIArt.MUTED,1,false,false)

func _draw_room_banner() -> void:
	if room_banner_t <= 0.0 or room_count <= 1 or state != "playing":
		return
	var a := clampf(room_banner_t / 0.5,0.0,1.0) * clampf((2.2 - room_banner_t) / 0.3,0.0,1.0)
	var label := "BEACON CHAMBER" if room_index >= room_count - 1 else "ROOM %d" % (room_index + 1)
	var accent: Color = LEVELS[level_index]["accent"]
	draw_rect(Rect2(0,300,1280,70),Color(0.02,0.03,0.07,0.55 * a))
	draw_rect(Rect2(0,300,1280,2),Color(accent,0.7 * a))
	draw_rect(Rect2(0,368,1280,2),Color(accent,0.7 * a))
	UIArt.text(self,label,Vector2(640,346),30,Color(UIArt.GOLD,a),1,true)

func _draw_vignette() -> void:
	var edge := 90.0
	for k in range(6):
		var t := float(k) / 6.0
		var inset := edge * t
		draw_rect(Rect2(WORLD_RECT.position + Vector2(inset,inset),WORLD_RECT.size - Vector2(inset,inset) * 2.0),Color(0.02,0.01,0.0,0.07 * (1.0 - t)),false,edge / 6.0)
	draw_rect(WORLD_RECT,Color(1.0,0.72,0.4,0.035))

func _draw_swing() -> void:
	if attack_timer <= 0.0:
		return
	var k := 1.0 - attack_timer / ATTACK_TIME
	var finisher := attack_combo == 2
	var radius := ATTACK_RANGE * (1.15 if finisher else 1.0)
	var base_angle := attack_dir.angle()
	var sweep := 1.25
	var side := -1.0 if attack_combo == 1 else 1.0
	var arc_from := base_angle - sweep * side
	var arc_to := arc_from + sweep * 2.0 * side * minf(1.0,k * 1.6)
	var col := Color("#f6c96b") if finisher else Color("#fff1bd")
	var alpha := 1.0 - k
	var center := player_pos + Vector2(0,-6)
	draw_arc(center,radius,minf(arc_from,arc_to),maxf(arc_from,arc_to),20,Color(col,alpha * 0.9),9.0 if finisher else 6.0)
	draw_arc(center,radius - 10.0,minf(arc_from,arc_to),maxf(arc_from,arc_to),20,Color(col,alpha * 0.35),5.0)
	var blade_dir := Vector2.RIGHT.rotated(arc_to)
	var hilt := center + blade_dir * 14.0
	var tip := center + blade_dir * (radius - 4.0)
	draw_line(hilt,tip,Color("#2a2030"),8.0)
	draw_line(hilt,tip,Color("#dfe8f0"),5.0)
	draw_line(hilt + blade_dir * 4.0,tip - blade_dir * 4.0,Color(1,1,1,0.9),1.5)
	var guard := blade_dir.orthogonal() * 9.0
	draw_line(hilt - guard,hilt + guard,Color("#f2c46d"),4.0)
	draw_line(center + blade_dir * 4.0,hilt,Color("#6b4a36"),4.0)

func _draw_particles() -> void:
	for particle in particles:
		var alpha := clampf(float(particle["life"]) / maxf(0.01, float(particle["max_life"])), 0.0, 1.0)
		var tint: Color = particle["color"]
		tint.a = alpha
		draw_circle(particle["pos"], float(particle["size"]) * alpha, tint)

func _draw_mobile_controls() -> void:
	if state != "playing" or not DisplayServer.is_touchscreen_available(): return
	var jc := Vector2(165,575)
	draw_circle(jc,78,Color(0.02,0.04,0.08,0.38))
	draw_arc(jc,78,0,TAU,56,Color(0.75,0.85,0.92,0.45),3.0)
	var knob := jc+touch_vector*38.0
	draw_circle(knob,28,Color(0.96,0.85,0.55,0.38))
	draw_arc(knob,28,0,TAU,32,Color(1.0,0.93,0.7,0.7),2.0)
	var ac := Vector2(1090,590)
	draw_circle(ac,62,Color(0.96,0.85,0.55,0.16))
	draw_arc(ac,62,0,TAU,56,Color(UIArt.GOLD,0.75),3.0)
	UIArt.text(self,"ACT",ac+Vector2(0,7),20,Color("#fff1bd"),1,true)
	draw_circle(ATTACK_BUTTON,46,Color(0.96,0.6,0.55,0.14))
	draw_arc(ATTACK_BUTTON,46,0,TAU,48,Color("#ed7c91",0.8),3.0)
	UIArt.text(self,"HIT",ATTACK_BUTTON+Vector2(0,6),16,Color("#ffd6dc"),1,true)
	var is_ready := dash_cooldown <= 0.0 and lantern_energy > DASH_COST
	draw_circle(DASH_BUTTON,46,Color(0.5,0.8,0.95,0.14))
	draw_arc(DASH_BUTTON,46,0,TAU,48,Color("#9fdcf5",0.8 if ready else 0.3),3.0)
	UIArt.text(self,"DASH",DASH_BUTTON+Vector2(0,6),16,Color("#d6f1ff") if is_ready else Color("#6f8799"),1,true)

func _draw_hud() -> void:
	var data: Dictionary = room_data
	var accent: Color = data["accent"]

	# Top band: everything below y=105 belongs to the playfield.
	draw_rect(Rect2(0,0,1280,105),Color(0.02,0.035,0.075,0.97))
	draw_rect(Rect2(0,101,1280,2),Color(accent,0.12))
	draw_rect(Rect2(0,103,1280,2),Color(accent,0.60))

	# Left card: motes, lives, dash, and the big red health bar (lantern energy).
	UIArt.box(self,Rect2(14,6,332,92),"panel")
	UIArt.mote(self,Vector2(36,24),7.0)
	UIArt.text(self,"GUARDIAN SEALS" if is_boss else "LIGHT MOTES",Vector2(52,29),12,UIArt.MUTED,0,true,false)
	UIArt.text(self,"%d / 3" % (3-guardian_health) if is_boss else "%d / %d" % [collected,total_motes],Vector2(334,32),22,UIArt.GOLD,2,true)
	for i in range(maxi(3,lives)):
		UIArt.lantern(self,Vector2(36.0+float(i)*26.0,50),i < lives,animation_time,0.8,UIArt.HP)
	var dash_ready := dash_cooldown <= 0.0 and lantern_energy > DASH_COST
	UIArt.text(self,"DASH",Vector2(132,54),11,Color("#9fdcf5") if dash_ready else UIArt.MUTED,0,true,false)
	UIArt.bar(self,Rect2(168,44,166,12),1.0 - dash_cooldown / DASH_COOLDOWN,Color("#9fdcf5") if dash_ready else Color("#4b6b80"))
	var low := lantern_energy <= 30.0
	var pulse := 0.5+0.5*sin(animation_time*8.0)
	var hp_col := Color("#b52626").lerp(Color("#ff5a50"),pulse) if low else Color("#e04545")
	var hp_rect := Rect2(46,62,288,28)
	_draw_heart(Vector2(30,76),9.0 + (pulse * 1.5 if low else 0.0),hp_col)
	UIArt.bar(self,hp_rect,lantern_energy/MAX_LANTERN_ENERGY,hp_col)
	UIArt.text(self,"HP  %d%%" % int(lantern_energy),hp_rect.position + Vector2(hp_rect.size.x * 0.5,19),14,Color("#fff4f2"),1,true,true)

	# Center: region title, goal, flavour.
	var goal := String(data["goal"])
	UIArt.text(self,String(data["name"]),Vector2(640,40),24,Color("#f1f5f8"),1,true)
	UIArt.text(self,goal,Vector2(640,66),UIArt.fit_size(goal,560,15,10),Color("#d3e0e8"),1)
	UIArt.text(self,String(data["subtitle"]),Vector2(640,89),12,UIArt.MUTED,1,false,false)

	# Right: actions + run status.
	_btn("pause","PAUSE",false,"pause",17)
	_btn("sound","SOUND",false,"sound_on" if sound_on else "sound_off",17)
	UIArt.box(self,Rect2(1018,60,242,38),"toast")
	UIArt.text(self,"BOSS FIGHT" if is_boss else ("REGION %d  ROOM %d/%d" % [level_index+1,room_index+1,room_count]),Vector2(1034,79),12,Color("#b8d2df"),0,true,false)
	UIArt.text(self,"TIME %s" % _format_time(total_time),Vector2(1244,79),12,UIArt.GOLD,2,true,false)
	UIArt.bar(self,Rect2(1032,85,210,8),float(3-guardian_health)/3.0 if is_boss else float(collected)/maxf(1.0,float(total_motes)),UIArt.MINT)
	if guardian_active and guardian_health > 0:
		UIArt.box(self,Rect2(1018,116,242,32),"toast")
		UIArt.text(self,"GUARDIAN",Vector2(1034,137),13,Color("#e2b8ef"),0,true,false)
		for i in range(3):
			UIArt.mote(self,Vector2(1190.0+float(i)*22.0,132),6.0,Color("#e2b8ef") if i < guardian_health else Color("#3a2c48"))
	elif shield_timer > 0.0 or speed_timer > 0.0:
		UIArt.box(self,Rect2(1018,116,242,32),"toast")
		var effect_text := "SHIELD %.0fs" % shield_timer if shield_timer > 0.0 else "SPEED %.0fs" % speed_timer
		UIArt.text(self,effect_text,Vector2(1034,137),14,Color("#c7d8ff"),0,true,false)

	# Low-energy warning pulses around the playfield.
	if low and state == "playing":
		draw_rect(WORLD_RECT.grow(-3.0),Color(UIArt.DANGER,0.10+0.08*sin(animation_time*6.0)),false,6.0)

func _draw_toast() -> void:
	var accent: Color = LEVELS[level_index]["accent"]
	var size := UIArt.fit_size(message,780,17,12,true)
	var w := minf(860.0,UIArt.text_width(message,size,true)+70.0)
	var r := Rect2(640.0-w*0.5,118,w,40)
	UIArt.box(self,r,"toast")
	draw_rect(Rect2(r.position+Vector2(12,9),Vector2(4,22)),accent)
	UIArt.text(self,message,Vector2(640.0+6.0,r.position.y+26.0),size,Color("#f2f4e9"),1,true)

func _draw_overlay_card(card: Rect2,title: String,subtitle: String,chips: Array,title_col: Color = UIArt.GOLD) -> void:
	draw_rect(Rect2(0,0,1280,720),Color(0.01,0.02,0.045,0.80))
	UIArt.box(self,card,"panel")
	var cx := card.position.x+card.size.x*0.5
	UIArt.text(self,title,Vector2(cx,card.position.y+72.0),UIArt.fit_size(title,card.size.x-60.0,40,24,true),title_col,1,true)
	UIArt.divider(self,cx,card.position.y+94.0,300)
	UIArt.text(self,subtitle,Vector2(cx,card.position.y+128.0),UIArt.fit_size(subtitle,card.size.x-60.0,18,13),UIArt.TEXT,1)
	var n := chips.size()
	var cw := 150.0
	var gap := 12.0
	var x0 := cx-(float(n)*cw+float(n-1)*gap)*0.5
	for i in range(n):
		var c: Array = chips[i]
		UIArt.chip(self,Rect2(x0+float(i)*(cw+gap),card.position.y+142.0,cw,44),String(c[0]),String(c[1]))

func _draw_stars(cx: float,y: float,count: int) -> void:
	for i in range(3):
		UIArt.star(self,Vector2(cx+float(i-1)*58.0,y),20.0,i < count,animation_time)

func _draw_pause() -> void:
	_draw_overlay_card(Rect2(340,150,600,420),"PAUSED","Your lantern is safe.",[["JOURNEY TIME",_format_time(total_time)]])
	_btn("resume","RESUME",true)
	_btn("restart","RESTART REGION")
	_btn("main_menu","MAIN MENU")

func _draw_level_complete() -> void:
	_draw_overlay_card(Rect2(340,150,600,420),"BEACON RESTORED","The darkness retreats. A new region awakens.",[["TIME",_format_time(level_time)],["SCORE",str(run_score)],["MOTES","%d / %d" % [collected,total_motes]]])
	_draw_stars(640.0,374.0,level_stars)
	_btn("next","FACE THE GUARDIAN" if bool(LEVELS[level_index+1]["boss"]) else "NEXT REGION",true)
	_btn("main_menu","MAIN MENU")

func _draw_game_over() -> void:
	var tips := ["Motes refill your lantern energy.","Watch a wisp's pattern before you cross its path.","Blue orbs speed you up. Purple ones shield one hit."]
	_draw_overlay_card(Rect2(340,150,600,420),"LIGHT FADING","The shadows overwhelmed your lantern.",[["TIME",_format_time(total_time)],["SCORE",str(run_score)]],Color("#f2a99f"))
	UIArt.text(self,"TIP: %s" % tips[level_index % tips.size()],Vector2(640,378),14,UIArt.MUTED,1)
	_btn("retry","RETRY REGION",true)
	_btn("main_menu","MAIN MENU")

func _draw_victory() -> void:
	_draw_overlay_card(Rect2(340,150,600,490),"THE WORLD REMEMBERS","You restored the last light. The night is no longer endless.",[["TIME",_format_time(total_time)],["SCORE",str(last_score)],["BEST SCORE",str(best_score)]])
	_draw_stars(640.0,370.0,level_stars)
	UIArt.text(self,"Best time %s" % _format_time(best_time),Vector2(640,408),13,Color("#b9e8d7"),1)
	_btn("retry","PLAY AGAIN",true)
	_btn("main_menu","MAIN MENU")
	_btn("credits","VIEW CREDITS")

func _draw_panel(rect: Rect2,_color: Color = Color.WHITE) -> void:
	UIArt.box(self,rect,"panel")

func _center_text(value: String,pos: Vector2,size: int,color: Color) -> void:
	UIArt.text(self,value,pos,size,color,1)

func _left_text(value: String,pos: Vector2,size: int,color: Color) -> void:
	UIArt.text(self,value,pos,size,color,0)

func _format_time(seconds: float) -> String:
	var whole := maxi(0,int(seconds))
	return "%02d:%02d" % [floori(float(whole)/60.0),whole%60]


# ---------------------------------------------------------------- dialogue drawing
func _draw_dialogue() -> void:
	var line: Array = dlg_lines[dlg_index]
	var speaker := String(line[0])
	var who: Dictionary = CAST[speaker]
	var accent: Color = who["color"]
	draw_rect(Rect2(0,470,1280,250),Color(0.01,0.02,0.05,0.55))
	var box := Rect2(110,498,1060,176)
	UIArt.box(self,box,"panel")
	var frame := Rect2(box.position+Vector2(20,20),Vector2(136,136))
	UIArt.box(self,frame,"chip")
	_draw_portrait(speaker,frame)
	var name_text := String(who["name"])
	if name_text != "":
		UIArt.text(self,name_text,box.position+Vector2(184,46),17,accent,0,true)
		draw_rect(Rect2(box.position+Vector2(184,54),Vector2(UIArt.text_width(name_text,17,true),2)),Color(accent,0.55))
	var shown := _dlg_text().substr(0,int(dlg_chars))
	var text_col := UIArt.TEXT if speaker != "narrator" else Color("#e9dcb5")
	UIArt.wrapped(self,shown,box.position+Vector2(184,86),840,20,text_col,0,4)
	UIArt.text(self,"%d / %d" % [dlg_index+1,dlg_lines.size()],box.position+Vector2(184,166),12,UIArt.MUTED,0,false,false)
	if int(dlg_chars) >= _dlg_text().length():
		var bob := sin(animation_time * 6.0) * 3.0
		var tip := "Tap to continue" if _is_touch_device() else "E / Space / Click"
		UIArt.text(self,tip,box.position+Vector2(1020,168),13,UIArt.MUTED,2,false,false)
		var tp := box.position+Vector2(1034,160+bob)
		draw_colored_polygon(PackedVector2Array([tp+Vector2(-6,-5),tp+Vector2(6,-5),tp+Vector2(0,5)]),accent)
	_btn("skip_dialogue","SKIP",false,"",13)

func _is_touch_device() -> bool:
	return DisplayServer.is_touchscreen_available()

func _draw_portrait(who: String,r: Rect2) -> void:
	var c := r.position + r.size * 0.5
	match who:
		"keeper":
			draw_set_transform(c + Vector2(-4,2),0.0,Vector2(1.9,1.9))
			CharacterArt.draw_player(self,Vector2.ZERO,false,animation_time,false,false)
			draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
		"wick":
			var bob := sin(animation_time * 3.0) * 4.0
			var wp := c + Vector2(0,bob)
			for k in range(4):
				draw_circle(wp,56.0 - float(k) * 11.0,Color("#a9e9f5",0.05 + 0.05 * float(k)))
			var flap := absf(sin(animation_time * 12.0)) * 0.6 + 0.4
			for side in [-1.0,1.0]:
				var sd: float = side
				draw_colored_polygon(PackedVector2Array([wp,wp + Vector2(sd * 34.0 * flap,-22),wp + Vector2(sd * 26.0 * flap,14)]),Color("#d6f6ff",0.85))
			draw_colored_polygon(PackedVector2Array([wp + Vector2(0,-16),wp + Vector2(11,0),wp + Vector2(0,16),wp + Vector2(-11,0)]),Color("#fffbe0"))
			draw_circle(wp + Vector2(-3,-2),1.8,Color("#243b55"))
			draw_circle(wp + Vector2(3,-2),1.8,Color("#243b55"))
		"guardian":
			draw_set_transform(c + Vector2(0,sin(animation_time * 2.0) * 3.0),0.0,Vector2(1.3,1.3))
			CharacterArt.draw_guardian(self,Vector2.ZERO,animation_time,false)
			draw_set_transform(Vector2.ZERO,0.0,Vector2.ONE)
		_:
			UIArt.lantern(self,c + Vector2(0,4),true,animation_time,3.4)


# ---------------------------------------------------------------- game feel ("juice")
func _shake(power: float,duration: float = 0.3) -> void:
	shake_power = maxf(shake_power,power)
	shake_time = maxf(shake_time,duration)

func _shake_offset() -> Vector2:
	if shake_time <= 0.0:
		return Vector2.ZERO
	var k := clampf(shake_time / 0.35,0.0,1.0)
	return Vector2(randf_range(-1.0,1.0),randf_range(-1.0,1.0)) * shake_power * k

func _spawn_ring(pos: Vector2,col: Color,max_radius: float = 70.0,duration: float = 0.5) -> void:
	rings.append({"pos":pos,"col":col,"r":max_radius,"dur":duration,"t":0.0})

func _spawn_float(pos: Vector2,text: String,col: Color) -> void:
	floaters.append({"pos":pos,"text":text,"col":col,"t":0.0})

func _update_juice(delta: float) -> void:
	shake_time = maxf(0.0,shake_time - delta)
	if shake_time <= 0.0:
		shake_power = 0.0
	hit_flash = maxf(0.0,hit_flash - delta * 2.4)
	room_slide = move_toward(room_slide,0.0,delta * 1280.0 / ROOM_SLIDE_TIME)
	room_banner_t = maxf(0.0,room_banner_t - delta)
	save_flash_t = maxf(0.0,save_flash_t - delta)
	fade_alpha = maxf(0.0,fade_alpha - delta * 2.2)
	for ring in rings:
		ring["t"] = float(ring["t"]) + delta
	rings = rings.filter(func(r: Dictionary) -> bool: return float(r["t"]) < float(r["dur"]))
	for fl in floaters:
		fl["t"] = float(fl["t"]) + delta
		fl["pos"] = Vector2(fl["pos"]) + Vector2(0,-38.0 * delta)
	floaters = floaters.filter(func(f: Dictionary) -> bool: return float(f["t"]) < 1.0)

func _draw_juice() -> void:
	for ring in rings:
		var k := clampf(float(ring["t"]) / float(ring["dur"]),0.0,1.0)
		var easing_value := 1.0 - pow(1.0 - k,3.0)
		var col: Color = ring["col"]
		draw_arc(Vector2(ring["pos"]),float(ring["r"]) * easing_value,0,TAU,48,Color(col,(1.0 - k) * 0.85),4.0 * (1.0 - k) + 1.0)
	for fl in floaters:
		var a := 1.0 - clampf((float(fl["t"]) - 0.55) / 0.45,0.0,1.0)
		var col2: Color = fl["col"]
		UIArt.text(self,String(fl["text"]),Vector2(fl["pos"]),18,Color(col2,a),1,true)

func _draw_screen_fx() -> void:
	if hit_flash > 0.0:
		draw_rect(Rect2(0,0,1280,720),Color(UIArt.DANGER,hit_flash * 0.22))
		draw_rect(Rect2(0,0,1280,720),Color(UIArt.DANGER,hit_flash * 0.55),false,14.0)
	if fade_alpha > 0.0:
		draw_rect(Rect2(0,0,1280,720),Color(0.02,0.03,0.07,fade_alpha))


func _draw_crate() -> void:
	var held := crate_held
	var c := crate_pos
	var lift := Vector2(0,sin(animation_time * 8.0) * 1.5) if held else Vector2.ZERO
	var s := 0.78 if held else 1.0
	if held:
		draw_circle(player_pos + Vector2(0,24),14.0,Color(0,0,0.03,0.25))
	else:
		draw_rect(Rect2(c + Vector2(-20,18),Vector2(46,8)),Color(0,0,0.03,0.30))
	var h := 22.0 * s
	var r := Rect2(c + lift - Vector2(h,h),Vector2(h,h) * 2.0)
	draw_rect(r,Color("#7a5a38"))
	draw_rect(r.grow(-3.0 * s),Color("#a98558"))
	draw_rect(Rect2(r.position + Vector2(3.0 * s,3.0 * s),Vector2(r.size.x - 6.0 * s,5.0 * s)),Color("#c9a875"))
	draw_line(r.position + Vector2(4,4),r.end - Vector2(4,4),Color("#6a4c2c"),3.0 * s)
	draw_line(Vector2(r.end.x - 4,r.position.y + 4),Vector2(r.position.x + 4,r.end.y - 4),Color("#6a4c2c"),3.0 * s)
	draw_rect(r,Color("#3d2a18"),false,2.0)
	for corner in [r.position + Vector2(5,5),Vector2(r.end.x - 5,r.position.y + 5),Vector2(r.position.x + 5,r.end.y - 5),r.end - Vector2(5,5)]:
		draw_circle(corner,1.8,Color("#e7d3a4"))
	if state == "playing":
		var tip := ""
		if held:
			tip = "LET GO: put down"
		elif player_pos.distance_to(c) < 64.0 and not _interact_target_nearby():
			tip = "HOLD USE: carry"
		if tip != "":
			var tw := UIArt.text_width(tip,13,true) + 18.0
			var trans := Rect2(c + Vector2(-tw * 0.5,-62.0 if not held else -64.0),Vector2(tw,22))
			draw_rect(trans,Color(0.05,0.08,0.14,0.85))
			draw_rect(trans,Color(UIArt.GOLD,0.8),false,1.5)
			UIArt.text(self,tip,trans.position + Vector2(tw * 0.5,16),13,UIArt.TEXT,1,true,false)


func _draw_cutscene() -> void:
	CutsceneArt.draw(self,cut_kind,cut_panel,cut_t,animation_time)
	var count: int = CUTSCENES[cut_kind].size()
	var shown := _cutscene_text().substr(0,int(cut_chars))
	UIArt.wrapped(self,shown,Vector2(190,652),900,21,Color("#f2ead2"),1,2)
	# Fade each panel in and out so scenes cut cleanly.
	var fade := clampf(1.0 - cut_t / 0.7,0.0,1.0)
	if cut_t > CUTSCENE_PANEL_TIME - 0.5:
		fade = maxf(fade,clampf((cut_t - (CUTSCENE_PANEL_TIME - 0.5)) / 0.5,0.0,1.0))
	if fade > 0.0:
		draw_rect(Rect2(0,80,1280,560),Color(0.02,0.03,0.07,fade))
	for i in range(count):
		draw_circle(Vector2(1180.0 + float(i) * 16.0,40),4.0,UIArt.GOLD if i == cut_panel else Color(1,1,1,0.25))
	UIArt.text(self,"SPACE / click: next     ESC: skip",Vector2(1240,704),12,Color(1,1,1,0.45),2,false,false)


func _draw_heart(c: Vector2,r: float,col: Color) -> void:
	draw_circle(c + Vector2(-r * 0.5,-r * 0.25),r * 0.58,col)
	draw_circle(c + Vector2(r * 0.5,-r * 0.25),r * 0.58,col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 1.04,-r * 0.05),c + Vector2(r * 1.04,-r * 0.05),c + Vector2(0,r * 1.05)]),col)
	draw_circle(c + Vector2(-r * 0.55,-r * 0.4),r * 0.18,Color(1,1,1,0.55))


func _draw_warp() -> void:
	# Beam lifts the Keeper, the screen fades to black, a "NEXT STAGE" title card shows, then the next region fades in.
	var k := clampf(warp_t / 1.0,0.0,1.0)
	var col: Color = LEVELS[level_index]["accent"]
	for i in range(3):
		var f := fposmod(warp_t * 1.3 + float(i) * 0.33,1.0)
		draw_arc(player_pos,200.0 * (1.0 - f) + 18.0,0,TAU,48,Color(col.lightened(0.4),0.55 * f),3.0)
	var beam := 16.0 + k * 70.0
	draw_rect(Rect2(player_pos.x - beam * 0.5,105,beam,player_pos.y - 105),Color(1,0.97,0.82,0.18 + 0.30 * k))
	draw_rect(Rect2(player_pos.x - beam * 0.2,105,beam * 0.4,player_pos.y - 105),Color(1,1,1,0.45 * k))
	draw_circle(player_pos,40.0 + 80.0 * k,Color(1,0.97,0.82,0.25 + 0.4 * k))
	var black := clampf((warp_t - 0.8) / 0.7,0.0,1.0)
	if black > 0.0:
		draw_rect(Rect2(0,0,1280,720),Color(0,0,0,black))
	# Completion banner over the fading world.
	var a := clampf(warp_t / 0.4,0.0,1.0) * (1.0 - clampf((warp_t - 1.0) / 0.4,0.0,1.0))
	if a > 0.0:
		UIArt.text(self,"REGION %d COMPLETE" % (level_index + 1),Vector2(640,330),34,Color(UIArt.GOLD,a),1,true)
		for i in range(3):
			UIArt.star(self,Vector2(580.0 + float(i) * 60.0,382),20.0,i < warp_stars)
	# Title card on black.
	var card := clampf((warp_t - 1.4) / 0.4,0.0,1.0) * (1.0 - clampf((warp_t - (WARP_TIME - 0.35)) / 0.35,0.0,1.0))
	if card > 0.0 and level_index + 1 < LEVELS.size():
		var nxt: Dictionary = LEVELS[level_index + 1]
		UIArt.text(self,"NEXT STAGE",Vector2(640,300),54,Color(UIArt.GOLD,card),1,true)
		UIArt.text(self,"REGION %d  -  %s" % [level_index + 2,String(nxt["name"])],Vector2(640,356),26,Color(1,1,1,card),1,true)
		UIArt.text(self,String(nxt["subtitle"]),Vector2(640,396),16,Color("#b8d2df",card),1,false,false)
		if not warp_go and warp_t >= WARP_HOLD - 0.05:
			var blink := 0.55 + 0.45 * sin(ambient_phase * 4.0)
			UIArt.text(self,"Press any key or click to continue",Vector2(640,470),18,Color(1,1,1,blink * 0.9),1,true,false)
