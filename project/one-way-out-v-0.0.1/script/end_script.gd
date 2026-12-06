extends CanvasLayer

const FADE_IN_DURATION: float = 0.75


@onready var time_remaining_label: Label = find_child("TimeLabel") as Label
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var skip_button: Button = $AnimationPlayer/SkipButton

func _ready() -> void:
	if skip_button:
		skip_button.visible = true
		animation_player.animation_finished.connect(func(_anim): skip_button.visible = false)

	if GameManager.has_player_won():
		GameSettings.play_sound_effect(GameSettings.win_music_path)
		var total_time: int = GameManager.get_time()

		var minutes: int = floori(total_time / 60.0)
		var seconds: int = total_time % 60

		time_remaining_label.text = str("COMPLETION TIME: ", "%02d:%02d" % [minutes, seconds])

		animation_player.play("win")
	else:
		GameSettings.play_sound_effect(GameSettings.game_over_music_path)
		animation_player.play("lose")

	var fade_rect := ColorRect.new()

	fade_rect.color = Color.BLACK
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	fade_rect.z_index = 100

	add_child(fade_rect)

	fade_rect.set_anchors_and_offsets_preset(
		Control.PRESET_FULL_RECT
	)

	var fade_in = create_tween()

	fade_in.tween_property(
		fade_rect,
		"modulate:a",
		0.0,
		FADE_IN_DURATION
	)

	await fade_in.finished

	fade_rect.queue_free()
	
func _on_skip_button_pressed() -> void:
	if skip_button:
		skip_button.visible = false
	if animation_player.is_playing():
		animation_player.advance(animation_player.current_animation_length)

func _on_return_button_pressed() -> void:
	GameSettings.stop_music()
	get_tree().change_scene_to_file("res://title_screen.tscn")
