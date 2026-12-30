class_name FieldLightBar
extends ColorRect

@onready var fill: ColorRect = $Fill


func set_light(value: int) -> void:
	var middle := size.x / 2.0
	var width := middle * absi(value) / Battlefield.FIELD_MAX
	fill.size.x = width
	if value >= 0:
		fill.position.x = middle
		fill.color = Fighter.LIGHT_COLOR
	else:
		fill.position.x = middle - width
		fill.color = Fighter.SHADOW_COLOR