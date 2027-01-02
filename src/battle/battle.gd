class_name Battle
extends RefCounted

enum State {ONGOING, WON, LOST}

var allies: Array[Combatant]
var enemies: Array[Combatant]
var field := Battlefield.new()
var rng := RandomNumberGenerator.new()
var actions: Array[Action] = []
var round_number: int = 1
var standalone: bool = true
var waves: Array = []
var wave_index: int = 0



const DEFEAT_LINE := "No... That is not how it happened..."


func _init(p_allies: Array[Combatant], p_enemies: Array[Combatant]) -> void:
	allies = p_allies
	enemies = p_enemies
	waves = [enemies]


func plan(action: Action) -> bool:
	if not action.actor.can_act():
		return false
	if action.target.is_down():
		return false
	if has_planned(action.actor):
		return false
	actions.append(action)
	_intercept(action)
	return true


func has_planned(actor: Combatant) -> bool:
	for a in actions:
		if a.actor == actor:
			return true
	return false


func is_ready() -> bool:
	for c in allies + enemies:
		if c.can_act() and not has_planned(c):
			return false
	return true


func state() -> State:
	if Combatant.all_down(enemies) and not has_next_wave():
		return State.WON
	if Combatant.all_down(allies):
		return State.LOST
	return State.ONGOING

func _counter_of(a: Action) -> Action:
	if a.target_action != null:
		if a.target_action.target == a.actor:
			return a.target_action
		else:
			return null
	for b in actions:
		if b.actor == a.target and b.target == a.actor:
			return b
	return null


	
func _apply(actor: Combatant, skill: SkillData, r: ClashResult, target: Combatant, part: BodyPart = null) -> int:
	var total := 0
	for i in r.hits.size():
		var h := r.hits[i]
		var damage := Damage.final(h, skill, target, Battle.spark_index_for_hit(skill.sparks, r.hits.size(), i))
		if part != null and not part.is_destroyed():
			part.take_damage(damage)
		else:
			target.take_damage(damage)
		total += damage
		r.hits[i] = damage
	target.on_hit(skill)
	field.on_skill(skill)
	if not r.hit_lit.is_empty() and not r.hit_lit.has(false):
		actor.add_light(skill.light_all_lit * r.hit_lit.size())
	return total


func _hit(a: Action) -> Dictionary:
	var r := Clash.unopposed(a.skill, field.light_for(a.actor), rng)
	var parte: BodyPart = null
	if a.target_action != null:
		parte = a.target.part_of(a.target_action.skill)
	var dmg := _apply(a.actor, a.skill, r, a.target, parte)
	return {
		"kind": "hit",
		"actor": a.actor,
		"target": a.target,
		"skill": a.skill,
		"result": r,
		"damage": dmg,
		"target_part": parte
	}


func _clash(a: Action, b: Action) -> Dictionary:
	var r := Clash.resolve(a.skill, field.light_for(a.actor), b.skill, field.light_for(b.actor), rng)
	var win: Action = a if r.winner == 0 else b
	var lose: Action = b if r.winner == 0 else a
	win.actor.on_clash_won()
	lose.actor.on_clash_lost()
	var parte := lose.actor.part_of(lose.skill)
	var dmg := _apply(win.actor, win.skill, r, lose.actor, parte)
	return {
		"kind": "clash",
		"actor": win.actor,
		"target": lose.actor,
		"skill_a": a.skill,
		"skill_b": b.skill,
		"result": r,
		"damage": dmg,
		"target_part": parte
	}


func resolve_round() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	var done: Array[Action] = []
	for a in actions:
		if a in done:
			continue
		done.append(a)
		if not a.actor.can_act() or a.target.is_down():
			continue
		var counter := _counter_of(a)
		if counter != null:
			done.append(counter)
			results.append(_clash(a, counter))
		else:
			results.append(_hit(a))
		results[-1]["status"] = snapshot()
	actions.clear()
	round_number += 1
	return results


func restart() -> void:
	for c in allies:
		c.reset()
	for wave in waves:
		for c in wave:
			c.reset()
	actions.clear()
	field.light = 0
	round_number = 1
	wave_index = 0
	enemies = waves[0]


func finish() -> State:
	var st := state()
	if st == State.WON and standalone:
		for c in allies:
			c.reset()
		field.light = 0
	if st == State.LOST:
		restart()
	return st


func next_ally() -> Combatant:
	for c in allies:
		if c.can_act() and not has_planned(c):
			return c
	return null


func plan_enemies() -> void:
	for e in enemies:
		if e.can_act() and not has_planned(e):
			var action: Action = EnemyAI.choose(e, allies, rng)
			if action != null:
				plan(action)       


func action_of(c: Combatant) -> Action:
	for a in actions:
		if a.actor == c:
			return a
	return null



static func spark_index_for_hit(total_sparks: int, hits: int, i: int) -> int:
	return total_sparks - hits + i


func snapshot() -> Dictionary:
	var snap := {}
	for c in allies + enemies:
		snap[c] = {"vigor": c.vigor, "light": c.light, "down": c.is_down()}
	return snap



func _intercept(action: Action) -> void:
	var inimiga := action.target_action
	if inimiga == null or inimiga.target_action != null:
		return
	inimiga.original_target = inimiga.target
	inimiga.target = action.actor
	inimiga.target_action = action


func cancel(actor: Combatant) -> void:
	var acao := action_of(actor)
	if acao == null:
		return
	actions.erase(acao)
	if not acao.is_clash():
		return
	var inimiga := acao.target_action
	inimiga.target = inimiga.original_target
	inimiga.target_action = null
	for outra in actions:
		if outra.target_action == inimiga:
			_intercept(outra)
			return


func add_wave(wave: Array[Combatant]) -> void:
	waves.append(wave)

func next_wave() -> bool:
	if not has_next_wave() or not Combatant.all_down(enemies) or Combatant.all_down(allies):
		return false
	else:
		wave_index += 1
		enemies = waves[wave_index]
		actions.clear()
		return true
		

func has_next_wave() -> bool:
	return wave_index < waves.size() - 1