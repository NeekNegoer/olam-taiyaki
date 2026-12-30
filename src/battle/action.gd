class_name Action
extends RefCounted

var actor: Combatant
var skill: SkillData
var target: Combatant
var target_action: Action = null
var original_target: Combatant = null


static func make(p_actor: Combatant, p_skill: SkillData, p_target: Combatant) -> Action:
	var a := Action.new()
	a.actor = p_actor
	a.skill = p_skill
	a.target = p_target
	return a



static func aim(p_actor: Combatant, p_skill: SkillData, p_target_action: Action) -> Action:
	var a := Action.new()
	a.actor = p_actor
	a.skill = p_skill
	a.target_action = p_target_action
	a.target = p_target_action.actor
	return a


func is_clash() -> bool:
	if target_action != null and target_action.target_action == self:
		return true
	return false