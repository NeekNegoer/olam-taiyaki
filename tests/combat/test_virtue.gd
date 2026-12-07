# Testes escritos pelo Claude (Plano 3, Tarefa 2: virtudes e pecados).
extends GutTest


func test_sete_pares() -> void:
	assert_eq(Virtue.Pair.size(), 7)


func test_nomes_das_virtudes() -> void:
	assert_eq(Virtue.virtue_name(Virtue.Pair.HUMILITY), "Humildade")
	assert_eq(Virtue.virtue_name(Virtue.Pair.CHARITY), "Caridade")
	assert_eq(Virtue.virtue_name(Virtue.Pair.DILIGENCE), "Diligência")
	assert_eq(Virtue.virtue_name(Virtue.Pair.GENEROSITY), "Generosidade")
	assert_eq(Virtue.virtue_name(Virtue.Pair.TEMPERANCE), "Temperança")
	assert_eq(Virtue.virtue_name(Virtue.Pair.PATIENCE), "Paciência")
	assert_eq(Virtue.virtue_name(Virtue.Pair.CHASTITY), "Castidade")


func test_nomes_dos_pecados() -> void:
	assert_eq(Virtue.sin_name(Virtue.Pair.HUMILITY), "Orgulho")
	assert_eq(Virtue.sin_name(Virtue.Pair.CHARITY), "Inveja")
	assert_eq(Virtue.sin_name(Virtue.Pair.DILIGENCE), "Preguiça")
	assert_eq(Virtue.sin_name(Virtue.Pair.GENEROSITY), "Avareza")
	assert_eq(Virtue.sin_name(Virtue.Pair.TEMPERANCE), "Gula")
	assert_eq(Virtue.sin_name(Virtue.Pair.PATIENCE), "Ira")
	assert_eq(Virtue.sin_name(Virtue.Pair.CHASTITY), "Luxúria")


func test_habilidade_comeca_no_lado_da_virtude() -> void:
	var s := SkillData.make(&"a", 4, 3, 2, SkillData.Stone.RED)
	assert_false(s.dark)


func test_habilidade_guarda_o_par() -> void:
	var s := SkillData.make(&"a", 4, 3, 2, SkillData.Stone.RED)
	s.pair = Virtue.Pair.PATIENCE
	s.dark = true
	assert_eq(s.pair, Virtue.Pair.PATIENCE)
	assert_true(s.dark)
