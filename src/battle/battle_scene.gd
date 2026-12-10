class_name BattleScene
extends Control

static func status_text(c: Combatant) -> String:
    var texto := "%s  Vigor %d/%d  Luz %d" % [c.display_name, c.vigor, c.max_vigor, c.light]
    if c.is_down():
        texto += "  (Apagado)"
    return texto

static func target_text(skill, target) -> String:
    var p := Damage.preview_percent(skill, target)
    if p == 0:
        return target.display_name
    if p > 0:
        return "%s (+%d%%)" % [target.display_name, p]
    else:
        return "%s (%d%%)" % [target.display_name, p]