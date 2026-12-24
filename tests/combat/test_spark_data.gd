# Testes escritos pelo Claude (Plano 5, Tarefa 2a: faíscas com tipo de dano e efeitos).
# Atualizado 21/12: cada habilidade detalha TODAS as faíscas; `sparks` = tamanho da lista.
# Renomeie pra test_spark_data.gd quando SparkData e EffectData existirem.
extends GutTest


func _faisca(tipo: SparkData.DamageType, efeitos: Array[EffectData] = []) -> SparkData:
	var f := SparkData.new()
	f.damage_type = tipo
	f.effects = efeitos
	return f


func _efeito(tipo: EffectData.Effect, n: int) -> EffectData:
	var e := EffectData.new()
	e.kind = tipo
	e.amount = n
	return e


func test_effect_data_guarda_tipo_e_quantidade():
	var e := _efeito(EffectData.Effect.BLEED, 2)
	assert_eq(e.kind, EffectData.Effect.BLEED)
	assert_eq(e.amount, 2)


func test_spark_data_comeca_cortante_e_sem_efeitos():
	var f := SparkData.new()
	assert_eq(f.damage_type, SparkData.DamageType.SLASH)
	assert_eq(f.effects.size(), 0)


func test_faisca_pode_ter_varios_efeitos():
	# espada flamejante: corte + sangramento + queimar
	var f := _faisca(SparkData.DamageType.SLASH, [
		_efeito(EffectData.Effect.BLEED, 1),
		_efeito(EffectData.Effect.BURN, 1),
	] as Array[EffectData])
	assert_eq(f.effects.size(), 2)
	assert_eq(f.effects[1].kind, EffectData.Effect.BURN)


func test_spark_at_pega_a_faisca_certa():
	var s := SkillData.make(&"cortar", 6, 3, 8, SkillData.Stone.RED)
	s.spark_data = [
		_faisca(SparkData.DamageType.SLASH),
		_faisca(SparkData.DamageType.SLASH),
		_faisca(SparkData.DamageType.PIERCE),
	] as Array[SparkData]
	assert_eq(s.spark_at(0).damage_type, SparkData.DamageType.SLASH)
	assert_eq(s.spark_at(2).damage_type, SparkData.DamageType.PIERCE)


func test_make_cria_uma_faisca_padrao_pra_cada_faisca():
	var s := SkillData.make(&"velha", 6, 3, 8, SkillData.Stone.RED)
	assert_eq(s.spark_data.size(), 3)
	for i in 3:
		assert_not_null(s.spark_at(i))
		assert_eq(s.spark_at(i).damage_type, SparkData.DamageType.SLASH)
		assert_eq(s.spark_at(i).effects.size(), 0)


func test_faiscas_do_make_sao_independentes():
	# mudar a faísca 0 não pode mudar a 1 (cada uma é um SparkData novo)
	var s := SkillData.make(&"cortar", 6, 2, 8, SkillData.Stone.RED)
	s.spark_at(0).damage_type = SparkData.DamageType.PIERCE
	assert_eq(s.spark_at(1).damage_type, SparkData.DamageType.SLASH)


func test_sparks_e_o_tamanho_da_lista():
	var s := SkillData.make(&"cortar", 6, 3, 8, SkillData.Stone.RED)
	assert_eq(s.sparks, 3)
	s.spark_data.append(_faisca(SparkData.DamageType.BLUNT))
	assert_eq(s.sparks, 4, "adicionar uma faísca na lista aumenta o número de faíscas")


func test_make_com_zero_faiscas():
	var s := SkillData.make(&"nada", 6, 0, 8, SkillData.Stone.RED)
	assert_eq(s.sparks, 0)
	assert_eq(s.spark_data.size(), 0)
