local bulletCreated = false
local animkStarted = false

function onCreate()
    -- Buat instance karakter bullet
    createInstance('bullet', 'objects.Character', {2000, 1150, 'bullet'})
    addInstance('bullet', true)

    -- Tempatkan tepat di posisi BF
    setProperty('bullet.x', getProperty('boyfriend.x'))
    setProperty('bullet.y', getProperty('boyfriend.y'))

    bulletCreated = true

    -- Sembunyikan sebelum digunakan
    setProperty('bullet.visible', true)
end

function onEvent(name, value1, value2)
    if name == 'Space Dodge' then
        -- Mulai timer 0.85 detik
        runTimer('animk', 0.85)
        animkStarted = true
    end
end

function onStepHit()
    if string.lower(songName) == 'untold'
    and curStep == 1205
    and bulletCreated then
        setProperty('bullet.visible', true)
    end
end

function onTimerCompleted(tag)
    if tag == 'animk' and animkStarted then
        if string.lower(songName) == 'untold'
        and curStep >= 1205 then
            -- Mainkan animasi kill
            playAnim('bullet', 'kill', true)
        end

        animkStarted = false
    end
end

function hide()
    -- saat Mainkan animasi kill
    setProperty('bullet.alpha', 0)
end