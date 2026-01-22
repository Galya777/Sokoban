-- Sokoban Game in Lua using Love2D

local game = require('game')
local levels = require('level')

function love.load()
    game.init()
    -- Load the first level
    game.loadLevel(levels[game.currentLevel])
    -- Set window size: board + text area
    local boardWidth = #game.board[1] * game.TILE_SIZE
    local boardHeight = #game.board * game.TILE_SIZE
    local textWidth = 300
    love.window.setMode(boardWidth + textWidth, boardHeight, {resizable = false})
    love.window.setTitle("Sokoban")
    love.graphics.setBackgroundColor(0.2, 0.2, 0.2)
end

function love.keypressed(key)
    local moved = false
    if key == 'up' or key == 'w' then
        moved = game.movePlayer(0, -1)
    elseif key == 'down' or key == 's' then
        moved = game.movePlayer(0, 1)
    elseif key == 'left' or key == 'a' then
        moved = game.movePlayer(-1, 0)
    elseif key == 'right' or key == 'd' then
        moved = game.movePlayer(1, 0)
    elseif key == 'r' then
        game.loadLevel(levels[game.currentLevel]) -- Reset level
    elseif key == 'n' and game.gameWon then
        game.currentLevel = game.currentLevel + 1
        if game.currentLevel > #levels then
            game.currentLevel = 1 -- Loop back
        end
        game.loadLevel(levels[game.currentLevel])
    elseif key == 'u' then
        game.undo()
    end
    if moved then
        game.playMoveSound()
    end
end

function love.update(dt)
    -- Game logic updates if needed
end

function love.draw()
    game.drawBoard()
    -- Draw UI text on the right
    local boardWidth = #game.board[1] * game.TILE_SIZE
    love.graphics.setColor(1, 1, 1)
    love.graphics.print("Level: " .. game.currentLevel, boardWidth + 10, 10)
    love.graphics.print("Controls:", boardWidth + 10, 40)
    love.graphics.print("Arrows/WASD: Move", boardWidth + 10, 60)
    love.graphics.print("R: Reset", boardWidth + 10, 80)
    love.graphics.print("U: Undo", boardWidth + 10, 100)
    love.graphics.print("N: Next Level", boardWidth + 10, 120)
    if game.gameWon then
        love.graphics.setColor(0, 1, 0)
        love.graphics.print("You Win!", boardWidth + 10, 150)
        love.graphics.print("Press N for next level", boardWidth + 10, 170)
    end
end