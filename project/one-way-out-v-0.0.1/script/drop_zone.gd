
extends Control

@onready var puzzle: Puzzle = get_parent().get_parent()
@onready var question_box: TextureRect = get_parent()

var feedback_tween: Tween
var placed_answer: TextureRect


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return (
		not puzzle.isSolved
		and data is Dictionary
		and data.has("answer")
		and data.has("texture")
		and data.has("preview_size")
		and data.has("source")
	)


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var selected_answer: int = int(data["answer"])

	if puzzle.check_answer(puzzle.question, selected_answer):
		print("Correct answer!")

		placed_answer = TextureRect.new()
		placed_answer.texture = data["texture"]
		placed_answer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		placed_answer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		placed_answer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		placed_answer.size = data["preview_size"]
		placed_answer.position = (size - placed_answer.size) / 2

		add_child(placed_answer)

		data["source"].hide()

		for button in puzzle.answer_buttons:
			button.mouse_filter = Control.MOUSE_FILTER_IGNORE

		flash_feedback(Color(0.4, 1.0, 0.4))

	else:
		print("Incorrect answer!")
		flash_feedback(Color(1.0, 0.3, 0.3))


func flash_feedback(color: Color) -> void:
	if feedback_tween and feedback_tween.is_running():
		feedback_tween.kill()

	question_box.self_modulate = color

	feedback_tween = create_tween()
	feedback_tween.tween_property(
		question_box, "self_modulate", Color.WHITE, 0.5
	)


func reset_drop_zone() -> void:
	if is_instance_valid(placed_answer):
		placed_answer.queue_free()
		placed_answer = null

	if feedback_tween and feedback_tween.is_running():
		feedback_tween.kill()

	question_box.self_modulate = Color.WHITE
