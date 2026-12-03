
extends Node

enum difficultyLevel {
	EASY = 1,
	MEDIUM = 2,
	HARD = 3
}

var difficulty: difficultyLevel = difficultyLevel.EASY
var incorrectAnswers: int = 0
var incorrectMax: int = 3
var timeRemaining: int = 60
var requiredExamSheets: int = 4
var hasKey: bool = false

func _process(delta: float) -> void:
	if Input.is_action_pressed("pause"):
		print("Pause button pressed")
		PauseGame()

func RestartGame() -> void:
	difficulty = difficultyLevel.EASY
	incorrectAnswers = 0
	incorrectMax = 3
	timeRemaining = 60
	requiredExamSheets = 4
	hasKey = false

func change_difficulty(new_difficulty: int) -> void:
	difficulty = new_difficulty as difficultyLevel

func PauseGame() -> void:
	get_tree().paused = true

func ResumeGame() -> void:
	get_tree().paused = false


	

