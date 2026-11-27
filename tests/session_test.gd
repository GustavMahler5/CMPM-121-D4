extends "res://tests/test_case.gd"


func test_a_tick_moves_the_crew_head() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.current_state = session.GameState.PLAYING
	session.tick()
	assert_eq(session.crew.body[0], Vector2i(6, 5))


func test_the_crew_starts_on_open_floor_inside_a_wall() -> void:
	var session := Session.new(Vector2i(10, 10))
	assert_true(session.board.is_solid(Vector2i(0, 0)))
	assert_true(not session.board.is_solid(session.crew.body[0]))


func test_eating_grows_body() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.current_state = session.GameState.PLAYING
	var crew_length := session.crew.body.size()
	var crew_head_position := session.crew.body[0]
	crew_head_position += session.crew.heading
	session.pellet = Pellet.new(crew_head_position)
	session.tick()
	assert_true(crew_length + 1 == session.crew.body.size())


func test_pellet_doesnt_spawn_on_body() -> void:
	var found_overlap := false
	for i in range(1000):
		var session := Session.new(Vector2i(10, 10), i)
		if session.crew.body.has(session.pellet.position):
			found_overlap = true
			break
	assert_true(!found_overlap)


func test_eating_increases_score() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.current_state = session.GameState.PLAYING
	var score := session.score
	var crew_head_position := session.crew.body[0]
	crew_head_position += session.crew.heading
	session.pellet = Pellet.new(crew_head_position)
	session.tick()
	assert_true(score + 1 == session.score)


func test_tick_doesnt_move_during_waiting_state() -> void:
	var session := Session.new(Vector2i(10, 10))
	var crew_head_position := session.crew.body[0]
	session.tick()
	assert_eq(crew_head_position, session.crew.body[0])


func test_tick_doesnt_move_during_end_state() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.current_state = session.GameState.END
	var crew_head_position := session.crew.body[0]
	session.tick()
	assert_eq(crew_head_position, session.crew.body[0])


func test_wall_collision_ends_game() -> void:
	var horizontal_limit = 10
	var session := Session.new(Vector2i(horizontal_limit, 10))
	session.current_state = session.GameState.PLAYING
	session.crew.heading = Vector2i.RIGHT
	session.crew.body[0] = Vector2i(horizontal_limit - 1, 5)
	session.tick()
	assert_eq(session.current_state, session.GameState.END)


func test_body_collision_ends_game() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.crew = Crew.new(Vector2i(10, 10), 5)
	session.current_state = session.GameState.PLAYING
	session.crew.heading = Vector2i.RIGHT
	session.tick()
	assert_eq(session.current_state, session.GameState.PLAYING)
	session.crew.heading = Vector2i.DOWN
	session.tick()
	assert_eq(session.current_state, session.GameState.PLAYING)
	session.crew.heading = Vector2i.LEFT
	session.tick()
	assert_eq(session.current_state, session.GameState.PLAYING)
	session.crew.heading = Vector2i.UP
	session.tick()
	assert_eq(session.current_state, session.GameState.END)


func test_near_tail_collision_is_safe() -> void:
	var session := Session.new(Vector2i(10, 10))
	session.crew = Crew.new(Vector2i(10, 10), 4)
	session.current_state = session.GameState.PLAYING
	session.crew.heading = Vector2i.RIGHT
	session.tick()
	assert_eq(session.current_state, session.GameState.PLAYING)
	session.crew.heading = Vector2i.DOWN
	session.tick()
	assert_eq(session.current_state, session.GameState.PLAYING)
	session.crew.heading = Vector2i.LEFT
	session.tick()
	assert_eq(session.current_state, session.GameState.PLAYING)
	session.crew.heading = Vector2i.UP
	session.tick()
	assert_eq(session.current_state, session.GameState.PLAYING)
