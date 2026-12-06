extends VBoxContainer

@onready var exit_button: Button = $Exit
@onready var difficulty_option: OptionButton = %DifficultyOption
@onready var start_button: Button = $Start
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var skip_button: Button = $AnimationPlayer/SkipButton

var skipping := false

func _ready() -> void:
	animation_player.play("RESET")
	if OS.has_feature("web"):
		exit_button.hide()
	if not GameSettings.has_music():
		GameSettings.start_music(GameSettings.title_music_path)
	skip_button.visible = false
		
func _on_start_pressed() -> void:

	if start_button.disabled:
		return
	start_button.disabled = true
	exit_button.disabled = true

	animation_player.play("transition_out")
	skip_button.visible = true
	await (animation_player.animation_finished)
	if not skipping:
		animation_player.play("mainbackground_to_cutscene")
		await (animation_player.animation_finished)

	GameManager.RestartGame()

	GameManager.difficulty = difficulty_option.get_selected_id() as GameManager.difficultyLevel

	print("Difficulty set to: ", GameManager.difficulty)

	get_tree().change_scene_to_file("res://playing_room.tscn")


func _on_skip_button_pressed() -> void:
	skipping = true
	skip_button.visible = false
	if animation_player.is_playing():
		animation_player.advance(animation_player.current_animation_length)


# Uses signals from setting button to change to setting scene.
func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://setting_screen_main.tscn")

# Uses signals from exit button to quit the game.
func _on_exit_pressed() -> void:
	get_tree().quit()
