		# Testes escritos pelo Claude (Plano 6, Tarefa 4b parte 1: aba Habilidades, lista e campos).
extends GutTest

const SCENE := preload("res://scenes/tools/identity_editor.tscn")
const TMP_ID := "user://teste_editor_identidade.tres"
const TMP_SKILL := "user://teste_editor_skill.tres"

var editor: IdentityEditor


func before_each():
	editor = SCENE.instantiate()
	add_child_autofree(editor)


func after_each():
	for p in [TMP_ID, TMP_SKILL]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func _skill(id: StringName, nome: String) -> SkillData:
	var s := SkillData.make(id, 4, 2, 3, SkillData.Stone.YELLOW)
	s.display_name = nome
	s.pair = Virtue.Pair.PATIENCE
	return s


func _ficha_com_duas() -> IdentityData:
	var id := IdentityData.new()
	id.id = &"teste"
	id.skills = [_skill(&"cortar", "Cut"), _skill(&"bloquear", "Block")]
	return id


func test_opcoes_vem_dos_enums():
	assert_eq(editor.stone_option.item_count, SkillData.Stone.size())
	assert_eq(editor.pair_option.item_count, Virtue.Pair.size())


func test_identidade_nova_sem_habilidades_esconde_o_painel():
	editor.new_identity()
	assert_eq(editor.skill_list.item_count, 0)
	assert_false(editor.skill_panel.visible)


func test_abrir_lista_as_habilidades_e_seleciona_a_primeira():
	ResourceSaver.save(_ficha_com_duas(), TMP_ID)
	editor.open(TMP_ID)
	assert_eq(editor.skill_list.item_count, 2)
	assert_eq(editor.skill_list.get_item_text(1), "Block")
	assert_true(editor.skill_panel.visible)
	assert_eq(editor.skill.id, &"cortar")
	assert_eq(editor.skill_name_edit.text, "Cut")
	assert_eq(int(editor.base_power_spin.value), 4)
	assert_eq(editor.stone_option.selected, SkillData.Stone.YELLOW)
	assert_eq(editor.pair_option.selected, Virtue.Pair.PATIENCE)


func test_selecionar_outra_habilidade_troca_os_campos():
	ResourceSaver.save(_ficha_com_duas(), TMP_ID)
	editor.open(TMP_ID)
	editor.select_skill(1)
	assert_eq(editor.skill.id, &"bloquear")
	assert_eq(editor.skill_id_edit.text, "bloquear")


func test_mudar_campo_muda_a_habilidade_e_o_nome_na_lista():
	ResourceSaver.save(_ficha_com_duas(), TMP_ID)
	editor.open(TMP_ID)
	editor.skill_name_edit.text_changed.emit("Big Cut")
	editor.base_power_spin.value = 9
	editor.stone_option.item_selected.emit(SkillData.Stone.BLACK)
	assert_eq(editor.identity.skills[0].display_name, "Big Cut")
	assert_eq(editor.identity.skills[0].base_power, 9)
	assert_eq(editor.identity.skills[0].stone, SkillData.Stone.BLACK)
	assert_eq(editor.skill_list.get_item_text(0), "Big Cut")


func test_nova_habilidade_entra_no_fim_e_fica_selecionada():
	editor.new_identity()
	editor.add_skill()
	assert_eq(editor.identity.skills.size(), 1)
	assert_eq(editor.skill_list.item_count, 1)
	assert_eq(editor.skill, editor.identity.skills[0])
	assert_eq(editor.skill.sparks, 1, "nasce com uma faísca")


func test_remover_tira_a_selecionada():
	ResourceSaver.save(_ficha_com_duas(), TMP_ID)
	editor.open(TMP_ID)
	editor.select_skill(0)
	editor.remove_skill()
	assert_eq(editor.identity.skills.size(), 1)
	assert_eq(editor.identity.skills[0].id, &"bloquear")


func test_habilidade_de_arquivo_aparece_como_compartilhada():
	ResourceSaver.save(_skill(&"corte", "Quick Slash"), TMP_SKILL)
	editor.new_identity()
	editor.add_skill_from_file(TMP_SKILL)
	assert_eq(editor.identity.skills.size(), 1)
	assert_true(editor.shared_label.visible)
	editor.add_skill()
	assert_false(editor.shared_label.visible, "habilidade nova é própria")


func test_salvar_grava_tambem_a_habilidade_compartilhada():
	ResourceSaver.save(_skill(&"corte", "Quick Slash"), TMP_SKILL)
	editor.new_identity()
	editor.add_skill_from_file(TMP_SKILL)
	editor.base_power_spin.value = 11
	editor.save(TMP_ID)
	var lida: SkillData = ResourceLoader.load(TMP_SKILL, "", ResourceLoader.CACHE_MODE_IGNORE)
	assert_eq(lida.base_power, 11)
