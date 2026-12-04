extends VBoxContainer

@onready var back_button: Button = $Back
@onready var setting_button: Button = $Settings
@onready var main_menu_button: Button = $MainMenu


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://playing_room.tscn")

func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://setting_screen_game.tscn")

func _on_main_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://title_screen.tscn")
