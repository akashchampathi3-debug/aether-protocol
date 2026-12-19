UpgradeState = setmetatable({}, {__index = BaseState})
UpgradeState.__index = UpgradeState

function UpgradeState:new()
    local state = BaseState:new()
    setmetatable(state, UpgradeState)
    return state
end

function UpgradeState:enter(params)
    self.player = params.player
    self.wave = params.wave
    self.score = params.score
    self.shards = params.shards
    self.kills = params.kills
    self.selected = 1

    self.upgrades = {
        {
            title = "NANITE HULL REPAIR",
            desc = "Restore +45 HP and increase Max HP by +20.",
            cost = 45,
            apply = function(p)
                p.maxHp = p.maxHp + 20
                p.hp = math.min(p.maxHp, p.hp + 45)
            end
        },
        {
            title = "OVERCLOCKED CAPACITOR",
            desc = "Increase fire rate by +18% and plasma damage by +4.",
            cost = 60,
            apply = function(p)
                p.fireRate = math.max(0.06, p.fireRate * 0.82)
                p.damage = p.damage + 4
            end
        },
        {
            title = "MULTI-BARREL EMITTER",
            desc = "Add +1 parallel plasma barrel (up to 4 streams).",
            cost = 85,
            maxed = self.player.multiShot >= 4,
            apply = function(p)
                p.multiShot = math.min(4, p.multiShot + 1)
            end
        },
        {
            title = "PHASE-PIERCING ROUNDS",
            desc = "Projectiles pierce +1 additional enemy target.",
            cost = 75,
            maxed = self.player.piercing >= 3,
            apply = function(p)
                p.piercing = math.min(3, p.piercing + 1)
            end
        },
        {
            title = "QUANTUM TETHER COIL",
            desc = "Increase Tether range +55px and reduce cooldown by 20%.",
            cost = 55,
            apply = function(p)
                p.tetherRange = math.min(520, p.tetherRange + 55)
                p.tetherMaxCooldown = math.max(0.45, p.tetherMaxCooldown * 0.80)
            end
        }
    }
end

function UpgradeState:buySelected()
    local item = self.upgrades[self.selected]
    if not item or item.purchased or item.maxed then return end
    if self.shards >= item.cost then
        self.shards = self.shards - item.cost
        item.apply(self.player)
        item.purchased = true
        gAudio:play("upgrade", 0.05)
    end
end

function UpgradeState:proceedNextWave()
    gStateMachine:change("play", {
        player = self.player,
        wave = self.wave + 1,
        score = self.score,
        shards = self.shards,
        kills = self.kills
    })
end

function UpgradeState:render()
    love.graphics.setColor(0.03, 0.04, 0.07, 1)
    love.graphics.rectangle("fill", 0, 0, 1280, 720)

    love.graphics.setFont(gFonts.large)
    love.graphics.setColor(0.1, 0.95, 1.0, 1)
    love.graphics.printf("WAVE " .. self.wave .. " CLEARED // ARMORY UPGRADES", 0, 55, 1280, "center")

    love.graphics.setFont(gFonts.medium)
    love.graphics.setColor(1, 0.85, 0.25, 1)
    love.graphics.printf("AVAILABLE DATA SHARDS: " .. self.shards, 0, 115, 1280, "center")

    local cardW, cardH = 760, 76
    local startX = (1280 - cardW) / 2
    local startY = 175

    for i, item in ipairs(self.upgrades) do
        local y = startY + (i - 1) * 90
        local isSel = (i == self.selected)

        love.graphics.setColor(isSel and 0.10 or 0.06, isSel and 0.16 or 0.09, isSel and 0.26 or 0.15, 1)
        love.graphics.rectangle("fill", startX, y, cardW, cardH, 8, 8)

        love.graphics.setLineWidth(isSel and 2.5 or 1.2)
        if item.purchased then
            love.graphics.setColor(0.2, 0.9, 0.45, 1)
        elseif isSel then
            love.graphics.setColor(0.1, 0.95, 1.0, 1)
        else
            love.graphics.setColor(0.25, 0.35, 0.5, 0.8)
        end
        love.graphics.rectangle("line", startX, y, cardW, cardH, 8, 8)
        love.graphics.setLineWidth(1)

        love.graphics.setFont(gFonts.medium)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.print(item.title, startX + 22, y + 12)

        love.graphics.setFont(gFonts.small)
        love.graphics.setColor(0.72, 0.82, 0.92, 1)
        love.graphics.print(item.desc, startX + 22, y + 44)

        love.graphics.setFont(gFonts.medium)
        if item.purchased then
            love.graphics.setColor(0.2, 0.95, 0.5, 1)
            love.graphics.printf("INSTALLED", startX, y + 24, cardW - 22, "right")
        elseif item.maxed then
            love.graphics.setColor(0.6, 0.6, 0.6, 1)
            love.graphics.printf("MAXED", startX, y + 24, cardW - 22, "right")
        else
            local canAfford = self.shards >= item.cost
            love.graphics.setColor(canAfford and 1 or 0.9, canAfford and 0.85 or 0.3, 0.25, 1)
            love.graphics.printf(item.cost .. " SHARDS", startX, y + 24, cardW - 22, "right")
        end
    end

    love.graphics.setFont(gFonts.small)
    love.graphics.setColor(0.75, 0.85, 0.95, 1)
    love.graphics.printf("[UP / DOWN] Select Upgrade   |   [ENTER] Purchase   |   [SPACE] Launch Wave " .. (self.wave + 1), 0, 655, 1280, "center")
end

function UpgradeState:keypressed(key)
    if key == "up" or key == "w" then
        self.selected = (self.selected - 2) % #self.upgrades + 1
    elseif key == "down" or key == "s" then
        self.selected = self.selected % #self.upgrades + 1
    elseif key == "return" or key == "kpenter" then
        self:buySelected()
    elseif key == "space" then
        self:proceedNextWave()
    end
end