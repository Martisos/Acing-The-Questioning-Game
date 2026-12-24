extends Node2D

signal character_focused(character: Character)

@onready var background: Parallax2D = $Background
@onready var characters_layer: Parallax2D = $CharactersLayer

var is_changing_character: bool = false
var current_index: int = 0
@export var characters: Array[Character] = []

func _ready() -> void:
	current_index = 0
	character_focused.emit(characters[current_index])

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("left") and not is_changing_character:
		change_character(1)

	elif Input.is_action_just_pressed("right") and not is_changing_character:
		change_character(-1)

func get_current_character() -> Character:
	if characters.is_empty(): return null
	return characters[current_index]

func change_character(param: int) -> void:
	is_changing_character = true
	
	current_index += 1 * param
	if current_index > 3:
		current_index = 0
		background.position.x -= 4608
		characters_layer.position.x -= 4608
	if current_index < 0:
		current_index = 3 
		background.position.x += 4608
		characters_layer.position.x += 4608
	
	character_focused.emit(characters[current_index])
	
	var tween = create_tween().set_parallel(true)
	var new_position = (background.position.x + 1152 * param)
	var character_new_position = (characters_layer.position.x + 1152 * param)
	
	tween.tween_property(background, "position:x", new_position, 0.3)\
	.set_ease(Tween.EASE_OUT)\
	.set_trans(Tween.TRANS_BACK)
	
	tween.tween_property(characters_layer, "position:x", character_new_position, 0.6)\
	.set_ease(Tween.EASE_OUT)\
	.set_trans(Tween.TRANS_BACK)
	
	await tween.finished
	
	is_changing_character = false
