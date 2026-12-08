# Testes escritos pelo Claude (Plano 3, Tarefa 4: bônus só no confronto).
extends GutTest

func _rng(s: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = s
	return r


func test_bonus_de_confronto_comeca_em_zero() -> void:
	var s := SkillData.make(&"a", 4, 3, 2, SkillData.Stone.RED)
	assert_eq(s.clash_bonus, 0)


func test_bonus_de_confronto_soma_por_faisca_acesa_nas_rodadas() -> void:
	var b := SkillData.make(&"b", 5, 3, 2, SkillData.Stone.RED)
	for n in 20:
		var sem := SkillData.make(&"a", 4, 3, 2, SkillData.Stone.RED)
		var com := SkillData.make(&"a", 4, 3, 2, SkillData.Stone.RED)
		com.clash_bonus = 5
		var r_sem := Clash.resolve(sem, 0, b, 0, _rng(n))
		var r_com := Clash.resolve(com, 0, b, 0, _rng(n))
		# A primeira rodada usa os mesmos sorteios nos dois casos.
		var acesas: int = r_com.rounds[0].lit_a.count(true)
		assert_eq(r_com.rounds[0].power_a, r_sem.rounds[0].power_a + 5 * acesas)


func test_bonus_de_confronto_nao_entra_nos_golpes() -> void:
	var a := SkillData.make(&"a", 4, 3, 2, SkillData.Stone.RED)
	a.clash_bonus = 50
	var b := SkillData.make(&"b", 1, 1, 0, SkillData.Stone.RED)
	for n in 20:
		var r := Clash.resolve(a, 10, b, 0, _rng(n))
		assert_eq(r.winner, 0)
		var poder := a.base_power
		for j in r.hits.size():
			if r.hit_lit[j]:
				poder += a.spark_bonus
			assert_eq(r.hits[j], poder)
