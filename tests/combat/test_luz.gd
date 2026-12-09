# Testes escritos pelo Claude (Plano 3, Tarefa 10: Luz, Escurecido e Resistir).
# Uma medida só, a Luz, de -45 a +45 (negativa = sombra). Desce só ao perder confronto
# e com golpes de certas habilidades. Luz mínima = Escurecido (o que resistia vira fraco).
# A ult Resistir libera com a Luz bem baixa, se a história já liberou; joga a Luz pra cima
# e gasta Vigor. Ceder ao pecado nunca é escolha.
extends GutTest


func _skill(light_on_hit: int = 0) -> SkillData:
	var s := SkillData.make(&"golpe", 4, 3, 2, SkillData.Stone.RED)
	s.light_on_hit = light_on_hit
	return s


func test_luz_tem_limite() -> void:
	var c := Combatant.new("Ben", 20)
	c.add_light(500)
	assert_eq(c.light, Sparks.LIGHT_MAX)
	c.add_light(-500)
	assert_eq(c.light, Sparks.LIGHT_MIN)


func test_perder_confronto_desce_a_luz() -> void:
	var c := Combatant.new("Ben", 20)
	c.on_clash_lost()
	assert_eq(c.light, Combatant.LIGHT_CLASH_LOSS)


func test_ganhar_confronto_sobe_a_luz() -> void:
	var c := Combatant.new("Ben", 20)
	c.on_clash_won()
	assert_eq(c.light, Combatant.LIGHT_CLASH_WIN)


func test_golpe_de_certas_habilidades_mexe_na_luz() -> void:
	var c := Combatant.new("Ben", 20)
	c.on_hit(_skill(-8))
	assert_eq(c.light, -8)


func test_golpe_comum_nao_mexe_na_luz() -> void:
	var c := Combatant.new("Ben", 20)
	c.on_hit(_skill())
	assert_eq(c.light, 0)


func test_luz_minima_escurece() -> void:
	var c := Combatant.new("Ben", 20)
	c.add_light(Sparks.LIGHT_MIN)
	assert_true(c.is_escurecido())


func test_escurecido_vira_fraco_no_que_resistia() -> void:
	var c := Combatant.new("Ben", 20)
	c.resist[Virtue.Pair.HUMILITY] = Resistance.Tier.IMMUNE
	c.resist[Virtue.Pair.CHARITY] = Resistance.Tier.FATAL
	c.add_light(Sparks.LIGHT_MIN)
	assert_eq(c.damage_mult(Virtue.Pair.HUMILITY), Resistance.MULT[Resistance.Tier.WEAK])
	assert_eq(c.damage_mult(Virtue.Pair.CHARITY), Resistance.MULT[Resistance.Tier.FATAL])
	assert_eq(c.damage_mult(Virtue.Pair.PATIENCE), 1.0)


func test_nao_resiste_sem_a_historia_liberar() -> void:
	var c := Combatant.new("Ben", 20)
	c.add_light(Combatant.RESIST_THRESHOLD)
	assert_false(c.can_resist())


func test_nao_resiste_com_luz_alta() -> void:
	var c := Combatant.new("Ben", 20)
	c.resistir_unlocked = true
	c.add_light(Combatant.RESIST_THRESHOLD + 1)
	assert_false(c.can_resist())


func test_resistir_levanta_a_luz_e_gasta_vigor() -> void:
	var c := Combatant.new("Ben", 20)
	c.resistir_unlocked = true
	c.add_light(Combatant.RESIST_THRESHOLD)
	assert_true(c.can_resist())
	assert_true(c.resist_sin())
	assert_eq(c.light, Combatant.RESIST_LIGHT)
	assert_eq(c.vigor, 20 - Combatant.RESISTIR_VIGOR)


func test_escurecido_ja_nao_consegue_resistir() -> void:
	var c := Combatant.new("Ben", 20)
	c.resistir_unlocked = true
	c.add_light(Sparks.LIGHT_MIN)
	assert_false(c.can_resist())
	assert_false(c.resist_sin())


func test_apagado_nao_resiste() -> void:
	var c := Combatant.new("Ben", 20)
	c.resistir_unlocked = true
	c.add_light(Combatant.RESIST_THRESHOLD)
	c.take_damage(20)
	assert_false(c.can_resist())


func test_reset_zera_a_luz() -> void:
	var c := Combatant.new("Ben", 20)
	c.add_light(Sparks.LIGHT_MIN)
	c.reset()
	assert_eq(c.light, 0)
	assert_false(c.is_escurecido())
