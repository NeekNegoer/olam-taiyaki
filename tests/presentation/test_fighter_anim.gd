# Testes escritos pelo Claude (animações dos sprites de combate).
# Convenção dos nomes no SpriteFrames: "idle", "hit", "clash", "down",
# e um por golpe de cada habilidade: "<id da habilidade>_<número do golpe, começando em 1>".
extends GutTest

const FIGHTER_SCENE := preload("res://scenes/combat/fighter.tscn")


func _frames(nomes: Array) -> SpriteFrames:
	var sf := SpriteFrames.new()
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	for n in nomes:
		if not sf.has_animation(n):
			sf.add_animation(n)
		sf.add_frame(n, ImageTexture.create_from_image(img))
	return sf


func _fighter(nomes: Array) -> Fighter:
	var f: Fighter = FIGHTER_SCENE.instantiate()
	f.frames = _frames(nomes)
	add_child_autofree(f)
	return f


func test_comeca_tocando_idle() -> void:
	var f := _fighter(["default", "idle", "hit"])
	assert_eq(f.body.animation, &"idle")
	assert_true(f.body.is_playing())


func test_pose_que_existe() -> void:
	var f := _fighter(["default", "idle", "hit"])
	f.play_pose(&"hit")
	assert_eq(f.body.animation, &"hit")


func test_pose_que_falta_volta_pro_idle() -> void:
	var f := _fighter(["default", "idle"])
	f.play_pose(&"clash")
	assert_eq(f.body.animation, &"idle")


func test_cada_golpe_tem_sua_animacao() -> void:
	var f := _fighter(["default", "idle", "golpe_1", "golpe_2"])
	assert_eq(f.hit_anim(&"golpe", 0), &"golpe_1")
	assert_eq(f.hit_anim(&"golpe", 1), &"golpe_2")


func test_golpe_sem_desenho_usa_o_ultimo_que_existe() -> void:
	# Habilidade com 3 faíscas e só 2 desenhos: o 3º golpe repete o 2º.
	var f := _fighter(["default", "idle", "golpe_1", "golpe_2"])
	assert_eq(f.hit_anim(&"golpe", 2), &"golpe_2")


func test_habilidade_sem_desenho_usa_idle() -> void:
	var f := _fighter(["default", "idle"])
	assert_eq(f.hit_anim(&"aperto", 0), &"idle")


func test_lutador_sem_frames_nao_quebra() -> void:
	var f: Fighter = FIGHTER_SCENE.instantiate()
	add_child_autofree(f)
	f.play_pose(&"hit")
	assert_eq(f.hit_anim(&"golpe", 0), &"idle")
