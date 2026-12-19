Enemy = {}
Enemy.__index = Enemy

function Enemy:new(params)
    local kind = params.kind or "stalker"
    local polarity = params.polarity or (math.random() < 0.5 and "cyan" or "magenta")

    local stats = {
        stalker  = {hp = 36,  speed = 165, radius = 15, score = 100, shards = 12, fireCd = 99},
        sniper   = {hp = 48,  speed = 85,  radius = 16, score = 160, shards = 18, fireCd = 2.4},
        splitter = {hp = 72,  speed = 95,  radius = 22, score = 200, shards = 24, fireCd = 2.8},
        mini     = {hp = 22,  speed = 210, radius = 10, score = 60,  shards = 6,  fireCd = 99},
        weaver   = {hp = 64,  speed = 135, radius = 18, score = 180, shards = 20, fireCd = 2.1}
    }

    local s = stats[kind] or stats.stalker
    local waveScale = 1 + ((params.wave or 1) - 1) * 0.14

    local e = {
        x = params.x,
        y = params.y,
        vx = 0,
        vy = 0,
        kind = kind,
        polarity = polarity,
        hp = math.floor(s.hp * waveScale),
        maxHp = math.floor(s.hp * waveScale),
        speed = s.speed * (1 + ((params.wave or 1) - 1) * 0.04),
        radius = s.radius,
        score = s.score,
        shards = s.shards,
        angle = 0,
        fireTimer = 0.8 + math.random() * s.fireCd,
        fireCooldown = s.fireCd,
        aimCharge = 0,
        wobble = math.random() * math.pi * 2,
        hitFlash = 0,
        dead = false
    }
    setmetatable(e, Enemy)
    return e
end

function Enemy:takeDamage(amount, bulletPolarity, bypassPolarity)
    local isCrit = false
    local finalDmg = amount

    if not bypassPolarity and bulletPolarity then
        if bulletPolarity ~= self.polarity then
            finalDmg = amount * 2
            isCrit = true
        else
            finalDmg = math.floor(amount * 0.65)
        end
    end

    self.hp = self.hp - finalDmg
    self.hitFlash = 0.12
    if self.hp <= 0 then
        self.dead = true
    end
    return finalDmg, isCrit
end

function Enemy:update(dt, player, arena, bullets, audio)
    self.wobble = self.wobble + dt * 4
    if self.hitFlash > 0 then
        self.hitFlash = math.max(0, self.hitFlash - dt)
    end

    local dx = player.x - self.x
    local dy = player.y - self.y
    local dist = math.max(1, math.sqrt(dx * dx + dy * dy))
    local toPlayerAngle = math.atan2(dy, dx)
    self.angle = toPlayerAngle

    if self.kind == "stalker" or self.kind == "mini" then
        local zig = math.sin(self.wobble * 1.6) * 0.35
        self.vx = math.cos(toPlayerAngle + zig) * self.speed
        self.vy = math.sin(toPlayerAngle + zig) * self.speed

    elseif self.kind == "sniper" then
        local desiredSpeed = 0
        if dist < 260 then
            desiredSpeed = -self.speed
        elseif dist > 430 then
            desiredSpeed = self.speed
        end
        local strafe = math.cos(self.wobble * 0.7) * self.speed * 0.65
        self.vx = math.cos(toPlayerAngle) * desiredSpeed - math.sin(toPlayerAngle) * strafe
        self.vy = math.sin(toPlayerAngle) * desiredSpeed + math.cos(toPlayerAngle) * strafe

        self.fireTimer = self.fireTimer - dt
        if self.fireTimer <= 0.65 and self.fireTimer > 0 then
            self.aimCharge = 1 - (self.fireTimer / 0.65)
        else
            self.aimCharge = 0
        end

        if self.fireTimer <= 0 then
            self.fireTimer = self.fireCooldown
            self.aimCharge = 0
            table.insert(bullets, Bullet:new({
                x = self.x + math.cos(toPlayerAngle) * 18,
                y = self.y + math.sin(toPlayerAngle) * 18,
                angle = toPlayerAngle,
                speed = 460,
                radius = 5,
                damage = 16,
                polarity = self.polarity,
                isPlayer = false
            }))
            if audio then audio:play("shoot", 0.15) end
        end

    elseif self.kind == "splitter" then
        self.vx = math.cos(toPlayerAngle) * self.speed
        self.vy = math.sin(toPlayerAngle) * self.speed

        self.fireTimer = self.fireTimer - dt
        if self.fireTimer <= 0 then
            self.fireTimer = self.fireCooldown
            for i = 0, 5 do
                local a = self.wobble + (i * math.pi / 3)
                table.insert(bullets, Bullet:new({
                    x = self.x,
                    y = self.y,
                    angle = a,
                    speed = 230,
                    radius = 5,
                    damage = 12,
                    polarity = self.polarity,
                    isPlayer = false
                }))
            end
        end

    elseif self.kind == "weaver" then
        local orbitAngle = toPlayerAngle + math.pi * 0.38
        self.vx = math.cos(orbitAngle) * self.speed
        self.vy = math.sin(orbitAngle) * self.speed

        self.fireTimer = self.fireTimer - dt
        if self.fireTimer <= 0 then
            self.fireTimer = self.fireCooldown
            for offset = -0.22, 0.22, 0.22 do
                table.insert(bullets, Bullet:new({
                    x = self.x + math.cos(toPlayerAngle) * 16,
                    y = self.y + math.sin(toPlayerAngle) * 16,
                    angle = toPlayerAngle + offset,
                    speed = 310,
                    radius = 4.5,
                    damage = 13,
                    polarity = self.polarity,
                    isPlayer = false
                }))
            end
        end
    end

    self.x = self.x + self.vx * dt
    self.y = self.y + self.vy * dt

    self.x = math.max(arena.x + self.radius, math.min(arena.x + arena.w - self.radius, self.x))
    self.y = math.max(arena.y + self.radius, math.min(arena.y + arena.h - self.radius, self.y))
end

function Enemy:render(player)
    local c = POLARITY_COLORS[self.polarity]

    if self.kind == "sniper" and self.aimCharge > 0 then
        love.graphics.setBlendMode("add")
        love.graphics.setLineWidth(1 + self.aimCharge * 2.5)
        love.graphics.setColor(c[1], c[2], c[3], 0.25 + self.aimCharge * 0.65)
        love.graphics.line(
            self.x, self.y,
            self.x + math.cos(self.angle) * 650,
            self.y + math.sin(self.angle) * 650
        )
        love.graphics.setLineWidth(1)
        love.graphics.setBlendMode("alpha")
    end

    love.graphics.push()
    love.graphics.translate(self.x, self.y)
    love.graphics.rotate(self.kind == "splitter" and self.wobble * 0.5 or self.angle)

    local fillR, fillG, fillB = 0.09, 0.10, 0.16
    if self.hitFlash > 0 then
        fillR, fillG, fillB = 1, 1, 1
    end

    love.graphics.setColor(fillR, fillG, fillB, 1)
    if self.kind == "stalker" or self.kind == "mini" then
        local r = self.radius
        love.graphics.polygon("fill", r + 3, 0, -r, -r * 0.85, -r * 0.5, 0, -r, r * 0.85)
        love.graphics.setLineWidth(2)
        love.graphics.setColor(c[1], c[2], c[3], 1)
        love.graphics.polygon("line", r + 3, 0, -r, -r * 0.85, -r * 0.5, 0, -r, r * 0.85)
    elseif self.kind == "sniper" then
        local r = self.radius
        love.graphics.polygon("fill", r + 4, 0, 0, -r * 0.75, -r, 0, 0, r * 0.75)
        love.graphics.setLineWidth(2)
        love.graphics.setColor(c[1], c[2], c[3], 1)
        love.graphics.polygon("line", r + 4, 0, 0, -r * 0.75, -r, 0, 0, r * 0.75)
    elseif self.kind == "splitter" then
        local r = self.radius
        local pts = {}
        for i = 0, 5 do
            local a = i * math.pi / 3
            table.insert(pts, math.cos(a) * r)
            table.insert(pts, math.sin(a) * r)
        end
        love.graphics.polygon("fill", pts)
        love.graphics.setLineWidth(2.4)
        love.graphics.setColor(c[1], c[2], c[3], 1)
        love.graphics.polygon("line", pts)
    elseif self.kind == "weaver" then
        local r = self.radius
        love.graphics.polygon("fill", r, 0, 0, -r, -r * 0.7, -r * 0.4, -r * 0.7, r * 0.4, 0, r)
        love.graphics.setLineWidth(2)
        love.graphics.setColor(c[1], c[2], c[3], 1)
        love.graphics.polygon("line", r, 0, 0, -r, -r * 0.7, -r * 0.4, -r * 0.7, r * 0.4, 0, r)
    end

    love.graphics.setColor(c[1], c[2], c[3], 0.9)
    love.graphics.circle("fill", 0, 0, self.radius * 0.28)
    love.graphics.pop()
    love.graphics.setLineWidth(1)

    if self.hp < self.maxHp then
        local bw = self.radius * 2
        local ratio = math.max(0, self.hp / self.maxHp)
        love.graphics.setColor(0, 0, 0, 0.7)
        love.graphics.rectangle("fill", self.x - bw / 2, self.y - self.radius - 10, bw, 4)
        love.graphics.setColor(c[1], c[2], c[3], 1)
        love.graphics.rectangle("fill", self.x - bw / 2, self.y - self.radius - 10, bw * ratio, 4)
    end
end