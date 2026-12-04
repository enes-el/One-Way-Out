extends Node2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	sprite.stop()
	update_meter()


func _process(_delta: float) -> void:
	update_meter()


func update_meter() -> void:
	var animation_name: String = "easy"

	match GameManager.difficulty:
		GameManager.difficultyLevel.EASY:
			animation_name = "easy"

		GameManager.difficultyLevel.MEDIUM:
			animation_name = "medium"

		GameManager.difficultyLevel.HARD:
			animation_name = "hard"

	if sprite.animation != animation_name:
		sprite.animation = animation_name

	var max_frame: int = sprite.sprite_frames.get_frame_count(animation_name) - 1

	sprite.frame = clampi(
		GameManager.incorrectAnswers, 0, max_frame
	)