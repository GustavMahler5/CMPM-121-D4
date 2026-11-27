class_name Food
extends RefCounted

var position: Vector2i


func _init(grid_pos: Vector2i) -> void:
	position = grid_pos
