
class_name Interactables
extends TextureButton

signal interacted(interactable: Interactables)

enum InteractType {
	DOOR = 0,
	PUZZLE = 1,
	HALLWAY = 2,
	FRONTDOOR = 3
}

@export var interactType: InteractType = InteractType.PUZZLE

@export_file("*.tscn") var destination_room: String = ""

@export var isEnabled: bool = true:
	set(value):
		isEnabled = value
		disabled = not value


func _ready() -> void:
	disabled = not isEnabled
	pressed.connect(interact)


func interact() -> void:
	if not isEnabled:
		return

	print("Interacted with: ", name)
	interacted.emit(self)
