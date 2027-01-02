class_name BattleScene
extends Control

@onready var clash_stage: ClashStage = $Stage
@onready var field_label: Label = %FieldLabel
@onready var info_label: Label = %InfoLabel
@onready var skill_bar: HBoxContainer = %SkillBar
@onready var fight_button: Button = %FightButton
@onready var how_to_play: PanelContainer = %HowToPlay
@onready var help_button: Button = %HelpButton
@onready var startbutton: Button = %StartButton
@onready var field_bar: FieldLightBar = %FieldBar
@onready var wave_label: Label = %WaveLabel


const CARD_SCENE := preload("res://scenes/battle/skill_card.tscn")

var battle: Battle
var selected_ally: Combatant = null
var selected_skill: SkillData = null


func _ready() -> void:
	var ben := Combatant.from_identity(preload("res://data/identities/ben_aprendiz.tres"))
	var leannah := Combatant.from_identity(preload("res://data/identities/leannah_base.tres"))
	var adin := Combatant.from_identity(preload("res://data/identities/adin_base.tres"))
	battle = Battle.new([ben, leannah, adin]as Array[Combatant], _shadows(2))
	battle.add_wave(_shadows(3))
	battle.rng.randomize()
	clash_stage.setup(battle.allies, battle.enemies)
	refresh()
	_start_round()
	how_to_play.visible = true
	help_button.pressed.connect(_on_help_pressed)	
	startbutton.pressed.connect(_on_start_pressed)
	fight_button.pressed.connect(_run_round)
	_connect_enemies()


func _on_help_pressed() -> void:
	how_to_play.visible = true


func _on_start_pressed() -> void:
	how_to_play.visible = false


func refresh() -> void:
	clash_stage.clear_plans()
	for acao in battle.actions:
		clash_stage.show_plan(acao)
	field_label.text = "Field Light: %+d" % battle.field.light
	field_bar.set_light(battle.field.light)
	_build_skills()
	for e in battle.enemies:
		clash_stage.fighters[e].set_targetable(selected_skill != null and battle.action_of(e) != null)
		if selected_skill != null and battle.action_of(e) != null:
			clash_stage.fighters[e].target_button.text = weakness_text(selected_skill, e)
	fight_button.disabled = not battle.is_ready()
	wave_label.text = "Wave %d/%d" % [battle.wave_index + 1, battle.waves.size()]
	if selected_ally != null and selected_skill != null:
		info_label.text = "%s: choose an enemy" % selected_skill.display_name
	else:
		if battle.is_ready():
			info_label.text = "Ready!"
		else:
			info_label.text = "Choose a skill for each ally"

func _clear(box: Node) -> void:
	for n in box.get_children():
		box.remove_child(n)
		n.queue_free()


func _run_round() -> void:
	skill_bar.visible = false
	fight_button.visible = false
	info_label.text = "Round %d" % battle.round_number
	var events := battle.resolve_round()
	clash_stage.clear_plans()
	for e in events:
		await clash_stage.play_event(e)
	var st := battle.finish()
	if st == Battle.State.LOST:
		info_label.text = Battle.DEFEAT_LINE
		await get_tree().create_timer(2).timeout
		clash_stage.revive_all()
	if st == Battle.State.LOST or battle.next_wave():
		await clash_stage.enter_wave(battle.enemies)
		_connect_enemies()
	if st == Battle.State.WON:
		info_label.text = "Victory!"
	else:
		clash_stage.show_status(battle.snapshot())
		refresh()
		_start_round()
		



func _on_skill(ally: Combatant, skill: SkillData) -> void:
	var ja_estava: bool = battle.action_of(ally) != null and battle.action_of(ally).skill == skill or (selected_ally == ally and selected_skill == skill)
	battle.cancel(ally)
	if ja_estava:
		selected_ally = null
		selected_skill = null
	else:
		selected_ally = ally
		selected_skill = skill
	refresh()


func _start_round()  -> void:
	battle.plan_enemies()
	skill_bar.visible = true
	fight_button.visible = true
	refresh()


static func status_text(c: Combatant) -> String:
	var texto := "%s  Vigor %d/%d  Light %d" % [c.display_name, c.vigor, c.max_vigor, c.light]
	if c.is_down():
		texto += "  (Extinguished)"
	return texto



static func weakness_text(skill: SkillData, target: Combatant) -> String:
	var p := Damage.preview_percent(skill, target)
	if p == 0:
		return ""
	else:
		return "%+d%%" % p


func _build_skills() -> void:
	_clear(skill_bar)
	for ally in battle.allies:
		var ally_action := battle.action_of(ally)
		var column := VBoxContainer.new()
		skill_bar.add_child(column)
		skill_bar.move_child(column, 0)
		var label := Label.new()
		label.text = ally.display_name
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		column.add_child(label)
		for s in ally.skills:
			var b: SkillCard = CARD_SCENE.instantiate()
			b.disabled = not ally.can_act()
			b.button_pressed = ally_action != null and ally_action.skill == s or (selected_ally == ally and selected_skill == s)
			b.pressed.connect(_on_skill.bind(ally, s))
			column.add_child(b)
			b.setup(s)
	

func _on_enemy_clicked(enemy: Combatant) -> void:
	if selected_ally == null or selected_skill == null:
		return
	battle.plan(Action.aim(selected_ally, selected_skill, battle.action_of(enemy)))
	selected_ally = null
	selected_skill = null
	refresh()


func _shadows(count: int) -> Array[Combatant]:
	var sombras: Array[Combatant] = []
	for i in count:
		var s := Combatant.from_identity(preload("res://data/identities/sombra.tres"))
		s.display_name = "Shadow %d" % (i + 1)
		sombras.append(s)
	return sombras


func _connect_enemies() -> void:
	for e in battle.enemies:
		clash_stage.fighters[e].target_button.pressed.connect(_on_enemy_clicked.bind(e))