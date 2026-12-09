# Testes escritos pelo Claude (Plano 3, Tarefa 7: Apagado).
# Vigor 0 = Apagado: não age, não ganha Vigor de fora, só volta no reset
# (fim da luta solta ou da trilha). Todo mundo Apagado = derrota total.
extends GutTest


func test_com_vigor_pode_agir() -> void:
	var c := Combatant.new("Ben", 20)
	assert_false(c.is_down())
	assert_true(c.can_act())


func test_vigor_zero_apaga_e_nao_age() -> void:
	var c := Combatant.new("Ben", 20)
	c.take_damage(20)
	assert_true(c.is_down())
	assert_false(c.can_act())


func test_apagado_nao_ganha_vigor() -> void:
	var c := Combatant.new("Ben", 20)
	c.take_damage(20)
	c.gain(5)
	assert_eq(c.vigor, 0)
	assert_true(c.is_down())


func test_reset_traz_de_volta() -> void:
	var c := Combatant.new("Ben", 20)
	c.take_damage(20)
	c.reset()
	assert_true(c.can_act())


func test_derrota_total_so_com_todos_apagados() -> void:
	var ben := Combatant.new("Ben", 20)
	var leannah := Combatant.new("Leannah", 20)
	var time: Array[Combatant] = [ben, leannah]
	ben.take_damage(20)
	assert_false(Combatant.all_down(time))
	leannah.take_damage(20)
	assert_true(Combatant.all_down(time))
