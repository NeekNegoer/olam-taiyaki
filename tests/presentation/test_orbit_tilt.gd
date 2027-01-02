# Testes escritos pelo Claude
extends GutTest

var cam: OrbitCamera


func before_each() -> void:
	cam = OrbitCamera.new()
	add_child_autofree(cam)


func test_inclinar_ve_mais_de_cima() -> void:
	cam.tilt(50.0)
	assert_almost_eq(cam.pitch, 38.0, 0.01)
	assert_almost_eq(cam.rest_pitch, 38.0, 0.01)
	var antes := cam.position.y
	cam.apply()
	assert_gt(cam.position.y, antes, "a câmera sobe")


func test_inclinar_tem_limite() -> void:
	cam.tilt(9999.0)
	assert_eq(cam.pitch, OrbitCamera.PITCH_MAX)
	cam.tilt(-9999.0)
	assert_eq(cam.pitch, OrbitCamera.PITCH_MIN)


func test_nao_inclina_durante_o_golpe() -> void:
	cam.focused = true
	cam.tilt(50.0)
	assert_eq(cam.pitch, OrbitCamera.REST_PITCH)


func test_de_cima_ninguem_sai_da_tela() -> void:
	cam.tilt(9999.0)
	cam.apply()
	var fundo := cam.to_screen(Vector3(0, 0, -ClashStage.SLOT_GAP))
	assert_gt(fundo.y, 150.0, "quem está no fundo ainda cabe com a cabeça")
