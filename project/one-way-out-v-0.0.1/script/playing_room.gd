
extends Node


@onready var alert_meter = $HUD/AlertMeter
@onready var objective_gui = $GUI/Objective
@onready var timer_gui = $HUD/TimerGui
@onready var item_gui = $HUD/ItemGui
@onready var room_slot: Node2D = $RoomSlot

@onready var puzzle_layer: CanvasLayer = $PuzzleGui/CanvasLayer
@onready var puzzle: Puzzle = $PuzzleGui/CanvasLayer/PuzzleContainer

@onready var fade_rect: ColorRect = $TransitionLayer/FadeRect

@export_file("*.tscn") var starting_room: String = "res://roomscenes/basement_room.tscn"


var current_room: Node2D = null
var active_interactable: Interactables = null
var is_transitioning: bool = false
var in_basement: bool = true
var is_game_over: bool = false

var available_questions: Array[int] = []
var room_puzzles: Dictionary = {}

const FADE_OUT_DURATION: float = 0.75
const FADE_IN_DURATION: float = 0.75
const ENDING_FADE_DURATION: float = 0.75
const DEFEAT_DELAY: float = 1.0
const VICTORY_DELAY: float = 0.3


func _ready() -> void:
	alert_meter.show()
	timer_gui.hide()
	item_gui.hide()

	GameManager.alertTrackingActive = false
	GameManager.incorrectAnswers = 0
	GameManager.examSheets = 0

	puzzle_layer.layer = 10
	puzzle_layer.hide()

	fade_rect.modulate.a = 0.0
	fade_rect.hide()

	puzzle.puzzle_solved.connect(_on_puzzle_solved)

	# Connect both defeat conditions
	GameManager.alert_limit_reached.connect(trigger_defeat)
	timer_gui.time_expired.connect(trigger_defeat)

	set_objective("basement_obj")

	initialize_questions()
	change_room(starting_room)
	GameSettings.stop_music() # stop any music from the main menu
	GameSettings.start_music(GameSettings.game_music_path)

	print("Playing Room ready")


func initialize_questions() -> void:
	available_questions.clear()

	# Questions 2 through 17 are regular puzzles
	# Question 1 is reserved for the basement
	for id in range(2, 18):
		available_questions.append(id)

	available_questions.shuffle()


func set_objective(anim: String) -> void:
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
	print("Room changed to: ", current_room.name)

	for node in current_room.find_children("*", "", true, false):
		if node is Interactables:
			node.interacted.connect(_on_interacted)

	setup_room_puzzles()
	update_front_door()

	return true


func setup_room_puzzles() -> void:
	if is_in_basement():
		return

	var puzzle_buttons: Array[Interactables] = []

	for node in current_room.find_children("*", "", true, false):
		if node is Interactables:
			if node.interactType == Interactables.InteractType.PUZZLE:
				puzzle_buttons.append(node)

	# Hallways do not contain puzzles
	if puzzle_buttons.is_empty():
		return

	var room_path: String = current_room.scene_file_path

	# Generate puzzle assignments only on the first visit
	if not room_puzzles.has(room_path):
		var required: int = int(GameManager.difficulty)

		if puzzle_buttons.size() < required:
			push_error("Not enough puzzle buttons in " + room_path)
			return

		if available_questions.size() < required:
			push_error("Not enough unused questions")
			return

		puzzle_buttons.shuffle()

		var new_room_state: Dictionary = {}

		for i in range(required):
			var button = puzzle_buttons[i]
			var button_path: String = str(current_room.get_path_to(button))
			var question_id: int = available_questions.pop_back()

			new_room_state[button_path] = {
				"question_id": question_id,
				"solved": false
			}

			print(button.name, " assigned question ", question_id)

		room_puzzles[room_path] = new_room_state

	# Restore puzzle assignments and completion status
	var room_state: Dictionary = room_puzzles[room_path]

	for button in puzzle_buttons:
		var button_path: String = str(current_room.get_path_to(button))

		if room_state.has(button_path):
			button.isEnabled = not room_state[button_path]["solved"]
		else:
			button.isEnabled = false


func transition_to_room(path: String, leaving_basement: bool = false) -> void:
	if is_transitioning or is_game_over:
		return

	is_transitioning = true

	fade_rect.modulate.a = 0.0
	fade_rect.show()

	var fade_out = create_tween()
	fade_out.tween_property(
		fade_rect, "modulate:a", 1.0, FADE_OUT_DURATION
	)

	await fade_out.finished

	if is_game_over:
		return

	var room_loaded: bool = change_room(path)

	if room_loaded and leaving_basement:
		finish_basement()

	var fade_in = create_tween()
	fade_in.tween_property(
		fade_rect, "modulate:a", 0.0, FADE_IN_DURATION
	)

	await fade_in.finished

	if is_game_over:
		return

	fade_rect.hide()
	is_transitioning = false


func _on_interacted(interactable: Interactables) -> void:
	if puzzle_layer.visible or is_transitioning or is_game_over:
		return

	match interactable.interactType:
		Interactables.InteractType.PUZZLE:
			if is_in_basement():
				active_interactable = interactable
				open_puzzle(1)
			else:
				open_room_puzzle(interactable)

		Interactables.InteractType.DOOR:
			GameSettings.play_sound_effect(GameSettings.door_sound_path)
			if is_in_basement():
				if GameManager.hasKey:
					exit_basement()
			elif not interactable.destination_room.is_empty():
				transition_to_room(interactable.destination_room)

		Interactables.InteractType.HALLWAY:
			GameSettings.play_sound_effect(GameSettings.footstep_sound_path)
			if not interactable.destination_room.is_empty():
				transition_to_room(interactable.destination_room)

		Interactables.InteractType.FRONTDOOR:
			GameSettings.play_sound_effect(GameSettings.door_sound_path)
			if GameManager.examSheets >= GameManager.requiredExamSheets:
				trigger_victory()
		
		Interactables.InteractType.PROFESSOR:
			GameSettings.play_sound_effect(GameSettings.professor_sfx_path)
			trigger_defeat()

func is_in_basement() -> bool:
	return (
		is_instance_valid(current_room)
		and current_room.scene_file_path == "res://roomscenes/basement_room.tscn"
	)


func open_room_puzzle(interactable: Interactables) -> void:
	var room_path: String = current_room.scene_file_path
	var button_path: String = str(current_room.get_path_to(interactable))

	if not room_puzzles.has(room_path):
		return

	var room_state: Dictionary = room_puzzles[room_path]

	if not room_state.has(button_path):
		return

	var puzzle_state: Dictionary = room_state[button_path]

	if puzzle_state["solved"]:
		return

	active_interactable = interactable
	open_puzzle(int(puzzle_state["question_id"]))


func open_puzzle(question_id: int) -> void:
	puzzle.generate_puzzle(question_id)
	objective_gui.hide()
	puzzle_layer.show()


func _on_puzzle_solved() -> void:
	if is_game_over:
		return

	print("Puzzle completed!")

	await get_tree().create_timer(0.5).timeout

	if is_game_over:
		return

	# Handle regular room puzzles separately
	if not is_in_basement():
		complete_room_puzzle()
		close_puzzle()
		return
	
	# Disable the completed basement puzzle
	if is_instance_valid(active_interactable):
		active_interactable.isEnabled = false

	active_interactable = null

	GameManager.hasKey = true
	print("Basement key acquired!")

	var door = current_room.find_child(
		"DoorButton", true, false
	) as Interactables

	if door != null:
		door.isEnabled = true
		print("Basement door unlocked!")

	# Update the objective
	set_objective("basement_exit_obj")

	item_gui.show_key()

	close_puzzle()


func complete_room_puzzle() -> void:
	if not is_instance_valid(active_interactable):
		return

	var room_path: String = current_room.scene_file_path
	var button_path: String = str(
		current_room.get_path_to(active_interactable)
	)

	var room_state: Dictionary = room_puzzles[room_path]
	var puzzle_state: Dictionary = room_state[button_path]

	if puzzle_state["solved"]:
		return

	puzzle_state["solved"] = true
	active_interactable.isEnabled = false

	print("Completed room puzzle: ", active_interactable.name)

	active_interactable = null

	# Count completed puzzles in the room
	var solved_count: int = 0

	for state in room_state.values():
		if state["solved"]:
			solved_count += 1

	print("Room progress: ", solved_count, "/", room_state.size())

	# Award an exam sheet when all required puzzles are solved
	if solved_count == room_state.size():
		GameManager.examSheets += 1

		print("Room completed!")
		print("Exam sheets collected: ", GameManager.examSheets)

		# Display the collected exam sheet
		item_gui.show_exam_pieces(GameManager.examSheets)

		# Update the objective
		if GameManager.examSheets >= GameManager.requiredExamSheets:
			set_objective("escape_obj")
		else:
			var animation_name = "exam_%d_obj" % GameManager.examSheets
			set_objective(animation_name)


func close_puzzle() -> void:
	puzzle_layer.hide()
	objective_gui.show()


func exit_basement() -> void:
	transition_to_room(
		"res://roomscenes/hallway1.tscn", true
	)


func finish_basement() -> void:
	GameManager.hasKey = false
	item_gui.clear_inventory()

	# Update the objective
	set_objective("exam_0_obj")

	GameManager.start_alert_tracking()

	timer_gui.show()
	timer_gui.start_countdown()
	alert_meter.show()

	print("Basement completed!")


func update_front_door() -> void:
	var front_door = current_room.find_child(
		"FrontDoor", true, false
	) as Interactables

	if front_door == null:
		return

	# Unlock the front door once all exam pieces are collected
	front_door.isEnabled = (
		GameManager.examSheets >= GameManager.requiredExamSheets
	)


func trigger_defeat() -> void:
	# Prevent the game from ending more than once
	if is_game_over:
		return

	is_game_over = true
	GameManager.alertTrackingActive = false
	GameSettings.stop_music()
	GameSettings.start_music(GameSettings.game_over_music_path)

	print("Game Over!")

	call_deferred(
		"play_ending",
		"res://roomscenes/defeat.tscn",
		DEFEAT_DELAY
	)


func trigger_victory() -> void:
	# Prevent the game from ending more than once
	if is_game_over:
		return

	is_game_over = true
	GameManager.alertTrackingActive = false
	GameSettings.stop_music()
	GameSettings.start_music(GameSettings.win_music_path)

	print("Victory! Player escaped!")

	call_deferred(
		"play_ending",
		"res://roomscenes/win_screen.tscn",
		VICTORY_DELAY
	)


func play_ending(scene_path: String, delay: float) -> void:
	# Stop the countdown
	timer_gui.timer.stop()

	# Display the final alertness level
	alert_meter.update_meter()

	# Disable the pause menu
	var pause_screen = get_node_or_null("PauseScreen")

	if pause_screen != null:
		pause_screen.process_mode = Node.PROCESS_MODE_DISABLED

	# Freeze gameplay
	get_tree().paused = true

	# Allow the player to see the final HUD state
	await get_tree().create_timer(delay, true).timeout

	# Place the fade above every other interface
	$TransitionLayer.layer = 40

	if not fade_rect.visible:
		fade_rect.modulate.a = 0.0

	fade_rect.show()

	# Fade to black even while gameplay is frozen
	var ending_fade = create_tween()
	ending_fade.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)

	ending_fade.tween_property(
		fade_rect,
		"modulate:a",
		1.0,
		ENDING_FADE_DURATION
	)

	await ending_fade.finished

	# Resume the tree before loading the ending screen
	GameManager.ResumeGame()

	get_tree().change_scene_to_file(scene_path)
