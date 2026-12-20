# Testes escritos pelo Claude (Plano 5, Tarefa 1b: mirar a habilidade do inimigo).
# Os inimigos planejam primeiro; o aliado mira a AÇÃO de um inimigo (personagem + habilidade).
# O golpe acerta a parte do corpo dona daquela habilidade.
# Atualizado 20/12: mirar a ação de um inimigo sempre intercepta (vira clash).
# Golpe direto só acontece quando outro aliado já interceptou aquela ação.
extends GutTest


func _skill(id: StringName) -> SkillData:
	return SkillData.make(id, 10, 1, 0, SkillData.Stone.RED)


func _setup() -> Dictionary:
	var ben := Combatant.new("Ben", 40, [_skill(&"corte")] as Array[SkillData])
	# poder 0: a Tzizah sempre perde o clash, então o golpe do Ben fica previsível
	var tzizah := Combatant.new("Tzizah", 40, [SkillData.make(&"flecha", 0, 1, 0, SkillData.Stone.RED)] as Array[SkillData])
	var gig := Combatant.new("Gigante", 40, [_skill(&"esmagar")] as Array[SkillData])
	var braco := BodyPart.new("Braço", 15, [_skill(&"agarrar")] as Array[SkillData])
	gig.add_part(braco)
	var b := Battle.new([ben, tzizah] as Array[Combatant], [gig] as Array[Combatant])
	b.rng.seed = 7
	return {"b": b, "ben": ben, "tzizah": tzizah, "gig": gig, "braco": braco}


func test_aim_liga_acao_e_alvo():
	var s := _setup()
	var inimiga := Action.make(s.gig, s.gig.skills[0], s.ben)
	var a := Action.aim(s.ben, s.ben.skills[0], inimiga)
	assert_eq(a.target_action, inimiga)
	assert_eq(a.target, s.gig)


func test_part_of_acha_a_parte():
	var s := _setup()
	assert_eq(s.gig.part_of(s.braco.skills[0]), s.braco)


func test_part_of_do_tronco_e_null():
	var s := _setup()
	assert_null(s.gig.part_of(s.gig.skills[0]))


func test_mirar_acao_que_mira_de_volta_e_confronto():
	var s := _setup()
	var inimiga := Action.make(s.gig, s.gig.skills[0], s.ben)
	s.b.plan(inimiga)
	s.b.plan(Action.aim(s.ben, s.ben.skills[0], inimiga))
	var ev: Array = s.b.resolve_round()
	assert_eq(ev.size(), 1)
	assert_eq(ev[0]["kind"], "clash")


func _tzizah_intercepta(s: Dictionary, inimiga: Action) -> void:
	s.b.plan(inimiga)
	s.b.plan(Action.aim(s.tzizah, s.tzizah.skills[0], inimiga))
	s.b.plan(Action.aim(s.ben, s.ben.skills[0], inimiga))


func test_mirar_acao_que_mira_outro_intercepta():
	var s := _setup()
	var inimiga := Action.make(s.gig, s.braco.skills[0], s.tzizah)
	s.b.plan(inimiga)
	s.b.plan(Action.aim(s.ben, s.ben.skills[0], inimiga))
	assert_eq(inimiga.target, s.ben, "o ataque do gigante vira pro Ben")
	var ev: Array = s.b.resolve_round()
	assert_eq(ev.size(), 1)
	assert_eq(ev[0]["kind"], "clash")


func test_acao_ja_interceptada_e_golpe():
	var s := _setup()
	var inimiga := Action.make(s.gig, s.braco.skills[0], s.ben)
	_tzizah_intercepta(s, inimiga)
	var ev: Array = s.b.resolve_round()
	assert_eq(ev.size(), 2)
	assert_eq(ev[0]["kind"], "clash")
	assert_eq(ev[1]["kind"], "hit")
	assert_eq(ev[1]["actor"], s.ben)


func test_golpe_na_habilidade_do_braco_machuca_o_braco():
	var s := _setup()
	var inimiga := Action.make(s.gig, s.braco.skills[0], s.ben)
	_tzizah_intercepta(s, inimiga)
	s.b.resolve_round()
	assert_lt(s.braco.vigor, 15)
	assert_eq(s.gig.vigor, 40)


func test_evento_diz_a_parte_atingida():
	var s := _setup()
	var inimiga := Action.make(s.gig, s.braco.skills[0], s.ben)
	_tzizah_intercepta(s, inimiga)
	var ev: Array = s.b.resolve_round()
	assert_eq(ev[1]["target_part"], s.braco)


func test_parte_destruida_passa_o_golpe_pro_tronco():
	var s := _setup()
	var inimiga := Action.make(s.gig, s.braco.skills[0], s.ben)
	s.braco.take_damage(15)
	_tzizah_intercepta(s, inimiga)
	s.b.resolve_round()
	assert_lt(s.gig.vigor, 40)
