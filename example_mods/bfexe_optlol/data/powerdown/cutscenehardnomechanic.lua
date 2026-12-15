local videoStarted = false

function onStartCountdown()
    -- Hanya bekerja di hard_no_mechanic
    if string.lower(difficultyName) ~= 'hard_no_mechanic' then
        return Function_Continue
    end

    -- Jalankan cutscene sekali saja
    if not videoStarted then
        videoStarted = true

        if isStoryMode then
            -- STORY MODE
            startVideo('pwcut', false)
        else
            -- FREEPLAY
            startVideo('loadc5', false)
        end

        return Function_Stop
    end

    return Function_Continue
end