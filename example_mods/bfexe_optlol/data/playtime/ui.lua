local lastHealth = 1
local pendingMisses = 0
local MISS_DAMAGE = 0.04

local hudReady = false
local lastDisplayedHealth = nil
local lastIconScaleX = nil
local lastIconScaleY = nil

function onCreate()
    -- Tidak perlu preload terpisah.
    -- Sprite akan dimuat saat HUD dibuat.
end

function onCreatePost()
    runTimer('inicializarHUD', 1)
end

function onTimerCompleted(tag)
    if tag ~= 'inicializarHUD' then
        return
    end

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

    -- Timer
    setProperty('timeTxt.visible', true)
    setProperty(
        'timeTxt.x',
        (screenWidth / 2) - (getProperty('timeTxt.width') / 2) + 18
    )
    setProperty('timeTxt.y', yTimer)

    makeLuaSprite(
        'timerIcon',
        'ui/timer',
        (screenWidth / 2) - 65,
        yTimerIcon
    )
    setObjectCamera('timerIcon', 'hud')
    scaleObject('timerIcon', 0.8, 0.8)
    addLuaSprite('timerIcon', true)

    -- Red border
    makeLuaSprite('bordeRojo', 'vida', 0, 0)
    setObjectCamera('bordeRojo', 'hud')
    setGraphicSize('bordeRojo', screenWidth, screenHeight)
    setProperty('bordeRojo.alpha', 0)
    addLuaSprite('bordeRojo', true)

    -- Health background
    makeLuaSprite('vidaFondo', 'ui/vida_fondo', 42, yVidaFondo)
    setObjectCamera('vidaFondo', 'hud')
    addLuaSprite('vidaFondo', true)

    -- BF frame
    makeLuaSprite('marcoBF', 'ui/marco_bf', 42, yMarco)
    setObjectCamera('marcoBF', 'hud')
    addLuaSprite('marcoBF', true)

    -- Empty health
    makeLuaSprite('hpEmpty', 'ui/coras_bg', 335, yCoras)
    setObjectCamera('hpEmpty', 'hud')
    addLuaSprite('hpEmpty', true)

    -- Filled health
    makeLuaSprite('hpFill', 'ui/coras', 335, yCoras)
    setObjectCamera('hpFill', 'hud')
    addLuaSprite('hpFill', true)

    -- Custom icon
    makeLuaSprite('iconP1Alt', 'ui/icon_bf', 42, yMarco)
    setObjectCamera('iconP1Alt', 'hud')
    addLuaSprite('iconP1Alt', true)

    setProperty('iconP1Alt.scale.x', 0.8)
    setProperty('iconP1Alt.scale.y', 0.8)

    setObjectOrder('vidaFondo', 1)
    setObjectOrder('hpEmpty', 2)
    setObjectOrder('hpFill', 3)
    setObjectOrder('marcoBF', 4)
    setObjectOrder('iconP1Alt', 5)

    hudReady = true
    lastDisplayedHealth = nil
end

-- Update HUD hanya ketika health berubah
local function updateHealthHUD(vida)
    local fill = math.max(0, math.min(vida, 1))

    -- Red border
    local alpha = 0

    if vida < 0.6 then
        alpha = (0.6 - vida) / 0.6
    end

    setProperty('bordeRojo.alpha', alpha)

    -- Health clipping
    runHaxeCode([[
        var bar = game.getLuaObject("hpFill");
        if (bar != null) {
            var w = bar.width;
            var h = bar.height;
            bar.clipRect = new flixel.math.FlxRect(
                0, 0, w * ]] .. fill .. [[, h
            );
        }
    ]])

    lastDisplayedHealth = vida
end

function onUpdatePost()
    if not hudReady then
        return
    end

    local vida = getProperty('health')

    -- Update hanya saat health berubah
    if vida ~= lastDisplayedHealth then
        updateHealthHUD(vida)
    end

    -- Sync icon hanya jika scale berubah
    local sx = getProperty('iconP1.scale.x')
    local sy = getProperty('iconP1.scale.y')

    if sx ~= lastIconScaleX then
        setProperty('iconP1Alt.scale.x', sx)
        lastIconScaleX = sx
    end

    if sy ~= lastIconScaleY then
        setProperty('iconP1Alt.scale.y', sy)
        lastIconScaleY = sy
    end
end

function onUpdate(elapsed)
    local vida = getProperty('health')

    -- Batasi health maksimal 1
    if vida > 1 then
        vida = 1
        setProperty('health', 1)
    end

    -- Proses semua miss yang tertunda
    if pendingMisses > 0 then
        vida = math.max(
            0,
            lastHealth - (MISS_DAMAGE * pendingMisses)
        )

        pendingMisses = 0

        setProperty('health', vida)
        lastHealth = vida
        return
    end

    -- Cegah damage bawaan engine
    if vida < lastHealth then
        setProperty('health', lastHealth)
    else
        lastHealth = vida
    end
end

function goodNoteHit(id, direction, noteType, isSustainNote)
    local vida = math.min(1, getProperty('health') + 0.005)

    setProperty('health', vida)
    lastHealth = vida
end

function noteMiss(id, direction, noteType, isSustainNote)
    pendingMisses = pendingMisses + 1
end