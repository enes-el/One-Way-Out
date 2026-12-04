extends Node

enum difficultyLevel {
	EASY = 1,
	MEDIUM = 2,
	HARD = 4
}

var difficulty: difficultyLevel = difficultyLevel.EASY
var incorrectAnswers: int = 0
var incorrectMax: int = 9
var timeRemaining: int = 300
var requiredExamSheets: int = 4
var hasKey: bool = false
#New variable to track the current room path UPDATE IT TO SRS
var current_room_path: String = ""
var current_objective: String = "basement_obj"

var alertTrackingActive: bool = false


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		# Only pause from gameplay, not from the title/pause/settings screens
		var scene := get_tree().current_scene
		if scene and scene.scene_file_path == "res://playing_room.tscn":
			print("Pause button pressed")
			PauseGame()
	if Input.is_action_just_pressed("fullscreen_f11"):
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			print("Windowed")
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			print("Fullscreen")


func start_alert_tracking() -> void:
	incorrectAnswers = 0

	match difficulty:
		difficultyLevel.EASY:
			incorrectMax = 9

		difficultyLevel.MEDIUM:
			incorrectMax = 6

		difficultyLevel.HARD:
			incorrectMax = 3

	alertTrackingActive = true

	print("Maximum incorrect answers: ", incorrectMax)


func register_incorrect_answer() -> void:
	if not alertTrackingActive:
		return

	incorrectAnswers = mini(
		incorrectAnswers + 1, incorrectMax
	)

	print("Incorrect answers: ", incorrectAnswers, "/", incorrectMax)


func get_alert_frame() -> int:
	var ratio: float = float(incorrectAnswers) / incorrectMax
	return clampi(floori(ratio * 4), 0, 4)


func RestartGame() -> void:
	difficulty = difficultyLevel.EASY
	incorrectAnswers = 0
	incorrectMax = 9
	timeRemaining = 300
	requiredExamSheets = 4
	hasKey = false
	alertTrackingActive = false
	current_room_path = ""
	current_objective = "basement_obj"


func change_difficulty(new_difficulty: int) -> void:
	difficulty = new_difficulty as difficultyLevel


func PauseGame() -> void:
	get_tree().change_scene_to_file("res://pause_screen.tscn")


func ResumeGame() -> void:
	get_tree().paused = false
