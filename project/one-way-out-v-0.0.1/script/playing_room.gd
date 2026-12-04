
extends Node

@onready var alert_meter = $GUI/AlertMeter
@onready var objective_gui = $GUI/Objective
@onready var timer_gui = $GUI/TimerGui
@onready var item_gui = $GUI/ItemGui
@onready var room_slot: Node2D = $RoomSlot

@onready var puzzle_layer: CanvasLayer = $PuzzleGui/CanvasLayer
@onready var puzzle: Puzzle = $PuzzleGui/CanvasLayer/PuzzleContainer

@onready var fade_rect: ColorRect = $TransitionLayer/FadeRect

@export_file("*.tscn") var starting_room: String = "res://roomscenes/basement_room.tscn"


var current_room: Node2D = null
var active_interactable: Interactables = null
var is_transitioning: bool = false
var in_basement: bool = true


const FADE_OUT_DURATION: float = 0.5
const FADE_IN_DURATION: float = 0.5


func _ready() -> void:
	print("Playing Room ready")
	if GameManager.current_room_path == "":
		print("No current room, loading starting room")
		alert_meter.hide()
		timer_gui.hide()
		item_gui.hide()
		change_room(starting_room)
	else:
		print("Restoring room: ", GameManager.current_room_path)
		change_room(GameManager.current_room_path)
		# Only show the HUD pieces that were visible before pausing
		alert_meter.visible = GameManager.alertTrackingActive
		timer_gui.visible = GameManager.alertTrackingActive
		item_gui.visible = GameManager.hasKey
		if GameManager.alertTrackingActive:
			timer_gui.resume_countdown()


	puzzle_layer.layer = 10
	puzzle_layer.hide()

	fade_rect.modulate.a = 0.0
	fade_rect.hide()

	puzzle.puzzle_solved.connect(_on_puzzle_solved)

	objective_gui.get_node("AnimatedSprite2D").play(GameManager.current_objective)




func set_objective(anim: String) -> void:
	GameManager.current_objective = anim
	objective_gui.get_node("AnimatedSprite2D").play(anim)


func change_room(path: String) -> bool:
	var scene := load(path) as PackedScene

	if scene == null:
		push_error("change_room: could not load scene at '%s'" % path)
		return false

	if is_instance_valid(current_room):
		room_slot.remove_child(current_room)
		current_room.queue_free()

	current_room = scene.instantiate()
	room_slot.add_child(current_room)
	# Save the path (not the node) so the room can be rebuilt after pausing
	GameManager.current_room_path = path
	print("Room changed to: ", current_room.name)

	# Connect all interactables in the current room
	for node in current_room.find_children("*", "", true, false):
		if node is Interactables:
			node.interacted.connect(_on_interacted)

	return true


func transition_to_room(path: String, leaving_basement: bool = false) -> void:
	if is_transitioning:
		return

	is_transitioning = true

	fade_rect.modulate.a = 0.0
	fade_rect.show()

	# Fade to black
	var fade_out = create_tween()
	fade_out.tween_property(
		fade_rect, "modulate:a", 1.0, FADE_OUT_DURATION
	)

	await fade_out.finished

	# Change rooms while the screen is black
	var room_loaded: bool = change_room(path)

	if room_loaded and leaving_basement:
		finish_basement()

	# Fade back in
	var fade_in = create_tween()
	fade_in.tween_property(
		fade_rect, "modulate:a", 0.0, FADE_IN_DURATION
	)

	await fade_in.finished

	fade_rect.hide()
	is_transitioning = false


func _on_interacted(interactable: Interactables) -> void:
	if puzzle_layer.visible or is_transitioning:
		return

	match interactable.interactType:
		Interactables.InteractType.PUZZLE:
			if is_in_basement():
				active_interactable = interactable
				open_puzzle(1)

		Interactables.InteractType.DOOR:
			if is_in_basement():
				if GameManager.hasKey:
					exit_basement()
			elif not interactable.destination_room.is_empty():
				transition_to_room(interactable.destination_room)

		Interactables.InteractType.HALLWAY:
			if not interactable.destination_room.is_empty():
				transition_to_room(interactable.destination_room)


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
	set_objective("basement_exit_obj")

	# Display the key
	item_gui.get_node("AnimatedSprite2D").play("key")
	item_gui.show()

	close_puzzle()


func close_puzzle() -> void:
	puzzle_layer.hide()
	objective_gui.show()


func exit_basement() -> void:
	transition_to_room(
		"res://roomscenes/hallway1.tscn", true
	)


func finish_basement() -> void:
	# Consume the basement key
	GameManager.hasKey = false
	item_gui.hide()

	# Update the objective
	set_objective("exam_0_obj")

	# Start the countdown and alertness tracking
	GameManager.start_alert_tracking()

	timer_gui.show()
	timer_gui.start_countdown()
	alert_meter.show()

	print("Basement completed!")
