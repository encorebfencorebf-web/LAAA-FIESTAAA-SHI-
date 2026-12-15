function onEvent(name, value1, value2)
    if name == 'Space Dodge' then
        -- Nonaktifkan animasi note Dad
        for i = 0, getProperty('notes.length') - 1 do
            if not getPropertyFromGroup('notes', i, 'mustPress') then
                setPropertyFromGroup('notes', i, 'noAnimation', true)
            end
        end

        -- Tunggu 0.85 detik
        runTimer('gfDodge', 0.85)
    end
end

function onTimerCompleted(tag, loops, loopsLeft)
    if tag == 'gfDodge' then
        -- Nonaktifkan animasi note Player
        for i = 0, getProperty('notes.length') - 1 do
            if getPropertyFromGroup('notes', i, 'mustPress') then
                setPropertyFromGroup('notes', i, 'noAnimation', true)
            end
        end

        -- GF memainkan animasi dodge
        characterPlayAnim('gf', 'dodge', true)
        characterPlayAnim('boyfriend', 'dodge', true)
        setProperty('gf.specialAnim', true)

        -- Tunggu 0.5 detik setelah dodge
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

        -- GF kembali ke idle
        characterPlayAnim('gf', 'idle', true)
        setProperty('gf.specialAnim', false)
    end
end