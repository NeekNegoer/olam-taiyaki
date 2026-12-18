# Testes escritos pelo Claude (Plano 4, Tarefa 6c: textos da cena da batalha). Textos em inglês (18/12).
extends GutTest


func test_status_mostra_nome_vigor_e_luz():
	var ben := Combatant.new("Ben", 20)
	ben.take_damage(5)
	ben.add_light(-3)
	assert_eq(BattleScene.status_text(ben), "Ben  Vigor 15/20  Light -3")


func test_status_de_apagado():
	var ben := Combatant.new("Ben", 20)
	ben.take_damage(20)
	assert_eq(BattleScene.status_text(ben), "Ben  Vigor 0/20  Light 0  (Extinguished)")


func test_alvo_normal_so_o_nome():
	var s := SkillData.make(&"corte", 3, 2, 1, SkillData.Stone.RED)
	var sombra := Combatant.new("Sombra", 20)
	assert_eq(BattleScene.target_text(s, sombra), "Sombra")


func test_alvo_fraco_mostra_porcentagem():
	var s := SkillData.make(&"corte", 3, 2, 1, SkillData.Stone.RED)
	s.pair = Virtue.Pair.HUMILITY
	var sombra := Combatant.new("Sombra", 20)
	sombra.resist[Virtue.Pair.HUMILITY] = Resistance.Tier.WEAK
	assert_eq(BattleScene.target_text(s, sombra), "Sombra (+50%)")


func test_alvo_resistente_mostra_negativo():
	var s := SkillData.make(&"corte", 3, 2, 1, SkillData.Stone.RED)
	s.pair = Virtue.Pair.HUMILITY
	var sombra := Combatant.new("Sombra", 20)
	sombra.resist[Virtue.Pair.HUMILITY] = Resistance.Tier.RESISTANT
	assert_eq(BattleScene.target_text(s, sombra), "Sombra (-50%)")
