# Testes escritos pelo Claude
extends GutTest


func _setup() -> Array:
	var ben := Combatant.new("Ben", 20)
	var sombra := Combatant.new("Sombra", 10)
	var b := Battle.new([ben] as Array[Combatant], [sombra] as Array[Combatant])
	return [b, ben, sombra]


func test_luta_em_andamento_nao_muda_nada():
	var s := _setup()
	var b: Battle = s[0]
	var ben: Combatant = s[1]
	ben.take_damage(5)
	b.round_number = 3
	assert_eq(b.finish(), Battle.State.ONGOING)
	assert_eq(ben.vigor, 15)
	assert_eq(b.round_number, 3)


func test_vitoria_em_luta_solta_reseta_aliados_e_campo():
	var s := _setup()
	var b: Battle = s[0]
	var ben: Combatant = s[1]
	var sombra: Combatant = s[2]
	ben.take_damage(5)
	ben.add_light(-9)
	b.field.add_light(7)
	sombra.take_damage(10)
	assert_eq(b.finish(), Battle.State.WON)
	assert_eq(ben.vigor, 20)
	assert_eq(ben.light, 0)
	assert_eq(b.field.light, 0)


func test_vitoria_dentro_de_trilha_mantem_tudo():
	var s := _setup()
	var b: Battle = s[0]
	var ben: Combatant = s[1]
	var sombra: Combatant = s[2]
	b.standalone = false
	ben.take_damage(5)
	ben.add_light(-9)
	sombra.take_damage(10)
	assert_eq(b.finish(), Battle.State.WON)
	assert_eq(ben.vigor, 15)
	assert_eq(ben.light, -9)


func test_derrota_recomeca_a_luta():
	var s := _setup()
	var b: Battle = s[0]
	var ben: Combatant = s[1]
	var sombra: Combatant = s[2]
	sombra.take_damage(4)
	b.field.add_light(-5)
	b.round_number = 4
	b.plan(Action.make(sombra, SkillData.new(), ben))
	ben.take_damage(20)
	assert_eq(b.finish(), Battle.State.LOST)
	assert_eq(ben.vigor, 20)
	assert_eq(sombra.vigor, 10)
	assert_eq(b.field.light, 0)
	assert_eq(b.round_number, 1)
	assert_eq(b.actions.size(), 0)


func test_fala_do_enosh_na_derrota():
	assert_eq(Battle.DEFEAT_LINE, "No... That is not how it happened...")
