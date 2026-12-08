extends "res://tests/test_case.gd"


func _playing_session(grid := Vector2i(20, 20), length := 4) -> Session:
	var session := Session.new(grid)
	session.crew = Crew.new(grid, length)
	session.pellet = Pellet.new(Vector2i(1, 1))
	session.current_state = session.GameState.PLAYING
	return session


func test_oatchi_rush_lets_the_crew_pass_through_itself() -> void:
	var session := _playing_session(Vector2i(20, 20), 5)
	session.pick_up(OatchiRush.new())
	for heading in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		session.crew.heading = heading
		session.tick()
	assert_eq(session.current_state, session.GameState.PLAYING)


func test_oatchi_rush_does_not_stop_walls() -> void:
	var session := _playing_session()
	session.pick_up(OatchiRush.new())
	session.crew.body[0] = Vector2i(18, 10)
	session.crew.heading = Vector2i.RIGHT
	session.tick()
	assert_eq(session.current_state, session.GameState.END)


func test_oatchi_rush_wears_off() -> void:
	var session := _playing_session(Vector2i(200, 20))
	var rush := OatchiRush.new()
	session.pick_up(rush)
	for i in rush.duration():
		session.tick()
	assert_true(session.active.is_empty())


func test_whistle_dismisses_three_pikmin() -> void:
	var session := _playing_session(Vector2i(20, 20), 8)
	session.pick_up(Whistle.new())
	assert_eq(session.crew.body.size(), 5)


func test_whistle_never_shrinks_below_the_minimum() -> void:
	var session := _playing_session(Vector2i(20, 20), 5)
	session.pick_up(Whistle.new())
	assert_eq(session.crew.body.size(), Crew.MIN_LENGTH)


func test_whistle_only_spawns_with_a_long_crew() -> void:
	var session := _playing_session()
	assert_true(not Whistle.new().can_spawn(session))
	session.crew = Crew.new(Vector2i(20, 20), 7)
	assert_true(Whistle.new().can_spawn(session))


func test_whistle_can_spawn_with_a_long_crew() -> void:
	var kinds := []
	for i in 50:
		var session := Session.new(Vector2i(20, 20), i)
		session.crew = Crew.new(Vector2i(20, 20), 8)
		session.spawn_powerup()
		kinds.append(session.powerup.kind())


func test_ultra_bitter_spray_slows_the_game() -> void:
	var session := _playing_session()
	assert_almost_eq(session.tick_scale(), 1.0)
	session.pick_up(UltraBitterSpray.new())
	assert_almost_eq(session.tick_scale(), 2.0)


func test_powerup_never_spawns_on_the_crew_a_wall_or_the_pellet() -> void:
	for i in 200:
		var session := Session.new(Vector2i(10, 10), i)
		session.spawn_powerup()
		var cell := session.powerup.position
		assert_true(not session.is_occupied(cell))
		assert_true(cell != session.pellet.position)


func test_every_powerup_has_its_own_kind() -> void:
	var kinds := PowerupRegistry.all().map(func(p: Powerup): return p.kind())
	for kind in kinds:
		assert_eq(kinds.count(kind), 1)


func test_picking_up_a_powerup_is_reported_for_one_tick() -> void:
	var session := _playing_session()
	session.pick_up(OatchiRush.new())
	assert_eq(session.last_pickup.title(), "Oatchi Rush! Run through your crew")
	session.tick()
	assert_true(session.last_pickup == null)
