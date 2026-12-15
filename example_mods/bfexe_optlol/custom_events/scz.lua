function onEvent(name, value1, value2)
    if name == 'scz' then
        local zoom = tonumber(value1)
        local dur = tonumber(value2)

        -- kalau zoom kosong → balik ke default (1.0)
        if zoom == nil then
            zoom = 1.0
        end

        -- kalau dur kosong → langsung
        if dur == nil or dur <= 0 then
            setProperty('defaultCamZoom', zoom)
        else
            doTweenZoom('sczTween', 'camGame', zoom, dur, 'quadOut')
        end
    end
end