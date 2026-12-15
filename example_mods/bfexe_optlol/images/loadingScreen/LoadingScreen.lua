
local drop, stop = true, true
local dropMemory = true
local group = {}

local press = false
local confirm = false
local delayTime = 0.2
local imagePath = 'funkin-week1'
local frameTween = nil
local lastBfX = nil

local function tweenFrame(from, to, time, ease)
    frameTween = {
        s = from,
        t = to,
        d = time,
        e = ease or 'linear',
        x = 0
    }
end

-- Preserve original functions
local originalFunctions = {
    addLuaSprite = addLuaSprite,
    addLuaText = addLuaText,
    addInstance = addInstance
}

for name, original in pairs(originalFunctions) do
    _G[name] = function(tag, front)
        original(tag, front)
        group[#group + 1] = tag
        loadingScreenCamera(tag)
    end
end

function onStartCountdown()
    if stop and not seenCutscene then
        stop = false
        return Function_Stop
    end

    return Function_Continue
end

function onCreatePost()
    if seenCutscene then return end

    for _, name in ipairs({'Game', 'HUD', 'Other'}) do
        setProperty('cam' .. name .. '.visible', false)
    end

    setProperty('canPause', false)

    runHaxeCode([[
        for(cam in [game.camHUD, game.camOther])
            FlxG.cameras.remove(cam, false);

        var load = new FlxCamera();
        load.bgColor = 0;

        FlxG.cameras.add(game.camHUD, false);
        FlxG.cameras.add(game.camOther, false);
        FlxG.cameras.add(load, false);

        createGlobalCallback('loadingScreenCamera',
            t -> game.getLuaObject(t).camera = load
        );

        setVar('load', load);
    ]])

    playSound(
        songName == 'dadbattle'
        and '../music/loadingThemeLol-dadbattle'
        or '../music/loadingThemeLol',
        0,
        'loading'
    )

    soundFadeOut('loading', 0.5, 0.75)

    if songName == 'dadbattle' then
        imagePath = 'funkin-week1-dadbattle'
    elseif songName == 'cocoa' or songName == 'eggnog' then
        imagePath = 'funkin'
    elseif songName == 'winter-horrorland' then
        imagePath = 'funkin-wh'
    elseif songName == 'phone-call' then
        imagePath = 'funkin-komi'
    end

    makeLuaSprite(
        'loadingScreenBG',
        'loadingScreen/' .. imagePath,
        0, 0
    )
    setGraphicSize('loadingScreenBG', screenWidth, screenHeight)
    screenCenter('loadingScreenBG')
    addLuaSprite('loadingScreenBG')

    makeAnimatedLuaSprite(
        'pressEnter',
        'loadingScreen/pressEnter',
        0, 635
    )
    addAnimationByPrefix(
        'pressEnter',
        'idle',
        'press to start образец 1000',
        24,
        false
    )
    screenCenter('pressEnter', 'x')
    playAnim('pressEnter', 'idle', true)
    addLuaSprite('pressEnter')
    setProperty('pressEnter.visible', false)

    makeLuaSprite('longBar', 'loadingScreen/longNoodle', 50, 670)
    addLuaSprite('longBar')

    makeLuaSprite('boxOfNoodles', 'loadingScreen/boxOfNoodles', 0, 585)
    addLuaSprite('boxOfNoodles')

    makeAnimatedLuaSprite(
        'bfSpr',
        'loadingScreen/bf',
        getProperty('boxOfNoodles.width') - 10,
        getProperty('boxOfNoodles.y')
    )

    addAnimationByPrefix('bfSpr', 'idle', 'bf ate', 24, false)
    addAnimationByPrefix('bfSpr', 'finished', 'load complete', 24, false)
    playAnim('bfSpr', 'idle')
    addLuaSprite('bfSpr')

    makeLuaSprite('blackLoading')
    makeGraphic('blackLoading', screenWidth, screenHeight, 'black')
    setProperty('blackLoading.alpha', 0)
    addLuaSprite('blackLoading', true)
end

function onUpdate(e)
    if seenCutscene then return end

    if dropMemory then
        dropMemory = false

        local mem = getPropertyFromClass(
            'openfl.system.System',
            'totalMemory'
        ) / 1024 / 1024

        if mem > 800 then
            delayTime = 2
        elseif mem > 600 then
            delayTime = 1.5
        elseif mem > 400 then
            delayTime = 1
        elseif mem > 200 then
            delayTime = 0.5
        end

        if mem > 200 then
            runTimer('ItsReady', delayTime)
        end

        tweenFrame(900, 100, delayTime)
    end

    if press then
        if getPropertyFromClass(
            'flixel.FlxG',
            'keys.justPressed.ENTER'
        ) or mouseClicked('left') then

            press = false
            confirm = true

            runHaxeCode([[
                var load = getVar('load');
                load.zoom = 1.05;

                FlxTween.tween(
                    load,
                    {zoom: 1},
                    0.5,
                    {ease: FlxEase.quadOut}
                );
            ]])

            doTweenAlpha('bla', 'blackLoading', 1, 1.5)
            soundFadeOut('loading', 1.5, 0)
        end
    elseif not confirm then
        local barWidth = getProperty('longBar._frame.frame.width')

        if lastBfX ~= barWidth then
            setProperty('bfSpr.x', barWidth)
            lastBfX = barWidth
        end

        if getProperty('bfSpr.animation.curAnim.finished') then
            playAnim('bfSpr', 'idle')
        end
    end
end

function onUpdatePost(e)
    local t = frameTween
    if not t then return end

    t.x = t.x + e

    local p = math.min(t.x / t.d, 1)
    local width = t.s + (t.t - t.s) * p

    setProperty('longBar._frame.frame.width', width)

    if p >= 1 then
        setProperty('longBar._frame.frame.width', t.t)
        frameTween = nil
    end
end

function destroyLoadingScreen()
    for _, tag in ipairs(group) do
        setProperty(tag .. '.visible', false)
    end

    close()

    for _, name in ipairs({'HUD', 'Other'}) do
        setProperty('cam' .. name .. '.visible', true)
    end

    setProperty('camGame.visible', true)
    setProperty('canPause', true)
end

function onTimerCompleted(tag)
    if tag == 'ItsReady' then
        press = true

        setProperty('pressEnter.visible', true)
        playAnim('pressEnter', 'idle', true)
        playAnim('bfSpr', 'finished', true)

        setProperty('bfSpr.x', 135)
        setProperty(
            'bfSpr.y',
            getProperty('boxOfNoodles.y') - 20
        )

        lastBfX = 135
    end

    if tag == 'startGame' then
        startCountdown()
        destroyLoadingScreen()
        cameraFlash('other', '000000', 0.5)
    end
end

function onTweenCompleted(tag)
    if tag == 'bla' then
        runTimer('startGame', 0.001)
    end
end
