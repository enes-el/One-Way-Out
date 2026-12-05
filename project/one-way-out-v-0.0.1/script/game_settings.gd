extends Node

const MUFFLED_HZ := 600.0
const CLEAR_HZ := 20000.0
const PAUSED_DB := -1.0
const NORMAL_DB := 0.0

const game_music_path := "res://audio/ruskerdax_-_puzzling.mp3"
const door_sound_path := "res://audio/door_open_sfx.mp3"
const footstep_sound_path := "res://audio/footstep_sfx.mp3"
const puzzle_correct_sound_path := "res://audio/puzzle_correct_sfx.mp3"
const puzzle_incorrect_sound_path := "res://audio/puzzle_incorrect_sfx.mp3"
const professor_sfx_path := "res://audio/professor_sfx.mp3"
const title_music_path := "res://audio/ruskerdax_-_puzzling.mp3"
const game_over_music_path := "res://audio/game_over_music.mp3"
const win_music_path := "res://audio/win_music.mp3"


@onready var music_bus := AudioServer.get_bus_index("Music")
@onready var lowpass := AudioServer.get_bus_effect(music_bus, 0) as AudioEffectLowPassFilter

# User settings config save file
const SAVE_PATH = "user://settings.cfg"

# Initial variables
var volume: float = 0.5
var fullscreen: bool = false

func _ready() -> void:
	# Keep running while the game is paused, so the music keeps playing
	# and the muffle tween can finish
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	change_volume()
	update_display()


func set_volume(value: float) -> void:
	volume = value
	change_volume()
	save_settings()

func set_display(on: bool) -> void:
	fullscreen = on
	update_display()
	save_settings()

func change_volume() -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.0001)))
	AudioServer.set_bus_mute(bus, volume <= 0.0)

func update_display() -> void:
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "volume", volume)
	cfg.set_value("display", "fullscreen", fullscreen)
	var err := cfg.save(SAVE_PATH)
	if err != OK:
		push_error("Failed to save settings: %s" % error_string(err))

func load_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SAVE_PATH)

	if err == OK:
		volume = cfg.get_value("audio", "volume", 0.5)
		fullscreen = cfg.get_value("display", "fullscreen", false)

var music_player: AudioStreamPlayer

func start_music(path: String) -> void:
	music_player = AudioStreamPlayer.new()
	music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	music_player.stream = load(path) as AudioStream
	music_player.bus = "Music"
	add_child(music_player)
	music_player.play()

func stop_music() -> void:
	if is_instance_valid(music_player):
		music_player.stop()
		music_player.queue_free()
		music_player = null

func has_music() -> bool:
	return is_instance_valid(music_player) and music_player.playing

func set_muffled(on: bool) -> void:
	# The filter starts disabled in the bus layout: switch it on from "clear"
	if not AudioServer.is_bus_effect_enabled(music_bus, 0):
		lowpass.cutoff_hz = CLEAR_HZ
		AudioServer.set_bus_effect_enabled(music_bus, 0, true)
	var tween := create_tween().set_parallel()
	tween.tween_property(lowpass, "cutoff_hz", MUFFLED_HZ if on else CLEAR_HZ, 0.3)
	tween.tween_method(_set_music_db,
		AudioServer.get_bus_volume_db(music_bus),
		PAUSED_DB if on else NORMAL_DB, 0.3)

func _set_music_db(db: float) -> void:
	AudioServer.set_bus_volume_db(music_bus, db)

func play_sound_effect(path: String) -> void:
	var sfx_player := AudioStreamPlayer.new()
	sfx_player.stream = load(path)
	sfx_player.bus = "SFX"
	add_child(sfx_player)
	sfx_player.play()
	print("Playing sound effect: ", path)
