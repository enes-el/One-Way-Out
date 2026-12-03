
extends Node2D

@onready var meter_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	meter_sprite.stop()
	meter_sprite.animation = "default"
	meter_sprite.frame = 0


func _process(_delta: float) -> void:
	meter_sprite.frame = GameManager.get_alert_frame()
