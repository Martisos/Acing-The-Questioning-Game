extends Control

signal proceed_pressed
signal name_label_changed

var current_name: String = ""
var current_text: String = ""

var typewritter_tween: Tween
var name_tween: Tween

var name_shown: bool = false
var name_shown_x: float
var name_hidden_x: float
var name_slide_tween: Tween

var cutscene_slide_counter: int = 0

@onready var name_node: Control = $Name
@onready var layers_node: Control = $Layers
@onready var texture_rect: TextureRect = $TextureRect
@onready var background: ColorRect = $Background
@onready var text_label: RichTextLabel = $Dialogue/ColorRect3/MarginContainer/TextLabel
@onready var name_label: RichTextLabel = $Name/ColorRect3/NameLabel
@onready var paralell_objects: Control = $ParalellObjects

@export var scenes_screens: Array[PackedScene] = []

func write_dialogues() -> void:
	change_background_img(preload("uid://dmr171stasg8q"))
	await dialogue("Anna123123", "Hiiii, welcome to super shop!!!")
	await dialogue("", "When you enter the shop you see a happy face welcoming you idk i got too poetic. asdasdasdasdasdasdasd asdasda ds")
	await dialogue("Borg312123123 An", "...        \nHi.", 2)
	change_background_img(preload("uid://dmr171stasg8q"))
	await dialogue("Anna123123", "Do you want a new cat? Dog? Idea for a game?")

func _ready() -> void:
	name_shown_x = name_node.position.x
	name_hidden_x = name_shown_x + 400.0
	name_node.position.x = name_hidden_x
	name_label.text = ""
	write_dialogues()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("dialogue_proceed"):
		if typewritter_tween != null and typewritter_tween.is_running():
			typewritter_tween.kill()
			text_label.visible_characters = -1
			return
		proceed_pressed.emit()

func change_background_color_to_white(i: bool) -> void:
	if i: 
		background.color = Color("d9d9d9")
	else:
		background.color = Color("07082d")

func dialogue(name: String, text: String, speed: float = 1.0) -> void:
	text_label.clear()
	
	if name == "":
		name_shown = false
		text = "[color=#8A8B99]" + text + "[/color]"
		change_name_label(name_shown)
		change_name("")
	
	if name != current_name:
		if name_label.text == "":
			name_shown = true
			await change_name_label(name_shown)
		change_name(name)
		await get_tree().create_timer((name.length() * 0.03)).timeout
	play_typewriter(text, speed)
	await proceed_pressed

func change_name(new_name: String) -> void:
	
	current_name = new_name
	
	if name_tween != null:
		name_tween.kill()
	
	name_tween = create_tween()
	var old_len: int = name_label.get_total_character_count()
	
	if old_len > 0:
		var start_chars: int = old_len if name_label.visible_characters == -1 else name_label.visible_characters
		name_label.visible_characters = start_chars
		if start_chars > 0:
			name_tween.tween_property(name_label, "visible_characters", 0, start_chars * 0.015)
	
	name_tween.tween_callback(func():
		name_label.text = new_name
		name_label.visible_characters = 0
	)
	
	var new_len: int = new_name.length()
	if new_len > 0:
		name_tween.tween_property(name_label, "visible_characters", new_len, new_len * 0.015)
	
	name_tween.finished.connect(func(): name_label.visible_characters = -1)

func change_background_img(img: Texture2D) -> void:
	for child in paralell_objects.get_children():
		child.queue_free()
	var scene = scenes_screens[cutscene_slide_counter].instantiate()
	paralell_objects.add_child(scene)
	scene.show_paralaxes()
	cutscene_slide_counter += 1

func change_name_label(state: bool) -> void:
	var new_pos: float = name_node.position.x - 400.0 if state else name_node.position.x + 400.0
	var tween: Tween = create_tween()
	tween.tween_property(name_node, "position:x", new_pos, 0.3)\
		.set_ease(Tween.EASE_OUT)\
		.set_trans(Tween.TRANS_CUBIC)
	await tween.finished
	tween.finished.connect(func(): name_label_changed.emit())

func play_typewriter(new_text: String, speed: float) -> void:
	if typewritter_tween != null:
		typewritter_tween.kill()
	
	text_label.text = new_text
	text_label.visible_characters = 0
	
	var total_chars: int = text_label.get_total_character_count()
	if total_chars == 0:
		text_label.visible_characters = -1
		return
	
	typewritter_tween = create_tween()
	typewritter_tween.tween_property(text_label, "visible_characters", total_chars, total_chars * 0.03 * speed)
	typewritter_tween.finished.connect(func(): text_label.visible_characters = -1)
