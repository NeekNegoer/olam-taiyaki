# Testes escritos pelo Claude (Leannah e Adin).
extends GutTest


func _ler(nome: String) -> IdentityData:
	return load("res://data/identities/%s.tres" % nome)


func test_adin() -> void:
	var adin := _ler("adin_base")
	assert_eq(adin.id, &"adin_base")
	assert_eq(adin.display_name, "Adin")
	assert_gt(adin.max_vigor, 0)
	assert_eq(adin.skills.size(), 1)
	assert_eq(adin.skills[0].id, &"sling_shot")
	assert_eq(adin.skills[0].sparks, 2)
	for s in adin.skills[0].spark_data:
		assert_eq(s.damage_type, SparkData.DamageType.BLUNT)


func test_leannah() -> void:
	var leannah := _ler("leannah_base")
	assert_eq(leannah.id, &"leannah_base")
	assert_eq(leannah.display_name, "Leannah")
	assert_gt(leannah.max_vigor, 0)
	assert_eq(leannah.skills.size(), 1)
	var halom := leannah.skills[0]
	assert_eq(halom.id, &"halom_light")
	assert_eq(halom.sparks, 2)
	assert_eq(halom.stone, SkillData.Stone.RED)
	assert_gt(halom.field_light, 0)
	for s in halom.spark_data:
		assert_eq(s.damage_type, SparkData.DamageType.PIERCE, "feixe de luz: perfurante")


func test_quick_slash_continua_igual() -> void:
	var slash: SkillData = load("res://data/skills/corte_rapido.tres")
	assert_eq(slash.sparks, 3)
	assert_eq(slash.field_light, 0)
