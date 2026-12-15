function onCreate()
    makeLuaSprite('blackscreen', '', 0, 0)
    makeGraphic('blackscreen', screenWidth, screenHeight, '000000')
    setObjectCamera('blackscreen', 'other')
    addLuaSprite('blackscreen', true)
    setProperty('blackscreen.alpha', 0)

    makeLuaSprite('imagen1', 'chapter1/song_w', 0, 0)
    setObjectCamera('imagen1', 'other')
    setProperty('imagen1.alpha', 0)
    addLuaSprite('imagen1', true)
    setProperty('imagen1.x', screenWidth / 2 - getProperty('imagen1.width') / 2)
    setProperty('imagen1.y', screenHeight / 2 - getProperty('imagen1.height') / 2 - 165)

    makeLuaSprite('imagen2', 'chapter1/powerdown', 0, 0)
    setObjectCamera('imagen2', 'other')
    setProperty('imagen2.alpha', 0)
    addLuaSprite('imagen2', true)
    setProperty('imagen2.x', screenWidth / 2 - getProperty('imagen2.width') / 2)
    setProperty('imagen2.y', screenHeight / 2 - getProperty('imagen2.height') / 2 - 170)

    makeLuaSprite('imagen3', 'chapter1/powerdownc', 0, 0)
    setObjectCamera('imagen3', 'other')
    setProperty('imagen3.alpha', 0)
    addLuaSprite('imagen3', true)
    setProperty('imagen3.x', screenWidth / 2 - getProperty('imagen3.width') / 2)
    setProperty('imagen3.y', screenHeight / 2 - getProperty('imagen3.height') / 2 - 110)

    runTimer('startFade', 5.0)
end

function onBeatHit()
    if curBeat == 10 then
        doTweenAlpha('fadeInImagen', 'imagen1', 1, 0.5, 'sineInOut')
        runTimer('subir1', 1)
        runTimer('desaparecer1', 5)

        runTimer('aparecer2', 1)
        runTimer('desaparecer2', 5)

        runTimer('aparecer3', 2)
        runTimer('desaparecer3', 5)
    end
end

function onTimerCompleted(tag)
    if tag == 'startFade' then
        doTweenAlpha('fadeOutBlack', 'blackscreen', 0, 3.0, 'linear')

    elseif tag == 'subir1' then
        doTweenY('moverImagen1', 'imagen1', getProperty('imagen1.y') - 50, 0.5, 'sineInOut')

    elseif tag == 'desaparecer1' then
        doTweenAlpha('fadeOut1', 'imagen1', 0, 0.5, 'sineInOut')

    elseif tag == 'aparecer2' then
        doTweenAlpha('fadeIn2', 'imagen2', 1, 0.5, 'sineInOut')

    elseif tag == 'desaparecer2' then
        doTweenAlpha('fadeOut2', 'imagen2', 0, 0.5, 'sineInOut')

    elseif tag == 'aparecer3' then
        doTweenAlpha('fadeIn3', 'imagen3', 1, 0.5, 'sineInOut')

    elseif tag == 'desaparecer3' then
        doTweenAlpha('fadeOut3', 'imagen3', 0, 0.5, 'sineInOut')
    end
end

function onTweenCompleted(tag)
    if tag == 'fadeOutBlack' then
        removeLuaSprite('blackscreen', true)
    end
end