-- ==========================================
-- SPACE DODGE - PAPER CHARACTER
-- Psych Engine 1.0.4
-- TOUCHSCREEN + ORIGINAL DEATH SEQUENCE
-- DAD CAMERA FOLLOW + OFFSET
-- SEPARATE DODGE DAMAGE SYSTEM (FIXED)
-- ==========================================

-- ==========================================
-- DAMAGE CONFIG
-- ==========================================

local MISS_DAMAGE = 0.4

local DEATH_HEALTH = 0.01
local KILL_ANIM_ON_ANY_DEATH = true

local RESTORE_BF = true
local KILL_WAIT = 0.9163

-- Health range in Psych Engine is 0 - 2.
-- A failed dodge can NEVER push health below this value,
-- and it NEVER heals the player (it only removes health).
-- Keep this higher than DEATH_HEALTH.
local DODGE_MIN_HEALTH = 0.05

-- true  = failed dodge sets health straight to DODGE_MIN_HEALTH (0.05)
-- false = failed dodge removes MISS_DAMAGE health (never below the floor)
local DODGE_FAIL_SETS_HEALTH = true

-- Set to true to print health before/after a failed dodge.
local DEBUG_DODGE = false

-- ==========================================
-- VARIABLES
-- ==========================================

local canDodge = false
local dodged = false
local dodgeSound = ''

local dying = false
local allowGameOver = false
local gameOverStarted = false

local deathClock = 0
local killTriggered = false
local retryDone = false
local forceDone = false

local paperVisible = false
local successPlaying = false

local lastEventPos = -99999
local EVENT_DUPLICATE_WINDOW = 50

-- Unique tags: onTimerCompleted is broadcast to every script,
-- so generic tags can collide with another script.
local TIMER = 'paperDodgeFailTimer'
local SUCCESS_HIDE_TIMER = 'paperDodgeSuccessHide'

local SUCCESS_MAX_TIME = 4

local touchCallbackReady = false
local touchWasDown = false

local watchBf = nil

-- Failed dodge handling
local pendingFail = false
local FAIL_GUARD_TIME = 1.5
local failGuardClock = 0
local failGuardTick = 0

-- ==========================================
-- CAMERA OFFSET
-- ==========================================

local CAMERA_X = -270
local CAMERA_Y = -400

local cameraTargetX = 0
local cameraTargetY = 0

-- ==========================================
-- SAFE HELPER
-- ==========================================

local function safe(name, fn)
    local ok, result = pcall(fn)

    if not ok then
        debugPrint('[Space Dodge] ' .. name .. ': ' .. tostring(result))
    end

    return ok, result
end

local function isPractice()
    local ok, value = pcall(function()
        return getProperty('practiceMode')
    end)

    return ok and value == true
end

-- ==========================================
-- CREATE PAPER
-- ==========================================

function onCreate()
    canDodge = false
    dodged = false

    dying = false
    allowGameOver = false
    gameOverStarted = false

    deathClock = 0
    killTriggered = false
    retryDone = false
    forceDone = false

    paperVisible = false
    successPlaying = false

    lastEventPos = -99999
    watchBf = nil

    pendingFail = false
    failGuardClock = 0
    failGuardTick = 0

    safe('create paper', function()
        runHaxeCode([[
            var paper = game.variables.get("paperDodge");

            if (paper == null) {
                paper = new Character(0, 0, 'paper');

                paper.scrollFactor.set(0, 0);
                paper.cameras = [game.camOther];
                paper.visible = false;

                game.variables.set("paperDodge", paper);
                game.add(paper);
            }
        ]])
    end)
end

-- ==========================================
-- TOUCHSCREEN CALLBACK
-- ==========================================

function onCreatePost()
    local ok = pcall(function()
        runHaxeCode([[
            createCallback('spaceDodgeTouchDown', function() {
                for (touch in FlxG.touches.list) {
                    if (touch.pressed)
                        return true;
                }

                return FlxG.mouse.pressed;
            });
        ]])
    end)

    touchCallbackReady = ok
end

local function touchJustPressed()
    if not touchCallbackReady then
        return false
    end

    local ok, down = pcall(function()
        return spaceDodgeTouchDown()
    end)

    if not ok then
        touchWasDown = false
        return false
    end

    local pressed = (down == true)
    local justPressed = pressed and not touchWasDown

    touchWasDown = pressed

    return justPressed
end

-- ==========================================
-- HIDE PAPER
-- ==========================================

local function hidePaper()
    successPlaying = false

    safe('hide paper', function()
        runHaxeCode([[
            var paper = game.variables.get("paperDodge");

            if (paper != null) {
                FlxTween.cancelTweensOf(paper);
                paper.visible = false;
            }
        ]])
    end)

    paperVisible = false
end

-- ==========================================
-- SHOW PAPER
-- ==========================================

local function showPaper()
    safe('show paper', function()
        runHaxeCode([[
            var paper = game.variables.get("paperDodge");

            if (paper != null) {
                FlxTween.cancelTweensOf(paper);

                paper.visible = true;
                paper.playAnim('idle', true);
                paper.updateHitbox();

                var targetX = (FlxG.width - paper.width) / 2;
                var targetY = (FlxG.height - paper.height) / 2;

                paper.x = -paper.width;
                paper.y = targetY;

                FlxTween.tween(paper, {
                    x: targetX
                }, 0.8, {
                    ease: FlxEase.quadOut
                });
            }
        ]])
    end)

    paperVisible = true
end

-- ==========================================
-- SUCCESS DODGE
-- ==========================================

local function successfulDodge(source)
    if not canDodge or dodged or dying then
        return
    end

    canDodge = false
    dodged = true
    successPlaying = true

    cancelTimer(TIMER)
    cancelTimer(SUCCESS_HIDE_TIMER)

    local song = string.lower(songName or '')
    local anim = 'idle'

    if song == 'demise' then
        anim = 'paperhugy'
    elseif song == 'powerdown' then
        anim = 'paperpower'
    elseif song == 'untold' then
        anim = 'paperuntold'
    end

    safe('success animation', function()
        runHaxeCode([[
            var paper = game.variables.get("paperDodge");

            if (paper != null) {
                FlxTween.cancelTweensOf(paper);
                paper.playAnim(']] .. anim .. [[', true);
            }
        ]])
    end)

    runTimer(SUCCESS_HIDE_TIMER, SUCCESS_MAX_TIME)
end

-- ==========================================
-- SPACE DODGE EVENT
-- ==========================================

function onEvent(name, value1, value2)
    if name ~= 'Space Dodge' or dying then
        return
    end

    local pos = getSongPosition()

    if math.abs(pos - lastEventPos) < EVENT_DUPLICATE_WINDOW then
        return
    end

    lastEventPos = pos

    if canDodge then
        return
    end

    if successPlaying then
        cancelTimer(SUCCESS_HIDE_TIMER)
        hidePaper()
    end

    cancelTimer(TIMER)
    cancelTimer(SUCCESS_HIDE_TIMER)

    canDodge = true
    dodged = false

    dodgeSound = value1 or ''

    if dodgeSound ~= '' then
        safe('play sound', function()
            playSound(dodgeSound)
        end)
    end

    showPaper()

    local duration = tonumber(value2) or 1
    runTimer(TIMER, duration)
end

-- ==========================================
-- UPDATE
-- ==========================================

function onUpdate(elapsed)
    if dying then
        return
    end

    if successPlaying then
        local ok, result = pcall(function()
            return runHaxeCode([[
                var paper = game.variables.get("paperDodge");

                if (paper == null || paper.animation.curAnim == null)
                    return true;

                return paper.animation.curAnim.finished;
            ]])
        end)

        if ok and result == true then
            cancelTimer(SUCCESS_HIDE_TIMER)
            hidePaper()
        end
    end

    local touchscreenInput = touchJustPressed()

    if canDodge and not dodged then
        if keyboardJustPressed('SPACE') then
            successfulDodge('SPACE')
            return
        end

        if touchscreenInput then
            successfulDodge('TOUCHSCREEN')
            return
        end
    end
end

-- ==========================================
-- GAME OVER HELPERS
-- ==========================================

local function triggerGameOver()
    if not dying or gameOverStarted then
        return
    end

    allowGameOver = true

    safe('health zero', function()
        setProperty('health', 0)
    end)
end

local function forceGameOverHard()
    if not dying or gameOverStarted then
        return
    end

    allowGameOver = true

    safe('force game over', function()
        runHaxeCode([[
            game.practiceMode = false;
            game.instakillOnMiss = true;
            game.health = 0;
            game.doDeathCheck(true);
        ]])
    end)
end

-- ==========================================
-- ORIGINAL DEATH SEQUENCE
-- ONLY FOR OTHER DEATH SOURCES
-- (never started by a failed dodge)
-- ==========================================

local function startDeathSequence()
    if dying then
        return
    end

    dying = true
    allowGameOver = false
    gameOverStarted = false

    deathClock = 0
    killTriggered = false
    retryDone = false
    forceDone = false

    canDodge = false
    successPlaying = false

    cancelTimer(TIMER)
    cancelTimer(SUCCESS_HIDE_TIMER)

    safe('hide paper', function()
        hidePaper()
    end)

    safe('set dying variable', function()
        setVar('spaceDying', true)
    end)

    -- HIDE RECEPTORS

    for i = 0, 7 do
        safe('hide strum ' .. i, function()
            setPropertyFromGroup('strumLineNotes', i, 'alpha', 0)
            setPropertyFromGroup('strumLineNotes', i, 'visible', false)
        end)
    end

    -- CLEAR NOTES AND EVENTS

    safe('clear notes', function()
        runHaxeCode([[
            game.notes.clear();
            game.unspawnNotes = [];
            game.eventNotes = [];
        ]])
    end)

    -- HIDE BF AND GF

    safe('hide BF', function()
        setProperty('boyfriend.visible', false)
    end)

    safe('hide GF', function()
        setProperty('gf.visible', false)
    end)

    -- STOP MUSIC

    safe('stop vocals', function()
        setProperty('vocals.volume', 0)
    end)

    safe('stop instakill', function()
        setProperty('instakill.volume', 0)
    end)

    safe('stop music', function()
        runHaxeCode([[
            if (FlxG.sound.music != null)
                FlxG.sound.music.volume = 0;
        ]])
    end)

    -- DAD KILL ANIMATION

    safe('Dad position', function()
        setProperty('dad.visible', true)

        setProperty('boyfriend.x', getProperty('dad.x'))
        setProperty('boyfriend.y', getProperty('dad.y'))
    end)

    safe('camera position', function()
        cameraSetTarget('dad')

        cameraTargetX = getMidpointX('dad') + CAMERA_X
        cameraTargetY = getMidpointY('dad') + CAMERA_Y

        setProperty('isCameraOnForcedPos', true)

        setProperty('camFollow.x', cameraTargetX)
        setProperty('camFollow.y', cameraTargetY)
    end)

    safe('Dad kill animation', function()
        triggerEvent('Play Animation', 'kill', 'dad')
        setProperty('dad.specialAnim', true)
    end)
end

-- ==========================================
-- FAILED DODGE
-- ONLY REMOVES A BIT OF HEALTH.
-- Does NOT touch music, notes, camera,
-- death sequence or game over.
-- ==========================================

local function failDodge()
    if dying or not canDodge or dodged then
        return
    end

    canDodge = false
    dodged = false

    -- Start the short protection window after a failed dodge.
    failGuardClock = FAIL_GUARD_TIME
    failGuardTick = 0

    -- The fail timer has already finished here, so it is NOT cancelled
    -- (no need to destroy a timer from inside its own callback).
    cancelTimer(SUCCESS_HIDE_TIMER)

    safe('apply dodge damage', function()
        local currentHealth = tonumber(getProperty('health'))

        if currentHealth == nil then
            return
        end

        local newHealth

        if DODGE_FAIL_SETS_HEALTH then
            -- Health drops straight to the fixed value (never raised).
            newHealth = math.min(currentHealth, DODGE_MIN_HEALTH)
        else
            local damage = math.max(0, tonumber(MISS_DAMAGE) or 0)
            newHealth = currentHealth - damage

            -- Never go below the floor, and never RAISE health above what
            -- the player already has (the old code healed the player).
            if newHealth < DODGE_MIN_HEALTH then
                newHealth = math.min(currentHealth, DODGE_MIN_HEALTH)
            end
        end

        if newHealth < currentHealth then
            setProperty('health', newHealth)
        end

        if DEBUG_DODGE then
            debugPrint('[Space Dodge] fail: ' .. tostring(currentHealth)
                .. ' -> ' .. tostring(newHealth))
        end
    end)

    hidePaper()
end

-- ==========================================
-- FAIL GUARD
-- For a short time after a failed dodge, make sure
-- nothing leaves the game dead, silent or frozen.
-- ==========================================

local function keepGameRunning(elapsed)
    -- 1) A failed dodge can never leave the player dead.
    safe('guard health', function()
        local h = tonumber(getProperty('health'))

        if h ~= nil and h < DODGE_MIN_HEALTH then
            setProperty('health', DODGE_MIN_HEALTH)
        end
    end)

    -- 2) The song must keep playing (checked 10 times per second).
    failGuardTick = failGuardTick + (tonumber(elapsed) or 0.016)

    if failGuardTick < 0.1 then
        return
    end

    failGuardTick = 0

    local ok, repaired = safe('guard audio', function()
        return runHaxeCode([[
            var fixed = false;
            var m = FlxG.sound.music;

            if (m != null && !game.endingSong && !game.paused) {
                if (m.volume < 0.01) {
                    m.volume = 1;
                    fixed = true;
                }

                if (!m.playing) {
                    m.resume();
                    fixed = true;
                }
            }

            return fixed;
        ]])
    end)

    if ok and repaired == true then
        debugPrint('[Space Dodge] guard: music was stopped after a failed dodge, restored.')
    end
end

-- ==========================================
-- UPDATE POST
-- ==========================================

function onUpdatePost(elapsed)
    -- Apply a failed dodge here (on a normal frame),
    -- not from inside the timer callback.

    if pendingFail and not dying then
        pendingFail = false
        failDodge()
    end

    -- BF visibility watcher.

    if not dying then
        local bf = getProperty('boyfriend.visible')

        if watchBf == true and bf == false then
            if RESTORE_BF then
                setProperty('boyfriend.visible', true)
                bf = true
            end
        end

        watchBf = bf
    end

    -- ORIGINAL DEATH SEQUENCE UPDATE

    if dying then
        if gameOverStarted then
            return
        end

        safe('camera follow', function()
            setProperty('camFollow.x', cameraTargetX)
            setProperty('camFollow.y', cameraTargetY)
        end)

        deathClock = deathClock + (tonumber(elapsed) or 0.016)

        if not killTriggered and deathClock >= KILL_WAIT then
            killTriggered = true
            triggerGameOver()
        end

        if killTriggered and not retryDone
        and deathClock >= KILL_WAIT + 1.1 then
            retryDone = true
            triggerGameOver()
        end

        if retryDone and not forceDone
        and deathClock >= KILL_WAIT + 2.6 then
            forceDone = true
            forceGameOverHard()
        end

        return
    end

    -- PROTECTION WINDOW AFTER A FAILED DODGE

    if failGuardClock > 0 then
        failGuardClock = failGuardClock - (tonumber(elapsed) or 0.016)
        keepGameRunning(elapsed)
        return
    end

    -- DEATH FROM OTHER SOURCES ONLY

    if KILL_ANIM_ON_ANY_DEATH and not isPractice() then
        local health = tonumber(getProperty('health'))

        if health and health <= DEATH_HEALTH then
            startDeathSequence()
        end
    end
end

-- ==========================================
-- TIMER
-- ==========================================

function onTimerCompleted(tag, loops, loopsLeft)
    if tag == TIMER then
        if canDodge and not dodged and not dying then
            pendingFail = true
        end

        return
    end

    if tag == SUCCESS_HIDE_TIMER then
        if successPlaying and not dying then
            hidePaper()
        end

        return
    end
end

-- ==========================================
-- GAME OVER CALLBACKS
-- ==========================================

function onGameOver()
    if not dying then
        -- A failed dodge must never cause a Game Over.
        if failGuardClock > 0 or pendingFail then
            safe('guard game over', function()
                setProperty('health', DODGE_MIN_HEALTH)
            end)

            return Function_Stop
        end

        -- Do not start the custom death sequence here.
        -- Let the engine handle unrelated Game Overs.
        hidePaper()
        return Function_Continue
    end

    if not allowGameOver then
        return Function_Stop
    end

    hidePaper()
    return Function_Continue
end

function onGameOverStart()
    gameOverStarted = true
end
