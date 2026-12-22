class_name CharacterData
extends Resource

@export var id: String = ""
@export var display_name: String = ""

@export_group("Sprites")
@export var sprite_normal: Texture2D
@export var sprite_stressing: Texture2D
#--TODO: more --


@export_group("Testimonies")
@export_multiline var wrong_evidence_lines: Array[String] = []

@export var testimonies: Array[TestimonyData] = []

func get_sprite(emotion: TestimonyPage.Emotion) -> Texture2D:
	match emotion:
		TestimonyPage.Emotion.STRESSING:
			return sprite_stressing if sprite_stressing else sprite_stressing
		_:
			return sprite_normal

func get_random_wrong_line() -> String:
	if wrong_evidence_lines.size() > 0:
		return wrong_evidence_lines.pick_random()
	return "..."
