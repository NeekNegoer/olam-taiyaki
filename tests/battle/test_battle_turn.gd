# Testes escritos pelo Claude
extends GutTest


func _skill() -> SkillData:
	return SkillData.make(&"corte", 3, 2, 1, SkillData.Stone.RED)


func _setup() -> Array:
	var ben := Combatant.new("Ben", 20, [_skill()] as Array[SkillData])
	var tzizah := Combatant.new("Tzizah", 20, [_skill()] as Array[SkillData])
	var sombra := Combatant.new("Sombra", 20, [_skill()] as Array[SkillData])
	var outra := Combatant.new("Outra", 20, [_skill()] as Array[SkillData])
	var b := Battle.new([ben, tzizah] as Array[Combatant], [sombra, outra] as Array[Combatant])
	b.rng.seed = 3
	return [b, ben, tzizah, sombra, outra]


func test_proximo_aliado_e_o_primeiro_da_lista():
	var s := _setup()
	var b: Battle = s[0]
	assert_eq(b.next_ally(), s[1])


func test_depois_de_planejar_vai_pro_proximo():
	var s := _setup()
	var b: Battle = s[0]
	b.plan(Action.make(s[1], _skill(), s[3]))
	assert_eq(b.next_ally(), s[2])


func test_pula_aliado_apagado():
	var s := _setup()
	var b: Battle = s[0]
	var ben: Combatant = s[1]
	ben.take_damage(20)
	assert_eq(b.next_ally(), s[2])


func test_sem_ninguem_pra_escolher_devolve_null():
	var s := _setup()
	var b: Battle = s[0]
	b.plan(Action.make(s[1], _skill(), s[3]))
	b.plan(Action.make(s[2], _skill(), s[3]))
	assert_null(b.next_ally())


func test_inimigos_planejam_sozinhos():
	var s := _setup()
	var b: Battle = s[0]
	b.plan_enemies()
	assert_true(b.has_planned(s[3]))
	assert_true(b.has_planned(s[4]))
	assert_eq(b.actions.size(), 2)


func test_inimigo_apagado_nao_planeja():
	var s := _setup()
	var b: Battle = s[0]
	var outra: Combatant = s[4]
	outra.take_damage(20)
	b.plan_enemies()
	assert_eq(b.actions.size(), 1)


func test_aliados_e_inimigos_planejados_fica_pronto():
	var s := _setup()
	var b: Battle = s[0]
	b.plan_enemies()
	b.plan(Action.make(s[1], _skill(), s[3]))
	b.plan(Action.make(s[2], _skill(), s[4]))
	assert_true(b.is_ready())
