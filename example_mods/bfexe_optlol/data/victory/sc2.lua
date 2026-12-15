local spawned = false

function onBeatHit()
    if curBeat == 312 and not spawned then
        spawned = true

        -- HugyVict (kanan Dad)
        makeAnimatedLuaSprite('hugyvict', 'characters/hugyvict', 2000, 150)
        addAnimationByPrefix('hugyvict', 'Idle', 'Idle', 12, false)
        addAnimationByPrefix('hugyvict', 'Left', 'Left', 12, false)
        addAnimationByPrefix('hugyvict', 'Down', 'Down', 12, false)
        addAnimationByPrefix('hugyvict', 'Up', 'Up', 12, false)
        addAnimationByPrefix('hugyvict', 'Right', 'Right', 12, false)
        scaleObject('hugyvict', 1.35, 1.35)
        updateHitbox('hugyvict')
        addLuaSprite('hugyvict', false)
        objectPlayAnimation('hugyvict', 'Idle', true)

        -- DoeyVict (kiri Dad)
        makeAnimatedLuaSprite('doeyvict', 'characters/doeyvict', 400, 150)
        addAnimationByPrefix('doeyvict', 'Idle', 'Idle', 12, false)
        addAnimationByPrefix('doeyvict', 'Left', 'Left', 12, false)
        addAnimationByPrefix('doeyvict', 'Down', 'Down', 12, false)
        addAnimationByPrefix('doeyvict', 'Up', 'Up', 12, false)
        addAnimationByPrefix('doeyvict', 'Right', 'Right', 12, false)
        scaleObject('doeyvict', 1.5, 1.5)
        updateHitbox('doeyvict')
        addLuaSprite('doeyvict', true)
        objectPlayAnimation('doeyvict', 'Idle', true)

        setObjectOrder('hugyvict', getObjectOrder('dadGroup') - 1)
        setObjectOrder('doeyvict', getObjectOrder('dadGroup') + 1)
    end
end

function opponentNoteHit(id, direction, noteType, isSustainNote)
    if not spawned then return end

    local anim = {'Left','Down','Up','Right'}

    objectPlayAnimation('hugyvict', anim[direction + 1], true)
    objectPlayAnimation('doeyvict', anim[direction + 1], true)

    runTimer('backIdle', 0.15)
end

function onTimerCompleted(tag)
    if tag == 'backIdle' then
        objectPlayAnimation('hugyvict', 'Idle', true)
        objectPlayAnimation('doeyvict', 'Idle', true)
    end
end

function onUpdate()
    if not spawned then return end

    setProperty('hugyvict.x', getProperty('dad.x') + 0)
    setProperty('hugyvict.y', getProperty('dad.y') - 175)

    setProperty('doeyvict.x', getProperty('dad.x') - 1000)
    setProperty('doeyvict.y', getProperty('dad.y') - 35)
end