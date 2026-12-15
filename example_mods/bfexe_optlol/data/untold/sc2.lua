local customGameOver = false

function onEvent(name, value1, value2)
    if name == 'Space Dodge' then
        if string.lower(value1) == 'attack' and value2 == '1' then
            customGameOver = true
        end
    end
end

function onGameOverStart()
    if customGameOver then
        -- Game Over pertama
        setPropertyFromClass(
            'substates.GameOverSubstate',
            'characterName',
            'bfdoey-dead'
        )

        -- Tunggu 2.5 detik
        runTimer('changeGameOver', 3.5)
    end
end

function onTimerCompleted(tag)
    if tag == 'changeGameOver' then
        setPropertyFromClass(
            'substates.GameOverSubstate',
            'characterName',
            'bfdeadflare'
        )
    end
end