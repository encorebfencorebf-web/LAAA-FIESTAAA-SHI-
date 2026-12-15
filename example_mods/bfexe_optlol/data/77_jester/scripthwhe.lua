function onCreatePost()
    -- Dad hilang saat awal
    setProperty('dad.alpha', 0)
end

function onSongStart()
    -- Muncul dengan smooth (ease)
    doTweenAlpha('dadFadeIn', 'dad', 1, 1, 'quadOut')
end