function onEvent(name, value1, value2)
    if name == 'moveChar' then
        -- format:
        -- value1 = karakter (bf / gf / dad)
        -- value2 = x,y,duration

        local char = value1
        local data = stringSplit(value2, ',')

        local x = tonumber(data[1])
        local y = tonumber(data[2])
        local duration = tonumber(data[3])

        local target = ''

        if char == 'bf' then
            target = 'boyfriend'
        elseif char == 'dad' then
            target = 'dad'
        elseif char == 'gf' then
            target = 'gf'
        end

        doTweenX(char..'_moveX', target, x, duration, 'sineOut')
        doTweenY(char..'_moveY', target, y, duration, 'backOut')
    end
end