extends Node2D

@onready var background: Parallax2D = $Background

var is_changing_character: bool = false
var current_index: int = 0

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("left") and not is_changing_character:
		change_character(1)

	elif Input.is_action_just_pressed("right") and not is_changing_character:
		change_character(-1)

func change_character(param: int) -> void:
	is_changing_character = true
	
	var tween := create_tween()
	var new_scroll: int = background.scroll_offset.x + 1152 * param
	tween.tween_property(background, "scroll_offset:x", new_scroll, 0.3)\
		.set_ease(Tween.EASE_OUT)\
		.set_trans(Tween.TRANS_BACK)
	await tween.finished
	
	current_index += param
	if current_index > 3: 
		current_index = 0
		background.scroll_offset.x -= 1152 * 4
	elif current_index < 0:
		current_index = 3
		background.scroll_offset.x += 1152 * 4 

	is_changing_character = false
