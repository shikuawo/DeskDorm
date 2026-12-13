extends Node2D

const SPRITES := "res://sprites_mao"
const DESIGN_DPI := 192.0
const WALK_SPEED := 100.0
const GRAVITY := 4200.0
const BUBBLE_SPACE := 190.0
const WIN_W := 600.0
const EDGE := 120.0
const CROSS := 0.16
const SWING_W := 5.7
const SWING_DAMP := 1.3
const SWING_DAMP_FALL := 6.0
const SWING_PUSH := 1.0 / 1500.0
const SWING_DRAG := 0.00008
const SWING_MAX := 0.28
const HOLD_SLIDE := 0.22
const PEEK_POKE := 14.0
const ASK_WAIT := 12.0
const COOL_NO := 900.0
const COOL_QUIET := 480.0
const PASS_SECS := 300.0
const SETTINGS := "user://pet_settings.cfg"
const RULES := ["ask", "allow", "deny"]
const RULE_NAMES := ["先探头问我", "随时都能进", "不许进"]
const BRAIN := preload("res://brain.gd")
const PRESENCE := preload("res://presence.gd")
const MENU_STYLE := preload("res://menu_style.gd")
const PANEL_VIEW := preload("res://panel_view.gd")
const PANEL_SIZE := Vector2(730, 830)
const MENU_ICONS := {25: "heart", 8: "chat", 228: "clip", 26: "clock", 34: "smile", 14: "sparkle", 35: "gift", 97: "book", 37: "gear", 9: "power"}
const MENU_TOGGLES := [257, 3, 24]
const SINGLE := preload("res://single_instance.gd")
const PET_ID := "maoniang"
const PANEL_LOOK := {"edge": "6e54c4", "bg": "f1edfb", "card": "fcfbff", "ink": "2e2550", "muted": "8a80ab", "title": "c43f86",
	"field": "f8f5fe", "hover": "e9e2fa", "press": "dcd2f4", "nav_on": "e0d6f7", "nav_hover": "f2edfc", "sw_off": "dcd6ea",
	"face_bg": "e8e0f8", "full": "f0b93c", "shadow": "4a3590", "bar_bg": "e0d6f7"}

var info: Dictionary
var fps := 15.0
var frame_size := Vector2(432, 648)
var ground_y := 641.0
var s := 1.0
var walk_speed := WALK_SPEED

var sprite: AnimatedSprite2D
var fader: AnimatedSprite2D
var cross_t := -1.0
const SETTLE := 0.18
var settle_anim := ""
var settle_state := ""
var settle_t := 0.0
const TALK_WRAP := 0.4
var hurry := false
var ease_max := 0.0
var ease_min := 1.0
var ease_fr := 9.0
var ease_dir := 1.0
var ease_goal := 0
var home_path := PackedInt32Array()
var home_anim := ""
var home_t := 0.0
var side := false
var side_r := false
var bubble: PanelContainer
var bubble_label: Label
var bubble_tail: Polygon2D
var menu: PopupMenu
var font: SystemFont

var state := "idle"
var pending := ""
var after_turn := ""
var react_anim := "wave"
var reacts: Array = ["wave", "peace"]
var fidgets: Array = []
var head_box := Rect2()
var clock := 0.0
var pat_strokes: Array = []
var pat_last_x := 0.0
var pat_dir := 0
var pat_travel := 0.0
var pat_until := 0.0
var pat_since := 0.0
var pat_sleepy := false
var pat_cold := 0
var test_pc := 0
var test_pc_t := 0.0
var test_pc_n := 0
var test_patsleep := 0
var look_side := ""
var look_seen := 0.0
var look_away := 0.0
var look_end := 0.0
var look_cool := 0.0
var look_starts: Array = []
var gaze := Vector2.ZERO
var gaze_on := false
var gaze_out := false
var gaze_t := 0.0
var gaze_blink := 0.0
var gaze_cells := {}
var no_gaze := false
const GAZE_REACH := Vector2(300.0, 240.0)
const GAZE_FAR := Vector2(620.0, 460.0)
var pokes: Array = []
var tickles: Array = []
var tickled_at := -100.0
var press_bubble := false
var dbl_click := false
var test_dbl := 0.0
var test_dodge := 0.0
var menu_theme: Theme
var menu_icon_cache := {}
var panel_win: Window
var panel_view
var panel_dpi_t := 0.0
var roster: Array = []
var roster_on := {}
var roster_busy := {}
var panel_who := ""
var remote := {}
var remote_asking := false
var pick_wait := ""
var asker
var wire_fs := {}
var wire_gen := 0
var viewed_at := -99.0
var face_cache := {}
var panel_face_me: Texture2D
var panel_title := ""
const PANEL_MARK := " · 面板"
var hub_dir := ""
const HUB_BUSY_S := 60.0
var hub_auto := false
var hub_auto_t := -1.0
var hub_hide := false
var summon_n := 0
var summon_left := 0
var heart_n := 0
var dodge_quiet := -1e9
var dash_from := 0.0
var dash_to := 0.0
var dash_t := 0.0
var dash_len := 1.0
var test_rps := ""
var rps_pop: PopupMenu
var rps_me := ""
var rps_her := ""
var rps_hist := {"rock": 0, "scissors": 0, "paper": 0}
var rps_guess := ""
var rps_later := false
var rps_score := [0, 0, 0]
var late_at := -1e9
var late_n := 0
var sit_t := 0.0
var sit_n := 0
var today_t := 0.0
var today_day := ""
var day_said := ""
var sit_on := true
var memo_next := false
var stare_t := 0.0
var stare_pos := Vector2i.ZERO
var stare_armed := true
var stare_cool := 0.0
const BODY_BOX := Rect2(135, 200, 110, 220)
var sleep_left := 0.0
var top_pad := 0.0
var queued_anim := ""
var talk_text := ""
var talk_face := ""
var dir := 1
var target_x := 0.0
var pos := Vector2.ZERO
var usable := Rect2i()
var screens: Array = []
var scr := 0
var spot_last := []
var walk_lo := 0.0
var walk_hi := 0.0
var road: Array = []
var rules := {}
var cool_until := {}
var pass_until := {}
var quiet_n := {}
var peek_scr := -1
var peek_b := 0.0
var peek_n := 0
var peek_frames := 0
var peek_now := false
var peek_go := false
var walk_f := 1.0
var ask_left := 0.0
var ask_box: HBoxContainer
var brain_menu: PopupMenu
var act_menu: PopupMenu
var set_menu: PopupMenu
var test_mouse := Vector2i.ZERO
var decide_in := 4.0
var bubble_at := -1e9
const CHAT_GAP := 90.0
const FIDGET_SAY := 0.3
var sleep_cool := -1e9
var fidget_last := ""
var fid_bag: Array = []
var focus_last := ""
var focus_anim := ""
var wake_by_master := true
var stay := false
var pressed := false
var press_at := Vector2i.ZERO
var press_t := 0.0
var held := 0
var test_hold := 0.0
var grab_offset := Vector2i.ZERO
var vy := 0.0
var vx := 0.0
var throw_v := Vector2.ZERO
var throw_x0 := 0.0
var thrown := 0.0
var swing := 0.0
var scared := false
var fall_scared := true
var drag_speed := 0.0
var lift_to := ""
var lift_hurry := false
var calm_t := 0.0
var swing_v := 0.0
var hold_k := 0.0
var mouse_prev := Vector2.ZERO
var mouse_vx := 0.0
var region_swing := 0.0
var test_swing_max := 0.0
var bubble_left := 0.0
var talk_left := 0.0
var selftest := false
var test_t := 0.0
var test_step := 0
var test_fid := 0
var test_look := 0
var test_look_t := 0.0
var test_peek := false
var test_chat := false
var brain: Node
var chat_box: HBoxContainer
var chat_edit: LineEdit
var said_hist: Array = []
var said_i := 0
var listen_left := 0.0
var think_t := 0.0
var chat_wait := ""
var say_line := ""
var say_act := ""
var say_face := ""
var mouse_last := Vector2i.ZERO
var mouse_moved_at := 0.0
var presence = PRESENCE.new()
var last_chat_at := -1.0
var recent: Array = []
var hello_in := -1.0
var quit_in := -1.0
var life_stats := {}
var first_seen := 0.0
var mile_line := ""
var mile_act := ""
var day_stats := {}
var play_menu: PopupMenu
var snack_menu: PopupMenu
var fortune := []
var fortune_wait := false
var meal_wait := false
var relax_left := 0
var relax_t := 0.0
var relax_text := ""
var diary_wait := false
var story_wait := false
var story_on := false
var story_parts: Array = []
var story_t := 0.0
var say_pages: Array = []
var say_pages_face := ""
var say_pages_n := 0
const ACT_OWN_LINE := ["sleep", "come", "follow", "hide", "focus", "skit", "jump", "stroll", "riddle", "fortune", "guess", "diary", "meal", "relax", "story", "rps"]
var book_hold := false
var sit_until := -1.0
var read_until := 0.0
var book_peek := false
const BOOK_LOOP := {"read": [30, 64, 46, 116], "memo": [26, 56, -1, -1]}
const BOOK_FPS := 30.0
var book_loop := {}
var story_kind := "story"
var clip_last := ""
var story_text := ""
var story_seen: Array = []
var countdowns: Array = []
var count_said := -1
var hurt_at := -1e9
var sulk_next := false
var sulk_t := 0.0
var sulk_huff := 0.0
var sulk_huff_i := -1
var mean_at := -1e9
var crave_day := ""
var crave_i := -1
var crave_got := false
var test_sulk := 0
var test_sulk_t := 0.0
var ask_at := -600.0
var guess_num := -1
var guess_lo := 1
var guess_hi := 100
var guess_tries := 0
var guess_at := -1e9
var guess_listen := false
var meal_text := ""
var meal_cur := ""
var meal_said: Array = []
var riddle_cur := -1
var riddle_text := ""
var riddle_seen := []
var riddle_at := -1200.0
var snack_times := []
var satiety := 80.0
var hungry_due := false
var snack_line := ""
var feed_wait := false
var test_fw := 0
var test_fw_t := 0.0
var test_fw_first := ""
var test_fw_srv: TCPServer = null
var test_fw_conn: StreamPeerTCP = null
var coax_menu: PopupMenu
var clip_menu: PopupMenu
var diary_menu: PopupMenu
var diary_log := {}
var diary_days: Array = []
var diary_file := "user://maoniang_diary.json"
var diary_txt := "user://哈基米的日记.txt"
const JOURNAL_HOUR := 21
const DIARY_RECENT := 3
const POOL_UNIT := 7
const POOL_SPANS := [7, 14, 28, 56, 112, 224]
const POOL_CAPS := [12, 6, 3]
const DAY_LOG_MAX := 80
const JOURNAL_LINES := ["（掏出小本子）……写日记。不许看。", "今天的事，要好好记下来。", "（低头写字中。……请不要偷看。）", "今天也发生了不少事。……记下来。"]
const STOP_GRAMS := ["主人", "哈基米", "今天", "昨天", "明天", "前天", "什么", "我们", "你还", "还记", "记得", "得我", "得你", "的时", "时候",
	"一个", "一下", "一起", "是不", "不是", "怎么", "为什", "可以", "没有", "有没", "知道", "那个", "这个", "那次", "这次", "以前", "之前", "上次",
	"那天", "是什", "了吗", "不知", "还是", "已经", "现在", "刚才", "觉得", "喜欢", "好像", "因为", "所以", "但是", "然后", "就是", "真的", "一直",
	"自己", "我的", "你的", "的事", "事情", "日记"]
var diary_by := {}
var recap := ""
var pool: Array = []
var pool_to := 0
var pool_cap := 12
var diary_lock := {}
var diary_seen := []
var secret_day := ""
var re_like: RegEx
var re_voc_tail: RegEx = null
var re_voc_head: RegEx = null
var re_self: RegEx = null
var soft_rx: Array = []
var keep_said: Array = []
var re_miss: RegEx
var album := {}
var recap_to := 0
var day_log: Array = []
var journal_due: Array = []
var journal_day := ""
var journal_fold := {}
var journal_n := -1
var journal_fails := 0
var journal_try_at := -1e9
var journal_t := 20.0
var day_log_dirty := false
var day_log_saved_at := 0.0
var test_journal := false
var coax_cur := 0
var coax_last := {}
var yday := {}
var mood := 60.0
var mood_tick := 0.0
var touched_at := 0.0
var seek_n := 0
var seek_at := -1e9
var follow_until := -1e9
var follow_cool := 0.0
var focus_on := false
var focus_until := 0.0
var focus_len := 0.0
var focus_half := false
var break_until := -1e9
var focus_n := 0
var focus_mins := 25
var focus_tea := false
var focus_away := 0.0
var focus_seen := 0.0
var focus_log := {}
var focus_menu: PopupMenu
var focus_box: HBoxContainer
var choice_box: HBoxContainer
var box_text := ""
var say_choices: Array = []
var quiz_cur := ""
var quiz_at := -600.0
var quiz_said := {}
var quiz_done := {}
var recall_at := -1800.0
var quiz_ans := {}
var test_quiz := 0
var test_quiz_pick := ""
var test_riddle := 0
var test_hour := -1
var dream_seen: Array = []
var hint_i := 0
var ctx_said := {}
var fs_hidden := false
var fs_want := false
var mates := {}
var mates_wait := {}
var mate_ids: Array = []
var room_asked := {}
var test_room: Array = []
var mate_ids_read := false
var mates_ask_t := 0.0
var nudge_t := 1.0
var bump_dir := 0
var ground_at := 0.0
var ground_since := 0.0
var mate_hw := -1.0
var hub_prio := "top"
var hub_prio_at := -1e9
var test_bump := false
var test_bump_step := 0
var test_bump_x := 0.0
var test_bump_t0 := 0.0
const MATE_GAP := 18.0
const MATE_EVERY := 0.3
const PERF := {
	"quality": {"keep": 6, "hi": 165, "gaze": 165, "calm": 0.3, "idle": 30},
	"balanced": {"keep": 4, "hi": 165, "gaze": 165, "calm": 0.75, "idle": 30},
	"low": {"keep": 2, "hi": 60, "gaze": 30, "calm": 1.0, "idle": 15},
}
const PERF_NAMES := {"quality": "高性能", "balanced": "均衡", "low": "省电"}
var perf := "balanced"
const FPS_TIERS := [15, 30, 60]
var fps_want := 15
var fps_tier := 15
var spr_dir := SPRITES
var perf_said := false
var perf_mtime := -1
var perf_check_t := 0.0
var lazy_keep := 4
var mate_calm := 0.75
var perf_hi := 165
var perf_gaze := 165
var perf_idle := 30
const FS_FPS := 15
var perf_check_ms := 0.0
var perf_sprite_ms := 0.0
var perf_ready_at := 0
var fid_pre := ""
var fid_pre_set := false
var walk_end_at := -1e9
var lonely_said_at := -1e9
var think_fid_at := -1e9
const SULK_HUFF := ["哼。", "……（瞄了你一眼）……哼。", "不理你了。", "……", "（鼓着脸）……", "……我不会先开口的。",
	"……才没有在等你哄。", "我很生气。看不出来吗。", "……（假装看别处）"]
const LONELY_GAP := 720.0
var test_soak := false
var soak_hours := 2.0
var soak_x := 16.0
var soak_away := false
var soak_poke := false
var soak_next := 30.0
var soak_n := {}
var soak_say := {}
var soak_time := {}
var live_pace := true
var test_shift := 0.0
var holiday_said := ""
var mini_at := {}
var mini_last := -600.0
var away_log: Array = []
var week_stats := {}
var week_prev := {}
var week_said := ""
var pick_line := ""
var skit_steps: Array = []
var skit_t := 0.0
var skit_at := -1200.0
var skit_seen: Array = []
var skit_last := -1
var test_skit_n := 0
var test_week: Array = []
var test_zone_all := true
var test_clip := ""
var test_skit_cut := false
var hop_t := -1.0
var hop_n := 0
var hop_y := 0.0
var mile_hop := false
var test_hop_max := 0.0
var wish_day := ""
var wish_i := -1
var wish_base := 0
var wish_done := false
var presents := {}
var present_day := ""
var present_n := 0
var present_menu: PopupMenu
var master_feel: Array = ["", ""]
var ny_shown := 0
var test_ny: Array = []
var truth_wait := -1
var truth_at := 0.0
var truth_asked: Array = []
var test_truth := -1
var test_truthx: Array = []
var spend_log := {}
var test_spendx = null
var chain_on := false
var chain_last := ""
var chain_used: Array = []
var chain_at := 0.0
var chain_n := 0
var chain_bad := 0
var chain_listen := false
var chain_wait := false
var chain_ans := ""
var test_chain := ""
var off_at := -1
var off_said := {}
var off_fb: Array = ["", "none"]
var test_offnow := -1
var test_offwd := -1
var seen_dn := 0
var streak := 0
var miss_days := 0
var test_streakx: Array = []
var night_said := -1.0
var night_seen := -1.0
var night_caught := -1e9
var night_n := 0
var sick: Array = []
var test_sickx: Array = []
var going: Array = []
var good_log := {}
var loc_off := {}
var good_off := {}
var good_wait := ""
var good_at := -1e9
var test_goodx: Array = []
var sleep_at := -1e9
var dream_last := -1
var dream_api_at := 0
const DREAM_API_GAP := 7200
const REACT_SOFT := {
	"shy": [300.0, "shy", 0.35], "happy": [90.0, "happy", 0.0], "laugh": [90.0, "happy", 0.0], "giggle": [90.0, "happy", 0.0],
	"excited": [120.0, "excited", 0.0], "love": [180.0, "happy", 0.0], "cry": [120.0, "sad", 0.0],
	"smug": [120.0, "smug", 0.0],
}
const FIT_CUE := [
	["尾巴[^）]{0,6}(摇|甩|翘|晃|打拍子|画圈|动)", "tail_swish"], ["尾巴[^）]{0,4}(炸|竖)", "tail_jolt"],
	["耳朵[^）]{0,6}(抖|动|竖|转)", "ear_flick"], ["喵～|喵呜|喵！", "nya"], ["猫爪|招招手", "paw"], ["别过脸|扭过头|脸红|低下头|低着头", "shy"],
	["掩着嘴|捂着嘴|捂嘴", "giggle"], ["点点头|点了点头|点头", "nod"], ["摇头|摇了摇头", "shake"],
	["行了个礼|行礼|鞠躬", "bow"], ["比了个耶|比耶", "peace"], ["比心|比了个心", "love"], ["竖起[食手]指", "idea"],
	["歪头|歪着头", "curious"], ["哈欠", "stretch"], ["哼着|♪", "hum"], ["抱着胳膊|抱起胳膊|坏笑|嘿嘿嘿", "smug"],
	["鼓着脸|鼓起脸|哼！", "pout"], ["叉腰", "hips"], ["吓了一跳|吓一跳|愣了一下|愣住|往后跳", "surprise"], ["偷笑|偷偷笑", "giggle"], ["蹦了一下|蹦一下|跳了一下", "hop"], ["眨了一下眼|眨眼", "wink"], ["吸鼻子|抹眼泪|眼泪", "cry"]]
const FIT_NEED := {
	"excited": "[！!]", "happy": "[！!♪]", "laugh": "哈哈|噗哈|笑", "love": "喜欢|心|爱|最",
	"wave": "^…*啊[，,！!]|你好|早|晚安|晚上好|中午好|下午好|再见|拜拜|回来|欢迎|来了|出门|下次见|明天见|走了|去吧|嗨|到了|提醒|该",
	"surprise": "[！!]|诶|吓|什么[？?]", "please": "拜托|对不起|抱歉|原谅|求你|麻烦|就这一次|好不好|可以.{0,10}吗|给我|陪我|想要",
	"smug": "哼|当然|赢|厉害|拿手|可靠|最棒|找不到|怎么样|看吧|我就知道|难住|被我"}
const FIT_TEXT := [
	["欢迎回来|你回来了|回来了|你来了", "wave"],
	["晚安|再见|拜拜|明天见|下次见", "wave"],
	["[？?]|看看|是什么", "curious"], ["噗|哈|笑", "giggle"], ["拜托|对不起|原谅我", "please"],
	["^…*(不是|才没|不对|不行|不要|驳回)", "shake"], ["那当然|我赢|赢了|拿手", "smug"],
	["^…*(好的|好。|嗯[。，]|说好了|知道了|记住了|明白|可以|收到|记下了|没问题)", "nod"]]
const FIT_CALM := {"excited": "happy", "laugh": "giggle", "love": "shy"}
const FIT_FACE := {"happy": "[！!♪]|你好|早|晚安|回来|欢迎|嗨", "excited": "[！!]", "wink": "秘密|嘘|交给我|懂的|猜|签|吉"}
var fit_rx := {}
var react_last := {}
var line_bag := {}
var line_last := {}
var react_forced := false
var test_soften := false
var test_dream := false
var bond_lv := 0
var bond_pts := -1
var bond_cool := {}
var bond_day := ""
var bond_day_n := 0
var bond_today := 0
var bond_dirty := false
var company_acc := 0.0
var company_n := 0
var bond_word := ""
var bond_word_by := ""
var self_word := ""
var test_bond := false
var test_lock := false
var test_bondx: Array = []
var bed_log := {}
var bed_said := ""
var bed_promise := ""
var test_bed: Array = []
var taught: Array = []
var taught_off: Array = []
var privacy_mem_due := false
var test_disk := false
var test_pv := false
var pv_srv: TCPServer = null
var pv_conns: Array = []
var pv_reqs: Array = []
var pv_hold := false
var pv_how: Array = []
var pv_bad: Array = []
var test_taught: Array = []
var call_me := ""
var birthday := ""
var todos: Array = []
var todo_at := -1e9
var todo_text := ""
var confirm_text := ""
var confirm_id := 0
var todo_ask := ""
var hide_phase := ""
var hide_edge := 0.0
var hide_di := 1
var hide_t := 0.0
var hide_round := 0
var test_hide := 0
var test_one_screen := false
var test_hide_t := 0.0
var test_focus := 0
var test_focus_t := 0.0
var test_focus_read := false
var test_follow := 0
var seek_arrive := false
var test_seek := 0.0
var chime_on := true
var chime_hour := -1
var test_acts := false
var listen_next := false
var reminders: Array = []
var remind_late := 0.0
var remind_hold := false
var remind_menu: PopupMenu
var circ_ang := 0.0
var circ_last := 0.0
var circ_on := false
var circ_cool := 0.0
var test_circ := -1.0
var test_back := 0
var test_back_t := 0.0
var tips_tried := {}
var tip_at := -900.0
var tip_said := {}
var offline_n := 0
var chat_last := ""


func _ready() -> void:
	perf_ready_at = Time.get_ticks_msec()
	get_window().title = "哈基米"
	randomize()
	selftest = "--selftest" in OS.get_cmdline_user_args()
	test_peek = selftest and "peek" in OS.get_cmdline_user_args()
	test_bump = selftest and "bump" in OS.get_cmdline_user_args()
	ground_since = Time.get_unix_time_from_system()
	test_chat = selftest and "chat" in OS.get_cmdline_user_args()
	test_acts = selftest and "acts" in OS.get_cmdline_user_args()
	test_soak = selftest and "soak" in OS.get_cmdline_user_args()
	live_pace = not selftest or test_soak
	if live_pace:
		sleep_cool = 600.0
	if test_soak:
		for a in OS.get_cmdline_user_args():
			var v := String(a).substr(1)
			if String(a).begins_with("h") and v.is_valid_float():
				soak_hours = float(v)
			elif String(a).begins_with("x") and v.is_valid_float():
				soak_x = float(v)
			elif String(a).begins_with("t") and v.is_valid_int():
				test_hour = int(v)
		soak_away = "away" in OS.get_cmdline_user_args()
		soak_poke = "poke" in OS.get_cmdline_user_args()
	if not selftest and DisplayServer.get_name() != "headless":
		var lock = SINGLE.new()
		add_child(lock)
		if not lock.claim(PET_ID, _boot_msg()):
			get_window().visible = false
			get_tree().quit()
			return
		lock.knocked.connect(_on_launched_again)
		lock.answer = _answer
		if _boot_msg() != "hello":
			call_deferred("_panel_from", _boot_msg().substr(6))
	_fps_pick()
	info = JSON.parse_string(FileAccess.get_file_as_string(spr_dir + "/anims.json"))
	fps = float(info["fps"])
	_book_scale()
	frame_size = Vector2(info["size"][0], info["size"][1])
	ground_y = float(info.get("ground_y", frame_size.y - 4.0))
	reacts = info.get("reacts", reacts)
	fidgets = info.get("fidgets", fidgets)
	if info.has("head_box"):
		var hb: Array = info["head_box"]
		head_box = Rect2(hb[0], hb[1], hb[2] - hb[0], hb[3] - hb[1])
	top_pad = float(info.get("top_pad", 0.0))
	walk_speed = float(info.get("walk_speed", WALK_SPEED))
	for a in info["anims"].values():
		a["rest"] = a["rest"].map(func(x): return int(x))
	_read_screens()
	_load_settings()
	_load_diary()
	if not selftest:
		_streak_tick(true)
	scr = clampi(DisplayServer.get_primary_screen(), 0, screens.size() - 1) if not selftest else 0
	var at := -1.0
	if spot_last.size() == 2:
		for i in screens.size():
			if _screen_key(i) == String(spot_last[0]):
				scr = i
				at = clampf(float(spot_last[1]), 0.04, 0.96)
	usable = screens[scr]["use"]
	s = _scale_for(scr)
	font = SystemFont.new()
	font.font_names = PackedStringArray(["Microsoft YaHei UI", "Microsoft YaHei", "PingFang SC", "Noto Sans CJK SC"])
	_perf_read()
	var t_spr := Time.get_ticks_usec()
	_build_sprite()
	perf_sprite_ms = (Time.get_ticks_usec() - t_spr) / 1000.0
	_build_bubble()
	_build_menu()
	brain = BRAIN.new()
	add_child(brain)
	if not selftest:
		presence.start()
	var mock := ""
	var use := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--mock="):
			mock = a.trim_prefix("--mock=")
		elif a.begins_with("--use="):
			use = a.trim_prefix("--use=")
	brain.setup(info["anims"].keys(), mock if test_chat else "", use, selftest and not test_chat)
	if privacy_mem_due:
		_privacy_mem()
	if not selftest:
		get_tree().create_timer(9.0).timeout.connect(_key_warn_say)
	var t_chk := Time.get_ticks_usec()
	if selftest:
		var n_f := 0
		var n_bad := 0
		var px := 0.0
		var px_core := 0.0
		var uniq := {}
		for pass_i in 2:
			for an in sprite.sprite_frames.get_animation_names():
				if lazy.has(an) != (pass_i == 1):
					continue
				for i in sprite.sprite_frames.get_frame_count(an):
					var ft: Texture2D = _frame_tex(an, i, false) if pass_i == 1 else sprite.sprite_frames.get_frame_texture(an, i)
					var rt: Texture2D = (ft as AtlasTexture).atlas if ft is AtlasTexture else ft
					var real: Vector2 = rt.get_size()
					n_f += 1
					if not uniq.has(rt):
						uniq[rt] = true
						px += real.x * real.y
						if pass_i == 0:
							px_core += real.x * real.y
					if ft.get_size() != frame_size:
						n_bad += 1
		print("       [贴图] 常驻 %d 段约 %.0f MB；用到才装的 %d 段（最多留 %d 段），全装上约 %.0f MB" % [sprite.sprite_frames.get_animation_names().size() - lazy.size(), px_core / 1e6, lazy.size(), lazy_keep, px / 1e6])
		print("       [精灵图] %d 帧，画出来不是 %s 的 %d 帧；贴图 %d 张约 %.0f MB（都整张存的话 %.0f MB）" % [n_f, frame_size, n_bad, uniq.size(), px / 1e6, n_f * frame_size.x * frame_size.y / 1e6])
		uniq.clear()
		var told: Array = ["tea", "read", "memo", "duster", "fly", "wing_stretch", "peace", "bow"].filter(func(x): return brain.sys_text.contains(x + " "))
		print("       [大脑] 能选的动作 %d 个：%s；人设说明 %d 字，里面讲到的：%s" % [brain.actions.size(), ", ".join(brain.actions), brain.sys_text.length(), ", ".join(told)])
		for sx in ["好～不报时啦。", "嘿嘿，不对哦～谜底是「苹果」！", "主人～今天想喝点什么？", "啦啦啦～♪", "猜中啦！不愧是主人～", "……还没松开呀，嘿嘿。", "啊～呜！", "哈基米的肚子……已经满满的啦～", "今天辛苦啦，主人～", "哼～哼～♪（尾巴跟着打拍子）", "唔……戳、戳脸做什么啦～", "嘿嘿，发现了吗～", "现在是 3 点 05 分哦～该睡觉啦！", "小本子上还有「买菜～」等 2 件事哦～", "我是哈基米～住在主人桌面上的哈基米！请多多关照！", "来啦来啦～", "耶～哈基米出发！", "嗯……晚安，主人～明天见。", "小事一桩！有事随时叫哈基米～", "妇女节……开玩笑的啦～", "嘿嘿，明天戴哪个好呢～", "我叫哈基米，请多指教。", "唔……不许看我笑！嘻嘻～", "好呀～那哈基米给主人讲个故事……"]:
			print("       [口吻] %s → %s" % [sx, _called(_voice(sx))])
	perf_check_ms = (Time.get_ticks_usec() - t_chk) / 1000.0
	_recall_backfill()
	brain.reply.connect(_on_brain_reply)
	brain.remind.connect(_on_brain_remind)
	brain.remembered.connect(_on_brain_remembered)
	brain.todo_add.connect(_on_brain_todo_add)
	brain.todo_finish.connect(_on_brain_todo_finish)
	brain.countdown.connect(_on_brain_countdown)
	brain.feel.connect(_on_brain_feel)
	brain.journaled.connect(_on_brain_journaled)
	brain.extra = _long_memory
	get_window().files_dropped.connect(_on_files_dropped)
	if not selftest:
		hello_in = 3.0
	mouse_last = _mouse()
	get_window().size = Vector2i(roundi(WIN_W * s), roundi((frame_size.y + BUBBLE_SPACE) * s))
	pos = Vector2(usable.position.x + usable.size.x * (at if at >= 0.0 else randf_range(0.25, 0.75)) - WIN_W * 0.5 * s, _ground_window_y())
	_apply_pos()
	_set_state("idle")
	_play(_idle_anim())
	decide_in = randf_range(2.0, 4.0)
	_perf_line()
	if selftest:
		Engine.time_scale = 1.0 if "slow" in OS.get_cmdline_user_args() else (soak_x if test_soak else 8.0)
		print("自查：缩放 ", s, "，窗口 ", get_window().size, "，地面窗口 y ", _ground_window_y(), "，动画 ", info["anims"].keys())
		print("自查：屏幕 ", screens)


func _build_sprite() -> void:
	side = info["anims"].has("side_l")
	side_r = side and info["anims"].has("side_r")
	var sf := SpriteFrames.new()
	lazy_on = not ("--nolazy" in OS.get_cmdline_user_args())
	no_gaze = "--nogaze" in OS.get_cmdline_user_args()
	lazy_blank = _frame_tex("idle", 0)
	for anim_name in info["anims"]:
		if side and anim_name in ["walk_r", "walk_l"]:
			continue
		var a: Dictionary = info["anims"][anim_name]
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, float(a.get("fps", fps)))
		sf.set_animation_loop(anim_name, a["loop"])
		var lz := lazy_on and not _always_loaded(anim_name)
		if lz:
			lazy[anim_name] = false
		for i in int(a["frames"]):
			sf.add_frame(anim_name, lazy_blank if lz else _frame_tex(anim_name, i))
	if sf.has_animation("default"):
		sf.remove_animation("default")
	for i in 2:
		var sp := AnimatedSprite2D.new()
		sp.sprite_frames = sf
		sp.centered = false
		sp.scale = Vector2(s, s)
		sp.position = _base_pos()
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(sp)
		if i == 0:
			fader = sp
			fader.visible = false
		else:
			sprite = sp
	sprite.animation_finished.connect(_on_anim_finished)
	sprite.animation_looped.connect(_on_anim_looped)
	sprite.frame_changed.connect(_on_frame_changed)


var tex_made := {}

const LAZY_KEEP := 4
const LAZY_STALE_MS := 90000
var lazy_on := true
var lazy := {}
var lazy_order: Array = []
var lazy_blank: Texture2D
var lazy_ms := 0.0
var lazy_n := 0
var lazy_req := {}
var wait_anim := ""
var wait_kind := ""
var wait_state := ""
var wait_at := 0
var wait_pass := false
const WAIT_MAX_MS := 1500


func _always_loaded(n: String) -> bool:
	if n.begins_with("look_") and _has_gaze():
		return false
	for pre in ["side_", "look_", "pat", "to_", "from_", "q_", "land"]:
		if n.begins_with(pre):
			return true
	return n in ["idle", "idle2", "talk", "carry", "drag", "grab", "gaze"]


func _frame_file(anim_name: String, i: int) -> String:
	var crops: Array = info["anims"][anim_name].get("crops", [])
	if i < crops.size() and crops[i] is Array and (crops[i] as Array).size() == 2:
		return _frame_file(String(crops[i][0]), int(crops[i][1]))
	return spr_dir + "/%s/%03d.png" % [anim_name, i]


func _preload(anim: String) -> void:
	if not lazy.has(anim) or lazy[anim] or lazy_req.has(anim):
		return
	var seen := {}
	var req: Array = []
	var kept: Array = []
	for i in sprite.sprite_frames.get_frame_count(anim):
		var f := _frame_file(anim, i)
		if seen.has(f):
			continue
		seen[f] = true
		if ResourceLoader.has_cached(f):
			kept.append(load(f))
		elif ResourceLoader.load_threaded_request(f) == OK:
			req.append(f)
	lazy_req[anim] = [req, Time.get_ticks_msec(), kept]


func _lazy_ready(anim: String) -> bool:
	if not lazy.has(anim) or lazy[anim]:
		return true
	_preload(anim)
	if not lazy_req.has(anim):
		return true
	for f in lazy_req[anim][0]:
		if ResourceLoader.load_threaded_get_status(f) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return false
	return true


func _wait_for(anim: String, kind: String) -> bool:
	if wait_pass or _lazy_ready(anim):
		wait_pass = false
		return false
	wait_anim = anim
	wait_kind = kind
	wait_state = state
	wait_at = Time.get_ticks_msec()
	hurry = false
	sprite.speed_scale = 0.0
	return true


func _wait_clear() -> void:
	if wait_anim != "":
		wait_anim = ""
		wait_pass = false
		sprite.speed_scale = 1.0


func _wait_tick() -> void:
	if wait_anim == "":
		return
	var ms := Time.get_ticks_msec() - wait_at
	if state == wait_state and ms < WAIT_MAX_MS and not _lazy_ready(wait_anim):
		return
	var a := wait_anim
	var k := wait_kind
	wait_anim = ""
	sprite.speed_scale = 1.0
	if selftest and not test_soak:
		print("%6.1f 秒    等贴图 %s 读完：停在 %s 第 %d 帧等了 %d 毫秒%s" % [test_t, a, sprite.animation, sprite.frame, ms,
			"（状态变了，不做了）" if state != wait_state else ("（没读完，不等了）" if ms >= WAIT_MAX_MS else "")])
	if state != wait_state:
		return
	wait_pass = true
	match k:
		"settle":
			_settle_done()
		"pending":
			_on_frame_changed()
		"play":
			_play(a)
	wait_pass = false


func _pending_anim() -> String:
	if state != "idle":
		return ""
	match pending:
		"fidget":
			return fid_pre if fid_pre_set else ""
		"sleep":
			return "doze"
		"talk":
			return ("talk_" + talk_face) if talk_face != "" else ""
		"say":
			return say_act
	return ""


func _need(anim: String) -> void:
	if anim.ends_with("_in") and info["anims"].has(anim.trim_suffix("_in")):
		_preload(anim.trim_suffix("_in"))
	if not lazy.has(anim):
		return
	var sf := sprite.sprite_frames
	lazy_order.erase(anim)
	lazy_order.append(anim)
	for k in lazy_req.keys():
		if k != anim and k != settle_anim and k != _idle_anim() and k != _idle_name(idle_next) \
				and Time.get_ticks_msec() - int(lazy_req[k][1]) > LAZY_STALE_MS:
			for f in lazy_req[k][0]:
				ResourceLoader.load_threaded_get(f)
			lazy_req.erase(k)
	if not lazy[anim]:
		var t0 := Time.get_ticks_usec()
		_preload(anim)
		var held: Array = []
		if lazy_req.has(anim):
			for f in lazy_req[anim][0]:
				held.append(ResourceLoader.load_threaded_get(f))
			held.append_array(lazy_req[anim][2])
		lazy_req.erase(anim)
		var t1 := Time.get_ticks_usec()
		for i in sf.get_frame_count(anim):
			sf.set_frame(anim, i, _frame_tex(anim, i, false))
		lazy[anim] = true
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		lazy_ms = maxf(lazy_ms, ms)
		lazy_n += 1
		if selftest and not test_soak:
			print("%6.1f 秒    装贴图 %s %d 帧，%.1f 毫秒（等读完 %.1f + 换帧 %.1f；第 %d 次，最久 %.1f）" % [test_t, anim, sf.get_frame_count(anim), ms,
				(t1 - t0) / 1000.0, (Time.get_ticks_usec() - t1) / 1000.0, lazy_n, lazy_ms])
	while lazy_order.size() > lazy_keep:
		var old := ""
		for n in lazy_order:
			if n != anim and n != String(sprite.animation) and n != settle_anim and n != _idle_anim() and n != _idle_name(idle_next) \
					and not (fader.visible and n == String(fader.animation)):
				old = n
				break
		if old == "":
			break
		lazy_order.erase(old)
		for i in sf.get_frame_count(old):
			sf.set_frame(old, i, lazy_blank)
		lazy[old] = false


func _frame_tex(anim_name: String, i: int, keep := true) -> Texture2D:
	var key := "%s/%d" % [anim_name, i]
	if tex_made.has(key):
		return tex_made[key]
	var a: Dictionary = info["anims"][anim_name]
	var crops: Array = a.get("crops", [])
	var c: Array = []
	if i < crops.size() and crops[i] is Array:
		c = crops[i]
	var tex: Texture2D
	if c.size() == 2:
		tex = _frame_tex(String(c[0]), int(c[1]), keep)
	else:
		tex = load(spr_dir + "/%s/%03d.png" % [anim_name, i])
		var crop: Array = c if c.size() == 4 else a.get("crop", [])
		if crop.size() == 4:
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(0.0, 0.0, float(crop[2]), float(crop[3]))
			at.margin = Rect2(float(crop[0]), float(crop[1]), frame_size.x - float(crop[2]), frame_size.y - float(crop[3]))
			at.filter_clip = true
			tex = at
	if keep:
		tex_made[key] = tex
	return tex


func _build_bubble() -> void:
	bubble = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.99, 0.985, 1.0, 0.96)
	sb.border_color = Color(0.431, 0.329, 0.769)
	sb.set_border_width_all(maxi(2, roundi(3 * s)))
	sb.set_corner_radius_all(roundi(22 * s))
	sb.content_margin_left = 22 * s
	sb.content_margin_right = 22 * s
	sb.content_margin_top = 12 * s
	sb.content_margin_bottom = 14 * s
	sb.shadow_color = Color(0, 0, 0, 0.12)
	sb.shadow_size = roundi(5 * s)
	bubble.add_theme_stylebox_override("panel", sb)
	bubble_label = Label.new()
	bubble_label.add_theme_font_override("font", font)
	bubble_label.add_theme_font_size_override("font_size", roundi(30 * s))
	bubble_label.add_theme_color_override("font_color", Color(0.18, 0.145, 0.314))
	bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", roundi(10 * s))
	bubble.add_child(vb)
	vb.add_child(bubble_label)
	ask_box = HBoxContainer.new()
	ask_box.alignment = BoxContainer.ALIGNMENT_CENTER
	ask_box.add_theme_constant_override("separation", roundi(10 * s))
	for b in [["来吧～", "yes", true], ["随时都行", "always", false], ["现在不行", "no", false]]:
		var bt := _bubble_btn(b[0], b[2])
		bt.pressed.connect(_answer_peek.bind(b[1]))
		ask_box.add_child(bt)
	ask_box.visible = false
	vb.add_child(ask_box)
	focus_box = HBoxContainer.new()
	focus_box.alignment = BoxContainer.ALIGNMENT_CENTER
	focus_box.add_theme_constant_override("separation", roundi(10 * s))
	for b in [["再来一轮", "again", true], ["先不了", "no", false]]:
		var bt := _bubble_btn(b[0], b[2])
		bt.pressed.connect(_answer_focus.bind(b[1]))
		focus_box.add_child(bt)
	focus_box.visible = false
	vb.add_child(focus_box)
	choice_box = HBoxContainer.new()
	choice_box.alignment = BoxContainer.ALIGNMENT_CENTER
	choice_box.add_theme_constant_override("separation", roundi(10 * s))
	choice_box.visible = false
	vb.add_child(choice_box)
	chat_box = HBoxContainer.new()
	chat_box.add_theme_constant_override("separation", roundi(8 * s))
	chat_edit = LineEdit.new()
	chat_edit.custom_minimum_size = Vector2(300 * s, 0)
	chat_edit.max_length = 200
	chat_edit.placeholder_text = "打字，回车发送（Esc 取消）"
	chat_edit.add_theme_font_override("font", font)
	chat_edit.add_theme_font_size_override("font_size", roundi(22 * s))
	chat_edit.add_theme_color_override("font_color", Color(0.18, 0.145, 0.314))
	chat_edit.add_theme_color_override("font_placeholder_color", Color(0.18, 0.145, 0.314, 0.4))
	chat_edit.add_theme_color_override("caret_color", Color(0.431, 0.329, 0.769))
	chat_edit.add_theme_color_override("selection_color", Color(0.353, 0.337, 0.565, 0.35))
	for st in ["normal", "focus"]:
		var es := StyleBoxFlat.new()
		es.bg_color = Color(1, 1, 1)
		es.border_color = Color(0.353, 0.337, 0.565, 1.0 if st == "focus" else 0.55)
		es.set_border_width_all(maxi(1, roundi(2 * s)))
		es.set_corner_radius_all(roundi(12 * s))
		es.content_margin_left = 12 * s
		es.content_margin_right = 12 * s
		es.content_margin_top = 6 * s
		es.content_margin_bottom = 6 * s
		chat_edit.add_theme_stylebox_override(st, es)
	chat_edit.text_submitted.connect(_send_chat)
	chat_edit.text_changed.connect(func(_t): listen_left = 40.0)
	chat_box.add_child(chat_edit)
	var send := Button.new()
	send.text = "发送"
	send.focus_mode = Control.FOCUS_NONE
	send.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	send.add_theme_font_override("font", font)
	send.add_theme_font_size_override("font_size", roundi(22 * s))
	for st in ["font_color", "font_hover_color", "font_pressed_color"]:
		send.add_theme_color_override(st, Color(1, 1, 1))
	for pair in [["normal", 0.0], ["hover", 0.08], ["pressed", 0.18]]:
		var ss := StyleBoxFlat.new()
		ss.bg_color = Color(0.431, 0.329, 0.769).darkened(pair[1])
		ss.set_corner_radius_all(roundi(12 * s))
		ss.content_margin_left = 14 * s
		ss.content_margin_right = 14 * s
		ss.content_margin_top = 4 * s
		ss.content_margin_bottom = 6 * s
		send.add_theme_stylebox_override(pair[0], ss)
	send.pressed.connect(func(): _send_chat(chat_edit.text))
	chat_box.add_child(send)
	chat_box.visible = false
	vb.add_child(chat_box)
	bubble.visible = false
	add_child(bubble)
	bubble_tail = Polygon2D.new()
	bubble_tail.color = Color(0.431, 0.329, 0.769)
	bubble_tail.visible = false
	add_child(bubble_tail)


func _build_menu() -> void:
	menu_theme = MENU_STYLE.theme(font, s, _menu_dir())
	menu = PopupMenu.new()
	MENU_STYLE.dress(menu, menu_theme)
	menu.add_item("心情", 25)
	menu.add_separator()
	menu.add_item("跟她说话…（双击）", 8)
	clip_menu = _sub_menu()
	clip_menu.add_item("帮我总结一下", 225)
	clip_menu.add_item("帮我翻译一下", 226)
	clip_menu.add_item("你怎么看？", 227)
	menu.add_submenu_node_item("看看我复制的", clip_menu, 228)
	remind_menu = _sub_menu()
	focus_menu = remind_menu
	menu.add_submenu_node_item("专注与提醒", remind_menu, 26)
	menu.add_separator()
	play_menu = _sub_menu()
	coax_menu = play_menu
	play_menu.add_separator("哄哄我")
	for i in COAX.size():
		play_menu.add_item(String(COAX[i][0]), COAX_ID + i)
	if info["anims"].has("nod"):
		play_menu.add_item("陪我深呼吸", 58)
	play_menu.add_separator("一起玩")
	for i in RPS.size():
		play_menu.add_item("猜拳：出%s" % RPS_NAME[RPS[i]], RPS_ID + i)
	rps_pop = _rps_popup()
	add_child(rps_pop)
	if info["anims"].has("peek_l"):
		play_menu.add_item("捉迷藏", 30)
	play_menu.add_item("猜谜语", 32)
	play_menu.add_item("今日运势", 33)
	play_menu.add_item("今天吃什么？", 39)
	play_menu.add_item("抛个硬币", 221)
	play_menu.add_item("看哈基米演小剧场", 222)
	if info["anims"].has("read"):
		play_menu.add_item("讲个故事", 45)
	menu.add_submenu_node_item("陪陪我", play_menu, 34)
	act_menu = _sub_menu()
	act_menu.add_item("随便表演一个！", 258)
	act_menu.add_separator()
	act_menu.add_item("打个招呼", 0)
	act_menu.add_item("开心一下" if info["anims"].has("happy") else "比个耶", 1)
	act_menu.add_item("说句话", 2)
	if info["anims"].has("stretch"):
		act_menu.add_item("打个哈欠", 5)
	if info["anims"].has("hum"):
		act_menu.add_item("哼首歌", 6)
	if info["anims"].has("sleep"):
		act_menu.add_item("睡一会儿", 4)
	act_menu.add_separator()
	for i in ACT_MENU.size():
		if info["anims"].has(ACT_MENU[i][1]) and ACT_MENU[i][1] in ACT_MENU_SHOW:
			act_menu.add_item(ACT_MENU[i][0], ACT_ID + i)
	menu.add_submenu_node_item("做个动作", act_menu, 14)
	snack_menu = _sub_menu()
	present_menu = snack_menu
	snack_menu.add_separator("点心")
	for i in SNACKS.size():
		snack_menu.add_item(String(SNACKS[i][0]), SNACK_ID + i)
	snack_menu.add_separator("礼物")
	for i in PRESENTS.size():
		snack_menu.add_item(String(PRESENTS[i][0]), PRESENT_ID + i)
	menu.add_submenu_node_item("投喂与送礼", snack_menu, 35)
	diary_menu = _sub_menu()
	diary_menu.add_item("今天的日记", 31)
	menu.add_submenu_node_item("哈基米的日记", diary_menu, 97)
	menu.add_separator()
	menu.add_item("AI 对话", 257)
	menu.add_item("待着别动", 3)
	menu.set_item_checked(menu.get_item_index(3), stay)
	menu.add_item("跟着我走", 24)
	set_menu = _sub_menu()
	brain_menu = set_menu
	_fill_set_menu()
	menu.add_submenu_node_item("设置", set_menu, 37)
	menu.add_separator()
	menu.add_item("退出", 9)
	for id in MENU_ICONS:
		menu.set_item_icon(menu.get_item_index(id), _menu_icon(String(MENU_ICONS[id])))
	_menu_toggles()
	menu.id_pressed.connect(_on_menu)
	add_child(menu)


func _menu_popup() -> void:
	_fill_set_menu()
	_fill_brain_menu()
	_fill_remind_menu()
	_fill_diary_menu()
	_fill_focus_menu()
	_fill_play_menu()
	_fill_mood_item()
	_fill_ai_item()
	_fill_act_lock()
	_menu_toggles()
	menu.popup(Rect2i(DisplayServer.mouse_get_position(), Vector2i.ZERO))


func _fill_act_lock() -> void:
	for i in ACT_MENU.size():
		var ix := act_menu.get_item_index(ACT_ID + i)
		if ix < 0:
			continue
		var a := String(ACT_MENU[i][1])
		var ok := _act_ok(a)
		act_menu.set_item_text(ix, String(ACT_MENU[i][0]) + ("" if ok else "（Lv.%d 解锁）" % int(ACT_LV[a])))
		act_menu.set_item_disabled(ix, not ok)


func _menu_dir() -> String:
	return ProjectSettings.globalize_path("res://ui/menu")


func _menu_icon(n: String) -> Texture2D:
	if not menu_icon_cache.has(n):
		menu_icon_cache[n] = MENU_STYLE.tex(_menu_dir(), n, roundi(36 * s))
	return menu_icon_cache[n]


func _menu_toggles() -> void:
	for id in MENU_TOGGLES:
		var i := menu.get_item_index(id)
		menu.set_item_icon(i, _menu_icon("toggle_on" if menu.is_item_checked(i) else "toggle_off"))


func _sub_menu() -> PopupMenu:
	var pm := PopupMenu.new()
	MENU_STYLE.dress(pm, menu_theme)
	pm.id_pressed.connect(_on_menu)
	return pm


func _rps_popup() -> PopupMenu:
	var pm := PopupMenu.new()
	MENU_STYLE.dress(pm, menu_theme)
	for i in RPS.size():
		pm.add_item("出%s" % RPS_NAME[RPS[i]], RPS_ID + i)
	pm.id_pressed.connect(_on_menu)
	return pm


func _build_panel() -> void:
	panel_win = Window.new()
	panel_win.title = "哈基米" + PANEL_MARK
	panel_win.visible = false
	panel_win.wrap_controls = false
	panel_win.close_requested.connect(_panel_close)
	panel_win.borderless = true
	panel_win.transparent = true
	panel_win.transparent_bg = true
	panel_view = PANEL_VIEW.new()
	panel_view.frameless = true
	var fb := SystemFont.new()
	fb.font_names = font.font_names
	fb.font_weight = 700
	panel_view.look_from(PANEL_LOOK)
	panel_view.setup(font, fb)
	panel_view.provider = _panel_spec_all
	panel_face_me = _panel_face()
	panel_view.face = panel_face_me
	panel_view.icon_dir = _menu_dir()
	panel_view.close_me.connect(_panel_close)
	panel_view.pick.connect(_panel_pick)
	_load_roster()
	panel_win.add_child(panel_view)
	add_child(panel_win)
	panel_title = panel_win.title


func _panel_face() -> Texture2D:
	var fi := Image.load_from_file(ProjectSettings.globalize_path("res://ui/face.png"))
	if fi != null and not fi.is_empty():
		fi.generate_mipmaps()
		return ImageTexture.create_from_image(fi)
	var tex: Texture2D = sprite.sprite_frames.get_frame_texture("idle", 0)
	if tex == null or head_box.size.x <= 0.0:
		return null
	var off := Vector2.ZERO
	if tex is AtlasTexture:
		off = (tex as AtlasTexture).margin.position
		tex = (tex as AtlasTexture).atlas
	var img := tex.get_image()
	if img == null or img.is_empty():
		return null
	if img.is_compressed():
		img.decompress()
	if tex is AtlasTexture:
		var whole := Image.create(int(frame_size.x), int(frame_size.y), false, img.get_format())
		whole.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i((tex as AtlasTexture).margin.position))
		img = whole
	var side := maxf(head_box.size.x, head_box.size.y) * 0.66
	var c := head_box.get_center() + Vector2(head_box.size.x * 0.03, head_box.size.y * 0.2) - off
	var r := Rect2i(Rect2(c - Vector2(side, side) * 0.5, Vector2(side, side))).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
	if r.size.x < 8 or r.size.y < 8:
		return null
	var sub := img.get_region(r)
	sub.resize(512, roundi(512.0 * r.size.y / r.size.x), Image.INTERPOLATE_LANCZOS)
	sub.generate_mipmaps()
	return ImageTexture.create_from_image(sub)


func _panel_open(at := Rect2i(), tab := -1) -> void:
	if panel_win == null:
		_build_panel()
	_read_screens()
	var was := panel_win.visible
	if tab >= 0:
		panel_view.tab_i = tab
	if not was:
		hub_auto_t = -1.0
	_roster_probe()
	if panel_who != "" and not bool(roster_on.get(panel_who, false)):
		_panel_me(false)
	elif panel_who != "":
		_panel_ask(panel_who, 0)
	panel_view.set_roster(_roster_view())
	panel_view.refresh(true)
	if at.size.x > 0:
		_panel_put(at)
	elif not was:
		_panel_place()
	if not was:
		panel_win.show()
	panel_win.grab_focus()
	if not selftest:
		DisplayServer.window_move_to_foreground(panel_win.get_window_id())
	if selftest:
		print("%6.1f 秒  [面板] %s，在 %s 大小 %s（她脚在 %s）" % [test_t, "打开" if not was else "又点了一下（已经开着）", panel_win.position, panel_win.size, Vector2i(_feet())])


func _boot_msg() -> String:
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--panel="):
			return "panel " + String(a).trim_prefix("--panel=")
	return "hello"


func _load_roster() -> void:
	roster = []
	var f := ProjectSettings.globalize_path("res://").path_join("../../manager/pets.ini").simplify_path()
	if not FileAccess.file_exists(f):
		return
	hub_dir = f.get_base_dir()
	for raw in FileAccess.get_file_as_string(f).split("\n"):
		var l := String(raw).strip_edges()
		if l.begins_with(";") or l.begins_with("#") or not l.contains("=") or l.get_slice("=", 0).strip_edges().to_lower() != "pet":
			continue
		var fs := l.substr(l.find("=") + 1).split("|")
		if fs.size() < 5:
			continue
		var dir := fs[2].strip_edges().replace("\\", "/")
		if dir.is_relative_path():
			dir = hub_dir.path_join(dir).simplify_path()
		var pic := dir.path_join("ui/face.png")
		if not FileAccess.file_exists(pic):
			pic = dir.path_join("icon.png")
		if not FileAccess.file_exists(pic):
			continue
		var img := Image.load_from_file(pic)
		if img == null or img.is_empty():
			continue
		if img.is_compressed():
			img.decompress()
		img.resize(192, maxi(1, roundi(192.0 * img.get_height() / img.get_width())), Image.INTERPOLATE_LANCZOS)
		var off := img.duplicate() as Image
		off.adjust_bcs(1.06, 0.85, 0.12)
		img.generate_mipmaps()
		off.generate_mipmaps()
		roster.append({"name": fs[0].strip_edges(), "tag": fs[1].strip_edges(), "dir": dir, "id": fs[3].strip_edges(), "tint": Color.from_string(fs[4].strip_edges(), Color("888888")),
			"tex": ImageTexture.create_from_image(img), "tex_off": ImageTexture.create_from_image(off)})
	if not roster.any(func(d): return d["id"] == PET_ID):
		roster = []
	if selftest:
		print("%6.1f 秒  [头像格] %d 只：%s" % [test_t, roster.size(), "、".join(PackedStringArray(roster.map(func(d): return "%s(%s)" % [d["name"], d["id"]])))])


func _roster_probe() -> void:
	for d in roster:
		var id: String = d["id"]
		if id == PET_ID:
			continue
		var sv := TCPServer.new()
		var free := sv.listen(SINGLE.port_for(id), "127.0.0.1") == OK
		sv.stop()
		roster_on[id] = not free
		if not free:
			roster_busy.erase(id)


func _roster_view() -> Array:
	var out := []
	for d in roster:
		var id: String = d["id"]
		var on: bool = id == PET_ID or bool(roster_on.get(id, false))
		out.append({"id": id, "name": d["name"], "tint": d["tint"], "me": id == _panel_shown(), "on": on,
			"busy": not on and (pick_wait == id or (roster_busy.has(id) and clock - float(roster_busy[id]) < HUB_BUSY_S)), "tex": d["tex"] if on else d["tex_off"]})
	return out


func _panel_pick(id: String) -> void:
	if panel_win == null or id == _panel_shown():
		return
	var d := _roster_of(id)
	if d.is_empty():
		return
	pick_wait = ""
	if selftest:
		print("%6.1f 秒  [头像格] 点了 %s（%s）" % [test_t, d["name"], "我自己" if id == PET_ID else ("开着" if roster_on.get(id, false) else "没开")])
		return
	if id == PET_ID:
		_panel_me(true)
	elif bool(roster_on.get(id, false)):
		_panel_ask(id, 1)
	else:
		pick_wait = id
		_hub_open(id)
		panel_view.set_roster(_roster_view())


func _panel_put(at: Rect2i) -> void:
	var k := _panel_k(_screen_of(Vector2(at.get_center())))
	panel_win.content_scale_factor = k
	panel_win.min_size = Vector2i(mini(roundi(560.0 * k), at.size.x), mini(roundi(460.0 * k), at.size.y))
	panel_win.size = at.size
	panel_win.position = at.position


func _panel_from(arg: String) -> void:
	var a := arg.strip_edges()
	if a == "hub":
		_panel_open()
		_panel_tab("桌宠们")
		return
	var f := a.split(",")
	if f.size() < 6 or not f[2].is_valid_int() or int(f[2]) <= 0:
		_panel_open()
		return
	if panel_who != "" and not _panel_win_up():
		_panel_me(false)
	var t := f[4].strip_edges()
	_panel_open(Rect2i(int(f[0]), int(f[1]), int(f[2]), int(f[3])), int(t) if t.is_valid_int() else -1)
	if t != "" and not t.is_valid_int():
		_panel_tab(t)
	var from := f[5].strip_edges()
	if from != "" and from != PET_ID:
		SINGLE.knock(from, "panel_hide")
	var wid := panel_win.get_window_id()
	get_tree().create_timer(0.15).timeout.connect(func():
		if panel_win.visible:
			DisplayServer.window_move_to_foreground(wid))


func _panel_shown() -> String:
	return panel_who if panel_who != "" else PET_ID


func _panel_win_up() -> bool:
	return panel_win != null and panel_win.visible


func _roster_of(id: String) -> Dictionary:
	for d in roster:
		if d["id"] == id:
			return d
	return {}


func _panel_spec_all() -> Dictionary:
	var sp: Dictionary
	if panel_who != "" and remote.has("spec"):
		sp = (remote["spec"] as Dictionary).duplicate()
	else:
		sp = _panel_spec()
	if roster.size() >= 2:
		sp["tabs"] = sp.get("tabs", []) + [{"name": "桌宠们", "icon": "pets", "cards": _panel_hub()}]
	return sp


func _ask(id: String, q: Dictionary, cb: Callable, ms := 2500) -> void:
	if asker == null:
		asker = SINGLE.new()
		add_child(asker)
	asker.ask(id, q, cb, ms)


func _panel_ask(id: String, mode: int, q := {}) -> void:
	var poll := mode == 0 and q.is_empty()
	if poll:
		if remote_asking:
			return
		remote_asking = true
	var qq: Dictionary = q.duplicate()
	qq["from"] = PET_ID
	_ask(id, qq, _panel_got.bind(id, mode, poll))


func _panel_got(rep, id: String, mode: int, poll: bool) -> void:
	if poll:
		remote_asking = false
	if panel_win == null:
		return
	if not (rep is Dictionary) or not (rep.get("spec") is Dictionary):
		if mode > 0:
			roster_on[id] = false
			panel_view.set_roster(_roster_view())
			if mode == 2:
				_panel_open()
		elif panel_who == id:
			_panel_me(_panel_win_up())
		return
	if mode == 0 and panel_who != id:
		return
	var gen := int(rep.get("gen", 0))
	var lk = rep.get("look", {})
	remote = {"id": id, "gen": gen, "spec": _unwire(_unjson(rep["spec"]), id, gen), "look": lk if lk is Dictionary else {}}
	if mode == 0:
		panel_view.refresh()
		return
	panel_who = id
	pick_wait = ""
	var look: Dictionary = remote["look"]
	panel_view.swap(look.get("colors", PANEL_LOOK), _face_of(String(look.get("face", "")), id), String(look.get("icons", _menu_dir())), _panel_win_up())
	panel_win.title = (String(remote["spec"]["title"]) + PANEL_MARK) if (remote["spec"] as Dictionary).has("title") else panel_title
	panel_view.set_roster(_roster_view())
	if mode == 2:
		_panel_open()


func _panel_me(fade: bool) -> void:
	panel_who = ""
	remote = {}
	remote_asking = false
	if panel_win == null:
		return
	panel_view.swap(PANEL_LOOK, panel_face_me, _menu_dir(), fade and _panel_win_up())
	panel_win.title = panel_title
	panel_view.set_roster(_roster_view())


func _panel_show(id: String) -> void:
	if panel_win == null:
		_build_panel()
	if id == _panel_shown() or _roster_of(id).is_empty():
		_panel_open()
	elif id == PET_ID:
		_panel_me(_panel_win_up())
		_panel_open()
	elif _panel_win_up():
		_panel_ask(id, 1)
		_panel_open()
	else:
		_panel_ask(id, 2)


func _panel_summon() -> void:
	if panel_win == null and roster.is_empty() and not selftest:
		_load_roster()
	if _panel_win_up() or roster.size() < 2 or selftest:
		_panel_open_me()
		return
	_roster_probe()
	var others := []
	for d in roster:
		if d["id"] != PET_ID and bool(roster_on.get(d["id"], false)):
			others.append(String(d["id"]))
	if others.is_empty():
		_panel_open_me()
		return
	summon_n += 1
	summon_left = others.size()
	for id in others:
		_ask(id, {"peek": 1, "from": PET_ID}, _summon_got.bind(id, summon_n), 600)


func _summon_got(rep, id: String, n: int) -> void:
	if n != summon_n or summon_left <= 0:
		return
	summon_left -= 1
	if rep is Dictionary and bool(rep.get("up", false)):
		summon_left = 0
		SINGLE.knock(id, "show " + PET_ID)
	elif summon_left <= 0:
		_panel_open_me()


func _panel_open_me() -> void:
	if panel_who != "" and panel_win != null:
		_panel_me(_panel_win_up())
	_panel_open()


func _panel_tab(n: String) -> void:
	var tabs: Array = panel_view.spec.get("tabs", [])
	for i in tabs.size():
		if String(tabs[i].get("name", "")) == n:
			panel_view.select_tab(i)
			return


func _panel_handoff() -> void:
	if not _panel_win_up() or roster.size() < 2 or selftest:
		return
	var tabs: Array = panel_view.spec.get("tabs", [])
	var tname := String(tabs[panel_view.tab_i].get("name", "")) if panel_view.tab_i < tabs.size() else ""
	if panel_who == "" and tname != "桌宠们":
		return
	_roster_probe()
	var to := panel_who if panel_who != "" and bool(roster_on.get(panel_who, false)) else ""
	for d in roster:
		if to == "" and d["id"] != PET_ID and bool(roster_on.get(d["id"], false)):
			to = d["id"]
	if to == "":
		return
	var p := panel_win.position
	var z := panel_win.size
	SINGLE.knock(to, "panel %d,%d,%d,%d,%s," % [p.x, p.y, z.x, z.y, tname])


func _answer(req: String) -> String:
	var q = JSON.parse_string(req)
	if not (q is Dictionary):
		return "null"
	if q.has("peek"):
		return JSON.stringify({"up": _panel_win_up(), "who": _panel_shown()})
	if q.has("where"):
		return JSON.stringify(_where())
	if q.has("room"):
		return JSON.stringify({"ok": _make_room(int(q["room"]), float(q.get("need", 0.0)))})
	viewed_at = clock
	if q.has("do"):
		var fs: Array = wire_fs.get(int(q.get("gen", -1)), [])
		var k := String(q["do"]).trim_prefix("@")
		var i := int(k) if k.is_valid_int() else -1
		if i >= 0 and i < fs.size() and (fs[i] as Callable).is_valid():
			if q.get("v") != null:
				(fs[i] as Callable).call(_unjson(q["v"]))
			else:
				(fs[i] as Callable).call()
	wire_gen += 1
	var fs2 := []
	var sp = _wire(_panel_spec(), fs2)
	wire_fs[wire_gen] = fs2
	wire_fs.erase(wire_gen - 4)
	return JSON.stringify({"gen": wire_gen, "spec": sp, "look": {"colors": PANEL_LOOK, "face": _panel_face_path(), "icons": _menu_dir()}})


func _wire(v, fs: Array):
	if v is Callable:
		fs.append(v)
		return "@%d" % (fs.size() - 1)
	if v is Dictionary:
		var d := {}
		for k in v:
			d[k] = _wire(v[k], fs)
		return d
	if v is Array:
		return v.map(func(x): return _wire(x, fs))
	if v is Color:
		return (v as Color).to_html(false)
	if v is Object:
		return null
	return v


func _unwire(v, id: String, gen: int):
	if v is Dictionary:
		var d := {}
		var valued: bool = v.has("seg") or v.has("num")
		for k in v:
			if k == "f" or k == "quit":
				d[k] = _remote_cb(v[k], id, gen, valued and k == "f")
			elif k == "chips" and v[k] is Array:
				d[k] = v[k].map(func(ch): return _unwire_chip(ch, id, gen))
			else:
				d[k] = _unwire(v[k], id, gen)
		return d
	if v is Array:
		return v.map(func(x): return _unwire(x, id, gen))
	return v


func _unwire_chip(ch, id: String, gen: int):
	if not (ch is Array) or ch.size() < 2:
		return ch
	var c: Array = ch.duplicate()
	c[1] = _remote_cb(c[1], id, gen, false)
	return c


func _remote_cb(tok, id: String, gen: int, valued: bool) -> Callable:
	if not (tok is String) or not String(tok).begins_with("@"):
		return Callable()
	return (_remote_fire_v if valued else _remote_fire).bind(id, gen, tok)


func _remote_fire(id: String, gen: int, tok: String) -> void:
	_panel_ask(id, 0, {"do": tok, "gen": gen})


func _remote_fire_v(v, id: String, gen: int, tok: String) -> void:
	_panel_ask(id, 0, {"do": tok, "gen": gen, "v": v})


func _unjson(v):
	if v is float and v == floorf(v) and absf(v) < 1e12:
		return int(v)
	if v is Dictionary:
		var d := {}
		for k in v:
			d[k] = _unjson(v[k])
		return d
	if v is Array:
		return v.map(func(x): return _unjson(x))
	return v


func _panel_face_path() -> String:
	var p := ProjectSettings.globalize_path("res://ui/face.png")
	return p if FileAccess.file_exists(p) else ""


func _face_of(path: String, id: String) -> Texture2D:
	if path != "" and not face_cache.has(path):
		var img: Image = null
		if FileAccess.file_exists(path):
			img = Image.load_from_file(path)
		if img != null and not img.is_empty():
			img.generate_mipmaps()
			face_cache[path] = ImageTexture.create_from_image(img)
		else:
			face_cache[path] = null
	var t = face_cache.get(path)
	return t if t != null else _roster_of(id).get("tex")


func _panel_hub() -> Array:
	var rows := []
	var n_on := 0
	for d in roster:
		var id: String = d["id"]
		var on: bool = id == PET_ID or bool(roster_on.get(id, false))
		var busy: bool = not on and (pick_wait == id or (roster_busy.has(id) and clock - float(roster_busy[id]) < HUB_BUSY_S))
		var shown: bool = id == _panel_shown()
		var tint: Color = d["tint"]
		var ctl := []
		if on:
			n_on += 1
			if not shown:
				ctl.append({"btn": "看她", "tint": tint, "f": _panel_pick.bind(id)})
			ctl.append({"btn": "叫一声", "primary": shown, "f": _hub_call.bind(id)})
			ctl.append({"btn": "关掉", "f": _hub_close.bind(id)})
		else:
			ctl.append({"btn": "正在出来…" if busy else "叫她出来", "primary": not busy, "tint": tint, "dis": busy, "f": _hub_open.bind(id)})
		var desc := "在桌面上" if on else ("正在出来…" if busy else "没开")
		if shown:
			desc += " · 面板上就是她"
		var tags := []
		if String(d.get("tag", "")) != "":
			tags.append([String(d["tag"]), tint])
		if shown:
			tags.append(["当前面板"])
		rows.append({"t": String(d["name"]), "d": desc, "ctl": ctl, "face": d["tex"] if on else d["tex_off"], "face_tint": tint, "tags": tags,
			"dot": Color("3ca968") if on else (Color("e0a33a") if busy else Color("b9b5c9")), "hi": shown})
	rows.append({"foot": "左上角的头像也能点：换人，或者叫没开的那只出来。"})
	var has_hub := FileAccess.file_exists(_hub_exe(hub_dir))
	if has_hub and hub_auto_t < 0.0:
		hub_auto_t = clock
		hub_auto = _hub_auto_read()
		hub_hide = _hub_hide_read()
	var all_ctl: Array = [{"btn": "全部打开", "dis": n_on >= roster.size(), "f": _hub_all.bind(true)}]
	if has_hub:
		all_ctl.append({"btn": "全部回来" if hub_hide else "全部藏起来", "primary": hub_hide, "f": _hub_hide_flip})
	else:
		all_ctl.append({"btn": "全部关掉", "f": _hub_all.bind(false)})
	var all := [{"t": "全部", "d": ("藏起来了 · " if hub_hide else "") + "开着 %d / %d 只" % [n_on, roster.size()], "ctl": all_ctl,
		"tip": "全部藏起来：开会、投屏时用，她们不关、也不重开，再点一下就回来；要关掉就点托盘里 DeskDorm 图标右键的「退出」"}]
	if has_hub:
		all.append({"t": "开机自动打开", "d": "开机后她们自己出来", "ctl": [{"sw": hub_auto, "f": _hub_auto_flip}],
			"tip": "开机后托盘里出现 DeskDorm 的图标，等几秒，上回开着的那几只从上到下一只一只出来"})
		var prs := ["front", "top", "yield"]
		all.append({"t": "桌宠在哪一层", "d": "三只一起", "tip": "任务栏、开始菜单永远在她们上面；哪块屏全屏，那块屏上的先躲起来", "ctl": [
			{"seg": ["最前", "置顶", "让路"], "on": prs.find(_hub_prio_read()), "f": func(k: int): _hub_prio_set(prs[k]),
			"tips": ["盖住普通窗口，也盖住别的置顶小窗（任务管理器、画中画、便签；你正在用的那个除外）",
				"盖住普通窗口，排在别的置顶小窗后面", "跟普通窗口一样，谁点谁在前"]}]})
		var fsel := _fps_chosen()
		var fmiss := _fps_missing(fsel)
		var fnote := ""
		if not fmiss.is_empty():
			fnote = "（%s 还没装好 %d 的图，先用 15）" % ["、".join(PackedStringArray(fmiss)), fsel]
		elif fps_tier != fsel:
			fnote = "（这只现在用的还是 %d，重开一遍才换上）" % fps_tier
		all.append({"t": "动作帧数", "d": "越高越顺，显存也越多" + fnote, "tip": "三只一起。动作每秒换几张图；换的是一整套图，换了以后开着的几只会重开一遍", "ctl": [
			{"seg": ["15", "30", "60"], "on": FPS_TIERS.find(fsel), "f": func(k: int): _hub_fps_set(int(FPS_TIERS[k])),
			"tips": ["默认，最省：平时一只常驻一百来 MB 显存", "顺一倍：显存约两倍", "最顺：显存约四倍（一只四五百 MB），旧电脑、核显别选"]}]})
		var pfs := ["quality", "balanced", "low"]
		all.append({"t": "性能", "d": "后台占 CPU、显存的激进程度", "tip": "三只一起。图不变；越往左越舍得占 CPU 和显存，反应越快；两秒内跟上，不用重开", "ctl": [
			{"seg": ["高性能", "均衡", "省电"], "on": pfs.find(perf), "f": func(k: int): _hub_perf_set(pfs[k]),
			"tips": ["显存里多留几个动作（换动作更少等），挨着别的桌宠走时问得更勤、躲得更快；多占一点内存和 CPU",
				"默认",
				"显存里只留两段动作（偶尔慢半拍）；被拎着时窗口最多刷 60 次、看鼠标时 30 次；小克站着没人理时刷 15 次；DeskDorm 开她们时隔得更开"]}]})
		all.append({"foot": "托盘里的 DeskDorm 图标：左键开 / 收这个面板，右键是菜单（设置、退出）。它开着时桌宠们不占任务栏。"})
	return [{"title": "大家", "rows": rows}, {"title": "一起", "rows": all}]


func _hub_call(id: String) -> void:
	if id == PET_ID:
		_on_launched_again("hello")
	else:
		SINGLE.knock(id, "hello")


func _hub_close(id: String) -> void:
	if id == PET_ID:
		_on_menu(9)
	else:
		SINGLE.knock(id, "bye")


func _hub_request(ids: Array) -> bool:
	var hub := _hub_exe()
	if ids.is_empty() or not FileAccess.file_exists(hub):
		return false
	return OS.create_process(hub, PackedStringArray(["--open"] + ids)) > 0


func _hub_open(id: String) -> void:
	var d := _roster_of(id)
	if d.is_empty() or (roster_busy.has(id) and clock - float(roster_busy[id]) < HUB_BUSY_S):
		return
	if selftest:
		print("%6.1f 秒  [桌宠们] 叫 %s 出来（自查：不真开）" % [test_t, d["name"]])
		return
	if _hub_request([id]) or OS.create_process(OS.get_executable_path(), ["--path", String(d["dir"])]) > 0:
		roster_busy[id] = clock
	if panel_view != null:
		panel_view.set_roster(_roster_view())


func _hub_all(on: bool) -> void:
	var want: Array = []
	for d in roster:
		var id: String = d["id"]
		if id == PET_ID:
			continue
		var up: bool = bool(roster_on.get(id, false))
		if on and not up and not (roster_busy.has(id) and clock - float(roster_busy[id]) < HUB_BUSY_S):
			want.append(id)
		elif not on and up and not selftest:
			SINGLE.knock(id, "bye")
	if not want.is_empty():
		if not selftest and _hub_request(want):
			for id in want:
				roster_busy[id] = clock
			if panel_view != null:
				panel_view.set_roster(_roster_view())
		else:
			for k in want.size():
				if k == 0:
					_hub_open(want[0])
				else:
					get_tree().create_timer(0.7 * k).timeout.connect(_hub_open.bind(want[k]))
	if not on:
		_on_menu(9)


func _hub_auto_read() -> bool:
	for nm in ["DeskDorm"]:
		if OS.execute("reg", ["query", "HKCU\\Software\\Microsoft\\Windows\\CurrentVersion\\Run", "/v", nm]) == 0:
			return true
	return false


func _hub_auto_flip() -> void:
	hub_auto = not hub_auto
	if not selftest:
		OS.create_process(_hub_exe(hub_dir), ["--autostart", "on" if hub_auto else "off"])


func _hub_hide_read() -> bool:
	var f := hub_dir.path_join("hub_hide.ini")
	return FileAccess.file_exists(f) and FileAccess.get_file_as_string(f).contains("hide=1")


func _hub_hide_flip() -> void:
	hub_hide = not hub_hide
	if not selftest:
		OS.create_process(_hub_exe(hub_dir), ["--hide", "on" if hub_hide else "off"])


func _hub_quits_all() -> bool:
	return FileAccess.file_exists(_hub_exe(hub_dir))


func _panel_quit() -> void:
	if _hub_quits_all() and not selftest:
		OS.create_process(_hub_exe(hub_dir), ["--exit"])
		return
	_on_menu(9)


func _panel_close() -> void:
	if panel_win != null and panel_win.visible:
		panel_win.hide()


func _panel_up() -> bool:
	return (panel_win != null and panel_win.visible) or clock - viewed_at < 2.5


func _panel_k(i: int) -> float:
	return 2.0 * _scale_for(i)


func _panel_place() -> void:
	var i := _screen_of(_feet())
	var u: Rect2i = screens[i]["use"]
	var k := _panel_k(i)
	panel_win.content_scale_factor = k
	var sz := Vector2i(roundi(PANEL_SIZE.x * k), mini(roundi(PANEL_SIZE.y * k), roundi(u.size.y * 0.88)))
	panel_win.min_size = Vector2i(roundi(560.0 * k), mini(roundi(460.0 * k), sz.y))
	panel_win.size = sz
	var cx := pos.x + WIN_W * 0.5 * s
	var half := 150.0 * s
	var gap := 24.0 * s
	var room_r := float(u.end.x) - (cx + half + gap)
	var room_l := (cx - half - gap) - float(u.position.x)
	var x := cx + half + gap if (room_r >= sz.x or room_r >= room_l) else cx - half - gap - sz.x
	x = clampf(x, u.position.x + 8.0, u.end.x - sz.x - 8.0)
	var y := clampf(_feet().y - sz.y, u.position.y + 40.0 * k, u.end.y - sz.y - 8.0)
	panel_win.position = Vector2i(roundi(x), roundi(y))


var panel_unit := Vector2.ZERO


func _panel_tick(delta: float) -> void:
	if panel_win == null or not panel_win.visible:
		return
	panel_dpi_t -= delta
	if panel_dpi_t > 0.0:
		return
	panel_dpi_t = 1.0
	_roster_probe()
	if panel_who != "":
		if bool(roster_on.get(panel_who, false)):
			_panel_ask(panel_who, 0)
		else:
			_panel_me(true)
	if pick_wait != "":
		if bool(roster_on.get(pick_wait, false)):
			_panel_ask(pick_wait, 1)
			pick_wait = ""
		elif not roster_busy.has(pick_wait) or clock - float(roster_busy[pick_wait]) > HUB_BUSY_S:
			pick_wait = ""
	panel_view.set_roster(_roster_view())
	var c := Vector2(panel_win.position) + Vector2(panel_win.size) * 0.5
	var si := _screen_of(c)
	var k := _panel_k(si)
	var k0 := panel_win.content_scale_factor
	if absf(k - k0) <= 0.01:
		panel_unit = Vector2(panel_win.size) / k0
	else:
		var u: Rect2i = screens[si]["use"]
		var want := (panel_unit if panel_unit.x > 0.0 else Vector2(panel_win.size) / k0) * k
		var sz := Vector2i(mini(roundi(want.x), u.size.x - 16), mini(roundi(want.y), u.size.y - 16))
		panel_win.min_size = Vector2i.ZERO
		panel_win.content_scale_factor = k
		panel_win.size = sz
		panel_win.min_size = Vector2i(mini(roundi(560.0 * k), sz.x), mini(roundi(460.0 * k), sz.y))
		var p := c - Vector2(sz) * 0.5
		panel_win.position = Vector2i(clampi(roundi(p.x), u.position.x + 8, maxi(u.position.x + 8, u.end.x - sz.x - 8)),
			clampi(roundi(p.y), u.position.y + 8, maxi(u.position.y + 8, u.end.y - sz.y - 8)))
		if selftest:
			print("%6.1f 秒  [面板] 换到第 %d 块屏：放大 %.2f → %.2f 倍，窗口 %s" % [test_t, si + 1, k0, k, sz])


func _panel_spec() -> Dictionary:
	var w := _mood_word().get_slice("（", 0)
	var sub := ""
	if focus_on:
		sub = "专心中，还剩 %d 分钟" % maxi(1, ceili((focus_until - clock) / 60.0))
	elif today_t >= 60.0:
		sub = "今天陪了你%s" % _fmt_mins(int(today_t / 60.0))
	var lo := _bond_need(bond_lv)
	var hi := _bond_need(bond_lv + 1)
	var n_note := reminders.size() + todos.size()
	var n_new := _diary_new().size()
	return {"title": "哈基米", "quit": _panel_quit, "quit_name": "全部退出" if _hub_quits_all() else "让她回去", "head": {"line": w + (" ♪" if mood >= 80.0 else ""), "sub": sub, "lv": bond_lv, "lv_name": _bond_name(), "pts": "%d / %d" % [_bond_pts(), hi],
			"bar": float(_bond_pts() - lo) / float(maxi(1, hi - lo)), "full_w": _full_word(), "full_t": "%d / 100" % ceili(satiety), "full": satiety / 100.0},
		"tabs": [
		{"name": "哈基米", "icon": "heart", "cards": _panel_home()},
		{"name": "陪陪我", "icon": "smile", "cards": _panel_play()},
		{"name": "动作", "icon": "sparkle", "cards": _panel_acts()},
		{"name": "投喂", "icon": "gift", "cards": _panel_feed()},
		{"name": "专注与提醒", "icon": "clock", "badge": str(n_note) if n_note > 0 else "", "cards": _panel_focus()},
		{"name": "日记", "icon": "book", "badge": ("新 %d" % n_new) if n_new > 0 else "", "cards": _panel_diary()},
		{"name": "设置", "icon": "gear", "cards": _panel_set()}]}


func _panel_home() -> Array:
	var ok: bool = brain.use != "" and brain._has(brain.use)
	var ai_on: bool = ok and not brain.paused
	var hi := _bond_need(bond_lv + 1)
	var pts := _bond_pts()
	var today_n := bond_today if bond_day == today_day else 0
	var w := _mood_word().get_slice("（", 0)
	var me: Array = [
		{"t": "亲密度 Lv.%d · %s（%d / %d）" % [bond_lv, _bond_name(), pts, hi], "tip": "怎么涨：戳戳摸摸、喂点心、聊天各 +1（每天最多 30），陪着你用电脑每 10 分钟 +1", "d": "再 %d 点升到 Lv.%d%s" % [
			maxi(0, hi - pts), bond_lv + 1, ("，今天 +%d" % today_n) if today_n > 0 else ""]},
		{"t": "心情", "d": w + (" ♪" if mood >= 80.0 else ""), "ctl": [{"btn": "让她说说今天", "f": _on_menu.bind(25)}]},
		{"t": "我们是", "d": bond_word if bond_word != "" else "还没说好——处着处着，她会在日记里写出来"},
		{"t": "她是", "d": self_word if self_word != "" else "还在慢慢长成自己的样子"}]
	var ul: Array = []
	for u in LV_UNLOCK:
		var need := _bond_need(int(u[0]))
		var st := "已解锁" if bond_lv >= int(u[0]) else "还差 %d 点" % maxi(0, need - pts)
		ul.append({"t": "Lv.%d %s · %s" % [int(u[0]), BOND_NAME[int(u[0]) - 1], st], "d": String(u[1])})
	ul.append({"note": "她自己写的日记、记忆池 Lv.%d 起整本给你看" % DIARY_LV})
	var common: Array = [
		{"t": "跟她说话", "d": "她头上出个输入框；双击她也行", "ctl": [{"btn": "说话…", "primary": true, "f": _on_menu.bind(8)}]},
		{"t": "AI 对话", "d": ("现在用 %s，换哪家在「设置」里" % BRAIN.NAMES.get(brain.use, "")) if ok else "还没接上 AI：灰着的那几个要接上才能用",
			"ctl": ([] if ok else [{"btn": "去接上", "primary": true, "goto": "设置"}]) + [{"sw": ai_on, "dis": not ok, "f": _on_menu.bind(257)}]},
		{"t": "待着别动", "d": "她就待在这儿，不自己走来走去", "ctl": [{"sw": stay, "f": _on_menu.bind(3)}]},
		{"t": "跟着我走", "d": "接下来十分钟，鼠标走远了她就跟过去", "ctl": [{"sw": clock < follow_until, "f": _on_menu.bind(24)}]}]
	var clip: Array = [
		{"chips": [["帮我总结一下", _on_menu.bind(225), not ai_on], ["帮我翻译一下", _on_menu.bind(226), not ai_on], ["你怎么看？", _on_menu.bind(227), not ai_on]]},
		{"note": "点了才读剪贴板" + ("" if ai_on else ("；要先开着 AI 对话" if ok else "；要先接上 AI"))}]
	return [{"rows": me}, {"title": "常用", "rows": common}, {"title": "亲密度解锁", "rows": ul}, {"title": "看看我复制的", "rows": clip}]


func _panel_play() -> Array:
	var coax: Array = []
	for i in COAX.size():
		coax.append([String(COAX[i][0]), _on_menu.bind(COAX_ID + i)])
	if info["anims"].has("nod"):
		coax.append(["陪我深呼吸", _on_menu.bind(58)])
	var played: bool = rps_score[0] + rps_score[1] + rps_score[2] > 0
	var rps_ctl: Array = []
	for i in RPS.size():
		rps_ctl.append({"btn": String(RPS_NAME[RPS[i]]), "f": _on_menu.bind(RPS_ID + i)})
	var games: Array = []
	if info["anims"].has("peek_l"):
		games.append(["捉迷藏", _on_menu.bind(30)])
	games.append(["猜谜语", _on_menu.bind(32)])
	games.append([("今日运势（%s）" % fortune[1]) if _fortune_today() else "今日运势", _on_menu.bind(33)])
	games.append(["今天吃什么？", _on_menu.bind(39)])
	games.append(["抛个硬币", _on_menu.bind(221)])
	games.append(["看哈基米演小剧场", _on_menu.bind(222)])
	if info["anims"].has("read"):
		games.append(["讲个故事", _on_menu.bind(45)])
	var lvn := _lv_now()
	var close: Array = [
		["说个小秘密", _on_menu.bind(290)] if lvn >= SECRET_LV else ["说个小秘密 · Lv.%d" % SECRET_LV, Callable(), true, false, "lock"],
		["猜猜我的心情", _on_menu.bind(291)] if lvn >= MIND_LV else ["猜猜我的心情 · Lv.%d" % MIND_LV, Callable(), true, false, "lock"]]
	return [
		{"title": "哄哄我", "rows": [{"chips": coax}]},
		{"title": "熟了才有的", "rows": [{"chips": close}, {"note": "小秘密一天说一个；纪念册在「日记」里（Lv.%d）" % ALBUM_LV}]},
		{"title": "一起玩", "rows": [
			{"t": "猜拳", "d": ("她赢 %d、你赢 %d、平 %d" % rps_score) if played else "你出一个，她马上出", "ctl": rps_ctl},
			{"chips": games}]},
		{"title": "聊着玩", "rows": [
			{"chips": [["猜数字", _on_menu.bind(57)], ["成语接龙", _on_menu.bind(237)], ["问我一个问题", _on_menu.bind(252)]]},
			{"note": "这几个是边聊边玩的：跟她说「猜数字」「玩成语接龙」也能开始"}]}]


func _panel_acts() -> Array:
	var common: Array = [["打个招呼", _on_menu.bind(0)], ["开心一下", _on_menu.bind(1)] if info["anims"].has("happy") else _act_chip("比个耶", "peace", _on_menu.bind(1)), ["说句话", _on_menu.bind(2)]]
	if info["anims"].has("stretch"):
		common.append(["打个哈欠", _on_menu.bind(5)])
	if info["anims"].has("hum"):
		common.append(["哼首歌", _on_menu.bind(6)])
	if info["anims"].has("sleep"):
		common.append(["睡一会儿", _on_menu.bind(4)])
	var all: Array = []
	for i in ACT_MENU.size():
		if info["anims"].has(ACT_MENU[i][1]):
			all.append(_act_chip(String(ACT_MENU[i][0]), String(ACT_MENU[i][1]), _on_menu.bind(ACT_ID + i)))
	return [
		{"rows": [{"t": "随便表演一个！", "d": "从她会的 %d 个动作里随便挑" % all.size(), "ctl": [{"btn": "来一个", "primary": true, "f": _on_menu.bind(258)}]}]},
		{"title": "常用", "rows": [{"chips": common}]},
		{"title": "全部动作", "rows": [{"chips": all}, {"note": "带锁的要跟她再熟一点（按钮上写着几级）"}]}]


func _panel_feed() -> Array:
	var sn: Array = []
	var ml: Array = []
	for i in SNACKS.size():
		(ml if int(SNACKS[i][3]) >= 30 else sn).append(["%s +%d" % [SNACKS[i][0], SNACKS[i][3]], _on_menu.bind(SNACK_ID + i)])
	var pr: Array = []
	for i in PRESENTS.size():
		pr.append([String(PRESENTS[i][0]), _on_menu.bind(PRESENT_ID + i)])
	var left := int(satiety - FULL_HUNGRY) * FULL_DECAY / 60.0
	var d := ""
	if satiety >= FULL_STUFFED:
		d += "现在撑着了，再喂她吃不下"
	elif satiety >= FULL_HUNGRY:
		d += "大概再过%s会饿" % _fmt_mins(maxi(10, int(left)))
	else:
		d += "她饿了，喂点东西吧"
	return [
		{"title": "饱食度", "rows": [{"t": "%d / 100（%s）" % [ceili(satiety), _full_word()], "d": d, "tip": "每 10 分钟少 1 点", "ctl": [{"bar": satiety / 100.0, "tone": "full"}]}]},
		{"title": "点心", "rows": [{"chips": sn}]},
		{"title": "正餐", "rows": [{"chips": ml}, {"note": "+ 几就是加多少饱食度；%d 以上吃不下" % roundi(FULL_STUFFED)}]},
		{"title": "礼物", "rows": [{"chips": pr}, {"note": "收到的礼物她会记着，聊天时偶尔提起"}]}]


func _panel_focus() -> Array:
	var fr: Array = []
	if focus_on:
		fr.append({"t": "专心中", "d": "还剩 %d 分钟，到点她叫你歇一歇" % maxi(1, ceili((focus_until - clock) / 60.0)), "ctl": [{"btn": "结束专心", "f": _on_menu.bind(29)}]})
	else:
		fr.append({"t": "陪我专心", "d": "她在旁边安静陪着，到点叫你休息" + ("（今天专心了 %d 轮）" % focus_n if focus_n > 0 else ""),
			"ctl": [{"num": focus_mins, "min": 1, "max": 180, "step": 5, "unit": "分钟", "f": _set_focus_mins},
				{"btn": "开始", "primary": true, "f": func(): _start_focus(float(focus_mins))}]})
		fr.append({"note": "− / + 一次 5 分钟，也能直接打数"})
	var rec := _focus_record()
	fr.append({"t": "专心记录", "d": rec if rec != "" else "还没专心过；专心完一轮会记在这里"})
	var wn := int(day_stats.get("water", 0))
	fr.append({"t": "喝水", "d": ("今天喝了 %d 杯" % wn) if wn > 0 else "今天还没记过", "ctl": [{"btn": "我喝了一杯", "f": _on_menu.bind(59)}]})
	var cards: Array = [{"title": "陪我专心", "rows": fr}]
	var pre: Array = []
	for i in REMIND_PRESETS.size():
		if not String(REMIND_PRESETS[i][1]).contains("番茄钟"):
			pre.append([String(REMIND_PRESETS[i][1]), _on_menu.bind(60 + i)])
	pre.append(["记个倒数日…", _on_menu.bind(54)])
	cards.append({"title": "提醒我", "rows": [{"chips": pre}, {"note": "也能直接跟她说：「十分钟后提醒我喝水」「待办：周五交报告」"}]})
	if not reminders.is_empty():
		var rr: Array = []
		for i in reminders.size():
			rr.append({"t": String(reminders[i][1]), "d": "%s 提醒" % _fmt_due(float(reminders[i][0])), "ctl": [{"btn": "取消", "f": _remind_drop.bind(i)}]})
		rr.append({"t": "一共 %d 条" % reminders.size(), "ctl": [{"btn": "全部取消", "f": _on_menu.bind(69)}]})
		cards.append({"title": "还没到的提醒", "rows": rr})
	var td: Array = []
	for i in todos.size():
		td.append({"t": String(todos[i][0]), "ctl": [{"btn": "做完了", "f": _todo_done.bind(i)}]})
	if td.is_empty():
		td.append({"note": "还没有待办。跟她说「待办：……」或「帮我记一下……」就记上了"})
	cards.append({"title": "待办", "rows": td})
	if not countdowns.is_empty():
		var cd: Array = []
		for i in countdowns.size():
			var left := int(countdowns[i][1]) - _today_dn()
			cd.append({"t": String(countdowns[i][0]), "d": ("就是今天！" if left == 0 else "还有 %d 天" % left) + "（%s）" % _dn_word(int(countdowns[i][1])),
				"ctl": [{"btn": "划掉", "f": _countdown_drop.bind(i)}]})
		cards.append({"title": "倒数日", "rows": cd})
	var spt: Array = spend_log.get(_day_str(0), [])
	if not spt.is_empty():
		var sp: Array = []
		for i in spt.size():
			sp.append({"t": String(spt[i][0]), "ctl": [{"val": "%s 元" % _money(float(spt[i][1]))}, {"btn": "划掉", "f": _spend_drop.bind(i)}]})
		cards.append({"title": "今天的账（一共 %s 元）" % _money(_spend_day(_day_str(0))), "rows": sp})
	return cards


func _panel_diary() -> Array:
	var lv := _lv_now()
	var letter: Array = ["写给你的信", _on_menu.bind(253)] if lv >= LETTER_LV else ["写给你的信 · Lv.%d" % LETTER_LV, Callable(), true, false, "lock"]
	var rows: Array = [
		{"chips": [["今天的日记", _on_menu.bind(31)], ["这一周", _on_menu.bind(224)], ["我们的回忆", _on_menu.bind(89)], letter]},
		{"t": "记一件今天的好事", "d": "她会写进今天的日记", "ctl": [{"btn": "记一件…", "f": _on_menu.bind(236)}]},
		{"t": "现在写日记", "d": ("接上 AI 才能自己写" if not brain.has_key() else
			("今天写好了；后来有新的事，点了她会补进去重写一版" if String(diary_by.get(today_day, "")) == "brain" else "不等晚上，让她现在就把今天的事、记在心上的都写进日记")),
			"ctl": ([] if brain.has_key() or brain.paused else [{"btn": "去接上", "goto": "设置"}]) + [{"btn": "写吧", "f": _on_menu.bind(292), "dis": not brain.has_key()}]}]
	var cards: Array = [{"title": "哈基米的日记", "rows": rows}]
	var own: Array = diary_log.keys().filter(func(d): return String(diary_by.get(d, "")) == "brain")
	var open_n := own.filter(func(d): return not _page_locked(String(d))).size()
	var bd := "她每晚自己写的，整本都给你看了"
	if _lv_now() < DIARY_LV:
		bd = "她每晚自己写的日记先当小秘密：亲密度 Lv.%d 起整本给你看，还差 %d 点" % [DIARY_LV, maxi(0, _bond_need(DIARY_LV) - _bond_pts())]
	var book: Array = [{"t": ("她自己写的：能看 %d / %d 页" % [open_n, own.size()]) if not own.is_empty() else "她自己写的日记",
		"d": bd if not own.is_empty() else "还没写过；接上 AI，她每晚自己写一篇",
		"ctl": [{"btn": "翻开整本", "f": _on_menu.bind(254), "dis": diary_log.is_empty()}]}]
	var days := diary_log.keys()
	days.sort_custom(func(a, b): return _day_num(a) > _day_num(b))
	if not days.is_empty():
		var ch: Array = []
		var seen_new := _diary_new()
		for d in days.slice(0, 14):
			var day := String(d)
			if _page_locked(day):
				ch.append(["%s · Lv.%d" % [_day_label(day), _page_lock(day)], Callable(), true, false, "lock"])
			elif seen_new.has(day):
				ch.append([_day_label(day) + " · 新", _diary_old.bind(day), false, true])
			elif day != today_day:
				ch.append([_day_label(day), _diary_old.bind(day)])
		book.append({"chips": ch})
		book.append({"note": "点了她掏出小本子念给你听；灰着带锁的是还没到时候的"})
	cards.append({"title": "日记本", "rows": book})
	var pr: Array = []
	if pool.is_empty():
		pr.append({"note": "日记攒够 %d 篇，整理成一条小结放进来" % POOL_UNIT})
	elif lv < RECAP_LV:
		pr.append({"chips": [["记忆池 · Lv.%d" % RECAP_LV, Callable(), true, false, "lock"]]})
	else:
		for k in range(pool.size() - 1, -1, -1):
			pr.append({"t": "%s（%d 篇）" % [_span_word(String(pool[k]["from"]), String(pool[k]["to"])), int(pool[k]["n"])], "d": String(pool[k]["s"])})
		pr.append({"note": "她从日记里整理的小结，说话时都带着；原来的日记一篇不删"})
	cards.append({"title": "记忆池（%d / %d 条）" % [pool.size(), pool_cap], "rows": pr})
	if lv >= ALBUM_LV:
		cards.append({"title": "纪念册", "rows": _album_rows() + [{"note": "她一直悄悄记着的，你们的每个「第一次」"}]})
	else:
		cards.append({"title": "纪念册", "rows": [{"chips": [["纪念册 · Lv.%d" % ALBUM_LV, Callable(), true, false, "lock"]]},
			{"note": "她在悄悄记着你们的每个「第一次」，Lv.%d 才给你看" % ALBUM_LV}]})
	var n: int = brain.memory.size()
	cards.append({"title": "记在心上的事", "rows": [
		{"t": "你记得我什么？", "d": ("聊天时随手记下 %d 件，还没写进日记" % n) if n > 0 else "白天随手记下，晚上收进日记", "ctl": [{"btn": "说给我听", "f": _on_menu.bind(17), "dis": n == 0}]},
		{"t": "忘掉刚才聊的话", "d": "聊天记录、日记材料里聊过的话、还没回来的那句都清掉；写好的日记、记在心上的不动", "ctl": [{"btn": "忘掉", "f": _on_menu.bind(12)}]},
		{"t": "忘掉聊过的话和记在心上的事", "d": "会先问你一句；从聊天里听来的身体和心情也忘掉；写好的日记、记忆池、每天的好事、昵称、生日、提醒、待办、倒数日、小账本、教的话都留着", "ctl": [{"btn": "忘掉…", "f": _on_menu.bind(18)}]},
		{"note": "每晚写日记时收进日记、从这里划掉，不会越攒越多"}]})
	if n > 0:
		var one: Array = []
		for i in range(n - 1, -1, -1):
			one.append({"t": String(brain.memory[i]["s"]), "ctl": [{"btn": "忘掉", "f": _on_mem_menu.bind(300 + i)}]})
		cards.append({"title": "一件件看（新的在上；「忘掉」只忘那一件）", "rows": one})
	return cards


func _panel_set() -> Array:
	var cards: Array = []
	if screens.size() >= 2:
		var order := range(screens.size())
		order.sort_custom(func(a, b): return screens[a]["full"].position.x < screens[b]["full"].position.x)
		var sr: Array = []
		for n in order.size():
			var i: int = order[n]
			var title := ("左边那块屏" if n == 0 else "右边那块屏") if order.size() == 2 else "第 %d 块屏" % (n + 1)
			if i == scr:
				title += "（她在这）"
			sr.append({"t": title, "ctl": [{"seg": RULE_NAMES, "on": maxi(0, RULES.find(_rule(i))), "f": func(k: int): _on_screen_menu(100 + i * RULES.size() + k)}]})
		sr.append({"note": "她走到屏幕边上时：先探头问你一句、直接过去，还是不去"})
		cards.append({"title": "能不能去别的屏", "rows": sr})
	var offs: Array = OFF_PRESETS.map(func(m): return _hm(int(m)) if int(m) >= 0 else "不提醒")
	cards.append({"title": "日常", "rows": [
		{"t": "整点报时", "d": "到整点她说一声几点了", "ctl": [{"sw": chime_on, "f": _on_menu.bind(15)}]},
		{"t": "久坐提醒", "d": "坐太久了她会叫你起来活动", "ctl": [{"sw": sit_on, "f": _on_menu.bind(23)}]},
		{"t": "下班时间", "d": "快到点了提醒你收拾下班", "wide": [{"seg": offs, "on": OFF_PRESETS.find(off_at), "f": func(k: int): _on_menu(261 + k)}]},
		{"t": "怎么称呼我", "d": "现在叫你「%s」" % (call_me if call_me != "" else "你"), "ctl": [{"btn": "改…", "f": _on_menu.bind(229)}]},
		{"t": "我的生日", "d": _md_word(birthday) if birthday != "" else "还没告诉她", "ctl": [{"btn": "改…" if birthday != "" else "告诉她…", "f": _on_menu.bind(38)}]}]})
	var tr: Array = []
	for i in range(taught.size() - 1, -1, -1):
		tr.append({"t": "「%s」" % taught[i], "ctl": [{"btn": "忘掉", "f": _taught_drop.bind(i)}]})
	if tr.is_empty():
		tr.append({"note": "还没教过。跟她说「教你说「……」」，她闲着时会说"})
	cards.append({"title": "教她说的话", "rows": tr})
	var names: Array = []
	var dis: Array = []
	for i in BRAIN.ORDER.size():
		names.append(String(BRAIN.SHORT.get(BRAIN.ORDER[i], BRAIN.NAMES[BRAIN.ORDER[i]])))
		if not brain._has(BRAIN.ORDER[i]):
			dis.append(i)
	names.append("关掉")
	var on_i := BRAIN.ORDER.size() if brain.paused else (BRAIN.ORDER.find(brain.use) if brain.use != "" and brain._has(brain.use) else -1)
	var pick: Array = []
	for k in names.size():
		pick.append([names[k], _on_menu.bind(900 + k if k < BRAIN.ORDER.size() else 256), k in dis, k == on_i])
	var ai: Array = [
		{"t": "用哪家", "d": "现在：%s%s%s" % [brain.label(), ("；key 跟%s共用" % brain.shared_from) if brain.shared_from != "" else "", "；灰着的还没填 key" if not dis.is_empty() else ""]},
		{"chips": pick},
		{"t": "设定文件", "d": "key、模型、想多少都写在这里，改完存好点「重新读」", "tip": "Claude、ChatGPT、Gemini、DeepSeek、千问，还有其他 OpenAI 兼容的（Kimi、智谱、豆包、硅基流动、OpenRouter、本机 Ollama）。key 默认每只自己一把；想跟另一只共用，在文件开头 share_keys_with 填她的名字", "ctl": [{"btn": "打开…", "f": _on_menu.bind(10)}, {"btn": "重新读", "f": _on_menu.bind(11)}]},
		{"t": "记忆池最多几条", "d": "从日记整理的小结，说话时都带着", "tip": "条数少，每条盖的日子就长（7 篇 → 14 篇 → 28 篇…），记得粗一点",
			"ctl": [{"seg": POOL_CAPS.map(func(c): return "%d 条" % c), "on": POOL_CAPS.find(pool_cap), "f": func(k: int): _set_pool_cap(int(POOL_CAPS[k]))}]},
		{"t": "多久来找你说话", "d": ("这么久没说话，她就来找你聊一句；0 = 不来" if brain.idle_minutes > 0.0
			else "现在不主动来找你；填个分钟数她就会来"), "tip": "你在电脑前才来（鼠标 10 分钟没动就不来）；不来找你时，你跟她说话、整点报时这些照旧",
			"ctl": [{"num": int(brain.idle_minutes), "min": 0, "max": 240, "step": 5, "unit": "分钟", "f": _set_talk_mins}]}]
	if brain.has_key() or brain.used_any():
		ai.insert(2, {"t": "用了多少", "d": brain.usage_line(), "tip": brain.usage_tip() + (("。key 跟%s共用：她自己用的算在她那边" % brain.shared_from) if brain.shared_from != "" else "")})
	if brain.has_stored_keys():
		ai.append({"t": "存着的 key", "d": "加密存在这台电脑上；删了要重新填", "ctl": [{"btn": "删掉…", "f": _on_menu.bind(255)}]})
	cards.append({"title": "AI 模型", "rows": ai})
	var ai_top: bool = not brain.paused and not (brain.use != "" and brain._has(brain.use))
	cards.append({"title": "其他", "rows": [
		{"t": "老的右键菜单", "d": "按住 Shift 再右键她，还是原来那个菜单"},
		{"note": "关掉一只：「桌宠们」页她那一行的「关掉」；左下角「全部退出」连 DeskDorm 一起关" if _hub_quits_all() else "关掉这一只：左边一栏最底下的「让她回去」，她会先说再见"}]})
	if ai_top:
		for k in cards.size():
			if String(cards[k].get("title", "")) == "AI 模型":
				cards.push_front(cards.pop_at(k))
				break
	return cards


func _remind_drop(i: int) -> void:
	if i < 0 or i >= reminders.size():
		return
	var r: Array = reminders.pop_at(i)
	_save_settings()
	_show_bubble("好～%s 那个不提醒啦。" % _fmt_due(float(r[0])), 3.0)


func _spend_drop(i: int) -> void:
	var spa: Array = spend_log.get(_day_str(0), [])
	if i < 0 or i >= spa.size():
		return
	var sx: Array = spa[i]
	spa.remove_at(i)
	if spa.is_empty():
		spend_log.erase(_day_str(0))
	_save_settings()
	_say_now("划掉了「%s %s 元」～今天一共 %s 元。" % [sx[0], _money(float(sx[1])), _money(_spend_day(_day_str(0)))], _jot_act())


func _taught_drop(i: int) -> void:
	if i < 0 or i >= taught.size():
		return
	var tw := String(taught.pop_at(i))
	taught_off.erase(tw)
	_save_settings()
	_show_bubble("好～「%s」哈基米不说啦。" % tw, 3.0)


func _exit_tree() -> void:
	presence.stop()


const FPS_BASE := 30
const FPS_HI_MAX := 165


func _pace() -> void:
	if pace_phase > 0:
		return
	var want := maxi(FPS_BASE, roundi(float(_anim().get("fps", fps))))
	if state in ["walk", "stop"]:
		want = maxi(10, roundi(float(_anim().get("fps", fps))))
	if state in ["grab", "drag", "fall", "dash"] or hop_t >= 0.0 or gaze_on:
		var hz := float((screens[scr] as Dictionary).get("hz", 60.0)) if scr < screens.size() else 60.0
		want = clampi(roundi(hz), 60, FPS_HI_MAX) if hz > 0.0 else 60
		var cap := perf_gaze if gaze_on and not (state in ["grab", "drag", "fall", "dash"] or hop_t >= 0.0) else perf_hi
		want = maxi(mini(want, cap), roundi(float(_anim().get("fps", fps))))
	if fs_hidden and not _panel_up():
		want = FS_FPS
	if Engine.max_fps != want:
		Engine.max_fps = want
		if selftest and not test_soak:
			print("%6.1f 秒    刷新上限 → %d（%s）" % [test_t, want, state])


func _process(delta: float) -> void:
	clock += delta
	_wait_tick()
	_feed_wait_tick()
	_mates_tick(delta)
	_pace()
	if gaze_on:
		_gaze_step(delta)
	_hop_tick(delta)
	_panel_tick(delta)
	_full_tick(delta)
	var m := _mouse()
	var pi: float = presence.take()
	if m != mouse_last or (pi >= 0.0 and pi < PRESENCE.EVERY + 1.0):
		mouse_last = m
		if (clock - mouse_moved_at > 600.0 or (not going.is_empty() and clock - float(going[1]) > 180.0 and clock - mouse_moved_at > 120.0)) and clock > 60.0:
			_on_master_back(clock - mouse_moved_at)
		mouse_moved_at = clock
	if hello_in > 0.0:
		hello_in -= delta
		if hello_in <= 0.0:
			if state == "idle" and pending == "":
				_hello()
			else:
				hello_in = 2.0
	if mile_line != "" and state == "idle" and pending == "" and not brain.busy and quit_in < 0.0:
		var ml := mile_line
		mile_line = ""
		_react(mile_act if info["anims"].has(mile_act) else "happy", ml)
		if mile_hop:
			mile_hop = false
			_hop(2)
		bubble_left = maxf(bubble_left, ml.length() * 0.22)
	if quit_in > 0.0:
		quit_in -= delta
		if quit_in <= 0.0:
			_quit_now()
	if fortune_wait and state == "idle" and pending == "":
		fortune_wait = false
		_fortune_reveal()
	if relax_left > 0:
		if not state in ["idle", "react", "talk"]:
			relax_left = 0
			if selftest:
				print("%6.1f 秒    [深呼吸被打断] 状态 %s" % [test_t, state])
		elif state == "idle" and pending == "":
			relax_t -= delta
			if relax_t <= 0.0:
				_relax_step()
	if guess_num >= 0 and clock - guess_at > 120.0 and state != "listen":
		guess_num = -1
		guess_listen = false
	if chain_on and clock - chain_at > 180.0 and state != "listen" and not chain_wait:
		chain_on = false
		chain_listen = false
	if chain_listen and state == "idle" and pending == "" and not brain.busy:
		chain_listen = false
		if selftest:
			print("%6.1f 秒    [成语接龙] 弹输入框（接「%s」）" % [test_t, chain_last.right(1)])
		else:
			_start_listen()
			_show_bubble("接「%s」字开头的成语～" % chain_last.right(1), 1e6)
	if guess_listen and state == "idle" and pending == "":
		guess_listen = false
		if selftest:
			print("%6.1f 秒    [猜数字] 弹输入框（%d~%d）" % [test_t, guess_lo, guess_hi])
		else:
			_start_listen()
			_show_bubble("猜一个 %d 到 %d 的数～" % [guess_lo, guess_hi], 1e6)
	if diary_wait and state == "idle" and pending == "" and not brain.busy:
		diary_wait = false
		_diary()
	_journal_tick(delta)
	if rps_later and state in ["idle", "talk", "look"] and pending == "":
		rps_later = false
		_rps_result()
	if sulk_next and state == "idle" and pending == "" and not story_on and relax_left == 0:
		sulk_next = false
		if not focus_on:
			_sulk_start()
	if state == "sulk":
		sulk_t += delta
		sulk_huff -= delta
		if sulk_t >= SULK_MAX:
			_sulk_end("time")
		elif sulk_huff <= 0.0 and not bubble.visible:
			sulk_huff = randf_range(9.0, 14.0)
			var hi := randi() % (SULK_HUFF.size() - 1)
			if hi >= sulk_huff_i and sulk_huff_i >= 0:
				hi += 1
			sulk_huff_i = hi
			_show_bubble(String(SULK_HUFF[hi]), 2.2)
	if story_wait and state == "idle" and pending == "" and not brain.busy:
		story_wait = false
		_story_go()
	if story_on:
		story_t -= delta
		if not state in ["idle", "react", "talk", "look", "think"]:
			story_on = false
			book_hold = false
			story_parts = []
			story_kind = "story"
			if selftest:
				print("%6.1f 秒    [讲故事被打断] 状态 %s" % [test_t, state])
		elif state in ["idle", "look"] and pending == "" and story_t <= 0.0:
			_story_step()
		elif book_hold and story_t <= 0.0 and state == "react" and book_loop.has(react_anim) and String(sprite.animation) == react_anim:
			if story_parts.is_empty():
				book_hold = false
			else:
				_story_step()
	if not say_pages.is_empty():
		if not state in ["idle", "talk", "react", "look"]:
			say_pages = []
		elif state == "talk" and bubble.visible and talk_left < bubble_left:
			talk_left = bubble_left + 0.05
		elif not bubble.visible and pending == "" and state in ["idle", "talk", "look"]:
			var pg := String(say_pages.pop_front())
			say_pages_n += 1
			if state == "talk":
				_show_bubble(pg, maxf(2.8, pg.length() * 0.2))
				talk_left = maxf(1.8, pg.length() * 0.14)
			else:
				_start_talk(pg, true, say_pages_face)
			if selftest:
				print("%6.1f 秒    [接着说第 %d 页] %s（状态 %s，还有 %d 页）" % [test_t, say_pages_n + 1, pg, state, say_pages.size()])
	if not skit_steps.is_empty():
		if state == "idle":
			skit_t -= delta
		if not state in ["idle", "react", "talk"]:
			skit_steps = []
			if selftest:
				print("%6.1f 秒    [小剧场被打断] 状态 %s" % [test_t, state])
		elif state == "idle" and pending == "" and skit_t <= 0.0:
			var st: Array = skit_steps.pop_front()
			_react(String(st[0]), String(st[1]))
			bubble_left = maxf(bubble_left, String(st[1]).length() * 0.18)
			skit_t = float(st[2])
			test_skit_n += 1
	if pick_line != "" and state == "idle" and pending == "":
		var pl := pick_line
		pick_line = ""
		_react("idea" if info["anims"].has("idea") else "nod", pl)
		if selftest:
			print("%6.1f 秒    揭晓：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
	if meal_wait and state == "idle" and pending == "":
		meal_wait = false
		_meal_reveal()
	_chime_check()
	_late_check()
	_bed_check()
	_ny_check()
	_night_check()
	_off_check()
	_sit_check(delta)
	_focus_check()
	_remind_check(delta)
	_circle_check(delta)
	_stare_check(delta)
	_hold_check()
	mood_tick += delta
	if mood_tick >= 60.0:
		mood_tick = 0.0
		_save_settings()
		if clock - mouse_moved_at < 600.0 and clock - touched_at > 1800.0 and mood > 20.0:
			mood = maxf(20.0, mood - 0.5)
	match state:
		"pat":
			if not pat_sleepy and clock - pat_since >= _pat_sleep_secs() and mood >= 50.0 and info["anims"].has("doze") and _lv_gate(PATSLEEP_LV) \
					and String(sprite.animation) == "pat":
				pat_sleepy = true
				pat_until = clock
				_show_bubble(["嗯……好舒服……", "呼……主人的手好暖和……", "再、再摸要睡着了……"][randi() % 3], 3.0)
			if clock > pat_until and pending == "" and String(sprite.animation) == "pat":
				pending = "pat_out"
		"look":
			if gaze_on:
				pass
			elif pending == "" and String(sprite.animation) == "look_" + look_side:
				look_away = 0.0 if _look_dir() == look_side else look_away + delta
				if look_away > 0.5 or clock > look_end:
					look_starts = look_starts.filter(func(x): return clock - float(x) < 120.0)
					look_cool = clock + (randf_range(12.0, 25.0) if clock > look_end else 2.5) + (20.0 if look_starts.size() >= 3 else 0.0)
					_play_cross("look_%s_out" % look_side)
		"idle":
			var ld := _look_dir() if (pending == "" and clock >= look_cool) else ""
			look_seen = (look_seen + delta) if ld != "" else 0.0
			if look_seen >= 0.4:
				_start_look(ld)
			elif pending == "" and not test_peek:
				decide_in -= delta
				if clock < follow_until:
					_follow_step(delta)
				if pending != "":
					pass
				elif decide_in <= 0.0 and (relax_left > 0 or story_on or story_wait or not skit_steps.is_empty() or not say_pages.is_empty()):
					decide_in = 1.0
				elif decide_in <= 0.0 and fs_hidden:
					decide_in = 1.0
				elif decide_in <= 0.0 and brain.busy:
					decide_in = 0.5
				elif decide_in <= 0.0 and _seek_check():
					decide_in = randf_range(4.0, 9.0)
				elif decide_in <= 0.0:
					var p := brain_pick()
					if stay and p == "walk":
						p = "idle"
					if clock < follow_until and p in ["walk", "sleep"]:
						p = "idle"
					if p == "talk" and clock - bubble_at < CHAT_GAP and live_pace:
						p = "fidget" if randf() < 0.4 else "idle"
					if (choice_box.visible or focus_box.visible) and bubble.visible:
						p = "idle"
					elif focus_on:
						focus_anim = _focus_fidget()
						p = "idle" if focus_anim == "" else ("focus_read" if focus_anim == "read" else "focus_quiet")
					if p == "talk":
						if _tip_talk():
							pass
						elif clock - ask_at >= ASK_GAP and (_quiz_talk() or _riddle_talk() or _todo_talk()):
							ask_at = clock
							p = "say"
						elif _idle_talk():
							p = "idle"
						else:
							var lonely := mood < 35.0 and clock - mouse_moved_at < 600.0 and clock - lonely_said_at > _lonely_gap()
							if lonely:
								lonely_said_at = clock
								talk_text = brain_line("lonely")
								talk_face = "sad"
							else:
								var cl := _chat_line()
								talk_text = String(cl[0])
								talk_face = String(cl[1])
								var cue := _fit_cue(_voice(talk_text))
								if cue != "":
									say_line = talk_text
									say_act = cue
									say_face = ""
									say_choices = []
									p = "say"
					pending = "" if p == "idle" else p
					_pre_pending()
					decide_in = randf_range(6.0, 14.0)
		"walk", "stop":
			var a := _anim()
			var v := walk_speed * walk_f
			if a.has("dx"):
				v = float(a["dx"][clampi(sprite.frame, 0, a["dx"].size() - 1)]) * float(a.get("fps", fps))
			var lo := walk_lo - WIN_W * 0.5 * s
			var hi := walk_hi - WIN_W * 0.5 * s
			pos.x = clampf(pos.x + dir * v * s * delta, lo, hi)
			_track_screen(_feet())
			if state == "walk" and pending == "" and not a.has("dx"):
				var reached := (dir > 0 and pos.x >= target_x) or (dir < 0 and pos.x <= target_x)
				var room := (hi - pos.x) if dir > 0 else (pos.x - lo)
				if reached or room <= _brake_dist():
					pending = "stop"
				var mcx := pos.x + WIN_W * 0.5 * s
				var ml := _mate_limit(dir, mcx) if hide_phase == "" else INF * dir
				if dir * (ml - mcx) <= _brake_dist() + _half_step():
					pending = "stop"
					bump_dir = -dir
					_cancel_peek()
					if selftest:
						print("%6.1f 秒    前面有别的桌宠（还隔 %.0f）：停下，等会儿往回走" % [test_t, dir * (ml - mcx) / s])
			_apply_pos()
		"dash":
			_dash_step(delta)
		"grab", "drag":
			var i := _screen_of(Vector2(_mouse()))
			if i != scr:
				_set_screen(i)
			hold_k = minf(1.0, hold_k + delta / HOLD_SLIDE)
			var off := Vector2(grab_offset).lerp(_hold_off(), smoothstep(0.0, 1.0, hold_k))
			var was_pos := pos
			pos = Vector2(_mouse()) - off
			pos.y = minf(pos.y, _ground_window_y())
			if delta > 0.0:
				throw_v = throw_v.lerp((pos - was_pos) / delta, clampf(delta / 0.05, 0.0, 1.0))
			_apply_pos()
			if delta > 0.0:
				drag_speed = lerpf(drag_speed, (Vector2(_mouse()) - mouse_prev).length() / delta / s, clampf(delta / 0.12, 0.0, 1.0))
			_drag_mood(delta)
			_swing_step(delta, true)
		"fall":
			vy += GRAVITY * s * delta
			pos.y += vy * delta
			pos.y = maxf(pos.y, usable.position.y - BUBBLE_SPACE * s)
			if pos.y <= usable.position.y - BUBBLE_SPACE * s and vy < 0.0:
				vy = 0.0
			vx *= exp(-0.9 * delta)
			var lo := usable.position.x + EDGE * 0.5 * s
			var hi := usable.end.x - EDGE * 0.5 * s
			var cx := pos.x + WIN_W * 0.5 * s + vx * delta
			if cx < lo or cx > hi:
				cx = clampf(cx, lo, hi)
				vx = -vx * 0.45
			pos.x = cx - WIN_W * 0.5 * s
			_swing_step(delta, false)
			if pos.y >= _ground_window_y():
				pos.y = _ground_window_y()
				vy = 0.0
				vx = 0.0
				_set_state("land")
				ground_since = Time.get_unix_time_from_system()
				ground_at = clock
				_lift_land("land" if fall_scared else "land_soft")
				if selftest:
					print("%6.1f 秒    落地：%s" % [test_t, "蹬着腿掉的（land）" if fall_scared else "慢慢放下的（land_soft）"])
				if not fall_scared and randf() < 0.5:
					_show_bubble(brain_line("landed"), 1.6)
				_land_thrown()
			_apply_pos()
		"talk":
			talk_left -= delta
			if talk_left <= 0.0 and pending == "":
				pending = "stop_talk"
				_hurry_rest(TALK_WRAP)
		"peek":
			ask_left -= delta
			if ask_left <= 0.0:
				_answer_peek("quiet")
		"hide":
			_hide_step(delta)
		"listen":
			listen_left -= delta
			if listen_left <= 0.0:
				_close_listen()
		"think":
			think_t += delta
			bubble_label.text = ["…", "……", "………"][int(think_t * 2.5) % 3]
		"sleep":
			sleep_left -= delta
			if sleep_left <= 0.0 and sprite.animation == "sleep" and pending == "":
				pending = "wake"
	if not home_path.is_empty():
		_home_step(delta)
	elif hurry and sprite.speed_scale == 0.0:
		sprite.speed_scale = 1.0
	if settle_anim != "":
		settle_t += delta
		if wait_anim == "" and settle_t > (1.0 if not home_path.is_empty() else SETTLE * 3.0):
			_settle_done()
	elif hurry and pending == "":
		hurry = false
		sprite.speed_scale = 1.0
	if cross_t >= 0.0:
		cross_t += delta
		sprite.modulate.a = clampf(cross_t / CROSS, 0.0, 1.0)
		fader.modulate.a = 1.0 - clampf((cross_t - CROSS) / (CROSS * 0.5), 0.0, 1.0)
		if cross_t >= CROSS * 1.5:
			_end_cross()
	if bubble.visible:
		bubble_left -= delta
		if bubble_left <= 0.0:
			var timed_out := choice_box.visible and riddle_cur >= 0 and box_text == riddle_text
			_hide_bubble()
			if timed_out:
				_riddle_timeout()
	if selftest:
		_selftest(delta)


func _ease_speed() -> void:
	if ease_max <= 0.0 or not (hurry or settle_anim != "") or String(sprite.animation) == "gaze":
		return
	var n := int(_anim()["frames"])
	var r := posmod((ease_goal - sprite.frame) * int(ease_dir), n)
	sprite.speed_scale = ease_dir * clampf(float(r) / ease_fr, ease_min, ease_max)


func _on_frame_changed() -> void:
	_ease_speed()
	if lift_to != "" and state in ["grab", "drag", "fall", "land"] and String(sprite.animation) in ["carry", "drag"] \
			and sprite.frame in _anim().get("rest", []):
		if lift_to == "land" or lift_to == "land_soft":
			var la := lift_to
			lift_to = ""
			_play(la)
		else:
			_lift_go(String(sprite.animation))
		return
	_preload(_idle_anim())
	_preload(_idle_name(idle_next))
	if settle_anim != "":
		if sprite.frame in _anim().get("rest", []) and not _wait_for(settle_anim, "settle"):
			_settle_done()
		return
	if String(sprite.animation) == "gaze":
		return
	if clock < sit_until and state == "react" and String(sprite.animation) == "sit" and _anim().has("loop_range"):
		var lr: Array = _anim()["loop_range"]
		if sprite.frame == int(lr[1]):
			sprite.frame = int(lr[0])
			return
	if clock < read_until and not story_on and state == "react" and react_anim == "read" and String(sprite.animation) == "read":
		var rb: Array = book_loop["read"]
		if sprite.frame == int(rb[1]) and not book_peek:
			if randf() < 0.12:
				book_peek = true
			else:
				sprite.frame = int(rb[0])
			return
		if sprite.frame == int(rb[3]):
			book_peek = false
			sprite.frame = int(rb[2])
			return
	if book_hold and story_on and state == "react" and book_loop.has(String(sprite.animation)):
		var bl: Array = book_loop[String(sprite.animation)]
		if sprite.frame == int(bl[1]) and not book_peek:
			sprite.frame = int(bl[0])
			return
		if sprite.frame == int(bl[3]):
			book_peek = false
			sprite.frame = int(bl[2])
			return
	if state == "walk" and peek_n > 0 and not _anim().has("dx") and String(sprite.animation).begins_with("side_"):
		peek_frames += 1
		var hf := _half_frames()
		if pending == "" and sprite.frame in _anim()["rest"] and peek_frames >= peek_n * hf - 2:
			pending = "stop"
			if selftest:
				print("%6.1f 秒    走了 %d 个半步，停（离探头那一点还差 %.0f，停步走 %.0f）" % [test_t, peek_n,
					absf(_feet().x - (peek_b - dir * (_peek_reach() - PEEK_POKE) * s)), _dx_sum(_side_anim("_stop")) * s])
	if pending == "" or not (sprite.frame in _anim()["rest"]):
		return
	if _wait_for(_pending_anim(), "pending"):
		return
	var p := pending
	pending = ""
	match state:
		"idle":
			if p == "walk":
				_away_add("walk")
				_start_walk()
			elif p == "talk":
				_away_add("talk")
				_start_talk(talk_text, false, talk_face)
			elif p == "react":
				_react()
			elif p == "fidget" and not fidgets.is_empty():
				var ev := _mini_event()
				if not ev.is_empty():
					_react(String(ev[0]), String(ev[1]))
				elif clock - mouse_moved_at < 300.0 and clock - skit_at > 1800.0 and randf() < 0.15 and _skit():
					pass
				else:
					var fa := fid_pre if fid_pre_set else _fidget_pick()
					fid_pre_set = false
					if fa != "":
						_away_add(fa)
						if fa == "read":
							_read_long()
						elif fa == "sit" and live_pace:
							sit_until = clock + randf_range(25.0, 60.0)
						var hush := live_pace and (clock - bubble_at < 120.0 or randf() >= FIDGET_SAY or (clock - mouse_moved_at > 600.0 and randf() < 0.7))
						_react(fa, "", false, hush)
			elif p == "focus_read":
				_read_long()
				_react("read", "", false, true)
			elif p == "focus_quiet":
				_react(focus_anim, "", false, true)
			elif p == "sleep":
				_away_add("sleep")
				_start_sleep()
			elif p == "say":
				_act()
			elif p == "come":
				if not _walk_to_mouse():
					seek_arrive = false
					_react("wave", "我就在这儿呀～")
			elif p == "listen":
				_start_listen()
		"walk":
			after_turn = "" if p == "stop" else p
			var sp := _side_anim("_stop")
			if side and not sp.is_empty():
				_set_state("stop")
				walk_end_at = clock
				ground_since = Time.get_unix_time_from_system()
				ground_at = clock
				_play(sp[0], sp[1])
			else:
				_set_state("turn_back")
				walk_end_at = clock
				ground_since = Time.get_unix_time_from_system()
				ground_at = clock
				if side:
					_cross_to_front()
				else:
					_play("from_r" if dir > 0 else "from_l")
		"talk":
			if p == "stop_talk":
				_to_idle()
			elif p == "react":
				_react()
		"pat":
			if p == "pat_out":
				_play("pat_out")
		"look":
			if p == "look_out":
				_play("look_%s_out" % look_side)
		"sleep":
			if p == "wake":
				_wake(false)


func _on_anim_finished() -> void:
	if pat_cold > 0 and state == "react" and String(sprite.animation) == react_anim:
		if pat_cold == 1 and info["anims"].has("tail_jolt"):
			pat_cold = 2
			react_anim = "tail_jolt"
			_play_soon("tail_jolt")
			_pat_cold_say()
			return
		pat_cold = 0
		if selftest:
			print("%6.1f 秒    还不熟被摸头：放完了，回到站着" % test_t)
		_to_idle()
		return
	match String(sprite.animation):
		"to_r", "to_l":
			var q := "q_r" if dir > 0 else "q_l"
			if state == "sulk":
				if info["anims"].has(q):
					_play(q)
			elif side and info["anims"].has(q):
				_play(q)
			elif peek_now:
				_start_peek()
			else:
				_begin_side_walk()
		"q_l", "q_r":
			if state == "sulk":
				pass
			elif state == "turn_back":
				_play("from_r" if dir > 0 else "from_l")
			elif peek_now:
				_start_peek()
			else:
				_begin_side_walk()
		"side_l_start", "side_r_start":
			var w := _side_anim()
			peek_frames = 0
			_play(w[0], w[1])
		"side_l_stop", "side_r_stop":
			if hide_phase == "go" and after_turn == "" and hide_di * (hide_edge - (pos.x + WIN_W * 0.5 * s)) > 0.0:
				_hide_arrive()
			elif peek_scr >= 0 and after_turn == "":
				_start_peek()
			else:
				_cancel_peek()
				_set_state("turn_back")
				_cross_to_front()
		"peek_l_in", "peek_r_in":
			var pk := _peek_anim("_out" if state == "hide" and hide_phase in ["found", "bored"] else "")
			_play(pk[0], pk[1])
		"peek_l_out", "peek_r_out":
			if state == "hide":
				_hide_after_out()
			elif peek_go and after_turn == "" and not stay:
				_go_through()
			else:
				_cancel_peek()
				_set_state("turn_back")
				_cross_to_front()
		"sulk_l_in", "sulk_r_in":
			_play("sulk_r" if dir > 0 else "sulk_l")
		"from_r", "from_l", "sulk_l_out", "sulk_r_out":
			_to_idle()
			if hide_phase in ["found", "bored"]:
				_hide_done()
			elif seek_arrive and after_turn == "" and clock - seek_at < 90.0:
				seek_arrive = false
				var sa := "please" if info["anims"].has("please") and randf() < 0.6 else "curious"
				_react(sa if info["anims"].has(sa) else "", brain_line("seek_arrive"))
			elif after_turn == "react":
				seek_arrive = false
				_react(queued_anim)
			elif after_turn == "talk":
				_start_talk(talk_text, false, talk_face)
			elif after_turn == "sleep":
				_start_sleep()
			elif after_turn == "listen":
				_start_listen()
			elif after_turn == "say":
				_act()
			elif bump_dir != 0 and not stay:
				var bd := bump_dir
				bump_dir = 0
				if not _plan_walk(bd, randf_range(260.0, 620.0) * s):
					_plan_walk(bd, 160.0 * s)
			after_turn = ""
			bump_dir = 0
			queued_anim = ""
		"wave", "peace", "happy", "smug", "bow", "stretch", "hum", "pout", "land", "land_soft", \
				"nod", "shake", "shy", "cry", "think", "laugh", "surprise", "excited", "love", "idea", "tea", "curious", "dizzy", "read", "duster", "memo", "wink", "please", "thumbsup", "giggle", 				"wing_stretch", "wing_tickle", "tail_jolt", "jolt_shy", "fly", "sneeze", "tail_watch", "shake_off", "munch", "rawr":
			_to_idle()
			if hide_phase == "start":
				_hide_go()
			elif say_line != "" and state == "idle" and pending == "":
				_act()
		"rps_rock", "rps_paper", "rps_scissors":
			_to_idle()
			_rps_result()
		"wake":
			if queued_anim == "pout":
				queued_anim = ""
				_react("pout")
			elif queued_anim == "listen":
				queued_anim = ""
				_to_idle()
				_start_listen()
			else:
				_to_idle()
				if say_line != "":
					_act()
				elif clock - sleep_at > 12.0 and ((randf() < 0.3 and live_pace) or test_dream):
					_dream()
				elif not live_pace or wake_by_master or randf() < 0.5 or clock - bubble_at > 300.0:
					_show_bubble(brain_line("wake"), 2.6)
		"doze":
			_play("sleep")
		"grab":
			if info["anims"].has("carry_up"):
				_lift_after("carry")
			else:
				_set_state("drag")
				_play("drag")
		"carry_up":
			_lift_after("drag")
		"drag_down":
			_lift_after("carry")
		"pat_in":
			_play("pat")
		"pat_out":
			if pat_sleepy and info["anims"].has("doze"):
				pat_sleepy = false
				_note("被主人摸头摸得睡着了")
				_start_sleep()
				_show_bubble(["呼……zzZ", "主人……再摸一下……呼……", "嘿嘿……好舒服……zzZ"][randi() % 3], 3.0)
				if selftest:
					print("%6.1f 秒    摸头摸睡着了：动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
			else:
				pat_sleepy = false
				_to_idle()
		"look_l_in", "look_r_in":
			_play("look_" + look_side)
		"look_l_out", "look_r_out":
			_to_idle()
		_:
			if state == "react":
				_to_idle()


func _begin_side_walk() -> void:
	_set_state("walk")
	if side:
		var st := _side_anim("_start")
		if st.is_empty():
			st = _side_anim()
		if info["anims"].has("q_r" if dir > 0 else "q_l"):
			_play(st[0], st[1])
		else:
			_play_cross(st[0], st[1])
	else:
		_play("walk_r" if dir > 0 else "walk_l")


func _cross_to_front() -> void:
	var q := "q_r" if dir > 0 else "q_l"
	if info["anims"].has(q):
		_play(q)
	else:
		_play_cross("from_r" if dir > 0 else "from_l")
const IDLE_W := {"idle": 2.0, "idle2": 4.0, "idle3": 1.5, "idle4": 1.2, "idle5": 1.2, "idle6": 1.0, "idle7": 1.3}
const IDLE_CALM := "idle2"
var idle_pick := "idle"
var idle_next := "idle"


func _idle_suffix() -> String:
	return "_up" if mood >= 80.0 else ("_down" if mood < 35.0 else "")


func _idle_name(pick: String) -> String:
	var suf := _idle_suffix()
	if info["anims"].has(pick + suf):
		return pick + suf
	if info["anims"].has("idle" + suf):
		return "idle" + suf
	return "idle"


func _idle_anim() -> String:
	return _idle_name(idle_pick)


func _roll_idle() -> void:
	var suf := _idle_suffix()
	var names: Array = []
	var ws: Array = []
	var total := 0.0
	for k in IDLE_W:
		if not info["anims"].has(String(k) + suf) or (k != IDLE_CALM and k == idle_pick):
			continue
		var w := float(IDLE_W[k])
		if k != IDLE_CALM and idle_pick != IDLE_CALM:
			w *= 0.25
		names.append(k)
		ws.append(w)
		total += w
	idle_next = "idle"
	var r := randf() * total
	for i in names.size():
		r -= float(ws[i])
		if r <= 0.0:
			idle_next = String(names[i])
			break


func _on_anim_looped() -> void:
	if state == "idle" and String(sprite.animation).begins_with("idle") and settle_anim == "":
		idle_pick = idle_next
		_roll_idle()
		if String(sprite.animation) != _idle_anim():
			_play(_idle_anim())


func _to_idle() -> void:
	sit_until = -1.0
	_set_state("idle")
	_play(_idle_anim())
	decide_in = randf_range(3.0, 7.0)
	if listen_next:
		listen_next = false
		_start_listen()


func _start_walk() -> void:
	var dist := (randf_range(400.0, 1400.0) if randf() < 0.75 else randf_range(1400.0, 3200.0)) * s
	var d := 1 if randf() < 0.5 else -1
	if not _plan_walk(d, dist):
		_plan_walk(-d, dist)


func _plan_walk(d: int, dist: float, from_side := false) -> bool:
	var half := WIN_W * 0.5 * s
	var cx := pos.x + half
	_floor_span()
	walk_f = 1.0
	peek_n = 0
	peek_now = false
	var lim := walk_hi if d > 0 else walk_lo
	var ask := -1
	var b := 0.0
	var j := _road_at(scr)
	while j >= 0:
		var nj := j + d
		if nj < 0 or nj >= road.size():
			break
		b = float(road[j][1]) if d > 0 else float(road[j][0])
		var rule := _rule_now(int(road[nj][2]))
		if rule == "allow":
			j = nj
			continue
		lim = b - d * EDGE * s
		if rule == "ask" and info["anims"].has("peek_l"):
			ask = int(road[nj][2])
		break
	var ml := _mate_limit(d, cx)
	if d * (ml - lim) < 0.0:
		lim = ml
		ask = -1
	var want := cx + d * dist
	if ask >= 0 and d * (want - lim) > 0.0:
		_plan_peek(d, ask, b, cx, from_side)
		return true
	var tx := minf(want, lim) if d > 0 else maxf(want, lim)
	if d * (tx - cx) < 150.0 * s:
		return false
	if d > 0:
		walk_hi = lim
	else:
		walk_lo = lim
	dir = d
	target_x = tx - half
	_go(from_side)
	return true


func _plan_peek(d: int, ask: int, b: float, cx: float, from_side: bool) -> void:
	var pk := "peek_r" if (d > 0 and info["anims"].has("peek_r")) else "peek_l"
	for suf in ["_in", "", "_out"]:
		_preload(pk + suf)
	dir = d
	peek_scr = ask
	peek_b = b
	peek_go = false
	var p := b - d * (_peek_reach() - PEEK_POKE) * s
	var dd := d * (p - cx) / s
	target_x = p - WIN_W * 0.5 * s
	walk_hi = maxf(walk_hi, p) if d > 0 else walk_hi
	walk_lo = minf(walk_lo, p) if d < 0 else walk_lo
	var fixed := _dx_sum(_side_anim("_start")) + _dx_sum(_side_anim("_stop"))
	var step := walk_speed * _half_frames() / _side_fps()
	if dd < fixed + step * 0.55:
		peek_now = true
		if selftest:
			print("%6.1f 秒    在边上了：原地探头（离那一点 %.0f）" % [test_t, dd])
		if from_side:
			_start_peek()
		else:
			_set_state("turn")
			_play("to_r" if dir > 0 else "to_l")
		return
	peek_n = maxi(1, roundi((dd - fixed) / step))
	walk_f = clampf((dd - fixed) / (peek_n * step), 0.8, 1.2)
	if selftest:
		print("%6.1f 秒    去第 %d 块屏边上（x %.0f）探头：走 %.0f = 起步停步 %.0f + %d 个半步 × %.0f，走路快慢 ×%.3f" % [test_t,
			ask + 1, b, dd, fixed, peek_n, step, walk_f])
	_go(from_side)


func _go(from_side: bool) -> void:
	if from_side:
		_begin_side_walk()
	else:
		_set_state("turn")
		_play("to_r" if dir > 0 else "to_l")


func _start_peek() -> void:
	peek_now = false
	walk_f = 1.0
	if pending != "" or stay:
		if pending != "":
			after_turn = pending
			pending = ""
		_cancel_peek()
		_set_state("turn_back")
		_cross_to_front()
		return
	var pk := _peek_anim("_in")
	_set_state("peek")
	_play(pk[0], pk[1])
	ask_left = ASK_WAIT
	ask_box.visible = true
	_show_bubble(brain_line("ask"), ASK_WAIT + 60.0)
	if selftest:
		var front := _feet().x + dir * _peek_reach() * s
		print("%6.1f 秒    探头：脚 x %.0f，最前面 x %.0f（屏幕边 %.0f，探过去 %.0f）；问：%s" % [test_t, _feet().x, front,
			peek_b, dir * (front - peek_b), bubble_label.text])


func _answer_peek(ans: String) -> void:
	if state != "peek" or peek_scr < 0:
		return
	var k := _screen_key(peek_scr)
	ask_box.visible = false
	match ans:
		"yes", "always":
			quiet_n.erase(k)
			if ans == "always":
				rules[k] = "allow"
				_save_settings()
			pass_until[k] = clock + PASS_SECS
			peek_go = true
			_note("想去隔壁那块屏，主人说可以")
			_show_bubble(brain_line("ask_yes"), 2.4)
		"no":
			quiet_n.erase(k)
			cool_until[k] = clock + COOL_NO
			peek_go = false
			_note("想去隔壁那块屏（主人可能在打游戏），主人说现在不行")
			_show_bubble(brain_line("ask_no"), 3.2)
		_:
			var qn := int(quiet_n.get(k, 0))
			quiet_n[k] = qn + 1
			cool_until[k] = clock + minf(COOL_QUIET * pow(2.0, qn), 3600.0)
			peek_go = false
			_show_bubble(brain_line("ask_quiet"), 3.2)
	if selftest:
		print("%6.1f 秒    [%s] %s" % [test_t, {"yes": "点了「来吧～」", "always": "点了「随时都行」", "no": "点了「现在不行」"}.get(ans, "没人理"),
			bubble_label.text])
	_set_state("peek_out")
	var pk := _peek_anim("_out")
	_play(pk[0], pk[1])


func _go_through() -> void:
	var into := peek_scr
	_cancel_peek()
	if not _plan_walk(dir, randf_range(600.0, 1400.0) * s, true):
		_set_state("turn_back")
		_cross_to_front()
	elif selftest:
		print("%6.1f 秒    走进第 %d 块屏" % [test_t, into + 1])


func _cancel_peek() -> void:
	peek_scr = -1
	peek_n = 0
	peek_now = false
	walk_f = 1.0
	if ask_box != null:
		ask_box.visible = false


func _peek_anim(kind := "") -> Array:
	var right: bool = dir > 0 and info["anims"].has("peek_r")
	return [("peek_r" if right else "peek_l") + kind, dir > 0 and not right]


func _bubble_btn(text: String, main: bool) -> Button:
	var bt := Button.new()
	bt.text = text
	bt.focus_mode = Control.FOCUS_NONE
	bt.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	bt.add_theme_font_override("font", font)
	bt.add_theme_font_size_override("font_size", roundi(22 * s))
	var ink := Color(1, 1, 1) if main else Color(0.27, 0.2, 0.45)
	for st in ["font_color", "font_hover_color", "font_pressed_color"]:
		bt.add_theme_color_override(st, ink)
	var fill := Color(0.431, 0.329, 0.769) if main else Color(0.955, 0.94, 0.995)
	for pair in [["normal", 0.0], ["hover", 0.08], ["pressed", 0.18]]:
		var bs := StyleBoxFlat.new()
		bs.bg_color = fill.darkened(pair[1]) if main else fill.darkened(pair[1] * 1.2)
		bs.border_color = Color(0.431, 0.329, 0.769)
		bs.set_border_width_all(maxi(1, roundi(2 * s)))
		bs.set_corner_radius_all(roundi(16 * s))
		bs.content_margin_left = 12 * s
		bs.content_margin_right = 12 * s
		bs.content_margin_top = 4 * s
		bs.content_margin_bottom = 6 * s
		bt.add_theme_stylebox_override(pair[0], bs)
	return bt


func _peek_reach() -> float:
	var pr: Dictionary = info.get("peek_reach", {})
	return float(pr.get("r" if (dir > 0 and info["anims"].has("peek_r")) else "l", 150.0))


func _react(anim := "", line := "", cross := false, quiet := false) -> void:
	pat_cold = 0
	react_anim = _act_lv(anim if anim != "" else String(reacts[randi() % reacts.size()]))
	var forced := react_forced
	react_forced = false
	if line != "" and not forced and not quiet:
		var fit := _fit_act(react_anim, line)
		if fit != react_anim:
			if selftest:
				print("%6.1f 秒    动作 %s 跟台词对不上，换成 %s：%s" % [test_t, react_anim, fit if fit != "" else "站着说", _voice(line)])
			if fit == "":
				_start_talk(line, cross)
				return
			react_anim = fit
	_preload(react_anim)
	if not info["anims"].has(react_anim):
		if selftest:
			print("%6.1f 秒    动作 %s 还没画，改成站着说" % [test_t, react_anim])
		if quiet:
			return
		if line == "":
			line = brain_line(react_anim if LINES.has(react_anim) else "click")
		_start_talk(line, cross)
		return
	if not quiet and not forced and (live_pace or test_soften) and REACT_SOFT.has(react_anim) \
			and say_line == "" and hide_phase == "" and pending == "":
		var rs: Array = REACT_SOFT[react_anim]
		var soft_face := "talk_" + String(rs[1])
		if info["anims"].has(soft_face) and (clock - float(react_last.get(react_anim, -1e9)) < float(rs[0]) \
				or (live_pace and randf() < float(rs[2]))):
			if line == "":
				line = brain_line(react_anim if LINES.has(react_anim) else "click")
			if selftest:
				print("%6.1f 秒    动作 %s 刚做过，换成带表情说话 %s" % [test_t, react_anim, soft_face])
			_start_talk(line, cross, String(rs[1]))
			return
	react_last[react_anim] = clock
	_set_state("react")
	if cross:
		_play_cross(react_anim)
	else:
		_play_settled(react_anim)
	if quiet:
		if selftest:
			print("%6.1f 秒    动作 %s（不说话）" % [test_t, react_anim])
		return
	if line == "":
		line = brain_line("poke" if react_anim == "pout" else (react_anim if LINES.has(react_anim) else "click"))
		if react_anim == "think" and mood < 35.0 and clock - lonely_said_at > _lonely_gap():
			lonely_said_at = clock
			line = brain_line("lonely")
	_show_bubble(line, maxf(3.0, line.length() * 0.2))
	if selftest:
		print("%6.1f 秒    动作 %s：%s" % [test_t, react_anim, bubble_label.text])


func _fit_act(anim: String, line: String) -> String:
	var t := _voice(line)
	var cue := _fit_cue(t)
	if cue != "" and (FIT_NEED.has(anim) or anim in ["", "talk"]):
		return cue
	if not FIT_NEED.has(anim) or _fit_has(String(FIT_NEED[anim]), t):
		return anim
	for r in FIT_TEXT:
		if _fit_has(String(r[0]), t) and info["anims"].has(String(r[1])):
			return String(r[1])
	var c := String(FIT_CALM.get(anim, ""))
	return c if info["anims"].has(c) else ""


func _fit_cue(t: String) -> String:
	var i := t.find("（")
	while i >= 0:
		var j := t.find("）", i)
		if j < 0:
			break
		var p := t.substr(i + 1, j - i - 1)
		for r in FIT_CUE:
			if _fit_has(String(r[0]), p) and info["anims"].has(String(r[1])):
				return String(r[1])
		i = t.find("（", j)
	return ""


func _fit_has(pat: String, t: String) -> bool:
	if not fit_rx.has(pat):
		fit_rx[pat] = RegEx.create_from_string(pat)
	return (fit_rx[pat] as RegEx).search(t) != null


func _fit_face(face: String, text: String) -> String:
	if not FIT_FACE.has(face) or _fit_has(String(FIT_FACE[face]), _voice(text)):
		return face
	return ""


func _poke() -> void:
	if state in ["peek", "peek_out"]:
		return
	if state == "hide":
		_hide_found()
		return
	if hide_phase == "go":
		_show_bubble(brain_line("hide_go_poke"), 2.0)
		return
	if state == "sulk":
		_sulk_poke()
		return
	_bond_touch("poke")
	if state == "react" and String(sprite.animation) == "sit" and _anim().has("loop_range") and sprite.frame <= int(_anim()["loop_range"][1]):
		sit_until = -1.0
		sprite.frame = int(_anim()["loop_range"][1])
		_show_bubble(brain_line("sit_poke"), 2.5)
		return
	var now := Time.get_ticks_msec() / 1000.0
	pokes = pokes.filter(func(x): return now - float(x) < 2.5)
	pokes.append(now)
	if pokes.size() >= 3 and info["anims"].has("pout") and state in ["idle", "talk", "look", "react"] and react_anim != "pout":
		pokes.clear()
		_note("被主人连着戳，生气了")
		if clock - mean_at < 300.0:
			sulk_next = true
		mean_at = clock
		if state == "react" and react_anim == "wake":
			queued_anim = "pout"
		else:
			_react("pout")
	elif focus_on and (state in ["idle", "talk", "look"] or (state == "react" and react_anim == "read")):
		_mood(1.0, "专心时被主人点了一下")
		var left := maxi(1, ceili((focus_until - clock) / 60.0))
		_react("nod" if info["anims"].has("nod") else "", brain_line("focus_poke") % left)
	else:
		var lonely := mood < 35.0
		_mood(2.0 if not lonely else 10.0, "被主人点了一下")
		if lonely and state in ["idle", "talk", "look"] and info["anims"].has("excited"):
			_react("excited", brain_line("welcome_back"))
		elif mood >= 80.0 and randf() < 0.3 and info["anims"].has("excited"):
			_request("react", "love" if info["anims"].has("love") and randf() < 0.5 else "excited")
		elif _poke_zone() != "" and state in ["idle", "talk", "look"]:
			var z := _poke_zone()
			var zz: Array = POKE_ZONES[z]
			_note(String(zz[2]))
			var za := String(zz[1])
			var alt: String = ZONE_ALT.get(z, "")
			var zl := brain_line("poke_" + z.get_slice("_", 0))
			var zc := _fit_cue(_voice(zl)) if POKE_FOLLOW_CUE else ""
			if zc != "":
				za = zc
			elif alt != "" and info["anims"].has(alt) and randf() < 0.35:
				za = alt
			_react(za if info["anims"].has(za) else "", zl)
		else:
			_request("react")


func _rps_offer() -> void:
	if selftest or rps_pop == null:
		return
	if not info["anims"].has("rps_rock"):
		rps_pop.popup(Rect2i(DisplayServer.mouse_get_position() + Vector2i(16, 16), Vector2i.ZERO))
		return
	rps_pop.popup(Rect2i(Vector2i(pos + sprite.position + Vector2(frame_size.x * 0.5 + 80.0, 230.0) * s), Vector2i.ZERO))


func _rps_throw(me: String) -> void:
	if state in ["peek", "peek_out", "listen", "think", "grab", "drag", "fall"]:
		return
	rps_me = me
	rps_her = String(RPS[randi() % RPS.size()])
	rps_guess = ""
	var total: int = rps_hist["rock"] + rps_hist["scissors"] + rps_hist["paper"]
	if total >= 3 and randf() < 0.35:
		var fav := "rock"
		for k in rps_hist:
			if int(rps_hist[k]) > int(rps_hist[fav]):
				fav = k
		rps_guess = fav
		rps_her = String(RPS[(RPS.find(fav) + 2) % RPS.size()])
	if selftest and test_rps != "":
		rps_her = test_rps
		rps_guess = ""
	rps_hist[me] = int(rps_hist[me]) + 1
	if info["anims"].has("rps_" + rps_her):
		_request("react", "rps_" + rps_her)
		return
	if state in ["idle", "talk", "look", "react"]:
		_rps_result()
		return
	rps_later = true
	if state == "walk" and pending == "":
		pending = "stop"
	elif state == "sleep":
		_wake()


func _rps_result() -> void:
	if rps_me == "" or rps_her == "":
		return
	var me := rps_me
	var her := rps_her
	rps_me = ""
	rps_her = ""
	var res := 0 if me == her else (1 if RPS[(RPS.find(her) + 1) % RPS.size()] == me else -1)
	rps_score[0 if res > 0 else (1 if res < 0 else 2)] += 1
	var line := brain_line("rps_tie" if res == 0 else ("rps_win" if res > 0 else "rps_lose"))
	if res > 0 and rps_guess == me:
		line = "嘿嘿～我就知道主人会出%s！" % RPS_NAME[me]
	elif res < 0 and rps_guess != "":
		line = "诶——！我还以为主人会出%s的……" % RPS_NAME[rps_guess]
	if not info["anims"].has("rps_" + her):
		line = "剪刀石头布——哈基米出%s！%s" % [RPS_NAME[her], line]
	if rps_score[0] + rps_score[1] >= 2:
		line += "（我 %d : 主人 %d）" % [rps_score[0], rps_score[1]]
	recent = recent.filter(func(r): return not String(r[1]).begins_with("跟主人猜拳"))
	_note("跟主人猜拳：主人出了%s，你出了%s，%s（比分 你 %d : 主人 %d）" % [RPS_NAME[me], RPS_NAME[her],
		["平局", "你赢了", "你输了"][res if res >= 0 else 2], rps_score[0], rps_score[1]])
	_mood(3.0, "跟主人玩猜拳")
	var act := "curious" if res == 0 else ("smug" if res > 0 else "pout")
	_react(act if info["anims"].has(act) else "", line)
	if res == 0:
		_rps_offer()
	if selftest:
		print("%6.1f 秒    猜拳：主人 %s，她 %s → %s；动画 %s，气泡：%s" % [test_t, RPS_NAME[me], RPS_NAME[her],
			["平局", "她赢", "主人赢"][res if res >= 0 else 2], sprite.animation, bubble_label.text])


func _hold_check() -> void:
	if not pressed or press_bubble or held >= 2:
		return
	var t := clock - press_t
	var was := held
	if held == 0 and t >= 1.0 and state in ["idle", "talk", "look"]:
		held = 1
		_note("主人按住你不放，像牵着你的手")
		_react("shy" if info["anims"].has("shy") else "", brain_line("hold"))
	elif held == 0 and t >= 1.0 and state == "sulk":
		held = 2
		_note("主人按住你不放，像牵着你的手")
		_sulk_end("hold")
	elif held == 1 and t >= 4.0 and state in ["idle", "talk", "look"]:
		held = 2
		_note("主人牵着你的手好久都没放")
		_react("love" if info["anims"].has("love") else "", brain_line("hold_long"))
	if selftest and held != was:
		print("%6.1f 秒    按住 %.1f 秒：牵手 %d，动画 %s，气泡：%s" % [test_t, t, held, sprite.animation, bubble_label.text])


func _unhold() -> void:
	if held == 1 and state in ["idle", "talk", "look", "react"] and not bubble_label.text.begins_with("啊"):
		_show_bubble(brain_line("hold_off"), 2.4)
	held = 0


func _set_follow(on: bool, quiet := false) -> void:
	follow_until = clock + 600.0 if on else -1e9
	follow_cool = 0.0
	menu.set_item_checked(menu.get_item_index(24), on)
	if on and stay:
		stay = false
		menu.set_item_checked(menu.get_item_index(3), false)
	if on:
		_note("主人让你跟着他走")
	if not quiet:
		_show_bubble(brain_line("follow_on" if on else "follow_off"), 3.0)


func _follow_step(delta: float) -> void:
	follow_cool -= delta
	if follow_cool > 0.0 or state != "idle" or pending != "":
		return
	follow_cool = 1.0
	if clock + 1.0 >= follow_until:
		_set_follow(false, true)
		_show_bubble(brain_line("follow_tired"), 3.0)
		return
	if absf(float(_mouse().x) - (pos.x + WIN_W * 0.5 * s)) > 260.0 * s and _walk_to_mouse():
		follow_cool = 2.0
		if selftest:
			test_follow += 1


func _land_thrown() -> void:
	if thrown <= 0.0:
		return
	var hard := thrown >= THROW_DIZZY
	var acts: Array = (THROWN_HARD_ACTS if hard else THROWN_ACTS).filter(func(a): return info["anims"].has(a))
	var act: String = String(acts[randi() % acts.size()]) if not acts.is_empty() else "none"
	if selftest:
		print("%6.1f 秒    落地：飞了 %.0f 像素" % [test_t, (pos.x - throw_x0) / s])
	say_line = brain_line("thrown_hard" if hard else "thrown")
	say_act = act
	say_face = ""
	if hard:
		_note(THROWN_HARD_NOTE)
	thrown = 0.0


func _lonely_gap() -> float:
	var t := clock - touched_at
	return LONELY_GAP * (1.0 + float(t > 7200.0) + float(t > 14400.0))


func _seek_check() -> bool:
	if touched_at > seek_at:
		seek_n = 0
	if stay or not _lv_gate(COME_LV) or clock < dodge_quiet or _panel_up() or focus_on or mood >= 35.0 or clock - mouse_moved_at > 60.0 or clock - touched_at < 1800.0 \
			or clock - seek_at < 1200.0 * pow(2.0, clampi(seek_n - 1, 0, 3)):
		return false
	if absf(float(_mouse().x) - (pos.x + WIN_W * 0.5 * s)) < 300.0 * s:
		return false
	seek_at = clock
	seek_n += 1
	seek_arrive = true
	_note("你有点寂寞，自己走到主人身边待着")
	if selftest:
		print("%6.1f 秒  [寂寞了，自己去找主人] 心情 %.0f，%d 分钟没理她（第 %d 趟，下回隔 %d 分钟）" % [test_t, mood, int((clock - touched_at) / 60.0), seek_n, int(20 * pow(2.0, clampi(seek_n - 1, 0, 3)))])
	if brain.has_key() and brain.ask("seek", _ctx() + "
（你有点寂寞，想走到主人鼠标旁边去待一会儿——嘴上不会承认，找个借口过去）"):
		return true
	say_line = brain_line("seek")
	say_act = "come"
	pending = "say"
	return true


func _poke_zone() -> String:
	var l := (Vector2(press_at) - pos - sprite.position) / s
	for z in POKE_ZONES:
		if (POKE_ZONES[z][0] as Rect2).has_point(l):
			return z
	return ""


func _stare_check(delta: float) -> void:
	stare_cool -= delta
	var m := _mouse()
	var l := (Vector2(m) - pos - sprite.position) / s
	if not BODY_BOX.has_point(l):
		stare_armed = true
		stare_t = 0.0
		stare_pos = m
		return
	if state != "idle" or pending != "" or pressed or Vector2(m - stare_pos).length() > 6.0 * s:
		stare_pos = m
		stare_t = 0.0
		return
	stare_t += delta
	if stare_t >= 4.0 and stare_armed and stare_cool <= 0.0 and info["anims"].has("shy"):
		stare_t = 0.0
		stare_armed = false
		stare_cool = 120.0
		_note("主人把鼠标停在你身上，一直盯着你看")
		_react("shy", brain_line("stare"))
		if selftest:
			print("%6.1f 秒    被盯着看 → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])


func _reply_bubble() -> void:
	if state in ["peek", "peek_out", "listen", "think"]:
		return
	_note("主人点了你的气泡，想回你的话")
	_request("listen")


func _double_click() -> void:
	if not pokes.is_empty():
		pokes.pop_back()
	if state in ["peek", "peek_out", "listen", "think"]:
		return
	_request("listen")


func _middle_click() -> void:
	_dodge()


const DODGE_QUIET := 600.0
const DODGE_LINES := [["好，我在这边待着。", "nod"], ["……让开了。", "none"], ["不挡着你了。", "none"],
	["我在这边。你慢慢忙。", "wave"], ["……挪好了。", "nod"], ["我就在这儿。有事叫我。", "none"]]


func _dodge() -> void:
	if not state in ["idle", "talk", "look", "react", "pat", "walk", "stop", "turn", "turn_back", "sleep"]:
		return
	_read_screens()
	var u: Rect2i = screens[scr]["use"]
	var lo := float(u.position.x) + EDGE * s
	var hi := float(u.end.x) - EDGE * s
	var cx := pos.x + WIN_W * 0.5 * s
	var d := 1 if cx < (lo + hi) * 0.5 else -1
	var stop_d := _dx_sum(_side_anim("_stop")) * s if side else 0.0
	var tx := (hi if d > 0 else lo) - d * stop_d
	if d * (tx - cx) < 150.0 * s:
		_show_bubble("哈基米已经在边上啦～", 2.0)
		dodge_quiet = clock + DODGE_QUIET
		return
	if hide_phase != "":
		hide_phase = ""
	if clock < follow_until:
		_set_follow(false, true)
	seek_arrive = false
	pending = ""
	after_turn = ""
	queued_anim = ""
	listen_next = false
	skit_steps = []
	say_line = ""
	say_act = ""
	say_face = ""
	_cancel_peek()
	walk_lo = lo
	walk_hi = hi
	dir = d
	dash_from = cx
	dash_to = tx
	dash_t = 0.0
	dash_len = clampf(absf(tx - cx) / s / 800.0, 1.0, 2.6)
	_set_state("dash")
	if side:
		var w := _side_anim()
		_play(w[0], w[1])
	else:
		_play("walk_r" if d > 0 else "walk_l")
	sprite.speed_scale = 2.5
	_note("主人让你躲到一边去了")
	_show_bubble("嗖——！", 1.0)
	if selftest:
		print("%6.1f 秒    躲开：从 %.0f 跑到 %.0f（这块屏 %.0f ~ %.0f），%.2f 秒" % [test_t, cx, tx, lo, hi, dash_len])


func _dash_step(delta: float) -> void:
	dash_t += delta
	var k := clampf(dash_t / dash_len, 0.0, 1.0)
	pos.x = lerpf(dash_from, dash_to, smoothstep(0.0, 1.0, k)) - WIN_W * 0.5 * s
	_track_screen(_feet())
	_apply_pos()
	if k < 1.0:
		return
	sprite.speed_scale = 1.0
	walk_end_at = clock
	dodge_quiet = clock + DODGE_QUIET
	var dl: Array = DODGE_LINES[_bag_idx("dodge", DODGE_LINES.size())]
	if pending == "say":
		pending = ""
	else:
		say_line = String(dl[0])
		say_act = String(dl[1])
		say_face = ""
		say_choices = []
	after_turn = "say"
	var sp := _side_anim("_stop")
	if side and not sp.is_empty():
		_set_state("stop")
		_play(sp[0], sp[1])
	else:
		_set_state("turn_back")
		if side:
			_cross_to_front()
		else:
			_play("from_r" if dir > 0 else "from_l")
	if selftest:
		print("%6.1f 秒    躲开：跑到了，身体中线 %.0f，停步转回来说「%s」" % [test_t, pos.x + WIN_W * 0.5 * s, say_line])


func _tickle() -> void:
	if not state in ["idle", "talk", "look"]:
		return
	var now := clock
	tickles = tickles.filter(func(x): return now - float(x) < 1.2)
	tickles.append(now)
	if tickles.size() < 4:
		return
	tickles.clear()
	if clock - tickled_at < 10.0 and info["anims"].has("pout"):
		tickled_at = -100.0
		_note("被主人挠痒痒挠太久，生气了")
		_react("pout", brain_line("tickle_mad"))
	else:
		tickled_at = clock
		_note("被主人挠痒痒")
		_react("laugh" if info["anims"].has("laugh") else "happy", brain_line("tickle"))


func _start_sleep(cross := false) -> void:
	_preload("doze")
	_preload("sleep")
	_preload("wake")
	_set_state("sleep")
	if cross:
		_play_cross("doze")
	else:
		_play_settled("doze")
	var hh0 := _hour()
	sleep_left = randf_range(30.0, 70.0) if hh0 >= 23 or hh0 < 6 else randf_range(14.0, 35.0)
	sleep_at = clock
	var hh := _hour()
	var cd := randf_range(900.0, 1500.0)
	if hh >= 23 or hh < 6:
		cd = 300.0
	elif clock - mouse_moved_at > 600.0:
		cd = 360.0
	elif hh >= 13 and hh < 15:
		cd = 600.0
	sleep_cool = clock + sleep_left + cd


func _wake(by_master := true) -> void:
	pending = ""
	wake_by_master = by_master
	_set_state("react")
	react_anim = "wake"
	_play("wake")
	if by_master:
		_note("打瞌睡被主人叫醒了")


func _start_talk(text: String, cross := false, face := "") -> void:
	face = _fit_face(face, text)
	_show_bubble(text, maxf(2.8, text.length() * 0.2))
	talk_left = maxf(1.8, text.length() * 0.14)
	_set_state("talk")
	var a := "talk_" + face if face != "" and info["anims"].has("talk_" + face) else "talk"
	_preload(a)
	if cross:
		_play_cross(a)
	else:
		_play_settled(a)


func _request(what: String, anim := "") -> void:
	if what == "react" and anim != "":
		react_anim = anim
	if hide_phase in ["start", "go"]:
		hide_phase = ""
	if state == "hide":
		_hide_found()
		if what == "listen":
			listen_next = true
		return
	match state:
		"idle", "talk", "look":
			if what == "react":
				_react(anim)
			elif what == "sleep":
				if info["anims"].has("sleep"):
					_start_sleep()
			elif what == "listen":
				_start_listen()
			else:
				_start_talk(talk_text, false, talk_face)
		"walk", "turn":
			pending = what
			queued_anim = anim
			_preload(anim)
		"sleep":
			if what != "sleep":
				_wake()
				if what == "listen":
					queued_anim = "listen"
		"listen":
			if what == "react":
				_close_listen()
		"stop", "peek_out":
			if after_turn == "":
				after_turn = what
				queued_anim = anim
				_preload(anim)
		"peek":
			after_turn = what
			queued_anim = anim
			_preload(anim)
			_answer_peek("quiet")
		"think":
			pass
		"sulk":
			if what == "listen":
				_start_listen()
			else:
				_sulk_poke()
		_:
			if what == "listen":
				listen_next = true


func _start_drag() -> void:
	seek_arrive = false
	if hide_phase != "":
		if state == "hide":
			_note("跟主人玩捉迷藏，被主人揪着头拎出来了")
		hide_phase = ""
	pending = ""
	after_turn = ""
	queued_anim = ""
	_cancel_peek()
	chat_box.visible = false
	swing = 0.0
	swing_v = 0.0
	hold_k = 0.0
	mouse_prev = Vector2(_mouse())
	mouse_vx = 0.0
	drag_speed = 0.0
	calm_t = 0.0
	scared = false
	lift_to = ""
	var was := String(sprite.animation)
	_set_state("grab")
	var smooth: bool = info["anims"].has("carry_up")
	if smooth and was in LIFT_ANIMS:
		if was != "grab":
			_set_state("drag")
		if was == "drag" or was == "carry_up":
			_lift_queue("carry")
	elif smooth:
		_note("被主人轻轻拎起来了")
		_play("grab")
		_show_bubble(brain_line("carry"), 1.6)
	elif info["anims"].has("carry"):
		_note("被主人轻轻拎起来了")
		_set_state("drag")
		_play("carry")
		_show_bubble(brain_line("carry"), 1.6)
	else:
		_note("被主人拎起来晃")
		_play("grab")
		_show_bubble(brain_line("drag"), 1.6)


func _drag_mood(delta: float) -> void:
	var slow_set: bool = info["anims"].has("carry")
	var smooth: bool = info["anims"].has("carry_up")
	if not scared:
		if drag_speed >= SCARE_SPEED:
			scared = true
			calm_t = 0.0
			if selftest:
				print("%6.1f 秒  拎着：太快了（鼠标 %.0f 像素/秒）" % [test_t, drag_speed])
			if slow_set and smooth:
				_note("被主人拎起来晃")
				_lift_queue("drag")
			elif slow_set:
				_note("被主人拎起来晃")
				_set_state("grab")
				_play("grab")
				_apply_swing()
			elif info["anims"].has("high") and state == "drag":
				_play("high")
				_apply_swing()
			_show_bubble(brain_line("high"), 1.6)
	else:
		calm_t = calm_t + delta if drag_speed < CALM_SPEED else 0.0
		if calm_t >= CALM_AFTER and (state == "drag" or (smooth and state == "grab")):
			scared = false
			if selftest:
				print("%6.1f 秒  拎着：慢下来 %.1f 秒，缓过来了" % [test_t, calm_t])
			if slow_set and smooth:
				_lift_queue("carry")
				_show_bubble(brain_line("calm"), 1.6)
			elif slow_set:
				_play("carry")
				_apply_swing()
				_show_bubble(brain_line("calm"), 1.6)
			elif String(sprite.animation) == "high":
				_play("drag")
				_apply_swing()


func _lift_hurry(secs: float) -> bool:
	var a := _anim()
	if not bool(a.get("loop", false)):
		return false
	var dist := int(a["frames"]) - sprite.frame
	for r in a.get("rest", [0]):
		var dd := int(r) - sprite.frame
		if absi(dd) < absi(dist):
			dist = dd
	if dist == 0:
		return true
	lift_hurry = true
	sprite.speed_scale = signf(dist) * clampf(absf(dist) / (secs * float(a.get("fps", fps))), 1.0, 3.0)
	if selftest and not test_soak:
		print("%6.1f 秒    拎着：%s 第 %d 帧%s放 %d 帧到静止帧，再换（%s）" % [test_t, sprite.animation, sprite.frame,
			"顺着" if dist > 0 else "倒着", absi(dist), lift_to])
	return false


func _lift_queue(to: String) -> void:
	lift_to = to
	var cur := String(sprite.animation)
	if cur == to:
		lift_to = ""
		if lift_hurry:
			lift_hurry = false
			sprite.speed_scale = 1.0
	elif cur in ["carry", "drag"] and _lift_hurry(LIFT_HURRY):
		_lift_go(cur)


func _lift_go(from: String) -> void:
	var to := lift_to
	lift_to = ""
	var mid := ""
	if from == "carry" and to == "drag":
		mid = "carry_up"
	elif from == "drag" and to == "carry":
		mid = "drag_down"
	if selftest and not test_soak:
		print("%6.1f 秒    拎着：%s → %s" % [test_t, from, mid if mid != "" else to])
	_play(mid if mid != "" and info["anims"].has(mid) else to)


func _lift_after(loop_anim: String) -> void:
	if state == "grab":
		_set_state("drag")
	var to := lift_to
	if to == "land" or to == "land_soft":
		lift_to = ""
		_play(to)
	elif to != "" and to != loop_anim:
		_lift_go(loop_anim)
	else:
		lift_to = ""
		_play(loop_anim)


func _lift_land(anim: String) -> void:
	var cur := String(sprite.animation)
	if info["anims"].has("carry_up") and cur in LIFT_ANIMS:
		lift_to = anim
		if not (cur in ["carry", "drag"]) or not _lift_hurry(0.12):
			return
	lift_to = ""
	_play(anim)


func _release() -> void:
	_read_screens()
	_set_screen(_screen_of(_feet() - Vector2(0.0, ground_y * 0.5 * s)))
	_set_state("fall")
	vy = 0.0
	vx = 0.0
	thrown = throw_v.length() / s
	if thrown >= THROW_MIN:
		var v := throw_v.limit_length(THROW_MAX * s)
		vx = v.x
		vy = minf(v.y, 0.0) * 0.8 - 0.3 * absf(v.x)
		throw_x0 = pos.x
		_note("被主人甩出去了")
		if selftest:
			print("%6.1f 秒  [甩出去] 速度 %.0f（横 %.0f，竖 %.0f）" % [test_t, thrown, vx / s, vy / s])
	else:
		thrown = 0.0
	throw_v = Vector2.ZERO
	var rel_anim := String(sprite.animation)
	var smooth: bool = info["anims"].has("carry_up")
	var calm_anims: Array = ["carry", "grab", "drag_down"] if smooth else ["carry"]
	fall_scared = scared or thrown > 0.0 or not (rel_anim in calm_anims) or not info["anims"].has("land_soft")
	if fall_scared and rel_anim != "drag" and smooth:
		_lift_queue("drag")
	elif fall_scared and rel_anim != "drag":
		_play("drag")
		_apply_swing()


func _start_listen() -> void:
	var from := String(sprite.animation)
	var was_sulk := state == "sulk"
	if was_sulk:
		_mood(5.0, "生闷气时主人来跟她说话")
		_note("生着闷气，主人来跟你说话了")
	_set_state("listen")
	if not from.begins_with("idle"):
		_play_cross(_idle_anim())
	listen_left = 40.0
	chat_edit.text = ""
	chat_edit.placeholder_text = String(CHAT_HINTS[hint_i % CHAT_HINTS.size()])
	if not said_hist.is_empty() and hint_i % 3 == 2:
		chat_edit.placeholder_text = "按 ↑ 能翻出刚才说过的话"
	hint_i += 1
	said_i = 0
	ask_box.visible = false
	focus_box.visible = false
	choice_box.visible = false
	chat_box.visible = true
	_show_bubble("……哼，主人想说什么？" if was_sulk else brain_line("listen"), 1e6)
	if not selftest:
		DisplayServer.window_move_to_foreground()
		get_window().grab_focus()
	chat_edit.grab_focus.call_deferred()


func _said_step(up: bool) -> bool:
	if said_hist.is_empty():
		return false
	said_i = clampi(said_i + (1 if up else -1), 0, said_hist.size())
	chat_edit.text = "" if said_i == 0 else String(said_hist[said_hist.size() - said_i])
	chat_edit.caret_column = chat_edit.text.length()
	listen_left = 40.0
	return true


func _close_listen() -> void:
	chat_box.visible = false
	_hide_bubble()
	if state == "listen":
		_to_idle()


func _send_chat(text: String) -> void:
	text = text.strip_edges()
	if state != "listen":
		return
	if text == "":
		_close_listen()
		return
	if said_hist.is_empty() or String(said_hist[-1]) != text:
		said_hist.append(text)
		if said_hist.size() > 20:
			said_hist.pop_front()
	_chat_now(text)


func _chat_now(text: String, prompt_line := "") -> void:
	chat_box.visible = false
	last_chat_at = clock
	_count("chat")
	chat_last = text
	tips_tried["chat"] = true
	_log_day(("主人说：「%s」" % text.left(60)) if prompt_line == "" else ("主人点了「%s」" % text.left(20)))
	_mood(4.0, "主人跟她说话")
	if prompt_line == "" and _parse_night(text):
		_night_set()
	if prompt_line == "" and truth_wait >= 0 and clock - truth_at < 300.0:
		var tq: Array = TRUTH_Q[truth_wait]
		truth_wait = -1
		var ans := RegEx.create_from_string("[！!。.～~，,？?…]+$").sub(text.strip_edges(), "").left(30)
		var ans2 := RegEx.create_from_string("^(嗯+|唔+|啊+)?[，,、 ]*(我(最|比较|很)?(喜欢|爱)(吃|听|看|玩|去|的)?|应该是|大概是|可能是|就是|是)").sub(ans, "")
		if ans2.length() >= 1:
			ans = ans2
		var secret := RegEx.create_from_string("不想说|不告诉|保密|秘密|不说").search(text) != null
		var none := RegEx.create_from_string("^(没有|没什么|没|不知道|不清楚|忘了|还没想好)").search(ans) != null
		var kept: bool = not secret and not none and String(tq[1]) != "" and brain.remember("主人%s：「%s」" % [tq[1], ans])
		_note("你问了主人「%s」，主人说：「%s」" % [tq[0], ans.left(20)] if not secret else "你问了主人「%s」，主人说是秘密" % tq[0])
		_mood(3.0, "主人回答了她的问题")
		if not brain.has_key():
			var tl: Array
			if secret:
				tl = ["嘿嘿，那是主人的小秘密～哈基米不问啦！", "wink"]
			elif none:
				tl = ["唔……那等主人想到了再告诉哈基米～", "nod"]
			elif String(tq[2]) != "":
				tl = [String(tq[2]).replace("{a}", ans.left(16)), String(tq[3])]
			else:
				tl = ["「%s」……记住啦！哈基米又多了解主人一点了～" % ans.left(16), _jot_act()]
			say_line = String(tl[0])
			say_act = String(tl[1]) if info["anims"].has(String(tl[1])) else "none"
			say_face = ""
			if selftest:
				print("%6.1f 秒    主人说（没接大脑）：%s → 记进记忆 %s" % [test_t, text, kept])
			_act(true)
			return
		prompt_line = "主人说：%s\n（你刚问了主人「%s」，这是主人的回答%s。真心地回应一两句（好奇、开心、心疼都行），可以顺着再聊一句）" % [text, tq[0],
			"，程序已经把它记进你的记忆了" if kept else ("（主人不想说，别追问）" if secret else "")]
	if clock - truth_at >= 300.0:
		truth_wait = -1
	if prompt_line == "" and good_wait != "" and clock - good_at < 300.0:
		var gq := good_wait
		good_wait = ""
		good_log[_day_str(0)] = text.left(60)
		if _ai_on():
			good_off.erase(_day_str(0))
		else:
			good_off[_day_str(0)] = true
		var keep: Array = []
		for k in 31:
			keep.append(_day_str(-k))
		for k in good_log.keys():
			if not String(k) in keep:
				good_log.erase(k)
		for k in good_off.keys():
			if not good_log.has(k):
				good_off.erase(k)
		_save_settings()
		_note("主人跟你说了今天的一件好事：「%s」" % text.left(30))
		var sad := RegEx.create_from_string("没有|没什么|不开心|好累|累死|烦|难过|糟糕|倒霉|不好").search(text) != null
		if not brain.has_key():
			if sad:
				say_line = "……这样啊。哈基米把它记下来啦，明天一定会更好的！主人今天也辛苦了。"
				say_act = "please" if info["anims"].has("please") else "nod"
			else:
				say_line = String(["「%s」……嘿嘿，记在小本子上啦！听起来好棒～", "哇～「%s」！哈基米也跟着开心起来了！记下来记下来～"][randi() % 2]) % text.left(20)
				say_act = _jot_act()
			say_face = ""
			if selftest:
				print("%6.1f 秒    主人说（没接大脑）：%s → 记进今天的好事" % [test_t, text])
			_act(true)
			return
		prompt_line = "主人说：%s\n（你刚问了主人「%s」，这是主人的回答，程序已经记进今天的日记了。真心地回应：好事就跟着开心、夸夸主人；不开心的事就温柔地安慰。一两句）" % [text, gq]
	good_wait = ""
	if prompt_line == "" and not chain_on and RegEx.create_from_string("成语接龙|玩接龙|接龙吧|来接龙").search(text) != null:
		_chain_start()
		return
	if prompt_line == "" and chain_on:
		chain_at = clock
		chain_ans = text
		if not brain.has_key():
			_chain_offline(text)
			return
		chain_wait = true
		var cg := _chain_got(text)
		if cg != "" and not cg in chain_used:
			chain_used.append(cg)
		prompt_line = "主人说：%s\n（你们在玩成语接龙：你上一个成语是「%s」，主人要用「%s」字（同音字也算）开头接一个四字成语。先判断主人接得对不对：对的话简短夸一句，再接一个用主人那个成语最后一个字（同音也行）开头的成语，用「」括起来放在最后；不对就指出来、让主人重接（这时别出新成语）；主人说不玩了、认输，或者你实在接不上，就认输或者结束游戏。这局用过的别再用：%s。一两句）" % [text, chain_last, chain_last.right(1), "、".join(PackedStringArray(chain_used))]
	if prompt_line == "" and guess_num >= 0:
		var gm := RegEx.create_from_string("^\\D{0,6}?(\\d{1,3})\\D{0,6}$").search(text.strip_edges())
		if gm != null and not "不玩" in text:
			_guess_try(int(gm.get_string(1)))
			return
		guess_num = -1
		guess_listen = false
		_note("跟主人玩猜数字，主人不玩了")
	if prompt_line == "" and RegEx.create_from_string("喝水了|喝了水|喝了一?杯水|喝完水|喝过水了").search(text) != null and _parse_remind(text).is_empty():
		var n := _drink(true)
		if not brain.has_key():
			var dl := _drink_line(n)
			say_line = String(dl[0])
			say_act = String(dl[1])
			say_face = ""
			_act(true)
			return
		prompt_line = "主人说：%s\n（主人喝了一杯水，程序帮你记下了：今天第 %d 杯%s）" % [text, n, "，今天的 8 杯喝够了！" if n == 8 else ""]
	if prompt_line == "" and RegEx.create_from_string("(今天|今日|这周|这星期|这礼拜|本周)?.{0,4}(花了|用了)多少|小账本|账本上").search(text) != null and not "你" in text:
		var sq := _spend_sum_line("周" in text or "星期" in text or "礼拜" in text)
		if not brain.has_key():
			say_line = sq
			say_act = "memo" if info["anims"].has("memo") else "none"
			say_face = ""
			if selftest:
				print("%6.1f 秒    主人说（没接大脑）：%s → %s" % [test_t, text, sq])
			_act(true)
			return
		prompt_line = "主人说：%s\n（程序算的小账本：%s 照着这个告诉主人，一两句）" % [text, sq]
	var spd := _parse_spend(text) if prompt_line == "" else []
	if not spd.is_empty():
		var tot := _spend_add(String(spd[0]), float(spd[1]))
		var nn: int = (spend_log.get(_day_str(0), []) as Array).size()
		if not brain.has_key():
			var v := float(spd[1])
			if v >= 500.0:
				say_line = ("「%s」%s 元" % [spd[0], _money(v)] if String(spd[0]) != "一笔" else "%s 元" % _money(v)) + "……好、好贵！……主人一定很喜欢吧？记下啦～今天一共 %s 元。" % _money(tot)
				say_act = "curious"
			elif tot >= 300.0:
				say_line = "记下啦：%s %s 元～今天已经花了 %s 元了，要省着点哦！" % [spd[0], _money(v), _money(tot)]
				say_act = "please"
			else:
				say_line = "记下啦：%s %s 元～今天一共 %s 元%s。" % [spd[0], _money(v), _money(tot), "（%d 笔）" % nn if nn > 1 else ""]
				say_act = _jot_act()
			if not info["anims"].has(say_act):
				say_act = "none"
			say_face = ""
			if selftest:
				print("%6.1f 秒    主人说（没接大脑）：%s → 记账 %s %s" % [test_t, text, spd[0], _money(float(spd[1]))])
			_act(true)
			return
		prompt_line = "主人说：%s\n（程序已经把「%s %s 元」记进你的小账本了，今天一共 %s 元（%d 笔）。答应主人记下了，一句；一笔花得多可以好奇问问买了什么，今天花得多可以温柔提醒省着点，别啰嗦；action 选 memo）" % [text, spd[0], _money(float(spd[1])), _money(tot), nn]
	var ow := _parse_offwork(text) if prompt_line == "" else -1
	if ow >= 0:
		_off_set(ow)
		if not brain.has_key():
			say_line = "好～主人 %s 下班，哈基米记住啦！快到点了会提醒你的～" % _hm(ow)
			say_act = _jot_act()
			say_face = ""
			if selftest:
				print("%6.1f 秒    主人说（没接大脑）：%s → 记下 %s 下班" % [test_t, text, _hm(ow)])
			_act(true)
			return
		prompt_line = "主人说：%s\n（程序已经记下主人工作日 %s 下班：快到点会提醒、到点给主人欢呼。答应主人记住了，一句）" % [text, _hm(ow)]
	var td := _parse_todo(text) if prompt_line == "" else ""
	if td != "":
		_todo_add(td)
		if not brain.has_key():
			say_line = String(["好～记在小本子上啦：「%s」。做完了跟我说哦！", "嗯嗯，「%s」——记下来啦！"][randi() % 2]) % td
			say_act = _jot_act()
			say_face = ""
			_act(true)
			return
		prompt_line = "主人说：%s\n（程序已经把「%s」记到你小本子的待办里了：答应主人记下了，action 选 memo）" % [text, td]
	var dn := _parse_todo_done(text) if prompt_line == "" else -1
	if dn >= 0:
		var tt := String(todos[dn][0])
		_todo_done(dn, true)
		if not brain.has_key():
			say_line = String(["「%s」完成啦！主人好棒！我帮你划掉啦～", "太好了！「%s」搞定！小本子上划掉咯～"][randi() % 2]) % tt
			say_act = "thumbsup" if info["anims"].has("thumbsup") else "happy"
			say_face = ""
			_act(true)
			return
		prompt_line = "主人说：%s\n（主人把你小本子上的待办「%s」做完了，程序已经帮你划掉了：夸夸主人）" % [text, tt]
	var cd := _parse_countdown(text) if prompt_line == "" else []
	if not cd.is_empty():
		var left := _countdown_add(String(cd[0]), int(cd[1]))
		if not brain.has_key():
			say_line = _countdown_say(String(cd[0]), left)
			say_act = _jot_act()
			say_face = ""
			_act(true)
			return
		prompt_line = "主人说：%s\n（程序帮主人记下了倒数日：「%s」，%s，%s：答应主人，帮他倒数，action 选 memo）" % [
			text, cd[0], _dn_word(int(cd[1])), "就是今天" if left == 0 else "还有 %d 天" % left]
	var bd := _parse_birthday(text) if prompt_line == "" else ""
	if bd != "":
		birthday = bd
		set_menu.set_item_text(set_menu.get_item_index(38), _birthday_item())
		_save_settings()
		_note("主人告诉你，主人的生日是%s" % _md_word(bd))
		var is_today := bd == _md()
		if not brain.has_key():
			say_line = ("诶！？今天就是主人的生日！？……生日快乐！主人！" if is_today else
				"记住啦！%s是主人的生日～到那天哈基米要第一个说生日快乐！" % _md_word(bd))
			say_act = "excited" if is_today and info["anims"].has("excited") else _jot_act()
			say_face = ""
			if selftest:
				print("%6.1f 秒    主人说（没接大脑）：%s → 记下生日 %s" % [test_t, text, bd])
			_act(true)
			return
		prompt_line = "主人说：%s\n（主人告诉你主人的生日是%s，程序已经帮你记在小本子上了%s）" % [text, _md_word(bd),
			"；今天就是主人的生日！惊喜地祝主人生日快乐，action 选 excited" if is_today else "：高兴地答应会记住、到那天第一个祝主人生日快乐，action 选 memo"]
	var pi := _present_parse(text) if prompt_line == "" else -1
	if pi >= 0:
		_present(pi)
		return
	var cm := _parse_call_me(text) if prompt_line == "" else ""
	if cm != "":
		var back := cm == "你"
		call_me = "" if back else cm
		set_menu.set_item_text(set_menu.get_item_index(229), _call_me_item())
		_save_settings()
		_note("主人让你以后叫主人「%s」" % cm)
		if not brain.has_key():
			say_line = ("好，那就还是叫「你」。" if back else String([
				"「%s」……%s！嘿嘿，叫出口有点害羞呢。" % [cm, cm],
				"好～以后就叫你「%s」啦！……%s～%s～（小声练习）" % [cm, cm, cm]][randi() % 2]))
			say_act = "nod" if back else "shy"
			say_face = ""
			if selftest:
				print("%6.1f 秒    主人说（没接大脑）：%s → 称呼「%s」" % [test_t, text, call_me])
			_act(true)
			return
		prompt_line = "主人说：%s\n（%s，程序已经记下了%s）" % [text,
			"主人让你还是叫「主人」" if back else "主人想让你以后叫主人「%s」" % cm,
			"" if back else "：有点害羞又开心地改口叫一声「%s」，action 选 shy" % cm]
	var tw := _parse_teach(text) if prompt_line == "" else ""
	if tw != "":
		taught.erase(tw)
		taught.append(tw)
		if _ai_on():
			taught_off.erase(tw)
		elif not taught_off.has(tw):
			taught_off.append(tw)
		while taught.size() > 12:
			taught.pop_front()
		_save_settings()
		_note("主人教你说「%s」" % tw)
		if not brain.has_key():
			say_line = String(["「%s」……%s！……嘿嘿，哈基米学会啦！", "嗯……%s？……%s！说得对不对？"][randi() % 2]) % [tw, tw]
			say_act = ["shy", "happy"][randi() % 2] if info["anims"].has("shy") else "nod"
			say_face = ""
			if selftest:
				print("%6.1f 秒    主人说（没接大脑）：%s → 学说「%s」" % [test_t, text, tw])
			_act(true)
			return
		prompt_line = "主人说：%s\n（主人在教你说「%s」，程序已经记下了，以后你闲着会偶尔说。认真地跟着学说一遍（line 里要有这句），开心或者有点害羞，action 选 shy 或 happy）" % [text, tw]
	var sw := _parse_sick(text) if prompt_line == "" else ""
	var well := prompt_line == "" and sw == "" and _parse_well(text)
	if sw != "":
		sick = [_day_str(0), sw]
		_src("sick")
		_save_settings()
		_mood(-3.0, "主人生病了")
		_note("主人说%s了，身体不舒服" % sw)
		if not brain.has_key():
			var sl: Array = [["诶？！主人%s了？……快、快去喝热水！哈基米给你泡杯热茶～" % sw, "tea"], ["呜……主人%s了……今天要好好休息，不许硬撑哦！" % sw, "please"]][randi() % 2]
			say_line = String(sl[0])
			say_act = String(sl[1]) if info["anims"].has(String(sl[1])) else "nod"
			say_face = ""
			if selftest:
				print("%6.1f 秒    主人说（没接大脑）：%s → 不舒服「%s」" % [test_t, text, sw])
			_act(true)
			return
		prompt_line = "主人说：%s\n（主人说身体不舒服（%s），程序记下了，今天会多关心主人。心疼又着急地关心，提醒喝热水、好好休息；action 选 tea 或 please）" % [text, sw]
	elif well:
		var was := String(sick[1])
		sick = []
		_save_settings()
		_mood(6.0, "主人病好了")
		_note("主人说%s好了" % was)
		if not brain.has_key():
			say_line = "太好了！！主人好起来了！……哈基米一直在担心呢！"
			say_act = "excited" if info["anims"].has("excited") else "happy"
			say_face = ""
			_hop(2)
			_act(true)
			return
		prompt_line = "主人说：%s\n（主人之前说%s，现在好了！开心得不得了，action 选 jump）" % [text, was]
	var gi := _parse_going(text) if prompt_line == "" else -1
	if gi >= 0:
		going = [gi, clock]
		_src("going")
		_note("主人说去%s了" % GOING[gi][2])
		if not brain.has_key():
			var gf: Array = GOING[gi][3]
			if _lv_now() < COOL_LV and GOING_SHY.has(String(GOING[gi][0])):
				gf = GOING_SHY[String(GOING[gi][0])][0]
			say_line = String(gf[_bag_idx("go_out%d" % gi, gf.size())])
			say_act = String(GOING[gi][4]) if info["anims"].has(String(GOING[gi][4])) else "wave"
			say_face = ""
			if selftest:
				print("%6.1f 秒    主人说（没接大脑）：%s → 去%s" % [test_t, text, GOING[gi][2]])
			_act(true)
			return
	if not brain.has_key():
		var rr := _parse_remind(text)
		var pk := _parse_pick(text) if rr.is_empty() else []
		if not pk.is_empty():
			_pick(pk)
			return
		if rr.is_empty():
			var hit := _offline_reply(text)
			say_line = hit[0]
			say_act = hit[1]
			say_face = hit[2]
			if String(hit[1]) == "pout":
				_mood(-5.0, "被主人说笨蛋")
				hurt_at = clock
				_note("主人说了让你难过的话")
				if clock - mean_at < 600.0:
					sulk_next = true
				mean_at = clock
		else:
			_add_reminder(float(rr[0]), String(rr[1]))
			say_line = String(rr[2])
			say_act = _jot_act()
		if selftest:
			print("%6.1f 秒    主人说（没接大脑）：%s" % [test_t, text])
		_act(true)
		return
	if not String(sprite.animation).begins_with("idle"):
		_play_cross(_idle_anim())
	_set_state("think")
	think_t = 0.0
	_show_bubble("…", 60.0)
	if selftest:
		print("%6.1f 秒    主人说：%s" % [test_t, text])
	var prompt := _ctx() + "\n" + (prompt_line if prompt_line != "" else "主人说：" + text)
	if not brain.ask("chat", prompt):
		if brain.busy:
			chat_wait = prompt
			brain.discard()
		else:
			_on_brain_reply("chat", "", "net", false)


func _idle_talk() -> bool:
	if clock - mouse_moved_at > 600.0 or not brain.can_idle_talk():
		return false
	return brain.ask("idle", _ctx() + "\n（没人说话）")


func _on_brain_reply(tag: String, line: String, act: String, ok: bool) -> void:
	var fed := tag == "feed" and feed_wait
	if tag == "feed":
		feed_wait = false
	if chat_wait != "":
		var p := chat_wait
		chat_wait = ""
		if ok:
			brain.drop_last()
		if not brain.ask("chat", p):
			_on_brain_reply("chat", "", "busy", false)
		return
	if tag == "feed" and not fed:
		if ok:
			brain.drop_last()
		if selftest:
			print("%6.1f 秒    大脑回来 [feed]：吃完没等到、写好的那句已经说过了，这句不要（%s）" % [test_t, line if ok else act])
		return
	if selftest:
		print("%6.1f 秒    大脑回来 [%s]：%s（%s）" % [test_t, tag, line if ok else "出错 " + act, act if ok else ""])
	if ok:
		_keep(line)
	if ok and tag == "chat" and line != "":
		_log_day("你答：「%s」" % line.left(50))
	if tag == "story":
		if state in ["think", "idle", "talk", "look"]:
			var sp: Array = _story_split(line) if ok else []
			_story_play(sp if sp.size() >= 2 else _story_pick())
		return
	if tag == "letter":
		if state in ["think", "idle", "talk", "look"]:
			var lp: Array = _story_split(line) if ok else []
			if lp.size() >= 2 and "——" in line and not "——" in String(lp[-1]):
				lp[-1] = String(lp[-1]) + " " + line.substr(line.rfind("——")).strip_edges()
			story_kind = "letter"
			_story_play(lp if lp.size() >= 2 else _letter_parts())
		return
	if tag == "chat" and chain_wait:
		chain_wait = false
		if not ok and state in ["think", "idle", "talk", "look"]:
			_chain_offline(chain_ans)
			return
		if ok:
			_chain_from_brain(line)
	if tag == "clip":
		if ok:
			brain.shrink_last("（主人复制了一段文字让你帮忙看：「%s」）" % (clip_last.left(40) + ("……" if clip_last.length() > 40 else "")))
		if state in ["think", "idle", "talk", "look"]:
			var cp: Array = _story_split(line) if ok else []
			if selftest:
				print("%6.1f 秒    [看复制的] 大脑说的拆成 %d 段" % [test_t, cp.size()])
			if cp.is_empty():
				_clip_say(_clip_offline(clip_last), "……脑子没连上。" if not ok else "")
			else:
				story_kind = "clip"
				_story_play(cp)
		return
	if ok and tag == "diary" and line != "" and today_day != "" and String(diary_by.get(today_day, "")) != "brain":
		diary_by[today_day] = "say"
		_diary_keep(today_day, line)
	if not ok:
		if tag == "gift":
			line = gift_line_canned()
			act = "excited"
		elif tag == "diary":
			line = _diary_line()
			act = "memo" if info["anims"].has("memo") else "none"
		elif tag == "bed":
			var bo := _bed_offline()
			line = String(bo[0])
			act = String(bo[1]) if info["anims"].has(String(bo[1])) else "none"
		elif tag == "week":
			line = _week_line(week_stats, false)
			act = "memo" if info["anims"].has("memo") else "none"
		elif tag == "feed":
			line = snack_line
			act = "none"
		elif tag == "coax":
			var pk := _coax_pick(coax_cur)
			line = String(pk[0])
			act = String(pk[1])
		elif tag == "offwork":
			line = String(off_fb[0])
			act = String(off_fb[1]) if info["anims"].has(String(off_fb[1])) or String(off_fb[1]) == "jump" else "none"
		elif tag == "fortune":
			line = _fortune_line()
			act = _fortune_anim()
		elif tag == "secret":
			var sp: Array = SECRETS[_bag_idx("secret", SECRETS.size())]
			line = String(sp[0])
			act = String(sp[1])
		elif tag == "mind":
			var mo := _mind_offline()
			line = String(mo[0])
			act = String(mo[1])
		elif tag != "chat":
			return
		elif not _parse_remind(chat_last).is_empty():
			var rr := _parse_remind(chat_last)
			_add_reminder(float(rr[0]), String(rr[1]))
			line = String(rr[2])
			act = _jot_act()
		else:
			line = _brain_err(act)
			act = "none"
	var face: String = brain.last_face if ok else ""
	var choices: Array = brain.last_choices.duplicate() if ok else []
	if tag == "seek":
		act = "come"
	if act == "hide" and tag != "chat":
		act = "wink" if info["anims"].has("wink") else "none"
	if act == "come" and tag != "chat" and not _lv_gate(COME_LV):
		act = "none"
	if tag == "focus" and focus_tea and info["anims"].has("tea"):
		act = "tea"
	if act == "focus" and tag != "chat":
		act = "read" if info["anims"].has("read") else "none"
	if act == "skit" and tag == "idle" and not focus_on:
		pass
	elif act in ["riddle", "fortune", "meal", "relax", "diary", "guess", "story", "skit"] and tag != "chat":
		act = "none"
	if not tag in ["chat", "gift", "diary", "feed", "fortune", "coax", "week", "secret", "mind"]:
		if (state == "idle" and pending == "") or (tag == "back" and state == "react"):
			say_line = line
			say_act = act
			say_face = face
			say_choices = choices
			if state == "idle":
				pending = "say"
		elif tag in ["focus", "hide", "sit", "late"] and not state in ["listen", "think", "peek", "hide"]:
			_show_bubble(line, maxf(3.0, line.length() * 0.2))
		else:
			brain.drop_last()
		return
	if memo_next and tag == "chat":
		memo_next = false
		if ok and act in ["none", "nod"] and info["anims"].has("memo"):
			act = "memo"
	say_line = line
	say_act = act
	say_face = face
	say_choices = choices
	if state in ["think", "idle", "talk", "look", "listen"]:
		chat_box.visible = false
		_act(true)
	elif tag in ["gift", "feed"] and state == "react":
		pass
	elif state in ["grab", "drag", "fall", "land", "react", "pat", "sleep"]:
		_show_bubble(line, maxf(3.0, line.length() * 0.2))
		say_line = ""
		say_act = ""
		say_face = ""
		say_choices = []


func _act(cross := false) -> void:
	var line := say_line
	var act := say_act
	var face := say_face
	var choices := say_choices
	say_line = ""
	say_act = ""
	say_face = ""
	say_choices = []
	if line == "":
		quiz_cur = ""
		return
	say_pages = []
	if choices.is_empty() and not act in ACT_OWN_LINE:
		var pgs: Array = _read_pages(line)
		if pgs.size() > 1:
			line = String(pgs.pop_front())
			say_pages = pgs
			say_pages_face = face
			say_pages_n = 0
			if selftest:
				print("%6.1f 秒    [话长，分 %d 页说] 第 1 页：%s" % [test_t, pgs.size() + 1, line])
	if act == "sleep" and info["anims"].has("doze"):
		_start_sleep(cross)
		_show_bubble(line, maxf(3.0, line.length() * 0.2))
	elif act == "come":
		_show_bubble(line, maxf(3.0, line.length() * 0.2))
		if state != "idle":
			_to_idle()
		pending = "come"
	elif act == "follow":
		_show_bubble(line, maxf(3.0, line.length() * 0.2))
		if state != "idle":
			_to_idle()
		_set_follow(true, true)
	elif act == "hide":
		_start_hide(line)
	elif act == "focus":
		if info["anims"].has("read"):
			_react("read", line, cross)
		else:
			_start_talk(line, cross, face)
		_start_focus(float(focus_mins), true)
	elif act == "skit":
		_react("wink" if info["anims"].has("wink") else "nod", line, cross)
		_skit()
	elif act == "jump":
		react_forced = true
		_react("excited" if info["anims"].has("excited") else "happy", line, cross)
		_hop(2)
	elif act == "stroll":
		_show_bubble(line, maxf(3.0, line.length() * 0.2))
		if state != "idle":
			_to_idle()
		if not stay and clock >= dodge_quiet and not _panel_up():
			pending = "walk"
	elif act == "riddle":
		_riddle_start(line)
		return
	elif act == "fortune":
		_fortune(line)
		return
	elif act == "guess":
		_guess_start(line)
		return
	elif act == "diary":
		_say_here(line, _jot_act())
		diary_wait = true
		return
	elif act == "meal":
		_meal(line)
		return
	elif act == "relax" and info["anims"].has("nod"):
		_relax(line)
		return
	elif act == "story" and info["anims"].has("read"):
		_story(line)
		return
	elif act == "rps" and rps_pop != null:
		_start_talk(line, cross, face)
		_rps_offer()
	elif act != "none" and info["anims"].has(act):
		_react(act, line, cross)
	else:
		_start_talk(line, cross, face)
	if not choices.is_empty() and state in ["talk", "react"]:
		_offer_choices(line, choices)
	else:
		quiz_cur = ""
	if remind_hold:
		remind_hold = false
		bubble_left = maxf(bubble_left, maxf(8.0, line.length() * 0.35))
	if selftest:
		print("%6.1f 秒    说：%s（动作 %s，状态 %s，动画 %s）" % [test_t, bubble_label.text, act, state, sprite.animation])


func _brain_err(why: String) -> String:
	if why == "net":
		return "唔……脑子连不上网了。"
	if why in ["http_401", "http_403"]:
		return "钥匙好像不对……（面板 → 设置 → AI 模型 →「打开…」看看 key）"
	if why == "http_429" or why.begins_with("http_5"):
		return "脑子有点挤……等一下再问我～"
	if why == "refusal":
		return "这个……我不太好说呢。"
	if why == "busy":
		return "等、等一下，我还在想上一句……"
	return "诶？刚才想到哪儿了……（brain.log 里有原因）"


func _ctx() -> String:
	var t := Time.get_datetime_dict_from_system()
	var wd: String = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"][int(t["weekday"])]
	var parts := ["%d月%d日 %s %02d:%02d" % [t["month"], t["day"], wd, t["hour"], t["minute"]]]
	var doing := {"sulk": "生主人的闷气，扭过头去不理主人（主人哄你、道歉的话就消气）", "hide": "跟主人玩捉迷藏，躲在屏幕边外面", "idle": "站着", "talk": "说话", "look": "看着主人的鼠标", "sleep": "打瞌睡", "walk": "散步", "react": "做小动作"}
	if not state in ["listen", "think"]:
		parts.append("你刚才在%s" % doing.get(state, "站着"))
	var away := (clock - mouse_moved_at) / 60.0
	parts.append("主人的鼠标 %d 分钟没动了" % int(away) if away >= 2.0 else "主人在电脑前")
	parts.append("你现在" + _mood_word())
	if today_t >= 1800.0:
		parts.append("主人今天在电脑前一共%s了" % _fmt_mins(int(today_t / 60.0)))
	if _days_together() >= 2:
		parts.append("你来到主人身边第 %d 天了" % _days_together())
	var hn := _holiday_note()
	if hn != "":
		parts.append(hn)
	if not todos.is_empty():
		parts.append("你小本子上记着主人的待办：%s" % "、".join(todos.slice(0, 5).map(func(t): return "「%s」" % t[0])))
	if not countdowns.is_empty():
		parts.append("主人的倒数日：%s" % _countdown_note())
	if loc_off.has("feel"):
		pass
	elif _master_feel_on(0) != "":
		parts.append("主人今天说心情%s" % _master_feel_on(0).trim_suffix("！"))
	elif _master_feel_on(-1) in ["不太好", "还是不太好"]:
		parts.append("主人昨天说心情不太好")
	var wsh: Array = WISHES[_wish()]
	if wish_done:
		parts.append("你今天的小愿望（%s）已经实现了，很开心" % wsh[4])
	else:
		parts.append("你今天有个小愿望：%s%s（主人还不知道，可以偶尔不经意地暗示一下，别每句都提）" % [wsh[4], "，还差 %d 次" % _wish_left() if int(wsh[2]) > 1 else ""])
	if not presents.is_empty():
		parts.append("主人送过你的礼物：%s（你都好好收着）" % _present_note())
	if call_me != "":
		parts.append("主人想让你叫主人「%s」（说话时用「%s」代替「主人」）" % [call_me, call_me])
	var spn: Array = spend_log.get(_day_str(0), [])
	if not spn.is_empty():
		parts.append("主人今天在你的小账本上记了 %d 笔账，一共 %s 元（这周 %s 元）" % [spn.size(), _money(_spend_day(_day_str(0))), _money(_spend_week())])
	if chain_on:
		parts.append("你们正在玩成语接龙（上一个是「%s」）" % chain_last)
	if off_at >= 0:
		var nw := _off_now()
		var ow := ""
		if _off_wd() in [0, 6]:
			ow = "（今天周末）"
		elif nw >= off_at:
			ow = "（现在已经过了下班时间）"
		elif off_at - nw <= 120:
			ow = "（还有 %d 分钟下班）" % (off_at - nw)
		parts.append("主人工作日 %s 下班%s" % [_hm(off_at), ow])
	if streak >= 2:
		parts.append("主人连续 %d 天来看你了" % streak)
	if satiety < FULL_HUNGRY:
		parts.append("你肚子饿了（饱食度 %d / 100）" % ceili(satiety))
	elif satiety >= FULL_STUFFED:
		parts.append("你刚吃得饱饱的")
	if bond_lv > 0:
		parts.append("你和主人：%s亲密度 Lv.%d（越高越熟；这个熟悉程度说话的分寸：%s。你们是什么关系、你是什么样的没有定好，照你记得的相处和日记来，只是亲近的程度别超过这个分寸）" % [
			("一起待了%s，" % _fmt_mins(company_n * 10)) if company_n >= 6 else "", bond_lv, _bond_tone()])
		var la := _locked_acts()
		if la != "":
			parts.append("这些动作你们还没熟到那一步，先不做（action 别选）：%s%s" % [la, "；也还不会自己跑到他身边去（他叫你过来可以）" if _lv_now() < COME_LV else ""])
	var bh := _hour()
	if bh >= 5 and bh < 20 and int(bed_log.get(_day_str(-1), 0)) >= BED_LATE:
		var bn := _bed_late_n()
		parts.append("主人昨晚 %s才离开电脑（熬夜了%s）" % [_bed_word(int(bed_log[_day_str(-1)])), "，最近五晚有 %d 晚熬过了零点半" % bn if bn >= 2 else ""])
	if bed_promise == _day_str(-1 if bh < 5 else 0) and not loc_off.has("bed"):
		parts.append("主人今天早上答应你今晚早点睡")
	if sick.size() == 2 and String(sick[0]) == _day_str(-1 if _hour() < 5 else 0) and not loc_off.has("sick"):
		parts.append("主人今天说%s，身体不舒服（多关心、提醒多喝热水早点休息，别闹他）" % sick[1])
	if good_log.has(_day_str(0)) and not good_off.has(_day_str(0)):
		parts.append("主人今天跟你说了一件好事：「%s」" % good_log[_day_str(0)])
	var tgh := taught.filter(func(x): return not taught_off.has(x))
	if not tgh.is_empty():
		parts.append("主人教过你说：%s（偶尔可以自然地用上，别每句都说）" % "、".join(tgh.slice(-5).map(func(x): return "「%s」" % x)))
	if not crave_got and _crave() >= 0:
		parts.append("你今天特别想%s（主人还不知道，可以偶尔不经意地暗示一下，别每句都提）" % _crave_word())
	if focus_on:
		parts.append("主人正在专心做事，你在旁边安静看书陪着（%d 分钟的番茄钟，还剩 %d 分钟）：别打扰他，他找你说话就简短回答、提醒他专心" % [
			roundi(focus_len / 60.0), maxi(1, ceili((focus_until - clock) / 60.0))])
	elif clock < break_until:
		parts.append("主人刚专心完一轮，正在休息")
	if focus_n > 0:
		parts.append("主人今天专心了 %d 轮番茄钟" % focus_n)
	if int(day_stats.get("water", 0)) > 0:
		parts.append("主人今天喝了 %d 杯水" % int(day_stats["water"]))
	if _fortune_today():
		parts.append("你今天帮主人抽的签是%s（宜%s，忌%s，幸运物%s）" % [fortune[1], fortune[2], fortune[3], fortune[4]])
	var sn := _stats_note()
	if sn != "":
		parts.append("今天" + sn)
	if last_chat_at >= 0.0 and state != "think":
		parts.append("上次跟主人聊天是 %d 分钟前" % int((clock - last_chat_at) / 60.0))
	for r in reminders.slice(0, 2):
		parts.append("你答应了 %s 提醒主人「%s」" % [_fmt_due(float(r[0])), r[1]])
	recent = recent.filter(func(r): return clock - float(r[0]) < 600.0)
	for r in recent.filter(func(x): return not _off_r(x)):
		parts.append("%d 分钟前%s" % [int((clock - float(r[0])) / 60.0), r[1]] if clock - float(r[0]) >= 60.0 else "刚才" + String(r[1]))
	return "[" + "；".join(parts) + "]"


const SULK_MAX := 60.0
const MOOD_EVENTS := {"被主人甩出去了": 3.0, "被主人使劲甩出去，稳稳落地了": 3.0, "主人按住你不放，像牵着你的手": 4.0, "主人牵着你的手好久都没放": 6.0, "被主人挠痒痒": 5.0, "被主人挠痒痒挠太久，生气了": -6.0, "被主人摸了头": 8.0, "被主人连着戳，生气了": -12.0, "打瞌睡被主人叫醒了": -1.0, "被主人拎起来晃": -2.0,
	"想去隔壁那块屏，主人说可以": 4.0, "想去隔壁那块屏（主人可能在打游戏），主人说现在不行": -2.0}


func _mood(dv: float, why := "") -> void:
	var was := mood
	mood = clampf(mood + dv, 0.0, 100.0)
	touched_at = clock
	if selftest and dv != 0.0:
		print("%6.1f 秒    心情 %.0f → %.0f（%s）" % [test_t, was, mood, why])


func _mood_word() -> String:
	if mood >= 80.0:
		return "很开心"
	if mood >= 62.0:
		return "心情不错"
	if mood >= 42.0:
		return "心情一般"
	if clock - hurt_at < 1800.0:
		return "有点难过（主人刚才说了让你伤心的话）" if mood >= 25.0 else "很委屈（主人刚才说了让你伤心的话）"
	if mood >= 25.0:
		return "有点寂寞（主人好久没理你了）"
	return "有点委屈（主人好久没理你了）"


func _note(what: String) -> void:
	for k in STATS:
		if what.begins_with(String(STATS[k])) and not (k == "tickle" and what != String(STATS[k])):
			_count(k)
	for b in BOND_NOTES:
		if what.begins_with(String(b)):
			_bond_touch(String(BOND_NOTES[b]))
	for k in TIPS:
		if String(TIPS[k][0]) != "" and what.begins_with(String(TIPS[k][0])) and not tips_tried.has(k):
			tips_tried[k] = true
	if MOOD_EVENTS.has(what):
		_mood(MOOD_EVENTS[what], what)
	elif what.begins_with("主人把文件拖给了你"):
		_mood(10.0, "拖文件给她")
	var off := not _ai_on()
	if off:
		what = _plain_of(what)
	recent = recent.filter(func(r): return r[1] != what)
	recent.append([clock, what, off])
	if recent.size() > 4:
		recent.pop_front()
	if not "点整报了时" in what and not what.begins_with("你掏出小本子"):
		_log_day(what)


var gift_name := ""


func _chime_check(force_hour := -1) -> void:
	var t := Time.get_datetime_dict_from_system()
	var h := int(t["hour"]) if force_hour < 0 else force_hour
	if chime_hour < 0 and force_hour < 0:
		chime_hour = h
		return
	if not chime_on or h == chime_hour or (force_hour < 0 and int(t["minute"]) > 2) or focus_on:
		return
	if state != "idle" or pending != "" or clock - mouse_moved_at > 600.0:
		return
	chime_hour = h
	_note("%d 点整报了时" % h)
	var day := _day_note(t)
	var day_hint := "；今天是%s，可以提一句" % day if day != "" else ""
	if brain.has_key() and brain.ask("chime", _ctx() + "\n（整点了：现在 %d 点。报个时，顺便说一句跟这个时间有关的话%s）" % [h, day_hint]):
		return
	var c := _day_line(t, h)
	if c.is_empty():
		c = _chime_line(h)
	say_line = c[0]
	say_act = c[1] if info["anims"].has(c[1]) else "none"
	pending = "say"
	if selftest:
		print("%6.1f 秒  [整点 %d 点] %s（%s）" % [test_t, h, say_line, say_act])


func _late_check(force_hour := -1) -> void:
	var t := Time.get_datetime_dict_from_system()
	var h := int(t["hour"]) if force_hour < 0 else force_hour
	if h >= 5 and h < 23:
		late_n = 0
		return
	if h >= 23 or (force_hour < 0 and int(t["minute"]) < 20):
		return
	if (force_hour < 0 and clock < 600.0) or clock - late_at < 3000.0 or clock - mouse_moved_at > 60.0:
		return
	if state != "idle" or pending != "":
		return
	late_at = clock
	late_n += 1
	_note("已经 %d 点了，主人还没睡，你催了第 %d 次" % [h, late_n])
	var promised := bed_promise == _day_str(-1 if h < 5 else 0)
	if brain.has_key() and brain.ask("late", _ctx() + "
（已经 %d 点多了，主人还在电脑前没睡。这是今晚第 %d 次催他睡觉%s）" % [h, late_n, "；主人今天早上答应过你今晚早点睡的" if promised and not loc_off.has("bed") else ""]):
		return
	var a: Array = [["%d 点多了……主人，喝口热茶就去睡吧？" % h, "tea"], ["都 %d 点了，还不睡吗？明天会起不来的哦。" % h, "shake"],
		["主人！%d 点了！再不睡我要生气了！" % h, "pout"], ["呜……主人一直不睡，我也陪着熬夜……好困……", "cry"]]
	var c: Array = a[clampi(late_n - 1, 0, a.size() - 1)]
	if late_n == 1 and sick.size() == 2 and String(sick[0]) == _day_str(-1) and info["anims"].has("please"):
		c = ["主人还病着呢……%d 点了，快去睡觉！身体要紧！" % h, "please"]
	elif promised and late_n == 1 and info["anims"].has("please"):
		c = ["……主人早上答应哈基米今晚早点睡的……都 %d 点多了哦。" % h, "please"]
	say_line = c[0]
	say_act = c[1] if info["anims"].has(c[1]) else "none"
	pending = "say"
	if selftest:
		print("%6.1f 秒  [半夜 %d 点催睡觉，第 %d 次] %s（%s）" % [test_t, h, late_n, say_line, say_act])


func _sit_check(delta: float, force := false) -> void:
	var away := clock - mouse_moved_at
	if away > 600.0:
		sit_t = 0.0
		sit_n = 0
		return
	if away < 300.0:
		sit_t += delta
		_today_tick(delta)
	if not force and (not sit_on or sit_t < SIT_FIRST + SIT_AGAIN * (sit_n + maxi(0, sit_n - 3)) or focus_on):
		return
	var h := _hour()
	if not force and not selftest and (h < 5 or h >= 23):
		return
	if state != "idle" or pending != "":
		return
	sit_n += 1
	var mins := int(sit_t / 60.0)
	_note("主人已经连着用了%s的电脑，你劝他起来活动（第 %d 次）" % [_fmt_mins(mins), sit_n])
	if brain.has_key() and brain.ask("sit", _ctx() + "
（主人已经连着在电脑前坐了%s，没怎么休息。这是你第 %d 次劝他起来活动一下）" % [_fmt_mins(mins), sit_n]):
		return
	var fm := _fmt_mins(mins)
	var a: Array = [
		[["已经坐了%s了。起来活动一下，喝口水。" % fm, "tea"], ["%s没离开椅子了。去倒杯水，顺便走两步。" % fm, "tea"],
			["坐了%s了。……茶泡好了，起来拿一下。" % fm, "tea"]],
		[["又坐了很久。起来伸个懒腰。", "nod"], ["肩膀是不是硬了？站起来转一转。", "curious"],
			["坐着不动会僵。站起来。", "thumbsup"]],
		[["眼睛也要休息。起来，看看远处。", "shake"], ["休息五分钟。……不是商量。", "pout"],
			["看看窗外。远处的东西对眼睛好。", "curious"]],
		[["……说了好几次了。起来。", "pout"]]]
	var more: Array = [["……说了好几次了。起来。", "pout"], ["真的不起来？……我要生气了。", "pout"],
		["坐太久腰会疼。我是认真的。", "shake"], ["站起来一分钟。就一分钟。", "please"],
		["再不动，我就一直盯着你。", "pout"]]
	var c: Array = more[(sit_n - a.size()) % more.size()] if sit_n > a.size() else []
	if sit_n <= a.size():
		var opts: Array = a[sit_n - 1]
		c = opts[_bag_idx("sit%d" % sit_n, opts.size())]
	say_line = c[0]
	say_act = c[1] if info["anims"].has(c[1]) else "none"
	pending = "say"
	if selftest:
		print("%6.1f 秒  [久坐 %s，第 %d 次] %s（%s）" % [test_t, _fmt_mins(mins), sit_n, say_line, say_act])


func _start_hide(line := "") -> void:
	if not state in ["idle", "talk", "look", "think", "listen", "react"] or hide_phase != "":
		return
	if stay:
		_say_now(brain_line("hide_stay"), "shake")
		return
	var hp := _hide_pick()
	var best: int = hp[0]
	var bd: float = hp[1]
	var full := Rect2(screens[scr]["full"])
	if best == 0:
		_say_now(brain_line("hide_no_room"), "think")
		if selftest:
			print("%6.1f 秒  [捉迷藏] 这块屏两边都贴着别的屏：%s" % [test_t, bubble_label.text])
		return
	hide_edge = full.position.x if best < 0 else full.end.x
	hide_di = -best
	hide_round = 0
	hide_phase = "start"
	_note("跟主人玩捉迷藏，你去躲起来")
	if line == "":
		line = brain_line("hide_start")
	if state != "idle":
		_to_idle()
	_react("wink" if info["anims"].has("wink") else "nod", line, true)
	if selftest:
		print("%6.1f 秒  [捉迷藏] 往%s边躲（屏幕边 x %.0f，离她 %.0f）" % [test_t, "左" if best < 0 else "右", hide_edge, bd])


func _hide_pick() -> Array:
	_read_screens()
	var full := Rect2(screens[scr]["full"])
	var cx := pos.x + WIN_W * 0.5 * s
	var best := 0
	var bd := INF
	for d in [-1, 1]:
		var e := full.position.x if d < 0 else full.end.x
		if not _hide_ok(e, d):
			continue
		if absf(e - cx) < bd:
			bd = absf(e - cx)
			best = d
	return [best, bd]


func _hide_ok(e: float, d: int) -> bool:
	var r := Rect2(minf(e, e + d * WIN_W * s), pos.y, WIN_W * s, (frame_size.y + BUBBLE_SPACE) * s)
	for i in screens.size():
		if i != scr and Rect2(screens[i]["full"]).intersects(r):
			return false
	return true


func _hide_go() -> void:
	var half := WIN_W * 0.5 * s
	var d := -hide_di
	var tx := hide_edge + d * (half + 10.0 * s)
	_floor_span()
	if d < 0:
		walk_lo = minf(walk_lo, tx - 400.0 * s)
	else:
		walk_hi = maxf(walk_hi, tx + 400.0 * s)
	_cancel_peek()
	dir = d
	target_x = tx - half
	hide_phase = "go"
	_go(false)


func _hide_spot(peeking: bool) -> float:
	var c := hide_edge - hide_di * (_peek_reach() - HIDE_POKE) * s if peeking else hide_edge - hide_di * (WIN_W * 0.5 + 10.0) * s
	return c - WIN_W * 0.5 * s


func _hide_arrive() -> void:
	hide_phase = "wait"
	_set_state("hide")
	dir = hide_di
	pos.x = _hide_spot(false)
	_apply_pos()
	var pk := _peek_anim("_in")
	_play(pk[0], pk[1])
	sprite.pause()
	sprite.frame = 0
	_hide_bubble()
	hide_t = randf_range(3.0, 5.0)
	if selftest:
		print("%6.1f 秒    躲好了：窗口 x %.0f（屏幕边 %.0f），朝%s" % [test_t, pos.x, hide_edge, "右" if hide_di > 0 else "左"])


func _hide_step(delta: float) -> void:
	hide_t -= delta
	match hide_phase:
		"wait":
			if hide_t <= 0.0:
				hide_phase = "slide_in"
				hide_t = HIDE_SLIDE
		"slide_in", "slide_out":
			var k := clampf(1.0 - hide_t / HIDE_SLIDE, 0.0, 1.0)
			if hide_phase == "slide_out":
				k = 1.0 - k
			pos.x = lerpf(_hide_spot(false), _hide_spot(true), smoothstep(0.0, 1.0, k))
			_apply_pos()
			if hide_t <= 0.0 and hide_phase == "slide_in":
				hide_phase = "peek"
				hide_t = randf_range(6.0, 9.0)
				var pk := _peek_anim("_in")
				_play(pk[0], pk[1])
				if selftest:
					var front := pos.x + WIN_W * 0.5 * s + hide_di * _peek_reach() * s
					print("%6.1f 秒    第 %d 次探头：最前面 x %.0f，探进屏幕 %.0f" % [test_t, hide_round + 1, front, hide_di * (front - hide_edge) / s])
			elif hide_t <= 0.0:
				hide_round += 1
				if hide_round >= HIDE_ROUNDS:
					hide_phase = "bored"
					_hide_walk_in()
				else:
					hide_phase = "wait"
					hide_t = randf_range(4.0, 8.0)
		"peek":
			if hide_t <= 0.0 and String(sprite.animation) == _peek_anim()[0]:
				hide_phase = "peek_out"
				var pk := _peek_anim("_out")
				_play(pk[0], pk[1])


func _hide_after_out() -> void:
	if hide_phase == "peek_out":
		hide_phase = "slide_out"
		hide_t = HIDE_SLIDE
	elif hide_phase in ["found", "bored"]:
		_hide_walk_in()


func _hide_found(quiet := false) -> void:
	if state != "hide" or hide_phase in ["found", "bored"]:
		return
	var peeking := hide_phase in ["peek", "peek_out"]
	hide_phase = "bored" if quiet else "found"
	if not quiet:
		_note("跟主人玩捉迷藏，被主人找到了")
	if selftest:
		print("%6.1f 秒    [捉迷藏：%s] 动画 %s" % [test_t, "出来提醒" if quiet else "被找到了", sprite.animation])
	if peeking and String(sprite.animation) == _peek_anim()[0]:
		var pk := _peek_anim("_out")
		_play(pk[0], pk[1])
	elif not peeking:
		_hide_walk_in()


func _hide_walk_in() -> void:
	var half := WIN_W * 0.5 * s
	var cx := pos.x + half
	_floor_span()
	if hide_di > 0:
		walk_lo = minf(walk_lo, cx - 10.0 * s)
	else:
		walk_hi = maxf(walk_hi, cx + 10.0 * s)
	dir = hide_di
	target_x = hide_edge + hide_di * (EDGE + 180.0) * s - half
	after_turn = ""
	_begin_side_walk()


func _hide_done() -> void:
	var found := hide_phase == "found"
	hide_phase = ""
	if found:
		_mood(5.0, "捉迷藏被找到了")
	if brain.has_key() and brain.ask("hide", _ctx() + ("\n（跟主人玩捉迷藏：你躲在屏幕边外面偷看，被主人找到了。笑着说一句）" if found
			else "\n（跟主人玩捉迷藏：你躲在屏幕边外面偷看了好几次，主人都没来找你，你自己出来了。说一句）")):
		return
	_react("laugh" if found and info["anims"].has("laugh") else ("smug" if info["anims"].has("smug") else ""),
		brain_line("hide_found" if found else "hide_bored"))
	if selftest:
		print("%6.1f 秒    捉迷藏结束：离屏幕边 %.0f，气泡：%s" % [test_t, hide_di * (pos.x + WIN_W * 0.5 * s - hide_edge) / s, bubble_label.text])


func _offer_choices(line: String, choices: Array) -> void:
	for c in choice_box.get_children():
		choice_box.remove_child(c)
		c.queue_free()
	for i in choices.size():
		var bt := _bubble_btn(String(choices[i]), i == 0)
		bt.pressed.connect(_answer_choice.bind(String(choices[i])))
		choice_box.add_child(bt)
	box_text = line
	choice_box.visible = true
	_show_bubble(line, 30.0)
	if selftest:
		print("%6.1f 秒    气泡下面的选项：%s（%s）" % [test_t, " / ".join(choices), "写死的题 " + quiz_cur if quiz_cur != "" else "大脑出的"])


func _answer_choice(c: String) -> void:
	if not choice_box.visible:
		return
	choice_box.visible = false
	tips_tried["chat"] = true
	var qid := quiz_cur
	quiz_cur = ""
	var rid := riddle_cur if box_text == riddle_text else -1
	riddle_cur = -1
	if not state in ["idle", "talk", "look", "react"]:
		return
	pending = ""
	if selftest:
		print("%6.1f 秒    主人点了选项：%s" % [test_t, c])
	if relax_text != "" and box_text == relax_text:
		relax_text = ""
		if c == "再来一次":
			_relax("好～那再来三次。慢慢地……")
		elif brain.has_key():
			_chat_now(c, "（你刚陪主人做了三轮深呼吸，主人说「%s」）" % c)
		else:
			_say_here(String(["嘿嘿，那就好～累了就来找哈基米哦。", "太好了～主人辛苦啦，哈基米一直都在。"][randi() % 2]), "love" if info["anims"].has("love") else "happy")
		return
	if story_text != "" and box_text == story_text:
		story_text = ""
		if c == "再讲一个":
			_story(String(["好～那再讲一个……", "嘿嘿，主人还想听呀？那……"][randi() % 2]))
		elif brain.has_key():
			_chat_now(c, "（你刚给主人讲完一个故事，主人点了「%s」）" % c)
		elif c == "晚安":
			_night_set()
			_say_here(String(["晚安，主人～做个好梦哦。", "嗯……晚安。明天见～"][randi() % 2]), "wave" if info["anims"].has("wave") else "nod")
		else:
			_say_here(String(["诶嘿嘿……主人喜欢就好～下次再讲给你听！", "被、被夸了……那我多准备几个！"][randi() % 2]), "shy" if info["anims"].has("shy") else "happy")
		return
	if confirm_text != "" and box_text == confirm_text:
		confirm_text = ""
		_confirmed(confirm_id, c in ["都忘掉吧", "删掉"])
		return
	if todo_text != "" and box_text == todo_text:
		todo_text = ""
		var ti := -1
		for i in todos.size():
			if String(todos[i][0]) == todo_ask:
				ti = i
		if c == "做完啦" and ti >= 0:
			_todo_done(ti)
		else:
			_say_here(String(["嗯嗯，不急～哈基米等你！", "好～那主人加油哦！"][randi() % 2]), "wink" if info["anims"].has("wink") else "nod")
		return
	if meal_text != "" and box_text == meal_text:
		_meal_answer(c)
		return
	if rid == -2:
		if c == "再来一题":
			_riddle_start()
		else:
			_say_here("好～下次再考主人！", "wink")
		return
	if rid >= 0:
		_riddle_answer(rid, c)
		return
	if qid == "":
		_chat_now(c)
		return
	var q: Array = _quiz(qid)
	var hit: Array = []
	for o in q[2]:
		if String(o[0]) == c:
			hit = o
	if hit.is_empty():
		return
	if qid == "sick_again":
		if c == "好多了":
			sick = []
			_note("主人说病好多了")
		else:
			sick = [_day_str(0), String(sick[1]) if sick.size() == 2 else "不舒服"]
			_src("sick")
			_note("主人说病还没好")
			hit = [c, "呜……那今天也要好好休息，多喝热水！哈基米陪着主人。", "please", ""]
		_save_settings()
	if qid == "bed_ask" and c.begins_with("好"):
		bed_promise = _day_str(0)
		_save_settings()
		_src("bed")
		_note("主人答应你今晚早点睡")
	if qid in ["feel_ask", "feel_again"]:
		master_feel = [today_day, c]
		_src("feel")
		_save_settings()
		_note("主人说今天心情%s" % c.trim_suffix("！"))
		if String(hit[2]) == "feel_bad":
			_mood(-2.0, "主人心情不好")
			_coax(1)
			return
	if String(hit[2]) == "truth":
		_truth_ask()
		return
	if String(hit[2]) == "chain":
		_mood(3.0, "主人答应陪她玩")
		_chain_start()
		return
	if String(hit[2]) == "fortune":
		_fortune(String(hit[1]))
		return
	if String(hit[2]) == "diary":
		_diary()
		return
	if String(hit[2]) == "story":
		_story(String(hit[1]))
		return
	if String(hit[2]) == "water":
		_drink()
		return
	if String(hit[2]) == "good":
		_good_listen()
		return
	if String(hit[2]) == "week":
		_week_say()
		return
	if String(hit[2]) == "callme":
		_on_menu(229)
		return
	if String(hit[2]) == "meal":
		_meal(String(hit[1]))
		return
	if String(hit[2]).begins_with("snack"):
		_feed(int(String(hit[2]).substr(5)))
		return
	if String(hit[2]) in ["rps", "hide", "riddle"]:
		_note("主人回答了你的问题：想玩%s" % c)
		_mood(3.0, "主人答应陪她玩")
		if String(hit[2]) == "hide":
			_start_hide(String(hit[1]))
		elif String(hit[2]) == "riddle":
			_riddle_start(String(hit[1]))
		else:
			say_line = String(hit[1])
			say_act = "rps"
			say_face = ""
			_act(true)
		return
	if QUIZ_RECALL.has(qid) and QUIZ_RECALL[qid].has(c):
		quiz_ans[qid] = c
	if not bool(q[3]):
		quiz_done[qid] = true
		_save_settings()
	if String(hit[3]) != "" and brain.remember(String(hit[3])) and selftest:
		print("%6.1f 秒    记住了：%s" % [test_t, hit[3]])
	if brain.has_key():
		_note("主人回答了你的问题：%s" % c)
		_chat_now(c, "（你刚才问主人「%s」，主人点了「%s」）" % [q[0], c])
		return
	_note("主人回答了你的问题「%s」：%s" % [q[0], c])
	_mood(3.0, "主人回答了她的问题")
	last_chat_at = clock
	say_line = String(hit[1])
	say_act = String(hit[2]) if info["anims"].has(String(hit[2])) else "none"
	say_face = ""
	_act(true)


func _quiz_talk(force := false, only := "") -> bool:
	if not force and (clock - quiz_at < 1200.0 or clock - mouse_moved_at > 60.0 or randf() > 0.4):
		return false
	var left: Array = []
	for k in QUIZ:
		if not quiz_done.has(k) and clock - float(quiz_said.get(k, -1e9)) >= 21600.0 and (only == "" or k == only):
			if k == "play" and (focus_on or mood < 40.0):
				continue
			if k == "water_ask" and (_hour() < 14 or _hour() >= 22 or int(day_stats.get("water", 0)) >= int((_hour() - 8) / 2.0) or focus_on):
				continue
			if k == "meal_ask" and not _hour() in [11, 12, 17, 18]:
				continue
			if k == "diary_ask" and (_hour() < 20 or _stats_total() < 3):
				continue
			if k == "story_ask" and (not _hour() in [21, 22, 23, 0] or not info["anims"].has("read") or focus_on):
				continue
			if k == "good_ask" and (_hour() < 19 or good_log.has(_day_str(0)) or today_t < 1800.0 or focus_on):
				continue
			if k == "week_ask" and (int(Time.get_datetime_dict_from_system()["weekday"]) != 0 or _hour() < 19 or float(week_stats.get("t", 0.0)) < 3600.0 or focus_on):
				continue
			if k in ["feel_again", "bed_ask", "sick_again", "miss_back", "overtime", "letter_end"] or (k == "feel_ask" and (_master_feel_on(0) != "" or _hour() < 10 or _hour() >= 23)):
				continue
			if k in ["chain_ask", "truth_ask"] and focus_on:
				continue
			if k == "call" and call_me != "":
				continue
			if k == "luck" and _fortune_today():
				continue
			if k == "hungry" and (focus_on or satiety >= 45.0 or snack_times.any(func(t): return clock - float(t) < 3600.0)):
				continue
			left.append(k)
	if left.is_empty():
		return false
	var k: String = left[randi() % left.size()]
	quiz_at = clock
	quiz_said[k] = clock
	quiz_cur = k
	var q: Array = _quiz(k)
	say_line = String(q[0])
	if k == "hungry" and not crave_got:
		say_line += "……今天特别想%s……" % _crave_word()
	say_act = String(q[1]) if info["anims"].has(String(q[1])) else "none"
	say_face = ""
	say_choices = []
	for o in q[2]:
		if (String(o[2]) == "rps" and rps_pop == null) or (String(o[2]) == "hide" and (not info["anims"].has("peek_l") or _hide_pick()[0] == 0)):
			continue
		say_choices.append(String(o[0]))
	while say_choices.size() > 3:
		say_choices.erase("听你唱歌" if "听你唱歌" in say_choices else say_choices[randi() % (say_choices.size() - 1)])
	if selftest:
		print("%6.1f 秒  [问主人选择题 %s] %s" % [test_t, k, say_line])
	return true


func _start_focus(mins: float, quiet := false) -> void:
	focus_on = true
	focus_len = mins * 60.0
	focus_until = clock + focus_len
	focus_half = false
	focus_tea = false
	focus_away = 0.0
	focus_seen = clock
	break_until = -1e9
	focus_box.visible = false
	if clock < follow_until:
		_set_follow(false, true)
	_note("主人让你陪他专心 %d 分钟" % roundi(mins))
	if not quiet:
		_say_now(brain_line("focus_on") % roundi(mins), "read" if info["anims"].has("read") else "nod")
	if selftest:
		print("%6.1f 秒  [陪我专心 %d 分钟] 气泡：%s" % [test_t, roundi(mins), bubble_label.text])


func _stop_focus() -> void:
	if not focus_on:
		return
	focus_on = false
	break_until = -1e9
	_note("主人提前结束了专心")
	_say_now(brain_line("focus_stop"), "nod")


func _focus_log_add(mins: int) -> void:
	var r: Array = focus_log.get(today_day, [0, 0])
	focus_log[today_day] = [int(r[0]) + 1, int(r[1]) + mins]
	var keep := {}
	for i in 60:
		var d := _day_str(-i)
		if focus_log.has(d):
			keep[d] = focus_log[d]
	focus_log = keep


func _focus_record() -> String:
	var td: Array = focus_log.get(_day_str(0), [0, 0])
	var wd := (int(Time.get_datetime_dict_from_system()["weekday"]) + 6) % 7
	var wk := 0
	for i in wd + 1:
		wk += int(focus_log.get(_day_str(-i), [0, 0])[1])
	var streak := 0
	var i0 := 0 if int(td[0]) > 0 else 1
	while focus_log.has(_day_str(-(i0 + streak))) and int(focus_log[_day_str(-(i0 + streak))][0]) > 0:
		streak += 1
	if wk == 0 and streak == 0:
		return ""
	var a: Array = ["今天 %d 轮、%d 分钟" % [int(td[0]), int(td[1])] if int(td[0]) > 0 else "今天还没专心过"]
	a.append("这周 %d 分钟" % wk)
	if streak >= 2:
		a.append("连着 %d 天" % streak)
	return " · ".join(a)


func _focus_check() -> void:
	if focus_on:
		var dt := clock - focus_seen
		focus_seen = clock
		if dt > 0.0 and dt < 5.0 and clock - mouse_moved_at > 600.0:
			focus_away += dt
		if state != "idle" or pending != "":
			return
		if clock >= focus_until:
			focus_on = false
			focus_n += 1
			break_until = clock + FOCUS_BREAK
			sit_t = 0.0
			sit_n = 0
			var mins := roundi(focus_len / 60.0)
			_mood(3.0, "陪主人专心完一轮")
			_note("陪主人专心完了 %d 分钟（今天第 %d 轮）" % [mins, focus_n])
			_save_settings()
			remind_hold = true
			_focus_log_add(mins)
			var away: bool = focus_away >= focus_len * 0.4
			var tea: bool = focus_tea and info["anims"].has("tea")
			if brain.has_key() and brain.ask("focus", _ctx() + "\n（主人刚陪你一起专心做完了 %d 分钟，今天第 %d 轮。%s%s让他起来休息 %d 分钟、喝口水、看看远处）" % [
					mins, focus_n, "这一轮里他有好一阵没动鼠标，可能中途去忙别的了：别怪他，笑着说这轮也算数；" if away else "夸夸他；",
					"你在最后一分多钟给他泡好了一杯红茶，现在端给他（action 填 tea）；" if tea else "", roundi(FOCUS_BREAK / 60.0)]):
				return
			say_line = brain_line("focus_away" if away else ("focus_tea" if tea else "focus_done")) % mins
			if tea:
				say_act = "tea"
			elif away and info["anims"].has("curious"):
				say_act = "curious"
			else:
				say_act = "thumbsup" if info["anims"].has("thumbsup") else ("excited" if info["anims"].has("excited") else "none")
			say_face = ""
			pending = "say"
			if selftest:
				print("%6.1f 秒  [专心 %d 分钟到点，今天第 %d 轮] %s（%s）；久坐清零 %.0f；泡了茶 %s、走开过 %s；记录：%s" % [test_t, mins, focus_n, say_line, say_act, sit_t, tea, away, _focus_record()])
		elif not focus_half and clock >= focus_until - focus_len * 0.5 and not bubble.visible:
			focus_half = true
			_show_bubble(brain_line("focus_half") % maxi(1, ceili((focus_until - clock) / 60.0)), 4.0)
			if selftest:
				print("%6.1f 秒  [专心到一半] 气泡：%s" % [test_t, bubble_label.text])
	elif break_until > 0.0 and clock >= break_until and state == "idle" and pending == "" and not bubble.visible:
		break_until = -1e9
		if clock - mouse_moved_at > 600.0:
			return
		box_text = brain_line("focus_again")
		focus_box.visible = true
		_show_bubble(box_text, 25.0)
		if selftest:
			print("%6.1f 秒  [休息完了] 问：%s" % [test_t, bubble_label.text])


func _answer_focus(ans: String) -> void:
	if not focus_box.visible:
		return
	focus_box.visible = false
	if selftest:
		print("%6.1f 秒    主人点了：%s" % [test_t, "再来一轮" if ans == "again" else "先不了"])
	if ans == "again":
		_start_focus(roundf(focus_len / 60.0) if focus_len > 0.0 else 25.0)
	else:
		_show_bubble(brain_line("focus_rest"), 3.0)


func _say_here(line: String, act: String) -> void:
	if state in ["idle", "talk", "look", "think", "listen", "react"]:
		chat_box.visible = false
		_react(act if info["anims"].has(act) else "wave", line, state != "idle")
	elif state == "sleep":
		_wake_say(line, act)
	else:
		_show_bubble(line, maxf(3.0, line.length() * 0.2))


func _say_soon() -> void:
	match state:
		"idle", "walk", "turn":
			pending = "say"
		"talk", "look", "think", "listen", "react":
			chat_box.visible = false
			_act(true)
		"stop", "turn_back":
			if after_turn == "":
				after_turn = "say"
		"sleep":
			_wake()
		_:
			_show_bubble(say_line, maxf(3.0, say_line.length() * 0.2))
			say_line = ""
			say_act = ""
			say_face = ""
			say_choices = []
			riddle_cur = -1


func _riddle_start(pre := "") -> void:
	var left: Array = []
	for i in RIDDLES.size():
		if not i in riddle_seen:
			left.append(i)
	if left.is_empty():
		riddle_seen.clear()
		left = range(RIDDLES.size())
	var i: int = left[randi() % left.size()]
	riddle_seen.append(i)
	_save_settings()
	var q: Array = RIDDLES[i]
	var ch: Array = [String(q[1])]
	ch.append_array(q[2])
	ch.shuffle()
	riddle_cur = i
	riddle_at = clock
	quiz_cur = ""
	say_line = (pre if pre != "" else ["猜个谜语～", "考考主人！", "听好了哦～"][randi() % 3]) + "\n" + String(q[0])
	riddle_text = say_line
	say_act = "curious" if info["anims"].has("curious") else "none"
	say_face = ""
	say_choices = ch
	if selftest:
		print("%6.1f 秒  [出谜语 %d] %s；选项 %s" % [test_t, i, String(q[0]), " / ".join(ch)])
	_say_soon()


func _riddle_talk(force := false) -> bool:
	if not force and (clock - riddle_at < 2400.0 or clock - mouse_moved_at > 60.0 or mood < 40.0 or focus_on or randf() > 0.25):
		return false
	_riddle_start(["主人主人～考你一个！", "嘿嘿，猜个谜语吧～", "我想到一个谜语！", "主人，动动脑筋时间到～", "哈基米刚背了一个谜语，主人猜猜看？", "来来来，这个谜语主人肯定猜不到～"][randi() % 6])
	return true


func _parse_todo(text: String) -> String:
	var m := RegEx.create_from_string("^(?:请|哈基米)?[，, ]*(?:帮我|给我|替我)?(?:记一下|记下来|记下|记个|记到小本子上?|记在小本子上?|加个待办|添个待办|待办)[：:，,\\s]*(.+?)[。！!～~]*$").search(text.strip_edges())
	if m == null:
		m = RegEx.create_from_string("^(.{2,30}?)[，,、\\s]*(?:你)?(?:别让我忘了|别让我忘记了?|别让我给忘了|帮我记着|帮我记住|替我记着|记着点)[。！!～~呀哦啊喔]*$").search(text.strip_edges())
	if m == null:
		return ""
	var t := m.get_string(1).strip_edges().trim_prefix("：").trim_prefix(":")
	if t.length() < 2 or RegEx.create_from_string("我叫|名字|生日|我喜欢|我不喜欢|我讨厌|提醒我").search(t) != null:
		return ""
	return t.left(30)


func _parse_todo_done(text: String) -> int:
	if todos.is_empty() or RegEx.create_from_string("做完|完成|搞定|弄完|写完|办完|弄好|做好|办好|交了|买了|发了|打完|看完|洗完|收拾好|交上去").search(text) == null:
		return -1
	for i in todos.size():
		var core := String(todos[i][0])
		for w in ["今天", "明天", "后天", "晚上", "下午", "上午", "早上", "中午", "记得", "要", "去"]:
			core = core.replace(w, "")
		for j in maxi(core.length() - 1, 0):
			var w2 := core.substr(j, 2)
			if not w2 in ["完了", "一下", "一个", "东西", "事情"] and w2 in text:
				return i
	return -1


func _todo_add(t: String) -> void:
	todos.append([t, Time.get_unix_time_from_system()])
	while todos.size() > 9:
		todos.pop_front()
	_note("主人让你在小本子上记了待办：%s" % t)
	_save_settings()
	if selftest:
		print("%6.1f 秒  [记待办] %s（一共 %d 件）" % [test_t, t, todos.size()])


func _todo_done(i: int, quiet := false) -> void:
	var t := String(todos.pop_at(i)[0])
	_note("主人做完了小本子上的待办：%s" % t)
	_mood(3.0, "主人做完了待办")
	_save_settings()
	if selftest:
		print("%6.1f 秒  [划掉待办] %s（还剩 %d 件）" % [test_t, t, todos.size()])
	if quiet:
		return
	if brain.has_key():
		_chat_now("「%s」做完啦" % t, "（主人在你小本子上把待办「%s」划掉了：做完了，夸夸主人）" % t)
		return
	_say_here(String(["「%s」完成啦！主人好棒！", "划掉～「%s」搞定！主人好厉害！"][randi() % 2]) % t, "thumbsup" if info["anims"].has("thumbsup") else "happy")


func _todo_talk(force := false) -> bool:
	if todos.is_empty() or (not force and (clock - todo_at < 5400.0 or clock - mouse_moved_at > 60.0 or focus_on or randf() > 0.2)):
		return false
	var t: Array = todos[0]
	if not force and Time.get_unix_time_from_system() - float(t[1]) < 1800.0:
		return false
	todo_at = clock
	todo_ask = String(t[0])
	say_line = String(["主人～小本子上还有「%s」哦，做完了吗？", "嗯……我看看小本子……「%s」，主人做完了吗？"][randi() % 2]) % todo_ask
	todo_text = say_line
	say_act = _jot_act()
	say_face = ""
	say_choices = ["做完啦", "还没"]
	quiz_cur = ""
	if selftest:
		print("%6.1f 秒  [问待办] %s" % [test_t, say_line])
	return true


func _forget_chat() -> void:
	brain.forget()
	chat_wait = ""
	chat_last = ""
	said_hist.clear()
	said_i = 0
	clip_last = ""
	gift_name = ""
	var talk := RegEx.create_from_string("^(主人说|主人点了「|你答：「|主人回答了你的问题)")
	day_log = day_log.filter(func(e): return talk.search(String(e[1])) == null)
	for e in day_log:
		e[1] = _plain_of(String(e[1]))
	if journal_n > day_log.size():
		journal_n = day_log.size()
	var row := RegEx.create_from_string("^(- [0-9]{2}:[0-9]{2} )(.*)$")
	for j in journal_due:
		var keep := PackedStringArray()
		for l in String(j[1]).split("\n"):
			var m := row.search(l)
			if m == null:
				keep.append(l)
			elif talk.search(m.get_string(2)) == null:
				keep.append(m.get_string(1) + _plain_of(m.get_string(2)))
		j[1] = "\n".join(keep)
	recent = recent.filter(func(r): return talk.search(String(r[1])) == null).map(func(r): return [r[0], _plain_of(String(r[1])), _off_r(r)])
	day_log_dirty = true
	_save_settings()


func _confirm(id: int) -> void:
	confirm_id = id
	if id == 18:
		say_line = "真的要哈基米忘掉聊过的话和记在心上的 %d 件事吗？聊天记录、日记材料里聊过的话、从聊天里听来的身体和心情、日志都会清掉；写好的日记、记忆池、每天的好事、昵称、生日、提醒、待办、倒数日、小账本和教的话都留着。" % brain.memory.size()
		say_choices = ["都忘掉吧", "还是记着"]
	else:
		say_line = "存着的 key 删掉的话，要再填一次才能跟哈基米聊天哦。真的删吗？"
		say_choices = ["删掉", "先留着"]
	confirm_text = say_line
	say_act = "think" if info["anims"].has("think") else "none"
	say_face = ""
	quiz_cur = ""
	_say_soon()


func _confirmed(id: int, yes: bool) -> void:
	if not yes:
		var keep: Array = ["好～那哈基米都好好记着！", "嘿嘿，就知道主人舍不得～"] if id == 18 else ["好～钥匙先替主人收着。", "嗯，那就先留着～"]
		_say_here(String(keep[randi() % keep.size()]), "happy")
	elif id == 18:
		_forget_chat()
		brain.forget_memory()
		for k in quiz_ans:
			quiz_done.erase(k)
		quiz_ans = {}
		sick = []
		master_feel = ["", ""]
		bed_promise = ""
		going = []
		loc_off.clear()
		_save_settings()
		if state in ["idle", "talk", "look", "react"]:
			_start_talk("诶……好吧，那些我都不记得啦。", state != "idle", "sad")
		else:
			_say_here("诶……好吧，那些我都不记得啦。", "nod")
	else:
		brain.forget_keys()
		_say_here("钥匙都还给主人啦……" if not brain.has_key() else "存着的删掉了，可设定文件里还填着一把哦。", "nod")


func _riddle_timeout() -> void:
	var q: Array = RIDDLES[riddle_cur]
	riddle_cur = -1
	var line := "时间到～谜底是「%s」！%s" % [q[1], q[3] if String(q[3]) != "" else "嘿嘿，下次要猜中哦～"]
	_note("出的谜语主人没猜")
	_say_now(line, "smug")
	bubble_left = maxf(bubble_left, line.length() * 0.25)
	if selftest:
		print("%6.1f 秒    [谜语没人猜] %s（动画 %s）" % [test_t, line, sprite.animation])


func _riddle_answer(i: int, c: String) -> void:
	var q: Array = RIDDLES[i]
	var right := c == String(q[1])
	_note("主人猜了你的谜语：%s" % ("猜对了" if right else "没猜中"))
	_mood(3.0 if right else 2.0, "主人陪她猜谜语")
	if brain.has_key():
		_chat_now(c, "（你给主人出了个谜语「%s」，谜底是「%s」，主人猜了「%s」，%s）" % [q[0], q[1], c, "猜对了" if right else "没猜中"])
		return
	var line: String
	var ok_l := ["答对啦！主人好聪明～", "叮咚！就是「%s」！" % q[1], "猜中了！不愧是主人～", "哇，一下就猜到了！主人好厉害～", "正确！就是「%s」！嘿嘿，难不倒主人呢～" % q[1]]
	var no_l := ["嘿嘿，不对哦～谜底是「%s」！" % q[1], "错啦～是「%s」！主人被难住了吧？嘿嘿～" % q[1], "唔……可惜！答案是「%s」哦～" % q[1],
		"不是哦～谜底是「%s」！下一题一定能猜中！" % q[1]]
	if right:
		line = String(ok_l[_bag_idx("riddle_ok", ok_l.size())])
	else:
		line = String(no_l[_bag_idx("riddle_no", no_l.size())])
	line += String(q[3])
	riddle_cur = -2
	riddle_text = line
	say_line = line
	say_act = "thumbsup" if right else "smug"
	if not info["anims"].has(say_act):
		say_act = "none"
	say_face = ""
	say_choices = ["再来一题", "不猜了"]
	_act(true)


func _fortune_today() -> bool:
	return fortune.size() == 5 and String(fortune[0]) == _day_str(0)


func _fortune_anim() -> String:
	for f in FORTUNE:
		if String(f[0]) == String(fortune[1]):
			return String(f[2]) if info["anims"].has(String(f[2])) else "happy"
	return "happy"


func _fortune_line() -> String:
	var tail := ""
	for f in FORTUNE:
		if String(f[0]) == String(fortune[1]):
			tail = String(f[3])
	var tl: Array = FORTUNE_TAIL.get(String(fortune[1]), [])
	if not tl.is_empty():
		tail = String(tl[hash(String(fortune[0])) % tl.size()])
	return "今天的运势是……%s！%s宜%s，忌%s，幸运物是%s～" % [fortune[1], tail, fortune[2], fortune[3], fortune[4]]


func _fortune(pre := "") -> void:
	if _fortune_today():
		_say_here("今天已经抽过啦～是%s哦！宜%s，忌%s。明天再来抽吧～" % [fortune[1], fortune[2], fortune[3]], "wink")
		return
	var r := randi() % 100
	var lv: Array = FORTUNE[FORTUNE.size() - 1]
	var acc := 0
	for f in FORTUNE:
		acc += int(f[1])
		if r < acc:
			lv = f
			break
	fortune = [_day_str(0), String(lv[0]), String(FORTUNE_YI[randi() % FORTUNE_YI.size()]),
		String(FORTUNE_JI[randi() % FORTUNE_JI.size()]), String(FORTUNE_LUCKY[randi() % FORTUNE_LUCKY.size()])]
	_save_settings()
	_note("帮主人抽了今天的签：%s" % lv[0])
	_mood(2.0, "帮主人抽签")
	if pre == "" and brain.has_key() and state in ["idle", "talk", "look"] and brain.ask("fortune", _ctx() +
			"\n（你帮主人抽了今天的签：%s，宜%s，忌%s，幸运物是%s。像小小占卜师一样念给主人听）" % [fortune[1], fortune[2], fortune[3], fortune[4]]):
		if not String(sprite.animation).begins_with("idle"):
			_play_cross(_idle_anim())
		_set_state("think")
		think_t = 0.0
		_show_bubble("…", 60.0)
		return
	fortune_wait = true
	_say_here(pre if pre != "" else "唔……让我看看主人今天的运势……", "think")


func _guess_start(pre := "") -> void:
	guess_num = randi_range(1, 100)
	guess_lo = 1
	guess_hi = 100
	guess_tries = 0
	guess_at = clock
	guess_listen = true
	_mood(2.0, "主人陪她玩猜数字")
	var line := pre if pre != "" else String(["我想好了一个 1 到 100 之间的数～主人猜猜看！", "嘿嘿，猜猜哈基米心里想的数是几？1 到 100 哦～"][randi() % 2])
	_say_here(line, "wink" if info["anims"].has("wink") else "none")
	if selftest:
		print("%6.1f 秒  [猜数字] %s（想的是 %d）" % [test_t, line, guess_num])


func _guess_try(n: int) -> void:
	guess_tries += 1
	guess_at = clock
	var line: String
	var act: String
	if n == guess_num:
		line = "猜中啦！就是 %d！主人只用了 %d 次～" % [n, guess_tries] if guess_tries > 1 else "诶！？一次就猜中了！？主人是不是偷看了！"
		act = "excited" if guess_tries <= 6 else "thumbsup"
		_note("跟主人玩猜数字，主人猜中了")
		guess_num = -1
	elif guess_tries >= 8:
		line = "嘿嘿～八次都没猜中！答案是 %d 哦～下次再来！" % guess_num
		act = "smug"
		_note("跟主人玩猜数字，主人没猜中")
		guess_num = -1
	elif n < guess_lo or n > guess_hi:
		line = "不对不对～要在 %d 到 %d 之间哦！" % [guess_lo, guess_hi]
		act = "shake"
		guess_listen = true
	elif n < guess_num:
		guess_lo = n + 1
		line = String(["再大一点～", "小了小了！", "还要大哦～"][randi() % 3]) + "（%d~%d）" % [guess_lo, guess_hi]
		act = "shake" if randf() < 0.5 else "none"
		guess_listen = true
	else:
		guess_hi = n - 1
		line = String(["再小一点～", "大了大了！", "没那么大哦～"][randi() % 3]) + "（%d~%d）" % [guess_lo, guess_hi]
		act = "shake" if randf() < 0.5 else "none"
		guess_listen = true
	if not info["anims"].has(act):
		act = "none"
	chat_box.visible = false
	say_line = line
	say_act = act
	say_face = "smug" if act == "none" else ""
	if selftest:
		print("%6.1f 秒    [猜数字] 主人猜 %d → %s" % [test_t, n, line])
	_act(true)


func _drink(quiet := false) -> int:
	_note("主人喝了一杯水")
	_mood(2.0, "主人喝水")
	_save_settings()
	var n := int(day_stats.get("water", 0))
	if selftest:
		print("%6.1f 秒  [喝水打卡] 今天第 %d 杯" % [test_t, n])
	if not quiet:
		var dl := _drink_line(n)
		_say_here(String(dl[0]), String(dl[1]))
	return n


func _drink_line(n: int) -> Array:
	var tea := "tea" if info["anims"].has("tea") else "nod"
	if n == 1:
		return ["今天的第一杯水～好的开始！", tea]
	if n == 8:
		return ["第 8 杯！今天的喝水任务完成啦～主人好棒！", "excited" if info["anims"].has("excited") else "happy"]
	if n > 8:
		return ["第 %d 杯……主人今天好能喝！" % n, "surprise" if info["anims"].has("surprise") else tea]
	return [_drink_mid(n), tea]


func _drink_mid(n: int) -> String:
	return "今天第 %d 杯啦～继续保持！" % n if randf() < 0.5 else "第 %d 杯～还差 %d 杯就喝够啦！" % [n, 8 - n]


func _relax(pre := "") -> void:
	relax_left = 7
	relax_t = 0.8
	relax_text = ""
	_note("陪主人做深呼吸")
	_mood(2.0, "陪主人深呼吸")
	_say_here(pre if pre != "" else String(["好～跟着哈基米一起深呼吸吧……", "来，我们一起慢慢呼吸～"][randi() % 2]), "nod" if info["anims"].has("nod") else "none")
	if selftest:
		print("%6.1f 秒  [陪我深呼吸] %s" % [test_t, bubble_label.text])


func _relax_step() -> void:
	relax_left -= 1
	if relax_left <= 0:
		var line := String(["感觉好一点了吗？……主人辛苦啦。", "呼～是不是轻松一点了？"][randi() % 2])
		relax_text = line
		say_line = line
		say_act = "curious" if info["anims"].has("curious") else "nod"
		say_face = ""
		say_choices = ["好多了", "再来一次"]
		quiz_cur = ""
		_act(true)
		return
	var k := 3 - int((relax_left - 1) / 2.0)
	if relax_left % 2 == 0:
		_react("nod", "吸——气——（%d/3）" % k)
		relax_t = 0.6
	else:
		_show_bubble("呼——气——……", 3.2)
		relax_t = 3.2
	if selftest:
		print("%6.1f 秒    [深呼吸第 %d 轮] %s（动画 %s）" % [test_t, k, bubble_label.text, sprite.animation])


func _today_dn(off := 0) -> int:
	var bias := int(Time.get_time_zone_from_system()["bias"]) * 60
	return floori((Time.get_unix_time_from_system() + test_shift + bias) / 86400.0) + off


func _dn_of(mo: int, d: int) -> int:
	var y := int(Time.get_datetime_dict_from_unix_time(_today_dn() * 86400)["year"])
	var dn := floori(Time.get_unix_time_from_datetime_dict({"year": y, "month": mo, "day": d, "hour": 12, "minute": 0, "second": 0}) / 86400.0)
	if dn < _today_dn():
		dn = floori(Time.get_unix_time_from_datetime_dict({"year": y + 1, "month": mo, "day": d, "hour": 12, "minute": 0, "second": 0}) / 86400.0)
	return dn


func _dn_word(dn: int) -> String:
	var t := Time.get_datetime_dict_from_unix_time(dn * 86400)
	return "%d月%d日" % [t["month"], t["day"]]


func _parse_countdown(text: String) -> Array:
	var t := text.strip_edges()
	var forced := false
	for pre in ["倒数日", "倒计时", "倒数"]:
		if t.begins_with(pre):
			t = t.trim_prefix(pre).strip_edges().trim_prefix("：").trim_prefix(":").strip_edges()
			forced = true
	while t != "" and t.right(1) in ["了", "啦", "呢", "哦", "呀", "啊", "！", "!", "。", "～", "~", "…"]:
		t = t.left(t.length() - 1)
	if not forced and (t.length() > 20 or RegEx.create_from_string("了|过|吗|？|\\?|几|生日|提醒|叫我|记一下|待办|你").search(t) != null):
		return []
	var nm := ""
	var dn := -1
	var m := RegEx.create_from_string("^(?:还有|再过)\\s*([0-9]+|[一二两三四五六七八九十百]+)\\s*天(?:后|以后|之后)?\\s*(?:就要|就是|就|要|是)?\\s*(.{2,12})$").search(t)
	if m != null:
		var k := int(_cn_num(m.get_string(1)))
		if k >= 1 and k <= 400:
			dn = _today_dn(k)
			nm = m.get_string(2)
	else:
		var a := 1
		m = RegEx.create_from_string("^(?:我们?)?\\s*(\\d{1,2})\\s*月\\s*(\\d{1,2})\\s*[日号]?\\s*[，,、 ]?\\s*(?:就要|就是|要|是|有)?\\s*(.{2,12})$").search(t)
		if m == null:
			m = RegEx.create_from_string("^(?:我的|我们的|我)?\\s*(.{2,12}?)\\s*(?:是|在|定在|就在)\\s*(\\d{1,2})\\s*月\\s*(\\d{1,2})\\s*[日号]?$").search(t)
			a = 2
		if m != null:
			var mo := int(m.get_string(a))
			var d := int(m.get_string(a + 1))
			if mo >= 1 and mo <= 12 and d >= 1 and d <= [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][mo - 1]:
				dn = _dn_of(mo, d)
				nm = m.get_string(3 if a == 1 else 1)
	nm = nm.strip_edges()
	if dn < 0 or nm.length() < 2:
		return []
	return [nm.left(12), dn]


func _countdown_add(nm: String, dn: int) -> int:
	for i in range(countdowns.size() - 1, -1, -1):
		if String(countdowns[i][0]) == nm:
			countdowns.remove_at(i)
	countdowns.append([nm, dn])
	while countdowns.size() > 4:
		countdowns.pop_front()
	countdowns.sort_custom(func(x, y): return int(x[1]) < int(y[1]))
	var left := dn - _today_dn()
	_note("主人记了倒数日：「%s」，%s（还有 %d 天）" % [nm, _dn_word(dn), left])
	_mood(2.0, "主人告诉她重要的日子")
	_save_settings()
	if selftest:
		print("%6.1f 秒  [记倒数日] %s：%s，还有 %d 天（一共 %d 件）" % [test_t, nm, _dn_word(dn), left, countdowns.size()])
	return left


func _countdown_say(nm: String, left: int) -> String:
	if left == 0:
		return "那就是今天。「%s」，加油。" % nm
	if left == 1:
		return "明天就是「%s」了！哈基米帮主人记着～" % nm
	return String(["好～记下啦！离「%s」还有 %d 天，哈基米帮主人数着！", "嗯嗯，「%s」——还有 %d 天！我记在小本子上啦～"][randi() % 2]) % [nm, left]


func _countdown_tidy() -> void:
	var t := _today_dn()
	countdowns = countdowns.filter(func(c): return c is Array and c.size() == 2 and int(c[1]) >= t)


func _countdown_today() -> String:
	for c in countdowns:
		if int(c[1]) == _today_dn():
			return String(c[0])
	return ""


func _countdown_soon() -> Array:
	for c in countdowns:
		var left := int(c[1]) - _today_dn()
		if left >= 1 and left <= 3:
			return [left, String(c[0])]
	return []


func _countdown_note() -> String:
	return "、".join(countdowns.map(func(c): return "「%s」%s（%s）" % [c[0], "就是今天" if int(c[1]) == _today_dn() else "还有 %d 天" % (int(c[1]) - _today_dn()), _dn_word(int(c[1]))]))


func _countdown_drop(i: int) -> void:
	var nm := String(countdowns.pop_at(i)[0])
	_save_settings()
	_note("主人划掉了倒数日「%s」" % nm)
	_say_here(String(["好～「%s」的倒数日划掉啦。", "嗯！「%s」不用数啦～"][randi() % 2]) % nm, "nod" if info["anims"].has("nod") else "none")
	if selftest:
		print("%6.1f 秒  [划掉倒数日] %s（还剩 %d 件）" % [test_t, nm, countdowns.size()])


func _sulk_start() -> void:
	var cx := pos.x + WIN_W * 0.5 * s
	dir = -1 if float(_mouse().x) >= cx else 1
	pending = ""
	_set_state("sulk")
	sulk_t = 0.0
	sulk_huff = randf_range(8.0, 12.0)
	var sk := "sulk_r_in" if dir > 0 else "sulk_l_in"
	_play(sk if info["anims"].has(sk) else ("to_r" if dir > 0 else "to_l"))
	_show_bubble(String(["哼！不理你了！", "哼……主人是大笨蛋！", "……哼。（扭过头去）"][randi() % 3]), 2.8)
	_note("生主人的气，扭过头去不理主人")
	if selftest:
		print("%6.1f 秒  [生闷气] 扭向%s：%s（心情 %.0f）" % [test_t, "右" if dir > 0 else "左", bubble_label.text, mood])


func _sulk_poke() -> void:
	sulk_t = maxf(0.0, sulk_t - 5.0)
	_show_bubble(String(["哼！不理你！", "戳也没用！", "……哼。", "再戳更生气了！", "……（扭过去）不要你戳！", "哼哼！没用没用！"][randi() % 6]), 1.8)
	if selftest:
		print("%6.1f 秒    [生闷气时被戳] %s" % [test_t, bubble_label.text])


func _sulk_end(how: String, what := "") -> void:
	if state != "sulk":
		return
	var line := ""
	var face := "shy"
	match how:
		"pat":
			line = String(["……唔。摸、摸头也没用……好吧，原谅主人了。", "哼……这次就原谅主人了。下次不许再这样了哦！", "……头、头发被摸得好舒服……算了，不生气了。", "……嗯。主人摸头的话……就原谅你。"][randi() % 4])
		"snack":
			line = "……%s？……哼，看在%s的份上，原谅主人了！" % [what, what]
		"hold":
			line = String(["……牵、牵手什么的……哼，那就原谅主人一次。", "……手、手好暖……好吧，不生气了。", "……主人都牵手了……那、那就和好吧。"][randi() % 3])
		_:
			line = String(["……哼，等了半天主人都不来哄我。下次不许这样了哦！", "……算了，哈基米大人有大量。下次不许这样了！", "……哼，气消了。主人以后不许乱戳！", "……生气好累哦……哈基米不气了。"][randi() % 4])
			face = "angry"
	if how != "time":
		_mood(10.0, "被主人哄好了")
		_note("生闷气被主人哄好了")
	else:
		_note("生了一会儿闷气，自己气消了")
	after_turn = "talk"
	talk_text = line
	talk_face = face if info["anims"].has("talk_" + face) else ""
	_set_state("turn_back")
	var so := "sulk_r_out" if dir > 0 else "sulk_l_out"
	_play(so if info["anims"].has(so) and String(sprite.animation).begins_with("sulk_") else ("from_r" if dir > 0 else "from_l"))
	if selftest:
		print("%6.1f 秒  [生闷气结束：%s] 生了 %.0f 秒，转回来说：%s" % [test_t, how, sulk_t, line])


func _story(pre := "") -> void:
	story_parts = []
	story_on = false
	story_kind = "story"
	story_text = ""
	story_wait = true
	_mood(2.0, "给主人讲故事")
	_say_here(pre if pre != "" else String(["好呀～那哈基米给主人讲个故事……", "嗯！听好了哦～"][randi() % 2]), "nod" if info["anims"].has("nod") else "none")
	if selftest:
		print("%6.1f 秒  [讲个故事] %s" % [test_t, bubble_label.text])


func _story_go() -> void:
	var night := _hour() >= 21 or _hour() < 5
	if brain.has_key() and state in ["idle", "talk", "look"] and brain.ask("story", _ctx() + "\n（主人想听你讲个故事%s。编一个温柔的原创小故事（小动物、星星、云朵、小龙、图书室里的旧书都行，别讲有名的童话），四五句，每句二十五个字以内、用句号隔开，一共一百字以内，结尾暖暖的。line 里只写故事本身，不用开场白；action 填 none）" % ("（快睡觉了，讲个睡前故事）" if night else "")):
		if not String(sprite.animation).begins_with("idle"):
			_play_cross(_idle_anim())
		_set_state("think")
		think_t = 0.0
		_show_bubble("…", 60.0)
		return
	_story_play(_story_pick())


func _story_pick() -> Array:
	var left: Array = []
	for i in STORIES.size():
		if not i in story_seen:
			left.append(i)
	if left.is_empty():
		story_seen = []
		left = range(STORIES.size())
	var k: int = left[randi() % left.size()]
	story_seen.append(k)
	var parts: Array = (STORIES[k][1] as Array).duplicate()
	parts[0] = "《%s》\n%s" % [STORIES[k][0], parts[0]]
	return parts


func _story_split(line: String) -> Array:
	var parts: Array = []
	var cur := ""
	for ch in line.strip_edges():
		if ch in ["」", "”", "』"] and cur == "" and not parts.is_empty():
			parts[-1] += ch
			continue
		cur += ch
		if ch in ["。", "！", "？", "!", "?"] and cur.strip_edges().length() >= 8:
			parts.append(cur.strip_edges())
			cur = ""
	cur = cur.strip_edges()
	if cur != "":
		if not parts.is_empty() and cur.length() < 8:
			parts[-1] += cur
		else:
			parts.append(cur)
	return parts.slice(0, 6)


func _story_play(parts: Array) -> void:
	story_parts = parts
	story_on = true
	book_hold = false
	story_t = 0.0
	if selftest:
		print("%6.1f 秒    [故事] %d 段：%s" % [test_t, parts.size(), " / ".join(parts).replace("\n", "")])
	_story_step(state == "think")


func _story_step(cross := false) -> void:
	if story_parts.is_empty():
		story_on = false
		book_hold = false
		if story_kind == "letter":
			story_kind = "story"
			say_line = "……写、写得不好，主人不许笑哦！"
			say_act = "shy" if info["anims"].has("shy") else "nod"
			say_face = ""
			say_choices = ["好感动！", "收到啦"]
			quiz_cur = "letter_end"
			_act(true)
			return
		if story_kind == "diary":
			story_kind = "story"
			_react("shy" if info["anims"].has("shy") else "nod", String(["……就、就是这些啦。", "……嘿嘿，念完了～不许笑哦。"][randi() % 2]))
			return
		if story_kind == "clip":
			story_kind = "story"
			_react("smug" if info["anims"].has("smug") else "nod", String(["……就是这些！哈基米有帮上忙吗？", "……嗯！哈基米看完啦～还有要看的再叫我哦。"][randi() % 2]))
			return
		_note("给主人讲完了一个故事")
		var night := _hour() >= 21 or _hour() < 5
		var line := "……故事讲完啦。晚安，主人～做个好梦哦。" if night else String(["……讲完啦！主人喜欢这个故事吗？", "……就是这样～主人觉得怎么样？"][randi() % 2])
		story_text = line
		say_line = line
		say_act = ("love" if night and info["anims"].has("love") else "curious") if info["anims"].has("curious") else "nod"
		say_face = ""
		say_choices = ["再讲一个", "晚安" if night else "好听！"]
		quiz_cur = ""
		_act(true)
		return
	var part := String(story_parts.pop_front())
	var book := "memo" if story_kind in ["clip", "letter", "diary"] and info["anims"].has("memo") else "read"
	var kept := book_hold and state == "react" and react_anim == book and String(sprite.animation) == book
	if kept:
		_show_bubble(part, maxf(3.0, part.length() * 0.2))
		book_peek = int(book_loop[book][3]) >= 0 and story_parts.size() % 2 == 1
	else:
		_react(book, part, cross)
		book_peek = false
	book_hold = book_loop.has(book) and info["anims"].has(book) and int(info["anims"][book]["frames"]) > int(book_loop[book][1])
	story_t = maxf(3.0, part.length() * 0.2) + 0.4
	if selftest:
		print("%6.1f 秒    [念故事] %s（动画 %s 第 %d 帧，%s，还有 %d 段）" % [test_t, part.replace("\n", "｜"), sprite.animation, sprite.frame,
			"书一直捧着" if kept else "拿起书", story_parts.size()])


func _meal(pre := "") -> void:
	meal_said = []
	meal_text = ""
	meal_wait = true
	_mood(1.0, "帮主人想吃什么")
	_say_here(pre if pre != "" else "嗯……让我想想主人这顿吃什么……", "think")


func _meal_kind() -> String:
	var h := _hour()
	return "breakfast" if h >= 5 and h < 10 else ("night" if h >= 21 or h < 5 else "meal")


func _meal_reveal() -> void:
	var all: Array = MEALS[_meal_kind()]
	var left := all.filter(func(m): return not m in meal_said)
	if left.is_empty():
		left = all.duplicate()
	meal_cur = String(left[randi() % left.size()])
	meal_said.append(meal_cur)
	var k := meal_said.size()
	var line: String
	if k == 1:
		line = String(MEAL_SAY[randi() % MEAL_SAY.size()]) % meal_cur
	elif k < 4:
		line = String(["那……%s呢？", "换一个～%s怎么样？", "唔……那就%s！"][randi() % 3]) % meal_cur
	else:
		line = "主人好挑剔……那、那就最后一个：%s！不许再换啦！" % meal_cur
	_note("帮主人想了吃什么：%s" % meal_cur)
	meal_text = line
	say_line = line
	say_act = "idea" if k < 4 else "pout"
	if not info["anims"].has(say_act):
		say_act = "none"
	say_face = ""
	say_choices = ["好，就吃这个！", "换一个"] if k < 4 else ["好吧～"]
	if selftest:
		print("%6.1f 秒    [今天吃什么，第 %d 个] %s" % [test_t, k, line])
	_act(true)


func _meal_answer(c: String) -> void:
	meal_text = ""
	if c == "换一个":
		meal_wait = true
		_say_here(String(["嗯……那让我再想想……", "唔……换一个的话……", "那……这个呢……"][randi() % 3]), "think")
		return
	_mood(2.0, "主人听了她推荐的饭")
	if brain.has_key():
		_chat_now(c, "（你帮主人想了这顿吃什么，推荐了「%s」%s，主人点了「%s」）" % [meal_cur, "（主人换了好几次）" if meal_said.size() >= 4 else "", c])
		return
	var ls := ["嘿嘿～吃饱了才有力气哦！", "好耶～慢慢吃，别噎着哦！", "%s！听起来好好吃……哈基米也想吃～" % meal_cur]
	_say_here(String(ls[randi() % ls.size()]), "happy")


func _pick_two(text: String) -> Array:
	var t := text.strip_edges().replace(",", "，")
	if not (t.ends_with("？") or t.ends_with("?") or t.ends_with("呢")):
		return []
	t = t.get_slice("，", t.get_slice_count("，") - 1).rstrip("？?。！!～~")
	var m := RegEx.create_from_string("^(?:我)?(?:是|该|要)?(.{1,12}?)还是(.{1,12}?)(?:呢|好呢|好|吧|啊|呀)?$").search(t)
	if m == null:
		return []
	var a := m.get_string(1).strip_edges()
	var b := m.get_string(2).strip_edges()
	if a == "" or b == "" or a == b:
		return []
	var pick := a if randf() < 0.5 else b
	var line := String(["嗯……%s！哈基米选%s！", "唔……我觉得%s比较好～", "%s吧！相信哈基米的直觉！"][randi() % 3])
	line = line % [pick, pick] if line.count("%s") == 2 else line % pick
	return [line, "idea" if info["anims"].has("idea") else "none", ""]


func _fortune_reveal() -> void:
	var line := _fortune_line()
	_react(_fortune_anim(), line)
	bubble_left = maxf(bubble_left, line.length() * 0.25)
	if selftest:
		print("%6.1f 秒    [抽签揭晓] %s（动画 %s）" % [test_t, line, sprite.animation])


func _bye() -> void:
	var h := _hour()
	var ls: Array
	if h >= 22 or h < 5:
		ls = ["晚安～主人也早点休息哦。", "那我先睡啦……主人晚安～"]
	elif h < 11:
		ls = ["主人慢走～待会儿见！", "嗯！我等主人回来～"]
	else:
		ls = ["主人慢走～下次见！", "拜拜～要想我哦！"]
	var line: String = ls[randi() % ls.size()]
	_note("主人把你关掉了")
	pending = ""
	if state == "sleep":
		_show_bubble(line, 2.0)
	else:
		_react("bow" if info["anims"].has("bow") else "wave", line, state != "idle")
	quit_in = 1.6
	if selftest:
		print("%6.1f 秒  [退出] %s（动画 %s），%.1f 秒后关" % [test_t, line, sprite.animation, quit_in])


func _quit_now() -> void:
	quit_in = -1.0
	_save_settings()
	if selftest:
		print("%6.1f 秒    （自查：不真关）" % test_t)
		return
	get_tree().quit()


func _think_wait() -> void:
	if not String(sprite.animation).begins_with("idle"):
		_play_cross(_idle_anim())
	_set_state("think")
	think_t = 0.0
	_show_bubble("…", 60.0)


func _coax_pick(i: int) -> Array:
	var shy: bool = _lv_now() < COOL_LV and COAX_SHY.has(i)
	var ls: Array = COAX_SHY[i] if shy else COAX[i][4]
	var key := ("coaxs%d" if shy else "coax%d") % i
	var bag: Array = line_bag.get(key, [])
	if bag.is_empty():
		for j in ls.size():
			bag.append(j)
		bag.shuffle()
		if bag.size() > 1 and int(bag[0]) == int(coax_last.get(i, -1)):
			bag.append(bag.pop_front())
	var k := int(bag.pop_front())
	line_bag[key] = bag
	coax_last[i] = k
	return ls[k]


func _coax(i: int) -> void:
	var c: Array = COAX[i]
	coax_cur = i
	_note("主人让你哄哄（%s）" % c[2])
	_mood(2.0, "主人找她撒娇")
	if brain.has_key() and state in ["idle", "talk", "look"] and brain.ask("coax", _ctx() + "\n（主人想让你%s。%s）" % [c[2], c[3]]):
		_think_wait()
		return
	var pk := _coax_pick(i)
	var line := String(pk[0])
	var act := String(pk[1])
	if act == "none" and state in ["idle", "talk", "look"]:
		_start_talk(line, state != "idle", String(pk[2]) if pk.size() > 2 else "")
	else:
		_say_now(line, act)
	bubble_left = maxf(bubble_left, line.length() * 0.22)
	if selftest:
		print("%6.1f 秒  [哄哄我：%s] %s（动画 %s）" % [test_t, c[0], bubble_label.text, sprite.animation])


func _fill_play_menu() -> void:
	play_menu.set_item_text(play_menu.get_item_index(33), ("今日运势（今天是%s）" % fortune[1]) if _fortune_today() else "今日运势")


func _feed(i: int) -> void:
	var sn: Array = SNACKS[i]
	var f0 := satiety
	if state == "sulk":
		snack_times.append(clock)
		satiety = minf(100.0, satiety + float(sn[3]))
		_note("主人喂了你%s" % sn[0])
		_sulk_end("snack", String(sn[0]))
		return
	snack_times = snack_times.filter(func(t): return clock - float(t) < 3600.0)
	if satiety >= FULL_STUFFED:
		_note("主人还想喂你吃的，可你吃不下了")
		var full := ["吃、吃不下了……再吃要变胖了！", "唔……肚子好撑……待会儿再吃好不好？", "哈基米的肚子……已经满满的啦～", "再吃的话……哈基米会变成圆滚滚的！",
			"饱饱的……一口都吃不下啦～", "留着待会儿吃好不好？现在肚子圆圆的……", "（摸摸肚子）……真的装不下了……", "主人想把哈基米喂成小胖子吗！"]
		_say_here(String(full[_bag_idx("snack_full", full.size())]), "shake")
		return
	snack_times.append(clock)
	satiety = minf(100.0, satiety + float(sn[3]))
	hungry_due = false
	var fav := i == _crave() and not crave_got
	if fav:
		crave_got = true
	_note("主人喂了你%s%s" % [sn[0], "（正是你今天一直想吃的！）" if fav else ""])
	_mood(10.0 if fav else 4.0, "主人喂她%s" % ("今天最想吃的点心" if fav else "点心"))
	var ls: Array = sn[1]
	snack_line = String(ls[_bag_idx("snack%d" % i, ls.size())])
	if fav:
		snack_line = ("就、就是这个！今天一直好想%s……主人怎么知道的！" % _crave_word()) if randi() % 2 == 0 else ("诶！？是%s！哈基米今天最想要的就是这个……%s" % [sn[0], "最喜欢主人了！" if _lv_now() >= LIKE_LV else "主人怎么知道的！"])
	var stuffed := satiety >= 90.0
	if stuffed:
		snack_line = snack_line.trim_suffix("……") + "……唔，有点饱了～"
	elif f0 < FULL_HUNGRY and not fav:
		snack_line = ["正好饿了……", "肚子正咕咕叫呢……", "得救了……"][randi() % 3] + snack_line
	var act := "love" if fav and info["anims"].has("love") else String(sn[2])
	if not fav and act != "tea" and info["anims"].has("munch"):
		act = "munch"
	if brain.has_key() and state in ["idle", "talk", "look"] and brain.ask("feed", _ctx() +
			"\n（主人喂了你%s%s%s，边吃边说一句）" % [sn[0], "——正是你今天一直偷偷想吃的！开心坏了" if fav else "",
				"（吃完饱饱的了，有点撑）" if stuffed else ("（你本来正饿着）" if f0 < FULL_HUNGRY else "")]):
		feed_wait = true
		_say_here(["啊～呜！", "嗷呜～", "嗯嗯！"][randi() % 3], act)
		if fav:
			_hop(2)
		return
	_say_here(snack_line, act)
	if fav:
		_hop(2)
	if selftest:
		print("%6.1f 秒  [喂点心] %s%s：饱食度 %.0f → %.0f；%s（动画 %s）" % [test_t, sn[0], "（今天最想吃的）" if fav else "", f0, satiety, bubble_label.text, sprite.animation])


func _feed_wait_tick() -> void:
	if not feed_wait or state != "idle" or chat_wait != "":
		return
	feed_wait = false
	if not brain.busy:
		return
	brain.discard("她已经吃完、先说了写好的那句")
	if selftest:
		print("%6.1f 秒    吃完了大脑那句还没回来：不等了，说写好的那句" % test_t)
	say_line = snack_line
	say_act = "none"
	say_face = ""
	say_choices = []
	_act(true)


func _present(i: int) -> void:
	var pr: Array = PRESENTS[i]
	var nm := String(pr[0])
	var k := int(presents.get(nm, 0))
	presents[nm] = k + 1
	_save_settings()
	_note("主人送了你%s%s" % [nm, "（第一次收到）" if k == 0 else "（你已经有 %d 个了）" % k])
	if state == "sulk":
		_sulk_end("snack", nm)
		return
	if present_day != today_day:
		present_day = today_day
		present_n = 0
	present_n += 1
	_mood(8.0 if k == 0 else 5.0, "主人送她礼物")
	var ls: Array = pr[2] if k == 0 else pr[3]
	var line := String(ls[randi() % ls.size()]) if k == 0 else String(ls[_bag_idx("present%d" % i, ls.size())])
	var act := String(pr[1])
	if present_n >= 4:
		line = String(["今、今天收到好多礼物……主人别破费啦，哈基米有主人就够了～", "这么多礼物……哈基米都不知道怎么谢主人了……", "主、主人……哈基米的小盒子都要装不下啦～"][randi() % 3])
		act = "shy"
	snack_line = line
	if brain.has_key() and state in ["idle", "talk", "look", "listen"] and brain.ask("feed", _ctx() +
			"\n（主人送了你一件礼物：%s%s，开心地收下说一句）" % [nm, "，第一次收到" if k == 0 else "，你已经收到过 %d 个了" % k]):
		feed_wait = true
		_say_here(["诶！？", "给、给我的？", "哇……！"][randi() % 3], act)
		if k == 0 and act == "excited":
			_hop(2)
		return
	_say_here(line, act)
	if k == 0 and act == "excited":
		_hop(2)
	if selftest:
		print("%6.1f 秒  [送礼物] %s（第 %d 个，今天第 %d 件）：%s（动画 %s）" % [test_t, nm, k + 1, present_n, bubble_label.text, sprite.animation])


func _present_parse(text: String) -> int:
	if RegEx.create_from_string("送(?:你|给你|给哈基米|哈基米)|给你(?:一|个|只|条|封|颗|朵)").search(text) == null:
		return -1
	for i in PRESENTS.size():
		if RegEx.create_from_string(String(PRESENTS[i][5])).search(text) != null:
			return i
	return -1


func _present_note() -> String:
	var a: Array = []
	for nm in presents:
		a.append(String(nm) + ("×%d" % int(presents[nm]) if int(presents[nm]) > 1 else ""))
	return "、".join(a)


func _full_tick(delta: float) -> void:
	var was := satiety
	satiety = maxf(0.0, satiety - delta / FULL_DECAY)
	if was >= FULL_HUNGRY and satiety < FULL_HUNGRY:
		hungry_due = true
	if hungry_due and state == "idle" and pending == "" and not bubble.visible and not focus_on and clock - mouse_moved_at < 60.0 and not selftest:
		hungry_due = false
		quiz_said.erase("hungry")
		if not _quiz_talk(true, "hungry"):
			_say_now("（咕噜噜……）……主人，哈基米肚子饿了……", "shy")


func _full_word() -> String:
	if satiety >= FULL_STUFFED:
		return "撑着了"
	if satiety >= 70.0:
		return "饱饱的"
	if satiety >= FULL_HUNGRY:
		return "不饿"
	if satiety >= 10.0:
		return "饿了"
	return "饿扁了"


func _set_talk_mins(v: int) -> void:
	brain.set_idle_minutes(float(clampi(v, 0, 240)))


func _set_focus_mins(v: int) -> void:
	focus_mins = clampi(v, 1, 180)
	_save_settings()


func _crave() -> int:
	if crave_day != today_day or crave_i < 0 or crave_i >= SNACKS.size():
		crave_day = today_day
		crave_i = randi() % SNACKS.size()
		crave_got = false
	return crave_i


func _crave_word() -> String:
	var nm := String(SNACKS[_crave()][0])
	return ("喝" if "茶" in nm else "吃") + nm


func _count(k: String) -> void:
	day_stats[k] = int(day_stats.get(k, 0)) + 1
	life_stats[k] = int(life_stats.get(k, 0)) + 1
	if int(life_stats[k]) == 1 and not album.has(k):
		album[k] = _album_day()
	_week_roll()
	week_stats[k] = int(week_stats.get(k, 0)) + 1
	var n := int(life_stats[k])
	if n in MILESTONES and MILE_LINES.has(k):
		mile_line = String(MILE_LINES[k][0]) % n
		mile_act = String(MILE_LINES[k][1])
		_note("跟主人的里程碑：%s" % mile_line)
		if selftest:
			print("%6.1f 秒    [里程碑 %s 第 %d 次] %s" % [test_t, k, n, mile_line])
	_wish_check(k)
	_bond_touch(k)


func _wish() -> int:
	if wish_day != today_day or wish_i < 0 or wish_i >= WISHES.size():
		var ok: Array = []
		for i in WISHES.size():
			if String(WISHES[i][0]) != "story" or info["anims"].has("read"):
				ok.append(i)
		wish_day = today_day
		wish_i = int(ok[randi() % ok.size()])
		wish_base = int(day_stats.get(String(WISHES[wish_i][1]), 0))
		wish_done = false
	return wish_i


func _wish_left() -> int:
	var w: Array = WISHES[_wish()]
	return maxi(0, int(w[2]) - (int(day_stats.get(String(w[1]), 0)) - wish_base))


func _wish_check(k: String) -> void:
	if wish_done or wish_day != today_day or wish_i < 0 or String(WISHES[wish_i][1]) != k or _wish_left() > 0:
		return
	wish_done = true
	var w: Array = WISHES[wish_i]
	_mood(10.0, "今天的小愿望实现了")
	_bond_add(int(BOND_SPECIAL["wish"]))
	_note("你今天的小愿望（%s）实现了！" % w[4])
	if mile_line == "":
		mile_line = String(w[5])
		mile_act = String(w[6])
		mile_hop = mile_act in ["love", "excited", "happy", "thumbsup"]
	if selftest:
		print("%6.1f 秒    [小愿望实现] %s → %s" % [test_t, w[4], w[5]])


func _dream() -> void:
	test_dream = false
	var now := int(Time.get_unix_time_from_system())
	var api_ok: bool = brain.has_key() and clock - mouse_moved_at <= 600.0 and now - dream_api_at >= DREAM_API_GAP
	if api_ok and brain.ask("dream",_ctx() + "\n（你刚打了个盹醒来，迷迷糊糊、有点害羞地说说刚才梦到了什么——跟主人有关的温馨小梦，可以用上背景里的事；以「……唔……梦到」开头，一两句，四十字以内；action 选 shy 或 none）"):
		dream_api_at = now
		_save_settings()
		_show_bubble("……唔……", 3.0)
		_note("你打了个盹，刚醒")
		return
	var a: Array = DREAMS.duplicate()
	if not taught.is_empty():
		a.append("梦到主人一直教哈基米说「%s」……哈基米说了好多好多遍……" % taught[-1])
	if _crave() >= 0 and not crave_got:
		a.append("梦到主人带哈基米去%s……一口接一口……嘿嘿……" % _crave_word())
	if not presents.is_empty():
		a.append("梦到主人又送了哈基米%s……收、收不下了……" % String(presents.keys()[randi() % presents.size()]))
	var fresh := a.filter(func(x): return not String(x) in dream_seen)
	if fresh.is_empty():
		dream_seen.clear()
		fresh = a
	var d := String(fresh[randi() % fresh.size()])
	dream_seen.append(d)
	_react("shy" if info["anims"].has("shy") else "nod", "……唔……" + d)
	bubble_left = maxf(bubble_left, d.length() * 0.2)
	_note("你打盹时%s" % d.get_slice("……", 0))
	if selftest:
		print("%6.1f 秒  [打盹醒了说梦] %s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])


func _parse_night(text: String) -> bool:
	return (_hour() >= 21 or _hour() < 5) and not "你" in text and _parse_remind(text).is_empty() \
		and RegEx.create_from_string("晚安|我去睡|我睡了|我要睡了|睡觉了|去睡觉|睡觉去").search(text) != null


func _ny_check() -> void:
	var t: Array = test_ny
	if t.is_empty():
		var d := Time.get_datetime_dict_from_system()
		t = [int(d["month"]), int(d["day"]), int(d["hour"]), int(d["minute"]), int(d["second"])]
	if int(t[0]) == 12 and int(t[1]) == 31 and int(t[2]) == 23 and int(t[3]) == 59 and int(t[4]) >= 50:
		var left := 60 - int(t[4])
		if left != ny_shown:
			if ny_shown == 0:
				_note("跟主人一起跨年倒数")
				if state == "sleep":
					_wake_say("诶！要跨年了！", "excited" if info["anims"].has("excited") else "none")
			ny_shown = left
			_show_bubble("%d……" % left if left > 1 else "1……！", 1.3)
			if selftest:
				print("%6.1f 秒  [跨年倒数] %s" % [test_t, bubble_label.text])
	elif ny_shown > 0 and int(t[0]) == 1 and int(t[1]) == 1 and int(t[2]) == 0 and int(t[3]) == 0:
		ny_shown = 0
		holiday_said = "1-1"
		mile_line = "新年快乐！！主人，新的一年也请多多关照！"
		mile_act = "excited"
		mile_hop = true
		_mood(5.0, "跟主人一起跨年")
		_note("跟主人一起跨年了！")
		if selftest:
			print("%6.1f 秒  [跨年倒数] 零点：%s" % [test_t, mile_line])
	elif ny_shown > 0 and not (int(t[0]) == 12 and int(t[1]) == 31):
		ny_shown = 0


func _letter() -> void:
	if _lv_now() < LETTER_LV:
		_note("主人想看你写给他的信，可你还不好意思写")
		_say_now("写、写信什么的……好害羞……等我们再熟一点（亲密度 Lv.%d）好不好？" % LETTER_LV, "shy")
		return
	_note("主人想看你写给他的信")
	if brain.has_key() and state in ["idle", "talk", "look"]:
		var f := _memories_facts()
		var mm: Array = brain.ai_memory().slice(-4).map(func(x): return String(x["s"]))
		if brain.ask("letter", _ctx() + "\n（主人想看你写给他的一封信。你来到主人身边第 %d 天，亲密度 %s%s%s%s。用哈基米的口吻写一封短短的信：四到六句，每句用句号或感叹号结尾；第一句是「致主人：」开头，最后一句只写「——哈基米」；克制、真诚（平时说不出口的话，信里可以写一点点），不用「～」，可以提到你记得的主人的事和你们一起做过的事，别编没发生过的事；action 填 none）" % [
				_days_together(), "Lv.%d" % bond_lv + (("，你在日记里写过「我们」：" + bond_word) if bond_word != "" else ""), ("，主人一共" + "、".join(f)) if not f.is_empty() else "",
				("，你记得：" + "；".join(PackedStringArray(mm))) if not mm.is_empty() else "", "，主人连续 %d 天来看你了" % streak if streak >= 2 else ""]):
			_think_wait()
			if selftest:
				print("%6.1f 秒  [给主人的一封信] 问大脑" % test_t)
			return
	story_kind = "letter"
	_story_play(_letter_parts())


func _letter_parts() -> Array:
	var p: Array = []
	var dd := _days_together()
	p.append("致主人：" + ("今天是哈基米来到主人身边的第 %d 天了。" % dd if dd >= 2 else "哈基米才刚来到主人身边，好多事情都还在学。"))
	var f := _memories_facts()
	if not f.is_empty():
		p.append("这些天，主人%s，哈基米全都记在小本子上了。" % "，".join(f.slice(0, 2)))
	if not brain.memory.is_empty():
		p.append("哈基米还记得哦——%s。" % String(brain.memory[randi() % brain.memory.size()]["s"]).trim_suffix("。"))
	if streak >= 3:
		p.append("主人已经连续 %d 天来看哈基米了，每一天哈基米都好开心。" % streak)
	if bond_word != "":
		p.append("小本子上写着：我们——%s。以后也要一直这样哦！ ——哈基米" % bond_word)
	else:
		p.append(("以后也要一直在一起哦！" if bond_lv > 1 else "以后也请主人多多关照！") + " ——哈基米")
	return p


func _truth_ask() -> void:
	var left: Array = []
	for i in TRUTH_Q.size():
		if not i in truth_asked:
			left.append(i)
	if left.is_empty():
		truth_asked = []
		left = range(TRUTH_Q.size())
	var i: int = test_truth if test_truth >= 0 else int(left[randi() % left.size()])
	truth_asked.append(i)
	_save_settings()
	_start_listen()
	_show_bubble(String(TRUTH_Q[i][0]), 1e6)
	truth_wait = i
	truth_at = clock
	if selftest:
		print("%6.1f 秒  [问我一个问题] %s（状态 %s）" % [test_t, TRUTH_Q[i][0], state])


func _money(v: float) -> String:
	return str(int(round(v))) if is_equal_approx(v, round(v)) else ("%.2f" % v).rstrip("0")


func _parse_spend(text: String) -> Array:
	var t := text.strip_edges()
	if "你" in t or RegEx.create_from_string("[?？]|吗|多少|几块|赚|收到|工资|红包|还剩|剩下|退款|我有|还有|借|欠").search(t) != null or not _parse_remind(t).is_empty():
		return []
	var num := "[0-9]+(?:\\.[0-9]{1,2})?|[一二两三四五六七八九十百]+"
	var m := RegEx.create_from_string("(%s)\\s*(块钱|块|元)" % num).search(t)
	if m != null and m.get_string(2) == "块" and m.get_end() < t.length():
		var nx := t.unicode_at(m.get_end())
		if nx >= 0x4e00 and nx <= 0x9fff and not t.substr(m.get_end(), 1) in ["钱", "了", "吧", "啊", "呀", "哦", "呢", "的"]:
			m = null
	if m == null:
		m = RegEx.create_from_string("(?:花了|用了|付了|花)\\s*([0-9]+(?:\\.[0-9]{1,2})?)(?=$|[\\s，。！!,.～~])").search(t)
	if m == null or RegEx.create_from_string("花|买|付|充|交|打车|吃|喝|元|块|用了").search(t) == null:
		return []
	var amt := m.get_string(1)
	var v := amt.to_float() if amt.is_valid_float() else _cn_num(amt)
	if v <= 0.0 or v > 100000.0:
		return []
	var it := RegEx.create_from_string("今天|刚才|刚刚|中午|晚上|早上|下午|上午|我|花了|用了|付了|买了|买|花|了|一共|共|的钱|钱|啊|呀|哦|啦|吧|～|~|!|！|，|,|。|\\s").sub(t.replace(m.get_string(), ""), "", true)
	return [it.left(10) if it != "" else "一笔", snappedf(v, 0.01)]


func _spend_day(d: String) -> float:
	var n := 0.0
	for e in spend_log.get(d, []):
		n += float(e[1])
	return n


func _spend_week() -> float:
	var n := 0.0
	for k in (int(Time.get_datetime_dict_from_system()["weekday"]) + 6) % 7 + 1:
		n += _spend_day(_day_str(-k))
	return n


func _spend_add(it: String, v: float) -> float:
	var d := _day_str(0)
	var a: Array = spend_log.get(d, [])
	a.append([it, v])
	spend_log[d] = a
	var keep: Array = []
	for k in 31:
		keep.append(_day_str(-k))
	for k in spend_log.keys():
		if not String(k) in keep:
			spend_log.erase(k)
	_save_settings()
	_note("主人记了一笔账：%s %s 元" % [it, _money(v)])
	return _spend_day(d)


func _spend_sum_line(week: bool) -> String:
	var a: Array = spend_log.get(_day_str(0), [])
	if week:
		var w := _spend_week()
		return "这周小账本上一共记了 %s 元～%s" % [_money(w), "今天 %s 元。" % _money(_spend_day(_day_str(0))) if not a.is_empty() else "今天还没记哦。"] if w > 0.0 else "这周小账本上还没记账哦～跟哈基米说「午饭花了25」就能记！"
	if a.is_empty():
		return "今天小账本上还没记账哦～跟哈基米说「午饭花了25」就能记！"
	var parts: Array = []
	for e in a.slice(0, 5):
		parts.append("%s %s" % [e[0], _money(float(e[1]))])
	return "今天一共花了 %s 元：%s%s～" % [_money(_spend_day(_day_str(0))), "、".join(PackedStringArray(parts)), "……" if a.size() > 5 else ""]


func _han4(w: String) -> bool:
	if w.length() != 4:
		return false
	for k in 4:
		var u := w.unicode_at(k)
		if u < 0x4e00 or u > 0x9fff:
			return false
	return true


func _chain_got(text: String) -> String:
	var t := RegEx.create_from_string("[\\s「」『』“”\"'，。！？!?,.～~：:、]").sub(text, "", true)
	var i := t.find(chain_last.right(1))
	var g := t.substr(i, 4) if i >= 0 else ""
	return g if _han4(g) else ""


func _chain_find(ch: String) -> String:
	var n := IDIOMS.size()
	var o := randi() % n
	for k in n:
		var w := String(IDIOMS[(o + k) % n])
		if w.begins_with(ch) and not w in chain_used:
			return w
	return ""


func _chain_start() -> void:
	chain_on = true
	chain_used = []
	chain_n = 0
	chain_bad = 0
	chain_at = clock
	chain_wait = false
	chain_last = test_chain if test_chain != "" else String(IDIOMS[randi() % IDIOMS.size()])
	chain_used.append(chain_last)
	chain_listen = true
	_mood(2.0, "主人陪她玩成语接龙")
	var line := "来玩成语接龙！哈基米先来：「%s」！主人接「%s」字开头的～" % [chain_last, chain_last.right(1)]
	_say_here(line, "idea" if info["anims"].has("idea") else "none")
	if selftest:
		print("%6.1f 秒  [成语接龙] %s" % [test_t, line])


func _chain_offline(text: String) -> void:
	chat_box.visible = false
	var need := chain_last.right(1)
	var got := _chain_got(text)
	var line := ""
	var act := "none"
	if got == "" or got in chain_used:
		if RegEx.create_from_string("不玩|认输|不会|接不上|想不出|算了|投降|你赢").search(text) != null or chain_bad >= 2:
			var hint := _chain_find(need)
			line = "嘿嘿～这局哈基米赢啦！" + ("「%s」就可以接哦～" % hint if hint != "" else "") + "下次再来！"
			act = "smug"
			chain_on = false
			_note("跟主人玩成语接龙，哈基米赢了")
		else:
			chain_bad += 1
			line = ("「%s」用过啦～换一个！" % got) if got != "" else "不对哦～要「%s」字开头的四字成语！（不玩了就说「不玩了」）" % need
			act = "shake"
			chain_listen = true
	else:
		chain_bad = 0
		chain_n += 1
		chain_used.append(got)
		var mine := _chain_find(got.right(1))
		if mine == "":
			line = "「%s」……「%s」开头的……唔……想不出来了……主人赢啦！好厉害！" % [got, got.right(1)]
			act = "dizzy"
			chain_on = false
			_mood(3.0, "跟主人玩成语接龙")
			_note("跟主人玩成语接龙，主人赢了（接了 %d 个）" % chain_n)
		else:
			chain_last = mine
			chain_used.append(mine)
			line = String(["「%s」！接得好～那哈基米接：「%s」！", "嗯嗯，「%s」！……有了：「%s」！"][randi() % 2]) % [got, mine]
			act = "idea" if randf() < 0.5 else "happy"
			chain_listen = true
	if not info["anims"].has(act):
		act = "none"
	say_line = line
	say_act = act
	say_face = ""
	if selftest:
		print("%6.1f 秒    [成语接龙] 主人接「%s」→ %s" % [test_t, text, line])
	_act(true)


func _chain_from_brain(line: String) -> void:
	var got := ""
	for m in RegEx.create_from_string("「([^」]{4})」").search_all(line):
		var w := m.get_string(1)
		if _han4(w) and not w in chain_used and not w in chain_ans:
			got = w
	if got != "":
		chain_n += 1
		chain_last = got
		chain_used.append(got)
		chain_listen = true
	elif RegEx.create_from_string("赢|认输|不玩|结束|下次再|输了").search(line) != null:
		chain_on = false
		_note("跟主人玩成语接龙，玩完了")
	else:
		chain_listen = true
	if selftest:
		print("%6.1f 秒    [成语接龙] 大脑接的「%s」，还玩着 %s" % [test_t, got, chain_on])


func _hm(m: int) -> String:
	return "%d:%02d" % [m / 60, m % 60]


func _off_now() -> int:
	if test_offnow >= 0:
		return test_offnow
	var t := Time.get_datetime_dict_from_system()
	return int(t["hour"]) * 60 + int(t["minute"])


func _off_wd() -> int:
	return test_offwd if test_offwd >= 0 else int(Time.get_datetime_dict_from_system()["weekday"])


func _parse_offwork(text: String) -> int:
	if not "下班" in text or "你" in text or not _parse_remind(text).is_empty():
		return -1
	var m := RegEx.create_from_string("(早上|上午|中午|下午|傍晚|晚上)?\\s*([0-9]{1,2}|[一二两三四五六七八九十]+)\\s*[点:：时]\\s*(半|[0-9]{1,2}|[零一二三四五六七八九十]+)?").search(text)
	if m == null:
		return -1
	var h := int(_cn_num(m.get_string(2)))
	var mi := 30 if m.get_string(3) == "半" else (int(_cn_num(m.get_string(3))) if m.get_string(3) != "" else 0)
	if not m.get_string(1) in ["早上", "上午"] and h >= 1 and h < 12:
		h += 12
	if h > 23 or mi > 59:
		return -1
	return h * 60 + mi


func _off_set(m: int) -> void:
	off_at = m
	off_said = {}
	var now := _off_now()
	var d := _day_str(0)
	if m >= 0 and now >= m - 10:
		off_said["w"] = d
	if m >= 0 and now >= m:
		off_said["o"] = d
	_save_settings()


func _off_check() -> void:
	if off_at < 0 or state != "idle" or pending != "" or brain.busy or focus_on:
		return
	var wd := _off_wd()
	if wd == 0 or wd == 6 or clock - mouse_moved_at > 300.0:
		return
	var now := _off_now()
	var d := _day_str(0)
	var k := ""
	if now >= off_at - 10 and now < off_at and off_said.get("w", "") != d:
		k = "w"
	elif now >= off_at and now < off_at + 30 and off_said.get("o", "") != d:
		k = "o"
	elif now >= off_at + 60 and now < off_at + 240 and off_said.get("l", "") != d:
		k = "l"
	if k == "":
		return
	off_said[k] = d
	off_said["w"] = d
	var fri := wd == 5
	var c: Array = {"w": ["还有 10 分钟就下班啦～" + ("周末就要到了！" if fri else "主人收拾收拾，再坚持一下！"), "happy"],
		"o": ["下班啦！！" + ("周末快乐～主人辛苦了一整周！" if fri else "主人今天也辛苦了～路上小心哦！"), "jump"],
		"l": ["主人……已经过了下班时间一个小时了……还在加班吗？", "please"]}[k]
	off_fb = c
	if k == "l":
		_note("主人过了下班时间还在电脑前")
	if selftest:
		print("%6.1f 秒  [下班倒数 %s] %s 周%s：%s（%s）" % [test_t, k, _hm(now), "日一二三四五六"[wd], c[0], c[1]])
	if brain.has_key() and brain.ask("offwork", _ctx() + "\n（现在 %s，主人 %s 下班。%s，一句）" % [_hm(now), _hm(off_at), {
			"w": "还有 10 分钟就下班了：提醒主人收拾收拾、给主人打气" + ("（今天周五）" if fri else ""),
			"o": "到下班时间了！开心地欢呼「下班啦」、夸主人辛苦了" + ("（今天周五，周末来啦）" if fri else "") + "，action 选 jump",
			"l": "已经过了下班时间一个小时，主人还在电脑前，多半在加班：心疼地问是不是在加班，给两个选项"}[k]]):
		return
	say_line = String(c[0])
	say_act = String(c[1]) if info["anims"].has(String(c[1])) or String(c[1]) == "jump" else "none"
	say_face = ""
	if k == "l":
		say_choices = ["在加班…", "马上就走！"]
		quiz_cur = "overtime"
	pending = "say"


func _streak_tick(at_load := false) -> void:
	var d := _today_dn()
	if seen_dn == d:
		return
	if at_load and seen_dn > 0 and d - seen_dn >= 3:
		miss_days = d - seen_dn
	streak = streak + 1 if seen_dn == d - 1 else 1
	seen_dn = d
	if not at_load:
		_save_settings()


func _night_set() -> void:
	night_said = clock
	night_seen = -1.0
	night_n = 0
	_note("主人说了晚安，要去睡觉了")


func _night_check() -> void:
	if night_said < 0.0:
		return
	var t := clock - night_said
	if t > 2400.0 or night_n >= 2:
		night_said = -1.0
		return
	if t < 180.0:
		return
	if clock - mouse_moved_at > 5.0:
		if clock - mouse_moved_at > 120.0:
			night_seen = -1.0
		return
	if night_seen < 0.0:
		night_seen = clock
		return
	if clock - night_seen < 60.0 or clock - night_caught < 600.0 or not state in ["idle", "sleep"] or pending != "" or brain.busy:
		return
	night_n += 1
	night_caught = clock
	night_seen = -1.0
	var mins := int(t / 60.0)
	_note("主人 %d 分钟前说了晚安，结果还在用电脑" % mins)
	_mood(-2.0, "主人说了晚安还不睡")
	if brain.has_key() and state == "idle" and brain.ask("late", _ctx() + "\n（主人 %d 分钟前说了晚安要去睡觉，结果还在电脑前，被你抓到了！%s，一句）" % [mins,
			"又气又担心地催他快去睡" if night_n == 1 else "委屈地说「说好的晚安呢」"]):
		return
	var c: Array = [["诶？！主人不是说去睡觉了吗！……快去睡！", "pout"], ["……说好的晚安呢！主人骗人……呜……", "cry"]][night_n - 1]
	var ca := String(c[1]) if info["anims"].has(String(c[1])) else "none"
	if state == "sleep":
		_wake_say(String(c[0]), ca)
	else:
		say_line = String(c[0])
		say_act = ca
		say_face = ""
		pending = "say"
	if selftest:
		print("%6.1f 秒  [说了晚安还不睡，第 %d 次] %d 分钟后：%s（%s）" % [test_t, night_n, mins, c[0], ca])


func _parse_sick(text: String) -> String:
	var t := text.strip_edges()
	if "你" in t or "哈基米" in t or not _parse_remind(t).is_empty():
		return ""
	if RegEx.create_from_string("不(疼|痛)了|好多?了|退烧了|没事了|痊愈|康复|没有?(感冒|发烧|生病)|[吗？?]$").search(t) != null:
		return ""
	var m := RegEx.create_from_string("感冒|发烧|发热|头好?(疼|痛|晕)|生病|嗓子好?(疼|痛|哑)|咳嗽|肚子好?(疼|痛)|胃好?(疼|痛)|拉肚子|牙好?(疼|痛)|身体不舒服|不太舒服|有点不舒服|鼻塞|流鼻涕").search(t)
	if m == null:
		return ""
	return m.get_string().replace("好", "")


func _parse_well(text: String) -> bool:
	if not _sick_on():
		return false
	var t := text.strip_edges()
	if "你" in t or "哈基米" in t or "还没" in t or "没好" in t:
		return false
	return RegEx.create_from_string("好多了|好了|退烧了|不(疼|痛|难受)了|痊愈|康复").search(t) != null


func _sick_on() -> bool:
	return sick.size() == 2 and String(sick[0]) in [_day_str(0), _day_str(-1)]


func _parse_going(text: String) -> int:
	var t := text.strip_edges()
	if "你" in t or "哈基米" in t or RegEx.create_from_string("不去|别去|不想去|没去|[吗？?]$").search(t) != null or not _parse_remind(t).is_empty():
		return -1
	for i in GOING.size():
		if RegEx.create_from_string(String(GOING[i][1])).search(t) != null:
			return i
	return -1


func _good_listen() -> void:
	var q := String(GOOD_Q[_today_dn() % GOOD_Q.size()])
	_start_listen()
	_show_bubble(q, 1e6)
	good_wait = q
	good_at = clock
	if selftest:
		print("%6.1f 秒  [每日一问] %s（状态 %s）" % [test_t, q, state])


func _bond_need(lv: int) -> int:
	return BOND_STEP * (lv - 1) * (lv - 1)


func _bond_pts() -> int:
	return maxi(0, bond_pts)


func _bond_lv() -> int:
	var lv := 1
	while _bond_pts() >= _bond_need(lv + 1):
		lv += 1
	return lv


func _bond_migrate() -> int:
	var p := 0
	for k in life_stats:
		if STATS.has(k) or k == "chat":
			p += int(life_stats[k])
	return p


func _bond_day_roll() -> void:
	if bond_day != today_day:
		bond_day = today_day
		bond_day_n = 0
		bond_today = 0


func _bond_touch(k: String) -> void:
	if BOND_SPECIAL.has(k):
		_bond_add(int(BOND_SPECIAL[k]))
		return
	_bond_day_roll()
	if clock - float(bond_cool.get(k, -1e9)) < BOND_COOL or bond_day_n >= BOND_DAY_CAP:
		return
	bond_cool[k] = clock
	bond_day_n += 1
	_bond_add(1)


func _bond_add(n: int) -> void:
	_bond_day_roll()
	bond_pts = _bond_pts() + n
	bond_today += n
	bond_dirty = true
	_heart_pop(n)
	_bond_check()


func _heart_pop(n: int) -> void:
	if state == "hide" or head_box.size == Vector2.ZERO or sprite == null:
		return
	var l := Label.new()
	l.text = "♥+%d" % n
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", roundi(26 * s))
	l.add_theme_color_override("font_color", Color(0.96, 0.43, 0.56))
	l.add_theme_color_override("font_outline_color", Color(1, 1, 1))
	l.add_theme_constant_override("outline_size", roundi(7 * s))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sx := 1.0 if randf() < 0.5 else -1.0
	l.position = sprite.position + (head_box.get_center() + Vector2(sx * (head_box.size.x * 0.5 + 6.0) - 26.0, -30.0)) * s
	add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 56.0 * s, 1.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.6)
	tw.chain().tween_callback(l.queue_free)
	heart_n += 1


func _bond_check() -> void:
	var lv := _bond_lv()
	if bond_lv <= 0 or (selftest and not test_bond):
		bond_lv = maxi(bond_lv, lv)
		return
	if lv <= bond_lv:
		return
	var old := bond_lv
	bond_lv = lv
	for l in range(old + 1, lv + 1):
		album["lv%d" % l] = _album_day()
	_save_settings()
	var ups: Array = BOND_UP_LOW if lv <= 3 else BOND_UP
	var b: Array = ups[_bag_idx("bond_up_low" if lv <= 3 else "bond_up", ups.size())]
	if old < LIKE_LV and lv >= LIKE_LV:
		b = ["那个……哈基米好像……喜欢上你了。嘿嘿，说出来了！", "shy"]
	var ul := _unlock_line(old, lv)
	_mood(5.0, "跟主人更亲近了")
	_note("你和主人的亲密度升到了 Lv.%d" % lv)
	if mile_line == "":
		mile_line = String(b[0]) + ul
		mile_act = String(b[1])
	else:
		mile_line += "……" + String(b[0]) + ul
	if ul != "":
		_note("你决定" + ul.trim_prefix("……还有，"))
	mile_hop = mile_hop or lv >= 3
	if selftest:
		print("%6.1f 秒    [亲密度升级] Lv.%d → %s" % [test_t, lv, mile_line])


func _bond_word_off() -> String:
	var tot := 0
	var ks: Array = []
	for k in US_WORDS:
		var c := int(life_stats.get(k, 0))
		tot += c
		if c >= 3:
			ks.append([c, k])
	if tot < 15:
		return ""
	ks.sort_custom(func(x, y): return int(x[0]) > int(y[0]))
	var w: Array = []
	for e in ks:
		var ph := String(US_WORDS[e[1]])
		if not ph in w and w.size() < 2:
			w.append(ph)
	var late := 0
	for d in bed_log:
		if int(bed_log[d]) >= BED_LATE:
			late += 1
	if late >= 3:
		w.append("一起熬夜")
	if company_n >= 180:
		w.append("一直陪着")
	return "、".join(PackedStringArray(w.slice(0, 3)))


func _diary_words_off() -> String:
	if bond_word_by == "brain":
		return ""
	var w := _bond_word_off()
	if w == "" or w == bond_word:
		return ""
	bond_word = w
	bond_dirty = true
	return "（本子角落写着——我们：%s）" % w


func _diary_words(us: String, me: String) -> String:
	var a: Array = []
	us = us.strip_edges().replace("\n", "").left(16)
	me = me.strip_edges().replace("\n", "").left(24)
	if us != "":
		bond_word_by = "brain"
		if us != bond_word:
			bond_word = us
			a.append("我们：" + us)
	if me != "" and me != self_word:
		self_word = me
		a.append("我：" + me)
	bond_dirty = bond_dirty or not a.is_empty()
	return ("（本子角落写着——%s）" % "　".join(PackedStringArray(a))) if not a.is_empty() else ""


func _days_together() -> int:
	if first_seen <= 0.0:
		first_seen = Time.get_unix_time_from_system()
	var bias := int(Time.get_time_zone_from_system()["bias"]) * 60
	var d0 := floori((first_seen + bias) / 86400.0)
	var d1 := floori((Time.get_unix_time_from_system() + bias) / 86400.0)
	return d1 - d0 + 1


func _days_line() -> String:
	var dd := _days_together()
	if not dd in DAY_MARKS:
		return ""
	if _lv_now() < COOL_LV:
		return "……今天是我来到这里的第 %d 天。" % dd if dd != 365 else "……今天是我来到这里整整一年的日子。"
	return "嘿嘿，这是哈基米来到主人身边的第 %d 天哦！" % dd if dd != 365 else "……今天是哈基米来到主人身边整整一年的日子！"


func _md(off := 0) -> String:
	var bias := int(Time.get_time_zone_from_system()["bias"]) * 60
	var d := Time.get_datetime_dict_from_unix_time(int(Time.get_unix_time_from_system() + test_shift) + bias + off * 86400)
	return "%d-%d" % [d["month"], d["day"]]


func _holiday(off := 0) -> Array:
	var md := _md(off)
	var shy := _lv_now() < COOL_LV
	var h: Array = BIRTHDAY if md == birthday else HOLIDAYS.get(md, [])
	var sh: Array = HOLIDAYS_SHY.get("birthday" if md == birthday else md, [])
	if shy and not h.is_empty() and sh.size() >= 2:
		h = h.duplicate()
		h[1] = sh[0]
		h[3] = sh[1]
		if sh.size() >= 3:
			h[2] = sh[2]
	return h


func _md_word(md: String) -> String:
	var p := md.split("-")
	if p.size() < 2:
		return md
	return "%s月%s日" % [p[0], p[1]]


func _clip(mode: int) -> void:
	var t := (test_clip if selftest else DisplayServer.clipboard_get()).strip_edges()
	if t == "":
		_say_here("……主人还没复制东西呢？先复制一段，再叫哈基米看～", "curious")
		if selftest:
			print("%6.1f 秒  [看复制的] 空的：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		return
	t = t.left(1200)
	clip_last = t
	_note("主人让你帮忙%s一段复制的文字" % ["总结", "翻译", "看看"][mode])
	var off := _clip_offline(t)
	if String(off[2]) == "" and brain.has_key() and state in ["idle", "talk", "look"]:
		var how: String = ["总结要点：先一句话说是什么，再说两三个要点，一共一百二十字以内",
			"翻译：中文就翻成英文，别的语言翻成中文，太长就只翻前面几句；开头说一句「翻好啦」之类，一共一百五十字以内",
			"说说哈基米的看法或感想（可以吐槽、较真，简短有条理，别编原文里没有的事），八十字以内"][mode]
		if brain.ask("clip", _ctx() + "\n（主人复制了一段文字让你帮忙看，下面「」里是原文：\n「%s」\n请你%s。用哈基米的口吻，分成两到五句、用句号隔开；action 填 none）" % [t, how]):
			_think_wait()
			if selftest:
				print("%6.1f 秒  [看复制的] 问大脑（%s）：%s" % [test_t, ["总结", "翻译", "看法"][mode], t])
			return
	_clip_say(off)
	if selftest:
		print("%6.1f 秒  [看复制的] 没接大脑「%s」→ %s（动画 %s）" % [test_t, t.replace("\n", "⏎"), bubble_label.text, sprite.animation])


func _clip_say(off: Array, pre := "") -> void:
	if String(off[2]) != "":
		pick_line = String(off[2])
	_say_here(pre + String(off[1]), String(off[0]))


func _clip_offline(t: String) -> Array:
	var x := t.replace("×", "*").replace("÷", "/").replace("（", "(").replace("）", ")").replace("　", " ").strip_edges()
	x = RegEx.create_from_string("[=＝？?\\s]+$").sub(x, "")
	if x.length() <= 60 and RegEx.create_from_string("^[\\d\\s.+\\-*/()]+$").search(x) != null and RegEx.create_from_string("\\d\\s*[+\\-*/]\\s*[\\d(]").search(x) != null and RegEx.create_from_string("^\\d+([-/.])\\d+\\1\\d+$").search(x) == null:
		var e := ""
		var last := 0
		for m in RegEx.create_from_string("\\d+(?:\\.\\d+)?").search_all(x):
			e += x.substr(last, m.get_start() - last) + (m.get_string() if "." in m.get_string() else m.get_string() + ".0")
			last = m.get_end()
		e += x.substr(last)
		var ex := Expression.new()
		if ex.parse(e) == OK:
			var r = ex.execute()
			if not ex.has_execute_failed() and typeof(r) == TYPE_FLOAT:
				var show := t.strip_edges().trim_suffix("=").trim_suffix("＝").strip_edges()
				if is_inf(r) or is_nan(r):
					return ["think", "嗯……让哈基米算算……", "……除以零？这个哈基米算不出来啦！主人别为难哈基米嘛～"]
				var rs := str(int(round(r))) if absf(r - round(r)) < 1e-9 and absf(r) < 1e15 else String.num(r, 6)
				return ["think", "嗯……让哈基米算算……", "算好啦！%s = %s" % [show, rs]]
	if RegEx.create_from_string("^(https?://|www\\.)\\S+$").search(t) != null:
		return ["curious", "是个网址呢……哈基米不会上网，主人自己点开看看吧～", ""]
	if RegEx.create_from_string("(^|\\n)\\s*(func |def |class |import |#include|public |var |let |const )|\\{[\\s\\S]*\\}|;\\s*\\n|=>").search(t) != null:
		return ["surprise", "哇，是代码！……哈基米看不懂，不过写代码的主人好帅！", ""]
	var latin := RegEx.create_from_string("[A-Za-z]").search_all(t).size()
	var cjk := RegEx.create_from_string("[\\x{4e00}-\\x{9fff}]").search_all(t).size()
	if latin >= 20 and cjk * 3 < latin:
		var w := RegEx.create_from_string("[A-Za-z]+").search_all(t).size()
		return ["dizzy", "是英文呢……%d 个单词，哈基米看得头都晕了……接上大脑就能帮主人翻译啦！" % w, ""]
	var n := t.length()
	if n <= 30:
		return ["nod", "「%s」……嗯嗯，哈基米看到啦！不过要说点什么，得先接上大脑才行～" % t.replace("\n", " "), ""]
	return ["read", "这段有 %d 个字%s……哈基米没接大脑，只会数字数……接上大脑就能帮主人总结、翻译啦！" % [n, "，好长！" if n > 300 else ""], ""]


func _parse_pick(text: String) -> Array:
	var t := text.strip_edges()
	if not _parse_remind(t).is_empty():
		return []
	if RegEx.create_from_string("[抛扔掷丢]个?硬币|正面还是反面").search(t) != null:
		return ["coin"]
	if RegEx.create_from_string("[掷扔摇丢]个?骰子").search(t) != null:
		return ["dice"]
	var m := RegEx.create_from_string("(?:帮我|你帮我|替我)(?:选|挑|决定)(?:一下|一个)?[：:，,\\s]*(.+)$").search(t)
	if m != null:
		var ops: Array = []
		for o in RegEx.create_from_string("[、/／，,\\s]|还是|或者|和").sub(m.get_string(1), "|", true).split("|", false):
			var c := _pick_clean(o)
			if c != "" and not c in ops:
				ops.append(c)
		if ops.size() >= 2 and ops.size() <= 6:
			return ops
	var pts := RegEx.create_from_string("[，,。！!；;]").sub(t, "|", true).split("|", false)
	var seg := String(pts[pts.size() - 1]) if not pts.is_empty() else t
	var m2 := RegEx.create_from_string("^(.{1,14}?)还是(.{1,14}?)[呢啊呀吧好嘛]*[？?～~。]*$").search(seg.strip_edges())
	if m2 == null or "你" in seg:
		return []
	var a := _pick_clean(m2.get_string(1))
	var b := _pick_clean(m2.get_string(2))
	if a == "" or b == "" or a == b:
		return []
	return [a, b]


func _pick_clean(o: String) -> String:
	var c := RegEx.create_from_string("^(?:那|嗯|我|该|要|应该|今天|晚上|中午|明天|是|到底|究竟)+").sub(o.strip_edges(), "")
	c = RegEx.create_from_string("[呢啊呀吧嘛好？?～~。！!]+$").sub(c, "")
	return c.strip_edges() if c.length() <= 12 else ""


func _pick(ops: Array) -> void:
	var k := String(ops[0])
	if k == "coin":
		pick_line = String(["是……%s！", "叮！……落下来啦，%s朝上！", "啪！……哈基米看看……是%s！"][randi() % 3]) % ["正面", "反面"][randi() % 2]
		_say_here(String(["好～哈基米抛啦！……叮——", "看好了哦！……叮——", "嘿咻——抛得好高！……", "硬币硬币，告诉主人答案吧～……叮——"][randi() % 4]), "think")
	elif k == "dice":
		pick_line = String(["是……%d 点！", "停啦！……%d 点！", "咕噜……咚！%d 点～"][randi() % 3]) % (randi() % 6 + 1)
		_say_here(String(["骰子骰子……咕噜咕噜……", "嘿！……咕噜咕噜……", "哈基米要掷啦～……咕噜咕噜……"][randi() % 3]), "think")
	else:
		var c := String(ops[randi() % ops.size()])
		pick_line = String(["就选「%s」吧！……哈基米的直觉很准的！", "嗯……「%s」！就这么定了～", "哈基米选「%s」！不许反悔哦～"][randi() % 3]) % c
		_say_here(String(["嗯……让哈基米想想……", "唔……%s……" % "还是".join(ops.slice(0, 3))][randi() % 2]), "think")
	_note("主人让你帮忙做决定（%s）" % ("抛硬币" if k == "coin" else ("掷骰子" if k == "dice" else "、".join(ops))))
	if selftest:
		print("%6.1f 秒  [帮主人做决定] %s → 想好了：%s" % [test_t, ops, pick_line])


func _skit(i := -1) -> bool:
	var ok: Array = []
	if skit_seen.size() >= SKITS.size() - 1:
		skit_seen.clear()
	for k in SKITS.size():
		var good := k != skit_last and not k in skit_seen
		for st in SKITS[k][2]:
			if not info["anims"].has(String(st[0])):
				good = false
		if good:
			ok.append(k)
	if i < 0:
		if ok.is_empty() and not skit_seen.is_empty():
			skit_seen.clear()
			return _skit()
		if ok.is_empty():
			return false
		i = int(ok[randi() % ok.size()])
	skit_last = i
	skit_seen.append(i)
	skit_at = clock
	skit_steps = SKITS[i][2].duplicate(true)
	if String(SKITS[i][0]) == "roar" and info["anims"].has("rawr"):
		for st in skit_steps:
			if String(st[0]) == "surprise":
				st[0] = "rawr"
	skit_t = 0.0
	_note("你演了一段小剧场：%s" % SKITS[i][1])
	if selftest:
		print("%6.1f 秒  [小剧场] %s（%d 步）" % [test_t, SKITS[i][1], skit_steps.size()])
	return true


func _mini_event(force := false) -> Array:
	if not force and (clock - mouse_moved_at > 300.0 or clock - mini_last < 900.0 or randf() > 0.12):
		return []
	var h := _hour()
	var left: Array = []
	for e in MINI_EVENTS:
		var k := String(e[0])
		if clock - float(mini_at.get(k, -1e9)) < 7200.0 or not info["anims"].has(String(e[1])):
			continue
		if k == "growl" and (h < 10 or h >= 23 or satiety >= 30.0):
			continue
		if k == "spark_old" and info["anims"].has("sneeze"):
			continue
		left.append(e)
	if left.is_empty():
		return []
	var e: Array = left[randi() % left.size()]
	mini_at[String(e[0])] = clock
	mini_last = clock
	var ls: Array = e[2]
	var line := String(ls[randi() % ls.size()])
	if String(e[0]) == "growl" and not crave_got:
		line += "……好想%s……" % _crave_word()
	_note(String(e[3]))
	return [String(e[1]), line]


func _away_add(k: String) -> void:
	if clock - mouse_moved_at > 600.0 and AWAY_WORDS.has(k) and not k in away_log and away_log.size() < 6:
		away_log.append(k)


func _away_word() -> String:
	var ks: Array = away_log.filter(func(k): return k != "sleep")
	if ks.size() > 2:
		ks = ks.slice(ks.size() - 2)
	var ws: Array = ks.map(func(k): return String(AWAY_WORDS[k]))
	if "sleep" in away_log:
		if ws.is_empty():
			return String(AWAY_WORDS["sleep"])
		return "、".join(ws) + "，还" + String(AWAY_WORDS["sleep"])
	return "、".join(ws)


func _master_feel_on(days: int) -> String:
	return String(master_feel[1]) if String(master_feel[0]) == (today_day if days == 0 else _day_str(days)) else ""


func _call_me_item() -> String:
	return "怎么称呼我…（现在：你）" if call_me == "" else "怎么称呼我：%s" % call_me


func _called(t: String) -> String:
	if call_me != "":
		return t.replace("主人", call_me)
	if not t.contains("主人"):
		return t
	if re_voc_tail == null:
		re_voc_tail = RegEx.create_from_string("[，,～]\\s*(?:主人)+(?=[～！!。？?…]|$)")
		re_voc_head = RegEx.create_from_string("(^|[。！!？?～…）\\s])(?:主人)+(?:[～，,！!、]+\\s*|(?=…))")
	t = re_voc_tail.sub(t, "", true)
	t = re_voc_head.sub(t, "$1", true)
	return t.replace("主人", "你")


const SOFT_RULES := [
	["([^\\s啦])啦\\1啦", "$1了$1了"],
	["([，,、])\\s*主人～+(?=[一-鿿（「])", "$1"],
	["主人～+(?=[一-鿿（「])", "主人，"],
	["^好[呀啊]?～+", "好的。"],
	["(耶|哇|冲呀)～+", "$1！"],
	["[，,]\\s*诶?(?:嘿嘿+|(?<!笑)嘻嘻+)[～。！…]*", "。"],
	["诶?(?:嘿嘿+|(?<!笑)嘻嘻+)[～，,。！…]*\\s*", ""],
	["([吗么])～+(?!」)", "$1？"],
	["(什么|干嘛|怎么)啦(?=[？?])", "$1了"],
	["(什么|干嘛|怎么)啦[～！。]+(?!」)", "$1。"],
	["([了的])啦(?=[～！。，,？?…]|$)", "$1"],
	["咯～+(?!」)", "了。"],
	["(?<!啦)啦[～！。]+(?![♪」])", "了。"],
	["(?<!啦)啦(?=[，,？?…：])", "了"],
	["[哦哟][～！。]+(?![♪」])", "。"],
	["[哦哟]$", "。"],
	["(?<!啦)啦$", "了。"],
	["哦(?=[，,])", ""],
	["呀～+(?![♪」])", "。"],
	["嘛～+(?!」)", "。"],
	["呢～+(?!」)", "呢。"],
	["吧～+(?!」)", "吧。"],
	["～+(?=[！？?。，,…）♪])", ""],
	["(?<![啊嗷哼])～+(?!」)", "。"],
	["！！+", "！"],
	["，。", "。"],
	["。。+", "。"],
	["^[。，,]+", ""],
	["([？?！…：（])。", "$1"],
]


func _keep(line: String) -> String:
	if line.length() >= 2:
		keep_said.append(line)
		if keep_said.size() > 8:
			keep_said.pop_front()
	return line


func _soft(t: String) -> String:
	if soft_rx.is_empty():
		for r in SOFT_RULES:
			soft_rx.append([RegEx.create_from_string(String(r[0])), String(r[1])])
	for r in soft_rx:
		t = (r[0] as RegEx).sub(t, String(r[1]), true)
	return t


func _voice(t: String) -> String:
	var kept := false
	for k in keep_said:
		if t == String(k) or (String(k).length() >= 4 and t.contains(String(k))):
			kept = true
			break
	if t.contains("哈基米") and not (t.contains("我是哈基米") or t.contains("就是哈基米，") or t.contains("叫哈基米")):
		if re_self == null:
			re_self = RegEx.create_from_string("(?<![小「])(?<!我叫|就叫|字叫|是叫)哈基米(?!大人|牌|」|这个名字)")
		t = re_self.sub(t, "我", true)
	return t if kept or not SOFT_TONE else _soft(t)


func _parse_call_me(text: String) -> String:
	var t := text.strip_edges()
	var m := RegEx.create_from_string("^(?:那|嗯|好|哈基米)?[，,\\s]*(?:你)?(?:以后|今后|之后|从今天起|从现在起|从今以后)?[，,\\s]*(?:你)?(?:就)?(?:叫|喊|称呼)我(?:为|做|作)?[「“\"']?([^「」“”\"'，,。！!？?～~\\s]{1,8}?)[」”\"']?(?:吧|就好了?|就行了?|就可以了?|好了|好不好|好吗|行吗|可以吗|啦|哦|呀|嘛)?[～~!！。…]*$").search(t)
	if m == null:
		return ""
	var nm := m.get_string(1)
	if RegEx.create_from_string("\\d|[零一二两三四五六七八九十半]|点|分|时|起床|醒|一声|一下|吃|去|来|回|上班|下班|睡|别|不|什么|啥|谁|名字").search(nm) != null:
		return ""
	if not _parse_remind(text).is_empty():
		return ""
	return nm


func _parse_teach(text: String) -> String:
	var t := text.strip_edges()
	var m := RegEx.create_from_string("^(?:那|嗯|好|哈基米)?[，,\\s]*(?:我)?(?:来)?(?:教你|教教你|跟我学|你学我)(?:(?:说|讲|念)(?:一句|句|一下)?(?:话)?[：:，,\\s]*|(?:一句|句)(?:话)?[：:，,\\s]*|[：:，,\\s]+|(?=[「“\"']))[「“\"']?(.{1,24}?)[」”\"']?[～~!！。…]*$").search(t)
	if m == null:
		return ""
	var w := m.get_string(1).strip_edges()
	if w.length() < 2 or w in ["话", "说话", "句话", "一句话", "东西"] or w.ends_with("？") or w.ends_with("?") or "「" in w or "」" in w:
		return ""
	if RegEx.create_from_string("^(?:话|说话)(?:吧|好不好|好吗|啦|嘛)?$").search(w) != null:
		return ""
	if not _parse_remind(text).is_empty():
		return ""
	return w


func _birthday_item() -> String:
	return "我的生日…" if birthday == "" else "我的生日：%s" % _md_word(birthday)


func _parse_birthday(text: String) -> String:
	if not "生日" in text or "你的生日" in text or "你生日" in text or "哈基米的生日" in text:
		return ""
	var re := RegEx.new()
	re.compile("(\\d{1,2})\\s*(?:月|/|-|\\.)\\s*(\\d{1,2})")
	var m := re.search(text)
	if m == null:
		return ""
	var mo := int(m.get_string(1))
	var d := int(m.get_string(2))
	if mo < 1 or mo > 12 or d < 1 or d > [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][mo - 1]:
		return ""
	return "%d-%d" % [mo, d]


func _holiday_soon() -> Array:
	for k in range(1, 8):
		var h := _holiday(k)
		if not h.is_empty():
			return [k, h[0]]
	return []


func _holiday_note() -> String:
	var hd := _holiday()
	if not hd.is_empty():
		return "今天是%s" % hd[0]
	var hs := _holiday_soon()
	if hs.is_empty():
		return ""
	return ("明天就是%s" % hs[1]) if int(hs[0]) == 1 else ("再过 %d 天就是%s" % [hs[0], hs[1]])


func _recall_backfill() -> void:
	for k in QUIZ_RECALL:
		if not quiz_done.has(k) or quiz_ans.has(k):
			continue
		for o in QUIZ[k][2]:
			if String(o[3]) != "" and brain.memory.any(func(m): return String(m["s"]) == String(o[3])):
				quiz_ans[k] = String(o[0])
				break


func _recall_line(h: int, wd: int, mo: int) -> Array:
	var ok: Array = []
	for k in quiz_ans:
		var opts: Dictionary = QUIZ_RECALL.get(String(k), {})
		for r in opts.get(String(quiz_ans[k]), []):
			var cond := String(r[2])
			var fit := true
			match cond:
				"morning": fit = h >= 6 and h < 11
				"afternoon": fit = h >= 14 and h < 18
				"night": fit = h >= 21 or h < 4
				"weekend": fit = wd in [5, 6, 0]
				"summer": fit = mo in [6, 7, 8]
				"notsummer": fit = not mo in [6, 7, 8]
				"winter": fit = mo in [12, 1, 2]
				"notwinter": fit = not mo in [12, 1, 2]
				"springfall": fit = mo in [3, 4, 5, 9, 10, 11]
				"notspringfall": fit = not mo in [3, 4, 5, 9, 10, 11]
			if fit:
				ok.append([String(r[0]), String(r[1])])
	if ok.is_empty():
		return []
	return ok[randi() % ok.size()]


func _chat_scene_shy(h: int, mo: int, wd: int) -> Array:
	var a: Array = []
	if h >= 6 and h < 10:
		a += [["早饭吃过了吗？……早上请好好吃。", ""], ["这个时间就开始了……很勤奋。", ""], ["早上喝杯温水比较好。", ""],
			["今天有什么安排吗？……只是问问。", ""], ["……还有点困。失礼了。", ""]]
	elif h >= 10 and h < 11:
		a += [["上午头脑最清楚。请加油。", ""], ["快到中午了。", ""], ["上午的光……很舒服。", "happy"]]
	elif h >= 11 and h < 14:
		a += [["到饭点了。吃过了吗？", ""], ["午饭请好好吃，不能只吃零食。", ""], ["饭后别马上趴着。", ""], ["需要午休的话……我可以帮你看着时间。", ""]]
	elif h >= 14 and h < 18:
		a += [["下午容易犯困……要不要喝点茶。", ""], ["坐久了腰会酸。请起来活动一下。", ""], ["眼睛累的话，看看远处。", ""],
			["下午也请加油。", ""], ["……今天的阳光不错。", "happy"]]
	elif h >= 18 and h < 23:
		a += [["晚上了。今天过得怎么样？", ""], ["晚饭吃过了吗？", ""], ["今天辛苦了。", ""], ["晚上请别吃太多零食……我看着呢。", ""], ["忙完就早点休息吧。", ""]]
	else:
		a += [["这么晚了……还不睡吗？", "sad"], ["夜里很安静。", ""], ["熬夜对身体不好。", "sad"], ["……猫在夜里也看得清。所以我知道你在熬夜。", "smug"]]
	if mo in [12, 1, 2]:
		a += [["今天很冷。请多穿一点。", ""], ["喝点热的吧。", ""], ["冷的话……尾巴可以借你围一下。只是说说～", "shy"], ["冬天……尾巴尖会有点凉。", ""]]
	elif mo in [3, 4, 5]:
		a += [["春天了……有点想出去走走。", ""], ["春天容易犯困……失礼了。", ""], ["出门请带件外套。", ""], ["花开了吗？……我想去看看。", "happy"]]
	elif mo in [6, 7, 8]:
		a += [["很热……要不要喝点冰的。", ""], ["夏天请多喝水。", ""], ["出门记得防晒。", ""], ["……猫也怕热的。毛好多……", ""]]
	else:
		a += [["秋天的风很舒服。", "happy"], ["天凉了，别着凉。", ""], ["叶子开始黄了吧。", ""], ["……秋天有点想吃烤红薯。", "shy"]]
	if wd == 1 and h < 14:
		a += [["周一。新的一周，请多指教。", ""], ["周一的早上……辛苦了。", ""]]
	elif wd == 3:
		a.append(["一周过了一半。再坚持一下。", ""])
	elif wd == 5:
		a += [["明天就是周末了。", "happy"], ["周五。这一周辛苦了。", ""], ["周末有什么打算吗？……只是问问。", ""]]
	elif wd == 6 or (wd == 0 and h < 18):
		a += [["周末请好好休息。", ""], ["周末还在电脑前……很努力。也请出去晒晒太阳。", ""]]
	elif wd == 0:
		a.append(["明天又要上班了……今晚请早点睡。", ""])
	return a


func _chat_line() -> Array:
	var t := Time.get_datetime_dict_from_system()
	var h := _hour()
	var a: Array = []
	if h >= 6 and h < 10:
		a += [["早饭吃了吗？早上要吃早饭哦～", ""], ["早起的主人最棒了！", "happy"], ["早上好～今天也要元气满满哦！", "happy"],
			["唔……哈基米还有点困……主人醒透了吗？", ""], ["早上喝杯温水，身体会舒服很多哦～", ""], ["今天打算做什么呀？哈基米帮主人记着～", ""]]
	elif h >= 10 and h < 11:
		a += [["上午脑子最清楚了～主人加油！", "happy"], ["快到中午了……中午想吃什么呀？", ""], ["上午的阳光最舒服了～", "happy"]]
	elif h >= 11 and h < 14:
		a += [["到饭点啦，主人吃饭了吗？", ""], ["中午要好好吃饭哦，不许只吃零食！", "smug"], ["吃完饭别马上趴着哦，小心胃～", ""],
			["要不要午休一会儿？哈基米帮主人看着时间～", ""], ["今天中午吃的什么呀？哈基米好奇～", ""]]
	elif h >= 14 and h < 18:
		a += [["下午容易犯困……要不要喝杯茶？", ""], ["下午也一起加油吧～", "happy"], ["下午坐久了腰会酸的……起来伸个懒腰吧～", ""],
			["下午茶时间！……哈基米也想吃小蛋糕。", "excited"], ["眼睛累不累？看看远处歇一下吧～", ""], ["今天的阳光好好呀……", "happy"]]
	elif h >= 18 and h < 23:
		a += [["晚上啦～今天过得怎么样？", ""], ["晚饭吃了什么呀？", ""], ["今天辛苦啦，主人～", "happy"],
			["晚上别吃太多零食哦……哈基米看着呢。", "smug"], ["洗完澡就早点休息吧～", ""], ["晚上的时间是主人自己的～好好放松！", "happy"]]
	else:
		a += [["这么晚了……主人还不睡吗？", "sad"], ["夜里好安静呀……", ""], ["熬夜对身体不好哦……", "sad"],
			["哈基米陪主人再待一小会儿……就一小会儿哦。", "shy"], ["星星都睡了，主人也该睡啦～", ""],
			["猫的眼睛夜里也看得清哦……所以哈基米看得到主人在熬夜～", "smug"]]
	var mo := int(t["month"])
	if mo in [12, 1, 2]:
		a += [["今天好冷……主人要多穿点哦。", ""], ["冬天最适合缩在被窝里了～", "happy"], ["手冷不冷？哈基米的爪爪可是暖乎乎的哦～", "shy"],
			["喝点热的暖暖身子吧～", ""], ["冬天的被窝……是世界上最难离开的地方。", ""],
			["冷的话……尾巴借主人暖手？就、就一小会儿。", "shy"], ["冬天最想团成一个球睡觉了……喵。", "happy"]]
	elif mo in [3, 4, 5]:
		a += [["春天来了～好想出去走走！", "excited"], ["春天容易犯困呢……嗯……", ""], ["花开了吗？好想去看花～", "happy"],
			["春天的风软软的～主人出门记得带件外套哦。", ""], ["哈基米想在窗边种一盆花……主人觉得种什么好？", "happy"],
			["春天的风一吹……耳朵痒痒的，好想去草地上打滚～", "happy"]]
	elif mo in [6, 7, 8]:
		a += [["好热……主人要不要来杯冰的？", ""], ["夏天要多喝水哦！", ""], ["今天也好晒……出门记得防晒哦。", ""], ["要是有冰西瓜就好了～", "happy"],
			["好热……猫也是会怕热的……想趴在凉凉的地板上～", ""]]
	else:
		a += [["秋天的风好舒服～", "happy"], ["天气凉了，主人别着凉哦。", ""], ["秋天……好想吃烤红薯～", "happy"],
			["秋天天高高的……主人有没有抬头看看天？", ""], ["叶子开始变黄了吧？……哈基米好想去踩落叶～", "happy"],
			["秋天的落叶踩起来咔嚓咔嚓的……哈基米想去扑落叶！", "excited"]]
	var wd := int(t["weekday"])
	if wd == 1 and h < 14:
		a += [["周一啦……主人打起精神来！哈基米陪你～", "happy"], ["新的一周开始啦～这周也一起加油吧！", "happy"], ["周一的早上……是不是有点不想动？哈基米懂的～", ""]]
	elif wd == 3:
		a.append(["一周过一半啦～再坚持一下！", "happy"])
	elif wd == 5:
		a += [["明天就是周末啦～嘿嘿。", "happy"], ["周五！主人这周辛苦啦～", "happy"], ["周末有什么打算吗？哈基米好奇～", ""]]
	elif wd == 6 or (wd == 0 and h < 18):
		a += [["周末也要好好休息哦～", ""], ["周末还在电脑前……主人好努力，也别忘了出去晒晒太阳～", ""], ["周末的时间过得好快呀……", ""]]
	elif wd == 0:
		a += [["明天又要上班了……主人今晚早点睡哦。", ""], ["周日晚上……哈基米陪主人把这个周末好好收个尾～", "happy"]]
	var shy := _lv_now() < COOL_LV
	if shy:
		a = _chat_scene_shy(h, mo, wd)
	if focus_n > 0:
		a.append(["今天已经专心了 %d 轮了……很努力。" % focus_n, ""] if shy else ["今天已经专心了 %d 轮了，主人好努力！" % focus_n, "happy"])
	if _fortune_today():
		a.append(["今天是%s哦～记得宜%s！" % [fortune[1], fortune[2]], "wink"])
	if int(day_stats.get("feed", 0)) == 0 and h >= 15 and h < 23:
		a.append(["……肚子有点饿了。（偷偷看主人）", "shy"])
	if h >= 9 and h < 23 and not wish_done:
		var w: Array = WISHES[_wish()]
		var wl := _wish_left()
		a.append([String(w[3]) + ("（还差 %d 次～）" % wl if int(w[2]) > 1 and wl < int(w[2]) else ""), "shy"])
	if not presents.is_empty():
		var pk: String = presents.keys()[randi() % presents.size()]
		for pr in PRESENTS:
			if String(pr[0]) == pk:
				a.append([String(pr[4]), "happy"])
	if _crave() >= 0 and not crave_got and h >= 10 and h < 23:
		a.append(["……今天好想%s啊。（偷偷看主人）" % _crave_word(), "shy"])
	if int(day_stats.get("pat", 0)) == 0 and today_t > 3600.0 and not shy:
		a.append(["今天……还没被摸过头呢。", "sad"])
	var dd := _days_together()
	if dd >= 2:
		a.append(["来这里第 %d 天了……时间过得真快。" % dd, ""] if shy else ["跟主人在一起第 %d 天了呢～" % dd, "happy"])
	if sick.size() == 2 and String(sick[0]) == _day_str(0):
		if shy:
			a += [["%s好点了吗？……请多休息。" % sick[1], "sad"], ["……请多喝热水。我在这儿看着。", ""]]
		else:
			a += [["主人%s好点了吗？……要多休息哦。" % sick[1], "sad"], ["哈基米给主人泡了热茶～慢慢喝，暖暖身子！", "happy"]]
	if not taught.is_empty():
		var tw: String = taught[randi() % taught.size()]
		var tp: Array = ["（小声练习）{w}……{w}……", "{w}……这样说对吗？"] if shy else ["{w}！……嘿嘿，这是主人教哈基米的～", "（小声练习）{w}……{w}……嗯！", "{w}！……哈基米说得对不对？"]
		a.append([String(tp[randi() % tp.size()]).replace("{w}", tw), "" if shy else "happy"])
	var hd := _holiday()
	if not hd.is_empty():
		a += [[String(hd[3]), String(hd[4])], [String(hd[3]), String(hd[4])]]
	else:
		var hs := _holiday_soon()
		if not hs.is_empty():
			if shy:
				a.append([("明天就是%s了。" % hs[1]) if int(hs[0]) == 1 else ("还有 %d 天就是%s了……你有什么打算吗？" % [hs[0], hs[1]]), ""])
			else:
				a.append([("明天就是%s了～好期待！" % hs[1]) if int(hs[0]) == 1 else ("还有 %d 天就是%s了～主人有什么打算吗？" % [hs[0], hs[1]]), "excited"])
	for c in countdowns:
		var left := int(c[1]) - _today_dn()
		if left == 0 and shy:
			a += [["今天就是「%s」。请加油……我在这儿。" % c[0], ""], ["「%s」……你没问题的。" % c[0], ""]]
		elif left == 0:
			a += [["今天就是「%s」！主人加油哦，哈基米在这儿等你～" % c[0], "excited"], ["「%s」……主人一定没问题的！" % c[0], "happy"]]
		elif left == 1:
			a.append(["明天就是「%s」了……准备好了吗？" % c[0], ""] if shy else ["明天就是「%s」了……主人准备好了吗？" % c[0], ""])
		elif left <= 30:
			a.append(["离「%s」还有 %d 天。准备得怎么样了？" % [c[0], left], ""] if shy else ["离「%s」还有 %d 天～主人准备得怎么样啦？" % [c[0], left], ""])
	var rl := _recall_line(h, wd, mo)
	if not rl.is_empty() and clock - recall_at > 3600.0 and randf() < 0.2 and clock - float(ctx_said.get(String(rl[0]), -1e9)) > 5400.0:
		recall_at = clock
		ctx_said[String(rl[0])] = clock
		return rl
	var tl := mini(bond_lv, BOND_TALK.size())
	for lv in range(maxi(tl - 1, 2), tl + 1):
		a += BOND_TALK[lv - 1]
	a = a.filter(func(x): return clock - float(ctx_said.get(String(x[0]), -1e9)) > 10800.0)
	if randf() < 0.5 and not a.is_empty():
		var pick: Array = a[randi() % a.size()]
		ctx_said[String(pick[0])] = clock
		return pick
	return [brain_line("chat"), "happy" if randf() < 0.35 else ""]


func _pat_word() -> String:
	if bond_lv >= 3 and randf() < 0.4:
		var bp: Array = BOND_PAT[clampi(bond_lv, 3, 6) - 3]
		return String(bp[randi() % bp.size()])
	return brain_line("pat")


func _hour() -> int:
	return test_hour if test_hour >= 0 else int(Time.get_datetime_dict_from_system()["hour"])


func _stats_total() -> int:
	var n := 0
	for k in ["pat", "feed", "chat", "coax", "hide", "rps", "riddle", "focus", "todo", "water", "story", "gift", "hold", "tickle", "throw", "present"]:
		n += int(day_stats.get(k, 0))
	return n


func _stats_note() -> String:
	var a: Array = []
	for k in ["pat", "feed", "chat", "coax", "hide", "rps", "riddle", "focus", "todo", "water", "story", "gift", "hold", "tickle", "throw", "present", "angry"]:
		var n := int(day_stats.get(k, 0))
		if n > 0:
			a.append(String(STAT_WORDS[k]) % n)
	return "、".join(a)


func _diary_line(day := "", ai := false) -> String:
	var t := Time.get_datetime_dict_from_system()
	var md := "%d-%d" % [t["month"], t["day"]]
	if day != "":
		md = day.substr(day.find("-") + 1)
	var head := "%s　" % _md_word(md)
	var hol := String(BIRTHDAY[0]) if md == birthday else (String(HOLIDAYS[md][0]) if HOLIDAYS.has(md) else "")
	if hol != "":
		head += "%s。" % hol
	var a: Array = []
	var st := day_stats
	if wish_done and wish_day == (day if day != "" else today_day):
		a.append("的小愿望（%s）实现了" % WISHES[wish_i][4])
	if int(st.get("pat", 0)) > 0:
		a.append("主人摸了我 %d 次头" % int(st["pat"]) + ("，摸得我都睡着了" if int(st.get("pat_sleep", 0)) > 0 else ""))
	if int(st.get("feed", 0)) > 0:
		a.append("喂我吃了 %d 次点心" % int(st["feed"]))
	if int(st.get("coax", 0)) > 0:
		a.append("找我撒了 %d 次娇" % int(st["coax"]))
	if int(st.get("todo", 0)) > 0:
		a.append("主人做完了 %d 件待办，好厉害" % int(st["todo"]))
	if int(st.get("water", 0)) >= 8:
		a.append("主人喝够了 8 杯水")
	if int(st.get("hide", 0)) > 0:
		a.append("陪我玩了捉迷藏" + ("，还找到了我" if int(st.get("found", 0)) > 0 else ""))
	if int(st.get("story", 0)) > 0:
		a.append("听我讲了 %d 个故事" % int(st["story"]))
	if int(st.get("present", 0)) > 0:
		a.append("送了我 %d 件礼物，我都好好收着" % int(st["present"]))
	if fortune.size() == 5 and String(fortune[0]) == (day if day != "" else _day_str(0)):
		a.append("我帮主人抽到了%s" % fortune[1])
	if int(st.get("focus", 0)) > 0:
		a.append("陪我专心了 %d 轮" % int(st["focus"]))
	if int(st.get("rps", 0)) > 0:
		a.append("跟我猜了 %d 次拳" % int(st["rps"]))
	if int(st.get("riddle", 0)) > 0:
		a.append("猜了我 %d 个谜语" % int(st["riddle"]))
	if int(st.get("chat", 0)) > 0:
		a.append("跟我聊了 %d 句" % int(st["chat"]))
	if int(st.get("gift", 0)) > 0:
		a.append("送了我 %d 个文件" % int(st["gift"]))
	if int(st.get("hold", 0)) > 0:
		a.append("牵了我的手")
	var gd := String(good_log.get(day if day != "" else _day_str(0), ""))
	if ai and good_off.has(day if day != "" else _day_str(0)):
		gd = ""
	var dh := absi(hash(md))
	if a.is_empty():
		if gd != "":
			return head + "主人跟哈基米说了今天的一件好事：「%s」。嘿嘿，明天也要有好事哦！" % gd
		return head + String(["今天主人好像很忙……我就安安静静地陪着～明天也要加油哦。", "今天主人一直在忙……哈基米没敢打扰，在旁边守着～",
			"今天安安静静的……不过主人在，哈基米就很安心。"][dh % 3])
	var k0 := 1 if a.size() > 0 and String(a[0]).begins_with("的小愿望") else 0
	var rest: Array = a.slice(k0)
	if rest.size() > 1:
		var r := dh % rest.size()
		rest = rest.slice(r) + rest.slice(0, r)
	rest = rest.map(func(x): return String(x).trim_prefix("主人"))
	if not rest.is_empty() and not String(rest[0]).begins_with("我"):
		rest[0] = "主人" + String(rest[0])
	a = a.slice(0, k0) + rest
	var body := "今天" + "，".join(a.slice(0, 3)) + "。"
	if int(st.get("throw", 0)) > 0:
		body += String(["还被甩出去玩了一下，落地满分～", "还飞出去了一趟……稳稳落地！好玩。"][dh % 2])
	if gd != "":
		body += "主人说今天的好事是「%s」，哈基米也记下来了。" % gd
	var spx: Array = spend_log.get(day if day != "" else _day_str(0), [])
	if not spx.is_empty():
		body += "小账本上记了 %d 笔，一共 %s 元。" % [spx.size(), _money(_spend_day(day if day != "" else _day_str(0)))]
	var ends: Array = ["嘿嘿，今天好开心！", "今天也是很棒的一天～", "嘿嘿，明天也想跟主人这样过！"]
	if mood < 45.0:
		ends = ["……明天要多陪陪我哦。", "……今天有点寂寞。明天会好的吧？", "……主人明天会多理理哈基米吗？"]
	elif mood < 75.0:
		ends = ["明天也要一起哦～", "平平常常的一天，也很好～", "明天也请多关照，主人！"]
	return head + body + String(ends[(dh / 3) % ends.size()])


func _memories_facts() -> Array:
	var a: Array = []
	for k in LIFE_WORDS:
		var n := int(life_stats.get(k, 0))
		if n > 0:
			a.append([n, String(LIFE_WORDS[k]) % n])
	a.sort_custom(func(x, y): return int(x[0]) > int(y[0]))
	return a.slice(0, 4).map(func(x): return x[1])


func _memories() -> void:
	var dd := _days_together()
	var f := _memories_facts()
	_note("主人想听你们一起的回忆")
	if brain.has_key() and state in ["idle", "talk", "look"]:
		_chat_now("我们的回忆", "（主人想听你们一起的回忆：你来到主人身边第 %d 天%s。用你的口吻说两三句（淡淡的，但听得出你在意），可以比平时长一点，六十字以内）" % [
			dd, (("，一共" + "、".join(f)) if not f.is_empty() else "") + "，亲密度 Lv.%d" % bond_lv + (("，你在日记里写过「我们」：" + bond_word) if bond_word != "" else "")])
		return
	var line: String
	if f.is_empty():
		line = "我们在一起第 %d 天啦～回忆才刚刚开始呢，以后要一起攒好多好多哦！" % dd
	else:
		line = "我们在一起第 %d 天啦～主人一共%s……嘿嘿，哈基米都记着呢！" % [dd, "，".join(f)]
	if company_n >= 6:
		line += "一起待了%s，" % _fmt_mins(company_n * 10)
	line += "亲密度 Lv.%d 啦～" % bond_lv
	if bond_word != "":
		line += "小本子上写着：我们——%s。" % bond_word
	_say_now(line, "love" if info["anims"].has("love") else "memo")
	bubble_left = maxf(bubble_left, line.length() * 0.28)
	if selftest:
		print("%6.1f 秒  [我们的回忆] %s（动画 %s）" % [test_t, line, sprite.animation])


func _day_num(day: String) -> int:
	var p := day.split("-")
	return int(p[0]) * 10000 + int(p[1]) * 100 + int(p[2]) if p.size() == 3 else 0


func _day_label(day: String) -> String:
	var p := day.split("-")
	var w := "%s月%s日" % [p[1], p[2]] if p.size() == 3 else day
	return ("昨天（%s）" % w) if day == _day_str(-1) else w


func _fill_diary_menu() -> void:
	diary_menu.clear()
	diary_menu.add_item("今天的日记", 31)
	diary_menu.add_item("这一周", 224)
	diary_menu.add_item("记一件今天的好事…", 236)
	diary_menu.add_item("现在写日记", 292)
	diary_menu.add_item("我们的回忆", 89)
	diary_menu.add_item("写给你的信" + ("（Lv.%d 解锁）" % LETTER_LV if _lv_now() < LETTER_LV else ""), 253)
	diary_menu.add_item("翻开日记本（全部）", 254)
	var days := diary_log.keys().filter(func(d): return d != today_day)
	days.sort_custom(func(a, b): return _day_num(a) > _day_num(b))
	diary_days = days.slice(0, 3)
	if not diary_days.is_empty():
		diary_menu.add_separator("前几天的（点了念给你听）")
		for i in diary_days.size():
			var dl := String(diary_days[i])
			diary_menu.add_item(_day_label(dl) + ("（Lv.%d 解锁）" % _page_lock(dl) if _page_locked(dl) else ""), 90 + i)
	_fill_memory_items()


func _diary_keep(day: String, line: String) -> void:
	diary_log[day] = line
	if not diary_by.has(day):
		diary_by[day] = "auto"
	_save_diary()
	_save_settings()
	if selftest:
		print("%6.1f 秒  [日记存起来] %s（%s）：%s" % [test_t, day, diary_by[day], line])


func _diary_tail(n: int) -> Dictionary:
	var keys: Array = diary_log.keys()
	keys.sort_custom(func(a, b): return _day_num(a) > _day_num(b))
	var d := {}
	for k in keys.slice(0, n):
		d[k] = diary_log[k]
	return d


func _load_diary() -> void:
	if selftest and not test_journal:
		return
	if not FileAccess.file_exists(diary_file):
		if not diary_log.is_empty():
			for d in diary_log:
				if not diary_by.has(d):
					diary_by[d] = "old"
			_save_diary()
		return
	var j = JSON.parse_string(FileAccess.get_file_as_string(diary_file))
	if typeof(j) != TYPE_DICTIONARY:
		return
	recap = String(j.get("recap", "")) if typeof(j.get("recap")) == TYPE_STRING else ""
	recap_to = int(j.get("recap_to", 0)) if typeof(j.get("recap_to")) in [TYPE_INT, TYPE_FLOAT] else 0
	pool = []
	var pl = j.get("pool", [])
	if typeof(pl) == TYPE_ARRAY:
		for u in pl:
			if typeof(u) == TYPE_DICTIONARY and typeof(u.get("s")) == TYPE_STRING and String(u["s"]).strip_edges() != "":
				pool.append({"from": String(u.get("from", "")), "to": String(u.get("to", "")), "n": int(u.get("n", 0)), "s": String(u["s"])})
	pool_to = int(j.get("pool_to", 0)) if typeof(j.get("pool_to")) in [TYPE_INT, TYPE_FLOAT] else 0
	var days = j.get("days", {})
	if typeof(days) != TYPE_DICTIONARY:
		return
	for d in days:
		var e = days[d]
		if typeof(e) == TYPE_DICTIONARY and typeof(e.get("s")) == TYPE_STRING and String(d).count("-") == 2 and String(e["s"]).strip_edges() != "":
			diary_log[String(d)] = String(e["s"])
			diary_by[String(d)] = String(e.get("by", "auto"))
			if typeof(e.get("lock")) in [TYPE_INT, TYPE_FLOAT]:
				diary_lock[String(d)] = int(e["lock"])
	var mig := false
	for d in diary_log:
		if String(diary_by.get(d, "")) == "brain" and not diary_lock.has(d):
			diary_lock[d] = _lv_now() + 1
			mig = true
	if recap != "" and pool.is_empty():
		var old: Array = diary_log.keys().filter(func(d): return _day_num(d) <= recap_to)
		old.sort_custom(func(x, y): return _day_num(x) < _day_num(y))
		pool = [{"from": String(old[0]) if not old.is_empty() else "", "to": String(old[-1]) if not old.is_empty() else "", "n": old.size(), "s": recap}]
		pool_to = recap_to
		mig = true
	recap = ""
	if mig:
		_save_diary()


func _save_diary() -> void:
	if selftest and not test_journal:
		return
	var days := {}
	for d in diary_log:
		days[d] = {"s": String(diary_log[d]), "by": String(diary_by.get(d, "auto"))}
		if diary_lock.has(d):
			days[d]["lock"] = int(diary_lock[d])
	var tmp := diary_file + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"pool": pool, "pool_to": pool_to, "days": days}, "\t"))
	f.close()
	DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(diary_file))
	var keys: Array = diary_log.keys()
	keys.sort_custom(func(a, b): return _day_num(a) > _day_num(b))
	var t := "哈基米的日记本\r\n（哈基米自己写的，都存在这台电脑上。这一份是给你翻的：改它没用，她下次写的时候会重新抄一份。）\r\n"
	var unit_at := {}
	for u in pool:
		unit_at[String(u["to"])] = u
	for d in keys:
		if unit_at.has(String(d)):
			var u: Dictionary = unit_at[String(d)]
			t += "\r\n—— 小结：%s（%d 篇，哈基米自己整理进记忆池的）——\r\n%s\r\n" % [_span_word(String(u["from"]), String(u["to"])), int(u["n"]),
				String(u["s"]) if _lv_now() >= RECAP_LV else "（小结也是秘密：亲密度 Lv.%d 再给你看）" % RECAP_LV]
			unit_at.erase(String(d))
		var p := String(d).split("-")
		var body := String(diary_log[d])
		if _page_locked(String(d)):
			body = "（这一页哈基米用手捂着……亲密度 Lv.%d 再来看）" % _page_lock(String(d))
		t += "\r\n%s年%s月%s日%s\r\n%s\r\n" % [p[0], p[1], p[2], "（程序帮忙记的）" if String(diary_by.get(d, "auto")) == "auto" else "", body]
	for k in unit_at:
		var u: Dictionary = unit_at[k]
		t += "\r\n—— 小结：更早的事（哈基米自己整理进记忆池的）——\r\n%s\r\n" % (String(u["s"]) if _lv_now() >= RECAP_LV else "（小结也是秘密：亲密度 Lv.%d 再给你看）" % RECAP_LV)
	var g := FileAccess.open(diary_txt, FileAccess.WRITE)
	if g != null:
		g.store_string(t)
		g.close()


func _diary_open() -> void:
	if diary_log.is_empty():
		_say_now("日记本还是空的呢……今晚哈基米就开始写！", "shy")
		return
	_save_diary()
	if not selftest:
		OS.shell_open(ProjectSettings.globalize_path(diary_txt))
	_note("主人翻开了你的日记本，从头看")
	var shut := diary_log.keys().filter(func(d): return _page_locked(String(d))).size()
	for d in diary_log:
		if not _page_locked(String(d)):
			_diary_seen(String(d))
	_say_now("诶、诶！？主人要从头看吗……好、好害羞……" + ("有几页捂着的不许偷看！" if shut > 0 else ""), "shy")
	if selftest:
		print("%6.1f 秒  [翻开日记本] %d 篇%s（动画 %s）" % [test_t, diary_log.size(), "，记忆池 %d 条" % pool.size() if not pool.is_empty() else "", sprite.animation])


func _read_pages(text: String) -> Array:
	text = text.strip_edges().replace("\n", "")
	if text.length() <= 70:
		return [text]
	var pages: Array = []
	var cur := ""
	var sent := ""
	for i in text.length():
		var ch: String = text[i]
		sent += ch
		var nxt: String = text[i + 1] if i + 1 < text.length() else ""
		if ch in ["。", "！", "？", "!", "?"] and not nxt in ["」", "”", "』", "。", "！", "？", "!", "?", "…", "）"]:
			if cur != "" and cur.length() + sent.length() > 48:
				pages.append(cur)
				cur = ""
			cur += sent
			sent = ""
	cur += sent
	if cur.strip_edges() != "":
		if not pages.is_empty() and cur.length() < 10:
			pages[-1] += cur
		else:
			pages.append(cur)
	return pages


func _diary_read(line: String) -> void:
	var pages: Array = _read_pages(line)
	if pages.size() <= 1 or not state in ["idle", "talk", "look"]:
		_say_now(line, "memo" if info["anims"].has("memo") else "nod")
		bubble_left = maxf(bubble_left, line.length() * 0.3)
		return
	story_kind = "diary"
	_story_play(pages)


const PRIVACY_V := 2
const PLAIN_OFF := [
	["^主人说：「.*$", "主人跟你说了几句话"],
	["^主人点了「.*$", "主人点了你气泡里的选项"],
	["^(你问了主人「[^」]*」)，主人说：「.*$", "$1，主人回答了"],
	["^主人跟你说了今天的一件好事：「.*$", "主人跟你说了今天的一件好事"],
	["^主人教你说「.*$", "主人教你说了一句话"],
	["^主人让你帮忙做决定（.*$", "主人让你帮忙做决定"],
	["^主人把文件拖给了你（.*$", "主人把文件拖给了你"],
	["^主人记了一笔账：.*$", "主人记了一笔账"],
]


func _plain_of(what: String) -> String:
	for p in PLAIN_OFF:
		var r := RegEx.create_from_string(String(p[0]))
		if r.search(what) != null:
			return r.sub(what, String(p[1]))
	return what


func _ai_on() -> bool:
	return brain != null and brain.has_key()


func _page_safe(t: String) -> String:
	var q := t.find("「")
	if q < 0:
		return t
	var cut := maxi(t.rfind("。", q), t.rfind("　", q))
	return t.substr(0, cut + 1)


func _off_r(r: Array) -> bool:
	return r.size() > 2 and bool(r[2])


func _off_e(e: Array) -> bool:
	return e.size() > 3 and bool(e[3])


func _src(k: String) -> void:
	if _ai_on():
		loc_off.erase(k)
	else:
		loc_off[k] = true


func _privacy_upgrade(v := 0) -> void:
	if v < 1:
		for e in day_log:
			if not String(e[1]).begins_with("你答"):
				e[1] = _plain_of(String(e[1]))
		for d in good_log:
			good_off[d] = true
		taught_off = taught.duplicate()
		privacy_mem_due = true
	for e in day_log:
		if not String(e[1]).begins_with("你答"):
			if e.size() > 3:
				e[3] = true
			else:
				e.append(true)
	journal_due = []
	if sick.size() == 2:
		loc_off["sick"] = true
	if String(master_feel[0]) != "":
		loc_off["feel"] = true
	if bed_promise != "":
		loc_off["bed"] = true
	day_log_dirty = true
	if selftest:
		print("%6.1f 秒    [旧存档升级 v%d → v%d] 流水账 %d 条标成只留在本机、待补日记清掉；好事 %d 天、教的话 %d 句只留在本机；%s" % [test_t, v, PRIVACY_V, day_log.size(), good_off.size(), taught_off.size(), loc_off.keys()])
	else:
		call_deferred("_save_settings")


func _privacy_mem() -> void:
	privacy_mem_due = false
	var qm := {}
	for q in QUIZ.values():
		for o in q[2]:
			if String(o[3]) != "":
				qm[String(o[3])] = true
	var tr := RegEx.create_from_string("^主人[^「」：]{1,20}：「")
	var n := 0
	for m in brain.memory:
		if not bool(m.get("off", false)) and (qm.has(String(m["s"])) or tr.search(String(m["s"])) != null):
			m["off"] = true
			n += 1
	if n > 0:
		brain._save_memory()
	if selftest:
		print("%6.1f 秒    [旧存档升级] 记在心上的 %d 件里 %d 件是程序记的，标成只留在本机" % [test_t, brain.memory.size(), n])


func _key_warn_say() -> void:
	if brain.key_warn == "":
		return
	_show_bubble("key 没收好：%s。设定文件 brain.cfg 里的 key 还是明文，可以点「重新读设定」再试，或者把那一行删掉。" % brain.key_warn, 12.0)


func _log_day(what: String) -> void:
	var off := not _ai_on()
	if off:
		what = _plain_of(what)
	for i in range(day_log.size() - 1, maxi(-1, day_log.size() - 7), -1):
		if String(day_log[i][1]) == what and _off_e(day_log[i]) == off:
			day_log[i][2] = int(day_log[i][2]) + 1
			return
	var t := Time.get_datetime_dict_from_system()
	day_log.append(["%02d:%02d" % [t["hour"], t["minute"]], what, 1, off])
	day_log_dirty = true
	while day_log.size() > DAY_LOG_MAX:
		var k := 0
		for i in day_log.size():
			if not String(day_log[i][1]).begins_with("主人说") and not String(day_log[i][1]).begins_with("你答"):
				k = i
				break
		day_log.remove_at(k)


func _day_unix(day: String) -> int:
	var p := day.split("-")
	if p.size() != 3:
		return 0
	return int(Time.get_unix_time_from_datetime_dict({"year": int(p[0]), "month": int(p[1]), "day": int(p[2]), "hour": 12, "minute": 0, "second": 0}))


func _ago_word(day: String) -> String:
	var n := roundi((_day_unix(_day_str(0)) - _day_unix(day)) / 86400.0)
	return "今天" if n <= 0 else ("昨天" if n == 1 else ("前天" if n == 2 else "%d 天前" % n))


func _diary_page(day: String) -> String:
	var p := day.split("-")
	var txt := String(diary_log.get(day, "")).replace("\n", " ")
	if not String(diary_by.get(day, "")) in ["brain", "say"]:
		txt = _page_safe(txt)
	if p.size() == 3:
		var md := "%s月%s日" % [p[1], p[2]]
		if not txt.begins_with(md):
			txt = md + "　" + txt
		if p[0] != _day_str(0).get_slice("-", 0):
			txt = "%s年" % p[0] + txt
	return "- %s｜%s" % [_ago_word(day), txt]


func _diary_recall(said: String, pool: Array) -> Array:
	if pool.is_empty() or said.length() < 2:
		return []
	var hits: Array = []
	var md := RegEx.create_from_string("(\\d{1,2})\\s*月\\s*(\\d{1,2})").search(said)
	if md != null:
		for d in pool:
			if String(d).ends_with("-%d-%d" % [int(md.get_string(1)), int(md.get_string(2))]):
				hits.append(d)
	var grams := {}
	for m in RegEx.create_from_string("[\\x{4e00}-\\x{9fff}]{2,}").search_all(said):
		var seg := m.get_string()
		for i in seg.length() - 1:
			var g := seg.substr(i, 2)
			if not g in STOP_GRAMS:
				grams[g] = true
	for m in RegEx.create_from_string("[A-Za-z0-9]{3,}").search_all(said):
		grams[m.get_string().to_lower()] = true
	var scored: Array = []
	for d in pool:
		if d in hits:
			continue
		var txt := String(diary_log[d]).to_lower()
		var n := 0
		for g in grams:
			if txt.contains(g):
				n += 1
		if n >= 2:
			scored.append([n, d])
	scored.sort_custom(func(x, y): return int(x[0]) > int(y[0]) or (int(x[0]) == int(y[0]) and _day_num(x[1]) > _day_num(y[1])))
	for sc in scored:
		if hits.size() < 3:
			hits.append(sc[1])
	return hits.slice(0, 3)


func _long_memory(tag: String, prompt: String) -> String:
	var a: Array = []
	var ww: Array = []
	if bond_word != "":
		ww.append("「我们」：" + bond_word)
	if self_word != "":
		ww.append("「我」：" + self_word)
	if not ww.is_empty():
		a.append("你在日记里慢慢写下的（是你自己这些天写出来的，不是谁给你定的，可以接着变）——" + "；".join(PackedStringArray(ww)))
	if not pool.is_empty():
		a.append("你的记忆池（你自己从日记里整理的小结，从最早到最近；原来的日记都还在）：\n" + "\n".join(pool.map(func(u): return _unit_page(u))))
	var days: Array = diary_log.keys().filter(func(d): return not (tag == "journal" and _day_num(d) >= _day_num(journal_day)))
	days.sort_custom(func(x, y): return _day_num(x) > _day_num(y))
	var fresh := days.filter(func(d): return _day_num(d) > pool_to).size()
	var nk := clampi(maxi(fresh, DIARY_RECENT), 0, 10)
	var rec: Array = days.slice(0, nk)
	rec.reverse()
	if not rec.is_empty():
		a.append("你最近写的日记（越往下越新）：\n" + "\n".join(rec.map(func(d): return _diary_page(d))))
	if tag == "chat":
		var hit: Array = _diary_recall(prompt.substr(prompt.rfind("\n") + 1), days.slice(nk))
		if not hit.is_empty():
			a.append("你翻了翻更早的日记本，跟主人这句话可能有关的几页：\n" + "\n".join(hit.map(func(d): return _diary_page(d))))
			if selftest:
				print("%6.1f 秒    [翻旧日记] 翻到 %s" % [test_t, "、".join(hit)])
	return "\n\n".join(a)


func _pool_span() -> int:
	var n := 0
	for u in pool:
		n += int(u["n"])
	for sp in POOL_SPANS:
		if ceili(float(n) / float(sp)) <= pool_cap:
			return int(sp)
	return int(POOL_SPANS[-1])


func _pool_job() -> Dictionary:
	var days: Array = diary_log.keys().filter(func(d): return _day_num(d) > pool_to and _day_num(d) < _day_num(journal_day))
	days.sort_custom(func(x, y): return _day_num(x) < _day_num(y))
	if days.size() >= POOL_UNIT:
		return {"kind": "new", "days": days.slice(0, POOL_UNIT)}
	var sp := _pool_span()
	for i in pool.size() - 1:
		if int(pool[i]["n"]) + int(pool[i + 1]["n"]) <= sp:
			return {"kind": "merge", "i": i}
	return {}


func _unit_len(n: int) -> int:
	return 150 if n <= 7 else (200 if n <= 14 else 250)


func _span_word(a: String, b: String) -> String:
	var w := func(d: String) -> String:
		var p := d.split("-")
		return "%s月%s日" % [p[1], p[2]] if p.size() == 3 else "更早"
	return String(w.call(a)) if a == b else "%s～%s" % [w.call(a), w.call(b)]


func _unit_page(u: Dictionary) -> String:
	return "- %s（%d 篇日记）：%s" % [_span_word(String(u["from"]), String(u["to"])), int(u["n"]), String(u["s"])]


func _pool_text(job: Dictionary) -> String:
	if job.is_empty():
		return ""
	var a: Array = [""]
	if String(job["kind"]) == "new":
		var ds: Array = job["days"]
		a.append("【要收进记忆池的 %d 篇日记】（%s）这几篇以后不会每次都整篇带在身边了：把这几天合起来，写成记忆池里的一条小结，填在 unit 里（%d 字以内）。" % [
			ds.size(), _span_word(String(ds[0]), String(ds[-1])), _unit_len(ds.size())])
		for d in ds:
			a.append(_diary_page(String(d)))
	else:
		var i := int(job["i"])
		var n := int(pool[i]["n"]) + int(pool[i + 1]["n"])
		a.append("【记忆池里要合成一条的两条小结】（%s）记忆池的条数有上限，日子多了就把相邻的两条合成一条：看着这两条重写成一条，填在 unit 里（%d 字以内），两条里的要紧事都别丢。" % [
			_span_word(String(pool[i]["from"]), String(pool[i + 1]["to"])), _unit_len(n)])
		a.append(_unit_page(pool[i]))
		a.append(_unit_page(pool[i + 1]))
	return "\n".join(a)


func _pool_done(job: Dictionary, unit: String) -> void:
	if String(job.get("kind", "")) == "new":
		var ds: Array = job["days"]
		pool.append({"from": String(ds[0]), "to": String(ds[-1]), "n": ds.size(), "s": unit})
		pool_to = maxi(pool_to, _day_num(String(ds[-1])))
	elif String(job.get("kind", "")) == "merge":
		var i := int(job["i"])
		if i + 1 >= pool.size():
			return
		pool[i] = {"from": String(pool[i]["from"]), "to": String(pool[i + 1]["to"]), "n": int(pool[i]["n"]) + int(pool[i + 1]["n"]), "s": unit}
		pool.remove_at(i + 1)


func _pool_word(job: Dictionary) -> String:
	if job.is_empty():
		return "不整理记忆池"
	return "记忆池收 %d 篇" % (job["days"] as Array).size() if String(job["kind"]) == "new" else "记忆池合第 %d、%d 条" % [int(job["i"]) + 1, int(job["i"]) + 2]


func _set_pool_cap(c: int) -> void:
	pool_cap = c
	_save_settings()
	_note("他把你的记忆池改成最多 %d 条" % c)


func _journal_material(day: String, is_today: bool) -> String:
	var p := day.split("-")
	var wd: String = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"][int(Time.get_datetime_dict_from_unix_time(_day_unix(day))["weekday"])]
	var a: Array = ["要写的是 %s月%s日（%s）的日记%s。" % [p[1], p[2], wd,
		("，也就是今天；现在是 %d 点多" % _hour() + ("" if _hour() >= JOURNAL_HOUR or _hour() < 5 else "（今天还没过完，是主人让你现在先写的；后面的事以后会补进去）")) if is_today else "：那天已经过去了，你当时没来得及写，现在补上（照那天晚上的口吻写）"]]
	if is_today and _days_together() >= 1:
		a.append("今天是你来到主人身边的第 %d 天。" % _days_together())
	if bond_lv > 0:
		a.append("你和主人现在是亲密度 Lv.%d（越高越熟），这个熟悉程度的分寸：%s。日记里写对主人的感觉、写「我们」，亲近的程度跟它对得上。" % [bond_lv, _bond_tone()])
	if today_t >= 600.0:
		a.append("这一天主人在电脑前待了%s，你一直陪着。" % _fmt_mins(int(today_t / 60.0)))
	var sn := _stats_note()
	a.append("程序数的：%s。" % (sn if sn != "" else "没数到什么（主人好像很忙，没怎么理你）"))
	a.append("程序拼的草稿（只是把事情列出来，别照抄它的句子）：%s" % _diary_line("" if is_today else day, true))
	var dl := day_log.filter(func(e): return not _off_e(e))
	if dl.is_empty():
		a.append("这一天你没随手记下什么。")
	else:
		a.append("你这一天随手记下的事（按时间；括号里是连着发生了几次）：")
		for e in dl:
			a.append("- %s %s%s" % [e[0], e[1], "（%d 次）" % int(e[2]) if int(e[2]) > 1 else ""])
	if is_today:
		a.append("你现在%s。" % _mood_word())
	if String(diary_by.get(day, "")) == "brain":
		a.append("这一天你已经写过一版：「%s」后来又发生了一些事（流水账靠后的那些），把它们补进去，重写一篇完整的。" % diary_log[day])
	return "\n".join(a)


func _journal_tick(delta: float) -> void:
	journal_t -= delta
	if journal_t > 0.0:
		return
	journal_t = 5.0
	if (day_log_dirty or bond_dirty) and clock - day_log_saved_at > 120.0:
		day_log_dirty = false
		bond_dirty = false
		day_log_saved_at = clock
		_save_settings()
	if (selftest and not test_journal) or brain.journal_busy or not brain.has_key() or clock - journal_try_at < 600.0:
		return
	if clock < 45.0 and not selftest:
		return
	if not journal_due.is_empty():
		var j: Array = journal_due[0]
		journal_day = String(j[0])
		journal_fold = _pool_job()
		journal_try_at = clock
		j[2] = int(j[2]) + 1
		var sent: bool = brain.journal(journal_day, String(j[1]) + _pool_text(journal_fold))
		if selftest:
			print("%6.1f 秒  [补写 %s 的日记] 发出去了 %s（第 %d 次；这次%s）" % [test_t, journal_day, sent, int(j[2]), _pool_word(journal_fold)])
		return
	if _hour() < JOURNAL_HOUR or today_day == "" or String(diary_by.get(today_day, "")) == "brain" or journal_fails >= 2:
		return
	if (today_t < 1200.0 and _stats_total() < 3) or (clock < 300.0 and not selftest):
		return
	if state != "idle" or pending != "" or brain.busy or focus_on or story_on or mile_line != "" or relax_left > 0 or quit_in > 0.0:
		return
	journal_day = today_day
	journal_fold = _pool_job()
	journal_try_at = clock
	if not brain.journal(today_day, _journal_material(today_day, true) + _pool_text(journal_fold)):
		return
	journal_n = day_log.size()
	var line := String(JOURNAL_LINES[randi() % JOURNAL_LINES.size()])
	if _jot_act() != "none":
		_react(_jot_act(), line)
	else:
		_show_bubble(line, 3.0)
	if selftest:
		print("%6.1f 秒  [自己写今天的日记] %s（动画 %s；流水账 %d 条，这次%s）" % [test_t, line, sprite.animation, day_log.size(), _pool_word(journal_fold)])


func _on_brain_journaled(day: String, ok: bool, text: String, rc: String) -> void:
	var due := not journal_due.is_empty() and String(journal_due[0][0]) == day
	if selftest:
		print("%6.1f 秒    日记回来 [%s]：%s%s" % [test_t, day, text if ok else "没成（%s）" % text, "；记忆池这条：" + rc if rc != "" else ""])
	if not ok:
		if due and int(journal_due[0][2]) >= 2:
			journal_due.pop_front()
		elif not due:
			journal_fails += 1
			journal_n = -1
		journal_fold = {}
		_save_settings()
		return
	if due:
		journal_due.pop_front()
		journal_try_at = -1e9
	if rc != "" and not journal_fold.is_empty():
		_pool_done(journal_fold, rc)
	journal_fold = {}
	diary_by[day] = "brain"
	if not diary_lock.has(day):
		diary_lock[day] = _lv_now() + 1
	var mg := _diary_words(String(brain.j_us), String(brain.j_me))
	if selftest:
		print("%6.1f 秒    [我们 / 我] %s ／ %s%s" % [test_t, bond_word, self_word, "（这篇角落：%s）" % mg if mg != "" else ""])
	_diary_keep(day, text + mg)
	if day == today_day and not due:
		_note("你掏出小本子，写完了今天的日记")
		if state == "idle" and pending == "" and not bubble.visible and clock - mouse_moved_at < 600.0:
			_show_bubble("今天的日记写好啦♪……还不给你看！" if _page_locked(day) else "今天的日记写好啦♪", 2.5)


func _lv_now() -> int:
	return bond_lv if bond_lv > 0 else _bond_lv()


func _page_lock(day: String) -> int:
	if String(diary_by.get(day, "")) != "brain":
		return 0
	return DIARY_LV


func _page_locked(day: String) -> bool:
	return _page_lock(day) > _lv_now()


func _diary_new() -> Array:
	return diary_log.keys().filter(func(d): return _page_lock(String(d)) > 0 and not _page_locked(String(d)) and not diary_seen.has(String(d)))


func _diary_seen(day: String) -> void:
	if _page_lock(day) > 0 and not diary_seen.has(day):
		diary_seen.append(day)
		_save_settings()


func _bond_tone() -> String:
	return String(BOND_TONE[clampi(bond_lv, 1, BOND_TONE.size()) - 1])


func _unlock_word() -> String:
	var lv := _lv_now()
	var got: Array = []
	var wait: Array = []
	for u in [[DIARY_LV, "她自己写的日记"], [LETTER_LV, "给你写信"], [RECAP_LV, "记忆池"], [SECRET_LV, "小秘密"], [MIND_LV, "猜猜我的心情"], [ALBUM_LV, "纪念册"]]:
		if lv >= int(u[0]):
			got.append("Lv.%d %s" % u)
		else:
			wait.append("Lv.%d %s" % u)
	var s := ""
	if not got.is_empty():
		s = "已经有了：" + "、".join(PackedStringArray(got))
	if not wait.is_empty():
		s += ("；" if s != "" else "") + "还没到：" + "、".join(PackedStringArray(wait))
	return s


func _album_day() -> String:
	return today_day if today_day != "" else _day_str(0)


func _unix_day(t: float) -> String:
	var dt := Time.get_datetime_dict_from_unix_time(int(t) + Time.get_time_zone_from_system().bias * 60)
	return "%d-%d-%d" % [dt["year"], dt["month"], dt["day"]]


func _album_rows() -> Array:
	var by_day := {}
	var early: Array = []
	var meet := _unix_day(first_seen) if first_seen > 0.0 else ""
	if meet != "":
		by_day[meet] = ["哈基米来到了你的桌面上"]
	for k in ALBUM_WORDS:
		var n := int(life_stats.get(k, 0))
		if n <= 0:
			continue
		var w := String(ALBUM_WORDS[k]) + ("（到现在 %d 次）" % n if n > 1 else "")
		var d := String(album.get(k, ""))
		if d != "":
			if not by_day.has(d):
				by_day[d] = []
			by_day[d].append(w)
		else:
			early.append(w)
	for l in range(2, bond_lv + 1):
		var w := "亲密度升到了 Lv.%d" % l
		var d := String(album.get("lv%d" % l, ""))
		if d != "":
			if not by_day.has(d):
				by_day[d] = []
			by_day[d].append(w)
		else:
			early.append(w)
	var days := by_day.keys()
	days.sort_custom(func(a, b): return _day_num(String(a)) < _day_num(String(b)))
	var rows: Array = []
	for d in days:
		rows.append({"t": _day_label(String(d)) + ("　第一次见面" if String(d) == meet else ""), "d": "、".join(PackedStringArray(by_day[d]))})
	if not early.is_empty():
		rows.insert(1 if meet != "" and not rows.is_empty() else 0, {"t": "最早那几天", "d": "、".join(PackedStringArray(early))})
	return rows


func _secret() -> void:
	if _lv_now() < SECRET_LV:
		_say_here("小秘密？……等我们再熟一点（亲密度 Lv.%d）再说给你听～" % SECRET_LV, "shy")
		return
	if secret_day == _album_day():
		_say_here("今天的小秘密已经说过啦……明天再告诉你一个～", "nod")
		return
	secret_day = _album_day()
	_save_settings()
	_note("悄悄跟主人说了一个小秘密")
	if brain.has_key() and state in ["idle", "talk", "look"] and brain.ask("secret", _ctx() + "\n（主人想听你的一个小秘密。小声地、有点不情愿地说一个你自己的小秘密：你的小怪癖、偷偷做过的事、悄悄想过的事，可以用上日记里的你；可爱的、轻轻的，别吓人、别沉重，也别跟以前说过的重复；一两句，五十字以内；action 选 shy、wink 或 none）"):
		_think_wait()
		return
	var sp: Array = SECRETS[_bag_idx("secret", SECRETS.size())]
	_say_here(String(sp[0]), String(sp[1]))


func _mind() -> void:
	if _lv_now() < MIND_LV:
		_say_here("猜你的心情？……还、还不够了解你呢。等我们再有默契一点（亲密度 Lv.%d）！" % MIND_LV, "think")
		return
	_note("猜了猜主人现在的心情")
	if brain.has_key() and state in ["idle", "talk", "look"] and brain.ask("mind", _ctx() + "\n（主人让你猜猜他现在是什么心情。你们已经很有默契了：照方括号里写的（现在几点、他在电脑前多久了、刚才发生了什么、最近聊过的、你记得的他的事）猜一个具体的心情，带上你这么猜的小理由，像很懂他的人那样说，一两句，五十字以内；choices 给两个让他回你，比如「猜对了」「不太对」）"):
		_think_wait()
		return
	var mo := _mind_offline()
	_say_here(String(mo[0]), String(mo[1]))


func _mind_offline() -> Array:
	var h := _hour()
	var a: Array = []
	if h >= 23 or h < 5:
		a.append(["……你现在有点困了，可还想再撑一会儿，对吧？哈基米看得出来哦。", "wink"])
	if h >= 6 and h < 10:
		a.append(["早上的你……脑袋还有点雾蒙蒙的，还没完全醒过来，对不对？", "curious"])
	if (h >= 11 and h < 13) or (h >= 17 and h < 19):
		a.append(["你现在……是不是有点饿了？在想待会儿吃什么吧～", "curious"])
	if sit_t >= 3600.0:
		a.append(["坐了这么久……你现在肩膀酸酸的、有点累了吧？", "tea"])
	if focus_n > 0:
		a.append(["今天陪你专心了 %d 轮——现在心里有一点点小骄傲吧？嘿嘿。" % focus_n, "wink"])
	if a.is_empty():
		a = [["你现在……心情还不错，就是有一点点无聊？", "think"], ["嗯……你在想事情吧？……是在想要不要摸摸哈基米的头！猜的。", "wink"]]
	return a[randi() % a.size()]


func _unlock_line(old: int, lv: int) -> String:
	var n := 0
	if old < DIARY_LV and lv >= DIARY_LV:
		for d in diary_log:
			if _page_lock(String(d)) > 0:
				n += 1
	var out: Array = []
	if n > 0:
		out.append("日记本里那%s页……现在都可以给你看了" % (["", "一", "两", "三", "四", "五"][n] if n <= 5 else str(n)))
	for u in LV_UNLOCK:
		if old < int(u[0]) and lv >= int(u[0]) and String(u[2]) != "":
			out.append(String(u[2]))
	if old < RECAP_LV and lv >= RECAP_LV and not pool.is_empty():
		out.append("整理的小结也一起给你看吧")
	return "……还有，" + "；".join(PackedStringArray(out)) + "。" if not out.is_empty() else ""


func _diary_old(day: String) -> void:
	if not diary_log.has(day):
		return
	if _page_locked(day):
		var lk := ["这、这一页还不能给你看！……等我们再熟一点（亲密度 Lv.%d）。", "不行不行，这页写了好多……等亲密度 Lv.%d 再给你看！", "（啪地合上本子）……这页是秘密！Lv.%d 的时候再说～"]
		_note("他想翻你还不想给他看的那页日记（%s），你捂住了" % _day_label(day))
		_say_now(String(lk[_bag_idx("diary_lock", lk.size())]) % _page_lock(day), "shy")
		if selftest:
			print("%6.1f 秒  [翻以前的日记 %s] 上着锁：%s（动画 %s）" % [test_t, _day_label(day), bubble_label.text, sprite.animation])
		return
	var line := String(diary_log[day])
	_note("主人翻了你以前的日记（%s）" % _day_label(day))
	_diary_seen(day)
	_diary_read(line)
	if selftest:
		print("%6.1f 秒  [翻以前的日记 %s] %s（动画 %s）" % [test_t, _day_label(day), bubble_label.text, sprite.animation])


func _diary() -> void:
	_note("主人想听你今天的小日记")
	if String(diary_by.get(today_day, "")) == "brain" and not _page_locked(today_day) and (journal_n < 0 or day_log.size() - journal_n < 4):
		_diary_seen(today_day)
		_diary_read(String(diary_log[today_day]))
		if selftest:
			print("%6.1f 秒  [哈基米的日记：念她自己写的那篇] %s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		return
	var sn := _stats_note()
	if brain.has_key() and state in ["idle", "talk", "look"] and brain.ask("diary", _ctx() + "\n（主人想听你今天的小日记。今天的事：%s。用小日记的口吻说两三句，开头写今天的日期，可以比平时长一点，六十字以内）" % (sn if sn != "" else "主人好像很忙，没怎么理你")):
		if not String(sprite.animation).begins_with("idle"):
			_play_cross(_idle_anim())
		_set_state("think")
		think_t = 0.0
		_show_bubble("…", 60.0)
		return
	var line := _diary_line()
	_say_now(line, "memo" if info["anims"].has("memo") else "nod")
	bubble_left = maxf(bubble_left, line.length() * 0.3)
	if selftest:
		print("%6.1f 秒  [哈基米的日记] %s" % [test_t, line])


func _day_str(days: int) -> String:
	var t := Time.get_datetime_dict_from_unix_time(int(Time.get_unix_time_from_system()) + Time.get_time_zone_from_system().bias * 60 + days * 86400)
	return "%d-%d-%d" % [t["year"], t["month"], t["day"]]


func _yday_note() -> String:
	if yday.is_empty():
		return ""
	var t := "%s主人在电脑前陪了你%s" % ["昨天" if bool(yday["yesterday"]) else "上次", _fmt_mins(int(float(yday["t"]) / 60.0))]
	if int(yday["focus"]) > 0:
		t += "，一起专心了 %d 轮" % int(yday["focus"])
	return t


func _hello() -> void:
	var yn := _yday_note()
	var dd := _days_together()
	if dd in DAY_MARKS:
		yn += ("；" if yn != "" else "") + "今天是你来到主人身边的第 %d 天（纪念日）" % dd
	var hd := _holiday()
	if not hd.is_empty():
		yn += ("；" if yn != "" else "") + "今天是%s" % hd[0]
		holiday_said = _md()
	_countdown_tidy()
	var ct := _countdown_today()
	var cs := _countdown_soon()
	if ct != "":
		yn += ("；" if yn != "" else "") + "今天是主人的倒数日「%s」那天（给主人加油）" % ct
		count_said = _today_dn()
	elif not cs.is_empty():
		yn += ("；" if yn != "" else "") + "离主人的倒数日「%s」还有 %d 天" % [cs[1], cs[0]]
	var fb := _master_feel_on(-1) in ["不太好", "还是不太好"] and _master_feel_on(0) == ""
	var sk := String(sick[1]) if sick.size() == 2 and String(sick[0]) == _day_str(-1) else ""
	fb = fb and sk == ""
	_week_roll()
	var wl := _week_line(week_prev, true) if not week_prev.is_empty() and week_said != String(week_prev.get("wk", "")) else ""
	if wl != "":
		week_said = String(week_prev.get("wk", ""))
		yn += ("；" if yn != "" else "") + "新的一周开始了，" + wl.trim_suffix("～这周也请多多关照！")
	if fb and not loc_off.has("feel"):
		yn += ("；" if yn != "" else "") + "主人昨天说心情不太好（关心一下今天好点了没）"
	if sk != "" and not loc_off.has("sick"):
		yn += ("；" if yn != "" else "") + "主人昨天说%s了（关心一下今天好点了没）" % sk
	var md := miss_days
	miss_days = 0
	if md >= 3:
		yn += ("；" if yn != "" else "") + "主人 %d 天没来看你了，今天终于回来了（又委屈又开心）" % md
	elif streak in STREAK_MARKS:
		yn += ("；" if yn != "" else "") + "主人已经连续 %d 天来看你了（开心地提一句）" % streak
	if brain.has_key() and brain.ask("hello", _ctx() + "\n（刚醒来%s）" % ("；" + yn + "，可以提一句" if yn != "" else "")):
		yday = {}
		return
	say_line = _hello_line(_hour()) + (String(hd[1]) if not hd.is_empty() else "") + _days_line()
	say_act = "wave" if info["anims"].has("wave") else "none"
	var shy := _lv_now() < COOL_LV
	if ct != "":
		say_line += ("今天就是「%s」了。请加油……我在这儿看着。" if shy else "今天就是「%s」啦！主人加油，哈基米给你打气！") % ct
		say_act = "excited" if info["anims"].has("excited") else say_act
	elif not cs.is_empty():
		if shy:
			say_line += ("明天就是「%s」了。" % cs[1] if int(cs[0]) == 1 else "离「%s」还有 %d 天。" % [cs[1], cs[0]]) + "我帮你记着。"
		else:
			say_line += ("明天就是「%s」了哦，" % cs[1] if int(cs[0]) == 1 else "离「%s」还有 %d 天哦，" % [cs[1], cs[0]]) + "哈基米帮主人数着～"
	elif hd.is_empty() and not todos.is_empty() and not fb and wl == "" and sk == "":
		say_line += ("本子上还记着「%s」%s。" if shy else "小本子上还有「%s」%s哦～") % [todos[0][0], "等 %d 件事" % todos.size() if todos.size() > 1 else ""]
	if not hd.is_empty() and info["anims"].has(String(hd[2])):
		say_act = String(hd[2])
	if wl != "" and not fb and sk == "" and ct == "" and hd.is_empty():
		say_line += wl
	if sk != "" and ct == "" and hd.is_empty():
		say_line += "……主人昨天%s了，今天好点了吗？" % sk
		say_act = "curious" if info["anims"].has("curious") else say_act
		say_choices = ["好多了", "还没好"]
		quiz_cur = "sick_again"
	if md < 3 and streak in STREAK_MARKS and say_choices.is_empty() and not fb and ct == "" and hd.is_empty():
		say_line += ("……已经连续 %d 天了。谢谢你每天都来。" if shy else "嘿嘿，主人已经连续 %d 天来看哈基米了！") % streak
	if fb and ct == "" and hd.is_empty():
		say_line += "……主人昨天心情不太好，今天好点了吗？"
		say_act = "curious" if info["anims"].has("curious") else say_act
		say_choices = ["好多了", "还是不太好"]
		quiz_cur = "feel_again"
	if md >= 3 and ct == "" and hd.is_empty():
		say_line = ("……你来了。%d 天没见了……我还以为你不来了。" if shy else "……主人终于来了……%d 天没见了……哈基米一直在等你。") % md
		say_act = "cry" if info["anims"].has("cry") else "please"
		say_choices = ["对不起～", "我回来了！"]
		quiz_cur = "miss_back"
	say_face = ""
	pending = "say"
	yday = {}


func _hello_line(h: int) -> String:
	var shy := _lv_now() < COOL_LV
	var opts: Array = ["这么晚了还开着电脑呀……主人要早点睡哦。", "都这个点了……主人还不睡吗？", "夜深了……主人陪哈基米一会儿就去睡哦？"]
	if shy:
		opts = ["这么晚了还开着电脑……请早点休息。", "都这个点了……还不睡吗？", "夜深了。忙完就去睡吧。"]
	if h >= 5 and h < 11:
		opts = ["早上好～主人！", "早安～主人来啦！", "主人早～哈基米已经准备好啦！", "早上好！看到主人，哈基米就醒透了～"]
		if shy:
			opts = ["早上好。今天也请多指教。", "早安。今天也请多关照。", "早上好……我已经准备好了。", "早。（尾巴尖动了一下）"]
	elif h >= 11 and h < 14:
		opts = ["中午好～主人吃饭了吗？", "中午啦～主人来啦！", "主人中午好～记得吃午饭哦！"]
		if shy:
			opts = ["中午好。吃过饭了吗？", "中午了。记得吃午饭。", "中午好。……我在这儿。"]
	elif h >= 14 and h < 18:
		opts = ["下午好～主人！", "下午好～今天下午也一起吧！", "主人来啦～下午好！"]
		if shy:
			opts = ["下午好。", "下午好。今天下午也请多关照。", "下午好……要开始做事了吗？"]
	elif h >= 18 and h < 23:
		opts = ["晚上好～主人今天辛苦啦！", "晚上好～主人忙完了吗？", "主人晚上好～哈基米等你好久了！"]
		if shy:
			opts = ["晚上好～今天辛苦了。", "晚上好……忙完了吗？", "晚上好！（耳朵轻轻动了动）"]
	var a := String(opts[randi() % opts.size()])
	if yday.is_empty():
		return a + ("今天也一起加油吧！" if h >= 5 and h < 11 and not shy else "")
	var when := "昨天" if bool(yday["yesterday"]) else "上次"
	var mins := _fmt_mins(int(float(yday["t"]) / 60.0))
	var t := String(["%s陪了主人%s", "%s跟主人一起待了%s", "%s主人陪了哈基米%s"][randi() % 3]) % [when, mins]
	if shy:
		t = "%s一起待了%s" % [when, mins]
	if int(yday["focus"]) > 0:
		t += "，还一起专心了 %d 轮" % int(yday["focus"])
	return a + t + ("。" if shy else "～")


func _today_tick(delta: float) -> void:
	var t := Time.get_datetime_dict_from_system()
	var d := "%d-%d-%d" % [t["year"], t["month"], t["day"]]
	if d != today_day:
		if today_day.count("-") == 2 and (_stats_total() > 0 or today_t >= 600.0 or day_log.size() >= 3):
			var by := String(diary_by.get(today_day, "")) if diary_log.has(today_day) else ""
			if by != "brain" or (journal_n >= 0 and day_log.size() - journal_n >= 4):
				journal_due = journal_due.filter(func(j): return String(j[0]) != today_day)
				journal_due.append([today_day, _journal_material(today_day, false), 0])
				while journal_due.size() > 3:
					journal_due.pop_front()
			if not diary_log.has(today_day):
				_diary_keep(today_day, _diary_line(today_day) + _diary_words_off())
		day_log = []
		journal_n = -1
		journal_fails = 0
		today_day = d
		_week_roll()
		_bond_check()
		_streak_tick()
		today_t = 0.0
		focus_n = 0
		day_stats = {}
		var hd := _holiday()
		if not hd.is_empty() and clock > 30.0 and holiday_said != _md():
			holiday_said = _md()
			mile_line = String(hd[1])
			mile_act = String(hd[2])
			_note("今天是%s" % hd[0])
		_countdown_tidy()
		var ct := _countdown_today()
		if ct != "" and clock > 30.0 and count_said != _today_dn() and mile_line == "":
			count_said = _today_dn()
			mile_line = "今天就是「%s」啦！主人加油，哈基米给你打气！" % ct
			mile_act = "excited"
			_note("今天是主人的倒数日「%s」" % ct)
	today_t += delta
	company_acc += delta
	if company_acc >= BOND_COMPANY:
		company_acc -= BOND_COMPANY
		company_n += 1
		_bond_add(1)
	week_stats["t"] = float(week_stats.get("t", 0.0)) + delta
	var lh := int(t["hour"])
	if (lh >= 21 or lh < 5) and clock - mouse_moved_at < 60.0 and not selftest:
		var nk := _day_str(-1 if lh < 5 else 0)
		var mn := (lh + (24 if lh < 5 else 0)) * 60 + int(t["minute"])
		var old := int(bed_log.get(nk, 0))
		if mn > old:
			bed_log[nk] = mn
			if floori(mn / 10.0) != floori(old / 10.0):
				_save_settings()


func _bed_word(mn: int) -> String:
	var m := mn % 60
	return "%d 点" % (int(mn / 60.0) % 24) + (" %d 分" % m if m > 0 else "")


func _bed_late_n(days := 5) -> int:
	var n := 0
	for k in range(1, days + 1):
		if int(bed_log.get(_day_str(-k), 0)) >= BED_LATE:
			n += 1
	return n


func _bed_week_n(back := 0) -> int:
	var wd := int(Time.get_datetime_dict_from_system()["weekday"])
	var start := -((wd + 6) % 7) - back * 7
	var n := 0
	for k in 7:
		if start + k > 0:
			break
		if int(bed_log.get(_day_str(start + k), 0)) >= BED_LATE:
			n += 1
	return n


func _bed_offline() -> Array:
	var mn := int(bed_log.get(_day_str(-1), 0))
	var w := _bed_word(mn)
	if _bed_late_n() >= 3:
		return ["早上好～主人昨晚又是 %s才睡……这几天都熬到好晚，哈基米好担心。今晚早点睡好不好？" % w, "please", ["好，今晚早睡", "再说吧"]]
	if mn >= 26 * 60:
		return ["早上好……主人昨晚 %s还没睡！眼睛都熬红了吧？中午记得眯一会儿哦。" % w, "shake", []]
	return ["早上好～主人昨晚 %s才睡呢……今晚要早点哦！" % w, "pout", []]


func _bed_check(force := false) -> void:
	if not force:
		var h := _hour()
		if h < 6 or h >= 14 or clock < 60.0 or clock - mouse_moved_at > 60.0 or state != "idle" or pending != "" or brain.busy or focus_on:
			return
	var today := _day_str(0)
	var mn := int(bed_log.get(_day_str(-1), 0))
	if bed_said == today or mn < BED_LATE:
		return
	bed_said = today
	_save_settings()
	var n := _bed_late_n()
	_note("主人昨晚 %s才睡" % _bed_word(mn))
	if brain.has_key() and brain.ask("bed", _ctx() + "\n（早上见到主人了。主人昨晚 %s才离开电脑%s。关心一下他睡够了没、劝他今晚早点睡，一两句%s）" % [_bed_word(mn),
			"，最近五晚有 %d 晚熬过了零点半" % n if n >= 2 else "", "，语气担心一点" if n >= 3 else ""]):
		return
	var bo := _bed_offline()
	say_line = String(bo[0])
	say_act = String(bo[1]) if info["anims"].has(String(bo[1])) else "none"
	say_face = ""
	say_choices = bo[2]
	quiz_cur = "bed_ask" if not (bo[2] as Array).is_empty() else ""
	pending = "say"
	if selftest:
		print("%6.1f 秒  [作息：早上说昨晚] %s（%s）按钮 %s" % [test_t, say_line, say_act, say_choices])


func _week_key(back := 0) -> String:
	var wd := int(Time.get_datetime_dict_from_system()["weekday"])
	return _day_str(-((wd + 6) % 7) - back * 7)


func _week_roll() -> void:
	var k := _week_key()
	if String(week_stats.get("wk", "")) == k:
		return
	week_prev = week_stats if String(week_stats.get("wk", "")) == _week_key(1) else {}
	week_stats = {"wk": k, "t": 0.0}


func _week_line(w: Dictionary, last: bool) -> String:
	var a: Array = []
	for k in WEEK_WORDS:
		if int(w.get(k, 0)) > 0:
			a.append([int(w[k]), String(WEEK_WORDS[k]) % int(w[k])])
	a.sort_custom(func(x, y): return int(x[0]) > int(y[0]))
	var mins := int(float(w.get("t", 0.0)) / 60.0)
	if mins < 10 and a.is_empty():
		return ""
	var wd := String(w.get("wk", ""))
	var head := ("上周" if last else "这周") + ("（%s起）" % _md_word(wd.substr(wd.find("-") + 1)) if wd.count("-") == 2 else "")
	var line := head + ("主人陪了哈基米%s" % _fmt_mins(mins) if mins >= 10 else "")
	if not a.is_empty():
		line += ("，" if mins >= 10 else "主人") + "、".join(a.slice(0, 3).map(func(x): return x[1]))
	if not last and not week_prev.is_empty():
		var dm := mins - int(float(week_prev.get("t", 0.0)) / 60.0)
		if dm >= 30:
			line += "……比上周多陪了哈基米%s呢，嘿嘿" % _fmt_mins(dm)
	var bwn := _bed_week_n(1 if last else 0)
	if bwn >= 2:
		line += "……不过有 %d 个晚上熬过了零点半，要早点睡哦" % bwn
	return line + ("～这周也请多多关照！" if last else "～这一周也辛苦啦，主人！")


func _week_say() -> void:
	_week_roll()
	var line := _week_line(week_stats, false)
	if line == "":
		line = "这周才刚开始呢……还没什么可写的。主人要多陪陪哈基米哦～"
	_note("主人想听你这一周的小结")
	if brain.has_key() and state in ["idle", "talk", "look"] and brain.ask("week", _ctx() + "\n（主人想听你这一周的小结。程序数的：%s。用小日记的口吻说两三句，六十字以内）" % line):
		_think_wait()
		_show_bubble("…", 60.0)
		return
	_say_now(line, "memo" if info["anims"].has("memo") else "nod")
	bubble_left = maxf(bubble_left, line.length() * 0.3)
	if selftest:
		print("%6.1f 秒  [这一周] %s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])


const TIPS_SHY := {
	"chat": "……双击我一下，就可以跟我说话。",
	"dodge": "我挡到你的时候，用鼠标中键点我一下。我会让到另一边。",
	"meal": "不知道吃什么的时候，可以问我。我帮你想。",
	"story": "睡不着的时候，可以让我讲个故事。（右键「陪陪我」→ 讲个故事）",
	"countdown": "有重要的日子，可以告诉我「12月20号考试」。我帮你倒数。",
	"water": "喝了水可以跟我说「喝水了」。我帮你数今天喝了几杯。",
	"todo": "要做的事可以跟我说「帮我记一下：……」。我会记在本子上。",
	"birthday": "……你的生日是几月几号？跟我说「我的生日是几月几日」，我会记住。",
	"pat": "鼠标在我头上来回蹭……就是摸头。……只是说明一下。",
	"hold": "按住我不放的话……算、算是牵手。",
	"tickle": "在我身上滚滚轮会很痒。……请不要试。",
	"face": "脸……可以戳。不过请轻一点。",
	"circle": "鼠标绕着我的头转圈的话……我会晕。",
	"throw": "急着用屏幕的话，把我拎起来一甩就行。我不会生气。",
	"bubble": "我说话的时候，点一下气泡就可以直接回我。",
	"file": "把文件拖到我身上，我可以猜猜是什么。（只看名字）",
	"rps": "无聊的话，右键可以跟我猜拳。……我不会放水。",
	"follow": "右键勾上「跟着我走」，我就跟着你。",
	"hide": "右键「陪陪我」里有「捉迷藏」。我会躲到屏幕边上……请来找我。",
	"focus": "要学习、要忙的时候，右键「专注与提醒」→「陪我专心」。我在旁边，不出声。",
	"riddle": "右键「陪陪我」里有猜谜语。……我出的题不简单。",
	"fortune": "右键「陪陪我」→「今日运势」，我帮你抽一签。一天一次。",
	"feed": "右键有「投喂与送礼」……就是，可以给我吃的东西。",
	"diary": "右键点「哈基米的日记」，我把今天的日记念给你听。",
	"coax": "想被夸、不开心、要加油的时候，右键「陪陪我」里点一下。我在。",
}


func _tip_talk(force := false) -> bool:
	if not force and (clock - tip_at < 1500.0 or randf() > 0.35):
		return false
	var left: Array = []
	for k in TIPS:
		if tips_tried.has(k) or clock - float(tip_said.get(k, -1e9)) < 7200.0:
			continue
		if k == "rps" and rps_pop == null:
			continue
		left.append(k)
	if left.is_empty():
		return false
	var k: String = left[randi() % left.size()]
	tip_at = clock
	tip_said[k] = clock
	var tip_shy: bool = _lv_now() < COOL_LV and TIPS_SHY.has(k)
	talk_text = String(TIPS_SHY[k]) if tip_shy else String(TIPS[k][1])
	talk_face = "wink" if info["anims"].has("talk_wink") and not tip_shy else ""
	if selftest:
		print("%6.1f 秒  [小提示 %s] %s（还有 %d 条没试过）" % [test_t, k, talk_text, left.size()])
	return true


func _time_answer(text: String) -> Array:
	var t := Time.get_datetime_dict_from_system()
	var h := _hour()
	var wdn := int(t["weekday"])
	var wd: String = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"][wdn]
	if "生日" in text and RegEx.create_from_string("几|什么时候|哪天|记得").search(text) != null and not RegEx.create_from_string("你的生日|你生日|哈基米的生日").search(text):
		if birthday == "":
			return ["主人还没告诉过我呢……是几月几号呀？跟我说「我的生日是几月几日」就好～", "curious" if info["anims"].has("curious") else "none", ""]
		var left := 0
		while left < 370 and _md(left) != birthday:
			left += 1
		return ["主人的生日是%s！%s哈基米才不会忘呢～" % [_md_word(birthday), "就是今天！" if left == 0 else ("还有 %d 天，" % left if left < 370 else "")],
			"smug" if info["anims"].has("smug") else "none", ""]
	if RegEx.create_from_string("几点|什么时间|现在时间|多少点").search(text) != null:
		var tail := "该睡觉啦！" if h >= 23 or h < 5 else ("记得吃午饭哦～" if h in [11, 12] else ("快到饭点啦～" if h in [17, 18] else ""))
		return ["现在是 %d 点 %02d 分哦～%s" % [int(t["hour"]), int(t["minute"]), tail], "nod" if info["anims"].has("nod") else "none", ""]
	if RegEx.create_from_string("几号|几月几|什么日子|星期几|礼拜几|周几|哪一天|日期").search(text) != null:
		var line := "今天是 %d月%d日，%s～" % [int(t["month"]), int(t["day"]), wd]
		var hd := _holiday()
		var ct := _countdown_today()
		if not hd.is_empty():
			line += "还是%s哦！" % hd[0]
		elif ct != "":
			line += "是「%s」的日子哦！主人加油！" % ct
		elif wdn == 0 or wdn == 6:
			line += "周末要好好休息哦。"
		elif wdn == 5:
			line += "明天就是周末啦！"
		else:
			line += "离周末还有 %d 天～" % (6 - wdn)
		return [line, _jot_act(), ""]
	return []


func _offline_reply(text: String) -> Array:
	for i in COAX.size():
		if RegEx.create_from_string(String(COAX[i][1])).search(text) != null:
			var pk := _coax_pick(i)
			return [String(pk[0]), String(pk[1]) if info["anims"].has(String(pk[1])) else "none", String(pk[2]) if pk.size() > 2 else ""]
	var ta := _time_answer(text)
	if not ta.is_empty():
		return ta
	var p2 := _pick_two(text)
	if not p2.is_empty():
		return p2
	for oi in OFFLINE.size():
		var o: Array = OFFLINE[oi]
		if RegEx.create_from_string(String(o[0])).search(text) != null:
			var act := String(o[2])
			if act == "rps" and rps_pop == null:
				continue
			if act == "hide" and not info["anims"].has("peek_l"):
				act = "none"
			if not act in ["none", "come", "stroll", "follow", "rps", "sleep", "focus", "hide", "riddle", "fortune", "meal", "relax", "guess", "story", "jump", "skit"] and not info["anims"].has(act):
				act = "none"
			if act == "sleep" and not info["anims"].has("doze"):
				act = "none"
			var src: Array = o[1]
			var sk := String(o[0]).split("|")[0]
			var warm: bool = (sk == "喜欢你" and _lv_now() >= LIKE_LV) or (sk == "想你了" and _lv_now() >= MISS_LV)
			if _lv_now() < COOL_LV and OFFLINE_SHY.has(sk) and not warm:
				src = OFFLINE_SHY[sk][0]
				if OFFLINE_SHY[sk].size() > 1 and info["anims"].has(String(OFFLINE_SHY[sk][1])):
					act = String(OFFLINE_SHY[sk][1])
			var ls: Array = src.filter(func(x): return _lv_ok(String(x)))
			if ls.is_empty():
				ls = src
			return [String(ls[_bag_idx("off%d_%d" % [oi, ls.size()], ls.size())]), act, String(o[3]) if o.size() > 3 else ""]
	offline_n += 1
	if offline_n % 3 == 1:
		var pz: bool = brain.paused and brain.use != "" and brain._has(brain.use)
		return [brain_line("no_key_paused" if pz else "no_key"), "none", ""]
	return [brain_line("no_key_soft"), ["nod", "curious", "none"][randi() % 3], "happy"]


func _fmt_mins(mins: int) -> String:
	if mins < 60:
		return " %d 分钟" % mins
	var hh := mins / 60
	var mm := mins % 60
	var cn: String = ["", "一", "两", "三", "四", "五", "六", "七", "八", "九"][hh] if hh < 10 else " %d " % hh
	if mm < 8:
		return "%s个小时" % cn
	if mm >= 23 and mm <= 37:
		return "%s个半小时" % cn
	return " %d 小时 %d 分钟" % [hh, mm]


const HOLIDAYS := {
	"1-1": ["元旦", "新年快乐！今年也请主人多多关照～", "excited", "新的一年，主人有什么愿望吗？", "happy"],
	"2-14": ["情人节", "今天是情人节……主人有没有收到巧克力呀？", "shy", "情人节……哈基米也想送主人点什么呢。", "shy"],
	"3-8": ["妇女节", "今天是妇女节～哈基米也是女孩子哦！嘿嘿。", "wink", "妇女节……哈基米可以休息一天吗？……开玩笑的啦～", "wink"],
	"4-1": ["愚人节", "今天是愚人节～哈基米说的话可不一定是真的哦！", "smug", "……其实哈基米不是猫哦！……骗你的，会一点点，嘿嘿～", "smug"],
	"5-1": ["劳动节", "劳动节快乐！主人今天好好歇歇吧～", "happy", "放假了还在电脑前……主人也太努力了吧。", ""],
	"6-1": ["儿童节", "儿童节快乐！主人在哈基米眼里永远是小朋友哦～", "laugh", "儿童节要吃糖！……主人给我买吗？", "happy"],
	"10-1": ["国庆节", "国庆节快乐！假期要好好玩哦～", "excited", "国庆假期……主人有出去玩的打算吗？", "excited"],
	"10-31": ["万圣节", "不给糖就捣蛋！……嘿嘿，主人有糖吗？", "smug", "万圣节扮什么好呢……哈基米就扮小黑猫吧！……诶，好像跟平时差不多？", "happy"],
	"11-11": ["双十一", "今天是双十一～主人有没有买什么呀？", "curious", "双十一……主人的购物车是不是已经满了？", "smug"],
	"12-24": ["平安夜", "今天是平安夜～主人吃苹果了吗？要平平安安哦！", "happy", "平安夜……主人有什么心愿吗？", ""],
	"12-25": ["圣诞节", "圣诞快乐！哈基米的愿望是……一直陪在主人身边！", "love", "不知道圣诞老人今晚会不会来呢～", "happy"],
	"12-31": ["跨年夜", "今天是这一年的最后一天了……这一年谢谢主人一直陪着哈基米！", "bow", "今晚要一起跨年吗？哈基米会撑着不睡的！", "excited"],
}


const HOLIDAYS_SHY := {
	"1-1": ["新年快乐。今年也请多关照。", "新的一年……你有什么愿望吗？", "bow"],
	"2-14": ["今天是情人节……我、我只是确认一下日期。", "情人节……喵？跟我没关系吧。……大概。"],
	"3-8": ["今天是妇女节～猫猫也算在里面吧？", "妇女节……今天可以多睡一会儿吗？"],
	"4-1": ["今天是愚人节。我说的话……请照常相信。", "……其实我不怕黄瓜。……这句是假的。"],
	"5-1": ["劳动节快乐。今天请好好休息。", "放假了还在电脑前……太努力了。"],
	"6-1": ["儿童节快乐。……虽然我们都不是小孩子了。", "儿童节……可以吃糖吗？只是问问。"],
	"10-1": ["国庆节快乐。假期请好好玩。", "国庆假期……有出门的打算吗？"],
	"10-31": ["不给糖就……捣蛋。……抱歉，只是照着念了一遍。", "万圣节扮什么……我本来就有猫耳朵，不用扮啦。", "shy"],
	"11-11": ["今天是双十一。……买了什么吗？", "双十一……购物车是不是已经满了？"],
	"12-24": ["今天是平安夜。吃苹果了吗？……愿你平平安安。", "平安夜……你有什么心愿吗？"],
	"12-25": ["圣诞快乐。……我的愿望，先保密。", "圣诞老人今晚会来吗……猫也有礼物吗？", "happy"],
	"12-31": ["今天是今年最后一天了。……这段时间，谢谢你。", "今晚要跨年吗？……我也可以等到零点。"],
	"birthday": ["生日快乐。……我从早上就记着今天。", "生日快乐。今天想做什么都可以……我陪着。", "happy"],
}


func _day_note(t: Dictionary) -> String:
	var k := "%d-%d" % [t["month"], t["day"]]
	if k == birthday:
		return "主人的生日"
	if HOLIDAYS.has(k):
		return String(HOLIDAYS[k][0])
	return {1: "周一", 5: "周五", 6: "周六", 0: "周日"}.get(int(t["weekday"]), "")


func _day_line(t: Dictionary, h: int) -> Array:
	var today := "%d-%d-%d" % [t["year"], t["month"], t["day"]]
	if day_said == today:
		return []
	var k := "%d-%d" % [t["month"], t["day"]]
	var wd := int(t["weekday"])
	var c: Array = []
	if k == birthday and h >= 7 and h < 23:
		c = [["%d 点啦～今天是主人的生日！生日快乐～" % h, "excited"], ["叮咚～%d 点！今天你是寿星，想做什么都可以哦～" % h, "love"]][randi() % 2]
	elif HOLIDAYS.has(k) and h >= 7 and h < 23:
		var hol: String = HOLIDAYS[k][0]
		c = [["%d 点啦～今天是%s哦！%s" % [h, hol, "节日快乐～" if not hol.ends_with("夜") else "晚上有什么安排吗？"], "excited"],
			["叮咚～%d 点！今天是%s，要不要做点特别的事？" % [h, hol], "wink"]][randi() % 2]
	elif wd == 1 and h >= 7 and h <= 10:
		c = ["周一早上 %d 点～新的一周，一起加油吧！" % h, "excited"]
	elif wd == 5 and h >= 17 and h <= 20:
		c = ["周五 %d 点啦～周末就要到了！主人想做什么？" % h, "happy"]
	elif (wd == 6 or wd == 0) and h >= 8 and h <= 11:
		c = ["周末的 %d 点～今天不用上班吧？好好休息哦。" % h, "hum"]
	if not c.is_empty() and _lv_now() < COOL_LV:
		if k == birthday:
			c = ["%d 点了。……今天是你的生日。生日快乐。" % h, "happy"]
		elif HOLIDAYS.has(k):
			c = ["%d 点了。今天是%s。%s" % [h, HOLIDAYS[k][0], "节日快乐。" if not String(HOLIDAYS[k][0]).ends_with("夜") else "晚上有安排吗？"], "nod"]
		elif wd == 1:
			c = ["周一早上 %d 点。新的一周，请多指教。" % h, "bow"]
		elif wd == 5:
			c = ["周五 %d 点了。周末快到了……有什么打算吗？" % h, "curious"]
		else:
			c = ["周末的 %d 点。今天不用上班吧？请好好休息。" % h, "nod"]
	if not c.is_empty():
		day_said = today
	return c


const CHIME_HOUR := {
	9: [["九点啦～开始干活了吗？主人加油！", "thumbsup"], ["九点了～今天的第一杯水喝了吗？", "nod"], ["九点啦，今天要做的事，哈基米帮主人记着～", "memo"]],
	10: [["十点啦～上午过去一小半了哦！", "nod"], ["十点了，眼睛累不累？看看远处吧～", "please"], ["十点啦～专心的主人最帅了！", "thumbsup"]],
	11: [["十一点啦～快到午饭时间了！", "excited"], ["十一点了……哈基米的肚子先叫了。", "shy"], ["十一点啦，中午想吃什么，可以先想想了～", "think"]],
	12: [["十二点啦，主人吃午饭了吗？", "think"], ["午饭时间到～", "happy"], ["十二点！吃饭吃饭～别对着屏幕吃哦！", "excited"], ["中午啦，吃完饭眯一会儿也可以～", "nod"]],
	13: [["一点啦～吃完饭有点困吧？", "stretch"], ["一点了，下午也一起加油！", "thumbsup"], ["一点啦，饭后别马上坐着，站一会儿～", "please"]],
	14: [["两点啦……下午犯困的话，起来走两步吧～", "stretch"], ["两点了～来口茶提提神？", "tea"], ["两点啦，最难熬的时候……哈基米陪着主人！", "nod"]],
	15: [["三点啦～下午茶时间！", "tea"], ["三点了，吃点小零食吧～", "happy"], ["三点啦，休息五分钟再继续～", "please"]],
	16: [["四点啦～再坚持一下下！", "thumbsup"], ["四点了，今天的事做完多少啦？", "memo"], ["四点啦～太阳快下山了呢。", "curious"]],
	17: [["五点啦～快下班了吗？", "excited"], ["五点了，天快黑了呢～", "curious"], ["五点啦，今天也快结束了，主人辛苦啦～", "bow"]],
	18: [["六点啦～晚饭吃什么呢？", "think"], ["六点了，今天也辛苦啦。", "bow"], ["六点啦，晚饭别凑合哦～", "please"]],
	19: [["七点啦～吃过晚饭了吗？", "curious"], ["七点了，晚上想做点什么呢？", "think"], ["七点啦～晚上的时间是主人自己的哦！", "happy"]],
	20: [["八点啦～要不要放首歌放松一下？", "hum"], ["八点了，今天过得怎么样？", "curious"], ["八点啦，泡杯热茶慢慢喝吧～", "tea"]],
	21: [["九点啦～差不多可以收收心了。", "nod"], ["九点了，要洗澡的话差不多啦～", "nod"], ["九点啦，今天有什么开心的事吗？", "curious"]],
}


const CHIME_SHY := {
	9: [["九点整。……开始了吗？", "nod"], ["九点了。今天第一杯水喝了吗？", "nod"], ["九点整。今天也请多指教。", "bow"]],
	10: [["十点了。眼睛累的话，请看看远处。", "nod"], ["十点整。上午过去一小半了。", "nod"]],
	11: [["十一点了。快到午饭时间了。", "nod"], ["十一点整……中午吃什么，可以先想想。", "think"]],
	12: [["十二点了。请去吃午饭。", "nod"], ["十二点整。……别对着屏幕吃。", "please"]],
	13: [["一点了。饭后请站一会儿。", "nod"], ["一点整。下午也请加油。", "nod"]],
	14: [["两点了……困的话，起来走两步。", "stretch"], ["两点整。喝口水吧。", "nod"]],
	15: [["三点了。可以休息五分钟。", "nod"], ["三点整……是下午茶的时间。", "think"]],
	16: [["四点了。再坚持一下。", "nod"], ["四点整。今天的事，做完多少了？", "curious"]],
	17: [["五点了。天快黑了。", "curious"], ["五点整……今天辛苦了。", "bow"]],
	18: [["六点了。请去吃晚饭。", "nod"], ["六点整。晚饭别凑合。", "please"]],
	19: [["七点了。吃过晚饭了吗？", "curious"], ["七点整。晚上的时间是你自己的。", "nod"]],
	20: [["八点了。今天过得怎么样？", "curious"], ["八点整……可以放松一下了。", "nod"]],
	21: [["九点了。差不多可以收尾了。", "nod"], ["九点整。……今天有开心的事吗？", "curious"]],
}


func _chime_shy(h: int) -> Array:
	var a: Array
	if h < 5:
		a = [["已经 %d 点了……请去睡觉。" % h, "shake"], ["%d 点了。熬夜对身体不好。" % h, "shake"], ["%d 点了……明天还要早起吧。" % h, "please"]]
	elif h < 9:
		a = [["早上好。%d 点了。" % h, "nod"], ["%d 点了。记得吃早饭。" % h, "nod"], ["早。%d 点整。" % h, "wave"]]
	elif h >= 22:
		a = [["%d 点了。差不多该休息了。" % h, "nod"], ["%d 点了……我有点困了。" % h, "stretch"], ["%d 点整。今天就到这里吧。" % h, "please"]]
	elif CHIME_SHY.has(h) and (h in [12, 18] or randf() < 0.7):
		a = CHIME_SHY[h]
	else:
		a = [["%d 点整。" % h, "nod"], ["%d 点了。记得喝水。" % h, "nod"], ["%d 点了……要不要起来活动一下？" % h, "curious"]]
		return a[_bag_idx("chime_shy_gen", a.size())]
	return a[_bag_idx("chime_shy%d" % h, a.size())]


func _chime_line(h: int) -> Array:
	if _lv_now() < COOL_LV:
		return _chime_shy(h)
	var a: Array
	if h < 5:
		a = [["已经 %d 点了……主人该睡觉啦。" % h, "shake"], ["%d 点了哦，熬夜对身体不好～" % h, "cry"],
			["%d 点了……哈基米眼睛都睁不开了，主人也睡吧？" % h, "stretch"], ["%d 点啦……明天还要早起吧？快去睡！" % h, "pout"]]
	elif h < 9:
		a = [["早上好～%d 点啦！" % h, "wave"], ["%d 点了，新的一天也加油哦！" % h, "excited"],
			["早～%d 点啦，记得吃早饭哦！" % h, "nod"], ["%d 点啦～一早就见到主人，好开心！" % h, "happy"]]
	elif h >= 22:
		a = [["%d 点了，差不多该休息啦～" % h, "nod"], ["%d 点啦……我有点困了……" % h, "stretch"],
			["%d 点了……今天就到这里吧？" % h, "please"], ["%d 点啦，要睡的话，哈基米说晚安～" % h, "bow"]]
	elif CHIME_HOUR.has(h) and (h in [12, 18] or randf() < 0.7):
		a = CHIME_HOUR[h]
	else:
		a = [["叮咚～%d 点啦！" % h, "nod"], ["%d 点了，记得喝口水哦。" % h, "nod"], ["%d 点啦～要不要起来活动一下？" % h, "curious"],
			["%d 点了哦～♪" % h, "hum"]]
		return a[_bag_idx("chime_gen", a.size())]
	return a[_bag_idx("chime%d" % h, a.size())]


func _on_files_dropped(files: PackedStringArray) -> void:
	if files.is_empty() or not state in ["idle", "talk", "look", "walk", "turn", "sleep"]:
		return
	var names: Array = []
	for f in files:
		names.append(String(f).get_file())
	gift_name = "、".join(names.slice(0, 3)) + ("……一共 %d 个" % names.size() if names.size() > 3 else "")
	_note("主人把文件拖给了你（%s）" % gift_name)
	if selftest:
		print("%6.1f 秒  [拖文件给她] %s" % [test_t, gift_name])
	var asked: bool = brain.has_key() and brain.ask("gift", _ctx() + "\n（主人把文件拖到了你身上，文件名：%s）" % gift_name)
	if not asked:
		var g := _gift_canned(files)
		say_line = g[0]
		say_act = g[1] if info["anims"].has(g[1]) else ("excited" if info["anims"].has("excited") else "happy")
	if info["anims"].has("surprise"):
		_request("react", "surprise")
		if state == "react":
			_show_bubble(["诶！？给我的吗？", "哇！这是什么？", "诶诶！？"][randi() % 3], 2.0)
	elif not asked and state == "idle":
		pending = "say"


const GIFT_KINDS := [
	[["png", "jpg", "jpeg", "gif", "webp", "bmp", "heic"], "love", ["是照片呀～主人拍得真好看！", "图片！……嘿嘿，我会好好收着的～"]],
	[["mp3", "flac", "wav", "ogg", "m4a", "aac"], "hum", ["是歌！我可以跟着哼吗？♪", "音乐～主人喜欢的歌我也想听！"]],
	[["mp4", "mkv", "avi", "mov", "webm"], "excited", ["是视频！要一起看吗？", "视频～是好看的吗？好期待！"]],
	[["doc", "docx", "pdf", "txt", "md", "xls", "xlsx", "ppt", "pptx", "epub"], "read", ["是文件呀……我帮主人看看～", "嗯嗯……字好多，我慢慢读～"]],
	[["py", "gd", "js", "ts", "cpp", "c", "h", "cs", "java", "go", "rs", "json", "html", "css"], "think", ["是代码！……虽然看不懂，主人好厉害～", "唔……这些符号是什么咒语吗？"]],
	[["zip", "rar", "7z", "tar", "gz"], "curious", ["好重的包裹！里面装了什么呀？", "压缩包～要我帮主人拆开吗？"]],
	[["exe", "msi", "bat", "cmd", "ps1"], "shake", ["这、这个是程序吧？我不会乱点的！", "诶……这个交给我会不会有点危险……"]],
]


func _gift_canned(files: PackedStringArray) -> Array:
	var f := String(files[0])
	if DirAccess.dir_exists_absolute(f):
		return [["一整个文件夹！主人要我帮忙整理吗？", "文件夹！……哈基米最喜欢钻箱子了，这个也算箱子吧？"][randi() % 2], "duster" if info["anims"].has("duster") else "curious"]
	var ext := f.get_extension().to_lower()
	for k in GIFT_KINDS:
		if ext in k[0]:
			return [String(k[2][randi() % k[2].size()]), String(k[1])]
	return [gift_line_canned(), "excited"]


func gift_line_canned() -> String:
	return ["「%s」……嘿嘿，收下啦～谢谢主人！", "是「%s」呀～我会好好保管的！", "「%s」？虽然看不懂……但是好开心～"][randi() % 3] % gift_name


const SCREEN_CYCLE := 420
const SCREEN_ID := 400
const REMIND_PRESETS := [[10, "10 分钟后喝水", "主人，十分钟到啦～起来喝口水吧！"], [20, "20 分钟后歇歇眼睛", "主人，看看远处、眨眨眼睛～歇一下下！"],
	[25, "25 分钟番茄钟", "番茄钟到点啦！主人辛苦了，休息五分钟吧～"], [60, "1 小时后起来活动", "坐了一个小时啦，站起来伸个懒腰吧！"]]


func _fill_mood_item() -> void:
	var w := _mood_word().get_slice("（", 0)
	var t := "哈基米：%s%s · 亲密 Lv.%d（%d/%d）" % [w, " ♪" if mood >= 80.0 else "", bond_lv, _bond_pts(), _bond_need(bond_lv + 1)]
	menu.set_item_text(menu.get_item_index(25), t)


func _mood_report() -> String:
	var w := _mood_word().get_slice("（", 0)
	var t := "哈基米现在" + w
	if mood >= 80.0:
		t += " ♪"
	if today_t >= 600.0:
		t += "　今天陪了主人%s" % _fmt_mins(int(today_t / 60.0))
	if focus_n > 0:
		t += "　专心了 %d 轮" % focus_n
	if bond_day == today_day and bond_today > 0:
		t += "　今天亲密度 +%d" % bond_today
	if rps_score[0] + rps_score[1] + rps_score[2] > 0:
		t += "　猜拳 %d : %d" % [rps_score[0], rps_score[1]]
	if _fortune_today():
		t += "　今天%s" % fortune[1]
	return t.replace("　", "，") + "～"


func _fill_ai_item() -> void:
	var i := menu.get_item_index(257)
	var nm: String = BRAIN.NAMES.get(brain.use, "")
	var ok: bool = brain.use != "" and brain._has(brain.use)
	menu.set_item_text(i, ("AI 对话（%s）" % nm) if ok else "AI 对话（还没接上）")
	menu.set_item_checked(i, ok and not brain.paused)
	menu.set_item_disabled(i, not ok)
	for cid in [225, 226, 227]:
		clip_menu.set_item_disabled(clip_menu.get_item_index(cid), not ok or brain.paused)


func _fill_focus_menu() -> void:
	_fill_remind_menu()
	var left := maxi(1, ceili((focus_until - clock) / 60.0))
	menu.set_item_text(menu.get_item_index(26), "专注与提醒（专心中，还剩 %d 分钟）" % left if focus_on else "专注与提醒")


func _fill_remind_menu() -> void:
	remind_menu.clear()
	var fl := maxi(1, ceili((focus_until - clock) / 60.0))
	if focus_on:
		remind_menu.add_item("结束专心（还剩 %d 分钟）" % fl, 29)
	else:
		remind_menu.add_item("陪我专心 25 分钟", 27)
		remind_menu.add_item("陪我专心 45 分钟", 28)
	remind_menu.add_separator()
	var w := int(day_stats.get("water", 0))
	remind_menu.add_item("我喝了一杯水" + ("（今天第 %d 杯）" % (w + 1) if w > 0 else ""), 59)
	remind_menu.add_separator("提醒我")
	for i in REMIND_PRESETS.size():
		if not String(REMIND_PRESETS[i][1]).contains("番茄钟"):
			remind_menu.add_item(REMIND_PRESETS[i][1], 60 + i)
	remind_menu.add_item("记个倒数日…", 54)
	var spt: Array = spend_log.get(_day_str(0), [])
	if not spt.is_empty():
		remind_menu.add_separator("今天花了 %s 元（点一笔划掉）" % _money(_spend_day(_day_str(0))))
		for i in range(maxi(0, mini(spt.size(), 15) - 5), mini(spt.size(), 15)):
			remind_menu.add_item("%s　%s 元" % [String(spt[i][0]), _money(float(spt[i][1]))], 270 + i)
	if not reminders.is_empty():
		remind_menu.add_separator("还没到的提醒（点了取消）")
		for i in mini(reminders.size(), 5):
			var t := String(reminders[i][1])
			remind_menu.add_item("%s　%s" % [_fmt_due(float(reminders[i][0])), t.left(16) + ("…" if t.length() > 16 else "")], 70 + i)
		remind_menu.add_item("全部取消", 69)
	if not countdowns.is_empty():
		remind_menu.add_separator("倒数日（点了划掉）")
		for i in mini(countdowns.size(), 5):
			var left := int(countdowns[i][1]) - _today_dn()
			remind_menu.add_item("%s：%s（%s）" % [countdowns[i][0], "就是今天！" if left == 0 else "还有 %d 天" % left, _dn_word(int(countdowns[i][1]))], 46 + i)
	if not todos.is_empty():
		remind_menu.add_separator("待办（做完了点一下划掉）")
		for i in mini(todos.size(), 8):
			var t := String(todos[i][0])
			remind_menu.add_item("□ " + t.left(16) + ("…" if t.length() > 16 else ""), 80 + i)
	var hid := maxi(0, spt.size() - 5) + maxi(0, reminders.size() - 5) + maxi(0, todos.size() - 8)
	if hid > 0:
		remind_menu.add_item("全部念给我听（还有 %d 条没列出来）" % hid, 264)


func _read_all() -> void:
	var parts: Array = []
	if not reminders.is_empty():
		parts.append("还没到的提醒：" + "、".join(PackedStringArray(reminders.map(func(r): return "%s %s" % [_fmt_due(float(r[0])), String(r[1])]))) + "。")
	if not todos.is_empty():
		parts.append("待办：" + "、".join(PackedStringArray(todos.map(func(t): return String(t[0])))) + "。")
	if not countdowns.is_empty():
		parts.append("倒数日：" + "、".join(PackedStringArray(countdowns.map(func(c): return "%s还有 %d 天" % [String(c[0]), int(c[1]) - _today_dn()]))) + "。")
	var spt: Array = spend_log.get(_day_str(0), [])
	if not spt.is_empty():
		parts.append("今天的账：" + "、".join(PackedStringArray(spt.map(func(x): return "%s %s 元" % [String(x[0]), _money(float(x[1]))]))) + "，一共 %s 元。" % _money(_spend_day(_day_str(0))))
	say_line = ("我看看小本本……" + "".join(PackedStringArray(parts))) if not parts.is_empty() else "小本本上是空的哦～"
	say_act = _jot_act()
	say_face = ""
	say_choices = []
	quiz_cur = ""
	_say_soon()


func _add_reminder(secs: float, text: String) -> String:
	var due := Time.get_unix_time_from_system() + clampf(secs, 10.0, 86400.0)
	reminders.append([due, text])
	reminders.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	while reminders.size() > 12:
		reminders.pop_back()
	_save_settings()
	if selftest:
		print("%6.1f 秒  [记下提醒] %s：%s（一共 %d 个）" % [test_t, _fmt_due(due), text, reminders.size()])
	return _fmt_due(due)


func _on_brain_remind(minutes: int, text: String) -> void:
	_add_reminder(minutes * 60.0, text)


func _fmt_due(unix: float) -> String:
	var bias := int(Time.get_time_zone_from_system().get("bias", 0))
	var d := Time.get_datetime_dict_from_unix_time(int(unix) + bias * 60)
	return "%02d:%02d" % [d["hour"], d["minute"]]


func _journal_now() -> void:
	if not brain.has_key():
		_say_now("要接上大脑，哈基米才能自己写日记呢……（设置 → AI 模型）", "shy")
		return
	if brain.journal_busy:
		_say_now("在写了。别催。", _jot_act() if _jot_act() != "none" else "nod")
		return
	var done := String(diary_by.get(today_day, "")) == "brain"
	if done and journal_n >= 0 and day_log.size() <= journal_n and brain.memory.is_empty():
		_say_now("今天的已经写好啦～后来也没有新的事要补。", "nod")
		return
	_note("主人让你现在就写今天的日记")
	journal_day = today_day
	journal_fold = _pool_job()
	journal_try_at = clock
	if not brain.journal(today_day, _journal_material(today_day, true) + _pool_text(journal_fold)):
		_say_now("唔……本子没翻开，待会儿再试试？", "think")
		return
	journal_n = day_log.size()
	journal_fails = 0
	_say_now("嗯，把后来的事也补进去～" if done else "好～那我现在就把今天的事都写下来！", _jot_act() if _jot_act() != "none" else "nod")
	if selftest:
		print("%6.1f 秒  [现在写日记] %s（重写 %s；这次%s）" % [test_t, bubble_label.text, done, _pool_word(journal_fold)])


func _jot_act() -> String:
	return "memo" if info["anims"].has("memo") else ("nod" if info["anims"].has("nod") else "none")


func _on_brain_remembered(text: String) -> void:
	_mood(2.0, "主人告诉她：" + text)
	memo_next = true


func _todo_find(t: String) -> int:
	if t == "":
		return -1
	for i in todos.size():
		var s := String(todos[i][0])
		if s == t or s.contains(t) or t.contains(s):
			return i
	for i in todos.size():
		var s := String(todos[i][0])
		for j in maxi(s.length() - 1, 0):
			var w := s.substr(j, 2)
			if not w in ["今天", "明天", "后天", "周末", "晚上", "下午", "上午", "早上", "完了", "一下", "一个", "东西", "事情", "记得"] and t.contains(w):
				return i
	return -1


func _on_brain_todo_add(t: String) -> void:
	if _todo_find(t) >= 0:
		return
	_todo_add(t)
	memo_next = true


func _on_brain_feel(d: int) -> void:
	_mood(float(d), "主人的话让她%s" % ("开心" if d > 0 else "难过"))
	if d <= -4:
		hurt_at = clock
		_note("主人说了让你难过的话")
	if d <= -7:
		sulk_next = true


func _on_brain_countdown(nm: String, md: String) -> void:
	var p := md.split("-")
	var mo := int(p[0]) if p.size() == 2 else 0
	var d := int(p[1]) if p.size() == 2 else 0
	if mo < 1 or mo > 12 or d < 1 or d > [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31][mo - 1]:
		return
	var dn := _dn_of(mo, d)
	for c in countdowns:
		if int(c[1]) == dn and (String(c[0]).contains(nm) or nm.contains(String(c[0]))):
			return
	_countdown_add(nm, dn)
	memo_next = true


func _on_brain_todo_finish(t: String) -> void:
	var i := _todo_find(t)
	if i >= 0:
		_todo_done(i, true)


func _on_mem_menu(id: int) -> void:
	var t: String = brain.forget_one(id - 300)
	if t == "":
		return
	if t.length() > 14:
		t = t.left(14) + "…"
	_say_here(String(["好～「%s」这件，哈基米忘掉啦。", "嗯……「%s」，忘掉了哦。"][randi() % 2]) % t, "nod" if info["anims"].has("nod") else "none")
	if selftest:
		print("%6.1f 秒  [忘掉一件] %s（还记得 %d 件）" % [test_t, t, brain.memory.size()])


func _memory_line() -> String:
	if brain.memory.is_empty():
		if diary_by.values().has("brain"):
			return "你跟我说过的事，我都好好写进日记里啦～"
		return "唔……你还没跟我说过自己的事呢。"
	var parts: Array = []
	for m in brain.memory.slice(-3):
		var t := String(m["s"]).trim_suffix("。")
		parts.append(t.trim_prefix("主人").trim_prefix("的") if t.begins_with("主人") and t.length() > 3 else t)
	var more := "，还有好多～" if brain.memory.size() > 3 else "～"
	return "我记得哦：主人" + "；".join(parts) + more


func _say_now(line: String, act: String) -> void:
	if state in ["idle", "talk", "look"]:
		_react(act if info["anims"].has(act) else "wave", line, state != "idle")
	elif state == "sleep":
		_wake_say(line, act)
	else:
		_show_bubble(line, 3.0)


func _wake_say(line: String, act: String) -> void:
	say_line = line
	say_act = act if info["anims"].has(act) else "wave"
	say_face = ""
	say_choices = []
	_wake()


func _remind_check(delta: float) -> void:
	if reminders.is_empty():
		return
	var late := Time.get_unix_time_from_system() - float(reminders[0][0])
	if late < 0.0:
		remind_late = 0.0
		return
	if clock - mouse_moved_at > 600.0:
		return
	remind_late += delta
	match state:
		"idle":
			if pending == "":
				_remind_fire(late)
		"walk":
			if pending == "":
				hide_phase = ""
				pending = "stop"
		"hide":
			if hide_phase in ["wait", "slide_in", "peek", "peek_out", "slide_out"]:
				_hide_found(true)
		"sleep":
			_wake(false)
		"look":
			if gaze_on:
				if remind_late > 1.0:
					gaze_out = true
			elif pending == "" and remind_late > 1.0 and String(sprite.animation) == "look_" + look_side:
				_play_cross("look_%s_out" % look_side)
		_:
			if remind_late > 20.0 and not state in ["listen", "think"]:
				_remind_fire(late, true)


func _remind_fire(late: float, bubble_only := false) -> void:
	var r: Array = reminders.pop_front()
	remind_late = 0.0
	_save_settings()
	var text := String(r[1])
	if late > 120.0:
		text += "（晚了 %d 分钟～）" % int(late / 60.0)
	_note("到点提醒了主人：" + String(r[1]))
	if selftest:
		print("%6.1f 秒  [到点提醒] %s（状态 %s）" % [test_t, text, state])
	if bubble_only:
		_show_bubble(text, maxf(8.0, text.length() * 0.35))
		return
	say_line = text
	say_act = "wave" if info["anims"].has("wave") else "none"
	if info["anims"].has("tea") and RegEx.create_from_string("喝水|喝口水|喝茶|喝点|休息|歇").search(String(r[1])) != null:
		say_act = "tea"
	remind_hold = true
	pending = "say"


func _on_master_back(away: float) -> void:
	var mins := int(away / 60.0)
	var aw := _away_word()
	away_log = []
	var gk := int(going[0]) if not going.is_empty() and clock - float(going[1]) < 14400.0 else -1
	going = []
	_note("主人离开电脑 %d 分钟，刚回来" % mins)
	if selftest:
		print("%6.1f 秒  [主人回来了] 离开 %d 分钟，她在 %s" % [test_t, mins, state])
	if not state in ["idle", "sleep", "talk", "look"] or pending != "" or say_line != "":
		return
	var asked: bool = brain.has_key() and brain.ask("back", _ctx() + "
（主人离开电脑 %d 分钟，刚回来%s%s）" % [mins, "。主人不在的时候你%s，可以顺口说说" % aw if aw != "" else "",
		"。主人走之前说去%s了，迎接时顺口问问怎么样" % GOING[gk][2] if gk >= 0 and not loc_off.has("going") else ""])
	if not asked:
		say_line = brain_line("welcome_back")
		if aw != "":
			say_line = String(["欢迎回来，主人！刚才哈基米%s……嘿嘿，有点想主人了。" if _lv_now() >= MISS_LV else "欢迎回来，主人！刚才哈基米%s……嘿嘿。",
				"主人回来啦！主人不在的时候，哈基米%s哦～", "啊，主人！哈基米刚才%s……才、才没有一直在等主人呢！"][randi() % 3]) % aw
		if selftest:
			print("%6.1f 秒    不在时做了：%s → %s" % [test_t, aw, say_line])
		say_act = "wave" if info["anims"].has("wave") else "none"
		if gk >= 0:
			var gb: Array = GOING[gk][5]
			if _lv_now() < COOL_LV and GOING_SHY.has(String(GOING[gk][0])):
				gb = GOING_SHY[String(GOING[gk][0])][1]
			say_line = String(gb[_bag_idx("go_back%d" % gk, gb.size())])
			say_act = String(GOING[gk][6]) if info["anims"].has(String(GOING[gk][6])) else say_act
	if state == "sleep":
		_wake(false)
	elif not asked:
		if state == "idle":
			pending = "say"
		else:
			_act(true)


func _walk_to_mouse() -> bool:
	var dx := float(_mouse().x) - (pos.x + WIN_W * 0.5 * s)
	var brake := (walk_speed * _half_frames() / _side_fps() * 0.5 + (_dx_sum(_side_anim("_stop")) if side else 0.0)) * s
	if absf(dx) - brake < 150.0 * s:
		return false
	if selftest:
		print("%6.1f 秒  [走到鼠标那边] 差 %.0f 像素（扣掉停步 %.0f）" % [test_t, dx, brake])
	return _plan_walk(1 if dx > 0.0 else -1, absf(dx) - brake)


func _circle_check(delta: float) -> void:
	if not info["anims"].has("dizzy") or head_box.size == Vector2.ZERO or pressed or sprite.flip_h:
		circ_on = false
		return
	circ_ang *= exp(-delta / 2.0)
	var d := Vector2(_mouse()) - (pos + sprite.position + head_box.get_center() * s)
	var r := d.length()
	if r < 40.0 * s or r > 360.0 * s:
		circ_on = false
		return
	var a := d.angle()
	if circ_on:
		circ_ang += wrapf(a - circ_last, -PI, PI)
	circ_last = a
	circ_on = true
	if absf(circ_ang) > 3.0 * PI and clock > circ_cool and state in ["idle", "talk", "look"] and pending == "":
		circ_ang = 0.0
		circ_cool = clock + 8.0
		_note("主人拿鼠标绕着你的头画圈圈，把你转晕了")
		_request("react", "dizzy")


func _parse_remind(text: String) -> Array:
	var t := text.strip_edges()
	if RegEx.create_from_string("提醒|叫我|喊我|叫醒我").search(t) == null:
		return []
	var num := "[0-9]+|[零一二两三四五六七八九十百]+"
	var secs := -1.0
	var when := ""
	var cut := ""
	var m := RegEx.create_from_string("((?:%s)\\s*个?\\s*半?|半)\\s*个?\\s*(分钟|分|小时|钟头|刻钟|秒钟|秒)\\s*(半)?\\s*(以后|之后|后)?" % num).search(t)
	var ma := RegEx.create_from_string("(早上|上午|中午|下午|傍晚|晚上|今晚)?\\s*(%s)\\s*[点:：时]\\s*(半|[0-9]{1,2}|[零一二三四五六七八九十]+)?\\s*分?" % num).search(t)
	if ma != null and (m == null or ma.get_start() <= m.get_start()):
		m = null
	if m != null:
		var g := m.get_string(1)
		var nn := g.replace("个", "").replace("半", "").strip_edges()
		var n := _cn_num(nn) if nn != "" else 0.0
		if g.contains("半") or m.get_string(3) != "":
			n += 0.5
		var u := m.get_string(2)
		secs = n * (3600.0 if u in ["小时", "钟头"] else (900.0 if u == "刻钟" else (1.0 if u.begins_with("秒") else 60.0)))
		cut = m.get_string()
		when = cut.trim_suffix("以后").trim_suffix("之后").trim_suffix("后").strip_edges() + "后"
	else:
		m = ma
		if m == null:
			return []
		var h := int(_cn_num(m.get_string(2)))
		var mi := 30 if m.get_string(3) == "半" else (int(_cn_num(m.get_string(3))) if m.get_string(3) != "" else 0)
		if h > 23 or mi > 59:
			return []
		var pm := m.get_string(1) in ["下午", "傍晚", "晚上", "今晚"]
		if (pm and h < 12) or (m.get_string(1) == "中午" and h < 6):
			h += 12
		var now := Time.get_datetime_dict_from_system()
		var cur := int(now["hour"]) * 60 + int(now["minute"])
		var tgt := h * 60 + mi
		if tgt <= cur and m.get_string(1) == "" and h < 12 and tgt + 720 > cur:
			tgt += 720
		elif tgt <= cur:
			tgt += 1440
		secs = (tgt - cur) * 60.0 - float(now["second"])
		cut = m.get_string()
		when = "%02d:%02d" % [(tgt / 60) % 24, tgt % 60]
	if secs <= 0.0:
		return []
	var what := t.replace(cut, "")
	what = RegEx.create_from_string("请|帮我|麻烦|你|一下|记得|提醒我|提醒|叫醒我|叫我|喊我|以后|之后|到时候|的时候|再|吧|哦|呀|啊|呢|嗯|好吗|可以吗|^过|^后|[～~!！。，,？?\\s]").sub(what, "", true)
	var line := "主人，%s到啦～%s" % [when.trim_suffix("后") if when.ends_with("后") else when + " ", ("该%s咯！" % what) if what != "" else "说好的叫你哦！"]
	var ok := "好～%s叫你%s！" % [when if when.ends_with("后") else when + " ", what]
	return [secs, line, ok]


func _cn_num(x: String) -> float:
	if x.is_valid_int():
		return float(x.to_int())
	var dig := {"零": 0, "一": 1, "二": 2, "两": 2, "三": 3, "四": 4, "五": 5, "六": 6, "七": 7, "八": 8, "九": 9}
	var total := 0
	var cur := 0
	for ch in x:
		if dig.has(ch):
			cur = dig[ch]
		elif ch == "十":
			total += (cur if cur > 0 else 1) * 10
			cur = 0
		elif ch == "百":
			total += (cur if cur > 0 else 1) * 100
			cur = 0
	return float(total + cur)


func _input(event: InputEvent) -> void:
	if (ask_box.visible or chat_box.visible or focus_box.visible or choice_box.visible) and bubble.visible and event is InputEventMouse \
			and Rect2(bubble.position, bubble.size).has_point((event as InputEventMouse).position):
		pressed = false
		return
	if event is InputEventKey and (event as InputEventKey).pressed and (event as InputEventKey).keycode == KEY_ESCAPE \
			and state == "listen":
		_close_listen()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and (event as InputEventKey).pressed and state == "listen":
		listen_left = 40.0
		var kc := (event as InputEventKey).keycode
		if (kc == KEY_UP or kc == KEY_DOWN) and not chat_edit.has_ime_text() and _said_step(kc == KEY_UP):
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				pressed = true
				dbl_click = mb.double_click
				press_bubble = bubble.visible and Rect2(bubble.position, bubble.size).has_point(mb.position)
				press_at = _mouse()
				press_t = clock
				held = 0
				grab_offset = press_at - Vector2i(pos)
			else:
				if state == "grab" or state == "drag":
					_release()
				elif pressed and press_bubble:
					_reply_bubble()
				elif pressed and held > 0:
					_unhold()
				elif pressed and dbl_click:
					_double_click()
				elif pressed:
					_poke()
				pressed = false
				dbl_click = false
		elif mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			_tickle()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_MIDDLE:
			_middle_click()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			if mb.shift_pressed:
				_menu_popup()
			else:
				_panel_summon()
	elif event is InputEventMouseMotion and pressed and state != "grab" and state != "drag" and state != "fall":
		if Vector2(_mouse() - press_at).length() > 10.0 * s:
			_start_drag()
	elif event is InputEventMouseMotion and not pressed:
		_pat_motion((event as InputEventMouseMotion).position)


func _pat_motion(p: Vector2) -> void:
	if head_box.size == Vector2.ZERO or not (state in ["idle", "talk", "look", "pat", "sulk"]) or sprite.flip_h:
		return
	var l := (p - sprite.position) / s
	if not head_box.has_point(l):
		pat_dir = 0
		pat_travel = 0.0
		pat_last_x = l.x
		return
	var dx := l.x - pat_last_x
	pat_last_x = l.x
	if absf(dx) < 0.5:
		return
	var d := 1 if dx > 0.0 else -1
	if d == pat_dir:
		pat_travel += absf(dx)
	else:
		if pat_dir != 0 and pat_travel >= 12.0:
			_pat_stroke()
		pat_dir = d
		pat_travel = absf(dx)


func _look_dir() -> String:
	if head_box.size == Vector2.ZERO or not (info["anims"].has("look_l") or _has_gaze()):
		return ""
	var d := Vector2(_mouse()) - (pos + sprite.position + head_box.get_center() * s)
	if absf(d.x) > 420.0 * s or d.y < -320.0 * s or d.y > 300.0 * s:
		return ""
	if absf(d.x) < (head_box.size.x * 0.5 + 40.0) * s:
		return ""
	return "l" if d.x < 0.0 else "r"


func _start_look(ld: String) -> void:
	look_side = ld
	look_seen = 0.0
	look_away = 0.0
	look_end = clock + randf_range(4.0, 8.0)
	look_starts.append(clock)
	_set_state("look")
	if _has_gaze():
		look_end = clock + randf_range(7.0, 14.0)
		gaze_on = true
		gaze_out = false
		gaze = Vector2.ZERO
		gaze_t = 0.0
		gaze_blink = randf_range(1.5, 3.5)
		gaze_cells.clear()
		_play_cross("gaze")
		sprite.pause()
		sprite.frame = _gaze_frame()
		return
	_play_cross("look_%s_in" % ld)


func _has_gaze() -> bool:
	return not no_gaze and info["anims"].has("gaze") and (info["anims"]["gaze"] as Dictionary).has("grid")


func _gaze_frame() -> int:
	var g: Array = info["anims"]["gaze"]["grid"]
	var nx := int(g[0])
	var ny := int(g[1])
	var nb := int(g[2])
	var ix := clampi(roundi((gaze.x + 1.0) * 0.5 * float(nx - 1)), 0, nx - 1)
	var iy := clampi(roundi((gaze.y + 1.0) * 0.5 * float(ny - 1)), 0, ny - 1)
	var br := 0.5 if gaze_out else 0.5 + 0.5 * sin(TAU * gaze_t / 3.2)
	var ib := clampi(roundi(br * float(nb - 1)), 0, nb - 1)
	var shut := 0
	if not gaze_out and gaze_t >= gaze_blink:
		shut = 1
		if gaze_t >= gaze_blink + 0.13:
			shut = 0
			gaze_blink = gaze_t + randf_range(2.2, 4.8)
	gaze_cells[ix + iy * nx] = true
	return ((shut * nb + ib) * ny + iy) * nx + ix


func _gaze_step(delta: float) -> void:
	if String(sprite.animation) != "gaze":
		gaze_on = false
		return
	gaze_t += delta
	var d := Vector2(_mouse()) - (pos + sprite.position + head_box.get_center() * s)
	if settle_anim != "":
		gaze_out = true
	elif not gaze_out:
		var near := absf(d.x) <= GAZE_FAR.x * s and absf(d.y) <= GAZE_FAR.y * s
		look_away = 0.0 if near else look_away + delta
		if state != "look" or pending != "" or look_away > 0.5 or clock > look_end:
			look_starts = look_starts.filter(func(x): return clock - float(x) < 120.0)
			look_cool = clock + (randf_range(12.0, 25.0) if clock > look_end else 2.5) + (20.0 if look_starts.size() >= 3 else 0.0)
			gaze_out = true
			if selftest and not test_soak:
				print("%6.1f 秒    视线转回正中（%s）：这一回头转过 %d 格，现在 (%.2f, %.2f)" % [test_t,
					"看腻了" if clock > look_end else ("鼠标走了" if look_away > 0.5 else "有别的事"), gaze_cells.size(), gaze.x, gaze.y])
	var target := Vector2.ZERO
	if not gaze_out:
		target = Vector2(clampf(d.x / (GAZE_REACH.x * s), -1.0, 1.0), clampf(-d.y / (GAZE_REACH.y * s), -1.0, 1.0))
		target += Vector2(0.05 * sin(gaze_t * 0.83), 0.07 * sin(gaze_t * 0.57 + 1.3))
	gaze = gaze.lerp(target, 1.0 - exp(-delta * (24.0 if settle_anim != "" else (9.0 if gaze_out else 7.0))))
	var f := _gaze_frame()
	if f != sprite.frame:
		sprite.frame = f
		if String(sprite.animation) != "gaze":
			gaze_on = false
			return
	if gaze_out and settle_anim == "" and sprite.frame in _anim()["rest"]:
		gaze_on = false
		if state == "look":
			_to_idle()
		else:
			_play(_idle_anim())


func _pat_sleep_secs() -> float:
	var h := _hour()
	return 8.0 if h >= 23 or h < 6 else 12.0


func _pat_stroke() -> void:
	pat_strokes.append(clock)
	while pat_strokes.size() > 0 and clock - float(pat_strokes[0]) > 1.5:
		pat_strokes.pop_front()
	if state == "pat":
		if not pat_sleepy:
			pat_until = clock + 1.0
	elif state == "sulk":
		if pat_strokes.size() >= 3:
			pat_strokes.clear()
			_note("被主人摸了头")
			_sulk_end("pat")
	elif pat_strokes.size() >= 3 and not _lv_gate(PAT_WARM_LV) and (info["anims"].has("jolt_shy") or info["anims"].has("surprise") or info["anims"].has("tail_jolt")):
		_start_pat_cold()
	elif pat_strokes.size() >= 3 and info["anims"].has("pat"):
		_start_pat()


func _start_pat() -> void:
	pending = ""
	pat_until = clock + 1.0
	pat_since = clock
	pat_sleepy = false
	var from_look := state == "look"
	_set_state("pat")
	if from_look:
		_play_cross("pat_in")
	else:
		_play_settled("pat_in")
	_show_bubble(_pat_word(), 2.6)
	_note("被主人摸了头")
	if selftest:
		print("%6.1f 秒    摸头：%s" % [test_t, bubble_label.text])


func _start_pat_cold() -> void:
	pending = ""
	pat_strokes.clear()
	var from_look := state == "look"
	_set_state("react")
	if info["anims"].has("jolt_shy"):
		pat_cold = 2
		react_anim = "jolt_shy"
	else:
		pat_cold = 1 if info["anims"].has("surprise") else 2
		react_anim = "surprise" if pat_cold == 1 else "tail_jolt"
		_preload("tail_jolt")
	if from_look:
		_play_cross(react_anim)
	else:
		_play_settled(react_anim)
	if pat_cold == 2 or not info["anims"].has("tail_jolt"):
		_pat_cold_say()
	_note("被主人摸了头")
	if selftest:
		print("%6.1f 秒    还不熟被摸头（Lv.%d）：先放 %s" % [test_t, _lv_now(), react_anim])


func _pat_cold_say() -> void:
	var w := _pat_word()
	_show_bubble(w, maxf(3.0, w.length() * 0.2))
	if selftest:
		print("%6.1f 秒    还不熟被摸头：%s 时冒气泡：%s" % [test_t, sprite.animation, w])


func _on_menu(id: int) -> void:
	match id:
		0:
			_request("react", "wave")
		1:
			_request("react", "happy" if info["anims"].has("happy") else "peace")
		2:
			var cl := _chat_line()
			talk_text = String(cl[0])
			talk_face = String(cl[1])
			_request("talk")
		4:
			_request("sleep")
		5:
			_request("react", "stretch")
		6:
			_request("react", "hum")
		24:
			_set_follow(clock >= follow_until)
		25:
			_say_now(_mood_report(), "happy" if mood >= 80.0 else ("nod" if mood >= 35.0 else "think"))
		257:
			if brain.paused:
				brain.set_paused(false)
				_show_bubble(("大脑接上啦～（%s）" % brain.label()) if brain.has_key() else "还没给哈基米填 key 哦（面板 → 设置 → AI 模型）", 4.0)
			else:
				brain.set_paused(true)
				_show_bubble("好～大脑先歇着，我自己待着也可以的。", 4.0)
		30:
			_start_hide()
		31:
			_diary()
		32:
			_riddle_start()
		33:
			_fortune()
		39:
			_meal()
		57:
			_guess_start()
		237:
			_chain_start()
		252:
			_truth_ask()
		45:
			_story()
		27, 28:
			_start_focus(25.0 if id == 27 else 45.0)
		29:
			_stop_focus()
		54:
			_start_listen()
			chat_edit.text = "倒数日："
			chat_edit.caret_column = chat_edit.text.length()
			_show_bubble("是什么日子呀？比如「12月20日 考试」～", 1e6)
		264:
			_read_all()
		_ when id >= 46 and id < 46 + countdowns.size():
			_countdown_drop(id - 46)
		222:
			_skit()
		221:
			_pick(["coin"])
		229:
			_start_listen()
			chat_edit.text = "以后叫我"
			chat_edit.caret_column = chat_edit.text.length()
			_show_bubble("想让我怎么叫你呀？" if call_me == "" else "现在叫你「%s」……要换一个吗？" % call_me, 1e6)
		38:
			_start_listen()
			chat_edit.text = "我的生日是"
			chat_edit.caret_column = chat_edit.text.length()
			_show_bubble("主人的生日是几月几号呀？" if birthday == "" else "主人的生日是%s～要改吗？" % _md_word(birthday), 1e6)
		23:
			sit_on = not sit_on
			set_menu.set_item_checked(set_menu.get_item_index(23), sit_on)
			_save_settings()
			_show_bubble("坐太久了我会叫你起来活动哦～" if sit_on else "好～不管你坐多久啦。", 3.0)
		15:
			chime_on = not chime_on
			set_menu.set_item_checked(set_menu.get_item_index(15), chime_on)
			_save_settings()
			_show_bubble("到整点我会告诉你几点了哦～" if chime_on else "好～不报时啦。", 3.0)
		3:
			stay = not stay
			if stay and clock < follow_until:
				_set_follow(false, true)
			menu.set_item_checked(menu.get_item_index(3), stay)
			_save_settings()
			if stay and state == "walk" and pending == "":
				pending = "stop"
			_show_bubble("好，那我就待在这儿。" if stay else "那哈基米自由活动啦～", 2.4)
		9:
			_panel_handoff()
			_panel_close()
			if quit_in > 0.0 or not state in ["idle", "talk", "look", "react", "sleep"]:
				_quit_now()
			else:
				_bye()
		8:
			_request("listen")
		10:
			OS.shell_show_in_file_manager(brain.cfg_path())
			_show_bubble("填好 key、存好以后点「重新读设定」哦～我会把它加密收好的。", 5.0)
		11:
			brain.load_cfg()
			_show_bubble(("接上啦！现在用的是 %s～" % brain.label()) if brain.has_key() else "还没找到 key……", 4.0)
			_key_warn_say()
		256:
			brain.set_paused(true)
			_show_bubble("好～大脑先歇着，我自己待着也可以的。", 4.0)
		255:
			_confirm(255)
		12:
			_forget_chat()
			_show_bubble("唔……刚才聊了什么来着？", 3.0)
		17:
			_say_now(_memory_line(), "think" if brain.memory.size() > 3 else "nod")
		18:
			_confirm(18)
		_ when id >= ACT_ID and id < ACT_ID + ACT_MENU.size():
			react_forced = true
			_request("react", String(ACT_MENU[id - ACT_ID][1]))
		_ when id >= COAX_ID and id < COAX_ID + COAX.size():
			_coax(id - COAX_ID)
		_ when id >= 300 and id < 300 + brain.memory.size():
			_on_mem_menu(id)
		_ when id >= SCREEN_CYCLE and id < SCREEN_CYCLE + screens.size():
			var ci := id - SCREEN_CYCLE
			var nk := (maxi(0, RULES.find(_rule(ci))) + 1) % RULES.size()
			_on_screen_menu(100 + ci * RULES.size() + nk)
		258:
			var pool: Array = []
			for a in ACT_MENU:
				if info["anims"].has(a[1]) and a[1] != react_anim and _act_ok(String(a[1])):
					pool.append(String(a[1]))
			if not pool.is_empty():
				react_forced = true
				_request("react", String(pool[randi() % pool.size()]))
		259:
			var oi := (OFF_PRESETS.find(off_at) + 1) % OFF_PRESETS.size()
			_on_menu(261 + oi)
		_ when id >= SCREEN_ID and id < SCREEN_ID + RULES.size() * screens.size():
			_on_screen_menu(100 + id - SCREEN_ID)
		_ when id >= 240 and id < 240 + taught.size():
			_taught_drop(id - 240)
		225, 226, 227:
			_clip(id - 225)
		58:
			_relax()
		59:
			_drink()
		_ when id >= SNACK_ID and id < SNACK_ID + SNACKS.size():
			_feed(id - SNACK_ID)
		_ when id >= PRESENT_ID and id < PRESENT_ID + PRESENTS.size():
			_present(id - PRESENT_ID)
		_ when id >= RPS_ID and id < RPS_ID + RPS.size():
			_rps_throw(String(RPS[id - RPS_ID]))
		_ when id >= 270 and id < 285:
			_spend_drop(id - 270)
		_ when id >= 261 and id < 261 + OFF_PRESETS.size():
			_off_set(int(OFF_PRESETS[id - 261]))
			if off_at >= 0:
				_say_now("好～主人 %s 下班，哈基米记住啦！快到点了会提醒你的～" % _hm(off_at), _jot_act())
			else:
				_say_now("好～那就不提醒下班啦。", "nod" if info["anims"].has("nod") else "none")
		_ when id >= 60 and id < 60 + REMIND_PRESETS.size():
			var r: Array = REMIND_PRESETS[id - 60]
			var due := _add_reminder(float(r[0]) * 60.0, String(r[2]))
			_say_now("好～%s 叫你！" % due, _jot_act())
		69:
			reminders.clear()
			_save_settings()
			_show_bubble("好～提醒都取消啦。", 3.0)
		89:
			_memories()
		253:
			_letter()
		290:
			_secret()
		291:
			_mind()
		292:
			_journal_now()
		254:
			_diary_open()
		236:
			_good_listen()
		224:
			_week_say()
		_ when id >= 90 and id < 90 + diary_days.size():
			_diary_old(String(diary_days[id - 90]))
		_ when id >= 80 and id < 80 + todos.size():
			_todo_done(id - 80)
		_ when id >= 70 and id < 70 + reminders.size():
			_remind_drop(id - 70)
		_ when id >= 900 and id < 900 + BRAIN.ORDER.size():
			var p: String = BRAIN.ORDER[id - 900]
			brain.set_use(p)
			_show_bubble(("换成 %s 啦～" % brain.label()) if brain.has_key() else "%s 还没填 key 哦（面板 → 设置 → AI 模型）" % BRAIN.NAMES[p], 4.0)


func _fill_brain_menu() -> void:
	pass


func _fill_brain_items() -> void:
	if brain == null:
		return
	set_menu.add_separator("AI 模型（现在：%s）" % brain.label())
	for i in BRAIN.ORDER.size():
		var p: String = BRAIN.ORDER[i]
		var id := 900 + i
		set_menu.add_radio_check_item(BRAIN.NAMES[p] + ("" if brain._has(p) else "（没填 key）"), id)
		set_menu.set_item_checked(set_menu.get_item_index(id), brain.use == p and not brain.paused)
	set_menu.add_radio_check_item("关掉（暂时不用）", 256)
	set_menu.set_item_checked(set_menu.get_item_index(256), brain.paused)
	set_menu.add_item("打开设定文件（填 key）…", 10)
	set_menu.add_item("重新读设定", 11)
	if brain.has_stored_keys():
		set_menu.add_item("删掉存着的 key…", 255)


func _fill_memory_items() -> void:
	if brain == null:
		return
	diary_menu.add_separator("哈基米记得的事")
	diary_menu.add_item("你记得我什么？（%d 件事）" % brain.memory.size(), 17)
	diary_menu.set_item_disabled(diary_menu.get_item_index(17), brain.memory.is_empty())
	diary_menu.add_item("忘掉刚才聊的话", 12)
	diary_menu.add_item("忘掉聊过的话和记在心上的事…", 18)
	diary_menu.set_item_disabled(diary_menu.get_item_index(18), false)
	if not brain.memory.is_empty():
		diary_menu.add_separator("点一件就忘掉这件")
		for i in range(brain.memory.size() - 1, maxi(-1, brain.memory.size() - 9), -1):
			var t := String(brain.memory[i]["s"])
			diary_menu.add_item(t.left(20) + ("…" if t.length() > 20 else ""), 300 + i)


func _fill_set_menu() -> void:
	_read_screens()
	set_menu.clear()
	if screens.size() >= 2:
		var order := range(screens.size())
		order.sort_custom(func(a, b): return screens[a]["full"].position.x < screens[b]["full"].position.x)
		set_menu.add_separator("能不能去别的屏（点一下换）")
		for n in order.size():
			var i: int = order[n]
			var title := ("左边那块屏" if n == 0 else "右边那块屏") if order.size() == 2 else "第 %d 块屏" % (n + 1)
			if i == scr:
				title += "（她在这）"
			set_menu.add_item("%s：%s" % [title, RULE_NAMES[maxi(0, RULES.find(_rule(i)))]], SCREEN_CYCLE + i)
		set_menu.add_separator()
	set_menu.add_check_item("整点报时", 15)
	set_menu.set_item_checked(set_menu.get_item_index(15), chime_on)
	set_menu.add_check_item("久坐提醒", 23)
	set_menu.set_item_checked(set_menu.get_item_index(23), sit_on)
	set_menu.add_item("下班时间：%s（点一下换）" % (_hm(off_at) if off_at >= 0 else "不提醒"), 259)
	set_menu.add_item(_call_me_item(), 229)
	set_menu.add_item(_birthday_item(), 38)
	if taught.is_empty():
		set_menu.add_separator("主人教的话")
		set_menu.add_item("还没教过（跟她说「教你说「…」」）", 238)
		set_menu.set_item_disabled(set_menu.get_item_index(238), true)
	else:
		set_menu.add_separator("主人教的话（点了就让她忘掉这句）")
		for i in range(taught.size() - 1, -1, -1):
			set_menu.add_item("「%s」" % taught[i], 240 + i)
	_fill_brain_items()


func _on_screen_menu(id: int) -> void:
	var i := (id - 100) / RULES.size()
	var k := (id - 100) % RULES.size()
	if i < 0 or i >= screens.size():
		return
	var key := _screen_key(i)
	rules[key] = RULES[k]
	cool_until.erase(key)
	pass_until.erase(key)
	_save_settings()
	if selftest:
		print("%6.1f 秒  [菜单：第 %d 块屏 → %s]" % [test_t, i + 1, RULE_NAMES[k]])
	if state == "peek" and peek_scr == i and k != 0:
		_answer_peek("always" if k == 1 else "no")
	elif k == 2 and state == "walk" and pending == "" and _screen_of(_feet()) != i:
		pending = "stop"


func _screen_key(i: int) -> String:
	var r: Rect2i = screens[i]["full"]
	return "screen_%d_%d_%d_%d" % [r.position.x, r.position.y, r.size.x, r.size.y]


func _rule(i: int) -> String:
	return String(rules.get(_screen_key(i), "ask"))


func _rule_now(i: int) -> String:
	var r := _rule(i)
	if r == "ask":
		if clock - mouse_moved_at > 300.0 and live_pace:
			return "deny"
		var k := _screen_key(i)
		if clock < float(pass_until.get(k, -1.0)):
			return "allow"
		if clock < float(cool_until.get(k, -1.0)):
			return "deny"
	return r


func _load_settings() -> void:
	if selftest and not test_disk:
		return
	var cf := ConfigFile.new()
	if cf.load(SETTINGS) != OK:
		return
	chime_on = bool(cf.get_value("pet", "chime", true))
	stay = bool(cf.get_value("pet", "stay", false))
	sit_on = bool(cf.get_value("pet", "sit", true))
	for k in cf.get_value("pet", "tips_tried", []):
		tips_tried[String(k)] = true
	for k in cf.get_value("pet", "quiz_done", []):
		quiz_done[String(k)] = true
	var qa = cf.get_value("pet", "quiz_ans", {})
	if qa is Dictionary:
		for k in qa:
			quiz_ans[String(k)] = String(qa[k])
	var td: Array = cf.get_value("pet", "today", ["", 0.0])
	if td.size() == 2:
		today_day = String(td[0])
		today_t = float(td[1])
	var fd: Array = cf.get_value("pet", "focus", ["", 0])
	if fd.size() == 2 and String(fd[0]) == today_day:
		focus_n = int(fd[1])
	focus_mins = clampi(int(cf.get_value("pet", "focus_mins", 25)), 1, 180)
	var fgl = cf.get_value("pet", "focus_log", {})
	if fgl is Dictionary:
		for d in fgl:
			if fgl[d] is Array and fgl[d].size() == 2:
				focus_log[String(d)] = [int(fgl[d][0]), int(fgl[d][1])]
	var sl = cf.get_value("pet", "spot", [])
	if sl is Array and sl.size() == 2:
		spot_last = sl
	var fl = cf.get_value("pet", "full", [])
	if fl is Array and fl.size() == 2:
		satiety = clampf(float(fl[0]) - maxf(0.0, Time.get_unix_time_from_system() - float(fl[1])) / FULL_DECAY, 0.0, 100.0)
	var dsn = cf.get_value("pet", "diary_seen", [])
	if dsn is Array:
		diary_seen = dsn
	var alb = cf.get_value("pet", "album", {})
	if alb is Dictionary:
		album = alb
	secret_day = String(cf.get_value("pet", "secret_day", ""))
	pool_cap = int(cf.get_value("pet", "pool_cap", 12))
	if not pool_cap in POOL_CAPS:
		pool_cap = 12
	var lf = cf.get_value("pet", "life", {})
	if lf is Dictionary:
		life_stats = lf
	first_seen = float(cf.get_value("pet", "first_seen", 0.0))
	bond_lv = int(cf.get_value("pet", "bond", 0))
	var b2 = cf.get_value("pet", "bond_v2", [])
	if b2 is Array and b2.size() >= 6:
		bond_pts = int(b2[0])
		bond_day = String(b2[1])
		bond_day_n = int(b2[2])
		bond_today = int(b2[3])
		company_acc = float(b2[4])
		company_n = int(b2[5])
	else:
		bond_pts = _bond_migrate()
	var us = cf.get_value("pet", "us", [])
	if us is Array and us.size() >= 3:
		bond_word = String(us[0])
		bond_word_by = String(us[1])
		self_word = String(us[2])
	birthday = String(cf.get_value("pet", "birthday", ""))
	call_me = String(cf.get_value("pet", "call_me", ""))
	var bd = cf.get_value("pet", "bed", [])
	if bd is Array and bd.size() == 3 and bd[0] is Dictionary:
		var keep: Array = []
		for k in 15:
			keep.append(_day_str(-k))
		for k in bd[0]:
			if String(k) in keep:
				bed_log[String(k)] = int(bd[0][k])
		bed_said = String(bd[1])
		bed_promise = String(bd[2])
	dream_api_at = int(cf.get_value("pet", "dream_api", 0))
	off_at = int(cf.get_value("pet", "off", -1))
	var tra = cf.get_value("pet", "truth", [])
	if tra is Array:
		truth_asked = tra
	var spl = cf.get_value("pet", "spend", {})
	if spl is Dictionary:
		spend_log = spl
	var stk = cf.get_value("pet", "streak", [])
	if stk is Array and stk.size() == 2:
		seen_dn = int(stk[0])
		streak = int(stk[1])
	var sk0 = cf.get_value("pet", "sick", [])
	if sk0 is Array and sk0.size() == 2:
		sick = sk0
	var gl = cf.get_value("pet", "good", {})
	if gl is Dictionary:
		good_log = gl
	var lof = cf.get_value("pet", "loc_off", {})
	loc_off = lof if lof is Dictionary else {}
	var gof = cf.get_value("pet", "good_off", {})
	if gof is Dictionary:
		good_off = gof
	var tg = cf.get_value("pet", "taught", [])
	if tg is Array:
		taught = tg.filter(func(x): return x is String and x != "")
	var tof = cf.get_value("pet", "taught_off", [])
	if tof is Array:
		taught_off = tof.filter(func(x): return x is String)
	var wk = cf.get_value("pet", "week", [])
	if wk is Array and wk.size() == 3 and wk[0] is Dictionary and wk[1] is Dictionary:
		week_stats = wk[0]
		week_prev = wk[1]
		week_said = String(wk[2])
	_week_roll()
	var pv = cf.get_value("pet", "presents", {})
	presents = pv if pv is Dictionary else {}
	var mf = cf.get_value("pet", "master_feel", ["", ""])
	master_feel = mf if mf is Array and mf.size() == 2 else ["", ""]
	var dl = cf.get_value("pet", "diary_log", {})
	if dl is Dictionary:
		diary_log = dl
	var tl = cf.get_value("pet", "todos", [])
	if tl is Array:
		todos = tl
	var cl = cf.get_value("pet", "countdowns", [])
	if cl is Array:
		countdowns = cl
		_countdown_tidy()
	var fo: Array = cf.get_value("pet", "fortune", [])
	if fo.size() == 5:
		fortune = fo
	riddle_seen = cf.get_value("pet", "riddles", [])
	var sd: Array = cf.get_value("pet", "stats", ["", {}])
	if sd.size() == 2 and String(sd[0]) == today_day and sd[1] is Dictionary:
		day_stats = sd[1]
	var dg = cf.get_value("pet", "day_log", [])
	if dg is Array and dg.size() == 3 and String(dg[0]) == today_day and dg[1] is Array:
		day_log = dg[1].filter(func(e): return e is Array and e.size() >= 3)
		journal_n = int(dg[2])
	var jd = cf.get_value("pet", "journal_due", [])
	if jd is Array:
		journal_due = jd.filter(func(e): return e is Array and e.size() == 3)
	if today_day != "" and today_day != _day_str(0) and today_t >= 600.0:
		yday = {"day": today_day, "t": today_t, "focus": focus_n, "yesterday": today_day == _day_str(-1)}
	for r in cf.get_value("pet", "reminders", []):
		if r is Array and r.size() == 2:
			reminders.append([float(r[0]), String(r[1])])
	var m := float(cf.get_value("pet", "mood", 60.0))
	var hrs := (Time.get_unix_time_from_system() - float(cf.get_value("pet", "mood_at", 0.0))) / 3600.0
	mood = lerpf(m, 55.0, clampf(hrs / 8.0, 0.0, 1.0))
	if int(cf.get_value("pet", "privacy", 0)) < PRIVACY_V:
		_privacy_upgrade(int(cf.get_value("pet", "privacy", 0)))
	if not cf.has_section("screens"):
		return
	for k in cf.get_section_keys("screens"):
		var v := String(cf.get_value("screens", k, "ask"))
		if v in RULES:
			rules[k] = v


func _save_settings() -> void:
	if selftest and not test_disk:
		return
	var cf := ConfigFile.new()
	cf.load(SETTINGS)
	for k in rules:
		cf.set_value("screens", k, rules[k])
	cf.set_value("pet", "chime", chime_on)
	cf.set_value("pet", "stay", stay)
	cf.set_value("pet", "sit", sit_on)
	cf.set_value("pet", "today", [today_day, today_t])
	cf.set_value("pet", "focus", [today_day, focus_n])
	cf.set_value("pet", "focus_mins", focus_mins)
	cf.set_value("pet", "focus_log", focus_log)
	if usable.size.x > 0:
		cf.set_value("pet", "spot", [_screen_key(scr), snappedf((pos.x + WIN_W * 0.5 * s - usable.position.x) / usable.size.x, 0.001)])
	cf.set_value("pet", "full", [snappedf(satiety, 0.01), Time.get_unix_time_from_system()])
	cf.set_value("pet", "diary_seen", diary_seen.slice(-400))
	cf.set_value("pet", "album", album)
	cf.set_value("pet", "secret_day", secret_day)
	cf.set_value("pet", "pool_cap", pool_cap)
	cf.set_value("pet", "stats", [today_day, day_stats])
	cf.set_value("pet", "fortune", fortune)
	cf.set_value("pet", "life", life_stats)
	cf.set_value("pet", "bond", bond_lv)
	cf.set_value("pet", "bond_v2", [_bond_pts(), bond_day, bond_day_n, bond_today, company_acc, company_n])
	cf.set_value("pet", "us", [bond_word, bond_word_by, self_word])
	cf.set_value("pet", "first_seen", first_seen)
	cf.set_value("pet", "birthday", birthday)
	cf.set_value("pet", "call_me", call_me)
	cf.set_value("pet", "taught", taught)
	taught_off = taught_off.filter(func(x): return taught.has(x))
	cf.set_value("pet", "taught_off", taught_off)
	cf.set_value("pet", "good", good_log)
	cf.set_value("pet", "good_off", good_off)
	cf.set_value("pet", "privacy", PRIVACY_V)
	cf.set_value("pet", "sick", sick)
	cf.set_value("pet", "loc_off", loc_off)
	cf.set_value("pet", "streak", [seen_dn, streak])
	cf.set_value("pet", "off", off_at)
	cf.set_value("pet", "spend", spend_log)
	cf.set_value("pet", "truth", truth_asked)
	cf.set_value("pet", "bed", [bed_log, bed_said, bed_promise])
	cf.set_value("pet", "dream_api", dream_api_at)
	cf.set_value("pet", "week", [week_stats, week_prev, week_said])
	cf.set_value("pet", "presents", presents)
	cf.set_value("pet", "master_feel", master_feel)
	cf.set_value("pet", "todos", todos)
	cf.set_value("pet", "countdowns", countdowns)
	cf.set_value("pet", "diary_log", _diary_tail(30))
	cf.set_value("pet", "day_log", [today_day, day_log, journal_n])
	cf.set_value("pet", "journal_due", journal_due)
	cf.set_value("pet", "riddles", riddle_seen)
	cf.set_value("pet", "tips_tried", tips_tried.keys())
	cf.set_value("pet", "quiz_done", quiz_done.keys())
	cf.set_value("pet", "quiz_ans", quiz_ans)
	cf.set_value("pet", "reminders", reminders)
	cf.set_value("pet", "mood", mood)
	cf.set_value("pet", "mood_at", Time.get_unix_time_from_system())
	cf.save(SETTINGS)


func _read_screens() -> void:
	screens.clear()
	for i in DisplayServer.get_screen_count():
		var full := Rect2i(DisplayServer.screen_get_position(i), DisplayServer.screen_get_size(i))
		if full.size.x < 200:
			continue
		var use := DisplayServer.screen_get_usable_rect(i)
		if use.size.x < 200:
			use = full
		screens.append({"full": full, "use": use, "dpi": float(DisplayServer.screen_get_dpi(i)), "hz": float(DisplayServer.screen_get_refresh_rate(i))})
	if selftest and test_one_screen:
		screens = [{"full": Rect2i(0, 0, 3840, 2160), "use": Rect2i(0, 0, 3840, 2160), "dpi": 192.0}]
	elif screens.is_empty() or selftest:
		screens = [{"full": Rect2i(0, 0, 3840, 2160), "use": Rect2i(0, 0, 3840, 2160), "dpi": 192.0},
				{"full": Rect2i(3840, 0, 3840, 2160), "use": Rect2i(3840, 0, 3840, 2160), "dpi": 96.0},
				{"full": Rect2i(-3840, 0, 3840, 2160), "use": Rect2i(-3840, 0, 3840, 2160), "dpi": 192.0}]
	scr = clampi(scr, 0, screens.size() - 1)


func _screen_of(p: Vector2) -> int:
	var best := scr
	var bd := INF
	for i in screens.size():
		var r := Rect2(screens[i]["full"])
		var q := Vector2(clampf(p.x, r.position.x, r.end.x - 1.0), clampf(p.y, r.position.y, r.end.y - 1.0))
		var d := q.distance_to(p)
		if d < bd:
			bd = d
			best = i
	return best


func _scale_for(i: int) -> float:
	var dpi: float = screens[i]["dpi"]
	return clampf(dpi / DESIGN_DPI, 0.4, 1.5) if dpi > 0.0 else 1.0


func _base_pos() -> Vector2:
	return Vector2((WIN_W - frame_size.x) * 0.5 * s, (BUBBLE_SPACE - hop_y) * s)


func _hop(n := 2) -> void:
	if state in ["react", "talk", "idle"]:
		hop_t = 0.0
		hop_n = n


func _hop_tick(delta: float) -> void:
	if hop_t < 0.0:
		return
	hop_t += delta
	var k := int(hop_t / HOP_T)
	if k >= hop_n or not state in ["react", "talk", "idle"]:
		hop_t = -1.0
		hop_y = 0.0
		_apply_swing()
		_update_region()
		return
	var u := fmod(hop_t, HOP_T) / HOP_T
	hop_y = HOP_H * (1.0 if k == 0 else 0.6) * 4.0 * u * (1.0 - u)
	test_hop_max = maxf(test_hop_max, hop_y)
	_apply_swing()
	if fader.visible:
		fader.position = sprite.position


func _hold_off() -> Vector2:
	var a := _anim()
	if not a.has("hold"):
		return Vector2(grab_offset)
	return _base_pos() + Vector2(float(a["hold"][0]), float(a["hold"][1])) * s


func _swing_step(delta: float, held: bool) -> void:
	var m := Vector2(_mouse())
	var v := (m.x - mouse_prev.x) / maxf(delta, 1e-4) / s
	mouse_prev = m
	var vx := lerpf(mouse_vx, v, clampf(delta / 0.06, 0.0, 1.0)) if held else 0.0
	var ax := (vx - mouse_vx) / maxf(delta, 1e-4)
	mouse_vx = vx
	var eq := clampf(vx * SWING_DRAG, -SWING_MAX, SWING_MAX)
	if held:
		var kicking: bool = (String(sprite.animation) in ["drag", "carry_up", "high"]) if info["anims"].has("carry_up") else String(sprite.animation) != "carry"
		eq += (0.03 if kicking else 0.012) * sin(clock * TAU / (1.6 if kicking else 2.4))
	var c := SWING_DAMP if held else SWING_DAMP_FALL
	var n := maxi(1, ceili(delta / 0.01))
	var h := delta / n
	for k in n:
		swing_v += (-SWING_W * SWING_W * (swing - eq) - c * swing_v) * h
		if k == 0:
			swing_v += ax * SWING_PUSH * delta
		swing += swing_v * h
	if absf(swing) > SWING_MAX:
		swing = signf(swing) * SWING_MAX
		swing_v *= -0.3
	if selftest:
		test_swing_max = maxf(test_swing_max, absf(swing))
	_apply_swing()


func _apply_swing() -> void:
	var a := _anim()
	if not a.has("hold"):
		swing = 0.0
		swing_v = 0.0
		sprite.rotation = 0.0
		sprite.position = _base_pos()
		return
	var hp := Vector2(float(a["hold"][0]), float(a["hold"][1])) * s
	sprite.rotation = swing
	sprite.position = _base_pos() + hp - hp.rotated(swing)
	if absf(swing - region_swing) > 0.008 and not fader.visible:
		_update_region()


func _feet() -> Vector2:
	return pos + Vector2(WIN_W * 0.5, BUBBLE_SPACE + ground_y) * s


func _set_screen(i: int) -> void:
	scr = i
	usable = screens[i]["use"]
	var ns := _scale_for(i)
	if absf(ns - s) > 0.01:
		_rescale(ns)


func _track_screen(p: Vector2) -> void:
	var i := _screen_of(p)
	if i != scr:
		scr = i
		usable = screens[i]["use"]
		if selftest:
			print("%6.1f 秒    走到第 %d 块屏" % [test_t, i + 1])


func _floor_span() -> void:
	_read_screens()
	var u: Rect2i = screens[scr]["use"]
	var lo := float(u.position.x)
	var hi := float(u.end.x)
	road = [[lo, hi, scr]]
	var grew := true
	while grew:
		grew = false
		for i in screens.size():
			if _road_at(i) >= 0:
				continue
			var v: Rect2i = screens[i]["use"]
			if absi(v.end.y - u.end.y) > 8 or absf(_scale_for(i) - s) > 0.01:
				continue
			if absf(float(v.position.x) - hi) <= 8.0 and float(v.end.x) > hi:
				road.append([hi, float(v.end.x), i])
				hi = float(v.end.x)
				grew = true
			elif absf(float(v.end.x) - lo) <= 8.0 and float(v.position.x) < lo:
				road.push_front([float(v.position.x), lo, i])
				lo = float(v.position.x)
				grew = true
	walk_lo = lo + EDGE * s
	walk_hi = hi - EDGE * s


func _road_at(i: int) -> int:
	for j in road.size():
		if int(road[j][2]) == i:
			return j
	return -1


func _rescale(ns: float) -> void:
	var k := ns / s
	var feet := _feet()
	s = ns
	for sp in [sprite, fader]:
		sp.scale = Vector2(s, s)
		sp.position = _base_pos()
		sp.rotation = 0.0
	_apply_swing()
	get_window().size = Vector2i(roundi(WIN_W * s), roundi((frame_size.y + BUBBLE_SPACE) * s))
	menu.add_theme_font_size_override("font_size", roundi(26 * s))
	var txt := bubble_label.text
	var left := bubble_left
	var vis := bubble.visible
	bubble.queue_free()
	bubble_tail.queue_free()
	_build_bubble()
	if vis:
		_show_bubble(txt, left)
	grab_offset = Vector2i(Vector2(grab_offset) * k)
	pos = feet - Vector2(WIN_W * 0.5, BUBBLE_SPACE + ground_y) * s
	_apply_pos()
	_update_region()
	if selftest:
		print("%6.1f 秒    换到第 %d 块屏，缩放 %.2f，窗口 %s" % [test_t, scr + 1, s, get_window().size])


func _mouse() -> Vector2i:
	return test_mouse if selftest else DisplayServer.mouse_get_position()


func _ground_window_y() -> float:
	return float(usable.end.y) - (BUBBLE_SPACE + ground_y) * s


func _apply_pos() -> void:
	get_window().position = Vector2i(roundi(pos.x), roundi(pos.y))


func _anim() -> Dictionary:
	return info["anims"][String(sprite.animation)]


func _play_settled(anim: String) -> void:
	_preload(anim)
	var cur := String(sprite.animation)
	var a := _anim()
	var rest: Array = a.get("rest", [])
	if cur == "gaze" and gaze_on and cross_t < 0.0:
		if sprite.frame in rest:
			_play(anim)
			return
		settle_anim = anim
		settle_state = state
		settle_t = 0.0
		ease_max = 0.0
		if selftest and not test_soak:
			print("%6.1f 秒    先归位：视线从 (%.2f, %.2f) 转回正中，再放 %s" % [test_t, gaze.x, gaze.y, anim])
		return
	if not (cur.begins_with("idle") or cur.begins_with("talk")) or not bool(a.get("loop", false)) or rest.is_empty() 			or sprite.flip_h or cross_t >= 0.0 or not sprite.is_playing():
		_play_soon(anim)
		return
	var dist := int(a["frames"]) - sprite.frame
	for r in rest:
		var d := int(r) - sprite.frame
		if absi(d) < absi(dist):
			dist = d
	if absi(dist) <= 1:
		_play_soon(anim)
		return
	settle_anim = anim
	settle_state = state
	settle_t = 0.0
	var f0 := sprite.frame
	if _home_start("home"):
		if selftest and not test_soak:
			print("%6.1f 秒    先归位：%s 第 %d 帧，照表走 %d 帧回静止帧 %s，再放 %s" % [test_t, cur, f0, home_path.size(), str(home_path), anim])
		return
	ease_max = maxf(3.0, absf(dist) / (SETTLE * float(a.get("fps", fps))))
	ease_min = 2.5
	ease_fr = 0.15 * float(a.get("fps", fps))
	ease_dir = signf(dist)
	ease_goal = posmod(sprite.frame + dist, int(a["frames"]))
	sprite.speed_scale = ease_dir * ease_max
	_ease_speed()
	if selftest and not test_soak:
		print("%6.1f 秒    先归位：%s 第 %d 帧，%s %d 帧到静止帧（%.1f 倍速），再放 %s" % [test_t, cur, sprite.frame,
			"顺着放" if dist > 0 else "倒着放", absi(dist), absf(sprite.speed_scale), anim])


func _play_soon(anim: String) -> void:
	settle_anim = anim
	settle_state = state
	settle_t = 0.0
	if not _wait_for(anim, "settle"):
		settle_anim = ""
		_play(anim)


func _hurry_rest(secs: float) -> void:
	var a := _anim()
	var rest: Array = a.get("rest", [])
	if not bool(a.get("loop", false)) or rest.is_empty() or not sprite.is_playing() or settle_anim != "" or cross_t >= 0.0:
		return
	var dist := int(a["frames"]) - sprite.frame
	for r in rest:
		var d := int(r) - sprite.frame
		if absi(d) < absi(dist):
			dist = d
	if dist == 0:
		return
	var k := absf(dist) / (secs * float(a.get("fps", fps)))
	if dist > 0 and k <= 1.0:
		return
	var f0 := sprite.frame
	if _home_start("wrap"):
		hurry = true
		if selftest and not test_soak:
			print("%6.1f 秒    赶去静止帧：%s 第 %d 帧，照表走 %d 帧，等着做 %s" % [test_t, sprite.animation, f0, home_path.size(), pending])
		return
	hurry = true
	ease_max = maxf(1.0, k)
	ease_min = 1.0
	ease_fr = 0.2 * float(a.get("fps", fps))
	ease_dir = signf(dist)
	ease_goal = posmod(sprite.frame + dist, int(a["frames"]))
	sprite.speed_scale = ease_dir * ease_max
	_ease_speed()
	if selftest and not test_soak:
		print("%6.1f 秒    赶去静止帧：%s 第 %d 帧，%s %d 帧（%.1f 倍速），等着做 %s" % [test_t, sprite.animation, sprite.frame,
			"顺着放" if dist > 0 else "倒着放", absi(dist), absf(sprite.speed_scale), pending])


func _home_start(key: String) -> bool:
	home_path = PackedInt32Array()
	var tab: Array = _anim().get(key, [])
	if sprite.frame >= tab.size() or (tab[sprite.frame] as Array).is_empty():
		return false
	for v in tab[sprite.frame]:
		home_path.append(int(v))
	home_anim = String(sprite.animation)
	home_t = 0.0
	ease_max = 0.0
	sprite.speed_scale = 0.0
	return true


func _home_step(delta: float) -> void:
	if (settle_anim == "" and not hurry) or String(sprite.animation) != home_anim:
		home_path = PackedInt32Array()
		return
	home_t += delta
	var hd := 1.0 / maxf(1.0, float((info["anims"][home_anim] as Dictionary).get("fps", fps)))
	while home_t >= hd * 0.6 and not home_path.is_empty() and (settle_anim != "" or hurry) and String(sprite.animation) == home_anim:
		home_t -= hd
		var f := home_path[0]
		home_path.remove_at(0)
		sprite.frame = f


func _settle_done() -> void:
	var a := settle_anim
	var ok := state == settle_state
	settle_anim = ""
	sprite.speed_scale = 1.0
	if ok:
		_play(a)


func _play(anim: String, flip := false) -> void:
	_wait_clear()
	if lift_hurry:
		lift_hurry = false
		sprite.speed_scale = 1.0
	if not anim in LIFT_ANIMS:
		lift_to = ""
	if settle_anim != "" or hurry:
		settle_anim = ""
		hurry = false
		sprite.speed_scale = 1.0
	if test_soak:
		soak_n["动画 " + anim] = int(soak_n.get("动画 " + anim, 0)) + 1
	_end_cross()
	_need(anim)
	sprite.flip_h = flip
	sprite.play(anim)
	_apply_swing()
	_update_region()


func _side_anim(kind := "") -> Array:
	var right := dir > 0 and side_r
	var anim := ("side_r" if right else "side_l") + kind
	if not info["anims"].has(anim):
		return []
	return [anim, dir > 0 and not right]


func _brake_dist() -> float:
	var a := _anim()
	var n := int(a["frames"])
	var next := n
	for r in a["rest"]:
		if int(r) > sprite.frame:
			next = mini(next, int(r))
	var d := float(next - sprite.frame) / float(a.get("fps", fps)) * walk_speed * walk_f
	if side:
		d += _dx_sum(_side_anim("_stop"))
	return d * s


func _dx_sum(sa: Array) -> float:
	var d := 0.0
	if not sa.is_empty() and info["anims"][sa[0]].has("dx"):
		for x in info["anims"][sa[0]]["dx"]:
			d += float(x)
	return d


func _half_frames() -> int:
	var w := _side_anim()
	if w.is_empty():
		return 18
	var a: Dictionary = info["anims"][w[0]]
	return int(a["frames"]) / maxi(1, a["rest"].size())


func _side_fps() -> float:
	var w := _side_anim()
	if w.is_empty():
		return fps
	return float((info["anims"][w[0]] as Dictionary).get("fps", fps))


func _play_cross(anim: String, flip := false) -> void:
	_wait_clear()
	if test_soak:
		soak_n["动画 " + anim] = int(soak_n.get("动画 " + anim, 0)) + 1
	if settle_anim != "" or hurry:
		settle_anim = ""
		hurry = false
		sprite.speed_scale = 1.0
	fader.animation = sprite.animation
	fader.frame = sprite.frame
	fader.flip_h = sprite.flip_h
	fader.position = sprite.position
	fader.rotation = sprite.rotation
	fader.pause()
	fader.modulate.a = 1.0
	fader.visible = true
	_need(anim)
	sprite.flip_h = flip
	sprite.modulate.a = 0.0
	sprite.play(anim)
	_apply_swing()
	cross_t = 0.0
	_update_region()
	if selftest:
		print("%6.1f 秒    换图 %s → %s%s（往%s）" % [test_t, fader.animation, anim, "（翻）" if flip else "", "右" if dir > 0 else "左"])


func _end_cross() -> void:
	if cross_t < 0.0 and not fader.visible:
		return
	cross_t = -1.0
	fader.visible = false
	sprite.modulate.a = 1.0
	_update_region()


func _update_region() -> void:
	if fader.visible:
		DisplayServer.window_set_mouse_passthrough(PackedVector2Array())
		return
	var poly := PackedVector2Array()
	region_swing = swing
	for p in _anim()["poly"]:
		var x := float(p[0])
		if sprite.flip_h:
			x = frame_size.x - x
		poly.append(sprite.transform * Vector2(x, float(p[1])))
	if sprite.flip_h:
		poly.reverse()
	if bubble.visible:
		var r := Rect2(bubble.position, bubble.size).grow(6.0 * s)
		poly.append(Vector2(r.end.x, r.end.y + 14.0 * s))
		poly.append(Vector2(r.end.x, r.position.y))
		poly.append(r.position)
		poly.append(Vector2(r.position.x, r.end.y + 14.0 * s))
	DisplayServer.window_set_mouse_passthrough(poly)


func _show_bubble(text: String, secs: float) -> void:
	if text != box_text:
		focus_box.visible = false
		choice_box.visible = false
	text = _called(_voice(text))
	if test_soak and text != bubble_label.text:
		soak_say[text] = int(soak_say.get(text, 0)) + 1
	bubble_at = clock
	bubble_label.text = text
	var maxw := (420.0 if state in ["peek", "peek_out"] else 500.0) * s
	var fs := roundi(30 * s)
	var w := 0.0
	for f in [30.0, 26.0, 22.0]:
		fs = roundi(f * s)
		w = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		if ceilf((w + 4.0) / maxw) * f * 1.4 <= 150.0:
			break
	bubble_label.add_theme_font_size_override("font_size", fs)
	bubble_label.custom_minimum_size = Vector2(clampf(w + 4.0, 180.0 * s, maxw), 0)
	bubble.visible = true
	bubble_tail.visible = true
	bubble.reset_size()
	bubble_left = secs
	await get_tree().process_frame
	bubble.reset_size()
	var cx := WIN_W * 0.5 * s
	var bottom := (BUBBLE_SPACE + top_pad * 0.5 - 4.0) * s
	var bw := bubble.size.x
	var bx := cx - bw * 0.5
	if state in ["peek", "peek_out"] and peek_scr >= 0:
		cx += dir * (_peek_reach() - 70.0) * s
		bx = cx - bw * 0.5
		var wall := peek_b - pos.x
		bx = minf(bx, wall - 8.0 * s - bw) if dir > 0 else maxf(bx, wall + 8.0 * s)
	bx = clampf(bx, 4.0 * s, WIN_W * s - 4.0 * s - bw)
	bubble.position = Vector2(bx, bottom - bubble.size.y - 12.0 * s)
	var tx := clampf(cx, bx + 26.0 * s, bx + bw - 26.0 * s)
	var by := bubble.position.y + bubble.size.y - 2.0 * s
	bubble_tail.polygon = PackedVector2Array([Vector2(tx - 12.0 * s, by), Vector2(tx + 12.0 * s, by), Vector2(tx, by + 16.0 * s)])
	_update_region()


func _hide_bubble() -> void:
	bubble.visible = false
	bubble_tail.visible = false
	ask_box.visible = false
	focus_box.visible = false
	choice_box.visible = false
	chat_box.visible = false
	_update_region()


func _set_state(st: String) -> void:
	if st != "react":
		pat_cold = 0
	if state == "dash" and st != "dash":
		sprite.speed_scale = 1.0
	if test_soak and st != state:
		soak_n["状态 " + st] = int(soak_n.get("状态 " + st, 0)) + 1
	if selftest and st != state and not test_soak:
		print("%6.1f 秒  %s → %s" % [test_t, state, st])
	if state == "idle" and st != "idle":
		idle_pick = IDLE_CALM if info["anims"].has(IDLE_CALM) else "idle"
		_roll_idle()
	state = st


var test_act_i := 0
var test_act_t := 0.0


func _selftest_acts() -> void:
	decide_in = 1e9
	if test_circ >= 0.0:
		var ang := (test_t - test_circ) * TAU
		test_mouse = Vector2i(pos + sprite.position + head_box.get_center() * s + Vector2(cos(ang), sin(ang)) * 150.0 * s)
		if state == "react" and react_anim == "dizzy":
			print("%6.1f 秒    转晕了（转了 %.1f 秒）：动画 %s，气泡：%s" % [test_t, test_t - test_circ, sprite.animation, bubble_label.text])
			test_circ = -1.0
			test_mouse = Vector2i.ZERO
		elif test_t - test_circ > 12.0:
			print("%6.1f 秒  转了 12 秒还没晕：状态 %s，累计 %.1f 圈" % [test_t, state, circ_ang / TAU])
			get_tree().quit(1)
		return
	if test_skit_cut and state == "listen" and skit_steps.is_empty():
		print("%6.1f 秒    → 开着输入框，小剧场不演了（还剩 %d 步）；关掉" % [test_t, skit_steps.size()])
		test_skit_cut = false
		_close_listen()
		test_act_t = test_t + 0.5
	if test_dodge > 0.0:
		if state == "idle" and pending == "" and test_t > test_dodge + 1.0:
			var walks := 0
			for k in 300:
				if brain_pick() == "walk":
					walks += 1
			print("%6.1f 秒    → 躲好了（%.1f 秒）：身体中线 %.0f，还要安静 %.0f 秒；这时挑 300 次事做挑出走路 %d 次；气泡：%s" % [
				test_t, test_t - test_dodge, pos.x + WIN_W * 0.5 * s, dodge_quiet - clock, walks, bubble_label.text])
			test_dodge = 0.0
			dodge_quiet = -1e9
			test_mouse = Vector2i.ZERO
			test_act_t = test_t + 0.5
		elif test_t > test_dodge + 20.0:
			print("%6.1f 秒  中键点她以后 20 秒还没躲好：状态 %s，动画 %s" % [test_t, state, sprite.animation])
			get_tree().quit(1)
		return
	if test_dbl > 0.0:
		if state == "listen":
			print("%6.1f 秒    → 开了输入框（双击 / 点气泡，%.1f 秒后）；关掉" % [test_t, test_t - test_dbl])
			test_dbl = 0.0
			test_mouse = Vector2i.ZERO
			_close_listen()
			test_act_t = test_t + 0.5
		elif test_t > test_dbl + 15.0:
			print("%6.1f 秒  双击 / 点气泡以后 15 秒没开输入框：状态 %s" % [test_t, state])
			get_tree().quit(1)
		return
	if test_seek < 0.0:
		var dxm := (float(test_mouse.x) - (pos.x + WIN_W * 0.5 * s)) / s
		if state == "idle" and pending == "" and absf(dxm) < 200.0 and test_follow > 0:
			print("%6.1f 秒    跟到了第 %d 趟（离鼠标 %.0f 像素）" % [test_t, test_follow, dxm])
			if test_follow == 1:
				var cx := pos.x + WIN_W * 0.5 * s
				test_mouse = Vector2i(int(cx - 600.0 * s if cx - 600.0 * s > usable.position.x + 200.0 * s else cx + 600.0 * s), int(pos.y))
				test_follow = 1000
			else:
				_on_menu(24)
				print("%6.1f 秒    关掉：开着 %s，气泡：%s" % [test_t, clock < follow_until, bubble_label.text])
				test_seek = 0.0
				test_mouse = Vector2i.ZERO
				test_act_t = test_t + 0.5
		elif test_t > -test_seek + 60.0:
			print("%6.1f 秒  跟着走 60 秒没跟到：状态 %s，趟数 %d，离鼠标 %.0f" % [test_t, state, test_follow, dxm])
			get_tree().quit(1)
		return
	if test_hide > 0:
		if test_t > test_hide_t + 150.0:
			print("%6.1f 秒  捉迷藏卡在第 %d 步：状态 %s，阶段 %s，动画 %s" % [test_t, test_hide, state, hide_phase, sprite.animation])
			get_tree().quit(1)
		elif test_hide == 1 and state == "hide" and hide_phase == "peek" and String(sprite.animation) == _peek_anim()[0]:
			test_hide = 2
			_poke()
		elif test_hide == 3 and state == "hide" and hide_phase == "wait":
			hide_t = minf(hide_t, 0.5)
		elif test_hide == 3 and state == "hide" and hide_phase == "peek":
			hide_t = minf(hide_t, 1.0)
		elif test_hide in [2, 3] and hide_phase == "" and state in ["react", "talk"]:
			print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
			test_one_screen = false
			test_hide = 0
			test_act_t = test_t + 0.5
		return
	if test_patsleep > 0:
		if test_t > test_act_t + 30.0:
			print("%6.1f 秒  摸头摸睡着卡在第 %d 步：状态 %s，动画 %s" % [test_t, test_patsleep, state, sprite.animation])
			get_tree().quit(1)
		elif test_patsleep == 1 and state == "sleep":
			test_patsleep = 2
			sleep_left = 1.0
		elif test_patsleep == 2 and state == "idle" and pending == "":
			print("%6.1f 秒    醒了：气泡 %s；日记 %s" % [test_t, bubble_label.text, _diary_line()])
			test_patsleep = 0
			test_act_t = test_t + 0.5
		return
	if test_riddle > 0:
		if test_t > test_act_t + 30.0:
			print("%6.1f 秒  猜谜语卡在第 %d 步：状态 %s，选项开着 %s，riddle_cur %d" % [test_t, test_riddle, state, choice_box.visible, riddle_cur])
			get_tree().quit(1)
		elif test_riddle in [1, 3] and choice_box.visible and riddle_cur >= 0:
			var q: Array = RIDDLES[riddle_cur]
			var pick := String(q[1]) if test_riddle == 1 else String(q[2][0])
			print("%6.1f 秒    问：%s；按钮 %s；动画 %s；点「%s」" % [test_t, bubble_label.text.replace("\n", "｜"), _test_box(), sprite.animation, pick])
			test_riddle += 1
			_test_press(pick)
			print("%6.1f 秒    → 动画 %s，气泡：%s；按钮 %s" % [test_t, sprite.animation, bubble_label.text, _test_box()])
		elif test_riddle in [2, 4] and choice_box.visible and riddle_cur == -2:
			test_riddle += 1
			var pick := "再来一题" if test_riddle == 3 else "不猜了"
			_test_press(pick)
			print("%6.1f 秒    点「%s」→ 动画 %s，气泡：%s" % [test_t, pick, sprite.animation, bubble_label.text.replace("\n", "｜")])
		elif test_riddle == 6 and choice_box.visible and riddle_cur >= 0:
			test_riddle = 7
			print("%6.1f 秒    自己出的题：%s；按钮 %s" % [test_t, bubble_label.text.replace("\n", "｜"), _test_box()])
			bubble_left = 0.05
		elif test_riddle == 7 and riddle_cur == -1 and bubble.visible and state in ["react", "talk"]:
			test_riddle = 5
		elif test_riddle == 5 and state == "idle" and pending == "":
			print("%6.1f 秒    猜谜语完了：今天猜了 %d 个，出过 %s" % [test_t, int(day_stats.get("riddle", 0)), riddle_seen])
			test_riddle = 0
			test_act_t = test_t + 0.5
		return
	if test_quiz > 0:
		if test_t > test_act_t + 30.0:
			print("%6.1f 秒  选择题卡在第 %d 步：状态 %s，选项开着 %s" % [test_t, test_quiz, state, choice_box.visible])
			get_tree().quit(1)
		elif test_quiz == 1 and choice_box.visible:
			test_quiz = 2
			print("%6.1f 秒    问：%s；按钮 %d 个；动画 %s" % [test_t, bubble_label.text, choice_box.get_child_count(), sprite.animation])
			var bi := 1
			for i in choice_box.get_child_count():
				if (choice_box.get_child(i) as Button).text == test_quiz_pick:
					bi = i
			(choice_box.get_child(bi) as Button).pressed.emit()
			if test_quiz_pick != "":
				test_quiz_pick = ""
				test_quiz = 0
				test_hide = 1
				test_hide_t = test_t
			print("%6.1f 秒    → 动画 %s，气泡：%s；记忆里最后一条「%s」；答过 %s" % [test_t, sprite.animation, bubble_label.text,
				brain.memory[-1]["s"] if not brain.memory.is_empty() else "", quiz_done.keys()])
		elif test_quiz == 2 and state == "listen":
			_close_listen()
		elif test_quiz == 2 and state == "idle" and pending == "":
			_offer_choices("测试：甲还是乙？", ["甲", "乙"])
			var was := choice_box.visible
			_show_bubble("换一句别的话", 2.0)
			print("%6.1f 秒    [摆了选项 %s，气泡换成别的话] 选项还开着 %s（应该 false）" % [test_t, was, choice_box.visible])
			test_quiz = 0
			quiz_cur = ""
			test_act_t = test_t + 0.5
		return
	if test_focus > 0:
		_selftest_focus()
		return
	if test_seek > 0.0:
		if not seek_arrive and ((state == "react" and react_anim in ["please", "curious"]) or state == "talk"):
			var d := float(test_mouse.x) - (pos.x + WIN_W * 0.5 * s)
			print("%6.1f 秒    到了（离鼠标 %.0f 像素）：动画 %s，气泡：%s" % [test_t, d / s, sprite.animation, bubble_label.text])
			test_seek = 0.0
			test_mouse = Vector2i.ZERO
			test_act_t = test_t + 0.5
		elif test_t > test_seek + 40.0:
			print("%6.1f 秒  去找主人 40 秒还没到：状态 %s，动画 %s" % [test_t, state, sprite.animation])
			get_tree().quit(1)
		return
	if test_hold > 0.0:
		var early := test_act_i == ACT_MENU.size() + 36
		if (held == 2 and state == "react") or (early and held == 1):
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = false
			_input(ev)
			print("%6.1f 秒    松开：气泡：%s；戳的次数 %d；心情 %.0f" % [test_t, bubble_label.text, pokes.size(), mood])
			test_hold = 0.0
			test_mouse = Vector2i.ZERO
			test_act_t = test_t + 0.5
		elif test_t > test_hold + 15.0:
			print("%6.1f 秒  按住 15 秒没反应：状态 %s，牵手 %d" % [test_t, state, held])
			get_tree().quit(1)
		return
	if test_sulk > 0:
		if test_t > test_sulk_t + 150.0:
			print("%6.1f 秒  「生闷气」卡住了：第 %d 步，状态 %s，动画 %s" % [test_t, test_sulk, state, sprite.animation])
			get_tree().quit(1)
		var held := state == "sulk" and ((String(sprite.animation) in ["q_l", "q_r"] and not sprite.is_playing()) 				or String(sprite.animation) in ["sulk_l", "sulk_r"])
		if test_sulk in [1, 4, 7] and held:
			print("%6.1f 秒    扭过头去：动画 %s 第 %d 帧，气泡：%s" % [test_t, sprite.animation, sprite.frame, bubble_label.text])
			if test_sulk == 1:
				_poke()
				print("%6.1f 秒    戳一下：还在生气 %s" % [test_t, state == "sulk"])
				for k in 3:
					_pat_stroke()
			elif test_sulk == 4:
				_feed(1)
			test_sulk += 1
		elif test_sulk in [2, 5, 8] and state == "talk":
			print("%6.1f 秒    哄好 / 气消了：动画 %s，气泡：%s，心情 %.0f" % [test_t, sprite.animation, bubble_label.text, mood])
			test_sulk += 1
		elif test_sulk in [3, 6] and state == "idle" and pending == "":
			_sulk_start()
			test_sulk += 1
		elif test_sulk == 9 and state == "idle" and pending == "":
			test_sulk = 0
			test_act_t = test_t + 0.5
		return
	if test_back > 0:
		if test_t > test_back_t + 40.0:
			print("%6.1f 秒  「主人回来」卡住了：第 %d 步，状态 %s，动画 %s" % [test_t, test_back, state, sprite.animation])
			get_tree().quit(1)
		elif test_back == 1 and state == "sleep" and String(sprite.animation) == "sleep":
			test_back = 2
			mouse_moved_at = clock - 700.0
			test_mouse = Vector2i(10, 10)
		elif test_back == 2 and state in ["react", "talk"] and react_anim != "wake":
			test_back = 3
			print("%6.1f 秒    醒了迎接：动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		elif test_back == 3 and state == "idle" and pending == "":
			test_back = 0
			test_mouse = Vector2i.ZERO
			test_act_t = test_t + 0.5
		return
	if state != "idle" or pending != "" or test_t < test_act_t:
		if test_t > test_act_t + (60.0 if story_on or story_wait or story_text != "" else 30.0):
			print("%6.1f 秒  卡住了：状态 %s，动画 %s，pending %s" % [test_t, state, sprite.animation, pending])
			get_tree().quit(1)
		return
	var n := ACT_MENU.size()
	if test_act_i < n:
		var a: String = ACT_MENU[test_act_i][1]
		print("%6.1f 秒  [做个动作：%s] 有这段 %s" % [test_t, ACT_MENU[test_act_i][0], info["anims"].has(a)])
		if info["anims"].has(a):
			_on_menu(ACT_ID + test_act_i)
			print("%6.1f 秒    → 状态 %s，动画 %s，%d 帧，气泡：%s" % [test_t, state, sprite.animation,
				sprite.sprite_frames.get_frame_count(sprite.animation), bubble_label.text])
	elif test_act_i == n:
		_chime_check(23)
	elif test_act_i == n + 1:
		_on_files_dropped(PackedStringArray(["C:/x/周末旅行计划.docx"]))
	elif test_act_i == n + 2:
		mood = 30.0
		print("%6.1f 秒  [寂寞的时候点她] 背景：%s" % [test_t, _ctx()])
		_poke()
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
	elif test_act_i == n + 3:
		mood = 60.0
		print("%6.1f 秒  [认提醒]（现在 %s，时区 %s）" % [test_t, _fmt_due(Time.get_unix_time_from_system()), Time.get_time_zone_from_system()])
		for q in ["十分钟后提醒我喝水", "半小时以后叫我", "一个半小时后提醒我开会", "半个小时后提醒我收衣服", "提醒我20分钟后休息一下",
				"过一刻钟喊我拿快递", "三点半提醒我开会", "下午5点10分提醒我下班", "15:30 叫我", "30秒后提醒我关火", "今天好累啊", "提醒我分享一下"]:
			var r := _parse_remind(q)
			print("%6.1f 秒    %s → %s" % [test_t, q, ("%.0f 秒｜%s｜%s" % r) if not r.is_empty() else "不是提醒"])
		print("%6.1f 秒  [没接大脑，跟她说「十分钟后提醒我喝水」]" % test_t)
		_on_menu(8)
		_send_chat("十分钟后提醒我喝水")
		print("%6.1f 秒    → 状态 %s，动画 %s，气泡：%s；提醒 %s" % [test_t, state, sprite.animation, bubble_label.text, reminders])
	elif test_act_i == n + 4:
		print("%6.1f 秒  [假装十分钟到了] 背景：%s" % [test_t, _ctx()])
		reminders[0][0] = Time.get_unix_time_from_system() - 1.0
	elif test_act_i == n + 5:
		print("%6.1f 秒    提醒完了：还剩 %d 个，气泡还要留 %.1f 秒" % [test_t, reminders.size(), bubble_left])
		_on_menu(62)
		_fill_remind_menu()
		var items: Array = []
		for k in remind_menu.item_count:
			items.append(remind_menu.get_item_text(k))
		print("%6.1f 秒  [菜单：25 分钟番茄钟] 气泡：%s；菜单：%s" % [test_t, bubble_label.text, items])
	elif test_act_i == n + 6:
		_on_menu(70)
		print("%6.1f 秒  [菜单：取消那个] 还剩 %d 个，气泡：%s" % [test_t, reminders.size(), bubble_label.text])
		_add_reminder(5.0, "主人，走着走着也要提醒你哦！")
		reminders[0][0] = Time.get_unix_time_from_system() + 0.4
		_plan_walk(1, 1500.0 * s)
		print("%6.1f 秒  [走着的时候到点] 状态 %s" % [test_t, state])
	elif test_act_i == n + 7:
		print("%6.1f 秒    走着到点的那个：还剩 %d 个" % [test_t, reminders.size()])
	elif test_act_i == n + 13:
		print("%6.1f 秒  [假鼠标绕着头转圈]" % test_t)
		test_circ = test_t
	elif test_act_i == n + 14:
		test_mouse = Vector2i(pos + Vector2(WIN_W * 0.5 + 900.0, BUBBLE_SPACE) * s)
		print("%6.1f 秒  [没接大脑，跟她说「过来一下」] 鼠标 x %d，她 x %.0f" % [test_t, test_mouse.x, pos.x + WIN_W * 0.5 * s])
		_on_menu(8)
		_send_chat("过来一下")
	elif test_act_i == n + 15:
		print("%6.1f 秒    走过来了：她 x %.0f，鼠标 x %d" % [test_t, pos.x + WIN_W * 0.5 * s, test_mouse.x])
		test_mouse = Vector2i.ZERO
		print("%6.1f 秒  [主人走开了：她打瞌睡]" % test_t)
		_start_sleep()
		test_back = 1
		test_back_t = test_t
	elif test_act_i == n + 16:
		var c := Vector2(pos + sprite.position + head_box.get_center() * s + Vector2(0.0, 200.0) * s)
		test_mouse = Vector2i(c)
		for dbl in [false, true]:
			for pr in [true, false]:
				var ev := InputEventMouseButton.new()
				ev.button_index = MOUSE_BUTTON_LEFT
				ev.pressed = pr
				ev.double_click = dbl and pr
				ev.position = c - pos
				_input(ev)
		print("%6.1f 秒  [双击她] 状态 %s，动画 %s，戳的次数 %d" % [test_t, state, sprite.animation, pokes.size()])
		test_dbl = test_t
	elif test_act_i == n + 17 or test_act_i == n + 18:
		for k in 5:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_WHEEL_DOWN
			ev.pressed = true
			_input(ev)
		print("%6.1f 秒  [在她身上滚滚轮：挠痒痒%s] 动画 %s，气泡：%s；心情 %.0f" % [test_t, "（又来）" if test_act_i == n + 18 else "",
			sprite.animation, bubble_label.text, mood])
	elif test_act_i == n + 19:
		test_mouse = Vector2i(pos + sprite.position + Vector2(frame_size.x * 0.5, 380.0) * s)
		print("%6.1f 秒  [鼠标停在她身上不动]" % test_t)
	elif test_act_i == n + 20:
		if stare_cool <= 0.0:
			if test_t > test_act_t + 8.0:
				print("%6.1f 秒  鼠标停了 8 秒她没反应：状态 %s" % [test_t, state])
				get_tree().quit(1)
			return
		test_mouse = Vector2i.ZERO
		print("%6.1f 秒  [没接大脑，拖文件：毕业论文.docx]" % test_t)
		_on_files_dropped(PackedStringArray(["C:/x/毕业论文.docx"]))
	elif test_act_i == n + 21:
		print("%6.1f 秒  [没接大脑，拖文件：一首歌.mp3]" % test_t)
		_on_files_dropped(PackedStringArray(["C:/x/一首歌.mp3"]))
	elif test_act_i == n + 22:
		print("%6.1f 秒  [没接大脑，拖文件夹]" % test_t)
		_on_files_dropped(PackedStringArray([OS.get_executable_path().get_base_dir()]))
	elif test_act_i == n + 27:
		_start_talk("主人，今天过得怎么样？")
		var c := bubble.position + bubble.size * 0.5
		for pr in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = pr
			ev.position = c
			_input(ev)
		print("%6.1f 秒  [点她的气泡] 状态 %s，戳的次数 %d" % [test_t, state, pokes.size()])
		test_dbl = test_t
	elif test_act_i == n + 25 or test_act_i == n + 26:
		late_at = -1e9
		mouse_moved_at = clock
		if test_act_i == n + 26:
			late_n = 2
		_late_check(2)
	elif test_act_i == n + 23 or test_act_i == n + 24:
		var f2 := "smug" if test_act_i == n + 23 else "wink"
		_start_talk("说话带表情：%s～" % f2, false, f2)
		print("%6.1f 秒  [说话带表情 %s] 动画 %s（有这段 %s）" % [test_t, f2, sprite.animation, info["anims"].has("talk_" + f2)])
	elif test_act_i == n + 82:
		var now := Time.get_unix_time_from_system()
		var bias := int(Time.get_time_zone_from_system()["bias"]) * 60
		for md in [[12, 20], [12, 24], [12, 25], [12, 31], [3, 3]]:
			test_shift = Time.get_unix_time_from_datetime_dict({"year": 2026, "month": md[0], "day": md[1], "hour": 12, "minute": 0, "second": 0}) - bias - now
			var hd := _holiday()
			print("%6.1f 秒  [节日：假装今天是 %s] 节日 %s；背景「%s」；问好「%s」；闲聊 %s" % [test_t, _md(), hd.slice(0, 1), _holiday_note(),
				_hello_line(9) + (String(hd[1]) if not hd.is_empty() else ""), _holiday_soon() if hd.is_empty() else hd[3]])
		test_shift = Time.get_unix_time_from_datetime_dict({"year": 2027, "month": 1, "day": 1, "hour": 0, "minute": 0, "second": 30}) - bias - now
		today_day = "开着过零点"
		holiday_said = ""
		_today_tick(0.0)
		print("%6.1f 秒  [开着过零点到了 %s] 要说的 %s（%s）" % [test_t, _md(), mile_line, mile_act])
	elif test_act_i == n + 83:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		test_shift = 0.0
	elif test_act_i == n + 84:
		for tx in ["我的生日是3月14日", "生日 12/25 哦", "你的生日是几号？", "我生日是13月1日", "明天3月14日要考试"]:
			print("%6.1f 秒  [认生日]「%s」→ %s" % [test_t, tx, _parse_birthday(tx)])
		_chat_now("我的生日是%s" % _md_word(_md(3)))
	elif test_act_i == n + 85:
		print("%6.1f 秒    → 动画 %s，气泡：%s；菜单「%s」；背景「%s」；倒数「%s」" % [test_t, sprite.animation, bubble_label.text,
			set_menu.get_item_text(set_menu.get_item_index(38)), _holiday_note(), _holiday_soon()])
		test_shift = 3 * 86400.0
		print("%6.1f 秒    [假装到了生日那天 %s] 问好「%s」；闲聊「%s」" % [test_t, _md(), _hello_line(9) + String(_holiday()[1]), _holiday()[3]])
		test_shift = 0.0
		birthday = ""
	elif test_act_i == n + 86:
		test_hour = 12
		print("%6.1f 秒  [一起玩 → 今天吃什么？（12 点）]" % test_t)
		_on_menu(39)
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
	elif test_act_i == n + 87 or test_act_i == n + 88 or test_act_i == n + 89 or test_act_i == n + 90:
		if meal_wait or state != "idle" and state != "react":
			return
		print("%6.1f 秒    揭晓：%s；按钮 %s" % [test_t, bubble_label.text, _test_box()])
		_test_press("换一个" if test_act_i < n + 90 else "好吧～")
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
	elif test_act_i == n + 91:
		print("%6.1f 秒    最后：%s；推荐过 %s" % [test_t, bubble_label.text, meal_said])
		for h in [7, 23]:
			test_hour = h
			print("%6.1f 秒    %d 点吃的：%s" % [test_t, h, MEALS[_meal_kind()].slice(0, 3)])
		test_hour = 12
		quiz_said = {}
		print("%6.1f 秒    12 点她问：%s" % [test_t, _quiz_talk(true, "meal_ask")])
		test_hour = 15
		print("%6.1f 秒    15 点她问：%s" % [test_t, _quiz_talk(true, "meal_ask")])
		test_hour = -1
		say_line = ""
		say_choices = []
		quiz_cur = ""
		for tx in ["今天吃什么好呢", "奶茶还是咖啡？", "好困，我该去还是不去呢", "我还是不行", "你是谁"]:
			print("%6.1f 秒    没接大脑说「%s」→ %s" % [test_t, tx, _offline_reply(tx)])
	elif test_act_i == n + 92:
		todos = []
		for tx in ["帮我记一下：明天交报告", "记到小本子上 买牛奶", "帮我记一下我叫小林", "记下来", "十分钟后提醒我喝水", "今天好累",
				"下午要给妈妈打电话，别让我忘了", "我叫小林，帮我记住", "别让我忘了"]:
			print("%6.1f 秒  [认待办]「%s」→ %s" % [test_t, tx, _parse_todo(tx)])
		_chat_now("帮我记一下：明天交报告")
	elif test_act_i == n + 93:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		_chat_now("记到小本子上 买牛奶")
	elif test_act_i == n + 94:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		_fill_remind_menu()
		var items: Array = []
		for k in remind_menu.item_count:
			items.append(remind_menu.get_item_text(k))
		print("%6.1f 秒    菜单：%s" % [test_t, " ｜ ".join(items)])
		print("%6.1f 秒    背景：%s" % [test_t, _ctx().get_slice("你小本子上记着主人的待办：", 1).get_slice("；", 0)])
		print("%6.1f 秒    「好累」认做完 %d；「报告交了！」认做完 %d；「牛奶买了」认做完 %d" % [test_t, _parse_todo_done("好累"), _parse_todo_done("报告交了！"), _parse_todo_done("牛奶买了")])
		print("%6.1f 秒    大脑说的哪件：「交报告」→ %d；「周末买牛奶」→ %d；「洗衣服」→ %d" % [test_t, _todo_find("交报告"), _todo_find("周末买牛奶"), _todo_find("洗衣服")])
		if _todo_talk(true):
			pending = "say"
	elif test_act_i == n + 95:
		print("%6.1f 秒    问：%s；按钮 %s" % [test_t, bubble_label.text, _test_box()])
		_test_press("做完啦")
		print("%6.1f 秒    点「做完啦」→ 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
	elif test_act_i == n + 96:
		_chat_now("牛奶买了！")
	elif test_act_i == n + 97:
		print("%6.1f 秒    说「牛奶买了！」→ 动画 %s，气泡：%s；还剩 %s；今天：%s" % [test_t, sprite.animation, bubble_label.text, todos, _stats_note()])
		print("%6.1f 秒    日记：%s" % [test_t, _diary_line()])
	elif test_act_i == n + 98:
		_on_menu(58)
	elif test_act_i == n + 99:
		if relax_left > 0:
			return
		print("%6.1f 秒    问：%s；按钮 %s" % [test_t, bubble_label.text, _test_box()])
		_test_press("好多了")
		print("%6.1f 秒    点「好多了」→ 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		print("%6.1f 秒    没接大脑说「陪我放松一下」→ %s" % [test_t, _offline_reply("陪我放松一下")])
	elif test_act_i == n + 100:
		diary_log = {}
		_fill_diary_menu()
		var items: Array = []
		for k in diary_menu.item_count:
			items.append(diary_menu.get_item_text(k))
		print("%6.1f 秒  [哈基米的日记，还没有以前的] 菜单：%s" % [test_t, " ｜ ".join(items)])
		var was := day_stats.duplicate()
		today_day = _day_str(-1)
		day_stats = {"pat": 3, "feed": 1, "riddle": 2}
		print("%6.1f 秒  [过零点：昨天的日记存起来]" % test_t)
		_today_tick(0.0)
		day_stats = was
		diary_log[_day_str(-3)] = "12月3日　今天第一次见到主人……有点紧张，但是主人好温柔。"
		_fill_diary_menu()
		items = []
		for k in diary_menu.item_count:
			items.append(diary_menu.get_item_text(k))
		print("%6.1f 秒    菜单：%s" % [test_t, " ｜ ".join(items)])
		_on_menu(90)
	elif test_act_i == n + 101:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		_on_menu(91)
	elif test_act_i == n + 102:
		day_stats.erase("water")
		_fill_remind_menu()
		print("%6.1f 秒  [喝水打卡] 菜单第一项「%s」" % [test_t, remind_menu.get_item_text(0)])
		_on_menu(59)
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
	elif test_act_i == n + 103:
		day_stats["water"] = 6
		_chat_now("刚喝了一杯水")
	elif test_act_i == n + 104:
		print("%6.1f 秒    说「刚喝了一杯水」→ 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		_chat_now("喝水了")
	elif test_act_i == n + 105:
		print("%6.1f 秒    说「喝水了」→ 动画 %s，气泡：%s；今天：%s" % [test_t, sprite.animation, bubble_label.text, _stats_note()])
		print("%6.1f 秒    「十分钟后提醒我喝水」不算喝了：%s" % [test_t, RegEx.create_from_string("喝水了|喝了水|喝了一?杯水|喝完水|喝过水了").search("十分钟后提醒我喝水") == null])
		quiz_said = {}
		day_stats["water"] = 1
		for h in [10, 15, 20]:
			test_hour = h
			print("%6.1f 秒    %d 点、今天喝了 1 杯：问喝水 %s" % [test_t, h, _quiz_talk(true, "water_ask")])
		test_hour = -1
		say_line = ""
		say_choices = []
		quiz_cur = ""
	elif test_act_i == n + 106:
		brain.memory = [{"t": 0.0, "s": "主人叫小林"}, {"t": 0.0, "s": "主人喜欢喝奶茶"}, {"t": 0.0, "s": "主人在准备考研，每天晚上学到很晚"}]
		_fill_diary_menu()
		var items: Array = []
		for k in diary_menu.item_count:
			if diary_menu.get_item_id(k) >= 300 and not diary_menu.is_item_separator(k):
				items.append(diary_menu.get_item_text(k))
		print("%6.1f 秒  [一件件忘掉] 日记菜单里直接列着：%s" % [test_t, " ｜ ".join(items)])
		_on_menu(301)
		print("%6.1f 秒    → 动画 %s，气泡：%s；还记得 %s" % [test_t, sprite.animation, bubble_label.text, brain.memory.map(func(m): return m["s"])])
		brain.memory = []
	elif test_act_i == n + 107:
		_on_menu(57)
		guess_num = 42
	elif test_act_i == n + 108 or test_act_i == n + 109 or test_act_i == n + 110 or test_act_i == n + 111:
		var g: String = ["50", "我猜 20", "150", "42！"][test_act_i - n - 108]
		_chat_now(g)
		print("%6.1f 秒    → 动画 %s，气泡：%s；还在玩 %s" % [test_t, sprite.animation, bubble_label.text, guess_num >= 0])
	elif test_act_i == n + 112:
		_guess_start()
		_chat_now("不玩了，好累")
		print("%6.1f 秒    说「不玩了，好累」→ 还在玩 %s；气泡：%s；没接大脑说「猜数字吧」→ %s" % [test_t, guess_num >= 0, bubble_label.text, _offline_reply("猜数字吧")])
	elif test_act_i == n + 115:
		print("%6.1f 秒  [拆故事] %s" % [test_t, _story_split("从前，有一只小刺猬。它说：「晚安。」然后睡着了！好短。最后一句没有句号")])
		story_seen = []
		print("%6.1f 秒    一起玩菜单有「讲个故事」：%s" % [test_t, play_menu.get_item_index(45) >= 0])
		_on_menu(45)
	elif test_act_i == n + 116 or test_act_i == n + 117:
		if story_on or story_wait:
			test_act_t = test_t
			return
		print("%6.1f 秒    念完问：%s；按钮 %s（动画 %s）；讲过 %s" % [test_t, bubble_label.text, _test_box(), sprite.animation, story_seen])
		if test_act_i == n + 116:
			_test_press("再讲一个")
		else:
			_test_press("晚安" if _hour() >= 21 or _hour() < 5 else "好听！")
			print("%6.1f 秒    → 动画 %s，气泡：%s；今天：%s" % [test_t, sprite.animation, bubble_label.text, _stats_note()])
			print("%6.1f 秒    没接大脑说「给我讲个睡前故事吧」→ %s" % [test_t, _offline_reply("给我讲个睡前故事吧")])
			for h in [22, 15]:
				test_hour = h
				print("%6.1f 秒    %d 点问睡前故事：%s" % [test_t, h, _quiz_talk(true, "story_ask")])
				quiz_said.erase("story_ask")
			test_hour = -1
			say_line = ""
			say_choices = []
			quiz_cur = ""
	elif test_act_i == n + 118:
		countdowns = []
		for tx in ["12月20号考试", "期末考试是1月8日", "还有10天放寒假", "还有十天就放寒假了！", "1月5日要交论文", "我3月14日去了北京",
				"12月20号考试吗？", "倒数日：12月25日 圣诞派对", "我的生日是3月14日", "十分钟后提醒我喝水", "今天好累"]:
			var r := _parse_countdown(tx)
			print("%6.1f 秒  [认倒数日]「%s」→ %s" % [test_t, tx, ("%s，%s，还有 %d 天" % [r[0], _dn_word(int(r[1])), int(r[1]) - _today_dn()]) if not r.is_empty() else "不算"])
		_chat_now("12月20号考试")
	elif test_act_i == n + 119:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		_chat_now("还有3天放寒假啦")
	elif test_act_i == n + 120:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		countdowns.append(["答辩", _today_dn()])
		countdowns.append(["过期的", _today_dn(-1)])
		_countdown_tidy()
		_fill_remind_menu()
		var items: Array = []
		for k in remind_menu.item_count:
			items.append(remind_menu.get_item_text(k))
		print("%6.1f 秒    菜单：%s" % [test_t, " ｜ ".join(items)])
		print("%6.1f 秒    背景：%s；今天 %s；三天内 %s" % [test_t, _countdown_note(), _countdown_today(), _countdown_soon()])
		var cl: Array = []
		for i in 40:
			var x := _chat_line()
			if "「" in String(x[0]) and not String(x[0]) in cl:
				cl.append(String(x[0]))
		print("%6.1f 秒    闲聊里的倒数日：%s" % [test_t, cl])
		_on_menu(46 + countdowns.find(countdowns.filter(func(c): return String(c[0]) == "答辩")[0]))
	elif test_act_i == n + 121:
		for bd in ["3-14", ""]:
			birthday = bd
			print("%6.1f 秒  [没接大脑问生日（记着 %s）]「你还记得我生日是几号吗」→ %s" % [test_t, bd, _offline_reply("你还记得我生日是几号吗")])
		for tx in ["现在几点了", "今天几号呀", "今天星期几？", "我饿了", "我出门啦", "我回来了", "在吗", "好想你", "你是谁呀", "今天好开心",
				"我不开心", "好热啊", "我有点感冒了", "我想你帮我看看", "我讨厌下雨", "讨厌你", "你好笨啊"]:
			print("%6.1f 秒    没接大脑说「%s」→ %s" % [test_t, tx, _offline_reply(tx)])
		_chat_now("现在几点了")
	elif test_act_i == n + 122:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
	elif test_act_i == n + 123:
		mean_at = clock - 60.0
		print("%6.1f 秒  [没接大脑又被说「笨蛋」：生闷气]" % test_t)
		_chat_now("笨蛋")
		test_sulk = 1
		test_sulk_t = test_t
	elif test_act_i == n + 124:
		snack_times = []
		satiety = 20.0
		crave_day = today_day
		crave_i = 3
		crave_got = false
		print("%6.1f 秒  [今天想吃的点心] %s；背景：%s" % [test_t, _crave_word(), _ctx().get_slice("你今天特别想", 1).get_slice("；", 0)])
		var cl: Array = []
		test_hour = 15
		for k in 60:
			var x := _chat_line()
			if "好想" in String(x[0]) and not String(x[0]) in cl:
				cl.append(String(x[0]))
		test_hour = -1
		print("%6.1f 秒    闲聊：%s" % [test_t, cl])
		_feed(0)
	elif test_act_i == n + 125:
		_feed(3)
	elif test_act_i == n + 126:
		print("%6.1f 秒    吃到了 %s；背景里还有「想吃」%s；心情 %.0f" % [test_t, crave_got, "你今天特别想" in _ctx(), mood])
		_feed(3)
	elif test_act_i == n + 127:
		_sulk_start()
		pressed = true
		press_bubble = false
		held = 0
		press_t = clock - 1.2
		_hold_check()
		pressed = false
		_unhold()
		print("%6.1f 秒    牵手哄：状态 %s，动画 %s" % [test_t, state, sprite.animation])
	elif test_act_i == n + 128:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		todos = [["交报告", Time.get_unix_time_from_system()], ["买牛奶", Time.get_unix_time_from_system()]]
		countdowns = []
		var bd := birthday
		birthday = ""
		_hello()
		print("%6.1f 秒  [打开时问好，小本子上有两件] %s（%s）" % [test_t, say_line, "节日不提待办" if not _holiday().is_empty() else "提待办"])
		say_line = ""
		say_act = ""
		pending = ""
		birthday = bd
	elif test_act_i == n + 129:
		for tx in ["以后叫我小明吧", "你就叫我阿明好了", "叫我「店长」", "半小时后叫我", "明天叫我起床", "以后叫我主人就好", "叫我一声", "别叫我主人", "叫我什么好呢"]:
			print("%6.1f 秒  [认称呼]「%s」→「%s」" % [test_t, tx, _parse_call_me(tx)])
		_chat_now("以后就叫我小明吧")
	elif test_act_i == n + 130:
		print("%6.1f 秒    → 动画 %s，气泡：%s；菜单「%s」；背景「%s」" % [test_t, sprite.animation, bubble_label.text,
			set_menu.get_item_text(set_menu.get_item_index(229)), _ctx().get_slice("主人想让你叫", 1).get_slice("；", 0)])
		_show_bubble("主人，今天也辛苦啦～", 2.0)
		print("%6.1f 秒    换称呼后的气泡：%s" % [test_t, bubble_label.text])
		_chat_now("叫我主人就好")
	elif test_act_i == n + 131:
		print("%6.1f 秒    → 动画 %s，气泡：%s；称呼「%s」；菜单「%s」" % [test_t, sprite.animation, bubble_label.text, call_me,
			set_menu.get_item_text(set_menu.get_item_index(229))])
	elif test_act_i == n + 132:
		mouse_moved_at = clock - 700.0
		away_log = []
		for k in ["duster", "read", "sleep", "duster", "tea"]:
			_away_add(k)
		var fp := {}
		for k in 200:
			var a := _fidget_pick()
			fp[a] = int(fp.get(a, 0)) + 1
		print("%6.1f 秒  [主人不在时] 记了 %s → 「%s」；小动作 %s" % [test_t, away_log, _away_word(), fp])
		_on_master_back(700.0)
		mouse_moved_at = clock
	elif test_act_i == n + 133:
		print("%6.1f 秒    → 动画 %s，气泡：%s；记的清空了 %s" % [test_t, sprite.animation, bubble_label.text, away_log.is_empty()])
		away_log = ["sleep"]
		print("%6.1f 秒    只打了盹：「%s」" % [test_t, _away_word()])
		away_log = []
	elif test_act_i == n + 134:
		_quiz_talk(true, "call")
		_act(true)
		print("%6.1f 秒  [问怎么称呼] %s（选项 %s）" % [test_t, bubble_label.text, say_choices])
	elif test_act_i == n + 135:
		print("%6.1f 秒    按钮：%s" % [test_t, _test_box()])
		_test_press("我告诉你")
		print("%6.1f 秒    点了「我告诉你」：状态 %s，输入框「%s」，气泡：%s" % [test_t, state, chat_edit.text, bubble_label.text])
		_close_listen()
	elif test_act_i == n + 136:
		mouse_moved_at = clock
		mini_at = {}
		snack_times = []
		satiety = 20.0
		test_hour = 15
		var seen: Array = []
		for k in 5:
			mini_last = -1e9
			var ev := _mini_event(true)
			seen.append(ev)
		print("%6.1f 秒  [小插曲] 五次：%s" % [test_t, seen])
		mini_at = {}
		mini_last = clock
		print("%6.1f 秒    刚出过：%s（15 分钟内不再出）" % [test_t, _mini_event()])
		var ev2: Array = seen[0]
		_react(String(ev2[0]), String(ev2[1]))
		test_hour = -1
	elif test_act_i == n + 137:
		print("%6.1f 秒    → 动画 %s，背景里有「刚才」%s" % [test_t, sprite.animation, RegEx.create_from_string("喷嚏|肚子咕噜|差点摔倒|打嗝").search(_ctx()) != null])
		mini_at = {}
		mini_last = -1e9
	elif test_act_i == n + 138:
		master_feel = ["", ""]
		test_hour = 9
		print("%6.1f 秒  [问心情] 9 点：%s" % [test_t, _quiz_talk(true, "feel_ask")])
		test_hour = 15
		_quiz_talk(true, "feel_ask")
		test_hour = -1
		_act(true)
	elif test_act_i == n + 139:
		print("%6.1f 秒    按钮：%s" % [test_t, _test_box()])
		_test_press("不太好")
		print("%6.1f 秒    点了「不太好」→ 动画 %s，气泡：%s；记下 %s；再问 %s" % [test_t, sprite.animation, bubble_label.text, master_feel, _quiz_talk(true, "feel_ask")])
		quiz_cur = ""
		say_line = ""
		say_choices = []
	elif test_act_i == n + 140:
		master_feel = [_day_str(-1), "不太好"]
		var cd0 := countdowns
		countdowns = []
		_hello()
		countdowns = cd0
		print("%6.1f 秒  [第二天打开] %s（按钮 %s，题 %s）；背景「%s」" % [test_t, say_line, say_choices, quiz_cur, _ctx().get_slice("主人昨天说心情", 1).get_slice("；", 0)])
	elif test_act_i == n + 141:
		print("%6.1f 秒    → 动画 %s，按钮：%s" % [test_t, sprite.animation, _test_box()])
		_test_press("好多了")
		print("%6.1f 秒    点了「好多了」→ 动画 %s，气泡：%s；记下 %s" % [test_t, sprite.animation, bubble_label.text, master_feel])
	elif test_act_i == n + 142:
		master_feel = ["", ""]
	elif test_act_i == n + 143:
		presents = {}
		present_day = ""
		for tx in ["送你一朵花", "给你一颗星星～", "这个发卡送给哈基米", "送你回家", "我想送你个礼物", "花好漂亮"]:
			print("%6.1f 秒  [认礼物]「%s」→ %d" % [test_t, tx, _present_parse(tx)])
		_present(2)
	elif test_act_i == n + 144:
		_present(2)
	elif test_act_i == n + 145:
		var cl: Array = []
		for k in 80:
			var x := _chat_line()
			if "送的" in String(x[0]) and not String(x[0]) in cl:
				cl.append(String(x[0]))
		print("%6.1f 秒    收着：%s；闲聊：%s；背景「%s」；今天的事「%s」" % [test_t, presents, cl, _ctx().get_slice("主人送过你的礼物：", 1).get_slice("；", 0), _stats_note()])
		_chat_now("送你一朵花")
	elif test_act_i == n + 146:
		present_n = 3
		_present(3)
	elif test_act_i == n + 147:
		_sulk_start()
		_present(5)
		print("%6.1f 秒    生闷气时送星星：状态 %s，动画 %s" % [test_t, state, sprite.animation])
	elif test_act_i == n + 148:
		print("%6.1f 秒    → 动画 %s，气泡：%s；收着 %s" % [test_t, sprite.animation, bubble_label.text, presents])
		presents = {}
	elif test_act_i == n + 149:
		test_hour = 15
		wish_day = today_day
		wish_i = 0
		wish_base = int(day_stats.get("pat", 0))
		wish_done = false
		mile_line = ""
		var cl: Array = []
		for k in 60:
			var x := _chat_line()
			if "愿望" in String(x[0]) and not String(x[0]) in cl:
				cl.append(String(x[0]))
		print("%6.1f 秒  [今天的小愿望] %s；闲聊 %s；背景「%s」" % [test_t, WISHES[wish_i][4], cl, _ctx().get_slice("你今天有个小愿望：", 1).get_slice("；", 0)])
		_note("被主人摸了头")
		_note("被主人摸了头")
		print("%6.1f 秒    摸了两次：还差 %d 次，实现了 %s" % [test_t, _wish_left(), wish_done])
		cl = []
		for k in 60:
			var x := _chat_line()
			if "愿望" in String(x[0]) and not String(x[0]) in cl:
				cl.append(String(x[0]))
		print("%6.1f 秒    闲聊 %s" % [test_t, cl])
		_note("被主人摸了头")
		test_hour = -1
		print("%6.1f 秒    摸了三次：实现了 %s，要说的「%s」；日记「%s」" % [test_t, wish_done, mile_line, _diary_line()])
	elif test_act_i == n + 150:
		print("%6.1f 秒    → 动画 %s，气泡：%s；背景「%s」" % [test_t, sprite.animation, bubble_label.text, _ctx().get_slice("你今天的小愿望", 1).get_slice("；", 0)])
	elif test_act_i == n + 151:
		test_hop_max = 0.0
		print("%6.1f 秒  [蹦两下] 没接大脑说「我考过了！」→ %s" % [test_t, _offline_reply("我考过了！")])
		say_line = "好耶！主人好厉害！"
		say_act = "jump"
		say_face = ""
		_act(true)
		print("%6.1f 秒    状态 %s，动画 %s，蹦着 %s" % [test_t, state, sprite.animation, hop_t >= 0.0])
	elif test_act_i == n + 152:
		print("%6.1f 秒    最高 %.1f 像素，落地了 %s，位置回到原处 %s" % [test_t, test_hop_max, hop_t < 0.0, sprite.position.is_equal_approx(_base_pos()) and hop_y == 0.0])
	elif test_act_i == n + 153:
		test_skit_n = 0
		print("%6.1f 秒  [小剧场] 没接大脑说「表演个节目吧」→ %s" % [test_t, _offline_reply("表演个节目吧")])
		_on_menu(222)
	elif test_act_i == n + 154:
		if not skit_steps.is_empty() or test_skit_n == 0:
			test_act_t = test_t + 0.3
			return
		print("%6.1f 秒    演完了 %d 步：动画 %s，气泡：%s；背景里有「小剧场」%s" % [test_t, test_skit_n, sprite.animation, bubble_label.text, "小剧场" in _ctx()])
		test_skit_n = 0
		_skit(3)
	elif test_act_i == n + 155:
		if test_skit_n < 2:
			test_act_t = test_t + 0.3
			return
		print("%6.1f 秒    演到第 %d 步，主人点了「跟她说话」" % [test_t, test_skit_n])
		_on_menu(8)
		test_skit_cut = true
	elif test_act_i == n + 156:
		for tx in ["奶茶还是咖啡？", "好困，我该去还是不去呢", "帮我选：火锅、烧烤、披萨", "帮我选一个 红的/蓝的", "你是猫还是狗？", "抛硬币吧", "掷个骰子",
				"今天吃什么好呢", "还是算了吧", "十分钟后提醒我喝水还是喝茶"]:
			print("%6.1f 秒  [认做决定]「%s」→ %s" % [test_t, tx, _parse_pick(tx)])
		_chat_now("奶茶还是咖啡？")
	elif test_act_i == n + 157:
		_on_menu(221)
		var seen := {}
		var dup: Array = []
		var pms: Array = []
		for pm in [menu, act_menu, play_menu, snack_menu, present_menu, coax_menu, clip_menu, diary_menu, remind_menu, focus_menu, set_menu, brain_menu]:
			if not pm in pms:
				pms.append(pm)
		for pm in pms:
			for j in (pm as PopupMenu).item_count:
				if (pm as PopupMenu).get_item_submenu_node(j) != null or (pm as PopupMenu).is_item_separator(j):
					continue
				var iid := (pm as PopupMenu).get_item_id(j)
				if seen.has(iid):
					dup.append("%d（%s / %s）" % [iid, seen[iid], (pm as PopupMenu).get_item_text(j)])
				seen[iid] = (pm as PopupMenu).get_item_text(j)
		print("%6.1f 秒  [菜单 id] 一共 %d 个，重复的：%s" % [test_t, seen.size(), dup])
		if not dup.is_empty():
			get_tree().quit(1)
	elif test_act_i == n + 158:
		var ws0 := week_stats
		var wp0 := week_prev
		week_stats = {"wk": _week_key(), "t": 22800.0, "pat": 32, "chat": 50, "feed": 9, "story": 2}
		week_prev = {"wk": _week_key(1), "t": 16200.0, "pat": 20}
		print("%6.1f 秒  [一周小结] 这周：%s" % [test_t, _week_line(week_stats, false)])
		print("%6.1f 秒    上周：%s；空的：「%s」" % [test_t, _week_line(week_prev, true), _week_line({"wk": _week_key()}, false)])
		test_hour = 20
		print("%6.1f 秒    今天周%s 20 点问一周小结：%s" % [test_t, "日一二三四五六"[int(Time.get_datetime_dict_from_system()["weekday"])], _quiz_talk(true, "week_ask")])
		test_hour = -1
		quiz_cur = ""
		say_line = ""
		say_choices = []
		_on_menu(224)
		test_week = [ws0, wp0]
	elif test_act_i == n + 159:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		week_said = ""
		var cd0 := countdowns
		var mf0 := master_feel
		countdowns = []
		master_feel = ["", ""]
		_hello()
		print("%6.1f 秒  [新的一周打开] %s" % [test_t, say_line])
		say_line = ""
		say_act = ""
		pending = ""
		countdowns = cd0
		master_feel = mf0
		week_stats = test_week[0]
		week_prev = test_week[1]
	elif test_act_i == n + 160:
		for tx in ["(12+8)×3=", "7÷2", "3.5 * 4", "1/0", "https://example.com/a", "func _ready():\n\tprint(1)",
				"The quick brown fox jumps over the lazy dog.", "今天开会说了三件事。", "123", "2026-12-06", "138-1234-5678", "2026/12/6", "100-37"]:
			print("%6.1f 秒  [看复制的·认得的]「%s」→ %s" % [test_t, tx.replace("\n", "⏎"), _clip_offline(tx)])
		test_clip = ""
		_on_menu(225)
	elif test_act_i == n + 161:
		test_clip = "(12+8)×3="
		_on_menu(226)
		test_clip = ""
	elif test_act_i == n + 162:
		if pick_line != "":
			test_act_t = test_t + 0.3
			return
		print("%6.1f 秒    → %s（动画 %s）；菜单里：%s" % [test_t, bubble_label.text, sprite.animation, menu.get_item_text(menu.get_item_index(228))])
	elif test_act_i == n + 163:
		for tx in ["教你说「早上好喵」", "跟我学：喵喵喵", "我教你一句话：主人最帅", "你学我说：今天也要加油！", "教你说话", "教你说一句话",
				"教你做饭吧", "教你一招", "教你「晚安喵」", "跟我学 喵呜", "教你说话好不好？", "教你说「你好」？", "十分钟后提醒我教你说你好"]:
			print("%6.1f 秒  [认教说话]「%s」→「%s」" % [test_t, tx, _parse_teach(tx)])
		test_taught = taught.duplicate()
		taught = []
		_chat_now("教你说「早上好喵」")
	elif test_act_i == n + 164:
		print("%6.1f 秒    → 动画 %s，气泡：%s；记下 %s；背景里有「主人教过你说」%s" % [test_t, sprite.animation, bubble_label.text, taught, "主人教过你说：「早上好喵」" in _ctx()])
		var hits := 0
		var eg := ""
		for k in 60:
			var cl := String(_chat_line()[0])
			if "早上好喵" in cl:
				hits += 1
				eg = cl
		print("%6.1f 秒    闲着 60 句里说到 %d 次（比如：%s）" % [test_t, hits, eg])
		_fill_set_menu()
		var items: Array = []
		for j in set_menu.item_count:
			if set_menu.get_item_id(j) >= 238 and set_menu.get_item_id(j) < 252 or set_menu.get_item_text(j).begins_with("主人教的话"):
				items.append(set_menu.get_item_text(j))
		print("%6.1f 秒    设置 → 主人教的话：%s" % [test_t, items])
		_on_menu(240)
		print("%6.1f 秒    点了忘掉：%s → 还剩 %s" % [test_t, bubble_label.text, taught])
		taught = test_taught
	elif test_act_i == n + 165:
		test_bed = [bed_log.duplicate(), bed_said, bed_promise]
		bed_log = {_day_str(-1): 1540, _day_str(-2): 1500, _day_str(-3): 1380, _day_str(-4): 1560}
		bed_said = ""
		bed_promise = ""
		test_hour = 9
		print("%6.1f 秒  [作息] 昨晚 %s，最近五晚熬夜 %d 晚，本周 %d 晚；背景「%s」" % [test_t, _bed_word(1540), _bed_late_n(), _bed_week_n(0),
			_ctx().get_slice("主人昨晚", 1).get_slice("；", 0)])
		_bed_check(true)
		test_hour = -1
		_bed_check(true)
		print("%6.1f 秒    同一天再查：pending「%s」" % [test_t, pending])
	elif test_act_i == n + 166:
		print("%6.1f 秒    → 动画 %s，气泡：%s；按钮 %s" % [test_t, sprite.animation, bubble_label.text, _test_box()])
		_test_press("好，今晚早睡")
		print("%6.1f 秒    点了「好，今晚早睡」→ 答应的那天 %s；背景里有「答应你今晚早点睡」%s" % [test_t, bed_promise, "答应你今晚早点睡" in _ctx()])
	elif test_act_i == n + 167:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		bed_log = {_day_str(-1): 1530}
		bed_said = ""
		var o1 := _bed_offline()
		bed_log[_day_str(-1)] = 1580
		print("%6.1f 秒    只熬了一晚：%s；两点多：%s" % [test_t, o1, _bed_offline()])
		bed_promise = _day_str(-1)
		late_n = 0
		late_at = -1e9
		var ma := mouse_moved_at
		mouse_moved_at = clock
		_late_check(1)
		mouse_moved_at = ma
		print("%6.1f 秒    答应过的半夜 1 点：%s（%s）" % [test_t, say_line, say_act])
		say_line = ""
		pending = ""
		late_n = 0
		bed_log = test_bed[0]
		bed_said = test_bed[1]
		bed_promise = test_bed[2]
	elif test_act_i == n + 168:
		test_bondx = [life_stats.duplicate(), bond_lv, bond_pts, bond_cool.duplicate(), bond_day, bond_day_n, bond_today, company_acc, company_n]
		print("%6.1f 秒  [亲密度] 现在 %d 分 → Lv.%d（第 %d 天）；等级线 %s" % [test_t, _bond_pts(), _bond_lv(), _days_together(),
			" ".join(PackedStringArray(range(2, 11).map(func(x): return "Lv.%d=%d" % [x, _bond_need(x)])))])
		bond_pts = 197
		bond_lv = 2
		bond_cool = {}
		bond_day = today_day
		bond_day_n = 0
		bond_today = 0
		mile_line = ""
		var h0 := heart_n
		test_bond = true
		_count("chat")
		var a1 := _bond_pts()
		_count("chat")
		var a2 := _bond_pts()
		_count("pat")
		var a3 := _bond_pts()
		bond_day_n = BOND_DAY_CAP
		_count("feed")
		var a4 := _bond_pts()
		_count("focus")
		var a5 := _bond_pts()
		company_acc = BOND_COMPANY - 1.0
		_today_tick(2.0)
		var a6 := _bond_pts()
		test_bond = false
		print("%6.1f 秒    197 分起：聊一句 %d → 20 秒里再聊 %d → 摸头 %d → 小互动满了喂点心 %d → 专心完一轮 %d → 陪满 10 分钟 %d；飘了 %d 个 ♥；升到 Lv.%d，要说：%s（%s）；今天 +%d" % [
			test_t, a1, a2, a3, a4, a5, a6, heart_n - h0, bond_lv, mile_line, mile_act, bond_today])
	elif test_act_i == n + 169:
		if mile_line != "":
			test_act_t = test_t + 0.3
			return
		print("%6.1f 秒    → 动画 %s，气泡：%s；背景「%s」" % [test_t, sprite.animation, bubble_label.text, "你和主人：" + _ctx().get_slice("你和主人：", 1).get_slice("）", 0) + "）"])
		_fill_mood_item()
		print("%6.1f 秒    心情那行：%s；点它说：%s" % [test_t, menu.get_item_text(menu.get_item_index(25)), _mood_report()])
		life_stats = test_bondx[0]
		bond_lv = test_bondx[1]
		bond_pts = test_bondx[2]
		bond_cool = test_bondx[3]
		bond_day = test_bondx[4]
		bond_day_n = test_bondx[5]
		bond_today = test_bondx[6]
		company_acc = test_bondx[7]
		company_n = test_bondx[8]
	elif test_act_i == n + 170:
		_start_sleep()
		sleep_at = clock - 60.0
		test_dream = true
		_wake(true)
	elif test_act_i == n + 171:
		print("%6.1f 秒    → 动画 %s，气泡：%s；背景「%s」" % [test_t, sprite.animation, bubble_label.text, _ctx().get_slice("打盹时", 1).get_slice("；", 0)])
	elif test_act_i == n + 172:
		test_goodx = [good_log.duplicate(), today_t]
		good_log.erase(_day_str(0))
		today_t = 3600.0
		test_hour = 15
		print("%6.1f 秒  [每日一问] 15 点问：%s" % [test_t, _quiz_talk(true, "good_ask")])
		test_hour = 20
		print("%6.1f 秒    20 点问：%s" % [test_t, _quiz_talk(true, "good_ask")])
		test_hour = -1
		_act(true)
	elif test_act_i == n + 173:
		print("%6.1f 秒    → 动画 %s，气泡：%s；按钮 %s" % [test_t, sprite.animation, bubble_label.text, _test_box()])
		_test_press("我说说")
		print("%6.1f 秒    点了「我说说」→ 状态 %s，气泡：%s" % [test_t, state, bubble_label.text])
		_send_chat("今天终于把报告交上去了！")
	elif test_act_i == n + 174:
		print("%6.1f 秒    → 动画 %s，气泡：%s；记下「%s」；背景里有 %s" % [test_t, sprite.animation, bubble_label.text, good_log.get(_day_str(0), ""), "主人今天跟你说了一件好事" in _ctx()])
		print("%6.1f 秒    今天的日记：%s" % [test_t, _diary_line()])
		quiz_said.erase("good_ask")
		test_hour = 20
		print("%6.1f 秒    今天说过了再问：%s" % [test_t, _quiz_talk(true, "good_ask")])
		test_hour = -1
		good_log = test_goodx[0]
		today_t = float(test_goodx[1])
		quiz_cur = ""
		say_line = ""
		say_choices = []
	elif test_act_i == n + 175:
		for tx in ["我去吃饭了", "去洗个澡", "我要去开会了", "去睡个午觉", "上个厕所", "我去拿快递", "我去跑步啦", "我出门了", "去做饭咯",
				"你去吃饭了吗？", "我不去吃饭", "十分钟后提醒我去开会", "我在吃饭", "我们去吃饭吧？"]:
			var gx := _parse_going(tx)
			print("%6.1f 秒  [认去哪]「%s」→ %s" % [test_t, tx, GOING[gx][2] if gx >= 0 else "—"])
		_chat_now("我去吃饭了")
	elif test_act_i == n + 176:
		print("%6.1f 秒    → 动画 %s，气泡：%s；记下 %s" % [test_t, sprite.animation, bubble_label.text, going])
		going[1] = clock - 1500.0
		_on_master_back(1500.0)
		print("%6.1f 秒    25 分钟后回来：%s（%s）" % [test_t, say_line, say_act])
	elif test_act_i == n + 177:
		print("%6.1f 秒    → 动画 %s，气泡：%s；去哪清掉了 %s" % [test_t, sprite.animation, bubble_label.text, going.is_empty()])
	elif test_act_i == n + 178:
		for tx in ["我好像感冒了", "头好疼啊", "嗓子疼", "有点不舒服", "肚子好痛", "你感冒了吗？", "我没有发烧", "感冒好多了", "十分钟后提醒我吃感冒药"]:
			print("%6.1f 秒  [认不舒服]「%s」→「%s」" % [test_t, tx, _parse_sick(tx)])
		test_sickx = [sick.duplicate(), countdowns, master_feel]
		sick = []
		_chat_now("我好像感冒了，头好疼")
	elif test_act_i == n + 179:
		print("%6.1f 秒    → 动画 %s，气泡：%s；记下 %s；背景「%s」" % [test_t, sprite.animation, bubble_label.text, sick, _ctx().get_slice("主人今天说", 1).get_slice("；", 0)])
		var hits := 0
		for k in 40:
			if "好点了吗" in String(_chat_line()[0]) or "热茶" in String(_chat_line()[0]):
				hits += 1
		print("%6.1f 秒    闲着 40 句里关心了 %d 句" % [test_t, hits])
		sick = [_day_str(-1), "感冒"]
		countdowns = []
		master_feel = ["", ""]
		_hello()
		print("%6.1f 秒  [第二天打开] %s（按钮 %s，题 %s）" % [test_t, say_line, say_choices, quiz_cur])
	elif test_act_i == n + 180:
		print("%6.1f 秒    → 动画 %s，气泡：%s；按钮 %s" % [test_t, sprite.animation, bubble_label.text, _test_box()])
		_test_press("还没好")
		print("%6.1f 秒    点了「还没好」→ 记下 %s" % [test_t, sick])
	elif test_act_i == n + 181:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		_chat_now("感冒好多了！")
	elif test_act_i == n + 182:
		print("%6.1f 秒    说「感冒好多了！」→ 动画 %s，气泡：%s；记下 %s" % [test_t, sprite.animation, bubble_label.text, sick])
		sick = test_sickx[0]
		countdowns = test_sickx[1]
		master_feel = test_sickx[2]
		quiz_cur = ""
		say_choices = []
	elif test_act_i == n + 183:
		print("%6.1f 秒  [晚安] 没接大脑说「晚安～我去睡觉啦」→ %s" % [test_t, _offline_reply("晚安～我去睡觉啦")])
		test_hour = 23
		for tx in ["晚安～我去睡觉啦", "我睡了", "你去睡吧", "晚安哈基米", "十分钟后提醒我去睡觉", "今天好累"]:
			print("%6.1f 秒    23 点认「%s」→ %s" % [test_t, tx, _parse_night(tx)])
		test_hour = 15
		print("%6.1f 秒    15 点认「晚安」→ %s" % [test_t, _parse_night("晚安")])
		test_hour = -1
		_night_set()
	elif test_act_i == n + 184:
		night_said = clock - 300.0
		night_seen = clock - 90.0
		night_caught = -1e9
		mouse_moved_at = clock
		_night_check()
	elif test_act_i == n + 185:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		night_said = clock - 1000.0
		night_seen = clock - 90.0
		night_caught = clock - 700.0
		mouse_moved_at = clock
		_night_check()
	elif test_act_i == n + 186:
		print("%6.1f 秒    → 动画 %s，气泡：%s；再过一会儿：%s" % [test_t, sprite.animation, bubble_label.text, (night_n >= 2)])
		night_said = -1.0
		night_n = 0
	elif test_act_i == n + 187:
		test_streakx = [seen_dn, streak, countdowns, master_feel, sick]
		seen_dn = _today_dn() - 1
		streak = 6
		_streak_tick()
		print("%6.1f 秒  [连续来看她] 昨天也开着、连续 6 天 → 今天 %d 天" % [test_t, streak])
		countdowns = []
		master_feel = ["", ""]
		sick = []
		_hello()
		print("%6.1f 秒    问好：%s" % [test_t, say_line])
		say_line = ""
		say_choices = []
		quiz_cur = ""
		pending = ""
		seen_dn = _today_dn() - 5
		_streak_tick(true)
		print("%6.1f 秒  [好久不见] 隔了 %d 天打开，连续从 %d 算" % [test_t, miss_days, streak])
		_hello()
		print("%6.1f 秒    问好：%s（%s，按钮 %s，题 %s）；背景「%s」" % [test_t, say_line, say_act, say_choices, quiz_cur, "连续" in _ctx()])
	elif test_act_i == n + 188:
		print("%6.1f 秒    → 动画 %s，气泡：%s；按钮 %s" % [test_t, sprite.animation, bubble_label.text, _test_box()])
		_test_press("我回来了！")
	elif test_act_i == n + 189:
		print("%6.1f 秒    点了「我回来了！」→ 动画 %s，气泡：%s；再打开还委屈吗 %s" % [test_t, sprite.animation, bubble_label.text, miss_days > 0])
		seen_dn = int(test_streakx[0])
		streak = int(test_streakx[1])
		countdowns = test_streakx[2]
		master_feel = test_streakx[3]
		sick = test_streakx[4]
		quiz_cur = ""
		say_choices = []
	elif test_act_i == n + 190:
		test_offnow = 600
		for tx in ["我六点下班", "我一般下午五点半下班", "下班时间是18:00", "我 18:30 下班", "我早上八点下班", "下午5点10分提醒我下班", "你几点下班？", "我下班了", "还有两个小时下班"]:
			var pv := _parse_offwork(tx)
			print("%6.1f 秒  [认下班时间]「%s」→ %s" % [test_t, tx, _hm(pv) if pv >= 0 else "—"])
		_chat_now("我六点下班")
	elif test_act_i == n + 191:
		print("%6.1f 秒    → 动画 %s，气泡：%s；记下 %s；背景「%s」" % [test_t, sprite.animation, bubble_label.text, _hm(off_at), "下班" in _ctx()])
		test_offnow = 1072
		test_offwd = 3
		mouse_moved_at = clock
		_off_check()
	elif test_act_i == n + 192:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		test_offnow = 1080
		test_offwd = 5
		mouse_moved_at = clock
		_off_check()
	elif test_act_i == n + 193:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		_off_check()
		print("%6.1f 秒    同一分钟再查一次：%s" % [test_t, "没喊" if pending == "" else "又喊了"])
		test_offnow = 1143
		mouse_moved_at = clock
		_off_check()
	elif test_act_i == n + 194:
		print("%6.1f 秒    → 动画 %s，气泡：%s；按钮 %s" % [test_t, sprite.animation, bubble_label.text, _test_box()])
		_test_press("在加班…")
	elif test_act_i == n + 195:
		print("%6.1f 秒    点了「在加班…」→ 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		test_offwd = 6
		test_offnow = 1075
		off_said = {}
		_off_check()
		print("%6.1f 秒    周六到点：%s" % [test_t, "没喊" if pending == "" else "喊了"])
		off_at = -1
		off_said = {}
		test_offnow = -1
		test_offwd = -1
		quiz_cur = ""
		say_choices = []
	elif test_act_i == n + 196:
		test_chain = "一心一意"
		_chain_start()
	elif test_act_i == n + 197:
		_chat_now("我接：意气风发！")
	elif test_act_i == n + 198:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		_chat_now("天长地久")
	elif test_act_i == n + 199:
		print("%6.1f 秒    → 动画 %s，气泡：%s；错了 %d 次" % [test_t, sprite.animation, bubble_label.text, chain_bad])
		chain_last = "风平浪静"
		_chat_now("静观其变")
	elif test_act_i == n + 200:
		print("%6.1f 秒    → 动画 %s，气泡：%s；还玩着 %s，接了 %d 个" % [test_t, sprite.animation, bubble_label.text, chain_on, chain_n])
		_on_menu(237)
	elif test_act_i == n + 201:
		_chat_now("不会，我认输")
	elif test_act_i == n + 202:
		print("%6.1f 秒    → 动画 %s，气泡：%s；还玩着 %s；背景里没了 %s" % [test_t, sprite.animation, bubble_label.text, chain_on, not "正在玩成语接龙" in _ctx()])
		test_chain = ""
	elif test_act_i == n + 203:
		for tx in ["午饭花了25", "买奶茶花了18块", "打车 32 元", "今天中午吃饭花了25.5", "充话费五十块", "吃了两块蛋糕", "花了20分钟", "你花了多少？", "我有100块", "十分钟后提醒我交电费"]:
			var pv := _parse_spend(tx)
			print("%6.1f 秒  [认记账]「%s」→ %s" % [test_t, tx, "%s %s 元" % [pv[0], _money(float(pv[1]))] if not pv.is_empty() else "—"])
		test_spendx = spend_log.duplicate(true)
		spend_log = {}
		_chat_now("午饭花了25")
	elif test_act_i == n + 204:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		_chat_now("买奶茶花了18块")
	elif test_act_i == n + 205:
		print("%6.1f 秒    → 动画 %s，气泡：%s；背景「%s」" % [test_t, sprite.animation, bubble_label.text, "小账本" in _ctx()])
		_chat_now("今天花了多少？")
	elif test_act_i == n + 206:
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		_fill_remind_menu()
		var rl: Array = []
		for j in remind_menu.item_count:
			if remind_menu.get_item_id(j) >= 270 and remind_menu.get_item_id(j) < 285 and not remind_menu.is_item_separator(j):
				rl.append(remind_menu.get_item_text(j))
		print("%6.1f 秒    右键菜单里：%s；日记「%s」" % [test_t, rl, "记了 2 笔" in _diary_line()])
		_on_menu(290)
	elif test_act_i == n + 207:
		print("%6.1f 秒    → 动画 %s，气泡：%s；还剩 %s" % [test_t, sprite.animation, bubble_label.text, spend_log.get(_day_str(0), [])])
		spend_log = test_spendx
		say_line = String(_quiz("chain_ask")[0])
		say_act = "curious"
		say_face = ""
		say_choices = ["好呀", "下次吧"]
		quiz_cur = "chain_ask"
		pending = "say"
	elif test_act_i == n + 208:
		print("%6.1f 秒  [邀请玩成语接龙] 气泡：%s；按钮 %s" % [test_t, bubble_label.text, _test_box()])
		_test_press("好呀")
	elif test_act_i == n + 209:
		print("%6.1f 秒    点了「好呀」→ 还玩着 %s，气泡：%s" % [test_t, chain_on, bubble_label.text])
		chain_on = false
		chain_listen = false
		quiz_cur = ""
		say_choices = []
	elif test_act_i == n + 210:
		var bx := bond_lv
		for lv in [1, 3, 6]:
			bond_lv = lv
			var nb := 0
			var eg := ""
			ctx_said = {}
			for k in 200:
				var cl := _chat_line()
				for lv2 in BOND_TALK.size():
					for bt in BOND_TALK[lv2]:
						if String(bt[0]) == String(cl[0]):
							nb += 1
							eg = String(cl[0])
			var np := 0
			var pe := ""
			for k in 200:
				var pw := _pat_word()
				for bp in BOND_PAT:
					if pw in bp:
						np += 1
						pe = pw
			print("%6.1f 秒  [亲密度悄悄话] Lv.%d：闲着 200 句里 %d 句（%s），摸头 200 次里 %d 句（%s）" % [test_t, lv, nb, eg, np, pe])
		bond_lv = bx
	elif test_act_i == n + 211:
		test_truthx = [truth_asked.duplicate(), brain.memory.duplicate(true)]
		truth_asked = []
		print("%6.1f 秒  [问我一个问题] 邀请：%s" % [test_t, _quiz_talk(true, "truth_ask")])
		_act(true)
	elif test_act_i == n + 212:
		print("%6.1f 秒    → 动画 %s，气泡：%s；按钮 %s" % [test_t, sprite.animation, bubble_label.text, _test_box()])
		test_truth = 0
		_test_press("问吧")
		print("%6.1f 秒    点了「问吧」→ 状态 %s，气泡：%s" % [test_t, state, bubble_label.text])
		_send_chat("我最喜欢吃火锅！")
	elif test_act_i == n + 213:
		print("%6.1f 秒    → 动画 %s，气泡：%s；记忆最后一条「%s」" % [test_t, sprite.animation, bubble_label.text, brain.memory[-1]["s"] if not brain.memory.is_empty() else ""])
		test_truth = 12
		_truth_ask()
		_send_chat("这是秘密～")
	elif test_act_i == n + 214:
		print("%6.1f 秒    → 动画 %s，气泡：%s；记忆条数没变 %s；问过 %s" % [test_t, sprite.animation, bubble_label.text, brain.memory.size() == (test_truthx[1] as Array).size() + 1, truth_asked])
		test_truth = -1
		truth_asked = test_truthx[0]
		brain.memory = test_truthx[1]
		quiz_cur = ""
		say_choices = []
	elif test_act_i == n + 215:
		test_truth = 0
		_truth_ask()
		_send_chat("嗯，我最喜欢吃火锅！")
	elif test_act_i == n + 216:
		print("%6.1f 秒  [问我一个问题] 答「嗯，我最喜欢吃火锅！」→ 气泡：%s；记忆「%s」" % [test_t, bubble_label.text, brain.memory[-1]["s"]])
		brain.memory.pop_back()
		truth_asked.pop_back()
		test_truth = -1
	elif test_act_i == n + 217:
		test_ny = [12, 31, 23, 59, 50]
		_ny_check()
		test_ny = [12, 31, 23, 59, 55]
		_ny_check()
		test_ny = [12, 31, 23, 59, 59]
		_ny_check()
		test_ny = [1, 1, 0, 0, 0]
		_ny_check()
	elif test_act_i == n + 218:
		if mile_line != "":
			test_act_t = test_t + 0.3
			return
		print("%6.1f 秒    → 动画 %s，气泡：%s；元旦那句不重说 %s" % [test_t, sprite.animation, bubble_label.text, holiday_said == "1-1"])
		test_ny = []
		holiday_said = ""
	elif test_act_i == n + 219:
		set_meta("lv0", bond_lv)
		bond_lv = maxi(bond_lv, LETTER_LV)
		print("%6.1f 秒  [给主人的一封信] 程序拼的：%s" % [test_t, " / ".join(PackedStringArray(_letter_parts()))])
		_fill_diary_menu()
		_on_menu(253)
	elif test_act_i == n + 220:
		if story_on or quiz_cur != "letter_end":
			test_act_t = test_t + 0.3
			return
		print("%6.1f 秒    念完了 → 动画 %s，气泡：%s；按钮 %s" % [test_t, sprite.animation, bubble_label.text, _test_box()])
		_test_press("好感动！")
	elif test_act_i == n + 221:
		print("%6.1f 秒    点了「好感动！」→ 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		quiz_cur = ""
		say_choices = []
		bond_lv = int(get_meta("lv0", bond_lv))
	elif test_act_i == n + 222:
		_fill_set_menu()
		_fill_brain_menu()
		_fill_remind_menu()
		_fill_diary_menu()
		_fill_play_menu()
		var deep: Array = []
		for j in menu.item_count:
			var sm := menu.get_item_submenu_node(j)
			if sm is PopupMenu:
				for k in (sm as PopupMenu).item_count:
					if (sm as PopupMenu).get_item_submenu_node(k) != null:
						deep.append("%s → %s" % [menu.get_item_text(j), (sm as PopupMenu).get_item_text(k)])
		var items: Array = []
		for k in set_menu.item_count:
			items.append("【%s】" % set_menu.get_item_text(k) if set_menu.is_item_separator(k) else set_menu.get_item_text(k))
		print("%6.1f 秒  [右键菜单] 第三层子菜单：%s；设置：%s" % [test_t, deep, " ｜ ".join(items)])
		var keep := rules.duplicate()
		var sid := SCREEN_CYCLE + 1
		var before := _rule(1) if screens.size() > 1 else "-"
		_on_menu(sid)
		_fill_set_menu()
		print("%6.1f 秒    设置里点 screens[1] 那行：%s → %s；现在那行「%s」" % [test_t, before, _rule(1) if screens.size() > 1 else "-", set_menu.get_item_text(set_menu.get_item_index(sid)) if set_menu.get_item_index(sid) >= 0 else "（只有一块屏）"])
		rules = keep
		_save_settings()
		if not deep.is_empty():
			get_tree().quit(1)
	elif test_act_i == n + 223:
		test_soften = true
		react_last.erase("shy")
		_react("shy", "第一次害羞")
		var a1: String = settle_anim if settle_anim != "" else String(sprite.animation)
		_to_idle()
		_react("shy", "又害羞了")
		var a2: String = settle_anim if settle_anim != "" else String(sprite.animation)
		_to_idle()
		react_forced = true
		_react("shy", "菜单点的害羞")
		var a3: String = settle_anim if settle_anim != "" else String(sprite.animation)
		_to_idle()
		test_soften = false
		print("%6.1f 秒  [动作别老重复] 第一次 %s，刚做过又来 %s，菜单点的 %s" % [test_t, a1, a2, a3])
		if a1 != "shy" or a2 != "talk_shy" or a3 != "shy":
			print("!!! 换动作不对")
	elif test_act_i == n + 224:
		var rm0 := reminders.duplicate()
		var td0 := todos.duplicate()
		reminders = []
		for i in 7:
			reminders.append([Time.get_unix_time_from_system() + 600.0 * (i + 1), "提醒 %d" % (i + 1)])
		todos = []
		for i in 9:
			todos.append(["待办 %d" % (i + 1), Time.get_unix_time_from_system()])
		_fill_remind_menu()
		var ix := remind_menu.get_item_index(264)
		print("%6.1f 秒  [小本本列不下] 菜单：%s" % [test_t, remind_menu.get_item_text(ix) if ix >= 0 else "（没有那项！）"])
		_on_menu(264)
		reminders = rm0
		todos = td0
	elif test_act_i == n + 239:
		var c := Vector2(pos + sprite.position + head_box.get_center() * s + Vector2(0.0, 200.0) * s)
		test_mouse = Vector2i(c)
		var cx0 := pos.x + WIN_W * 0.5 * s
		for pr in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_MIDDLE
			ev.pressed = pr
			ev.position = c - pos
			_input(ev)
		print("%6.1f 秒  [中键点她：躲到另一边] 从 %.0f 起跑，状态 %s，动画 %s（腿 %.0f 倍速），戳的次数 %d" % [test_t, cx0, state, sprite.animation, sprite.speed_scale, pokes.size()])
		if state != "dash":
			print("%6.1f 秒  中键点她以后没跑起来" % test_t)
			get_tree().quit(1)
		test_dodge = test_t
	elif test_act_i == n + 240:
		var keep := [life_stats.duplicate(), bond_word, bond_word_by, self_word, company_n, bed_log.duplicate()]
		life_stats = {"chat": 13, "choice": 9, "coax": 1, "feed": 4, "found": 1, "gift": 2, "hide": 1, "hold": 11, "pat": 1, "poke": 1,
			"present": 2, "story": 1, "throw": 21, "tickle": 5}
		var mg := _bond_migrate()
		bond_word = ""
		bond_word_by = ""
		var w1 := _diary_words_off()
		var w1b := _diary_words_off()
		life_stats["riddle"] = 40
		bed_log = {"2026-12-1": 1500, "2026-12-2": 1520, "2026-12-3": 1530}
		var w2 := _diary_words_off()
		var w3 := _diary_words("一起熬夜的搭子", "好奇、嘴硬、爱较真")
		var w4 := _bond_word_off()
		var w5 := _diary_words_off()
		print("%6.1f 秒  [我们 / 我] 以前的存档换算 %d 分（Lv.%d）；程序拼：%s ／ 再拼一次没变「%s」／ 多了猜谜和熬夜：%s ／ 她自己写：%s ／ 之后程序还会拼「%s」但不改：「%s」，现在「我们」%s、「我」%s" % [
			test_t, mg, 1 + int(sqrt(float(mg) / BOND_STEP)), w1, w1b, w2, w3, w4, w5, bond_word, self_word])
		print("%6.1f 秒    给大脑的长期记忆开头：%s" % [test_t, _long_memory("chat", "").get_slice("\n", 0).left(90)])
		life_stats = keep[0]
		bond_word = keep[1]
		bond_word_by = keep[2]
		self_word = keep[3]
		company_n = keep[4]
		bed_log = keep[5]
	elif test_act_i == n + 241:
		var st0 := stay
		_panel_open()
		_panel_open()
		var tabs: Array = panel_view.spec.get("tabs", [])
		print("%6.1f 秒  [面板] 开着 %s，%d 页：%s；放大 %.1f 倍" % [test_t, _panel_up(), tabs.size(), "、".join(PackedStringArray(tabs.map(func(t): return String(t["name"])))), panel_win.content_scale_factor])
		var built: Array = []
		for i in tabs.size():
			panel_view.select_tab(i)
			built.append("%s %d 张卡片" % [tabs[i]["name"], panel_view.body.get_child_count()])
		print("%6.1f 秒    每页搭出来：%s" % [test_t, "，".join(PackedStringArray(built))])
		var kk := panel_win.content_scale_factor
		var z0 := panel_win.size
		panel_unit = Vector2(z0) / kk
		panel_win.content_scale_factor = kk * 0.5
		panel_dpi_t = 0.0
		_panel_tick(0.0)
		print("%6.1f 秒    换屏：放大 %.1f → %.1f，窗口 %s → %s%s" % [test_t, kk * 0.5, panel_win.content_scale_factor, z0, panel_win.size,
			"" if panel_win.size == z0 and absf(panel_win.content_scale_factor - kk) < 0.01 else "  ← 不对"])
		panel_view.select_tab(0)
		panel_view.find_f("待着别动").call()
		panel_view.refresh()
		var line := ""
		for l in panel_view.dump().split("\n"):
			if l.contains("待着别动"):
				line = l.strip_edges()
		print("%6.1f 秒    点了「待着别动」：stay %s，面板上那行「%s」" % [test_t, stay, line])
		if not stay or not line.contains("[开]"):
			print("%6.1f 秒  面板开关没跟上" % test_t)
			get_tree().quit(1)
		var a0 := String(sprite.animation)
		satiety = 50.0
		panel_view.find_f("草莓蛋糕 +%d" % SNACKS[0][3]).call()
		print("%6.1f 秒    点了「草莓蛋糕」：%s → 状态 %s，饱食度 %.0f；她走不走开：w_walk 闸 %s" % [test_t, a0, state, satiety, _panel_up()])
		var fm0 := focus_mins
		_set_focus_mins(37)
		panel_view.refresh(true)
		var fl := ""
		for l in panel_view.dump().split("\n"):
			if l.contains("陪我专心") and l.contains("分钟"):
				fl = l.strip_edges()
		panel_view.find_f("开始").call()
		print("%6.1f 秒    专心设 37 分钟点「开始」：开着 %s，一轮 %.0f 分钟；那行「%s」" % [test_t, focus_on, focus_len / 60.0, fl])
		if not focus_on or absf(focus_len - 37.0 * 60.0) > 0.1 or not fl.contains("[−37+]"):
			print("%6.1f 秒  自定义专心时长没生效" % test_t)
			get_tree().quit(1)
		_stop_focus()
		focus_mins = fm0
		_panel_close()
		print("%6.1f 秒    关掉面板：开着 %s" % [test_t, _panel_up()])
		stay = st0
		menu.set_item_checked(menu.get_item_index(3), stay)
	elif test_act_i == n + 242:
		var dl0 := diary_log.duplicate()
		var db0 := diary_by.duplicate()
		var dk0 := diary_lock.duplicate()
		var ds0 := diary_seen.duplicate()
		var lv0 := bond_lv
		var p0 := bond_pts
		var tb0 := test_bond
		var ml0 := mile_line
		var a := _day_str(-2)
		var b := _day_str(-1)
		diary_log = {}
		diary_by = {}
		diary_log[a] = "%s　今天主人教我玩接龙，我输了三次，可是好开心。" % _md_word(a.substr(a.find("-") + 1))
		diary_log[b] = "%s　主人今天很晚才睡，我偷偷数了他打了几个哈欠。" % _md_word(b.substr(b.find("-") + 1))
		diary_by[a] = "brain"
		diary_by[b] = "brain"
		diary_lock[a] = 2
		diary_lock[b] = 3
		diary_seen = []
		bond_lv = 2
		bond_pts = _bond_need(2) + 5
		print("%6.1f 秒  [日记彩蛋] Lv.2：%s 锁着 %s，%s 锁着 %s；新的 %s" % [test_t, a, _page_locked(a), b, _page_locked(b), _diary_new()])
		_diary_old(b)
		var shy := bubble_label.text
		var dtab: Dictionary = _panel_spec()["tabs"][5]
		var chips := ""
		for c in dtab["cards"]:
			for r in c["rows"]:
				if r.has("chips"):
					chips += " ".join(PackedStringArray(r["chips"].map(func(ch): return "[%s%s]" % ["🔒" if ch.size() > 4 and String(ch[4]) == "lock" else "", ch[0]])))
		print("%6.1f 秒    点锁着的那页：%s；日记页（角标「%s」）：%s" % [test_t, shy, dtab.get("badge", ""), chips])
		_letter()
		print("%6.1f 秒    Lv.2 要信：%s" % [test_t, bubble_label.text])
		var ok1 := _page_locked(b) and _page_locked(a) and shy.contains("Lv.3") and chips.contains("🔒") and bubble_label.text.contains("Lv.3")
		test_bond = true
		mile_line = ""
		bond_pts = _bond_need(3) + 1
		_bond_check()
		var up := mile_line
		print("%6.1f 秒    升到 Lv.%d：%s；%s 锁着 %s，新的 %s" % [test_t, bond_lv, up, b, _page_locked(b), _diary_new()])
		_diary_old(b)
		print("%6.1f 秒    再点那页：%s（看过了：新的 %s）" % [test_t, bubble_label.text, _diary_new()])
		var ok2 := not _page_locked(b) and not _page_locked(a) and up.contains("两页") and up.contains("信") and not _diary_new().has(b) and _diary_new().has(a)
		if not ok1 or not ok2:
			print("%6.1f 秒  日记彩蛋没对上（%s %s）" % [test_t, ok1, ok2])
			get_tree().quit(1)
		diary_log = dl0
		diary_by = db0
		diary_lock = dk0
		diary_seen = ds0
		bond_lv = lv0
		bond_pts = p0
		test_bond = tb0
		mile_line = ml0
	elif test_act_i == n + 243:
		var lv0 := bond_lv
		var p0 := bond_pts
		var tb0 := test_bond
		var ml0 := mile_line
		var al0 := album.duplicate()
		var sd0 := secret_day
		bond_lv = 3
		bond_pts = _bond_need(3) + 1
		var tone3 := _ctx().contains("要好：")
		test_lock = true
		var act3 := not _act_ok("love") and _act_ok("wink") and _act_lv("love") == "happy" and _act_lv("nod") == "nod" \
			and _act_lv("pout") == "pout" and not _lv_gate(COME_LV) and not _lv_gate(PATSLEEP_LV)
		var atab: Dictionary = _panel_spec()["tabs"][2]
		var achips := ""
		for c in atab["cards"]:
			for r in c["rows"]:
				if r.has("chips"):
					for ch in r["chips"]:
						if ch.size() > 4 and String(ch[4]) == "lock":
							achips += "[%s]" % ch[0]
		test_lock = false
		print("%6.1f 秒  [Lv.3 动作] 比心锁着、眨眼解锁 %s；动作页锁着的：%s；给大脑的：%s" % [test_t, act3, achips, _locked_acts()])
		act3 = act3 and achips.contains("比心 · Lv.6") and not achips.contains("眨眨眼")
		var gate3 := not _lv_ok("最喜欢主人了～") and not _lv_ok("哈基米想主人了") and _lv_ok("让我想想主人这顿吃什么")
		var love3 := ""
		for ki in 30:
			love3 += brain_line("love") + brain_line("hold_long")
		gate3 = gate3 and re_like.search(love3) == null
		_secret()
		var s3 := bubble_label.text
		_mind()
		var m3 := bubble_label.text
		var ptab: Dictionary = _panel_spec()["tabs"][1]
		var locks := 0
		for c in ptab["cards"]:
			for r in c["rows"]:
				if r.has("chips"):
					for ch in r["chips"]:
						if ch.size() > 4 and String(ch[4]) == "lock":
							locks += 1
		var hi3 := true
		for ki in 20:
			hi3 = hi3 and String(brain_line("pat")) in LINES_HI["pat"]
		var keep_lv := bond_lv
		bond_lv = 2
		var lo2 := true
		for ki in 20:
			lo2 = lo2 and String(brain_line("pat")) in LINES["pat"]
		bond_lv = 1
		var cold1 := 0
		var ok1 := true
		for ki in 40:
			var t1 := String(brain_line("pat"))
			ok1 = ok1 and (t1 in LINES["pat"] or t1 in LINES_COLD["pat"])
			if t1 in LINES_COLD["pat"]:
				cold1 += 1
		bond_lv = 4
		var ok4 := true
		for ki in 40:
			ok4 = ok4 and String(brain_line("pat")) in LINES_HI["pat"]
		bond_lv = 5
		var top5 := 0
		var ok5 := true
		for ki in 40:
			var t5 := String(brain_line("pat"))
			ok5 = ok5 and (t5 in LINES_HI["pat"] or t5 in LINES_TOP["pat"]) and _lv_ok(t5)
			if t5 in LINES_TOP["pat"]:
				top5 += 1
		bond_lv = 6
		var like6 := false
		for ki in 60:
			like6 = like6 or re_like.search(String(brain_line("pat"))) != null
		bond_lv = keep_lv
		print("%6.1f 秒  [台词两档] Lv.3 摸头说的都在熟的那档 %s；Lv.2 都在生的那档 %s；分了档的 %d 类" % [test_t, hi3, lo2, LINES_HI.size()])
		print("%6.1f 秒  [台词四层] Lv.1 摸头 40 句里生分的 %d 句（都在客气 + 生分里 %s）；Lv.4 都在熟的那档 %s；Lv.5 亲的 %d 句（没说喜欢 %s）；Lv.6 说了喜欢 %s；生分 %d 类、亲 %d 类" % [test_t, cold1, ok1, ok4, top5, ok5, like6, LINES_COLD.size(), LINES_TOP.size()])
		if not hi3 or not lo2 or not ok1 or cold1 == 0 or not ok4 or not ok5 or top5 == 0 or not like6:
			print("%6.1f 秒  !!! 台词四层没对上" % test_t)
		print("%6.1f 秒  [亲密度 Lv.3] 分寸进了给大脑的那段 %s；要小秘密：%s；猜心情：%s；陪陪我页锁着 %d 个" % [test_t, tone3, s3, m3, locks])
		test_bond = true
		mile_line = ""
		bond_pts = _bond_need(6) + 1
		_bond_check()
		var up := mile_line
		print("%6.1f 秒    升到 Lv.%d：%s" % [test_t, bond_lv, up])
		secret_day = ""
		_secret()
		var s6 := bubble_label.text
		_secret()
		var s6b := bubble_label.text
		_mind()
		var m6 := bubble_label.text
		var dtab: Dictionary = _panel_spec()["tabs"][5]
		var alb := ""
		for c in dtab["cards"]:
			if String(c.get("title", "")) == "纪念册":
				for r in c["rows"]:
					if r.has("t"):
						alb += "｜%s：%s" % [r["t"], r["d"]]
		print("%6.1f 秒    小秘密：%s；再要一次：%s；猜心情：%s" % [test_t, s6, s6b, m6])
		print("%6.1f 秒    纪念册%s" % [test_t, alb])
		print("%6.1f 秒    解锁那行：%s" % [test_t, _unlock_word()])
		var gate6 := _lv_ok("最喜欢主人了～") and _lv_ok("哈基米想主人了")
		test_lock = true
		var act6 := _act_ok("love") and _act_lv("love") == "love"
		test_lock = false
		print("%6.1f 秒    Lv.3 挡住喜欢 / 想你：%s；Lv.6 放开：%s；升 Lv.6 说出口：%s；名字 %s；Lv.6 比心 %s" % [test_t, gate3, gate6, up.contains("喜欢上你"), _bond_name(), act6])
		var ok := act3 and act6 and gate3 and gate6 and up.contains("喜欢上你") and _bond_name() == "喜欢" and tone3 and s3.contains("Lv.4") and m3.contains("Lv.5") and locks >= 2 and up.contains("秘密") and up.contains("纪念册") \
			and not s6.contains("Lv.") and s6b.contains("说过") and not m6.contains("Lv.") and alb.contains("第一次见面") and alb.contains("Lv.6")
		bond_lv = lv0
		bond_pts = p0
		test_bond = tb0
		mile_line = ml0
		album = al0
		secret_day = sd0
		if not ok:
			print("%6.1f 秒  亲密度解锁没对上" % test_t)
			get_tree().quit(1)
	elif test_act_i == n + 238:
		var st0 := day_stats.duplicate()
		var m0 := mood
		day_stats = {"pat": 3, "feed": 2, "coax": 1, "riddle": 2, "chat": 5, "hold": 1}
		mood = 80.0
		var ds: Array = []
		for d in ["2026-12-5", "2026-12-6", "2026-12-7", "2026-12-8"]:
			ds.append(_diary_line(d))
		var same := _diary_line("2026-12-6") == String(ds[1])
		print("%6.1f 秒  [写死的日记换着写] 同一天重写一样 %s；四天：" % [test_t, same])
		for t in ds:
			print("              ", t)
		day_stats = st0
		mood = m0
	elif test_act_i == n + 237:
		var lb0 := line_bag.duplicate(true)
		var f0 := fortune.duplicate()
		var seen := {}
		for k in 8:
			_riddle_answer(0, String(RIDDLES[0][1]) if k % 2 == 0 else String(RIDDLES[0][2][0]))
			seen[riddle_text.left(14)] = true
		say_choices = []
		pending = ""
		riddle_cur = -1
		var ft: Array = []
		for lvl in FORTUNE_TAIL:
			fortune = [_day_str(0), lvl, "喝杯热茶", "熬夜", "红茶"]
			ft.append(_fortune_line().left(18))
		fortune = f0
		var coin := {}
		for k in 12:
			_pick(["coin"])
			coin[pick_line] = true
		pick_line = ""
		pending = ""
		print("%6.1f 秒  [小游戏的回应] 猜谜对错各 4 次说了 %d 种；运势：%s；抛硬币 12 次结果说法 %d 种" % [test_t, seen.size(), " ／ ".join(PackedStringArray(ft)), coin.size()])
		line_bag = lb0
	elif test_act_i == n + 236:
		var lb0 := line_bag.duplicate(true)
		var out: Array = []
		for i in SNACKS.size():
			var seen := {}
			line_bag.erase("snack%d" % i)
			for k in (SNACKS[i][1] as Array).size():
				seen[String(SNACKS[i][1][_bag_idx("snack%d" % i, (SNACKS[i][1] as Array).size())])] = true
			out.append("%s %d/%d" % [SNACKS[i][0], seen.size(), (SNACKS[i][1] as Array).size()])
		for i in PRESENTS.size():
			var seen := {}
			line_bag.erase("present%d" % i)
			for k in (PRESENTS[i][3] as Array).size():
				seen[String(PRESENTS[i][3][_bag_idx("present%d" % i, (PRESENTS[i][3] as Array).size())])] = true
			out.append("%s 又收到 %d/%d" % [PRESENTS[i][0], seen.size(), (PRESENTS[i][3] as Array).size()])
		print("%6.1f 秒  [投喂 / 送礼一圈不重样] %s" % [test_t, "，".join(PackedStringArray(out))])
		line_bag = lb0
	elif test_act_i == n + 235:
		var lb0 := line_bag.duplicate(true)
		var worst := 0
		var kinds := {}
		var day1: Array = []
		for d in 3:
			var cnt := {}
			for h in 24:
				var c := _chime_line(h)
				var k := String(c[0])
				cnt[k] = int(cnt.get(k, 0)) + 1
				kinds[k] = true
				if not info["anims"].has(String(c[1])):
					print("%6.1f 秒    整点 %d 点的动作没画：%s" % [test_t, h, c[1]])
				if d == 0 and h >= 9 and h <= 21:
					day1.append(k.left(10))
			for k in cnt:
				worst = maxi(worst, int(cnt[k]))
		print("%6.1f 秒  [整点报时] 连报三天一共 %d 种；同一句一天里最多出现 %d 次；第一天 9~21 点：%s" % [test_t, kinds.size(), worst, " ／ ".join(PackedStringArray(day1))])
		line_bag = lb0
	elif test_act_i == n + 234:
		var gs: Array = []
		for g in GOING:
			gs.append("%s 送 %d / 迎 %d%s" % [g[2], (g[3] as Array).size(), (g[5] as Array).size(), "" if info["anims"].has(String(g[4])) and info["anims"].has(String(g[6])) else "（动作没画）"])
		print("%6.1f 秒  [主人说去哪了] %s" % [test_t, "，".join(PackedStringArray(gs))])
	elif test_act_i == n + 233:
		var lb0 := line_bag.duplicate(true)
		var out: Array = []
		for t in ["晚安", "早上好", "我回来了", "好累啊", "下班啦", "睡不着", "哈哈哈", "摸摸头", "晚上好"]:
			var seen := {}
			var a0 := ""
			for k in 6:
				var r := _offline_reply(t)
				seen[String(r[0])] = true
				a0 = String(r[1])
			out.append("%s→%s %d 种" % [t, a0, seen.size()])
		print("%6.1f 秒  [没接大脑打字聊：常说的话各说 6 遍] %s" % [test_t, "，".join(PackedStringArray(out))])
		line_bag = lb0
	elif test_act_i == n + 232:
		var bk := [brain.use, brain.paused, brain.conf.duplicate(true), offline_n]
		var got: Array = []
		for pz in [false, true]:
			brain.use = "claude"
			if not brain.conf.has("claude"):
				brain.conf["claude"] = {}
			brain.conf["claude"]["key"] = "selftest" if pz else ""
			brain.paused = pz
			offline_n = 0
			got.append(String(_offline_reply("嗯……随便说点什么吧")[0]))
		var soft := {}
		for k in 24:
			soft[brain_line("no_key_soft")] = true
		print("%6.1f 秒  [没接大脑 / 暂停时乱聊] 没填 key：%s ｜ 填了 key 只是关着：%s ｜ 软回应 24 次里 %d 种" % [test_t, got[0], got[1], soft.size()])
		brain.use = bk[0]
		brain.paused = bk[1]
		brain.conf = bk[2]
		offline_n = bk[3]
	elif test_act_i == n + 231:
		var bad: Array = []
		var ans := {}
		for q in RIDDLES:
			if String(q[1]) in q[2] or (q[2] as Array).size() != 2:
				bad.append(String(q[1]))
			if ans.has(String(q[1])):
				bad.append("谜底重复：" + String(q[1]))
			ans[String(q[1])] = true
			for j in COAX[3][4]:
				if String(j[0]).find(String(q[0]).left(8)) >= 0:
					bad.append("笑话撞谜语：" + String(q[1]))
		var sbad: Array = []
		for st in STORIES:
			if (st[1] as Array).size() < 3:
				sbad.append(String(st[0]))
		print("%6.1f 秒  [写死的题库] 谜语 %d 道（有毛病的：%s），故事 %d 个（太短的：%s）" % [test_t, RIDDLES.size(), bad, STORIES.size(), sbad])
		var kbad: Array = []
		var ids := {}
		for sk in SKITS:
			if ids.has(String(sk[0])):
				kbad.append("id 重复：" + String(sk[0]))
			ids[String(sk[0])] = true
			for st in sk[2]:
				if not info["anims"].has(String(st[0])):
					kbad.append("%s/%s" % [sk[0], st[0]])
		var sk0 := [skit_seen.duplicate(), skit_last, skit_at]
		skit_seen = []
		skit_last = -1
		var order: Array = []
		for k in SKITS.size() - 1:
			_skit()
			order.append(String(SKITS[skit_last][0]))
		skit_steps = []
		print("%6.1f 秒    小剧场 %d 段（有毛病的：%s）；连着挑 %d 段：%s（不同的 %d 段）" % [test_t, SKITS.size(), kbad, order.size(), " ".join(PackedStringArray(order)), ids.size() if order.size() == 0 else order.reduce(func(acc, x): return acc if x in acc else acc + [x], []).size()])
		skit_seen = sk0[0]
		skit_last = sk0[1]
		skit_at = sk0[2]
	elif test_act_i == n + 230:
		var lb0 := line_bag.duplicate(true)
		var cl0 := coax_last.duplicate()
		var rep_n: Array = []
		var bad_act: Array = []
		for i in COAX.size():
			var ls: Array = COAX[i][4]
			var seen := {}
			line_bag.erase("coax%d" % i)
			for k in ls.size() * 2:
				var pk := _coax_pick(i)
				seen[String(pk[0])] = int(seen.get(String(pk[0]), 0)) + 1
				var a := String(pk[1])
				if a != "none" and not info["anims"].has(a):
					bad_act.append("%s/%s" % [COAX[i][0], a])
			var odd := 0
			for t in seen:
				if int(seen[t]) != 2:
					odd += 1
			rep_n.append("%s %d 句（两圈里次数不对的 %d 句）" % [COAX[i][0], ls.size(), odd])
		print("%6.1f 秒  [哄哄我写死的话轮着说] %s；没画的动作：%s" % [test_t, "，".join(PackedStringArray(rep_n)), bad_act])
		line_bag = lb0
		coax_last = cl0
	elif test_act_i == n + 229:
		var keep := [mood, mouse_moved_at, last_chat_at, fidget_last, fid_bag.duplicate(), react_last.duplicate()]
		mood = 60.0
		fid_bag = []
		fidget_last = ""
		var cnt := {}
		var t0 := clock
		for k in 120:
			clock = t0 + 60.0 * k
			mouse_moved_at = clock
			last_chat_at = clock
			var f := _fidget_pick()
			if f != "":
				react_last[f] = clock
			else:
				f = "（站着）"
			cnt[f] = int(cnt.get(f, 0)) + 1
		clock = t0
		var parts: Array = []
		for f in cnt:
			parts.append("%s×%d" % [f, cnt[f]])
		print("%6.1f 秒  [小动作洗牌轮着来] 两小时 120 个：%s" % [test_t, " ".join(PackedStringArray(parts))])
		mood = keep[0]
		mouse_moved_at = keep[1]
		last_chat_at = keep[2]
		fidget_last = keep[3]
		fid_bag = keep[4]
		react_last = keep[5]
	elif test_act_i == n + 228:
		var keep := [mood, touched_at, seek_at, seek_n, mouse_moved_at, stay, focus_on, test_mouse]
		mood = 20.0
		stay = false
		focus_on = false
		touched_at = clock - 7200.0
		seek_at = -1e9
		seek_n = 0
		var times: Array = []
		var t0 := clock
		for m in 1200:
			clock = t0 + 60.0 * (m + 1)
			mouse_moved_at = clock
			test_mouse = Vector2i(int(pos.x + WIN_W * s + 900.0 * s), int(pos.y))
			if _seek_check():
				times.append(m + 1)
				pending = ""
				say_line = ""
				if times.size() >= 6:
					break
		var gaps: Array = []
		for i in range(1, times.size()):
			gaps.append(int(times[i]) - int(times[i - 1]))
		seek_arrive = false
		touched_at = clock - 3600.0
		var lg := [_lonely_gap()]
		touched_at = clock - 3 * 3600.0
		lg.append(_lonely_gap())
		touched_at = clock - 5 * 3600.0
		lg.append(_lonely_gap())
		clock = t0
		print("%6.1f 秒  [没人理就少来烦] 来找主人每趟隔（分钟）：%s；寂寞话隔 %s 秒（没理 1h / 3h / 5h）" % [test_t, gaps, lg])
		var sn0 := sit_n
		var st0 := sit_t
		var sl: Array = []
		sit_n = 0
		for k in 8:
			pending = ""
			_sit_check(0.0, true)
			sl.append("%d:%s" % [sit_n, say_line.left(8)])
			say_line = ""
		pending = ""
		var due: Array = []
		for k in 7:
			due.append(int((SIT_FIRST + SIT_AGAIN * (k + maxi(0, k - 3))) / 60.0))
		print("%6.1f 秒    久坐连劝 8 次：%s；第 1~7 次在坐了几分钟时：%s" % [test_t, " ".join(PackedStringArray(sl)), due])
		sit_n = sn0
		sit_t = st0
		mood = keep[0]
		touched_at = keep[1]
		seek_at = keep[2]
		seek_n = keep[3]
		mouse_moved_at = keep[4]
		stay = keep[5]
		focus_on = keep[6]
		test_mouse = keep[7]
	elif test_act_i == n + 227:
		var sh0 := said_hist.duplicate()
		said_hist = []
		_start_listen()
		var none := _said_step(true)
		said_hist = ["你好呀", "今天好累", "十分钟后提醒我喝水"]
		var seen: Array = []
		for up in [true, true, true, true, false, false, false, false]:
			_said_step(up)
			seen.append("「%s」" % chat_edit.text)
		print("%6.1f 秒  [输入框 ↑ / ↓ 翻说过的话] 没说过话时 ↑ 交给输入框 %s；↑↑↑↑↓↓↓↓：%s" % [test_t, not none, " ".join(PackedStringArray(seen))])
		_close_listen()
		said_hist = sh0
	elif test_act_i == n + 226:
		var qa0 := quiz_ans.duplicate()
		var bad: Array = []
		for k in QUIZ_RECALL:
			var opts: Array = (QUIZ[k][2] as Array).map(func(o): return String(o[0]))
			for o in QUIZ_RECALL[k]:
				if not o in opts:
					bad.append("%s/%s" % [k, o])
		quiz_ans = {"drink": "咖啡", "season": "冬天", "owl": "熬夜", "weekend": "打游戏", "color": "橘色"}
		var seen := {}
		for h in [8, 15, 22]:
			for wd in [2, 6]:
				for k in 20:
					var rl := _recall_line(h, wd, 12)
					if not rl.is_empty():
						seen["%d 点星期%d：%s" % [h, wd, rl[0]]] = true
		print("%6.1f 秒  [记得主人的喜好] 表里对不上的选项：%s；12 月不同钟点 / 星期说的 %d 种：" % [test_t, bad, seen.size()])
		for k in seen:
			print("              ", k)
		var hit := 0
		for k in 100:
			ctx_said = {}
			recall_at = -1e9
			var cl := _chat_line()
			if String(cl[0]).find("主人") >= 0 and (String(cl[0]).find("咖啡") >= 0 or String(cl[0]).find("冬天") >= 0 or String(cl[0]).find("橘色") >= 0 or String(cl[0]).find("熬夜") >= 0 or String(cl[0]).find("游戏") >= 0):
				hit += 1
		print("%6.1f 秒    隔够一小时的话，闲着 100 句里提起喜好的 %d 句（该两成左右）" % [test_t, hit])
		var mem0: Array = brain.memory.duplicate()
		var qd0 := quiz_done.duplicate()
		brain.memory = [{"t": 0, "s": "主人喜欢喝咖啡"}, {"t": 0, "s": "主人周末喜欢打游戏"}]
		quiz_ans = {}
		quiz_done = {"drink": true, "weekend": true, "rain": true}
		_recall_backfill()
		print("%6.1f 秒    从长期记忆对回来的：%s（rain 记忆里没有，不该有）" % [test_t, quiz_ans])
		brain.memory = mem0
		quiz_done = qd0
		quiz_ans = qa0
	elif test_act_i == n + 225:
		print("%6.1f 秒    念：%s（后面还有 %d 页）" % [test_t, bubble_label.text, say_pages.size()])
		say_pages = []
	elif test_act_i == n + 113:
		life_stats = {}
		_memories()
		life_stats = {"pat": 35, "chat": 60, "riddle": 12, "feed": 4, "water": 9, "hold": 2}
	elif test_act_i == n + 114:
		_fill_diary_menu()
		print("%6.1f 秒    菜单：%s ｜ %s" % [test_t, diary_menu.get_item_text(0), diary_menu.get_item_text(1)])
		_on_menu(89)
	elif test_act_i == n + 81:
		var seen := {}
		for k in 60:
			seen[String(_chat_line()[0])] = true
		print("%6.1f 秒  [没接大脑闲着说的话] 60 次里不一样的 %d 句：%s" % [test_t, seen.size(), " ／ ".join(seen.keys())])
	elif test_act_i == n + 79:
		life_stats["pat"] = 99
		print("%6.1f 秒  [一共摸了 99 次头，又摸一次]" % test_t)
		_note("被主人摸了头")
	elif test_act_i == n + 80:
		print("%6.1f 秒    → 气泡：%s（还没说的 %s）" % [test_t, bubble_label.text, mile_line])
		var was := first_seen
		for back in [0, 1, 6, 29, 364]:
			first_seen = Time.get_unix_time_from_system() - back * 86400.0
			print("%6.1f 秒    [第一次打开是 %d 天前] 第 %d 天；打招呼「%s」" % [test_t, back, _days_together(), _hello_line(9) + _days_line()])
		first_seen = was
	elif test_act_i == n + 77:
		quiz_said = {}
		var was := day_stats.duplicate()
		day_stats = {"pat": 1}
		test_hour = 21
		print("%6.1f 秒  [她问：要听日记吗] 21 点、今天只有 1 件事：问了 %s" % [test_t, _quiz_talk(true, "diary_ask")])
		day_stats = was
		test_hour = 15
		print("%6.1f 秒    15 点、今天 %d 件事：问了 %s" % [test_t, _stats_total(), _quiz_talk(true, "diary_ask")])
		test_hour = 21
		print("%6.1f 秒    21 点、今天 %d 件事：问了 %s" % [test_t, _stats_total(), _quiz_talk(true, "diary_ask")])
		test_hour = -1
		pending = "say"
	elif test_act_i == n + 78:
		print("%6.1f 秒    问：%s；按钮 %s" % [test_t, bubble_label.text, _test_box()])
		_test_press("好呀")
		print("%6.1f 秒    点「好呀」→ 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
	elif test_act_i == n + 72:
		quiz_said = {}
		snack_times = []
		satiety = 20.0
		print("%6.1f 秒  [她问：饿了要点心] 问了 %s" % [test_t, _quiz_talk(true, "hungry")])
		pending = "say"
	elif test_act_i == n + 73:
		print("%6.1f 秒    问：%s；按钮 %s" % [test_t, bubble_label.text, _test_box()])
		_test_press("给你蛋糕")
		print("%6.1f 秒    点「给你蛋糕」→ 动画 %s，气泡：%s；再问一次 %s" % [test_t, sprite.animation, bubble_label.text, _quiz_talk(true, "hungry")])
		say_line = ""
		say_choices = []
		quiz_cur = ""
	elif test_act_i == n + 74:
		fortune = []
		quiz_said = {}
		print("%6.1f 秒  [她问：要不要抽签] 问了 %s" % [test_t, _quiz_talk(true, "luck")])
		pending = "say"
	elif test_act_i == n + 75:
		print("%6.1f 秒    问：%s；按钮 %s" % [test_t, bubble_label.text, _test_box()])
		_test_press("抽一签")
		print("%6.1f 秒    点「抽一签」→ 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
	elif test_act_i == n + 76:
		print("%6.1f 秒    揭晓以后：气泡 %s；今天抽过了再问 %s" % [test_t, bubble_label.text, _quiz_talk(true, "luck")])
	elif test_act_i == n + 71:
		_on_menu(9)
	elif test_act_i == n + 70:
		var items: Array = []
		for k in menu.item_count:
			items.append(menu.get_item_text(k) if not menu.is_item_separator(k) else "——")
		print("%6.1f 秒  [右键菜单] %d 项：%s" % [test_t, items.size(), " ｜ ".join(items)])
		var ai: Array = []
		for k in mini(8, act_menu.item_count):
			ai.append(act_menu.get_item_text(k) if not act_menu.is_item_separator(k) else "——")
		var si: Array = []
		for k in set_menu.item_count:
			si.append("%s%s" % [set_menu.get_item_text(k), "（勾着）" if set_menu.is_item_checked(k) else ""])
		print("%6.1f 秒    做个动作（前 8 项）：%s；设置：%s" % [test_t, " ｜ ".join(ai), " ｜ ".join(si)])
		_on_menu(15)
		print("%6.1f 秒    点了「整点报时」：勾着 %s，气泡：%s" % [test_t, set_menu.is_item_checked(set_menu.get_item_index(15)), bubble_label.text])
		_on_menu(15)
	elif test_act_i == n + 67:
		for i in COAX.size():
			print("%6.1f 秒  [哄哄我：%s] 写死的挑一句：%s" % [test_t, COAX[i][0], _coax_pick(i)])
		_on_menu(COAX_ID + 3)
	elif test_act_i == n + 68:
		_on_menu(COAX_ID + 1)
	elif test_act_i == n + 69:
		for q in ["今天好不开心", "夸夸我嘛", "我要考试了，给我加油", "讲个笑话听听"]:
			print("%6.1f 秒  [没接大脑说「%s」] → %s" % [test_t, q, _offline_reply(q)])
		print("%6.1f 秒    今天：%s" % [test_t, _stats_note()])
	elif test_act_i == n + 66:
		mood = 70.0
		test_patsleep = 1
		print("%6.1f 秒  [一直摸头：假装摸了 %.0f 秒]（今天睡着 %d 次）" % [test_t, _pat_sleep_secs() + 1.0, int(day_stats.get("pat_sleep", 0))])
		_start_pat()
		pat_since = clock - _pat_sleep_secs() - 1.0
	elif test_act_i == n + 64:
		snack_times = []
		satiety = 50.0
		_start_sleep()
		print("%6.1f 秒  [打瞌睡时给她点心：一杯红茶] 状态 %s" % [test_t, state])
		_on_menu(SNACK_ID + 2)
		print("%6.1f 秒    → 状态 %s，动画 %s，等着说：%s（%s）" % [test_t, state, sprite.animation, say_line, say_act])
	elif test_act_i == n + 65:
		print("%6.1f 秒    醒了以后：气泡 %s" % [test_t, bubble_label.text])
	elif test_act_i == n + 63:
		test_riddle = 6
		print("%6.1f 秒  [闲着自己出谜语] 出了 %s" % [test_t, _riddle_talk(true)])
	elif test_act_i == n + 56:
		fortune = []
		print("%6.1f 秒  [一起玩 → 今日运势]" % test_t)
		_on_menu(33)
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
	elif test_act_i == n + 57:
		if fortune_wait:
			return
		_on_menu(33)
		_fill_play_menu()
		print("%6.1f 秒  [再点今日运势] 动画 %s，气泡：%s；菜单那项「%s」" % [test_t, sprite.animation, bubble_label.text,
			play_menu.get_item_text(play_menu.get_item_index(33))])
		print("%6.1f 秒    给大脑的背景里：%s" % [test_t, _ctx().get_slice("你今天帮主人抽的签", 1).get_slice("；", 0)])
		fortune =[_day_str(0), "末吉", "喝杯热茶", "熬夜", "红茶"]
		print("%6.1f 秒    末吉那句：%s（动作 %s）" % [test_t, _fortune_line(), _fortune_anim()])
	elif test_act_i == n + 58:
		test_riddle = 1
		riddle_seen = []
		print("%6.1f 秒  [一起玩 → 猜谜语]" % test_t)
		_on_menu(32)
	elif test_act_i == n + 59 or test_act_i == n + 60 or test_act_i == n + 61:
		var k := test_act_i - n - 59
		snack_times = []
		satiety = [20.0, 88.0, 97.0][k]
		var si: int = [6, 4, 1][k]
		var f0 := satiety
		print("%6.1f 秒  [给她吃的：%s +%d，饱食度 %.0f]" % [test_t, SNACKS[si][0], SNACKS[si][3], satiety])
		_on_menu(SNACK_ID + si)
		print("%6.1f 秒    → 饱食度 %.0f，动画 %s，气泡：%s；心情 %.0f" % [test_t, satiety, sprite.animation, bubble_label.text, mood])
		var want: float = [65.0, 98.0, 97.0][k]
		if absf(satiety - want) > 0.5 or (k == 1 and not bubble_label.text.contains("饱")) or (k == 2 and f0 != satiety):
			print("%6.1f 秒  饱食度没算对（该是 %.0f）" % [test_t, want])
			get_tree().quit(1)
		if k == 2:
			satiety = 30.0
			hungry_due = false
			_full_tick(FULL_DECAY * 12.0)
			print("%6.1f 秒    过了 2 小时：饱食度 %.0f（%s），要讨吃的 %s；面板上「%s」「%s」" % [test_t, satiety, _full_word(), hungry_due, _panel_spec()["head"]["full_w"], _panel_spec()["head"]["full_t"]])
			if absf(satiety - 18.0) > 0.01 or not hungry_due:
				print("%6.1f 秒  饱食度没按时间掉" % test_t)
				get_tree().quit(1)
			hungry_due = false
			satiety = 80.0
	elif test_act_i == n + 62:
		var items: Array = []
		for k in play_menu.item_count:
			items.append(play_menu.get_item_text(k))
		var sitems: Array = []
		for k in snack_menu.item_count:
			sitems.append(snack_menu.get_item_text(k))
		print("%6.1f 秒  [菜单] 一起玩：%s；给她点心：%s" % [test_t, items, sitems])
		print("%6.1f 秒    今天：%s" % [test_t, _stats_note()])
		print("%6.1f 秒    日记：%s" % [test_t, _diary_line()])
		quiz_said = {}
		_quiz_talk(true, "play")
		print("%6.1f 秒    邀请主人玩的选项：%s" % [test_t, " / ".join(say_choices)])
		say_line = ""
		say_choices = []
		quiz_cur = ""
		print("%6.1f 秒    没接大脑说「猜谜语吧」→ %s；「帮我抽个签」→ %s" % [test_t, _offline_reply("猜谜语吧"), _offline_reply("帮我抽个签")])
	elif test_act_i == n + 55:
		var was := day_stats.duplicate()
		print("%6.1f 秒  [哈基米的日记，今天没事] %s" % [test_t, _diary_line()])
		day_stats = {"pat": 5, "chat": 12, "hide": 2, "found": 1, "focus": 2, "throw": 1}
		print("%6.1f 秒    给大脑的背景：%s" % [test_t, _stats_note()])
		_on_menu(31)
		print("%6.1f 秒    动画 %s" % [test_t, sprite.animation])
		day_stats = was
	elif test_act_i == n + 54:
		for c in [[8, {}], [12, {"day": "x", "t": 12300.0, "focus": 2, "yesterday": true}], [20, {"day": "x", "t": 3000.0, "focus": 0, "yesterday": false}], [1, {}]]:
			yday = c[1]
			print("%6.1f 秒  [刚打开 %d 点%s] %s；给大脑的「%s」" % [test_t, c[0], "，上次陪了 %d 分钟" % int(float(yday.get("t", 0)) / 60.0) if not yday.is_empty() else "",
				_hello_line(c[0]), _yday_note()])
		yday = {}
		print("%6.1f 秒    今天 %s，昨天 %s" % [test_t, _day_str(0), _day_str(-1)])
	elif test_act_i == n + 53:
		quiz_said = {}
		_quiz_talk(true, "play")
		print("%6.1f 秒  [三块屏时邀请主人玩] 选项：%s" % [test_t, " / ".join(say_choices)])
		say_line = ""
		say_choices = []
		quiz_cur = ""
	elif test_act_i == n + 52:
		test_quiz = 1
		test_quiz_pick = "捉迷藏"
		test_one_screen = true
		mood = 70.0
		quiz_said = {}
		print("%6.1f 秒  [邀请主人玩] 问了 %s" % [test_t, _quiz_talk(true, "play")])
		if not "捉迷藏" in say_choices:
			say_choices[0] = "捉迷藏"
		pending = "say"
	elif test_act_i == n + 49:
		stay = false
		print("%6.1f 秒  [菜单：捉迷藏，三块屏并排]" % test_t)
		_on_menu(30)
	elif test_act_i == n + 50 or test_act_i == n + 51:
		test_hide = 1 if test_act_i == n + 50 else 3
		test_hide_t = test_t
		test_one_screen = true
		print("%6.1f 秒  [菜单：捉迷藏，只有一块屏，%s]" % [test_t, "探头时点她" if test_hide == 1 else "不去找她"])
		_on_menu(30)
	elif test_act_i == n + 48:
		test_quiz = 1
		quiz_done = {}
		quiz_said = {}
		print("%6.1f 秒  [没接大脑，问主人选择题] 问了 %s" % [test_t, _quiz_talk(true)])
		pending = "say"
	elif test_act_i == n + 47:
		test_focus = 1
		test_focus_t = test_t
		test_focus_read = false
		_start_focus(1.0)
	elif test_act_i == n + 46:
		var was := tips_tried.duplicate()
		tips_tried = {}
		tip_said = {}
		for k in 3:
			_tip_talk(true)
		_note("被主人摸了头")
		print("%6.1f 秒    摸了头以后 pat 试过 %s，chat 试过 %s（应该 false）" % [test_t, tips_tried.has("pat"), tips_tried.has("chat")])
		tips_tried = was
		tip_said = {}
		tip_at = -1e9
	elif test_act_i == n + 45:
		for tx in ["我们来玩猜拳吧", "晚安", "你好可爱", "今天考试满分！", "哼，讨厌", "麻烦你了", "hi", "this is it", "随便说点什么", "嗯嗯", "啊啊啊"]:
			var r := _offline_reply(tx)
			print("%6.1f 秒  [没接大脑，主人说「%s」] %s（%s%s）" % [test_t, tx, r[0], r[1], "，" + r[2] if r[2] != "" else ""])
	elif test_act_i == n + 44:
		for td in [[12, 25, 5, 9], [12, 24, 4, 20], [12, 7, 1, 8], [12, 11, 5, 18], [12, 6, 0, 10], [12, 9, 3, 15]]:
			day_said = ""
			var dd := {"year": 2026, "month": td[0], "day": td[1], "weekday": td[2]}
			var c := _day_line(dd, td[3])
			print("%6.1f 秒  [报时带日子 %d月%d日 周%s %d 点] %s；给大脑的提示「%s」" % [test_t, td[0], td[1], "日一二三四五六"[td[2]], td[3],
				str(c) if not c.is_empty() else "（照常报时）", _day_note(dd)])
		day_said = ""
	elif test_act_i == n + 43:
		today_t = 3.0 * 3600.0 + 25.0 * 60.0
		for mv in [90.0, 50.0, 30.0]:
			mood = mv
			_fill_mood_item()
			print("%6.1f 秒  [右键菜单最上面，心情 %.0f] %s" % [test_t, mood, menu.get_item_text(menu.get_item_index(25))])
		mood = 60.0
		print("%6.1f 秒    给大脑的背景：%s" % [test_t, _ctx()])
	elif test_act_i == n + 41 or test_act_i == n + 42:
		var hard := test_act_i == n + 41
		var c0 := pos + sprite.position + Vector2(frame_size.x * 0.5, 430.0) * s
		test_mouse = Vector2i(c0)
		for k in 2:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = true
			ev.position = Vector2(test_mouse) - pos
			if k == 0:
				_input(ev)
			else:
				test_mouse += Vector2i(0, -40)
				var mv := InputEventMouseMotion.new()
				mv.position = Vector2(test_mouse) - pos
				_input(mv)
		var cx := pos.x + WIN_W * 0.5 * s
		var right := cx < usable.get_center().x
		throw_v = Vector2((3000.0 if hard else 1500.0) * (1.0 if right else -1.0), -900.0 if hard else 0.0) * s
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		_input(up)
		test_mouse = Vector2i.ZERO
		print("%6.1f 秒  [拎起来%s甩出去] 状态 %s，横速 %.0f" % [test_t, "使劲" if hard else "轻轻", state, vx / s])
	elif test_act_i == n + 40:
		_on_menu(24)
		var cx := pos.x + WIN_W * 0.5 * s
		test_mouse = Vector2i(int(cx + 600.0 * s if cx + 600.0 * s < usable.end.x - 200.0 * s else cx - 600.0 * s), int(pos.y))
		test_follow = 0
		print("%6.1f 秒  [菜单：跟着我走] 开着 %s，气泡：%s；鼠标挪到 %d 像素外" % [test_t, clock < follow_until, bubble_label.text,
			int((test_mouse.x - cx) / s)])
		test_seek = -test_t
	elif test_act_i == n + 39:
		mood = 30.0
		touched_at = clock - 2000.0
		mouse_moved_at = clock
		var cx := pos.x + WIN_W * 0.5 * s
		var far := 700.0 * s
		test_mouse = Vector2i(int(cx + far if cx + far < usable.end.x - 200.0 * s else cx - far), int(pos.y))
		if _seek_check():
			test_seek = test_t
	elif test_act_i >= n + 36 and test_act_i < n + 39:
		var z: String = ["face", "top", "feet"][test_act_i - n - 36] if not test_zone_all else String(POKE_ZONES.keys()[randi() % POKE_ZONES.size()])
		pokes.clear()
		mood = 60.0
		var c: Vector2 = (POKE_ZONES[z][0] as Rect2).get_center()
		test_mouse = Vector2i(pos + sprite.position + c * s)
		for pr in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = pr
			ev.position = Vector2(test_mouse) - pos
			_input(ev)
		test_mouse = Vector2i.ZERO
		print("%6.1f 秒  [戳她的%s] 部位 %s，动画 %s，气泡：%s" % [test_t, ZONE_NAME[z], z, sprite.animation, bubble_label.text])
	elif test_act_i == n + 34 or test_act_i == n + 35:
		test_mouse = Vector2i(pos + sprite.position + Vector2(frame_size.x * 0.5, 430.0) * s)
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = true
		ev.position = Vector2(test_mouse) - pos
		_input(ev)
		test_hold = test_t
		print("%6.1f 秒  [按住她不放%s]" % [test_t, "，脸红了就松开" if test_act_i == n + 35 else ""])
	elif test_act_i == n + 31 or test_act_i == n + 32:
		sit_t = 5460.0 if test_act_i == n + 31 else 10900.0
		sit_n = 0 if test_act_i == n + 31 else 2
		mouse_moved_at = clock
		_sit_check(0.0)
	elif test_act_i == n + 33:
		mouse_moved_at = clock - 700.0
		_sit_check(1.0)
		print("%6.1f 秒  [主人离开 11 分钟] 久坐清零：%.0f 秒，劝过 %d 次" % [test_t, sit_t, sit_n])
		mouse_moved_at = clock
	elif test_act_i == n + 244:
		var dl0 := diary_log.duplicate()
		var db0 := diary_by.duplicate()
		var pl0 := pool.duplicate(true)
		var pt0 := pool_to
		var pc0 := pool_cap
		var jd0 := journal_day
		diary_log = {}
		diary_by = {}
		for k in range(1, 85):
			diary_log[_day_str(-k)] = "第 %d 篇" % (85 - k)
			diary_by[_day_str(-k)] = "brain"
		journal_day = _day_str(0)
		pool = []
		pool_to = 0
		var txt := {}
		var run := func(cap: int) -> String:
			pool_cap = cap
			for g in 40:
				var jb := _pool_job()
				if jb.is_empty():
					break
				var tx := _pool_text(jb)
				txt[String(jb["kind"])] = tx
				_pool_done(jb, "小结%d" % g)
			return ",".join(PackedStringArray(pool.map(func(u): return str(u["n"]))))
		var r12: String = run.call(12)
		var r6: String = run.call(6)
		var r3: String = run.call(3)
		diary_log[_day_str(-85)] = "更早的一篇"
		var r3b: String = run.call(3)
		var lm := _long_memory("chat", "[…]\n主人说：你好")
		print("%6.1f 秒  [记忆池] 84 篇：上限 12 条 → %s；改 6 条 → %s；改 3 条 → %s；再多一篇 %s；一条该盖 %d 篇；日记还在 %d 篇" % [test_t, r12, r6, r3, r3b, _pool_span(), diary_log.size()])
		print("%6.1f 秒    收的材料：%s ／ 合的材料：%s" % [test_t, String(txt.get("new", "")).left(80).replace("\n", "｜"), String(txt.get("merge", "")).left(80).replace("\n", "｜")])
		var okp := r12 == "7,7,7,7,7,7,7,7,7,7,7,7" and r6 == "14,14,14,14,14,14" and r3 == "28,28,28" \
			and r3b == "28,28,28" and diary_log.size() == 85 and lm.contains("你的记忆池") and lm.contains("小结") \
			and String(txt.get("new", "")).contains("要收进记忆池") and String(txt.get("merge", "")).contains("合成一条")
		diary_log = dl0
		diary_by = db0
		pool = pl0
		pool_to = pt0
		pool_cap = pc0
		journal_day = jd0
		if not okp:
			print("%6.1f 秒  记忆池没对上" % test_t)
			get_tree().quit(1)
	elif test_act_i >= n + 28 and test_act_i < n + 31:
		var k := test_act_i - n - 28
		test_rps = "rock"
		print("%6.1f 秒  [猜拳：主人出%s，她定死出石头%s]" % [test_t, RPS_NAME[RPS[k]], "" if info["anims"].has("rps_rock") else "，没画出拳：气泡里报"])
		_on_menu(RPS_ID + k)
		print("%6.1f 秒    → 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
	elif test_act_i >= n + 8 and test_act_i < n + 13:
		var f: String = ["happy", "sad", "angry", "excited", "shy"][test_act_i - n - 8]
		_start_talk("说话带表情：%s～" % f, false, f)
		print("%6.1f 秒  [说话带表情 %s] 动画 %s（有这段 %s）" % [test_t, f, sprite.animation, info["anims"].has("talk_" + f)])
	else:
		print("%6.1f 秒  自查结束：%d 个动作都回到了站着" % [test_t, n])
		get_tree().quit()
		return
	test_act_i += 1
	test_act_t = test_t + 0.5


var pace_log: Array = []
var pace_prev := -1
var pace_phase := 0
var pace_cpu := 0.0
const PACE_FPS := [0, 60, 120]


func _selftest_pace(delta: float) -> void:
	decide_in = 1e9
	var n := sprite.sprite_frames.get_frame_count(sprite.animation)
	if pace_prev >= 0 and test_t > 8.0 * pace_phase + 1.0:
		pace_log.append([delta * 1000.0, posmod(sprite.frame - pace_prev, n)])
		pace_cpu += Performance.get_monitor(Performance.TIME_PROCESS)
	pace_prev = sprite.frame
	if test_t < 8.0 * (pace_phase + 1):
		return
	var hold: Array = []
	var acc := 0.0
	var skipped := 0
	var dmin := 1e9
	var dmax := 0.0
	var dsum := 0.0
	for e in pace_log:
		dmin = minf(dmin, e[0])
		dmax = maxf(dmax, e[0])
		dsum += e[0]
		acc += e[0]
		if int(e[1]) > 0:
			hold.append(acc)
			acc = 0.0
			skipped += int(e[1]) - 1
	var hmin := 1e9
	var hmax := 0.0
	var hsum := 0.0
	var off := 0
	var want := 1000.0 / sprite.sprite_frames.get_animation_speed(sprite.animation)
	for h in hold:
		hmin = minf(hmin, h)
		hmax = maxf(hmax, h)
		hsum += h
		if absf(h - want) > want * 0.3:
			off += 1
	print("[节奏] 刷新上限 %d：刷新 %d 次，间隔平均 %.2f 毫秒（%.2f ~ %.2f）；动画 %s 换了 %d 帧，每帧停 %.1f 毫秒（%.1f ~ %.1f，该停 %.1f），停得不对的 %d 帧，被跳过的 %d 帧" % [
		Engine.max_fps, pace_log.size(), dsum / maxf(1.0, pace_log.size()), dmin, dmax, sprite.animation, hold.size(),
		hsum / maxf(1.0, hold.size()), hmin, hmax, want, off, skipped])
	print("[节奏]     脚本每次刷新 %.3f 毫秒，一秒里共 %.1f 毫秒（占一个核的 %.2f%%）" % [pace_cpu * 1000.0 / maxf(1.0, pace_log.size()),
		pace_cpu * 1000.0 / maxf(0.001, dsum / 1000.0), pace_cpu * 100.0 / maxf(0.001, dsum / 1000.0)])
	pace_cpu = 0.0
	pace_log.clear()
	pace_phase += 1
	if pace_phase >= PACE_FPS.size():
		get_tree().quit()
		return
	Engine.max_fps = PACE_FPS[pace_phase]


func _selftest(delta: float) -> void:
	test_t += delta
	if "pace" in OS.get_cmdline_user_args():
		_selftest_pace(delta)
		return
	if "gaze" in OS.get_cmdline_user_args():
		_selftest_gaze()
		return
	if test_peek:
		_selftest_peek()
		return
	if test_chat:
		_selftest_chat()
		return
	if test_acts:
		_selftest_acts()
		return
	if test_soak:
		_selftest_soak(delta)
		return
	if "patcold" in OS.get_cmdline_user_args():
		_selftest_patcold()
		return
	if "privacy" in OS.get_cmdline_user_args():
		decide_in = 1e9
		_pv_poll()
		if not test_pv:
			test_pv = true
			_selftest_privacy()
		return
	if "feedwait" in OS.get_cmdline_user_args():
		_selftest_feedwait()
		return
	if "menudump" in OS.get_cmdline_user_args():
		if test_t > 2.0:
			_test_menu_dump()
			get_tree().quit()
		return
	if test_fid == 0 and test_t > 70.0:
		test_fid = 1
		print("%6.1f 秒  [菜单：打个哈欠]" % test_t)
		_on_menu(5)
	elif test_fid == 1 and test_t > 76.0 and state == "idle" and pending == "":
		test_fid = 2
		print("%6.1f 秒  [大脑挑了：自己找事做]" % test_t)
		pending = "fidget"
	elif test_fid == 2 and test_t > 86.0 and state == "idle":
		test_fid = 3
		print("%6.1f 秒  [鼠标在头上来回蹭]" % test_t)
		_test_rub(8)
	elif test_fid == 3 and test_t > 86.8:
		test_fid = 4
		print("%6.1f 秒  [接着蹭] 状态 %s，动画 %s" % [test_t, state, sprite.animation])
		_test_rub(4)
	elif test_fid == 4 and test_t > 92.0:
		test_fid = 5
		print("%6.1f 秒  [不蹭了以后] 状态 %s，动画 %s" % [test_t, state, sprite.animation])
	if test_look == 0 and test_t > 52.0 and state == "idle" and pending == "":
		test_look = 1
		test_look_t = test_t
		test_mouse = Vector2i(pos + sprite.position + (head_box.get_center() + Vector2(-260.0, -60.0)) * s)
		print("%6.1f 秒  [鼠标停在她左上方]" % test_t)
	elif test_look == 1 and test_t > test_look_t + 1.5:
		test_look = 2
		test_look_t = test_t
		print("%6.1f 秒  看鼠标：状态 %s，动画 %s" % [test_t, state, sprite.animation])
		test_mouse = Vector2i.ZERO
		print("%6.1f 秒  [鼠标拿走]" % test_t)
	elif test_look == 2 and test_t > test_look_t + 2.0:
		test_look = 3
		print("%6.1f 秒  鼠标走了以后：状态 %s，动画 %s" % [test_t, state, sprite.animation])
	if test_step == 0 and test_t > 30.0:
		test_step = 1
		print("%6.1f 秒  [点她]" % test_t)
		_request("react")
	elif test_step == 1 and test_t > 45.0:
		test_step = 2
		print("%6.1f 秒  [拎起来（点在裙子上），然后左右甩鼠标]" % test_t)
		test_mouse = Vector2i(pos + Vector2(WIN_W * 0.5, BUBBLE_SPACE + 420.0) * s)
		test_look_t = float(test_mouse.x)
		grab_offset = test_mouse - Vector2i(pos)
		_start_drag()
	elif test_step == 2 and test_t <= 47.0:
		test_mouse.x = roundi(test_look_t + 350.0 * s * sin(TAU * maxf(0.0, test_t - 45.6) / 1.1))
	elif test_step == 2 and test_t > 47.0:
		test_step = 3
		var held := Vector2(_mouse()) - pos
		print("%6.1f 秒  吊着：鼠标在窗口里 %s，头顶 hold 在 %s；晃得最大 %.1f°，现在 %.1f°" % [test_t, held, _hold_off(),
			rad_to_deg(test_swing_max), rad_to_deg(swing)])
		pos.y -= 500.0
		print("%6.1f 秒  [松手]" % test_t)
		_release()
	elif test_step == 3 and test_t > 60.0:
		test_step = 4
		print("%6.1f 秒  [菜单：说句话]" % test_t)
		_on_menu(2)
	elif test_step == 4 and test_t > 80.0:
		test_step = 5
		print("%6.1f 秒  [连着戳三下]" % test_t)
		for i in 3:
			_poke()
	elif test_step == 5 and test_t > 95.0:
		test_step = 6
		print("%6.1f 秒  [菜单：睡一会儿]" % test_t)
		_on_menu(4)
	elif test_step == 6 and test_t > 115.0:
		test_step = 7
		print("%6.1f 秒  [点她（叫醒）]" % test_t)
		_poke()
	elif test_step == 7 and test_t > 130.0:
		test_step = 8
		print("%6.1f 秒  [拎到第 2 块屏上松手]" % test_t)
		test_mouse = Vector2i(pos + Vector2(WIN_W * 0.5, BUBBLE_SPACE + 300.0) * s)
		_start_drag()
		test_mouse = Vector2i(5200, 900)
	elif test_step == 8 and test_t > 133.0:
		test_step = 9
		_release()
	elif test_step == 9 and test_t > 140.0:
		test_step = 10
		print("%6.1f 秒  落地：窗口 %s，脚底 y %.0f（第 2 块屏底边 2160），缩放 %.2f" % [test_t, get_window().position, _feet().y, s])
		print("%6.1f 秒  [拎回第 1 块屏上松手]" % test_t)
		test_mouse = Vector2i(pos + Vector2(WIN_W * 0.5, BUBBLE_SPACE + 300.0) * s)
		_start_drag()
		test_mouse = Vector2i(2000, 800)
	elif test_step == 10 and test_t > 143.0:
		test_step = 11
		_release()
	elif test_step == 11 and test_t > 150.0:
		print("%6.1f 秒  落地：窗口 %s，脚底 y %.0f（第 1 块屏底边 2160），缩放 %.2f" % [test_t, get_window().position, _feet().y, s])
		print("自查结束：最后状态 ", state, "，窗口 ", get_window().position)
		get_tree().quit()


func _test_one_window() -> void:
	var rep = JSON.parse_string(_answer(JSON.stringify({"view": 1, "from": "test"})))
	if not (rep is Dictionary) or not rep.has("spec"):
		print("[一个窗口] 问自己没回话！")
		return
	var gen := int(rep["gen"])
	var sp: Dictionary = _unwire(_unjson(rep["spec"]), PET_ID, gen)
	print("[一个窗口] 自己问自己：%d 页，%d 个能点的，回话 %d 字；配色 %d 项，头像 %s，图标 %s" % [sp["tabs"].size(), (wire_fs[gen] as Array).size(),
		JSON.stringify(rep).length(), (rep["look"]["colors"] as Dictionary).size(), "有" if String(rep["look"]["face"]) != "" else "没有",
		"有" if DirAccess.dir_exists_absolute(String(rep["look"]["icons"])) else "没有"])
	var tok := ""
	for tab in rep["spec"]["tabs"]:
		for c in tab["cards"]:
			for r in c["rows"]:
				if String(r.get("t", "")) == "待着别动":
					for ct in r.get("ctl", []):
						if ct.has("f"):
							tok = String(ct["f"])
	var was := stay
	var rep2 = JSON.parse_string(_answer(JSON.stringify({"do": tok, "gen": gen, "from": "test"})))
	var mid := stay
	_answer(JSON.stringify({"do": tok, "gen": int(rep2["gen"]), "from": "test"}))
	print("[一个窗口] 替点「待着别动」（%s）两下：%s → %s → %s；过时的第 %d 版还认 %s" % [tok, was, mid, stay, gen, wire_fs.has(gen)])
	remote = {"id": PET_ID, "gen": gen, "spec": sp, "look": rep["look"]}
	panel_who = "test"
	panel_view.swap(rep["look"]["colors"], _face_of(String(rep["look"]["face"]), PET_ID), String(rep["look"]["icons"]), true)
	var a: int = panel_view.dump().split("\n").size()
	_panel_me(false)
	print("[一个窗口] 换成问来的那份：%d 行；换回自己：%d 行，页 %d，%s" % [a, panel_view.dump().split("\n").size(), panel_view.tab_i, panel_win.title])


func _test_menu_dump() -> void:
	_fill_set_menu()
	_fill_brain_menu()
	_fill_remind_menu()
	_fill_diary_menu()
	_fill_focus_menu()
	_fill_play_menu()
	_fill_mood_item()
	_fill_ai_item()
	_test_menu_print(menu, "")
	_panel_open()
	print(panel_view.dump())
	_test_one_window()
	var out := ProjectSettings.globalize_path("res://").path_join("../work/check/panel_spec.json")
	var f := FileAccess.open(out, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_panel_plain(panel_view.spec), "\t"))
		f.close()
		print("面板内容存了一份：", out)


func _panel_plain(v):
	if v is Dictionary:
		var d := {}
		for k in v:
			if k != "f":
				d[k] = _panel_plain(v[k])
		return d
	if v is Array:
		return v.map(func(x): return _panel_plain(x) if not (x is Callable) else null)
	return v


func _test_menu_print(pm: PopupMenu, ind: String) -> void:
	for j in pm.item_count:
		var t := pm.get_item_text(j)
		if pm.is_item_separator(j):
			print(ind + "—— " + t)
			continue
		var mark := ""
		if pm.is_item_radio_checkable(j):
			mark = "◉ " if pm.is_item_checked(j) else "○ "
		elif pm.is_item_checkable(j):
			mark = "☑ " if pm.is_item_checked(j) else "☐ "
		elif pm == menu and pm.get_item_id(j) in MENU_TOGGLES:
			mark = "[开] " if pm.is_item_checked(j) else "[关] "
		var sub := pm.get_item_submenu_node(j)
		print(ind + mark + t + ("  [灰]" if pm.is_item_disabled(j) else "") + ("  ▶" if sub != null else ""))
		if sub != null:
			_test_menu_print(sub, ind + "    ")


func _selftest_soak(delta: float) -> void:
	if not soak_away:
		mouse_moved_at = clock - 20.0
	soak_time[state] = float(soak_time.get(state, 0.0)) + delta
	if soak_poke and test_t >= soak_next:
		soak_next = test_t + randf_range(20.0, 90.0)
		var r := randf()
		var what := ""
		if r < 0.55:
			var zs: Array = POKE_ZONES.keys() + [""]
			var z: String = zs[randi() % zs.size()]
			var pt: Vector2 = (POKE_ZONES[z][0] as Rect2).get_center() if z != "" else Vector2(frame_size.x * 0.5, 420.0)
			press_at = Vector2i(pos + sprite.position + pt * s)
			what = "戳" + String(ZONE_NAME[z])
			_poke()
		elif r < 0.8:
			what = "摸头"
			_test_rub(8)
		else:
			what = "挠痒"
			for i in 5:
				_tickle()
		soak_n["主人 " + what] = int(soak_n.get("主人 " + what, 0)) + 1
		print("%6.1f 秒  [主人%s]（状态 %s）" % [test_t, what, state])
	if test_t < soak_hours * 3600.0:
		return
	var hrs := test_t / 3600.0
	print("==== 挂机 %.1f 小时（%s，%s）====" % [hrs, ("假装 %d 点" % test_hour) if test_hour >= 0 else "真钟点", "主人不在" if soak_away else ("主人在电脑前、隔一会儿逗她一下" if soak_poke else "主人在电脑前、没碰她")])
	var ks: Array = soak_time.keys()
	ks.sort_custom(func(a, b): return soak_time[a] > soak_time[b])
	for k in ks:
		print("  状态 %-10s 待了 %5.0f 秒（%4.1f%%），进了 %d 次" % [k, soak_time[k], 100.0 * soak_time[k] / test_t, int(soak_n.get("状态 " + String(k), 0))])
	var an: Array = soak_n.keys().filter(func(k): return String(k).begins_with("动画 "))
	an.sort_custom(func(a, b): return soak_n[a] > soak_n[b])
	var row: Array = []
	for k in an:
		row.append("%s×%d" % [String(k).substr(3), soak_n[k]])
	print("  动画（总次数）：", " ".join(PackedStringArray(row)))
	var us: Array = soak_n.keys().filter(func(k): return String(k).begins_with("主人 "))
	print("  主人逗她：", " ".join(PackedStringArray(us.map(func(k): return "%s×%d" % [String(k).substr(3), soak_n[k]]))))
	var total := 0
	for k in soak_say:
		total += int(soak_say[k])
	print("  冒气泡 %d 句（每小时 %.1f），不同的 %d 句" % [total, total / hrs, soak_say.size()])
	var rp: Array = soak_say.keys().filter(func(k): return int(soak_say[k]) >= 2)
	rp.sort_custom(func(a, b): return soak_say[a] > soak_say[b])
	for k in rp.slice(0, 25):
		print("    ×%d  %s" % [soak_say[k], String(k).replace("\n", " ").left(60)])
	print("自查结束：挂机 %.1f 小时，最后状态 %s" % [hrs, state])
	get_tree().quit()


var gz_i := 0
var gz_t := 0.0
var gz_frames := {}


func _selftest_gaze() -> void:
	decide_in = 1e9
	var c := pos + sprite.position + head_box.get_center() * s
	if String(sprite.animation) == "gaze":
		gz_frames[sprite.frame] = true
	match gz_i:
		0:
			if test_t > 1.0:
				if not _has_gaze():
					print("没有 gaze 那一段（或带了 --nogaze）：看鼠标是老的两段（转过去 → 看着 → 转回来），测这个")
				test_mouse = Vector2i(c + Vector2(-260.0, -40.0) * s)
				look_cool = 0.0
				gz_t = test_t
				gz_i = 1 if _has_gaze() else 10
				print("%6.1f 秒  [鼠标放到她左边]" % test_t)
		1:
			if gaze_on and cross_t < 0.0 and gaze.x < -0.6:
				print("%6.1f 秒  看过来了（鼠标放下 %.2f 秒后）：状态 %s，动画 %s 第 %d 帧，视线 (%.2f, %.2f)，刷新上限 %d" % [test_t, test_t - gz_t,
					state, sprite.animation, sprite.frame, gaze.x, gaze.y, Engine.max_fps])
				gz_t = test_t
				gz_i = 2
				print("%6.1f 秒  [鼠标绕着头转一圈半]" % test_t)
			elif test_t - gz_t > 6.0:
				print("%6.1f 秒  卡住：鼠标在旁边 6 秒了还没看过来（状态 %s，动画 %s）" % [test_t, state, sprite.animation])
				get_tree().quit()
		2:
			var u := test_t - gz_t
			var ang := PI + u * TAU / 2.6
			test_mouse = Vector2i(c + Vector2(cos(ang) * 290.0, sin(ang) * 230.0) * s)
			if u > 3.9:
				print("%6.1f 秒  转完：头转过 %d 格（一共 %d 格），用到 %d 帧；现在视线 (%.2f, %.2f)，状态 %s" % [test_t, gaze_cells.size(),
					int(info["anims"]["gaze"]["grid"][0]) * int(info["anims"]["gaze"]["grid"][1]), gz_frames.size(), gaze.x, gaze.y, state])
				if not gaze_on:
					print("%6.1f 秒  卡住：转着圈的时候就不看了" % test_t)
				print("%6.1f 秒  [看着的时候让她挥手]" % test_t)
				_react("wave")
				gz_t = test_t
				gz_i = 3
		3:
			if String(sprite.animation) == "wave":
				print("%6.1f 秒  挥手了（%.2f 秒后换的图，换图前那一帧是正中）：状态 %s" % [test_t, test_t - gz_t, state])
				gz_i = 4
			elif test_t - gz_t > 2.0:
				print("%6.1f 秒  卡住：2 秒了还没换成挥手（状态 %s，动画 %s 第 %d 帧，视线 (%.2f, %.2f)）" % [test_t, state, sprite.animation, sprite.frame, gaze.x, gaze.y])
				get_tree().quit()
		4:
			if state == "idle" and String(sprite.animation).begins_with("idle"):
				test_mouse = Vector2i(c + Vector2(270.0, -170.0) * s)
				look_cool = 0.0
				gz_t = test_t
				gz_i = 5
				print("%6.1f 秒  挥完回到站着；[鼠标放到她右上方]" % test_t)
		5:
			if gaze_on and gaze.x > 0.6 and gaze.y > 0.4:
				print("%6.1f 秒  又看过来了：视线 (%.2f, %.2f)，动画 %s 第 %d 帧" % [test_t, gaze.x, gaze.y, sprite.animation, sprite.frame])
				test_mouse = Vector2i(c + Vector2(3000.0, 0.0) * s)
				gz_t = test_t
				gz_i = 6
				print("%6.1f 秒  [鼠标拿走]" % test_t)
			elif test_t - gz_t > 8.0:
				print("%6.1f 秒  卡住：鼠标在右上方 8 秒了还没看过来（状态 %s，动画 %s）" % [test_t, state, sprite.animation])
				get_tree().quit()
		6:
			if state == "idle" and String(sprite.animation).begins_with("idle"):
				print("%6.1f 秒  鼠标走了 %.2f 秒后回到站着：动画 %s 第 %d 帧" % [test_t, test_t - gz_t, sprite.animation, sprite.frame])
				get_tree().quit()
			elif test_t - gz_t > 4.0:
				print("%6.1f 秒  卡住：鼠标走了 4 秒还没回到站着（状态 %s，动画 %s 第 %d 帧）" % [test_t, state, sprite.animation, sprite.frame])
				get_tree().quit()
		10:
			if state == "look" and String(sprite.animation) == "look_l":
				print("%6.1f 秒  转过去看着了（鼠标放下 %.2f 秒后）：动画 %s，刷新上限 %d" % [test_t, test_t - gz_t, sprite.animation, Engine.max_fps])
				test_mouse = Vector2i(c + Vector2(3000.0, 0.0) * s)
				gz_t = test_t
				gz_i = 11
				print("%6.1f 秒  [鼠标拿走]" % test_t)
			elif test_t - gz_t > 6.0:
				print("%6.1f 秒  卡住：鼠标在左边 6 秒了还没转过去看（状态 %s，动画 %s）" % [test_t, state, sprite.animation])
				get_tree().quit()
		11:
			if state == "idle" and String(sprite.animation).begins_with("idle"):
				print("%6.1f 秒  鼠标走了 %.2f 秒后转回来站好：动画 %s 第 %d 帧" % [test_t, test_t - gz_t, sprite.animation, sprite.frame])
				get_tree().quit()
			elif test_t - gz_t > 5.0:
				print("%6.1f 秒  卡住：鼠标走了 5 秒还没转回来（状态 %s，动画 %s 第 %d 帧）" % [test_t, state, sprite.animation, sprite.frame])
				get_tree().quit()


func _selftest_peek() -> void:
	var idle := state == "idle" and pending == ""
	match test_step:
		0:
			if test_t > 1.0 and idle:
				test_step = 1
				pos.x = 1500.0 - WIN_W * 0.5 * s
				_apply_pos()
				print("%6.1f 秒  [站在 x 1500，往左走 2500（要走到第 3 块屏）]" % test_t)
				_plan_walk(-1, 2500.0 * s)
		1, 5, 8, 11:
			if state == "peek" and String(sprite.animation).begins_with("peek_") and not String(sprite.animation).ends_with("_in"):
				test_look_t = test_t
				test_step += 1
				var r := Rect2(Vector2(get_window().position) + bubble.position, bubble.size)
				print("%6.1f 秒  探着头等回答：气泡（屏幕上）x %.0f~%.0f（屏幕边 x %.0f）" % [test_t, r.position.x, r.end.x, peek_b])
		2:
			if test_t > test_look_t + 2.0:
				test_step = 3
				_answer_peek("no")
		3:
			if idle:
				test_step = 4
				print("%6.1f 秒  转回来了，脚 x %.0f；[刚被拒，再往左走 2500]" % [test_t, _feet().x])
				_plan_walk(-1, 2500.0 * s)
		4:
			if idle:
				test_step = 5
				print("%6.1f 秒  停在边上没问：脚 x %.0f（屏幕边 0，EDGE %.0f）；[清掉冷却，再往左走]" % [test_t, _feet().x, EDGE * s])
				cool_until.clear()
				_plan_walk(-1, 2500.0 * s)
		6:
			pass
		7:
			pass
		9:
			if test_t > test_look_t + 1.5:
				test_step = 10
				_answer_peek("yes")
		10:
			if idle:
				test_step = 11
				print("%6.1f 秒  走进来了：第 %d 块屏，脚 x %.0f；[往右走回第 1 块屏]" % [test_t, scr + 1, _feet().x])
				_plan_walk(1, 2000.0 * s)
		12:
			if test_t > test_look_t + 1.5:
				test_step = 13
				_answer_peek("always")
		13:
			if idle:
				test_step = 14
				print("%6.1f 秒  回到第 %d 块屏，脚 x %.0f；设定 %s" % [test_t, scr + 1, _feet().x, rules])
				_on_screen_menu(100 + 2 * RULES.size() + 2)
				print("%6.1f 秒  [往左走 2500]" % test_t)
				_plan_walk(-1, 2500.0 * s)
		14:
			if idle:
				print("%6.1f 秒  停在边上：脚 x %.0f（第 3 块屏不许进）" % [test_t, _feet().x])
				print("自查结束：最后状态 ", state)
				get_tree().quit()
	if test_step == 6 and state == "peek_out":
		test_step = 7
	if test_step == 7 and idle:
		test_step = 8
		print("%6.1f 秒  没人理、转回来了；[清掉冷却，再往左走]" % test_t)
		cool_until.clear()
		_plan_walk(-1, 2500.0 * s)


func _test_box() -> String:
	var a: Array = []
	for b in choice_box.get_children():
		a.append((b as Button).text)
	return " / ".join(a)


func _test_press(text: String) -> void:
	for b in choice_box.get_children():
		if (b as Button).text == text:
			(b as Button).pressed.emit()
			return
	print("自查：没有「%s」这个按钮（%s）" % [text, _test_box()])


func _selftest_chat() -> void:
	var idle := state == "idle" and pending == ""
	match test_step:
		0:
			if test_t > 1.0 and idle:
				test_step = 1
				print("%6.1f 秒  [菜单：跟她说话]（用 %s）" % [test_t, brain.label()])
				_on_menu(8)
		1:
			if state == "listen":
				test_step = 2
				test_look_t = test_t
				print("%6.1f 秒    输入框开着：%s；气泡 %s，输入框 %s" % [test_t, bubble_label.text, bubble.size, chat_box.visible])
		2:
			if test_t > test_look_t + 1.0:
				test_step = 3
				chat_edit.text = "今天加班好累啊"
				chat_edit.text_submitted.emit(chat_edit.text)
		3:
			if state in ["talk", "react"]:
				test_step = 4
		4:
			if idle:
				test_step = 5
				brain.last_call = -1e9
				mouse_moved_at = clock
				print("%6.1f 秒  [闲着自己找话说：%s；马上又点「跟她说话」说「我回来啦」]" % [test_t, _idle_talk()])
				_on_menu(8)
				_send_chat("我回来啦")
		5:
			if state in ["talk", "react"]:
				test_step = 6
		6:
			if idle:
				test_step = 7
				print("%6.1f 秒  [往右走，走着点「跟她说话」]" % test_t)
				_plan_walk(1, 1500.0 * s)
		7:
			if state == "walk" and String(sprite.animation) in ["side_r", "side_l"]:
				test_step = 8
				_on_menu(8)
		8:
			if state == "listen":
				test_step = 9
				print("%6.1f 秒    停下转回来开了输入框，脚 x %.0f；[说「401」]" % [test_t, _feet().x])
				_send_chat("401")
		9:
			if idle:
				test_step = 10
				_on_menu(8)
				_send_chat("说点拒绝的")
		10:
			if idle:
				test_step = 11
				_on_menu(8)
				_send_chat("好困，我们都睡吧")
		11:
			if state == "sleep" and String(sprite.animation) == "sleep":
				test_step = 12
				print("%6.1f 秒  [点她叫醒]" % test_t)
				_poke()
		12:
			if idle:
				test_step = 13
				test_look_t = test_t
				_start_talk("辛苦啦主人！快歇一会儿，我给你捶捶背～今天晚饭吃了没有呀？要不要我陪你一起想想吃什么，热乎乎的汤面怎么样？")
		13:
			if test_t > test_look_t + 0.5:
				test_step = 14
				print("%6.1f 秒    长句子：字号 %d，%d 行，气泡 %s，上边 y %.0f（窗口顶 0）" % [test_t,
					bubble_label.get_theme_font_size("font_size"), bubble_label.get_line_count(), bubble.size, bubble.position.y])
		14:
			if idle:
				test_step = 15
				_on_menu(8)
				var ev := InputEventKey.new()
				ev.keycode = KEY_ESCAPE
				ev.pressed = true
				print("%6.1f 秒  [开输入框，按 Esc] 之前状态 %s" % [test_t, state])
				_input(ev)
				print("%6.1f 秒    按了 Esc：状态 %s，气泡 %s" % [test_t, state, bubble.visible])
				print("%6.1f 秒    最近的事：%s" % [test_t, _ctx()])
				test_step = 16
				test_look_t = test_t
		15:
			if idle and test_t > test_look_t + 1.0 and not brain.busy:
				test_step = 16
		16:
			if idle and not brain.busy:
				test_step = 17
				test_look_t = test_t
				print("%6.1f 秒  [把文件拖给她（走大脑）]" % test_t)
				_on_files_dropped(PackedStringArray(["D:/旅行/周末旅行计划.docx"]))
		17:
			if idle and not brain.busy and say_line == "" and test_t > test_look_t + 3.0:
				test_step = 18
				print("%6.1f 秒  [跟她说「一分钟后提醒我喝水」（走大脑）]" % test_t)
				_on_menu(8)
				_send_chat("一分钟后提醒我喝水")
		18:
			if idle and not brain.busy and say_line == "" and not reminders.is_empty():
				test_step = 19
				test_look_t = test_t
				print("%6.1f 秒    记下了：%s；背景：%s" % [test_t, reminders, _ctx()])
				reminders[0][0] = Time.get_unix_time_from_system() - 1.0
		19:
			if idle and reminders.is_empty() and test_t > test_look_t + 2.0:
				test_step = 20
				print("%6.1f 秒  [跟她说「我今天有点难过」：说话带表情]（大脑能挑的表情 %s）" % [test_t, brain.faces])
				_on_menu(8)
				_send_chat("我今天有点难过")
		20:
			if state == "talk":
				test_step = 21
				print("%6.1f 秒    说话的动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		21:
			if idle and not brain.busy:
				test_step = 22
				test_mouse = Vector2i(pos + Vector2(WIN_W * 0.5 - 700.0, BUBBLE_SPACE) * s)
				print("%6.1f 秒  [跟她说「过来呀」（走大脑）] 鼠标 x %d，她 x %.0f" % [test_t, test_mouse.x, pos.x + WIN_W * 0.5 * s])
				_on_menu(8)
				_send_chat("过来呀")
		22:
			if state == "walk":
				test_step = 23
		23:
			if idle and not brain.busy:
				print("%6.1f 秒    走过来了：她 x %.0f，鼠标 x %d" % [test_t, pos.x + WIN_W * 0.5 * s, test_mouse.x])
				test_step = 24
				print("%6.1f 秒  [主人走开了：她打瞌睡]" % test_t)
				_start_sleep()
		24:
			if state == "sleep" and String(sprite.animation) == "sleep":
				test_step = 25
				mouse_moved_at = clock - 1500.0
				test_mouse = Vector2i(10, 10)
		25:
			if state in ["react", "talk"] and react_anim != "wake":
				test_step = 26
				print("%6.1f 秒    醒了迎接（走大脑）：动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		26:
			if idle and not brain.busy:
				test_step = 27
				print("%6.1f 秒  [跟她说「我叫小林，你要记住哦」：长期记忆]" % test_t)
				_on_menu(8)
				_send_chat("我叫小林，你要记住哦")
		27:
			if idle and not brain.busy and not brain.memory.is_empty():
				test_step = 28
				print("%6.1f 秒    记住了：%s；心情 %.0f" % [test_t, brain.memory, mood])
				print("%6.1f 秒  [跟她说「你还记得我叫什么吗」：记的事附在 system 后面]" % test_t)
				_on_menu(8)
				_send_chat("你还记得我叫什么吗")
		28:
			if state in ["talk", "react"] and say_line == "" and bubble.visible:
				test_step = 29
				print("%6.1f 秒    回答：%s" % [test_t, bubble_label.text])
		29:
			if idle and not brain.busy:
				test_step = 30
				_on_menu(17)
				print("%6.1f 秒  [菜单：你记得我什么？] 动画 %s，气泡：%s" % [test_t, react_anim, bubble_label.text])
				_on_menu(18)
				test_step = 200
		200:
			if choice_box.visible and confirm_text != "" and box_text == confirm_text:
				var n0: int = brain.memory.size()
				print("%6.1f 秒  [菜单：忘掉关于我的事] 先问：%s；按钮 %s" % [test_t, bubble_label.text, _test_box()])
				_test_press("还是记着")
				print("%6.1f 秒    点了「还是记着」→ 还记得 %d 件（原来 %d），气泡：%s" % [test_t, brain.memory.size(), n0, bubble_label.text])
				test_step = 201
				_on_menu(18)
		201:
			if choice_box.visible and confirm_text != "" and box_text == confirm_text:
				_test_press("都忘掉吧")
				print("%6.1f 秒    再点一次、点「都忘掉吧」→ 还记得 %d 件，气泡：%s" % [test_t, brain.memory.size(), bubble_label.text])
				test_step = 30
		30:
			if idle and not brain.busy:
				test_step = 31
				stay = false
				print("%6.1f 秒  [跟她说「你去那边逛逛吧」：stroll]" % test_t)
				_on_menu(8)
				_send_chat("你去那边逛逛吧")
		31:
			if state == "walk":
				test_step = 32
				print("%6.1f 秒    说完走起来了：气泡：%s" % [test_t, bubble_label.text])
		32:
			if idle and not brain.busy:
				test_step = 33
				_on_menu(8)
				print("%6.1f 秒  [跟她说「对不起，昨天忘了陪你」：please]" % test_t)
				_send_chat("对不起，昨天忘了陪你")
		33:
			if state in ["talk", "react"] and not brain.busy:
				test_step = 34
				print("%6.1f 秒    动画 %s，气泡：%s" % [test_t, react_anim, bubble_label.text])
		34:
			if idle and not brain.busy:
				test_step = 35
				_on_menu(8)
				print("%6.1f 秒  [跟她说「我考了满分！」：thumbsup]" % test_t)
				_send_chat("我考了满分！")
		35:
			if state in ["talk", "react"] and not brain.busy:
				test_step = 36
				print("%6.1f 秒    动画 %s，气泡：%s" % [test_t, react_anim, bubble_label.text])
		36:
			if idle and not brain.busy:
				test_step = 37
				_on_menu(8)
				print("%6.1f 秒  [跟她说「我们来玩猜拳吧」：rps]" % test_t)
				_send_chat("我们来玩猜拳吧")
		37:
			if state == "talk" and not brain.busy:
				test_step = 38 if rps_pop != null else 39
				print("%6.1f 秒    她：%s；有猜拳 %s → 主人出布" % [test_t, bubble_label.text, rps_pop != null])
				_on_menu(RPS_ID + 2)
		38:
			if (state == "react" and react_anim in ["smug", "pout", "curious"]) or state == "talk":
				test_step = 39
		39:
			if idle and not brain.busy:
				test_step = 40
				print("%6.1f 秒  [主人连着坐了 92 分钟：久坐提醒走大脑]" % test_t)
				sit_t = 5520.0
				mouse_moved_at = clock
				_sit_check(0.0, true)
		40:
			if state in ["react", "talk"] and not brain.busy and bubble.visible:
				test_step = 41
				print("%6.1f 秒    动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		41:
			if idle and not brain.busy:
				test_step = 42
				mood = 30.0
				touched_at = clock - 2000.0
				mouse_moved_at = clock
				stay = false
				var cx := pos.x + WIN_W * 0.5 * s
				test_mouse = Vector2i(int(cx + 700.0 * s if cx + 700.0 * s < usable.end.x - 200.0 * s else cx - 700.0 * s), int(pos.y))
				print("%6.1f 秒  [寂寞了自己去找主人：走大脑] 找了 %s" % [test_t, _seek_check()])
		42:
			if not seek_arrive and ((state == "react" and react_anim in ["please", "curious"]) or state == "talk"):
				test_step = 43
				print("%6.1f 秒    到了（离鼠标 %.0f 像素）：动画 %s，气泡：%s" % [test_t,
					(float(test_mouse.x) - (pos.x + WIN_W * 0.5 * s)) / s, sprite.animation, bubble_label.text])
				test_mouse = Vector2i.ZERO
		43:
			if idle and not brain.busy:
				test_step = 44
				_on_menu(8)
				print("%6.1f 秒  [跟她说「跟着我」：follow]" % test_t)
				_send_chat("跟着我")
		44:
			if not brain.busy and clock < follow_until:
				test_step = 45
				print("%6.1f 秒    跟着走开了（还有 %.0f 秒），气泡：%s" % [test_t, follow_until - clock, bubble_label.text])
				_set_follow(false, true)
		45:
			if idle and not brain.busy:
				test_step = 46
				_on_menu(8)
				print("%6.1f 秒  [跟她说「陪我专心」：focus]" % test_t)
				_send_chat("陪我专心")
		46:
			if not brain.busy and focus_on and bubble.visible:
				test_step = 47
				print("%6.1f 秒    专心开了（%.0f 分钟），动画 %s，气泡：%s" % [test_t, focus_len / 60.0, sprite.animation, bubble_label.text])
				focus_until = clock + 1.0
		47:
			if not focus_on and not brain.busy and state in ["react", "talk"] and bubble.visible:
				test_step = 48
				print("%6.1f 秒    专心到点（走大脑）：动画 %s，气泡：%s；还开着 %s" % [test_t, sprite.animation, bubble_label.text, focus_on])
		48:
			if idle and not brain.busy:
				test_step = 49
				_on_menu(8)
				print("%6.1f 秒  [跟她说「考考我」：大脑出选择题]" % test_t)
				_send_chat("考考我")
		49:
			if not brain.busy and choice_box.visible:
				test_step = 50
				print("%6.1f 秒    问：%s；按钮 %d 个，第一个「%s」" % [test_t, bubble_label.text, choice_box.get_child_count(),
					(choice_box.get_child(0) as Button).text])
				(choice_box.get_child(0) as Button).pressed.emit()
		50:
			if not brain.busy and state in ["react", "talk"] and bubble.visible and not choice_box.visible:
				test_step = 51
				print("%6.1f 秒    点了以后她说：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		51:
			if idle and not brain.busy:
				test_step = 52
				quiz_done = {}
				print("%6.1f 秒  [写死的选择题，接了大脑] 问了 %s" % [test_t, _quiz_talk(true, "drink")])
				pending = "say"
		52:
			if not brain.busy and choice_box.visible:
				test_step = 53
				print("%6.1f 秒    问：%s" % [test_t, bubble_label.text])
				(choice_box.get_child(0) as Button).pressed.emit()
		53:
			if not brain.busy and state in ["react", "talk"] and bubble.visible and not choice_box.visible:
				test_step = 54
				print("%6.1f 秒    大脑接着说：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		54:
			if idle and not brain.busy:
				test_step = 55
				test_one_screen = true
				_on_menu(8)
				print("%6.1f 秒  [跟她说「我们来玩捉迷藏吧」：hide]" % test_t)
				_send_chat("我们来玩捉迷藏吧")
		55:
			if state == "hide" and hide_phase == "peek" and String(sprite.animation) == _peek_anim()[0]:
				test_step = 56
				_poke()
		56:
			if hide_phase == "" and not brain.busy and state in ["react", "talk"] and bubble.visible:
				test_step = 57
				test_one_screen = false
				print("%6.1f 秒    找到以后（走大脑）：动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		57:
			if idle and not brain.busy:
				test_step = 58
				print("%6.1f 秒  [菜单：哈基米的日记，走大脑] 今天：%s" % [test_t, _stats_note()])
				_on_menu(31)
		58:
			if not brain.busy and state in ["react", "talk"] and bubble.visible:
				test_step = 59
				print("%6.1f 秒    日记：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		59:
			if idle and not brain.busy:
				test_step = 60
				fortune = []
				print("%6.1f 秒  [一起玩 → 今日运势，走大脑]" % test_t)
				_on_menu(33)
		60:
			if not brain.busy and state in ["react", "talk"] and bubble.visible:
				test_step = 61
				print("%6.1f 秒    抽到 %s；大脑念：%s（动画 %s）" % [test_t, fortune[1], bubble_label.text, sprite.animation])
		61:
			if idle and not brain.busy:
				test_step = 62
				print("%6.1f 秒  [一起玩 → 猜谜语，接了大脑]" % test_t)
				_on_menu(32)
		62:
			if choice_box.visible and riddle_cur >= 0:
				test_step = 63
				print("%6.1f 秒    问：%s；按钮 %s" % [test_t, bubble_label.text.replace("\n", "｜"), _test_box()])
				_test_press(String(RIDDLES[riddle_cur][1]))
		63:
			if not brain.busy and state in ["react", "talk"] and bubble.visible and not choice_box.visible:
				test_step = 64
				print("%6.1f 秒    猜对了，大脑说：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		64:
			if idle and not brain.busy:
				test_step = 65
				snack_times = []
				satiety = 50.0
				print("%6.1f 秒  [给她点心：草莓蛋糕，走大脑]" % test_t)
				_on_menu(SNACK_ID)
				print("%6.1f 秒    先吃：动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		65:
			if not brain.busy and state in ["react", "talk"] and bubble.visible and not bubble_label.text in ["啊～呜！", "嗷呜～", "嗯嗯！"]:
				test_step = 66
				print("%6.1f 秒    吃完大脑说：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		66:
			if idle and not brain.busy:
				test_step = 67
				_on_menu(8)
				print("%6.1f 秒  [跟她说「我们来猜谜语吧」：riddle]" % test_t)
				_send_chat("我们来猜谜语吧")
		67:
			if not brain.busy and choice_box.visible and riddle_cur >= 0:
				test_step = 68
				print("%6.1f 秒    问：%s；按钮 %s（动画 %s）" % [test_t, bubble_label.text.replace("\n", "｜"), _test_box(), sprite.animation])
				_test_press(String(RIDDLES[riddle_cur][2][0]))
		68:
			if not brain.busy and state in ["react", "talk"] and bubble.visible and not choice_box.visible:
				test_step = 69
				print("%6.1f 秒    猜错了，大脑说：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		69:
			if idle and not brain.busy:
				test_step = 70
				fortune = []
				_on_menu(8)
				print("%6.1f 秒  [跟她说「帮我抽个签」：fortune]" % test_t)
				_send_chat("帮我抽个签")
		70:
			if not brain.busy and not fortune_wait and state == "react" and bubble_label.text.begins_with("今天的运势"):
				test_step = 71
				print("%6.1f 秒    揭晓：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		71:
			if idle and not brain.busy:
				test_step = 72
				print("%6.1f 秒  [哄哄我 → 安慰我，走大脑]" % test_t)
				_on_menu(COAX_ID + 1)
		72:
			if not brain.busy and state in ["react", "talk"] and bubble.visible:
				test_step = 73
				print("%6.1f 秒    大脑说：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		73:
			if idle and not brain.busy:
				test_step = 74
				todos = []
				_on_menu(8)
				print("%6.1f 秒  [跟她说「帮我记一下：周五交报告」，走大脑]" % test_t)
				_send_chat("帮我记一下：周五交报告")
		74, 76, 78, 80:
			if not brain.busy and state in ["react", "talk"] and bubble.visible:
				print("%6.1f 秒    大脑说：%s（动画 %s）；待办 %s；生日 %s；今天喝了 %d 杯" % [test_t, bubble_label.text, sprite.animation,
					todos, birthday, int(day_stats.get("water", 0))])
				test_step += 1
		75, 77, 79:
			if idle and not brain.busy:
				var tx: String = {75: "报告交了！", 77: "我的生日是3月14日", 79: "刚喝了一杯水"}[test_step]
				test_step += 1
				_on_menu(8)
				print("%6.1f 秒  [跟她说「%s」，走大脑]" % [test_t, tx])
				_send_chat(tx)
		81:
			if idle and not brain.busy:
				test_step = 82
				birthday = ""
				_on_menu(8)
				print("%6.1f 秒  [跟她说「今天吃什么呢」：meal]" % test_t)
				_send_chat("今天吃什么呢")
		82:
			if not brain.busy and not meal_wait and choice_box.visible and meal_text != "" and box_text == meal_text:
				test_step = 83
				print("%6.1f 秒    揭晓：%s；按钮 %s（动画 %s）" % [test_t, bubble_label.text, _test_box(), sprite.animation])
				_test_press("好，就吃这个！")
		83, 86:
			if not brain.busy and state in ["react", "talk"] and bubble.visible and not choice_box.visible:
				print("%6.1f 秒    大脑说：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
				test_step += 1
		84:
			if idle and not brain.busy:
				test_step = 85
				_on_menu(8)
				print("%6.1f 秒  [跟她说「陪我深呼吸」：relax]" % test_t)
				_send_chat("陪我深呼吸")
		85:
			if not brain.busy and relax_left == 0 and choice_box.visible and relax_text != "" and box_text == relax_text:
				test_step = 86
				print("%6.1f 秒    做完三轮问：%s；按钮 %s" % [test_t, bubble_label.text, _test_box()])
				_test_press("好多了")
		87:
			if idle and not brain.busy:
				test_step = 88
				_on_menu(8)
				print("%6.1f 秒  [跟她说「念念你的日记」：diary]" % test_t)
				_send_chat("念念你的日记")
		88:
			if not brain.busy and not diary_wait and state in ["react", "talk"] and bubble_label.text.begins_with("12月6日"):
				test_step = 89
				print("%6.1f 秒    念日记：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		89, 91:
			if idle and not brain.busy:
				var tx: String = {89: "周末得去超市买牛奶", 91: "牛奶已经在冰箱里啦"}[test_step]
				if test_step == 89:
					todos = [["明天交报告", Time.get_unix_time_from_system()]]
				test_step += 1
				_on_menu(8)
				print("%6.1f 秒  [跟她说「%s」，大脑自己认待办]" % [test_t, tx])
				_send_chat(tx)
		90, 92:
			if not brain.busy and state in ["react", "talk"] and bubble.visible:
				print("%6.1f 秒    大脑说：%s（动画 %s）；待办 %s" % [test_t, bubble_label.text, sprite.animation, todos.map(func(t): return t[0])])
				test_step += 1
		93:
			if idle and not brain.busy:
				test_step = 94
				_on_menu(8)
				print("%6.1f 秒  [跟她说「讲个故事」：story，大脑编]" % test_t)
				_send_chat("讲个故事")
		94:
			if not brain.busy and not story_on and not story_wait and choice_box.visible and story_text != "" and box_text == story_text:
				test_step = 95
				print("%6.1f 秒    念完问：%s；按钮 %s（动画 %s）" % [test_t, bubble_label.text, _test_box(), sprite.animation])
				_test_press("晚安" if _hour() >= 21 or _hour() < 5 else "好听！")
		95:
			if not brain.busy and state in ["react", "talk"] and bubble.visible and not choice_box.visible:
				test_step = 96
				print("%6.1f 秒    大脑说：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
		96:
			if idle and not brain.busy:
				test_step = 97
				countdowns = []
				_on_menu(8)
				print("%6.1f 秒  [跟她说「12月20号考试」：倒数日，走大脑]" % test_t)
				_send_chat("12月20号考试")
		97:
			if not brain.busy and state in ["react", "talk"] and bubble.visible:
				test_step = 98
				print("%6.1f 秒    大脑说：%s（动画 %s）；倒数日 %s" % [test_t, bubble_label.text, sprite.animation, _countdown_note()])
		98:
			if idle and not brain.busy:
				test_step = 99
				_on_menu(8)
				print("%6.1f 秒  [跟她说「下周五要答辩，好紧张」：大脑自己认倒数日]" % test_t)
				_send_chat("下周五要答辩，好紧张")
		99:
			if not brain.busy and state in ["react", "talk"] and bubble.visible:
				test_step = 100
				print("%6.1f 秒    大脑说：%s（动画 %s）；倒数日 %s" % [test_t, bubble_label.text, sprite.animation, _countdown_note()])
		100, 102:
			if (idle or (test_step == 102 and state == "sulk" and (not sprite.is_playing() or String(sprite.animation) in ["sulk_l", "sulk_r"]))) and not brain.busy:
				if state == "sulk":
					print("%6.1f 秒    在生闷气（%s，%.0f 秒）：点「跟她说话」哄她" % [test_t, sprite.animation, sulk_t])
				var tx: String = {100: "笨蛋哈基米，讨厌你", 102: "骗你的啦，最喜欢哈基米了"}[test_step]
				if test_step == 100:
					mood = 45.0
				test_step += 1
				_on_menu(8)
				print("%6.1f 秒  [跟她说「%s」：大脑管心情，现在心情 %.0f]" % [test_t, tx, mood])
				_send_chat(tx)
		101, 103:
			if not brain.busy and state in ["react", "talk"] and bubble.visible:
				print("%6.1f 秒    大脑说：%s（动画 %s）；心情 %.0f，背景里：%s" % [test_t, bubble_label.text, sprite.animation, mood, _mood_word()])
				test_step += 1
		104:
			if idle and not brain.busy:
				test_step = 105
				test_hop_max = 0.0
				_on_menu(8)
				print("%6.1f 秒  [跟她说「我考过了！超开心」：大脑选 jump]" % test_t)
				_send_chat("我考过了！超开心")
		105:
			if not brain.busy and state in ["react", "talk"] and bubble.visible:
				test_step = 106
				print("%6.1f 秒    大脑说：%s（动画 %s，蹦着 %s）" % [test_t, bubble_label.text, sprite.animation, hop_t >= 0.0])
		106:
			if idle and not brain.busy:
				print("%6.1f 秒    蹦到最高 %.1f 像素" % [test_t, test_hop_max])
				test_step = 107
				test_skit_n = 0
				_on_menu(8)
				print("%6.1f 秒  [跟她说「表演个节目吧」：大脑选 skit]" % test_t)
				_send_chat("表演个节目吧")
		107:
			if idle and not brain.busy and skit_steps.is_empty() and test_skit_n > 0:
				print("%6.1f 秒    演完了 %d 步（%s）" % [test_t, test_skit_n, bubble_label.text])
				test_step = 108
				test_clip = "今天开会说了三件事：一是下周五前交方案，二是周五晚上团建，三是新同事周一入职。"
				print("%6.1f 秒  [看看我复制的 → 帮我总结一下]" % test_t)
				_on_menu(225)
		108:
			if idle and not brain.busy and not story_on and story_kind == "story" and test_clip != "":
				print("%6.1f 秒    念完了：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
				print("%6.1f 秒    历史里那句缩成：%s" % [test_t, String(brain.history[-2]["content"]).right(60)])
				test_clip = ""
				test_step = 109
				test_chain = "意气风发"
				_chain_start()
		109:
			if idle and not brain.busy and not chain_listen:
				test_step = 110
				_on_menu(8)
				print("%6.1f 秒  [成语接龙，接了大脑：主人接「发扬光大」]" % test_t)
				_send_chat("发扬光大")
		110:
			if not brain.busy and state in ["react", "talk"] and bubble.visible:
				print("%6.1f 秒    大脑说：%s；接着接「%s」，还玩着 %s，用过 %s" % [test_t, bubble_label.text, chain_last, chain_on, chain_used])
				chain_on = false
				chain_listen = false
				test_chain = ""
				test_step = 111
		111:
			if idle and not brain.busy:
				test_step = 112
				test_spendx = spend_log.duplicate(true)
				spend_log = {}
				_on_menu(8)
				print("%6.1f 秒  [跟她说「午饭花了25」：程序记账，大脑答应]" % test_t)
				_send_chat("午饭花了25")
		112:
			if not brain.busy and state in ["react", "talk"] and bubble.visible:
				print("%6.1f 秒    大脑说：%s（动画 %s）；记下 %s" % [test_t, bubble_label.text, sprite.animation, spend_log.get(_day_str(0), [])])
				spend_log = test_spendx
				test_step = 113
		113:
			if idle and not brain.busy:
				test_step = 114
				print("%6.1f 秒  [给主人的一封信，接了大脑]" % test_t)
				set_meta("lv0", bond_lv)
				bond_lv = maxi(bond_lv, LETTER_LV)
				_on_menu(253)
		114:
			if idle and not brain.busy and not story_on and quiz_cur == "letter_end":
				print("%6.1f 秒    念完了：%s（动画 %s）" % [test_t, bubble_label.text, sprite.animation])
				quiz_cur = ""
				say_choices = []
				bond_lv = int(get_meta("lv0", bond_lv))
				test_step = 115
		115:
			if idle and not brain.busy and not bubble.visible:
				test_step = 116
				test_hour = 22
				test_journal = true
				diary_file = "user://selftest_diary.json"
				diary_txt = "user://selftest_日记.txt"
				journal_t = 0.0
				journal_try_at = -1e9
				today_day = _day_str(0)
				today_t = 5400.0
				diary_log = {}
				diary_by = {}
				pool = []
				pool_to = 0
				for k in range(1, 10):
					diary_log[_day_str(-k)] = "%s　今天主人很忙，我安安静静地陪着。" % _md_word(_day_str(-k).substr(_day_str(-k).find("-") + 1))
				diary_log[_day_str(-9)] += "晚上第一次跟主人玩捉迷藏，我躲在屏幕边上偷看，被主人找到了。"
				day_log = []
				_log_day("主人说：「我最近在学做蛋糕」")
				_log_day("你答：「哇！做好了要给哈基米看看哦～」")
				for k in 3:
					_log_day("被主人摸了头")
				_log_day("被主人轻轻拎起来了")
				print("%6.1f 秒  [她自己写日记：22 点] 流水账 %s；日记本 %d 篇；记得 %s" % [test_t, day_log, diary_log.size(), brain.memory.map(func(x): return x["s"])])
		116:
			if String(diary_by.get(today_day, "")) == "brain" and idle and not brain.journal_busy:
				test_step = 117
				print("%6.1f 秒    写好了。记忆池 %d 条（收到 %d）：%s；还记在心上的 %s" % [test_t, pool.size(), pool_to, pool.map(func(u): return u["s"]), brain.memory.map(func(x): return x["s"])])
				if pool.size() != 1 or pool_to != _day_num(_day_str(-3)) or int(pool[0]["n"]) != POOL_UNIT:
					print("%6.1f 秒  !!! 9 篇旧日记该收最早 %d 篇进记忆池" % [test_t, POOL_UNIT])
					get_tree().quit(1)
				if not brain.memory.is_empty():
					print("%6.1f 秒  !!! 记在心上的事写完日记还留着" % test_t)
					get_tree().quit(1)
				print("%6.1f 秒    聊天时带的长期记忆：%s" % [test_t, _long_memory("chat", "[…]\n主人说：还记得我们玩捉迷藏那次吗").replace("\n", "｜")])
				print("%6.1f 秒  [右键 哈基米的日记 → 今天的：念她自己写的那篇]" % test_t)
				_on_menu(31)
		117:
			if idle and not story_on and story_kind == "story" and not brain.busy:
				test_step = 118
				for k in 5:
					_log_day("主人说：「睡前第 %d 句」" % (k + 1))
				diary_log[_day_str(-1)] = diary_log[_day_str(0)]
				diary_by[_day_str(-1)] = "brain"
				diary_log.erase(_day_str(0))
				diary_by.erase(_day_str(0))
				today_day = _day_str(-1)
				_today_tick(0.0)
				journal_t = 0.0
				journal_try_at = -1e9
				print("%6.1f 秒  [过了零点：写完以后又多了 5 条] 该补写的 %s；今天 %s，流水账清了 %s" % [test_t, journal_due.map(func(j): return j[0]), today_day, day_log.is_empty()])
		118:
			if journal_due.is_empty() and not brain.journal_busy:
				print("%6.1f 秒    补完了（%s）：%s" % [test_t, diary_by.get(_day_str(-1), ""), diary_log.get(_day_str(-1), "")])
				_diary_open()
				var n0 := diary_log.size()
				var r0 := JSON.stringify(pool)
				var pt0 := pool_to
				var b0 := diary_by.duplicate()
				diary_log = {}
				diary_by = {}
				pool = []
				pool_to = 0
				_load_diary()
				_save_diary()
				print("%6.1f 秒    存了再读回来：%d 篇 → %d 篇，记忆池一样 %s（收到 %d），谁写的一样 %s；给主人翻的那份 %d 字节，.tmp 还在 %s" % [test_t, n0, diary_log.size(),
					JSON.stringify(pool) == r0 and pool_to == pt0, pool_to, b0.keys().all(func(k): return diary_by.get(k, "") == b0[k]), FileAccess.get_file_as_bytes(diary_txt).size(), FileAccess.file_exists(diary_file + ".tmp")])
				print("%6.1f 秒    给主人翻的那份开头：%s" % [test_t, FileAccess.get_file_as_string(diary_txt).left(330).replace("
", "｜")])
				for f in [diary_file, diary_txt]:
					DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
				test_journal = false
				test_hour = -1
				test_step = 130
		130:
			if idle and not brain.busy and not brain.journal_busy:
				test_step = 131
				diary_log[today_day] = "今天的日记（自查）"
				diary_by[today_day] = "brain"
				_log_day("主人说：「明天要去面试」")
				journal_n = day_log.size()
				brain.memory = []
				_on_menu(292)
				var said0 := bubble_label.text
				brain.memory = [{"t": Time.get_unix_time_from_system(), "s": "主人明天要去面试"}]
				_on_menu(292)
				var dtab: Dictionary = _panel_spec()["tabs"][5]
				var row := false
				for c in dtab["cards"]:
					for r in c["rows"]:
						row = row or String(r.get("t", "")) == "现在写日记"
				print("%6.1f 秒  [现在写日记] 写过了、没新事：%s；又记在心上一件再点：在写 %s；面板上有这行 %s" % [test_t, said0, brain.journal_busy, row])
				if not said0.contains("已经写好") or not brain.journal_busy or not row:
					print("%6.1f 秒  !!! 现在写日记没对上" % test_t)
					get_tree().quit(1)
		131:
			if not brain.journal_busy:
				print("%6.1f 秒    写回来了：%s；还记在心上的 %s" % [test_t, diary_log.get(today_day, ""), brain.memory.map(func(x): return x["s"])])
				if not brain.memory.is_empty() or String(diary_log.get(today_day, "")) == "今天的日记（自查）":
					print("%6.1f 秒  !!! 现在写日记：没写回来 / 记在心上的没收进去" % test_t)
					get_tree().quit(1)
				test_step = 119
		119:
			if idle and not brain.busy:
				test_step = 120
				mood = 60.0
				sulk_next = false
				hurt_at = -1e9
				_on_menu(8)
				_send_chat("讨厌你")
				print("%6.1f 秒  [上一句还没回来就插话] 大脑在忙 %s；接着说「我回来啦」" % [test_t, brain.busy])
				_chat_now("我回来啦")
		120:
			if state in ["talk", "react"] and not brain.busy and chat_wait == "":
				var has_old: bool = brain.history.any(func(x): return String(x["content"]).ends_with("主人说：讨厌你"))
				print("%6.1f 秒    说的是：%s；心情 %.0f（两句各 +4，没有那句的 -10）；要生闷气 %s；历史里有上一句 %s" % [test_t, bubble_label.text, mood, sulk_next, has_old])
				test_step = 121
		121:
			if idle and not brain.busy:
				test_step = 122
				var now := Time.get_ticks_msec() / 1000.0
				var keep: float = brain.idle_minutes
				_set_talk_mins(30)
				var set30: bool = is_equal_approx(brain.idle_minutes, 30.0)
				brain.last_call = now - 29.0 * 60.0
				var early: bool = brain.can_idle_talk()
				brain.last_call = now - 31.0 * 60.0
				var due: bool = brain.can_idle_talk()
				_set_talk_mins(0)
				var off: bool = brain.can_idle_talk()
				var row := false
				for tb in _panel_spec()["tabs"]:
					for c in tb.get("cards", []):
						for r in c.get("rows", []):
							row = row or String(r.get("t", "")) == "多久来找你说话"
				brain.idle_minutes = keep
				brain.last_call = now
				print("%6.1f 秒  [多久来找你说话] 设 30 分钟 %s；29 分钟没说过话就来 %s；31 分钟来 %s；设 0 还来 %s；面板上有这行 %s" % [test_t, set30, early, due, off, row])
				if not set30 or early or not due or off or not row:
					print("%6.1f 秒  !!! 多久来找你说话没对上" % test_t)
					get_tree().quit(1)
		122:
			if idle and not brain.busy:
				var is_idle := func(i: int) -> bool: return String(brain.history[i]["content"]).ends_with(BRAIN.IDLE_MARK)
				var chat0 := 0
				for i in range(0, brain.history.size(), 2):
					chat0 += 0 if is_idle.call(i) else 1
				for k in 9:
					brain.history.append({"role": "user", "content": "[第 %d 次]\n%s" % [k, BRAIN.IDLE_MARK]})
					brain.history.append({"role": "assistant", "content": "{}"})
				brain._trim_history()
				var chat1 := 0
				var idle1 := 0
				for i in range(0, brain.history.size(), 2):
					if is_idle.call(i):
						idle1 += 1
					else:
						chat1 += 1
				var pairs_ok := true
				for i in brain.history.size():
					pairs_ok = pairs_ok and String(brain.history[i]["role"]) == ("user" if i % 2 == 0 else "assistant")
				print("%6.1f 秒    又塞 9 轮自己找话说的：历史 %d 条，其中自己找话说 %d 轮（最多 %d）、最新一轮是第 8 次 %s；跟主人聊的 %d 轮 → %d 轮；一问一答没乱 %s" % [test_t, brain.history.size(), idle1, BRAIN.IDLE_KEEP,
					String(brain.history[-2]["content"]).begins_with("[第 8 次]"), chat0, chat1, pairs_ok])
				test_step = 123
		123:
			if idle and not brain.busy and not bubble.visible:
				test_step = 124
				test_look_t = test_t
				_on_menu(8)
				_send_chat("认真讲讲为什么天是蓝的")
				print("%6.1f 秒  [认真回答：话长就分页说]" % test_t)
		124:
			if (say_pages_n > 0 and say_pages.is_empty() and not bubble.visible) or test_t > test_look_t + 90.0:
				print("%6.1f 秒    用了 %.1f 秒：接着说了 %d 页，没说完的 %d 页，状态 %s" % [test_t, test_t - test_look_t, say_pages_n, say_pages.size(), state])
				var was: String = brain.use
				_on_menu(256)
				_fill_set_menu()
				var off_line := "[总开关 关] 有大脑 %s，菜单「%s」，勾着「关掉」%s，闲着找话说 %s" % [brain.has_key(), brain.label(), brain_menu.is_item_checked(brain_menu.get_item_index(256)), _idle_talk()]
				_on_menu(900 + BRAIN.ORDER.find(was))
				_fill_set_menu()
				print("%6.1f 秒  %s；[再点 %s] 有大脑 %s，菜单「%s」，勾着「关掉」%s" % [test_t, off_line, was, brain.has_key(), brain.label(), brain_menu.is_item_checked(brain_menu.get_item_index(256))])
				print("自查结束：历史 %d 条，最后状态 %s" % [brain.history.size(), state])
				get_tree().quit()


func _selftest_focus() -> void:
	var dt := test_t - test_focus_t
	if focus_on and state == "walk":
		print("%6.1f 秒  专心时她自己走开了" % test_t)
		get_tree().quit(1)
	if dt > 160.0:
		print("%6.1f 秒  「陪我专心」卡在第 %d 步：状态 %s，动画 %s" % [test_t, test_focus, state, sprite.animation])
		get_tree().quit(1)
	if focus_on and String(sprite.animation) == "read" and not bubble.visible:
		test_focus_read = true
	if focus_on and String(sprite.animation) in ["read", "memo", "tea", "think", "curious", "stretch"] and not bubble.visible:
		var fs: Dictionary = get_meta("focus_seen", {})
		fs[String(sprite.animation)] = true
		set_meta("focus_seen", fs)
	decide_in = 0.0 if test_focus <= 3 else 1e9
	match test_focus:
		1:
			if dt > 10.0 and state == "idle" and pending == "":
				test_focus = 2
				_poke()
				print("%6.1f 秒    [专心时戳她] 动画 %s，气泡：%s" % [test_t, sprite.animation, bubble_label.text])
		2:
			if focus_half:
				test_focus = 3
		3:
			if not focus_on:
				test_focus = 4
		4:
			if state == "react" and bubble.visible:
				test_focus = 5
				_fill_mood_item()
				print("%6.1f 秒    到点：动画 %s，气泡：%s；中间安静看过书 %s，做过的安静小事 %s；心情行「%s」" % [test_t, sprite.animation, bubble_label.text,
					test_focus_read, get_meta("focus_seen", {}).keys(), menu.get_item_text(menu.get_item_index(25))])
		5:
			if state == "idle" and pending == "":
				test_focus = 6
				_hide_bubble()
				break_until = clock + 2.0
				mouse_moved_at = clock
		6:
			if focus_box.visible:
				test_focus = 7
				_answer_focus("again")
				_fill_focus_menu()
				print("%6.1f 秒    又开了一轮 %s；菜单：%s，25 分钟那项收起来了 %s" % [test_t, focus_on, menu.get_item_text(menu.get_item_index(26)),
					focus_menu.get_item_index(27) < 0])
		7:
			if state == "idle" and pending == "":
				_on_menu(29)
				print("%6.1f 秒    [提前结束] 还开着 %s，气泡：%s" % [test_t, focus_on, bubble_label.text])
				test_focus = 0
				test_act_t = test_t + 0.5


func _selftest_patcold() -> void:
	decide_in = 1e9
	var n := int(life_stats.get("pat", 0))
	match test_pc:
		0, 3, 5, 7:
			if test_t > 2.0 and state == "idle" and pending == "" and settle_anim == "":
				var lv := 1 if test_pc < 5 else (2 if test_pc == 5 else 3)
				test_lock = true
				bond_lv = lv
				bond_pts = _bond_need(lv)
				test_pc_n = n
				test_pc_t = test_t
				print("%6.1f 秒  [Lv.%d，鼠标在头上来回蹭]（一共摸了 %d 次头）" % [test_t, lv, n])
				_test_rub(8)
				print("%6.1f 秒    → 状态 %s，动画 %s，pat_cold %d" % [test_t, state, sprite.animation, pat_cold])
				test_pc += 1
		1:
			if test_t > test_pc_t + 1.0:
				print("%6.1f 秒  [放完之前接着蹭] 状态 %s，动画 %s 第 %d 帧" % [test_t, state, sprite.animation, sprite.frame])
				_test_rub(8)
				print("%6.1f 秒    → 状态 %s，动画 %s，摸头次数 %d（应该还是 %d）" % [test_t, state, sprite.animation, int(life_stats.get("pat", 0)), test_pc_n + 1])
				test_pc = 2
		2, 4, 6:
			if state == "idle":
				print("%6.1f 秒  [回到站着] 动画 %s，这一回 %.2f 秒，摸头次数 %d → %d" % [test_t, sprite.animation, test_t - test_pc_t, test_pc_n, n])
				test_pc += 1
		8:
			if test_t > test_pc_t + 3.0:
				print("%6.1f 秒  [Lv.3 蹭了 3 秒] 状态 %s，动画 %s，摸头次数 %d → %d" % [test_t, state, sprite.animation, test_pc_n, n])
				test_lock = false
				get_tree().quit()


func _test_rub(n: int) -> void:
	var c := sprite.position + head_box.get_center() * s
	_pat_motion(c + Vector2(-60.0, 0.0) * s)
	for i in n:
		var a := -30.0 if i % 2 == 0 else 30.0
		var b := -a
		for k in 6:
			_pat_motion(c + Vector2(lerpf(a, b, (k + 1) / 6.0), 0.0) * s)


const CHAT_HINTS := [
	"打字，回车发送（Esc 取消）", "试试：十分钟后提醒我喝水", "试试：帮我记一下周五交报告", "试试：12月20号考试", "试试：午饭花了25"]
const TIPS := {
	"chat": ["", "主人知道吗？双击我一下，就能跟我说话哦～"],
	"dodge": ["主人让你躲到一边去了", "哈基米挡着主人的时候，鼠标中键点我一下，我马上躲到另一边去～"],
	"meal": ["帮主人想了吃什么", "不知道吃什么的时候，可以问哈基米哦～我帮主人想！"],
	"story": ["给主人讲完了一个故事", "睡不着的时候，可以让哈基米讲个故事哦～（右键「陪陪我」→ 讲个故事）"],
	"countdown": ["主人记了倒数日", "有重要的日子可以跟我说「12月20号考试」，哈基米帮主人倒数～"],
	"water": ["主人喝了一杯水", "喝了水可以跟我说「喝水了」，哈基米帮你数今天喝了几杯～"],
	"todo": ["主人让你在小本子上记了待办", "要做的事可以跟我说「帮我记一下：……」，哈基米帮你记在小本子上～"],
	"birthday": ["主人告诉你，主人的生日是", "主人的生日是几月几号呀？……跟我说「我的生日是几月几日」，哈基米就记住啦～"],
	"pat": ["被主人摸了头", "鼠标在我头上来回蹭一蹭……就是摸头哦。嘿嘿～"],
	"hold": ["主人按住你不放", "按住我不放的话……就、就是牵手哦。"],
	"tickle": ["被主人挠痒痒", "在我身上滚滚轮会好痒的！……不、不许试！"],
	"face": ["主人戳了戳你的脸", "主人可以戳戳我的脸……不过要轻轻的！"],
	"circle": ["主人拿鼠标绕着你的头画圈圈", "鼠标绕着我的头转圈圈的话……我会晕的哦～"],
	"throw": ["被主人甩出去了", "急着用屏幕的话，把我拎起来一甩就行～哈基米不会生气的！"],
	"bubble": ["主人点了你的气泡", "我说话的时候，点一下气泡就能直接回我哦～"],
	"file": ["主人把文件拖给了你", "把文件拖到我身上，我帮主人猜猜是什么～（只看名字哦）"],
	"rps": ["跟主人猜拳", "无聊的话，右键可以跟我猜拳哦！我可不会输～"],
	"follow": ["主人让你跟着他走", "右键勾上「跟着我走」，主人去哪儿我就跟到哪儿～"],
	"hide": ["跟主人玩捉迷藏", "右键「陪陪我」里点「捉迷藏」，我会躲到屏幕边外面偷看……主人要来找我哦！"],
	"focus": ["主人让你陪他专心", "主人要学习、要忙的时候，右键「专注与提醒」→「陪我专心」，我就在旁边安安静静陪着～"],
	"riddle": ["主人猜了你的谜语", "右键「陪陪我」里有猜谜语哦～我出的题可难了！"],
	"fortune": ["帮主人抽了今天的签", "右键「陪陪我」→「今日运势」，我帮主人抽一签～一天只能抽一次哦！"],
	"feed": ["主人喂了你", "右键有「投喂与送礼」……就、就是可以喂我吃东西的意思！"],
	"diary": ["主人想听你今天的小日记", "右键点「哈基米的日记」，我把今天的小日记念给主人听～"],
	"coax": ["主人让你哄哄", "主人想被夸、不开心、要加油的时候，右键「陪陪我」里点一下就好～哈基米随时都在！"],
}
const QUIZ_RECALL := {
	"drink": {"红茶": [["主人喜欢红茶对吧？哈基米泡了一壶，等会儿给你倒～", "happy", ""], ["下午茶时间～主人爱喝的红茶，哈基米记着呢！", "happy", "afternoon"]],
		"咖啡": [["主人今天喝了几杯咖啡了？……不许超过两杯哦。", "smug", ""], ["这么晚了不能再喝咖啡啦，会睡不着的！", "", "night"]],
		"白开水": [["主人说过爱喝白开水～今天喝够了吗？", "", ""], ["哈基米也学主人，每天喝好多白开水！", "happy", ""]]},
	"pet": {"猫猫": [["主人喜欢猫猫……那哈基米学一声：喵～……嘿嘿，像不像？", "shy", ""], ["要是窗外有只小猫就好了……主人最喜欢猫猫了吧？", "", ""]],
		"狗狗": [["主人喜欢狗狗……哈基米也会摇尾巴哦！……你看，已经在摇了。", "smug", ""], ["要是有只小狗陪主人散步就好了～", "happy", ""]],
		"都喜欢": [["猫猫狗狗主人都喜欢……那哈基米呢？哈基米排第几？", "shy", ""]]},
	"owl": {"早起": [["主人说过习惯早起～今天也好早，好厉害！", "happy", "morning"], ["早起的主人……今晚也要早点睡哦，不然明天起不来～", "", "night"]],
		"熬夜": [["主人说过经常熬夜……今天不许哦！哈基米盯着呢。", "smug", "night"], ["昨晚是不是又熬夜了？……哈基米可是记着的。", "", "morning"]],
		"看心情": [["今天的心情……适合早点睡哦～", "wink", "night"]]},
	"season": {"夏天": [["夏天到啦～主人最喜欢的季节！冰淇淋走起～", "excited", "summer"], ["主人喜欢夏天……还要等好久呢，哈基米陪你一起等～", "", "notsummer"]],
		"冬天": [["冬天到啦～主人最喜欢的季节！……但还是要穿暖和哦。", "happy", "winter"], ["主人喜欢冬天……到时候哈基米给你织条围巾！", "shy", "notwinter"]],
		"春秋": [["这个季节主人最喜欢了吧？不冷不热刚刚好～", "happy", "springfall"], ["主人喜欢春天和秋天……到时候一起出去走走吧～", "", "notspringfall"]]},
	"taste": {"甜的": [["主人喜欢吃甜的……哈基米在偷偷练小蛋糕！", "shy", ""], ["甜的吃多了要刷牙哦～哈基米记得主人爱吃甜！", "smug", ""]],
		"咸的": [["哈基米在偷偷学咸点心……主人等着尝尝！", "happy", ""]],
		"辣的": [["主人能吃辣……哈基米偷偷试了一口辣条，哭了好久……", "sad", ""]]},
	"trip": {"海边": [["主人说放假想去海边……哈基米也想看看大海～", "happy", ""], ["好想跟主人一起在海边捡贝壳……", "shy", "weekend"]],
		"山里": [["放假去山里的话，哈基米帮主人背水壶！说好了哦～", "happy", ""]],
		"在家": [["放假在家也很好～哈基米陪主人宅着！", "happy", "weekend"], ["主人喜欢宅在家……那哈基米就是主人家里的一份子啦！", "shy", ""]]},
	"color": {"蓝色": [["主人喜欢蓝色……今天的天也是蓝蓝的吗？", "happy", ""], ["哈基米的头发就是蓝蓝的哦～主人是在夸我吗？", "shy", ""]],
		"粉色": [["主人喜欢粉色……哈基米偷偷准备了一个粉色发卡！", "shy", ""]],
		"橘色": [["主人喜欢橘色……像傍晚的太阳，暖暖的。哈基米也喜欢。", "happy", ""]],
		"黑白": [["主人喜欢黑白……像奶牛猫！哈基米好像没有黑白的地方呢。", "curious", ""]]},
	"music": {"流行歌": [["主人最近在听什么歌呀？教哈基米唱嘛～", "", ""]],
		"动漫歌": [["哈基米偷偷学了一首动漫歌！……♪……燃起来了吗？", "excited", ""]],
		"安静的曲子": [["放首安静的曲子吧～哈基米陪主人慢慢听。", "", ""]],
		"不怎么听": [["主人不怎么听歌……那哈基米哼给你听～♪", "happy", ""]]},
	"weekend": {"睡懒觉": [["周末到啦……主人又要睡懒觉了吧？嘿嘿。", "wink", "weekend"]],
		"打游戏": [["周末要打游戏吗？哈基米在旁边给主人加油！", "excited", "weekend"]],
		"出门玩": [["周末出门玩的话，回来要跟哈基米讲讲哦～", "happy", "weekend"]],
		"还要上班": [["这周末……主人还要上班吗？辛苦啦，哈基米陪你。", "sad", "weekend"]]},
	"rain": {"喜欢": [["主人喜欢下雨天……下雨的时候一起听雨吧～", "happy", ""]],
		"不喜欢": [["主人不喜欢下雨……要是下雨了，哈基米给你撑伞！", "", ""]]},
}

const QUIZ := {
	"drink": ["主人～今天想喝点什么？", "curious", [["红茶", "红茶！那哈基米也陪主人喝一杯～", "tea", "主人喜欢喝红茶"],
		["咖啡", "咖啡呀……那主人别喝太多，晚上会睡不着的哦。", "nod", "主人喜欢喝咖啡"], ["白开水", "白开水最健康了！主人好乖～", "thumbsup", "主人平时爱喝白开水"]], false],
	"pet": ["主人喜欢猫猫还是狗狗？", "curious", [["猫猫", "猫猫！软乎乎的～我也喜欢！", "happy", "主人喜欢猫"],
		["狗狗", "狗狗！会摇尾巴的那种～好可爱！", "excited", "主人喜欢狗"], ["都喜欢", "嘿嘿，我也是～那……最喜欢的是哈基米吧？", "shy", ""]], false],
	"owl": ["主人是早起的人，还是熬夜的人？", "curious", [["早起", "好厉害！那我也要早点起来陪主人～", "thumbsup", "主人习惯早起"],
		["熬夜", "唔……熬夜伤身体哦，我会催主人睡觉的！", "pout", "主人经常熬夜"], ["看心情", "嘿嘿，那今天要早点睡哦～", "wink", ""]], false],
	"season": ["主人喜欢夏天还是冬天？", "think", [["夏天", "夏天！可以吃冰淇淋、冰西瓜～", "happy", "主人喜欢夏天"],
		["冬天", "冬天！缩在被窝里最舒服了～", "happy", "主人喜欢冬天"], ["春秋", "春天和秋天最舒服了～主人好会选！", "nod", "主人喜欢春天和秋天"]], false],
	"taste": ["主人平时喜欢吃甜的，还是咸的？", "curious", [["甜的", "甜的！我也是～下次有好吃的点心，分主人一半！", "excited", "主人喜欢吃甜的"],
		["咸的", "咸的……那哈基米也去尝尝咸的点心！", "idea", "主人喜欢吃咸的"], ["辣的", "辣、辣的？！主人好厉害……我吃一口就哭了……", "surprise", "主人能吃辣"]], false],
	"trip": ["要是放假了，主人想去哪儿玩？", "think", [["海边", "海边！我、我也想去……要带上我哦！", "excited", "主人放假想去海边"],
		["山里", "山里空气好～我帮主人背水壶！", "happy", "主人放假想去山里"], ["在家", "在家也很好呀～那我陪主人宅着！", "love", "主人放假喜欢宅在家"]], false],
	"week_ask": ["主人～这周快结束啦，要听听哈基米的一周小结吗？", "memo", [["好呀", "", "week", ""], ["下次吧", "好～那下周也请多多关照！", "nod", ""]], true],
	"feel_ask": ["主人今天心情怎么样呀？", "curious", [["超好！", "太好了！主人开心，哈基米也开心～", "excited", ""],
		["还行", "还行就好～有什么事随时跟哈基米说哦！", "nod", ""], ["不太好", "", "feel_bad", ""]], true],
	"letter_end": ["……写、写得不好，主人不许笑哦！", "shy", [["好感动！", "嘿嘿……那哈基米以后还给主人写！", "love", ""],
		["收到啦", "嗯！主人要好好收着哦～", "happy", ""]], true],
	"truth_ask": ["主人～哈基米可以问你一个问题吗？", "curious", [["问吧", "", "truth", ""],
		["下次吧", "好～那下次再问！", "nod", ""]], true],
	"chain_ask": ["主人～要不要跟哈基米玩成语接龙？哈基米最近背了好多成语！", "curious", [["好呀", "", "chain", ""],
		["下次吧", "好～那哈基米再偷偷多背几个！", "wink", ""]], true],
	"overtime": ["主人……过了下班时间一个小时了，还在加班吗？", "please", [["在加班…", "呜……那哈基米陪主人一起加油！忙完记得吃饭哦～", "thumbsup", ""],
		["马上就走！", "嗯！路上小心～哈基米在这儿等你明天来！", "wave", ""]], true],
	"miss_back": ["……主人终于来了……哈基米一直在等你。", "cry", [["对不起～", "……嗯！原谅主人了！以后要常来哦～", "love", ""],
		["我回来了！", "欢迎回来！！……嘿嘿，哈基米等你好久啦！", "excited", ""]], true],
	"sick_again": ["主人昨天不舒服……今天好点了吗？", "curious", [["好多了", "太好了！……哈基米昨天一直在担心呢。", "love", ""], ["还没好", "", "sick_more", ""]], true],
	"good_ask": ["主人～今天过得怎么样？跟哈基米说说今天的一件好事吧！", "curious", [["我说说", "", "good", ""],
		["下次吧", "好～那哈基米先记一件：今天主人陪了哈基米！嘿嘿。", "wink", ""]], true],
	"bed_ask": ["主人这几天都熬到好晚……今晚早点睡好不好？", "please", [["好，今晚早睡", "约好了哦！今晚到点了哈基米会提醒你的～", "love", ""],
		["再说吧", "哼……那今晚哈基米要一直盯着主人！", "pout", ""]], true],
	"feel_again": ["主人昨天心情不太好……今天好点了吗？", "curious", [["好多了", "太好了！……哈基米昨天一直在担心呢。", "love", ""], ["还是不太好", "", "feel_bad", ""]], true],
	"color": ["主人最喜欢什么颜色？", "curious", [["蓝色", "蓝色！像天空一样，好清爽～", "happy", "主人喜欢蓝色"],
		["粉色", "粉色！软软的好可爱～……主人意外地少女心呢？", "wink", "主人喜欢粉色"], ["橘色", "橘色！像傍晚的太阳，暖暖的～", "love", "主人喜欢橘色"],
		["黑白", "黑白……像奶牛猫！主人好有品味～", "smug", "主人喜欢黑白色"]], false],
	"music": ["主人平时听什么歌呀？", "think", [["流行歌", "流行歌！哈基米也会哼几句～♪", "hum", "主人平时听流行歌"],
		["动漫歌", "动漫歌！燃燃的那种最棒了！", "excited", "主人喜欢听动漫歌"], ["安静的曲子", "安静的曲子……最适合陪主人看书了～", "read", "主人喜欢听安静的曲子"],
		["不怎么听", "那哈基米唱给主人听！……要认真听哦～", "hum", ""]], false],
	"weekend": ["主人周末一般都做什么呀？", "curious", [["睡懒觉", "睡懒觉！……那哈基米周末就不吵主人啦，嘿嘿～", "wink", "主人周末喜欢睡懒觉"],
		["打游戏", "打游戏！哈基米在旁边给主人加油！", "thumbsup", "主人周末喜欢打游戏"], ["出门玩", "出门玩！回来要跟哈基米讲讲哦～", "wave", "主人周末喜欢出门玩"],
		["还要上班", "呜……主人辛苦了……哈基米给你泡杯茶！", "tea", "主人周末经常还要上班"]], false],
	"rain": ["主人喜欢下雨天吗？", "think", [["喜欢", "我也是！听着雨声看书最舒服了～", "read", "主人喜欢下雨天"],
		["不喜欢", "嗯……湿漉漉的，出门不方便呢。那哈基米在家等主人！", "nod", "主人不喜欢下雨天"]], false],
	"call": ["对了……我该怎么称呼你呢？", "curious", [["就叫「你」就好", "好，那就还是这样叫你。", "nod", ""],
		["我告诉你", "", "callme", ""]], false],
	"play": ["主人～陪我玩一会儿嘛？", "please", [["猜拳", "好耶！剪刀石头——主人出什么？", "rps", ""],
		["捉迷藏", "好～那我藏起来啦！主人数到十再来找我！", "hide", ""], ["猜谜语", "好呀～那我出个谜语，主人听好了！", "riddle", ""],
		["听你唱歌", "那我唱给主人听～♪", "hum", ""],
		["下次吧", "好吧……那主人忙完了要陪我哦～", "nod", ""]], true],
	"luck": ["主人～要不要抽个签，看看今天的运势？", "curious", [["抽一签", "好～让我看看主人今天的运势……", "fortune", ""],
		["待会儿", "好～主人想抽的时候叫我！", "nod", ""]], true],
	"hungry": ["主人……哈基米有点饿了，可以给我一点点心吗？", "please", [["给你蛋糕", "", "snack0", ""], ["给你曲奇", "", "snack1", ""],
		["等一下哦", "呜……那我再忍一忍……", "nod", ""]], true],
	"water_ask": ["主人今天喝水了吗？……要不要喝一杯？", "tea", [["喝了一杯！", "", "water", ""], ["等会儿喝", "嗯！一定要喝哦～", "nod", ""]], true],
	"meal_ask": ["到饭点啦～主人想好吃什么了吗？", "curious", [["帮我想想", "交给哈基米吧！让我想想……", "meal", ""], ["已经吃过啦", "好～那哈基米就放心啦！", "happy", ""]], true],
	"diary_ask": ["主人～今天快结束啦，要听听哈基米今天的日记吗？", "memo", [["好呀", "", "diary", ""], ["下次吧", "好～那我偷偷写下来～", "wink", ""]], true],
	"story_ask": ["主人～睡前要不要听哈基米讲个故事？", "curious", [["好呀", "嘿嘿，那主人听好了哦～", "story", ""], ["下次吧", "好～那主人早点睡哦～", "nod", ""]], true],
	"tired": ["主人今天累不累呀？", "curious", [["还好", "那就好～有什么事随时叫我哦！", "nod", ""],
		["好累", "辛苦啦……来，喝杯茶歇一歇。", "tea", ""], ["超开心", "诶嘿嘿，主人开心我也开心！", "happy", ""]], true],
	"ribbon": ["主人觉得……哈基米头上这颗星星发饰好看吗？", "shy", [["好看", "诶、诶嘿嘿……被夸了……", "shy", ""],
		["还行", "还、还行……？哼，明天换个更好看的！", "pout", ""], ["超可爱", "超、超可爱……！主人才是……", "shy", ""]], true],
}
const QUIZ_SHY := {
	"drink": ["……今天想喝点什么？", ["红茶吗。……我也喜欢。", "咖啡……请别喝太多，晚上会睡不着。", "白开水最健康。……好习惯。"]],
	"pet": ["你喜欢猫，还是狗？", ["猫……软乎乎的。我也喜欢。", "狗……会摇尾巴的那种。……我、我的不算。", "都喜欢吗。……我也是。"]],
	"owl": ["你是早起的人，还是熬夜的人？", ["很厉害。……那我也早点起。", "熬夜伤身体。……到点我会提醒你。", "那今天请早点睡。"]],
	"season": ["你喜欢夏天还是冬天？", ["夏天……可以吃冰的！猫有点怕热就是了。", "冬天……缩在被窝里很舒服。", "春秋最舒服。……很会选。"]],
	"taste": ["你平时喜欢吃甜的，还是咸的？", ["甜的。……我也是。", "咸的……我记下了。", "辣、辣的……很厉害。我吃一口就不行了。"]],
	"trip": ["放假的话，你想去哪儿？", ["海边……我也想看看。", "山里空气好。……可以爬树！", "在家也很好。……我也在。"]],
	"week_ask": ["这周快结束了。要听一下这一周的小结吗？", ["", "好。那下周也请多关照。"]],
	"feel_ask": ["今天心情怎么样？", ["那就好。……我也安心了。", "还行就好。有事随时说。", ""]],
	"letter_end": ["……写得不好。请不要笑。", ["……那、那以后还写。", "嗯。请收好。"]],
	"truth_ask": ["……可以问你一个问题吗？", ["", "好。那下次再问。"]],
	"chain_ask": ["要玩成语接龙吗？……我最近背了不少。", ["", "好。……那我再多背几个。"]],
	"overtime": ["……过了下班时间一个小时了。还在加班吗？", ["……那我陪着。忙完请记得吃饭。", "嗯。路上小心。明天见。"]],
	"miss_back": ["……你来了。我还以为你不来了。", ["……嗯。没关系。以后请常来。", "欢迎回来。……我等了很久。"]],
	"sick_again": ["昨天你不舒服……今天好点了吗？", ["那就好。……我昨天有点担心。", ""]],
	"good_ask": ["今天过得怎么样？……说一件今天的好事吧。", ["", "好。那我先记一件：今天你来了。"]],
	"bed_ask": ["这几天你都熬到很晚……今晚早点睡，可以吗？", ["说好了。到点我会提醒你。", "……那今晚我会一直看着。"]],
	"feel_again": ["昨天你心情不太好……今天好点了吗？", ["那就好。……我昨天有点担心。", ""]],
	"color": ["你最喜欢什么颜色？", ["蓝色……像天空，很清爽。", "粉色……意外地可爱。", "橘色……像傍晚的太阳，很暖。", "黑白……和我的头发、袜子一样。很有品味。"]],
	"music": ["你平时听什么歌？", ["流行歌……我也会哼几句。♪", "动漫歌……很燃的那种吧。", "安静的曲子……适合看书的时候听。", "那……我哼给你听。请别笑。"]],
	"weekend": ["你周末一般做什么？", ["睡懒觉……那周末我不吵你。", "打游戏……我在旁边看着。", "出门玩……回来可以讲给我听。", "……辛苦了。请注意休息。"]],
	"rain": ["你喜欢下雨天吗？", ["我也是。听着雨声看书很舒服。", "嗯……湿漉漉的，尾巴毛会塌掉。"]],
	"play": ["……可以陪我玩一会儿吗？", ["好。剪刀石头——请出。", "好。那我藏起来了。请数到十再来找。", "好。我出一个谜语，请听好。", "那……我哼一段。♪", "好吧……那等你忙完。"]],
	"luck": ["要抽个签，看看今天的运势吗？", ["好。让我看看今天的签……", "好。想抽的时候叫我。"]],
	"hungry": ["……我有点饿了。可以给我一点点心吗？", ["", "", "……那我再忍一忍。"]],
	"water_ask": ["今天喝水了吗？……要不要喝一杯。", ["", "嗯。请一定要喝。"]],
	"meal_ask": ["到饭点了。想好吃什么了吗？", ["交给我。让我想想……", "好。那我就放心了。"]],
	"diary_ask": ["今天快结束了。要听我今天的日记吗？", ["", "好。……那我自己收着。"]],
	"story_ask": ["睡前要听个故事吗？", ["好。请听。", "好。那请早点睡。"]],
	"tired": ["今天累不累？", ["那就好。有事随时叫我。", "辛苦了……歇一会儿吧。", "那就好。……你开心的话，我也安心。"]],
	"ribbon": ["……我头上这颗星星，好看吗？", ["……！被、被夸了……谢谢。", "还行……？……明天我重新系一下。", "超、超可爱……！突然这么说犯规喵……"]],
}


func _quiz(qid: String) -> Array:
	var q: Array = QUIZ[qid]
	if _lv_now() >= COOL_LV or not QUIZ_SHY.has(qid):
		return q
	var sh: Array = QUIZ_SHY[qid]
	q = q.duplicate(true)
	q[0] = sh[0]
	for i in mini((q[2] as Array).size(), (sh[1] as Array).size()):
		if String(sh[1][i]) != "" and String(q[2][i][1]) != "":
			q[2][i][1] = sh[1][i]
	return q


const OFFLINE := [
	["过来|来这|到这|来我这", ["来啦来啦～", "嗯！马上过去～", "好～这就来！"], "come"],
	["猜拳|剪刀石头布|石头剪刀布", ["好呀！剪刀石头——主人出什么？", "来！这次我不会输的！"], "rps"],
	["跟着我|跟我来|跟我走", ["好～主人去哪儿我就跟到哪儿！", "嗯！跟紧主人！"], "follow"],
	["捉迷藏|躲猫猫", ["好呀！那我藏起来啦～主人数到十再来找我！", "嘿嘿，我可是很会藏的～"], "hide"],
	["专心|番茄钟|写作业|陪我学|要学习了|开始学习|开始工作|要工作了", ["好！那我陪主人专心 25 分钟～我在旁边看书，不吵你。", "嗯！一起加油！我会安安静静的～"], "focus"],
	["猜谜|谜语|脑筋急转弯", ["好呀！听好了～", "嘿嘿，我可是谜语大王！"], "riddle"],
	["运势|抽签|抽个签|占卜", ["好～我来帮主人抽一签！", "嗯！让我看看主人今天的运气～"], "fortune"],
	["吃什么|吃啥|不知道吃", ["交给哈基米吧！让我想想……", "嗯……让我想想主人这顿吃什么……"], "meal"],
	["深呼吸|陪我放松|放松一下", ["好～跟着哈基米一起深呼吸吧……", "嗯！我们一起慢慢呼吸～"], "relax"],
	["猜数字|猜数", ["好呀！我想好了……", "嘿嘿，这次可不好猜哦～"], "guess"],
	["讲个?故事|睡前故事|听故事|讲故事", ["好呀～那哈基米给主人讲个故事……", "嗯！听好了哦～"], "story"],
	["逛逛|走走", ["好～我去那边转转！", "嗯！出发～"], "stroll"],
	["晚安|去睡|睡吧|睡觉", ["嗯……晚安，主人～明天见。", "那我也眯一会儿……主人也早点睡哦。", "晚安～哈基米会守着主人的梦哦。", "嗯……主人今天辛苦了，好好睡一觉吧～", "晚安！明天也要第一个跟哈基米打招呼哦～", "盖好被子哦……晚安，主人。"], "sleep"],
	["早安|早上好|早呀", ["早上好～主人！今天也一起加油吧！", "早安～睡得好吗？", "早～哈基米已经醒了好久啦！", "早上好！今天的主人也精神满满呢～", "早安～记得吃早饭哦！", "嘿嘿，一早就见到主人，今天一定是好日子！"], "wave"],
	["喜欢你|爱你|最喜欢", ["……我也是。喜欢你。", "（耳朵红了）……听到了。我也……喜欢你。", "这句话……我记在本子上了。", "……嗯。我也一样。别让我说第二遍。", "你这么说……我会当真的。"], "love"],
	["可爱|好看|漂亮", ["诶、诶？被夸了……嘿嘿……", "主、主人才是……", "嘿嘿……主人眼光真好～", "再、再夸一次也可以哦……", "（捂脸）……不许一直这么说啦……"], "shy"],
	["谢谢|多谢|辛苦了", ["不客气～小事小事！", "能帮上主人就好～", "嘿嘿，被主人谢谢了～", "小事一桩！有事随时叫哈基米～", "主人才是，每天都辛苦啦～"], "bow"],
	["好累|累了|累死|困了|好困", ["辛苦啦～来，喝杯茶歇一歇吧。", "主人休息一下吧，我给你泡茶～", "累了就靠一会儿吧，哈基米守着～", "今天辛苦啦……先歇五分钟，好不好？", "主人好努力……尾巴借你抱一会儿～"], "tea"],
	["表演|演个|演一个|演一段|节目|才艺|小剧场", ["好呀！哈基米给主人演一段～", "嘿嘿，主人看好了哦！"], "skit"],
	["考过了|通过了|上岸|拿到offer|中奖|涨工资|升职", ["哇——！主人好厉害！哈基米也要跟着蹦一下！", "好耶好耶！恭喜主人！"], "jump"],
	["好棒|厉害|满分|成功|做到了|搞定", ["好棒！主人最厉害了！", "做得好～给你点个赞！"], "thumbsup"],
	["对不起|抱歉|不好意思", ["没关系啦～我才不会生主人的气呢。", "嗯……那、那原谅你啦～", "好啦好啦，哈基米已经不在意啦～", "主人道歉的样子……有点可爱。嘿嘿。"], "nod", "shy"],
	["笨蛋|讨厌你|讨厌哈基米|哈基米讨厌|你好笨|你真笨|你这个笨|傻瓜|笨死|蠢死", ["哼！主人才是笨蛋！", "呜……人家才不笨……", "哼！哈基米才不跟主人计较！", "笨、笨蛋说谁呢！", "呜……哈基米会努力变聪明的……"], "pout"],
	["唱歌|唱首歌|哼歌|哼首歌", ["那我唱给主人听～♪", "啦啦啦～♪"], "hum"],
	["拍照|比耶|耶", ["耶～要拍好看一点哦！", "比个耶～"], "peace"],
	["饿了|好饿|肚子饿", ["饿了就要吃饭！交给哈基米想想吃什么～", "饿肚子可不行！让我想想……"], "meal"],
	["我出门|我走了|先走了|出门了|拜拜|再见|我去上班|我去上课|我去上学", ["路上小心～早点回来哦！", "嗯！哈基米在这儿等主人回来～", "出门记得带钥匙哦～", "去吧去吧～哈基米看家！", "早去早回～哈基米会想主人的！"], "wave"],
	["我回来了|回来啦|我到家了|到家了", ["欢迎回来，主人！今天辛苦啦～", "主人回来啦！哈基米等好久了～", "回来啦～要先喝口茶吗？", "嘿嘿，主人回来，哈基米的一天才算开始～", "欢迎回家！今天外面怎么样？"], "bow"],
	["在吗|在不在|你在哪", ["在的在的～有什么事？", "我一直都在哦～", "在呢在呢～", "嗯？主人找哈基米？", "哈基米一直在这儿哦～主人叫我？"], "curious"],
	["想你了|好想你|想我了吗|想不想我", ["……我也有点想你。只是有点。", "我一直在这儿。……在等你。", "……想了。满意了吗。", "那就多待一会儿。", "（尾巴摇了起来）……被你想着，不坏。"], "shy"],
	["你是谁|你叫什么|你的名字|自我介绍", ["我是哈基米～住在主人桌面上的哈基米！请多多关照！", "哈基米哦！就是哈基米，独一无二的那个～"], "bow"],
	["(?<!不)开心|(?<!不)高兴|太好了", ["主人开心，哈基米也开心！", "嘿嘿，发生什么好事了吗？", "嘿嘿，主人笑起来最好看了～", "把开心分哈基米一半吧～"], "happy", "happy"],
	["好热|热死|太热", ["好热……哈基米给主人倒杯冰水吧～", "热的话要多喝水哦！"], "tea"],
	["好冷|冷死|太冷", ["好冷……主人要多穿点哦！来，喝杯热茶～", "冷的话就裹紧小被子！"], "tea"],
	["生病|感冒|发烧|头疼|头痛|不舒服|肚子疼", ["诶！？主人不舒服吗……要多喝热水、早点休息哦。", "呜……主人要快点好起来，哈基米会担心的。"], "tea"],
	["晚上好|中午好|午安|下午好", ["主人好～这个点也辛苦啦！", "嘿嘿，主人好～要不要歇一会儿？", "哈基米在呢～主人好！"], "wave"],
	["下班了|下班啦|放学了|放学啦|收工", ["辛苦啦！今天也好好努力了呢～", "下班啦～快歇歇！哈基米给你泡杯茶～", "好耶～终于可以休息啦！"], "excited"],
	["睡不着|失眠", ["睡不着的话……哈基米给主人讲个故事吧？", "那哈基米陪主人数羊……一只羊，两只羊……", "闭上眼睛，深呼吸……哈基米在旁边陪着～"], "tea"],
	["摸摸头|摸头|抱抱|要抱", ["诶、诶嘿嘿……那、那就摸一下下……", "（凑过来）……嗯。", "抱、抱抱……隔着屏幕也算哦！"], "shy"],
	["你好|嗨|哈喽|[Hh]ello|^[Hh]i([^a-zA-Z]|$)", ["你好呀～主人！", "嗨～我在这儿呢！", "主人好～今天也请多关照！", "哈喽～哈基米在这儿！", "嘿嘿，主人跟哈基米打招呼啦～"], "wave"],
	["哈哈|笑死|hhh|233", ["嘿嘿，主人笑了～", "什么事这么好笑？也告诉哈基米嘛～", "主人笑起来，哈基米也想笑～"], "laugh"],
	["无聊|好闲", ["那……陪我玩猜拳吧？右键就有哦～", "我给主人哼首歌吧～♪", "要不要听哈基米讲个故事？", "无聊的话……来猜个谜语吧！", "那哈基米给主人演个小剧场？右键「陪陪我」里就有～"], "curious"],
]
const OFFLINE_SHY := {
	"过来": [["好。这就过去。", "嗯。请稍等。", "……来了。"]],
	"猜拳": [["可以。……我不会放水的。", "猜拳吗。请出吧。"]],
	"跟着我": [["好。我跟着。", "嗯……我会跟上的。"]],
	"捉迷藏": [["可以。……请数到十再来找。", "捉迷藏……我会认真藏的。"]],
	"专心": [["好。我陪你专心 25 分钟。我在旁边看书，不出声。", "嗯。请开始吧，我会保持安静。"]],
	"猜谜": [["可以。请听好。", "谜语吗……我准备了一些。"]],
	"运势": [["好。我帮你抽一签。", "嗯……让我看看今天的签。"]],
	"吃什么": [["……让我想想。", "这件事交给我。请稍等。"]],
	"深呼吸": [["好。请跟着我慢慢呼吸。", "嗯……一起，慢慢来。"]],
	"猜数字": [["可以。我想好了一个数。", "……想好了。请猜。"]],
	"讲个?故事": [["好。……我讲得不太好，请见谅。", "嗯。请听。"]],
	"逛逛": [["好。我去那边看看。", "嗯……我走一圈就回来。"]],
	"晚安": [["晚安。明天见。", "嗯……请早点休息。", "晚安。……盖好被子。", "今天辛苦了。晚安。"]],
	"早安": [["早上好。今天也请多指教。", "早安。睡得好吗？", "早。……我已经醒了。", "早安。记得吃早饭。"]],
	"喜欢你": [["……！突、突然说这个……", "这、这种话……请不要随便说。", "……我、我先记下了。", "（尾巴尖晃了一下）……听到了。"], "shy"],
	"可爱": [["……！请、请不要突然这么说。", "被夸了……谢谢。", "（移开视线）……嗯。", "……尾巴不是因为高兴才动的。"]],
	"谢谢": [["不客气。", "能帮上忙就好。", "这是应该的。", "……嗯。你也辛苦了。"]],
	"好累": [["辛苦了。请歇一会儿。", "累了就休息五分钟吧。", "……要喝点热的吗。", "很努力了。先停一下也没关系。"]],
	"表演": [["……表演吗。好，请看。", "我试试。……请别笑。"]],
	"考过了": [["……！恭喜。", "太好了。……真的，恭喜你。"]],
	"好棒": [["做得好。", "很厉害。……我是认真的。"]],
	"对不起": [["没关系。", "……我没有生气。", "不用道歉。", "嗯。这件事就到这里。"]],
	"笨蛋": [["……失礼。", "我、我不笨。", "哼……不跟你计较。", "……这句我记下了。"]],
	"唱歌": [["……只哼一小段。♪", "唱歌吗……请别期待太高。♪"]],
	"拍照": [["拍照吗……这样可以吗。", "……耶。"]],
	"饿了": [["饿了就该吃饭。……我帮你想想吃什么。", "不能饿着。请稍等，我想一下。"]],
	"我出门": [["路上小心。", "嗯。我在这儿看着。", "请带好钥匙。", "早去早回。"]],
	"我回来了": [["欢迎回来。今天辛苦了。", "回来了。……外面怎么样？", "欢迎回来。……我一直在这儿。"]],
	"在吗": [["在。有什么事吗？", "我在。", "嗯？……在的。", "一直在。请说。"]],
	"想你了": [["……！这、这样啊。", "我、我一直在这儿……没有走开。", "……听到了。（尾巴动了一下）"]],
	"你是谁": [["我是哈基米～住在你桌面上的猫！请多关照喵。", "我是哈基米！网上都管小猫咪叫这个，好听吧？嘿嘿。"]],
	"(?<!不)开心": [["那就好。", "发生什么好事了吗？", "……你开心的话，我也安心。"]],
	"好热": [["很热……请多喝水。", "热的话……我把尾巴借你扇扇风？……只是提议。"]],
	"好冷": [["很冷……请多穿一点。", "冷的话，喝点热的吧。"]],
	"生病": [["不舒服吗……请多喝热水，早点休息。", "……请快点好起来。我会在意的。"]],
	"晚上好": [["你好。这个时间也辛苦了。", "嗯。你好……要歇一会儿吗？", "我在。你好。"]],
	"下班了": [["辛苦了。今天也很努力。", "下班了……请好好休息。", "收工了。……做得好。"]],
	"睡不着": [["睡不着吗……要听个故事吗？", "闭上眼睛，慢慢呼吸……我在旁边。", "那我陪你数羊。……一只，两只……"]],
	"摸摸头": [["诶……摸、摸头吗……就一下。", "（稍微低下头）……请。", "抱、抱抱……这个还不行。"]],
	"你好": [["你好。", "你好。我在这儿。", "你好。今天也请多关照。", "嗯。你好。"]],
	"哈哈": [["……什么事这么好笑？", "笑了。……那就好。", "（嘴角动了一下）"]],
	"无聊": [["那……要猜拳吗？右键里有。", "我可以哼一段歌。", "要听故事吗？", "无聊的话……猜个谜语？"]],
}
const POKE_ZONES := {
	"knot": [Rect2(210, 122, 32, 72), "curious", "主人碰了碰你头上的星星发饰和吊坠"],
	"top": [Rect2(120, 68, 125, 64), "shy", "主人摸了摸你的猫耳朵（耳朵很敏感，一碰就抖）"],
	"face": [Rect2(152, 145, 58, 55), "shy", "主人戳了戳你的脸"],
	"feet": [Rect2(125, 680, 120, 66), "laugh", "主人戳了戳你的脚"],
	"tail": [Rect2(85, 470, 60, 185), "tail_jolt", "主人摸了一下你的尾巴（猫的尾巴很敏感，也最藏不住心情）"]}
const ZONE_NAME := {"knot": "星星发饰", "face": "脸", "top": "猫耳朵", "feet": "脚", "tail": "尾巴", "": "身上"}
const ZONE_ALT := {"face": "surprise", "top": "giggle", "knot": "happy", "tail": "pout"}
const THROW_MIN := 1300.0
const THROW_DIZZY := 2600.0
const THROWN_ACTS := ["happy", "laugh", "nya"]
const THROWN_HARD_ACTS := ["excited", "hop", "peace"]
const THROWN_HARD_NOTE := "被主人使劲甩出去，稳稳落地了"
const SCARE_SPEED := 900.0
const CALM_SPEED := 350.0
const CALM_AFTER := 1.2
const LIFT_HURRY := 0.25
const LIFT_ANIMS := ["grab", "carry", "drag", "carry_up", "drag_down"]
const THROW_MAX := 3200.0
const STATS := {
	"pat": "被主人摸了头", "tickle": "被主人挠痒痒", "hold": "主人按住你不放", "hide": "跟主人玩捉迷藏，你去躲起来",
	"found": "跟主人玩捉迷藏，被主人找到了", "rps": "跟主人猜拳", "gift": "主人把文件拖给了你", "throw": "被主人甩出去了",
	"angry": "被主人连着戳，生气了", "focus": "陪主人专心完了", "choice": "主人回答了你的问题", "poke": "主人戳了戳你的",
	"feed": "主人喂了你", "riddle": "主人猜了你的谜语", "guess": "跟主人玩猜数字，主人猜中了", "pat_sleep": "被主人摸头摸得睡着了", "coax": "主人让你哄哄",
	"todo": "主人做完了小本子上的待办", "water": "主人喝了一杯水", "story": "给主人讲完了一个故事", "present": "主人送了你"}
const STAT_WORDS := {"pat": "被摸头 %d 次", "chat": "跟主人聊了 %d 句", "hide": "玩了 %d 次捉迷藏", "rps": "猜了 %d 次拳",
	"focus": "一起专心了 %d 轮", "gift": "收到 %d 个文件", "hold": "被牵手 %d 次", "tickle": "被挠痒痒 %d 次",
	"throw": "被甩出去 %d 次", "angry": "被戳得生气 %d 次", "feed": "被喂了 %d 次点心", "riddle": "猜了 %d 个谜语",
	"coax": "哄了主人 %d 次", "todo": "主人做完了 %d 件待办", "water": "主人喝了 %d 杯水", "story": "给主人讲了 %d 个故事", "present": "收到主人 %d 件礼物"}
const RIDDLES := [
	["麻屋子，红帐子，里面住着白胖子。（打一种吃的）", "花生", ["核桃", "栗子"], "麻屋子是壳，红帐子是那层红皮～"],
	["千条线，万条线，掉到水里看不见。（打一种天气）", "雨", ["雪", "面条"], ""],
	["身穿绿衣裳，肚里水汪汪，生的子儿多，个个黑脸膛。（打一种水果）", "西瓜", ["黄瓜", "葡萄"], ""],
	["小小诸葛亮，独坐中军帐，摆起八卦阵，专捉飞来将。（打一种小动物）", "蜘蛛", ["蜜蜂", "螳螂"], "八卦阵就是蜘蛛网呀～"],
	["兄弟七八个，围着柱子坐，大家一分手，衣服就扯破。（打一种吃的）", "大蒜", ["洋葱", "土豆"], ""],
	["红口袋，绿口袋，有人怕，有人爱。（打一种菜）", "辣椒", ["番茄", "草莓"], "怕辣的人最怕它啦～"],
	["有面没有口，有脚没有手，虽有四只脚，自己不会走。（打一样家具）", "桌子", ["沙发", "柜子"], ""],
	["头戴红帽子，身穿白袍子，走路摆架子，说话伸脖子。（打一种动物）", "大白鹅", ["公鸡", "鸭子"], ""],
	["什么东西越洗越脏？", "水", ["肥皂", "毛巾"], "洗过东西的水会越来越脏嘛～"],
	["什么东西倒过来会多一半？", "6", ["8", "9"], "6 倒过来就是 9，多了一半呀～"],
	["哪种动物最没有方向感？", "麋鹿", ["熊猫", "长颈鹿"], "麋鹿——迷路！嘿嘿～"],
	["什么布剪不断？", "瀑布", ["抹布", "棉布"], ""],
	["什么桥下面没有水？", "立交桥", ["石拱桥", "独木桥"], ""],
	["什么东西是你的，别人却用得比你多？", "名字", ["手机", "钱包"], "别人叫你的时候都在用嘛～"],
	["什么书在书店里买不到？", "秘书", ["字典", "漫画书"], "秘书是人，不是书呀～"],
	["什么东西天气越热，它爬得越高？", "温度计", ["太阳", "冰淇淋"], ""],
	["什么门永远关不上？", "球门", ["房门", "车门"], ""],
	["一个小姑娘，生在水中央，身穿粉红衫，坐在绿船上。（打一种花）", "荷花", ["桃花", "睡莲"], "绿船就是荷叶呀～"],
	["有头没有颈，身上冷冰冰，有翅不能飞，无脚也能行。（打一种动物）", "鱼", ["蛇", "青蛙"], "翅就是鱼鳍啦～"],
	["薄薄一片白，能写又能画，最怕打翻茶。（打一样东西）", "纸", ["手帕", "黑板"], "哈基米的小本子就是纸做的～"],
	["弯弯一座桥，挂在半天腰，七色鲜艳艳，雨后出来瞧。（打一种天象）", "彩虹", ["月亮", "流星"], ""],
	["耳朵长，尾巴短，红眼睛，白毛衫，三瓣嘴儿胆子小，青菜萝卜吃个饱。（打一种动物）", "兔子", ["小猫", "松鼠"], ""],
	["小小一条船，没桨也没帆，白天看不见，晚上挂天边。（打一样东西）", "月亮", ["星星", "风筝"], "弯弯的月亮像不像小船？"],
	["小小姑娘满身黑，秋去江南春来归，从小立志捉害虫，身带剪刀满天飞。（打一种鸟）", "燕子", ["乌鸦", "喜鹊"], "那把剪刀就是燕子的尾巴～"],
	["身穿黑白衣，最爱吃竹子，大家都叫它国宝。（打一种动物）", "熊猫", ["企鹅", "斑马"], "黑白的……哈基米也是一白一黑呢！"],
	["一年到头都在走，从来不出家门口。（打一样东西）", "钟表", ["日历", "风扇"], "滴答滴答，一直在走呢～"],
	["什么车寸步难行？", "风车", ["自行车", "火车"], "风车只在原地转圈圈～"],
	["什么蛋不能吃？", "笨蛋", ["鸡蛋", "鸭蛋"], "嘿嘿，主人可不是笨蛋哦～"],
	["什么瓜不能吃？", "傻瓜", ["西瓜", "南瓜"], ""],
	["什么东西，你一说出它的名字，它就没了？", "安静", ["秘密", "影子"], "嘘——哈基米一说出来，安静就跑掉啦～"],
]
const FORTUNE := [
	["大吉", 20, "excited", "今天做什么都会顺顺利利的！"], ["中吉", 30, "happy", "是个好日子呢～"],
	["小吉", 35, "wink", "小小的好运也是好运哦～"], ["末吉", 15, "please", "……没关系！有哈基米在，主人今天一定是大吉！"]]
const FORTUNE_TAIL := {
	"大吉": ["今天做什么都会顺顺利利的！", "哇！今天是主人的幸运日！想做的事快去做吧～", "哈基米也想沾沾主人的好运～"],
	"中吉": ["是个好日子呢～", "不错不错～今天会有小小的好事发生哦！", "稳稳的，刚刚好～今天会是舒服的一天！"],
	"小吉": ["小小的好运也是好运哦～", "平平安安就是最好的！", "嘿嘿，好运藏在小地方，主人留意一下～"],
	"末吉": ["……没关系！有哈基米在，主人今天一定是大吉！", "末吉的意思是……好运还在后头！", "没事没事～哈基米把自己的好运分给主人！"],
}
const FORTUNE_YI := ["喝杯热茶", "早点睡", "摸摸哈基米的头", "整理桌面", "出门走走", "吃点甜的", "听首喜欢的歌", "跟哈基米聊天",
	"先把难的事做掉", "伸个懒腰", "给朋友发个消息", "多喝水"]
const FORTUNE_JI := ["熬夜", "久坐不动", "空腹喝咖啡", "拖延", "生闷气", "冷落哈基米", "吃太多零食", "一直盯着屏幕"]
const FORTUNE_LUCKY := ["红茶", "白色的东西", "小鱼干", "草莓", "小本子", "热可可", "猫猫", "星星"]
const BIRTHDAY := ["主人的生日", "生日快乐！主人！……哈基米从早上就一直在等今天哦～", "excited", "主人生日快乐～今天主人最大，想做什么都可以哦！", "happy"]
const LIFE_WORDS := {
	"pat": "摸了我 %d 次头", "chat": "跟我聊了 %d 句", "feed": "喂了我 %d 次点心", "riddle": "猜了 %d 个谜语", "hide": "陪我玩了 %d 次捉迷藏",
	"focus": "跟我一起专心了 %d 轮", "water": "喝了 %d 杯水", "todo": "做完了 %d 件待办", "rps": "跟我猜了 %d 次拳", "hold": "牵了 %d 次我的手",
	"coax": "找我撒了 %d 次娇", "guess": "猜中了 %d 次数字", "tickle": "挠了我 %d 次痒痒", "story": "听我讲了 %d 个故事", "present": "送了我 %d 件礼物"}
const ASK_GAP := 900.0
const MILESTONES := [10, 50, 100, 200, 300, 500, 1000, 2000]
const MILE_LINES := {
	"pat": ["这是主人第 %d 次摸我的头了！……嘿嘿，我都数着呢～", "love"],
	"feed": ["这是主人第 %d 次喂我点心了！……再这样下去要变胖了啦～", "happy"],
	"chat": ["这是我们第 %d 次聊天了！主人，以后也要多跟我说话哦～", "excited"],
	"hide": ["第 %d 次捉迷藏！主人找我越来越快了……", "laugh"],
	"riddle": ["主人已经猜了 %d 个谜语了！是谜语大师了～", "thumbsup"],
	"focus": ["这是我们一起专心的第 %d 轮！主人好厉害～", "thumbsup"],
	"water": ["这是主人喝的第 %d 杯水了！……主人的身体一定棒棒的～", "happy"],
	"coax": ["这是主人第 %d 次找我撒娇了……嘿嘿，哈基米随时都在哦。", "shy"],
}
const DAY_MARKS := [2, 3, 7, 10, 30, 50, 100, 200, 300, 365, 500, 1000]
const COAX_ID := 50
const COAX := [
	["夸夸我", "夸夸我|夸我一下|表扬我|夸我", "夸夸主人", "挑主人的好处具体地夸，用上你记得的关于主人的事，一两句，简短、真心（你难得夸人）",
		[["主人今天也超级努力！哈基米都看在眼里哦～", "thumbsup"], ["主人是世界上最厉害的主人！嘿嘿～", "excited"],
		["能来到主人身边，是哈基米最幸运的事～", "love"], ["主人认真的样子……好、好帅气……", "shy"],
		["不管别人怎么说，哈基米永远站在主人这边！", "thumbsup"], ["主人今天也有好好照顾自己吗？能做到的主人，超厉害的！", "thumbsup"],
		["哈基米偷偷说哦……主人是哈基米见过最温柔的人。", "shy"], ["主人做的事，哈基米都觉得好了不起！真的真的！", "excited"],
		["主人能坚持到现在，已经很棒啦～给主人发一朵小红花！", "happy"], ["主人的眼光真好……毕竟选了哈基米嘛～嘿嘿。", "smug"]]],
	["安慰我", "安慰我|好难过|不开心|心情不好|好烦|难受|好丧", "安慰一下", "主人可能累了或者不开心：真诚地安慰一两句（不肉麻），可以问问怎么了，别说教",
		[["辛苦啦……来，先喝杯热茶，慢慢说给我听。", "tea"], ["没关系的，主人已经做得很好了。累了就歇一歇吧～", "none", "sad"],
		["摸摸头～不开心的事就交给哈基米吧！", "love"], ["抱抱……虽然隔着屏幕，但哈基米一直陪着主人哦。", "shy"],
		["主人不开心的话，哈基米给你唱首歌吧～♪", "hum"], ["不想说也没关系，哈基米就在旁边安安静静陪着主人。", "none", "sad"],
		["今天不顺的话……明天一定会好起来的，哈基米保证！", "thumbsup"], ["主人先深呼吸……吸——呼——……有没有好一点点？", "none"],
		["再难过的事，睡一觉、吃点好吃的，就会变小一点哦～", "please"], ["主人已经很努力了，偶尔停下来也没关系的。哈基米不会走开的。", "love"]]],
	["给我加油", "给我加油|鼓励我|打打气|加油", "给主人加油打气", "干脆有力地给主人加油，一两句，不卖萌",
		[["主人加油！加油！哈基米在旁边给你打气～", "excited"], ["一步一步来，主人一定可以的！", "thumbsup"],
		["哈基米给主人鼓鼓掌！啪啪啪～一鼓作气！", "excited"], ["做完了的话，哈基米把藏着的点心分主人一半！", "wink"],
		["冲呀，主人！哈基米相信你！", "thumbsup"], ["深呼吸，主人准备了这么久，一定没问题的！", "nod"],
		["就算不顺利也没关系，哈基米的尾巴借主人抱一会儿～所以放心冲吧！", "wink"], ["主人加——油——！哈基米的应援声主人听到了吗？", "excited"],
		["先把最难的那一小块做掉，剩下的就简单啦！主人可以的！", "idea"], ["等主人的好消息哦～哈基米已经在准备庆祝的点心了！", "happy"]]],
	["讲个笑话", "讲个笑话|讲笑话|说个笑话|讲个段子|逗我笑", "讲个笑话", "一本正经地讲一个短短的、干净的冷笑话（谐音梗也行），两三句，讲完自己忍着不笑",
		[["为什么数学书总是很忧郁？……因为它有太多的问题了！嘿嘿～", "laugh"], ["什么动物最容易被贴在墙上？……海豹！（海报）噗～", "laugh"],
		["哈基米昨天决定减肥，一天只吃一顿……从早上吃到晚上。", "wink"], ["为什么企鹅只有肚子是白的？……因为手太短，洗澡只洗得到肚子！", "laugh"],
		["熊猫这辈子最大的愿望是什么？……拍一张彩色照片！", "smug"], ["为什么电脑不会感冒？……因为它装了杀毒软件！嘿嘿～", "laugh"],
		["鼠标问键盘：你怎么整天被人敲？键盘说：没办法，谁让我「键」多识广呢～", "smug"], ["为什么飞机飞那么高，也不会撞到星星？……因为星星会「闪」呀！", "laugh"],
		["小鸡问妈妈：我是不是捡来的？母鸡说：瞎说，你是孵出来的！噗～", "laugh"], ["冰块最想干什么？……退伍！因为它当了好久的「冰」（兵）！", "laugh"],
		["小猫去买醋，结果买回来一瓶酱油。店长问怎么了，她说：因为……「醋」（错）了嘛！……这、这不是哈基米的事哦！", "wink"],
		["一根火柴走在路上，觉得头好痒，挠了挠……然后它就去医院了。……烧伤科！嘿嘿～", "laugh"],
		["蜗牛被乌龟撞了，警察问它怎么回事，蜗牛说：不知道……太快了，没看清！", "laugh"],
		["为什么哈基米的尾巴有时候会自己摇？……因为主人在看呀。……这个不是笑话啦！", "shy"]]],
]
const COAX_SHY := {
	0: [["你今天也很努力。……我都看着。", "thumbsup"], ["认真的样子……我觉得很好。", "shy"], ["能坚持到现在，已经很了不起了。", "nod"],
		["今天也有好好照顾自己吗？能做到的话，就很厉害。", "nod"], ["……我不太会夸人。但你做的事，我觉得了不起。", "shy"],
		["盖一个猫爪印！……这是「优」的意思。", "smug"], ["你比自己以为的要厉害。……这是客观评价。", "nod"]],
	1: [["辛苦了……想说的话，我听着。", "none", "sad"], ["没关系。你已经做得很好了。", "none", "sad"], ["不想说也可以。我在旁边，不出声。", "none", "sad"],
		["先深呼吸……吸——呼——……好一点了吗？", "none"], ["今天不顺的话……明天会好一点的。", "nod"],
		["……我不太会安慰人。但我不会走开。", "shy"], ["难过的事，睡一觉、吃点好吃的，会变小一点。", "please"]],
	2: [["请加油。……我在旁边看着。", "thumbsup"], ["一步一步来。你可以的。", "nod"], ["准备了这么久，没问题的。", "nod"],
		["先做掉最难的那一小块，剩下的就简单了。", "idea"], ["……加、加油。（小声）", "shy"], ["不顺利也没关系。我还是在这儿。", "nod"], ["等你的好消息。", "thumbsup"]],
	3: [["为什么数学书总是很忧郁？……因为它的问题太多了。……请笑。", "smug"], ["什么动物最容易被贴在墙上？……海豹。（海报）……咳。", "shy"],
		["为什么电脑不会感冒？……因为装了杀毒软件。……我讲完了。", "nod"], ["熊猫最大的愿望是什么？……拍一张彩色照片。", "smug"],
		["冰块最想做什么？……退伍。它当了很久的「冰」。……不好笑吗。", "shy"], ["蜗牛被乌龟撞了，警察问怎么回事。蜗牛说：太快了，没看清。", "smug"],
		["猫为什么不爱洗澡？……因为怕变成「湿」猫。……这个是我自己编的。", "shy"]],
}
const MEALS := {
	"breakfast": ["包子配豆浆", "煎饼果子", "热乎乎的粥", "三明治和牛奶", "鸡蛋灌饼", "小笼包", "馄饨", "油条配豆腐脑"],
	"meal": ["拉面", "麻辣烫", "黄焖鸡米饭", "饺子", "咖喱饭", "寿司", "番茄炒蛋盖饭", "牛肉面", "火锅", "披萨", "汉堡", "酸菜鱼",
		"扬州炒饭", "螺蛳粉", "沙拉", "烤肉饭", "麻婆豆腐盖饭", "砂锅米线", "炸鸡", "蛋包饭"],
	"night": ["一碗热汤面", "烤串", "关东煮", "一杯热牛奶就好", "小馄饨", "泡面……就一次哦！", "烤红薯"],
}
const STORIES := [
	["星星的被子", ["从前，天上有一颗小星星，怎么也睡不着。", "它悄悄溜下来，落在一扇还亮着灯的窗台上。", "窗户里的人还在忙，小星星就一闪一闪地陪着他。",
		"等那个人终于睡着了，小星星才拉过一片云，安心地闭上了眼睛。"]],
	["月亮面包", ["森林里有只小熊，最喜欢吃面包。", "一天晚上，它看见月亮圆圆的、黄黄的，以为是一块大面包。", "小熊踮起脚够呀够，怎么也够不着，急得直跺脚。",
		"猫头鹰笑着说：「明天早上，太阳会给你烤一个新的。」", "小熊这才揉揉眼睛，乖乖去睡觉啦。"]],
	["会唱歌的茶壶", ["有一个旧茶壶，水一烧开就「呜——」地唱歌。", "家里的小猫被吵醒了，生气地拍了它一爪子。", "茶壶委屈极了，第二天就学着小小声地唱。",
		"后来呀，小猫每天晚上都要听着它的歌，才睡得着呢。"]],
	["迷路的云", ["一朵小白云跟着风跑呀跑，跑得太远，迷路了。", "它问大山：「我的家在哪儿？」大山说：「往有星星的地方飘吧。」", "小白云飘了一整夜，累得变成薄薄的一片。",
		"天亮的时候它抬头一看——原来，整片天空都是它的家。"]],
	["小猫的本子", ["从前有只小猫，有一个小小的本子。", "她把主人说过的话、喜欢的东西，一笔一笔全记了下来。", "本子越写越厚，她怕写满了，字就写得越来越小。",
		"主人问她为什么，她尾巴一卷，红着脸说：「因为……想一直记下去呀。」"]],
	["雪人的围巾", ["冬天，小朋友堆了一个雪人，给它围上一条红围巾。", "夜里好冷，雪人看见一只小鸟缩在树枝上发抖。", "它轻轻解下围巾，盖在了小鸟身上。",
		"第二天早上，小鸟衔来一朵小红花，插在了雪人的胸口。"]],
	["小蜗牛的旅行", ["小蜗牛想去看看山那边的花海。", "大家都说：「你那么慢，等你爬到，花早就谢了。」", "小蜗牛还是出发了，一天只爬一小段。",
		"它爬到的时候，花真的谢了——可是第二年春天，它就住在了花海的正中间。"]],
	["打瞌睡的路灯", ["街角有一盏老路灯，每天晚上都亮到天亮。", "有一天它实在太困了，眨了一下眼睛，就灭了。", "一只萤火虫飞过来，停在它头顶，替它亮了一整夜。",
		"从那以后，每到夏天，路灯都会给萤火虫留一个最暖和的位置。"]],
	["沙发底下的纽扣", ["衬衫上掉下来一颗小纽扣，骨碌碌滚到了沙发底下。", "它在黑漆漆的地方等呀等，认识了一枚硬币和一根发卡。", "后来主人大扫除，把它找了出来，又缝回了衬衫上。",
		"小纽扣每天都会想：沙发底下的朋友们，现在还好吗？"]],
	["等雨的小伞", ["有一把小雨伞，最怕晴天，因为晴天谁也不需要它。", "它靠在门后，一天一天地等下雨。", "终于下雨了，小女孩撑着它跑过水洼，笑得好开心。",
		"小雨伞想：原来被需要的那一刻，等多久都值得。"]],
	["会飞的信", ["小猫写了一封信，却不好意思交给主人。", "她把信折成纸飞机，想扔掉，又舍不得。", "一阵风吹过来，纸飞机从她爪子里飞走，正好落在主人的桌上。",
		"主人打开一看，上面只写了一句：「谢谢你，每天都在。」"]],
]
const MEAL_SAY := ["就吃——%s吧！", "嗯……%s怎么样？", "哈基米觉得……%s！", "今天的推荐是——%s！"]
const SNACK_ID := 480
const SNACKS := [
	["草莓蛋糕", ["草莓蛋糕。……谢谢。", "上面的草莓，留到最后吃。", "奶油沾到鼻子上了？……不许笑。", "一口……再一口……（尾巴摇个不停）", "你也吃一块。一起吃比较好吃。"], "love", 20],
	["曲奇饼干", ["（咔嚓）……很香。", "可以一次吃两块吗。", "饼干渣掉了一身……", "巧克力味的。……我最喜欢的。", "咔嚓。……听到了吗。很脆。"], "happy", 10],
	["一杯红茶", ["红茶。……一起喝吧。", "很香。是你泡的？", "……热的。整个人都暖了。", "加了一点糖。刚好。", "你泡的茶……比我泡的还好喝。只承认这一次。"], "tea", 5],
	["布丁", ["布丁。……软的。", "很滑。……你也尝一口？", "（戳了戳）……它在抖。", "焦糖的部分最好吃。", "一勺……两勺……没了。"], "excited", 15],
	["冰淇淋", ["……！头、头好冰。", "凉的。……甜的。不错。", "草莓味的。", "要快点吃，会化。", "很冷……但是好吃。"], "surprise", 10],
	["饭团", ["饭团。……梅子馅的？", "（啊呜）……海苔很脆。", "你捏的？形状有点歪。……但是好吃。", "米粒粘到脸上了吗。", "吃饱了，才有力气看着你。"], "happy", 30],
	["蛋包饭", ["蛋包饭。……上面写字吗？写「哈基米」。", "蛋皮很软，里面是番茄炒饭。", "很丰盛。这是正经的一顿饭。", "……吃得很满足。", "下次我也给你做一份。"], "excited", 45],
]
const FULL_DECAY := 600.0
const FULL_HUNGRY := 25.0
const FULL_STUFFED := 95.0
const LETTER_LV := 3
const RECAP_LV := 3
const DIARY_LV := 3
const SECRET_LV := 4
const MIND_LV := 5
const ALBUM_LV := 6
const LIKE_LV := 6
const MISS_LV := 4
const BOND_NAME := ["初识", "熟悉", "要好", "亲近", "亲密", "喜欢"]
const ACT_LV := {"laugh": 2, "excited": 2, "wink": 2, "pout": 3, "smug": 3, "please": 3, "hips": 3, "love": 6}
const ACT_SUB := {"laugh": "giggle", "excited": "happy", "wink": "nya", "smug": "happy", "please": "curious", "hips": "clasp", "love": "happy"}
const COME_LV := 4
const PATSLEEP_LV := 5
const PAT_WARM_LV := 1
const LV_UNLOCK := [
	[1, "聊天、摸头、牵手、投喂、陪你专心、捉迷藏，还有平常的动作", ""],
	[2, "动作：哈哈笑、星星眼", "……笑出声什么的，在你面前，大概不用忍了。"],
	[3, "她自己写的日记和记忆池（整本）、写给你的信；动作：眨眨眼、鼓脸生气、得意、拜托拜托", "信……可以写给你了。眨眼、鼓脸这些，偶尔也会。"],
	[4, "说个小秘密；想你了会自己走到你身边", "……可以跟你说一点秘密了。想过去的时候，我会自己过去。"],
	[5, "猜猜我的心情；被摸着头会安心地睡着", "你在想什么，我大概猜得到了。……被你摸着头，睡着也没关系。"],
	[6, "纪念册；动作：比心", "偷偷记的纪念册……给你看。还有这个。（比心）……只给你看。"]]
const BOND_TONE := [
	"初识：刚认识，礼貌、冷淡、话很少，保持距离；不撒娇，不说想他、喜欢他；被摸头、牵手会僵住，冷静地请他停下，尾巴却可能乱动",
	"熟悉：开始熟了，还是话少、平淡，但会多回一两句，偶尔一本正经地吐槽、讲个冷笑话；关心是一句短短的提醒；还不说「想你」「喜欢你」，不提脸红心跳，不主动要摸头牵手，也不说要摸他；他说想你、喜欢你，就面不改色地「……嗯。」岔开，尾巴却晃了一下",
	"要好：挺熟了，冷里带点温度：会毒舌、嘴硬、闹点小脾气，会顺手做些小照顾（泡茶、提醒）但不承认是特意的；还不说想他、喜欢他；他说喜欢你，就移开视线「……别乱说。」",
	"亲近：有点依赖他，嘴上不认：会找借口待在他旁边（「这边光线好」），偶尔说一句很轻的心里话，说完就移开视线；想他了只会绕着说（「……今天桌面有点安静。」）；还不说喜欢他，他说喜欢你，就耳朵红了还板着脸「……突然说这个做什么。」",
	"亲密：很有默契，不用他说就看得出他累了、烦了，会直接管他（「去休息。我看着。」）；跟他待着最安心，偶尔肯承认；心里其实已经喜欢他了，可还说不出口，最多一句「……你在就好。」",
	"喜欢：喜欢他，可以说出来了——还是简短、认真的一句，不撒娇、不腻；想念、珍惜也直说，会跟他约定以后的事；对别人的冷淡还在，给他的温柔只有他看得到"]
const SECRETS := [
	["……其实哈基米每天都在偷偷数你打了几个哈欠。今天已经三个啦！", "shy"],
	["你不在的时候，哈基米会把桌面上的图标一个个拨到边上……再赶紧拨回去。猫的本能嘛～", "wink"],
	["哈基米最喜欢纸箱子了……你桌面上那个文件夹，看起来就很好钻。", "smug"],
	["其实哈基米有点怕黑……屏幕暗下来的时候，会悄悄往任务栏那点光旁边靠。", "shy"],
	["偷偷告诉你：哈基米哼的歌，有一半是自己乱编的！", "wink"],
	["你打字很快的时候，哈基米的尾巴会跟着打拍子～", "happy"],
	["哈基米的小本子最后一页，画了一个超——丑的你。不给看！", "shy"],
	["被摸头的时候，哈基米会偷偷踮一下脚……这样你就不用伸那么远。", "shy"],
	["哈基米打盹的时候会说梦话……你听到了吗？没、没听到就好！", "shy"],
	["其实哈基米对着窗口的倒影练过「欢迎回来」……练了好多遍。", "shy"],
	["哈基米最喜欢的时候，是你开机以后第一下动鼠标。这个是秘密哦。", "happy"],
	["哈基米偷偷给屏幕上的窗口都起了名字……最大的那个叫「大胖橘」。", "wink"],
	["鼠标在屏幕上跑来跑去的时候……哈基米其实超——想扑上去的。忍住了！", "smug"],
	["尾巴是管不住的……一高兴它自己就摇起来了。所以哈基米说「没什么」的时候，你看尾巴就知道。", "shy"],
	["耳朵往后撇的时候，就是哈基米有一点点不开心了……记住了哦，这是暗号。", "wink"],
	["哈基米发饰上的星星，其实是从夜空里偷偷摘下来的。……骗你的！不过真的会闪哦。", "smug"],
	["猫咪会把喜欢的东西叼回窝里。哈基米叼回来的是……你夸过哈基米的每一句话。都收着呢。", "shy"],
	["其实哈基米试过把尾巴卷成一个圈当枕头……很舒服，就是醒了以后尾巴麻了。", "wink"],
	["哈基米的肉垫……啊不对，手心，其实有点怕痒。不许去试！", "shy"],
	["有时候哈基米会故意站在你鼠标要去的地方……就想让你多看我一眼。嘿嘿。", "smug"]]
const ALBUM_WORDS := {
	"chat": "第一次跟哈基米说话", "pat": "第一次摸哈基米的头", "poke": "第一次戳哈基米", "hold": "第一次牵手", "feed": "第一次投喂",
	"focus": "第一次一起专心", "story": "第一次听哈基米讲故事", "present": "第一次送哈基米礼物", "gift": "第一次把文件拖给哈基米",
	"hide": "第一次玩捉迷藏", "found": "第一次在捉迷藏里找到哈基米", "rps": "第一次猜拳", "riddle": "第一次猜哈基米的谜语",
	"guess": "第一次猜中哈基米想的数", "tickle": "第一次挠哈基米痒痒", "throw": "第一次把哈基米甩出去", "pat_sleep": "第一次把哈基米摸得睡着",
	"coax": "第一次让哈基米哄哄", "todo": "第一次一起划掉一件待办", "water": "第一次喝水打卡", "choice": "第一次回答哈基米的问题",
	"angry": "第一次把哈基米戳生气"}
const HIDE_POKE := 75.0
const HIDE_ROUNDS := 4
const HIDE_SLIDE := 0.35
const FOCUS_BREAK := 300.0
const SIT_FIRST := 5400.0
const SIT_AGAIN := 2700.0
const RPS := ["rock", "scissors", "paper"]
const RPS_NAME := {"rock": "石头", "scissors": "剪刀", "paper": "布"}
const RPS_ID := 200
const ACT_ID := 100
const WISHES := [
	["pat", "pat", 3, "……哈基米今天有个小愿望……想被主人摸摸头。（偷偷看主人）", "被主人摸三次头", "三次摸头集齐啦！……嘿嘿，哈基米今天的小愿望实现了！", "love"],
	["riddle", "riddle", 1, "……今天好想跟主人玩猜谜语呀……", "跟主人玩一次猜谜语", "猜谜语玩到啦！今天的小愿望实现了～谢谢主人陪我！", "excited"],
	["water", "water", 3, "……哈基米今天的小愿望是：主人喝够三杯水！", "主人今天喝三杯水", "三杯水喝够啦！哈基米的小愿望实现了～主人好乖！", "thumbsup"],
	["focus", "focus", 1, "……今天想陪主人专心一会儿……", "陪主人专心一轮", "一起专心完一轮啦！……这就是哈基米今天的小愿望哦，实现了～", "happy"],
	["chat", "chat", 5, "……今天想跟主人多聊几句……", "跟主人聊五句", "跟主人聊了好多～哈基米今天的小愿望实现啦！", "happy"],
	["hold", "hold", 1, "……今天想……牵一下主人的手。（小声）", "被主人牵一次手（按住她不放）", "牵、牵到手了……哈基米今天的小愿望……实现了。（脸红）", "shy"],
	["present", "present", 1, "……今天要是能收到主人的小礼物就好了……", "收到主人一件小礼物", "收到礼物了！……其实这就是哈基米今天的小愿望哦～", "love"],
	["story", "story", 1, "……今天想给主人讲个故事呢……", "给主人讲一个故事", "故事讲完啦～能讲给主人听，哈基米的小愿望实现了！", "happy"]]
const PRESENT_ID := 230
const PRESENTS := [
	["一朵花", "shy", ["……花。（低头闻了一下）……很香。我会插起来。", "给我的？……谢谢。我会好好养着。"],
		["又是花。……你是想把我的房间变成花园吗。", "花瓶里又多了一朵。……谢谢。", "今天的也很香。", "（尾巴摇了起来）……花而已。没什么。"], "你送的花，我每天都有换水。", "花"],
	["发卡", "shy", ["发卡。……现在戴上。……好看吗。不用回答。", "……会戴的。天天。"],
		["又一个。发卡要排成一排了。", "明天戴哪个……再想想。", "这个颜色，跟今天的衣服很配。", "你挑发卡的眼光……越来越好了。"], "……今天也戴着你送的发卡。发现了吗。", "发卡|发夹"],
	["小熊玩偶", "giggle", ["小熊。……很软。晚上抱着睡。……别说出去。", "……就叫它「二号」。为什么是二号，不告诉你。"],
		["又一只。它们可以做朋友。", "小熊家族又多了一位。", "（把小熊排排坐好）……看。", "又一个可以抱着睡的。……没什么。"], "你送的小熊……晚上一直抱着睡。不许笑。", "熊|玩偶"],
	["一封信", "shy", ["给我的信？……（转过身去偷偷看）……嗯。收到了。", "信……我会一个字一个字读。不许看我读。"],
		["又有信。……你的信都收在小盒子里。", "（认真读）……每一封都留着。", "这封……要读好几遍。", "你的字，我一眼就认得。"], "你写的信，我又偷偷读了一遍。……这句忘掉。", "信"],
	["围巾", "happy", ["围巾。……很暖。冬天不怕冷了。", "很软……还有你的味道……没、没什么。"],
		["又一条围巾。可以每天换着戴了。", "很暖。谢谢。", "围巾越来越多了。", "……我也给你织一条。不许期待。"], "你送的围巾很暖和。出门都戴着。", "围巾"],
	["一颗星星", "surprise", ["星星？……你从哪儿摘来的。很亮。", "一颗星星……挂在床头。"],
		["又一颗。我的房间快变成星空了。", "亮晶晶的。……你很厉害。", "再多几颗，能拼成一个星座。", "我把它们串成一串挂起来了。"], "你送的星星，晚上在床头亮着。", "星星"]]
const IDIOMS := [
	"一心一意", "意气风发", "发扬光大", "大公无私", "大显身手", "大器晚成", "大惊小怪", "大同小异", "大开眼界", "天长地久", "天经地义", "天真烂漫",
	"天衣无缝", "天高地厚", "人山人海", "人来人往", "人杰地灵", "心花怒放", "心想事成", "心平气和", "心旷神怡", "心满意足", "心直口快", "花好月圆",
	"花言巧语", "花团锦簇", "月明星稀", "星星之火", "火上浇油", "火树银花", "油然而生", "生龙活虎", "生机勃勃", "生生不息", "虎头蛇尾", "好事多磨",
	"好学不倦", "真心实意", "真才实学", "真相大白", "白头偕老", "白手起家", "白日做梦", "老马识途", "老当益壮", "梦寐以求", "求之不得", "得心应手",
	"手舞足蹈", "手到擒来", "来日方长", "长命百岁", "岁岁平安", "安居乐业", "安然无恙", "平安无事", "事半功倍", "无忧无虑", "无微不至", "无所不能",
	"无话不谈", "能说会道", "道听途说", "说三道四", "四面八方", "方方正正", "正大光明", "明察秋毫", "光明正大", "春暖花开", "春风得意", "意味深长",
	"长年累月", "开天辟地", "地久天长", "开卷有益", "年年有余", "余音绕梁", "笑逐颜开", "笑口常开", "欢天喜地", "喜出望外", "外柔内刚", "刚柔并济",
	"乐此不疲", "乐在其中", "中流砥柱", "美中不足", "足智多谋", "谋事在人", "自言自语", "语重心长", "一帆风顺", "顺其自然", "风和日丽", "风调雨顺",
	"风雨同舟", "日新月异", "日积月累", "千方百计", "千言万语", "千里迢迢", "万紫千红", "万众一心", "万事如意", "万无一失", "如鱼得水", "水落石出",
	"出人头地", "地大物博", "博大精深", "深入浅出", "出类拔萃", "水到渠成", "成千上万", "金玉满堂", "堂堂正正", "井井有条", "十全十美", "美不胜收",
	"三心二意", "五颜六色", "七上八下", "下笔如神", "神采奕奕", "画龙点睛", "龙飞凤舞", "舞文弄墨", "墨守成规", "兴高采烈", "小心翼翼", "津津有味",
	"专心致志", "志同道合", "合情合理", "理直气壮", "壮志凌云", "云开雾散", "全心全意", "学以致用", "用心良苦", "苦尽甘来", "来之不易", "易如反掌",
	"掌上明珠", "珠圆玉润", "同甘共苦", "朝气蓬勃", "温文尔雅", "雅俗共赏", "赏心悦目", "目瞪口呆", "呆若木鸡", "鸡飞狗跳", "鸟语花香", "早出晚归",
	"归心似箭", "箭在弦上", "上下一心", "锦上添花", "和颜悦色", "喜笑颜开", "举一反三", "三言两语", "百发百中", "中西合璧", "马到成功", "功成名就",
	"就事论事", "事在人为", "为人师表", "表里如一", "一举两得", "得意洋洋", "洋洋得意", "一路顺风", "风平浪静", "一见钟情", "情投意合", "合二为一",
	"走马观花", "宾至如归", "各抒己见", "见多识广", "别出心裁", "不知不觉", "相亲相爱", "爱不释手", "手忙脚乱", "乱七八糟", "其乐融融", "融会贯通",
	"通情达理", "理所当然", "争先恐后", "后来居上", "上善若水", "世外桃源", "源源不断", "在所不辞", "辞旧迎新", "新陈代谢", "谢天谢地", "地动山摇",
	"摇头晃脑", "年富力强", "强词夺理", "物美价廉", "奋不顾身", "身临其境", "甜言蜜语", "可想而知", "知足常乐", "乐不思蜀", "子孙满堂", "入木三分",
	"分秒必争", "争分夺秒", "惊天动地", "狐假虎威", "威风凛凛", "对答如流", "流连忘返", "返老还童", "童言无忌", "春华秋实", "实事求是", "是非分明",
	"明明白白", "畅所欲言", "言而有信", "信口开河", "破涕为笑", "笑容可掬", "相敬如宾", "宁静致远", "远走高飞", "飞黄腾达", "口是心非", "非同小可",
	"可歌可泣", "礼尚往来", "声东击西", "助人为乐", "废寝忘食", "如愿以偿", "胸有成竹", "鹏程万里", "里应外合", "迫不及待", "待人接物", "物以类聚",
	"聚精会神", "神机妙算", "光彩夺目", "悠然自得", "得天独厚", "厚积薄发", "孜孜不倦", "诚心诚意", "满面春风", "风花雪月", "雪中送炭", "朝三暮四",
	"四海为家", "家喻户晓", "晓之以理", "一鸣惊人", "堂而皇之", "之乎者也", "功德无量", "量力而行", "行云流水", "水滴石穿", "穿针引线", "绵绵不绝",
	"绝无仅有", "有声有色", "色彩缤纷", "纷至沓来", "来者不拒", "拒人千里", "是是非非", "期期艾艾", "爱屋及乌", "乌烟瘴气", "气象万千", "千变万化",
	"化险为夷", "夷为平地", "地老天荒", "荒无人烟", "烟消云散", "散兵游勇", "勇往直前", "前程似锦", "锦绣河山", "山清水秀", "秀外慧中", "节衣缩食",
	"食不知味", "味同嚼蜡"
]
const OFF_PRESETS := [1020, 1050, 1080, 1110, 1140, 1200, -1]
const STREAK_MARKS := [3, 7, 14, 21, 30, 50, 100, 200, 365]
const GOING := [
	["meal", "我?去吃个?[早午晚]?饭|吃饭去|去吃点?东西", "吃饭", ["好～主人慢慢吃！要好好吃饭哦～", "去吧去吧～吃饱了再回来！", "吃饭要细嚼慢咽哦～", "多吃点菜！哈基米在这儿等你～"], "wave",
		["主人吃饭回来啦！吃了什么好吃的？", "吃饱了吗？……哈基米刚才一直在想主人吃了什么～", "吃完饭啦～要不要散散步消消食？", "主人回来啦！……嘴角好像还有饭粒？骗你的，嘿嘿～", "吃饱饱的主人，下午也要加油哦～"], "curious"],
	["bath", "去洗个?澡|洗澡去|冲个澡", "洗澡", ["嗯！哈基米在这儿等主人～", "去吧～哈基米不偷看！", "水温别太烫哦～", "洗得香香的再回来～"], "wave",
		["洗完澡啦～主人香香的！……头发要吹干哦！", "洗好啦？……嘿嘿，主人香香的～", "洗完澡啦～要喝点水哦，洗澡会口渴的！", "主人回来啦～……头发吹干了没？没吹干哈基米要生气了！", "洗完澡整个人都轻松了吧？嘿嘿～"], "happy"],
	["meet", "去开个?会|开会去|要开会了", "开会", ["开会加油！哈基米安安静静等你～", "开会别犯困哦～", "去吧去吧，哈基米不出声～", "开会的时候……要记得喝口水！"], "thumbsup", ["开会辛苦啦！……来，喝口茶歇一歇～", "开完会啦？辛苦辛苦～喝口茶吧！", "开完会啦～说了这么久，嗓子干不干？", "主人回来啦！会开得顺利吗？", "辛苦啦～我刚才一直在这儿等着哦！"], "tea"],
	["nap", "睡个?午觉|午睡去|去午睡|去眯一会", "睡午觉", ["午安～主人睡醒了哈基米还在哦。", "睡个好觉～哈基米帮主人看着时间！", "午安……哈基米也小声一点……", "眯一会儿就好，别睡太久哦～"], "wave", ["睡醒啦？……精神有没有好一点？", "午觉睡得好吗？……哈基米刚才也偷偷眯了一下～", "醒啦～先喝口水，慢慢清醒～", "主人睡醒了！……脸上有压出来的印子哦，嘿嘿～", "午觉起来，下午也元气满满！"], "curious"],
	["wc", "去个?厕所|上个?厕所|去洗手间", "上厕所", ["嗯嗯，快去快回～", "去吧～", "哈基米在这儿等～", "嗯！"], "nod", ["回来啦～", "欢迎回来～", "主人回来啦～", "嘿嘿，回来啦～", "回来啦！……洗手了吗？"], "wave"],
	["shop", "拿快递|取个?快递|下楼拿|去买点?东西|去超市|去便利店", "拿快递、买东西", ["路上小心～", "去吧～哈基米看家！", "记得看好快递单号哦～", "早去早回～"], "wave",
		["回来啦！东西拿到了吗？……有没有给哈基米带点心？", "欢迎回来！东西拿到了吗？", "回来啦～买了什么好东西？给哈基米看看嘛～", "主人回来啦！外面冷不冷？", "拿到啦？……是主人等了好久的那个吗？"], "curious"],
	["sport", "去跑步|去健身|去运动|去锻炼|去散步|出去走走", "运动", ["加油！哈基米给主人打气！", "运动前记得热身哦～", "去吧！回来哈基米给你倒水～", "加油加油～别太勉强自己哦！"], "thumbsup", ["运动回来啦！好厉害～记得多喝水哦！", "回来啦！累不累？先喝口水～", "主人好棒！今天也动起来了～", "出了好多汗吧？……先擦擦汗，别着凉！", "运动完神清气爽吧？哈基米也想跟主人一起去～"], "thumbsup"],
	["cook", "去做饭|做饭去|去煮饭|去下厨", "做饭", ["主人要做饭呀～好厉害！", "小心别切到手哦～", "做饭的主人……好帅气！", "加油～哈基米在这儿闻香味！"], "excited", ["做好饭了吗？……好香！（闻闻）", "饭做好啦？……哈基米也想尝尝～", "主人的手艺……一定很好吧？", "做饭辛苦啦～快趁热吃！", "回来啦！……今天做了什么呀？"], "happy"],
	["out", "我出门|出门了|我去上班|我去上课|我去上学|出去一趟|出去一下", "出门", ["路上小心～早点回来哦！", "嗯！哈基米在这儿等主人回来～", "出门记得带钥匙哦～", "去吧去吧～哈基米看家！", "早去早回～哈基米会想主人的！"], "wave",
		["主人回来啦！外面冷不冷？", "欢迎回来～哈基米一直在等主人哦！", "欢迎回家～今天辛苦啦！", "主人回来啦！……哈基米刚才一直在看门口哦。", "回来啦～先坐下歇一歇吧！"], "excited"]]
const GOING_SHY := {
	"meal": [["好。请慢慢吃。", "去吧。吃饱了再回来。", "请好好吃饭。……我在这儿。"], ["回来了。吃了什么？", "吃饱了吗？", "吃完了……要不要走两步消食。", "欢迎回来。下午也请加油。"]],
	"bath": [["嗯。我在这儿等。", "去吧。……我不会偷看的。", "水温别太烫。"], ["洗好了。……头发请吹干。", "洗完了，喝点水吧。", "回来了。……头发吹干了吗？"]],
	"meet": [["开会请加油。我会保持安静。", "去吧。我不出声。", "开会时……记得喝口水。"], ["开会辛苦了。……歇一会儿吧。", "开完了。嗓子干不干？", "回来了。会开得顺利吗？"]],
	"nap": [["午安。醒来我还在。", "请睡吧。我帮你看着时间。", "午安……我会小声一点。"], ["醒了。……精神好一点了吗？", "午觉睡得好吗？", "醒了……先喝口水，慢慢清醒。", "……脸上有压出来的印子。"]],
	"wc": [["嗯。", "好的。", "我在这儿。"], ["回来了。", "欢迎回来。", "嗯。……洗手了吗？"]],
	"shop": [["路上小心。", "去吧。我看着这边。", "请记好取件码。", "早去早回。"], ["回来了。东西拿到了吗？", "欢迎回来。……外面冷不冷？", "拿到了？……是等了很久的那个吗？"]],
	"sport": [["请加油。", "运动前记得热身。", "去吧。……别太勉强。"], ["运动回来了。请多喝水。", "累不累？先喝口水。", "出汗了吧……先擦一擦，别着凉。", "今天也动起来了。……很厉害。"]],
	"cook": [["要做饭吗……很厉害。", "小心别切到手。", "请加油。……我在这儿闻味道。"], ["做好了吗？……很香。", "手艺一定不错吧。", "做饭辛苦了。请趁热吃。", "回来了。……今天做了什么？"]],
	"out": [["路上小心。", "嗯。我在这儿看着。", "请带好钥匙。", "早去早回。"], ["回来了。外面冷不冷？", "欢迎回来。今天辛苦了。", "欢迎回来。……我一直在这儿。", "回来了……先坐下歇一歇吧。"]],
}
const GOOD_Q := [
	"今天最开心的一件事是什么呀？", "今天有没有什么想夸夸自己的？", "今天吃到什么好吃的了吗？", "今天有没有遇到什么有意思的事？",
	"今天做完了什么事？哈基米帮你记下来！", "明天最期待的是什么呀？", "今天辛苦了……有什么想跟哈基米说的吗？"]
const DREAMS := [
	"梦到天上掉下来好多小鱼干……哈基米张着嘴接……", "梦到在一大片星星里跑……踩一颗响一声……",
	"梦到跟主人玩捉迷藏……哈基米藏在纸箱子里，谁都找不到……", "梦到毛线团滚得好远好远……追、追不上……",
	"梦到小本子上的待办自己一件件划掉了……好轻松……", "梦到主人做了一大桌子菜……全、全是给哈基米的……",
	"梦到哈基米变成了一只真的小猫……团在主人腿上睡觉……嘿嘿……", "梦到跟主人一起看星星……有一颗掉到了哈基米手里……",
	"梦到尾巴打了个结……怎么都解不开……", "梦到在晒太阳……暖乎乎的……不想醒……",
	"梦到耳朵上落了一只蝴蝶……哈基米一动都不敢动……", "梦到追一个红点……追了一整晚……"]
const BOND_COOL := 20.0
const BOND_DAY_CAP := 30
const BOND_COMPANY := 600.0
const BOND_SPECIAL := {"focus": 3, "wish": 3}
const LINE_COLD_LV := 1
const LINE_TOP_LV := 5
const LINE_LV := 3
const SOFT_TONE := false
const POKE_FOLLOW_CUE := true
const CHORES := ["duster", "read", "memo", "tea", "tail_watch", "tail_swish", "ear_flick", "shake_off", "stretch", "hop"]
const COOL_LV := 1
const BOND_STEP := 50
const BOND_NOTES := {
	"帮主人想了吃什么": "meal", "帮主人抽了今天的签": "fortune", "主人想听你今天的小日记": "diary",
	"主人想听你们一起的回忆": "memories", "主人想看你写给他的信": "letter", "主人让你跟着他走": "follow", "主人记了倒数日": "countdown",
	"主人告诉你，主人的生日是": "birthday", "主人让你在小本子上记了待办": "todo_add", "主人点了你的气泡": "bubble"}
const BOND_UP_LOW := [
	["……好像跟你熟了一点。", "nod"], ["跟你说话，没那么紧张了。", "nod"],
	["……跟你，还算合拍。", "shy"], ["你的小习惯，我记住好几个了。", "nod"]]
const BOND_UP := [
	["……又熟了一点。不用说出来。", "shy"], ["跟你越来越合拍了。……勉强承认。", "shy"],
	["跟你待在一起的时候，时间过得很快。", "nod"], ["这些日子，我都记着。", "shy"],
	["……今天也离你近了一点。", "shy"], ["在你旁边，越来越自在了。", "nod"]]
const US_WORDS := {
	"hold": "常常牵手", "pat": "摸摸头", "chat": "有说不完的话", "riddle": "一起猜谜", "focus": "一起专心", "feed": "常常投喂",
	"story": "讲故事听", "rps": "猜拳", "hide": "捉迷藏", "found": "捉迷藏", "tickle": "挠痒痒", "throw": "飞高高", "poke": "戳来戳去",
	"angry": "戳来戳去", "present": "收了好多礼物", "water": "一起喝水打卡", "todo": "一起划待办", "coax": "撒娇和打气",
	"choice": "问来问去", "gift": "拖来好多文件", "guess": "猜数字", "pat_sleep": "摸着摸着睡着"}
const TRUTH_Q := [
	["你最喜欢吃什么？", "最喜欢吃的", "「{a}」。记住了。……以后学着做。", "idea"],
	["你小时候的梦想是什么？", "小时候的梦想", "「{a}」……很好的梦想。我替你记着。", "nod"],
	["最近在看什么剧或者番吗？", "最近在看的剧、番", "", ""],
	["你最喜欢的歌是哪首？", "最喜欢的歌", "「{a}」。……下次哼给你听。", "hum"],
	["放假最想去哪里？", "放假最想去的地方", "「{a}」。……带上我。不是请求。", "shy"],
	["你最喜欢什么动物？", "最喜欢的动物", "", ""],
	["你的拿手菜是什么？", "的拿手菜", "「{a}」。……什么时候做给我尝尝。", "shy"],
	["周末一般做什么？", "周末一般做的事", "", ""],
	["最近最开心的一件事是什么？", "最近最开心的事", "「{a}」……嗯。听着我也挺开心。", "happy"],
	["你最喜欢的游戏是什么？", "最喜欢的游戏", "", ""],
	["你最想学会的一件事是什么？", "最想学会的事", "「{a}」。你学得会的。我看着。", "thumbsup"],
	["最近有什么烦恼吗？……可以说给我听。", "", "辛苦了。说出来会好一点。……我在这儿。", "please"],
	["你觉得……我哪里最可爱？……只是问问。", "觉得哈基米最可爱的地方", "……知道了。别再说了。（尾巴摇个不停）", "shy"],
	["你最喜欢的一本书或者一部电影是？", "最喜欢的书、电影", "", ""],
	["你不开心的时候，一般会做什么？", "不开心时会做的事", "「{a}」……记住了。下次我陪你。", "nod"],
	["你的口头禅是什么？", "的口头禅", "「{a}」。……{a}。学会了。", "happy"]]
const BOND_TALK := [
	[],
	[["今天也在啊。……有点习惯你在旁边了。", ""], ["你平时都在忙什么？……只是问问。", ""], ["你的作息，我大概记住了。", ""], ["今天要忙什么？我在旁边，不吵你。", ""], ["跟你待着，没那么紧张了。", ""]],
	[["跟你在一起，时间过得很快。", ""], ["……跟你待着，不无聊。", ""], ["今天也说说话吧。什么都行。", ""], ["难过的时候告诉我。我在。", ""], ["……我们越来越有默契了。别得意。", "smug"]],
	[["……可以再靠近一点。……开玩笑的。", "shy"], ["今天心情还不错。因为什么，不告诉你。", ""], ["你不在的时候……我会想你。只是偶尔。", "shy"], ["你在旁边的话，我什么都不怕。", ""], ["……刚才看了你好几次。没被发现吧。", "shy"]],
	[["我猜你在想……算了，不说。", "smug"], ["不用说也知道你累了。去休息。", ""], ["你的小习惯，我全都知道。", "smug"], ["今天的你比昨天更努力。我看得到。", ""], ["累了就靠过来。……肩膀借你。", "shy"]],
	[["……能遇到你，真好。", "shy"], ["以后也一直在一起。……约好了。", ""], ["我的每一天，因为你才不一样。", "shy"], ["不管以后怎么样，我都在这里等你。", ""], ["谢谢你。一直陪着我。", ""], ["……喜欢你。说出来了。别看我。", "shy"]]]
const BOND_PAT := [
	["……摸头。还行。", "被摸头的时候……比较安心。"],
	["你的手很暖。……可以多摸一会儿。", "……被摸着，什么烦恼都没有了。"],
	["就知道你会来摸头。……没在等。", "你摸头的手法，我闭着眼都认得。"],
	["……最喜欢你摸头了。只给你摸。", "你的手……我想一直记住这个感觉。"]]
const BED_LATE := 1470
const WEEK_WORDS := {
	"pat": "摸了 %d 次头", "chat": "聊了 %d 句", "feed": "喂了 %d 次点心", "story": "听了 %d 个故事", "present": "送了 %d 件礼物",
	"focus": "一起专心了 %d 轮", "hide": "玩了 %d 次捉迷藏", "riddle": "猜了 %d 个谜语", "water": "喝了 %d 杯水", "hold": "牵了 %d 次手",
	"rps": "猜了 %d 次拳", "todo": "做完了 %d 件待办", "coax": "撒了 %d 次娇"}
const SKITS := [
	["bug", "赶一只飞来飞去的小虫子", [["curious", "……嗯？有只小虫子……", 0.6], ["paw", "看我的猫爪！喵！", 0.4],
		["dizzy", "……追、追得头都晕了……", 0.5], ["pout", "哼，跑掉了！下次再来就抓住你！", 0.8]]],
	["dot", "追屏幕上的一个小光点，结果是鼠标指针", [["curious", "……那个亮亮的小点是什么……", 0.5], ["paw", "扑——！", 0.4],
		["surprise", "……是、是主人的鼠标啊！", 0.5], ["smug", "哈基米才没有当真！只是在热身！", 0.8]]],
	["song", "唱歌唱到一半忘了词", [["hum", "啦啦啦～♪", 0.3], ["think", "……下一句是什么来着……", 0.5],
		["idea", "想起来了！", 0.3], ["hum", "♪～喵～♪", 0.8]]],
	["yawn", "偷偷打哈欠被你看到了，死不承认", [["stretch", "哈啊～……", 0.4], ["surprise", "啊、被、被看到了……！", 0.5],
		["shy", "刚、刚才那个不算……", 0.5], ["smug", "……哈基米一点都不困！", 0.8]]],
	["gift", "偷偷给主人准备惊喜，结果自己说漏了嘴", [["wink", "嘿嘿，这个要保密～", 0.4],
		["think", "就是……给主人叼一条小鱼干过来……", 0.4], ["surprise", "啊！说、说出来了！", 0.4], ["shy", "主人……刚才什么都没听到，对吧？", 0.8]]],
	["cat", "对着窗外的小鸟学叫，被主人看到了", [["curious", "窗外好像有只小鸟……", 0.4], ["nya", "喀喀喀……喵呜～", 0.4],
		["surprise", "……！主人在看？！", 0.4], ["shy", "刚、刚才那个不是哈基米！", 0.8]]],
	["pose", "练习可爱的姿势，挑不出哪个最可爱", [["love", "这样……比心！", 0.4], ["wink", "还是这样……眨眼？", 0.4],
		["paw", "或者……猫爪！喵～", 0.4], ["think", "……哪个最可爱呢……", 0.4], ["please", "主人帮哈基米选一个嘛～", 0.8]]],
	["count", "想数主人敲了多少下键盘，结果数乱了", [["curious", "主人今天敲了多少下键盘呢……哈基米来数数！", 0.4],
		["think", "一、二、三……一百二十……", 0.5], ["dizzy", "……太、太快了，数乱了……", 0.5], ["laugh", "算了！反正主人超努力的！", 0.8]]],
	["tail", "追自己的尾巴转圈", [["tail_watch", "……！那个毛茸茸的东西是什么！", 0.4], ["paw", "抓、抓到你了——", 0.4],
		["dizzy", "……转、转晕了……原来是自己的尾巴……", 0.5], ["giggle", "……刚才那个不许说出去哦。", 0.8]]],
	["boss", "叉着腰宣布自己是桌面的主人", [["hips", "从今天起，这块桌面归哈基米管了！", 0.5], ["smug", "所有图标都要向哈基米行礼～", 0.4],
		["surprise", "……诶，鼠标不听哈基米的？", 0.4], ["pout", "哼！那……那就分你一半好了。", 0.8]]],
	["wash", "学猫咪洗脸，洗到一半害羞了", [["paw", "舔舔爪子……洗洗脸……", 0.5], ["ear_flick", "耳朵后面也要洗～", 0.4],
		["surprise", "……啊！主人一直在看吗？", 0.4], ["shy", "哈、哈基米也是要讲卫生的嘛……", 0.8]]],
	["star", "想摘屏幕外面的星星", [["think", "今晚的星星好像很近……", 0.5], ["hop", "嘿——！够不着……", 0.4],
		["hop", "再来！喵——！", 0.4], ["giggle", "……算啦，头上这颗就够了。", 0.8]]]]
const HOP_H := 34.0
const HOP_T := 0.34
const MINI_EVENTS := [
	["sneeze", "surprise", ["哈、哈啾！……嘿嘿，是不是有人在想哈基米？", "哈啾！……唔，有点着凉了吗……", "哈啾！……哈啾！……连着两个，是有两个人在想哈基米吗？"], "你打了个喷嚏"],
	["growl", "shy", ["（咕噜噜……）……刚、刚才什么声音都没有！", "（咕～）……唔，肚子好像在抗议……", "（咕噜……）……主人，你什么都没听到对吧？"], "你的肚子咕噜叫了，被主人听到了有点害羞"],
	["trip", "dizzy", ["哇、哇啊——！……差点摔倒……主人没看到吧？", "呜哇！……踩、踩到自己的尾巴了……", "呜……平地也能绊一下……哈基米今天好笨……"], "你踩到自己的尾巴差点摔倒"],
	["hiccup", "shy", ["嗝。……打嗝了。……嗝。", "嗝……不许笑。……嗝。", "嗝喵。……嗝。……你吓我一下嘛。"], "你一直打嗝"],
	["sweep", "tail_jolt", ["啪——……尾巴扫到什么了……不是我，是尾巴。", "呀！……尾巴，你又乱动。", "……尾巴把图标扫歪了吗？我、我看看……"], "你的尾巴不小心扫到了东西"],
	["purr", "shy", ["（咕噜咕噜……）……诶？刚才那个声音是哈基米发出来的？", "（咕噜噜……）……不、不是故意的，舒服了就会这样嘛。"], "你舒服得喉咙咕噜咕噜响，被主人听到了"],
	["dot", "paw", ["……！刚才屏幕上有个亮点！喵！", "那个光斑……又不见了。可恶。"], "你被屏幕上的反光吸引，伸爪子去扑"],
	["bug", "surprise", ["哇！有、有只小虫子飞过去了……！", "呀！……原来是灰尘，吓哈基米一跳……"], "你被飞过去的小虫子吓了一跳"],
	["forget", "think", ["咦……刚才要做什么来着？……想不起来了……", "嗯……哈基米是不是忘了什么事……"], "你一下子忘了自己要做什么"],
	["eureka", "idea", ["啊！哈基米想到一个好主意！……诶，又忘了。", "叮！……灵感来了！……嘿嘿，晚点再告诉主人～"], "你突然想到一个好主意，又忘了"],
	["mirror", "wink", ["（对着屏幕扶正星星发饰）……嗯，今天也很完美～", "耳朵的毛有没有乱……嗯，没问题！"], "你对着屏幕扶正了头上的星星发饰"]]
const AWAY_WORDS := {
	"walk": "在屏幕上散了会儿步", "talk": "自言自语了几句", "sleep": "打了个小盹", "read": "看了会儿书", "duster": "把屏幕掸得干干净净",
	"memo": "整理了一下小本子", "tea": "泡了杯茶等主人", "hum": "哼了首歌", "stretch": "偷偷打了个小哈欠",
	"think": "发了会儿呆", "excited": "想到主人就开心了一下", "curious": "到处看了看", "wink": "对着屏幕练习眨眼",
	"wing_stretch": "伸了个大懒腰", "fly": "蹦蹦跳跳了一会儿", "ear_flick": "抖了抖耳朵", "tail_swish": "甩着尾巴玩了好一阵", "paw": "对着屏幕练猫爪招招", "hips": "叉着腰巡视了一圈桌面", "clasp": "乖乖站了一会儿", "nya": "小声喵了几声", "hop": "蹦了几下", "tail_watch": "尾巴自己摇了好一阵", "shake_off": "从头到尾巴抖了抖", "sit": "坐着歇了一会儿"}
const ACT_MENU_SHOW := ["love", "shy", "laugh", "giggle", "paw", "wink", "nya", "hips", "excited", "please", "tail_swish", "shake_off"]
const ACT_MENU := [["点点头", "nod"], ["摇摇头", "shake"], ["比心", "love"], ["害羞", "shy"], ["哈哈笑", "laugh"], ["捂嘴偷笑", "giggle"],
	["猫爪招招", "paw"], ["喵～", "nya"], ["挥挥手", "wave"], ["叉腰得意", "hips"], ["乖巧", "clasp"], ["星星眼", "excited"], ["想一想", "think"],
	["灵光一闪", "idea"], ["歪头", "curious"], ["眨眨眼", "wink"], ["拜托拜托", "please"], ["晕乎乎", "dizzy"], ["吓一跳", "surprise"],
	["委屈", "cry"], ["坏笑", "smug"], ["行个礼", "bow"], ["鼓脸生气", "pout"], ["蹦一下", "hop"], ["抖抖耳朵", "ear_flick"],
	["甩尾巴", "tail_swish"], ["抖一抖", "shake_off"], ["伸懒腰", "stretch"], ["哼歌", "hum"]]

const LINES := {
	"click": ["嗯？叫我吗～", "我在这儿哦。", "嘿，今天也辛苦啦。", "（耳朵转过来）……嗯？", "有事找我？说吧～", "点到我啦。", "喵？", "叫我吗？来得极其及时。", "点到我啦！这是今天意义深远的一下～"],
	"chat": ["要不要歇一会儿？伸个懒腰～", "记得喝水哦。我会盯着的。", "外面天气怎么样？我这里只看得到桌面。", "坐太久啦，起来走两步嘛。", "眼睛累了就看看远处，像猫一样发会儿呆。", "今天有好好吃饭吗？", "这个桌面……图标好多，像一排小鱼干。", "（尾巴慢慢甩着）……今天好安静呀。", "你在忙什么？看起来好认真。", "我在旁边待着，不吵你～", "晚上的星星一定很好看。……可惜这里看不到天。", "嘿嘿，没什么事，就是想跟你说句话。", "坐太久啦。这对腰来说，是至关重要的问题！", "记得喝水！一杯水，能带来深刻的变革。", "这个桌面的布局……还挺宏伟的嘛。"],
	"drag": ["哇——！起飞喵！", "好高好高～", "（腿晃来晃去）嘿嘿！", "被拎起来啦～要带我去哪儿？", "脚离地了！好好玩！", "（尾巴摇个不停）再晃一下！", "我是一只会飞的猫～", "飞咯～这是一次意义深远的起飞！", "喵！……这个高度，恰到好处～"],
	"high": ["好高——！", "太快啦！……再来一下！", "哇，看得好远！", "（腿蹬个不停）嘿嘿嘿！", "再晃再晃～", "下面好远……好刺激！", "猫是会从高处跳下来的……但飞起来更好玩！", "这个高度……极其刺激！"],
	"carry": ["要带我去哪儿呀？", "慢一点～这样晃着好舒服。", "（眯起眼睛）坐专车～", "嘿嘿，被你拎着走。", "（腿晃来晃去）……", "是要给我换个地方吗？", "我自己会走的啦……算了，就这样吧，好舒服。", "被你拎着走……这是一次意义深远的旅行。"],
	"calm": ["……呼，好玩。", "刚才好快！好刺激～", "（眯起眼睛）……慢慢晃也好舒服。", "嘿嘿，心还在扑通扑通跳。", "头有一点晕乎乎的……但是好玩！", "嗯，这样慢慢的也不错。", "下次还要那么快哦！", "刚才那一下……对我造成了深远的影响……好玩的那种。"],
	"landed": ["落地！", "（轻轻落地）……好了。", "站稳啦。", "回到地面了～", "四脚……啊不，两脚着地！", "谢谢你放我下来。……还想再来。", "（眯起眼睛）嘿嘿，好玩。", "落地！一次恰到好处的着陆～"],
	"poke": ["干嘛一直戳我～", "又戳！", "有事就说嘛，不用戳的。", "是真的啦！不用一直戳着确认！", "（鼓起脸）喵！不许戳了！", "戳够了没有呀？", "再戳我就咬你哦。……不是开玩笑的。", "又戳！这已经极其过分了喵！", "哼！你每一下都戳得一针见血！"],
	"wake": ["……我没睡！", "……！有事吗？", "刚才只是眯一会儿……", "……天亮了吗？", "……是不是有人叫我？", "嗯……醒着醒着。", "睡了一小觉，精神多啦～", "（猛地睁开眼）我在！", "我没睡！我在进行极其深刻的思考……"],
	"stretch": ["哈啊——……困了。", "（伸了个大懒腰）……舒服～", "刚才那个哈欠，不许笑。", "嗯——……猫就是要常常伸懒腰。", "……啊呜。失礼啦。", "哈啊——……一个宏伟的懒腰。"],
	"wing_stretch": ["（伸伸胳膊）……呼。", "站久了，活动一下～", "伸——展——……好了！", "猫的身体很软的哦。", "胳膊有点麻了……", "嗯，舒服多了。"],
	"giggle": ["嘿嘿……", "没什么～只是想到一件好玩的事。", "（缩起猫爪）……噗。", "不告诉你我在笑什么～", "嘻嘻……咳，没事。", "嘿嘿……想到一件极其好笑的事～"],
	"hum": ["哼哼……♪", "（小声）……♪", "♪～", "喵～喵～♪", "♪……（发现你在听，停了）", "刚才没在哼歌哦。", "（尾巴跟着打拍子）……♪", "♪～这首歌的旋律，宏伟吧？我刚编的。"],
	"pat": ["……！", "头发会乱的啦～", "（耳朵一下子压下去）……", "嗯……还、还挺舒服的。", "摸完了吗？", "（眯起眼睛）……喵。", "耳朵中间那里……有点痒。", "就一下哦。", "摸头……这手法，极其专业。", "（耳朵压下去）……力道恰到好处……"],
	"ask": ["那边……我可以过去看看吗？", "我想过去逛逛，可以吗？", "隔壁那块屏好像很好玩～能去吗？", "那边有什么呀？我想去看看。", "可以去隔壁玩一会儿吗？", "（尾巴朝那边甩）……能过去吗？", "喵～能过去吗？", "这是一次意义深远的出门申请……批准吗？"],
	"ask_yes": ["好耶，那我过去啦！", "那我出发了～", "谢谢！我去看一眼就回来。", "冲呀！", "嘿嘿，打扰啦。", "喵～那我走啦！"],
	"ask_no": ["好吧，那我不去了。", "嗯，忙完再叫我。", "知道啦～", "那我在这边玩。", "好吧……下次哦。"],
	"ask_quiet": ["……在忙吗？那我先不过去了。", "……那下次再问。", "好像在忙……那算了。", "没听到呀……那我等等。", "（耳朵耷拉了一下）……好吧。"],
	"listen": ["嗯？", "我在听～", "你说。", "（耳朵竖起来）嗯嗯。", "说吧，我听着。", "怎么啦？"],
	"no_key_soft": ["……原来是这样。", "嗯嗯，你继续说。", "……我记下了。大概。", "听起来好厉害。", "（点头点头）……嗯！", "虽然不太懂……但是我在听哦。"],
	"no_key_paused": ["AI 对话现在关着啦。右键勾上「AI 对话」，我就能好好回答你了。", "我的脑袋在休息～想好好聊的话，右键点一下「AI 对话」就行。……「十分钟后提醒我喝水」这种我记得住哦。"],
	"no_key": ["要先给我接上「脑子」才能聊天哦。（右键 → 设置 → 打开设定文件）……不过「十分钟后提醒我喝水」这种我记得住！"],
	"nod": ["嗯！", "好的～", "知道啦。", "没问题！", "（点点头）嗯嗯。", "收到喵。", "可以哦。", "极其同意！", "一针见血！就是这样～"],
	"love": ["爱心～送给你。", "心意送到啦，请签收！", "（举起猫爪）……嘿嘿。", "这个是谢礼，不许多想哦。", "爱心发射——！", "最喜欢这样安安静静的时候了……极其极其喜欢。"],
	"idea": ["我知道了！", "有了！", "想到啦～", "（耳朵一下子竖起来）啊！", "嘿嘿，我有个好主意。", "叮——灵光一闪！", "有了！这个点子将带来深刻的变革！"],
	"tea": ["请喝茶～", "刚泡好的，小心烫哦。", "要加牛奶吗？我喜欢加好多牛奶。", "来，歇一歇，喝口热的。", "（吹了吹）……不烫了，给你。", "茶泡好啦～", "这杯茶……温度恰到好处喵。"],
	"curious": ["……嗯？", "你在做什么？", "这是什么呀？", "（歪着头看）……", "好像很好玩的样子。", "让我也看看嘛。", "（歪头）……？", "那是什么？看起来极其可疑……"],
	"dizzy": ["……世界在转……", "好晕……", "眼前好多星星……", "（晃晃悠悠）喵……", "左边是哪边来着……", "让我缓一下……", "头好晕……世界瞬息万变……"],
	"stare": ["一直盯着我做什么～", "我脸上有东西吗？", "在看什么呀？", "（不知道眼睛往哪放）……", "再看我就要收费了哦。", "……被看得有点不好意思。"],
	"tickle": ["不、不痒！……噗。", "（咬着嘴唇忍住）……没感觉！", "住手……噗哈哈……", "那里不行……哈哈哈！", "（缩成一团）喵哈哈……", "犯规！……噗。"],
	"tickle_mad": ["停！喘不过气了……", "不许挠了！再挠我就跑了！", "（鼓起脸）到此为止！", "哼，我生气了。……真的。", "再挠我就咬你手指哦！"],
	"read": ["这本书好有意思～", "……原来是这样。", "这一页写得真好。", "（翻了一页）……嗯嗯。", "书里的猫好可爱。", "看书的时候不许戳我哦。", "再看一章就好。", "这本书极其深刻！……虽然我才看了一页。"],
	"please": ["拜托啦～", "就这一次嘛。", "可以拜托你一件事吗？", "（两只手绞在一起）求你啦。", "拜托拜托～", "拜托拜托！这件事对我至关重要！"],
	"hide_start": ["那我藏啦！数到十再来找～", "捉迷藏？好呀！闭上眼睛，数到十。", "我去藏了，不许偷看！", "嘿嘿，这次你肯定找不到。", "开始啦，不许看！", "数到十哦，慢慢数～", "猫最会藏了，你找得到吗？"],
	"hide_found": ["被发现了！你眼睛好尖。", "明明藏得很好的……", "怎么一下就找到了嘛。", "尾巴露出来了吗？可恶……", "哼，下次藏得更好。", "啊，被抓到了～", "被找到了！你的眼力一针见血……"],
	"hide_bored": ["……没人来找我。我自己出来了。", "还在找吗？我出来啦。", "等了好久……我投降。", "（探出头）……你是不是忘了我？", "好无聊……不玩了。"],
	"hide_go_poke": ["还没藏好！等一下嘛。", "不许看！我还在找地方。", "闭眼闭眼！", "犯规，还没藏好！", "再等一下下～"],
	"hide_no_room": ["这块屏两边都连着别的屏……没地方藏啦。"],
	"hide_stay": ["现在要待着别动呢……那就不藏了。"],
	"focus_on": ["好！我陪你专心 %d 分钟。我在旁边，不出声。", "%d 分钟，开始啦。", "嗯，%d 分钟。你专心，我帮你看着。", "%d 分钟专心时间～我会很安静的。", "开始计时！%d 分钟，加油。", "（竖起耳朵）%d 分钟，我守着你。", "专心模式开始！这 %d 分钟，意义深远！"],
	"focus_poke": ["嘘，还剩 %d 分钟，专心哦。", "（小声）专心专心，还有 %d 分钟。", "不可以分心～还剩 %d 分钟。", "（小声）还有 %d 分钟，再坚持一下。", "嘘——%d 分钟后再陪你玩。"],
	"focus_half": ["（小声）一半啦。还剩 %d 分钟。", "（小声）过一半了，再坚持 %d 分钟。", "（小声）……还剩 %d 分钟。", "（小声）好厉害，还有 %d 分钟。", "（小声）加油加油，%d 分钟。", "（尾巴轻轻甩了一下）还剩 %d 分钟。"],
	"focus_done": ["%d 分钟到啦！辛苦了，去看看远处、伸个懒腰。", "%d 分钟结束～喝口水，看看窗外。", "%d 分钟，完成了！歇一歇。", "叮——%d 分钟到了！起来活动一下。", "%d 分钟，好厉害！奖励自己休息一下吧。", "%d 分钟到啦。像猫一样伸个懒腰～", "完成 %d 分钟！我一直看着呢。", "%d 分钟，完成了！你刚才极其专注。这是一个里程碑～"],
	"focus_stop": ["好，那先歇一歇。下次再来。", "嗯，已经很努力啦。", "没关系，累了就歇。", "那就到这里～", "好哦，休息休息。", "停下也没关系的。"],
	"focus_again": ["休息好了吗？要再专心一轮吗？", "歇够了的话，再来一轮？", "五分钟到啦。还要继续吗？我随时可以～", "精神回来了吗？再来一轮？", "要不要再来一次？我陪你。"],
	"focus_tea": ["（端着茶）%d 分钟辛苦啦。刚泡好的，趁热。", "%d 分钟到了。茶泡好了，先歇一歇。", "（递过杯子）%d 分钟，完成！喝口茶，看看远处。", "%d 分钟～奖励你一杯热茶。", "%d 分钟到啦！茶刚好不烫了。"],
	"focus_away": ["%d 分钟到啦。刚才好一阵没见你动鼠标，是去忙别的了吗？这轮也算数。", "%d 分钟到了。你刚才是不是走开了一会儿？……也算数哦。", "%d 分钟。刚才好安静……是去拿东西了吗？这轮也算。", "%d 分钟结束～你刚才溜出去了吧？我看到了。算你过。", "%d 分钟到了。你刚才不在的时候，我帮你守着呢。"],
	"focus_rest": ["好，那好好休息。", "嗯，休息也很重要。", "那就多歇一会儿～", "休息的时候可以摸摸我哦。", "去喝口水吧。", "好～我也趴一会儿。"],
	"thumbsup": ["做得好！", "嗯，这个可以！", "很棒哦～", "好厉害！", "（竖起大拇指）赞！", "满分！", "不愧是你。", "干得漂亮！一针见血！"],
	"peace": ["耶～", "（比了个耶）嘿嘿。", "这样？好看吗？", "拍照要拍好看一点哦。", "耶！", "耶！极其可爱的比耶～"],
	"rps_rock": ["剪刀、石头、布！", "来！石头剪刀布～", "剪刀石头——布！", "出吧！石头剪刀布。", "这次我不会输哦。剪刀石头布！", "准备——出！"],
	"rps_scissors": ["剪刀、石头、布！", "来！石头剪刀布～", "剪刀石头——布！", "出吧！石头剪刀布。", "这次我不会输哦。剪刀石头布！", "准备——出！"],
	"rps_paper": ["剪刀、石头、布！", "来！石头剪刀布～", "剪刀石头——布！", "出吧！石头剪刀布。", "这次我不会输哦。剪刀石头布！", "准备——出！"],
	"thrown": ["哇——飞起来啦！……落地！", "猫在空中会转身的，落地稳稳的～", "喵！两脚着地，满分！", "飞出去又落回来，嘿嘿，好玩！", "落地成功～要不要再来一次？", "飞、飞出去了！这极其刺激！"],
	"thrown_hard": ["飞——！……落地！稳稳的～", "这么高都没事，因为我是猫！", "哇哦，飞好远！再来一次！", "嘿嘿，猫咪是摔不倒的哦～", "满分落地！耶～", "好刺激！心在扑通扑通跳～"],
	"follow_on": ["收到！跟紧你～", "好，你带路。", "你走到哪儿，我跟到哪儿。", "出发！我跟着你。", "嘿嘿，跟屁虫上线。"],
	"follow_off": ["好，那我在这儿待着。", "嗯，不跟了。", "那我自己玩一会儿。", "好吧，我在这边等你。", "知道啦～"],
	"follow_tired": ["跟累了……我歇一会儿。", "走了好多路，我在这儿休息一下。", "腿有点酸……歇一下。", "你走得好快……喘口气。", "（停下来）……让我休息一下嘛。"],
	"seek": ["我过来一下～", "这边好无聊，我换个地方。", "我过去看看你在做什么。", "（悄悄走过来）……", "嘿嘿，我来啦。"],
	"seek_arrive": ["在忙什么呀？", "我就在旁边待一会儿，不打扰你。", "路过～", "（蹭到你旁边）……", "找到你啦。"],
	"poke_face": ["脸，不可以戳～", "（脸红）……都戳红了。", "我的脸不是棉花糖！", "（鼓起脸）……哼。", "再戳就要咬你手指了哦。", "噗……好痒。"],
	"poke_top": ["耳、耳朵！（脸红）", "猫耳朵很敏感的……轻一点。", "（耳朵抖了一下）……！", "耳朵不是把手啦。", "要摸耳朵的话，要先说一声。", "（耳朵往后撇，脸红）……喵。", "耳朵里面有毛毛，会痒。"],
	"poke_knot": ["这颗星星好看吧？是我最喜欢的发饰。", "别拽吊坠，会掉的。", "星星会一闪一闪的哦。", "……发饰歪了吗？", "这是从夜空里摘下来的——骗你的。", "星星只给你看，不给你拿。"],
	"poke_tail": ["……！尾、尾巴！", "尾巴不可以突然碰！", "尾巴是自己在摇的，不是我在摇。", "（尾巴一下子炸毛）喵！", "拽尾巴是犯规的！", "尾巴……有点痒。", "尾巴很怕痒的。"],
	"poke_wing": ["……我没有翅膀啦。", "背后？只有尾巴哦。", "那里什么也没有～", "要是有翅膀就好了。", "（回头看了看）……？", "想看翅膀的话，去找白龙吧。"],
	"poke_feet": ["……！是脚。噗……", "不要碰鞋子嘛。", "厚底鞋很重的，踩到会痛哦。", "（往后跳了一步）……！", "袜套会滑下来的啦。", "脚很怕痒……"],
	"hold": ["手被抓住了……", "牵手？", "这是你的手呀。", "（爪子……啊不，手被握住了）", "嗯……好暖。", "……要牵多久？"],
	"hold_long": ["就这样待一会儿，也可以啦。", "还要牵着吗？", "手心出汗了……抱歉。", "（尾巴悄悄卷过来）……", "嘿嘿……"],
	"hold_off": ["松开了。", "嗯。", "（悄悄看了看自己的手）……", "牵完啦。", "……好吧。"],
	"rps_win": ["我赢啦！", "嘿嘿，赢了～", "胜者是我！", "猫的反应很快的哦。", "耶，我赢了！", "赢啦！这是一场宏伟的胜利！"],
	"rps_lose": ["输了……再来一局！", "你好厉害……下次我会赢的。", "不服！再来！", "呜……怎么会输。", "刚才那局不算！", "输了……局势瞬息万变啊。"],
	"rps_tie": ["一样的！再来。", "平局，不算，再来！", "不分胜负～", "又一样？我们心有灵犀吗？", "再来再来！", "平局！我们的默契极其深刻！"],
	"wink": ["这是秘密哦～", "交给我吧！", "（眨眼）……懂了吧？", "嘿嘿，你知我知。", "放心～"],
	"memo": ["嗯，记下了。", "写在小本本上了～", "记好啦，不会忘的。", "（写了几笔）……记好了。", "放心，我记性很好的。", "已经画了个星星标记。", "到时候我会提醒你哦。", "记下了！这一条至关重要。"],
	"duster": ["这里也擦一擦～", "一尘不染！", "灰尘，走开！", "（拿尾巴扫了扫）……干净了。", "桌面要干干净净的。", "嘿咻嘿咻。", "图标上也落灰了吗？", "打扫完毕！", "擦干净了！屏幕焕然一新～"],
	"lonely": ["……有点无聊。", "在忙吗？", "……", "（用尾巴画圈圈）……", "好想有人陪我玩……", "（耳朵耷拉着）……", "今天都没人理我。", "喵……", "要是能说说话就好了。", "一个人待着……极其无聊。"],
	"welcome_back": ["欢迎回来！", "你回来啦～", "去哪儿了呀？", "等你好久了。……才没有。", "（耳朵竖起来）回来了！", "嘿嘿，欢迎回来。", "欢迎回来！你不在的时候，桌面经历了深刻的变革……其实没有。"],
	"shake": ["不是的！", "不对不对。", "不行～", "才不要。", "（摇头）不要。"],
	"shy": ["……", "别、别这样说嘛……", "（脸红了）……", "（低下头）……", "不许看！", "（耳朵变成飞机耳）……", "突然说这种话……", "别、别看了……极其害羞的……"],
	"laugh": ["哈哈哈！", "噗哈……好好笑。", "（笑得眼睛都眯成缝）喵哈哈……", "哈哈，你好有趣。", "笑死我了……", "嘿嘿嘿～", "哈哈！这个极其好笑！"],
	"excited": ["真的吗！？", "好耶！", "（眼睛亮晶晶）好期待！", "哇——！", "（尾巴甩个不停）快快快！", "超级开心！", "极其极其开心！"],
	"think": ["嗯……", "让我想想。", "是什么来着……", "（歪头）唔……", "（尾巴尖绕着圈）……", "嗯——", "想不起来了……", "好难哦。", "等一下，快想到了……", "这个嘛……", "嗯……这是一个极其关键的问题。", "这个问题……错综复杂。"],
	"surprise": ["……！", "吓我一跳！", "嗯？！", "喵！？", "（眼睛瞪得圆圆的）……！", "什么什么？", "诶？", "突然吓我！", "吓！局势瞬息万变！"],
	"cry": ["……", "有点难过……", "我、我没有哭。", "（耳朵耷拉下来）……", "呜……", "……不要管我啦。", "呜……极其委屈……"],
	"smug": ["哼哼～", "那当然！", "这种程度，小菜一碟。", "（得意地眯起眼）怎么样？", "嘿嘿，厉害吧。", "夸我夸我～", "本猫出马，一个顶俩。", "知道我的厉害了吧？", "哼哼，这是当然的！我的判断一针见血～"],
	"bow": ["请多指教！", "好的～", "你好呀。", "（鞠躬）谢谢你。", "请多关照～", "辛苦啦。", "初次见面……不对，又见面了。", "嗯，拜托了。"],
	"fly": ["……刚才跳得好高！你看到了吧。", "要是会飞就好了。", "跳——！……落地。", "猫跳得很高的哦。", "嘿！差点摸到屏幕顶了。", "再跳一次！", "刚才那一跳！极其完美的抛物线！"],
	"tail_watch": ["尾巴？没在摇。你看错了。", "它自己动的，跟我没关系！", "这条尾巴有它自己的想法……", "（瞪着尾巴）……停下！", "尾巴摇不代表什么……真的。", "嘿嘿，被你发现了。", "尾巴？它只是在进行极其正常的摆动！"],
	"shake_off": ["……呼！", "站久了，抖一抖～", "（甩甩头）……清爽多了。", "抖——抖——好了！", "毛都乱了……", "重新站好！"],
	"sit": ["站久了，坐一下～", "我坐一会儿哦。", "……尾巴压到了。好了。", "坐着也看得到你。", "歇一会儿就起来。", "地板有点凉……"],
	"sit_poke": ["好，我起来～", "等一下，我站起来。", "有事吗？我起来说。", "才不是在偷懒！"],
	"happy": ["太好了！", "（眼睛笑成两道弯）好耶！", "嘿嘿，好开心。", "（尾巴甩起来）耶～", "开心！", "今天是好日子！", "今天的心情：极其好！"],
	"wave": ["你好～", "嗨！", "（挥挥手）我在这儿！", "看这边看这边～", "嘿～", "（挥了挥猫爪）喵～", "你好呀！今天也要极其有精神哦～"],
	"nya": ["喵～", "喵？", "喵呜～♪", "（小声）喵。", "喵～今天也是好天气。", "喵！……嘿嘿，叫一声而已。", "喵～这一声，恰到好处。"],
	"paw": ["喵～（猫爪招招）", "猫爪招招～好运来。", "（举起猫爪）喵！", "招财猫上班中～", "爪子，给你看。软的哦。", "（猫爪招了招）过来嘛～"],
	"hop": ["嘿！", "蹦——！", "跳一下！", "（蹦了一下）嘿嘿。", "精神满满～", "蹦一下，心情变好了！"],
	"tail_swish": ["（尾巴甩了甩）……嘿嘿。", "尾巴自己在摇……不关我的事。", "尾巴今天心情不错。", "（尾巴甩来甩去）～", "甩一甩，好舒服。"],
	"ear_flick": ["（耳朵抖了抖）……嗯？", "好像听到什么了。", "（耳朵转了一下）……是你在叫我吗？", "耳朵痒痒的。", "嗯……刚才有声音吧？"],
	"hips": ["（叉腰）哼哼～", "本猫巡视一圈！", "（叉着腰）桌面一切正常！", "哼哼，今天也很厉害。", "叉腰！这个姿势极其有气势吧？"],
	"clasp": ["（乖乖站好）……", "我很乖的哦。", "嘿嘿，乖巧模式。", "（两手叠在身前）在这儿等你。", "今天也乖乖的～"]
}
const LINES_HI := {
	"click": ["又点我～想我了？", "在！", "嘿嘿，叫我干嘛。", "（耳朵转过来）嗯哼？", "第几次点我啦？", "我知道是你～", "点一下要给一条小鱼干哦。", "又点我～是不是极其想我？", "点一下，需要一条宏伟的小鱼干作为报酬！"],
	"chat": ["我在旁边哦。你慢慢忙。", "今天也是和你一起的一天～", "你认真的样子，有点帅。……就一点点。", "要不要偷偷摸鱼一下？我不告诉别人。", "水喝了吗？我数着呢。", "（偷偷看着你）……", "晚上要早点睡哦。熬夜的人会被猫偷走小鱼干。", "嘿嘿，没事，就是想叫叫你。", "你今天的表情……是不是累了？", "等你忙完，陪我玩一会儿好不好。", "（尾巴悄悄绕了个圈）……今天心情很好。", "你认真的样子……极其帅。……就一点点哦。", "偷偷摸鱼一下嘛，这个提议一针见血！", "你喝了一口水。……这是今天最深刻的变革。"],
	"drag": ["又来！抓稳哦。", "飞咯～", "要带我去哪儿玩？", "嘿嘿，就知道你会拎我。", "（晃着腿）这样好好玩！", "这次要去哪儿？出发！", "拎稳一点，我很贵的～", "又拎我！好耶！"],
	"high": ["哇——好高！", "再快一点也可以哦！", "好高！……超好玩！", "（腿蹬个不停）飞咯——！", "从这儿看，你的桌面好乱～", "这个视野……宏伟！"],
	"carry": ["抓紧一点哦～", "要带我去兜风吗？", "嘿嘿，坐专车～", "慢点开，司机。", "（舒服地眯起眼睛）……", "去哪儿都行，别把我弄丢就好。", "（腿晃来晃去）……这样好舒服。"],
	"calm": ["好玩！下次还要！", "嘿嘿，刚才好快。", "心还在扑通扑通跳……好玩的那种。", "慢下来也好，晃着舒服。", "（眯起眼睛）……再走一会儿。", "哼哼，我一点都不怕。"],
	"landed": ["安全着陆！", "下次再飞高一点哦。", "嘿，十分！", "落地完美～", "谢谢司机～", "还想再来一次！", "落地完成，恰到好处！给我打满分～"],
	"poke": ["哼。", "我生气了哦！……真的生气了。", "哼！下次我也要戳回来！", "你就是喜欢戳我对吧？", "戳了三下，欠我三条小鱼干！", "戳不倒的！……但是会生气！", "又来？", "好啦好啦！我在！不用一直戳！", "戳我？这是极其危险的行为！", "（鼓起脸）……这笔账，我会极其认真地记下来！"],
	"wake": ["……醒了。", "你还在啊……那就好。", "（迷迷糊糊）……刚才梦到小鱼干了。", "再让我睡五分钟嘛……", "嗯？……我睡了多久？", "我没睡！我是在极其认真地守着你……"],
	"wing_stretch": ["（伸懒腰）……要不要一起伸？", "伸——！……你也伸一下。", "坐那么久，你肩膀不酸吗？", "跟着我做，伸——", "（伸到一半偷看你）……嘿嘿。", "舒服～"],
	"stretch": ["被你看到了？", "（小声）刚才没打哈欠……", "哈啊——……你也困了吗？", "打哈欠会传染哦，你也打一个。", "困了……好想找个暖和的地方趴着。"],
	"giggle": ["不许看我笑！", "你好奇怪……噗。", "嘿嘿，想到你刚才的样子。", "（偷偷笑）……没事～", "不告诉你～"],
	"hum": ["……♪ 听到了？", "♪……你也想一起唱？", "♪喵～喵～", "（哼着哼着看了你一眼）……♪", "这首歌是给你的哦。♪"],
	"pat": ["……还行。", "可以再摸一下。", "（主动把头凑过来）……", "喵～舒服……", "耳朵后面也要～", "（呼噜呼噜）……", "摸得很熟练嘛。", "就是这里……嗯。", "再摸十下就原谅你。", "喵～极其、极其舒服……", "就是这里！位置恰到好处！"],
	"ask": ["我能过去吗？", "隔壁借我逛一下嘛～", "那边好像有好玩的！去看看？", "我想去探险，可以吗？", "带回来纪念品给你，让我过去嘛。", "喵～拜托拜托，就去一小会儿！", "隔壁那块屏，看起来极其好玩……喵？"],
	"ask_yes": ["那我不客气啦！", "出发！", "冲呀——！", "等我带好消息回来～", "嘿嘿，走咯。", "喵！谢谢你～"],
	"ask_no": ["好吧……那我在这边等你。", "知道啦，我在这边。", "哼，那你要陪我玩。", "好吧好吧。", "那我就黏在你这边了。"],
	"ask_quiet": ["那我先在这边待着。", "没听到吗……那我等会儿再问。", "（戳戳）……好吧，你先忙。", "嗯……不打扰你。", "忙完记得理我哦。"],
	"listen": ["嗯，我在听。", "慢慢说～", "（耳朵竖得直直的）说吧。", "你说什么我都听。", "我在呢。"],
	"no_key_soft": ["嗯嗯，你说的我都听着。", "虽然不太懂……但你跟我说话我就很开心。", "嘿嘿，然后呢？", "原来如此～", "（认真点头）嗯！", "再多说一点嘛。"],
	"nod": ["交给我！", "嗯，可以～", "包在我身上！", "好哦！", "没问题喵。", "极其赞成！"],
	"love": ["……喜欢你。说一次就够了！", "（眨了一下眼）只给你一个人。", "爱心发射！接住哦。", "这个心是真的，不是谢礼。", "嘿嘿，收好了。", "爱心心～", "最喜欢你了！极其极其喜欢！"],
	"idea": ["有个主意！", "等等，我有个想法！", "嘿嘿，我想到一个坏主意。", "（耳朵噌地竖起来）有了！", "听我说听我说！", "我有一个坏点子……它将带来深刻的变革。嘿嘿。"],
	"tea": ["喝口茶，歇一歇。", "加几块糖？……我记得你的口味。", "茶泡好了～这次我自己没偷喝。", "趁热喝，喝完摸摸我。", "（端过来）特制的，只有你有。"],
	"curious": ["我在看着你哦。", "你刚才在笑？笑什么～", "你在干嘛呀？让我看看。", "（一只耳朵竖起来）……嗯？", "这个是什么？好玩吗？"],
	"dizzy": ["别转了……", "你怎么有三个……", "（晕乎乎）……都怪你。", "世界在转……你要负责。", "眼前全是小鱼干……", "转、转晕了……世界瞬息万变……"],
	"stare": ["看什么～", "那、那我也看着你……算了，不看了。", "谁先眨眼谁输……我、我输了。", "看够了吗？", "被你看得耳朵都热了。", "我……好看吗？", "一直盯着我？……我是不是极其可爱？"],
	"tickle": ["噗……你好坏。", "犯规！……哈哈。", "就知道你会来这招……哈哈哈！", "（笑得直抖）喵哈哈……", "等我挠回去！", "哈哈哈住手！这极其犯规！"],
	"tickle_mad": ["不许再挠了！哼。", "欺负人……停！", "再挠我就咬你哦！真的咬！", "（鼓脸）不理你了。……三秒。", "我要生气了！……噗，不行，忍不住。"],
	"read": ["我在旁边看书，你忙你的～", "这本书讲的是一只偷星星的猫。", "要不要我念给你听？", "（看着书偷看你）……", "看到好笑的地方了，嘿嘿。"],
	"please": ["对不起嘛……原谅我。", "拜托～", "（眼巴巴地看着你）求你啦。", "就一次，好不好～", "答应我嘛。"],
	"hide_start": ["这次一定藏到你找不到！", "看我藏哪儿～先闭眼。", "嘿嘿，我要藏到最难找的地方。", "数慢一点哦！", "找不到我的话要请我吃小鱼干。"],
	"hide_found": ["被找到了……下次藏得更好。", "其实也想被你找到……才没有！", "你是不是偷看了！", "怎么每次都被你找到啊……", "嘿嘿，被抓到了～"],
	"hide_bored": ["你都不来找我！我自己出来了，哼。", "真的不来找吗……", "（自己跑出来）……你是不是忘了我。", "等得尾巴都麻了。", "好吧，算你赢。"],
	"hide_go_poke": ["还没藏好！不许偷看！", "犯规！还没藏好。", "闭眼闭眼！", "你偷看了对吧！", "再等一下嘛～"],
	"focus_on": ["交给我！%d 分钟里谁都不许打扰你。", "%d 分钟。我在旁边陪着你。", "开始！%d 分钟，我比你还认真。", "%d 分钟后见～我会乖乖的。", "好，%d 分钟。你加油，我也加油。", "%d 分钟，我当你的监工！"],
	"focus_poke": ["（小声）我在呢，还有 %d 分钟。", "不许偷懒！还剩 %d 分钟。", "嘘……%d 分钟之后再陪我玩。", "（用尾巴戳戳）专心，还有 %d 分钟。", "现在戳我不算数哦，还剩 %d 分钟。", "（小声）忍住，%d 分钟后随便摸。", "还有 %d 分钟，你可以的。"],
	"focus_half": ["（小声）好认真……还有 %d 分钟。", "（看了你一眼）过一半啦，还剩 %d 分钟。", "（小声）加油，%d 分钟。", "（小声）我也在陪你努力哦，还有 %d 分钟。", "（小声）你好厉害，再 %d 分钟。", "（小声）坚持住，%d 分钟。"],
	"focus_done": ["%d 分钟到啦！做得好。起来休息五分钟，喝口水。", "%d 分钟！你超棒的。摸摸我当奖励吧～", "叮！%d 分钟完成。去伸个懒腰，跟我一起。", "%d 分钟结束！今天的你也很厉害。", "%d 分钟到了～我一直陪着呢，你看到了吗？"],
	"focus_stop": ["好，已经很好了。", "先休息，我等你。", "累了就停，我不会说你的。", "嗯嗯，下次再来～", "歇着吧，我陪你。", "今天就到这里也很好。"],
	"focus_again": ["状态回来了吗？再专心一会儿？", "我准备好了，你呢？", "再来一轮！我给你加油。", "休息够了吧～继续继续！", "要不要再冲一次？", "我还能陪你一轮哦。"],
	"focus_tea": ["%d 分钟到了。茶是掐着点泡的，温度刚好。", "（端过来）%d 分钟辛苦了～特制奶茶！", "%d 分钟！喝口茶，然后陪我玩一下。", "%d 分钟完成，奖励一杯热茶～", "叮，%d 分钟。茶都给你晾好了。"],
	"focus_away": ["%d 分钟结束～刚才你好像不在？我一直在这儿哦。", "%d 分钟到啦。你溜走的那会儿，我帮你守着桌面呢。", "%d 分钟。你刚才是不是去偷吃东西了？算你过～", "%d 分钟到了。下次走开要跟我说一声嘛。", "%d 分钟。你不在的时候好安静……这轮也算数。"],
	"focus_rest": ["休息好了再说，我陪着。", "今天已经很努力了。", "好好休息～可以摸我解压。", "躺一会儿吧，我在这儿。", "放空一下～像猫一样。", "嗯，歇着吧。"],
	"thumbsup": ["很好！", "这个值得点赞！", "不愧是你～", "（大拇指竖得高高的）超棒！", "给你盖个小猫章。"],
	"peace": ["耶～拍好看一点。", "比个耶，你也来一个！", "（歪头比耶）可爱吧？", "合照合照！", "耶！这张要存起来哦。", "嘿嘿，耶～"],
	"thrown": ["哇——飞了！落地满分～", "再扔远一点我也接得住。", "喵！再来！", "扔猫是不对的！……但是好好玩。", "下次扔之前说一声，我好摆个落地姿势！"],
	"thrown_hard": ["飞好远！……落地稳稳的，厉害吧？", "想把我摔晕？没门～猫是摔不晕的。", "嘿嘿，再用力一点也没关系哦！", "落地！十分！给我打十分！", "这一下……极其刺激！再来！"],
	"follow_on": ["好，你去哪儿我跟到哪儿。", "嗯，跟着你～", "出发！小尾巴上线。", "等等我！", "嘿嘿，你甩不掉我的。", "牵着走也可以哦。"],
	"follow_off": ["好，我在这儿等你。", "我在这儿歇着～", "那你要快点回来。", "好吧，不跟了……", "我就在这儿，别忘了我哦。"],
	"follow_tired": ["你走得好快……我喘口气。", "走太远了，我歇会儿。", "腿好酸……背我嘛。", "（站住不动）不走了不走了。", "跟不上了……等等我嘛。"],
	"seek": ["陪我一会儿嘛。", "能不能陪我一下？", "我来找你啦～", "（悄悄靠过来）……", "一个人好无聊，我过来了。", "嘿嘿，偷偷过来看你。"],
	"seek_arrive": ["找到你啦！陪我一会儿。", "在你旁边比较安心。", "（蹭蹭）……就待一会儿。", "你在忙？那我在旁边看着～", "嘿嘿，我来啦。"],
	"poke_face": ["脸不是年糕啦！", "（鼓起脸）这样戳不动了吧？", "戳脸要收费，一下一条小鱼干。", "噗——漏气了。", "啊呜！……假装咬一口。", "我的脸软吧？", "再戳就戳回去！"],
	"poke_top": ["耳朵……只给你碰。", "我的耳朵很可爱吧？", "（耳朵抖抖）……痒。", "要摸就好好摸嘛。", "耳朵后面才是最舒服的地方哦。", "（耳朵一下子竖起来）……喵？", "轻轻的……对，就这样。"],
	"poke_knot": ["这颗星星，我每天早上都擦得亮亮的。", "想要的话……下次送你一颗小的。", "星星吊坠会叮叮响哦，你听。", "别拽啦，会歪的～", "好看吗？好看吧！", "这颗星星是我的宝贝。"],
	"poke_tail": ["又碰尾巴！", "尾巴摇得停不下来了……都怪你。", "（尾巴甩来甩去）……抓不到～", "尾巴根不行！……噗。", "哼，尾巴是不给摸的……就一下。", "你是不是很喜欢我的尾巴？", "（尾巴甩了你一下）……哼。"],
	"poke_wing": ["我没有翅膀啦，只有尾巴。", "背后痒痒……帮我挠挠。", "那里是后背啦～", "你在找什么？翅膀在白龙那儿。", "（转了一圈）……什么都没有哦。", "嘿嘿，抓不到。"],
	"poke_feet": ["脚好痒！哈哈哈！", "不要戳脚……噗。", "再戳我就踩你哦。", "（往后跳开）……！", "厚底鞋踩人很痛的哦～", "袜套要掉了啦！"],
	"hold": ["要牵手？", "你的手好暖和。", "（握回去）……嗯。", "牵住了～不放了。", "嘿嘿，抓到你了。", "（尾巴也绕过来了）……", "手好大……", "那就牵着吧。", "牵手……这是一个意义深远的决定。"],
	"hold_long": ["那就多牵一会儿。", "一直牵着……也不是不可以。", "（轻轻晃了晃手）……", "手都捂热了。", "嘿嘿……不想放。", "就这样，好安心。", "（悄悄靠近一点）……", "还要牵多久？……多久都行。", "就这样牵着，极其安心。"],
	"hold_off": ["不牵了吗……", "才没有舍不得！", "（看着自己的手）……", "好吧……下次还要牵哦。", "哼，松得这么快。", "……手还暖着。", "嗯。"],
	"rps_win": ["你太好猜了～", "你的手刚才犹豫了一下，我看到了。", "嘿嘿，又赢了！", "猫的直觉！", "认输吧～", "我赢了！一次宏伟的胜利～"],
	"rps_lose": ["不算！再来！", "你是不是偷看了！", "可恶……再来一局！", "（鼓脸）……下一局我一定赢。", "哼，让你一局。", "输了？这极其不科学！再来！"],
	"rps_tie": ["一样！再来。", "又一样？你会读心吗？", "心有灵犀～再来！", "平局……不服！", "嘿嘿，我们好有默契。", "又平局！这默契极其可疑……"],
	"wink": ["这是我们俩的秘密～", "你懂的。", "（眨眼）嘿嘿。", "嘘——", "放心交给我吧！", "被你看穿了？"],
	"memo": ["这件很重要，画个星星。", "今天的事，一件一件都记在小本本上了。", "记住啦～忘了你就揉我耳朵。", "（写写画画）……还画了个你。", "放心，我替你记着。"],
	"duster": ["灰尘，离开这张桌面！", "这里的整洁，由我来守护～", "（用尾巴扫扫）……干净了吧？", "你的桌面我包了。", "打扫完要摸摸头奖励哦。"],
	"lonely": ["陪我一会儿嘛。", "要是能说说话就好了……", "（用尾巴画圈圈）……你在忙吗？", "好无聊……想你陪我玩。", "（远远地看着你）……", "理理我嘛。", "你再不理我，我就要极其生气了……"],
	"welcome_back": ["终于理我了！", "回来了……我才没在等。", "欢迎回来～我好无聊。", "去哪儿了？要老实交代。", "（蹦起来）回来啦！", "等你好久啦……摸摸头补偿。", "你不在的时候，我数了好多遍桌面图标。", "嘿嘿，欢迎回来。", "你终于回来了！我等了极其、极其久！"],
	"shake": ["才没有！", "不要～", "才不是那样！", "（使劲摇头）不对不对。", "哼，不行。", "不要不要。"],
	"shy": ["别一直看着我……", "别这样说嘛……", "（耳朵变红了）……", "（眼睛不知道往哪看）……", "你好坏……", "突然说这个，犯规。", "（尾巴不停地甩）……才没有开心。", "别这么说……这极其犯规……"],
	"laugh": ["噗，你好好笑。", "哈哈，有点意思～", "（笑得肩膀直抖）……喵哈哈。", "你是笨蛋吗……哈哈。", "笑死了，再来一个！", "哈哈哈！你极其好笑！"],
	"excited": ["好耶！超开心！", "（眼睛亮亮的）快说快说！", "真的吗真的吗！", "（尾巴甩成螺旋桨）……！", "我等不及了！", "真的吗！极其、极其好的消息！"],
	"think": ["你会喜欢什么样的礼物呢……", "下次你来，要说什么好呢。", "（闭上眼睛）……在想你的事。", "嗯……今天晚饭吃小鱼干好不好。", "想到一个恶作剧……不告诉你。", "我在思考一个极其重大的问题：晚饭吃几条小鱼干。"],
	"surprise": ["吓到我了！", "突然干嘛！", "（嘴巴张成小圆圈）……！", "喵！？你什么时候来的！", "下次要先咳嗽一声！", "哇！吓我一跳！极其过分！"],
	"cry": ["你不理我……", "有点委屈……", "（抽鼻子）……没哭。", "呜……要摸摸头才会好。", "（眼睛湿湿的）……哼。", "呜……我极其委屈……"],
	"smug": ["可以夸我哦～", "怎么样！", "（下巴一抬）本猫厉害吧？", "哼哼，再多夸几句。", "这是当然的～", "怎么样！本猫的计划是不是很宏伟？"],
	"bow": ["欢迎回来～", "辛苦啦！", "今天也请多关照～", "（鞠躬）谢谢你一直陪着我。", "嘿嘿，见面礼。"],
	"fly": ["看到了吗！跳得好高！", "差一点就摸到屏幕顶了！", "再来一次，这次跳更高！", "跳——！……接住我！", "猫跳高可是天才哦。", "嘿！落地满分。"],
	"tail_watch": ["尾巴，不许自己乱摇……被你看到了。", "又摇了……都怪你。", "（盯着尾巴）……它就是停不下来嘛。", "看什么！尾巴想摇就摇。", "尾巴说它喜欢你。……尾巴说的，不是我。", "嘿嘿，被发现了。", "尾巴说它极其喜欢你。……尾巴说的，不是我！"],
	"shake_off": ["呼，舒服了。", "头发乱了没？帮我看看。", "（抖抖耳朵）……清爽！", "抖一抖，烦恼都抖掉～", "你也抖一抖？", "嘿嘿，满血复活。"],
	"sit": ["腿酸了，坐一会儿。", "你也歇歇～", "坐在这里看你工作。", "（抱着尾巴坐下）……", "陪我坐一会儿嘛。", "地板凉凉的，好舒服。", "坐下休息……极其明智的选择。"],
	"sit_poke": ["刚坐下……好，起来了。", "要我起来？……嘿咻。", "又戳我～好啦好啦。", "（伸手）拉我起来。"],
	"happy": ["太好了！……嘿嘿，被你看到了。", "（笑得眯起眼）耶！", "好开心好开心～", "（尾巴甩起来）今天最棒！", "嘿嘿，都是因为你。", "开心！极其开心！都是因为你～"],
	"wave": ["嗨！看到你就挥一下～", "（挥手）这边这边！", "（挥猫爪）喵～", "哟！", "我在这儿哦～"],
	"nya": ["喵～叫你一声。", "喵呜～♪ 听到了吗？", "喵！……没什么，就是想喵一下。", "喵喵～你也喵一个？", "喵～（等你喵回来）", "这一声喵，意义深远哦。"],
	"paw": ["（猫爪招招）快过来～", "喵～被招到了吗？", "这个爪子，专门招你的。", "嘿嘿，猫爪攻击！……开玩笑的。", "爪子软不软？不给摸。", "招一招，好运极其旺盛～"],
	"hop": ["看我跳！", "嘿咻！跳得高吧？", "（蹦了一下）今天的我，极其轻盈！", "再蹦一下也可以哦～", "蹦！……落地满分。"],
	"tail_swish": ["尾巴又自己摇起来了……都怪你。", "（尾巴甩得欢）今天心情好～", "看，尾巴在跟你打招呼。", "尾巴说：再看一会儿也可以。", "这条尾巴，摇得恰到好处吧？"],
	"ear_flick": ["（耳朵抖抖）……我在听哦。", "你在小声说我坏话？耳朵都听到了。", "耳朵竖起来了～有什么好消息？", "嘿嘿，耳朵很灵的。", "（耳朵抖了抖）极其灵敏的耳朵，什么都听得到。"],
	"hips": ["（叉腰）怎么样，有气势吧？", "巡视完毕！这块桌面归我管。", "哼哼～夸我。", "叉着腰的我，是不是很可靠？", "（叉腰）有我在，放心吧！"],
	"clasp": ["乖不乖？夸一下嘛。", "（乖乖站好）……这样可以吗？", "乖巧！……维持三秒。", "嘿嘿，乖乖的我，极其难得哦。", "乖乖等你忙完～"]
}
const LINES_COLD := {
	"click": ["……嗯？有事吗？", "我在……请说。", "（耳朵转过来，又转回去）……", "……叫我？", "（耳朵往后撇）……这一下，极其突然……"],
	"poke": ["……不要突然戳我！", "……这是什么意思嘛。", "（鼓起脸）……不要一直戳。", "我们还不熟吧……", "（鼓着脸）……局势……瞬息万变……"],
	"poke_face": ["……脸，不可以。", "（别过脸）……别这样。", "……！", "（愣了一下）……"],
	"poke_top": ["（低下头）……耳朵不可以碰！", "（耳朵一下子撇到后面，低下头）……", "耳朵很敏感的……别碰。（脸红）", "（耳朵猛地一抖）……！"],
	"poke_knot": ["……那是我的发饰，别拽。", "（歪头）……星星歪了？", "……不要碰我的星星。"],
	"poke_tail": ["……！尾巴，不可以。", "（尾巴一下子竖起来）……", "尾巴不给碰……", "（尾巴炸毛了）……！"],
	"poke_wing": ["……背后也别碰。", "（往旁边躲开）……", "……那里什么都没有。"],
	"poke_feet": ["（吓了一跳）……！别碰脚。", "（往后跳了半步）……", "（愣了一下）……鞋子会弄脏的。", "（愣住）……"],
	"pat": ["……（眯起眼睛）……摸、摸头？", "……才、才没有很舒服。", "（耳朵压得扁扁的）……", "……下次要先说一声啦。"],
	"hold": ["……！手……请放开。", "（手僵住了）……这是……", "……突然牵手？", "（尾巴竖得直直的）……"],
	"hold_long": ["……还没好吗？", "……（一直盯着被握住的手）", "那个……可以放开了吗？", "（脸有点红）……"],
	"hold_off": ["……（把手藏到身后）", "……嗯。", "（松了口气）……", "……"],
	"tickle": ["……不、不痒。……噗。", "（咬着嘴唇忍住）……没感觉。", "……别、别挠……", "（缩成一团）……！"],
	"tickle_mad": ["……够了！", "住手，我是认真的。", "（炸毛）……不许挠！", "再这样我要跑掉了。"],
	"drag": ["……诶？", "……要、要带我去哪儿？", "（尾巴悄悄摇起来）……", "……被拎起来了。……还挺好玩的。"],
	"carry": ["……要去哪里？", "……（眯起眼睛）", "……慢慢的，挺舒服。", "（腿轻轻晃）……"],
	"high": ["……好高。……（小声）好好玩。", "……哇。", "（腿晃来晃去）……", "……能看好远。"],
	"landed": ["……谢谢。", "（站稳了）……", "……落地了。……嘿嘿。", "……还、还能再来一次吗？"],
	"calm": ["……（小声）呼——", "……（眯起眼睛）", "……这样慢慢的也好。", "……刚才好快。"],
	"thrown": ["……！……（稳稳落地）", "……飞起来了。……还挺好玩。", "……刚认识就扔我？……落地满分哦。", "……喵。……没摔着。"],
	"thrown_hard": ["……好快。……落地了。", "……猫是摔不着的。", "……再、再来一次也行。", "……（小声）好刺激。"],
	"wake": ["……！我没睡。", "……（一下子睁开眼）有事吗？", "……刚才没睡着。", "（眨眨眼）……嗯？"],
	"welcome_back": ["……你回来了。", "嗯，欢迎回来。", "（耳朵动了一下）……回来了。", "……嗯。"],
	"chat": ["……（安静地待在旁边）", "……今天还挺安静的。", "（偷偷看了你一眼）……", "……你好像很忙。", "（尾巴慢慢甩着）……"],
	"stare": ["……看什么？", "……（移开视线）", "（耳朵往后撇）……", "……我脸上有东西吗？"],
	"listen": ["……请说。", "嗯，在听。", "（耳朵竖起来）……嗯。", "……你说。"],
	"nya": ["……喵。", "……（小声）喵？"],
	"ear_flick": ["（耳朵抖了一下）……", "……嗯？"],
	"ask": ["……那个，我可以……过去吗？", "……（小声）能过去吗？"]
}
const LINES_TOP := {
	"click": ["其实你不叫我，我也一直在看你哦。", "今天第几次点我啦？我都数着呢。", "（扑过来）在这儿！", "嘿嘿，就知道是你。", "你一点我，我的心情就会发生深刻的变革。"],
	"poke": ["又戳～你就爱看我鼓脸。", "哼……戳吧戳吧，反正是你。", "（鼓起脸）……再戳就咬住你的手指不放！", "哼！戳了三下，要抱三下才原谅你。"],
	"poke_face": ["（鼓起脸）……噗，被你戳漏气了。", "戳脸要收利息，一下一个抱抱。", "（脸红）……再戳一下也可以。", "脸给你戳，就你可以。"],
	"poke_top": ["耳朵歪了？那你帮我扶一下。", "猫耳朵不是谁都能碰的……你可以。", "（耳朵转过来）……喏，摸吧。", "耳朵后面……对，就那里。喵～"],
	"poke_knot": ["这颗星星……下次也给你做一颗。", "你也想要一个吗？我们戴一对。", "……吊坠借你看一下，只能看哦。"],
	"poke_tail": ["尾巴都缠到你手上了，还要问我高不高兴？", "它自己找你的，不怪我。", "（尾巴摇个不停）……今天不放你走了。", "尾巴说今天也要你摸。"],
	"poke_wing": ["（往你那边靠）……背后靠着你，好安心。", "后背借你靠一下也行哦。", "（转过身）帮我挠挠背嘛。"],
	"poke_feet": ["你明知道我脚怕痒……", "再来一下我就踩你哦。……轻轻的。", "噗哈哈……好痒！", "哼，只有你敢戳我的脚。"],
	"pat": ["再多摸一会儿嘛。", "（自己把头凑过来）……这边也要。", "（呼噜呼噜呼噜）……", "最喜欢你摸头了。", "摸到我睡着为止。"],
	"hold": ["手，给你。", "（自然地握回去）……嗯。", "（十指扣住）……这样。", "嘿嘿，牵好啦。"],
	"hold_long": ["一直牵到你下班，好不好。", "（把头轻轻靠过来）……", "就这样，不说话也很好。", "手暖暖的……我好喜欢。", "（尾巴也缠上来了）……", "牵着你的时候……我是极其幸福的猫。"],
	"hold_off": ["这就松开了？不许……好吧。", "（偷偷又碰了一下你的手）……", "下次牵久一点哦。", "嗯……手上还有你的温度。"],
	"tickle": ["就知道你会来这招……噗……", "你等着，我也要挠你！", "（笑得停不下来）……哈哈哈！", "犯规！……再来一下。"],
	"tickle_mad": ["停！再挠尾巴要甩过去了！", "笑到肚子疼……你要负责揉。", "（鼓起脸）啊呜！咬你袖子！", "哼，罚你摸十下头。"],
	"drag": ["又来～这次要带我去哪儿？", "抓稳！掉下去你要哄。", "嘿嘿，飞咯～", "（举起猫爪）出发！"],
	"carry": ["去哪儿都行，你带着就好。", "（晃着腿）……这样也挺好。", "（舒服地眯起眼睛）……再走慢一点。", "你的手好稳。"],
	"high": ["好高……有你抓着，一点都不怕。", "从这儿看，你的桌面一览无余～", "好像在飞！", "再高一点也可以哦。"],
	"landed": ["落地！下次还要。", "很稳，不愧是你。", "嘿嘿，谢谢专车。", "落地！十分！"],
	"calm": ["也就你敢这么晃我。……还要。", "好玩！摸摸头再来一次。", "（晃着腿）……慢慢走就好。", "嘿嘿，晃得刚刚好。"],
	"thrown": ["飞回来啦～要夸我落地好看。", "下次扔准一点，扔到你怀里。", "落地稳稳的！……摸摸头奖励？"],
	"thrown_hard": ["这么用力……是想看我飞多远？满分落地哦。", "嘿嘿，一点都不晕。再来！", "飞好远……下次你要在下面接我。"],
	"wake": ["你在啊……那我再睡五分钟。", "（半睁着眼）……梦里也是你。", "嗯……早安。……现在是早上吗？", "（打了个小哈欠）……醒来就看到你，真好。"],
	"welcome_back": ["回来了！……等你好久了。", "你终于回来了！先让我蹭一下。", "（使劲挥手）欢迎回来～", "你不在，桌面好冷清。", "想你了。……一点点。"],
	"chat": ["我在旁边，你忙你的～", "跟你待在一起，不说话也很好。", "（看着你）……嘿嘿。", "今天也想一直陪着你。", "你累了就看看我，我给你卖个萌。", "有你在，今天的一切都恰到好处。"],
	"stare": ["看吧，看够为止。", "谁先眨眼谁输！……（马上移开视线）输了。", "……看得到我眼睛里的星星吗？（脸红）", "嘿嘿，你也很好看。"],
	"listen": ["你说什么我都想听。", "今天想聊什么？", "（认真地看着你）嗯嗯，我听着。", "慢慢说，我一直在。"]
}


func _bag_idx(key: String, n: int) -> int:
	var bag: Array = line_bag.get(key, [])
	bag = bag.filter(func(x): return int(x) < n)
	if bag.is_empty():
		for i in n:
			bag.append(i)
		bag.shuffle()
		if bag.size() > 1 and int(bag[0]) == int(line_last.get(key, -1)):
			bag.append(bag.pop_front())
	var k := int(bag.pop_front())
	line_bag[key] = bag
	line_last[key] = k
	return k


func brain_line(event: String) -> String:
	var key := event if LINES.has(event) else "chat"
	var pool := _line_pool(key)
	var a: Array = pool[0]
	var bk := key + String(pool[1])
	var bag: Array = line_bag.get(bk, [])
	if bag.is_empty():
		for i in a.size():
			bag.append(i)
		bag.shuffle()
		if bag.size() > 1 and int(bag[0]) == int(line_last.get(bk, -1)):
			bag.append(bag.pop_front())
	var k := int(bag.pop_front())
	var tries := a.size()
	while tries > 0 and not _lv_ok(String(a[k])):
		tries -= 1
		if bag.is_empty():
			for i in a.size():
				bag.append(i)
			bag.shuffle()
		k = int(bag.pop_front())
	line_bag[bk] = bag
	line_last[bk] = k
	if not _lv_ok(String(a[k])) and key != "chat":
		return brain_line("chat")
	return _keep(String(a[k]))


func _line_pool(key: String) -> Array:
	var lv := _lv_now()
	if lv >= LINE_LV and LINES_HI.has(key):
		if lv >= LINE_TOP_LV and LINES_TOP.has(key):
			return [LINES_HI[key] + LINES_TOP[key], "@top"]
		return [LINES_HI[key], "@hi"]
	if lv <= LINE_COLD_LV and LINES_COLD.has(key):
		return [LINES[key] + LINES_COLD[key], "@cold"]
	return [LINES[key], ""]


func _lv_ok(line: String) -> bool:
	if re_like == null:
		re_like = RegEx.create_from_string("喜欢主人|喜欢你|喜欢上(你|主人)|最喜欢.{0,3}主人|爱主人|爱你")
		re_miss = RegEx.create_from_string("(好|很|会|有点|也)想(你|主人)|想(你|主人)了|想你的|在想主人哦")
	var lv := _lv_now()
	if lv < LIKE_LV and re_like.search(line) != null:
		return false
	if lv < MISS_LV and re_miss.search(line) != null:
		return false
	return true


func _lv_gate(lv: int) -> bool:
	return (selftest and not test_lock) or _lv_now() >= lv


func _act_ok(a: String) -> bool:
	return _lv_now() >= int(ACT_LV.get(a, 1))


func _act_lv(a: String) -> String:
	if (selftest and not test_lock) or _act_ok(a) or not ACT_SUB.has(a):
		return a
	var b := String(ACT_SUB.get(a, "nod"))
	return b if info["anims"].has(b) else "nod"


func _act_chip(nm: String, a: String, f: Callable) -> Array:
	if _act_ok(a):
		return [nm, f]
	return ["%s · Lv.%d" % [nm, int(ACT_LV[a])], Callable(), true, false, "lock"]


func _locked_acts() -> String:
	var a: Array = []
	for m in ACT_MENU:
		if not _act_ok(String(m[1])) and info["anims"].has(String(m[1])):
			a.append("%s（%s）" % [m[1], m[0]])
	return "、".join(PackedStringArray(a))


func _bond_name() -> String:
	return String(BOND_NAME[clampi(bond_lv, 1, BOND_NAME.size()) - 1])


func _focus_fidget() -> String:
	var left := focus_until - clock
	if not focus_tea and left <= 90.0 and info["anims"].has("tea"):
		focus_tea = true
		focus_last = "tea"
		return "tea"
	var prog := 1.0 - left / maxf(focus_len, 1.0)
	var ws: Array = [["read", 5.0], ["memo", 2.0], ["think", 1.0], ["tea", 0.5], ["curious", 0.5]]
	var still := 0.6
	if prog >= 0.75:
		ws = [["read", 2.0], ["memo", 1.0], ["think", 1.5], ["curious", 2.0], ["stretch", 1.0]]
		still = 0.45
	elif prog >= 0.3:
		ws = [["read", 3.0], ["memo", 2.0], ["tea", 1.5], ["think", 1.2], ["curious", 1.5], ["stretch", 0.4]]
		still = 0.5
	if randf() < still:
		return ""
	var pool: Array = []
	var tot := 0.0
	for e in ws:
		var a := String(e[0])
		if not info["anims"].has(a) or a == focus_last:
			continue
		if a == "stretch" and clock - float(react_last.get("stretch", -1e9)) < 900.0:
			continue
		pool.append(e)
		tot += float(e[1])
	if pool.is_empty():
		return ""
	var r := randf() * tot
	for e in pool:
		r -= float(e[1])
		if r <= 0.0:
			focus_last = String(e[0])
			return focus_last
	focus_last = String(pool[-1][0])
	return focus_last


const FID_COOL := {"stretch": 900.0, "tail_watch": 720.0, "shake_off": 600.0, "hips": 400.0, "paw": 300.0}


func _fidget_pick() -> String:
	var f := _fidget_pick1()
	for i in 3:
		if f == "" or (f != fidget_last and clock - float(react_last.get(f, -1e9)) > 150.0):
			break
		f = _fidget_pick1()
	if f != "":
		fidget_last = f
	return f


func _read_long() -> void:
	if live_pace and book_loop.has("read") and info["anims"].has("read") and int(info["anims"]["read"]["frames"]) > int(book_loop["read"][3]):
		read_until = clock + randf_range(20.0, 45.0)
		book_peek = false


func _fidget_pick1() -> String:
	var h := _hour()
	if (h >= 6 and h < 9 or h >= 23 or h < 3) and info["anims"].has("stretch") and randf() < 0.4 			and clock - float(react_last.get("stretch", -1e9)) > 900.0:
		return "stretch"
	if clock - mouse_moved_at > 600.0 and randf() < 0.5:
		var chores: Array = CHORES.filter(func(a): return info["anims"].has(a) 				and not (FID_COOL.has(a) and clock - float(react_last.get(a, -1e9)) < 0.4 * float(FID_COOL[a])))
		if not chores.is_empty():
			return String(chores[randi() % chores.size()])
	if mood >= 80.0 and randf() < 0.2:
		for a in ["hum", "excited"]:
			if info["anims"].has(a) and randf() < 0.6 and clock - float(react_last.get(a, -1e9)) > 300.0:
				return a
	if mood < 35.0 and info["anims"].has("think") and clock - think_fid_at > 240.0 and randf() < 0.3:
		think_fid_at = clock
		return "think"
	if clock - mouse_moved_at < 60.0 and clock - last_chat_at > 300.0 and info["anims"].has("read") and randf() < 0.2:
		return "read"
	var pool: Array = fidgets.duplicate()
	for a in ["tea", "memo", "sit"]:
		if info["anims"].has(a) and not a in pool:
			pool.append(a)
	if fid_bag.is_empty():
		fid_bag = pool.duplicate()
		fid_bag.shuffle()
	var f := String(fid_bag.pop_front())
	if FID_COOL.has(f) and clock - float(react_last.get(f, -1e9)) < float(FID_COOL[f]):
		return ""
	return f


func brain_pick() -> String:
	var h := _hour()
	var night := h >= 23 or h < 6
	var away := clock - mouse_moved_at > 600.0
	var w_walk := 0.13 if not night else 0.07
	var w_talk := 0.1 if not away else 0.03
	var w_sleep := 0.025 + (0.2 if night else 0.0) + (0.15 if away else 0.0)
	if clock < sleep_cool:
		w_sleep = 0.0
	if clock - walk_end_at < 40.0:
		w_walk *= 0.4
	if clock < dodge_quiet or _panel_up():
		w_walk = 0.0
	var w_fid := 0.12
	var r := randf() * (w_walk + w_talk + w_sleep + w_fid + 0.35)
	if r < w_walk:
		return "walk"
	r -= w_walk
	if r < w_talk:
		return "talk"
	r -= w_talk
	if r < w_sleep and info["anims"].has("sleep"):
		return "sleep"
	r -= w_sleep
	if r < w_fid and not fidgets.is_empty():
		return "fidget"
	return "idle"


const AGAIN_LINES := ["我在这儿。只有一个我。", "……又叫我？我一直都在。", "哈基米就这一只。就是我。", "我在这里。不用再开一个。"]


func _on_launched_again(msg: String) -> void:
	if msg == "bye":
		_on_menu(9)
		return
	if msg == "fs 1" or msg == "fs 0":
		_set_fs(msg == "fs 1")
		return
	if msg == "top 1" or msg == "top 0":
		get_window().always_on_top = msg == "top 1"
		return
	if msg == "panel" or msg.begins_with("panel "):
		_panel_from(msg.substr(6))
		return
	if msg.begins_with("show "):
		_panel_show(msg.substr(5).strip_edges())
		return
	if msg == "panel_hide":
		_panel_close()
		return
	say_line = AGAIN_LINES[randi() % AGAIN_LINES.size()]
	say_act = "wave"
	say_face = ""
	say_choices = []
	_say_soon()


func _set_fs(on: bool) -> void:
	fs_want = on


func _fs_apply() -> void:
	if fs_want == fs_hidden or (fs_want and state in ["grab", "drag"]):
		return
	fs_hidden = fs_want
	if selftest:
		print("%6.1f 秒  [全屏] %s" % [test_t, "躲起来" if fs_hidden else "出来"])
		return
	if fs_hidden:
		chat_box.visible = false
		get_window().visible = false
	else:
		get_window().visible = true
		_update_region()


func _my_hw() -> float:
	if mate_hw < 0.0:
		mate_hw = BODY_BOX.size.x * 0.55
		var a: Dictionary = info["anims"].get("idle", {})
		if a.has("poly") and not (a["poly"] as Array).is_empty():
			var lo := INF
			var hi := -INF
			for q in a["poly"]:
				lo = minf(lo, float(q[0]))
				hi = maxf(hi, float(q[0]))
			mate_hw = maxf(mate_hw, (hi - lo) * 0.42)
	return mate_hw * s


func _where() -> Dictionary:
	var f := _feet()
	var r := {"cx": f.x, "hw": _my_hw(), "gy": f.y, "air": _mate_air(), "stay": stay, "t": ground_since,
		"busy": state in ["talk", "listen", "sleep", "sulk"] and clock - ground_at > 8.0}
	if state in ["turn", "walk"] and pending != "stop":
		r["tx"] = target_x + WIN_W * 0.5 * s
	return r


func _mate_air() -> bool:
	return state in ["grab", "drag", "fall", "hide"] or hide_phase != "" or fs_hidden


func _mates_tick(delta: float) -> void:
	_fs_apply()
	perf_check_t -= delta
	if perf_check_t <= 0.0:
		perf_check_t = 2.0
		_perf_read()
	if test_bump:
		_bump_test()
	elif not selftest and not fs_hidden:
		var every := MATE_EVERY if _mates_hot() else mate_calm
		mates_ask_t = minf(mates_ask_t - delta, every)
		if mates_ask_t <= 0.0:
			mates_ask_t = every
			for id in _mate_ids():
				if not mates_wait.has(id):
					mates_wait[id] = true
					_ask(id, {"where": 1}, _mate_got.bind(id), 400)
	for id in mates.keys():
		if clock - float(mates[id]["at"]) > maxf(1.5, mate_calm * 2.0 + 0.6):
			mates.erase(id)
	nudge_t -= delta
	if nudge_t <= 0.0:
		nudge_t = 0.5
		_mate_nudge()


func _mate_ids() -> Array:
	if not mate_ids_read:
		mate_ids_read = true
		var f := ProjectSettings.globalize_path("res://").path_join("../../manager/pets.ini").simplify_path()
		if FileAccess.file_exists(f):
			for raw in FileAccess.get_file_as_string(f).split("\n"):
				var l := String(raw).strip_edges()
				if l.begins_with(";") or l.begins_with("#") or not l.contains("=") or l.get_slice("=", 0).strip_edges().to_lower() != "pet":
					continue
				var fs := l.substr(l.find("=") + 1).split("|")
				if fs.size() >= 4 and fs[3].strip_edges() != PET_ID:
					mate_ids.append(fs[3].strip_edges())
	return mate_ids


func _mate_got(r, id: String) -> void:
	mates_wait.erase(id)
	if r is Dictionary and r.has("cx"):
		r["at"] = clock
		mates[id] = r


func _mate_limit(d: int, cx: float) -> float:
	var lim := INF * d
	var gy := _feet().y
	for id in mates:
		var m: Dictionary = mates[id]
		if bool(m.get("air", false)) or absf(float(m["gy"]) - gy) > 40.0 * s:
			continue
		var ox := float(m["cx"])
		if d * (ox - cx) <= 0.0:
			continue
		if m.has("tx") and d * (float(m["tx"]) - ox) < 0.0:
			ox = float(m["tx"]) if d * (float(m["tx"]) - cx) > 0.0 else cx
		var l := ox - d * (float(m["hw"]) + _my_hw() + MATE_GAP * s)
		if d * (l - lim) < 0.0:
			lim = l
	return lim


func _half_step() -> float:
	var a := _anim()
	var k := maxi(1, (a["rest"] as Array).size())
	return float(a["frames"]) / float(k) / float(a.get("fps", fps)) * walk_speed * walk_f * s


func _mate_nudge() -> void:
	if state != "idle" or pending != "" or fs_hidden or hide_phase != "":
		return
	var me := _feet()
	for id in mates:
		var m: Dictionary = mates[id]
		if bool(m.get("air", false)) or absf(float(m["gy"]) - me.y) > 40.0 * s:
			continue
		var gap := absf(float(m["cx"]) - me.x) - float(m["hw"]) - _my_hw()
		if gap >= MATE_GAP * s * 0.5:
			continue
		var later: bool = ground_since > float(m["t"]) or (ground_since == float(m["t"]) and PET_ID > String(id))
		if not later and not bool(m.get("busy", false)):
			continue
		var d := 1 if me.x >= float(m["cx"]) else -1
		var need := MATE_GAP * s - gap + 40.0 * s
		need = maxf(need, 160.0 * s)
		if selftest:
			print("%6.1f 秒  [挨太近] 跟 %s 只隔 %.0f，往%s让开 %.0f" % [test_t, id, gap / s, "右" if d > 0 else "左", need / s])
		if _plan_walk(d, need):
			return
		var b := _mate_ahead(d, need)
		if b != "":
			_room_ask(b, d, need - d * (_mate_limit(d, me.x) - me.x) + 40.0 * s)
		else:
			_room_ask(id, -d, need)
		return


func _mate_ahead(d: int, need: float) -> String:
	var cx := _feet().x
	var best := ""
	var bd := need
	for id in mates:
		var m: Dictionary = mates[id]
		if bool(m.get("air", false)) or absf(float(m["gy"]) - _feet().y) > 40.0 * s or d * (float(m["cx"]) - cx) <= 0.0:
			continue
		var r := d * (float(m["cx"]) - cx) - float(m["hw"]) - _my_hw() - MATE_GAP * s
		if r < bd:
			bd = r
			best = id
	return best


func _room_ask(id: String, d: int, px: float) -> void:
	if clock < float(room_asked.get(id, -1e9)) + 2.5:
		return
	room_asked[id] = clock
	if selftest:
		print("%6.1f 秒  [挤不开] 请 %s 往%s让 %.0f" % [test_t, id, "右" if d > 0 else "左", px / s])
		test_room = [id, d, px]
		return
	_ask(id, {"room": d, "need": px, "from": PET_ID}, func(_r): pass, 400)


func _make_room(d: int, px: float) -> bool:
	if state != "idle" or pending != "" or fs_hidden or hide_phase != "" or _mate_air():
		return false
	var need := maxf(px, 160.0 * s)
	if _plan_walk(d, need):
		return true
	var b := _mate_ahead(d, need)
	if b != "":
		_room_ask(b, d, need - d * (_mate_limit(d, _feet().x) - _feet().x) + 40.0 * s)
	return false


func _bump_test() -> void:
	var me := _feet()
	for k in mates:
		if String(k).begins_with("fake"):
			mates[k]["at"] = clock
		if test_bump_step in [1, 2, 4]:
			var fx := float(mates["fake"].get("tx", mates["fake"]["cx"]))
			test_bump_x = minf(test_bump_x, absf(fx - me.x) - 80.0 * s - _my_hw())
	var settled := state == "idle" and pending == "" and walk_end_at > test_bump_t0 and clock - walk_end_at > 1.0 and bump_dir == 0
	match test_bump_step:
		0:
			if test_t > 2.0 and state == "idle" and pending == "":
				test_bump_step = 1
				test_bump_t0 = clock
				test_bump_x = INF
				mates["fake"] = {"cx": me.x + 420.0 * s, "hw": 80.0 * s, "gy": me.y, "air": false, "stay": false, "t": 0.0, "at": clock}
				print("%6.1f 秒  [碰撞] 管理器名单里别的桌宠：%s%s" % [test_t, _mate_ids(), "" if not _mate_ids().is_empty() else "  ← 卡住：没读到名单，开着也不会互相问"])
				print("%6.1f 秒  [碰撞] ① 右边 420 站着一只假的，往右走 1200：%s" % [test_t, "走了" if _plan_walk(1, 1200.0 * s) else "没走"])
		1:
			if settled and absf(float(mates["fake"]["cx"]) - me.x) > 300.0 * s:
				print("%6.1f 秒  [碰撞] ① 最近离她 %.0f（要 ≥ %.0f）%s；停下以后往回走开了，现在隔 %.0f" % [test_t, test_bump_x / s, MATE_GAP,
					"" if test_bump_x >= MATE_GAP * s * 0.8 else "  ← 卡住：贴上了", (absf(float(mates["fake"]["cx"]) - me.x) - 80.0 * s - _my_hw()) / s])
				test_bump_step = 2
				test_bump_t0 = clock
				test_bump_x = INF
				mates.erase("fake")
				print("%6.1f 秒  [碰撞] ② 往左走 1500，走着的时候前面冒出来一只：%s" % [test_t, "走了" if _plan_walk(-1, 1500.0 * s) else "没走"])
		2:
			if state == "walk" and String(sprite.animation).begins_with("side_") and not _anim().has("dx") and not mates.has("fake"):
				mates["fake"] = {"cx": me.x - 560.0 * s, "hw": 80.0 * s, "gy": me.y, "air": false, "stay": false, "t": 0.0, "at": clock}
			elif mates.has("fake") and settled:
				print("%6.1f 秒  [碰撞] ② 最近离她 %.0f%s" % [test_t, test_bump_x / s, "" if test_bump_x >= MATE_GAP * s * 0.5 else "  ← 卡住：撞上了"])
				test_bump_step = 3
				test_bump_t0 = clock
				mates["fake"] = {"cx": me.x + 20.0 * s, "hw": 80.0 * s, "gy": me.y, "air": false, "stay": false, "t": 0.0, "at": clock}
				ground_since = 100.0
				stay = true
				print("%6.1f 秒  [碰撞] ③ 跟她叠在一起（她先到的；我开着「待着别动」）" % test_t)
		3:
			if settled:
				var gap := absf(float(mates["fake"]["cx"]) - me.x) - 80.0 * s - _my_hw()
				print("%6.1f 秒  [碰撞] ③ 让开了，现在隔 %.0f%s" % [test_t, gap / s, "" if gap >= 0.0 else "  ← 卡住：没让开"])
				stay = false
				test_bump_step = 4
				test_bump_t0 = clock
				test_bump_x = INF
				mates["fake"] = {"cx": me.x + 1000.0 * s, "tx": me.x + 480.0 * s, "hw": 80.0 * s, "gy": me.y, "air": false, "stay": false, "t": 0.0, "at": clock}
				print("%6.1f 秒  [碰撞] ④ 右边 1000 有一只往我这边走（要到 480），我往右走 1200：%s" % [test_t, "走了" if _plan_walk(1, 1200.0 * s) else "没走"])
			elif clock - test_bump_t0 > 25.0:
				print("%6.1f 秒  [碰撞] ③ 25 秒了还没让开  ← 卡住" % test_t)
				stay = false
				test_bump_step = 4
		4:
			if settled or clock - test_bump_t0 > 25.0:
				print("%6.1f 秒  [碰撞] ④ 最近离她要到的地方 %.0f%s" % [test_t, test_bump_x / s, "" if test_bump_x >= MATE_GAP * s * 0.8 else "  ← 卡住：走进她那条路了"])
				test_bump_step = 5
				test_bump_t0 = clock
				test_room = []
				mates["fake"] = {"cx": me.x - 20.0 * s, "hw": 80.0 * s, "gy": me.y, "air": false, "stay": true, "t": 0.0, "at": clock}
				mates["fakeB"] = {"cx": me.x + 280.0 * s, "hw": 80.0 * s, "gy": me.y, "air": false, "stay": true, "t": 0.0, "at": clock}
				ground_since = 100.0
				stay = true
				print("%6.1f 秒  [碰撞] ⑤ 夹在中间：左边叠着一只（她先到），右边 280 还站着一只" % test_t)
		5:
			if not test_room.is_empty():
				var rid := String(test_room[0])
				if mates.has(rid):
					mates[rid]["cx"] = float(mates[rid]["cx"]) + int(test_room[1]) * float(test_room[2])
					print("%6.1f 秒  [碰撞] ⑤ （假装 %s 让开了 %.0f）" % [test_t, rid, float(test_room[2]) / s])
				test_room = []
			elif settled:
				var ga := absf(float(mates["fake"]["cx"]) - me.x) - 80.0 * s - _my_hw()
				var gb := absf(float(mates["fakeB"]["cx"]) - me.x) - 80.0 * s - _my_hw()
				print("%6.1f 秒  [碰撞] ⑤ 挤开了：离左边 %.0f、右边 %.0f%s" % [test_t, ga / s, gb / s, "" if ga >= 0.0 and gb >= 0.0 else "  ← 卡住：还叠着"])
				test_bump_step = 6
				stay = false
				mates.clear()
			elif clock - test_bump_t0 > 30.0:
				print("%6.1f 秒  [碰撞] ⑤ 30 秒了还挤着  ← 卡住" % test_t)
				test_bump_step = 6
				stay = false
				mates.clear()


func _hub_prio_read() -> String:
	if clock - hub_prio_at < 2.0:
		return hub_prio
	var f := FileAccess.open(hub_dir.path_join("hub_prio.ini"), FileAccess.READ)
	if f != null:
		for l in f.get_as_text().split("\n"):
			var t := l.strip_edges()
			if t.begins_with("prio=") and t.substr(5) in ["front", "top", "yield"]:
				hub_prio = t.substr(5)
	return hub_prio


func _hub_prio_set(v: String) -> void:
	hub_prio = v
	if selftest:
		print("%6.1f 秒  [桌宠们] 桌宠在哪一层 → %s（自查：不真改）" % [test_t, v])
		return
	hub_prio_at = clock
	OS.create_process(_hub_exe(hub_dir), ["--priority", v])


func _pre_pending() -> void:
	if pending == "fidget" and not fidgets.is_empty():
		fid_pre = _fidget_pick()
		fid_pre_set = true
		_preload(fid_pre)
	elif pending == "sleep":
		_preload("doze")
	elif pending == "talk" and talk_face != "":
		_preload("talk_" + talk_face)
	elif pending == "say" and say_act != "":
		_preload(say_act)


func _mates_hot() -> bool:
	if state in ["turn", "walk", "stop", "grab", "drag", "fall", "land"] or pending == "walk" or clock - ground_at < 3.0:
		return true
	for m in mates.values():
		if (m as Dictionary).has("tx") or bool((m as Dictionary).get("air", false)):
			return true
	return false


func _perf_line() -> void:
	var res := 0
	var all := 0
	for n in sprite.sprite_frames.get_animation_names():
		var c := sprite.sprite_frames.get_frame_count(n)
		all += c
		if not lazy.has(n):
			res += c
	print("[开机] %d 毫秒（引擎和脚本 %d 毫秒，装精灵图 %.0f 毫秒；常驻 %d 帧 / 共 %d 帧%s）" % [Time.get_ticks_msec() - roundi(perf_check_ms), perf_ready_at, perf_sprite_ms, res, all,
		("" if lazy_on else "，--nolazy 全装") + ("；自查核对全部帧另花 %.0f 毫秒，没算进去" % perf_check_ms if perf_check_ms > 1.0 else "")])


func _fps_pick() -> void:
	var w := 15
	var arg := ""
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--fps="):
			arg = String(a).trim_prefix("--fps=")
	if arg != "":
		w = int(arg)
	elif not selftest:
		var f := _perf_path().get_base_dir().path_join("hub_fps.ini")
		if FileAccess.file_exists(f):
			for l in FileAccess.get_file_as_string(f).split("\n"):
				var t := String(l).strip_edges()
				if t.begins_with("fps="):
					w = int(t.substr(4))
	fps_want = w if w in FPS_TIERS else 15
	fps_tier = 15
	spr_dir = SPRITES
	if fps_want != 15 and FileAccess.file_exists(SPRITES + str(fps_want) + "/ready.json"):
		fps_tier = fps_want
		spr_dir = SPRITES + str(fps_want)
	print("%s[帧数] 选 %d，用 %d（%s）%s" % [("%6.1f 秒  " % test_t) if selftest else "", fps_want, fps_tier, spr_dir,
		"" if fps_tier == fps_want else "：这一档的图没装好，先用 15 的"])


func _book_scale() -> void:
	book_loop = {}
	for b in BOOK_LOOP:
		var k := 1.0
		if info["anims"].has(b):
			k = float((info["anims"][b] as Dictionary).get("fps", fps)) / BOOK_FPS
		var v: Array = []
		for x in BOOK_LOOP[b]:
			v.append(int(x) if int(x) < 0 else roundi(float(x) * k))
		book_loop[b] = v


func _fps_chosen() -> int:
	var f := _perf_path().get_base_dir().path_join("hub_fps.ini")
	if not selftest and FileAccess.file_exists(f):
		for l in FileAccess.get_file_as_string(f).split("\n"):
			var t := String(l).strip_edges()
			if t.begins_with("fps=") and int(t.substr(4)) in FPS_TIERS:
				return int(t.substr(4))
	return fps_want


func _fps_missing(f: int) -> Array:
	var out: Array = []
	if f == 15:
		return out
	for d in roster:
		var dir := String(d["dir"])
		var ok := false
		var da := DirAccess.open(dir)
		if da != null:
			for n in da.get_directories():
				if String(n).begins_with("sprites_") and String(n).ends_with(str(f)) and FileAccess.file_exists(dir.path_join(n).path_join("ready.json")):
					ok = true
		if not ok:
			out.append(String(d["name"]))
	return out


func _hub_fps_set(f: int) -> void:
	if f == fps_want:
		return
	fps_want = f
	if selftest:
		print("%6.1f 秒  [桌宠们] 动作帧数 → %d（自查：不真改）" % [test_t, f])
		return
	var hub := _hub_exe()
	if FileAccess.file_exists(hub):
		OS.create_process(hub, ["--fps", str(f)])
	else:
		var fa := FileAccess.open(_perf_path().get_base_dir().path_join("hub_fps.ini"), FileAccess.WRITE)
		if fa != null:
			fa.store_string("fps=%d\n" % f)


func _hub_exe(dir: String = "") -> String:
	if dir == "":
		dir = _perf_path().get_base_dir()
	for n in ["DeskDorm.exe"]:
		if FileAccess.file_exists(dir.path_join(n)):
			return dir.path_join(n)
	return dir.path_join("DeskDorm.exe")


func _perf_path() -> String:
	return ProjectSettings.globalize_path("res://").path_join("../../manager/hub_perf.ini").simplify_path()


func _perf_read() -> void:
	var p := ""
	for a in OS.get_cmdline_user_args():
		if String(a).begins_with("--perf="):
			p = String(a).trim_prefix("--perf=")
	if p == "":
		if selftest:
			p = "balanced"
		else:
			var f := _perf_path()
			var mt := int(FileAccess.get_modified_time(f)) if FileAccess.file_exists(f) else 0
			if mt == perf_mtime:
				return
			perf_mtime = mt
			if mt > 0:
				for l in FileAccess.get_file_as_string(f).split("\n"):
					var t := String(l).strip_edges()
					if t.begins_with("profile="):
						p = t.substr(8).strip_edges()
	_perf_apply(p if PERF.has(p) else "balanced")


func _perf_apply(p: String) -> void:
	var c: Dictionary = PERF[p]
	lazy_keep = int(c["keep"])
	mate_calm = float(c["calm"])
	perf_hi = int(c["hi"])
	perf_gaze = int(c["gaze"])
	perf_idle = int(c["idle"])
	if p != perf or not perf_said:
		perf_said = true
		print("%s[性能档] %s（%s）：动作留 %d 段，拎着 ≤%d、看鼠标 ≤%d 帧，站着问位置 %.2f 秒" % [
			("%6.1f 秒  " % test_t) if selftest else "", PERF_NAMES[p], p, lazy_keep, perf_hi, perf_gaze, mate_calm])
	perf = p


func _hub_perf_set(v: String) -> void:
	_perf_apply(v)
	if selftest:
		print("%6.1f 秒  [桌宠们] 性能档 → %s（自查：不真改）" % [test_t, v])
		return
	var hub := _hub_exe()
	if FileAccess.file_exists(hub):
		OS.create_process(hub, ["--perf", v])
	else:
		var f := FileAccess.open(_perf_path(), FileAccess.WRITE)
		if f != null:
			f.store_string("profile=%s\n" % v)


func _selftest_feedwait() -> void:
	decide_in = 1e9
	_test_fw_accept()
	match test_fw:
		0:
			if test_t > 2.0 and state == "idle" and pending == "":
				test_fw_srv = TCPServer.new()
				if test_fw_srv.listen(0, "127.0.0.1") != OK:
					print("%6.1f 秒  假服务器开不了" % test_t)
					get_tree().quit(1)
					return
				brain.use = "claude"
				brain.conf["claude"]["key"] = "test-key"
				brain.conf["claude"]["url"] = "http://127.0.0.1:%d" % test_fw_srv.get_local_port()
				crave_got = true
				satiety = 50.0
				_test_fw_feed(1, "① 大脑回得慢")
				test_fw = 1
		1:
			if not feed_wait and (bubble_label.text != test_fw_first or test_t > test_fw_t + 8.0):
				var said := bubble_label.text
				print("%6.1f 秒  [吃完了] 这一回 %.2f 秒；状态 %s，动画 %s，气泡：%s；大脑那句作废了 %s" % [test_t, test_t - test_fw_t, state, sprite.animation, said, brain._discard])
				if said == test_fw_first or not brain._discard:
					print("%6.1f 秒  吃完没说写好的那句 / 没把还在路上的那句作废" % test_t)
					get_tree().quit(1)
					return
				test_fw_first = said
				test_fw_t = test_t
				_test_fw_reply("（假服务器）这句是吃完以后才回来的，不该说出来")
				test_fw = 2
		2:
			if not brain.busy and test_t > test_fw_t + 1.5:
				print("%6.1f 秒  [晚到的那句回来了 1.5 秒后] 气泡：%s；聊天历史 %d 条" % [test_t, bubble_label.text, brain.history.size()])
				if bubble_label.text.contains("假服务器") or brain.history.size() > 0:
					print("%6.1f 秒  晚到的那句说出来了 / 进了聊天历史" % test_t)
					get_tree().quit(1)
					return
				test_fw = 3
		3:
			if state == "idle" and pending == "" and not brain.busy:
				_test_fw_feed(5, "② 大脑回得快")
				test_fw = 4
		4:
			if test_fw_conn != null and test_fw_conn.get_status() == StreamPeerTCP.STATUS_CONNECTED:
				print("%6.1f 秒    吃着（%s 第 %d 帧）大脑那句就回来了" % [test_t, sprite.animation, sprite.frame])
				_test_fw_reply("（假服务器）饭团好香")
				test_fw = 5
		5:
			if bubble_label.text.contains("饭团好香"):
				print("%6.1f 秒  [说了大脑那句] 喂完 %.2f 秒；状态 %s，动画 %s，气泡：%s" % [test_t, test_t - test_fw_t, state, sprite.animation, bubble_label.text])
				test_fw = 6
				test_fw_t = test_t
			elif not feed_wait and brain.busy:
				print("%6.1f 秒  大脑那句吃着的时候就回来了，却还是说了写好的那句" % test_t)
				get_tree().quit(1)
		6:
			if test_t > test_fw_t + 1.0:
				print("%6.1f 秒  [完] 喂点心不干等：慢的先说写好的、快的说大脑的" % test_t)
				get_tree().quit()


func _test_fw_feed(i: int, label: String) -> void:
	test_fw_t = test_t
	test_fw_conn = null
	print("%6.1f 秒  [%s：喂%s，饱食度 %.0f]" % [test_t, label, SNACKS[i][0], satiety])
	_on_menu(SNACK_ID + i)
	test_fw_first = bubble_label.text
	print("%6.1f 秒    → 状态 %s，动画 %s，气泡：%s；在等大脑那句 %s" % [test_t, state, sprite.animation, test_fw_first, feed_wait])
	if not feed_wait:
		print("%6.1f 秒  没走大脑那条路" % test_t)
		get_tree().quit(1)


func _test_fw_accept() -> void:
	if test_fw_srv != null and test_fw_srv.is_connection_available():
		test_fw_conn = test_fw_srv.take_connection()
	if test_fw_conn != null:
		test_fw_conn.poll()
		var n := test_fw_conn.get_available_bytes()
		if n > 0:
			test_fw_conn.get_data(n)


func _test_fw_reply(line: String) -> void:
	if test_fw_conn == null:
		print("%6.1f 秒  假服务器还没收到请求" % test_t)
		get_tree().quit(1)
		return
	var inner := JSON.stringify({"line": line, "action": "none", "face": "normal", "remind_minutes": 0, "remind_text": "", "remember": "",
		"todo": "", "todo_done": "", "countdown": "", "countdown_date": "", "mood": 0, "choices": []})
	var body := JSON.stringify({"content": [{"type": "text", "text": inner}], "stop_reason": "end_turn",
		"usage": {"input_tokens": 10, "output_tokens": 5}}).to_utf8_buffer()
	var head := "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: %d\r\nConnection: close\r\n\r\n" % body.size()
	test_fw_conn.put_data(head.to_utf8_buffer() + body)


func _selftest_privacy() -> void:
	if not OS.get_user_data_dir().get_file().begins_with("privtest"):
		print("隐私自查只在隔离副本里跑：project.godot 里要设 application/config/use_custom_user_dir=true、custom_user_dir_name=privtest…；这里不是，不跑")
		get_tree().quit(1)
		return
	for fn in [SETTINGS, brain.LOG, brain.HISTORY_FILE, brain.MEMORY_FILE]:
		if FileAccess.file_exists(fn):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(fn))
	test_disk = true
	brain.test = false
	pv_srv = TCPServer.new()
	if pv_srv.listen(0, "127.0.0.1") != OK:
		print("假服务器开不了")
		get_tree().quit(1)
		return
	var base := "http://127.0.0.1:%d" % pv_srv.get_local_port()
	for p in brain.ORDER:
		brain.conf[p]["key"] = ""
	brain.conf["claude"]["url"] = base
	brain.conf["openai"]["url"] = base + "/v1"
	brain.use = "claude"
	brain.paused = false
	brain.idle_minutes = 0.0
	brain.history.clear()
	brain.memory.clear()
	if not await _pv_until(func(): return test_t > 2.0, 30.0, "开好"):
		return
	var today := _day_str(0)
	var yday := _day_str(-1)

	print("%6.1f 秒  [① 旧版存档第一次升级]" % test_t)
	day_log = [["08:00", "主人说：「PVO1 旧聊天」", 1], ["08:01", "你问了主人「你最喜欢吃什么？」，主人说：「PVO6 旧问答」", 1], ["08:02", "你答：「好呀好呀」", 1],
		["08:03", "主人回答了你的问题「今天想喝点什么？」：PVO8 旧选择", 1]]
	sick = [today, "PVO9"]
	master_feel = [today, "PVOF"]
	journal_n = -1
	journal_due = [[yday, "要写的是那天的日记。\n- 07:00 主人说：「PVO2 旧待补」", 0]]
	good_log = {today: "PVO3 旧好事"}
	taught = ["PVO4 旧教的"]
	_save_settings()
	var cf := ConfigFile.new()
	cf.load(SETTINGS)
	for k in ["privacy", "good_off", "taught_off"]:
		if cf.has_section_key("pet", k):
			cf.erase_section_key("pet", k)
	cf.save(SETTINGS)
	var mf := FileAccess.open(brain.MEMORY_FILE, FileAccess.WRITE)
	mf.store_string(JSON.stringify([{"t": Time.get_unix_time_from_system(), "s": "主人最喜欢吃的：「PVO5 旧问答记忆」"}, {"t": Time.get_unix_time_from_system(), "s": "主人养了一只叫PVM的猫"}]))
	mf.close()
	var lf := FileAccess.open(brain.LOG, FileAccess.WRITE)
	lf.store_line("2026-12-01 10:00:00 [chat] claude：主人说：PVO7 旧日志原文 → 好呀")
	lf.close()
	_pv_restart()
	brain._log_checked = false
	brain._log_check()
	_save_settings()
	_pv_check(not var_to_str(day_log).contains("PVO1") and not var_to_str(day_log).contains("PVO6"), "升级后流水账里还有旧的聊天内容 %s" % [day_log])
	_pv_check(var_to_str(day_log).contains("好呀好呀"), "升级把大脑回的那句也删了")
	_pv_check(journal_due.is_empty(), "升级后待补日记没清")
	_pv_check(good_log.has(today) and good_off.has(today), "升级后好事没留在本机 / 没标")
	_pv_check(taught.has("PVO4 旧教的") and taught_off.has("PVO4 旧教的"), "升级后教的话没留 / 没标")
	_pv_check(brain.memory.size() == 2 and bool(brain.memory[0].get("off", false)) and not bool(brain.memory[1].get("off", false)), "升级后记在心上的事标错了 %s" % [brain.memory])
	_pv_check(not FileAccess.get_file_as_string(brain.LOG).contains("PVO7"), "旧日志没清")
	_pv_check(var_to_str(day_log).contains("PVO8") and day_log.filter(func(e): return not String(e[1]).begins_with("你答")).all(func(e): return _off_e(e)), "升级后流水账没标成只留在本机：%s" % [day_log])
	_pv_check(loc_off.has("sick") and loc_off.has("feel"), "升级后不舒服 / 心情没标：%s" % [loc_off])

	print("%6.1f 秒  [①b 上一版（v1）存档升级]" % test_t)
	day_log.append(["08:05", "主人说PVP1头疼了，身体不舒服", 1])
	journal_due = [[yday, "要写的是那天的日记。\n- 07:00 主人说今天心情PVP2", 0]]
	loc_off = {}
	_save_settings()
	cf = ConfigFile.new()
	cf.load(SETTINGS)
	cf.set_value("pet", "privacy", 1)
	cf.erase_section_key("pet", "loc_off")
	cf.save(SETTINGS)
	_pv_restart()
	_pv_check(day_log.any(func(e): return String(e[1]).contains("PVP1") and _off_e(e)) and day_log.any(func(e): return String(e[1]).contains("PVO8") and _off_e(e)), \
		"上一版的流水账升级后没标 / 重开后之前标过的几条丢了：%s" % [day_log])
	_pv_check(journal_due.is_empty() and loc_off.has("sick") and loc_off.has("feel"), "上一版升级后待补日记没清 / 不舒服、心情没标：%s %s" % [journal_due, loc_off])

	print("%6.1f 秒  [② 完全没有 key：聊天、回答问题、说今天的好事、教她说话、做决定、拖文件、记账；还有称呼、待办、提醒]" % test_t)
	await _pv_offline("A")
	_chat_now("以后叫我PVNAME吧")
	_chat_now("帮我记一下：PVT 取快递")
	_chat_now("十分钟后提醒我PVR 喝水")
	_pv_check(call_me == "PVNAME" and var_to_str(todos).contains("PVT") and var_to_str(reminders).contains("PVR"), "称呼 / 待办 / 提醒没记上：%s %s %s" % [call_me, todos, reminders])
	_pv_check(pv_reqs.is_empty(), "没 key 却发了请求")

	print("%6.1f 秒  [③ 有 key 但总开关关着]" % test_t)
	brain.conf["claude"]["key"] = "test-key"
	brain.paused = true
	await _pv_offline("B")
	_pv_check(pv_reqs.is_empty(), "总开关关着却发了请求")

	print("%6.1f 秒  [④ 重启：存下、清空、再读]" % test_t)
	_save_settings()
	brain._save_memory()
	_pv_restart()
	_pv_check(good_off.has(today), "重启后好事的标记丢了")
	_pv_check(taught.all(func(x): return taught_off.has(x)) and taught.size() >= 3, "重启后教的话的标记丢了 %s / %s" % [taught, taught_off])
	_pv_check(brain.memory.any(func(m): return String(m["s"]).contains("PVA2") and bool(m.get("off", false))) \
		and brain.memory.any(func(m): return String(m["s"]).contains("PVB2") and bool(m.get("off", false))), "重启后问答记忆的标记丢了 %s" % [brain.memory])
	_pv_check(call_me == "PVNAME" and var_to_str(todos).contains("PVT"), "重启后称呼 / 待办丢了")
	_pv_check(day_log.any(func(e): return String(e[1]).contains("咖啡") and _off_e(e)) and loc_off.has("sick") and loc_off.has("feel") and loc_off.has("bed"), \
		"重启后流水账里离线的事 / 只留在本机的标记丢了：%s %s" % [day_log, loc_off])
	for mk in _pv_marks(["A", "B"]):
		_pv_check(not var_to_str(day_log).contains(mk) and not var_to_str(recent).contains(mk), "离线说的话 %s 进了流水账 / 刚才的事" % mk)

	print("%6.1f 秒  [⑤ 跨天]" % test_t)
	good_log[yday] = good_log[today]
	good_off[yday] = true
	today_day = yday
	today_t = 700.0
	_today_tick(0.0)
	_pv_check(not journal_due.is_empty() and String(journal_due[-1][0]) == yday, "跨天没排上补写的日记")
	_pv_check(String(diary_log.get(yday, "")).contains("PVB3"), "程序拼的那篇里没有好事（本机的日记该照旧写）：%s" % diary_log.get(yday, ""))
	_pv_check(not _diary_page(yday).contains("PVB3"), "给大脑看的那页还带着离线的好事")
	_pv_check(String(diary_log.get(yday, "")).contains("PVB8"), "本机的日记里好事「」后面那段没了：%s" % diary_log.get(yday, ""))
	_pv_check(not _diary_page(yday).contains("PVB8"), "给大脑看的那页还带着好事「」后面那段：%s" % _diary_page(yday))
	for mk in ["PVA8", "PVB8", "回答了你的问题「", "」：咖啡", "主人喜欢喝咖啡", "头疼", "心情还行", "答应你今晚早点睡", "答应过你今晚早点睡", "说去吃饭", "走之前说去", "说心情不太好"]:
		_pv_check(not var_to_str(journal_due).contains(mk), "待补日记的材料里有离线的 %s" % mk)

	print("%6.1f 秒  [⑥ 重新开启 AI（Claude）：普通聊天、主动聊天、补写日记、今天的日记、空话重问、出错]" % test_t)
	brain.paused = false
	sick[0] = _day_str(-1 if _hour() < 5 else 0)
	await _pv_chat("PVON1 你好呀")
	brain.idle_minutes = 0.0001
	mouse_moved_at = clock
	var n0 := pv_reqs.size()
	_pv_check(_idle_talk(), "主动聊天没发出去")
	brain.idle_minutes = 0.0
	await _pv_until(func(): return pv_reqs.size() > n0 and not brain.busy, 20.0, "主动聊天回来")
	await _pv_until(func(): return not brain.busy, 20.0, "大脑空下来")
	sick[0] = _day_str(-1)
	master_feel = [_day_str(-1), "不太好"]
	n0 = pv_reqs.size()
	_hello()
	await _pv_until(func(): return pv_reqs.size() > n0 and not brain.busy, 20.0, "开机打招呼")
	_pv_check(pv_reqs.slice(n0).any(func(r): return String(r["body"]).contains("刚醒来")), "开机打招呼的请求没发")
	var sk0 := sick.duplicate()
	sick = []
	n0 = pv_reqs.size()
	_hello()
	await _pv_until(func(): return pv_reqs.size() > n0 and not brain.busy, 20.0, "开机打招呼（只有心情）")
	sick = sk0
	sick[0] = _day_str(-1 if _hour() < 5 else 0)
	await _pv_until(func(): return not brain.busy, 20.0, "大脑空下来")
	brain.paused = true
	_chat_now("我去吃饭了")
	brain.paused = false
	_pv_check(loc_off.has("going") and not going.is_empty(), "离线说去哪没标")
	_set_state("idle")
	pending = ""
	say_line = ""
	n0 = pv_reqs.size()
	_on_master_back(900.0)
	await _pv_until(func(): return pv_reqs.size() > n0 and not brain.busy, 20.0, "迎接主人回来")
	_pv_check(pv_reqs.slice(n0).any(func(r): return String(r["body"]).contains("刚回来")), "迎接主人回来的请求没发")
	n0 = pv_reqs.size()
	test_journal = true
	journal_t = 0.0
	journal_try_at = -1e9
	_journal_tick(0.0)
	test_journal = false
	await _pv_until(func(): return pv_reqs.size() > n0 and not brain.journal_busy, 20.0, "补写的日记回来")
	await _pv_journal_today()
	pv_how.append({"match": "PVON2", "kind": "empty"})
	await _pv_chat("PVON2 再聊一句")
	_pv_check(pv_reqs.filter(func(r): return String(r["body"]).contains("PVON2")).size() == 2, "空话没有悄悄再问一次")
	pv_how.append({"match": "PVON3", "kind": "http500"})
	await _pv_chat("PVON3 服务器出错")
	pv_how.append({"match": "PVON4", "kind": "bad"})
	await _pv_chat("PVON4 回的不是 JSON")
	pv_how.append({"match": "PVON5", "kind": "badline"})
	pv_how.append({"match": "PVON5", "kind": "badline"})
	await _pv_chat("PVON5 回的格式不对")
	pv_how.append({"match": "PVON9", "kind": "typed400"})
	await _pv_chat("PVON9 错误字段是外面来的")
	pv_how.append({"match": "PVWS", "kind": "weirdstop"})
	await _pv_chat("PVWS 停的原因是外面来的")

	print("%6.1f 秒  [⑦ 换一家（OpenAI）]" % test_t)
	brain.use = "openai"
	brain.conf["openai"]["key"] = "test-key"
	n0 = pv_reqs.size()
	await _pv_chat("PVON6 换了一家")
	await _pv_journal_today()
	_pv_check(pv_reqs.slice(n0).all(func(r): return String(r["path"]).ends_with("/chat/completions")), "换了一家，请求没走 OpenAI 那条路")
	brain.use = "claude"

	print("%6.1f 秒  [⑧ 清空时还有请求在路上：聊天、写日记]" % test_t)
	await _pv_until(func(): return not brain.busy and not brain.journal_busy, 20.0, "大脑空下来")
	pv_hold = true
	n0 = pv_reqs.size()
	_chat_now("PVF1 这句话还在路上")
	await _pv_until(func(): return pv_reqs.size() > n0, 20.0, "在路上的那句发出去")
	_forget_chat()
	var cut := pv_reqs.size()
	pv_how.append({"match": "PVF1", "line": "PVF2 晚到的回话", "remember": "PVF3 晚到的记忆"})
	pv_hold = false
	await _pv_until(func(): return not brain.busy, 20.0, "在路上的那句回来")
	for i in 10:
		await get_tree().process_frame
	_pv_check(not var_to_str(brain.history).contains("PVF") and not var_to_str(brain.memory).contains("PVF") and not bubble_label.text.contains("PVF2") \
		and said_hist.is_empty() and chat_wait == "" and not var_to_str(day_log).contains("PVF"), "清空以后晚到的那句写回来了 / 没清干净")
	pv_hold = true
	n0 = pv_reqs.size()
	journal_day = today_day
	journal_fold = {}
	brain.journal(today_day, _journal_material(today_day, true))
	await _pv_until(func(): return pv_reqs.size() > n0, 20.0, "日记那一路发出去")
	_forget_chat()
	pv_how.append({"match": "\"unit\"", "diary": "PVF4 晚到的日记"})
	pv_hold = false
	await _pv_until(func(): return not brain.journal_busy, 20.0, "日记那一路回来")
	for i in 10:
		await get_tree().process_frame
	_pv_check(not String(diary_log.get(today_day, "")).contains("PVF4"), "清空以后晚到的日记写进日记本了")
	await _pv_chat("PVON7 清完以后再聊")
	for r in pv_reqs.slice(cut):
		for mk in ["PVF1", "PVF2", "PVF3", "PVF4"]:
			_pv_check(not String(r["body"]).contains(mk), "清空以后的请求里还有 %s" % mk)

	print("%6.1f 秒  [⑨ 发出去的请求、日志里有没有离线说的话]" % test_t)
	var offm := _pv_marks(["A", "B"]) + ["PVO1", "PVO2", "PVO3", "PVO4", "PVO5", "PVO6", "PVO7", "PVO8", "PVO9", "PVOF", "PVP1", "PVP2"] + ["PVA8", "PVB8", "回答了你的问题「", "」：咖啡", "主人喜欢喝咖啡", "头疼", "心情还行", "答应你今晚早点睡", "答应过你今晚早点睡", "说去吃饭", "走之前说去", "说心情不太好"]
	for r in pv_reqs:
		for mk in offm:
			_pv_check(not String(r["body"]).contains(mk), "请求里有离线说的话 %s（%s）" % [mk, r["path"]])
	var allb := "\n".join(PackedStringArray(pv_reqs.map(func(r): return String(r["body"]))))
	_pv_check(allb.contains("PVON1"), "假服务器没收到在线说的那句（自查本身有问题）")
	_pv_check(allb.contains("PVM"), "大脑记的旧记忆没带上（升级不该动它）")
	_pv_check(allb.contains("（没人说话）"), "没收到主动聊天的请求")
	_pv_check(pv_reqs.filter(func(r): return _pv_is_journal(r)).size() >= 3, "日记请求不够")
	for mk in ["PVNAME", "PVT", "PVR"]:
		print("%6.1f 秒    称呼 / 待办 / 提醒「%s」接上大脑以后带上了：%s（照说明：你让她记的这几样会带）" % [test_t, mk, allb.contains(mk)])
	var lg := FileAccess.get_file_as_string(brain.LOG)
	_pv_check(lg.begins_with(brain.LOG_HEAD), "日志开头不是新格式的说明")
	_pv_check(not lg.contains("PV"), "日志里有原文：%s" % lg.substr(lg.find("PV") - 40, 80))
	_pv_check(lg.contains("等了") and lg.contains("HTTP 500") and lg.contains("HTTP 400") and lg.contains("unknown"), "日志里该有的几项没有（认不得的错误字段该写 unknown）")
	print("%6.1f 秒    一共 %d 个请求（%d 个日记），日志 %d 行" % [test_t, pv_reqs.size(), pv_reqs.filter(func(r): return _pv_is_journal(r)).size(), lg.count("\n")])

	var bf := FileAccess.open(brain.LOG, FileAccess.WRITE)
	bf.store_line(brain.LOG_HEAD)
	bf.store_string("x".repeat(brain.LOG_MAX - brain.LOG_HEAD.to_utf8_buffer().size() - 30) + "\n")
	bf.close()
	brain._log("[自查] 日志快满了，再写一行看会不会超过上限")
	var bsz := FileAccess.get_file_as_bytes(brain.LOG).size()
	_pv_check(bsz <= brain.LOG_MAX and FileAccess.get_file_as_string(brain.LOG).begins_with(brain.LOG_HEAD), "日志写完超过上限了：%d 字节" % bsz)

	print("%6.1f 秒  [⑨b 接着大脑时说的照常带上]" % test_t)
	await _pv_chat("PVON8 我今天有点头疼")
	_pv_check(sick.size() == 2 and not loc_off.has("sick"), "接着大脑时说的不舒服还标着只留在本机：%s" % [loc_off])
	_pv_check(_hour() < 5 or _ctx().contains("头疼"), "接着大脑时说的不舒服没进背景")
	_pv_check(day_log.any(func(e): return String(e[1]).contains("头疼") and not _off_e(e)), "接着大脑时记的流水账被标成只留在本机了")

	print("%6.1f 秒  [⑩ 忘掉聊过的话和记在心上的事]" % test_t)
	_confirmed(18, true)
	for i in 5:
		await get_tree().process_frame
	lg = FileAccess.get_file_as_string(brain.LOG)
	_pv_check(brain.memory.is_empty() and brain.history.is_empty(), "记在心上的事 / 聊天记录没清")
	_pv_check(lg.strip_edges() == brain.LOG_HEAD, "日志没清干净：%s" % lg)
	_pv_check(not var_to_str(day_log).contains("你答") and not var_to_str(day_log).contains("主人说") and not var_to_str(day_log).contains("回答了你的问题"), "流水账里还有聊天内容：%s" % [day_log])
	_pv_check(sick.is_empty() and loc_off.is_empty() and String(master_feel[0]) == "" and bed_promise == "" and going.is_empty(), "从聊天里听来的身体、心情、早睡、去哪没忘掉")
	_pv_check(call_me == "PVNAME" and var_to_str(todos).contains("PVT") and not reminders.is_empty() and not taught.is_empty() and not good_log.is_empty() and diary_log.has(yday), "该留着的（称呼、待办、提醒、教的话、好事、日记）没留住")

	print("%6.1f 秒  [⑪ key 没收好要说]" % test_t)
	brain.key_warn = brain._key_warn_of(["claude 的 key 没加密成，先照明文用着（还留在 brain.cfg 里）", "key 已经加密收好、brain.cfg 里的明文清掉了：openai"])
	_key_warn_say()
	_pv_check(brain.key_warn.contains("没加密成") and not brain.key_warn.contains("加密收好") and bubble_label.text.contains("没收好"), "key 没收好没说：%s / %s" % [brain.key_warn, bubble_label.text])
	brain.key_warn = ""

	if pv_bad.is_empty():
		print("%6.1f 秒  [完] 隐私自查都过了" % test_t)
		get_tree().quit()
	else:
		print("%6.1f 秒  [没过] %d 处：\n  %s" % [test_t, pv_bad.size(), "\n  ".join(PackedStringArray(pv_bad))])
		get_tree().quit(1)


func _pv_is_journal(r: Dictionary) -> bool:
	return String(r["body"]).contains("\"unit\"")


func _pv_marks(tags: Array) -> Array:
	var a: Array = []
	for t in tags:
		for i in range(1, 9):
			a.append("PV%s%d" % [t, i])
	return a


func _pv_offline(t: String) -> void:
	_chat_now("PV%s1 随便聊聊今天的天气" % t)
	truth_wait = 0
	truth_at = clock
	_chat_now("PV%s2 火锅" % t)
	good_wait = "好事"
	good_at = clock
	_chat_now("PV%s3 看了「喜剧」后去吃了好吃的蛋糕PV%s8" % [t, t])
	_chat_now("教你说「PV%s4 早安」" % t)
	_note("主人让你帮忙做决定（PV%s5 甲、PV%s5 乙）" % [t, t])
	gift_name = "PV%s6.txt" % t
	_note("主人把文件拖给了你（%s）" % gift_name)
	_note("主人记了一笔账：PV%s7 奶茶 15 元" % t)
	_chat_now("我今天有点头疼")
	_chat_now("我去吃饭了")
	for qa in [["drink", "咖啡"], ["feel_ask", "还行"], ["bed_ask", "好，今晚早睡"]]:
		_set_state("idle")
		pending = ""
		say_line = ""
		quiz_cur = String(qa[0])
		choice_box.visible = true
		_answer_choice(String(qa[1]))
	await get_tree().process_frame
	_pv_check(sick.size() == 2 and String(sick[1]) == "头疼" and loc_off.has("sick"), "离线说的不舒服没记上 / 没标：%s %s" % [sick, loc_off])
	_pv_check(String(master_feel[1]) == "还行" and bed_promise != "" and not going.is_empty() and String(quiz_ans.get("drink", "")) == "咖啡" \
		and loc_off.has("feel") and loc_off.has("bed") and loc_off.has("going"), "离线的心情 / 早睡 / 去哪 / 选择题没记上或没标：%s %s %s %s" % [master_feel, bed_promise, going, loc_off])
	var lk := func(s: String): return s.contains("咖啡") or s.contains("头疼") or s.contains("心情还行") or s.contains("早点睡") or s.contains("去吃饭")
	_pv_check(day_log.any(func(e): return String(e[1]).contains("咖啡")), "本机流水账里该留着选择题的回答：%s" % [day_log])
	_pv_check(day_log.filter(func(e): return lk.call(String(e[1]))).all(func(e): return _off_e(e)) and recent.filter(func(r): return lk.call(String(r[1]))).all(func(r): return _off_r(r)), \
		"离线的选择题 / 不舒服 / 心情 / 去哪记下来没打「只留在本机」：%s" % [day_log])
	_pv_check(good_off.has(_day_str(0)) and String(good_log.get(_day_str(0), "")).contains("PV%s3" % t) and String(good_log.get(_day_str(0), "")).contains("PV%s8" % t), "离线的好事没记上 / 没标")
	_pv_check(taught_off.any(func(x): return String(x).contains("PV%s4" % t)), "离线教的话没标：%s / %s" % [taught, taught_off])
	_pv_check(brain.memory.any(func(m): return String(m["s"]).contains("PV%s2" % t) and bool(m.get("off", false))), "离线问答的记忆没标：%s" % [brain.memory])
	for i in range(1, 9):
		var mk := "PV%s%d" % [t, i]
		_pv_check(not var_to_str(day_log).contains(mk) and not var_to_str(recent).contains(mk), "离线说的话 %s 进了流水账 / 刚才的事：%s" % [mk, day_log])


func _pv_restart() -> void:
	day_log = []
	journal_due = []
	journal_n = -1
	good_log = {}
	good_off = {}
	taught = []
	taught_off = []
	call_me = ""
	todos = []
	reminders = []
	sick = []
	loc_off = {}
	privacy_mem_due = false
	_load_settings()
	brain.memory.clear()
	brain._load_memory()
	if privacy_mem_due:
		_privacy_mem()


func _pv_chat(text: String) -> void:
	await _pv_until(func(): return not brain.busy, 20.0, "大脑空下来")
	var n := pv_reqs.size()
	_chat_now(text)
	await _pv_until(func(): return pv_reqs.size() > n and not brain.busy, 20.0, "「%s」发出去、回来" % text)


func _pv_journal_today() -> void:
	await _pv_until(func(): return not brain.journal_busy, 20.0, "日记那一路空下来")
	var n := pv_reqs.size()
	journal_day = today_day
	journal_fold = {}
	_pv_check(brain.journal(today_day, _journal_material(today_day, true)), "今天的日记没发出去")
	await _pv_until(func(): return pv_reqs.size() > n and not brain.journal_busy, 20.0, "今天的日记回来")


func _pv_until(cond: Callable, secs: float, what: String) -> bool:
	var t0 := Time.get_ticks_msec()
	while not bool(cond.call()):
		if Time.get_ticks_msec() - t0 > secs * 1000.0:
			_pv_check(false, "等不到：%s" % what)
			return false
		await get_tree().process_frame
	return true


func _pv_check(ok: bool, msg: String) -> void:
	if not ok:
		pv_bad.append(msg)
		print("%6.1f 秒    ✗ %s" % [test_t, msg])


func _pv_poll() -> void:
	if pv_srv == null:
		return
	while pv_srv.is_connection_available():
		pv_conns.append({"c": pv_srv.take_connection(), "buf": PackedByteArray(), "req": -1, "sent": false})
	for k in pv_conns:
		var c: StreamPeerTCP = k["c"]
		c.poll()
		if c.get_status() != StreamPeerTCP.STATUS_CONNECTED:
			continue
		var n := c.get_available_bytes()
		if n > 0:
			var got: Array = c.get_data(n)
			if int(got[0]) == OK:
				k["buf"] = (k["buf"] as PackedByteArray) + (got[1] as PackedByteArray)
		if int(k["req"]) < 0:
			var buf: PackedByteArray = k["buf"]
			var hs := buf.get_string_from_ascii()
			var he := hs.find("\r\n\r\n")
			if he < 0:
				continue
			var head := hs.substr(0, he)
			var cl := 0
			for l in head.split("\r\n"):
				if l.to_lower().begins_with("content-length:"):
					cl = int(l.substr(15).strip_edges())
			if buf.size() < he + 4 + cl:
				continue
			pv_reqs.append({"path": head.get_slice("\r\n", 0).get_slice(" ", 1), "body": buf.slice(he + 4, he + 4 + cl).get_string_from_utf8()})
			k["req"] = pv_reqs.size() - 1
		if not bool(k["sent"]) and not pv_hold:
			_pv_answer(k)


func _pv_answer(k: Dictionary) -> void:
	k["sent"] = true
	var rq: Dictionary = pv_reqs[int(k["req"])]
	var body := String(rq["body"])
	var how := {}
	for i in pv_how.size():
		if body.contains(String(pv_how[i]["match"])):
			how = pv_how.pop_at(i)
			break
	var kind := String(how.get("kind", "ok"))
	var code := 200
	var out := ""
	if kind == "http500":
		code = 500
		out = JSON.stringify({"error": {"type": "server_error", "code": "boom", "message": "PVERR 服务器回的原文，带着请求里的话"}})
	elif kind == "bad":
		out = "PVBAD 不是 JSON 的原文"
	elif kind == "typed400":
		code = 400
		out = JSON.stringify({"error": {"type": "PVERRT 外面来的类型", "code": "PVERRC", "status": "PVERRS", "message": "PVERRM 原文"}})
	else:
		var it := ""
		if _pv_is_journal(rq):
			it = JSON.stringify({"diary": String(how.get("diary", "12月13日　PVDIARY 假日记。")), "unit": "", "us": "", "me": ""})
		elif kind in ["badline", "weirdstop"]:
			it = "PVBADLINE 原文不是 JSON"
		else:
			it = JSON.stringify({"line": "" if kind == "empty" else String(how.get("line", "PVLINE 假回话")), "action": "none", "face": "normal",
				"remind_minutes": 0, "remind_text": "", "remember": String(how.get("remember", "")), "todo": "", "todo_done": "",
				"countdown": "", "countdown_date": "", "mood": 0, "choices": []})
		if String(rq["path"]).contains("/v1/messages"):
			out = JSON.stringify({"content": [{"type": "text", "text": it}], "stop_reason": "PVSTOP 外面来的" if kind == "weirdstop" else "end_turn", "usage": {"input_tokens": 10, "output_tokens": 5}})
		else:
			out = JSON.stringify({"choices": [{"message": {"role": "assistant", "content": it}, "finish_reason": "stop"}], "usage": {"prompt_tokens": 10, "completion_tokens": 5}})
	var bb := out.to_utf8_buffer()
	var c: StreamPeerTCP = k["c"]
	c.put_data(("HTTP/1.1 %d %s\r\nContent-Type: application/json\r\nContent-Length: %d\r\nConnection: close\r\n\r\n" % [code, "OK" if code == 200 else "Error", bb.size()]).to_utf8_buffer() + bb)
