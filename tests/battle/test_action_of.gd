# Testes escritos pelo Claude (Plano 5, Tarefa 1c: ação planejada de cada personagem).
extends GutTest


func _skill() -> SkillData:
	return SkillData.make(&"golpe", 5, 2, 2, SkillData.Stone.RED)


func _battle() -> Battle:
	var ben := Combatant.new("Ben", 20, [_skill()] as Array[SkillData])
	var sombra := Combatant.new("Sombra", 20, [_skill()] as Array[SkillData])
	return Battle.new([ben] as Array[Combatant], [sombra] as Array[Combatant])


func test_action_of_acha_a_acao_planejada():
	var b := _battle()
	var a := Action.make(b.enemies[0], b.enemies[0].skills[0], b.allies[0])
	b.plan(a)
	assert_eq(b.action_of(b.enemies[0]), a)


func test_action_of_sem_plano_e_null():
	var b := _battle()
	assert_null(b.action_of(b.enemies[0]))
