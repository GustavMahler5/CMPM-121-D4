class_name Powerup
extends RefCounted

var position: Vector2i
var ticks_left := 0


func kind() -> String:
	return "powerup"


func title() -> String:
	return kind()


func duration() -> int:
	return 0


func can_spawn(_session: Session) -> bool:
	return true


func apply(_session: Session) -> void:
	pass


func prevents_crash(_session: Session) -> bool:
	return false


func tick_scale() -> float:
	return 1.0
