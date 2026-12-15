
-- GHOST TRAIL LITE
-- Low-end Android optimization
-- Original script is not entirely mine.
-- moveX / moveY direction logic preserved.

local gfRows, bfRows, ddRows, exRows = {}, {}, {}, {}

local ghostPool = {}
local ghostAnimations = {}

-- SETTINGS
local GHOST_ALPHA = 0.8
local GHOST_DURATION = 0.75
local USE_HARDLIGHT = false

local dirMap = {
    up = {0, -45},
    down = {0, 45},
    right = {45, 0},
    left = {-45, 0}
}

local function getIconColor(chr)
    local color = getProperty(chr .. '.healthColorArray')

    return getColorFromHex(string.format(
        '%.2x%.2x%.2x',
        math.min(color[1] + 50, 255),
        math.min(color[2] + 50, 255),
        math.min(color[3] + 50, 255)
    ))
end

local function getGhostAnimationName(prefix)
    return 'ghost_' .. prefix:gsub('[^%w_]', '_')
end

local function createGhost(c, image)
    local ghost = c .. 'Ghost'

    makeAnimatedLuaSprite(
        ghost,
        image,
        getProperty(c .. '.x'),
        getProperty(c .. '.y')
    )

    ghostPool[c] = {
        tag = ghost,
        image = image
    }

    ghostAnimations[c] = {}

    return ghost
end

local function ghostTrail(c, d)
    local image = getProperty(c .. '.imageFile')
    local pool = ghostPool[c]

    -- Create sprite only once.
    -- Recreate only if the character image changes.
    if not pool or pool.image ~= image then
        if pool then
            cancelTween(pool.tag)
            removeLuaSprite(pool.tag, true)
            ghostPool[c] = nil
            ghostAnimations[c] = nil
        end

        createGhost(c, image)
        pool = ghostPool[c]
    end

    local ghost = pool.tag

    -- Do not create another trail while this one is active.
    if getProperty(ghost .. '.visible') then
        return
    end

    local group = c == 'extra' and 'dad' or c

    -- Register animation only once per prefix.
    local animName = getGhostAnimationName(d[1])

    if not ghostAnimations[c][animName] then
        addAnimationByPrefix(ghost, animName, d[1], 24, false)
        ghostAnimations[c][animName] = true
    end

    -- Copy character properties.
    setProperty(ghost .. '.x', getProperty(c .. '.x'))
    setProperty(ghost .. '.y', getProperty(c .. '.y'))

    setProperty(ghost .. '.antialiasing', getProperty(c .. '.antialiasing'))
    setProperty(ghost .. '.offset.x', d[2])
    setProperty(ghost .. '.offset.y', d[3])

    scaleObject(
        ghost,
        getProperty(c .. '.scale.x'),
        getProperty(c .. '.scale.y'),
        false
    )

    setProperty(ghost .. '.flipX', getProperty(c .. '.flipX'))
    setProperty(ghost .. '.flipY', getProperty(c .. '.flipY'))
    setProperty(ghost .. '.color', getIconColor(c))
    setProperty(ghost .. '.alpha', GHOST_ALPHA * getProperty(c .. '.alpha'))

    if USE_HARDLIGHT then
        setBlendMode(ghost, 'hardlight')
    else
        setBlendMode(ghost, 'normal')
    end

    setObjectOrder(ghost, getObjectOrder(group .. 'Group') - 0.1)

    -- Play ghost animation.
    playAnim(ghost, animName, true)

    -- Original moveX / moveY logic.
    local moveX = getProperty(ghost .. '.x')
    local moveY = getProperty(ghost .. '.y')

    local frameName = getProperty(ghost .. '.animation.frameName')

    for dir, offset in pairs(dirMap) do
        if frameName:find(dir) then
            moveX = moveX + offset[1]
            moveY = moveY + offset[2]
            break
        end
    end

    setProperty(ghost .. '.visible', true)

    startTween(
        ghost,
        ghost,
        {
            alpha = 0,
            x = moveX,
            y = moveY
        },
        GHOST_DURATION,
        {}
    )
end

local function handleNoteHit(id, n, s, cName, rows, cProp)
    if n == 'No Animation' or n == 'Extra sings too' then
        cName = getProperty('extra.curCharacter')
    end

    if not s then
        local strumTime = cName .. getPropertyFromGroup('notes', id, 'strumTime')

        if rows[strumTime] then
            ghostTrail(cProp, rows[strumTime])
        end

        local frameName = getProperty(cProp .. '.animation.frameName'):sub(1, -4)

        rows[strumTime] = {
            frameName,
            getProperty(cProp .. '.offset.x'),
            getProperty(cProp .. '.offset.y')
        }

        runTimer(cProp .. 'str' .. strumTime)
    end
end

function goodNoteHit(id, _, n, s)
    if n ~= 'No Animation' and not getPropertyFromGroup('notes', id, 'gfNote') then
        handleNoteHit(id, n, s, 'boyfriend', bfRows, 'boyfriend')
    elseif getPropertyFromGroup('notes', id, 'gfNote') or n == 'GF sings too' then
        handleNoteHit(id, n, s, 'gf', gfRows, 'gf')
    else
        handleNoteHit(id, n, s, 'extra', exRows, 'extra')
    end
end

function opponentNoteHit(id, _, n, s)
    if n ~= 'No Animation' and not getPropertyFromGroup('notes', id, 'gfNote') then
        handleNoteHit(id, n, s, 'dad', ddRows, 'dad')
    elseif getPropertyFromGroup('notes', id, 'gfNote') or n == 'GF sings too' then
        handleNoteHit(id, n, s, 'gf', gfRows, 'gf')
    else
        handleNoteHit(id, n, s, 'extra', exRows, 'extra')
    end
end

function onTimerCompleted(t)
    local key = t:sub(6)

    if t:find('bfstr') then
        bfRows[key] = nil
    elseif t:find('ddstr') then
        ddRows[key] = nil
    elseif t:find('exstr') then
        exRows[key] = nil
    elseif t:find('gfstr') then
        gfRows[key] = nil
    end
end

function onTweenCompleted(t)
    for _, pool in pairs(ghostPool) do
        if pool.tag == t then
            setProperty(t .. '.alpha', 0)
            setProperty(t .. '.visible', false)
            break
        end
    end
end
