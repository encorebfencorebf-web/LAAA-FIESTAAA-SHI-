-- Event: Shaking
-- Psych Engine 1.0.4

function onEvent(name, value1, value2)
    if name ~= 'shaking' then
        return
    end

    local duration = tonumber(value1)
    local strength = tonumber(value2)

    -- Validasi nilai
    if not duration or not strength then
        return
    end

    if duration <= 0 or strength <= 0 then
        return
    end

    -- Camera shake
    cameraShake('game', duration, strength)
    cameraShake('hud', duration, strength)
end