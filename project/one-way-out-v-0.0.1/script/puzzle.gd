
class_name Puzzle
extends Control

signal puzzle_solved

var isSolved: bool = false
var rng: int = 0
var question: int = 0
var answer: int = 0

var questions: Array = []

@onready var question_box: TextureRect = $QuestionBox
@onready var drop_zone = $QuestionBox/DropZone

@onready var answer_buttons: Array[Control] = [
	$AnswerButton1,
	$AnswerButton2,
	$AnswerButton3
]


func _ready() -> void:
	var file = FileAccess.open("res://math_questions.json", FileAccess.READ)

	if file == null:
		push_error("Could not open math_questions.json")
		return

	var data = JSON.parse_string(file.get_as_text())
	file.close()

	if not data is Array or data.is_empty():
		push_error("Invalid question data")
		return

	questions = data

	# Load the basement question for testing
	generate_puzzle(1)


func get_rng() -> int:
	return randi_range(2, 17)


# Create a randomized pool of incorrect answers
func get_wrong_choices(correct_answer: int) -> Array[Dictionary]:
	var pool: Array[Dictionary] = []
	var used_answers: Array[int] = [correct_answer]

	for entry in questions:
		var wrong_choices = [
			{
				"animation": "incorrect_answers_1",
				"frame": int(entry["wrong_frame1"]),
				"answer": int(entry["wronganswer1"])
			},
			{
				"animation": "incorrect_answers_2",
				"frame": int(entry["wrong_frame2"]),
				"answer": int(entry["wronganswer2"])
			}
		]

		for choice in wrong_choices:
			var value: int = choice["answer"]

			# Exclude the correct answer and duplicate values
			if value not in used_answers:
				pool.append(choice)
				used_answers.append(value)

	pool.shuffle()
	return pool


func generate_puzzle(rng: int) -> void:
	self.rng = rng

	for entry in questions:
		if int(entry["number"]) == rng:

			var wrong_choices = get_wrong_choices(int(entry["answer"]))

			if wrong_choices.size() < 2:
				push_error("Not enough unique incorrect answers")
				return

			question = int(entry["number"])
			answer = int(entry["answer"])
			isSolved = false

			drop_zone.reset_drop_zone()

			question_box.texture = load(
				"res://assets/gui/question-boxes/" + entry["texture"]
			)

			# One correct answer and two randomized incorrect answers
			var choices = [
				{
					"animation": "correct_answers",
					"frame": int(entry["correct_frame"]),
					"answer": answer
				},
				wrong_choices[0],
				wrong_choices[1]
			]

			choices.shuffle()

			for i in range(answer_buttons.size()):
				var button = answer_buttons[i]
				var sprite: AnimatedSprite2D = button.get_node("AnimatedSprite2D")

				button.show()
				button.mouse_filter = Control.MOUSE_FILTER_STOP

				sprite.show()
				sprite.stop()
				sprite.animation = choices[i]["animation"]
				sprite.frame = choices[i]["frame"]

				button.answer_value = choices[i]["answer"]
				button.align_answer()

			return

	push_error("Question not found: " + str(rng))


func check_answer(question: int, answer: int) -> bool:
	if question == self.question and answer == self.answer:
		isSolved = true
		return true

	return false


# Temporary keyboard shortcuts for testing
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if not get_viewport().gui_is_dragging():
			if event.keycode == KEY_R:
				generate_puzzle(1)

			if event.keycode == KEY_N:
				generate_puzzle(get_rng())
