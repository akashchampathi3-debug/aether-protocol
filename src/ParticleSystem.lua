ParticleSystem = {}
ParticleSystem.__index = ParticleSystem

function ParticleSystem:new()
    local ps = {
        particles = {},
        rings = {}
    }
    setmetatable(ps, ParticleSystem)
    return ps
end

function ParticleSystem:emit(x, y, count, color, speedMin, speedMax, lifeMin, lifeMax, size)
    for _ = 1, count do
        local angle = math.random() * math.pi * 2
        local speed = speedMin + math.random() * (speedMax - speedMin)
        local life = lifeMin + math.random() * (lifeMax - lifeMin)
        table.insert(self.particles, {
            x = x,
            y = y,
            vx = math.cos(angle) * speed,
            vy = math.sin(angle) * speed,
            life = life,
            maxLife = life,
            size = size or (2 + math.random() * 3),
            color = color
        })
    end
end

function ParticleSystem:emitDirectional(x, y, angle, spread, count, color, speedMin, speedMax, life)
    for _ = 1, count do
        local a = angle + (math.random() * 2 - 1) * spread
        local speed = speedMin + math.random() * (speedMax - speedMin)
        local l = life * (0.7 + math.random() * 0.6)
        table.insert(self.particles, {
            x = x,
            y = y,
            vx = math.cos(a) * speed,
            vy = math.sin(a) * speed,
            life = l,
            maxLife = l,
            size = 2.5 + math.random() * 2,
            color = color
        })
    end
end

function ParticleSystem:emitRing(x, y, maxRadius, color, duration)
    table.insert(self.rings, {
        x = x,
        y = y,
        radius = 8,
        maxRadius = maxRadius,
        life = duration or 0.35,
        maxLife = duration or 0.35,
        color = color
    })
end

function ParticleSystem:update(dt)
    -- Fast swap-remove loop for particles
    local i = 1
    local n = #self.particles
    while i <= n do
        local p = self.particles[i]
        p.x = p.x + p.vx * dt
        p.y = p.y + p.vy * dt
        p.vx = p.vx * (1 - 3.5 * dt)
        p.vy = p.vy * (1 - 3.5 * dt)
        p.life = p.life - dt
        if p.life <= 0 then
            self.particles[i] = self.particles[n]
            self.particles[n] = nil
            n = n - 1
        else
            i = i + 1
        end
    end

    local j = 1
    local m = #self.rings
    while j <= m do
        local r = self.rings[j]
        r.life = r.life - dt
        local progress = 1 - math.max(0, r.life / r.maxLife)
        r.radius = 8 + (r.maxRadius - 8) * (1 - (1 - progress) ^ 3)
        if r.life <= 0 then
            self.rings[j] = self.rings[m]
            self.rings[m] = nil
            m = m - 1
        else
            j = j + 1
        end
    end
end

function ParticleSystem:render()
    love.graphics.setBlendMode("add")

    for _, p in ipairs(self.particles) do
        local alpha = math.max(0, p.life / p.maxLife)
        love.graphics.setColor(p.color[1], p.color[2], p.color[3], alpha)
        love.graphics.circle("fill", p.x, p.y, p.size * alpha)
    end

    for _, r in ipairs(self.rings) do
        local alpha = math.max(0, r.life / r.maxLife)
        love.graphics.setLineWidth(3 * alpha)
        love.graphics.setColor(r.color[1], r.color[2], r.color[3], alpha * 0.85)
        love.graphics.circle("line", r.x, r.y, r.radius)
    end

    love.graphics.setLineWidth(1)
    love.graphics.setBlendMode("alpha")
end