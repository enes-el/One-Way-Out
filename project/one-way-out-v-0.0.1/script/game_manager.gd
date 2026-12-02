
extends Node

@onready var objective_gui: CanvasLayer = $PlayingRoom/GUI
@onready var alert_gui: CanvasLayer = $PlayingRoom/GUI/AlertGUI
@onready var timer_gui: CanvasLayer = $PlayingRoom/GUI/TimerGUI

var difficulty: difficultyLevel = difficultyLevel.EASY
var incorrect_answers: int = 0
var maxAlertLevel: int = 3
var timeRemaining: float = 60.0
var requiredAnswerKeys: int = 4
var basementCompleted: bool = false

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
		pause_game()

func reset_game() -> void:
	difficulty = difficultyLevel.EASY
	incorrect_answers = 0
	maxAlertLevel = 3
	timeRemaining = 60.0
	requiredAnswerKeys = 4
	basementCompleted = false

func change_difficulty(new_difficulty: int) -> void:
	difficulty = new_difficulty as difficultyLevel

func pause_game() -> void:
	get_tree().paused = true

func resume_game() -> void:
	get_tree().paused = false


	

