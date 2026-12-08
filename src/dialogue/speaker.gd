class_name Speaker
extends Resource

@export var display_name: String
@export var portrait: Texture2D


static func make(p_name: String) -> Speaker:
    var s := Speaker.new()
    s.display_name = p_name
    return s
