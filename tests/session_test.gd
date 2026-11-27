extends "res://tests/test_case.gd"


func test_a_tick_moves_the_dragon_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.tick()
	assert_eq(session.dragon.body[0], Vector2i(6, 5))


func test_the_dragon_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.dragon.body[0]))


func test_eating_grows_body() -> void:
	var session := Session.new(Vector2i(10, 10))
	var dragon_length := session.dragon.body.size()
	var dragon_head_position := session.dragon.body[0]
	dragon_head_position += session.dragon.heading
	session.food = Food.new(dragon_head_position)
	session.tick()
	assert_true(dragon_length + 1 == session.dragon.body.size())


func test_food_doesnt_spawn_on_body() -> void:
	var found_overlap := false
	for i in range(1000):
		var session := Session.new(Vector2i(10, 10), i)
		if session.dragon.body.has(session.food.position):
			found_overlap = true
			break
	assert_true(!found_overlap)


func test_eating_increases_score() -> void:
	var session := Session.new(Vector2i(10, 10))
	var score := session.score
	var dragon_head_position := session.dragon.body[0]
	dragon_head_position += session.dragon.heading
	session.food = Food.new(dragon_head_position)
	session.tick()
	assert_true(score + 1 == session.score)
