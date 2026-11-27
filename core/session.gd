## One run at the game: the board and the dragon on it, from the first tick until the
## run ends. Rules that involve more than the dragon (food, score, what the dragon can
## run into) belong here, so Dragon stays about movement and app/ only draws.
class_name Session
extends RefCounted

enum GameState { WAITING, PLAYING, END }
enum CollisionType { NONE, FOOD, SOLID }

var current_state := GameState.WAITING

var board: Board
var dragon: Dragon
var food: Food
var rng: RandomNumberGenerator
var score: int


func _init(grid_size: Vector2i, my_seed := 121) -> void:
	board = Board.bordered(grid_size)
	dragon = Dragon.new(grid_size)
	rng = RandomNumberGenerator.new()
	rng.seed = my_seed
	score = 0
	spawn_food()


func handle_event(direction: Vector2i) -> void:
	match current_state:
		GameState.WAITING:
			current_state = GameState.PLAYING
		GameState.PLAYING:
			pass
		GameState.END:
			return

	dragon.turn(direction)


func is_occupied(cell: Vector2i) -> bool:
	return board.is_solid(cell) || dragon.body.has(cell)


func get_random_cell(x_from: int, x_to: int, y_from: int, y_to: int) -> Vector2i:
	return Vector2i(rng.randi_range(x_from, x_to), rng.randi_range(y_from, y_to))


func spawn_food() -> void:
	while true:
		var try_cell = get_random_cell(1, board.size.x - 2, 1, board.size.y - 2)
		if !is_occupied(try_cell):
			food = Food.new(try_cell)
			return


func check_collision() -> CollisionType:
	var head_position := dragon.body[0]
	var body_no_head := dragon.body.slice(1)
	if board.is_solid(head_position) || body_no_head.has(head_position):
		return CollisionType.SOLID
	if head_position == food.position:
		return CollisionType.FOOD

	return CollisionType.NONE


func handle_collision(collision: CollisionType, tail: Vector2i) -> void:
	match collision:
		CollisionType.NONE:
			return
		CollisionType.FOOD:
			dragon.grow(tail)
			score += 1
			spawn_food()
		CollisionType.SOLID:
			current_state = GameState.END


## One step of the rules. TODO for D4: food, growth, and collisions with the dragon's
## own body and with solid tiles (board.is_solid). Each needs the dragon and something
## else, which is why they go here rather than in Dragon.tick.
func tick() -> void:
	if current_state != GameState.PLAYING:
		return
	var tail: Vector2i = dragon.body.back()
	dragon.tick()
	handle_collision(check_collision(), tail)
