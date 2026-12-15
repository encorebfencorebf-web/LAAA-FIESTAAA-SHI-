-- Event: Set Camera Target
-- Psych Engine 1.0.4

local targetX = 0
local targetY = 0

local function getCharacterTarget(char)
    local x, y = 0, 0

    if char == '0' or char == 'bf' or char == 'boyfriend' then
        x = getMidpointX('boyfriend')
            - getProperty('boyfriend.cameraPosition[0]')
            + getProperty('boyfriendCameraOffset[0]')
            - 100

        y = getMidpointY('boyfriend')
            + getProperty('boyfriend.cameraPosition[1]')
            + getProperty('boyfriendCameraOffset[1]')
            - 100

    elseif char == '1' or char == 'dad' or char == 'opponent' then
        x = getMidpointX('dad')
            + getProperty('dad.cameraPosition[0]')
            + getProperty('opponentCameraOffset[0]')
            + 150

        y = getMidpointY('dad')
            + getProperty('dad.cameraPosition[1]')
            + getProperty('opponentCameraOffset[1]')
            - 100

    elseif char == '2' or char == 'gf' or char == 'girlfriend' then
        x = getMidpointX('gf')
            + getProperty('gf.cameraPosition[0]')
            + getProperty('girlfriendCameraOffset[0]')

        y = getMidpointY('gf')
            + getProperty('gf.cameraPosition[1]')
            + getProperty('girlfriendCameraOffset[1]')
    else
        return nil, nil
    end

    return x, y
end

function onCreatePost()
    runHaxeCode([[
        function enableFollowPoint() {
            FlxG.camera.target = game.camFollow;
        }

        function disableFollowPoint() {
            FlxG.camera.target = null;
        }

        function snapCameraToTarget() {
            FlxG.camera.snapToTarget();
        }
    ]])
end

function onEvent(eventName, value1, value2, strumTime)
    if eventName ~= 'Set Camera Target' then
        return
    end

    -- Reset camera behavior
    if value1 == '' then
        setProperty('isCameraOnForcedPos', false)
        cancelTween('moveCamera')
        cancelTween('tween_moveCamera')
        runHaxeFunction('enableFollowPoint')
        return
    end

    -- Parse target and offsets
    local targetData = stringSplit(value1, ',')
    local character = string.lower(targetData[1] or '')

    targetX, targetY = getCharacterTarget(character)

    if targetX == nil or targetY == nil then
        return
    end

    -- Additional X/Y offsets
    if targetData[2] ~= nil then
        local offsetX = tonumber(targetData[2])

        if not offsetX then
            return
        end

        targetX = targetX + offsetX

        if targetData[3] ~= nil then
            local offsetY = tonumber(targetData[3])

            if not offsetY then
                return
            end

            targetY = targetY + offsetY
        end
    end

    setProperty('isCameraOnForcedPos', true)

    cancelTween('moveCamera')
    cancelTween('tween_moveCamera')

    -- Direct camera positioning
    if value2 == '' then
        runHaxeFunction('enableFollowPoint')

        setProperty('camFollow.x', targetX)
        setProperty('camFollow.y', targetY)
        return
    end

    -- Parse tween settings
    local tweenData = stringSplit(value2, ',')
    local steps = tonumber(tweenData[1])

    if not steps or steps < 0 then
        return
    end

    local duration = stepCrochet * steps / 1000
    local easing = tweenData[2] or 'linear'

    -- Instant camera snap
    if steps == 0 then
        runHaxeFunction('enableFollowPoint')

        setProperty('camFollow.x', targetX)
        setProperty('camFollow.y', targetY)

        runHaxeFunction('snapCameraToTarget')
        return
    end

    -- Camera tween
    runHaxeFunction('disableFollowPoint')

    setProperty('camFollow.x', targetX - screenWidth / 2)
    setProperty('camFollow.y', targetY - screenHeight / 2)

    local tweenPrefix = ''

    if version == '1.0' then
        tweenPrefix = 'tween_'
    end

    startTween(
        tweenPrefix .. 'moveCamera',
        'camGame.scroll',
        {
            x = getProperty('camFollow.x'),
            y = getProperty('camFollow.y')
        },
        duration,
        {
            ease = easing
        }
    )
end