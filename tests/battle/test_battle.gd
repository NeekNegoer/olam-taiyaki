# Testes escritos pelo Claude (Plano 4, Tarefa 1: base da batalha).
# Cada um que pode agir planeja uma ação (habilidade + alvo) por rodada.
# Vitória: todos os inimigos Apagados. Derrota: todos os aliados Apagados.
extends GutTest

var skill := SkillData.make(&"golpe", 4, 3, 2, SkillData.Stone.RED)
var ben: Combatant
var leannah: Combatant
var sombra: Combatant
var battle: Battle


func before_each() -> void:
	ben = Combatant.new("Ben", 20, [skill] as Array[SkillData])
	leannah = Combatant.new("Leannah", 20, [skill] as Array[SkillData])
	sombra = Combatant.new("Sombra", 20, [skill] as Array[SkillData])
	sombra.dark = true
	battle = Battle.new([ben, leannah] as Array[Combatant], [sombra] as Array[Combatant])


func test_comeca_na_rodada_1_sem_acoes() -> void:
	assert_eq(battle.round_number, 1)
	assert_eq(battle.actions.size(), 0)
	assert_not_null(battle.field)
	assert_eq(battle.state(), Battle.State.ONGOING)


func test_acao_guarda_quem_o_que_e_em_quem() -> void:
	var a := Action.make(ben, skill, sombra)
	assert_eq(a.actor, ben)
	assert_eq(a.skill, skill)
	assert_eq(a.target, sombra)


func test_planejar_acao() -> void:
	assert_true(battle.plan(Action.make(ben, skill, sombra)))
	assert_true(battle.has_planned(ben))
	assert_false(battle.has_planned(leannah))


func test_nao_planeja_duas_vezes() -> void:
	battle.plan(Action.make(ben, skill, sombra))
	assert_false(battle.plan(Action.make(ben, skill, sombra)))
	assert_eq(battle.actions.size(), 1)


func test_apagado_nao_planeja() -> void:
	ben.take_damage(20)
	assert_false(battle.plan(Action.make(ben, skill, sombra)))


func test_nao_mira_quem_ja_apagou() -> void:
	sombra.take_damage(20)
	assert_false(battle.plan(Action.make(ben, skill, sombra)))


func test_pronto_quando_todos_que_podem_agir_planejaram() -> void:
	battle.plan(Action.make(ben, skill, sombra))
	battle.plan(Action.make(sombra, skill, ben))
	assert_false(battle.is_ready())
	battle.plan(Action.make(leannah, skill, sombra))
	assert_true(battle.is_ready())


func test_apagado_nao_atrasa_a_rodada() -> void:
	leannah.take_damage(20)
	battle.plan(Action.make(ben, skill, sombra))
	battle.plan(Action.make(sombra, skill, ben))
	assert_true(battle.is_ready())


func test_vitoria_com_todos_os_inimigos_apagados() -> void:
	sombra.take_damage(20)
	assert_eq(battle.state(), Battle.State.WON)


func test_derrota_com_todos_os_aliados_apagados() -> void:
	ben.take_damage(20)
	leannah.take_damage(20)
	assert_eq(battle.state(), Battle.State.LOST)
