Pylon = {}
Pylon.__index = Pylon

function Pylon:new(x, y)
    local p = {
        x = x,
        y = y,
        radius = 14,
        pulse = math.random() * math.pi * 2,
        inRange = false,
        tethered = false
    }
    setmetatable(p, Pylon)
    return p
end

function Pylon:update(dt, player)
    self.pulse = self.pulse + dt * 3.2
    local dist = math.sqrt((player.x - self.x)^2 + (player.y - self.y)^2)
    self.inRange = dist <= player.tetherRange
end

function Pylon:render(tetherRange)
    local glow = 0.5 + 0.5 * math.sin(self.pulse)

    -- Subtle lock-on indicator when player is in range
    if self.inRange or self.tethered then
        love.graphics.setBlendMode("add")
        love.graphics.setColor(0.3, 0.9, 1.0, self.tethered and 0.45 or 0.18)
        love.graphics.setLineWidth(self.tethered and 2.5 or 1.2)
        love.graphics.circle("line", self.x, self.y, 26 + glow * 5)
        love.graphics.setBlendMode("alpha")
    end

    -- Outer diamond frame
    love.graphics.push()
    love.graphics.translate(self.x, self.y)
    love.graphics.rotate(self.pulse * 0.4)
    love.graphics.setColor(0.15, 0.22, 0.35, 0.9)
    love.graphics.polygon("fill", 0, -14, 14, 0, 0, 14, -14, 0)
    love.graphics.setLineWidth(2)
    if self.tethered then
        love.graphics.setColor(0.2, 1.0, 0.85, 1)
    elseif self.inRange then
        love.graphics.setColor(0.4, 0.85, 1.0, 0.9)
    else
        love.graphics.setColor(0.35, 0.45, 0.65, 0.7)
    end
    love.graphics.polygon("line", 0, -14, 14, 0, 0, 14, -14, 0)
    love.graphics.pop()

    -- Inner core
    love.graphics.setColor(0.5 + glow * 0.5, 0.95, 1.0, 0.9)
    love.graphics.circle("fill", self.x, self.y, 4.5)
    love.graphics.setLineWidth(1)
end