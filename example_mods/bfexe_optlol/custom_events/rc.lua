-- Script Event: Putar Layar
-- Psych Engine 1.0.4

function onEvent(name, value1, value2)
    if name ~= 'rc' then
        return
    end

    -- Ambil nilai rotasi dan durasi
    local angle = tonumber(value1)
    local duration = tonumber(value2)

    -- Validasi data
    if not angle or not duration or duration < 0 then
        return
    end

    -- Hentikan tween sebelumnya
    cancelTween('screenRotate')
    cancelTween('hudRotate')

    -- Rotasi kamera
    doTweenAngle('screenRotate', 'camGame', angle, duration, 'linear')
    doTweenAngle('hudRotate', 'camHUD', angle, duration, 'linear')
end