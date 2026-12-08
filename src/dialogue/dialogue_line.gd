class_name DialogueLine
extends Resource

@export var speaker: Speaker
@export var text: String


static func make(p_speaker: Speaker, p_text: String) -> DialogueLine:
    var line := DialogueLine.new()
    line.speaker = p_speaker
    line.text = p_text
    return line
