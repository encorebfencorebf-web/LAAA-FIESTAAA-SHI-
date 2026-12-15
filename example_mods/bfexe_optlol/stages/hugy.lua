
local redsmoMove = 80
local redsmoSpeed = 1

local redsmoBaseX1 = 750
local redsmoBaseX2 = 250

local redsmoActive = false
local lastRedsmoX1 = nil
local lastRedsmoX2 = nil

local scene = 1

local function setBuggyVisible(visible)
    setProperty('buggy.visible', visible)
    setProperty('buly2.visible', visible)
end

local function setFactoryVisible(visible)
    setProperty('dj.visible', visible)
    setProperty('redsmo1.visible', visible)
    setProperty('redsmo2.visible', visible)
    setProperty('redsmo3.visible', visible)

    redsmoActive = visible

    if visible then
        setObjectOrder(
            'redsmo1',
            getObjectOrder('boyfriendGroup') - 3
        )

        setObjectOrder(
            'redsmo2',
            getObjectOrder('boyfriendGroup') - 2
        )

        lastRedsmoX1 = nil
        lastRedsmoX2 = nil
    end
end

function onCreate()
    -- BUGGY BACKGROUND
    makeLuaSprite('buggy', 'BG/buggy', 0, 0)
    scaleObject('buggy', 2.5, 2.5)
    addLuaSprite('buggy', false)

    setProperty('gf.visible', false)

    makeLuaSprite('buly2', 'BG/buggy2', 0, 100)
    scaleObject('buly2', 2.5, 2.5)
    addLuaSprite('buly2', true)

    -- REDSMO BACKGROUND
    makeLuaSprite(
        'redsmo1',
        'redsmo1',
        redsmoBaseX1,
        950
    )
    scaleObject('redsmo1', 1.5, 1.5)
    addLuaSprite('redsmo1', false)
    setProperty('redsmo1.visible', false)

    makeLuaSprite(
        'redsmo2',
        'redsmo2',
        redsmoBaseX2,
        950
    )
    scaleObject('redsmo2', 1.5, 1.5)
    addLuaSprite('redsmo2', false)
    setProperty('redsmo2.visible', false)

    -- REDSMO UI
    makeLuaSprite('redsmo3', 'redsmo3', 0, 350)
    setObjectCamera('redsmo3', 'camHUD')
    screenCenter('redsmo3', 'x')
    addLuaSprite('redsmo3', true)
    setProperty('redsmo3.visible', false)

    -- FACTORY BACKGROUND
    makeLuaSprite('dj', 'BG/factory', 0, 0)
    scaleObject('dj', 2.5, 2.5)
    addLuaSprite('dj', false)
    setProperty('dj.visible', false)

    -- BUGGY2 PENGGANTI
    makeLuaSprite('buggy2', 'BG/buggy2', 0, 100)
    scaleObject('buggy2', 2.5, 2.5)
    addLuaSprite('buggy2', false)
    setProperty('buggy2.visible', false)
end

function onCreatePost()
    setObjectOrder(
        'buly2',
        getObjectOrder('boyfriendGroup') + 1
    )
end

function onStepHit()
    -- STEP 668: FACTORY
    if curStep == 668 then
        scene = 2

        setBuggyVisible(false)
        setFactoryVisible(true)
    end

    -- STEP 932: BUGGY
    if curStep == 932 then
        scene = 1

        setFactoryVisible(false)
        setProperty('buggy.visible', true)
        setProperty('buggy2.visible', true)

        setObjectOrder(
            'buggy2',
            getObjectOrder('boyfriendGroup') + 1
        )
    end

    -- STEP 1720: FACTORY
    if curStep == 1720 then
        scene = 2

        setBuggyVisible(false)
        setFactoryVisible(true)
    end
end

function onUpdate(elapsed)
    if not redsmoActive then
        return
    end

    local t = getSongPosition() / 1000
    local offset = math.sin(t / redsmoSpeed) * redsmoMove

    local x1 = redsmoBaseX1 + offset
    local x2 = redsmoBaseX2 - offset

    if x1 ~= lastRedsmoX1 then
        setProperty('redsmo1.x', x1)
        lastRedsmoX1 = x1
    end

    if x2 ~= lastRedsmoX2 then
        setProperty('redsmo2.x', x2)
        lastRedsmoX2 = x2
    end
end
