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

const DEFEAT_LINE := "No... That is not how it happened..."


func _init(p_allies: Array[Combatant], p_enemies: Array[Combatant]) -> void:
    allies = p_allies
    enemies = p_enemies


func plan(action: Action) -> bool:
    if not action.actor.can_act():
        return false
    if action.target.is_down():
        return false
    if has_planned(action.actor):
        return false
    actions.append(action)
    if action.target_action != null and action.target_action.target_action == null:
        var inimiga := action.target_action
        inimiga.target = action.actor
        inimiga.target_action = action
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
    if Combatant.all_down(enemies):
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



func _apply(skill: SkillData, r: ClashResult, target: Combatant, part: BodyPart = null) -> int:
    var total := 0
    for h in r.hits:
        var damage := Damage.final(h, skill, target)
        if part != null and not part.is_destroyed():
            part.take_damage(damage)
        else:
            target.take_damage(damage)
        total += damage
    target.on_hit(skill)
    field.on_skill(skill)
    return total


func _hit(a: Action) -> Dictionary:
    var r := Clash.unopposed(a.skill, field.light_for(a.actor), rng)
    var parte: BodyPart = null
    if a.target_action != null:
        parte = a.target.part_of(a.target_action.skill)
    var dmg := _apply(a.skill, r, a.target, parte)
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
    var dmg := _apply(win.skill, r, lose.actor, parte)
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
    actions.clear()
    round_number += 1
    return results


func restart() -> void:
    for c in allies + enemies:
        c.reset()
    actions.clear()
    field.light = 0
    round_number = 1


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