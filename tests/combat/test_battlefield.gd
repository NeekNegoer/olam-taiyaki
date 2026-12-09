# Testes escritos pelo Claude (Plano 3, Tarefa 10: Luz do campo de batalha).
# O campo tem a própria Luz, que algumas habilidades e ults mudam. A chance das
# faíscas usa a Luz do personagem mais a do campo; pros inimigos da sombra, ao contrário.
extends GutTest


func test_campo_comeca_neutro() -> void:
	var f := Battlefield.new()
	assert_eq(f.light, 0)


func test_luz_do_campo_tem_limite() -> void:
	var f := Battlefield.new()
	f.add_light(500)
	assert_eq(f.light, Battlefield.FIELD_MAX)
	f.add_light(-500)
	assert_eq(f.light, Battlefield.FIELD_MIN)


func test_habilidade_muda_a_luz_do_campo() -> void:
	var f := Battlefield.new()
	var s := SkillData.make(&"aurora", 4, 3, 2, SkillData.Stone.WHITE)
	s.field_light = 10
	f.on_skill(s)
	assert_eq(f.light, 10)


func test_campo_claro_ajuda_quem_e_da_luz() -> void:
	var f := Battlefield.new()
	var ben := Combatant.new("Ben", 20)
	ben.add_light(5)
	f.add_light(10)
	assert_eq(f.light_for(ben), 15)


func test_campo_claro_atrapalha_inimigo_da_sombra() -> void:
	var f := Battlefield.new()
	var sombra := Combatant.new("Sombra", 20)
	sombra.dark = true
	sombra.add_light(5)
	f.add_light(10)
	assert_eq(f.light_for(sombra), -5)


func test_soma_respeita_o_limite_da_luz() -> void:
	var f := Battlefield.new()
	var ben := Combatant.new("Ben", 20)
	ben.add_light(Sparks.LIGHT_MAX)
	f.add_light(Battlefield.FIELD_MAX)
	assert_eq(f.light_for(ben), Sparks.LIGHT_MAX)
