local lastHealth = 1
local missedCount = 0

local MISS_DAMAGE = 0.04

local lastBorderAlpha = nil
local lastClipHealth = nil
local lastIconScaleX = nil
local lastIconScaleY = nil

function onCreate()
    precacheImage('ui/coras')
    precacheImage('ui/coras_bg')
    precacheImage('ui/icon_bf')
end

function onCreatePost()
    runTimer('inicializarHUD', 1)
end

function onTimerCompleted(tag)
    if tag == 'inicializarHUD' then
        setProperty('healthBar.visible', false)
        setProperty('healthBarBG.visible', true)
        setProperty('iconP1.visible', false)
        setProperty('iconP2.visible', false)
        setProperty('timeBar.visible', false)
        setProperty('timeBarBG.visible', false)
        setProperty('scoreTxt.visible', false)

        -- حساب مواضع Y على حساب Downscroll
        local yVidaFondo = downscroll and 20 or 575
        local yMarco = downscroll and 5 or 560
        local yCoras = downscroll and 70 or 625
        local yTimer = downscroll and (screenHeight - 50) or 22
        local yTimerIcon = downscroll and (screenHeight - 60) or 10

        -- TimeBar
        setProperty('timeTxt.visible', true)
        setProperty('timeTxt.x', (screenWidth / 2) - (getProperty('timeTxt.width') / 2) + 18)
        setProperty('timeTxt.y', yTimer)

        makeLuaSprite('timerIcon', 'ui/timer', (screenWidth / 2) - 65, yTimerIcon)
        setObjectCamera('timerIcon', 'hud')
        addLuaSprite('timerIcon', true)
        setProperty('timerIcon.scale.x', 0.8)
        setProperty('timerIcon.scale.y', 0.8)

        -- Border merah
        makeLuaSprite('bordeRojo', 'vida', 0, 0)
        setObjectCamera('bordeRojo', 'hud')
        setProperty('bordeRojo.alpha', 0)
        addLuaSprite('bordeRojo', true)
        setGraphicSize('bordeRojo', screenWidth, screenHeight)

        -- HealthBar
        makeLuaSprite('vidaFondo', 'ui/vidadhb', 42, yVidaFondo)
        setObjectCamera('vidaFondo', 'hud')
        addLuaSprite('vidaFondo', true)

        makeLuaSprite('marcoBF', 'ui/marco_bf', 42, yMarco)
        setObjectCamera('marcoBF', 'hud')
        addLuaSprite('marcoBF', true)

        makeLuaSprite('hpEmpty', 'ui/coras_bg', 335, yCoras)
        setObjectCamera('hpEmpty', 'hud')
        addLuaSprite('hpEmpty')

        makeLuaSprite('hpFill', 'ui/coras', 335, yCoras)
        setObjectCamera('hpFill', 'hud')
        addLuaSprite('hpFill')

        makeLuaSprite('iconP1Alt', 'ui/dhb', 42, yMarco)
        setObjectCamera('iconP1Alt', 'camHUD')
        addLuaSprite('iconP1Alt', true)

        setProperty('iconP1.scale.x', 0.8)
        setProperty('iconP1.scale.y', 0.8)

        setObjectOrder('vidaFondo', 1)
        setObjectOrder('hpEmpty', 2)
        setObjectOrder('hpFill', 3)
        setObjectOrder('marcoBF', 4)
        setObjectOrder('iconP1Alt', 5)
    end
end

function onUpdatePost()
    local currentHealth = getProperty('health')

    -- Update border hanya jika alpha berubah
    local alpha = 0

    if currentHealth < 0.6 then
        alpha = (0.6 - currentHealth) / 0.6
    end

    if lastBorderAlpha ~= alpha then
        setProperty('bordeRojo.alpha', alpha)
        lastBorderAlpha = alpha
    end

    -- Update clipping hanya jika health berubah
    local health = math.min(currentHealth / 2, 0.5)

    if lastClipHealth ~= health then
        runHaxeCode([[
            import flixel.math.FlxRect;

            var bar = game.getLuaObject("hpFill");

            if (bar != null) {
                var w = bar.width;
                var h = bar.height;

                bar.clipRect = new FlxRect(
                    0, 0, w * ]] .. health * 2 .. [[, h
                );
            }
        ]])

        lastClipHealth = health
    end

    -- Sinkronisasi ikon hanya jika scale berubah
    local scaleX = getProperty('iconP1.scale.x')
    local scaleY = getProperty('iconP1.scale.y')

    if lastIconScaleX ~= scaleX then
        setProperty('iconP1Alt.scale.x', scaleX)
        lastIconScaleX = scaleX
    end

    if lastIconScaleY ~= scaleY then
        setProperty('iconP1Alt.scale.y', scaleY)
        lastIconScaleY = scaleY
    end
end

function onUpdate(elapsed)
    local currentHealth = getProperty('health')

    -- Batas maksimal health
    if currentHealth > 1.0 then
        currentHealth = 1.0
        setProperty('health', 1.0)
    end

    -- Damage miss: 0.001 per miss
    if missedCount > 0 then
        currentHealth = math.max(
            0,
            lastHealth - (MISS_DAMAGE * missedCount)
        )

        missedCount = 0
        lastHealth = currentHealth
        setProperty('health', currentHealth)
        return
    end

    -- Cegah damage bawaan engine
    if currentHealth < lastHealth then
        setProperty('health', lastHealth)
    else
        lastHealth = currentHealth
    end
end

function goodNoteHit(id, direction, noteType, isSustainNote)
    local currentHealth = getProperty('health')
    local newHealth = math.min(1.0, currentHealth + 0.005)

    setProperty('health', newHealth)
    lastHealth = newHealth
end

function noteMiss(id, direction, noteType, isSustainNote)
    missedCount = missedCount + 1
end