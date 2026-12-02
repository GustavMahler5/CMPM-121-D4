# Design

Fill this in as you go. Your partner, future teammates, and the review bot read
it to learn where your project is headed. Replace each _italic prompt_.

## Target

We will be depicting Captain Olimar, Oatchi, and the Pikmin that they collect
and lead

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item                 | Group    | Done when (in your words)                                                                                                                                                        |
| -------------------- | -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Levels in text files | Language | Three levels in `levels/` load from text through a legend; a parser test loads every level, and a test checks that every start is clear                                          |
| Powerups             | Systems  | Three powerups (Oatchi Rush, Whistle, Ultra-bitter spray), each its own class with the same interface; a fourth needs only a new file and one registry line, and each has a test |

## Words we use

Each word your project uses, what it means, and where it lives in code. A few
are already here from the starter; keep them accurate as you change things.

| Word          | Meaning                                                                               | In code                                          |
| ------------- | ------------------------------------------------------------------------------------- | ------------------------------------------------ |
| cell          | one square of the grid                                                                | `Vector2i`                                       |
| session       | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd`                   |
| tick          | one step of the rules; the crew moves one cell                                        | `Session.tick()`, `Crew.tick()`                  |
| tile kind     | what a cell is made of, such as `floor` or `wall`                                     | `Board.TILES`, `TILES` in `tools/build_art.py`   |
| piece         | one model in the kit: head, straight, turn, tail                                      | `Kit.Piece`, `PIECES` in `tools/build_art.py`    |
| Crew          | the whole crew; Olimar, Oatchi, and the Pikmin                                        | Crew in core/crew.gd                             |
| Pellet        | the collectables that spawn pikmin, growing the size of the crew                      | Pellet in core/pellet.gd                         |
| Segment Color | the color assigned to each pikmin (an individual segement of the crew)                | segment_colors in app/main.gd                    |
| level         | one board read from a text file, plus the cell where the crew starts                  | `Level` in `core/level.gd`, `levels/*.txt`       |
| legend        | which character in a level file means which tile kind                                 | `Level.LEGEND` in `core/level.gd`                |
| goal          | pellets needed to clear a level                                                       | `PELLET_GOAL` in `app/main.gd`, `Session.goal`   |
| cleared       | the state after reaching the goal; Enter loads the next level                         | `GameState.CLEARED` in `core/session.gd`         |
| powerup       | a pickup that changes the rules for a while                                           | `Powerup` in `core/powerup.gd`, `core/powerups/` |
| active        | powerups picked up and still running                                                  | `Session.active`                                 |
| registry      | the list of every powerup the game can spawn                                          | `PowerupRegistry` in `core/powerups/registry.gd` |

## Where things live

Rules live inside the core directory. session.gd manages the game state,
collision, pellet management, growth, and scoring. crew.gd manages the crew's
movement, direction, and body. board.gd builds the environment. kit.gd
determines the orientation of the models

Visuals live inside the app directiory. main.gd passes player input to Session
which updates the gamestate and passes back the information to main.gd which
redraws the entities

## Adding a tile kind

You can add new tiles to Board.TILES in core/board.gd then create a build
function in tools/build_art.py. Then run deno task art and deno task kit to
inspect the new asset. To use the new tile in levels, give it a character in
`Level.LEGEND` in `core/level.gd`.

## Levels in text files

Each level is a text file in `levels/` (`garden.txt`, `cave.txt`, `pond.txt`),
one character per cell. `Level.from_file()` in `core/level.gd` reads a file into
a `Board` and a start cell.

| Character | Tile kind                                  |
| --------- | ------------------------------------------ |
| `#`       | wall                                       |
| `.`       | floor                                      |
| `S`       | floor, where the crew starts (exactly one) |

A level file needs rows of equal width, walls around the edge, and floor on the
three cells left of `S` and the one to its right, because the crew starts facing
right with its body trailing left.

**Adding a level:** draw a new `.txt` in `levels/` and add its path to `LEVELS`
in `app/main.gd`. No rules change.

**Clearing a level:** eat `PELLET_GOAL` pellets. `Session` switches to
`CLEARED`, and Enter loads the next level. After a crash, R retries the same
level.

**Errors:** the parser never stops on a bad file. `Level.errors` lists each
problem as `file:line: message`, and `app/main.gd` prints them.

**Web build:** Godot does not export `.txt` files by default, so the Web preset
in `export_presets.cfg` has `include_filter="levels/*"`.

**Tests** (`tests/level_test.gd`): every level parses with no errors, every
start is clear, the legend maps characters to tile kinds, an unknown character
and a missing start are reported, and reaching the goal clears the level.

**Try it:** `deno task dev`, eat 10 pellets in the garden, press Enter for the
cave.

## Powerups

After each pellet there is a 40% chance a powerup appears, if none is on the
board.

| Powerup            | Effect                                                                 | Spawns when            |
| ------------------ | ---------------------------------------------------------------------- | ---------------------- |
| Oatchi Rush        | the crew can pass through itself for 50 ticks; walls still end the run | any time               |
| Whistle            | dismisses the last 3 Pikmin, never below 4                             | the crew has 7 or more |
| Ultra-bitter spray | the game runs at half speed for 50 ticks                               | any time               |

None of them adds to the score, so they help the player survive without making
the 10-pellet goal easier.

**How it works (Strategy):** every powerup extends `Powerup` in
`core/powerup.gd` and answers the same questions: `kind()`, `duration()`,
`can_spawn(session)`, `apply(session)`, `prevents_crash(session)`, and
`tick_scale()`. `Session` only ever calls these, so it never checks which
powerup it holds.

**Adding a powerup:** make a new file in `core/powerups/` that extends
`Powerup`, add one entry to `PowerupRegistry.all()`, and add a model with the
same name as `kind()` to `ITEMS` in `tools/build_art.py`. No change to
`Session`.

**Tests** (`tests/powerup_test.gd`): one or more per powerup, plus a test that a
powerup never spawns on the crew, a wall, or the pellet, and one that every
powerup has its own `kind()`.

**Try it:** `deno task dev` and eat pellets until a powerup appears. Its timer
shows under the score.

## Patterns, and what they bought us

Flyweight pattern in app/main.gd by sharing meshes between multiple
MeshInstance3D objects (red pikmin, blue pikmin, yellow pikmin). This helps
prevent duplication

Type Object in `core/board.gd` and `core/level.gd`: a tile kind is data in
`Board.TILES`, and a level is data in a text file. Adding either needs no new
rules code.

Strategy in `core/powerup.gd` and `core/powerups/`: each powerup is its own
class behind one small interface. This follows the open/closed principle: a new
powerup is added as a new file plus one registry line, and `Session` is not
edited.

## One idea we carried over

_Pick one idea you used earlier this quarter in TypeScript (for example a
Command queue, a core kept apart from the framework, data-driven content, or a
boundary gate) and describe its transfer at three levels:_

When concerns such rules or a renderer are interwoven meaning that they know of
each others existence and what they do, testing and modifying aspects of them
become more complex. For example changing the presentation might affect the
rules and vice versa. Separation of logic and presentation is something we did
in previous projects that we brought to this project as well. We keep all rules
inside the core directory and the presentation inside the app directory. These
separations can be seen in our separation of folders, modules, and classes.

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for
the versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends
on one.

| Claim                                                                                           | Source (link)                                                                                                      | How we checked it                                                                                                    |
| ----------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ | -------------------------------------------------------------------------------------------------------------------- |
| Array.pick_random() for selecting random items from an array                                    | https://docs.godotengine.org/en/4.7/classes/class_array.html?utm_source=chatgpt.com#class-array-method-pick-random | We used this to randomly assign pikmin to the body upon growing                                                      |
| `FileAccess.get_file_as_string()` reads a whole file, and returns an empty string if it fails   | https://docs.godotengine.org/en/4.7/classes/class_fileaccess.html#class-fileaccess-method-get-file-as-string       | `Level.from_file()` uses it; `test_every_level_parses_without_errors` loads every level                              |
| `DirAccess.get_files_at()` lists the files in a folder                                          | https://docs.godotengine.org/en/4.7/classes/class_diraccess.html#class-diraccess-method-get-files-at               | `tests/level_test.gd` uses it to find every level                                                                    |
| Non-resource files such as `.txt` must be added to an export filter to be included in the build | https://docs.godotengine.org/en/4.7/tutorials/export/exporting_projects.html#resource-options                      | Set `include_filter="levels/*"`, ran `deno task build` and `deno task preview`, and loaded the garden in the browser |
