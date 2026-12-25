class_name CameraRig
extends Node3D
## Multi-camera match system: Broadcast, Tele Wide, Behind Player, Tactical Top, plus Goal Celebration view.

enum Mode { BROADCAST = 0, TELE = 1, BEHIND = 2, TACTICAL = 3 }

var camera: Camera3D
var mode: int = Mode.BROADCAST
var target_ball: Node3D
var target_player: Node3D
var celebration_timer: float = 0.0
var focus_point: Vector3 = Vector3.ZERO

func _ready() -> void:
	camera = Camera3D.new()
	camera.fov = 48.0
	camera.far = 350.0
	add_child(camera)
	camera.current = true
	mode = int(SaveManager.get_setting("camera_mode", 0))

func cycle_mode() -> int:
	mode = (mode + 1) % 4
	SaveManager.set_setting("camera_mode", mode)
	return mode

func get_mode_key() -> String:
	match mode:
		Mode.TELE: return "cam_tele"
		Mode.BEHIND: return "cam_pro"
		Mode.TACTICAL: return "cam_tactical"
		_: return "cam_broadcast"

func trigger_goal_view(point: Vector3) -> void:
	focus_point = point
	celebration_timer = 2.6

func _physics_process(delta: float) -> void:
	if target_ball == null:
		return
	var ball_pos := target_ball.global_position
	var desired_pos := Vector3(0, 22, 34)
	var look_pos := Vector3(clamp(ball_pos.x, -44.0, 44.0), 0.8, clamp(ball_pos.z, -24.0, 24.0))

	if celebration_timer > 0.0:
		celebration_timer -= delta
		var ang := celebration_timer * 1.15
		desired_pos = focus_point + Vector3(cos(ang) * 14.0, 6.5, sin(ang) * 14.0)
		look_pos = focus_point + Vector3(0, 1.0, 0)
	else:
		match mode:
			Mode.TELE:
				desired_pos = Vector3(clamp(ball_pos.x * 0.82, -36.0, 36.0), 28.0, 44.0)
			Mode.BEHIND:
				if target_player != null:
					var ppos := target_player.global_position
					desired_pos = ppos + Vector3(-13.0, 6.8, 0.0)
					look_pos = ball_pos + Vector3(4.0, 0.8, 0.0)
				else:
					desired_pos = ball_pos + Vector3(-16.0, 9.0, 0.0)
			Mode.TACTICAL:
				desired_pos = Vector3(clamp(ball_pos.x * 0.45, -18.0, 18.0), 56.0, 14.0)
				look_pos = Vector3(clamp(ball_pos.x * 0.5, -20.0, 20.0), 0.0, 0.0)
			_: # BROADCAST
				desired_pos = Vector3(clamp(ball_pos.x * 0.72, -30.0, 30.0), 19.5, 31.0 + clamp(ball_pos.z * 0.25, -4.0, 6.0))

	global_position = global_position.lerp(desired_pos, clamp(delta * 5.2, 0.0, 1.0))
	camera.look_at(look_pos, Vector3.UP)
