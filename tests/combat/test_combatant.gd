extends GutTest

func test_luz_limitada() -> void:
	var c := Combatant.new("Ben", 20)
	c.add_light(500)
	assert_eq(c.light, Sparks.LIGHT_MAX)
	c.add_light(-500)
	assert_eq(c.light, Sparks.LIGHT_MIN)

func test_dano_nao_negativo() -> void:
	var c := Combatant.new("Ben", 20)
	c.take_damage(25)
	assert_eq(c.vigor, 0)
	assert_true(c.is_down())
