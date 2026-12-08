# One-Minute / Starby's Speed Maze

## What is Starby's Speed Maze?

Starby's Speed Maze (internal name "One-Minute") is an open-source puzzle game where the player must navigate
through a large set of fast-paced mazes before the 60 second timer hits 0.

Each maze will challenge the player with different and unique gimmicks. For example:
- Timers, which increase the player's time.
- Bees, which follow a set path and kill the player on contact.
- Walls, which block the path of the player.
- Spikes, which kill the player on contact, and
- Buttons, which can disable specified spikes and walls.

## What challenge in the industry does this project address?
The game development industry is a hard industry for newcomers to break into. A lot of new developers struggle with the time commitment
that comes with making a game alongside one key common issue: scope creep. Because of these challenges, it can be hard to add projects
to a personal portfolio; a requirement for game developers seeking jobs. Because of this, we have decided to make this project completely
open-source. Anyone of any skill level can create their own branch of this project, rework existing code, add new obstacles, create new levels,
and add any other changes that they wish. Then, once finished, users can upload their work to GitHub and put their version of this project
on their personal portfolios. This eliminates the extreme time commitment that comes with the industry and allow more users to improve their skills
while also giving them something to put on their portfolio. Custom content should be fairly easy to implement, and so feel free to customize it to your will!

## How to Make a Level

The process to create a custom level is very simple. It requires the Godot 4.7.2 game engine and GDscript knowledge for any
custom assets.

### Setup
Step #1: Download the source code for the project.

Step #2: Open Godot 4.7.2 and click "Import".

Step #3: Locate the file "project.godot" and select it. This will allow you to access the project file itself.

### Level Making
Step #1: Open the project.

Step #2: Under the navigation bar (the section at the top of the screen that says "2D, 3D, Script..."), click on the '+' icon.

Step #3: On the left side of the screen, select "2D Scene" and title the created node "Level". Hit CTRL + S and save the scene to the "levels" folder.

Step #4: Right click on the Level node and click "Add Child Node". You will be creating two Node2D objects, titled as follows:
- "Tiles"
- "Entities"

Step #5: Add your level elements to the scene. Ensure that all tiles are children of the Tiles node, and Players, Stopwatches, and Bees are children
of the Entities node.

**Note:** At minimum, your level should have a Player and two tiles (one of type "Start" and one of type "End") to function. To change a tile's type,
simply click on a tile, navigate to the "Inspector" tab on the right, and change the value "Initial Type" to whatever you want.

Step #6: Once all elements have been placed into the scene, ensure all values in the Inspector tab have been set. At minimum, ensure that each tile
has a set of coordinates corresponding to its position on the screen (the higher 'x' is, the closer to the right of the screen it is. The higher 'y'
is, the closer to the bottom the tile is). Check the inspector for each element placed to ensure all properties are properly configured (more documentation
provided below).

Step #7: When you are done creating your level, open "game.gd" in the File System. This should open up the script editor for the game.

Step #8: Locate the "levels" variable near the top of the code. It should look something like this:
```
var levels = [
	load("res://levels/test_level.tscn"),
	load("res://levels/level1.tscn")
]
```

Step #9: Add your level scene into the game's list. For example, if your level scene was called "level3.tscn":
```
var levels = [
	load("res://levels/test_level.tscn"),
	load("res://levels/level1.tscn"),
  load("res://levels/level3.tscn") # <- Enter your level here. If you add multiple levels, add a comma after each "load()" function.
]
```

Step #10: Finally, right click on your Level node, click on "Attach Script", and attach the existing "level.gd" script to the node.

If you have completed all steps, then you have successfully created your level! To test it, press F5 or click the "Run Project" button
in the top right corner. Then, if everything worked, your level should show up in whatever position you added it in (levels at the top of the
level list show up first).

## Object Properties

### Level:
- **Board Area:** - The length and width of the entire board, in tiles. This is useful for ensuring the player does not go out of bounds.
  For example, if your board is a 3x2 grid, put '3' for the 'x' value and '2' for the 'y' value.

### Tile:
- **Coords:** The tile's position on the screen compared to other tiles. A higher 'x' value means the tile is closer to the right, and a higher 'y'
  value means the tile is closer to the bottom.
  **Note:** Be sure none of your tile coordinates are a lower value than 1. For example, (1, 1) is acceptable, but (0, 1) is not.

- **Initial Type:** The tile's starting type value. Possible tile types include:
   - **Path:** A tile the player can walk through.
   - **Wall:** A tile the player cannot walk through.
   - **Start:** The player's spawn location. Automatically teleports the player to the last start tile placed in the scene.
   - **Spike:** A tile that kills the player if they walk through it.
   - **Button:** Disables specified walls and spikes, using Button ID.
   - **End:** A tile that finishes the current stage and takes the player to the next one.
   - **Portal:** A tile that teleports any entities that step onto it to it's defined portal exit. Changes colour based on its portal colour value.
   - **Cracked Tile:** A tile which, upon the player stepping off of it, transforms into a spike tile.

- **Button ID:** An identifier used to determine which tiles a button will affect. If a button is pressed, it will turn all tiles with the same
  Button ID into path tiles, including itself. Multiple tiles can use the same Button ID, allowing one button to control multiple other tiles.

### Stopwatch:
- **Coords:** The stopwatch's position ont he screen compared to other tiles. Ensure the stopwatch has the same coordinates as the tile it is placed on.

- **Value:** The amount of time, in seconds, that the stopwatch will add to the timer upon collection.

### Star/Moon Bee:
- **Initial Coords:** The position on the board in which the bee starts on. Ensure the bee has the same coordinates as the tile it is placed on.

- **Initial Facing:** The direction in which the bee starts off facing. This determines the bee's movement path.
  
