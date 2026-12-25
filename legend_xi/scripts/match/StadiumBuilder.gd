class_name StadiumBuilder
extends Node3D
## Procedural 3D stadium builder: pitch with markings, goals & nets, stands, animated crowd blocks,
## floodlights, advertising boards, and time-of-day cinematic lighting.

const PITCH_LENGTH := 105.0
const PITCH_WIDTH := 68.0
const HALF_LEN := PITCH_LENGTH * 0.5
const HALF_WID := PITCH_WIDTH * 0.5
const GOAL_WIDTH := 7.32
const GOAL_HEIGHT := 2.44
const GOAL_DEPTH := 2.6

var crowd_meshes: Array[MeshInstance3D] = []

func build_stadium(time_of_day: int = 0) -> void:
	_setup_environment(time_of_day)
	_build_pitch()
	_build_goals()
	_build_stands_and_crowd()
	_build_ad_boards()
	_build_floodlights(time_of_day)

func _setup_environment(time_of_day: int) -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	match time_of_day:
		1: # Golden Sunset
			sky_mat.sky_top_color = Color(0.14, 0.16, 0.30)
			sky_mat.sky_horizon_color = Color(0.86, 0.48, 0.24)
			sky_mat.ground_bottom_color = Color(0.08, 0.12, 0.08)
			sky_mat.ground_horizon_color = Color(0.32, 0.24, 0.16)
			env.ambient_light_energy = 0.72
		2: # Clear Day
			sky_mat.sky_top_color = Color(0.20, 0.48, 0.82)
			sky_mat.sky_horizon_color = Color(0.72, 0.84, 0.96)
			sky_mat.ground_bottom_color = Color(0.10, 0.18, 0.10)
			sky_mat.ground_horizon_color = Color(0.45, 0.56, 0.45)
			env.ambient_light_energy = 0.95
		_: # Floodlight Night
			sky_mat.sky_top_color = Color(0.02, 0.04, 0.06)
			sky_mat.sky_horizon_color = Color(0.06, 0.13, 0.12)
			sky_mat.ground_bottom_color = Color(0.02, 0.03, 0.03)
			sky_mat.ground_horizon_color = Color(0.04, 0.08, 0.07)
			env.ambient_light_energy = 0.52
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.45
	env.glow_bloom = 0.12
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.shadow_blur = 1.4
	match time_of_day:
		1:
			sun.light_color = Color(1.0, 0.76, 0.48)
			sun.light_energy = 1.7
			sun.rotation_degrees = Vector3(-22, 35, 0)
		2:
			sun.light_color = Color(1.0, 0.98, 0.92)
			sun.light_energy = 2.0
			sun.rotation_degrees = Vector3(-52, 28, 0)
		_:
			sun.light_color = Color(0.92, 0.96, 1.0)
			sun.light_energy = 1.15
			sun.rotation_degrees = Vector3(-58, 22, 0)
	add_child(sun)

func _build_pitch() -> void:
	# Outer dark-green surround
	var surround_body := StaticBody3D.new()
	var surround_mesh := MeshInstance3D.new()
	var sbox := BoxMesh.new()
	sbox.size = Vector3(PITCH_LENGTH + 26.0, 0.4, PITCH_WIDTH + 22.0)
	surround_mesh.mesh = sbox
	surround_mesh.position = Vector3(0, -0.22, 0)
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.05, 0.16, 0.10)
	smat.roughness = 0.95
	surround_mesh.material_override = smat
	surround_body.add_child(surround_mesh)

	var scol := CollisionShape3D.new()
	var scol_shape := BoxShape3D.new()
	scol_shape.size = Vector3(PITCH_LENGTH + 26.0, 0.4, PITCH_WIDTH + 22.0)
	scol.shape = scol_shape
	scol.position = Vector3(0, -0.20, 0)
	surround_body.add_child(scol)
	add_child(surround_body)

	# Playable turf surface with crisp painted texture
	var turf := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(PITCH_LENGTH + 7.2, PITCH_WIDTH + 5.2)
	turf.mesh = plane
	turf.position = Vector3(0, 0.01, 0)
	var tmat := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/pitch_turf.png"):
		tmat.albedo_texture = load("res://assets/textures/pitch_turf.png")
	else:
		tmat.albedo_color = Color(0.09, 0.44, 0.21)
	tmat.roughness = 0.88
	turf.material_override = tmat
	add_child(turf)

	# 3D raised subtle chalk line trim at touchlines
	_add_line_strip(Vector3(0, 0.02, -HALF_WID), Vector3(PITCH_LENGTH, 0.02, 0.18))
	_add_line_strip(Vector3(0, 0.02, HALF_WID), Vector3(PITCH_LENGTH, 0.02, 0.18))
	_add_line_strip(Vector3(-HALF_LEN, 0.02, 0), Vector3(0.18, 0.02, PITCH_WIDTH))
	_add_line_strip(Vector3(HALF_LEN, 0.02, 0), Vector3(0.18, 0.02, PITCH_WIDTH))

func _add_line_strip(pos: Vector3, sz: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.position = pos
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.95, 0.96, 0.94)
	m.roughness = 0.9
	mi.material_override = m
	add_child(mi)

func _build_goals() -> void:
	for side in [-1.0, 1.0]:
		var gx: float = side * HALF_LEN
		var goal := StaticBody3D.new()
		goal.name = "Goal_%s" % ("Home" if side < 0 else "Away")

		var post_mat := StandardMaterial3D.new()
		post_mat.albedo_color = Color(0.96, 0.96, 0.94)
		post_mat.metallic = 0.35
		post_mat.roughness = 0.25

		# Left & right posts + crossbar
		for pz in [-GOAL_WIDTH * 0.5, GOAL_WIDTH * 0.5]:
			_add_goal_bar(goal, Vector3(gx, GOAL_HEIGHT * 0.5, pz), Vector3(0.16, GOAL_HEIGHT, 0.16), post_mat)
		_add_goal_bar(goal, Vector3(gx, GOAL_HEIGHT, 0), Vector3(0.16, 0.16, GOAL_WIDTH + 0.16), post_mat)

		# Semi-transparent net box
		var net_mat := StandardMaterial3D.new()
		net_mat.albedo_color = Color(0.92, 0.92, 0.90, 0.28)
		net_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		net_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

		var back_x: float = gx + side * GOAL_DEPTH
		_add_net_panel(goal, Vector3(back_x, GOAL_HEIGHT * 0.5, 0), Vector3(0.08, GOAL_HEIGHT, GOAL_WIDTH), net_mat, true)
		_add_net_panel(goal, Vector3(gx + side * GOAL_DEPTH * 0.5, GOAL_HEIGHT, 0), Vector3(GOAL_DEPTH, 0.08, GOAL_WIDTH), net_mat, true)
		for pz in [-GOAL_WIDTH * 0.5, GOAL_WIDTH * 0.5]:
			_add_net_panel(goal, Vector3(gx + side * GOAL_DEPTH * 0.5, GOAL_HEIGHT * 0.5, pz), Vector3(GOAL_DEPTH, GOAL_HEIGHT, 0.08), net_mat, true)
		add_child(goal)

func _add_goal_bar(parent: StaticBody3D, pos: Vector3, sz: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)

	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = sz
	cs.shape = shape
	cs.position = pos
	parent.add_child(cs)

func _add_net_panel(parent: StaticBody3D, pos: Vector3, sz: Vector3, mat: Material, collide: bool) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	if collide:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = sz
		cs.shape = shape
		cs.position = pos
		parent.add_child(cs)

func _build_stands_and_crowd() -> void:
	var stand_mat := StandardMaterial3D.new()
	stand_mat.albedo_color = Color(0.08, 0.11, 0.10)
	stand_mat.roughness = 0.85

	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = Color(0.83, 0.69, 0.22)
	trim_mat.metallic = 0.65
	trim_mat.roughness = 0.30

	var crowd_colors := [
		Color(0.08, 0.38, 0.24), Color(0.84, 0.70, 0.22),
		Color(0.86, 0.86, 0.84), Color(0.14, 0.18, 0.20),
		Color(0.58, 0.14, 0.16)
	]

	# North & South stands
	for side in [-1.0, 1.0]:
		var z_base: float = side * (HALF_WID + 11.5)
		for tier in range(5):
			var step := MeshInstance3D.new()
			var b := BoxMesh.new()
			b.size = Vector3(PITCH_LENGTH + 18.0, 1.6, 2.8)
			step.mesh = b
			step.position = Vector3(0, 0.8 + tier * 1.5, z_base + side * tier * 2.6)
			step.material_override = stand_mat
			add_child(step)
			# Crowd clusters on tiers
			var cm := MeshInstance3D.new()
			var cb := BoxMesh.new()
			cb.size = Vector3(PITCH_LENGTH + 12.0, 0.9, 1.5)
			cm.mesh = cb
			cm.position = Vector3(0, 2.0 + tier * 1.5, z_base + side * tier * 2.6)
			var cmat := StandardMaterial3D.new()
			cmat.albedo_color = crowd_colors[(tier + (0 if side < 0 else 2)) % crowd_colors.size()]
			cmat.roughness = 0.95
			cm.material_override = cmat
			add_child(cm)
			crowd_meshes.append(cm)
		# Stadium roof canopy with gold trim
		var roof := MeshInstance3D.new()
		var rb := BoxMesh.new()
		rb.size = Vector3(PITCH_LENGTH + 22.0, 0.6, 15.0)
		roof.mesh = rb
		roof.position = Vector3(0, 12.5, z_base + side * 6.0)
		roof.material_override = stand_mat
		add_child(roof)

		var trim := MeshInstance3D.new()
		var tb := BoxMesh.new()
		tb.size = Vector3(PITCH_LENGTH + 22.0, 0.32, 0.45)
		trim.mesh = tb
		trim.position = Vector3(0, 12.2, z_base - side * 1.4)
		trim.material_override = trim_mat
		add_child(trim)

	# East & West stands behind goals
	for side in [-1.0, 1.0]:
		var x_base: float = side * (HALF_LEN + 12.5)
		for tier in range(4):
			var step := MeshInstance3D.new()
			var b := BoxMesh.new()
			b.size = Vector3(2.8, 1.5, PITCH_WIDTH + 10.0)
			step.mesh = b
			step.position = Vector3(x_base + side * tier * 2.5, 0.75 + tier * 1.4, 0)
			step.material_override = stand_mat
			add_child(step)
			var cm := MeshInstance3D.new()
			var cb := BoxMesh.new()
			cb.size = Vector3(1.5, 0.85, PITCH_WIDTH + 6.0)
			cm.mesh = cb
			cm.position = Vector3(x_base + side * tier * 2.5, 1.9 + tier * 1.4, 0)
			var cmat := StandardMaterial3D.new()
			cmat.albedo_color = crowd_colors[(tier + 1) % crowd_colors.size()]
			cm.material_override = cmat
			add_child(cm)
			crowd_meshes.append(cm)

func _build_ad_boards() -> void:
	var board_mat := StandardMaterial3D.new()
	board_mat.albedo_color = Color(0.04, 0.20, 0.14)
	board_mat.emission_enabled = true
	board_mat.emission = Color(0.83, 0.69, 0.22)
	board_mat.emission_energy_multiplier = 0.28
	for side in [-1.0, 1.0]:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(PITCH_LENGTH + 4.0, 1.1, 0.35)
		b.mesh = bm
		b.position = Vector3(0, 0.55, side * (HALF_WID + 4.8))
		b.material_override = board_mat
		add_child(b)

func _build_floodlights(time_of_day: int) -> void:
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.20, 0.22, 0.24)
	pole_mat.metallic = 0.8

	var bulb_mat := StandardMaterial3D.new()
	bulb_mat.albedo_color = Color(1.0, 0.98, 0.88)
	bulb_mat.emission_enabled = true
	bulb_mat.emission = Color(1.0, 0.94, 0.72)
	bulb_mat.emission_energy_multiplier = 3.5 if time_of_day == 0 else 0.8

	var corners := [
		Vector3(-HALF_LEN - 14.0, 0, -HALF_WID - 14.0),
		Vector3(HALF_LEN + 14.0, 0, -HALF_WID - 14.0),
		Vector3(-HALF_LEN - 14.0, 0, HALF_WID + 14.0),
		Vector3(HALF_LEN + 14.0, 0, HALF_WID + 14.0)
	]
	for c in corners:
		var pole := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.45
		cyl.bottom_radius = 0.65
		cyl.height = 24.0
		pole.mesh = cyl
		pole.position = c + Vector3(0, 12.0, 0)
		pole.material_override = pole_mat
		add_child(pole)

		var head := MeshInstance3D.new()
		var hb := BoxMesh.new()
		hb.size = Vector3(4.5, 2.2, 1.0)
		head.mesh = hb
		head.position = c + Vector3(0, 24.2, 0)
		head.look_at_from_position(head.position, Vector3.ZERO, Vector3.UP)
		head.material_override = bulb_mat
		add_child(head)

		if time_of_day == 0:
			var spot := OmniLight3D.new()
			spot.position = c + Vector3(0, 22.0, 0)
			spot.light_color = Color(1.0, 0.96, 0.84)
			spot.light_energy = 4.2
			spot.omni_range = 115.0
			add_child(spot)

func pulse_crowd_celebration(intensity: float) -> void:
	for cm in crowd_meshes:
		var tw := create_tween()
		var base_y := cm.position.y
		tw.tween_property(cm, "position:y", base_y + 0.45 * intensity, 0.16)
		tw.tween_property(cm, "position:y", base_y, 0.16)
		tw.tween_property(cm, "position:y", base_y + 0.35 * intensity, 0.16)
		tw.tween_property(cm, "position:y", base_y, 0.16)
