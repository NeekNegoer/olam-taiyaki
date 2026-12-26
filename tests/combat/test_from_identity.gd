# Testes escritos pelo Claude (Plano 6, Tarefas 1 e 2: identidades e from_identity).
extends GutTest


func _ficha() -> IdentityData:
	var id := IdentityData.new()
	id.id = &"ben_teste"
	id.display_name = "Ben"
	id.character = &"ben"
	id.max_vigor = 20
	id.resist = {"teste": 1}
	id.skills = [
		SkillData.make(&"cortar", 4, 2, 3, SkillData.Stone.RED),
		SkillData.make(&"bloquear", 3, 1, 2, SkillData.Stone.WHITE),
	]
	# nível 2: +5 de vigor
	var n2 := LevelUpData.new()
	n2.vigor = 5
	# nível 3: Cortar +2 de poder base, +1 de bônus e uma faísca perfurante
	var n3 := LevelUpData.new()
	n3.skill_id = &"cortar"
	n3.base_power = 2
	n3.spark_bonus = 1
	n3.new_spark = SparkData.new()
	n3.new_spark.damage_type = SparkData.DamageType.PIERCE
	id.levels = [n2, n3]
	return id


func _skill(c: Combatant, skill_id: StringName) -> SkillData:
	for s in c.skills:
		if s.id == skill_id:
			return s
	return null


func test_max_level_e_niveis_mais_um():
	var id := _ficha()
	assert_eq(id.max_level(), 3)
	assert_eq(IdentityData.new().max_level(), 1, "sem níveis, só existe o nível 1")


func test_nivel_1_igual_a_ficha():
	var id := _ficha()
	var c := Combatant.from_identity(id)
	assert_eq(c.display_name, "Ben")
	assert_eq(c.max_vigor, 20)
	assert_eq(c.vigor, 20)
	assert_eq(c.level, 1)
	assert_eq(c.identity, id)
	assert_eq(c.skills.size(), 2)
	assert_eq(_skill(c, &"cortar").base_power, 4)
	assert_eq(_skill(c, &"cortar").sparks, 2)
	assert_eq(c.resist, {"teste": 1})


func test_nivel_2_soma_vigor_e_comeca_cheio():
	var c := Combatant.from_identity(_ficha(), 2)
	assert_eq(c.level, 2)
	assert_eq(c.max_vigor, 25)
	assert_eq(c.vigor, 25, "começa a luta com a vida cheia")
	assert_eq(_skill(c, &"cortar").base_power, 4, "o nível 2 não mexe em habilidade")


func test_nivel_3_soma_os_dois_niveis():
	var c := Combatant.from_identity(_ficha(), 3)
	var cortar := _skill(c, &"cortar")
	assert_eq(c.max_vigor, 25)
	assert_eq(cortar.base_power, 6)
	assert_eq(cortar.spark_bonus, 4)
	assert_eq(cortar.sparks, 3, "ganhou uma faísca")
	assert_eq(cortar.spark_at(2).damage_type, SparkData.DamageType.PIERCE)
	assert_eq(_skill(c, &"bloquear").base_power, 3, "Bloquear não muda")


func test_nivel_acima_do_maximo_vira_o_maximo():
	var c := Combatant.from_identity(_ficha(), 10)
	assert_eq(c.level, 3)
	assert_eq(c.max_vigor, 25)
	assert_eq(_skill(c, &"cortar").sparks, 3)


func test_ficha_original_nao_muda():
	var id := _ficha()
	Combatant.from_identity(id, 3)
	var cortar_da_ficha: SkillData = id.skills[0]
	assert_eq(id.max_vigor, 20)
	assert_eq(cortar_da_ficha.base_power, 4)
	assert_eq(cortar_da_ficha.spark_bonus, 3)
	assert_eq(cortar_da_ficha.sparks, 2, "a faísca nova não pode ir parar na ficha")


func test_dois_personagens_da_mesma_ficha_sao_independentes():
	var id := _ficha()
	var a := Combatant.from_identity(id)
	var b := Combatant.from_identity(id)
	_skill(a, &"cortar").base_power += 10
	_skill(a, &"cortar").spark_data[0].damage_type = SparkData.DamageType.BLUNT
	a.resist["teste"] = 5
	assert_eq(_skill(b, &"cortar").base_power, 4)
	assert_eq(_skill(b, &"cortar").spark_at(0).damage_type, SparkData.DamageType.SLASH)
	assert_eq(b.resist["teste"], 1)


func test_habilidade_de_arquivo_compartilhado_nao_muda_com_o_nivel():
	# A habilidade vem de um .tres separado (como data/skills/corte_rapido.tres)
	# e é usada por mais de uma identidade. Subir de nível não pode mudar ela.
	var caminho := "user://teste_skill_compartilhada.tres"
	ResourceSaver.save(SkillData.make(&"cortar", 4, 2, 3, SkillData.Stone.RED), caminho)
	var compartilhada: SkillData = load(caminho)
	var id := _ficha()
	id.skills = [compartilhada]
	Combatant.from_identity(id, 3)
	assert_eq(compartilhada.base_power, 4, "o arquivo compartilhado não pode ganhar o bônus do nível")
	assert_eq(compartilhada.sparks, 2)
	DirAccess.remove_absolute(caminho)
