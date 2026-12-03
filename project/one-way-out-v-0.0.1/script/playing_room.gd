extends Node

@onready var alert_meter = $GUI/AlertMeter
@onready var objective   = $GUI/Objective
@onready var timer_gui   = $GUI/TimerGui
@onready var item_gui    = $GUI/ItemGui
@onready var room_slot: Node2D = $RoomSlot
@onready var basement_room: Node2D = $roomscenes/basement_room

@export_file("*.tscn") var starting_room: String

var current_room: Node2D = null

# Setting up game state when player first enters
func _ready() -> void:
	alert_meter.hide()
	timer_gui.hide()
	item_gui.hide()
	objective.get_node("AnimatedSprite2D").play("basement_obj")
	current_room = Room.new("Basement", Room.RoomType.PUZZLEROOM)
	room_slot.add_child(current_room)
	print("Playing Room ready")

func change_room(path: String) -> void:
	# Remove the old room right away (not just queue_free) so it isn't
	# around for an extra frame
	if current_room:
		room_slot.remove_child(current_room)
		current_room.queue_free()

	# Add the new one
	current_room = load(path).instantiate()
	room_slot.add_child(current_room)

	# Connect every interactable inside it, however deeply nested
	#for node in current_room.find_children("*", "", true, false):
	#	if node is Interactable:
	#		node.interacted.connect(_on_interacted)
