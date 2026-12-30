# Testes escritos pelo Claude (UI da batalha, pedaço 3: cancelar uma escolha).
extends GutTest

var ben: Combatant
var tzizah: Combatant
var sombra: Combatant
var b: Battle


func _skill(id: StringName) -> SkillData:
	return SkillData.make(id, 5, 2, 3, SkillData.Stone.RED)


func before_each() -> void:
	ben = Combatant.new("Ben", 60, [_skill(&"a")] as Array[SkillData])
	tzizah = Combatant.new("Tzizah", 60, [_skill(&"b")] as Array[SkillData])
	sombra = Combatant.new("Shadow", 60, [_skill(&"c")] as Array[SkillData])
	b = Battle.new([ben, tzizah] as Array[Combatant], [sombra] as Array[Combatant])
	b.plan(Action.make(sombra, sombra.skills[0], ben))


func _mirar(quem: Combatant) -> void:
	b.plan(Action.aim(quem, quem.skills[0], b.action_of(sombra)))


func test_cancelar_tira_a_acao() -> void:
	_mirar(tzizah)
	b.cancel(tzizah)
	assert_null(b.action_of(tzizah))
	assert_false(b.has_planned(tzizah))


func test_cancelar_devolve_o_alvo_do_inimigo() -> void:
	_mirar(tzizah)
	assert_eq(b.action_of(sombra).target, tzizah)
	b.cancel(tzizah)
	assert_eq(b.action_of(sombra).target, ben)
	assert_null(b.action_of(sombra).target_action)


func test_depois_de_cancelar_da_pra_escolher_de_novo() -> void:
	_mirar(tzizah)
	b.cancel(tzizah)
	_mirar(tzizah)
	assert_true(b.action_of(tzizah).is_clash())


func test_quem_tambem_mirava_vira_o_clash() -> void:
	_mirar(tzizah)
	_mirar(ben)
	assert_false(b.action_of(ben).is_clash())
	b.cancel(tzizah)
	assert_true(b.action_of(ben).is_clash())
	assert_eq(b.action_of(sombra).target, ben)
	b.cancel(ben)
	assert_eq(b.action_of(sombra).target, ben, "o alvo do comeco era o Ben")
	assert_null(b.action_of(sombra).target_action)


func test_cancelar_quem_nao_e_o_clash_nao_mexe_no_inimigo() -> void:
	_mirar(tzizah)
	_mirar(ben)
	b.cancel(ben)
	assert_eq(b.action_of(sombra).target, tzizah)
	assert_true(b.action_of(tzizah).is_clash())


func test_cancelar_sem_acao_nao_quebra() -> void:
	b.cancel(ben)
	assert_eq(b.actions.size(), 1)
