StateMachine = {}
StateMachine.__index = StateMachine

function StateMachine:new(states)
    local sm = {
        empty = BaseState:new(),
        states = states or {},
        current = nil
    }
    sm.current = sm.empty
    setmetatable(sm, StateMachine)
    return sm
end

function StateMachine:change(stateName, enterParams)
    assert(self.states[stateName], "State does not exist: " .. tostring(stateName))
    self.current:exit()
    self.current = self.states[stateName]()
    self.current:enter(enterParams)
end

function StateMachine:update(dt)
    self.current:update(dt)
end

function StateMachine:render()
    self.current:render()
end

function StateMachine:keypressed(key)
    self.current:keypressed(key)
end

function StateMachine:mousepressed(x, y, button)
    self.current:mousepressed(x, y, button)
end