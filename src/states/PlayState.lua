PlayState = setmetatable({}, {__index = BaseState})
PlayState.__index = PlayState

local function distToSegment(px, py, x1, y1, x2, y2)
    local l2 = (x2 - x1)^2 + (y2 - y1)^2
    if l2 == 0 then return math.sqrt((px - x1)^2 + (py - y1)^2) end
    local t = math.max(0, math.min(1, ((px - x1) * (x2 - x1) + (py - y1) * (y2 - y1)) / l2))
    local projX = x1 + t * (x2 - x1)
    local projY = y1 + t * (y2 - y1)
    return math.sqrt((px - projX)^2 + (py - projY)^2)
end

function PlayState:new()
    local state = BaseState:new()
    setmetatable(state, PlayState)
    return state
end

function PlayState:enter(params)
    params = params or {}
    self.arena = {x = 40, y = 78, w = 1200, h = 602}

    self.player = params.player or Player:new(640, 380)
    self.wave = params.wave or 1
    self.maxWaves = 5
    self.score = params.score or 0
    self.shards = params.shards or 0
    self.kills = params.kills or 0
    self.combo = 1
    self.comboTimer = 0

    self.bullets = {}
    self.enemies = {}
    self.boss = nil

    -- 4 Strategic Quantum Pylons inside the arena
    self.pylons = {
        Pylon:new(340, 230),
        Pylon:new(940, 230),
        Pylon:new(340, 530),
        Pylon:new(940, 530)
    }

    self.particles = ParticleSystem:new()
    self.floatingText = FloatingText:new()

    -- Screen shake & hit-stop juice
    self.shakeTimer = 0
    self.shakeMagnitude = 0
    self.hitStopTimer = 0
    self.gridPulse = 0

    -- Wave progression timers
    self.waveBannerTimer = 2.0
    self.waveClearTimer = 0
    self.bossSpawned = false

    self:spawnWave(self.wave)
end

function PlayState:addShake(mag, dur)
    self.shakeMagnitude = math.max(self.shakeMagnitude, mag)
    self.shakeTimer = math.max(self.shakeTimer, dur)
end

function PlayState:triggerHitStop(dur)
    self.hitStopTimer = math.max(self.hitStopTimer, dur)
end

function PlayState:getEdgeSpawnPoint()
    local side = math.random(1, 4)
    local margin = 28
    if side == 1 then
        return math.random(self.arena.x + margin, self.arena.x + self.arena.w - margin), self.arena.y + margin
    elseif side == 2 then
        return math.random(self.arena.x + margin, self.arena.x + self.arena.w - margin), self.arena.y + self.arena.h - margin
    elseif side == 3 then
        return self.arena.x + margin, math.random(self.arena.y + margin, self.arena.y + self.arena.h - margin)
    else
        return self.arena.x + self.arena.w - margin, math.random(self.arena.y + margin, self.arena.y + self.arena.h - margin)
    end
end

function PlayState:spawnWave(waveNum)
    local compositions = {
        [1] = {stalker = 5, sniper = 1},
        [2] = {stalker = 5, sniper = 2, weaver = 2},
        [3] = {stalker = 4, sniper = 2, splitter = 2, weaver = 2},
        [4] = {stalker = 5, sniper = 3, splitter = 3, weaver = 3},
        [5] = {stalker = 3, sniper = 2, weaver = 2} -- Followed by Boss!
    }

    local comp = compositions[waveNum] or compositions[5]
    for kind, count in pairs(comp) do
        for _ = 1, count do
            local sx, sy = self:getEdgeSpawnPoint()
            -- Ensure spawn isn't right on top of player
            while math.sqrt((sx - self.player.x)^2 + (sy - self.player.y)^2) < 180 do
                sx, sy = self:getEdgeSpawnPoint()
            end
            table.insert(self.enemies, Enemy:new({
                x = sx,
                y = sy,
                kind = kind,
                wave = waveNum
            }))
        end
    end
end

function PlayState:onEnemyKilled(e, byTether)
    self.kills = self.kills + 1
    self.combo = math.min(8, self.combo + 1)
    self.comboTimer = 3.2

    local pts = e.score * self.combo
    self.score = self.score + pts
    self.shards = self.shards + e.shards

    local c = POLARITY_COLORS[e.polarity]
    self.particles:emit(e.x, e.y, 24, c, 70, 290, 0.25, 0.55, 3.5)
    self.particles:emitRing(e.x, e.y, e.radius * 2.8, c, 0.28)
    gAudio:play("explosion", 0.1)
    self:addShake(5, 0.14)

    if byTether then
        self.player.energy = math.min(self.player.maxEnergy, self.player.energy + 22)
        self.floatingText:add(e.x - 28, e.y - 16, "TETHER SLICE! +" .. pts, {0.3, 1.0, 0.85}, 1.05)
        self:triggerHitStop(0.035)
    else
        self.floatingText:add(e.x - 16, e.y - 12, "+" .. pts, c, 0.95)
    end

    -- Splitter spawns 2 fast mini-drones upon death
    if e.kind == "splitter" then
        for i = -1, 1, 2 do
            table.insert(self.enemies, Enemy:new({
                x = e.x + i * 18,
                y = e.y,
                kind = "mini",
                polarity = (i == -1) and "cyan" or "magenta",
                wave = self.wave
            }))
        end
    end
end

function PlayState:update(dt)
    self.gridPulse = self.gridPulse + dt * 2.0

    if self.hitStopTimer > 0 then
        self.hitStopTimer = self.hitStopTimer - dt
        return
    end

    if self.shakeTimer > 0 then
        self.shakeTimer = math.max(0, self.shakeTimer - dt)
        if self.shakeTimer == 0 then self.shakeMagnitude = 0 end
    end

    if self.waveBannerTimer > 0 then
        self.waveBannerTimer = math.max(0, self.waveBannerTimer - dt)
    end

    if self.comboTimer > 0 then
        self.comboTimer = self.comboTimer - dt
        if self.comboTimer <= 0 then
            self.combo = 1
        end
    end

    -- Update Pylons & Player
    for _, pylon in ipairs(self.pylons) do
        pylon:update(dt, self.player)
    end
    self.player:update(dt, self.arena, self.bullets, gAudio, self.particles)

    -- Quantum Tether Laser Slice check against enemies
    if self.player.tetherActive and self.player.tetherPylon then
        local px, py = self.player.x, self.player.y
        local tx, ty = self.player.tetherPylon.x, self.player.tetherPylon.y
        for _, e in ipairs(self.enemies) do
            if not e.dead and not e.slicedThisTether then
                local d = distToSegment(e.x, e.y, px, py, tx, ty)
                if d <= e.radius + 14 then
                    e.slicedThisTether = true
                    e:takeDamage(self.player.damage * 3.2, self.player.polarity, true)
                    gAudio:play("slice", 0.08)
                    if e.dead then
                        self:onEnemyKilled(e, true)
                    else
                        self.floatingText:add(e.x, e.y, "SLICE!", {0.3, 1, 0.85}, 1.0)
                    end
                end
            end
        end
    else
        for _, e in ipairs(self.enemies) do
            e.slicedThisTether = nil
        end
    end

    -- Update Enemies
    for _, e in ipairs(self.enemies) do
        e:update(dt, self.player, self.arena, self.bullets, gAudio)
        -- Contact collision with player
        if not e.dead and not self.player.tetherActive then
            local dist = math.sqrt((e.x - self.player.x)^2 + (e.y - self.player.y)^2)
            if dist < e.radius + self.player.radius - 3 then
                if self.player:takeDamage(14, gAudio, self.particles) then
                    self:addShake(9, 0.22)
                    self.combo = 1
                end
            end
        end
    end

    -- Update Boss
    if self.boss and not self.boss.dead then
        self.boss:update(dt, self.player, self.arena, self.bullets, self.enemies, gAudio, self.particles)
        local dist = math.sqrt((self.boss.x - self.player.x)^2 + (self.boss.y - self.player.y)^2)
        if dist < self.boss.radius + self.player.radius - 4 and not self.player.tetherActive then
            if self.player:takeDamage(20, gAudio, self.particles) then
                self:addShake(11, 0.25)
            end
        end
    end

    -- Update Bullets & Collisions
    for _, b in ipairs(self.bullets) do
        b:update(dt, self.arena)
        if not b.dead then
            if b.isPlayer then
                -- Check hit against enemies
                for _, e in ipairs(self.enemies) do
                    if not e.dead and not b.hitEnemies[e] then
                        local d = math.sqrt((b.x - e.x)^2 + (b.y - e.y)^2)
                        if d <= b.radius + e.radius then
                            b.hitEnemies[e] = true
                            local dmg, isCrit = e:takeDamage(b.damage, b.polarity, false)
                            local c = POLARITY_COLORS[b.polarity]
                            self.particles:emit(b.x, b.y, isCrit and 10 or 5, c, 40, 150, 0.1, 0.25, 2.5)

                            if isCrit then
                                self.floatingText:add(e.x, e.y - 8, dmg .. " CRIT!", {1, 0.95, 0.3}, 1.0)
                                self.player.energy = math.min(self.player.maxEnergy, self.player.energy + 6)
                            else
                                self.floatingText:add(e.x, e.y - 6, tostring(dmg), {0.8, 0.85, 0.9}, 0.8)
                            end

                            if e.dead then
                                self:onEnemyKilled(e, false)
                                if isCrit then self:triggerHitStop(0.02) end
                            end

                            if b.pierce > 0 then
                                b.pierce = b.pierce - 1
                            else
                                b.dead = true
                                break
                            end
                        end
                    end
                end

                -- Check hit against Boss
                if not b.dead and self.boss and not self.boss.dead and not b.hitEnemies[self.boss] then
                    local d = math.sqrt((b.x - self.boss.x)^2 + (b.y - self.boss.y)^2)
                    if d <= b.radius + self.boss.radius then
                        b.hitEnemies[self.boss] = true
                        local dmg, isCrit = self.boss:takeDamage(b.damage, b.polarity, false)
                        local c = POLARITY_COLORS[b.polarity]
                        self.particles:emit(b.x, b.y, 7, c, 50, 160, 0.1, 0.25, 2.5)
                        if isCrit then
                            self.floatingText:add(b.x, b.y - 10, dmg .. "!", {1, 0.95, 0.3}, 0.95)
                            self.player.energy = math.min(self.player.maxEnergy, self.player.energy + 4)
                        end
                        if b.pierce > 0 then
                            b.pierce = b.pierce - 1
                        else
                            b.dead = true
                        end
                    end
                end
            else
                -- Enemy bullet vs Player (Polarity Absorption mechanic!)
                local d = math.sqrt((b.x - self.player.x)^2 + (b.y - self.player.y)^2)
                if d <= b.radius + self.player.radius then
                    b.dead = true
                    if b.polarity == self.player.polarity then
                        -- ABSORBED! Grants Overdrive Energy instead of damage
                        self.player.energy = math.min(self.player.maxEnergy, self.player.energy + 14)
                        self.score = self.score + 25
                        local c = POLARITY_COLORS[self.player.polarity]
                        self.particles:emit(b.x, b.y, 8, c, 40, 130, 0.15, 0.3, 2.5)
                        self.floatingText:add(self.player.x - 20, self.player.y - 22, "+ENERGY", c, 0.85)
                        gAudio:play("absorb", 0.08)
                    else
                        if self.player:takeDamage(b.damage, gAudio, self.particles) then
                            self:addShake(8, 0.2)
                            self.combo = 1
                        end
                    end
                end
            end
        end
    end

    -- Cleanup dead enemies & bullets
    for i = #self.enemies, 1, -1 do
        if self.enemies[i].dead then table.remove(self.enemies, i) end
    end
    for i = #self.bullets, 1, -1 do
        if self.bullets[i].dead then table.remove(self.bullets, i) end
    end

    self.particles:update(dt)
    self.floatingText:update(dt)

    -- Check Player Defeat
    if self.player.hp <= 0 then
        gStateMachine:change("gameover", {
            score = self.score,
            wave = self.wave,
            kills = self.kills
        })
        return
    end

    -- Check Wave 5 Boss Spawn & Victory
    if self.wave == self.maxWaves and #self.enemies == 0 and not self.bossSpawned then
        self.bossSpawned = true
        self.boss = Boss:new(640, 220)
        self.particles:emitRing(640, 220, 240, {1, 0.2, 0.78}, 0.6)
        self:addShake(12, 0.45)
        gAudio:play("boss", 0)
    end

    if self.boss and self.boss.dead then
        self.score = self.score + self.boss.score
        self.particles:emit(self.boss.x, self.boss.y, 80, {1, 0.25, 0.8}, 80, 420, 0.4, 0.9, 5)
        self.particles:emit(self.boss.x, self.boss.y, 80, {0.1, 0.95, 1}, 80, 420, 0.4, 0.9, 5)
        gAudio:play("explosion", 0)
        gStateMachine:change("victory", {
            score = self.score,
            kills = self.kills
        })
        return
    end

    -- Check Regular Wave Clear -> Transition to UpgradeState
    if self.wave < self.maxWaves and #self.enemies == 0 then
        self.waveClearTimer = self.waveClearTimer + dt
        if self.waveClearTimer >= 1.1 then
            gAudio:play("upgrade", 0)
            gStateMachine:change("upgrade", {
                player = self.player,
                wave = self.wave,
                score = self.score,
                shards = self.shards,
                kills = self.kills
            })
        end
    end
end

function PlayState:renderArenaGrid()
    -- Deep cyber background
    love.graphics.setColor(0.035, 0.045, 0.075, 1)
    love.graphics.rectangle("fill", self.arena.x, self.arena.y, self.arena.w, self.arena.h)

    -- Subtle grid lines
    local step = 50
    love.graphics.setColor(0.08, 0.14, 0.24, 0.55)
    for x = self.arena.x + step, self.arena.x + self.arena.w - 1, step do
        love.graphics.line(x, self.arena.y, x, self.arena.y + self.arena.h)
    end
    for y = self.arena.y + step, self.arena.y + self.arena.h - 1, step do
        love.graphics.line(self.arena.x, y, self.arena.x + self.arena.w, y)
    end

    -- Arena border tinted by player polarity
    local c = POLARITY_COLORS[self.player.polarity]
    love.graphics.setLineWidth(2.5)
    love.graphics.setColor(c[1], c[2], c[3], 0.75)
    love.graphics.rectangle("line", self.arena.x, self.arena.y, self.arena.w, self.arena.h, 6, 6)
    love.graphics.setLineWidth(1)
end

function PlayState:renderHUD()
    local c = POLARITY_COLORS[self.player.polarity]

    -- Top HUD Panel
    love.graphics.setColor(0.02, 0.03, 0.05, 0.95)
    love.graphics.rectangle("fill", 0, 0, 1280, 68)

    -- HP Bar
    love.graphics.setFont(gFonts.small)
    love.graphics.setColor(0.7, 0.8, 0.9, 1)
    love.graphics.print("INTEGRITY (HP)", 40, 10)
    love.graphics.setColor(0.12, 0.15, 0.22, 1)
    love.graphics.rectangle("fill", 40, 30, 230, 20, 4, 4)
    local hpRatio = math.max(0, self.player.hp / self.player.maxHp)
    love.graphics.setColor(hpRatio > 0.3 and 0.2 or 1.0, hpRatio > 0.3 and 0.92 or 0.25, 0.45, 1)
    love.graphics.rectangle("fill", 40, 30, 230 * hpRatio, 20, 4, 4)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(math.ceil(self.player.hp) .. " / " .. self.player.maxHp, 115, 32)

    -- Overdrive Energy Bar
    love.graphics.setColor(0.7, 0.8, 0.9, 1)
    love.graphics.print(self.player.energy >= 100 and "OVERDRIVE READY [E]" or "OVERDRIVE ENERGY", 295, 10)
    love.graphics.setColor(0.12, 0.15, 0.22, 1)
    love.graphics.rectangle("fill", 295, 30, 210, 20, 4, 4)
    local eRatio = self.player.energy / self.player.maxEnergy
    love.graphics.setColor(c[1], c[2], c[3], 1)
    love.graphics.rectangle("fill", 295, 30, 210 * eRatio, 20, 4, 4)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(math.floor(self.player.energy) .. "%", 385, 32)

    -- Active Polarity Badge
    love.graphics.setColor(c[1], c[2], c[3], 0.22)
    love.graphics.rectangle("fill", 535, 14, 210, 40, 6, 6)
    love.graphics.setLineWidth(2)
    love.graphics.setColor(c[1], c[2], c[3], 1)
    love.graphics.rectangle("line", 535, 14, 210, 40, 6, 6)
    love.graphics.setLineWidth(1)
    love.graphics.printf("POLARITY: " .. string.upper(self.player.polarity), 535, 25, 210, "center")

    -- Wave, Shards & Score
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print("WAVE " .. self.wave .. " / " .. self.maxWaves, 780, 14)
    love.graphics.setColor(1, 0.85, 0.25, 1)
    love.graphics.print("SHARDS: " .. self.shards, 780, 36)

    love.graphics.setColor(0.3, 0.95, 1, 1)
    love.graphics.printf("SCORE: " .. self.score .. " (" .. self.combo .. "x)", 940, 24, 300, "right")

    -- Boss Health Bar (when active)
    if self.boss and not self.boss.dead then
        local bw = 640
        local bx = (1280 - bw) / 2
        local by = 92
        local bc = POLARITY_COLORS[self.boss.polarity]
        love.graphics.setColor(0.05, 0.06, 0.1, 0.85)
        love.graphics.rectangle("fill", bx - 6, by - 22, bw + 12, 42, 6, 6)
        love.graphics.setColor(bc[1], bc[2], bc[3], 1)
        love.graphics.printf(self.boss.name .. "  [PHASE " .. self.boss.phase .. "]", bx, by - 19, bw, "center")
        love.graphics.setColor(0.15, 0.16, 0.24, 1)
        love.graphics.rectangle("fill", bx, by, bw, 14, 4, 4)
        love.graphics.setColor(bc[1], bc[2], bc[3], 1)
        love.graphics.rectangle("fill", bx, by, bw * (self.boss.hp / self.boss.maxHp), 14, 4, 4)
    end

    -- Bottom Controls Strip
    love.graphics.setColor(0.55, 0.65, 0.78, 0.85)
    love.graphics.printf(
        "[WASD] Move   |   [LMB] Fire   |   [RMB / SHIFT] Switch Polarity   |   [SPACE] Quantum Tether   |   [E] Overdrive Nova   |   [ESC] Pause",
        0, 692, 1280, "center"
    )
end

function PlayState:render()
    love.graphics.push()
    if self.shakeTimer > 0 then
        local sx = (math.random() * 2 - 1) * self.shakeMagnitude
        local sy = (math.random() * 2 - 1) * self.shakeMagnitude
        love.graphics.translate(sx, sy)
    end

    self:renderArenaGrid()

    for _, pylon in ipairs(self.pylons) do
        pylon:render(self.player.tetherRange)
    end

    for _, e in ipairs(self.enemies) do
        e:render(self.player)
    end

    if self.boss and not self.boss.dead then
        self.boss:render()
    end

    for _, b in ipairs(self.bullets) do
        b:render()
    end

    self.player:render()
    self.particles:render()
    self.floatingText:render(gFonts.small)

    love.graphics.pop()

    self:renderHUD()

    -- Wave Intro Banner
    if self.waveBannerTimer > 0 then
        local alpha = math.min(1, self.waveBannerTimer)
        love.graphics.setFont(gFonts.large)
        love.graphics.setColor(1, 1, 1, alpha)
        local label = (self.wave == self.maxWaves) and "FINAL WAVE // PROTOCOL OMEGA" or ("WAVE " .. self.wave .. " INITIATED")
        love.graphics.printf(label, 0, 320, 1280, "center")
    end
end

function PlayState:keypressed(key)
    if key == "escape" or key == "p" then
        gStateMachine:change("pause", {playState = self})
    elseif key == "lshift" or key == "rshift" then
        self.player:switchPolarity(gAudio, self.particles)
    elseif key == "space" then
        self.player:activateTether(self.pylons, gAudio, self.particles)
    elseif key == "e" or key == "q" then
        if self.player:releaseNova(self.bullets, self.enemies, self.boss, gAudio, self.particles, self.floatingText) then
            self:addShake(12, 0.35)
            self:triggerHitStop(0.04)
        end
    end
end

function PlayState:mousepressed(x, y, button)
    if button == 2 then
        self.player:switchPolarity(gAudio, self.particles)
    end
end