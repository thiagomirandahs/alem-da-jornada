extends RefCounted


func test_a_frente_e_zero() -> String:
	return _expect(0.0, GuideMath.screen_angle(Vector3(0, 0, -5), 0.0))


func test_a_direita_e_a_esquerda() -> String:
	return _expect(PI / 2.0, GuideMath.screen_angle(Vector3(5, 0, 0), 0.0)) \
		+ _expect(-PI / 2.0, GuideMath.screen_angle(Vector3(-5, 0, 0), 0.0))


func test_a_camera_girada_muda_a_seta() -> String:
	# com a câmera virada 90 graus para a esquerda (olhando para -x), um alvo em -x está à frente
	return _expect(0.0, GuideMath.screen_angle(Vector3(-5, 0, 0), PI / 2.0))


func _expect(expected: float, actual: float) -> String:
	return "" if is_equal_approx(wrapf(expected - actual, -PI, PI) + 1.0, 1.0) else "esperado %.3f, obtido %.3f" % [expected, actual]
