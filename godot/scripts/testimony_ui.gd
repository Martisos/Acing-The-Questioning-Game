extends CanvasLayer

@onready var text_label: RichTextLabel = $Dialogue/ColorRect3/MarginContainer/TextLabel
@onready var name_label: RichTextLabel = $Name/ColorRect3/NameLabel

var current_character: Character = null
var current_page_index: int = 0
var progress: Dictionary = {}


func _ready() -> void:
	text_label.bbcode_enabled = true

func show_character(character: Character) -> void:
	if character == null or character.data == null:
		return
	
	current_character = character
	current_page_index = 0
	
	if not progress.has(character.data.id):
		progress[character.data.id] = 0
	
	name_label.text = character.data.display_name
	
	update_testimony_display()

func update_testimony_display() -> void:
	var testimonies:Array[TestimonyData] = current_character.data.testimonies
	if testimonies.is_empty():
		text_label.text = "..."
		return
	
	current_character._set_emotion(TestimonyPage.Emotion.NORMAL)
	
	var t_idx: int = progress[current_character.data.id]
	var testimony: TestimonyData = testimonies[t_idx]
	
	if testimony.pages.is_empty():
		text_label.text = "..."
		return
		
	var page: TestimonyPage = testimony.pages[current_page_index]
	
	text_label.text = page.get_bbcode_text()
	current_character.set_emotion(page.emotion)
