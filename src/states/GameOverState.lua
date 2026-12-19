GameOverState = setmetatable({}, {__index = BaseState})
GameOverState.__index = GameOverState

function GameOverState:new()
    local state = BaseState:new()
    setmetatable(state, GameOverState)
    return state
end

function GameOverState:enter(params)
    self.score = params.score or 0
    self.wave = params.wave or 1
    self.kills = params.kills or 0
    self.selected = 1
    self.options = {"REBOOT SYSTEM", "MAIN MENU"}
end

function GameOverState:render()
    love.graphics.setColor(0.03, 0.02, 0.04, 1)
    love.graphics.rectangle("fill", 0, 0, 1280, 720)

    love.graphics.setFont(gFonts.title)
    love.graphics.setColor(1.0, 0.22, 0.35, 1)
    love.graphics.printf("SIGNAL LOST", 0, 130, 1280, "center")

    love.graphics.setFont(gFonts.medium)
    love.graphics.setColor(0.85, 0.75, 0.8, 1)
    love.graphics.printf("CORE INTEGRITY DEPLETED ON WAVE " .. self.wave, 0, 205, 1280, "center")

    local bw, bh = 520, 160
    local bx, by = (1280 - bw) / 2, 265
    love.graphics.setColor(0.07, 0.04, 0.08, 0.95)
    love.graphics.rectangle("fill", bx, by, bw, bh, 10, 10)
    love.graphics.setLineWidth(2)
    love.graphics.setColor(1.0, 0.22, 0.35, 0.8)
    love.graphics.rectangle("line", bx, by, bw, bh, 10, 10)
    love.graphics.setLineWidth(1)

    love.graphics.setFont(gFonts.large)
    love.graphics.setColor(1, 0.88, 0.25, 1)
    love.graphics.printf("SCORE: " .. self.score, bx, by + 32, bw, "center")

    love.graphics.setFont(gFonts.medium)
    love.graphics.setColor(0.85, 0.85, 0.92, 1)
    love.graphics.printf("HOSTILES ELIMINATED: " .. self.kills, bx, by + 94, bw, "center")

    love.graphics.setFont(gFonts.large)
    for i, opt in ipairs(self.options) do
        local y = 485 + (i - 1) * 56
        if i == self.selected then
            love.graphics.setColor(1.0, 0.25, 0.78, 1)
            love.graphics.printf(">  " .. opt .. "  <", 0, y, 1280, "center")
        else
            love.graphics.setColor(0.6, 0.65, 0.75, 0.85)
            love.graphics.printf(opt, 0, y, 1280, "center")
        end
    end
end

function GameOverState:keypressed(key)
    if key == "up" or key == "w" or key == "down" or key == "s" then
        self.selected = (self.selected == 1) and 2 or 1
        gAudio:play("switch", 0.05)
    elseif key == "return" or key == "kpenter" or key == "space" then
        if self.selected == 1 then
            gStateMachine:change("play", {wave = 1})
        else
            gStateMachine:change("title")
        end
    elseif key == "escape" then
        gStateMachine:change("title")
    end
end