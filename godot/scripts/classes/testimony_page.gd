class_name TestimonyPage
extends Resource

enum Emotion { NORMAL, STRESSING }

@export var emotion: Emotion = Emotion.NORMAL
@export var sentences: Array[TestimonySentence] = []


func get_bbcode_text(separate_with_newline: bool = false) -> String:
	var lines: Array[String] = []
	for i in sentences.size():
		var sentence: TestimonySentence = sentences[i]
		if sentence != null:
			lines.append(sentence.get_bbcode_text(i))
	
	var separator:String = "\n" if separate_with_newline else " "
	return separator.join(lines)
