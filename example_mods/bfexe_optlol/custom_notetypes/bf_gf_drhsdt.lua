function goodNoteHit(id, direction, noteType, isSustainNote)
    if noteType == 'bf_gf_drhsdt' then
        objectPlayAnimation('boyfriend', 'sing' .. getDirection(direction), true)
        setProperty('boyfriend.specialAnim', true)

        objectPlayAnimation('gf', 'sing' .. getDirection(direction), true)
        setProperty('gf.specialAnim', true)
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