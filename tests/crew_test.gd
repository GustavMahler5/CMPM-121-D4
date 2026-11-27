extends "res://tests/test_case.gd"


func test_moves_one_cell_per_tick() -> void:
	var crew := Crew.new(Vector2i(10, 10), 3)
	crew.tick()
	assert_eq(crew.body, [Vector2i(6, 5), Vector2i(5, 5), Vector2i(4, 5)])


func test_reversing_into_the_neck_is_ignored() -> void:
	var crew := Crew.new(Vector2i(10, 10))
	crew.turn(Vector2i.LEFT)
	crew.tick()
	assert_eq(crew.heading, Vector2i.RIGHT)


func test_two_quick_turns_apply_on_successive_ticks() -> void:
	var crew := Crew.new(Vector2i(10, 10))
	crew.turn(Vector2i.UP)
	crew.turn(Vector2i.LEFT)
	crew.tick()
	assert_eq(crew.heading, Vector2i.UP)
	crew.tick()
	assert_eq(crew.heading, Vector2i.LEFT)


func test_doesnt_wrap_at_the_edge() -> void:
	var crew := Crew.new(Vector2i(10, 10))
	for i in 5:
		crew.tick()
	assert(!(crew.body[0] == Vector2i(0, 5)))
