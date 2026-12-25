class_name PlayerController
extends CharacterBody3D
## Upgraded 3D football player with sculpted realistic-style 3D face (brow, nose, jaw, ears,
## detailed eyes with iris/pupil, lips, varied hairstyles & beards), athletic kit layers,
## smooth stride/kick animations, smart AI, goalkeeper diving, and Android touch control support.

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
var touch_controls: TouchControls = null

# Visual rig
var body_pivot: Node3D
var head_node: Node3D
var left_leg: Node3D
var right_leg: Node3D
var left_arm: Node3D
var right_arm: Node3D
var selection_ring: MeshInstance3D
var name_label: Label3D

# Gameplay state
var stamina: float = 100.0
var shot_charge: float = 0.0
var is_charging_shot: bool = false
var tackle_timer: float = 0.0
var stun_timer: float = 0.0
var kick_anim_timer: float = 0.0
var dive_tilt: float = 0.0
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
	difficulty_scale = [0.78, 0.96, 1.14][clamp(diff_level, 0, 2)]
	facing_dir = Vector3.RIGHT if team_id == 0 else Vector3.LEFT
	_build_visual_rig(kit_primary, kit_secondary, shorts_color)
	global_position = p_home

func _build_visual_rig(kit_primary: Color, kit_secondary: Color, shorts_color: Color) -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.78
	col.shape = cap
	col.position = Vector3(0, 0.9, 0)
	add_child(col)

	body_pivot = Node3D.new()
	add_child(body_pivot)

	var skin_col: Color = player_data.get("skin", Color(0.84, 0.66, 0.50))
	var hair_col: Color = player_data.get("hair", Color(0.08, 0.08, 0.08))
	var shirt_col := Color(0.96, 0.68, 0.08) if (is_goalkeeper and team_id == 0) else (Color(0.18, 0.72, 0.94) if is_goalkeeper else kit_primary)

	var skin_mat := _skin_mat(skin_col)
	var hair_mat := _mat(hair_col, 0.88, 0.02)
	var shirt_mat := _mat(shirt_col, 0.68, 0.05)
	var accent_mat := _mat(kit_secondary, 0.36, 0.32)
	var shorts_mat := _mat(shorts_color, 0.74, 0.02)
	var sock_mat := _mat(shirt_col.darkened(0.12), 0.78, 0.0)
	var boot_mat := _mat(Color(0.08, 0.08, 0.09), 0.28, 0.42)
	var glove_mat := _mat(Color(0.94, 0.94, 0.92), 0.5, 0.1)

	# Athletic torso (sculpted cylinder/capsule look)
	var torso := _cyl(0.21, 0.25, 0.58, Vector3(0, 1.15, 0), shirt_mat)
	torso.scale = Vector3(1.12, 1.0, 0.74)
	body_pivot.add_child(torso)

	# Broad athletic shoulders
	var shoulders := _sphere(0.22, Vector3(0, 1.40, 0), shirt_mat)
	shoulders.scale = Vector3(1.32, 0.48, 0.72)
	body_pivot.add_child(shoulders)

	# Chest kit band & V-neck collar trim
	var stripe := _box(Vector3(0.46, 0.11, 0.31), Vector3(0, 1.24, 0.01), accent_mat)
	body_pivot.add_child(stripe)
	var collar := _cyl(0.095, 0.11, 0.06, Vector3(0, 1.47, 0.0), accent_mat)
	body_pivot.add_child(collar)

	# Neck
	body_pivot.add_child(_cyl(0.068, 0.078, 0.14, Vector3(0, 1.53, 0.0), skin_mat))

	# Sculpted realistic-style 3D head
	head_node = _build_sculpted_face(skin_mat, hair_mat, skin_col, hair_col)
	head_node.position = Vector3(0, 1.69, 0.0)
	body_pivot.add_child(head_node)

	# Shorts with side trim
	var hips := _cyl(0.21, 0.20, 0.24, Vector3(0, 0.78, 0), shorts_mat)
	hips.scale = Vector3(1.06, 1.0, 0.76)
	body_pivot.add_child(hips)
	body_pivot.add_child(_box(Vector3(0.45, 0.05, 0.28), Vector3(0, 0.69, 0), accent_mat))

	# Articulated Legs (thigh -> knee -> socked calf -> sleek cleat boot)
	left_leg = _build_leg(Vector3(-0.12, 0.68, 0), shorts_mat, skin_mat, sock_mat, accent_mat, boot_mat)
	right_leg = _build_leg(Vector3(0.12, 0.68, 0), shorts_mat, skin_mat, sock_mat, accent_mat, boot_mat)
	body_pivot.add_child(left_leg)
	body_pivot.add_child(right_leg)

	# Articulated Arms (sleeve -> forearm -> hand / GK glove)
	left_arm = _build_arm(Vector3(-0.29, 1.38, 0), shirt_mat, skin_mat, accent_mat, glove_mat if is_goalkeeper else skin_mat)
	right_arm = _build_arm(Vector3(0.29, 1.38, 0), shirt_mat, skin_mat, accent_mat, glove_mat if is_goalkeeper else skin_mat)
	body_pivot.add_child(left_arm)
	body_pivot.add_child(right_arm)

	# Jersey number on back + player surname above
	var num_lbl := Label3D.new()
	num_lbl.text = str(player_data.get("number", slot_index + 1))
	num_lbl.font_size = 44
	num_lbl.modulate = kit_secondary
	num_lbl.position = Vector3(0, 1.22, -0.185)
	num_lbl.rotation_degrees = Vector3(0, 180, 0)
	num_lbl.pixel_size = 0.0052
	body_pivot.add_child(num_lbl)

	# Gold broadcast selection ring
	selection_ring = MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.60
	torus.outer_radius = 0.78
	selection_ring.mesh = torus
	selection_ring.position = Vector3(0, 0.05, 0)
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.98, 0.84, 0.24)
	rmat.emission_enabled = true
	rmat.emission = Color(0.98, 0.84, 0.24)
	rmat.emission_energy_multiplier = 1.9
	selection_ring.material_override = rmat
	selection_ring.visible = false
	add_child(selection_ring)

	name_label = Label3D.new()
	name_label.text = str(player_data.get("name", ""))
	name_label.font_size = 34
	name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_label.modulate = Color(0.98, 0.88, 0.40)
	name_label.position = Vector3(0, 2.30, 0)
	name_label.pixel_size = 0.0062
	name_label.visible = false
	add_child(name_label)

func _build_sculpted_face(skin_mat: Material, hair_mat: Material, skin_col: Color, hair_col: Color) -> Node3D:
	var h := Node3D.new()
	# Cranium (slightly oval like a real human head)
	var cranium := _sphere(0.145, Vector3(0, 0.02, 0), skin_mat)
	cranium.scale = Vector3(0.94, 1.12, 1.02)
	h.add_child(cranium)

	# Jawline / chin taper
	var jaw := _sphere(0.112, Vector3(0, -0.065, 0.032), skin_mat)
	jaw.scale = Vector3(0.92, 0.78, 0.88)
	h.add_child(jaw)

	# Brow ridge
	var brow_ridge := _box(Vector3(0.16, 0.025, 0.045), Vector3(0, 0.055, 0.128), skin_mat)
	h.add_child(brow_ridge)

	# Sculpted nose bridge + tip
	var nose_bridge := _box(Vector3(0.032, 0.068, 0.048), Vector3(0, 0.012, 0.148), skin_mat)
	nose_bridge.rotation_degrees = Vector3(-14, 0, 0)
	h.add_child(nose_bridge)
	var nose_tip := _sphere(0.024, Vector3(0, -0.022, 0.166), skin_mat)
	nose_tip.scale = Vector3(1.15, 0.85, 0.92)
	h.add_child(nose_tip)

	# Cheekbones
	for side in [-1.0, 1.0]:
		var cheek := _sphere(0.048, Vector3(side * 0.072, -0.008, 0.105), skin_mat)
		cheek.scale = Vector3(1.0, 0.75, 0.8)
		h.add_child(cheek)
		# Ears
		var ear := _sphere(0.032, Vector3(side * 0.136, 0.012, -0.008), skin_mat)
		ear.scale = Vector3(0.45, 1.18, 0.75)
		h.add_child(ear)

	# Detailed eyes (sclera + colored iris + pupil)
	var sclera_mat := _mat(Color(0.97, 0.97, 0.96), 0.12, 0.05)
	var iris_col := Color(0.24, 0.16, 0.10) if (slot_index % 3 != 0) else Color(0.18, 0.36, 0.42)
	var iris_mat := _mat(iris_col, 0.08, 0.1)
	var pupil_mat := _mat(Color(0.02, 0.02, 0.02), 0.05, 0.2)
	for side in [-1.0, 1.0]:
		var ex: float = side * 0.052
		var eye_w := _sphere(0.022, Vector3(ex, 0.028, 0.132), sclera_mat)
		eye_w.scale = Vector3(1.15, 0.82, 0.7)
		h.add_child(eye_w)
		var iris := _sphere(0.012, Vector3(ex, 0.028, 0.145), iris_mat)
		h.add_child(iris)
		var pupil := _sphere(0.006, Vector3(ex, 0.028, 0.153), pupil_mat)
		h.add_child(pupil)
		# Eyebrow
		var brow := _box(Vector3(0.048, 0.012, 0.018), Vector3(ex, 0.058, 0.144), hair_mat)
		brow.rotation_degrees = Vector3(0, 0, side * -6.0)
		h.add_child(brow)

	# Lips / mouth
	var lip_mat := _mat(skin_col.darkened(0.22), 0.45, 0.05)
	var mouth := _box(Vector3(0.068, 0.016, 0.022), Vector3(0, -0.066, 0.136), lip_mat)
	h.add_child(mouth)

	# Varied hairstyles per player slot (fade, curly, slick-back, buzz, headband)
	var style := slot_index % 5
	match style:
		0: # Modern textured fade
			var top := _sphere(0.142, Vector3(0, 0.082, -0.014), hair_mat)
			top.scale = Vector3(0.95, 0.65, 1.02)
			h.add_child(top)
			var back := _sphere(0.132, Vector3(0, 0.03, -0.055), hair_mat)
			back.scale = Vector3(0.94, 0.82, 0.72)
			h.add_child(back)
		1: # Curly volume
			for off in [Vector3(0,0.11,0), Vector3(-0.07,0.095,-0.02), Vector3(0.07,0.095,-0.02), Vector3(0,0.08,-0.08), Vector3(-0.06,0.06,-0.07), Vector3(0.06,0.06,-0.07)]:
				h.add_child(_sphere(0.072, off, hair_mat))
		2: # Slick-back with side part
			var top := _sphere(0.146, Vector3(0, 0.078, -0.026), hair_mat)
			top.scale = Vector3(0.96, 0.56, 1.12)
			h.add_child(top)
		3: # Athletic headband + hair
			var top := _sphere(0.144, Vector3(0, 0.075, -0.015), hair_mat)
			top.scale = Vector3(0.96, 0.62, 1.04)
			h.add_child(top)
			var band := _cyl(0.142, 0.142, 0.028, Vector3(0, 0.068, 0.0), _mat(Color(0.86, 0.72, 0.22), 0.5, 0.1))
			h.add_child(band)
		_: # Tight buzz cut
			var buzz := _sphere(0.142, Vector3(0, 0.058, -0.016), hair_mat)
			buzz.scale = Vector3(0.95, 0.78, 0.98)
			h.add_child(buzz)

	# Authentic beard / stubble on half of the players
	if slot_index % 2 == 0:
		var beard_mat := _mat(hair_col.lightened(0.05), 0.95, 0.0)
		var beard := _sphere(0.104, Vector3(0, -0.084, 0.052), beard_mat)
		beard.scale = Vector3(0.96, 0.58, 0.80)
		h.add_child(beard)

	return h

func _build_leg(pivot_pos: Vector3, shorts_mat: Material, skin_mat: Material, sock_mat: Material, accent_mat: Material, boot_mat: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_pos
	pivot.add_child(_cyl(0.088, 0.078, 0.26, Vector3(0, -0.14, 0), shorts_mat))
	pivot.add_child(_cyl(0.068, 0.058, 0.14, Vector3(0, -0.31, 0), skin_mat))
	pivot.add_child(_cyl(0.062, 0.052, 0.24, Vector3(0, -0.49, 0), sock_mat))
	pivot.add_child(_cyl(0.065, 0.065, 0.032, Vector3(0, -0.38, 0), accent_mat))
	# Sleek cleat boot
	pivot.add_child(_box(Vector3(0.115, 0.085, 0.23), Vector3(0, -0.63, 0.055), boot_mat))
	pivot.add_child(_box(Vector3(0.12, 0.024, 0.14), Vector3(0, -0.62, 0.08), accent_mat))
	return pivot

func _build_arm(pivot_pos: Vector3, shirt_mat: Material, skin_mat: Material, accent_mat: Material, hand_mat: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_pos
	pivot.add_child(_cyl(0.064, 0.056, 0.20, Vector3(0, -0.10, 0), shirt_mat))
	pivot.add_child(_cyl(0.058, 0.058, 0.024, Vector3(0, -0.19, 0), accent_mat))
	pivot.add_child(_cyl(0.048, 0.040, 0.24, Vector3(0, -0.31, 0), skin_mat))
	pivot.add_child(_sphere(0.048, Vector3(0, -0.45, 0), hand_mat))
	return pivot

func set_active_human(active: bool) -> void:
	is_human = active
	if selection_ring:
		selection_ring.visible = active
	if name_label:
		name_label.visible = active

func _skin_mat(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.56
	m.metallic = 0.02
	m.rim_enabled = true
	m.rim = 0.28
	m.rim_tint = 0.45
	return m

func _mat(col: Color, rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	return m

func _box(sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.position = pos
	mi.material_override = mat
	return mi

func _sphere(r: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 16
	s.rings = 12
	mi.mesh = s
	mi.position = pos
	mi.material_override = mat
	return mi

func _cyl(top_r: float, bot_r: float, h: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = top_r
	c.bottom_radius = bot_r
	c.height = h
	c.radial_segments = 14
	mi.mesh = c
	mi.position = pos
	mi.material_override = mat
	return mi

func _get_max_speed() -> float:
	var pac := float(player_data.get("pac", 80))
	var base := lerpf(7.6, 10.9, (pac - 55.0) / 44.0)
	if team_id == 1:
		base *= difficulty_scale
	return base

func _physics_process(delta: float) -> void:
	if match_controller == null or not match_controller.is_playing():
		velocity = Vector3.ZERO
		return

	if kick_anim_timer > 0.0:
		kick_anim_timer -= delta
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

	global_position.x = clamp(global_position.x, -51.5, 51.5)
	global_position.z = clamp(global_position.z, -33.2, 33.2)
	global_position.y = 0.0

	_check_ball_claim()
	_dribble_ball(delta)
	_animate_body(delta)

func _process_human(delta: float) -> void:
	var inp := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if touch_controls != null and touch_controls.move_vector.length() > 0.08:
		inp = touch_controls.move_vector
	var move_dir := Vector3(inp.x, 0.0, inp.y)
	var touch_sprint := touch_controls != null and touch_controls.sprint_held
	var sprinting := (Input.is_action_pressed("sprint") or touch_sprint) and stamina > 4.0 and move_dir.length() > 0.1
	var spd := _get_max_speed() * (1.30 if sprinting else 0.94)
	if ball.owner_player == self:
		spd *= 0.94

	if move_dir.length() > 0.05:
		move_dir = move_dir.normalized()
		facing_dir = facing_dir.lerp(move_dir, clamp(delta * 13.0, 0.0, 1.0)).normalized()
		velocity.x = move_dir.x * spd
		velocity.z = move_dir.z * spd
		stamina = max(0.0, stamina - delta * 15.0) if sprinting else min(100.0, stamina + delta * 9.0)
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
		var shoot_hold := Input.is_action_pressed("shoot") or (touch_controls != null and touch_controls.shoot_held)
		if shoot_hold:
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

func trigger_touch_pass() -> void:
	if ball and ball.owner_player == self:
		_perform_pass(false)

func trigger_touch_through() -> void:
	if ball and ball.owner_player == self:
		_perform_pass(true)

func trigger_touch_tackle() -> void:
	if ball and ball.owner_player != self:
		_perform_tackle()

func _process_goalkeeper(delta: float) -> void:
	var goal_x := -50.2 if team_id == 0 else 50.2
	var target_z: float = clamp(ball.global_position.z, -4.4, 4.4)
	var target := Vector3(goal_x, 0.0, target_z)
	var to_ball := ball.global_position - global_position
	var bdist := Vector2(to_ball.x, to_ball.z).length()

	if ball.owner_player == self:
		var fwd := Vector3.RIGHT if team_id == 0 else Vector3.LEFT
		var dir := (fwd + Vector3(0, 0, randf_range(-0.35, 0.35))).normalized()
		ball.kick(dir, 24.5, 7.6, team_id, self)
		kick_anim_timer = 0.3
		action_event.emit("pass", team_id)
		return

	if bdist < 6.8 and abs(ball.global_position.x - goal_x) < 9.2:
		target = Vector3(ball.global_position.x, 0.0, clamp(ball.global_position.z, -6.5, 6.5))

	var move_vec := target - global_position
	move_vec.y = 0.0
	var spd := _get_max_speed() * (1.14 if bdist < 7.2 else 0.86)
	if move_vec.length() > 0.25:
		velocity = move_vec.normalized() * spd
		facing_dir = (Vector3.RIGHT if team_id == 0 else Vector3.LEFT)
		dive_tilt = clamp(velocity.z * 0.045, -0.35, 0.35)
	else:
		velocity = Vector3.ZERO
		dive_tilt = lerp(dive_tilt, 0.0, delta * 8.0)
	move_and_slide()

	if bdist < 1.65 and ball.global_position.y < 2.35 and ball.kick_cooldown < 0.14:
		var deflect_dir := Vector3(1.0 if team_id == 0 else -1.0, 0.0, randf_range(-0.6, 0.6)).normalized()
		if ball.linear_velocity.length() > 14.0:
			ball.kick(deflect_dir, 14.5, 3.2, team_id, self)
			dive_tilt = 0.55 if ball.global_position.z > global_position.z else -0.55
			action_event.emit("tackle", team_id)

func _process_ai(delta: float) -> void:
	ai_decision_timer -= delta
	var attack_dir := 1.0 if team_id == 0 else -1.0
	var enemy_goal := Vector3(52.0 * attack_dir, 0.0, 0.0)
	var bpos := ball.global_position
	var dist_ball := Vector2(global_position.x - bpos.x, global_position.z - bpos.z).length()

	if ball.owner_player == self:
		var to_goal := enemy_goal - global_position
		to_goal.y = 0.0
		var gdist := to_goal.length()
		var dir := to_goal.normalized()
		if gdist < 22.5 and ai_decision_timer <= 0.0:
			ai_decision_timer = 0.85
			_perform_shot(randf_range(0.55, 0.94))
			return
		if ai_decision_timer <= 0.0 and match_controller.is_under_pressure(self, 4.3):
			ai_decision_timer = 0.65
			_perform_pass(randf() > 0.62)
			return
		facing_dir = facing_dir.lerp(dir, clamp(delta * 8.5, 0.0, 1.0)).normalized()
		velocity = dir * (_get_max_speed() * 0.87)
		move_and_slide()
		return

	var is_presser: bool = match_controller.is_closest_ai_to_ball(self)
	var target_pos := home_position
	if is_presser:
		target_pos = Vector3(bpos.x, 0.0, bpos.z)
	else:
		target_pos = home_position + Vector3(clamp(bpos.x * 0.36, -18.0, 18.0), 0.0, clamp(bpos.z * 0.25, -8.0, 8.0))
		target_pos.x = clamp(target_pos.x, -46.0, 46.0)
		target_pos.z = clamp(target_pos.z, -30.0, 30.0)

	var mv := target_pos - global_position
	mv.y = 0.0
	if mv.length() > 0.55:
		var d := mv.normalized()
		facing_dir = facing_dir.lerp(d, clamp(delta * 8.0, 0.0, 1.0)).normalized()
		velocity = d * (_get_max_speed() * (0.95 if is_presser else 0.72))
	else:
		velocity = velocity.move_toward(Vector3.ZERO, delta * 18.0)
	move_and_slide()

	if is_presser and dist_ball < 1.9 and ball.owner_player != null and ball.owner_player.team_id != team_id and ai_decision_timer <= 0.0:
		ai_decision_timer = 1.2
		_perform_tackle()

func _check_ball_claim() -> void:
	if ball == null or ball.kick_cooldown > 0.0:
		return
	var d := Vector2(global_position.x - ball.global_position.x, global_position.z - ball.global_position.z).length()
	if d < 1.15 and ball.global_position.y < 1.45 and ball.owner_player == null:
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
	var power := 16.8 if not through else 21.0
	if mate != null:
		var lead := Vector3.RIGHT * (4.5 if team_id == 0 else -4.5) if through else Vector3.ZERO
		dir = (mate.global_position + lead - global_position)
		dir.y = 0.0
		power = clamp(dir.length() * (0.95 if not through else 1.14), 11.0, 27.0)
	var pas_stat := float(player_data.get("pas", 80))
	var spread := lerpf(0.085, 0.012, (pas_stat - 55.0) / 44.0)
	dir = dir.normalized() + Vector3(randf_range(-spread, spread), 0, randf_range(-spread, spread))
	ball.kick(dir, power, 1.45 if through else 0.35, team_id, self)
	kick_anim_timer = 0.24
	action_event.emit("pass", team_id)

func _perform_shot(charge: float) -> void:
	var attack_x := 52.5 if team_id == 0 else -52.5
	var goal_target := Vector3(attack_x, 0.0, randf_range(-2.6, 2.6))
	var dir := goal_target - global_position
	dir.y = 0.0
	dir = dir.normalized() if (dir.dot(facing_dir) > 0.15 or not is_human) else facing_dir.normalized()
	var sho_stat := float(player_data.get("sho", 80))
	var power := lerpf(19.5, 33.0, charge) * lerpf(0.88, 1.08, (sho_stat - 55.0) / 44.0)
	ball.kick(dir, power, lerpf(1.6, 5.2, charge), team_id, self, randf_range(-0.38, 0.38))
	kick_anim_timer = 0.30
	action_event.emit("shot", team_id)

func _perform_tackle() -> void:
	tackle_timer = 0.28
	velocity = facing_dir.normalized() * (_get_max_speed() * 1.44)
	action_event.emit("tackle", team_id)
	if ball.owner_player != null and ball.owner_player.team_id != team_id:
		var other: PlayerController = ball.owner_player
		if global_position.distance_to(other.global_position) < 2.25:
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
	body_pivot.rotation.x = lerp(body_pivot.rotation.x, clamp(spd * 0.015, 0.0, 0.16), delta * 10.0)
	body_pivot.rotation.z = lerp(body_pivot.rotation.z, dive_tilt, delta * 8.0)

	if kick_anim_timer > 0.0:
		right_leg.rotation.x = -0.95
		left_leg.rotation.x = 0.35
		left_arm.rotation.x = -0.55
		right_arm.rotation.x = 0.45
	elif spd > 0.6:
		run_phase += delta * spd * 1.95
		var swing := sin(run_phase) * 0.66
		left_leg.rotation.x = swing
		right_leg.rotation.x = -swing
		left_arm.rotation.x = -swing * 0.80
		right_arm.rotation.x = swing * 0.80
	else:
		left_leg.rotation.x = lerp(left_leg.rotation.x, 0.0, delta * 10.0)
		right_leg.rotation.x = lerp(right_leg.rotation.x, 0.0, delta * 10.0)
		left_arm.rotation.x = lerp(left_arm.rotation.x, 0.0, delta * 10.0)
		right_arm.rotation.x = lerp(right_arm.rotation.x, 0.0, delta * 10.0)
