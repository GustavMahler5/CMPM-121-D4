class_name OatchiRush
extends Powerup


func kind() -> String:
	return "oatchi_rush"


func duration() -> int:
	return 50


func prevents_crash(session: Session) -> bool:
	return not session.board.is_solid(session.crew.body[0])
