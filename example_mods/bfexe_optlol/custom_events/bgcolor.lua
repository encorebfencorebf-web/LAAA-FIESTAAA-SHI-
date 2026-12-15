-- Event: bgcolor
-- Psych Engine 1.0.4
-- Enlarged Background Overlay

local targets = {
    'dad',
    'gf',
    'bf'
}

local bgSprites = {}
local bgColors = {}

local bgWidth = screenWidth * 2
local bgHeight = screenHeight * 2

local bgPosX = -screenWidth / 26
local bgPosY = -screenHeight / 9

-- Background size multiplier (6 = fills the whole screen). Change this number to resize.
local bgScale = 6

function onCreate()
    for _, tag in ipairs(targets) do
        createBG(tag)
    end
end

-- =========================================
-- CREATE BACKGROUND
-- =========================================

function createBG(tag)
    local sprite = 'bg_' .. tag

    makeLuaSprite(sprite, '', bgPosX, bgPosY)

    makeGraphic(
        sprite,
        bgWidth,
        bgHeight,
        'FFFFFF'
    )

    setBGScale(sprite)

    setObjectCamera(sprite, 'game')
    setProperty(sprite .. '.alpha', 0)

    addLuaSprite(sprite, false)

    bgSprites[tag] = true
    bgColors[tag] = 'FFFFFF'
end

-- =========================================
-- SCALE
-- =========================================

function setBGScale(sprite)
    setProperty(sprite .. '.scale.x', bgScale)
    setProperty(sprite .. '.scale.y', bgScale)
end

-- =========================================
-- EVENT
-- =========================================

function onEvent(name, value1, value2)
    if name ~= 'bgcolor' then
        return
    end

    local data = {}

    for str in string.gmatch(value1, '([^,]+)') do
        data[#data + 1] = str
    end

    local target = data[1]
    local color = data[2]
    local mode = data[3]

    if not target or not color or not mode then
        return
    end

    local sprite = 'bg_' .. target

    if not bgSprites[target] then
        return
    end

    local duration = tonumber(value2) or 0

    -- =====================================
    -- UPDATE COLOR
    -- =====================================

    if bgColors[target] ~= color then
        makeGraphic(
            sprite,
            bgWidth,
            bgHeight,
            color
        )

        -- makeGraphic can reset the size, so apply the scale again
        setBGScale(sprite)

        bgColors[target] = color
    end

    -- =====================================
    -- SHOW
    -- =====================================

    if mode == 'show' then
        cancelTween(sprite .. 'hide')
        setProperty(sprite .. '.alpha', 1)

    -- =====================================
    -- HIDE
    -- =====================================

    elseif mode == 'hide' then
        doTweenAlpha(
            sprite .. 'hide',
            sprite,
            0,
            duration,
            'linear'
        )
    end
end