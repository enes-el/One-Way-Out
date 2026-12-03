class_name Puzzle
extends Control

var isSolved: bool = false
var question: String = ""
var answer: String = ""
var rng = RandomNumberGenerator.new()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	rng.randomize()


func generate_puzzle() -> void:
	# Generate a random math question
	var num1 = rng.randi_range(1, 10)
	var num2 = rng.randi_range(1, 10)
	question = str(num1) + " + " + str(num2) + " = ?"
	answer = str(num1 + num2)