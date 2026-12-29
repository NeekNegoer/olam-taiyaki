# Testes escritos pelo Claude (UI da batalha, pedaço 1: barra de Vigor e Luz no boneco).
extends GutTest

const FIGHTER_SCENE := preload("res://scenes/combat/fighter.tscn")
const STAGE_SCENE := preload("res://scenes/combat/clash_stage.tscn")


func _lutador(vigor: int, luz: int):
	var c := Combatant.new("Ben", 60, [] as Array[SkillData])
	c.vigor = vigor
	c.light = luz
	var f = FIGHTER_SCENE.instantiate()
	add_child_autofree(f)
	f.bind(c)
	return f


func test_bind_preenche_a_barra() -> void:
	var f = _lutador(45, 3)
	assert_eq(int(f.vigor_bar.max_value), 60)
	assert_eq(f.vigor_label.text, "45/60")
	assert_eq(f.light_label.text, "Light: +3")


func test_barra_desce_ate_o_valor() -> void:
	var f = _lutador(60, 0)
	f.set_vigor(20)
	await wait_seconds(0.4)
	assert_eq(int(f.vigor_bar.value), 20)


func test_perder_vigor_nao_passa_de_zero() -> void:
	var f = _lutador(10, 0)
	f.lose_vigor(25)
	assert_eq(f.vigor_label.text, "0/60")


func test_golpes_seguidos_somam() -> void:
	var f = _lutador(60, 0)
	f.lose_vigor(10)
	f.lose_vigor(10)
	assert_eq(f.vigor_label.text, "40/60")
	await wait_seconds(0.4)
	assert_eq(int(f.vigor_bar.value), 40)


func test_luz_negativa() -> void:
	var f = _lutador(60, 0)
	f.set_light(-6)
	assert_eq(f.light_label.text, "Light: -6")


func test_palco_atualiza_todos() -> void:
	var ben := Combatant.new("Ben", 60, [] as Array[SkillData])
	var sombra := Combatant.new("Shadow", 60, [] as Array[SkillData])
	var palco = STAGE_SCENE.instantiate()
	add_child_autofree(palco)
	palco.setup([ben] as Array[Combatant], [sombra] as Array[Combatant])
	palco.show_status({
		ben: {"vigor": 50, "light": 3, "down": false},
		sombra: {"vigor": 7, "light": -3, "down": false},
	})
	assert_eq(palco.fighters[ben].vigor_label.text, "50/60")
	assert_eq(palco.fighters[sombra].vigor_label.text, "7/60")
	assert_eq(palco.fighters[sombra].light_label.text, "Light: -3")
