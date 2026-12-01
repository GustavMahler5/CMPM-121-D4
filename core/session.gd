## One run at the game: the board and the crew on it, from the first tick until the
## run ends. Rules that involve more than the crew (pellet, score, what the crew can
## run into) belong here, so Crew stays about movement and app/ only draws.
class_name Session
extends RefCounted

enum GameState { WAITING, PLAYING, END, CLEARED }
enum CollisionType { NONE, PELLET, SOLID }

var current_state := GameState.WAITING

var board: Board
var crew: Crew
var pellet: Pellet
var rng: RandomNumberGenerator
var score: int
var goal := 0


func _init(grid_size: Vector2i, my_seed := 121, level: Level = null, pellet_goal := 0) -> void:
	if level:
		board = level.board
		crew = Crew.new(level.board.size, 4, level.start)
	else:
		board = Board.bordered(grid_size)
		crew = Crew.new(grid_size)
	rng = RandomNumberGenerator.new()
	rng.seed = my_seed
	score = 0
	goal = pellet_goal
	spawn_pellet()


func handle_event(direction: Vector2i) -> void:
	match current_state:
		GameState.WAITING:
			current_state = GameState.PLAYING
		GameState.PLAYING:
			pass
		GameState.END:
			return

	crew.turn(direction)


func is_occupied(cell: Vector2i) -> bool:
	return board.is_solid(cell) || crew.body.has(cell)


func get_random_cell(x_from: int, x_to: int, y_from: int, y_to: int) -> Vector2i:
	return Vector2i(rng.randi_range(x_from, x_to), rng.randi_range(y_from, y_to))


func spawn_pellet() -> void:
	while true:
		var try_cell = get_random_cell(1, board.size.x - 2, 1, board.size.y - 2)
		if !is_occupied(try_cell):
			pellet = Pellet.new(try_cell)
			return


func check_collision() -> CollisionType:
	var head_position := crew.body[0]
	var body_no_head := crew.body.slice(1)
	if board.is_solid(head_position) || body_no_head.has(head_position):
		return CollisionType.SOLID
	if head_position == pellet.position:
		return CollisionType.PELLET

	return CollisionType.NONE


func handle_collision(collision: CollisionType, tail: Vector2i) -> void:
	match collision:
		CollisionType.NONE:
			return
		CollisionType.PELLET:
			crew.grow(tail)
			score += 1
			if goal > 0 and score >= goal:
				current_state = GameState.CLEARED
			spawn_pellet()
		CollisionType.SOLID:
			current_state = GameState.END


## One step of the rules. TODO for D4: pellet, growth, and collisions with the crew's
## own body and with solid tiles (board.is_solid). Each needs the crew and something
## else, which is why they go here rather than in Crew.tick.
func tick() -> void:
	if current_state != GameState.PLAYING:
		return
	var tail: Vector2i = crew.body.back()
	crew.tick()
	handle_collision(check_collision(), tail)
