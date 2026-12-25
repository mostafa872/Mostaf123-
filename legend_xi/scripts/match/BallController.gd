class_name BallController
extends RigidBody3D
## Realistic 3D football physics: rolling friction, bounce restitution, spin/Magnus effect, and owner tracking.

const BALL_RADIUS := 0.23

var last_touch_team: int = 0
var last_touch_player: Node = null
var owner_player: Node = null
var spin_vector: Vector3 = Vector3.ZERO
var kick_cooldown: float = 0.0

func _ready() -> void:
	mass = 0.45
	gravity_scale = 1.0
	linear_damp = 0.42
	angular_damp = 0.65
	continuous_cd = true
	var pmat := PhysicsMaterial.new()
	pmat.bounce = 0.62
	pmat.friction = 0.68
	physics_material_override = pmat

	var col := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = BALL_RADIUS
	col.shape = sphere
	add_child(col)

	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = BALL_RADIUS
	sm.height = BALL_RADIUS * 2.0
	sm.radial_segments = 24
	sm.rings = 16
	mi.mesh = sm
	var mat := StandardMaterial3D.new()
	if ResourceLoader.exists("res://assets/textures/ball_texture.png"):
		mat.albedo_texture = load("res://assets/textures/ball_texture.png")
	else:
		mat.albedo_color = Color(0.96, 0.96, 0.94)
	mat.roughness = 0.35
	mat.metallic = 0.12
	mi.material_override = mat
	add_child(mi)

func _physics_process(delta: float) -> void:
	if kick_cooldown > 0.0:
		kick_cooldown -= delta
	# Keep ball grounded nicely and add subtle Magnus curve
	if spin_vector.length() > 0.1 and linear_velocity.length() > 3.0:
		var magnus := spin_vector.cross(linear_velocity) * 0.015
		magnus.y = 0.0
		apply_central_force(magnus)
		spin_vector = spin_vector.lerp(Vector3.ZERO, delta * 1.4)
	# Extra turf rolling drag when touching the ground
	if global_position.y <= BALL_RADIUS + 0.08:
		linear_velocity.x *= (1.0 - delta * 0.72)
		linear_velocity.z *= (1.0 - delta * 0.72)
	# Clamp extreme speeds
	if linear_velocity.length() > 38.0:
		linear_velocity = linear_velocity.normalized() * 38.0

func kick(direction: Vector3, power: float, loft: float, team_id: int, kicker: Node, curve: float = 0.0) -> void:
	owner_player = null
	last_touch_team = team_id
	last_touch_player = kicker
	kick_cooldown = 0.22
	var flat := Vector3(direction.x, 0.0, direction.z).normalized()
	if flat.length() < 0.01:
		flat = Vector3.RIGHT
	linear_velocity = flat * power + Vector3(0.0, loft, 0.0)
	angular_velocity = Vector3(flat.z, curve * 4.0, -flat.x) * (power * 0.75)
	spin_vector = Vector3(0.0, curve * 6.0, 0.0)
	AudioManager.play_sfx("kick")

func reset_to(pos: Vector3) -> void:
	owner_player = null
	kick_cooldown = 0.25
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	spin_vector = Vector3.ZERO
	global_position = pos
