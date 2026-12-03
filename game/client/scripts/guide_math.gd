class_name GuideMath
extends RefCounted
## Direção da seta de orientação do HUD. Só cliente.


## Ângulo na tela (radianos, 0 = à frente, positivo = à direita) de um deslocamento `to` no mundo, com a câmera girada `yaw`.
static func screen_angle(to: Vector3, yaw: float) -> float:
	var right := to.x * cos(yaw) - to.z * sin(yaw)
	var forward := -to.x * sin(yaw) - to.z * cos(yaw)
	return atan2(right, forward)
