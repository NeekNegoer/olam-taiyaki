# Testes escritos pelo Claude
extends GutTest


# Habilidade sem bonus por faisca: cada golpe vale base_power, sem sorte.
func _skill(id: StringName, base: int, sparks: int) -> SkillData:
	return SkillData.make(id, base, sparks, 0, SkillData.Stone.RED)


func _battle(allies: Array[Combatant], enemies: Array[Combatant]) -> Battle:
	var b := Battle.new(allies, enemies)
	b.rng.seed = 1
	return b


func test_golpe_livre_quando_ninguem_se_mira():
	# Ben -> Sombra -> Tzizah -> Outra -> Ben: ninguem mira de volta quem o mira.
	var ben := Combatant.new("Ben", 20)
	var tzizah := Combatant.new("Tzizah", 20)
	var sombra := Combatant.new("Sombra", 20)
	var outra := Combatant.new("Outra", 20)
	var b := _battle([ben, tzizah] as Array[Combatant], [sombra, outra] as Array[Combatant])
	b.plan(Action.make(ben, _skill(&"corte", 3, 2), sombra))
	b.plan(Action.make(sombra, _skill(&"garra", 2, 2), tzizah))
	b.plan(Action.make(tzizah, _skill(&"nada", 0, 1), outra))
	b.plan(Action.make(outra, _skill(&"nada", 0, 1), ben))
	var events := b.resolve_round()
	assert_eq(events.size(), 4)
	for e in events:
		assert_eq(e["kind"], "hit")
	assert_eq(sombra.vigor, 14)
	assert_eq(tzizah.vigor, 16)
	assert_eq(events[0]["damage"], 6)


func test_confronto_quando_se_miram():
	var ben := Combatant.new("Ben", 20)
	var sombra := Combatant.new("Sombra", 20)
	var b := _battle([ben] as Array[Combatant], [sombra] as Array[Combatant])
	b.plan(Action.make(ben, _skill(&"corte", 5, 2), sombra))
	b.plan(Action.make(sombra, _skill(&"garra", 3, 2), ben))
	var events := b.resolve_round()
	assert_eq(events.size(), 1)
	var e: Dictionary = events[0]
	assert_eq(e["kind"], "clash")
	assert_eq(e["actor"], ben)
	assert_eq(e["target"], sombra)
	assert_eq(e["damage"], 10)
	assert_eq(sombra.vigor, 10)
	assert_eq(ben.vigor, 20)


func test_confronto_mexe_na_luz():
	var ben := Combatant.new("Ben", 20)
	var sombra := Combatant.new("Sombra", 20)
	var b := _battle([ben] as Array[Combatant], [sombra] as Array[Combatant])
	b.plan(Action.make(ben, _skill(&"corte", 5, 2), sombra))
	b.plan(Action.make(sombra, _skill(&"garra", 3, 2), ben))
	b.resolve_round()
	assert_eq(ben.light, Combatant.LIGHT_CLASH_WIN)
	assert_eq(sombra.light, Combatant.LIGHT_CLASH_LOSS)


func test_quem_apaga_no_meio_da_rodada_nao_age():
	var ben := Combatant.new("Ben", 20)
	var sombra := Combatant.new("Sombra", 20)
	var outra := Combatant.new("Outra", 20)
	var b := _battle([ben] as Array[Combatant], [sombra, outra] as Array[Combatant])
	b.plan(Action.make(sombra, _skill(&"esmagar", 30, 1), ben))
	b.plan(Action.make(outra, _skill(&"nada", 0, 1), ben))
	b.plan(Action.make(ben, _skill(&"corte", 3, 2), outra))
	var events := b.resolve_round()
	assert_true(ben.is_down())
	assert_eq(outra.vigor, 20)
	assert_eq(events.size(), 1)


func test_alvo_ja_apagado_e_pulado():
	var ben := Combatant.new("Ben", 20)
	var tzizah := Combatant.new("Tzizah", 20)
	var sombra := Combatant.new("Sombra", 5)
	var outra := Combatant.new("Outra", 20)
	var b := _battle([ben, tzizah] as Array[Combatant], [sombra, outra] as Array[Combatant])
	b.plan(Action.make(ben, _skill(&"corte", 5, 1), sombra))
	b.plan(Action.make(tzizah, _skill(&"corte", 5, 1), sombra))
	b.plan(Action.make(sombra, _skill(&"nada", 0, 1), tzizah))
	b.plan(Action.make(outra, _skill(&"nada", 0, 1), tzizah))
	var events := b.resolve_round()
	assert_true(sombra.is_down())
	assert_eq(events.size(), 2)


func test_luz_do_golpe_e_do_campo():
	var ben := Combatant.new("Ben", 20)
	var sombra := Combatant.new("Sombra", 20)
	var b := _battle([ben] as Array[Combatant], [sombra] as Array[Combatant])
	var s := _skill(&"brilho", 1, 1)
	s.light_on_hit = -4
	s.field_light = 5
	b.plan(Action.make(ben, s, sombra))
	b.resolve_round()
	assert_eq(b.field.light, 5)
	assert_eq(sombra.light, -4)


func test_rodada_termina_limpa():
	var ben := Combatant.new("Ben", 20)
	var sombra := Combatant.new("Sombra", 20)
	var b := _battle([ben] as Array[Combatant], [sombra] as Array[Combatant])
	b.plan(Action.make(ben, _skill(&"corte", 1, 1), sombra))
	b.plan(Action.make(sombra, _skill(&"garra", 1, 1), ben))
	b.resolve_round()
	assert_eq(b.actions.size(), 0)
	assert_eq(b.round_number, 2)
