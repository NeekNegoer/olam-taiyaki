class_name Battlefield
extends RefCounted

const FIELD_MIN := -15
const FIELD_MAX := 15

var light: int = 0


func add_light(amount: int) -> void:
    light = clampi(light + amount, FIELD_MIN, FIELD_MAX)



func on_skill(skill: SkillData) -> void:
    add_light(skill.field_light)

func light_for(c: Combatant) -> int:
    var campo := -light if c.dark else light
    return clampi(c.light + campo, Sparks.LIGHT_MIN, Sparks.LIGHT_MAX)