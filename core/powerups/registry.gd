## Every powerup the game can spawn. A new powerup is a new file plus one entry here.
class_name PowerupRegistry
extends RefCounted


static func all() -> Array[Powerup]:
	return [OatchiRush.new(), Whistle.new(), UltraBitterSpray.new()]
