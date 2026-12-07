extends GutTest

func _rng(s: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = s
	return r

func test_mais_faiscas_e_poder_vence_quase_sempre() -> void:
	var a := SkillData.make(&"a", 10, 3, 3, SkillData.Stone.RED)
	var b := SkillData.make(&"b", 1, 1, 1, SkillData.Stone.RED)
	var wins := 0
	for s in 50:
		if Clash.resolve(a, 0, b, 0, _rng(s)).winner == 0:
			wins += 1
	assert_gte(wins, 48)

func test_zero_faiscas_perde_sem_rodadas() -> void:
	var a := SkillData.make(&"a", 5, 3, 1, SkillData.Stone.RED)
	var b := SkillData.make(&"b", 5, 0, 1, SkillData.Stone.RED)
	var r := Clash.resolve(a, 0, b, 0, _rng(1))
	assert_eq(r.winner, 0)
	assert_eq(r.rounds.size(), 0)
	assert_eq(r.hits.size(), 3)

func test_golpes_igual_faiscas_restantes() -> void:
	var a := SkillData.make(&"a", 4, 3, 2, SkillData.Stone.RED)
	var b := SkillData.make(&"b", 4, 3, 2, SkillData.Stone.RED)
	var r := Clash.resolve(a, 0, b, 0, _rng(7))
	var last: Dictionary = r.rounds[-1]
	var left: int = last["sparks_a"] if r.winner == 0 else last["sparks_b"]
	assert_eq(r.hits.size(), left)

func test_mesma_semente_mesmo_resultado() -> void:
	var a := SkillData.make(&"a", 4, 3, 2, SkillData.Stone.RED)
	var b := SkillData.make(&"b", 3, 4, 1, SkillData.Stone.YELLOW)
	var r1 := Clash.resolve(a, 2, b, -1, _rng(7))
	var r2 := Clash.resolve(a, 2, b, -1, _rng(7))
	assert_eq(r1.winner, r2.winner)
	assert_eq(r1.rounds, r2.rounds)
	assert_eq(r1.hits, r2.hits)

func test_empate_eterno_termina() -> void:
	var x := SkillData.make(&"x", 5, 2, 0, SkillData.Stone.RED)
	var r := Clash.resolve(x, 0, x, 0, _rng(3))
	assert_eq(r.rounds.size(), 100)
	assert_eq(r.winner, 0)

# Testes do limite em 0 (escritos pelo Claude, 05/12): poder e dano nunca ficam negativos.
func test_poder_nunca_negativo() -> void:
	var a := SkillData.make(&"a", 5, 3, -12, SkillData.Stone.BLACK)
	var b := SkillData.make(&"b", 5, 3, 2, SkillData.Stone.RED)
	for s in 20:
		var r := Clash.resolve(a, 10, b, 0, _rng(s))
		for rodada in r.rounds:
			assert_gte(rodada["power_a"], 0)

func test_dano_nunca_negativo() -> void:
	var a := SkillData.make(&"a", 2, 3, -12, SkillData.Stone.BLACK)
	var b := SkillData.make(&"b", 5, 0, 1, SkillData.Stone.RED)
	for s in 20:
		var r := Clash.resolve(a, 10, b, 0, _rng(s))
		for dano in r.hits:
			assert_gte(dano, 0)

# Cada golpe guarda se a faísca acendeu, e o dano bate com isso (escrito pelo Claude, 07/12)
func test_golpe_guarda_se_acendeu() -> void:
	var a := SkillData.make(&"a", 20, 3, -6, SkillData.Stone.BLACK)
	var b := SkillData.make(&"b", 5, 0, 1, SkillData.Stone.RED)
	for s in 20:
		var r := Clash.resolve(a, 0, b, 0, _rng(s))
		assert_eq(r.hit_lit.size(), r.hits.size())
		# O poder acumula: começa em 20 e cada faísca acesa tira 6 (nunca abaixo de 0).
		var poder := 20
		for i in r.hits.size():
			if r.hit_lit[i]:
				poder = maxi(poder - 6, 0)
			assert_eq(r.hits[i], poder)


# Poder acumula golpe a golpe no positivo também (escrito pelo Claude, 07/12)
func test_poder_acumula_nos_golpes() -> void:
	var a := SkillData.make(&"a", 4, 3, 4, SkillData.Stone.RED)
	var b := SkillData.make(&"b", 5, 0, 1, SkillData.Stone.RED)
	for s in 20:
		var r := Clash.resolve(a, 0, b, 0, _rng(s))
		var poder := 4
		for i in r.hits.size():
			if r.hit_lit[i]:
				poder += 4
			assert_eq(r.hits[i], poder)
