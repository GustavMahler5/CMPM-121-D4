## One run at the game: the board and the crew on it, from the first tick until the
## run ends. Rules that involve more than the crew (pellet, score, what the crew can
## run into) belong here, so Crew stays about movement and app/ only draws.
class_name Session
extends RefCounted

enum GameState { WAITING, PLAYING, END, CLEARED }
enum CollisionType { NONE, PELLET, POWERUP, SOLID }

const POWERUP_CHANCE := 0.4
const POWERUP_LIFETIME := 60

var current_state := GameState.WAITING

var board: Board
var crew: Crew
var pellet: Pellet
var powerup: Powerup
var powerup_age := 0
var active: Array[Powerup] = []
var last_pickup: Powerup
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
		_:
			return

	crew.turn(direction)


func is_occupied(cell: Vector2i) -> bool:
	return board.is_solid(cell) || crew.body.has(cell)


func is_free(cell: Vector2i) -> bool:
	if is_occupied(cell):
		return false
	if pellet and pellet.position == cell:
		return false
	return not (powerup and powerup.position == cell)


func get_random_cell(x_from: int, x_to: int, y_from: int, y_to: int) -> Vector2i:
	return Vector2i(rng.randi_range(x_from, x_to), rng.randi_range(y_from, y_to))


func random_free_cell() -> Vector2i:
	var free: Array[Vector2i] = []
	for cell in board.tiles:
		if is_free(cell):
			free.append(cell)
	if free.is_empty():
		return Vector2i(-1, -1)
	return free[rng.randi_range(0, free.size() - 1)]


func spawn_pellet() -> void:
	pellet = Pellet.new(random_free_cell())


func spawn_powerup() -> void:
	var choices := PowerupRegistry.all().filter(func(p: Powerup): return p.can_spawn(self))
	if choices.is_empty():
		return
	var cell := random_free_cell()
	if cell == Vector2i(-1, -1):
		return
	powerup = choices[rng.randi_range(0, choices.size() - 1)]
	powerup.position = cell
	powerup_age = 0


func pick_up(picked: Powerup) -> void:
	last_pickup = picked
	powerup = null
	picked.apply(self)
	picked.ticks_left = picked.duration()
	if picked.ticks_left > 0:
		active.append(picked)


func crash_prevented() -> bool:
	return active.any(func(p: Powerup): return p.prevents_crash(self))


func tick_scale() -> float:
	var scale := 1.0
	for p in active:
		scale *= p.tick_scale()
	return scale


func check_collision() -> CollisionType:
	var head_position := crew.body[0]
	var body_no_head := crew.body.slice(1)
	if board.is_solid(head_position) || body_no_head.has(head_position):
		return CollisionType.SOLID
	if head_position == pellet.position:
		return CollisionType.PELLET
	if powerup and head_position == powerup.position:
		return CollisionType.POWERUP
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
			if powerup == null and rng.randf() < POWERUP_CHANCE:
				spawn_powerup()
		CollisionType.POWERUP:
			pick_up(powerup)
		CollisionType.SOLID:
			if not crash_prevented():
				current_state = GameState.END


## One step of the rules: count down active powerups, move, then see what the head hit.
func tick() -> void:
	if current_state != GameState.PLAYING:
		return
	last_pickup = null
	if powerup:
		powerup_age += 1
		if powerup_age > POWERUP_LIFETIME:
			powerup = null
	for i in range(active.size() - 1, -1, -1):
		active[i].ticks_left -= 1
		if active[i].ticks_left <= 0:
			active.remove_at(i)
	var tail: Vector2i = crew.body.back()
	crew.tick()
	handle_collision(check_collision(), tail)
