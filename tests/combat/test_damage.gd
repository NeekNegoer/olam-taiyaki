# Testes escritos pelo Claude (Plano 3, Tarefa 5: dano final e porcentagem na tela).
extends GutTest

func _skill(pair: Virtue.Pair) -> SkillData:
	var s := SkillData.make(&"a", 4, 3, 2, SkillData.Stone.RED)
	s.pair = pair
	return s


func test_dano_normal_nao_muda() -> void:
	var alvo := Combatant.new("Alvo", 50)
	assert_eq(Damage.final(10, _skill(Virtue.Pair.CHARITY), alvo), 10)


func test_dano_fraco_e_fatal() -> void:
	var alvo := Combatant.new("Alvo", 50)
	alvo.resist[Virtue.Pair.CHARITY] = Resistance.Tier.WEAK
	alvo.resist[Virtue.Pair.PATIENCE] = Resistance.Tier.FATAL
	assert_eq(Damage.final(10, _skill(Virtue.Pair.CHARITY), alvo), 15)
	assert_eq(Damage.final(10, _skill(Virtue.Pair.PATIENCE), alvo), 20)


func test_dano_arredonda() -> void:
	var alvo := Combatant.new("Alvo", 50)
	alvo.resist[Virtue.Pair.CHARITY] = Resistance.Tier.WEAK
	alvo.resist[Virtue.Pair.HUMILITY] = Resistance.Tier.STURDY
	assert_eq(Damage.final(7, _skill(Virtue.Pair.CHARITY), alvo), 11) # 10.5
	assert_eq(Damage.final(6, _skill(Virtue.Pair.HUMILITY), alvo), 2) # 1.5


func test_imune_nao_toma_dano() -> void:
	var alvo := Combatant.new("Alvo", 50)
	alvo.resist[Virtue.Pair.CHARITY] = Resistance.Tier.IMMUNE
	assert_eq(Damage.final(30, _skill(Virtue.Pair.CHARITY), alvo), 0)


func test_porcentagem_pra_tela() -> void:
	var alvo := Combatant.new("Alvo", 50)
	alvo.resist[Virtue.Pair.CHARITY] = Resistance.Tier.WEAK
	alvo.resist[Virtue.Pair.PATIENCE] = Resistance.Tier.FATAL
	alvo.resist[Virtue.Pair.HUMILITY] = Resistance.Tier.RESISTANT
	alvo.resist[Virtue.Pair.DILIGENCE] = Resistance.Tier.IMMUNE
	assert_eq(Damage.preview_percent(_skill(Virtue.Pair.CHARITY), alvo), 50)
	assert_eq(Damage.preview_percent(_skill(Virtue.Pair.PATIENCE), alvo), 100)
	assert_eq(Damage.preview_percent(_skill(Virtue.Pair.HUMILITY), alvo), -50)
	assert_eq(Damage.preview_percent(_skill(Virtue.Pair.DILIGENCE), alvo), -100)
	assert_eq(Damage.preview_percent(_skill(Virtue.Pair.TEMPERANCE), alvo), 0)
