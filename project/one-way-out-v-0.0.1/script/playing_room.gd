
extends Node

@onready var alert_meter = $GUI/AlertMeter
@onready var objective_gui = $GUI/Objective
@onready var timer_gui = $GUI/TimerGui
@onready var item_gui = $GUI/ItemGui
@onready var room_slot: Node2D = $RoomSlot

@onready var puzzle_layer: CanvasLayer = $PuzzleGui/CanvasLayer
@onready var puzzle: Puzzle = $PuzzleGui/CanvasLayer/PuzzleContainer

@export_file("*.tscn") var starting_room: String = "res://roomscenes/basement_room.tscn"

var current_room: Node2D = null
var current_objective: String = ""

var active_interactable: Interactables = null


func _ready() -> void:
	alert_meter.hide()
	timer_gui.hide()
	item_gui.hide()

	puzzle_layer.layer = 10
	puzzle_layer.hide()

	puzzle.puzzle_solved.connect(_on_puzzle_solved)

	objective_gui.get_node("AnimatedSprite2D").play("basement_obj")

	change_room(starting_room)

	print("Playing Room ready")


func change_room(path: String) -> void:
	var scene := load(path) as PackedScene

	if scene == null:
		push_error("change_room: could not load scene at '%s'" % path)
		return

	if current_room:
		room_slot.remove_child(current_room)
		current_room.queue_free()

	current_room = scene.instantiate()
	room_slot.add_child(current_room)

	for node in current_room.find_children("*", "", true, false):
		if node is Interactables:
			node.interacted.connect(_on_interacted)


func _on_interacted(interactable: Interactables) -> void:
	if puzzle_layer.visible:
		return

	match interactable.interactType:
		Interactables.InteractType.PUZZLE:
			if is_in_basement():
				active_interactable = interactable
				open_puzzle(1)

		Interactables.InteractType.DOOR:
			if is_in_basement() and GameManager.hasKey:
				exit_basement()


func is_in_basement() -> bool:
	return (
		is_instance_valid(current_room)
		and current_room.scene_file_path == "res://roomscenes/basement_room.tscn"
	)


func open_puzzle(question_id: int) -> void:
	puzzle.generate_puzzle(question_id)
	objective_gui.hide()
	puzzle_layer.show()


func _on_puzzle_solved() -> void:
	print("Puzzle completed!")

	# Allow the player to see the correct answer feedback
	await get_tree().create_timer(0.5).timeout

	# Disable the completed puzzle
	if is_instance_valid(active_interactable):
		active_interactable.isEnabled = false

	active_interactable = null

	# Award the basement key
	GameManager.hasKey = true
	print("Basement key acquired!")

	# Unlock the basement door
	var door = current_room.find_child(
		"DoorButton", true, false
	) as Interactables

	if door != null:
		door.isEnabled = true
		print("Basement door unlocked!")

	# Update the objective
	objective_gui.get_node("AnimatedSprite2D").play("basement_exit_obj")

	# Display the key
	item_gui.get_node("AnimatedSprite2D").play("key")
	item_gui.show()

	close_puzzle()


func close_puzzle() -> void:
	puzzle_layer.hide()
	objective_gui.show()


func exit_basement() -> void:
	change_room("res://roomscenes/hallway1.tscn")

	# Ensure the hallway loaded successfully
	if current_room.scene_file_path != "res://roomscenes/hallway1.tscn":
		return

	# Consume the basement key
	GameManager.hasKey = false
	item_gui.hide()

	# Update the objective
	objective_gui.get_node("AnimatedSprite2D").play("exam_0_obj")

	# Reveal the timer and alert meter
	timer_gui.show()
	timer_gui.start_countdown()
	alert_meter.show()

	print("Basement completed!")
