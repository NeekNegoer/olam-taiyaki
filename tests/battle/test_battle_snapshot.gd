# Testes escritos pelo Claude (UI da batalha, pedaço 1: a foto da batalha em cada evento).
extends GutTest


func _skill(id: StringName, poder: int) -> SkillData:
	return SkillData.make(id, poder, 1, 0, SkillData.Stone.RED)


func _batalha(vigor_inimigo: int) -> Battle:
	var ben := Combatant.new("Ben", 60, [_skill(&"corte", 10)] as Array[SkillData])
	var tzizah := Combatant.new("Tzizah", 60, [_skill(&"flecha", 10)] as Array[SkillData])
	var sombra := Combatant.new("Shadow", vigor_inimigo, [_skill(&"tentar", 0)] as Array[SkillData])
	return Battle.new([ben, tzizah] as Array[Combatant], [sombra] as Array[Combatant])


func test_foto_tem_todo_mundo() -> void:
	var b := _batalha(60)
	var foto := b.snapshot()
	assert_eq(foto.size(), 3)
	assert_eq(foto[b.allies[0]]["vigor"], 60)
	assert_eq(foto[b.allies[0]]["light"], 0)
	assert_false(foto[b.allies[0]]["down"])


func test_foto_nao_muda_depois() -> void:
	var b := _batalha(60)
	var foto := b.snapshot()
	b.enemies[0].take_damage(25)
	assert_eq(foto[b.enemies[0]]["vigor"], 60, "a foto guarda o valor daquela hora")


func test_cada_evento_tem_o_vigor_daquela_hora() -> void:
	var b := _batalha(60)
	var sombra := b.enemies[0]
	b.plan(Action.make(b.allies[0], b.allies[0].skills[0], sombra))
	b.plan(Action.make(b.allies[1], b.allies[1].skills[0], sombra))
	var eventos := b.resolve_round()
	assert_eq(eventos.size(), 2)
	assert_eq(eventos[0]["status"][sombra]["vigor"], 50)
	assert_eq(eventos[1]["status"][sombra]["vigor"], 40)


func test_so_cai_no_evento_em_que_caiu() -> void:
	var b := _batalha(20)
	var sombra := b.enemies[0]
	b.plan(Action.make(b.allies[0], b.allies[0].skills[0], sombra))
	b.plan(Action.make(b.allies[1], b.allies[1].skills[0], sombra))
	var eventos := b.resolve_round()
	assert_false(eventos[0]["status"][sombra]["down"])
	assert_true(eventos[1]["status"][sombra]["down"])


func test_numero_do_golpe_e_o_dano_de_verdade() -> void:
	var b := _batalha(60)
	var ben := b.allies[0]
	var sombra := b.enemies[0]
	sombra.type_resist[SparkData.DamageType.SLASH] = Resistance.Tier.WEAK
	b.plan(Action.make(ben, ben.skills[0], sombra))
	var evento: Dictionary = b.resolve_round()[0]
	assert_eq(evento["result"].hits[0], 15, "10 x 1.5: o palco mostra esse número")
	assert_eq(evento["damage"], 15)
