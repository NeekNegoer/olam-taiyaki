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

var identity: IdentityData
var path := ""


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
	file_label.text = path
	if file_label.text == "":
		file_label.text = "(new)"


func _on_id_change(t: String) -> void:
	identity.id = StringName(t)


func _on_name_change(t: String) -> void:
	identity.display_name = t


func _on_character_change(t: String) -> void:
	identity.character = StringName(t)


func _on_vigor_change(v: float) -> void:
	identity.max_vigor = int(v)


func _on_abrir() -> void:
	file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_dialog.popup_centered_ratio(0.6)


func _on_salvar() -> void:
	if path == "":
		file_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
		file_dialog.popup_centered_ratio(0.6)
	else:
		save(path)


func _on_file_selected(p: String) -> void:
	if file_dialog.file_mode == FileDialog.FILE_MODE_OPEN_FILE:
		open(p)
	else:
		save(p)


func _ready() -> void:
	abrir.pressed.connect(_on_abrir)
	salvar.pressed.connect(_on_salvar)
	novo.pressed.connect(new_identity)
	file_dialog.file_selected.connect(_on_file_selected)
	id_edit.text_changed.connect(_on_id_change)
	name_edit.text_changed.connect(_on_name_change)
	character_edit.text_changed.connect(_on_character_change)
	vigor_spin.value_changed.connect(_on_vigor_change)
	new_identity()
	
