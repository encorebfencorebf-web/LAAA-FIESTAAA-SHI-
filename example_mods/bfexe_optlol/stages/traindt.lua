local trainSpeed = 0.18 -- lebih cepat

function onCreate()

    makeLuaSprite('pn2', 'BG/trai', -100, -200)
    scaleObject('pn2', 2.25, 2.25)
    addLuaSprite('pn2', true)
    setProperty('gf.visible', true)

    makeLuaSprite('pn', 'BG/trainbg', 250, 0)
    scaleObject('pn', 2.25, 2.25)
    addLuaSprite('pn', true)

    makeLuaSprite('hugyfall', 'BG/hugyfall', 100, -120) -- Atur X dan Y
    scaleObject('hugyfall', 5, 5) -- Atur ukuran
    setProperty('hugyfall.visible', false)
    addLuaSprite('hugyfall', true) -- atau false jika di belakang karakter
    setProperty('hugyfall.angle', 67)
    setScrollFactor('hugyfall', 1.5, 1.5)

    createInstance('drhsdt', 'objects.Character', {1425, 350, 'drhsdt', false})
    addInstance('drhsdt', false)

    setObjectOrder('drhsdt', 20)
end

function onStepHit()

    if curStep == 523 then
        setProperty('trainSign.visible', false)
end

    if curStep == 1984 then
        setProperty('robe.visible', false)
        setProperty('hugyfall.visible', false)
        setProperty('trainSign.visible', false)
    end

end

function onCreatePost()

    setObjectOrder('pn2', getObjectOrder('dadGroup') - 1)
    setObjectOrder('pn', getObjectOrder('dadGroup') - 2)

    startTrainLoop()
end

function startTrainLoop()

    doTweenX('trainMove1', 'pn', -999, trainSpeed, 'linear')

end

function onTweenCompleted(tag)

    if tag == 'trainMove1' then

        setProperty('pn.x', 250)
        setProperty('pn.y', 0)

        doTweenX('trainMove1', 'pn', -999, trainSpeed, 'linear')

    end
end

local drhsdtAltSection = false

function onSectionHit()
    local section = curSection

    if SONG.notes[section + 1] ~= nil then
        drhsdtAltSection = SONG.notes[section + 1].altAnim
    else
        drhsdtAltSection = false
    end
end


function goodNoteHit(id, direction, noteType, isSustainNote)

    -- GF + DRHSDT
    if noteType == 'gf_drhsdt' then
        playDrhsdtAnim(direction)

    -- BF + GF + DRHSDT
    elseif noteType == 'bf_gf_drhsdt' then
        playDrhsdtAnim(direction)

    -- No Animation
    elseif noteType == 'No Animation' then
        playDrhsdtAnim(direction)
    end
end

function playDrhsdtAnim(direction)
    if direction == 0 then
        objectPlayAnimation('drhsdt', 'singLEFT', true)

    elseif direction == 1 then
        objectPlayAnimation('drhsdt', 'singDOWN', true)

    elseif direction == 2 then
        objectPlayAnimation('drhsdt', 'singUP', true)

    elseif direction == 3 then
        objectPlayAnimation('drhsdt', 'singRIGHT', true)
    end

    runTimer('drhsdtIdle', 1)
end

function onTimerCompleted(tag)
    if tag == 'drhsdtIdle' then
        objectPlayAnimation('drhsdt', 'idle', true)
    end
end