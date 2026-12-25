extends Node
## Manages offline audio playback (crowd ambience, referee whistle, kick, goal cheer, UI click).

var crowd_player: AudioStreamPlayer
var sfx_players: Dictionary = {}

func _ready() -> void:
	crowd_player = AudioStreamPlayer.new()
	add_child(crowd_player)
	var crowd_stream := _load_wav("res://assets/audio/crowd_ambience.wav")
	if crowd_stream:
		if crowd_stream is AudioStreamWAV:
			crowd_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
			crowd_stream.loop_begin = 0
			crowd_stream.loop_end = crowd_stream.data.size() / 2
		crowd_player.stream = crowd_stream
	_register_sfx("whistle", "res://assets/audio/whistle.wav")
	_register_sfx("kick", "res://assets/audio/kick.wav")
	_register_sfx("goal_cheer", "res://assets/audio/goal_cheer.wav")
	_register_sfx("ui_click", "res://assets/audio/ui_click.wav")
	update_volumes()

func _register_sfx(sfx_name: String, path: String) -> void:
	var stream := _load_wav(path)
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	add_child(p)
	sfx_players[sfx_name] = p

func _load_wav(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		return load(path)
	return null

func update_volumes() -> void:
	var master := float(SaveManager.get_setting("master_volume", 0.85))
	var crowd := float(SaveManager.get_setting("crowd_volume", 0.70))
	var sfx := float(SaveManager.get_setting("sfx_volume", 0.85))
	crowd_player.volume_db = linear_to_db(max(0.001, master * crowd * 0.45))
	for p in sfx_players.values():
		p.volume_db = linear_to_db(max(0.001, master * sfx))

func start_crowd() -> void:
	update_volumes()
	if crowd_player.stream and not crowd_player.playing:
		crowd_player.play()

func stop_crowd() -> void:
	if crowd_player.playing:
		crowd_player.stop()

func play_sfx(sfx_name: String) -> void:
	if not sfx_players.has(sfx_name):
		return
	update_volumes()
	var p: AudioStreamPlayer = sfx_players[sfx_name]
	p.pitch_scale = randf_range(0.96, 1.04) if sfx_name == "kick" else 1.0
	p.play()
