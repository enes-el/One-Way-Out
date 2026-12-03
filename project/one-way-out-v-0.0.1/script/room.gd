class_name Room
extends Node2D

# variables
var room_name: String = ""
var isCompleted: bool = false
var totalPuzzles: int = 2



# constructor
func _init(rname: String, req_puzzles: int) -> void:
	room_name = rname
	totalPuzzles = req_puzzles

# getters
func get_room_name() -> String:
	return room_name

func bind_buttons() -> void:
	for button in get_tree().get_nodes_in_group("menu_buttons"):
		button.pressed.connect(_on_any_button_pressed.bind(button))

func _on_any_button_pressed(button: BaseButton) -> void:
	var level = button.get_meta("level", 1)   # 1 is the fallback if the meta is missing
	print("Loading level ", level)