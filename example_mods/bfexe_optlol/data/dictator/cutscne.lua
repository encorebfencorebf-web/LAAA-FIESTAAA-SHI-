-- script by Archie

local allowCountdown = false

function onStartCountdown()

    if not allowCountdown then

        if isStoryMode then
            startVideo('playtime')
        else
            startVideo('loadex')
        end

        allowCountdown = true

        return Function_Stop
    end

    return Function_Continue
end