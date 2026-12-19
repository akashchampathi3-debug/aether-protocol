AudioEngine = {}
AudioEngine.__index = AudioEngine

local function generateSound(duration, generatorFn)
    local sampleRate = 44100
    local samples = math.floor(sampleRate * duration)
    local soundData = love.sound.newSoundData(samples, sampleRate, 16, 1)

    for i = 0, samples - 1 do
        local t = i / sampleRate
        local progress = i / samples
        local sample = generatorFn(t, progress)
        sample = math.max(-1, math.min(1, sample))
        soundData:setSample(i, sample)
    end

    return love.audio.newSource(soundData, "static")
end

function AudioEngine:new()
    local ae = {
        sounds = {},
        muted = false
    }
    setmetatable(ae, AudioEngine)
    ae:initSounds()
    return ae
end

function AudioEngine:initSounds()
    -- Crisp plasma shoot
    self.sounds.shoot = generateSound(0.09, function(t, p)
        local freq = 720 * (1 - p * 0.75)
        local env = (1 - p) ^ 2
        local wave = math.sin(2 * math.pi * freq * t) + 0.3 * math.sin(4 * math.pi * freq * t)
        return wave * env * 0.22
    end)

    -- Polarity switch chime
    self.sounds.switch = generateSound(0.14, function(t, p)
        local freq = p < 0.5 and 520 or 880
        local env = (1 - p) ^ 1.5
        return math.sin(2 * math.pi * freq * t) * env * 0.25
    end)

    -- Bullet absorb energy ping
    self.sounds.absorb = generateSound(0.12, function(t, p)
        local freq = 600 + p * 700
        local env = math.sin(p * math.pi)
        return math.sin(2 * math.pi * freq * t) * env * 0.24
    end)

    -- Quantum tether hook
    self.sounds.tether = generateSound(0.18, function(t, p)
        local freq = 300 + math.sin(p * math.pi * 3) * 250 + p * 400
        local env = (1 - p)
        local sq = (math.sin(2 * math.pi * freq * t) > 0) and 1 or -1
        return (math.sin(2 * math.pi * freq * t) * 0.6 + sq * 0.4) * env * 0.22
    end)

    -- Tether slice / critical shatter
    self.sounds.slice = generateSound(0.22, function(t, p)
        local freq = 1100 * (1 - p * 0.6)
        local noise = (math.random() * 2 - 1) * 0.35
        local env = (1 - p) ^ 1.8
        return (math.sin(2 * math.pi * freq * t) * 0.65 + noise) * env * 0.30
    end)

    -- Enemy explosion
    self.sounds.explosion = generateSound(0.32, function(t, p)
        local freq = 140 * (1 - p * 0.8)
        local noise = (math.random() * 2 - 1) * 0.7
        local bass = math.sin(2 * math.pi * freq * t) * 0.6
        local env = (1 - p) ^ 2.2
        return (noise + bass) * env * 0.35
    end)

    -- Player hurt impact
    self.sounds.hurt = generateSound(0.28, function(t, p)
        local freq = 110 * (1 - p * 0.5)
        local sq = (math.sin(2 * math.pi * freq * t) > 0) and 1 or -1
        local noise = (math.random() * 2 - 1) * 0.4
        local env = (1 - p) ^ 1.6
        return (sq * 0.6 + noise) * env * 0.35
    end)

    -- Upgrade / Wave clear fanfare
    self.sounds.upgrade = generateSound(0.35, function(t, p)
        local freq = 440
        if p > 0.33 then freq = 554.37 end
        if p > 0.66 then freq = 659.25 end
        local env = (1 - p * 0.5)
        return math.sin(2 * math.pi * freq * t) * env * 0.25
    end)

    -- Boss warning roar
    self.sounds.boss = generateSound(0.65, function(t, p)
        local freq = 75 + math.sin(t * 25) * 18
        local saw = 2 * ((t * freq) % 1) - 1
        local env = math.sin(p * math.pi)
        return saw * env * 0.32
    end)
end

function AudioEngine:play(name, pitchVariance)
    if self.muted or not self.sounds[name] then return end
    local clone = self.sounds[name]:clone()
    if pitchVariance then
        clone:setPitch(1 + (math.random() * 2 - 1) * pitchVariance)
    end
    clone:play()
end