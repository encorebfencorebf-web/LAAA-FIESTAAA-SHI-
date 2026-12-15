
local trainSpeed = 0.18

function onCreate()
    makeLuaSprite('robe', 'BG/train')
    scaleObject('robe', 2.083333, 2.083333, true)
    addLuaSprite('robe')

    setProperty('gf.visible', true)

    makeLuaSprite('pn2', 'BG/trai', -100, -200)
    scaleObject('pn2', 2.25, 2.25)
    addLuaSprite('pn2', true)

    makeLuaSprite('pn', 'BG/trainbg', 250, 0)
    scaleObject('pn', 2.25, 2.25)
    addLuaSprite('pn', true)

    makeLuaSprite('trainSign', 'BG/trainsigh', 250, 0)
    scaleObject('trainSign', 1.666667, 1.666667)
    setScrollFactor('trainSign', 1.5, 1.5)
    addLuaSprite('trainSign', true)

    makeLuaSprite('hugyfall', 'BG/hugyfall', 100, -120)
    scaleObject('hugyfall', 5, 5)
    setProperty('hugyfall.visible', false)
    setProperty('hugyfall.angle', 67)
    setScrollFactor('hugyfall', 1.5, 1.5)
    addLuaSprite('hugyfall', true)
end

function onCreatePost()
    setObjectOrder('pn2', getObjectOrder('dadGroup') - 4)
    setObjectOrder('pn', getObjectOrder('dadGroup') - 5)

    startTrainLoop()
end

function startTrainLoop()
    doTweenX('trainMove1', 'pn', -999, trainSpeed, 'linear')
end

function onTweenCompleted(tag)
    if tag == 'trainMove1' then
        setProperty('pn.x', 250)
        setProperty('pn.y', 0)
        startTrainLoop()
    end
end

function onStepHit()
    if curStep == 523 then
        setProperty('trainSign.visible', false)

    elseif curStep == 544 then
        setProperty('hugyfall.visible', true)
        setProperty('trainSign.visible', true)
        setProperty('trainSign.alpha', 0.7)
        setProperty('trainSign.y', getProperty('trainSign.y') - 250)

    elseif curStep == 1984 then
        setProperty('robe.visible', false)
        setProperty('hugyfall.visible', false)
        setProperty('trainSign.visible', false)
    end
end
