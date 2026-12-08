# Testes escritos pelo Claude (Plano 3, Tarefa 9: base dos diálogos).
extends GutTest

var enosh := Speaker.make("Enosh")
var ben := Speaker.make("Ben")


func _falas() -> Array[DialogueLine]:
	var l: Array[DialogueLine] = [
		DialogueLine.make(enosh, "Olá"),        # 3 letras
		DialogueLine.make(ben, "Bom dia, Enosh"),
	]
	return l


func test_fala_guarda_quem_fala_e_o_texto() -> void:
	var f := DialogueLine.make(enosh, "Olá")
	assert_eq(f.speaker.display_name, "Enosh")
	assert_eq(f.text, "Olá")


func test_comeca_na_primeira_fala_sem_letras() -> void:
	var r := DialogueRunner.new()
	r.start(_falas())
	assert_eq(r.current().speaker, enosh)
	assert_eq(r.visible_chars(), 0)
	assert_true(r.is_typing())
	assert_false(r.done)


func test_lista_vazia_ja_termina() -> void:
	var r := DialogueRunner.new()
	var vazia: Array[DialogueLine] = []
	r.start(vazia)
	assert_true(r.done)


func test_letras_aparecem_com_o_tempo() -> void:
	var r := DialogueRunner.new()
	r.start(_falas())
	r.update(1.0 / DialogueRunner.CHARS_PER_SECOND * 2)  # tempo de 2 letras
	assert_eq(r.visible_chars(), 2)
	r.update(10.0)  # muito tempo: não passa do tamanho do texto
	assert_eq(r.visible_chars(), 3)
	assert_false(r.is_typing())


func test_avancar_digitando_completa_o_texto() -> void:
	var r := DialogueRunner.new()
	r.start(_falas())
	r.advance()
	assert_eq(r.current().speaker, enosh)  # continua na mesma fala
	assert_eq(r.visible_chars(), 3)
	assert_false(r.is_typing())


func test_avancar_com_texto_completo_passa_pra_proxima() -> void:
	var r := DialogueRunner.new()
	r.start(_falas())
	r.advance()  # completa
	r.advance()  # próxima
	assert_eq(r.current().speaker, ben)
	assert_eq(r.visible_chars(), 0)


func test_depois_da_ultima_fala_termina() -> void:
	var r := DialogueRunner.new()
	r.start(_falas())
	for i in 4:
		r.advance()
	assert_true(r.done)


func test_segurar_um_segundo_pula_tudo() -> void:
	var r := DialogueRunner.new()
	r.start(_falas())
	r.hold(0.5, true)
	assert_false(r.done)
	assert_almost_eq(r.hold_progress(), 0.5, 0.001)
	r.hold(0.5, true)
	assert_true(r.done)


func test_soltar_zera_o_segurar() -> void:
	var r := DialogueRunner.new()
	r.start(_falas())
	r.hold(0.8, true)
	r.hold(0.1, false)
	assert_eq(r.hold_progress(), 0.0)
	r.hold(0.8, true)
	assert_false(r.done)


func test_pular_termina() -> void:
	var r := DialogueRunner.new()
	r.start(_falas())
	r.skip()
	assert_true(r.done)
