function onCreate()
    makeLuaSprite('doey', 'BG/doey', 0, 0)
    scaleObject('doey', 3.333333, 3.333333, true)
    addLuaSprite('doey', false)

    setProperty('gf.visible', false)

    createInstance('uirock', 'Character', {0, 0, 'uirock', false})
    addInstance('uirock', 'members')

    setObjectCamera('uirock', 'hud')
end

function onBeatHit()
    if curBeat >= 295 and (curBeat - 295) % 2 == 0 then
        callMethod('uirock.playAnim', {'fall', true})
    end
end
