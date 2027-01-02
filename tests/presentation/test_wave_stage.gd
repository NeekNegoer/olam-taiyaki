# Testes escritos pelo Claude (waves na tela).
extends GutTest

const BATTLE_SCENE := preload("res://scenes/battle/battle_scene.tscn")

var cena
var b: Battle


func before_each() -> void:
	cena = BATTLE_SCENE.instantiate()
	add_child_autofree(cena)
	b = cena.battle
	cena.clash_stage.speed = 20.0


func test_time_e_waves() -> void:
	var nomes := b.allies.map(func(c): return c.display_name)
	assert_eq(nomes, ["Ben", "Leannah", "Adin"])
	assert_eq(b.waves.map(func(w): return w.size()), [2, 3])
	assert_eq(cena.wave_label.text, "Wave 1/2")


func test_todos_cabem_na_tela() -> void:
	await cena.clash_stage.enter_wave(b.waves[1])
	for f in cena.clash_stage.fighters.values():
		assert_between(f.home.x, 60.0, 1092.0)


func test_enter_wave_troca_so_os_inimigos() -> void:
	var velhos := b.enemies.duplicate()
	for e in b.enemies:
		e.take_damage(999)
	assert_true(b.next_wave())
	await cena.clash_stage.enter_wave(b.enemies)
	var f: Dictionary = cena.clash_stage.fighters
	assert_eq(f.size(), b.allies.size() + 3)
	for e in velhos:
		assert_false(f.has(e))
	for c in b.allies + b.enemies:
		assert_true(f.has(c))


func test_proxima_wave_pela_rodada() -> void:
	for e in b.enemies:
		e.take_damage(999)
	await cena._run_round()
	assert_eq(b.wave_index, 1)
	assert_eq(cena.wave_label.text, "Wave 2/2")
	for e in b.enemies:
		assert_not_null(b.action_of(e), "a wave nova já mostra o ataque")
	cena._on_skill(b.allies[0], b.allies[0].skills[0])
	cena.clash_stage.fighters[b.enemies[2]].target_button.pressed.emit()
	assert_eq(b.action_of(b.allies[0]).target, b.enemies[2], "dá pra clicar no inimigo novo")


func test_derrota_na_segunda_wave_volta_para_a_primeira() -> void:
	for e in b.enemies:
		e.take_damage(999)
	await cena._run_round()
	for a in b.allies:
		a.take_damage(999)
	await cena._run_round()
	assert_eq(cena.wave_label.text, "Wave 1/2")
	assert_eq(b.enemies.size(), 2)
	for c in b.allies + b.enemies:
		assert_true(cena.clash_stage.fighters.has(c))