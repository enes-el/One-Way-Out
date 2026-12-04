
extends Node2D

@onready var timer_label: Label = $Label
@onready var timer: Timer = $Label/Timer


func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)
	update_display()


func start_countdown() -> void:
	GameManager.timeRemaining = 300
	update_display()
	timer.start()


# Continue from GameManager.timeRemaining without resetting it (used after unpausing)
func resume_countdown() -> void:
	update_display()
	timer.start()


func _on_timer_timeout() -> void:
	GameManager.timeRemaining -= 1
	update_display()

	if GameManager.timeRemaining <= 0:
		timer.stop()
		print("Time ran out!")


func update_display() -> void:
	var minutes: int = floori(GameManager.timeRemaining / 60.0)
	var seconds: int = GameManager.timeRemaining % 60

	timer_label.text = "%02d:%02d" % [minutes, seconds]
