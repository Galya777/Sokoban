-- Game logic for Sokoban

local game = {}

-- Constants
game.TILE_SIZE = 64
game.WALL = '#'
game.FLOOR = ' '
game.PLAYER = '@'
game.BOX = '$'
game.GOAL = '.'
game.BOX_ON_GOAL = '*'
game.PLAYER_ON_GOAL = '+'

-- Images
local images = {}
-- Sounds
local sounds = {}

function game.init()
    -- Load images if available
    local function loadImage(path)
        local success, img = pcall(love.graphics.newImage, path)
        return success and img or nil
    end
    images.floor = loadImage('assets/floor.png')
    images.wall = loadImage('assets/wall.png')
    images.player = loadImage('assets/player.png')
    images.box = loadImage('assets/box.png')
    images.goal = loadImage('assets/goal.png')
    images.box_on_goal = loadImage('assets/box_on_goal.png')
    images.player_on_goal = loadImage('assets/player_on_goal.png')

    -- Load sounds if available
    local function loadSound(path)
        local success, sound = pcall(love.audio.newSource, path, 'static')
        return success and sound or nil
    end
    sounds.move = loadSound('assets/move.mp3')
    sounds.win = loadSound('assets/win.mp3')
end

-- Game state
game.board = {}
game.playerX, game.playerY = 0, 0
game.numGoals = 0
game.numBoxesOnGoals = 0
game.gameWon = false
game.currentLevel = 1

-- History for undo
local history = {}

local function deepCopy(t)
    if type(t) ~= 'table' then return t end
    local copy = {}
    for k, v in pairs(t) do
        copy[k] = deepCopy(v)
    end
    return copy
end

function game.loadLevel(lvl)
    game.board = {}
    game.numGoals = 0
    game.numBoxesOnGoals = 0
    game.gameWon = false
    history = {}
    for y, row in ipairs(lvl) do
        game.board[y] = {}
        for x = 1, #row do
            local char = row:sub(x, x)
            game.board[y][x] = char
            if char == game.PLAYER or char == game.PLAYER_ON_GOAL then
                game.playerX, game.playerY = x, y
            elseif char == game.GOAL or char == game.PLAYER_ON_GOAL or char == game.BOX_ON_GOAL then
                game.numGoals = game.numGoals + 1
            end
            if char == game.BOX_ON_GOAL then
                game.numBoxesOnGoals = game.numBoxesOnGoals + 1
            end
        end
    end
end

function game.canMove(x, y)
    return game.board[y] and game.board[y][x] and game.board[y][x] ~= game.WALL
end

function game.isBox(x, y)
    local tile = game.board[y][x]
    return tile == game.BOX or tile == game.BOX_ON_GOAL
end

function game.isGoal(x, y)
    local tile = game.board[y][x]
    return tile == game.GOAL or tile == game.BOX_ON_GOAL or tile == game.PLAYER_ON_GOAL
end

function game.movePlayer(dx, dy)
    table.insert(history, {board = deepCopy(game.board), playerX = game.playerX, playerY = game.playerY, numBoxesOnGoals = game.numBoxesOnGoals})
    local nx, ny = game.playerX + dx, game.playerY + dy
    if not game.canMove(nx, ny) then return false end

    local nextTile = game.board[ny][nx]
    if game.isBox(nx, ny) then
        -- Try to push box
        local bx, by = nx + dx, ny + dy
        if not game.canMove(bx, by) or game.isBox(bx, by) then return false end
        -- Move box
        local boxTile = game.board[ny][nx]
        local newBoxTile = game.isGoal(bx, by) and game.BOX_ON_GOAL or game.BOX
        game.board[by][bx] = newBoxTile
        game.board[ny][nx] = game.isGoal(nx, ny) and game.GOAL or game.FLOOR
        -- Update box count
        if boxTile == game.BOX and newBoxTile == game.BOX_ON_GOAL then
            game.numBoxesOnGoals = game.numBoxesOnGoals + 1
        elseif boxTile == game.BOX_ON_GOAL and newBoxTile == game.BOX then
            game.numBoxesOnGoals = game.numBoxesOnGoals - 1
        end
    end

    -- Move player
    local playerTile = game.board[game.playerY][game.playerX]
    local newPlayerTile = game.isGoal(nx, ny) and game.PLAYER_ON_GOAL or game.PLAYER
    game.board[ny][nx] = newPlayerTile
    game.board[game.playerY][game.playerX] = (playerTile == game.PLAYER_ON_GOAL) and game.GOAL or game.FLOOR
    game.playerX, game.playerY = nx, ny
    if game.numBoxesOnGoals == game.numGoals then
        game.gameWon = true
        if sounds.win then love.audio.play(sounds.win) end
    end
    return true
end

function game.playMoveSound()
    if sounds.move then love.audio.play(sounds.move) end
end

function game.undo()
    if #history > 0 then
        local state = table.remove(history)
        game.board = state.board
        game.playerX = state.playerX
        game.playerY = state.playerY
        game.numBoxesOnGoals = state.numBoxesOnGoals
        game.gameWon = false
    end
end

function game.drawBoard()
    -- Draw the board
    for y, row in ipairs(game.board) do
        for x, tile in ipairs(row) do
            local px = (x-1) * game.TILE_SIZE
            local py = (y-1) * game.TILE_SIZE
            local img = nil
            if tile == game.FLOOR then
                img = images.floor
            elseif tile == game.WALL then
                img = images.wall
            elseif tile == game.PLAYER then
                img = images.player
            elseif tile == game.PLAYER_ON_GOAL then
                img = images.player_on_goal
            elseif tile == game.BOX then
                img = images.box
            elseif tile == game.BOX_ON_GOAL then
                img = images.box_on_goal
            elseif tile == game.GOAL then
                img = images.goal
            end
            if img then
                love.graphics.setColor(1, 1, 1)
                local scaleX = game.TILE_SIZE / img:getWidth()
                local scaleY = game.TILE_SIZE / img:getHeight()
                love.graphics.draw(img, px, py, 0, scaleX, scaleY)
            else
                -- Fallback to procedural graphics
                if tile == game.FLOOR then
                    love.graphics.setColor(0.9, 0.9, 0.9)
                    love.graphics.rectangle("fill", px, py, game.TILE_SIZE, game.TILE_SIZE)
                elseif tile == game.WALL then
                    love.graphics.setColor(0.4, 0.4, 0.4)
                    love.graphics.rectangle("fill", px, py, game.TILE_SIZE, game.TILE_SIZE)
                    love.graphics.setColor(0.2, 0.2, 0.2)
                    love.graphics.rectangle("line", px, py, game.TILE_SIZE, game.TILE_SIZE)
                elseif tile == game.PLAYER or tile == game.PLAYER_ON_GOAL then
                    love.graphics.setColor(0, 0.8, 0)
                    love.graphics.circle("fill", px + game.TILE_SIZE/2, py + game.TILE_SIZE/2, game.TILE_SIZE/2 - 2)
                    love.graphics.setColor(0, 0.5, 0)
                    love.graphics.circle("line", px + game.TILE_SIZE/2, py + game.TILE_SIZE/2, game.TILE_SIZE/2 - 2)
                elseif tile == game.BOX or tile == game.BOX_ON_GOAL then
                    love.graphics.setColor(0.8, 0.4, 0)
                    love.graphics.rectangle("fill", px + 2, py + 2, game.TILE_SIZE - 4, game.TILE_SIZE - 4)
                    love.graphics.setColor(0.5, 0.2, 0)
                    love.graphics.rectangle("line", px + 2, py + 2, game.TILE_SIZE - 4, game.TILE_SIZE - 4)
                elseif tile == game.GOAL then
                    love.graphics.setColor(0, 0, 0.8)
                    love.graphics.circle("fill", px + game.TILE_SIZE/2, py + game.TILE_SIZE/2, game.TILE_SIZE/2 - 2)
                    love.graphics.setColor(0, 0, 0.5)
                    love.graphics.circle("line", px + game.TILE_SIZE/2, py + game.TILE_SIZE/2, game.TILE_SIZE/2 - 2)
                end
            end
        end
    end
end

return game