
local lastHealth = 1
local pendingMisses = 0
local MISS_DAMAGE = 0.04
-- Cache optimasi HUD
local hudReady = false
local lastDisplayedHealth = nil
local lastBorderAlpha = nil
local lastIconScaleX = nil
local lastIconScaleY = nil
local lastClipHealth = nil

function onCreate()
    -- Call dari script lain
    _G.Call = nil

    precacheImage('ui/coras')
    precacheImage('ui/coras_bg')
    precacheImage('ui/icon_bf')
end

function onCreatePost()
    runTimer('inicializarHUD', 1)
end

local function updateHealthHUD(vida)
    -- Border merah
    local alpha = 0

    if vida < 0.6 then
        alpha = (0.6 - vida) / 0.6
    end

    if alpha ~= lastBorderAlpha then
        setProperty('bordeRojo.alpha', alpha)
        lastBorderAlpha = alpha
    end

    -- Health bar
    local health = math.min(vida / 2, 0.5)

    if health ~= lastClipHealth then
        runHaxeCode([[
            import flixel.math.FlxRect;

            var bar = game.getLuaObject("hpFill");

            if (bar != null) {
                var w = bar.width;
                var h = bar.height;

                bar.clipRect = new FlxRect(
                    0,
                    0,
                    w * ]] .. health * 2 .. [[,
                    h
                );
            }
        ]])

        lastClipHealth = health
    end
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

        local yVidaFondo = downscroll and 20 or 575
        local yMarco = downscroll and 5 or 560
        local yCoras = downscroll and 70 or 625
        local yTimer = downscroll and (screenHeight - 50) or 22
        local yTimerIcon = downscroll and (screenHeight - 60) or 10

        -- TimeBar
        setProperty('timeTxt.visible', true)
        setProperty(
            'timeTxt.x',
            (screenWidth / 2) -
            (getProperty('timeTxt.width') / 2) + 18
        )
        setProperty('timeTxt.y', yTimer)

        makeLuaSprite(
            'timerIcon',
            'ui/timer',
            (screenWidth / 2) - 65,
            yTimerIcon
        )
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

        -- Health UI
        makeLuaSprite('vidaFondo', 'ui/vida_fondo', 42, yVidaFondo)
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

        makeLuaSprite('iconP1Alt', 'ui/icon_bf', 42, yMarco)
        setObjectCamera('iconP1Alt', 'camHUD')
        addLuaSprite('iconP1Alt', true)

        setProperty('iconP1.scale.x', 0.8)
        setProperty('iconP1.scale.y', 0.8)

        -- Urutan UI
        setObjectOrder('vidaFondo', 1)
        setObjectOrder('hpEmpty', 2)
        setObjectOrder('hpFill', 3)
        setObjectOrder('marcoBF', 4)
        setObjectOrder('iconP1Alt', 5)

        -- HUD siap digunakan
        hudReady = true
    end
end

function onUpdatePost()
    if not hudReady then
        return
    end

    local vida = getProperty('health')

    -- Update hanya ketika health berubah
    if vida ~= lastDisplayedHealth then
        updateHealthHUD(vida)
        lastDisplayedHealth = vida
    end

    -- Sinkronisasi scale icon
    local scaleX = getProperty('iconP1.scale.x')
    local scaleY = getProperty('iconP1.scale.y')

    if scaleX ~= lastIconScaleX then
        setProperty('iconP1Alt.scale.x', scaleX)
        lastIconScaleX = scaleX
    end

    if scaleY ~= lastIconScaleY then
        setProperty('iconP1Alt.scale.y', scaleY)
        lastIconScaleY = scaleY
    end
end

function onUpdate(elapsed)
    -- External kill call
    if _G.Call == 'kill' then
        _G.Call = nil

        lastHealth = 0
        pendingMisses = 0
        setProperty('health', 0)
        return
    end

    local currentHealth = getProperty('health')

    -- Health maximum
    if currentHealth > 1 then
        currentHealth = 1
        setProperty('health', 1)
    end

    -- Stop processing after death
    if currentHealth <= 0 then
        lastHealth = 0
        pendingMisses = 0
        return
    end

    -- Apply custom miss damage
    if pendingMisses > 0 then
        currentHealth = math.max(
            0,
            lastHealth - (MISS_DAMAGE * pendingMisses)
        )

        pendingMisses = 0
        setProperty('health', currentHealth)
        lastHealth = currentHealth
        return
    end

    -- Block default health loss
    if currentHealth < lastHealth then
        setProperty('health', lastHealth)
    else
        lastHealth = currentHealth
    end
end
function goodNoteHit(id, direction, noteType, isSustainNote)
    -- FALLROCK
    if noteType == 'Fallrock' then
        justMissed = true

        setProperty(
            'health',
            getProperty('health') - 0.1
        )

        lastHealth = lastHealth - 0.1
        return
    end

    -- NOTE BIASA
    setProperty(
        'health',
        getProperty('health') + 0.005
    )
end

function noteMiss(id, direction, noteType, isSustainNote)
    pendingMisses = pendingMisses + 1
end