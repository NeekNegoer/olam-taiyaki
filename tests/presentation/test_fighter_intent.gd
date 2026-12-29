# Testes escritos pelo Claude (UI da batalha, pedaço 2: seta do inimigo até o alvo).
extends GutTest

const ARROW_SCENE := preload("res://scenes/combat/action_arrow.tscn")
const BATTLE_SCENE := preload("res://scenes/battle/battle_scene.tscn")


func _cena():
	var cena = BATTLE_SCENE.instantiate()
	add_child_autofree(cena)
	return cena


func _boneco(cena, c: Combatant):
	return cena.clash_stage.fighters[c]


func _setas(cena) -> Array:
	return cena.clash_stage.get_node("Arrows").get_children()


func test_seta_vai_de_um_ponto_ao_outro() -> void:
	var seta = ARROW_SCENE.instantiate()
	add_child_autofree(seta)
	seta.point_to(Vector2(800, 250), Vector2(300, 250), Color.RED)
	assert_almost_eq(seta.points[0], Vector2(800, 250), Vector2(0.1, 0.1))
	assert_almost_eq(seta.points[-1], Vector2(300, 250), Vector2(0.1, 0.1))
	assert_almost_eq(seta.head.position, Vector2(300, 250), Vector2(0.1, 0.1))
	assert_eq(seta.default_color, Color.RED)


func test_seta_faz_um_arco_pra_cima() -> void:
	var seta = ARROW_SCENE.instantiate()
	add_child_autofree(seta)
	seta.point_to(Vector2(800, 250), Vector2(300, 250), Color.RED)
	var meio: Vector2 = seta.points[seta.get_point_count() / 2]
	assert_lt(meio.y, 200.0, "o meio fica mais alto que as pontas")


func test_uma_seta_por_inimigo() -> void:
	var cena = _cena()
	assert_eq(_setas(cena).size(), cena.battle.enemies.size())


func test_atualizar_nao_acumula_setas() -> void:
	var cena = _cena()
	cena.refresh()
	cena.refresh()
	assert_eq(_setas(cena).size(), cena.battle.enemies.size())


func test_nome_da_habilidade_em_cima_do_inimigo() -> void:
	var cena = _cena()
	for c in cena.battle.enemies:
		assert_true(_boneco(cena, c).intent_label.visible)
		assert_eq(_boneco(cena, c).intent_label.text, cena.battle.action_of(c).skill.display_name)
	for c in cena.battle.allies:
		assert_false(_boneco(cena, c).intent_label.visible)


func test_interceptar_vira_a_seta_e_muda_a_cor() -> void:
	var cena = _cena()
	var b: Battle = cena.battle
	var tzizah: Combatant = b.allies[1]
	b.plan(Action.aim(tzizah, tzizah.skills[0], b.action_of(b.enemies[0])))
	cena.refresh()
	var seta = _setas(cena)[0]
	assert_almost_eq(seta.points[-1], _boneco(cena, tzizah).arrow_point(), Vector2(0.1, 0.1))
	assert_eq(seta.default_color, Fighter.LIGHT_COLOR)


func test_limpar_tira_tudo() -> void:
	var cena = _cena()
	cena.clash_stage.clear_plans()
	assert_eq(_setas(cena).size(), 0)
	for c in cena.battle.enemies:
		assert_false(_boneco(cena, c).intent_label.visible)
