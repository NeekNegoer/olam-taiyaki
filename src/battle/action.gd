class_name Action
extends RefCounted

var actor: Combatant
var skill: SkillData
var target: Combatant


static func make(p_actor: Combatant, p_skill: SkillData, p_target: Combatant) -> Action:
    var a := Action.new()
    a.actor = p_actor
    a.skill = p_skill
    a.target = p_target
    return a