extends Node2D

@onready var background: Parallax2D = $Background

var is_changing_character: bool = false

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("left") and not is_changing_character:
		is_changing_character = true
		var tween = create_tween()
		var new_position = background.position.x + 1152
		tween.tween_property(background, "position:x", new_position, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		await tween.finished
		is_changing_character = false
		
	elif Input.is_action_just_pressed("right") and not is_changing_character:
		is_changing_character = true
		var tween = create_tween()
		var new_position = background.position.x - 1152
		tween.tween_property(background, "position:x", new_position, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		await tween.finished
		is_changing_character = false
