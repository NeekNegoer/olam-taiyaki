# Testes escritos pelo Claude
extends GutTest


func _skill(id: String) -> SkillData:
	var s := SkillData.new()
	s.id = id
	return s


func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 42
	return r


func test_escolhe_uma_habilidade_do_inimigo():
	var a := _skill("a")
	var b := _skill("b")
	var enemy := Combatant.new("Sombra", 20, [a, b] as Array[SkillData])
	var ally := Combatant.new("Ben", 20, [_skill("x")] as Array[SkillData])
	var act := EnemyAI.choose(enemy, [ally] as Array[Combatant], _rng())
	assert_not_null(act)
	assert_eq(act.actor, enemy)
	assert_true(act.skill == a or act.skill == b)


func test_mira_o_aliado_com_menos_vigor():
	var enemy := Combatant.new("Sombra", 20, [_skill("a")] as Array[SkillData])
	var forte := Combatant.new("Ben", 20)
	var fraco := Combatant.new("Tzizah", 20)
	fraco.take_damage(12)
	var act := EnemyAI.choose(enemy, [forte, fraco] as Array[Combatant], _rng())
	assert_eq(act.target, fraco)


func test_ignora_aliado_apagado():
	var enemy := Combatant.new("Sombra", 20, [_skill("a")] as Array[SkillData])
	var apagado := Combatant.new("Ben", 20)
	apagado.take_damage(20)
	var vivo := Combatant.new("Tzizah", 20)
	var act := EnemyAI.choose(enemy, [apagado, vivo] as Array[Combatant], _rng())
	assert_eq(act.target, vivo)


func test_sem_alvo_vivo_devolve_null():
	var enemy := Combatant.new("Sombra", 20, [_skill("a")] as Array[SkillData])
	var apagado := Combatant.new("Ben", 20)
	apagado.take_damage(20)
	assert_null(EnemyAI.choose(enemy, [apagado] as Array[Combatant], _rng()))


func test_sorteio_usa_todas_as_habilidades():
	var a := _skill("a")
	var b := _skill("b")
	var enemy := Combatant.new("Sombra", 20, [a, b] as Array[SkillData])
	var ally := Combatant.new("Ben", 20)
	var rng := _rng()
	var vistas := {}
	for i in 50:
		vistas[EnemyAI.choose(enemy, [ally] as Array[Combatant], rng).skill] = true
	assert_eq(vistas.size(), 2)
