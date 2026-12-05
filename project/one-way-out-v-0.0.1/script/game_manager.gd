extends Node
signal alert_limit_reached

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
var examSheets: int = 0
var hasKey: bool = false

var alertTrackingActive: bool = false

# Set by playing_room when the game ends; read by the end screens.
var playerWon: bool = false


func _ready() -> void:
	# Keep running while the tree is paused so F11 still works on the pause menu
	process_mode = Node.PROCESS_MODE_ALWAYS


# Pause input is handled by the pause screen (script/pause.gd), which lives
# inside playing_room and runs while the tree is paused.
func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("fullscreen_f11"):
		GameSettings.set_display(not GameSettings.fullscreen)
	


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

	if incorrectAnswers >= incorrectMax:
		return

	incorrectAnswers += 1

	print("Incorrect answers: ", incorrectAnswers, "/", incorrectMax)

	if incorrectAnswers >= incorrectMax:
		print("Maximum alertness reached!")
		alert_limit_reached.emit()


func get_alert_frame() -> int:
	var ratio: float = float(incorrectAnswers) / incorrectMax
	return clampi(floori(ratio * 4), 0, 4)


func RestartGame() -> void:
	difficulty = difficultyLevel.EASY
	incorrectAnswers = 0
	incorrectMax = 9
	timeRemaining = 300
	requiredExamSheets = 4
	examSheets = 0
	hasKey = false
	alertTrackingActive = false
	playerWon = false


func change_difficulty(new_difficulty: int) -> void:
	difficulty = new_difficulty as difficultyLevel


func PauseGame() -> void:
	get_tree().paused = true


func ResumeGame() -> void:
	get_tree().paused = false

func get_time() -> int:
	return timeRemaining


func has_player_won() -> bool:
	return playerWon