function onEvent(name, value1, value2)
    if name == 'playVideo' then
        local canSkip = true

        if value2 == 'false' then
            canSkip = false
        end

        startVideo(value1, canSkip, true, false, true)
    end
end