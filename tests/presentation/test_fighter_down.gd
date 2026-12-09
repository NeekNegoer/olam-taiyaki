# Testes escritos pelo Claude (Plano 3, Tarefa 7: Apagado no palco).
# Apagado: pose "down", corpo escurecido e a fileira de faíscas toda apagada.
extends GutTest

const FIGHTER_SCENE := preload("res://scenes/combat/fighter.tscn")


func _fighter(nomes: Array) -> Fighter:
	var sf := SpriteFrames.new()
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	for n in nomes:
		if not sf.has_animation(n):
			sf.add_animation(n)
		sf.add_frame(n, ImageTexture.create_from_image(img))
	var f: Fighter = FIGHTER_SCENE.instantiate()
	f.frames = sf
	add_child_autofree(f)
	return f


func test_apagado_toca_a_pose_down() -> void:
	var f := _fighter(["default", "idle", "down"])
	f.show_down(3)
	assert_eq(f.body.animation, &"down")


func test_apagado_escurece_o_corpo() -> void:
	var f := _fighter(["default", "idle"])
	f.show_down(3)
	assert_eq(f.modulate, Fighter.DOWN_COLOR)


func test_apagado_mostra_as_faiscas() -> void:
	var f := _fighter(["default", "idle"])
	f.show_down(3)
	assert_eq(f.spark_row.get_child_count(), 3)


func test_voltar_tira_o_escuro() -> void:
	var f := _fighter(["default", "idle", "down"])
	f.show_down(3)
	f.revive()
	assert_eq(f.modulate, Color.WHITE)
	assert_eq(f.body.animation, &"idle")
