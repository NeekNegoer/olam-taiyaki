# Testes escritos pelo Claude (ajustes: maior poder possível e Luz por acender tudo).
extends GutTest


func _skill(base: int, faiscas: int, bonus: int) -> SkillData:
	return SkillData.make(&"teste", base, faiscas, bonus, SkillData.Stone.RED)


func _resultado(lit: Array[bool]) -> ClashResult:
	var r := ClashResult.new()
	r.hit_lit = lit
	for i in lit.size():
		r.hits.append(5)
	return r


func _luz_depois(por_faisca: int, lit: Array[bool]) -> int:
	var s := _skill(6, 3, 8)
	s.light_all_lit = por_faisca
	var ben := Combatant.new("Ben", 60, [s] as Array[SkillData])
	var alvo := Combatant.new("Alvo", 60, [] as Array[SkillData])
	var b := Battle.new([ben] as Array[Combatant], [alvo] as Array[Combatant])
	b._apply(ben, s, _resultado(lit), alvo)
	return ben.light


func test_melhor_poder_de_bonus_positivo_e_com_todas_acesas() -> void:
	assert_eq(_skill(6, 3, 8).best_power(3), 30)
	assert_eq(_skill(6, 3, 8).best_power(2), 22)


func test_melhor_poder_de_bonus_negativo_e_com_todas_apagadas() -> void:
	assert_eq(_skill(20, 3, -8).best_power(3), 20)


func test_acender_todas_sobe_a_luz_pelo_numero_de_faiscas() -> void:
	assert_eq(_luz_depois(1, [true, true, true]), 3)
	assert_eq(_luz_depois(1, [true, true]), 2)


func test_errar_uma_nao_sobe() -> void:
	assert_eq(_luz_depois(1, [true, false, true]), 0)


func test_habilidade_comum_nao_sobe() -> void:
	assert_eq(_luz_depois(0, [true, true, true]), 0)


func test_corte_rapido_tem_o_efeito() -> void:
	var s: SkillData = load("res://data/skills/corte_rapido.tres")
	assert_eq(s.light_all_lit, 1)


# Uma rodada só, com a Shadow do lado b. Devolve a cor do número dela no fim.
func _cor_da_sombra(lit_b: Array[bool], poder_b: int) -> Color:
	var palco = load("res://scenes/combat/clash_stage.tscn").instantiate()
	add_child_autofree(palco)
	palco.speed = 50.0
	var r := ClashResult.new()
	r.winner = 1
	r.rounds.append({"power_a": 6, "power_b": poder_b, "lit_a": [false], "lit_b": lit_b, "sparks_a": 0, "sparks_b": 3})
	await palco.play(r, _skill(6, 1, 8), _skill(20, 3, -8))
	return palco.fighter_b.power_label.modulate


func test_sombra_que_erra_todas_fica_verde() -> void:
	assert_eq(await _cor_da_sombra([false, false, false], 20), Color.GREEN)


func test_sombra_que_acende_uma_nao_fica_verde() -> void:
	assert_ne(await _cor_da_sombra([false, true, false], 12), Color.GREEN)
