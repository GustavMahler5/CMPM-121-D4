## Engine adapter: keeps the clock, passes keys to the Session, and draws what it holds.
## It never decides rules: those live in core/session.gd.
extends Node3D

const TICK_SECONDS := 0.1
const CAMERA_OFFSET := Vector3(0, 11, 7.5)  # above and behind the head
const DIRECTIONS := {
	"ui_up": Vector2i.UP,
	"ui_down": Vector2i.DOWN,
	"ui_left": Vector2i.LEFT,
	"ui_right": Vector2i.RIGHT,
}
const PIKMIN_COLORS := ["pikmin_red", "pikmin_blue", "pikmin_yellow"]
const LEVELS := ["res://levels/garden.txt", "res://levels/cave.txt", "res://levels/pond.txt"]
const PELLET_GOAL := 10
const PICKUP_MESSAGE_SECONDS := 2.0

var segment_colors: Array[String] = []
var session: Session
var stage: Stage
var level_index := 0
var meshes := {}  # kit piece name -> Mesh, shared by everything that shows it (Flyweight)
var segments: Array[MeshInstance3D] = []
var camera := Camera3D.new()
var pellet := MeshInstance3D.new()
var powerup_view := MeshInstance3D.new()
var hud := CanvasLayer.new()
var score_label := Label.new()
var state_label := Label.new()
var pickup_label := Label.new()
var _clock := 0.0
var _pickup_timer := 0.0


func _ready() -> void:
	meshes = Stage.load_kit()
	add_child(camera)
	pellet.mesh = meshes["pellet"]
	add_child(pellet)
	add_child(powerup_view)
	add_child(hud)
	hud.add_child(score_label)
	hud.add_child(state_label)
	hud.add_child(pickup_label)
	score_label.position = Vector2(20, 20)
	state_label.position = Vector2(500, 500)
	pickup_label.position = Vector2(400, 20)
	_load_level(0)


## Input arrives as events, so even a tap shorter than one frame is never missed.
func _unhandled_input(event: InputEvent) -> void:
	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			session.handle_event(DIRECTIONS[action])
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		_load_level(level_index)
	if event.is_action_pressed("ui_accept"):
		if session.current_state == session.GameState.CLEARED:
			_load_level((level_index + 1) % LEVELS.size())


func _process(delta: float) -> void:
	_clock += delta
	while _clock >= TICK_SECONDS * session.tick_scale():
		_clock -= TICK_SECONDS * session.tick_scale()
		session.tick()
		if session.last_pickup:
			pickup_label.text = session.last_pickup.title()
			_pickup_timer = PICKUP_MESSAGE_SECONDS
		_draw_crew()
		_draw_pellet()
		_draw_powerup()
		_draw_score()
		_draw_state()
	_pickup_timer -= delta
	if _pickup_timer <= 0:
		pickup_label.text = ""
	_follow(delta)


func _load_level(index: int) -> void:
	level_index = index
	var level := Level.from_file(LEVELS[index])
	for error in level.errors:
		push_error(error)
	session = Session.new(level.board.size, 121, level, PELLET_GOAL)
	if stage:
		stage.queue_free()
	stage = Stage.new(session.board.tiles, meshes)
	add_child(stage)
	camera.position = _center(session.crew.body[0]) + CAMERA_OFFSET
	_clock = 0
	_pickup_timer = 0
	pickup_label.text = ""
	segment_colors.clear()
	_draw_crew()
	_draw_pellet()
	_draw_powerup()
	_draw_score()
	_draw_state()


## Ease toward the head each frame, so the camera glides while the crew steps.
func _follow(delta: float) -> void:
	var target := _center(session.crew.body[0]) + CAMERA_OFFSET
	camera.position = camera.position.lerp(target, 1 - exp(-3 * delta))
	camera.look_at(camera.position - CAMERA_OFFSET)


func _draw_crew() -> void:
	var body := session.crew.body
	while segment_colors.size() < body.size():
		var rand_color = PIKMIN_COLORS.pick_random()
		segment_colors.append(rand_color)
	while segments.size() < body.size():
		var segment := MeshInstance3D.new()
		add_child(segment)
		segments.append(segment)
	var placed := Kit.layout(body)
	for i in segments.size():
		var segment := segments[i]
		segment.visible = i < body.size()
		if not segment.visible:
			continue
		var cell := body[i]
		if placed[i][0] == Kit.Piece.STRAIGHT || placed[i][0] == Kit.Piece.TURN:
			segment.mesh = meshes[segment_colors[i]]
		else:
			segment.mesh = meshes[Kit.Piece.keys()[placed[i][0]].to_lower()]
		segment.position = _center(cell)
		segment.rotation.y = placed[i][2]


func _draw_pellet() -> void:
	var cell := session.pellet.position
	pellet.position = _center(cell)


func _draw_powerup() -> void:
	powerup_view.visible = session.powerup != null
	if session.powerup:
		powerup_view.mesh = meshes.get(session.powerup.kind())
		powerup_view.position = _center(session.powerup.position)


func _draw_score() -> void:
	score_label.text = (
		"Level %d/%d   Pellets: %d/%d"
		% [level_index + 1, LEVELS.size(), session.score, PELLET_GOAL]
	)
	for p in session.active:
		score_label.text += "\n%s: %d" % [p.kind(), p.ticks_left]


func _draw_state() -> void:
	match session.current_state:
		session.GameState.WAITING:
			state_label.text = "Move to start"
		session.GameState.PLAYING:
			state_label.text = ""
		session.GameState.CLEARED:
			state_label.text = "Level cleared!\nPress Enter for the next level"
		session.GameState.END:
			state_label.text = "Score: " + str(session.score) + "\nPress R to Restart"


func _center(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0, cell.y + 0.5)
