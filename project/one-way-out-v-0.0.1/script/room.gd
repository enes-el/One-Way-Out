class_name Room
extends Node2D

enum RoomType {
	NONE,
	BASEMENT,
	PUZZLEROOM,
	HALLWAY
}

# variables
var room_name: String = ""
var roomType: RoomType


# constructor
func _init(rname: String, rtype: RoomType) -> void:
	room_name = rname
	roomType = rtype

# getters
func get_room_name() -> String:
	return room_name

func get_room_type() -> RoomType:
	return roomType

func bind_buttons() -> void:
	for button in get_tree().get_nodes_in_group("menu_buttons"):
		button.pressed.connect(_on_any_button_pressed.bind(button))

func _on_any_button_pressed(button: BaseButton) -> void:
	var level = button.get_meta("level", 1)   # 1 is the fallback if the meta is missing
	print("Loading level ", level)