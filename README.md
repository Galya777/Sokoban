# Sokoban

A classic Sokoban puzzle game implemented in Lua using the Love2D framework.

## Description

Sokoban is a puzzle game where the player pushes boxes around a warehouse, trying to get them to storage locations. The challenge is that the player can only push boxes, not pull them, and can only push one box at a time.

## Features

- **22 Levels**: Progressive difficulty with various puzzle layouts
- **Image-Based Graphics**: Custom sprites for all game elements with procedural fallbacks
- **Sound Effects**: Audio feedback for moves and level completion
- **Undo Functionality**: Undo moves to correct mistakes
- **Level Progression**: Automatic advancement to the next level upon completion
- **Clean UI**: Game board on the left, controls and info on the right

## Requirements

- [Love2D](https://love2d.org/) game framework (version 11.0 or later)

## Installation

### Install Love2D

**On Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install love
```

**Using Snap:**
```bash
sudo snap install love --classic
```

**Other Platforms:** Download from the official Love2D website.

### Run the Game

Navigate to the game directory and run:
```bash
love .
```

## Controls

- **Movement**: Arrow keys or WASD
- **Reset Level**: R
- **Undo Move**: U
- **Next Level**: N (when level is completed)

## Game Structure

- `main.lua`: Main entry point and Love2D callbacks
- `game.lua`: Core game logic and rendering
- `level.lua`: Level definitions
- `assets/`: Graphics and sound files
  - `floor.png`, `wall.png`, `player.png`, `box.png`, `goal.png`, `box_on_goal.png`, `player_on_goal.png`
  - `move.mp3`, `win.mp3`

## Assets

The game supports custom graphics and sounds. Place the following files in the `assets/` directory:

### Images (64x64 PNG recommended)
- `floor.png`: Floor tile
- `wall.png`: Wall tile
- `player.png`: Player character
- `box.png`: Box
- `goal.png`: Goal location
- `box_on_goal.png`: Box on goal
- `player_on_goal.png`: Player on goal

### Sounds (MP3 format)
- `move.mp3`: Sound played on player movement
- `win.mp3`: Sound played when level is completed

If assets are missing or fail to load, the game uses procedural graphics and no sound.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contributing

Feel free to submit issues, feature requests, or pull requests to improve the game.

## Credits

- Game concept: Classic Sokoban puzzle
- Implementation: Built with Love2D framework
- Graphics: Custom assets (provide your own or use procedural fallbacks)