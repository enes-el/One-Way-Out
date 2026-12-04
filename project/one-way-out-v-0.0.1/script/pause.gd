extends VBoxContainer

# The pause screen is instanced inside playing_room.tscn and sits on top of the
# game. Pausing freezes the tree (rooms, timer, tweens) without freeing anything,
# so the player resumes exactly where they were.

const SETTINGS_SCENE := preload("res://setting_screen_game.tscn")


@onready var back_button: Button = $Back
@onready var setting_button: Button = $Settings
@onready var main_menu_button: Button = $MainMenu
@onready var pause_layer: CanvasLayer = get_parent()


var settings_screen: Node = null


func _ready() -> void:
	# Keep this menu working while the rest of the tree is paused
	owner.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_layer.layer = 30
	pause_layer.hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if is_instance_valid(settings_screen):
			_close_settings()
		elif pause_layer.visible:
			resume()
		else:
			pause()


func pause() -> void:
	pause_layer.show()
	back_button.grab_focus()
	GameSettings.set_muffled(true)

func resume() -> void:
	pause_layer.hide()
	GameSettings.set_muffled(false)
	GameManager.ResumeGame()


func _on_back_pressed() -> void:
	resume()


func _on_settings_pressed() -> void:
	settings_screen = SETTINGS_SCENE.instantiate()
	owner.add_child(settings_screen)
	var settings_layer := settings_screen.get_node("CanvasLayer") as CanvasLayer
	settings_layer.layer = 31
	settings_layer.closed.connect(_close_settings)
	pause_layer.hide()


func _close_settings() -> void:
	if is_instance_valid(settings_screen):
		settings_screen.queue_free()
	settings_screen = null
	pause_layer.show()
	setting_button.grab_focus()


func _on_main_menu_pressed() -> void:
	GameSettings.set_muffled(false)
	GameManager.ResumeGame()
	GameSettings.stop_music()
	get_tree().change_scene_to_file("res://title_screen.tscn")
