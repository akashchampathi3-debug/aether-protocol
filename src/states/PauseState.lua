PauseState = setmetatable({}, {__index = BaseState})
PauseState.__index = PauseState

function PauseState:new()
    local state = BaseState:new()
    setmetatable(state, PauseState)
    return state
end

function PauseState:enter(params)
    self.playState = params.playState
    self.selected = 1
    self.options = {"RESUME COMBAT", "RESTART PROTOCOL", "QUIT TO TITLE"}
end

function PauseState:render()
    -- Render frozen arena underneath
    if self.playState then
        self.playState:render()
    end

    love.graphics.setColor(0.01, 0.02, 0.04, 0.78)
    love.graphics.rectangle("fill", 0, 0, 1280, 720)

    local bw, bh = 480, 310
    local bx, by = (1280 - bw) / 2, (720 - bh) / 2
    love.graphics.setColor(0.05, 0.07, 0.12, 0.96)
    love.graphics.rectangle("fill", bx, by, bw, bh, 10, 10)
    love.graphics.setLineWidth(2)
    love.graphics.setColor(0.1, 0.95, 1.0, 0.9)
    love.graphics.rectangle("line", bx, by, bw, bh, 10, 10)
    love.graphics.setLineWidth(1)

    love.graphics.setFont(gFonts.large)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf("SYSTEM PAUSED", bx, by + 28, bw, "center")

    love.graphics.setFont(gFonts.medium)
    for i, opt in ipairs(self.options) do
        local y = by + 108 + (i - 1) * 54
        if i == self.selected then
            love.graphics.setColor(0.1, 0.95, 1.0, 1)
            love.graphics.printf("> " .. opt .. " <", bx, y, bw, "center")
        else
            love.graphics.setColor(0.65, 0.75, 0.85, 0.9)
            love.graphics.printf(opt, bx, y, bw, "center")
        end
    end
end

function PauseState:keypressed(key)
    if key == "escape" or key == "p" then
        gStateMachine.current = self.playState
    elseif key == "up" or key == "w" then
        self.selected = (self.selected - 2) % #self.options + 1
        gAudio:play("switch", 0.05)
    elseif key == "down" or key == "s" then
        self.selected = self.selected % #self.options + 1
        gAudio:play("switch", 0.05)
    elseif key == "return" or key == "kpenter" then
        if self.selected == 1 then
            gStateMachine.current = self.playState
        elseif self.selected == 2 then
            gStateMachine:change("play", {wave = 1})
        else
            gStateMachine:change("title")
        end
    end
end