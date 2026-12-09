class_name Battle
extends RefCounted

enum State {ONGOING, WON, LOST}

var allies: Array[Combatant]
var enemies: Array[Combatant]
var field := Battlefield.new()
var rng := RandomNumberGenerator.new()
var actions: Array[Action] = []
var round_number: int = 1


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