
class_name Puzzle
extends Control

var isSolved: bool = false
var rng: int = 0
var question: int = 0
var answer: int = 0

var questions: Array = []

@onready var question_box: TextureRect = $QuestionBox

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


func generate_puzzle(rng: int) -> void:
	self.rng = rng

	for entry in questions:
		if int(entry["number"]) == rng:
			question = int(entry["number"])
			answer = int(entry["answer"])
			isSolved = false

			question_box.texture = load(
				"res://assets/gui/question-boxes/" + entry["texture"]
			)

			var choices = [
				{
					"animation": "correct_answers",
					"frame": int(entry["correct_frame"]),
					"answer": int(entry["answer"])
				},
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

			choices.shuffle()

			for i in range(answer_buttons.size()):
				var sprite: AnimatedSprite2D = answer_buttons[i].get_node("AnimatedSprite2D")
				sprite.stop()
				sprite.animation = choices[i]["animation"]
				sprite.frame = choices[i]["frame"]

				answer_buttons[i].answer_value = choices[i]["answer"]

			return

	push_error("Question not found: " + str(rng))


func check_answer(question: int, answer: int) -> bool:
	if question == self.question and answer == self.answer:
		isSolved = true
		return true

	return false
