# Design

Fill this in as you go. Your partner, future teammates, and the review bot read
it to learn where your project is headed. Replace each _italic prompt_.

## Target

We will be depicting Captain Olimar, Oatchi, and the Pikmin that they collect
and lead

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item   | Group   | Done when (in your words)       |
| ------ | ------- | ------------------------------- |
| _item_ | _group_ | _what you will be able to show_ |
| _item_ | _group_ | _what you will be able to show_ |

## Words we use

Each word your project uses, what it means, and where it lives in code. A few
are already here from the starter; keep them accurate as you change things.

| Word          | Meaning                                                                               | In code                                        |
| ------------- | ------------------------------------------------------------------------------------- | ---------------------------------------------- |
| cell          | one square of the grid                                                                | `Vector2i`                                     |
| session       | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd`                 |
| tick          | one step of the rules; the crew moves one cell                                        | `Session.tick()`, `Crew.tick()`                |
| tile kind     | what a cell is made of, such as `floor` or `wall`                                     | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece         | one model in the kit: head, straight, turn, tail                                      | `Kit.Piece`, `PIECES` in `tools/build_art.py`  |
| Crew          | the whole crew; Olimar, Oatchi, and the Pikmin                                        | Crew in core/crew.gd                           |
| Pellet        | the collectables that spawn pikmin, growing the size of the crew                      | Pellet in core/pellet.gd                       |
| Segment Color | the color assigned to each pikmin (an individual segement of the crew)                | segment_colors in app/main.gd                  |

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
inspect the new asset

## Patterns, and what they bought us

Flyweight pattern in app/main.gd by sharing meshes between multiple
MeshInstance3D objects (red pikmin, blue pikmin, yellow pikmin). This helps
prevent duplication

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

| Claim                                                        | Source (link)                                                                                                      | How we checked it                                               |
| ------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------- |
| Array.pick_random() for selecting random items from an array | https://docs.godotengine.org/en/4.7/classes/class_array.html?utm_source=chatgpt.com#class-array-method-pick-random | We used this to randomly assign pikmin to the body upon growing |
