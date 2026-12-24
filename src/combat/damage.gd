class_name Damage
extends RefCounted


static func final(hit_power: int, skill: SkillData, target: Combatant, spark_index: int = 0) -> int:
    var faisca := skill.spark_at(spark_index)
    var mult := target.damage_mult(skill.pair) * target.type_mult(faisca.damage_type)
    return roundi(hit_power * mult)


static func preview_percent(skill: SkillData, target: Combatant) -> int:
    var mult := target.damage_mult(skill.pair)
    if skill.sparks > 0:
        var soma := 0.0
        for i in skill.sparks:
            soma += target.type_mult(skill.spark_at(i).damage_type)
        mult *= soma / skill.sparks
    return roundi((mult - 1.0) * 100)

