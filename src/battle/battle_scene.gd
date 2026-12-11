class_name BattleScene
extends Control

@onready var clash_stage: ClashStage = $Stage
@onready var field_label: Label = %FieldLabel
@onready var ally_list: VBoxContainer = %AllyList
@onready var enemy_list: VBoxContainer = %EnemyList
@onready var info_label: Label = %InfoLabel
@onready var skill_bar: HBoxContainer = %SkillBar
@onready var target_bar: HBoxContainer = %TargetBar

var battle: Battle


func _ready() -> void:
    var corte := SkillData.make(&"corte_rapido", 6, 3, 8, SkillData.Stone.RED)
    corte.display_name = "Corte Rápido"
    var tentar := SkillData.make(&"tentar", 20, 3, -8, SkillData.Stone.BLACK)
    tentar.display_name = "Tentar"
    var ben := Combatant.new("Ben", 20, [corte]as Array[SkillData])
    var tzizah := Combatant.new("Tzizah", 20, [corte]as Array[SkillData])
    var sombra1 := Combatant.new("Sombra", 20, [tentar]as Array[SkillData])
    var sombra2 := Combatant.new("Sombra 2", 20, [tentar]as Array[SkillData])
    battle = Battle.new([ben, tzizah]as Array[Combatant], [sombra1, sombra2]as Array[Combatant])
    battle.rng.randomize()
    refresh()


func refresh() -> void:
    for n in ally_list.get_children():
        n.queue_free()
    for n in enemy_list.get_children():
        n.queue_free()
    for c in battle.allies:
        var l := Label.new()
        l.text = status_text(c)
        ally_list.add_child(l)  
    for c in battle.enemies:
        var l := Label.new()
        l.text = status_text(c)
        enemy_list.add_child(l)
        l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    field_label.text = "Luz do campo: %d" % battle.field.light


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


