local playedCutscene = false

function onEndSong()
if playedCutscene then
return Function_Continue
end

-- Hanya Story Mode
if not isStoryMode then
    return Function_Continue
end

-- Cegah pemutaran berulang
playedCutscene = true

-- Putar video ending
startVideo('endpw')

return Function_Stop

end
