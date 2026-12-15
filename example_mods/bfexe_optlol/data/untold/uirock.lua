
local flipped = false
local mode = 'hard'
local hard = false

function onCreate()
    if mode == 'hard' then
        hard = true
    elseif mode == 'hard_no_mechanic' then
        hard = false
    end

    -- UIrock
    makeAnimatedLuaSprite('uirock', 'Ui rock', -100, 0)
    scaleObject('uirock', 1, 1)

    addAnimationByPrefix('uirock', 'fall', 'Fall', 12, false)

    setObjectCamera('uirock', 'camHUD')
    setProperty('uirock.flipX', false)
    setProperty('uirock.visible', false)
    setProperty('uirock.alpha', 0)

    addLuaSprite('uirock', hard)
    playAnim('uirock', 'fall', true)

    -- Collapse
    makeLuaSprite('collapse', 'image/collapse', 0, 0)
    setObjectCamera('collapse', 'camHUD')
    setGraphicSize('collapse', screenWidth, screenHeight)
    setProperty('collapse.visible', false)
    setProperty('collapse.alpha', 0)

    addLuaSprite('collapse', true)
end

function onCreatePost()
    -- UIrock berada di belakang note
    setObjectOrder('uirock', getObjectOrder('strumLineNotes') - 1)
end

function onStepHit()
    if curStep == 1710 then
        setProperty('uirock.visible', true)
        setProperty('uirock.alpha', 1)
    end

    if curStep == 2487 then
        setProperty('uirock.visible', false)
        setProperty('uirock.alpha', 0)

        setProperty('collapse.visible', true)
        setProperty('collapse.alpha', 1)
    end
end

function onUpdatePost()
    if curStep >= 2487 or not getProperty('uirock.visible') then
        return
    end

    if getProperty('uirock.animation.curAnim.finished') then
        flipped = not flipped
        setProperty('uirock.flipX', flipped)
        playAnim('uirock', 'fall', true)
    end
end
