# Testes escritos pelo Claude (Plano 5, Tarefa 1a: partes do corpo).
# Ideia: o Combatant continua sendo o tronco (ou o corpo, pra quem tem uma parte só).
# Inimigos grandes ganham partes extras (BodyPart), cada uma com Vigor, resistências e habilidades.
extends GutTest


func _skill(id: StringName) -> SkillData:
	return SkillData.make(id, 5, 2, 2, SkillData.Stone.BLACK)


func _gigante() -> Combatant:
	var g := Combatant.new("Gigante", 40, [_skill(&"esmagar")] as Array[SkillData])
	var braco := BodyPart.new("Braço", 15, [_skill(&"agarrar")] as Array[SkillData])
	g.add_part(braco)
	return g


func test_parte_comeca_inteira():
	var p := BodyPart.new("Braço", 15)
	assert_eq(p.vigor, 15)
	assert_false(p.is_destroyed())


func test_parte_destruida_quando_vigor_zera():
	var p := BodyPart.new("Braço", 15)
	p.take_damage(20)
	assert_eq(p.vigor, 0)
	assert_true(p.is_destroyed())


func test_tronco_nao_passa_de_1_com_parte_inteira():
	var g := _gigante()
	g.take_damage(100)
	assert_eq(g.vigor, 1)
	assert_false(g.is_down())


func test_tronco_cai_depois_das_partes():
	var g := _gigante()
	g.parts[0].take_damage(15)
	g.take_damage(100)
	assert_eq(g.vigor, 0)
	assert_true(g.is_down())


func test_habilidades_da_parte_destruida_somem():
	var g := _gigante()
	assert_eq(g.usable_skills().size(), 2)
	g.parts[0].take_damage(15)
	assert_eq(g.usable_skills().size(), 1)
	assert_eq(g.usable_skills()[0].id, &"esmagar")


func test_inimigo_pequeno_continua_igual():
	var s := Combatant.new("Sombra", 20, [_skill(&"tentar")] as Array[SkillData])
	assert_eq(s.parts.size(), 0)
	s.take_damage(30)
	assert_true(s.is_down())
	assert_eq(s.usable_skills().size(), 1)


func test_reset_conserta_as_partes():
	var g := _gigante()
	g.parts[0].take_damage(15)
	g.reset()
	assert_false(g.parts[0].is_destroyed())
	assert_eq(g.parts[0].vigor, 15)
