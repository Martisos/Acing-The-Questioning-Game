extends CanvasLayer

@onready var text_label: RichTextLabel = $Dialogue/ColorRect3/MarginContainer/TextLabel
@onready var name_label: RichTextLabel = $Name/ColorRect3/NameLabel
@onready var scroll: ScrollContainer = $Evidence/ColorRect3/MarginContainer/ScrollContainer
@onready var evidence_list: VBoxContainer = $Evidence/ColorRect3/MarginContainer/ScrollContainer/EvidenceList
@onready var tooltip: PanelContainer = $Tooltip
@onready var pages_container: HBoxContainer = $"SentenceNumber/ColorRect3/MarginContainer/Pages Container"
@onready var name_node: Control = $Name
@onready var scroll_container: ScrollContainer = $Evidence/ColorRect3/MarginContainer/ScrollContainer

var current_character: Character = null
var current_page_index: int = 0
var progress: Dictionary = {}
var selected_evidence: EvidenceData

@export var starting_evidences: Array[EvidenceData] = []
var collected_evidence: Array[EvidenceData] = []

var evidence_panel_scene:PackedScene =  preload("uid://ck0yma6ys71y8")

enum Mode { TESTIMONY, TYPING_REACTION, WAITING_PROCEED}
var current_mode: Mode = Mode.TESTIMONY
var typewritter_tween: Tween = null
var name_tween: Tween = null

var scroll_tween: Tween = null
var target_scroll: float = 0.0



func _ready() -> void:
	scroll.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	
	if current_mode != Mode.TESTIMONY:
		return
	
	if selected_evidence == null or current_character == null:
		print("nope - null")
		return
	
	var cords: PackedStringArray = String(meta).split(":")
	var s_idx: int = int(cords[0])
	var p_idx: int = int(cords[1])
	
	var t_idx: int = progress[current_character.data.id]
	var page: TestimonyPage = current_character.data.testimonies[t_idx].pages[current_page_index]
	var clicked_part: TestimonyPart = page.sentences[s_idx].parts[p_idx]
	
	if clicked_part.is_evidence_correct(selected_evidence):
		current_character.set_emotion(TestimonyPage.Emotion.STRESSING)
		
		if clicked_part.unlock_evidence != null:
			add_evidence(clicked_part.unlock_evidence)
		
		if clicked_part.advance_testimony:
			var next_idx:int = t_idx + 1
			if next_idx < current_character.data.testimonies.size():
				progress[current_character.data.id] = next_idx
				current_page_index = 0
		
		play_typewriter(clicked_part.success_reaction, true)
	else:
		var char_at_click: Character = current_character
		current_character.set_emotion(TestimonyPage.Emotion.NORMAL)
		play_typewriter(char_at_click.data.get_random_wrong_line(), true)
		

func show_character(character: Character) -> void:
	if character == null or character.data == null:
		return
	
	if typewritter_tween != null:
		typewritter_tween.kill()
	current_mode = Mode.TESTIMONY
	
	
	current_character = character
	current_page_index = 0
	
	if not progress.has(character.data.id):
		progress[character.data.id] = 0
	
	change_name(character.data.display_name)
	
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
	
	current_character.set_emotion(page.emotion)
	play_typewriter(page.get_bbcode_text(), false)
	update_pages_testimony()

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
	panel.hovered.connect(_on_evidence_hovered)
	panel.unhovered.connect(_on_evidence_unhovered)

func _on_evidence_hovered(panel: EvidencePanel) -> void:
	tooltip.change_evidence(panel.data.title, panel.data.description)
	tooltip.toggle(true)

func _on_evidence_unhovered(_panel: EvidencePanel) -> void:
	tooltip.toggle(false)

func change_name(new_name: String) -> void:
	if name_tween != null:
		name_tween.kill()
	
	name_tween = create_tween()
	var old_len: int = name_label.get_total_character_count()
	
	if old_len > 0:
		var start_chars: int = old_len if name_label.visible_characters == -1 else name_label.visible_characters
		name_label.visible_characters = start_chars
		if start_chars > 0:
			name_tween.tween_property(name_label, "visible_characters", 0, start_chars * 0.03)
	
	name_tween.tween_callback(func():
		name_label.text = new_name
		name_label.visible_characters = 0
	)
	
	var new_len: int = new_name.length()
	if new_len > 0:
		name_tween.tween_property(name_label, "visible_characters", new_len, new_len * 0.03)
	
	name_tween.finished.connect(func(): name_label.visible_characters = -1)

func play_typewriter(new_text: String, is_reaction: bool) -> void:
	if typewritter_tween != null:
		typewritter_tween.kill()
	
	current_mode = Mode.TYPING_REACTION if is_reaction else Mode.TESTIMONY
	text_label.text = new_text
	text_label.visible_characters = 0
	
	var total_chars: int = text_label.get_total_character_count()
	if total_chars == 0:
		text_label.visible_characters = -1
		if is_reaction:
			current_mode = Mode.WAITING_PROCEED
		return
	
	typewritter_tween = create_tween()
	typewritter_tween.tween_property(text_label, "visible_characters", total_chars, total_chars * 0.03)
	typewritter_tween.finished.connect(func():
		if current_mode == Mode.TYPING_REACTION:
			text_label.visible_characters = -1
			current_mode = Mode.WAITING_PROCEED
	)

func update_pages_testimony() -> void:
	for child in pages_container.get_children():
		pages_container.remove_child(child)
		child.queue_free()
	
	if current_character == null or current_character.data.testimonies.is_empty():
		return
	
	var t_idx: int = progress[current_character.data.id]
	var testimony: TestimonyData = current_character.data.testimonies[t_idx]
	if testimony == null:
		return
	
	for i in testimony.pages.size():
		var rect: ColorRect = ColorRect.new()
		rect.custom_minimum_size = Vector2(30,30)
		rect.custom_maximum_size = Vector2(30,30)
		
		if i == current_page_index:
			rect.color = Color("d9d9d9")
		else:
			rect.color = Color(Color("d9d9d9"), 0.4)
		
		rect.gui_input.connect(func(event: InputEvent):
			if current_mode == Mode.TESTIMONY\
			and event is InputEventMouseButton\
			and event.pressed\
			and event.button_index == MOUSE_BUTTON_LEFT:
				if current_page_index != i:
					current_page_index = i
					update_testimony_display()
		)
		pages_container.add_child(rect)

func _on_evidence_clicked(clicked_panel: EvidencePanel) -> void:
	selected_evidence = clicked_panel.data
	
	for child in evidence_list.get_children():
		if child is EvidencePanel:
			child.set_selected(child == clicked_panel)

func change_page(direction: int) -> void:
	if current_mode != Mode.TESTIMONY or current_character == null:
		return
	
	var testimonies: Array[TestimonyData] = current_character.data.testimonies
	if testimonies.is_empty():
		return
	
	var t_idx: int = progress[current_character.data.id]
	var pages_count: int = testimonies[t_idx].pages.size()
	if pages_count <= 1:
		return
	
	current_page_index = wrapi(current_page_index + direction, 0, pages_count)
	update_testimony_display()

func smooth_scroll(delta: float) -> void:
	var v_bar = scroll_container.get_v_scroll_bar()
	var max_scroll : float = maxf(0.0, v_bar.max_value - v_bar.page)
	if max_scroll <= 0.0:
		return
	
	if scroll_tween == null or not scroll_tween.is_running():
		target_scroll = scroll.scroll_vertical
	
	target_scroll = clampf(target_scroll + delta, 0.0, max_scroll)
	
	if scroll_tween != null:
		scroll_tween.kill()
	
	scroll_tween = create_tween()
	scroll_tween.tween_property(scroll, "scroll_vertical", int(target_scroll), 0.2)\
	.set_ease(Tween.EASE_OUT)\
	. set_trans(Tween.TRANS_CUBIC)

func _input(event: InputEvent) -> void:
	
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if scroll.get_global_rect().has_point(scroll.get_global_mouse_position()):
				var dir: float = -1.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0
				smooth_scroll(dir * 100.0)
				get_viewport().set_input_as_handled()
				return
	
	if current_mode == Mode.TESTIMONY:
		if event.is_action_pressed("page_next"):
			change_page(1)
		elif event.is_action_pressed("page_prev"):
			change_page(-1)
		return
	
	if event.is_action_pressed("dialogue_proceed"):
		get_viewport().set_input_as_handled()
		
		if current_mode == Mode.TYPING_REACTION:
			if typewritter_tween != null:
				typewritter_tween.kill()
			text_label.visible_characters = -1
			current_mode = Mode.WAITING_PROCEED
	
		elif current_mode == Mode.WAITING_PROCEED:
			current_mode = Mode.TESTIMONY
			update_testimony_display()
