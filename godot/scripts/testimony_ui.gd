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
	
	for ev in starting_evidences:
		add_evidence(ev)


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
	
func _on_evidence_clicked(clicked_panel: EvidencePanel) -> void:
	selected_evidence = clicked_panel.data
	print("something is not working, fix it tomorrow")
	
	for child in evidence_list.get_children():
		if child is EvidencePanel:
			child.set_selected(child == clicked_panel)
