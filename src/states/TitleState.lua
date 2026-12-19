TitleState = setmetatable({}, {__index = BaseState})
TitleState.__index = TitleState

function TitleState:new()
    local state = BaseState:new()
    setmetatable(state, TitleState)
    return state
end

function TitleState:enter()
    self.timer = 0
    self.selected = 1
    self.options = {"LAUNCH PROTOCOL", "EXIT SYSTEM"}
    self.bgParticles = {}
    for _ = 1, 55 do
        table.insert(self.bgParticles, {
            x = math.random(0, 1280),
            y = math.random(0, 720),
            vy = -20 - math.random() * 45,
            size = 1.5 + math.random() * 2.5,
            color = (math.random() < 0.5) and POLARITY_COLORS.cyan or POLARITY_COLORS.magenta
        })
    end
end

function TitleState:update(dt)
    self.timer = self.timer + dt
    for _, p in ipairs(self.bgParticles) do
        p.y = p.y + p.vy * dt
        if p.y < -10 then
            p.y = 730
            p.x = math.random(0, 1280)
        end
    end
end

function TitleState:render()
    -- Deep space cyber backdrop
    love.graphics.setColor(0.025, 0.032, 0.055, 1)
    love.graphics.rectangle("fill", 0, 0, 1280, 720)

    -- Perspective cyber grid
    love.graphics.setColor(0.07, 0.14, 0.24, 0.5)
    local offset = (self.timer * 28) % 60
    for x = 0, 1280, 60 do
        love.graphics.line(x, 0, x, 720)
    end
    for y = offset, 720, 60 do
        love.graphics.line(0, y, 1280, y)
    end

    -- Floating neon embers
    love.graphics.setBlendMode("add")
    for _, p in ipairs(self.bgParticles) do
        love.graphics.setColor(p.color[1], p.color[2], p.color[3], 0.55)
        love.graphics.circle("fill", p.x, p.y, p.size)
    end
    love.graphics.setBlendMode("alpha")

    -- Title Glow & Header
    local pulse = 0.5 + 0.5 * math.sin(self.timer * 3)
    love.graphics.setFont(gFonts.title)
    love.graphics.setColor(0.1, 0.95, 1.0, 0.25 + pulse * 0.2)
    love.graphics.printf("AETHER PROTOCOL", 3, 113, 1280, "center")
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.printf("AETHER PROTOCOL", 0, 110, 1280, "center")

    love.graphics.setFont(gFonts.medium)
    love.graphics.setColor(1.0, 0.22, 0.78, 0.95)
    love.graphics.printf("DUAL-POLARITY TETHER ARENA  //  CS50G FINAL PROJECT", 0, 182, 1280, "center")

    -- Core Mechanics Briefing Box
    local bx, by, bw, bh = 270, 240, 740, 195
    love.graphics.setColor(0.05, 0.07, 0.12, 0.88)
    love.graphics.rectangle("fill", bx, by, bw, bh, 10, 10)
    love.graphics.setLineWidth(1.5)
    love.graphics.setColor(0.1, 0.95, 1.0, 0.6)
    love.graphics.rectangle("line", bx, by, bw, bh, 10, 10)
    love.graphics.setLineWidth(1)

    love.graphics.setFont(gFonts.small)
    love.graphics.setColor(0.1, 0.95, 1.0, 1)
    love.graphics.print("1. DUAL-POLARITY [RMB / SHIFT]:", bx + 28, by + 22)
    love.graphics.setColor(0.85, 0.9, 0.96, 1)
    love.graphics.print("Match enemy bullet color to ABSORB energy. Shoot opposite color for 2X CRIT!", bx + 28, by + 44)

    love.graphics.setColor(1.0, 0.25, 0.8, 1)
    love.graphics.print("2. QUANTUM TETHER [SPACE]:", bx + 28, by + 82)
    love.graphics.setColor(0.85, 0.9, 0.96, 1)
    love.graphics.print("Slingshot toward arena Pylons to SLICE enemies caught in the laser beam!", bx + 28, by + 104)

    love.graphics.setColor(1.0, 0.85, 0.25, 1)
    love.graphics.print("3. OBJECTIVE & OVERDRIVE [E]:", bx + 28, by + 142)
    love.graphics.setColor(0.85, 0.9, 0.96, 1)
    love.graphics.print("Survive 5 waves, upgrade your rig, and defeat OVERLORD-X to win.", bx + 28, by + 164)

    -- Menu Options
    love.graphics.setFont(gFonts.large)
    for i, opt in ipairs(self.options) do
        local y = 485 + (i - 1) * 58
        if i == self.selected then
            love.graphics.setColor(0.1, 0.95, 1.0, 1)
            love.graphics.printf(">  " .. opt .. "  <", 0, y, 1280, "center")
        else
            love.graphics.setColor(0.55, 0.65, 0.78, 0.85)
            love.graphics.printf(opt, 0, y, 1280, "center")
        end
    end

    love.graphics.setFont(gFonts.small)
    love.graphics.setColor(0.5, 0.6, 0.72, 0.85)
    love.graphics.printf("Use [UP / DOWN] and [ENTER] to select", 0, 665, 1280, "center")
end

function TitleState:keypressed(key)
    if key == "up" or key == "w" then
        self.selected = (self.selected - 2) % #self.options + 1
        gAudio:play("switch", 0.05)
    elseif key == "down" or key == "s" then
        self.selected = self.selected % #self.options + 1
        gAudio:play("switch", 0.05)
    elseif key == "return" or key == "kpenter" or key == "space" then
        if self.selected == 1 then
            gAudio:play("upgrade", 0)
            gStateMachine:change("play", {wave = 1})
        else
            love.event.quit()
        end
    elseif key == "escape" then
        love.event.quit()
    end
end