Player = {}
Player.__index = Player

function Player:new(x, y)
    local p = {
        x = x,
        y = y,
        vx = 0,
        vy = 0,
        radius = 16,
        angle = 0,

        -- Polarity system ("cyan" or "magenta")
        polarity = "cyan",
        switchFlash = 0,

        -- Core stats (upgradeable between waves)
        hp = 100,
        maxHp = 100,
        speed = 310,
        fireRate = 0.14,
        fireTimer = 0,
        damage = 18,
        multiShot = 1,
        piercing = 0,

        -- Overdrive Nova energy (0 to 100)
        energy = 0,
        maxEnergy = 100,

        -- Quantum Tether system
        tetherRange = 330,
        tetherActive = false,
        tetherPylon = nil,
        tetherTimer = 0,
        tetherCooldown = 0,
        tetherMaxCooldown = 1.15,

        -- Invulnerability & trail
        invulnTimer = 0,
        trail = {}
    }
    setmetatable(p, Player)
    return p
end

function Player:switchPolarity(audio, particles)
    self.polarity = (self.polarity == "cyan") and "magenta" or "cyan"
    self.switchFlash = 0.25
    local c = POLARITY_COLORS[self.polarity]
    particles:emitRing(self.x, self.y, 55, c, 0.25)
    particles:emit(self.x, self.y, 12, c, 60, 180, 0.15, 0.35, 3)
    if audio then audio:play("switch", 0.05) end
end

function Player:activateTether(pylons, audio, particles)
    if self.tetherActive or self.tetherCooldown > 0 then return false end

    local bestPylon = nil
    local bestDist = self.tetherRange
    for _, pylon in ipairs(pylons) do
        local d = math.sqrt((pylon.x - self.x)^2 + (pylon.y - self.y)^2)
        if d <= bestDist and d > 25 then
            bestDist = d
            bestPylon = pylon
        end
    end

    if bestPylon then
        self.tetherActive = true
        self.tetherPylon = bestPylon
        bestPylon.tethered = true
        self.tetherTimer = 0.28
        self.invulnTimer = math.max(self.invulnTimer, 0.34)

        local c = POLARITY_COLORS[self.polarity]
        particles:emitRing(bestPylon.x, bestPylon.y, 48, c, 0.25)
        particles:emit(self.x, self.y, 14, c, 80, 240, 0.2, 0.4, 3)
        if audio then audio:play("tether", 0.06) end
        return true
    end
    return false
end

function Player:releaseNova(bullets, enemies, boss, audio, particles, floatingText)
    if self.energy < self.maxEnergy then return false end
    self.energy = 0
    self.invulnTimer = math.max(self.invulnTimer, 0.5)

    local c = POLARITY_COLORS[self.polarity]
    particles:emitRing(self.x, self.y, 280, c, 0.45)
    particles:emitRing(self.x, self.y, 190, {1, 1, 1}, 0.35)
    particles:emit(self.x, self.y, 45, c, 120, 460, 0.3, 0.65, 4)
    if audio then audio:play("slice", 0.04) end
    floatingText:add(self.x - 45, self.y - 25, "OVERDRIVE NOVA!", c, 1.2)

    -- Clear all enemy bullets on screen
    for _, b in ipairs(bullets) do
        if not b.isPlayer then
            b.dead = true
            particles:emit(b.x, b.y, 4, c, 30, 100, 0.1, 0.25, 2)
        end
    end

    -- Heavy AoE damage to nearby enemies
    local novaRadius = 280
    for _, e in ipairs(enemies) do
        local d = math.sqrt((e.x - self.x)^2 + (e.y - self.y)^2)
        if d <= novaRadius then
            e:takeDamage(self.damage * 4.5, self.polarity, true)
        end
    end

    if boss and not boss.dead then
        local d = math.sqrt((boss.x - self.x)^2 + (boss.y - self.y)^2)
        if d <= novaRadius + boss.radius then
            boss:takeDamage(self.damage * 3.5, self.polarity, true)
        end
    end

    return true
end

function Player:update(dt, arena, bullets, audio, particles)
    local mx, my = love.mouse.getPosition()
    self.angle = math.atan2(my - self.y, mx - self.x)

    if self.switchFlash > 0 then self.switchFlash = math.max(0, self.switchFlash - dt) end
    if self.invulnTimer > 0 then self.invulnTimer = math.max(0, self.invulnTimer - dt) end
    if self.tetherCooldown > 0 then self.tetherCooldown = math.max(0, self.tetherCooldown - dt) end
    if self.fireTimer > 0 then self.fireTimer = math.max(0, self.fireTimer - dt) end

    -- Record trail
    table.insert(self.trail, 1, {x = self.x, y = self.y, polarity = self.polarity})
    if #self.trail > (self.tetherActive and 12 or 6) then
        table.remove(self.trail)
    end

    if self.tetherActive and self.tetherPylon then
        self.tetherTimer = self.tetherTimer - dt
        local dx = self.tetherPylon.x - self.x
        local dy = self.tetherPylon.y - self.y
        local dist = math.sqrt(dx * dx + dy * dy)

        if dist > 10 then
            -- High-speed slingshot pull + tangential arc
            local pullAngle = math.atan2(dy, dx)
            local slingshotSpeed = 920
            self.vx = math.cos(pullAngle) * slingshotSpeed
            self.vy = math.sin(pullAngle) * slingshotSpeed
        end

        if self.tetherTimer <= 0 or dist <= 26 then
            self.tetherActive = false
            self.tetherPylon.tethered = false
            self.tetherPylon = nil
            self.tetherCooldown = self.tetherMaxCooldown
            -- Retain burst momentum after release
            self.vx = self.vx * 0.55
            self.vy = self.vy * 0.55
        end
    else
        -- Standard 8-directional smooth movement
        local ix, iy = 0, 0
        if love.keyboard.isDown("w", "up") then iy = iy - 1 end
        if love.keyboard.isDown("s", "down") then iy = iy + 1 end
        if love.keyboard.isDown("a", "left") then ix = ix - 1 end
        if love.keyboard.isDown("d", "right") then ix = ix + 1 end

        if ix ~= 0 and iy ~= 0 then
            local inv = 0.70710678
            ix, iy = ix * inv, iy * inv
        end

        local targetVx = ix * self.speed
        local targetVy = iy * self.speed
        local accel = 14 * dt
        self.vx = self.vx + (targetVx - self.vx) * math.min(1, accel)
        self.vy = self.vy + (targetVy - self.vy) * math.min(1, accel)
    end

    self.x = self.x + self.vx * dt
    self.y = self.y + self.vy * dt

    -- Clamp inside arena walls
    self.x = math.max(arena.x + self.radius, math.min(arena.x + arena.w - self.radius, self.x))
    self.y = math.max(arena.y + self.radius, math.min(arena.y + arena.h - self.radius, self.y))

    -- Firing plasma projectiles
    if love.mouse.isDown(1) and self.fireTimer <= 0 then
        self.fireTimer = self.fireRate
        self:shoot(bullets, audio, particles)
    end
end

function Player:shoot(bullets, audio, particles)
    local c = POLARITY_COLORS[self.polarity]
    local spreadStep = 0.11
    local startAngle = self.angle - ((self.multiShot - 1) * spreadStep) / 2

    for i = 0, self.multiShot - 1 do
        local a = startAngle + i * spreadStep
        local muzzleX = self.x + math.cos(a) * 20
        local muzzleY = self.y + math.sin(a) * 20

        table.insert(bullets, Bullet:new({
            x = muzzleX,
            y = muzzleY,
            angle = a,
            speed = 760,
            radius = 5,
            damage = self.damage,
            polarity = self.polarity,
            isPlayer = true,
            pierce = self.piercing
        }))
    end

    particles:emitDirectional(
        self.x + math.cos(self.angle) * 20,
        self.y + math.sin(self.angle) * 20,
        self.angle, 0.35, 3, c, 80, 180, 0.12
    )
    if audio then audio:play("shoot", 0.08) end
end

function Player:takeDamage(amount, audio, particles)
    if self.invulnTimer > 0 then return false end
    self.hp = math.max(0, self.hp - amount)
    self.invulnTimer = 0.65
    particles:emitRing(self.x, self.y, 70, {1, 0.25, 0.25}, 0.3)
    particles:emit(self.x, self.y, 20, {1, 0.3, 0.3}, 90, 280, 0.2, 0.45, 3.5)
    if audio then audio:play("hurt", 0.05) end
    return true
end

function Player:render()
    local c = POLARITY_COLORS[self.polarity]

    -- Draw Quantum Tether Laser Beam if active
    if self.tetherActive and self.tetherPylon then
        love.graphics.setBlendMode("add")
        love.graphics.setLineWidth(10)
        love.graphics.setColor(c[1], c[2], c[3], 0.35)
        love.graphics.line(self.x, self.y, self.tetherPylon.x, self.tetherPylon.y)
        love.graphics.setLineWidth(3)
        love.graphics.setColor(1, 1, 1, 0.95)
        love.graphics.line(self.x, self.y, self.tetherPylon.x, self.tetherPylon.y)
        love.graphics.setLineWidth(1)
        love.graphics.setBlendMode("alpha")
    end

    -- Motion afterimage trail
    love.graphics.setBlendMode("add")
    for i, t in ipairs(self.trail) do
        local tc = POLARITY_COLORS[t.polarity]
        local alpha = (1 - i / (#self.trail + 1)) * (self.tetherActive and 0.45 or 0.22)
        love.graphics.setColor(tc[1], tc[2], tc[3], alpha)
        love.graphics.circle("fill", t.x, t.y, self.radius * (1 - i / (#self.trail + 3)))
    end

    -- Polarity aura ring
    love.graphics.setColor(c[1], c[2], c[3], 0.25 + self.switchFlash)
    love.graphics.circle("fill", self.x, self.y, self.radius * 1.65)
    love.graphics.setBlendMode("alpha")

    -- Blink when invulnerable
    if self.invulnTimer > 0 and math.floor(self.invulnTimer * 24) % 2 == 0 and not self.tetherActive then
        return
    end

    -- Ship chassis (sleek directional cyber-delta)
    love.graphics.push()
    love.graphics.translate(self.x, self.y)
    love.graphics.rotate(self.angle)

    love.graphics.setColor(0.08, 0.11, 0.18, 1)
    love.graphics.polygon("fill", 20, 0, -14, -13, -8, 0, -14, 13)

    love.graphics.setLineWidth(2.2)
    love.graphics.setColor(c[1], c[2], c[3], 1)
    love.graphics.polygon("line", 20, 0, -14, -13, -8, 0, -14, 13)

    -- Glowing polarity core
    love.graphics.setColor(1, 1, 1, 0.95)
    love.graphics.circle("fill", 2, 0, 4)
    love.graphics.pop()
    love.graphics.setLineWidth(1)
end