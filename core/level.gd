class_name Level
extends RefCounted

const LEGEND := {
	"#": "wall",
	".": "floor",
	"S": "floor",
}

const START := "S"
const NO_START := Vector2i(-1, -1)

var board := Board.new()
var start := NO_START
var errors: Array[String] = []


## Read and parse level file
static func from_file(path: String) -> Level:
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty():
		var level := Level.new()
		level.add_error(path, 0, "could not read the file, or it is empty")
		return level
	return parse(text, path)


## Parse level text into a Level object
static func parse(text: String, path := "level") -> Level:
	var level := Level.new()
	var lines := text.split("\n")
	var width := -1
	var y := 0
	for i in lines.size():
		var row := lines[i].strip_edges()
		if row.is_empty():
			continue
		if width == -1:
			width = row.length()
		elif row.length() != width:
			level.add_error(path, i + 1, "row is %d wide, expected %d" % [row.length(), width])
		for x in row.length():
			var character := row[x]
			if character not in LEGEND:
				level.add_error(path, i + 1, "unknown character '%s'" % character)
				continue
			var cell := Vector2i(x, y)
			level.board.tiles[cell] = LEGEND[character]
			if character == START:
				if level.start != NO_START:
					level.add_error(path, i + 1, "more than one start (%s)" % START)
				level.start = cell
		y += 1
	level.board.size = Vector2i(maxi(width, 0), y)
	if level.start == NO_START:
		level.add_error(path, 0, "no start cell (%s)" % START)
	return level


func add_error(path: String, line: int, message: String) -> void:
	errors.append("%s:%d: %s" % [path, line, message])
