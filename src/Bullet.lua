Bullet = {}
Bullet.__index = Bullet

POLARITY_COLORS = {
    cyan = {0.10, 0.95, 1.00},
    magenta = {1.00, 0.18, 0.78},
    neutral = {1.00, 0.85, 0.25}
}

function Bullet:new(params)
    local b = {
        x = params.x,
        y = params.y,
        vx = math.cos(params.angle) * params.speed,
        vy = math.sin(params.angle) * params.speed,
        angle = params.angle,
        speed = params.speed,
        radius = params.radius or 5,
        damage = params.damage or 15,
        polarity = params.polarity or "cyan",
        isPlayer = params.isPlayer or false,
        pierce = params.pierce or 0,
        hitEnemies = {},
        trail = {},
        dead = false,
        life = params.life or 3.5
    }
    setmetatable(b, Bullet)
    return b
end

function Bullet:update(dt, arena)
    table.insert(self.trail, 1, {x = self.x, y = self.y})
    if #self.trail > 6 then
        table.remove(self.trail)
    end

    self.x = self.x + self.vx * dt
    self.y = self.y + self.vy * dt
    self.life = self.life - dt

    if self.life <= 0
        or self.x < arena.x - 20 or self.x > arena.x + arena.w + 20
        or self.y < arena.y - 20 or self.y > arena.y + arena.h + 20 then
        self.dead = true
    end
end

function Bullet:render()
    local c = POLARITY_COLORS[self.polarity] or POLARITY_COLORS.cyan

    love.graphics.setBlendMode("add")
    -- Glowing trail
    for i, pos in ipairs(self.trail) do
        local alpha = (1 - i / (#self.trail + 1)) * 0.45
        local r = self.radius * (1 - i / (#self.trail + 2))
        love.graphics.setColor(c[1], c[2], c[3], alpha)
        love.graphics.circle("fill", pos.x, pos.y, r)
    end

    -- Outer halo
    love.graphics.setColor(c[1], c[2], c[3], 0.35)
    love.graphics.circle("fill", self.x, self.y, self.radius * 2.1)

    -- Inner core
    love.graphics.setColor(1, 1, 1, 0.95)
    love.graphics.circle("fill", self.x, self.y, self.radius * 0.75)
    love.graphics.setColor(c[1], c[2], c[3], 1)
    love.graphics.circle("line", self.x, self.y, self.radius)
    love.graphics.setBlendMode("alpha")
end