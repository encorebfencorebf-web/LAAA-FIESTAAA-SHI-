
-- ==========================================
-- INK DAMAGE OPTIMIZED
-- Android / Low-end Friendly
-- 30% Asset Resize Compensation
-- ==========================================

local SplashDamage = 0
local InkAlpha = 0.25

-- ASSET RESIZE
local resizeFactor = 100 / 30
local inkScale = 0.7 * resizeFactor

-- ==========================================
-- CREATE
-- ==========================================

function onCreate()
    for splashs = 1, 4 do
        precacheImage('Damage0' .. splashs)
    end
end

-- ==========================================
-- ADD INK
-- ==========================================

function addInk()
    SplashDamage = SplashDamage + 1

    -- Ink memberikan damage 0.1
    _G.Call = 'damage'

    if SplashDamage >= 5 then
        _G.Call = 'kill'
        return
    end

    playSound('inked')

    cancelTween('inkSplashDisappears')
    cancelTimer('InkScreenDestroy')

    if luaSpriteExists('inkScreen') then
        removeLuaSprite('inkScreen', true)
    end

    -- CREATE INK SCREEN
    makeLuaSprite(
        'inkScreen',
        'Damage0' .. SplashDamage,
        0,
        0
    )

    -- Compensation for 30% resized assets
    scaleObject('inkScreen', inkScale, inkScale)

    setObjectCamera('inkScreen', 'hud')

    -- Transparency
    setProperty('inkScreen.alpha', InkAlpha)

    addLuaSprite('inkScreen', true)

    -- TOP RIGHT POSITION
    local screenWidth = getPropertyFromClass(
        'flixel.FlxG',
        'width'
    )

    local inkWidth = getProperty('inkScreen.width')

    setProperty('inkScreen.x', screenWidth - inkWidth)
    setProperty('inkScreen.y', 0)

    runTimer('InkScreenDestroy', 3)
end

-- ==========================================
-- TWEEN
-- ==========================================

function onTweenCompleted(tag)
    if tag == 'inkSplashDisappears' then
        removeLuaSprite('inkScreen', true)
        SplashDamage = 0
    end
end

-- ==========================================
-- TIMER
-- ==========================================

function onTimerCompleted(tag)
    if tag == 'InkScreenDestroy' then
        doTweenAlpha(
            'inkSplashDisappears',
            'inkScreen',
            0,
            2,
            'sineIn'
        )
    end
end
