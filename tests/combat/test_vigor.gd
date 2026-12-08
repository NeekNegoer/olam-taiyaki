# Testes escritos pelo Claude (Plano 3, Tarefa 6: Vigor no lugar do HP).
# O Vigor é a única barra: dano e habilidade gastam, chegou a 0 = Apagado.
# Não tem descanso no meio: só volta com energia de fora (sol, morte de inimigos...)
# e reseta no fim da luta solta ou da trilha.
extends GutTest


func test_comeca_com_vigor_cheio() -> void:
	var c := Combatant.new("Ben", 20)
	assert_eq(c.max_vigor, 20)
	assert_eq(c.vigor, 20)


func test_dano_tira_vigor() -> void:
	var c := Combatant.new("Ben", 20)
	c.take_damage(7)
	assert_eq(c.vigor, 13)


func test_gastar_tira_vigor() -> void:
	var c := Combatant.new("Ben", 20)
	c.spend(5)
	assert_eq(c.vigor, 15)


func test_gastar_demais_apaga() -> void:
	var c := Combatant.new("Ben", 20)
	c.spend(25)
	assert_eq(c.vigor, 0)
	assert_true(c.is_down())


func test_ganhar_vigor_de_fora() -> void:
	var c := Combatant.new("Ben", 20)
	c.take_damage(10)
	c.gain(4)
	assert_eq(c.vigor, 14)


func test_ganhar_nao_passa_do_maximo() -> void:
	var c := Combatant.new("Ben", 20)
	c.take_damage(2)
	c.gain(50)
	assert_eq(c.vigor, 20)


func test_reset_no_fim_da_luta_ou_trilha() -> void:
	var c := Combatant.new("Ben", 20)
	c.take_damage(20)
	c.reset()
	assert_eq(c.vigor, 20)
	assert_false(c.is_down())
