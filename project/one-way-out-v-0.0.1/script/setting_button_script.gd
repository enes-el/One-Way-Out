extends CanvasLayer

@onready var volume_slider: HSlider = $VBoxContainer/HBoxContainer/HSlider
@onready var fullscreen_button: CheckButton = $VBoxContainer/CheckButton

func _ready() -> void:
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.01
	volume_slider.custom_minimum_size.x = 275

	volume_slider.set_value_no_signal(GameSettings.volume)
	fullscreen_button.set_pressed_no_signal(GameSettings.fullscreen)

	volume_slider.value_changed.connect(_on_volume_changed)
	fullscreen_button.toggled.connect(_on_fullscreen_toggled)

# Update volume and fullscreen
func _on_volume_changed(value: float) -> void:
	GameSettings.set_volume(value)

func _on_fullscreen_toggled(on: bool) -> void:
	GameSettings.set_display(on)

## Emitted by Back when this screen is opened as an overlay (e.g. from the pause menu).
signal closed


# Back button: close the overlay if something is listening (pause menu),
# otherwise this is the standalone screen from the title menu.
func _on_back_button_pressed() -> void:
	if closed.get_connections().size() > 0:
		closed.emit()
	else:
		get_tree().change_scene_to_file("res://title_screen.tscn")
