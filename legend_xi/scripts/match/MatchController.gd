extends Node3D
## Main playable 3D football match controller.
## Orchestrates stadium, teams, physics ball, referee rules, goal detection, clock, cameras, stats & save.

enum State { KICKOFF, PLAYING, GOAL_CELEBRATION, HALFTIME, FULLTIME }

var stadium: StadiumBuilder
var ball: BallController
var camera_rig: CameraRig
var hud: MatchHUD
var touch_controls: TouchControls

var home_team: Dictionary
var away_team: Dictionary
var home_players: Array[PlayerController] = []
var away_players: Array[PlayerController] = []
var active_human_player: PlayerController

var state: int = State.KICKOFF
var state_timer: float = 0.0
var elapsed_real_sec: float = 0.0
var total_match_sec: float = 180.0
var halftime_done: bool = false

var home_score: int = 0
var away_score: int = 0
var stats := {
	"home_shots": 0, "away_shots": 0,
	"home_passes": 0, "away_passes": 0,
	"home_tackles": 0, "away_tackles": 0,
	"home_poss_ticks": 1, "away_poss_ticks": 1
}

func _ready() -> void:
	var cfg := SceneRouter.next_match_config
	home_team = GameData.get_team(str(cfg.get("home_team_id", "cairo_crown")))
	away_team = GameData.get_team(str(cfg.get("away_team_id", "imperial_gold")))
	total_match_sec = float(cfg.get("duration_sec", 180))
	var diff_level := int(cfg.get("difficulty", 1))
	var time_of_day := int(cfg.get("time_of_day", 0))

	stadium = StadiumBuilder.new()
	add_child(stadium)
	stadium.build_stadium(time_of_day)

	ball = BallController.new()
	add_child(ball)
	ball.reset_to(Vector3(0, 0.35, 0))

	camera_rig = CameraRig.new()
	add_child(camera_rig)
	camera_rig.target_ball = ball
	if cfg.has("camera_mode"):
		camera_rig.mode = int(cfg["camera_mode"])

	_spawn_team(home_team, 0, diff_level)
	_spawn_team(away_team, 1, diff_level)
	_select_best_human_player()

	hud = MatchHUD.new()
	add_child(hud)
	hud.build_hud(str(home_team.get("short", "HOM")), str(away_team.get("short", "AWY")), home_team["primary"], away_team["primary"])
	hud.update_camera_name(camera_rig.get_mode_key())
	hud.resume_pressed.connect(_toggle_pause)
	hud.restart_pressed.connect(func(): SceneRouter.start_match(SceneRouter.next_match_config))
	hud.rematch_pressed.connect(func(): SceneRouter.start_match(SceneRouter.next_match_config))
	hud.main_menu_pressed.connect(func(): SceneRouter.go_main_menu())
	hud.switch_camera_pressed.connect(_cycle_camera)

	touch_controls = TouchControls.new()
	add_child(touch_controls)
	touch_controls.pass_pressed.connect(func():
		if active_human_player: active_human_player.trigger_touch_pass()
	)
	touch_controls.through_pressed.connect(func():
		if active_human_player: active_human_player.trigger_touch_through()
	)
	touch_controls.tackle_pressed.connect(func():
		if active_human_player: active_human_player.trigger_touch_tackle()
	)
	touch_controls.switch_pressed.connect(_select_best_human_player)
	for p in home_players:
		p.touch_controls = touch_controls

	AudioManager.start_crowd()
	AudioManager.play_sfx("whistle")
	hud.show_banner(LocalizationManager.tr_key("lbl_kickoff"), 1.5)
	state = State.KICKOFF
	state_timer = 1.2

func _spawn_team(team: Dictionary, t_id: int, diff_level: int) -> void:
	var form_name := str(team.get("formation", "4-3-3"))
	var slots := GameData.get_formation_slots(form_name)
	var players_data: Array = team.get("players", [])
	var list: Array[PlayerController] = home_players if t_id == 0 else away_players

	for i in range(min(11, players_data.size())):
		var s: Dictionary = slots[i] if i < slots.size() else {"x": -0.3, "z": 0.0}
		var fx := float(s["x"]) * 48.0
		var fz := float(s["z"]) * 28.0
		if t_id == 1:
			fx = -fx
			fz = -fz
		var p := PlayerController.new()
		add_child(p)
		p.setup(
			t_id, i, players_data[i],
			team["primary"], team["secondary"], team["shorts"],
			Vector3(fx, 0.0, fz), ball, self, diff_level
		)
		p.action_event.connect(_on_player_action)
		list.append(p)

func _on_player_action(ev_type: String, t_id: int) -> void:
	var prefix := "home_" if t_id == 0 else "away_"
	match ev_type:
		"shot": stats[prefix + "shots"] = int(stats[prefix + "shots"]) + 1
		"pass": stats[prefix + "passes"] = int(stats[prefix + "passes"]) + 1
		"tackle": stats[prefix + "tackles"] = int(stats[prefix + "tackles"]) + 1

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("pause_match"):
		_toggle_pause()
	if Input.is_action_just_pressed("switch_camera"):
		_cycle_camera()
	if Input.is_action_just_pressed("switch_player"):
		_select_best_human_player()

	if get_tree().paused:
		return

	match state:
		State.KICKOFF:
			state_timer -= delta
			if state_timer <= 0.0:
				state = State.PLAYING
		State.PLAYING:
			elapsed_real_sec += delta
			_update_match_clock()
			_check_goals_and_bounds()
			_track_possession()
			_auto_switch_if_needed()
		State.GOAL_CELEBRATION:
			state_timer -= delta
			if state_timer <= 0.0:
				_reset_kickoff()
				AudioManager.play_sfx("whistle")
				state = State.KICKOFF
				state_timer = 1.0
		State.HALFTIME:
			state_timer -= delta
			if state_timer <= 0.0:
				_reset_kickoff()
				AudioManager.play_sfx("whistle")
				state = State.PLAYING
		State.FULLTIME:
			pass

	if active_human_player != null:
		camera_rig.target_player = active_human_player
		hud.update_bars(active_human_player.stamina, active_human_player.shot_charge)
	_push_radar_update()

func _update_match_clock() -> void:
	var half_sec := total_match_sec * 0.5
	if not halftime_done and elapsed_real_sec >= half_sec:
		halftime_done = true
		state = State.HALFTIME
		state_timer = 2.4
		AudioManager.play_sfx("whistle")
		hud.show_banner(LocalizationManager.tr_key("lbl_halftime"), 2.2)
		return
	if elapsed_real_sec >= total_match_sec:
		_finish_match()
		return
	var minute := int(clamp((elapsed_real_sec / total_match_sec) * 90.0, 0.0, 90.0))
	hud.update_score_and_time(home_score, away_score, minute)

func _check_goals_and_bounds() -> void:
	var bp := ball.global_position
	var in_goal_mouth: bool = abs(bp.z) < 3.66 and bp.y < 2.48
	# Goal scored for Home (+X net)
	if bp.x > 52.5 and in_goal_mouth:
		home_score += 1
		_trigger_goal(0, bp)
		return
	# Goal scored for Away (-X net)
	if bp.x < -52.5 and in_goal_mouth:
		away_score += 1
		_trigger_goal(1, bp)
		return
	# Out of play bounds reset
	if abs(bp.x) > 53.6 or abs(bp.z) > 35.0:
		hud.show_banner(LocalizationManager.tr_key("lbl_out"), 1.0)
		AudioManager.play_sfx("whistle")
		ball.reset_to(Vector3(clamp(bp.x, -46.0, 46.0), 0.35, clamp(bp.z, -28.0, 28.0)))

func _trigger_goal(scoring_team: int, pos: Vector3) -> void:
	state = State.GOAL_CELEBRATION
	state_timer = 2.6
	AudioManager.play_sfx("whistle")
	AudioManager.play_sfx("goal_cheer")
	stadium.pulse_crowd_celebration(1.0 if scoring_team == 0 else 0.55)
	camera_rig.trigger_goal_view(pos)
	var team_name := GameData.get_team_display_name(home_team if scoring_team == 0 else away_team)
	hud.show_banner("%s\n%s" % [LocalizationManager.tr_key("lbl_goal"), team_name], 2.3)
	if scoring_team == 0:
		SteamManager.unlock_achievement("ACH_FIRST_GOAL")
	hud.update_score_and_time(home_score, away_score, int(clamp((elapsed_real_sec / total_match_sec) * 90.0, 0.0, 90.0)))

func _reset_kickoff() -> void:
	ball.reset_to(Vector3(0, 0.35, 0))
	for p in home_players:
		p.global_position = p.home_position
		p.velocity = Vector3.ZERO
	for p in away_players:
		p.global_position = p.home_position
		p.velocity = Vector3.ZERO
	_select_best_human_player()

func _finish_match() -> void:
	state = State.FULLTIME
	AudioManager.play_sfx("whistle")
	hud.update_score_and_time(home_score, away_score, 90)
	var won := home_score > away_score
	var drew := home_score == away_score
	var reward := 260 if won else (120 if drew else 60)
	if won:
		SteamManager.unlock_achievement("ACH_FIRST_WIN")
	SaveManager.add_coins(reward)

	var result := {
		"home": home_team["name"],
		"away": away_team["name"],
		"home_score": home_score,
		"away_score": away_score,
		"date": Time.get_date_string_from_system()
	}
	SaveManager.record_match(result)
	_update_tournament_if_needed()

	var total_ticks := float(stats["home_poss_ticks"] + stats["away_poss_ticks"])
	var home_poss := int(round((float(stats["home_poss_ticks"]) / total_ticks) * 100.0))
	var stats_txt := "%s: %d - %d\n%s: %d%% - %d%%\n%s: %d - %d\n%s: %d - %d" % [
		LocalizationManager.tr_key("lbl_shots"), stats["home_shots"], stats["away_shots"],
		LocalizationManager.tr_key("lbl_possession"), home_poss, 100 - home_poss,
		LocalizationManager.tr_key("lbl_passes"), stats["home_passes"], stats["away_passes"],
		LocalizationManager.tr_key("lbl_tackles"), stats["home_tackles"], stats["away_tackles"]
	]
	var outcome_key := "lbl_win" if won else ("lbl_draw" if drew else "lbl_loss")
	hud.show_fulltime(
		LocalizationManager.tr_key(outcome_key),
		"%d - %d" % [home_score, away_score],
		stats_txt,
		"%s: +%d %s" % [LocalizationManager.tr_key("lbl_rewards"), reward, LocalizationManager.tr_key("lbl_coins")]
	)

func _update_tournament_if_needed() -> void:
	var cfg := SceneRouter.next_match_config
	if not bool(cfg.get("tournament_match", false)):
		return
	var idx := int(cfg.get("tournament_fixture_index", -1))
	var tdata: Dictionary = SaveManager.data.get("active_tournament", {})
	if tdata.is_empty() or idx < 0:
		return
	var fixtures: Array = tdata.get("fixtures", [])
	if idx >= fixtures.size():
		return
	fixtures[idx]["played"] = true
	fixtures[idx]["home_score"] = home_score
	fixtures[idx]["away_score"] = away_score
	tdata["fixtures"] = fixtures
	SaveManager.data["active_tournament"] = tdata
	SaveManager.save_game()

func _track_possession() -> void:
	if ball.last_touch_team == 0:
		stats["home_poss_ticks"] = int(stats["home_poss_ticks"]) + 1
	else:
		stats["away_poss_ticks"] = int(stats["away_poss_ticks"]) + 1

func _auto_switch_if_needed() -> void:
	if ball.owner_player != null and ball.owner_player.team_id == 0 and not ball.owner_player.is_goalkeeper:
		if active_human_player != ball.owner_player:
			_set_human_player(ball.owner_player)

func _select_best_human_player() -> void:
	var best: PlayerController = null
	var best_d := 99999.0
	for p in home_players:
		if p.is_goalkeeper:
			continue
		var d := p.global_position.distance_to(ball.global_position)
		if d < best_d:
			best_d = d
			best = p
	if best != null:
		_set_human_player(best)

func _set_human_player(p: PlayerController) -> void:
	if active_human_player != null:
		active_human_player.set_active_human(false)
	active_human_player = p
	active_human_player.set_active_human(true)

func is_playing() -> bool:
	return state == State.PLAYING

func is_closest_ai_to_ball(player: PlayerController) -> bool:
	var list := home_players if player.team_id == 0 else away_players
	var my_d := player.global_position.distance_to(ball.global_position)
	for other in list:
		if other == player or other.is_goalkeeper or other.is_human:
			continue
		if other.global_position.distance_to(ball.global_position) < my_d - 0.35:
			return false
	return true

func is_under_pressure(player: PlayerController, radius: float) -> bool:
	var opps := away_players if player.team_id == 0 else home_players
	for o in opps:
		if o.global_position.distance_to(player.global_position) < radius:
			return true
	return false

func find_best_pass_target(passer: PlayerController, dir: Vector3) -> PlayerController:
	var mates := home_players if passer.team_id == 0 else away_players
	var best: PlayerController = null
	var best_score := -999.0
	var fdir := dir.normalized()
	for m in mates:
		if m == passer or m.is_goalkeeper:
			continue
		var diff := m.global_position - passer.global_position
		diff.y = 0.0
		var dist := diff.length()
		if dist < 2.5 or dist > 38.0:
			continue
		var align := fdir.dot(diff.normalized())
		var sc := align * 12.0 - dist * 0.12
		if sc > best_score:
			best_score = sc
			best = m
	return best

func _cycle_camera() -> void:
	camera_rig.cycle_mode()
	hud.update_camera_name(camera_rig.get_mode_key())

func _toggle_pause() -> void:
	if state == State.FULLTIME:
		return
	var new_paused := not get_tree().paused
	get_tree().paused = new_paused
	hud.set_paused_visible(new_paused)

func _push_radar_update() -> void:
	var arr := []
	for p in home_players:
		arr.append({"x": p.global_position.x, "z": p.global_position.z, "color": home_team["secondary"], "human": p.is_human})
	for p in away_players:
		arr.append({"x": p.global_position.x, "z": p.global_position.z, "color": Color(0.92, 0.30, 0.30), "human": false})
	hud.update_radar(ball.global_position, arr)
