
extends Control

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var is_dragging: bool = false
var answer_value: int = 0

var visible_texture: Texture2D

const ANSWER_SIZE = Vector2(160, 135)

static var frame_cache: Dictionary = {}


func align_answer() -> void:
	var texture = sprite.sprite_frames.get_frame_texture(
		sprite.animation, sprite.frame
	)

	if texture == null:
		return

	# Find and cache the visible area of each frame
	if not frame_cache.has(texture):
		var source_texture: Texture2D = texture
		var region = Rect2i(
			Vector2i.ZERO, Vector2i(texture.get_size())
		)

		if texture is AtlasTexture:
			source_texture = texture.atlas
			region = Rect2i(texture.region)

		var image = source_texture.get_image()
		var frame_image = image.get_region(region)
		var bounds = frame_image.get_used_rect()

		if not bounds.has_area():
			bounds = Rect2i(Vector2i.ZERO, region.size)

		var cropped = AtlasTexture.new()
		cropped.atlas = source_texture
		cropped.region = Rect2(
			Vector2(region.position + bounds.position),
			Vector2(bounds.size)
		)
		cropped.filter_clip = true

		frame_cache[texture] = {
			"bounds": bounds,
			"texture": cropped
		}

	var bounds: Rect2i = frame_cache[texture]["bounds"]
	visible_texture = frame_cache[texture]["texture"]

	# Center the visible artwork inside the hitbox
	sprite.centered = true
	sprite.position = size / 2

	sprite.offset = (
		texture.get_size() / 2
		- Vector2(bounds.position)
		- Vector2(bounds.size) / 2
	)

	# Keep answer sizes consistent
	var fit_scale = minf(
		ANSWER_SIZE.x / bounds.size.x,
		ANSWER_SIZE.y / bounds.size.y
	)

	sprite.scale = Vector2.ONE * fit_scale


func _get_drag_data(_at_position: Vector2) -> Variant:
	if visible_texture == null:
		align_answer()

	var texture = visible_texture

	if texture == null:
		return null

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
