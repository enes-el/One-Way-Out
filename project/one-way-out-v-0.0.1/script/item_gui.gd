
extends Node2D

@onready var key_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var complete_sheet: TextureRect = $ExamPieces/CompleteSheet

@onready var pieces: Array[TextureRect] = [
	$ExamPieces/Piece1,
	$ExamPieces/Piece2,
	$ExamPieces/Piece3,
	$ExamPieces/Piece4
]

var original_positions: Array[Vector2] = []
var combine_tween: Tween


func _ready() -> void:
	for piece in pieces:
		original_positions.append(piece.position)

	clear_inventory()


func clear_inventory() -> void:
	if combine_tween and combine_tween.is_valid():
		combine_tween.kill()

	key_sprite.hide()
	complete_sheet.hide()

	for i in range(pieces.size()):
		pieces[i].hide()
		pieces[i].position = original_positions[i]

	hide()


func show_key() -> void:
	clear_inventory()

	key_sprite.play("key")
	key_sprite.show()

	show()


func show_exam_pieces(count: int) -> void:
	clear_inventory()
	show()

	for i in range(clampi(count, 0, 4)):
		pieces[i].show()

	if count >= 4:
		combine_pieces()


func combine_pieces() -> void:
	var center: Vector2 = (
		complete_sheet.position + complete_sheet.size / 2.0
	)

	combine_tween = create_tween()

	# Briefly display all four pieces
	combine_tween.tween_interval(0.5)

	# Move all pieces toward the completed sheet
	for i in range(pieces.size()):
		var target: Vector2 = center - pieces[i].size / 2.0

		if i == 0:
			combine_tween.tween_property(
				pieces[i], "position", target, 0.6
			)
		else:
			combine_tween.parallel().tween_property(
				pieces[i], "position", target, 0.6
			)

	combine_tween.chain().tween_callback(show_complete_sheet)


func show_complete_sheet() -> void:
	for piece in pieces:
		piece.hide()

	complete_sheet.show()
