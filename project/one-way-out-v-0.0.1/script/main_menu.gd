extends VBoxContainer

@onready var exit_button: Button = $Exit
@onready var difficulty_option: OptionButton = %DifficultyOption

# Hide the Exit button when playing in a web browser.
func _ready() -> void:
	if OS.has_feature("web"):
		exit_button.hide()

# Uses signals from start button to change to basement/tutorial scene.
func _on_start_pressed() -> void:
	GameManager.RestartGame() # clear saved room/objective from any previous run
	get_tree().change_scene_to_file("res://playing_room.tscn")
	GameManager.difficulty = difficulty_option.get_selected_id() as GameManager.difficultyLevel
	print("Difficulty set to: ", GameManager.difficulty) # debug


# Uses signals from setting button to change to setting scene.
func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://setting_screen_main.tscn")

# Uses signals from exit button to quit the game.
func _on_exit_pressed() -> void:
	get_tree().quit()
