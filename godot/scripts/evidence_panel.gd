class_name EvidencePanel
extends Button

signal clicked(panel: EvidencePanel)
signal hovered(panel: EvidencePanel)
signal unhovered(panel: EvidencePanel)

@onready var texture_rect: TextureRect = $TextureRect

var data: EvidenceData


func _ready() -> void:
	texture_rect.texture = icon
	if not pressed.is_connected(_on_pressed):
		pressed.connect(_on_pressed)
	mouse_entered.connect(func(): hovered.emit(self))
	mouse_exited.connect(func(): unhovered.emit(self))
	_refresh_panel()

func setup(new_data: EvidenceData) -> void:
	data = new_data
	_refresh_panel() 


func _refresh_panel() -> void:
	if data == null:
		return
	if texture_rect != null:
		texture_rect.texture = data.icon
	set_selected(false)

func set_selected(is_selected: bool) -> void:
	modulate = Color("b0befaff") if is_selected else Color.WHITE

func _on_pressed() -> void:
	clicked.emit(self)
	print("pressed")
