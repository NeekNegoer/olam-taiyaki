# Testes escritos pelo Claude (UI da batalha, pedaço 4: barra da Luz do campo).
extends GutTest

const BATTLE_SCENE := preload("res://scenes/battle/battle_scene.tscn")

var bar


func before_each() -> void:
	var cena = BATTLE_SCENE.instantiate()
	add_child_autofree(cena)
	bar = cena.field_bar


func test_zero_fica_vazia() -> void:
	bar.set_light(0)
	assert_almost_eq(bar.fill.size.x, 0.0, 0.1)


func test_luz_cresce_do_meio_pra_direita() -> void:
	bar.set_light(15)
	assert_almost_eq(bar.fill.position.x, bar.size.x / 2.0, 0.1)
	assert_almost_eq(bar.fill.size.x, bar.size.x / 2.0, 0.1)
	assert_eq(bar.fill.color, Fighter.LIGHT_COLOR)


func test_sombra_cresce_do_meio_pra_esquerda() -> void:
	bar.set_light(-15)
	assert_almost_eq(bar.fill.position.x, 0.0, 0.1)
	assert_almost_eq(bar.fill.size.x, bar.size.x / 2.0, 0.1)
	assert_eq(bar.fill.color, Fighter.SHADOW_COLOR)


func test_valor_pequeno_enche_so_um_pedaco() -> void:
	bar.set_light(5)
	assert_almost_eq(bar.fill.size.x, bar.size.x / 6.0, 0.1)
