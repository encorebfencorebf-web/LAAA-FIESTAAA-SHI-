function onCreate()
    makeLuaSprite('doey', 'BG/white', 0, 0)
    scaleObject('doey', 11, 11, true)
    addLuaSprite('doey', false)

    setProperty('gf.visible', false)
end

function onStepHit()
    if curStep == 528 then
        loadGraphic('doey', 'BG/hal')
    end

    if curStep == 768 then
        loadGraphic('doey', 'BG/white')
    end

    if curStep == 1040 then
        loadGraphic('doey', 'BG/hal')
    end

    if curStep == 1168 then
        loadGraphic('doey', 'BG/white')
    end
end