function onEvent(name, value1, value2)
    if name ~= 'control note' then
        return
    end

    value1 = string.lower(value1 or '')

    local alpha

    if value2 == '0' then
        alpha = 0
    elseif value2 == '1' then
        alpha = 1
    else
        return
    end

    if value1 == 'dad' then
        for i = 0, 3 do
            noteTweenAlpha('dadNote'..i, i, alpha, 0.01, 'linear')
        end

    elseif value1 == 'bf' then
        for i = 4, 7 do
            noteTweenAlpha('bfNote'..i, i, alpha, 0.01, 'linear')
        end
    end
end