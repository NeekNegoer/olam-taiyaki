class_name BodyPart
extends RefCounted

var display_name: String
var max_vigor: int
var vigor: int
var skills: Array[SkillData] = []
var resist: Dictionary



func _init(p_nome: String, p_vigor_max: int, p_habilidades: Array[SkillData] = []) -> void:
    display_name = p_nome
    max_vigor = p_vigor_max
    vigor = p_vigor_max
    skills = p_habilidades


func take_damage(amount:int) -> void:
    vigor = maxi(vigor - amount, 0)


func is_destroyed() -> bool:
    return vigor == 0

