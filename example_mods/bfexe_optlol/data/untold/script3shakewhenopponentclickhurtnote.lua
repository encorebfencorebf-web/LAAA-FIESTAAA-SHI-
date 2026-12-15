function opponentNoteHit(id, direction, noteType, isSustainNote)
    if noteType == 'Hurt Note' then
        local stepDuration = stepCrochet / 1000

        cameraShake('game', 0.1, stepDuration)
        cameraShake('hud', 0.0015, stepDuration)
    end
end