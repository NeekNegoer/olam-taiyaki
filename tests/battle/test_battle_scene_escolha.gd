# Testes escritos pelo Claude (UI da batalha, pedaço 3: escolher as habilidades na tela).
extends GutTest

const BATTLE_SCENE := preload("res://scenes/battle/battle_scene.tscn")

var cena
var b: Battle
var ben: Combatant
var leannah: Combatant


func before_each() -> void:
	cena = BATTLE_SCENE.instantiate()
	add_child_autofree(cena)
	b = cena.battle
	ben = b.allies[0]
	leannah = b.allies[1]


func _alvo_ligado(i: int) -> bool:
	return cena.clash_stage.fighters[b.enemies[i]].target_button.visible


func _escolher(quem: Combatant, i: int) -> void:
	cena._on_skill(quem, quem.skills[0])
	cena._on_enemy_clicked(b.enemies[i])


func test_uma_coluna_por_aliado() -> void:
	assert_eq(cena.skill_bar.get_child_count(), b.allies.size())


func test_atualizar_nao_duplica_as_colunas() -> void:
	cena.refresh()
	cena.refresh()
	assert_eq(cena.skill_bar.get_child_count(), b.allies.size())


func test_inimigo_so_e_clicavel_com_habilidade_escolhida() -> void:
	assert_false(_alvo_ligado(0))
	cena._on_skill(ben, ben.skills[0])
	assert_true(_alvo_ligado(0))
	assert_true(_alvo_ligado(1))


func test_clicar_de_novo_solta_a_habilidade() -> void:
	cena._on_skill(ben, ben.skills[0])
	cena._on_skill(ben, ben.skills[0])
	assert_null(cena.selected_skill)
	assert_false(_alvo_ligado(0))


func test_escolhe_em_qualquer_ordem_e_no_inimigo_certo() -> void:
	_escolher(leannah, 1)
	assert_eq(b.action_of(leannah).target, b.enemies[1])
	assert_null(b.action_of(ben))
	assert_null(cena.selected_skill, "depois do alvo, nada fica escolhido")
	assert_false(_alvo_ligado(0))


func test_clicar_na_habilidade_planejada_cancela() -> void:
	_escolher(ben, 0)
	cena._on_skill(ben, ben.skills[0])
	assert_null(b.action_of(ben))
	assert_null(cena.selected_skill)


func test_fight_so_liga_com_todos_prontos() -> void:
	assert_true(cena.fight_button.disabled)
	for i in b.allies.size():
		assert_true(cena.fight_button.disabled)
		_escolher(b.allies[i], i % b.enemies.size())
	assert_false(cena.fight_button.disabled)
	cena._on_skill(ben, ben.skills[0])
	assert_true(cena.fight_button.disabled)


func test_clicar_no_inimigo_sem_habilidade_nao_faz_nada() -> void:
	cena._on_enemy_clicked(b.enemies[0])
	assert_eq(b.actions.size(), b.enemies.size())
