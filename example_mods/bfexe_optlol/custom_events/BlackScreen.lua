-- BlackScreen
-- Psych Engine 1.0.4

function onCreate()

    makeLuaSprite('black', nil, 0, 0)

    makeGraphic(
        'black',
        screenWidth,
        screenHeight,
        '000000'
    )

    setObjectCamera('black', 'camGame')

    setScrollFactor('black', 0, 0)

    -- Mempertahankan scale asli
    setProperty('black.scale.x', 5)
    setProperty('black.scale.y', 5)

    setProperty('black.alpha', 0)

    addLuaSprite('black', true)

end

function onEvent(name, value1, value2)

    if name ~= 'BlackScreen' then
        return
    end

    if value1 == 'show' then

        setProperty('black.alpha', 1)

    elseif value1 == 'hide' then

        setProperty('black.alpha', 0)

    end

end