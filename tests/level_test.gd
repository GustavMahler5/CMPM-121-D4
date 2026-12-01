extends "res://tests/test_case.gd"

const LEVEL_DIR := "res://levels/"


func _levels() -> Array[Level]:
	var levels: Array[Level] = []
	for file in DirAccess.get_files_at(LEVEL_DIR):
		if file.ends_with(".txt"):
			levels.append(Level.from_file(LEVEL_DIR + file))
	return levels


func test_there_are_at_least_three_levels() -> void:
	assert_true(_levels().size() >= 3)


func test_every_level_parses_without_errors() -> void:
	for level in _levels():
		failures.append_array(level.errors)


func test_every_start_is_clear() -> void:
	for level in _levels():
		var crew := Crew.new(level.board.size, 4, level.start)
		for cell in crew.body:
			assert_true(not level.board.is_solid(cell))
		assert_true(not level.board.is_solid(level.start + crew.heading))


func test_legend_maps_characters_to_tile_kinds() -> void:
	var level := Level.parse("###\n#S#\n###")
	assert_eq(level.board.size, Vector2i(3, 3))
	assert_eq(level.board.kind_at(Vector2i(0, 0)), "wall")
	assert_eq(level.board.kind_at(Vector2i(1, 1)), "floor")
	assert_eq(level.start, Vector2i(1, 1))


func test_unknown_character_names_the_file_and_line() -> void:
	var level := Level.parse("###\n#Sx\n###", "bad.txt")
	assert_eq(level.errors.size(), 1)
	assert_eq(level.errors[0], "bad.txt:2: unknown character 'x'")


func test_missing_start_is_an_error() -> void:
	var level := Level.parse("###\n#.#\n###")
	assert_eq(level.start, Level.NO_START)
	assert_eq(level.errors.size(), 1)


func test_reaching_the_goal_clears_the_level() -> void:
	var level := Level.parse("########\n#...S..#\n########")
	var session := Session.new(level.board.size, 121, level, 1)
	session.current_state = session.GameState.PLAYING
	session.pellet = Pellet.new(level.start + Vector2i.RIGHT)
	session.tick()
	assert_eq(session.current_state, session.GameState.CLEARED)
