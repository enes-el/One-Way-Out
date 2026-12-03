
extends Control

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var is_dragging: bool = false
var answer_value: int = 0


func _get_drag_data(_at_position: Vector2) -> Variant:
	var texture = sprite.sprite_frames.get_frame_texture(
		sprite.animation, sprite.frame
	)

	var preview = TextureRect.new()
	preview.texture = texture
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview.size = texture.get_size() * sprite.scale
	preview.position = -preview.size / 2
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var preview_container = Control.new()
	preview_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_container.add_child(preview)
	set_drag_preview(preview_container)

	is_dragging = true
	sprite.hide()

	return {
	"animation": sprite.animation,
	"frame": sprite.frame,
	"answer": answer_value,
	"texture": texture,
	"preview_size": preview.size,
	"source": self
	}


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and is_dragging:
		sprite.show()
		is_dragging = false
