extends Node

var music_player: AudioStreamPlayer
var sfx_players: Array = []
const MAX_SFX_PLAYERS: int = 10

var music_volume: float = 0.8
var sfx_volume: float = 1.0
var master_volume: float = 1.0

var _initialized: bool = false

func _ready() -> void:
	call_deferred("_deferred_init")

func _deferred_init() -> void:
	if _initialized:
		return
	_initialized = true
	
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	add_child(music_player)
	
	for i in range(MAX_SFX_PLAYERS):
		var player = AudioStreamPlayer.new()
		player.bus = "Master"
		add_child(player)
		sfx_players.append(player)

func play_sfx(stream: AudioStream, volume_scale: float = 1.0) -> void:
	if not _initialized:
		return
	var player = get_available_sfx_player()
	if player == null:
		return
	player.stream = stream
	player.volume_db = linear_to_db(sfx_volume * master_volume * volume_scale)
	player.play()

func get_available_sfx_player() -> AudioStreamPlayer:
	for player in sfx_players:
		if not player.playing:
			return player
	return null

func play_music(stream: AudioStream, fade_duration: float = 1.0) -> void:
	if not _initialized or music_player == null:
		return
	if music_player.stream == stream and music_player.playing:
		return
	music_player.stream = stream
	music_player.volume_db = linear_to_db(music_volume * master_volume)
	music_player.play()

func stop_music(fade_duration: float = 1.0) -> void:
	if music_player != null and music_player.playing:
		music_player.stop()

func set_master_volume(value: float) -> void:
	master_volume = clamp(value, 0.0, 1.0)

func set_music_volume(value: float) -> void:
	music_volume = clamp(value, 0.0, 1.0)

func set_sfx_volume(value: float) -> void:
	sfx_volume = clamp(value, 0.0, 1.0)

func play_skill_sound(skill_name: String) -> void:
	pass

func play_footstep() -> void:
	pass

func play_jump() -> void:
	pass

func play_land() -> void:
	pass

func play_button_click() -> void:
	pass

func play_level_complete() -> void:
	pass

func play_game_over() -> void:
	pass
