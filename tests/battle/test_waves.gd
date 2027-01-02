# Testes escritos pelo Claude (waves de inimigos).
extends GutTest

var ben: Combatant
var s1: Combatant
var s2: Combatant
var s3: Combatant
var b: Battle


func before_each() -> void:
	ben = Combatant.new("Ben", 20)
	s1 = Combatant.new("Shadow", 10)
	s2 = Combatant.new("Shadow", 10)
	s3 = Combatant.new("Shadow", 10)
	b = Battle.new([ben] as Array[Combatant], [s1] as Array[Combatant])
	b.add_wave([s2, s3] as Array[Combatant])


func test_comeca_na_primeira_wave() -> void:
	assert_eq(b.waves.size(), 2)
	assert_eq(b.wave_index, 0)
	assert_eq(b.enemies, b.waves[0])
	assert_true(b.has_next_wave())


func test_sem_add_wave_so_tem_uma() -> void:
	var uma := Battle.new([ben] as Array[Combatant], [s1] as Array[Combatant])
	assert_eq(uma.waves.size(), 1)
	assert_false(uma.has_next_wave())


func test_so_vence_na_ultima_wave() -> void:
	s1.take_damage(10)
	assert_eq(b.state(), Battle.State.ONGOING)
	b.next_wave()
	s2.take_damage(10)
	assert_eq(b.state(), Battle.State.ONGOING)
	s3.take_damage(10)
	assert_eq(b.state(), Battle.State.WON)


func test_next_wave_espera_todos_cairem() -> void:
	assert_false(b.next_wave())
	assert_eq(b.wave_index, 0)


func test_next_wave_troca_os_inimigos() -> void:
	s1.take_damage(10)
	assert_true(b.next_wave())
	assert_eq(b.wave_index, 1)
	assert_eq(b.enemies, [s2, s3] as Array[Combatant])
	assert_false(b.has_next_wave())


func test_next_wave_na_ultima_nao_faz_nada() -> void:
	s1.take_damage(10)
	b.next_wave()
	s2.take_damage(10)
	s3.take_damage(10)
	assert_false(b.next_wave())
	assert_eq(b.wave_index, 1)


func test_aliados_continuam_como_estavam() -> void:
	ben.take_damage(7)
	ben.add_light(-9)
	b.field.add_light(4)
	b.round_number = 3
	s1.take_damage(10)
	assert_eq(b.finish(), Battle.State.ONGOING)
	b.next_wave()
	assert_eq(ben.vigor, 13)
	assert_eq(ben.light, -9)
	assert_eq(b.field.light, 4)
	assert_eq(b.round_number, 3)


func test_todos_caidos_e_derrota_mesmo_com_wave_sobrando() -> void:
	s1.take_damage(10)
	ben.take_damage(20)
	assert_eq(b.state(), Battle.State.LOST)
	assert_false(b.next_wave())


func test_derrota_volta_para_a_primeira_wave() -> void:
	s1.take_damage(10)
	b.next_wave()
	s2.take_damage(4)
	ben.take_damage(20)
	assert_eq(b.finish(), Battle.State.LOST)
	assert_eq(b.wave_index, 0)
	assert_eq(b.enemies, [s1] as Array[Combatant])
	assert_eq(s1.vigor, 10)
	assert_eq(s2.vigor, 10)
	assert_eq(ben.vigor, 20)
