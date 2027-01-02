# Testes escritos pelo Claude
extends GutTest

const STAGE := preload("res://scenes/combat/clash_stage.tscn")

var stage: ClashStage
var allies: Array[Combatant]
var enemies: Array[Combatant]


func before_each() -> void:
	allies = []
	enemies = []
	for i in 3:
		allies.append(Combatant.from_identity(preload("res://data/identities/ben_aprendiz.tres")))
		enemies.append(Combatant.from_identity(preload("res://data/identities/sombra.tres")))
	stage = STAGE.instantiate()
	add_child_autofree(stage)
	stage.setup(allies, enemies)
	await wait_process_frames(2)


func test_cada_time_fica_do_seu_lado() -> void:
	for c in allies:
		assert_lt(stage.fighters[c].home.x, 0.0)
	for c in enemies:
		assert_gt(stage.fighters[c].home.x, 0.0)


func test_a_fila_vem_para_perto_da_camera() -> void:
	for time in [allies, enemies]:
		for i in 2:
			assert_lt(stage.fighters[time[i]].home.z, stage.fighters[time[i + 1]].home.z)


func test_quem_esta_perto_fica_maior_e_na_frente() -> void:
	var longe: Fighter = stage.fighters[allies[0]]
	var perto: Fighter = stage.fighters[allies[2]]
	assert_gt(perto.scale.x, longe.scale.x)
	assert_gt(perto.z_index, longe.z_index)


func test_mexer_a_camera_move_os_lutadores_na_tela() -> void:
	var f: Fighter = stage.fighters[allies[2]]
	var tela := f.position
	var chao := f.ground
	stage.orbit.pan(Vector2(-60, 0))
	await wait_process_frames(2)
	assert_ne(f.position, tela, "mudou na tela")
	assert_eq(f.ground, chao, "mas continua no mesmo lugar do chao")


func test_todos_cabem_na_tela() -> void:
	assert_eq(stage.fighters.size(), 6)
	for f in stage.fighters.values():
		var tela: Vector2 = f.get_viewport_rect().size
		assert_lt(absf(f.position.x - tela.x / 2.0) / tela.y, 0.82, "cabe na largura")
		assert_between(f.position.y / tela.y, 0.1, 0.87, "cabe na altura")


func test_a_seta_acompanha_a_camera() -> void:
	var acao := Action.new()
	acao.actor = enemies[0]
	acao.target = allies[0]
	acao.skill = enemies[0].skills[0]
	stage.show_plan(acao)
	var seta: ActionArrow = stage.get_node("Arrows").get_child(0)
	var antes := seta.points[0]
	stage.orbit.pan(Vector2(-60, 0))
	await wait_process_frames(2)
	assert_ne(seta.points[0], antes)


func test_o_centro_da_luta_tambem_fica_no_chao() -> void:
	assert_lt(stage.get_node("FighterA").position.x, stage.get_node("FighterB").position.x)
