VictoryState = setmetatable({}, {__index = BaseState})
VictoryState.__index = VictoryState

function VictoryState:new()
    local state = BaseState:new()
    setmetatable(state, VictoryState)
    return state
end

function VictoryState:enter(params)
    self.score = params.score or 0
    self.kills = params.kills or 0
    self.selected = 1
    self.options = {"PLAY AGAIN", "MAIN MENU"}
    gAudio:play("upgrade", 0)
end

function VictoryState:render()
    love.graphics.setColor(0.02, 0.04, 0.07, 1)
    love.graphics.rectangle("fill", 0, 0, 1280, 720)

    love.graphics.setFont(gFonts.title)
    love.graphics.setColor(0.15, 1.0, 0.75, 1)
    love.graphics.printf("PROTOCOL COMPLETE", 0, 130, 1280, "center")

    love.graphics.setFont(gFonts.medium)
    love.graphics.setColor(0.85, 0.92, 1.0, 1)
    love.graphics.printf("OVERLORD-X NEUTRALIZED // ARENA SECURED", 0, 205, 1280, "center")

    -- Stats summary panel
    local bw, bh = 520, 160
    local bx, by = (1280 - bw) / 2, 265
    love.graphics.setColor(0.05, 0.08, 0.14, 0.95)
    love.graphics.rectangle("fill", bx, by, bw, bh, 10, 10)
    love.graphics.setLineWidth(2)
    love.graphics.setColor(0.15, 1.0, 0.75, 0.8)
    love.graphics.rectangle("line", bx, by, bw, bh, 10, 10)
    love.graphics.setLineWidth(1)

    love.graphics.setFont(gFonts.large)
    love.graphics.setColor(1, 0.88, 0.25, 1)
    love.graphics.printf("FINAL SCORE: " .. self.score, bx, by + 32, bw, "center")

    love.graphics.setFont(gFonts.medium)
    love.graphics.setColor(0.1, 0.95, 1.0, 1)
    love.graphics.printf("HOSTILES ELIMINATED: " .. self.kills, bx, by + 94, bw, "center")

    love.graphics.setFont(gFonts.large)
    for i, opt in ipairs(self.options) do
        local y = 485 + (i - 1) * 56
        if i == self.selected then
            love.graphics.setColor(0.15, 1.0, 0.75, 1)
            love.graphics.printf(">  " .. opt .. "  <", 0, y, 1280, "center")
        else
            love.graphics.setColor(0.6, 0.7, 0.82, 0.85)
            love.graphics.printf(opt, 0, y, 1280, "center")
        end
    end
end

function VictoryState:keypressed(key)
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