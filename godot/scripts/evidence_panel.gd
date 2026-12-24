class_name EvidencePanel
extends Button

signal clicked(panel: EvidencePanel)

@onready var texture_rect: TextureRect = $TextureRect

var data: EvidenceData


func _ready() -> void:
	texture_rect.texture = icon

func setup(new_data: EvidenceData) -> void:
	data = new_data
	_refresh_panel() 


func _refresh_panel() -> void:
	tooltip_text = data.title + "\n" + data.description
	if texture_rect != null:
		texture_rect.texture = data.icon
	set_selected(false)

func set_selected(is_selected: bool) -> void:
	modulate = Color("b0befaff") if data.is_selected else Color.WHITE

func _on_pressed() -> void:
	clicked.emit(self)
	print("pressed")
