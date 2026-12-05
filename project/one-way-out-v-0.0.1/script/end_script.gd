extends CanvasLayer

const FADE_IN_DURATION: float = 0.75


func _ready() -> void:
	
	GameSettings.stop_music()
	GameSettings.start_music(GameSettings.game_over_music_path)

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
	


func _on_return_button_pressed() -> void:
	GameSettings.stop_music()
	get_tree().change_scene_to_file("res://title_screen.tscn")