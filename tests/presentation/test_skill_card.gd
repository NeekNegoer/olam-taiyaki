# Testes escritos pelo Claude (UI da batalha, pedaço 4: cartão da habilidade).
extends GutTest

const CARD_SCENE := preload("res://scenes/battle/skill_card.tscn")
const BATTLE_SCENE := preload("res://scenes/battle/battle_scene.tscn")


func _cartao(s: SkillData):
	var c = CARD_SCENE.instantiate()
	add_child_autofree(c)
	c.setup(s)
	return c


func _skill(base: int, faiscas: int, bonus: int, pedra: SkillData.Stone) -> SkillData:
	var s := SkillData.make(&"teste", base, faiscas, bonus, pedra)
	s.display_name = "Quick Slash"
	return s


func test_pior_poder() -> void:
	assert_eq(_skill(6, 3, 8, SkillData.Stone.RED).worst_power(3), 6)
	assert_eq(_skill(30, 3, -8, SkillData.Stone.RED).worst_power(3), 6)
	assert_eq(_skill(20, 3, -8, SkillData.Stone.RED).worst_power(3), 0, "nunca fica negativo")


func test_mostra_nome_faiscas_e_poder() -> void:
	var c = _cartao(_skill(6, 3, 8, SkillData.Stone.RED))
	assert_eq(c.name_label.text, "Quick Slash")
	assert_eq(c.spark_row.get_child_count(), 3)
	assert_eq(c.power_label.text, "6 - 30")


func test_borda_tem_a_cor_da_pedra() -> void:
	var vermelha = _cartao(_skill(6, 3, 8, SkillData.Stone.RED))
	var branca = _cartao(_skill(6, 3, 8, SkillData.Stone.WHITE))
	assert_eq(vermelha.get_theme_stylebox("normal").border_color, SkillCard.STONE_COLORS[SkillData.Stone.RED])
	assert_eq(branca.get_theme_stylebox("normal").border_color, SkillCard.STONE_COLORS[SkillData.Stone.WHITE])


func test_toda_pedra_tem_cor() -> void:
	for pedra in SkillData.Stone.values():
		assert_true(SkillCard.STONE_COLORS.has(pedra))


func test_batalha_usa_o_cartao() -> void:
	var cena = BATTLE_SCENE.instantiate()
	add_child_autofree(cena)
	for coluna in cena.skill_bar.get_children():
		assert_true(coluna.get_child(1) is SkillCard)
