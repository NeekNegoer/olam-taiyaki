class_name EnemyAI
extends RefCounted

static func choose(enemy: Combatant, allies: Array[Combatant], rng: RandomNumberGenerator) -> Action:
    var target : Combatant = null
    for a in allies:
        if a.is_down():
            continue
        if target == null or a.vigor < target.vigor:
            target = a
    if target == null or enemy.skills.is_empty():
        return null
    var skill := enemy.skills[rng.randi_range(0, enemy.skills.size() - 1)]
    return Action.make(enemy, skill, target)
