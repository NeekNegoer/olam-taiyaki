# Testes escritos pelo Claude (Plano 3, Tarefa 8: pedras, engastes e inventário).
# Pedra = cor (as do livro) + gravação (a virtude). O inventário guarda as pedras soltas.
# A arma tem engastes em ordem: a faísca 1 usa o engaste 1, e assim por diante.
# Encaixar tira a pedra do inventário; desencaixar devolve. Os efeitos das cores vêm depois.
extends GutTest


func _pedra(cor: SkillData.Stone = SkillData.Stone.RED) -> StoneData:
	return StoneData.make(cor, Virtue.Pair.HUMILITY)


func test_pedra_tem_cor_e_gravacao() -> void:
	var p := StoneData.make(SkillData.Stone.WHITE, Virtue.Pair.CHARITY)
	assert_eq(p.color, SkillData.Stone.WHITE)
	assert_eq(p.engraving, Virtue.Pair.CHARITY)


func test_inventario_guarda_e_conta_por_cor() -> void:
	var inv := Inventory.new()
	inv.add(_pedra(SkillData.Stone.RED))
	inv.add(_pedra(SkillData.Stone.RED))
	inv.add(_pedra(SkillData.Stone.YELLOW))
	assert_eq(inv.stones.size(), 3)
	assert_eq(inv.count(SkillData.Stone.RED), 2)
	assert_eq(inv.count(SkillData.Stone.WHITE), 0)


func test_tirar_do_inventario() -> void:
	var inv := Inventory.new()
	var p := _pedra()
	inv.add(p)
	assert_true(inv.remove(p))
	assert_eq(inv.stones.size(), 0)
	assert_false(inv.remove(p))


func test_arma_comeca_com_engastes_vazios() -> void:
	var arma := WeaponData.make(3)
	assert_eq(arma.slots.size(), 3)
	assert_null(arma.slots[0])


func test_encaixar_tira_do_inventario() -> void:
	var inv := Inventory.new()
	var arma := WeaponData.make(3)
	var p := _pedra()
	inv.add(p)
	assert_true(arma.equip(1, p, inv))
	assert_eq(arma.slots[1], p)
	assert_eq(inv.stones.size(), 0)


func test_nao_encaixa_pedra_que_nao_esta_no_inventario() -> void:
	var inv := Inventory.new()
	var arma := WeaponData.make(3)
	assert_false(arma.equip(0, _pedra(), inv))
	assert_null(arma.slots[0])


func test_nao_encaixa_fora_da_arma() -> void:
	var inv := Inventory.new()
	var arma := WeaponData.make(2)
	var p := _pedra()
	inv.add(p)
	assert_false(arma.equip(5, p, inv))
	assert_eq(inv.stones.size(), 1)


func test_trocar_pedra_devolve_a_antiga() -> void:
	var inv := Inventory.new()
	var arma := WeaponData.make(3)
	var velha := _pedra(SkillData.Stone.RED)
	var nova := _pedra(SkillData.Stone.WHITE)
	inv.add(velha)
	inv.add(nova)
	arma.equip(0, velha, inv)
	arma.equip(0, nova, inv)
	assert_eq(arma.slots[0], nova)
	assert_eq(inv.stones, [velha] as Array[StoneData])


func test_desencaixar_devolve_pro_inventario() -> void:
	var inv := Inventory.new()
	var arma := WeaponData.make(3)
	var p := _pedra()
	inv.add(p)
	arma.equip(2, p, inv)
	arma.unequip(2, inv)
	assert_null(arma.slots[2])
	assert_eq(inv.stones.size(), 1)


func test_cada_faisca_usa_o_seu_engaste() -> void:
	var inv := Inventory.new()
	var arma := WeaponData.make(2)
	var a := _pedra(SkillData.Stone.RED)
	var b := _pedra(SkillData.Stone.YELLOW)
	inv.add(a)
	inv.add(b)
	arma.equip(0, a, inv)
	arma.equip(1, b, inv)
	assert_eq(arma.stone_for_spark(0), a)
	assert_eq(arma.stone_for_spark(1), b)
	assert_null(arma.stone_for_spark(2))
