class_name PlayerController
extends CharacterBody3D
## 3D articulated football player supporting both human control and AI/Goalkeeper behavior.

signal action_event(event_type: String, team_id: int)

var team_id: int = 0 # 0 = home (+X attack), 1 = away (-X attack)
var slot_index: int = 0
var player_data: Dictionary = {}
var is_goalkeeper: bool = false
var is_human: bool = false
var home_position: Vector3 = Vector3.ZERO
var difficulty_scale: float = 1.0

var ball: BallController
var match_controller: Node

# Visual rig
var body_pivot: Node3D
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D
var left_arm: MeshInstance3D
var right_arm: MeshInstance3D
var selection_ring: MeshInstance3D
var name_label: Label3D

# Gameplay state
var stamina: float = 100.0
var shot_charge: float = 0.0
var is_charging_shot: bool = false
var tackle_timer: float = 0.0
var stun_timer: float = 0.0
var ai_decision_timer: float = 0.0
var run_phase: float = 0.0
var facing_dir: Vector3 = Vector3.RIGHT

func setup(p_team_id: int, p_slot: int, p_data: Dictionary, kit_primary: Color, kit_secondary: Color, shorts_color: Color, p_home: Vector3, p_ball: BallController, p_mc: Node, diff_level: int) -> void:
	team_id = p_team_id
	slot_index = p_slot
	player_data = p_data
	is_goalkeeper = (str(p_data.get("pos", "")) == "GK")
	home_position = p_home
	ball = p_ball
	match_controller = p_mc
	difficulty_scale = [0.78, 0.96, 1.12][clamp(diff_level, 0, 2)]
	facing_dir = Vector3.RIGHT if team_id == 0 else Vector3.LEFT
	_build_visual_rig(kit_primary, kit_secondary, shorts_color)
	global_position = p_home

func _build_visual_rig(kit_primary: Color, kit_secondary: Color, shorts_color: Color) -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.75
	col.shape = cap
	col.position = Vector3(0, 0.9, 0)
	add_child(col)

	body_pivot = Node3D.new()
	add_child(body_pivot)

	var skin_col: Color = player_data.get("skin", Color(0.84, 0.66, 0.50))
	var hair_col: Color = player_data.get("hair", Color(0.08, 0.08, 0.08))
	var shirt_col := Color(0.95, 0.65, 0.08) if (is_goalkeeper and team_id == 0) else (Color(0.22, 0.72, 0.92) if is_goalkeeper else kit_primary)

	var skin_mat := _mat(skin_col, 0.7)
	var hair_mat := _mat(hair_col, 0.85)
	var shirt_mat := _mat(shirt_col, 0.62)
	var accent_mat := _mat(kit_secondary, 0.42)
	var shorts_mat := _mat(shorts_color, 0.7)
	var boot_mat := _mat(Color(0.08, 0.08, 0.09), 0.35)

	# Torso
	var torso := _box(Vector3(0.46, 0.62, 0.28), Vector3(0, 1.15, 0), shirt_mat)
	body_pivot.add_child(torso)
	# Chest stripe
	var stripe := _box(Vector3(0.48, 0.14, 0.30), Vector3(0, 1.24, 0), accent_mat)
	body_pivot.add_child(stripe)
	# Shorts
	body_pivot.add_child(_box(Vector3(0.44, 0.28, 0.27), Vector3(0, 0.74, 0), shorts_mat))

	# Head & face
	var head := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.19
	hs.height = 0.38
	head.mesh = hs
	head.position = Vector3(0, 1.66, 0)
	head.material_override = skin_mat
	body_pivot.add_child(head)

	# Hair cap
	var hair := MeshInstance3D.new()
	var hhs := SphereMesh.new()
	hhs.radius = 0.198
	hhs.height = 0.22
	hair.mesh = hhs
	hair.position = Vector3(0, 1.73, -0.02)
	hair.material_override = hair_mat
	body_pivot.add_child(hair)

	# Eyes facing +Z inside pivot (pivot rotates toward facing_dir)
	var eye_mat := _mat(Color(0.05, 0.05, 0.05), 0.2)
	for ex in [-0.07, 0.07]:
		var eye := MeshInstance3D.new()
		var es := SphereMesh.new()
		es.radius = 0.025
		es.height = 0.05
		eye.mesh = es
		eye.position = Vector3(ex, 1.66, 0.17)
		eye.material_override = eye_mat
		body_pivot.add_child(eye)

	# Legs + boots
	left_leg = _box(Vector3(0.15, 0.56, 0.16), Vector3(-0.12, 0.35, 0), skin_mat)
	right_leg = _box(Vector3(0.15, 0.56, 0.16), Vector3(0.12, 0.35, 0), skin_mat)
	left_leg.add_child(_box(Vector3(0.16, 0.12, 0.24), Vector3(0, -0.25, 0.05), boot_mat))
	right_leg.add_child(_box(Vector3(0.16, 0.12, 0.24), Vector3(0, -0.25, 0.05), boot_mat))
	body_pivot.add_child(left_leg)
	body_pivot.add_child(right_leg)

	# Arms
	left_arm = _box(Vector3(0.12, 0.48, 0.12), Vector3(-0.31, 1.16, 0), shirt_mat)
	right_arm = _box(Vector3(0.12, 0.48, 0.12), Vector3(0.31, 1.16, 0), shirt_mat)
	body_pivot.add_child(left_arm)
	body_pivot.add_child(right_arm)

	# Jersey number on back
	var num_lbl := Label3D.new()
	num_lbl.text = str(player_data.get("number", slot_index + 1))
	num_lbl.font_size = 42
	num_lbl.modulate = kit_secondary
	num_lbl.position = Vector3(0, 1.20, -0.17)
	num_lbl.rotation_degrees = Vector3(0, 180, 0)
	num_lbl.pixel_size = 0.0055
	body_pivot.add_child(num_lbl)

	# Selection indicator ring (gold under active human player)
	selection_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.62
	torus.outer_radius = 0.78
	selection_ring.mesh = torus
	selection_ring.position = Vector3(0, 0.06, 0)
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.95, 0.80, 0.22)
	rmat.emission_enabled = true
	rmat.emission = Color(0.95, 0.80, 0.22)
	rmat.emission_energy_multiplier = 1.6
	selection_ring.material_override = rmat
	selection_ring.visible = false
	add_child(selection_ring)

	# Small floating name tag for active player
	name_label = Label3D.new()
	name_label.text = str(player_data.get("name", ""))
	name_label.font_size = 34
	name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_label.modulate = Color(0.98, 0.86, 0.36)
	name_label.position = Vector3(0, 2.25, 0)
	name_label.pixel_size = 0.0065
	name_label.visible = false
	add_child(name_label)

func set_active_human(active: bool) -> void:
	is_human = active
	if selection_ring:
		selection_ring.visible = active
	if name_label:
		name_label.visible = active

func _mat(col: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	return m

func _box(sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.position = pos
	mi.material_override = mat
	return mi

func _get_max_speed() -> float:
	var pac := float(player_data.get("pac", 80))
	var base := lerpf(7.4, 10.6, (pac - 55.0) / 44.0)
	if team_id == 1:
		base *= difficulty_scale
	return base

func _has_ball() -> bool:
	if ball == null:
		return false
	if ball.owner_player == self:
		return true
	var d := Vector2(global_position.x - ball.global_position.x, global_position.z - ball.global_position.z).length()
	return d < 1.32 and ball.global_position.y < 1.35 and ball.kick_cooldown <= 0.0 and ball.owner_player == null

func _physics_process(delta: float) -> void:
	if match_controller == null or not match_controller.is_playing():
		velocity = Vector3.ZERO
		return

	if stun_timer > 0.0:
		stun_timer -= delta
		velocity = velocity.move_toward(Vector3.ZERO, delta * 18.0)
		move_and_slide()
		return

	if tackle_timer > 0.0:
		tackle_timer -= delta
		move_and_slide()
		_check_ball_claim()
		return

	if is_human and not is_goalkeeper:
		_process_human(delta)
	elif is_goalkeeper:
		_process_goalkeeper(delta)
	else:
		_process_ai(delta)

	# Keep inside pitch perimeter
	global_position.x = clamp(global_position.x, -51.5, 51.5)
	global_position.z = clamp(global_position.z, -33.2, 33.2)
	global_position.y = 0.0

	_check_ball_claim()
	_dribble_ball(delta)
	_animate_body(delta)

func _process_human(delta: float) -> void:
	var inp := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var move_dir := Vector3(inp.x, 0.0, inp.y)
	var sprinting := Input.is_action_pressed("sprint") and stamina > 4.0 and move_dir.length() > 0.1
	var spd := _get_max_speed() * (1.28 if sprinting else 0.92)
	if ball.owner_player == self:
		spd *= 0.94

	if move_dir.length() > 0.05:
		move_dir = move_dir.normalized()
		facing_dir = facing_dir.lerp(move_dir, clamp(delta * 12.0, 0.0, 1.0)).normalized()
		velocity.x = move_dir.x * spd
		velocity.z = move_dir.z * spd
		if sprinting:
			stamina = max(0.0, stamina - delta * 16.0)
		else:
			stamina = min(100.0, stamina + delta * 9.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, delta * 24.0)
		velocity.z = move_toward(velocity.z, 0.0, delta * 24.0)
		stamina = min(100.0, stamina + delta * 14.0)

	move_and_slide()

	if ball.owner_player == self:
		if Input.is_action_just_pressed("pass_ball"):
			_perform_pass(false)
		if Input.is_action_just_pressed("through_ball"):
			_perform_pass(true)
		if Input.is_action_pressed("shoot"):
			is_charging_shot = true
			shot_charge = min(1.0, shot_charge + delta * 1.45)
		elif is_charging_shot:
			_perform_shot(shot_charge)
			is_charging_shot = false
			shot_charge = 0.0
	else:
		is_charging_shot = false
		shot_charge = 0.0
		if Input.is_action_just_pressed("tackle"):
			_perform_tackle()

func _process_goalkeeper(delta: float) -> void:
	var goal_x := -50.2 if team_id == 0 else 50.2
	var target_z: float = clamp(ball.global_position.z, -4.4, 4.4)
	var target := Vector3(goal_x, 0.0, target_z)
	var to_ball := ball.global_position - global_position
	var bdist := Vector2(to_ball.x, to_ball.z).length()

	# If GK has ball, punt forward to safety
	if ball.owner_player == self:
		var fwd := Vector3.RIGHT if team_id == 0 else Vector3.LEFT
		var dir := (fwd + Vector3(0, 0, randf_range(-0.35, 0.35))).normalized()
		ball.kick(dir, 24.0, 7.5, team_id, self)
		action_event.emit("pass", team_id)
		return

	# Dive/rush if ball is close inside the 6-yard area
	if bdist < 6.5 and abs(ball.global_position.x - goal_x) < 9.0:
		target = Vector3(ball.global_position.x, 0.0, clamp(ball.global_position.z, -6.5, 6.5))

	var move_vec := target - global_position
	move_vec.y = 0.0
	var spd := _get_max_speed() * (1.10 if bdist < 7.0 else 0.85)
	if move_vec.length() > 0.25:
		var d := move_vec.normalized()
		velocity = d * spd
		facing_dir = (Vector3.RIGHT if team_id == 0 else Vector3.LEFT)
	else:
		velocity = Vector3.ZERO
	move_and_slide()

	# Deflect fast shots near goalkeeper
	if bdist < 1.55 and ball.global_position.y < 2.3 and ball.kick_cooldown < 0.14:
		var deflect_dir := Vector3(1.0 if team_id == 0 else -1.0, 0.0, randf_range(-0.6, 0.6)).normalized()
		if ball.linear_velocity.length() > 14.0:
			ball.kick(deflect_dir, 14.0, 3.0, team_id, self)
			action_event.emit("tackle", team_id)

func _process_ai(delta: float) -> void:
	ai_decision_timer -= delta
	var attack_dir := 1.0 if team_id == 0 else -1.0
	var enemy_goal := Vector3(52.0 * attack_dir, 0.0, 0.0)
	var bpos := ball.global_position
	var dist_ball := Vector2(global_position.x - bpos.x, global_position.z - bpos.z).length()

	if ball.owner_player == self:
		# Advance toward enemy goal
		var to_goal := (enemy_goal - global_position)
		to_goal.y = 0.0
		var gdist := to_goal.length()
		var dir := to_goal.normalized()
		# Shoot when in range
		if gdist < 22.0 and ai_decision_timer <= 0.0:
			ai_decision_timer = 0.85
			_perform_shot(randf_range(0.55, 0.92))
			return
		# Pass if under close pressure
		if ai_decision_timer <= 0.0 and match_controller.is_under_pressure(self, 4.2):
			ai_decision_timer = 0.65
			_perform_pass(randf() > 0.65)
			return
		facing_dir = facing_dir.lerp(dir, clamp(delta * 8.0, 0.0, 1.0)).normalized()
		velocity = dir * (_get_max_speed() * 0.86)
		move_and_slide()
		return

	# Decide whether this AI is the team's presser
	var is_presser: bool = match_controller.is_closest_ai_to_ball(self)
	var target_pos := home_position
	if is_presser:
		target_pos = Vector3(bpos.x, 0.0, bpos.z)
	else:
		# Tactical shift relative to ball position
		var shift_x := clamp(bpos.x * 0.36, -18.0, 18.0)
		var shift_z := clamp(bpos.z * 0.25, -8.0, 8.0)
		target_pos = home_position + Vector3(shift_x, 0.0, shift_z)
		target_pos.x = clamp(target_pos.x, -46.0, 46.0)
		target_pos.z = clamp(target_pos.z, -30.0, 30.0)

	var mv := target_pos - global_position
	mv.y = 0.0
	if mv.length() > 0.55:
		var d := mv.normalized()
		facing_dir = facing_dir.lerp(d, clamp(delta * 8.0, 0.0, 1.0)).normalized()
		velocity = d * (_get_max_speed() * (0.94 if is_presser else 0.72))
	else:
		velocity = velocity.move_toward(Vector3.ZERO, delta * 18.0)
	move_and_slide()

	# AI tackle attempt
	if is_presser and dist_ball < 1.9 and ball.owner_player != null and ball.owner_player.team_id != team_id and ai_decision_timer <= 0.0:
		ai_decision_timer = 1.2
		_perform_tackle()

func _check_ball_claim() -> void:
	if ball == null or ball.kick_cooldown > 0.0:
		return
	var d := Vector2(global_position.x - ball.global_position.x, global_position.z - ball.global_position.z).length()
	if d < 1.15 and ball.global_position.y < 1.45:
		if ball.owner_player == null:
			ball.owner_player = self
			ball.last_touch_team = team_id
			ball.last_touch_player = self

func _dribble_ball(delta: float) -> void:
	if ball == null or ball.owner_player != self:
		return
	var target := global_position + facing_dir.normalized() * 0.92 + Vector3(0, BallController.BALL_RADIUS, 0)
	ball.global_position = ball.global_position.lerp(target, clamp(delta * 20.0, 0.0, 1.0))
	ball.linear_velocity = velocity
	ball.angular_velocity = Vector3(facing_dir.z, 0, -facing_dir.x) * (velocity.length() * 2.2)

func _perform_pass(through: bool) -> void:
	var mate: PlayerController = match_controller.find_best_pass_target(self, facing_dir)
	var dir := facing_dir
	var power := 16.5 if not through else 20.5
	if mate != null:
		var lead := Vector3.RIGHT * (4.5 if team_id == 0 else -4.5) if through else Vector3.ZERO
		dir = (mate.global_position + lead - global_position)
		dir.y = 0.0
		var dist := dir.length()
		power = clamp(dist * (0.95 if not through else 1.12), 11.0, 26.0)
	var pas_stat := float(player_data.get("pas", 80))
	var spread := lerpf(0.09, 0.015, (pas_stat - 55.0) / 44.0)
	dir = dir.normalized() + Vector3(randf_range(-spread, spread), 0, randf_range(-spread, spread))
	ball.kick(dir, power, 1.4 if through else 0.35, team_id, self)
	action_event.emit("pass", team_id)

func _perform_shot(charge: float) -> void:
	var attack_x := 52.5 if team_id == 0 else -52.5
	var goal_target := Vector3(attack_x, 0.0, randf_range(-2.6, 2.6))
	var dir := (goal_target - global_position)
	dir.y = 0.0
	if dir.dot(facing_dir) > 0.15 or not is_human:
		dir = dir.normalized()
	else:
		dir = facing_dir.normalized()
	var sho_stat := float(player_data.get("sho", 80))
	var power := lerpf(19.0, 32.0, charge) * lerpf(0.88, 1.08, (sho_stat - 55.0) / 44.0)
	var loft := lerpf(1.6, 5.2, charge)
	var curve := randf_range(-0.35, 0.35)
	ball.kick(dir, power, loft, team_id, self, curve)
	action_event.emit("shot", team_id)

func _perform_tackle() -> void:
	tackle_timer = 0.28
	velocity = facing_dir.normalized() * (_get_max_speed() * 1.42)
	action_event.emit("tackle", team_id)
	if ball.owner_player != null and ball.owner_player.team_id != team_id:
		var other: PlayerController = ball.owner_player
		var d := global_position.distance_to(other.global_position)
		if d < 2.25:
			other.stun_timer = 0.65
			ball.owner_player = self
			ball.last_touch_team = team_id
			ball.last_touch_player = self
			AudioManager.play_sfx("kick")

func _animate_body(delta: float) -> void:
	if body_pivot == null:
		return
	var target_yaw := atan2(facing_dir.x, facing_dir.z)
	body_pivot.rotation.y = lerp_angle(body_pivot.rotation.y, target_yaw, clamp(delta * 14.0, 0.0, 1.0))

	var spd := Vector2(velocity.x, velocity.z).length()
	if spd > 0.6:
		run_phase += delta * spd * 1.9
		var swing := sin(run_phase) * 0.62
		left_leg.rotation.x = swing
		right_leg.rotation.x = -swing
		left_arm.rotation.x = -swing * 0.75
		right_arm.rotation.x = swing * 0.75
	else:
		left_leg.rotation.x = lerp(left_leg.rotation.x, 0.0, delta * 10.0)
		right_leg.rotation.x = lerp(right_leg.rotation.x, 0.0, delta * 10.0)
		left_arm.rotation.x = lerp(left_arm.rotation.x, 0.0, delta * 10.0)
		right_arm.rotation.x = lerp(right_arm.rotation.x, 0.0, delta * 10.0)
