extends PanelContainer

@onready var content: RichTextLabel = $MarginContainer/Content

var opacity_tween: Tween = null

var title: String = "Evidence Title"
var description: String = "Evidence Description long long text so long omg long long"

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(func():
		if visible:
			update_position()
	)
	hide()

func _input(event: InputEvent) -> void:
	if visible and event is InputEventMouseMotion:
		update_position()

func update_position() -> void:
	var viewport_size: Vector2 = get_viewport_rect().size
	var pos: Vector2 = get_global_mouse_position() + Vector2(25, 0)
	var margin: float = 10.0
	
	pos.x = clampf(pos.x, margin, maxf(margin, viewport_size.x - size.x - margin))
	pos.y = clampf(pos.y, margin, maxf(margin, viewport_size.y - size.y - margin))
	global_position = pos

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
