class_name TestimonyPart
extends Resource

@export_multiline var text: String = ""
@export var clickable: bool = true

@export_group("Contradiction")
@export var accepted_evidences: Array[EvidenceData] = []
@export_multiline var success_reaction: String = ""

@export var advance_testimony: bool = true
@export var unlock_evidence: EvidenceData


func is_evidence_correct(evidence: EvidenceData) -> bool:
	if evidence == null:
		return false
	for accepted in accepted_evidences:
		
		if accepted != null and (accepted == evidence or accepted.id == evidence.id):
			return true
	return false
