local done = false

function onUpdatePost()
    if not done then

        -- Hilangkan semua receptor
        for i = 0, 7 do
            setPropertyFromGroup('strumLineNotes', i, 'alpha', 0)
        end

        -- Hilangkan semua note yang sedang berjalan
        for i = 0, getProperty('notes.length') - 1 do
            setPropertyFromGroup('notes', i, 'alpha', 0)
        end

    end
end

function onStepHit()
    if curStep >= 127 and not done then
        done = true

        -- Munculkan semua receptor
        for i = 0, 7 do
            noteTweenAlpha('fadeStrum' .. i, i, 1, 0.5, 'linear')
        end
    end
end