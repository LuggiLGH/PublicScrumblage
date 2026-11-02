extends BehaviourScript

@onready var meter_manager   = $"../MeterManager"
@onready var health_manager  = $"../HealthManager"

@onready var visuals_normal            = $"../Visuals"
@onready var visuals_default_container = $"../Visuals/Default"
@onready var visuals_move              = $"../VisualsMove"
@onready var visuals_dash              = $"../Visuals/Default/VisualsDash"
@onready var visuals_flame             = $"../VisualsFlame"
@onready var visuals_slam_up           = $"../VisualsSlam_Up"
@onready var visuals_slam_down         = $"../VisualsSlam_Down"
@onready var ball_sprite_normal        = $"../Visuals/Default/Default"
@onready var ball_sprite_side_c        = $"../Visuals/Default/Default_Side_C"
@onready var ball_sprite_ocwa          = $"../Visuals/Default/DEFAULT_OCWA"
@onready var oryx_jacket               = $"../ORYX_JACKET"
@onready var oryx_left_horn            = $"../Oryx_Left_Horn"
@onready var oryx_right_horn           = $"../Oryx_Right_Horn"
@onready var oryx_pootis_hat           = $"../ORYX_POOTIS_HAT"
@onready var dash_sprite               = $"../DashSprite"
@onready var uppercut_sprite           = $"../UppercutSprite"
@onready var hand_sign_sprite          = $"../HandSign"
@onready var movebar                   = $"../StatsUI/BallStatDisplay/Box/BattleBar/Movebar"
@onready var win_quote: Control         = $"../StatsUI/BallStatDisplay/WinSpeech/WinBubble/Description"
@onready var ult_icon                  = $"../StatsUI/BallStatDisplay/Box/BattleBar/Icon_ULT"
@onready var afterimager               = $Afterimager

@onready var move_display_slot1 = $"../StatsUI/BallStatDisplay/Box/BattleBar/StatusDisplayer/Slot1"
@onready var move_display_slot2 = $"../StatsUI/BallStatDisplay/Box/BattleBar/StatusDisplayer/Slot2"
@onready var move_display_slot3 = $"../StatsUI/BallStatDisplay/Box/BattleBar/StatusDisplayer/Slot3"

var punch_sprite = null

var flame_res = preload("res://Balls/Fighters/Oryx/OryxFlame.tscn")

@export var enable_dash_kick:        bool = true
@export var enable_upper_slam:       bool = true
@export var enable_flame_ball:       bool = true
@export var enable_move_sfx:         bool = true
@export var enable_hit_reaction_sfx: bool = false

@export var dash_kick_damage:     float = 4.0
@export var uppercut_slam_damage: float = 8.0
@export var flame_ball_damage:    float = 6.0

@export var use_side_b_splash: bool = false
@export var use_side_c_splash: bool = false
@export var ocwa_oryx:         bool = false
@export var oryx_pootis:       bool = false
@export var no_cooldown_mode:  bool = false

const ICON_DASH  = preload("res://Balls/Fighters/Oryx/Icon_Dash_Kick.png")
const ICON_FLAME = preload("res://Balls/Fighters/Oryx/Icon_Flameball.png")
const ICON_SLAM  = preload("res://Balls/Fighters/Oryx/Icon_slam.png")

const SFX_DASH         = "res://Balls/Fighters/Oryx/DashKick_Move_Sound.ogg"
const SFX_FLAME        = "res://Balls/Fighters/Oryx/FlameBall_Move_Sound.ogg"
const SFX_SLAM         = "res://Balls/Fighters/Oryx/Slam_Move_Sound.ogg"
const SFX_ULT          = "res://Balls/Fighters/Oryx/ORYX_COMBO_SOUND.ogg"
const SFX_HIT_REACTION = "res://Balls/Fighters/Oryx/damn.mp3"
const SFX_PUNCH        = "res://Balls/Fighters/Oryx/ARC_BTL_CMN_Hit_Small-A.ogg"

enum Move { DASH_KICK = 0, UPPER_OR_SLAM = 1, FLAME_BALL = 2 }
const MOVE_NAMES: Array = ["Dash Kick", "Upper/Slam", "Flame Ball"]

var move_history:  Array = []
const MAX_HISTORY: int   = 3

var move_timer:     float = 0.0
@export var next_move_time: float = 5.5
@export var MOVE_MIN:       float = 5.5
@export var MOVE_MAX:       float = 5.5

var is_performing_move: bool = false
var is_in_ult:          bool = false

var dash_collision:     bool = false
var uppercut_collision: bool = false
var dash_blocker        = null
var uppercut_blocker    = null

@export var AUTOGAIN_RATE: float = 5.2

const ULT_DAMAGE_BOOST: float = 1.0
const CRIT_MULT:        float = 2.0

const PULLBACK_FRAMES:   int   = 5
const ARC_FRAMES:        int   = 16
const STRAIGHT_FRAMES:   int   = 28
const MIN_DASH_FRAMES:   int   = 3
const MAX_DASH_FRAMES:   int   = 90
const MIN_DASH_DISTANCE: float = 120.0
const MIN_SLAM_FRAMES:   int   = 8
const MIN_WALL_FRAMES:   int   = 6

const PULLBACK_SPEED:   float = 600.0
const DASH_SPEED:       float = 3000.0
const LAUNCH_SPEED:     float = 1200.0
const FLAME_SPEED:      float = 700.0
const FAST_FLAME_SPEED: float = 1400.0
const NORMAL_SPEED:     float = 650.0

const HIT_RANGE:               float = 90.0
const UPPERCUT_HIT_RANGE:      float = 325.0
const UPPERCUT_VERT_HIT_RANGE: float = 90.0
const NEAR_BALL_RANGE:         float = 75.0
const SLAM_FALLBACK_RANGE:     float = 180.0
const SLAM_FALLBACK_DOT:       float = 0.3

const SPRITE_OFFSET:          float = 55.0
const SPRITE_ROT_OFFSET:      float = 1.5707963
const UPPERCUT_SPRITE_OFFSET: float = 200.0
const HANDSIGN_ROT_OFFSET:    float = 0.0
const HANDSIGN_OFFSET:        float = 120.0
const FIREBALL_ROT_OFFSET:    float = 1.5707963

const DEFAULT_SELF_KNOCKBACK: float = 25.0

var last_hit_path:     String  = ""
var _slam_active:      bool    = false
var _slam_hit_dealt:   bool    = false
var _slam_is_upper:    bool    = true
var _slam_horiz_dir:   Vector2 = Vector2.ZERO
var _slam_damage_mult: float   = 1.0

func _ready():
	super()

	var tex_default  = get_node_or_null("../StatsUI/BallStatDisplay/VsSplash/SPLASHART/TextureRect")
	var tex_ocwa     = get_node_or_null("../StatsUI/BallStatDisplay/VsSplash/SPLASHART/TextureRect2")
	var tex_side_b   = get_node_or_null("../StatsUI/BallStatDisplay/VsSplash/SPLASHART/TextureRect_Side_B")
	var tex_side_c   = get_node_or_null("../StatsUI/BallStatDisplay/VsSplash/SPLASHART/TextureRect_Side_C")
	var tex_pootis   = get_node_or_null("../StatsUI/BallStatDisplay/VsSplash/SPLASHART/TextureRect_pootis")

	if tex_default: tex_default.modulate.a = 0
	if tex_ocwa:    tex_ocwa.modulate.a    = 0
	if tex_side_b:  tex_side_b.modulate.a  = 0
	if tex_side_c:  tex_side_c.modulate.a  = 0
	if tex_pootis:  tex_pootis.modulate.a  = 0

	if use_side_c_splash:
		if tex_side_c:  tex_side_c.modulate.a  = 1
	elif use_side_b_splash:
		if tex_side_b:  tex_side_b.modulate.a  = 1
	elif ocwa_oryx or Global.skin_mode == "OCWA":
		if tex_ocwa:    tex_ocwa.modulate.a    = 1
	elif oryx_pootis:
		if tex_pootis:  tex_pootis.modulate.a  = 1
	else:
		if tex_default: tex_default.modulate.a = 1

	var is_ocwa = ocwa_oryx or Global.skin_mode == "OCWA"
	ball_sprite_ocwa.visible = false
	oryx_jacket.visible      = false
	if is_ocwa:
		ball_sprite_normal.visible = false
		ball_sprite_ocwa.visible   = true
		oryx_jacket.visible        = true

	if oryx_pootis:
		punch_sprite = get_node_or_null("../Rotater/Attacks/Hit_POOTIS")
		call_deferred("_setup_pootis_skin")
	else:
		punch_sprite = get_node_or_null("%Hit1")
	if punch_sprite:
		punch_sprite.emitting = false

	movebar.min_value = 0
	movebar.max_value = 100
	movebar.value     = 0

	sc.set_base_stat("ContactDamager.damage", 0)
	next_move_time            = randf_range(MOVE_MIN, MOVE_MAX)
	dash_sprite.visible       = false
	uppercut_sprite.visible   = false
	hand_sign_sprite.visible  = false
	uppercut_sprite.z_index   = 10
	dash_sprite.z_index       = 10
	hand_sign_sprite.z_index  = 10
	ult_icon.visible          = false
	afterimager.active        = false
	_show_normal_sprite()
	_hide_move_history_display()
	EventManager.won.connect(_on_match_won)
	if no_cooldown_mode:
		MOVE_MIN       = 0.0
		MOVE_MAX       = 0.0
		next_move_time = 0.0
	print("Oryx ready")

func _setup_pootis_skin():
	await get_tree().process_frame
	ball.skin = "POOTIS"
	ball.set_skin.emit()

func _on_match_won():
	WinQuotePicker()

func WinQuotePicker():
	if last_hit_path == "":
		win_quote.text = "..."
		return
	if last_hit_path.contains("Jacki"):
		win_quote.text = "\" Being too reliant on each other was your downfall \""
	elif last_hit_path.contains("Zhou"):
		win_quote.text = "\" letting all of your energy out like that only makes you tired, concentrate next time \""
	elif last_hit_path.contains("Lilac"):
		win_quote.text = "\" i know how it feels to have a curse like that.....i can help train you. \""
	elif last_hit_path.contains("King"):
		win_quote.text = "\" checkmate, monster \""
	elif last_hit_path.contains("Jade"):
		win_quote.text = "\" we may have the same curse... but mine burns brighter! \""
	elif last_hit_path.contains("Lancelot"):
		win_quote.text = "\" you seem cute.. want to come over to my house sometime? \""
	elif last_hit_path.contains("Daisydill"):
		win_quote.text = "\" sometimes less is more \""
	elif last_hit_path.contains("Streak"):
		win_quote.text = "\" you may be a living sun, but my flame is eternal! \""
	elif last_hit_path.contains("Mack Timeless"):
		win_quote.text = "\" thanks for the massage \""
	elif last_hit_path.contains("Ace"):
		win_quote.text = "\" You may Have luck, but i have skill \""
	elif last_hit_path.contains("Charmy"):
		win_quote.text = "\" you wont be having me as dinner tonight \""
	elif last_hit_path.contains("Berri"):
		win_quote.text = "\" sorry to melting your body, my flame is hard to control sometimes \""
	elif last_hit_path.contains("Motorhead"):
		win_quote.text = "\" thanks for running into my fists \""
	elif last_hit_path.contains("Akida"):
		win_quote.text = "\" GET YOUR ASS OFF THAT FU#@$ SPIDER!! \""
	elif last_hit_path.contains("ControlKING"):
		win_quote.text = "\" you remind me of someone else.... \""
	elif last_hit_path.contains("Decanter (2.0)"):
		win_quote.text = "\" what the hell are taxes? \""
	elif last_hit_path.contains("Seire_Goodwin"):
		win_quote.text = "\" your horns may be bigger, but mines longer \""
	elif last_hit_path.contains("mau"):
		win_quote.text = "\" FOUND YOU, YOU LITTLE SH#$ \""
	elif last_hit_path.contains("Akuna"):
		win_quote.text = "\" knockoff \""
	elif last_hit_path.contains("Niron"):
		win_quote.text = "\" Your water can't douse my flames... Trust me... I tried.. \""
	elif last_hit_path.contains("KalamariTheFisherwoman"):
		win_quote.text = "\" Trying to reel me in ... not a smart move \""
	elif last_hit_path.contains("Lou"):
		win_quote.text = "\" Sorry for melting your bullets \""
	elif last_hit_path.contains("Kenta"):
		win_quote.text = "\" My eternal flame is something that can't be simply frozen \""
	elif last_hit_path.contains("Frauke"):
		win_quote.text = "\" No matter how big you are.. The eternal flame is bigger \""
	elif last_hit_path.contains("Red_and_Ghastly"):
		win_quote.text = "\" I beat you, And all i get is this lousy shirt?... \""
	elif last_hit_path.contains("Callisto 2.0"):
		win_quote.text = "\" Should've listened... i said the water would boil from my eternal flame \""
	else:
		win_quote.text = "\"that was a well fought match, ready for round 2? \""

func _hide_all_move_sprites() -> void:
	visuals_move.visible      = false
	visuals_dash.visible      = false
	visuals_flame.visible     = false
	visuals_slam_up.visible   = false
	visuals_slam_down.visible = false

func _show_normal_sprite() -> void:
	var is_ocwa = ocwa_oryx or Global.skin_mode == "OCWA"
	sc.set_base_stat("ContactDamager.collision_disabled", false)
	visuals_normal.visible            = true
	visuals_default_container.visible = true
	ball_sprite_normal.visible        = not use_side_c_splash and not is_ocwa
	ball_sprite_side_c.visible        = use_side_c_splash
	ball_sprite_ocwa.visible          = is_ocwa
	oryx_jacket.visible               = is_ocwa
	oryx_left_horn.visible            = not oryx_pootis
	oryx_right_horn.visible           = not oryx_pootis
	oryx_pootis_hat.visible           = oryx_pootis
	_hide_all_move_sprites()

func _show_move_sprite() -> void:
	visuals_normal.visible            = false
	visuals_default_container.visible = false
	_hide_all_move_sprites()
	visuals_move.visible              = true

func _show_dash_visual() -> void:
	visuals_normal.visible            = true
	visuals_default_container.visible = true
	ball_sprite_normal.visible        = false
	ball_sprite_side_c.visible        = false
	ball_sprite_ocwa.visible          = false
	_hide_all_move_sprites()
	visuals_dash.visible              = true

func _show_flame_visual() -> void:
	visuals_normal.visible            = false
	visuals_default_container.visible = false
	_hide_all_move_sprites()
	visuals_flame.visible             = true

func _show_slam_visual(going_up: bool, flip_right: bool) -> void:
	visuals_normal.visible            = false
	visuals_default_container.visible = false
	_hide_all_move_sprites()
	if going_up:
		visuals_slam_up.visible = true
		visuals_slam_up.flip_h  = flip_right
	else:
		visuals_slam_down.visible = true
		visuals_slam_down.flip_h  = flip_right

func _show_punch() -> void:
	if not punch_sprite:
		return
	punch_sprite.emitting = true
	SoundQueue.play(SFX_PUNCH)
	await delay(0.12)
	punch_sprite.emitting = false

func _hide_uppercut_sprite() -> void:
	uppercut_sprite.visible = false

func _update_uppercut_sprite(horiz_dir: Vector2, pointing_up: bool) -> void:
	var side_offset = Vector2(horiz_dir.x * UPPERCUT_SPRITE_OFFSET, 0.0)
	uppercut_sprite.global_position = ball.global_position + side_offset
	uppercut_sprite.global_rotation = 0.0 if pointing_up else PI
	if pointing_up:
		uppercut_sprite.flip_h = horiz_dir.x > 0
	else:
		uppercut_sprite.flip_h = horiz_dir.x < 0

func _enable_slam_contact(damage_mult: float, horiz_dir: Vector2, is_upper: bool) -> void:
	_slam_damage_mult = damage_mult
	_slam_horiz_dir   = horiz_dir
	_slam_is_upper    = is_upper
	sc.set_base_stat("ContactDamager.damage", 0)
	sc.set_base_stat("ContactDamager.crit_chance", 0.0)
	sc.set_base_stat("ContactDamager.crit_multiplier", 1.0)
	sc.set_base_stat("ContactDamager.collision_disabled", false)

func _disable_slam_contact() -> void:
	sc.set_base_stat("ContactDamager.damage", 0)
	sc.set_base_stat("ContactDamager.crit_chance", 0.0)
	sc.set_base_stat("ContactDamager.crit_multiplier", 1.0)
	sc.set_base_stat("ContactDamager.collision_disabled", false)

func _end_slam() -> void:
	_slam_active    = false
	_slam_hit_dealt = false
	_disable_slam_contact()
	_stop_uppercut_detection()
	await _wait_for_hitstop_end()
	_hide_uppercut_sprite()

func _update_move_history_display() -> void:
	var slots = [move_display_slot1, move_display_slot2, move_display_slot3]
	for slot in slots:
		if not is_instance_valid(slot):
			continue
		slot.visible    = false
		slot.texture    = null
		slot.modulate.a = 1.0
	for i in range(move_history.size()):
		if i >= slots.size():
			break
		var slot = slots[i]
		if not is_instance_valid(slot):
			continue
		slot.visible = true
		match move_history[i]:
			Move.DASH_KICK:     slot.texture = ICON_DASH
			Move.UPPER_OR_SLAM: slot.texture = ICON_SLAM
			Move.FLAME_BALL:    slot.texture = ICON_FLAME
		if i == move_history.size() - 1:
			slot.modulate.a = 1.0
		else:
			slot.modulate.a = 0.5

func _hide_move_history_display() -> void:
	var slots = [move_display_slot1, move_display_slot2, move_display_slot3]
	for slot in slots:
		if not is_instance_valid(slot):
			continue
		slot.visible = false
		slot.texture = null

func _hide_move_icon_at_index(index: int) -> void:
	var slots = [move_display_slot1, move_display_slot2, move_display_slot3]
	if index >= 0 and index < slots.size():
		if not is_instance_valid(slots[index]):
			return
		slots[index].visible = false
		slots[index].texture = null

func _get_nearest_enemy():
	var enemies      = get_tree().get_nodes_in_group("Ball")
	var nearest      = null
	var nearest_dist = INF
	var found_main   = false
	for enemy in enemies:
		if enemy == ball:
			continue
		if not is_instance_valid(enemy):
			continue
		if not enemy is BallBodyBase:
			continue
		if enemy.team == ball.team:
			continue
		if enemy.is_in_group("Projectile"):
			continue
		var is_main = enemy.is_in_group("Main")
		var dist    = ball.global_position.distance_to(enemy.global_position)
		if is_main and not found_main:
			found_main   = true
			nearest      = enemy
			nearest_dist = dist
		elif is_main and found_main:
			if dist < nearest_dist:
				nearest_dist = dist
				nearest      = enemy
		elif not found_main:
			if dist < nearest_dist:
				nearest_dist = dist
				nearest      = enemy
	return nearest

func _restore_movement() -> void:
	var current = ball.linear_velocity
	if current.length() < 150.0:
		ball.set_velocity(Vector2.from_angle(randf() * TAU) * NORMAL_SPEED)
	else:
		ball.set_velocity(current.normalized() * NORMAL_SPEED)

func _reset_collision_flags() -> void:
	dash_collision     = false
	uppercut_collision = false

func _wait_for_hitstop_end() -> void:
	await get_tree().process_frame
	if HitstopManager.hitstopped:
		await HitstopManager.resume

func _is_enemy_ball(body) -> bool:
	return body is BallBodyBase and body.team != ball.team and not body.is_in_group("Projectile")

func _on_dash_body_entered(body) -> void:
	dash_collision = true
	dash_blocker   = body

func _start_dash_detection_delayed() -> void:
	await get_tree().process_frame
	dash_collision = false
	if not ball.body_entered.is_connected(_on_dash_body_entered):
		ball.body_entered.connect(_on_dash_body_entered)

func _stop_dash_detection() -> void:
	if ball.body_entered.is_connected(_on_dash_body_entered):
		ball.body_entered.disconnect(_on_dash_body_entered)

func _on_uppercut_body_entered(body) -> void:
	uppercut_collision = true
	uppercut_blocker   = body

func _start_uppercut_detection_delayed() -> void:
	await get_tree().process_frame
	uppercut_collision = false
	if not ball.body_entered.is_connected(_on_uppercut_body_entered):
		ball.body_entered.connect(_on_uppercut_body_entered)

func _stop_uppercut_detection() -> void:
	if ball.body_entered.is_connected(_on_uppercut_body_entered):
		ball.body_entered.disconnect(_on_uppercut_body_entered)

func _do_random_move() -> void:
	if is_performing_move or is_in_ult:
		return
	var available_moves: Array = []
	if enable_dash_kick:
		available_moves.append(Move.DASH_KICK)
	if enable_upper_slam:
		available_moves.append(Move.UPPER_OR_SLAM)
	if enable_flame_ball:
		available_moves.append(Move.FLAME_BALL)
	if available_moves.is_empty():
		print("No moves enabled -- skipping")
		return
	var move: int = available_moves[randi() % available_moves.size()]
	print("Oryx: ", MOVE_NAMES[move])
	move_history.append(move)
	if move_history.size() > MAX_HISTORY:
		move_history.pop_front()
	print("History: ", move_history.map(func(m): return MOVE_NAMES[m]))
	_update_move_history_display()
	is_performing_move = true
	_reset_collision_flags()
	sc.set_base_stat("HitProcessor.immune", true)
	match move:
		Move.DASH_KICK:     await _dash_kick(1.0)
		Move.UPPER_OR_SLAM: await _upper_or_slam(1.0)
		Move.FLAME_BALL:    await _flame_ball(1.0)
	await delay(0.1)
	sc.set_base_stat("HitProcessor.immune", false)
	_show_normal_sprite()
	_restore_movement()
	is_performing_move = false

func _dash_kick(damage_mult: float) -> void:
	dash_collision = false
	dash_blocker   = null
	var target = _get_nearest_enemy()
	if not is_instance_valid(target):
		return

	afterimager.active = true

	var pullback_dir = -ball.global_position.direction_to(target.global_position)
	for _frame in range(PULLBACK_FRAMES):
		ball.set_velocity(pullback_dir * PULLBACK_SPEED)
		await get_tree().process_frame

	if not is_instance_valid(target):
		afterimager.active = false
		return

	var dir        = ball.global_position.direction_to(target.global_position)
	var dash_start = ball.global_position

	_show_dash_visual()
	if enable_move_sfx:
		SoundQueue.play(SFX_DASH)

	sc.set_base_stat("ContactDamager.collision_disabled", true)
	sc.set_base_stat("ContactDamager.self_knockback", 0)

	dash_sprite.visible  = true
	dash_sprite.position = dir * SPRITE_OFFSET
	dash_sprite.rotation = dir.angle() + SPRITE_ROT_OFFSET

	_start_dash_detection_delayed()
	await get_tree().process_frame
	dash_collision = false

	var dash_frames: int = 0
	var traveled:    bool = false

	while dash_frames < MAX_DASH_FRAMES:
		dash_frames += 1
		traveled = dash_frames >= MIN_DASH_FRAMES and ball.global_position.distance_to(dash_start) >= MIN_DASH_DISTANCE

		if not is_instance_valid(target):
			dash_sprite.visible = false
			_stop_dash_detection()
			sc.set_base_stat("ContactDamager.collision_disabled", false)
			sc.set_base_stat("ContactDamager.self_knockback", DEFAULT_SELF_KNOCKBACK)
			afterimager.active = false
			return

		if dash_collision:
			if _is_enemy_ball(dash_blocker) and traveled:
				break
			elif not traveled:
				dash_collision = false
				dash_blocker   = null
			elif dash_blocker is BallBodyBase:
				dash_collision = false
				dash_blocker   = null
				if is_instance_valid(target):
					dir = ball.global_position.direction_to(target.global_position)
			else:
				break

		var current_dir      = ball.global_position.direction_to(target.global_position)
		dash_sprite.position = current_dir * SPRITE_OFFSET
		dash_sprite.rotation = current_dir.angle() + SPRITE_ROT_OFFSET

		ball.set_velocity(dir * DASH_SPEED)
		await get_tree().process_frame

	_stop_dash_detection()

	if _is_enemy_ball(dash_blocker):
		_deal_dash_kick(dash_blocker, dir, damage_mult)
		Global.quake_trigger.emit(0.3)
		if enable_move_sfx:
			SoundQueue.play("res://Balls/Fighters/Oryx/V_SF6_Juri_UltimateSkill_01_01_02.ogg")
		print("Dash kick!")

	sc.set_base_stat("ContactDamager.collision_disabled", false)
	sc.set_base_stat("ContactDamager.self_knockback", DEFAULT_SELF_KNOCKBACK)
	dash_sprite.visible = false
	afterimager.active  = false

func _deal_dash_kick(target, dir: Vector2, damage_mult: float) -> void:
	EventManager.hit.emit({
		"DAMAGE":          dash_kick_damage * damage_mult,
		"ATTACKER":        ball,
		"VICTIM":          target,
		"KNOCKBACK":       35.0,
		"DIRECTION":       dir,
		"SELF_KNOCKBACK":  0,
		"CRIT_CHANCE":     0.0,
		"CRIT_MULTIPLIER": CRIT_MULT,
		"TYPE":            ["PHYSICAL"],
		"SFX":             "",
		"ID":              "ORYXDASH",
		"MISC":            {}
	})

func _upper_or_slam(damage_mult: float) -> void:
	var target = _get_nearest_enemy()
	if not is_instance_valid(target):
		return
	var is_below: bool = ball.global_position.y > target.global_position.y
	if is_below:
		await _do_uppercut(target, damage_mult)
	else:
		await _do_kick_slam(target, damage_mult)

func _do_uppercut(target, damage_mult: float) -> void:
	uppercut_collision = false
	uppercut_blocker   = null
	var horiz_dir  = Vector2(sign(target.global_position.x - ball.global_position.x), 0.0)
	var arc_dir    = Vector2(horiz_dir.x * 0.75, -0.66).normalized()
	var flip_right = horiz_dir.x > 0
	var slam_frames: int = 0

	_show_slam_visual(true, flip_right)
	if enable_move_sfx:
		SoundQueue.play(SFX_SLAM)

	uppercut_sprite.visible = true
	_update_uppercut_sprite(horiz_dir, true)
	_start_uppercut_detection_delayed()
	_enable_slam_contact(damage_mult, horiz_dir, true)
	_slam_active    = true
	_slam_hit_dealt = false

	var carrying: bool = false

	for _frame in range(ARC_FRAMES):
		slam_frames += 1
		if not is_instance_valid(target):
			await _end_slam()
			return
		if uppercut_collision:
			if not _is_enemy_ball(uppercut_blocker):
				uppercut_collision = false
				uppercut_blocker   = null
		_update_uppercut_sprite(horiz_dir, true)
		if not carrying:
			var diff         = target.global_position - ball.global_position
			var correct_side = diff.x * horiz_dir.x >= 0
			var near_ball    = ball.global_position.distance_to(target.global_position) <= NEAR_BALL_RANGE
			if (abs(diff.x) <= UPPERCUT_HIT_RANGE and abs(diff.y) <= UPPERCUT_VERT_HIT_RANGE and correct_side) or near_ball:
				carrying = true
		if carrying and not _slam_hit_dealt and slam_frames >= MIN_SLAM_FRAMES:
			_slam_hit_dealt = true
			_deal_uppercut_slam(target, horiz_dir, damage_mult)
			await _end_slam()
			return
		if carrying and is_instance_valid(target):
			target.set_velocity(arc_dir * LAUNCH_SPEED)
		ball.set_velocity(arc_dir * LAUNCH_SPEED)
		await get_tree().process_frame

	for _frame in range(STRAIGHT_FRAMES):
		slam_frames += 1
		if not is_instance_valid(target):
			await _end_slam()
			return
		if uppercut_collision:
			if not _is_enemy_ball(uppercut_blocker):
				uppercut_collision = false
				uppercut_blocker   = null
		_update_uppercut_sprite(horiz_dir, true)
		if not carrying:
			var diff         = target.global_position - ball.global_position
			var correct_side = diff.x * horiz_dir.x >= 0
			var near_ball    = ball.global_position.distance_to(target.global_position) <= NEAR_BALL_RANGE
			if (abs(diff.x) <= UPPERCUT_HIT_RANGE and abs(diff.y) <= UPPERCUT_VERT_HIT_RANGE and correct_side) or near_ball:
				carrying = true
		if carrying and not _slam_hit_dealt and slam_frames >= MIN_SLAM_FRAMES:
			_slam_hit_dealt = true
			_deal_uppercut_slam(target, horiz_dir, damage_mult)
			await _end_slam()
			return
		if carrying and is_instance_valid(target):
			target.set_velocity(Vector2(0.0, -1.0) * LAUNCH_SPEED)
		ball.set_velocity(Vector2(0.0, -1.0) * LAUNCH_SPEED)
		await get_tree().process_frame

	if not _slam_hit_dealt and is_instance_valid(target):
		var to_target    = target.global_position - ball.global_position
		var in_front     = to_target.normalized().dot(arc_dir) > SLAM_FALLBACK_DOT
		var correct_side = (target.global_position.x - ball.global_position.x) * horiz_dir.x >= 0
		if to_target.length() <= SLAM_FALLBACK_RANGE and in_front and correct_side:
			_slam_hit_dealt = true
			_deal_uppercut_slam(target, horiz_dir, damage_mult)
			await _end_slam()
			return

	await _end_slam()

func _deal_uppercut_slam(target, horiz_dir: Vector2, damage_mult: float) -> void:
	EventManager.hit.emit({
		"DAMAGE":          (uppercut_slam_damage * 0.5) * damage_mult,
		"ATTACKER":        ball,
		"VICTIM":          target,
		"KNOCKBACK":       0.0,
		"DIRECTION":       Vector2(horiz_dir.x * 0.2, -1.0).normalized(),
		"SELF_KNOCKBACK":  0,
		"CRIT_CHANCE":     1.0,
		"CRIT_MULTIPLIER": CRIT_MULT,
		"TYPE":            ["PHYSICAL"],
		"SFX":             "",
		"ID":              "ORYXUPPERCUT",
		"MISC":            {}
	})
	Global.quake_trigger.emit(0.5)
	if enable_hit_reaction_sfx:
		SoundQueue.play(SFX_HIT_REACTION)

func _do_kick_slam(target, damage_mult: float) -> void:
	uppercut_collision = false
	uppercut_blocker   = null
	var horiz_dir  = Vector2(sign(target.global_position.x - ball.global_position.x), 0.0)
	var arc_dir    = Vector2(horiz_dir.x * 0.75, 0.66).normalized()
	var flip_right = horiz_dir.x > 0
	var slam_frames: int = 0

	_show_slam_visual(false, flip_right)
	if enable_move_sfx:
		SoundQueue.play(SFX_SLAM)

	uppercut_sprite.visible = true
	_update_uppercut_sprite(horiz_dir, false)
	_start_uppercut_detection_delayed()
	_enable_slam_contact(damage_mult, horiz_dir, false)
	_slam_active    = true
	_slam_hit_dealt = false

	var carrying: bool = false

	for _frame in range(ARC_FRAMES):
		slam_frames += 1
		if not is_instance_valid(target):
			await _end_slam()
			return
		if uppercut_collision:
			if not _is_enemy_ball(uppercut_blocker):
				uppercut_collision = false
				uppercut_blocker   = null
		_update_uppercut_sprite(horiz_dir, false)
		if not carrying:
			var diff         = target.global_position - ball.global_position
			var correct_side = diff.x * horiz_dir.x >= 0
			var near_ball    = ball.global_position.distance_to(target.global_position) <= NEAR_BALL_RANGE
			if (abs(diff.x) <= UPPERCUT_HIT_RANGE and abs(diff.y) <= UPPERCUT_VERT_HIT_RANGE and correct_side) or near_ball:
				carrying = true
		if carrying and not _slam_hit_dealt and slam_frames >= MIN_SLAM_FRAMES:
			_slam_hit_dealt = true
			_deal_kick_slam(target, horiz_dir, damage_mult)
			await _end_slam()
			return
		if carrying and is_instance_valid(target):
			target.set_velocity(arc_dir * LAUNCH_SPEED)
		ball.set_velocity(arc_dir * LAUNCH_SPEED)
		await get_tree().process_frame

	for _frame in range(STRAIGHT_FRAMES):
		slam_frames += 1
		if not is_instance_valid(target):
			await _end_slam()
			return
		if uppercut_collision:
			if not _is_enemy_ball(uppercut_blocker):
				uppercut_collision = false
				uppercut_blocker   = null
		_update_uppercut_sprite(horiz_dir, false)
		if not carrying:
			var diff         = target.global_position - ball.global_position
			var correct_side = diff.x * horiz_dir.x >= 0
			var near_ball    = ball.global_position.distance_to(target.global_position) <= NEAR_BALL_RANGE
			if (abs(diff.x) <= UPPERCUT_HIT_RANGE and abs(diff.y) <= UPPERCUT_VERT_HIT_RANGE and correct_side) or near_ball:
				carrying = true
		if carrying and not _slam_hit_dealt and slam_frames >= MIN_SLAM_FRAMES:
			_slam_hit_dealt = true
			_deal_kick_slam(target, horiz_dir, damage_mult)
			await _end_slam()
			return
		if carrying and is_instance_valid(target):
			target.set_velocity(Vector2(0.0, 1.0) * LAUNCH_SPEED)
		ball.set_velocity(Vector2(0.0, 1.0) * LAUNCH_SPEED)
		await get_tree().process_frame

	if not _slam_hit_dealt and is_instance_valid(target):
		var to_target    = target.global_position - ball.global_position
		var in_front     = to_target.normalized().dot(arc_dir) > SLAM_FALLBACK_DOT
		var correct_side = (target.global_position.x - ball.global_position.x) * horiz_dir.x >= 0
		if to_target.length() <= SLAM_FALLBACK_RANGE and in_front and correct_side:
			_slam_hit_dealt = true
			_deal_kick_slam(target, horiz_dir, damage_mult)
			await _end_slam()
			return

	await _end_slam()

func _deal_kick_slam(target, horiz_dir: Vector2, damage_mult: float) -> void:
	EventManager.hit.emit({
		"DAMAGE":          (uppercut_slam_damage * 0.5) * damage_mult,
		"ATTACKER":        ball,
		"VICTIM":          target,
		"KNOCKBACK":       0.0,
		"DIRECTION":       Vector2(horiz_dir.x * 0.2, 1.0).normalized(),
		"SELF_KNOCKBACK":  0,
		"CRIT_CHANCE":     1.0,
		"CRIT_MULTIPLIER": CRIT_MULT,
		"TYPE":            ["PHYSICAL"],
		"SFX":             "",
		"ID":              "ORYXSLAM",
		"MISC":            {}
	})
	Global.quake_trigger.emit(0.5)
	if enable_hit_reaction_sfx:
		SoundQueue.play(SFX_HIT_REACTION)

func _flame_ball(damage_mult: float) -> void:
	var target = _get_nearest_enemy()
	if not is_instance_valid(target):
		return
	var dir = ball.global_position.direction_to(target.global_position)
	ball.set_velocity(Vector2.ZERO)
	_show_flame_visual()
	hand_sign_sprite.visible         = true
	hand_sign_sprite.global_position = ball.global_position + dir * HANDSIGN_OFFSET
	hand_sign_sprite.global_rotation = dir.angle() + HANDSIGN_ROT_OFFSET
	if enable_move_sfx:
		SoundQueue.play(SFX_FLAME)
	var flame = spawn_thing(flame_res)
	if flame == null:
		return
	flame.global_position = ball.global_position + dir * 40.0
	flame.set_team(ball.team)
	flame.set_velocity(dir * FAST_FLAME_SPEED)
	flame.rotation = dir.angle() + FIREBALL_ROT_OFFSET
	var flame_sprite = flame.get_node_or_null("Sprite2D")
	if flame_sprite:
		flame_sprite.scale = Vector2(2.0, 2.0)
	var flame_script = flame.behaviour_script
	if flame_script and flame_script.has_method("set_damage"):
		flame_script.set_damage(flame_ball_damage * damage_mult)
		print("Flame Ball!")
	await delay(0.3)
	hand_sign_sprite.visible = false

func _do_ult() -> void:
	if move_history.is_empty():
		return
	is_in_ult        = true
	ult_icon.visible = true
	if enable_move_sfx:
		SoundQueue.play(SFX_ULT)
	_show_move_sprite()
	print("=== ORYX ULT! ", move_history.map(func(m): return MOVE_NAMES[m]), " ===")
	for i in range(move_history.size()):
		if not is_instance_valid(ball):
			break
		var move = move_history[i]
		print("Ult move ", i + 1, "/", move_history.size(), ": ", MOVE_NAMES[move])
		_reset_collision_flags()
		_stop_dash_detection()
		_stop_uppercut_detection()
		is_performing_move = true
		sc.set_base_stat("HitProcessor.immune", true)
		match move:
			Move.DASH_KICK:     await _dash_kick(ULT_DAMAGE_BOOST)
			Move.UPPER_OR_SLAM: await _upper_or_slam(ULT_DAMAGE_BOOST)
			Move.FLAME_BALL:    await _flame_ball(ULT_DAMAGE_BOOST)
		sc.set_base_stat("HitProcessor.immune", false)
		is_performing_move = false
		_hide_move_icon_at_index(i)
		_show_move_sprite()
		if i < move_history.size() - 1:
			await delay(0.25)
	await delay(0.0)
	ult_icon.visible = false
	_show_normal_sprite()
	_restore_movement()
	move_history.clear()
	_hide_move_history_display()
	is_in_ult = false
	print("=== Oryx Combo Complete ===")

func hit_process(data):
	var attacker = data["ATTACKER"]
	var victim   = data["VICTIM"]
	if attacker == ball and is_instance_valid(victim) and victim != ball:
		last_hit_path = victim.scene_file_path
		if not _slam_active:
			_show_punch()
		if _slam_active and not _slam_hit_dealt:
			_slam_hit_dealt = true
			_disable_slam_contact()
			if _slam_is_upper:
				_deal_uppercut_slam(victim, _slam_horiz_dir, _slam_damage_mult)
			else:
				_deal_kick_slam(victim, _slam_horiz_dir, _slam_damage_mult)

func _physics_process(delta):
	if HitstopManager.hitstopped:
		return
	if not is_in_ult:
		meter_manager.gain_meter(AUTOGAIN_RATE * delta)
	if meter_manager.meter >= 100 and not is_in_ult and not is_performing_move:
		meter_manager.clear_meter()
		_do_ult()
		return
	if is_performing_move or is_in_ult:
		return
	move_timer += delta
	if next_move_time > 0:
		movebar.value = (move_timer / next_move_time) * 100.0
	if move_timer >= next_move_time:
		move_timer     = 0.0
		next_move_time = randf_range(MOVE_MIN, MOVE_MAX)
		_do_random_move()
