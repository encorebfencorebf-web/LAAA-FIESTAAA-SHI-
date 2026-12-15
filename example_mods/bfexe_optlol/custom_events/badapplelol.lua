function onCreatePost()
    makeLuaSprite('whitebg')
    setScrollFactor('whitebg', 0, 0)

    -- Ukuran mengikuti layar, bukan 10000 x 10000
    makeGraphic('whitebg', screenWidth, screenHeight, 'ffffff')

    addLuaSprite('whitebg', false)
    setProperty('whitebg.alpha', 0)
    screenCenter('whitebg', 'xy')
end

function onEvent(n, v1, v2)
    if n ~= 'badapplelol' then
        return
    end

    local mode = string.lower(v1)

    if mode == 'a' then

        doTweenAlpha('applebadxd69', 'whitebg', 1, v2, 'linear')

        doTweenColor('badapplexd', 'boyfriend', '000000', v2, 'linear')
        doTweenColor('badapplexd1', 'dad', '000000', v2, 'linear')
        doTweenColor('badapplexd2', 'gf', '000000', v2, 'linear')

        doTweenColor('badapplexd6', 'healthBar', '000000', v2, 'linear')
        doTweenColor('badapplexd100', 'iconP1', '000000', v2, 'linear')
        doTweenColor('badapplexd10', 'iconP2', '000000', v2, 'linear')

    elseif mode == 'b' then

        doTweenAlpha('applebadxd', 'whitebg', 0, v2, 'linear')

        doTweenColor('badapplexd3', 'boyfriend', 'FFFFFF', v2, 'linear')
        doTweenColor('badapplexd4', 'dad', 'FFFFFF', v2, 'linear')
        doTweenColor('badapplexd5', 'gf', 'FFFFFF', v2, 'linear')

        callMethod('reloadHealthBarColors')

        doTweenColor('badapplexd101', 'iconP1', 'FFFFFF', v2, 'linear')
        doTweenColor('badapplexd11', 'iconP2', 'FFFFFF', v2, 'linear')

    end
end