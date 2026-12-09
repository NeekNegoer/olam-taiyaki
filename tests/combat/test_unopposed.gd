# Testes escritos pelo Claude
extends GutTest


func _rng() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	return r


func test_golpe_livre_nao_tem_rodadas():
	var s := SkillData.make(&"corte", 5, 3, 2, SkillData.Stone.RED)
	var r := Clash.unopposed(s, 0, _rng())
	assert_eq(r.rounds.size(), 0)
	assert_eq(r.winner, 0)


func test_um_golpe_por_faisca():
	var s := SkillData.make(&"corte", 5, 3, 2, SkillData.Stone.RED)
	var r := Clash.unopposed(s, 0, _rng())
	assert_eq(r.hits.size(), 3)
	assert_eq(r.hit_lit.size(), 3)


func test_poder_acumula_por_faisca_acesa():
	var s := SkillData.make(&"corte", 5, 3, 2, SkillData.Stone.RED)
	var r := Clash.unopposed(s, 0, _rng())
	var esperado := 5
	for i in r.hits.size():
		if r.hit_lit[i]:
			esperado += 2
		assert_eq(r.hits[i], esperado)


func test_bonus_soma_no_poder():
	var s := SkillData.make(&"corte", 5, 2, 0, SkillData.Stone.RED)
	var r := Clash.unopposed(s, 0, _rng(), 4)
	assert_eq(r.hits, [9, 9] as Array[int])


func test_poder_nunca_fica_negativo():
	var s := SkillData.make(&"sombra", 0, 4, -6, SkillData.Stone.BLACK)
	var r := Clash.unopposed(s, 500, _rng())
	for h in r.hits:
		assert_gte(h, 0)
