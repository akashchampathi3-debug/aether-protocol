FloatingText = {}
FloatingText.__index = FloatingText

function FloatingText:new()
    local ft = {
        items = {}
    }
    setmetatable(ft, FloatingText)
    return ft
end

function FloatingText:add(x, y, text, color, scale)
    table.insert(self.items, {
        x = x + (math.random() * 16 - 8),
        y = y - 10,
        vy = -55,
        text = text,
        color = color or {1, 1, 1},
        scale = scale or 1,
        life = 0.75,
        maxLife = 0.75
    })
end

function FloatingText:update(dt)
    local i = 1
    local n = #self.items
    while i <= n do
        local item = self.items[i]
        item.y = item.y + item.vy * dt
        item.vy = item.vy * (1 - 2.5 * dt)
        item.life = item.life - dt
        if item.life <= 0 then
            self.items[i] = self.items[n]
            self.items[n] = nil
            n = n - 1
        else
            i = i + 1
        end
    end
end

function FloatingText:render(font)
    love.graphics.setFont(font)
    for _, item in ipairs(self.items) do
        local alpha = math.max(0, item.life / item.maxLife)
        love.graphics.setColor(0, 0, 0, alpha * 0.7)
        love.graphics.print(item.text, item.x + 1, item.y + 1, 0, item.scale, item.scale)
        love.graphics.setColor(item.color[1], item.color[2], item.color[3], alpha)
        love.graphics.print(item.text, item.x, item.y, 0, item.scale, item.scale)
    end
end