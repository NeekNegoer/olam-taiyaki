class_name Damage
extends RefCounted


static func final(hit_power: int, skill: SkillData, target: Combatant) -> int:
    return roundi(hit_power * target.damage_mult(skill.pair))


static func preview_percent(skill: SkillData, target: Combatant) -> int:
    var mult := target.damage_mult(skill.pair)
    return roundi((mult - 1.0) * 100)
