# Testes escritos pelo Claude (Plano 6, Tarefa 4a: editor de identidades, abrir/novo/salvar e aba Dados).
extends GutTest

const SCENE := preload("res://scenes/tools/identity_editor.tscn")
const TMP := "user://teste_identidade.tres"

var editor: IdentityEditor


func before_each():
	editor = SCENE.instantiate()
	add_child_autofree(editor)


func after_each():
	if FileAccess.file_exists(TMP):
		DirAccess.remove_absolute(TMP)


func _ficha() -> IdentityData:
	var id := IdentityData.new()
	id.id = &"teste"
	id.display_name = "Teste"
	id.character = &"ben"
	id.max_vigor = 42
	return id


func test_comeca_com_identidade_nova():
	assert_not_null(editor.identity)
	assert_eq(editor.path, "")


func test_abrir_preenche_os_campos():
	ResourceSaver.save(_ficha(), TMP)
	editor.open(TMP)
	assert_eq(editor.path, TMP)
	assert_eq(editor.id_edit.text, "teste")
	assert_eq(editor.name_edit.text, "Teste")
	assert_eq(editor.character_edit.text, "ben")
	assert_eq(int(editor.vigor_spin.value), 42)


func test_mudar_o_campo_muda_a_identidade():
	editor.new_identity()
	editor.name_edit.text = "Ben"
	editor.name_edit.text_changed.emit("Ben")
	editor.vigor_spin.value = 60
	assert_eq(editor.identity.display_name, "Ben")
	assert_eq(editor.identity.max_vigor, 60)


func test_arquivo_nao_muda_antes_de_salvar():
	ResourceSaver.save(_ficha(), TMP)
	editor.open(TMP)
	editor.vigor_spin.value = 99
	var no_disco: IdentityData = ResourceLoader.load(TMP, "", ResourceLoader.CACHE_MODE_IGNORE)
	assert_eq(no_disco.max_vigor, 42, "só muda quando aperta Salvar")


func test_salvar_e_abrir_de_novo_volta_igual():
	editor.new_identity()
	editor.id_edit.text_changed.emit("novo_id")
	editor.name_edit.text_changed.emit("Novo")
	editor.vigor_spin.value = 123
	assert_eq(editor.save(TMP), OK)
	var lido: IdentityData = ResourceLoader.load(TMP, "", ResourceLoader.CACHE_MODE_IGNORE)
	assert_eq(lido.id, &"novo_id")
	assert_eq(lido.display_name, "Novo")
	assert_eq(lido.max_vigor, 123)
	assert_eq(editor.path, TMP)


func test_novo_limpa_o_caminho():
	ResourceSaver.save(_ficha(), TMP)
	editor.open(TMP)
	editor.new_identity()
	assert_eq(editor.path, "")
	assert_eq(editor.id_edit.text, "")
