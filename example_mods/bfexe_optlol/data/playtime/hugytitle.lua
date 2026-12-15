function onCreate()
    makeLuaSprite('hugytitle', 'hugytitleplaytime', 0, 0)
    setObjectCamera('hugytitle', 'hud')
    screenCenter('hugytitle', 'xy')
    addLuaSprite('hugytitle', true)

    setProperty('hugytitle.alpha', 0)
    setProperty('hugytitle.scale.x', 0.8)
    setProperty('hugytitle.scale.y', 0.8)
end

function onBeatHit()
    if curBeat == 39 then
        -- Muncul
        setProperty('hugytitle.alpha', 1)

        -- Zoom ke ukuran normal
        doTweenX('titleScaleX', 'hugytitle.scale', 1, 0.2, 'backOut')
        doTweenY('titleScaleY', 'hugytitle.scale', 1, 0.2, 'backOut')

        -- Getar kamera kecil
        cameraShake('camHUD', 0.010, 0.20)
        cameraShake('camGame', 0.005, 0.20)

    elseif curBeat == 42 then
        -- Hilang perlahan
        doTweenAlpha('titleOut', 'hugytitle', 0, 0.8, 'quadIn')
    end
end