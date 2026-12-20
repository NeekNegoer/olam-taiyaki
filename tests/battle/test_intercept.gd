# Testes escritos pelo Claude: mirar a ação de um inimigo sempre intercepta (vira clash).
extends GutTest

var corte: SkillData
var tentar: SkillData
var ben: Combatant
var tzizah: Combatant
var s1: Combatant
var s2: Combatant
var battle: Battle


func before_each() -> void:
	corte = SkillData.make(&"corte", 6, 3, 8, SkillData.Stone.RED)
	tentar = SkillData.make(&"tentar", 20, 3, -8, SkillData.Stone.BLACK)
	ben = Combatant.new("Ben", 60, [corte] as Array[SkillData])
	tzizah = Combatant.new("Tzizah", 60, [corte] as Array[SkillData])
	s1 = Combatant.new("Sombra", 60, [tentar] as Array[SkillData])
	s2 = Combatant.new("Sombra 2", 60, [tentar] as Array[SkillData])
	battle = Battle.new([ben, tzizah] as Array[Combatant], [s1, s2] as Array[Combatant])
	battle.rng.seed = 1
	# as duas Sombras miram o Ben
	battle.plan(Action.make(s1, tentar, ben))
	battle.plan(Action.make(s2, tentar, ben))


func test_mirar_puxa_o_ataque_do_inimigo() -> void:
	var acao_s2 := battle.action_of(s2)
	battle.plan(Action.aim(tzizah, corte, acao_s2))
	assert_eq(acao_s2.target, tzizah, "a Sombra 2 passa a atacar a Tzizah")


func test_tzizah_intercepta_e_vira_dois_clashes() -> void:
	battle.plan(Action.aim(ben, corte, battle.action_of(s1)))
	battle.plan(Action.aim(tzizah, corte, battle.action_of(s2)))
	var eventos := battle.resolve_round()
	assert_eq(eventos.size(), 2)
	for ev in eventos:
		assert_eq(ev["kind"], "clash")


func test_ben_nao_leva_golpe_da_sombra_interceptada() -> void:
	battle.plan(Action.aim(ben, corte, battle.action_of(s1)))
	battle.plan(Action.aim(tzizah, corte, battle.action_of(s2)))
	var eventos := battle.resolve_round()
	var golpes_no_ben := 0
	for ev in eventos:
		if ev["kind"] == "hit" and ev["target"] == ben:
			golpes_no_ben += 1
	assert_eq(golpes_no_ben, 0, "nenhum golpe direto no Ben")


func test_dois_aliados_na_mesma_acao_so_o_primeiro_intercepta() -> void:
	var acao_s1 := battle.action_of(s1)
	battle.plan(Action.aim(ben, corte, acao_s1))
	battle.plan(Action.aim(tzizah, corte, acao_s1))
	assert_eq(acao_s1.target, ben, "quem mirou primeiro fica com o ataque")
	var eventos := battle.resolve_round()
	var clashes := 0
	var golpes := 0
	for ev in eventos:
		if ev["kind"] == "clash":
			clashes += 1
		else:
			golpes += 1
	assert_eq(clashes, 1)
	assert_eq(golpes, 2, "Tzizah acerta direto e a Sombra 2 acerta o Ben")
