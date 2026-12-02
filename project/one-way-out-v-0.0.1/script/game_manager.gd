
extends Node

@onready var objective_gui: CanvasLayer = $PlayingRoom/GUI
@onready var alert_gui: CanvasLayer = $PlayingRoom/GUI/AlertGUI
@onready var timer_gui: CanvasLayer = $PlayingRoom/GUI/TimerGUI

var difficulty: difficultyLevel = difficultyLevel.EASY
var incorrectAnswers: int = 0
var maxAlert: int = 3
var timeRemaining: float = 60.0
var requiredExamSheets: int = 4
var basementComplete: bool = false

enum GameState {
	PLAYING,
	PAUSED,
	GAME_OVER
}

enum difficultyLevel {
	EASY = 1,
	MEDIUM = 2,
	HARD = 3
}


func _ready() -> void:
	pass # Replace with function body.

func _process(delta: float) -> void:
	if Input.is_action_pressed("pause"):
		print("Pause button pressed")
		PauseGame()

func RestartGame() -> void:
	difficulty = difficultyLevel.EASY
	incorrectAnswers = 0
	maxAlert = 3
	timeRemaining = 60.0
	requiredExamSheets = 4
	basementComplete = false

func change_difficulty(new_difficulty: int) -> void:
	difficulty = new_difficulty as difficultyLevel

func PauseGame() -> void:
	get_tree().paused = true

func ResumeGame() -> void:
	get_tree().paused = false


	

