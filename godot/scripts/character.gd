class_name Character
extends Control

@export var data: CharacterData

@onready var sprite: Sprite2D = $Sprite2D

func _ready() -> void:
	_set_emotion(TestimonyPage.Emotion.NORMAL)

func _set_emotion(emotion: TestimonyPage.Emotion) -> void:
	if data == null:
		return
	sprite.texture = data.get_sprite(emotion)
