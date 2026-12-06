# Teste escrito pelo Claude (uso de IA declarado no README).
extends GutTest

const STAGE_SCENE := preload("res://scenes/combat/clash_stage.tscn")


func _result() -> ClashResult:
	var r := ClashResult.new()
	r.winner = 0
	r.rounds.append({"power_a": 8, "power_b": 5, "lit_a": [true, false], "lit_b": [false], "sparks_a": 2, "sparks_b": 0})
	r.hits.append(4)
	r.hits.append(6)
	return r


func _stage():
	var stage = STAGE_SCENE.instantiate()
	add_child_autofree(stage)
	stage.speed = 20.0
	return stage


func test_termina_e_avisa() -> void:
	var stage = _stage()
	watch_signals(stage)
	await stage.play(_result())
	assert_signal_emitted(stage, "finished")
	assert_false(stage.playing)


func test_hit_stop_volta() -> void:
	var stage = _stage()
	await stage.play(_result())
	assert_eq(Engine.time_scale, 1.0)


func test_sem_rodadas() -> void:
	var r := ClashResult.new()
	r.winner = 1
	r.hits.append(3)
	var stage = _stage()
	watch_signals(stage)
	await stage.play(r)
	assert_signal_emitted(stage, "finished")


func test_vencedor_mostra_golpes() -> void:
	var r := _result()
	var stage = _stage()
	await stage.play(r)
	await get_tree().process_frame
	assert_eq(stage.get_node("FighterA/SparkRow").get_child_count(), r.hits.size())
	assert_eq(stage.get_node("FighterB/SparkRow").get_child_count(), 0)


func test_nao_toca_duas_vezes() -> void:
	var stage = _stage()
	watch_signals(stage)
	stage.play(_result())
	await stage.play(_result())
	assert_true(stage.playing, "a segunda chamada deveria sair na hora, com a primeira ainda tocando")
	await wait_for_signal(stage.finished, 10)
	assert_signal_emit_count(stage, "finished", 1)
