class_name IdentityEditor
extends Control

@onready var id_edit: LineEdit = %IdEdit
@onready var name_edit: LineEdit = %NameEdit
@onready var character_edit: LineEdit = %CharacterEdit
@onready var vigor_spin: SpinBox = %VigorSpin
@onready var abrir: Button = %Abrir
@onready var salvar: Button = %Salvar
@onready var novo: Button = %Novo
@onready var file_dialog: FileDialog = %FileDialog
@onready var file_label: Label = %FileLabel
@onready var skill_list: ItemList = %SkillList
@onready var skill_panel: VBoxContainer = %SkillPanel
@onready var skill_id_edit: LineEdit = %SkillIdEdit
@onready var skill_name_edit: LineEdit = %SkillNameEdit
@onready var skill_desc_edit: TextEdit = %SkillDescEdit
@onready var base_power_spin: SpinBox = %BasePowerSpin
@onready var spark_bonus_spin: SpinBox = %SparkBonusSpin
@onready var stone_option: OptionButton = %StoneOption
@onready var pair_option: OptionButton = %PairOption
@onready var dark_check: CheckBox = %DarkCheck
@onready var tabs: TabContainer = %TabContainer

const SKILLS_DIR := "res://data/skills/"


var identity: IdentityData
var path := ""
var skill: SkillData = null
var skill_index := -1
var skills: Array[SkillData] = []



func _ready() -> void:
	for nome in SkillData.Stone.keys():
		stone_option.add_item(nome.capitalize())
	for nome in Virtue.Pair.keys():
		pair_option.add_item(nome.capitalize())
	abrir.pressed.connect(_on_abrir)
	salvar.pressed.connect(_on_salvar)
	novo.pressed.connect(_on_novo)
	file_dialog.file_selected.connect(_on_file_selected)
	id_edit.text_changed.connect(_on_id_change)
	name_edit.text_changed.connect(_on_name_change)
	character_edit.text_changed.connect(_on_character_change)
	vigor_spin.value_changed.connect(_on_vigor_change)
	skill_list.item_selected.connect(select_skill)
	skill_id_edit.text_changed.connect(_on_skill_id_change)
	skill_name_edit.text_changed.connect(_on_skill_name_change)
	skill_desc_edit.text_changed.connect(_on_skill_desc_change)
	base_power_spin.value_changed.connect(_on_base_power_change)
	spark_bonus_spin.value_changed.connect(_on_spark_bonus_change)
	stone_option.item_selected.connect(_on_stone_change)
	pair_option.item_selected.connect(_on_pair_change)
	dark_check.toggled.connect(_on_dark_change)
	tabs.tab_changed.connect(_on_tab_change)
	_load_skills()
	_fill_skill_list()
	new_identity()
	_on_tab_change(0)
	
	

func new_identity() -> void:
	identity = IdentityData.new()
	path = ""
	_fill()


func open(p: String) -> void:
	identity = load(p).duplicate(true)
	path = p
	_fill()


func save(p: String) -> Error:
	path = p
	var err := ResourceSaver.save(identity, p)
	if err == OK:
		file_label.text = "Saved: " + p
	elif err != OK:
		file_label.text = "Error saving"
	return err


func _fill() -> void:
	id_edit.text = identity.id
	name_edit.text = identity.display_name
	character_edit.text = identity.character
	vigor_spin.value = identity.max_vigor
	_update_file_label()


func _on_id_change(t: String) -> void:
	identity.id = StringName(t)


func _on_name_change(t: String) -> void:
	identity.display_name = t


func _on_character_change(t: String) -> void:
	identity.character = StringName(t)


func _on_vigor_change(v: float) -> void:
	identity.max_vigor = int(v)


func _on_salvar() -> void:
	if _on_skills_tab():
		save_skill()
		return
	if identity.id == "":
		file_label.text = "Identity ID cannot be empty"
		return
	if path == "":
		file_dialog.root_subfolder = "data/identities"
		file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
		file_dialog.popup_centered_ratio(0.6)
	else:
		save(path)


func _on_file_selected(p: String) -> void:
	if _on_skills_tab():
		select_skill_by_path(p)
	#elif _on_identity_tab():
	else:
		if file_dialog.file_mode == FileDialog.FILE_MODE_OPEN_FILE:
			open(p)
		else:
			save(p)


func _fill_skill_list() -> void:
	skill_list.clear()
	for s in skills:
		skill_list.add_item(s.display_name)
	if skills.is_empty():
		skill = null
		skill_index = -1
		skill_panel.visible = false
	else:
		skill_list.select(0)
		select_skill(0)


func select_skill(i: int) -> void:
	skill_index = i
	skill = skills[i]
	skill_panel.visible = true
	skill_id_edit.text = skill.id
	skill_name_edit.text = skill.display_name
	skill_desc_edit.text = skill.description
	base_power_spin.value = skill.base_power
	spark_bonus_spin.value = skill.spark_bonus
	stone_option.selected = int(skill.stone)
	pair_option.selected = int(skill.pair)
	dark_check.button_pressed = skill.dark
	_update_file_label()


func _on_skill_id_change(t: String) -> void:
	if skill == null:
		return
	skill.id = StringName(t)


func _on_skill_name_change(t: String) -> void:
	if skill == null:
		return
	skill.display_name = t
	skill_list.set_item_text(skill_index, t)


func _on_skill_desc_change() -> void:
	if skill == null:
		return
	skill.description = skill_desc_edit.text


func _on_base_power_change(v: float) -> void:
	if skill == null:
		return
	skill.base_power = int(v)


func _on_spark_bonus_change(v: float) -> void:
	if skill == null:
		return
	skill.spark_bonus = int(v)


func _on_stone_change(i: int) -> void:
	if skill == null:
		return
	skill.stone = SkillData.Stone.values()[i]

func _on_pair_change(i: int) -> void:
	if skill == null:
		return
	skill.pair = Virtue.Pair.values()[i]


func _on_dark_change(on: bool) -> void:
	if skill == null:
		return
	skill.dark = on


func save_skill() -> void:
	if skill == null:
		return
	var skillpath := skill.resource_path
	ResourceSaver.save(skill, skillpath)
	file_label.text = "Saved: " + skillpath


func add_skill() -> void:
	var id := "new_skill"
	var n := 2
	while FileAccess.file_exists(SKILLS_DIR + id + ".tres"):
		id = "new_skill_%d" % n
		n += 1
	var s := SkillData.make(StringName(id), 0, 1, 0, SkillData.Stone.RED)
	s.display_name = "New Skill"
	var skillpath := SKILLS_DIR + id + ".tres"
	ResourceSaver.save(s, skillpath)
	_load_skills()
	_fill_skill_list()
	select_skill_by_path(skillpath)
	

func _load_skills() -> void:
	skills.clear()
	for nome in DirAccess.get_files_at(SKILLS_DIR):
		if nome.ends_with(".tres"):
			var s : SkillData = load(SKILLS_DIR + nome)
			skills.append(s)


func _on_skills_tab() -> bool:
	var tab := tabs.get_current_tab_control()
	if tab.name != "Skills":
		return false
	else:
		return true


func _on_tab_change(_i: int) -> void:
	if _on_skills_tab():
		salvar.text = "Save Skill"
	# elif _on_identity_tab():
	else:
		salvar.text = "Save Identity"
	#elif _on_virtues_tab():
	#	salvar.text = "Save Virtues"
	_update_file_label()


func _on_identity_tab() -> bool:
	var tab := tabs.get_current_tab_control()
	if tab.name != "Identity":
		return false
	else:
		return true


#func _on_virtues_tab() -> bool:
	#if tab.name != "Virtues":
	#	return false
	#else:
	#	return true


func _on_novo() -> void:
	if _on_skills_tab():
		add_skill()
	elif _on_identity_tab():
		new_identity()
	#elif _on_virtues_tab():
	#	new_virtue()


func _on_abrir() -> void:
	if _on_skills_tab():
		file_dialog.root_subfolder = "data/skills"
		file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		file_dialog.popup_centered_ratio(0.6)
	elif _on_identity_tab():
		file_dialog.root_subfolder = "data/identities"
		file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		file_dialog.popup_centered_ratio(0.6)
	#elif _on_virtues_tab():
	#	file_dialog.root_subfolder = "data/virtues"
	#	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	#	file_dialog.popup_centered_ratio(0.6)

func select_skill_by_path(p: String) -> void:
		for i in skills.size():
			if skills[i].resource_path == p:
				skill_list.select(i)
				select_skill(i)
		_update_file_label()


func _update_file_label() -> void:
	if _on_skills_tab():
		if skill == null:
			file_label.text = ""
		else:
			file_label.text = skill.resource_path
	# elif _on_identity_tab():
	else:
		if path == "":
			file_label.text = "(new)"
		else:
			file_label.text = path
	
