local scriptEnabled = difficultyName ~= 'hard_no_mechanic'

if not scriptEnabled then
    return
end

local dropMemory = true
local group = {}

local press = false
local confirm = false
local delayTime = 0.2

local imagePath = 'funkin-week1'
local frameTween = nil

local loadingFinished = false
local videoStarted = false
local allowVideo = false
local allowCountdown = false


-- =========================================================
-- LOADING CAMERA
-- =========================================================

local f = {
    addLuaSprite,
    addLuaText,
    addInstance
}

for i, n in ipairs({
    'addLuaSprite',
    'addLuaText',
    'addInstance'
}) do

    _G[n] = function(tag, front)
        f[i](tag, front)
        table.insert(group, tag)
        loadingScreenCamera(tag)
    end

end


-- =========================================================
-- BAR TWEEN
-- =========================================================

function tweenFrame(from, to, time, ease)

    frameTween = {
        s = from,
        t = to,
        d = time,
        e = ease or 'linear',
        x = 0
    }

end


-- =========================================================
-- COUNTDOWN / CUTSCENE
-- =========================================================

function onStartCountdown()

    -- Loading belum selesai
    if not allowVideo then
        return Function_Stop
    end


    -- Video belum dijalankan
    if not videoStarted then

        videoStarted = true

        if isStoryMode then

            -- STORY MODE
            startVideo('pwcut', false)

        else

            -- FREEPLAY
            startVideo('loadc5', false)

        end

        return Function_Stop
    end


    -- Video sudah selesai.
    -- Psych Engine akan memanggil startCountdown()
    -- lagi secara otomatis.
    allowCountdown = true

    return Function_Continue
end


-- =========================================================
-- CREATE
-- =========================================================

function onCreatePost()

    loadingFinished = false
    videoStarted = false

    allowVideo = false
    allowCountdown = false

    press = false
    confirm = false

    dropMemory = true
    frameTween = nil


    -- =====================================================
    -- HIDE GAME
    -- =====================================================

    setProperty('camGame.visible', false)
    setProperty('camHUD.visible', false)
    setProperty('camOther.visible', false)

    setProperty('canPause', false)


    -- =====================================================
    -- LOADING CAMERA
    -- =====================================================

    runHaxeCode([[
        for(cam in [game.camHUD, game.camOther])
            FlxG.cameras.remove(cam, false);

        var load = new FlxCamera();
        load.bgColor = 0;

        FlxG.cameras.add(game.camHUD, false);
        FlxG.cameras.add(game.camOther, false);
        FlxG.cameras.add(load, false);

        createGlobalCallback(
            'loadingScreenCamera',
            t -> game.getLuaObject(t).camera = load
        );

        setVar('load', load);
    ]])


    -- =====================================================
    -- LOADING MUSIC
    -- =====================================================

    playSound(
        '../music/loading',
        0,
        'loading'
    )

    soundFadeOut(
        'loading',
        0.5,
        0.75
    )


    -- =====================================================
    -- IMAGE PATH
    -- =====================================================

    local currentSong = string.lower(songName)

    if currentSong == 'dadbattle' then

        imagePath = 'funkin-week1-dadbattle'

    elseif currentSong == 'untold' then

        imagePath = 'funlom-doey'

    elseif currentSong == 'demise' then

        imagePath = 'funlom-demise'

    elseif currentSong == 'powerdown' then

        imagePath = 'funlom-pro'

    end


    -- =====================================================
    -- BACKGROUND
    -- =====================================================

    makeLuaSprite(
        'loadingScreenBG',
        'loadingScreen/' .. imagePath,
        0,
        0
    )

    setGraphicSize(
        'loadingScreenBG',
        screenWidth,
        screenHeight
    )

    screenCenter(
        'loadingScreenBG'
    )

    addLuaSprite(
        'loadingScreenBG'
    )


    -- =====================================================
    -- PRESS ENTER
    -- =====================================================

    makeAnimatedLuaSprite(
        'pressEnter',
        'loadingScreen/pressEnter',
        0,
        635
    )

    addAnimationByPrefix(
        'pressEnter',
        'idle',
        'press to start образец 1000',
        24,
        false
    )

    screenCenter(
        'pressEnter',
        'x'
    )

    playAnim(
        'pressEnter',
        'idle',
        true
    )

    addLuaSprite(
        'pressEnter'
    )

    setProperty(
        'pressEnter.visible',
        false
    )


    -- =====================================================
    -- LONG BAR
    -- =====================================================

    makeLuaSprite(
        'longBar',
        'loadingScreen/longNoodle',
        50,
        670
    )

    addLuaSprite(
        'longBar'
    )


    -- =====================================================
    -- NOODLE BOX
    -- =====================================================

    makeLuaSprite(
        'boxOfNoodles',
        'loadingScreen/boxOfNoodles',
        0,
        585
    )

    addLuaSprite(
        'boxOfNoodles'
    )


    -- =====================================================
    -- BF
    -- =====================================================

    makeAnimatedLuaSprite(
        'bfSpr',
        'loadingScreen/bf',
        getProperty('boxOfNoodles.width') - 10,
        getProperty('boxOfNoodles.y')
    )

    addAnimationByPrefix(
        'bfSpr',
        'idle',
        'bf ate',
        24,
        false
    )

    addAnimationByPrefix(
        'bfSpr',
        'finished',
        'load complete',
        24,
        false
    )

    playAnim(
        'bfSpr',
        'idle'
    )

    addLuaSprite(
        'bfSpr'
    )


    -- =====================================================
    -- BLACK FADE
    -- =====================================================

    makeLuaSprite(
        'blackLoading'
    )

    makeGraphic(
        'blackLoading',
        screenWidth,
        screenHeight,
        'black'
    )

    setProperty(
        'blackLoading.alpha',
        0
    )

    addLuaSprite(
        'blackLoading',
        true
    )

end


-- =========================================================
-- UPDATE
-- =========================================================

function onUpdate(e)

    if loadingFinished then
        return
    end


    -- =====================================================
    -- MEMORY LOADING
    -- =====================================================

    if dropMemory then

        dropMemory = false

        local mem =
            getPropertyFromClass(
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

        else

            delayTime = 0.2

        end


        runTimer(
            'ItsReady',
            delayTime
        )


        tweenFrame(
            900,
            100,
            delayTime
        )

    end


    -- =====================================================
    -- ENTER
    -- =====================================================

    if press and not confirm then

        if getPropertyFromClass(
            'flixel.FlxG',
            'keys.justPressed.ENTER'
        )
        or mouseClicked('left') then

            press = false
            confirm = true


            -- Fade loading screen
            doTweenAlpha(
                'loadingFade',
                'blackLoading',
                1,
                0.5
            )


            -- Stop loading music
            soundFadeOut(
                'loading',
                0.5,
                0
            )


            -- Tunggu fade
            runTimer(
                'beginVideo',
                0.6
            )

        end

    end

end


-- =========================================================
-- UPDATE POST
-- =========================================================

function onUpdatePost(e)

    if frameTween then

        local t = frameTween

        t.x = t.x + e

        local p = math.min(
            t.x / t.d,
            1
        )


        setProperty(
            'longBar._frame.frame.width',
            t.s + (t.t - t.s) * p
        )


        if p >= 1 then

            setProperty(
                'longBar._frame.frame.width',
                t.t
            )

            frameTween = nil

        end

    end

end


-- =========================================================
-- TIMER
-- =========================================================

function onTimerCompleted(tag)


    -- =====================================================
    -- LOADING SELESAI
    -- =====================================================

    if tag == 'ItsReady' then

        press = true


        setProperty(
            'pressEnter.visible',
            true
        )


        playAnim(
            'pressEnter',
            'idle',
            true
        )


        playAnim(
            'bfSpr',
            'finished',
            true
        )


        setProperty(
            'bfSpr.x',
            135
        )


        setProperty(
            'bfSpr.y',
            getProperty('boxOfNoodles.y') - 20
        )

        return
    end


    -- =====================================================
    -- ENTER DITEKAN
    -- =====================================================

    if tag == 'beginVideo' then

        loadingFinished = true


        -- Hilangkan seluruh object loading
        for _, obj in ipairs(group) do

            if getProperty(obj .. '.visible') ~= nil then

                setProperty(
                    obj .. '.visible',
                    false
                )

            end

        end


        setProperty(
            'loadingScreenBG.visible',
            false
        )

        setProperty(
            'blackLoading.visible',
            false
        )


        -- Tampilkan game camera
        setProperty(
            'camGame.visible',
            true
        )

        setProperty(
            'camHUD.visible',
            true
        )

        setProperty(
            'camOther.visible',
            true
        )


        -- =================================================
        -- IZINKAN START COUNTDOWN
        -- =================================================

        allowVideo = true


        -- Reset agar startCountdown()
        -- memanggil onStartCountdown()
        runHaxeCode([[
            game.startedCountdown = false;
        ]])


        -- Mulai alur cutscene
        startCountdown()

        return
    end

end