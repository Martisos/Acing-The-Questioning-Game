extends Control

@onready var parallax_1: Parallax2D = $Parallax1
@onready var parallax_2: Parallax2D = $Parallax2
@onready var parallax_3: Parallax2D = $Parallax3

@onready var paralaxes: Array[Parallax2D] = [parallax_1, parallax_2, parallax_3]

func _ready() -> void:
	show_paralaxes()

func show_paralaxes() -> void:
	var counter: int = 0
	for paralax in paralaxes:
		var starting_pos = paralax.global_position.x - 1200
		var new_pos = paralax.global_position.x
		paralax.global_position.x = starting_pos
		
		var tween_show: Tween = create_tween()
		tween_show.tween_property(paralax,"position:x", new_pos, 0.5)\
		.set_ease(Tween.EASE_OUT)\
		.set_trans(Tween.TRANS_BACK)\
		.set_delay(0.15 * counter)
		counter += 1

func _process(delta: float) -> void:
	pass
