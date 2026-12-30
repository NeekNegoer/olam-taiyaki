class_name SkillCard
extends Button

@onready var name_label: Label = $NameLabel
@onready var spark_row: Node2D = $SparkRow
@onready var power_label: Label = $PowerLabel

const SPARK_SCENE := preload("res://scenes/combat/spark_view.tscn")
const STONE_COLORS := {
	SkillData.Stone.RED: Color("#d64545"),
	SkillData.Stone.YELLOW: Color("#ffc34d"),
	SkillData.Stone.WHITE: Color("#f0f0f0"),
	SkillData.Stone.BLACK: Color("#7a5cb0")
}

func setup(skill: SkillData) -> void:
	name_label.text = skill.display_name
	power_label.text = "%d - %d" % [skill.worst_power(skill.sparks), skill.best_power(skill.sparks)]
	for i in skill.spark_data.size():
		var s := SPARK_SCENE.instantiate()
		spark_row.add_child(s)
		s.position.x = i * 22 - (skill.spark_data.size() -1) * 22 / 2.0
	for style in ["normal", "hover", "pressed", "hover_pressed"]:
		var box: StyleBoxFlat = get_theme_stylebox(style).duplicate()
		box.border_color = STONE_COLORS[skill.stone]
		add_theme_stylebox_override(style, box)