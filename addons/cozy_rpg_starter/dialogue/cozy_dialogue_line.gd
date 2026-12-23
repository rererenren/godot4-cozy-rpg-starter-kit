class_name CozyDialogueLine
extends Resource
## Single line entry for CozyDialogueBox (supports BBCode, portraits, and choices).

@export var speaker_name: String = "Villager"
@export_multiline var text: String = ""
@export var portrait: Texture2D
@export var choices: PackedStringArray = PackedStringArray()
@export_range(0.5, 2.0, 0.05) var voice_pitch: float = 1.0


static func create(
	p_speaker: String,
	p_text: String,
	p_choices: PackedStringArray = PackedStringArray(),
	p_portrait: Texture2D = null,
	p_pitch: float = 1.0
) -> CozyDialogueLine:
	var line := CozyDialogueLine.new()
	line.speaker_name = p_speaker
	line.text = p_text
	line.choices = p_choices
	line.portrait = p_portrait
	line.voice_pitch = p_pitch
	return line
