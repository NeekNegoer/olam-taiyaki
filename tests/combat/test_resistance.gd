# Testes escritos pelo Claude (Plano 3, Tarefa 3: tabela de resistência).
extends GutTest


func test_multiplicadores_das_faixas() -> void:
	assert_eq(Resistance.MULT[Resistance.Tier.FATAL], 2.0)
	assert_eq(Resistance.MULT[Resistance.Tier.WEAK], 1.5)
	assert_eq(Resistance.MULT[Resistance.Tier.NORMAL], 1.0)
	assert_eq(Resistance.MULT[Resistance.Tier.RESISTANT], 0.5)
	assert_eq(Resistance.MULT[Resistance.Tier.STURDY], 0.25)
	assert_eq(Resistance.MULT[Resistance.Tier.IMMUNE], 0.0)


func test_sem_tabela_tudo_e_normal() -> void:
	var c := Combatant.new("Ben", 20)
	for p in Virtue.Pair.values():
		assert_eq(c.damage_mult(p), 1.0)


func test_tabela_muda_o_multiplicador() -> void:
	var c := Combatant.new("Ben", 20)
	c.resist[Virtue.Pair.PATIENCE] = Resistance.Tier.WEAK
	c.resist[Virtue.Pair.HUMILITY] = Resistance.Tier.IMMUNE
	assert_eq(c.damage_mult(Virtue.Pair.PATIENCE), 1.5)
	assert_eq(c.damage_mult(Virtue.Pair.HUMILITY), 0.0)
	# O que não está na tabela continua normal.
	assert_eq(c.damage_mult(Virtue.Pair.CHARITY), 1.0)


func test_cada_personagem_tem_sua_tabela() -> void:
	var ben := Combatant.new("Ben", 20)
	var leannah := Combatant.new("Leannah", 20)
	ben.resist[Virtue.Pair.CHARITY] = Resistance.Tier.FATAL
	assert_eq(ben.damage_mult(Virtue.Pair.CHARITY), 2.0)
	assert_eq(leannah.damage_mult(Virtue.Pair.CHARITY), 1.0)
