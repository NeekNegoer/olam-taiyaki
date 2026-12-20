class_name BattleScene
extends Control

@onready var clash_stage: ClashStage = $Stage
@onready var field_label: Label = %FieldLabel
@onready var ally_list: VBoxContainer = %AllyList
@onready var enemy_list: VBoxContainer = %EnemyList
@onready var info_label: Label = %InfoLabel
@onready var skill_bar: HBoxContainer = %SkillBar
@onready var target_bar: HBoxContainer = %TargetBar
@onready var how_to_play: PanelContainer = %HowToPlay
@onready var help_button: Button = %HelpButton
@onready var startbutton: Button = %StartButton

var battle: Battle


func _ready() -> void:
	var corte := SkillData.make(&"corte_rapido", 6, 3, 8, SkillData.Stone.RED)
	corte.display_name = "Quick Slash"
	var tentar := SkillData.make(&"tentar", 20, 3, -8, SkillData.Stone.BLACK)
	tentar.display_name = "Tempt"
	var ben := Combatant.new("Ben", 60, [corte]as Array[SkillData])
	ben.frames = preload("res://assets/art/combat/characters/Ben/ben_frames.tres")
	var tzizah := Combatant.new("Tzizah", 60, [corte]as Array[SkillData])
	var sombra1 := Combatant.new("Sombra", 60, [tentar]as Array[SkillData])
	var sombra2 := Combatant.new("Sombra 2", 60, [tentar]as Array[SkillData])
	battle = Battle.new([ben, tzizah]as Array[Combatant], [sombra1, sombra2]as Array[Combatant])
	battle.rng.randomize()
	refresh()
	_start_round()
	how_to_play.visible = true
	help_button.pressed.connect(_on_help_pressed)
	startbutton.pressed.connect(_on_start_pressed)
	clash_stage.fighter_a.bind(ben)
	clash_stage.fighter_b.bind(sombra1)


func _on_help_pressed() -> void:
	how_to_play.visible = true


func _on_start_pressed() -> void:
	how_to_play.visible = false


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
		var acao := battle.action_of(c)
		if acao != null:
			l.text += "  -> %s  on %s" % [acao.skill.display_name, acao.target.display_name]
		enemy_list.add_child(l)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	field_label.text = "Field Light: %d" % battle.field.light


func _clear(box: Node) -> void:
	for n in box.get_children():
		n.queue_free()


func _run_round() -> void:
	info_label.text = "Round %d" % battle.round_number
	var events := battle.resolve_round()
	for e in events:
		await clash_stage.play_event(e, battle.allies)
		refresh()
	var st := battle.finish()
	refresh()
	if st == Battle.State.WON:
		info_label.text = "Victory!"
	elif st == Battle.State.LOST:
		info_label.text = Battle.DEFEAT_LINE
		await get_tree().create_timer(2).timeout
		_start_round()
	else:
		_start_round()


func start_turn() -> void:
	var ally := battle.next_ally()
	_clear(skill_bar)
	_clear(target_bar)
	if ally == null:
		_run_round()
		return
	info_label.text = "%s's turn" % ally.display_name
	for s in ally.skills:
		var b := Button.new()
		b.text = s.display_name
		b.pressed.connect(_on_skill.bind(ally, s))
		skill_bar.add_child(b)


func _on_skill(ally: Combatant, skill: SkillData) -> void:
	_clear(target_bar)
	for e in battle.enemies:
		var acao := battle.action_of(e)
		if acao == null:
			continue
		if e.is_down():
			continue
		var b := Button.new()
		b.text = target_text(skill, e) + ": " + acao.skill.display_name
		b.pressed.connect(_on_target.bind(ally, skill, acao))
		target_bar.add_child(b)


func _on_target(ally: Combatant, skill: SkillData, inimiga: Action) -> void:
	battle.plan(Action.aim(ally, skill, inimiga))
	refresh()
	start_turn()


func _start_round()  -> void:
	battle.plan_enemies()
	refresh()
	start_turn()


static func status_text(c: Combatant) -> String:
	var texto := "%s  Vigor %d/%d  Light %d" % [c.display_name, c.vigor, c.max_vigor, c.light]
	if c.is_down():
		texto += "  (Extinguished)"
	return texto


static func target_text(skill, target) -> String:
	var p := Damage.preview_percent(skill, target)
	if p == 0:
		return target.display_name
	if p > 0:
		return "%s (+%d%%)" % [target.display_name, p]
	else:
		return "%s (%d%%)" % [target.display_name, p]
