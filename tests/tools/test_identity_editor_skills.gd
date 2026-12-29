# Testes escritos pelo Claude (Plano 6, Tarefa 4: aba Skills do editor, que lista a pasta data/skills).
extends GutTest

const EDITOR := preload("res://scenes/tools/identity_editor.tscn")
const TAB_IDENTITY := 0
const TAB_SKILLS := 1

var editor
var antes: Array = []


func before_each() -> void:
	antes = Array(DirAccess.get_files_at("res://data/skills/"))
	editor = EDITOR.instantiate()
	add_child_autofree(editor)


# Apaga só o que o teste criou na pasta.
func after_each() -> void:
	for nome in DirAccess.get_files_at("res://data/skills/"):
		if not (nome in antes):
			DirAccess.remove_absolute("res://data/skills/" + nome)


func test_lista_tem_todas_as_habilidades_da_pasta() -> void:
	var total := 0
	for nome in antes:
		if nome.ends_with(".tres"):
			total += 1
	assert_eq(editor.skill_list.item_count, total)
	assert_eq(editor.skills.size(), total)


func test_clicar_mostra_os_dados() -> void:
	var i: int = editor.skills.size() - 1
	editor.select_skill(i)
	assert_eq(editor.skill, editor.skills[i])
	assert_eq(editor.skill_name_edit.text, editor.skills[i].display_name)
	assert_eq(int(editor.base_power_spin.value), editor.skills[i].base_power)


func test_nova_cria_o_arquivo_e_seleciona() -> void:
	var total: int = editor.skills.size()
	editor.add_skill()
	assert_eq(editor.skills.size(), total + 1)
	assert_true(FileAccess.file_exists(editor.skill.resource_path))
	assert_eq(editor.skill.display_name, "New Skill")


func test_duas_novas_nao_se_apagam() -> void:
	editor.add_skill()
	var primeira: String = editor.skill.resource_path
	editor.add_skill()
	assert_ne(editor.skill.resource_path, primeira)
	assert_true(FileAccess.file_exists(primeira))


func test_salvar_grava_no_arquivo() -> void:
	editor.add_skill()
	var caminho: String = editor.skill.resource_path
	editor.skill.base_power = 17
	editor.save_skill()
	var lida: SkillData = ResourceLoader.load(caminho, "", ResourceLoader.CACHE_MODE_IGNORE)
	assert_eq(lida.base_power, 17)


func test_botao_muda_com_a_aba() -> void:
	editor.tabs.current_tab = TAB_SKILLS
	assert_eq(editor.salvar.text, "Save Skill")
	editor.tabs.current_tab = TAB_IDENTITY
	assert_eq(editor.salvar.text, "Save Identity")


func test_nome_do_arquivo_muda_com_a_aba() -> void:
	editor.tabs.current_tab = TAB_SKILLS
	assert_eq(editor.file_label.text, editor.skill.resource_path)
	editor.tabs.current_tab = TAB_IDENTITY
	assert_eq(editor.file_label.text, "(new)")
