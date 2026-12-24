extends CanvasLayer

@onready var text_label: RichTextLabel = $Dialogue/ColorRect3/MarginContainer/TextLabel
@onready var name_label: RichTextLabel = $Name/ColorRect3/NameLabel
@onready var scroll: ScrollContainer = $Evidence/ColorRect3/MarginContainer/ScrollContainer
@onready var evidence_list: VBoxContainer = $Evidence/ColorRect3/MarginContainer/ScrollContainer/EvidenceList

var current_character: Character = null
var current_page_index: int = 0
var progress: Dictionary = {}
var selected_evidence: EvidenceData

@export var starting_evidences: Array[EvidenceData] = []
var collected_evidence: Array[EvidenceData] = []

var evidence_panel_scene:PackedScene =  preload("uid://ck0yma6ys71y8")

func _ready() -> void:
	text_label.bbcode_enabled = true
	var invisible_scrollbar_theme = Theme.new()
	var empty_stylebox = StyleBoxEmpty.new()
	invisible_scrollbar_theme.set_stylebox("scroll", "VScrollBar", empty_stylebox)
	invisible_scrollbar_theme.set_stylebox("scroll", "HScrollBar", empty_stylebox)
	scroll.theme = invisible_scrollbar_theme
	
	text_label.bbcode_enabled = true
	text_label.meta_clicked.connect(_on_part_clicked)
	
	for ev in starting_evidences:
		add_evidence(ev)

func _on_part_clicked(meta: Variant) -> void:
	print("clicked ", meta, "; evidence: ", selected_evidence)
	if selected_evidence == null or current_character == null:
		return
	
	var cords: PackedStringArray = String(meta).split(":")
	var s_idx: int = int(cords[0])
	var p_idx: int = int(cords[1])
	
	var t_idx: int = progress[current_character.data.id]
	var page: TestimonyPage = current_character.data.testimonies[t_idx].pages[current_page_index]
	var clicked_part: TestimonyPart = page.sentences[s_idx].parts[p_idx]
	
	if clicked_part.is_evidence_correct(selected_evidence):
		print("yup")
		current_character.set_emotion(TestimonyPage.Emotion.STRESSING)
		set_dialogue_text(clicked_part.success_reaction)
		
		if clicked_part.unlock_evidence != null:
			add_evidence(clicked_part.unlock_evidence)
		
		if clicked_part.advance_testimony:
			var next_idx:int = t_idx + 1
			if next_idx < current_character.data.testimonies.size():
				progress[current_character.data.id] = next_idx
				current_page_index = 0
				
				#await only for testing
				#TODO: change to input later
				await get_tree().create_timer(2).timeout
				update_testimony_display()
	else:
		print("no thats wrong")
		var char_at_click: Character = current_character
		current_character.set_emotion(TestimonyPage.Emotion.NORMAL)
		set_dialogue_text(current_character.data.get_random_wrong_line())
		
		#await only for testing
		#TODO: change to input later
		await get_tree().create_timer(2).timeout
		if current_character == char_at_click:
			update_testimony_display()
		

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
	
	current_character.set_emotion(TestimonyPage.Emotion.NORMAL)
	
	var t_idx: int = progress[current_character.data.id]
	var testimony: TestimonyData = testimonies[t_idx]
	
	if testimony.pages.is_empty():
		text_label.text = "..."
		return
		
	var page: TestimonyPage = testimony.pages[current_page_index]
	
	text_label.text = page.get_bbcode_text()
	current_character.set_emotion(page.emotion)

func add_evidence(evidence: EvidenceData) -> void:
	if evidence == null or evidence in collected_evidence:
		print("null")
		return
	
	collected_evidence.append(evidence)
	print("added")
	
	var panel: EvidencePanel = evidence_panel_scene.instantiate() as EvidencePanel
	evidence_list.add_child(panel)
	panel.setup(evidence)
	panel.clicked.connect(_on_evidence_clicked)

func set_dialogue_text(new_text: String) -> void:
	var whole_text: String = ""
	for char in new_text:
		whole_text += char
		text_label.text = whole_text
		await get_tree().create_timer(0.1).timeout
		

func _on_evidence_clicked(clicked_panel: EvidencePanel) -> void:
	selected_evidence = clicked_panel.data
	print("something is not working, fix it tomorrow")
	
	for child in evidence_list.get_children():
		if child is EvidencePanel:
			child.set_selected(child == clicked_panel)
