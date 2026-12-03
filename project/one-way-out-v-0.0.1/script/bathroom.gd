extends Room

# Called when the node enters the scene tree for the first time.
var p: Room = Room.new("Bathroom", Room.RoomType.PUZZLEROOM)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	bind_buttons()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
