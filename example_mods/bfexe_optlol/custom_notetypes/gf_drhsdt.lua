function goodNoteHit(id, direction, noteType, isSustainNote)
    if noteType == 'gf_drhsdt' then
        -- GF bernyanyi
        objectPlayAnimation('gf', 'sing' .. getDirection(direction), true)
        setProperty('gf.specialAnim', true)

        -- BF tetap idle
        characterPlayAnim('boyfriend', 'idle', true)
        setProperty('boyfriend.specialAnim', true)
    end
end

function getDirection(direction)
    if direction == 0 then
        return 'LEFT'
    elseif direction == 1 then
        return 'DOWN'
    elseif direction == 2 then
        return 'UP'
    elseif direction == 3 then
        return 'RIGHT'
    end
end