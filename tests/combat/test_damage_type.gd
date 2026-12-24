# Testes escritos pelo Claude (Plano 5, Tarefa 2b: resistência por tipo de dano).
extends GutTest


func _skill(tipos: Array, pair := Virtue.Pair.CHARITY) -> SkillData:
	var s := SkillData.make(&"teste", 5, tipos.size(), 2, SkillData.Stone.RED)
	s.pair = pair
	for i in tipos.size():
		s.spark_data[i].damage_type = tipos[i]
	return s


func test_type_mult_padrao_e_normal():
	var alvo := Combatant.new("Alvo", 50)
	assert_eq(alvo.type_mult(SparkData.DamageType.SLASH), 1.0)
	assert_eq(alvo.type_mult(SparkData.DamageType.PIERCE), 1.0)


func test_type_mult_usa_a_tabela_de_resistencia():
	var alvo := Combatant.new("Alvo", 50)
	alvo.type_resist = {SparkData.DamageType.PIERCE: Resistance.Tier.WEAK}
	assert_eq(alvo.type_mult(SparkData.DamageType.PIERCE), 1.5)
	assert_eq(alvo.type_mult(SparkData.DamageType.BLUNT), 1.0)


func test_final_sem_indice_continua_como_antes():
	var alvo := Combatant.new("Alvo", 50)
	assert_eq(Damage.final(10, _skill([SparkData.DamageType.SLASH]), alvo), 10)


func test_final_usa_o_tipo_da_faisca_do_acerto():
	var alvo := Combatant.new("Alvo", 50)
	alvo.type_resist = {SparkData.DamageType.PIERCE: Resistance.Tier.WEAK}
	var s := _skill([SparkData.DamageType.SLASH, SparkData.DamageType.PIERCE])
	assert_eq(Damage.final(10, s, alvo, 0), 10, "faísca 0 é cortante")
	assert_eq(Damage.final(10, s, alvo, 1), 15, "faísca 1 é perfurante e o alvo é fraco")


func test_final_multiplica_par_e_tipo():
	var alvo := Combatant.new("Alvo", 50)
	alvo.resist = {Virtue.Pair.CHARITY: Resistance.Tier.WEAK}          # x1.5
	alvo.type_resist = {SparkData.DamageType.BLUNT: Resistance.Tier.RESISTANT}  # x0.5
	var s := _skill([SparkData.DamageType.BLUNT])
	assert_eq(Damage.final(10, s, alvo, 0), 8, "10 x 1.5 x 0.5 = 7.5, arredonda pra 8")


func test_imune_ao_tipo_zera_o_dano():
	var alvo := Combatant.new("Alvo", 50)
	alvo.type_resist = {SparkData.DamageType.SLASH: Resistance.Tier.IMMUNE}
	assert_eq(Damage.final(30, _skill([SparkData.DamageType.SLASH]), alvo, 0), 0)


func test_indice_da_faisca_conta_as_perdidas_no_comeco():
	# Habilidade de 3 faíscas que perdeu 1 no clash: sobram 2 acertos,
	# e eles são as faíscas 1 e 2 (a 0 foi a perdida).
	assert_eq(Battle.spark_index_for_hit(3, 2, 0), 1)
	assert_eq(Battle.spark_index_for_hit(3, 2, 1), 2)
	# Golpe direto, sem perda: acerto i é a faísca i.
	assert_eq(Battle.spark_index_for_hit(3, 3, 0), 0)
	assert_eq(Battle.spark_index_for_hit(3, 3, 2), 2)


func test_from_identity_copia_type_resist():
	var id := IdentityData.new()
	id.display_name = "Teste"
	id.max_vigor = 10
	id.type_resist = {SparkData.DamageType.PIERCE: Resistance.Tier.WEAK}
	var a := Combatant.from_identity(id)
	assert_eq(a.type_mult(SparkData.DamageType.PIERCE), 1.5)
	a.type_resist[SparkData.DamageType.PIERCE] = Resistance.Tier.IMMUNE
	assert_eq(id.type_resist[SparkData.DamageType.PIERCE], Resistance.Tier.WEAK, "a ficha não muda")


# Passo 5: a porcentagem na tela usa a média de todas as faíscas.
func test_preview_sem_resistencia_de_tipo_continua_igual():
	var alvo := Combatant.new("Alvo", 50)
	alvo.resist = {Virtue.Pair.CHARITY: Resistance.Tier.WEAK}
	assert_eq(Damage.preview_percent(_skill([SparkData.DamageType.SLASH, SparkData.DamageType.SLASH]), alvo), 50)


func test_preview_faz_a_media_das_faiscas():
	var alvo := Combatant.new("Alvo", 50)
	alvo.type_resist = {SparkData.DamageType.PIERCE: Resistance.Tier.WEAK}
	# 1 perfurante (x1.5) e 1 cortante (x1.0): média x1.25
	var s := _skill([SparkData.DamageType.PIERCE, SparkData.DamageType.SLASH])
	assert_eq(Damage.preview_percent(s, alvo), 25)


func test_preview_multiplica_par_e_tipo():
	var alvo := Combatant.new("Alvo", 50)
	alvo.resist = {Virtue.Pair.CHARITY: Resistance.Tier.WEAK}
	alvo.type_resist = {SparkData.DamageType.BLUNT: Resistance.Tier.RESISTANT}
	assert_eq(Damage.preview_percent(_skill([SparkData.DamageType.BLUNT]), alvo), -25, "1.5 x 0.5 = 0.75")


func test_preview_de_habilidade_sem_faiscas_nao_quebra():
	var alvo := Combatant.new("Alvo", 50)
	var s := SkillData.new()
	assert_eq(Damage.preview_percent(s, alvo), 0)
