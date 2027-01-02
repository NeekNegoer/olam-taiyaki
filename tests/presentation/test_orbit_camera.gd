# Testes escritos pelo Claude
extends GutTest

var cam: OrbitCamera


func before_each() -> void:
	cam = OrbitCamera.new()
	add_child_autofree(cam)


func test_camera_fica_na_distancia_certa() -> void:
	assert_almost_eq(cam.position.distance_to(cam.center), OrbitCamera.REST_DISTANCE, 0.01)


func test_camera_olha_para_o_centro() -> void:
	var direcao := (cam.center - cam.position).normalized()
	assert_almost_eq(direcao, -cam.basis.z, Vector3.ONE * 0.01)


func test_perto_fica_maior_que_longe() -> void:
	assert_gt(cam.scale_at(Vector3(0, 0, 2)), cam.scale_at(Vector3(0, 0, -2)))
	assert_almost_eq(cam.scale_at(cam.center), 1.0, 0.01)
