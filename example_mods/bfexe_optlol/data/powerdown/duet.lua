local duet = false
local duetEnabled = true

-- =====================================================
-- DUET CONTROL
-- =====================================================

function onStepHit()
    if curStep == 544 then
        duet = true
    end

    if curStep == 1964 then
        duet = false
    end
end

-- =====================================================
-- SPACE DODGE EVENT
-- =====================================================

function onEvent(name, value1, value2)
    if name == 'Space Dodge' then
        -- Matikan animasi duet sementara
        duetEnabled = false

        -- Timer 0.85 detik
        runTimer('spaceDodgeDuet', 1.5)
    end
end

function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'spaceDodgeDuet' then
        -- Aktifkan kembali hanya jika duet masih aktif
        if duet then
            duetEnabled = true
        else
            duetEnabled = false
        end
    end
end

-- =====================================================
-- TAP NOTE
-- =====================================================

function goodNoteHit(id, direction, noteType, isSustainNote)
    if duet and duetEnabled then

        local anim = 'singLEFT'

        if direction == 1 then
            anim = 'singDOWN'
        elseif direction == 2 then
            anim = 'singUP'
        elseif direction == 3 then
            anim = 'singRIGHT'
        end

        triggerEvent('Play Animation', anim, 'gf')
        setProperty('gf.holdTimer', 0)
    end
end

-- =====================================================
-- HOLD NOTE FIX
-- =====================================================

function onUpdate()
    if duet and duetEnabled then

        if keyPressed('left') then
            triggerEvent('Play Animation', 'singLEFT', 'gf')
        elseif keyPressed('down') then
            triggerEvent('Play Animation', 'singDOWN', 'gf')
        elseif keyPressed('up') then
            triggerEvent('Play Animation', 'singUP', 'gf')
        elseif keyPressed('right') then
            triggerEvent('Play Animation', 'singRIGHT', 'gf')
        end

    end
end