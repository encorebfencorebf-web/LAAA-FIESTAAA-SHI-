-- Event: Camera Speed
-- Psych Engine 1.0.4

function onEvent(name, value1, value2)

    if name == 'camf' then
        
        -- value1 = kecepatan kamera
        -- contoh: 0.5 / 1 / 2 / 5

        setProperty('cameraSpeed', tonumber(value1))
    end
end