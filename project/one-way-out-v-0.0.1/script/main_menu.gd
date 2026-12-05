extends VBoxContainer

@onready var exit_button: Button = $Exit
@onready var difficulty_option: OptionButton = %DifficultyOption
@onready var start_button: Button = $Start
@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Hide the Exit button when playing in a web browser.
func _ready() -> void:
	animation_player.play("RESET")
	if OS.has_feature("web"):
		exit_button.hide()
	if not GameSettings.has_music():
		GameSettings.start_music(GameSettings.title_music_path)
	
		
func _on_start_pressed() -> void:
	# Block repeat presses: each press would start its own transition, and once
	# the first one changes scene the others would hit get_tree() == null.
	if start_button.disabled:
		return
	start_button.disabled = true
	exit_button.disabled = true

	animation_player.play("transition_out")
	await (animation_player.animation_finished)
	animation_player.play("mainbackground_to_cutscene")
	await (animation_player.animation_finished)

	GameManager.RestartGame()

	GameManager.difficulty = difficulty_option.get_selected_id() as GameManager.difficultyLevel

	print("Difficulty set to: ", GameManager.difficulty)

	get_tree().change_scene_to_file("res://playing_room.tscn")


# Uses signals from setting button to change to setting scene.
func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://setting_screen_main.tscn")

# Uses signals from exit button to quit the game.
func _on_exit_pressed() -> void:
	get_tree().quit()
