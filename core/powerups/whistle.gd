class_name Whistle
extends Powerup

const DISMISSED := 3


func kind() -> String:
	return "whistle"


func can_spawn(session: Session) -> bool:
	return session.crew.body.size() >= Crew.MIN_LENGTH + DISMISSED


func apply(session: Session) -> void:
	session.crew.shrink(DISMISSED)
