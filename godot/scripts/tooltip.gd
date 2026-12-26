extends PanelContainer

@onready var content: RichTextLabel = $MarginContainer/Content

var opacity_tween: Tween = null

var title: String = "Evidence Title"
var description: String = "Evidence Description long long text so long omg long long"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func _input(event: InputEvent) -> void:
	if visible and event is InputEventMouseMotion:
		global_position = get_global_mouse_position() + Vector2(25, 0)

func change_evidence(new_title: String, new_desc: String) -> void:
	title = new_title
	description = new_desc
	content.text = "[b]%s[/b]\n%s" % [title, description]
	reset_size.call_deferred()

func toggle(on: bool) -> void:
	if on:
		global_position = get_global_mouse_position() + Vector2(25, 0)
		if not visible:
			modulate.a = 0.0
			show()
		tween_opacity(1.0)
	else:
		var tween := tween_opacity(0.0)
		tween.finished.connect(hide)

func tween_opacity(to: float) -> Tween:
	if opacity_tween != null:
		opacity_tween.kill()
	opacity_tween = create_tween()
	opacity_tween.tween_property(self, "modulate:a", to, 0.2)
	return opacity_tween
