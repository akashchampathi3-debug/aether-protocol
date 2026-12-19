Boss = {}
Boss.__index = Boss

function Boss:new(x, y)
    local b = {
        name = "OVERLORD-X // CORE ARCHITECT",
        x = x,
        y = y,
        vx = 0,
        vy = 0,
        radius = 48,
        hp = 1650,
        maxHp = 1650,
        phase = 1,
        polarity = "cyan",
        polarityTimer = 5.5,
        rotAngle = 0,
        attackTimer = 1.2,
        spiralAngle = 0,
        spiralTimer = 0,
        summonTimer = 7.5,
        hitFlash = 0,
        score = 2500,
        dead = false
    }
    setmetatable(b, Boss)
    return b
end

function Boss:takeDamage(amount, bulletPolarity, bypassPolarity)
    local isCrit = false
    local finalDmg = amount
    if not bypassPolarity and bulletPolarity then
        if bulletPolarity ~= self.polarity then
            finalDmg = math.floor(amount * 1.85)
            isCrit = true
        else
            finalDmg = math.floor(amount * 0.7)
        end
    end

    self.hp = self.hp - finalDmg
    self.hitFlash = 0.08

    if self.hp <= self.maxHp * 0.5 and self.phase == 1 then
        self.phase = 2
    end

    if self.hp <= 0 then
        self.hp = 0
        self.dead = true
    end
    return finalDmg, isCrit
end

function Boss:update(dt, player, arena, bullets, enemies, audio, particles)
    self.rotAngle = self.rotAngle + dt * (self.phase == 2 and 1.8 or 1.0)
    if self.hitFlash > 0 then
        self.hitFlash = math.max(0, self.hitFlash - dt)
    end

    -- Periodic Polarity Shift
    self.polarityTimer = self.polarityTimer - dt
    if self.polarityTimer <= 0 then
        self.polarity = (self.polarity == "cyan") and "magenta" or "cyan"
        self.polarityTimer = (self.phase == 2) and 4.2 or 6.0
        local c = POLARITY_COLORS[self.polarity]
        particles:emitRing(self.x, self.y, 130, c, 0.4)
        if audio then audio:play("switch", 0.05) end
    end

    -- Hover smoothly around center-top or orbit player slowly
    local targetX = arena.x + arena.w * 0.5 + math.cos(self.rotAngle * 0.6) * 240
    local targetY = arena.y + arena.h * 0.5 + math.sin(self.rotAngle * 0.45) * 140
    self.x = self.x + (targetX - self.x) * 1.4 * dt
    self.y = self.y + (targetY - self.y) * 1.4 * dt

    local toPlayer = math.atan2(player.y - self.y, player.x - self.x)

    -- Spiral bullet stream
    self.spiralTimer = self.spiralTimer - dt
    if self.spiralTimer <= 0 then
        self.spiralTimer = (self.phase == 2) and 0.11 or 0.16
        self.spiralAngle = self.spiralAngle + 0.34
        local arms = (self.phase == 2) and 4 or 3
        for i = 0, arms - 1 do
            local a = self.spiralAngle + (i * (math.pi * 2 / arms))
            local pColor = (i % 2 == 0) and self.polarity or ((self.polarity == "cyan") and "magenta" or "cyan")
            table.insert(bullets, Bullet:new({
                x = self.x + math.cos(a) * self.radius,
                y = self.y + math.sin(a) * self.radius,
                angle = a,
                speed = 260,
                radius = 6,
                damage = 14,
                polarity = pColor,
                isPlayer = false
            }))
        end
    end

    -- Targeted Fan Burst
    self.attackTimer = self.attackTimer - dt
    if self.attackTimer <= 0 then
        self.attackTimer = (self.phase == 2) and 1.65 or 2.2
        local count = (self.phase == 2) and 7 or 5
        local spread = 0.16
        local startA = toPlayer - ((count - 1) * spread) / 2
        for i = 0, count - 1 do
            table.insert(bullets, Bullet:new({
                x = self.x + math.cos(toPlayer) * self.radius,
                y = self.y + math.sin(toPlayer) * self.radius,
                angle = startA + i * spread,
                speed = 380,
                radius = 6.5,
                damage = 16,
                polarity = self.polarity,
                isPlayer = false
            }))
        end
        if audio then audio:play("shoot", 0.1) end
    end

    -- Phase 2: Summon support stalkers
    if self.phase == 2 then
        self.summonTimer = self.summonTimer - dt
        if self.summonTimer <= 0 and #enemies < 6 then
            self.summonTimer = 8.0
            for i = -1, 1, 2 do
                table.insert(enemies, Enemy:new({
                    x = self.x + i * 70,
                    y = self.y + 40,
                    kind = "stalker",
                    polarity = (i == -1) and "cyan" or "magenta",
                    wave = 5
                }))
            end
            particles:emitRing(self.x, self.y, 110, {1, 0.85, 0.25}, 0.35)
        end
    end
end

function Boss:render()
    local c = POLARITY_COLORS[self.polarity]

    love.graphics.setBlendMode("add")
    love.graphics.setColor(c[1], c[2], c[3], 0.22)
    love.graphics.circle("fill", self.x, self.y, self.radius * 1.6)
    love.graphics.setBlendMode("alpha")

    -- Outer rotating octagon
    love.graphics.push()
    love.graphics.translate(self.x, self.y)
    love.graphics.rotate(self.rotAngle)

    local pts = {}
    for i = 0, 7 do
        local a = i * (math.pi / 4)
        table.insert(pts, math.cos(a) * self.radius)
        table.insert(pts, math.sin(a) * self.radius)
    end

    if self.hitFlash > 0 then
        love.graphics.setColor(1, 1, 1, 1)
    else
        love.graphics.setColor(0.08, 0.09, 0.15, 1)
    end
    love.graphics.polygon("fill", pts)

    love.graphics.setLineWidth(3.5)
    love.graphics.setColor(c[1], c[2], c[3], 1)
    love.graphics.polygon("line", pts)
    love.graphics.pop()

    -- Counter-rotating inner core diamond
    love.graphics.push()
    love.graphics.translate(self.x, self.y)
    love.graphics.rotate(-self.rotAngle * 1.8)
    love.graphics.setLineWidth(2.5)
    love.graphics.setColor(1, 1, 1, 0.9)
    love.graphics.polygon("line", 0, -24, 24, 0, 0, 24, -24, 0)
    love.graphics.setColor(c[1], c[2], c[3], 1)
    love.graphics.circle("fill", 0, 0, 11)
    love.graphics.pop()
    love.graphics.setLineWidth(1)
end