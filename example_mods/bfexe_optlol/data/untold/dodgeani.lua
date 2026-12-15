function onEvent(name, value1, value2)
    if name == 'Space Dodge' then
        -- Nonaktifkan animasi note Dad
        for i = 0, getProperty('notes.length') - 1 do
            if not getPropertyFromGroup('notes', i, 'mustPress') then
                setPropertyFromGroup('notes', i, 'noAnimation', true)
            end
        end

        -- Tunggu 0.85 detik
        runTimer('bfDodge', 0.85)
    end
end

function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'bfDodge' then
        -- Nonaktifkan animasi note Player
        for i = 0, getProperty('notes.length') - 1 do
            if getPropertyFromGroup('notes', i, 'mustPress') then
                setPropertyFromGroup('notes', i, 'noAnimation', true)
            end
        end

        -- BF memainkan animasi dodge
        characterPlayAnim('boyfriend', 'dodge', true)
        setProperty('boyfriend.specialAnim', true)

        -- Tunggu 0.5 detik
        runTimer('afterDodge', 0.5)

    elseif tag == 'afterDodge' then
        -- Aktifkan kembali animasi note Dad
        for i = 0, getProperty('notes.length') - 1 do
            if not getPropertyFromGroup('notes', i, 'mustPress') then
                setPropertyFromGroup('notes', i, 'noAnimation', false)
            end
        end

        -- Aktifkan kembali animasi note Player
        for i = 0, getProperty('notes.length') - 1 do
            if getPropertyFromGroup('notes', i, 'mustPress') then
                setPropertyFromGroup('notes', i, 'noAnimation', false)
            end
        end

        -- BF kembali ke idle
        characterPlayAnim('boyfriend', 'idle', true)
        setProperty('boyfriend.specialAnim', false)
    end
end