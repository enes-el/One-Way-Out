
class_name Interactables
extends TextureButton

signal interacted(interactable: Interactables)

enum InteractType {
	DOOR = 0,
	PUZZLE = 1,
	HALLWAY = 2,
	FRONTDOOR = 3,
	PROFESSOR = 4
}

@export var interactType: InteractType = InteractType.PUZZLE

@export_file("*.tscn") var destination_room: String = ""

@export var isEnabled: bool = true:
	set(value):
		isEnabled = value
		disabled = not value

		if value:
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		else:
			mouse_default_cursor_shape = Control.CURSOR_ARROW


func _ready() -> void:
	isEnabled = isEnabled
	pressed.connect(interact)

func interact() -> void:
	if not isEnabled:
		return

	print("Interacted with: ", name)
	interacted.emit(self)
