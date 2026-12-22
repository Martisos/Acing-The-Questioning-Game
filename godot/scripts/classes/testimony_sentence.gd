class_name TestimonySentence
extends Resource

@export var parts: Array[TestimonyPart] = []

func get_bbcode_text(sentence_index: int) -> String:
	var result: String = ""
	for part_index in parts.size():
		var part: TestimonyPart = parts[part_index]
		if part == null:
			continue
		
		if part.clickable:
			result += "[url=%d:%d]%s[/url]" % [sentence_index, part_index, part.text]
		else:
			result += part.text
			
		if part_index < parts.size() - 1:
			result += " "
			
	return result
