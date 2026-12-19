require("src/StateMachine")
require("src/AudioEngine")
require("src/ParticleSystem")
require("src/FloatingText")
require("src/Bullet")
require("src/Pylon")
require("src/Player")
require("src/Enemy")
require("src/Boss")

require("src/states/BaseState")
require("src/states/TitleState")
require("src/states/PlayState")
require("src/states/UpgradeState")
require("src/states/PauseState")
require("src/states/VictoryState")
require("src/states/GameOverState")

function love.load()
    math.randomseed(os.time())
    love.graphics.setDefaultFilter("linear", "linear")

    gFonts = {
        small  = love.graphics.newFont(14),
        medium = love.graphics.newFont(20),
        large  = love.graphics.newFont(30),
        title  = love.graphics.newFont(54)
    }

    gAudio = AudioEngine:new()

    gStateMachine = StateMachine:new({
        title    = function() return TitleState:new() end,
        play     = function() return PlayState:new() end,
        upgrade  = function() return UpgradeState:new() end,
        pause    = function() return PauseState:new() end,
        victory  = function() return VictoryState:new() end,
        gameover = function() return GameOverState:new() end
    })

    gStateMachine:change("title")
end

function love.update(dt)
    local clampedDt = math.min(dt, 0.05)
    gStateMachine:update(clampedDt)
end

function love.draw()
    gStateMachine:render()
end

function love.keypressed(key)
    gStateMachine:keypressed(key)
end

function love.mousepressed(x, y, button)
    gStateMachine:mousepressed(x, y, button)
end