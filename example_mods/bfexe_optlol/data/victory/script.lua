local done = false

function onSongStart()
    -- sembunyikan semua note (0–7)
    for i = 0, 7 do
        setPropertyFromGroup('strumLineNotes', i, 'alpha', 0)
    end
end

function onStepHit()
    if curStep >= 122 and not done then
        done = true
        debugPrint('')

        for i = 0, 7 do
            noteTweenAlpha('fade'..i, i, 1, 0.5, 'linear')
        end
    end
end